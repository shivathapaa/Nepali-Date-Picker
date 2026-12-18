/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *  http://mozilla.org/MPL/2.0/
 */

@file:OptIn(ExperimentalNepaliDatePickerApi::class)

package dev.shivathapaa.nepalidatepickerkmp

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toArgb
import dev.shivathapaa.nepalidatepickerkmp.annotations.ExperimentalNepaliDatePickerApi
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.MinimumTextContrast
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDayDecoration
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.adjacentMonthContentColor
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.contrastRatio
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.resolveDayVisuals
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

/**
 * A neighbouring month's day reads as context, but its number still has to meet text contrast,
 * because the cell stays clickable. These pin the fade to the colors around it, in light and dark
 * themes, and spell out which cell states keep their own colors instead.
 */
class NepaliAdjacentDayColorTest {

    // Material 3 baseline onSurface and surfaceContainerHigh, light and dark.
    private val lightContent = Color(0xFF1D1B20)
    private val lightSurface = Color(0xFFECE6F0)
    private val darkContent = Color(0xFFE6E0E9)
    private val darkSurface = Color(0xFF2B2930)

    private val holiday = Color(0xFFB3261E)
    private val festival = Color(0xFFF9DEDC)

    /** Just above the minimum, which shows the fade went as far as the contrast allows. */
    private val justLegible = MinimumTextContrast + 0.1f

    @Test
    fun lightTheme_fadesTheNumberButKeepsTextContrast() {
        val muted = adjacentMonthContentColor(lightContent, lightSurface)

        assertTrue(contrastRatio(muted, lightSurface) >= MinimumTextContrast)
        assertTrue(contrastRatio(muted, lightSurface) < justLegible)
        assertTrue(muted.luminance() > lightContent.luminance(), "the number should read faded")
        assertEquals(1f, muted.alpha)
    }

    @Test
    fun darkTheme_fadesTheNumberButKeepsTextContrast() {
        val muted = adjacentMonthContentColor(darkContent, darkSurface)

        assertTrue(contrastRatio(muted, darkSurface) >= MinimumTextContrast)
        assertTrue(contrastRatio(muted, darkSurface) < justLegible)
        assertTrue(muted.luminance() < darkContent.luminance(), "the number should read faded")
    }

    @Test
    fun aColorAlreadyShortOfContrast_staysAtFullStrength() {
        val faint = Color(0xFF9E9E9E)

        assertEquals(faint.toArgb(), adjacentMonthContentColor(faint, Color.White).toArgb())
    }

    @Test
    fun adjacentDay_dropsTheDecorationsColorsButKeepsItsDots() {
        val visuals = resolveAdjacent(
            decoration = NepaliDayDecoration(
                contentColor = holiday,
                containerColor = festival,
                indicators = listOf(holiday)
            )
        )

        assertEquals(Color.Transparent, visuals.containerColor)
        assertNotEquals(holiday, visuals.contentColor)
        assertTrue(contrastRatio(visuals.contentColor, lightSurface) >= MinimumTextContrast)
        assertEquals(listOf(holiday), visuals.indicators)
    }

    @Test
    fun selectedAdjacentDay_keepsTheSelectedColors() {
        assertEquals(lightContent, resolveAdjacent(isSelected = true).contentColor)
    }

    @Test
    fun adjacentDayInsideARange_keepsTheRangeColors() {
        assertEquals(lightContent, resolveAdjacent(isInRange = true).contentColor)
    }

    @Test
    fun disabledAdjacentDay_keepsTheDisabledColors() {
        assertEquals(lightContent, resolveAdjacent(isEnabled = false).contentColor)
    }

    private fun resolveAdjacent(
        decoration: NepaliDayDecoration? = null,
        isSelected: Boolean = false,
        isInRange: Boolean = false,
        isEnabled: Boolean = true
    ) = resolveDayVisuals(
        decoration = decoration,
        themeContainerColor = Color.Transparent,
        themeContentColor = lightContent,
        selectedIndicatorColor = lightContent,
        inRangeIndicatorColor = lightContent,
        isSelected = isSelected,
        isInRange = isInRange,
        isEnabled = isEnabled,
        isAdjacentMonth = true,
        backgroundColor = lightSurface
    )
}
