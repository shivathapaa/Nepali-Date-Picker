/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *  http://mozilla.org/MPL/2.0/
 */

@file:OptIn(ExperimentalTestApi::class)

package dev.shivathapaa.nepalidatepickerkmp

import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.compose.ui.test.v2.runComposeUiTest
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import dev.shivathapaa.nepalidatepickerkmp.data.toSimpleDate
import kotlin.test.Test
import kotlin.test.assertEquals

private val EnglishLocale = NepaliDateLocale(language = NepaliDatePickerLang.ENGLISH)
private val NepaliLocale = NepaliDateLocale(language = NepaliDatePickerLang.NEPALI)

/** The typed field a [NepaliDatePicker] shows in [DisplayMode.Input]. */
class NepaliDateInputModeTest {

    @Test
    fun theSelectedDateIsShownWithDelimiters() = runComposeUiTest {
        setContent {
            NepaliDatePicker(
                state = rememberNepaliDatePickerState(
                    initialSelectedDate = SimpleDate(2083, 6, 1),
                    initialDisplayMode = DisplayMode.Input,
                    locale = EnglishLocale
                )
            )
        }

        assertEquals("20830601", dateField().typedDigits())
        assertEquals("2083/06/01", dateField().shownText())
    }

    @Test
    fun aNepaliPickerShowsDevanagariDigits() = runComposeUiTest {
        setContent {
            NepaliDatePicker(
                state = rememberNepaliDatePickerState(
                    initialSelectedDate = SimpleDate(2083, 6, 1),
                    initialDisplayMode = DisplayMode.Input,
                    locale = NepaliLocale
                )
            )
        }

        assertEquals("२०८३/०६/०१", dateField().shownText())
        assertEquals("20830601", dateField().typedDigits())
    }

    @Test
    fun typingACompleteDateSelectsIt() = runComposeUiTest {
        lateinit var state: NepaliDatePickerState
        setContent {
            state = rememberNepaliDatePickerState(
                initialDisplayMode = DisplayMode.Input,
                locale = EnglishLocale
            )
            NepaliDatePicker(state = state)
        }

        dateField().performTextInput("20830601")

        assertEquals("2083/06/01", dateField().shownText())
        runOnIdle { assertEquals(SimpleDate(2083, 6, 1), state.selectedDate?.toSimpleDate()) }
    }

    @Test
    fun anEditCarryingANonDigitIsRejectedWhole() = runComposeUiTest {
        setContent {
            NepaliDatePicker(
                state = rememberNepaliDatePickerState(
                    initialDisplayMode = DisplayMode.Input,
                    locale = EnglishLocale
                )
            )
        }

        dateField().performTextInput("2083")
        dateField().performTextInput("0/")

        assertEquals("2083", dateField().typedDigits())
    }

    @Test
    fun pastedTextWithDelimitersIsRejected() = runComposeUiTest {
        setContent {
            NepaliDatePicker(
                state = rememberNepaliDatePickerState(
                    initialDisplayMode = DisplayMode.Input,
                    locale = EnglishLocale
                )
            )
        }

        dateField().performTextReplacement("2083/06/01")

        assertEquals("", dateField().typedDigits())
    }

    @Test
    fun aNinthDigitIsRejected() = runComposeUiTest {
        setContent {
            NepaliDatePicker(
                state = rememberNepaliDatePickerState(
                    initialDisplayMode = DisplayMode.Input,
                    locale = EnglishLocale
                )
            )
        }

        dateField().performTextInput("20830601")
        dateField().performTextInput("9")

        assertEquals("20830601", dateField().typedDigits())
    }
}
