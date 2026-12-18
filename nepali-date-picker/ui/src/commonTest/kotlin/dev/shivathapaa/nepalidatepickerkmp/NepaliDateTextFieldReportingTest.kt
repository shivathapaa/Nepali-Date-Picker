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

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.assertIsFocused
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.performImeAction
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTextReplacement
import androidx.compose.ui.test.requestFocus
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.input.ImeAction
import dev.shivathapaa.nepalidatepickerkmp.data.CustomCalendar
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

private val EnglishLocale = NepaliDateLocale(language = NepaliDatePickerLang.ENGLISH)

/** What [NepaliDateTextField] reports to its caller, and what it leaves alone. */
class NepaliDateTextFieldReportingTest {

    @Test
    fun anIncompleteDateIsReportedAsNoDate() = runComposeUiTest {
        var reported: SimpleDate? = SimpleDate(2000, 1, 1)
        var calls = 0
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = { reported = it; calls++ },
                locale = EnglishLocale
            )
        }

        dateField().performTextInput("2082")

        runOnIdle {
            assertTrue(calls > 0)
            assertNull(reported)
        }
    }

    @Test
    fun aYearOutsideTheRangeIsReportedAsNoDate() = runComposeUiTest {
        var reported: SimpleDate? = SimpleDate(2000, 1, 1)
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = { reported = it },
                yearRange = 2080..2085,
                locale = EnglishLocale
            )
        }

        dateField().performTextInput("20900101")

        runOnIdle { assertNull(reported) }
    }

    @Test
    fun aDateTheCallerDisallowsIsReportedAsNoDate() = runComposeUiTest {
        var reported: SimpleDate? = SimpleDate(2000, 1, 1)
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = { reported = it },
                selectableDates = object : NepaliSelectableDates {
                    override fun isSelectableDate(customCalendar: CustomCalendar) = false
                },
                locale = EnglishLocale
            )
        }

        dateField().performTextInput("20820214")

        runOnIdle { assertNull(reported) }
    }

    @Test
    fun anInitialValueIsShownWithoutBeingReportedBack() = runComposeUiTest {
        var calls = 0
        setContent {
            NepaliDateTextField(
                value = SimpleDate(2082, 2, 14),
                onValueChange = { calls++ },
                locale = EnglishLocale
            )
        }

        assertEquals("2082/02/14", dateField().shownText())
        runOnIdle { assertEquals(0, calls) }
    }

    @Test
    fun aValueSetByTheCallerRewritesTheFieldWithoutBeingReportedBack() = runComposeUiTest {
        var value by mutableStateOf<SimpleDate?>(null)
        var calls = 0
        setContent {
            NepaliDateTextField(value = value, onValueChange = { calls++ }, locale = EnglishLocale)
        }

        runOnIdle { value = SimpleDate(2082, 2, 14) }

        assertEquals("20820214", dateField().typedDigits())
        assertEquals("2082/02/14", dateField().shownText())
        runOnIdle { assertEquals(0, calls) }
    }

    @Test
    fun deletingADigitFromACompleteDateKeepsTheOthers() = runComposeUiTest {
        setContent {
            var value by remember { mutableStateOf<SimpleDate?>(SimpleDate(2082, 2, 14)) }
            NepaliDateTextField(value = value, onValueChange = { value = it }, locale = EnglishLocale)
        }

        dateField().performTextReplacement("2082021")

        assertEquals("2082021", dateField().typedDigits())
    }

    @Test
    fun aCallerClearingACompleteDateEmptiesTheField() = runComposeUiTest {
        var value by mutableStateOf<SimpleDate?>(SimpleDate(2082, 2, 14))
        setContent {
            NepaliDateTextField(value = value, onValueChange = {}, locale = EnglishLocale)
        }

        runOnIdle { value = null }

        assertEquals("", dateField().typedDigits())
    }

    @Test
    fun aDateSetByTheCallerReplacesAnIncompleteEntry() = runComposeUiTest {
        var value by mutableStateOf<SimpleDate?>(null)
        setContent {
            NepaliDateTextField(value = value, onValueChange = { value = it }, locale = EnglishLocale)
        }
        dateField().performTextInput("2082")

        runOnIdle { value = SimpleDate(2083, 6, 1) }

        assertEquals("20830601", dateField().typedDigits())
    }

    @Test
    fun theCallersImeActionRuns() = runComposeUiTest {
        var done = false
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = {},
                locale = EnglishLocale,
                keyboardActions = KeyboardActions(onDone = { done = true })
            )
        }

        dateField().requestFocus()
        dateField().performImeAction()

        runOnIdle { assertTrue(done) }
    }

    @Test
    fun withoutAnActionOfItsOwnImeNextMovesFocusOn() = runComposeUiTest {
        setContent {
            Column {
                NepaliDateTextField(
                    value = null,
                    onValueChange = {},
                    locale = EnglishLocale,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next)
                )
                NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale)
            }
        }
        val fields = onAllNodes(hasSetTextAction())

        fields[0].requestFocus()
        fields[0].performImeAction()

        fields[1].assertIsFocused()
    }

    @Test
    fun anActionCanStillRunTheDefaultOne() = runComposeUiTest {
        var ran = false
        setContent {
            Column {
                NepaliDateTextField(
                    value = null,
                    onValueChange = {},
                    locale = EnglishLocale,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next),
                    keyboardActions = KeyboardActions(onNext = {
                        ran = true
                        defaultKeyboardAction(ImeAction.Next)
                    })
                )
                NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale)
            }
        }
        val fields = onAllNodes(hasSetTextAction())

        fields[0].requestFocus()
        fields[0].performImeAction()

        runOnIdle { assertTrue(ran) }
        fields[1].assertIsFocused()
    }
}
