package com.kingdomplatform.awaken_camera

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.ByteArrayOutputStream

class TsMuxerTest {
    /** PTS of every PES start for [pid] in a TS byte stream. */
    private fun ptsList(ts: ByteArray, pid: Int): List<Long> {
        val out = ArrayList<Long>()
        var i = 0
        while (i + 188 <= ts.size) {
            assertEquals(0x47, ts[i].toInt() and 0xFF)
            val p = ((ts[i + 1].toInt() and 0x1F) shl 8) or (ts[i + 2].toInt() and 0xFF)
            val start = ts[i + 1].toInt() and 0x40 != 0
            if (p == pid && start) {
                val afc = (ts[i + 3].toInt() shr 4) and 3
                var o = i + 4
                if (afc == 3) o += 1 + (ts[o].toInt() and 0xFF)
                val b = { k: Int -> (ts[o + 9 + k].toLong() and 0xFF) }
                val pts = ((b(0) shr 1) and 0x07 shl 30) or (b(1) shl 22) or ((b(2) shr 1) shl 15) or (b(3) shl 7) or (b(4) shr 1)
                out.add(pts)
            }
            i += 188
        }
        return out
    }

    @Test
    fun `video and audio PTS never go backwards or repeat`() {
        val m = TsMuxer()
        val out = ByteArrayOutputStream()
        val frame = ByteArray(500) { 1 }
        for (pts in longArrayOf(90_000, 93_000, 93_000, 92_000, 99_000)) m.writeVideo(out, frame, pts, keyframe = pts == 90_000L)
        for (pts in longArrayOf(90_000, 90_000, 91_920)) m.writeAudio(out, frame, pts)
        val video = ptsList(out.toByteArray(), TsMuxer.VIDEO_PID)
        val audio = ptsList(out.toByteArray(), TsMuxer.AUDIO_PID)
        assertEquals(listOf(90_000L, 93_000L, 93_001L, 93_002L, 99_000L), video)
        assertEquals(listOf(90_000L, 90_001L, 91_920L), audio)
    }

    @Test
    fun `a keyframe is preceded by PAT and PMT`() {
        val m = TsMuxer()
        val out = ByteArrayOutputStream()
        m.writeVideo(out, ByteArray(100), 90_000, keyframe = false)
        val before = out.size()
        m.writeVideo(out, ByteArray(100), 93_000, keyframe = true)
        val ts = out.toByteArray()
        val pidAt = { off: Int -> ((ts[off + 1].toInt() and 0x1F) shl 8) or (ts[off + 2].toInt() and 0xFF) }
        assertEquals(0x0000, pidAt(before))
        assertEquals(TsMuxer.PMT_PID, pidAt(before + 188))
        assertTrue(ts.size % 188 == 0)
    }
}
