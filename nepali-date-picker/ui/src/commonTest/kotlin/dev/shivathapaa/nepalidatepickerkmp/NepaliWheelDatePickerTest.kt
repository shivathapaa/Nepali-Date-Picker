/*
 * Copyright © 2024 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *  http://mozilla.org/MPL/2.0/
 */

@file:OptIn(ExperimentalTestApi::class, ExperimentalNepaliDatePickerApi::class)

package dev.shivathapaa.nepalidatepickerkmp

import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.assert
import androidx.compose.ui.test.hasStateDescription
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performKeyInput
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.pressKey
import androidx.compose.ui.test.requestFocus
import androidx.compose.ui.test.v2.runComposeUiTest
import androidx.compose.ui.unit.dp
import dev.shivathapaa.nepalidatepickerkmp.annotations.ExperimentalNepaliDatePickerApi
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import dev.shivathapaa.nepalidatepickerkmp.data.toSimpleDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse

private val English = NepaliDateLocale(language = NepaliDatePickerLang.ENGLISH)

/** Asoj comes after Bhadra and Shrawan before it, and its fifteenth is well clear of either end. */
private val InitialDate = SimpleDate(2081, 5, 15)

/** The row height the wheels are drawn with in these tests. */
private val RowHeight = 40.dp

/** How far a screen reader's swipe asks a control to move, which each platform works out itself. */
private enum class Swipe(val distanceOver: (ProgressBarRangeInfo) -> Float) {
    IOS({ (it.range.endInclusive - it.range.start) / it.steps }),
    ANDROID_AND_WEB({ (it.range.endInclusive - it.range.start) / (it.steps + 1) })
}

/** What the wheels say to assistive technology, and that every way of moving them reports the date. */
class NepaliWheelDatePickerTest {

    private fun SemanticsNodeInteraction.swipe(swipe: Swipe, forward: Boolean): Boolean {
        val range = fetchSemanticsNode().config[SemanticsProperties.ProgressBarRangeInfo]
        val distance = swipe.distanceOver(range)
        var moved = false
        performSemanticsAction(SemanticsActions.SetProgress) { setProgress ->
            moved = setProgress(range.current + if (forward) distance else -distance)
        }
        return moved
    }

    @Test
    fun eachWheel_isOneControlWithItsNameAndValue() = runComposeUiTest {
        setContent {
            NepaliWheelDatePicker(initialDate = InitialDate, locale = English, onDateChange = {})
        }

        onNodeWithContentDescription("Year").assert(hasStateDescription("2081"))
        onNodeWithContentDescription("Month").assert(hasStateDescription("Bhadra"))
        onNodeWithContentDescription("Day").assert(hasStateDescription("15"))
        // The values around the selected one are part of the control, not text of their own.
        onNodeWithText("2082").assertDoesNotExist()
    }

    @Test
    fun theWheels_areReadInTheLocalesLanguage() = runComposeUiTest {
        setContent {
            NepaliWheelDatePicker(
                initialDate = InitialDate,
                locale = NepaliDateLocale(language = NepaliDatePickerLang.NEPALI),
                onDateChange = {}
            )
        }

        onNodeWithContentDescription("वर्ष").assert(hasStateDescription("२०८१"))
        onNodeWithContentDescription("महिना").assert(hasStateDescription("भदौ"))
        onNodeWithContentDescription("दिन").assert(hasStateDescription("१५"))
    }

    @Test
    fun aScreenReaderSwipe_movesOneValueOnEveryPlatform() {
        for (years in listOf(2081..2082, 2080..2082, 1970..2100)) {
            for (swipe in Swipe.entries) {
                runComposeUiTest {
                    val reported = mutableListOf<Int>()
                    setContent {
                        NepaliWheelDatePicker(
                            initialDate = InitialDate,
                            yearRange = years,
                            locale = English,
                            onDateChange = { reported += it.year }
                        )
                    }
                    val year = onNodeWithContentDescription("Year")

                    year.swipe(swipe, forward = true)
                    waitForIdle()
                    year.assert(hasStateDescription("2082"))
                    year.swipe(swipe, forward = false)
                    waitForIdle()
                    year.assert(hasStateDescription("2081"))

                    assertEquals(listOf(2081, 2082, 2081), reported, "$swipe over $years")
                }
            }
        }
    }

    @Test
    fun aSwipePastTheLastValue_isRefused() = runComposeUiTest {
        setContent {
            NepaliWheelDatePicker(
                initialDate = SimpleDate(2081, 12, 15),
                locale = English,
                onDateChange = {}
            )
        }

        val month = onNodeWithContentDescription("Month")
        assertFalse(month.swipe(Swipe.ANDROID_AND_WEB, forward = true))
        month.assert(hasStateDescription("Chaitra"))
    }

    @Test
    fun theUpAndDownKeys_moveTheFocusedWheel() = runComposeUiTest {
        var reported: SimpleDate? = null
        setContent {
            NepaliWheelDatePicker(
                initialDate = InitialDate,
                locale = English,
                onDateChange = { reported = it.toSimpleDate() }
            )
        }

        val month = onNodeWithContentDescription("Month")
        month.requestFocus()
        month.performKeyInput { pressKey(Key.DirectionDown) }
        month.assert(hasStateDescription("Asoj"))
        runOnIdle { assertEquals(SimpleDate(2081, 6, 15), reported) }

        month.performKeyInput { pressKey(Key.DirectionUp) }
        month.assert(hasStateDescription("Bhadra"))
        onNodeWithContentDescription("Year").assert(hasStateDescription("2081"))
        runOnIdle { assertEquals(InitialDate, reported) }
    }

    @Test
    fun aWheelScrolledAwayAndBack_reportsWhereItEndsUp() = runComposeUiTest {
        val reported = mutableListOf<Int>()
        setContent {
            NepaliWheelDatePicker(
                initialDate = InitialDate,
                locale = English,
                itemHeight = RowHeight,
                onDateChange = { reported += it.year }
            )
        }

        fun drag(rows: Int) {
            onNodeWithContentDescription("Year").performTouchInput {
                val direction = if (rows > 0) -1f else 1f
                down(center)
                moveBy(Offset(0f, viewConfiguration.touchSlop * direction))
                repeat(DragSteps) {
                    moveBy(Offset(0f, -RowHeight.toPx() * rows / DragSteps), delayMillis = 100)
                }
                // Held still before letting go, so the wheel settles where it is instead of flinging.
                advanceEventTime(500)
                up()
            }
            waitForIdle()
        }

        waitForIdle()
        drag(rows = 2)
        drag(rows = -2)

        assertEquals(listOf(2081, 2083, 2081), reported)
        onNodeWithContentDescription("Year").assert(hasStateDescription("2081"))
    }

    private companion object {
        const val DragSteps = 10
    }
}
