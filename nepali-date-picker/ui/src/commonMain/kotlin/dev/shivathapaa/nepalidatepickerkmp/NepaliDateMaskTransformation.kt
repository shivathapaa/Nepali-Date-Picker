/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *  http://mozilla.org/MPL/2.0/
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package dev.shivathapaa.nepalidatepickerkmp

import androidx.compose.foundation.text.input.OutputTransformation
import androidx.compose.foundation.text.input.TextFieldBuffer
import androidx.compose.foundation.text.input.delete
import androidx.compose.foundation.text.input.insert
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDateConverter.localizeDigits
import dev.shivathapaa.nepalidatepickerkmp.data.DigitScript
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateFormatter.Pattern

/**
 * Output transformation that shows a date field's raw digits (`20820214`) with [pattern]'s
 * delimiters and in [digitScript] (`2082/02/14` or `२०८२/०२/१४`).
 *
 * A delimiter appears as soon as the group before it is complete, so `2082` shows as `2082/`.
 * Digits past the pattern's eight are not shown. Only the display changes: the field's state keeps
 * the ASCII digits, so the caret, the selection and the reported date all work on the digits alone.
 *
 * Shared between [NepaliDateTextField] / [NepaliDateField] and the typed field of the pickers'
 * input mode, so both surfaces mask the same way.
 */
internal class NepaliDateMaskTransformation(
    private val pattern: Pattern,
    private val digitScript: DigitScript,
) : OutputTransformation {

    /** Digit count before the first delimiter: the year's, or the day's in a day-first pattern. */
    private val firstGroupEnd: Int = if (pattern.yearFirst) YearDigits else DayOrMonthDigits

    /** Digit count before the second delimiter: the month always sits in the middle. */
    private val secondGroupEnd: Int = firstGroupEnd + DayOrMonthDigits

    private val delimiter: String = pattern.delimiter.toString()

    override fun TextFieldBuffer.transformOutput() {
        if (length > pattern.digitCount) delete(pattern.digitCount, length)
        for (index in length - 1 downTo 0) {
            val digit = charAt(index).toString()
            val localized = digit.localizeDigits(digitScript)
            if (localized != digit) replace(index, index + 1, localized)
        }
        // The second delimiter goes in first, so the first one's position is still a digit count.
        val digits = length
        if (digits >= secondGroupEnd) insert(secondGroupEnd, delimiter)
        if (digits >= firstGroupEnd) insert(firstGroupEnd, delimiter)
    }
}

private const val YearDigits = 4
private const val DayOrMonthDigits = 2
