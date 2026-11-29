package com.kingdomplatform.awaken_camera

import org.junit.Assume.assumeTrue
import org.junit.Test
import java.io.ByteArrayOutputStream
import java.io.File

/**
 * Muxes a real H.264 elementary stream (SPS/PPS only before the first IDR, like the
 * A12 encoder) into TS files for an ffmpeg mid-stream-cut check. Skipped unless
 * H264_IN and TS_OUT_DIR are set. Writes with-paramsets.ts and without-paramsets.ts.
 */
class TsFixtureTest {
    @Test
    fun muxFixture() {
        val input = System.getenv("H264_IN")
        val outDir = System.getenv("TS_OUT_DIR")
        assumeTrue(input != null && outDir != null)
        val es = File(input!!).readBytes()

        // Split into access units: non-VCL NALs attach to the next slice.
        val aus = ArrayList<Pair<ByteArray, Boolean>>()
        var pending = ByteArrayOutputStream()
        for ((s, e) in ParamSets.nalUnits(es)) {
            val type = es[s].toInt() and 0x1F
            if (type == 9) continue // drop the encoder's own AUDs; ParamSets adds one
            pending.write(byteArrayOf(0, 0, 0, 1))
            pending.write(es, s, e - s)
            if (type == 1 || type == 5) {
                aus.add(pending.toByteArray() to (type == 5))
                pending = ByteArrayOutputStream()
            }
        }

        for (fixed in listOf(true, false)) {
            val muxer = TsMuxer()
            val params = ParamSets()
            val out = ByteArrayOutputStream()
            aus.forEachIndexed { i, (au, key) ->
                val data = if (fixed) params.accessUnit(au, key) else byteArrayOf(0, 0, 0, 1, 0x09, 0xF0.toByte()) + au
                muxer.writeVideo(out, data, 90_000L + i * 3_000L, key)
            }
            File(outDir!!, if (fixed) "with-paramsets.ts" else "without-paramsets.ts").writeBytes(out.toByteArray())
        }
    }
}
