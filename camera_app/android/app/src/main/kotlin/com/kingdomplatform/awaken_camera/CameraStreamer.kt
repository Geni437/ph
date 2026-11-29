package com.kingdomplatform.awaken_camera

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.camera2.CameraCaptureSession
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraDevice
import android.hardware.camera2.CameraManager
import android.hardware.camera2.CaptureRequest
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaRecorder
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import android.util.Range
import android.view.Surface
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okio.ByteString.Companion.toByteString
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.net.InetAddress
import java.net.Socket
import javax.net.SocketFactory
import java.util.concurrent.TimeUnit

/**
 * Camera2 back camera -> hardware H.264, mic -> AAC, muxed to MPEG-TS and sent to the
 * mixer over a WebSocket (mixer/PROTOCOL.md §1). Reconnects on its own, honours the
 * mixer's tier and tally commands, and protects the phone from overheating.
 */
class CameraStreamer(
    private val context: Context,
    private val previewSurface: Surface,
    private val onStatus: (Map<String, Any?>) -> Unit,
) {
    enum class Tier(val width: Int, val height: Int, val bitrate: Int) {
        LOW(640, 360, 500_000),
        HIGH(1280, 720, 3_000_000),
    }

    data class Identity(val deviceId: String, val name: String, val appVersion: String)

    private val tag = "AwakenCamera"
    private val thread = HandlerThread("camera-streamer").apply { start() }
    private val handler = Handler(thread.looper)
    private val muxer = TsMuxer()
    private val paramSets = ParamSets()
    private val sendLock = Any()

    private var url = ""
    private var identity = Identity("", "", "")
    private var camera: CameraDevice? = null
    private var session: CameraCaptureSession? = null
    @Volatile private var socket: WebSocket? = null
    @Volatile private var connected = false
    // Until a keyframe goes out on this connection, nothing else may: the mixer
    // can't decode a stream that starts mid-GOP.
    @Volatile private var waitForKey = true
    private var reconnectDelayMs = MIN_BACKOFF_MS
    private var connState = "idle"
    private var lastError: String? = null

    private var videoEncoder: MediaCodec? = null
    @Volatile private var generation = 0
    @Volatile private var running = false
    private var requestedTier = Tier.LOW
    @Volatile private var tier = Tier.LOW
    private var tally = "off"

    private var useBootTime = true
    @Volatile private var clockResolved = false
    private var startUs = 0L
    private var audioRecord: AudioRecord? = null
    private var audioEncoder: MediaCodec? = null
    private var audioThread: Thread? = null

    @Volatile private var bytesThisSecond = 0L
    private var lastKbps = 0L
    private var ticks = 0
    private var thermalLocked = false
    private var thermal = "none"
    private var batteryPct: Int? = null
    private var tempC: Double? = null

    private val http = OkHttpClient.Builder()
        // Nagle off: with it on, the small segment that ends each frame waited for
        // the laptop's delayed ACK (200 ms on Windows), so video arrived in bursts
        // with ~240 ms gaps every second.
        .socketFactory(NoDelaySocketFactory())
        .pingInterval(5, TimeUnit.SECONDS)
        .readTimeout(0, TimeUnit.MILLISECONDS)
        .build()

    companion object {
        private const val MIN_BACKOFF_MS = 1_000L
        private const val MAX_BACKOFF_MS = 10_000L
        // ~4s of high-tier video. Beyond this the link can't keep up: drop until the
        // next keyframe rather than let latency (and memory) grow without bound.
        private const val MAX_QUEUE_BYTES = 1_500_000L
        /** Forced low quality / auto-stop when hot. Disabled for now; set true to restore. */
        private const val THERMAL_PROTECTION = false
        private const val HOT_C = 42.0
        private const val CRITICAL_C = 45.0
        private const val COOL_C = 40.0
    }

    private fun nowUs(): Long =
        if (useBootTime) SystemClock.elapsedRealtimeNanos() / 1000 else System.nanoTime() / 1000

    private fun toPts90(us: Long): Long = (us - startUs) * 9 / 100 + 90_000

    fun start(url: String, identity: Identity) {
        handler.post {
            if (running) return@post
            this.url = url
            this.identity = identity
            running = true
            clockResolved = false
            synchronized(sendLock) { muxer.resetTimestamps() }
            lastError = null
            requestedTier = Tier.LOW
            tier = Tier.LOW
            tally = "off"
            thermalLocked = false
            reconnectDelayMs = MIN_BACKOFF_MS
            readSensors()
            if (THERMAL_PROTECTION && thermalLevel() >= 4) {
                running = false
                lastError = "Phone is too hot to stream (${tempText()}). Let it cool down, then press Start."
                publish("stopped")
                return@post
            }
            acquireWifiLock()
            connect()
            openCamera()
            // Audio starts once the first encoded frame tells us which clock the
            // encoder's timestamps use (see resolveClockFrom).
            handler.post(tick)
        }
    }

    fun stop() {
        handler.post { shutdown("stopped", null) }
    }

    private fun shutdown(state: String, error: String?) {
        if (!running) return
        running = false
        generation++
        releaseWifiLock()
        handler.removeCallbacks(tick)
        handler.removeCallbacksAndMessages(RECONNECT_TOKEN)
        try { session?.close() } catch (_: Exception) {}
        try { camera?.close() } catch (_: Exception) {}
        session = null; camera = null
        releaseVideoEncoder(videoEncoder)
        videoEncoder = null
        paramSets.clear()
        stopAudio()
        val s = socket
        socket = null
        connected = false
        s?.close(1000, "stopped")
        tally = "off"
        lastError = error
        publish(state)
    }

    // --- Connection -------------------------------------------------------

    private var wifiLock: WifiManager.WifiLock? = null

    /** Keeps WiFi out of power-save while streaming, so frames leave as they're encoded. */
    @Suppress("DEPRECATION")
    private fun acquireWifiLock() {
        if (wifiLock?.isHeld == true) return
        val wifi = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            WifiManager.WIFI_MODE_FULL_LOW_LATENCY
        } else {
            WifiManager.WIFI_MODE_FULL_HIGH_PERF
        }
        wifiLock = try {
            wifi.createWifiLock(mode, "awaken-camera").apply { setReferenceCounted(false); acquire() }
        } catch (e: Exception) {
            Log.w(tag, "no WiFi lock", e)
            null
        }
    }

    private fun releaseWifiLock() {
        try { wifiLock?.release() } catch (_: Exception) {}
        wifiLock = null
    }

    private val RECONNECT_TOKEN = Any()

    private fun connect() {
        if (!running) return
        connState = "connecting"
        publish(null)
        val request = Request.Builder().url(url).build()
        // A revoked token is refused with HTTP 401 before the upgrade (PROTOCOL §1),
        // so revocation while connected shows up on the next reconnect attempt.
        socket = http.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                handler.post { onOpened(webSocket) }
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                handler.post { if (webSocket == socket) handleControl(text) }
            }

            override fun onClosing(webSocket: WebSocket, code: Int, reason: String) {
                webSocket.close(1000, null)
                handler.post { onDropped(webSocket, "closed by mixer ($code)", unauthorized = false) }
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                Log.w(tag, "socket failure (${response?.code})", t)
                handler.post {
                    onDropped(webSocket, t.message ?: "connection failed", unauthorized = response?.code == 401)
                }
            }
        })
    }

    private fun onOpened(ws: WebSocket) {
        if (ws != socket || !running) { ws.close(1000, null); return }
        connected = true
        reconnectDelayMs = MIN_BACKOFF_MS
        connState = "connected"
        waitForKey = true
        ws.send(
            JSONObject()
                .put("type", "hello")
                .put("deviceId", identity.deviceId)
                .put("name", identity.name)
                .put("model", Build.MODEL)
                .put("app", identity.appVersion)
                .toString(),
        )
        requestKeyframe()
        sendStatus()
        publish(null)
    }

    private fun onDropped(ws: WebSocket, why: String, unauthorized: Boolean) {
        if (ws != socket) return
        socket = null
        connected = false
        if (!running) return
        if (unauthorized) {
            shutdown(
                "unauthorized",
                "The mixer no longer accepts this camera. Scan the new QR code in the Studio to pair again.",
            )
            return
        }
        tally = "off"
        val delay = reconnectDelayMs
        reconnectDelayMs = minOf(reconnectDelayMs * 2, MAX_BACKOFF_MS)
        connState = "reconnecting in ${delay / 1000}s"
        lastError = why
        publish(null)
        handler.postAtTime({ connect() }, RECONNECT_TOKEN, SystemClock.uptimeMillis() + delay)
    }

    private fun handleControl(text: String) {
        try {
            val msg = JSONObject(text)
            when (msg.optString("type")) {
                "tier" -> {
                    requestedTier = if (msg.optString("tier") == "high") Tier.HIGH else Tier.LOW
                    applyTier()
                }
                "tally" -> {
                    tally = msg.optString("state", "off")
                    publish(null)
                }
                "error" -> {
                    lastError = msg.optString("message", "error from mixer")
                    publish(null)
                }
            }
        } catch (e: Exception) {
            Log.w(tag, "bad control message: $text", e)
        }
    }

    /** Sends one muxed chunk, or drops it when it can't usefully go out. */
    private fun send(bytes: ByteArrayOutputStream) {
        val s = socket ?: return
        val data = bytes.toByteArray()
        bytesThisSecond += data.size
        s.send(data.toByteString(0, data.size))
    }

    private fun requestKeyframe() {
        try {
            videoEncoder?.setParameters(Bundle().apply { putInt(MediaCodec.PARAMETER_KEY_REQUEST_SYNC_FRAME, 0) })
        } catch (_: Exception) {}
    }

    // --- Camera + video ---------------------------------------------------

    @SuppressLint("MissingPermission")
    private fun openCamera() {
        val manager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        val id = manager.cameraIdList.first {
            manager.getCameraCharacteristics(it).get(CameraCharacteristics.LENS_FACING) ==
                CameraCharacteristics.LENS_FACING_BACK
        }
        manager.openCamera(id, object : CameraDevice.StateCallback() {
            override fun onOpened(device: CameraDevice) {
                if (!running) { device.close(); return }
                camera = device
                startVideo(tier)
            }

            override fun onDisconnected(device: CameraDevice) {
                device.close()
                shutdown("stopped", "The camera was taken by another app.")
            }

            override fun onError(device: CameraDevice, error: Int) {
                device.close()
                shutdown("stopped", "Camera error $error.")
            }
        }, handler)
    }

    private fun applyTier() {
        val wanted = if (thermalLocked) Tier.LOW else requestedTier
        if (!running || wanted == tier) { publish(null); return }
        tier = wanted
        startVideo(wanted)
        publish(null)
    }

    /** (Re)creates the encoder for [t] and a capture session feeding it plus the preview. */
    private fun startVideo(t: Tier) {
        val device = camera ?: return
        val myGeneration = ++generation
        val old = videoEncoder
        try { session?.stopRepeating() } catch (_: Exception) {}
        try { session?.close() } catch (_: Exception) {}
        session = null

        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, t.width, t.height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
            setInteger(MediaFormat.KEY_BIT_RATE, t.bitrate)
            setInteger(MediaFormat.KEY_FRAME_RATE, 30)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 2)
            setInteger(MediaFormat.KEY_PROFILE, MediaCodecInfo.CodecProfileLevel.AVCProfileBaseline)
            setInteger(MediaFormat.KEY_LEVEL, MediaCodecInfo.CodecProfileLevel.AVCLevel31)
            setInteger(MediaFormat.KEY_BITRATE_MODE, MediaCodecInfo.EncoderCapabilities.BITRATE_MODE_CBR)
        }
        val encoder = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
        encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        val input = encoder.createInputSurface()
        encoder.start()
        videoEncoder = encoder
        paramSets.clear()
        Thread({ drainVideo(encoder, myGeneration) }, "video-drain-$myGeneration").start()
        // The old encoder's last few frames are dropped (generation check in drain).
        releaseVideoEncoder(old)

        device.createCaptureSession(listOf(previewSurface, input), object : CameraCaptureSession.StateCallback() {
            override fun onConfigured(s: CameraCaptureSession) {
                if (myGeneration != generation) { s.close(); return }
                session = s
                val request = device.createCaptureRequest(CameraDevice.TEMPLATE_RECORD).apply {
                    addTarget(previewSurface)
                    addTarget(input)
                    set(CaptureRequest.CONTROL_AE_TARGET_FPS_RANGE, Range(30, 30))
                }
                s.setRepeatingRequest(request.build(), null, handler)
                publish(null)
            }

            override fun onConfigureFailed(s: CameraCaptureSession) {
                shutdown("stopped", "The camera couldn't start capturing.")
            }
        }, handler)
    }

    /**
     * Picks the clock the ENCODER's output timestamps use, from its first frame, and
     * only then starts audio on that same clock. On the A12 the camera sensor stamps
     * BOOTTIME (and reports UNKNOWN), but the encoder's input surface re-stamps frames
     * on MONOTONIC: 4.2 h apart (time spent asleep). Trusting either the reported
     * source or the sensor put audio and video hours apart.
     */
    private fun resolveClockFrom(encoderPtsUs: Long) {
        val toBoot = kotlin.math.abs(encoderPtsUs - SystemClock.elapsedRealtimeNanos() / 1000)
        val toMono = kotlin.math.abs(encoderPtsUs - System.nanoTime() / 1000)
        useBootTime = toBoot < toMono
        startUs = nowUs()
        clockResolved = true
        Log.i(tag, "encoder clock: ${if (useBootTime) "BOOTTIME" else "MONOTONIC"}")
        handler.post { if (running) startAudio() }
    }

    private fun releaseVideoEncoder(encoder: MediaCodec?) {
        encoder ?: return
        handler.postDelayed({
            try { encoder.stop() } catch (_: Exception) {}
            try { encoder.release() } catch (_: Exception) {}
        }, 500)
    }

    private fun drainVideo(encoder: MediaCodec, myGeneration: Int) {
        val info = MediaCodec.BufferInfo()
        while (running && myGeneration == generation) {
            val index = try { encoder.dequeueOutputBuffer(info, 10_000) } catch (_: Exception) { break }
            if (index < 0) continue
            val buffer = encoder.getOutputBuffer(index) ?: continue
            val bytes = ByteArray(info.size)
            buffer.position(info.offset)
            buffer.get(bytes)
            encoder.releaseOutputBuffer(index, false)
            if (myGeneration != generation) break
            if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) {
                paramSets.setConfig(bytes)
                continue
            }
            if (!clockResolved) resolveClockFrom(info.presentationTimeUs)
            val key = info.flags and MediaCodec.BUFFER_FLAG_KEY_FRAME != 0
            if (!shouldSendVideo(key)) continue
            val au = paramSets.accessUnit(bytes, key)
            val out = ByteArrayOutputStream(au.size + 2048)
            synchronized(sendLock) {
                muxer.writeVideo(out, au, toPts90(info.presentationTimeUs), key)
                send(out)
            }
        }
    }

    private fun shouldSendVideo(key: Boolean): Boolean {
        val s = socket
        if (!connected || s == null) return false
        if (s.queueSize() > MAX_QUEUE_BYTES) {
            if (!waitForKey) {
                Log.w(tag, "send queue full (${s.queueSize()} B); dropping until next keyframe")
                waitForKey = true
                requestKeyframe()
            }
            return false
        }
        if (waitForKey) {
            if (!key) return false
            waitForKey = false
        }
        return true
    }

    // --- Audio ------------------------------------------------------------

    @SuppressLint("MissingPermission")
    private fun startAudio() {
        val sampleRate = 48_000
        val minBuf = AudioRecord.getMinBufferSize(sampleRate, AudioFormat.CHANNEL_IN_STEREO, AudioFormat.ENCODING_PCM_16BIT)
        val record = AudioRecord(
            MediaRecorder.AudioSource.CAMCORDER, sampleRate,
            AudioFormat.CHANNEL_IN_STEREO, AudioFormat.ENCODING_PCM_16BIT, maxOf(minBuf, 8192),
        )
        val format = MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC, sampleRate, 2).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, 128_000)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16384)
        }
        val encoder = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
        encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        encoder.start()
        record.startRecording()
        audioRecord = record
        audioEncoder = encoder
        audioThread = Thread({ audioLoop(record, encoder) }, "audio").apply { start() }
    }

    private fun audioLoop(record: AudioRecord, encoder: MediaCodec) {
        val pcm = ByteArray(4096)
        var samplesRead = 0L
        var audioStartUs = -1L
        val info = MediaCodec.BufferInfo()
        while (running) {
            val n = record.read(pcm, 0, pcm.size)
            if (n <= 0) continue
            if (audioStartUs < 0) audioStartUs = nowUs()
            val inIndex = try { encoder.dequeueInputBuffer(10_000) } catch (_: Exception) { break }
            if (inIndex >= 0) {
                val inBuf = encoder.getInputBuffer(inIndex)!!
                inBuf.clear()
                inBuf.put(pcm, 0, n)
                val ptsUs = audioStartUs + samplesRead * 1_000_000 / 48_000
                encoder.queueInputBuffer(inIndex, 0, n, ptsUs, 0)
                samplesRead += n / 4 // 16-bit stereo frames
            }
            while (true) {
                val outIndex = try { encoder.dequeueOutputBuffer(info, 0) } catch (_: Exception) { break }
                if (outIndex < 0) break
                if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0 || info.size == 0) {
                    encoder.releaseOutputBuffer(outIndex, false)
                    continue
                }
                val buf = encoder.getOutputBuffer(outIndex)!!
                val frame = ByteArray(info.size + 7)
                adtsHeader(frame, info.size + 7)
                buf.position(info.offset)
                buf.get(frame, 7, info.size)
                encoder.releaseOutputBuffer(outIndex, false)
                // Audio goes out only after this connection's first keyframe.
                if (!connected || waitForKey) continue
                val out = ByteArrayOutputStream(frame.size + 400)
                synchronized(sendLock) {
                    muxer.writeAudio(out, frame, toPts90(info.presentationTimeUs))
                    send(out)
                }
            }
        }
    }

    private fun adtsHeader(frame: ByteArray, length: Int) {
        val profile = 1 // AAC LC (object type 2) - 1
        val freqIndex = 3 // 48 kHz
        val channels = 2
        frame[0] = 0xFF.toByte()
        frame[1] = 0xF1.toByte()
        frame[2] = ((profile shl 6) or (freqIndex shl 2) or (channels shr 2)).toByte()
        frame[3] = (((channels and 3) shl 6) or (length shr 11)).toByte()
        frame[4] = ((length shr 3) and 0xFF).toByte()
        frame[5] = (((length and 7) shl 5) or 0x1F).toByte()
        frame[6] = 0xFC.toByte()
    }

    private fun stopAudio() {
        try { audioRecord?.stop() } catch (_: Exception) {}
        try { audioRecord?.release() } catch (_: Exception) {}
        audioThread?.join(500)
        try { audioEncoder?.stop() } catch (_: Exception) {}
        try { audioEncoder?.release() } catch (_: Exception) {}
        audioRecord = null; audioEncoder = null; audioThread = null
    }

    // --- Status, battery and heat ------------------------------------------

    private val tick = object : Runnable {
        override fun run() {
            if (!running) return
            lastKbps = bytesThisSecond * 8 / 1000
            bytesThisSecond = 0
            ticks++
            if (ticks % 2 == 0) {
                readSensors()
                checkHeat()
                if (!running) return
                sendStatus()
            }
            publish(null)
            handler.postDelayed(this, 1000)
        }
    }

    private fun readSensors() {
        val intent: Intent? = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        if (intent != null) {
            val level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
            val scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1)
            batteryPct = if (level >= 0 && scale > 0) level * 100 / scale else null
            val t = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
            tempC = if (t != Int.MIN_VALUE) t / 10.0 else null
        }
        thermal = when (thermalStatus()) {
            1 -> "light"
            2 -> "moderate"
            3 -> "severe"
            4 -> "critical"
            5 -> "emergency"
            6 -> "shutdown"
            else -> "none"
        }
    }

    private fun thermalStatus(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            (context.getSystemService(Context.POWER_SERVICE) as PowerManager).currentThermalStatus
        } else {
            0
        }

    /** 0..4 from the OS thermal status and the battery temperature, whichever is worse. */
    private fun thermalLevel(): Int {
        val t = tempC ?: 0.0
        val fromTemp = when {
            t >= CRITICAL_C -> 4
            t >= HOT_C -> 3
            else -> 0
        }
        return maxOf(minOf(thermalStatus(), 4), fromTemp)
    }

    private fun checkHeat() {
        // Off for now, at the operator's request: on the A12 it kept forcing low quality
        // and stopping the stream. Temperature and thermal status are still reported.
        if (!THERMAL_PROTECTION) return
        val level = thermalLevel()
        if (level >= 4) {
            shutdown(
                "stopped",
                "Stopped: the phone is too hot (${tempText()}). Let it cool in the shade, out of its case, then press Start.",
            )
            return
        }
        if (level >= 3 && !thermalLocked) {
            thermalLocked = true
            applyTier()
        } else if (thermalLocked && level <= 2 && (tempC ?: 0.0) < COOL_C) {
            thermalLocked = false
            applyTier()
        }
    }

    private fun tempText(): String = tempC?.let { "%.1f°C".format(it) } ?: "temperature unknown"

    private fun sendStatus() {
        val s = socket ?: return
        if (!connected) return
        val queue = s.queueSize()
        val bps = tier.bitrate + 128_000
        val status = JSONObject()
            .put("type", "status")
            .put("batteryPct", batteryPct ?: JSONObject.NULL)
            .put("tempC", tempC ?: JSONObject.NULL)
            .put("tier", tier.name.lowercase())
            .put("kbps", lastKbps)
            .put("queueMs", queue * 8_000 / bps)
            .put("thermal", thermal)
        s.send(status.toString())
    }

    private fun publish(state: String?) {
        onStatus(
            mapOf(
                "state" to state,
                "streaming" to running,
                "connection" to if (running) connState else "idle",
                "connected" to connected,
                "tier" to tier.name.lowercase(),
                "width" to tier.width,
                "height" to tier.height,
                "kbps" to lastKbps,
                "queueBytes" to (socket?.queueSize() ?: 0L),
                "tally" to tally,
                "batteryPct" to batteryPct,
                "tempC" to tempC,
                "thermal" to thermal,
                "thermalLocked" to thermalLocked,
                "error" to lastError,
            ),
        )
    }
}

/** Plain sockets with TCP_NODELAY set before they connect. */
private class NoDelaySocketFactory : SocketFactory() {
    private val base: SocketFactory = getDefault()
    private fun Socket.noDelay(): Socket = apply { tcpNoDelay = true }
    override fun createSocket(): Socket = base.createSocket().noDelay()
    override fun createSocket(host: String, port: Int): Socket = base.createSocket(host, port).noDelay()
    override fun createSocket(host: String, port: Int, localHost: InetAddress, localPort: Int): Socket =
        base.createSocket(host, port, localHost, localPort).noDelay()
    override fun createSocket(host: InetAddress, port: Int): Socket = base.createSocket(host, port).noDelay()
    override fun createSocket(address: InetAddress, port: Int, localAddress: InetAddress, localPort: Int): Socket =
        base.createSocket(address, port, localAddress, localPort).noDelay()
}
