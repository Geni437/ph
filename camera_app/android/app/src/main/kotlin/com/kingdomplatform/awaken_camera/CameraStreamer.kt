package com.kingdomplatform.awaken_camera

import android.annotation.SuppressLint
import android.content.Context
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
import android.os.Handler
import android.os.HandlerThread
import android.os.SystemClock
import android.util.Log
import android.util.Range
import android.view.Surface
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okio.ByteString
import okio.ByteString.Companion.toByteString
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.util.concurrent.TimeUnit

/**
 * Camera2 back camera -> hardware H.264, mic -> AAC, muxed to MPEG-TS and sent over a
 * WebSocket. The receiver can switch the quality tier and set the tally light.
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

    private val tag = "AwakenCamera"
    private val thread = HandlerThread("camera-streamer").apply { start() }
    private val handler = Handler(thread.looper)
    private val muxer = TsMuxer()
    private val sendLock = Any()

    private var camera: CameraDevice? = null
    private var session: CameraCaptureSession? = null
    private var socket: WebSocket? = null
    private var videoEncoder: MediaCodec? = null
    @Volatile private var generation = 0
    @Volatile private var running = false
    private var tier = Tier.LOW
    private var tally = "off"
    private var codecConfig: ByteArray? = null
    private var useBootTime = true
    @Volatile private var clockResolved = false
    private var startUs = 0L
    private var audioRecord: AudioRecord? = null
    private var audioEncoder: MediaCodec? = null
    private var audioThread: Thread? = null
    @Volatile private var bytesThisSecond = 0L
    private var lastKbps = 0L
    private var switchRequestedAtMs = 0L

    private val http = OkHttpClient.Builder()
        .pingInterval(5, TimeUnit.SECONDS)
        .readTimeout(0, TimeUnit.MILLISECONDS)
        .build()

    private fun nowUs(): Long =
        if (useBootTime) SystemClock.elapsedRealtimeNanos() / 1000 else System.nanoTime() / 1000

    private fun toPts90(us: Long): Long = (us - startUs) * 9 / 100 + 90_000

    fun start(url: String) {
        handler.post {
            if (running) return@post
            running = true
            clockResolved = false
            connect(url)
            openCamera()
            // Audio starts once the first camera frame tells us which clock the
            // sensor timestamps really use (see onCaptureStarted).
            handler.post(statsTick)
        }
    }

    fun stop() {
        handler.post {
            running = false
            generation++
            try { session?.close() } catch (_: Exception) {}
            try { camera?.close() } catch (_: Exception) {}
            session = null; camera = null
            releaseVideoEncoder(videoEncoder)
            videoEncoder = null
            stopAudio()
            socket?.close(1000, "stopped")
            socket = null
            publish("stopped")
        }
    }

    // --- WebSocket ---------------------------------------------------------

    private fun connect(url: String) {
        val request = Request.Builder().url(url).build()
        socket = http.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                publish("connected")
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                handleControl(text)
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                Log.w(tag, "socket failure", t)
                publish("socket error: ${t.message}")
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                publish("socket closed")
            }
        })
    }

    private fun handleControl(text: String) {
        try {
            val msg = JSONObject(text)
            when (msg.optString("type")) {
                "tier" -> {
                    val wanted = if (msg.optString("tier") == "high") Tier.HIGH else Tier.LOW
                    handler.post { switchTier(wanted) }
                }
                "tally" -> {
                    tally = msg.optString("state", "off")
                    publish(null)
                }
            }
        } catch (e: Exception) {
            Log.w(tag, "bad control message: $text", e)
        }
    }

    private fun send(bytes: ByteArrayOutputStream) {
        val s = socket ?: return
        val data = bytes.toByteArray()
        bytesThisSecond += data.size
        s.send(data.toByteString(0, data.size))
    }

    // --- Camera + video ----------------------------------------------------

    @SuppressLint("MissingPermission")
    private fun openCamera() {
        val manager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
        val id = manager.cameraIdList.first {
            manager.getCameraCharacteristics(it).get(CameraCharacteristics.LENS_FACING) ==
                CameraCharacteristics.LENS_FACING_BACK
        }
        val chars = manager.getCameraCharacteristics(id)
        val sizes = chars.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP)
            ?.getOutputSizes(MediaCodec::class.java)?.joinToString { "${it.width}x${it.height}" }
        Log.i(tag, "MediaCodec output sizes: $sizes; reported timestamp source: " +
            "${chars.get(CameraCharacteristics.SENSOR_INFO_TIMESTAMP_SOURCE)}")
        manager.openCamera(id, object : CameraDevice.StateCallback() {
            override fun onOpened(device: CameraDevice) {
                camera = device
                startVideo(tier)
            }

            override fun onDisconnected(device: CameraDevice) { device.close() }
            override fun onError(device: CameraDevice, error: Int) {
                publish("camera error $error")
                device.close()
            }
        }, handler)
    }

    private fun switchTier(wanted: Tier) {
        if (!running || wanted == tier) return
        switchRequestedAtMs = SystemClock.elapsedRealtime()
        tier = wanted
        startVideo(wanted)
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
        codecConfig = null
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
                publish("streaming")
            }

            override fun onConfigureFailed(s: CameraCaptureSession) { publish("capture session failed") }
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
        Log.i(tag, "encoder clock: ${if (useBootTime) "BOOTTIME" else "MONOTONIC"} (|boot|=${toBoot / 1000}ms, |mono|=${toMono / 1000}ms)")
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
        var firstOutput = true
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
                codecConfig = bytes
                continue
            }
            if (!clockResolved) resolveClockFrom(info.presentationTimeUs)
            val key = info.flags and MediaCodec.BUFFER_FLAG_KEY_FRAME != 0
            val au = ByteArrayOutputStream(bytes.size + 64)
            au.write(byteArrayOf(0, 0, 0, 1, 0x09, 0xF0.toByte())) // access unit delimiter
            if (key) codecConfig?.let { au.write(it) }
            au.write(bytes)
            val out = ByteArrayOutputStream(bytes.size + 2048)
            val pts90 = toPts90(info.presentationTimeUs)
            synchronized(sendLock) {
                muxer.writeVideo(out, au.toByteArray(), pts90, key)
                send(out)
                if (key) {
                    // Sent right after the keyframe bytes so the receiver can estimate
                    // capture-to-arrival latency (sensor time mapped to wall-clock time).
                    val captureWallMs = System.currentTimeMillis() - (nowUs() - info.presentationTimeUs) / 1000
                    val meta = JSONObject()
                        .put("type", "kf")
                        .put("width", tier.width).put("height", tier.height)
                        .put("pts90", pts90)
                        .put("captureWallMs", captureWallMs)
                        .put("firstOfEncoder", firstOutput)
                        .put("switchMs", if (firstOutput && switchRequestedAtMs > 0) SystemClock.elapsedRealtime() - switchRequestedAtMs else -1)
                    socket?.send(meta.toString())
                }
            }
            firstOutput = false
        }
    }

    // --- Audio -------------------------------------------------------------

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
            val inIndex = encoder.dequeueInputBuffer(10_000)
            if (inIndex >= 0) {
                val inBuf = encoder.getInputBuffer(inIndex)!!
                inBuf.clear()
                inBuf.put(pcm, 0, n)
                val ptsUs = audioStartUs + samplesRead * 1_000_000 / 48_000
                encoder.queueInputBuffer(inIndex, 0, n, ptsUs, 0)
                samplesRead += n / 4 // 16-bit stereo frames
            }
            while (true) {
                val outIndex = encoder.dequeueOutputBuffer(info, 0)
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

    // --- Status ------------------------------------------------------------

    private val statsTick = object : Runnable {
        override fun run() {
            if (!running) return
            lastKbps = bytesThisSecond * 8 / 1000
            bytesThisSecond = 0
            publish(null)
            handler.postDelayed(this, 1000)
        }
    }

    private fun publish(state: String?) {
        onStatus(
            mapOf(
                "state" to state,
                "tier" to tier.name.lowercase(),
                "width" to tier.width,
                "height" to tier.height,
                "kbps" to lastKbps,
                "queueBytes" to (socket?.queueSize() ?: 0L),
                "tally" to tally,
            ),
        )
    }
}
