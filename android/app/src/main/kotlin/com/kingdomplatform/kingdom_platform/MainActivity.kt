package com.kingdomplatform.kingdom_platform

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.renderer.FlutterRenderer

// flutter_stripe's PaymentSheet is backed by AndroidX Fragments, which
// require a FragmentActivity host — FlutterActivity alone isn't enough
// (this is flutter_stripe's documented Android setup requirement).
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Kirin (HiSilicon) video decoders can't allocate the output buffers an
        // ImageReader-backed video surface asks for ("BufferCount error ...
        // Failed to allocate buffers"), so live video and the 24/7 channel
        // never started on a Huawei P40. Those phones get the SurfaceTexture
        // path instead; it needs Impeller on OpenGL ES (see AndroidManifest).
        if (isKirin()) FlutterRenderer.debugForceSurfaceProducerGlTextures = true
        super.onCreate(savedInstanceState)
    }

    private fun isKirin(): Boolean {
        val hardware = Build.HARDWARE.lowercase()
        val maker = Build.MANUFACTURER.lowercase()
        return hardware.startsWith("kirin") || hardware.startsWith("hi") || maker == "huawei" || maker == "honor"
    }
}
