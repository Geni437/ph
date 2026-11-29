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
        requestPermissions(arrayOf(Manifest.permission.CAMERA, Manifest.permission.RECORD_AUDIO), 1)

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
                            result.error("permission", "Camera and microphone permission needed", null)
                            return@setMethodCallHandler
                        }
                        val p = producer!!
                        val s = streamer ?: CameraStreamer(this, p.surface) { status ->
                            main.post { events?.success(status) }
                        }.also { streamer = it }
                        s.start(call.argument<String>("url")!!)
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    "stop" -> {
                        streamer?.stop()
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun granted() =
        checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED &&
            checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
}
