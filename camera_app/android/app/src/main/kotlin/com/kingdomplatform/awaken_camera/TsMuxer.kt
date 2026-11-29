package com.kingdomplatform.awaken_camera

import java.io.ByteArrayOutputStream

/**
 * Minimal MPEG-TS muxer: PAT, PMT, H.264 (stream_type 0x1B) and ADTS AAC (0x0F),
 * PCR on the video PID. Enough for FFmpeg/GStreamer tsdemux to consume a live feed.
 */
class TsMuxer {
    companion object {
        const val PMT_PID = 0x1000
        const val VIDEO_PID = 0x100
        const val AUDIO_PID = 0x101
        private const val PSI_EVERY_N_VIDEO_FRAMES = 15
    }

    private val continuity = IntArray(0x2000)
    private var videoFramesSincePsi = Int.MAX_VALUE
    private var lastVideoPts = -1L
    private var lastAudioPts = -1L

    /** One H.264 access unit (Annex B). PTS in 90 kHz. Returns the PTS actually written. */
    fun writeVideo(out: ByteArrayOutputStream, accessUnit: ByteArray, pts90: Long, keyframe: Boolean): Long {
        if (keyframe || videoFramesSincePsi >= PSI_EVERY_N_VIDEO_FRAMES) {
            writePsi(out)
            videoFramesSincePsi = 0
        }
        videoFramesSincePsi++
        // Encoders occasionally repeat or step back a timestamp (seen once in 72s on the
        // A12); decoders and tsdemux reject non-increasing PTS/DTS, so nudge it forward.
        val pts = monotonic(pts90, lastVideoPts)
        lastVideoPts = pts
        val pcr = maxOf(0L, pts - 9000) // 100 ms behind PTS
        writePes(out, VIDEO_PID, 0xE0, accessUnit, pts, pcr, keyframe, unbounded = true)
        return pts
    }

    /** One AAC frame already wrapped in an ADTS header. PTS in 90 kHz. Returns the PTS written. */
    fun writeAudio(out: ByteArrayOutputStream, adtsFrame: ByteArray, pts90: Long): Long {
        val pts = monotonic(pts90, lastAudioPts)
        lastAudioPts = pts
        writePes(out, AUDIO_PID, 0xC0, adtsFrame, pts, null, randomAccess = false, unbounded = false)
        return pts
    }

    /**
     * Forgets the last timestamps. Call on every Start: each streaming session restarts its
     * clock near zero, and the old session's high-water mark would otherwise pin every new
     * frame to last+1 until the clock caught up (seen on the A12 after Stop -> Start).
     */
    fun resetTimestamps() {
        lastVideoPts = -1L
        lastAudioPts = -1L
        videoFramesSincePsi = Int.MAX_VALUE
    }

    private fun monotonic(pts: Long, last: Long): Long = if (last >= 0 && pts <= last) last + 1 else pts

    private fun writePsi(out: ByteArrayOutputStream) {
        // PAT: program 1 -> PMT_PID
        val pat = byteArrayOf(
            0x00, // table_id
            0xB0.toByte(), 0x0D, // section_syntax=1, length=13
            0x00, 0x01, // transport_stream_id
            0xC1.toByte(), 0x00, 0x00, // version 0, current, section 0/0
            0x00, 0x01, // program_number 1
            (0xE0 or (PMT_PID shr 8)).toByte(), (PMT_PID and 0xFF).toByte(),
        )
        writeSection(out, 0x0000, pat)
        // PMT: PCR on video; video H.264, audio ADTS AAC
        val pmt = byteArrayOf(
            0x02,
            0xB0.toByte(), 0x17, // length 23
            0x00, 0x01, // program_number
            0xC1.toByte(), 0x00, 0x00,
            (0xE0 or (VIDEO_PID shr 8)).toByte(), (VIDEO_PID and 0xFF).toByte(), // PCR PID
            0xF0.toByte(), 0x00, // program_info_length 0
            0x1B, (0xE0 or (VIDEO_PID shr 8)).toByte(), (VIDEO_PID and 0xFF).toByte(), 0xF0.toByte(), 0x00,
            0x0F, (0xE0 or (AUDIO_PID shr 8)).toByte(), (AUDIO_PID and 0xFF).toByte(), 0xF0.toByte(), 0x00,
        )
        writeSection(out, PMT_PID, pmt)
    }

