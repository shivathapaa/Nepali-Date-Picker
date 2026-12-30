/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *  http://mozilla.org/MPL/2.0/
 */

@file:OptIn(ExperimentalTestApi::class, ExperimentalNepaliDatePickerApi::class)

package dev.shivathapaa.nepalidatepickerkmp

import androidx.compose.runtime.Composable
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.v2.runComposeUiTest
import dev.shivathapaa.nepalidatepickerkmp.annotations.ExperimentalNepaliDatePickerApi
import dev.shivathapaa.nepalidatepickerkmp.data.CalendarSystem
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import kotlin.test.Test
import kotlin.test.assertTrue

/**
 * Voice control finds a control by the words on it, so a description has to hold the text the control
 * shows, side by side and in the order it is drawn.
 */
class ShownTextInDescriptionTest {

    /** Thirty days and the switch's two halves, which every month tested here shows at least. */
    private val fewestDescribedControls = 32

    /** The words of [text] between single spaces, so one run of words can be looked for in another. */
    private fun wordsOf(text: String): String {
        val spaced = text.map { char ->
            val isPartOfAWord = char.isLetterOrDigit() ||
                char.category == CharCategory.NON_SPACING_MARK ||
                char.category == CharCategory.COMBINING_SPACING_MARK
            if (isPartOfAWord) char else ' '
        }.joinToString("")
        return spaced.split(' ').filter { it.isNotEmpty() }.joinToString(" ", " ", " ")
    }

    private fun assertDescriptionsHoldTheShownText(content: @Composable () -> Unit) =
        runComposeUiTest {
            setContent { content() }

            val described = SemanticsMatcher.keyIsDefined(SemanticsProperties.ContentDescription)
            val showsText = SemanticsMatcher.keyIsDefined(SemanticsProperties.Text)
            val controls = onAllNodes(hasClickAction() and described and showsText)
                .fetchSemanticsNodes()

            assertTrue(controls.size >= fewestDescribedControls, "only ${controls.size} controls")
            for (control in controls) {
                val shown = control.config[SemanticsProperties.Text].joinToString(" ") { it.text }
                val description = control.config[SemanticsProperties.ContentDescription].joinToString()
                assertTrue(
                    wordsOf(shown) in wordsOf(description),
                    "\"$shown\" is not together in \"$description\""
                )
            }
        }

    @Test
    fun everyControlOfADualDatePicker_isDescribedByWhatItShows() {
        for (calendarSystem in CalendarSystem.entries) {
            for (language in NepaliDatePickerLang.entries) {
                for (secondaryLanguage in NepaliDatePickerLang.entries) {
                    assertDescriptionsHoldTheShownText {
                        NepaliDatePicker(
                            state = rememberNepaliDatePickerState(
                                initialDisplayedMonth = CalendarTestMonth,
                                locale = NepaliDateLocale(language = language),
                                initialCalendarSystem = calendarSystem
                            ),
                            secondaryDateLocale = NepaliDateLocale(language = secondaryLanguage),
                            showAdjacentMonthDays = true,
                            showCalendarSystemToggle = true
                        )
                    }
                }
            }
        }
    }

    @Test
    fun everyControlOfTheCalendar_isDescribedByWhatItShows() {
        for (language in NepaliDatePickerLang.entries) {
            assertDescriptionsHoldTheShownText {
                NepaliCalendar(
                    state = rememberNepaliCalendarState(
                        initialDisplayedMonth = CalendarTestMonth,
                        locale = NepaliDateLocale(language = language)
                    ),
                    showCalendarSystemToggle = true
                )
            }
        }
    }
}
