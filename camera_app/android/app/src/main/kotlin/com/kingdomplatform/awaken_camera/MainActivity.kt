package com.kingdomplatform.awaken_camera

import android.Manifest
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry

class MainActivity : FlutterActivity() {
    private var producer: TextureRegistry.SurfaceProducer? = null
    private var streamer: CameraStreamer? = null
    private var events: EventChannel.EventSink? = null
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (!granted()) requestPermissions(PERMISSIONS, 1)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "awaken_camera/status")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) { events = sink }
                override fun onCancel(arguments: Any?) { events = null }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "awaken_camera/control")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "init" -> {
                        val p = producer ?: flutterEngine.renderer.createSurfaceProducer().also {
                            it.setSize(1280, 720)
                            producer = it
                        }
                        result.success(p.id())
                    }
                    "start" -> {
                        if (!granted()) {
                            requestPermissions(PERMISSIONS, 1)
                            result.error("permission", "Allow camera and microphone access, then press Start again.", null)
                            return@setMethodCallHandler
                        }
                        val p = producer!!
                        val s = streamer ?: CameraStreamer(this, p.surface) { status ->
                            main.post { onStreamerStatus(status) }
                        }.also { streamer = it }
                        s.start(
                            call.argument<String>("url")!!,
                            CameraStreamer.Identity(
                                deviceId = call.argument<String>("deviceId")!!,
                                name = call.argument<String>("name")!!,
                                appVersion = appVersion(),
                            ),
                        )
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    "stop" -> {
                        streamer?.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun onStreamerStatus(status: Map<String, Any?>) {
        // The streamer can stop itself (heat, revoked pairing, camera lost); the
        // screen should only stay awake while it's actually streaming.
        if (status["streaming"] != true) window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        events?.success(status)
    }

    private fun appVersion(): String =
        try { packageManager.getPackageInfo(packageName, 0).versionName ?: "?" } catch (_: Exception) { "?" }

    private fun granted() = PERMISSIONS.all { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    companion object {
        private val PERMISSIONS = arrayOf(Manifest.permission.CAMERA, Manifest.permission.RECORD_AUDIO)
    }
}
