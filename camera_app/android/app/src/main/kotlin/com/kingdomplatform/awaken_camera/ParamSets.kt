package com.kingdomplatform.awaken_camera

import java.io.ByteArrayOutputStream

/**
 * Keeps the latest H.264 SPS/PPS and puts them in front of every IDR, so the mixer
 * can start decoding (or recover) at any keyframe. Encoders differ: some deliver them
 * once as a CODEC_CONFIG buffer, some in-band in the first IDR only.
 */
class ParamSets {
    private var config: ByteArray? = null

    /** A CODEC_CONFIG buffer from MediaCodec (Annex B SPS + PPS). */
    fun setConfig(bytes: ByteArray) {
        config = bytes
    }

    fun clear() {
        config = null
    }

    /**
     * Returns the access unit as it should be sent: an access unit delimiter, then
     * SPS/PPS when [keyframe] and they aren't already in-band, then [frame].
     */
    fun accessUnit(frame: ByteArray, keyframe: Boolean): ByteArray {
        val out = ByteArrayOutputStream(frame.size + 128)
        out.write(AUD)
        if (keyframe) {
            val types = nalTypes(frame)
            if (SPS in types && PPS in types) {
                // In-band: remember them for later IDRs that might arrive without.
                if (config == null) config = extract(frame, setOf(SPS, PPS))
            } else {
                config?.let { out.write(it) }
            }
        }
        out.write(frame)
        return out.toByteArray()
    }

    companion object {
        const val SPS = 7
        const val PPS = 8
        private val AUD = byteArrayOf(0, 0, 0, 1, 0x09, 0xF0.toByte())

        /** NAL unit types present in an Annex B buffer. */
        fun nalTypes(buf: ByteArray): Set<Int> = nalUnits(buf).map { (start, _) -> buf[start].toInt() and 0x1F }.toSet()

        /** (payloadStart, payloadEnd) of each NAL unit, start codes excluded. */
        fun nalUnits(buf: ByteArray): List<Pair<Int, Int>> {
            val starts = ArrayList<Int>()
            var i = 0
            while (i + 2 < buf.size) {
                if (buf[i].toInt() == 0 && buf[i + 1].toInt() == 0 && buf[i + 2].toInt() == 1) {
                    starts.add(i + 3)
                    i += 3
                } else {
                    i++
                }
            }
            return starts.mapIndexed { n, s ->
                var end = if (n + 1 < starts.size) starts[n + 1] - 3 else buf.size
                // A 4-byte start code leaves one extra zero before the next unit.
                if (n + 1 < starts.size && end > s && buf[end - 1].toInt() == 0) end--
                s to end
            }
        }

        private fun extract(buf: ByteArray, types: Set<Int>): ByteArray {
            val out = ByteArrayOutputStream()
            for ((s, e) in nalUnits(buf)) {
                if ((buf[s].toInt() and 0x1F) in types) {
                    out.write(byteArrayOf(0, 0, 0, 1))
                    out.write(buf, s, e - s)
                }
            }
            return out.toByteArray()
        }
    }
}
