package com.kingdomplatform.awaken_camera

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ParamSetsTest {
    private val sps = byteArrayOf(0, 0, 0, 1, 0x67, 0x42, 0x00, 0x1F)
    private val pps = byteArrayOf(0, 0, 0, 1, 0x68, 0xCE.toByte(), 0x3C, 0x80.toByte())
    private val idr = byteArrayOf(0, 0, 0, 1, 0x65, 0x11, 0x22, 0x33)
    private val pSlice = byteArrayOf(0, 0, 0, 1, 0x41, 0x44, 0x55)

    private fun types(au: ByteArray) = ParamSets.nalUnits(au).map { (s, _) -> au[s].toInt() and 0x1F }

    @Test
    fun `every IDR gets SPS and PPS from the codec config`() {
        val p = ParamSets()
        p.setConfig(sps + pps)
        repeat(3) {
            assertEquals(listOf(9, 7, 8, 5), types(p.accessUnit(idr, keyframe = true)))
            assertEquals(listOf(9, 1), types(p.accessUnit(pSlice, keyframe = false)))
        }
    }

    @Test
    fun `in-band parameter sets are remembered for later IDRs that lack them`() {
        val p = ParamSets()
        assertEquals(listOf(9, 7, 8, 5), types(p.accessUnit(sps + pps + idr, keyframe = true)))
        assertEquals(listOf(9, 7, 8, 5), types(p.accessUnit(idr, keyframe = true)))
    }

    @Test
    fun `in-band parameter sets are not duplicated`() {
        val p = ParamSets()
        p.setConfig(sps + pps)
        assertEquals(listOf(9, 7, 8, 5), types(p.accessUnit(sps + pps + idr, keyframe = true)))
    }

    @Test
    fun `nal unit boundaries are exact`() {
        val au = sps + pps + idr
        val units = ParamSets.nalUnits(au)
        assertEquals(3, units.size)
        assertTrue(units.all { (s, e) -> e - s == 4 || e - s == 3 })
    }
}
