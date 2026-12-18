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

import androidx.compose.ui.input.key.Key
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.test.withKeyDown
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertNull

/** Desktop binds undo to Command on macOS and to Control everywhere else. */
private val UndoModifier: Key =
    if (System.getProperty("os.name").orEmpty().startsWith("Mac")) Key.MetaLeft else Key.CtrlLeft

/** Undo on a hardware keyboard, which edits the field without going through its input filter. */
class NepaliDateTextFieldUndoTest {

    @Test
    fun undoingTheLastDigitReportsTheDateAsIncomplete() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliDateTextField(
                value = null,
                onValueChange = { reported = it },
                locale = NepaliDateLocale(language = NepaliDatePickerLang.ENGLISH)
            )
        }
        dateField().performTextInput("20820214")
        runOnIdle { assertEquals(SimpleDate(2082, 2, 14), reported) }

        dateField().performKeyInput { withKeyDown(UndoModifier) { pressKey(Key.Z) } }

        assertNotEquals("20820214", dateField().typedDigits())
        runOnIdle { assertNull(reported) }
    }
}
