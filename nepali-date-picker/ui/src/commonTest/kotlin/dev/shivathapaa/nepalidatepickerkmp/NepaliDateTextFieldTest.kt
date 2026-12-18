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
import androidx.compose.ui.test.performTextInputSelection
import androidx.compose.ui.test.performTextReplacement
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.text.TextRange
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateFormatter.Pattern
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import kotlin.test.Test
import kotlin.test.assertEquals

private val EnglishLocale = NepaliDateLocale(language = NepaliDatePickerLang.ENGLISH)
private val NepaliLocale = NepaliDateLocale(language = NepaliDatePickerLang.NEPALI)

/** How [NepaliDateTextField] turns keystrokes into the digits it holds and the mask it shows. */
class NepaliDateTextFieldTest {

    @Test
    fun typedDigitsAreShownWithThePatternsDelimiters() = runComposeUiTest {
        setContent { NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale) }

        dateField().performTextInput("20820214")

        assertEquals("20820214", dateField().typedDigits())
        assertEquals("2082/02/14", dateField().shownText())
    }

    @Test
    fun aDelimiterAppearsAsSoonAsItsGroupIsComplete() = runComposeUiTest {
        setContent { NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale) }

        dateField().performTextInput("2082")
        assertEquals("2082/", dateField().shownText())

        dateField().performTextInput("02")
        assertEquals("2082/02/", dateField().shownText())
    }

    @Test
    fun aDayFirstPatternPlacesItsDelimitersAfterTheDayAndTheMonth() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = { reported = it },
                dateFormat = Pattern.DD_DASH_MM_DASH_YYYY,
                locale = EnglishLocale
            )
        }

        dateField().performTextInput("14022082")

        assertEquals("14-02-2082", dateField().shownText())
        runOnIdle { assertEquals(SimpleDate(2082, 2, 14), reported) }
    }

    @Test
    fun aNepaliLocaleShowsDevanagariDigitsOverLatinOnes() = runComposeUiTest {
        setContent { NepaliDateTextField(value = null, onValueChange = {}, locale = NepaliLocale) }

        dateField().performTextInput("20820214")

        assertEquals("२०८२/०२/१४", dateField().shownText())
        assertEquals("20820214", dateField().typedDigits())
    }

    @Test
    fun devanagariDigitsAreAcceptedAndHeldAsLatinOnes() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliDateTextField(value = null, onValueChange = { reported = it }, locale = EnglishLocale)
        }

        dateField().performTextInput("२०८२०२१४")

        assertEquals("20820214", dateField().typedDigits())
        assertEquals("2082/02/14", dateField().shownText())
        runOnIdle { assertEquals(SimpleDate(2082, 2, 14), reported) }
    }

    @Test
    fun pastedTextKeepsOnlyItsDigits() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliDateTextField(value = null, onValueChange = { reported = it }, locale = EnglishLocale)
        }

        dateField().performTextReplacement("2082/02/14")

        assertEquals("20820214", dateField().typedDigits())
        runOnIdle { assertEquals(SimpleDate(2082, 2, 14), reported) }
    }

    @Test
    fun digitsBeyondTheDateAreDropped() = runComposeUiTest {
        setContent { NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale) }

        dateField().performTextInput("2082021499")

        assertEquals("20820214", dateField().typedDigits())
        assertEquals("2082/02/14", dateField().shownText())
    }

    @Test
    fun charactersThatAreNotDigitsAreIgnored() = runComposeUiTest {
        setContent { NepaliDateTextField(value = null, onValueChange = {}, locale = EnglishLocale) }

        dateField().performTextInput("20a8b2")

        assertEquals("2082", dateField().typedDigits())
    }

    @Test
    fun aDigitLandsWhereTheCaretWasPlaced() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliDateTextField(value = null, onValueChange = { reported = it }, locale = EnglishLocale)
        }

        dateField().performTextInput("2082214")
        dateField().performTextInputSelection(TextRange(4))
        dateField().performTextInput("0")

        assertEquals("20820214", dateField().typedDigits())
        assertEquals("2082/02/14", dateField().shownText())
        runOnIdle { assertEquals(SimpleDate(2082, 2, 14), reported) }
    }
}