    private fun writeSection(out: ByteArrayOutputStream, pid: Int, section: ByteArray) {
        val crc = crc32Mpeg2(section)
        val packet = ByteArray(188) { 0xFF.toByte() }
        packet[0] = 0x47
        packet[1] = (0x40 or (pid shr 8 and 0x1F)).toByte()
        packet[2] = (pid and 0xFF).toByte()
        packet[3] = (0x10 or nextContinuity(pid)).toByte()
        packet[4] = 0x00 // pointer_field
        System.arraycopy(section, 0, packet, 5, section.size)
        val c = 5 + section.size
        packet[c] = (crc ushr 24).toByte()
        packet[c + 1] = (crc ushr 16).toByte()
        packet[c + 2] = (crc ushr 8).toByte()
        packet[c + 3] = crc.toByte()
        out.write(packet)
    }

    private fun writePes(
        out: ByteArrayOutputStream,
        pid: Int,
        streamId: Int,
        payload: ByteArray,
        pts90: Long,
        pcr90: Long?,
        randomAccess: Boolean,
        unbounded: Boolean,
    ) {
        val header = ByteArray(14)
        header[0] = 0; header[1] = 0; header[2] = 1
        header[3] = streamId.toByte()
        val pesLength = if (unbounded) 0 else payload.size + 8
        header[4] = (pesLength shr 8).toByte()
        header[5] = pesLength.toByte()
        header[6] = 0x80.toByte() // marker bits
        header[7] = 0x80.toByte() // PTS only
        header[8] = 5
        writePts(header, 9, pts90)
        val data = header + payload

        var pos = 0
        var first = true
        while (pos < data.size) {
            val packet = ByteArray(188) { 0xFF.toByte() }
            packet[0] = 0x47
            packet[1] = ((if (first) 0x40 else 0) or (pid shr 8 and 0x1F)).toByte()
            packet[2] = (pid and 0xFF).toByte()

            // Adaptation field body (flags + optional PCR), before stuffing.
            var af: ByteArray? = null
            if (first && (pcr90 != null || randomAccess)) {
                val flags = (if (randomAccess) 0x40 else 0) or (if (pcr90 != null) 0x10 else 0)
                af = if (pcr90 != null) byteArrayOf(flags.toByte()) + pcrBytes(pcr90) else byteArrayOf(flags.toByte())
            }
            val remaining = data.size - pos
            var space = 184 - (if (af != null) 1 + af.size else 0)
            if (remaining < space) {
                val stuffing = space - remaining
                af = when {
                    af != null -> af + ByteArray(stuffing) { 0xFF.toByte() }
                    stuffing == 1 -> ByteArray(0) // adaptation_field_length = 0
                    else -> byteArrayOf(0x00) + ByteArray(stuffing - 2) { 0xFF.toByte() }
                }
                space = remaining
            }
            val hasAf = af != null
            packet[3] = ((if (hasAf) 0x30 else 0x10) or nextContinuity(pid)).toByte()
            var offset = 4
            if (hasAf) {
                packet[offset++] = af!!.size.toByte()
                System.arraycopy(af, 0, packet, offset, af.size)
                offset += af.size
            }
            System.arraycopy(data, pos, packet, offset, space)
            pos += space
            first = false
            out.write(packet)
        }
    }

    private fun nextContinuity(pid: Int): Int {
        val c = continuity[pid]
        continuity[pid] = (c + 1) and 0x0F
        return c
    }

    private fun writePts(buf: ByteArray, at: Int, pts: Long) {
        buf[at] = (0x21 or ((pts shr 29).toInt() and 0x0E)).toByte()
        buf[at + 1] = (pts shr 22).toByte()
        buf[at + 2] = (((pts shr 14).toInt() and 0xFE) or 0x01).toByte()
        buf[at + 3] = (pts shr 7).toByte()
        buf[at + 4] = (((pts shl 1).toInt() and 0xFE) or 0x01).toByte()
    }

    private fun pcrBytes(pcr90: Long): ByteArray {
        val base = pcr90 and 0x1FFFFFFFFL
        return byteArrayOf(
            (base shr 25).toByte(),
            (base shr 17).toByte(),
            (base shr 9).toByte(),
            (base shr 1).toByte(),
            (((base and 1L) shl 7).toInt() or 0x7E).toByte(),
            0x00,
        )
    }

    private fun crc32Mpeg2(data: ByteArray): Int {
        var crc = -1
        for (b in data) {
            crc = crc xor ((b.toInt() and 0xFF) shl 24)
            repeat(8) {
                crc = if (crc and 0x80000000.toInt() != 0) (crc shl 1) xor 0x04C11DB7 else crc shl 1
            }
        }
        return crc
    }
}
