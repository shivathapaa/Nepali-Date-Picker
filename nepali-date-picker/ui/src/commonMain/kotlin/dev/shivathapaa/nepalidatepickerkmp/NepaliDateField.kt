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

import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.input.TextFieldLineLimits
import androidx.compose.foundation.text.input.TextFieldState
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LocalTextStyle
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.TextFieldColors
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.window.DialogProperties
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.CalendarViewAdapter
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliCalendarDefaults
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliCalendarModel
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDateConverter
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDatePickerDefaults
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDayDecorator
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.rememberCalendarViewAdapter
import dev.shivathapaa.nepalidatepickerkmp.data.CalendarSystem
import dev.shivathapaa.nepalidatepickerkmp.data.CustomCalendar
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateFormatter.Pattern
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import dev.shivathapaa.nepalidatepickerkmp.data.toSimpleDate
import dev.shivathapaa.nepalidatepickerkmp.icons.NepaliIcons

/**
 * Standalone outlined text field that edits a Nepali (Bikram Sambat) [SimpleDate].
 *
 * The field accepts both Latin (`2082/02/14`) and Devanagari (`२०८२/०२/१४`) digit
 * input regardless of [locale]; output digit script always follows
 * [NepaliDateLocale.resolvedDigitScript]. Users type digits only - separators are
 * drawn over the input as it is typed, so the underlying state holds 8 ASCII digits.
 *
 * Validation pipeline (runs after every edit to the typed digits):
 *   1. Length < 8 digits → emit `null`, [isError] stays as the caller passed it.
 *   2. Length == 8 → parse with [dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateFormatter]. Parse failure → emit `null`
 *      with a non-empty error surfaced to the caller via the supplied [isError].
 *   3. Year outside [yearRange] → emit `null`, error surfaced.
 *   4. `selectableDates.isSelectableYear` or `isSelectableDate` rejects → emit `null`, error surfaced.
 *   5. All checks pass → emit the [SimpleDate]; no error.
 *
 * The composable does NOT paint its own error indicator - pass [isError] to control
 * the field's error state; consult the `onValueChange` callback for the resolved
 * [SimpleDate]?. When the caller wants to display per-rule error messages, wire
 * [supportingText] yourself based on the surface API exposed by your form layer.
 *
 * @param value externally-controlled selection. `null` means "no date". A new value rewrites the
 *   field, except that `null` leaves typed digits that do not form a valid date in place, so a
 *   caller that stores every reported value keeps a half-typed date.
 * @param onValueChange invoked after every edit to the typed digits, including paste, undo and
 *   redo, with the parsed-and-validated [SimpleDate]?. `null` indicates "input is incomplete or
 *   invalid".
 * @param dateFormat input/display pattern. See [Pattern] for the supported set.
 * @param yearRange BS year range the field will accept. Out-of-range parses emit null.
 * @param selectableDates predicate that further restricts which dates the field accepts.
 * @param locale localization for output digits + label conventions. Digit script in
 *   [locale] only affects display - input is always tolerant of both Latin and Devanagari.
 * @param textStyle the [TextStyle] applied to the input text.
 * @param prefix optional content shown before the input, inside the field.
 * @param suffix optional content shown after the input, inside the field.
 * @param shape the [Shape] of the field's outline.
 * @param interactionSource the [MutableInteractionSource] for observing interactions, or null to create one.
 * @param calendarSystem the calendar the user types in. [value] and [onValueChange] stay Bikram
 *   Sambat either way, so switching this changes only what is typed and shown, never the date.
 *   With [CalendarSystem.GREGORIAN], [yearRange] is read as the Bikram Sambat span to cover and the
 *   field accepts the English years matching it.
 *
 * @see NepaliDateField for a combo that pairs this field with a picker dialog.
 */
@Composable
fun NepaliDateTextField(
    value: SimpleDate?,
    onValueChange: (SimpleDate?) -> Unit,
    modifier: Modifier = Modifier,
    dateFormat: Pattern = Pattern.YYYY_SLASH_MM_SLASH_DD,
    yearRange: IntRange = NepaliCalendarDefaults.NepaliYearRange,
    selectableDates: NepaliSelectableDates = NepaliDatePickerDefaults.AllDates,
    locale: NepaliDateLocale = NepaliDatePickerDefaults.DefaultLocale,
    label: @Composable (() -> Unit)? = null,
    placeholder: @Composable (() -> Unit)? = { androidx.compose.material3.Text(dateFormat.literal) },
    supportingText: @Composable (() -> Unit)? = null,
    leadingIcon: @Composable (() -> Unit)? = null,
    trailingIcon: @Composable (() -> Unit)? = null,
    isError: Boolean = false,
    enabled: Boolean = true,
    readOnly: Boolean = false,
    keyboardOptions: KeyboardOptions = KeyboardOptions(
        autoCorrectEnabled = false,
        keyboardType = KeyboardType.Number,
        imeAction = ImeAction.Done
    ),
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    textStyle: TextStyle = LocalTextStyle.current,
    prefix: (@Composable () -> Unit)? = null,
    suffix: (@Composable () -> Unit)? = null,
    shape: Shape = OutlinedTextFieldDefaults.shape,
    interactionSource: MutableInteractionSource? = null,
    colors: TextFieldColors = OutlinedTextFieldDefaults.colors(),
    calendarSystem: CalendarSystem = CalendarSystem.BIKRAM_SAMBAT,
) {
    val onValueChangeUpdated by rememberUpdatedState(onValueChange)
    val selectableDatesUpdated by rememberUpdatedState(selectableDates)

    val calendarModel = remember(locale) { NepaliCalendarModel(locale) }
    val adapter = rememberCalendarViewAdapter(calendarSystem, calendarModel, yearRange)

    // The caller's value is always Bikram Sambat; the field writes it in whichever calendar it types.
    val displayedDigits = remember(value, adapter, dateFormat) {
        value.toDisplayedDate(adapter)?.toDigitString(dateFormat) ?: ""
    }

    val textState = rememberSaveable(saver = TextFieldState.Saver) {
        TextFieldState(initialText = displayedDigits, initialSelection = TextRange.Zero)
    }
    val edits = remember(textState) { NepaliDateFieldEdits(textState) }

    // External value change (e.g. dialog confirmed) syncs into local state, unless the typed digits
    // already stand for that value: a caller storing the null an incomplete entry reports keeps
    // the digits typed so far.
    LaunchedEffect(displayedDigits) {
        val typed = textState.text.toString()
        if (typed != displayedDigits &&
            resolveTypedDate(typed, dateFormat, adapter, selectableDatesUpdated) != value
        ) {
            edits.write(displayedDigits)
        }
    }

    LaunchedEffect(edits, adapter, dateFormat) {
        edits.collect { digits ->
            onValueChangeUpdated(
                resolveTypedDate(digits, dateFormat, adapter, selectableDatesUpdated)
            )
        }
    }

    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current

    OutlinedTextField(
        state = textState,
        modifier = modifier,
        enabled = enabled,
        readOnly = readOnly,
        textStyle = textStyle,
        label = if (label != null) {
            { label() }
        } else {
            null
        },
        placeholder = placeholder,
        leadingIcon = leadingIcon,
        trailingIcon = trailingIcon,
        prefix = prefix,
        suffix = suffix,
        supportingText = supportingText,
        isError = isError,
        inputTransformation = remember(dateFormat) {
            NepaliDateDigitsInputTransformation(maxDigits = dateFormat.digitCount)
        },
        outputTransformation = remember(dateFormat, locale) {
            NepaliDateMaskTransformation(dateFormat, locale.resolvedDigitScript)
        },
        keyboardOptions = keyboardOptions,
        onKeyboardAction = remember(keyboardActions, keyboardOptions, focusManager, keyboardController) {
            keyboardActions.toKeyboardActionHandler(
                imeAction = keyboardOptions.imeAction,
                focusManager = focusManager,
                keyboardController = keyboardController
            )
        },
        lineLimits = TextFieldLineLimits.SingleLine,
        shape = shape,
        interactionSource = interactionSource,
        colors = colors,
    )
}

/**
 * Material3-style date field - [NepaliDateTextField] with a trailing calendar icon
 * that opens [NepaliDatePickerDialog].
 *
 * Same params as [NepaliDateTextField]. The picker dialog respects [yearRange],
 * [selectableDates], and [locale] so the two surfaces stay in sync.
 *
 * When the user confirms a date in the dialog, [onValueChange] fires once with the
 * picked [SimpleDate]. Dismiss does not change [value].
 *
 * [calendarSystem] sets the calendar both the field and the dialog open in, and
 * [showCalendarSystemToggle] lets the user change it from inside the dialog.
 * [showAdjacentMonthDays] fills the dialog grid's empty cells with the neighbouring months' days.
 */
@Composable
fun NepaliDateField(
    value: SimpleDate?,
    onValueChange: (SimpleDate?) -> Unit,
    modifier: Modifier = Modifier,
    dateFormat: Pattern = Pattern.YYYY_SLASH_MM_SLASH_DD,
    yearRange: IntRange = NepaliCalendarDefaults.NepaliYearRange,
    selectableDates: NepaliSelectableDates = NepaliDatePickerDefaults.AllDates,
    locale: NepaliDateLocale = NepaliDatePickerDefaults.DefaultLocale,
    label: @Composable (() -> Unit)? = null,
    placeholder: @Composable (() -> Unit)? = { androidx.compose.material3.Text(dateFormat.literal) },
    supportingText: @Composable (() -> Unit)? = null,
    leadingIcon: @Composable (() -> Unit)? = null,
    isError: Boolean = false,
    enabled: Boolean = true,
    readOnly: Boolean = false,
    keyboardOptions: KeyboardOptions = KeyboardOptions(
        autoCorrectEnabled = false,
        keyboardType = KeyboardType.Number,
        imeAction = ImeAction.Done
    ),
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    textStyle: TextStyle = LocalTextStyle.current,
    prefix: (@Composable () -> Unit)? = null,
    suffix: (@Composable () -> Unit)? = null,
    shape: Shape = OutlinedTextFieldDefaults.shape,
    interactionSource: MutableInteractionSource? = null,
    colors: TextFieldColors = OutlinedTextFieldDefaults.colors(),
    dialogProperties: DialogProperties = DialogProperties(),
    confirmButtonText: String = locale.language.okText,
    dismissButtonText: String = locale.language.cancelText,
    calendarSystem: CalendarSystem = CalendarSystem.BIKRAM_SAMBAT,
    showCalendarSystemToggle: Boolean = false,
    showAdjacentMonthDays: Boolean = false,
    dayDecorator: NepaliDayDecorator? = null,
) {
    var showDialog by rememberSaveable { mutableStateOf(false) }
    val onValueChangeUpdated by rememberUpdatedState(onValueChange)

    Box {
        NepaliDateTextField(
            value = value,
            onValueChange = onValueChangeUpdated,
            modifier = modifier,
            dateFormat = dateFormat,
            yearRange = yearRange,
            selectableDates = selectableDates,
            locale = locale,
            label = label,
            placeholder = placeholder,
            supportingText = supportingText,
            leadingIcon = leadingIcon,
            trailingIcon = {
                IconButton(onClick = { if (enabled && !readOnly) showDialog = true }) {
                    Icon(
                        imageVector = NepaliIcons.DateRange,
                        contentDescription = locale.language.selectDateText
                    )
                }
            },
            isError = isError,
            enabled = enabled,
            readOnly = readOnly,
            keyboardOptions = keyboardOptions,
            keyboardActions = keyboardActions,
            textStyle = textStyle,
            prefix = prefix,
            suffix = suffix,
            shape = shape,
            interactionSource = interactionSource,
            colors = colors,
            calendarSystem = calendarSystem,
        )
    }

    if (showDialog) {
        // rememberNepaliDatePickerState throws when the initial date is outside yearRange or is not a
        // real calendar date (for example day 32 in a 31-day month), so opening the dialog from such a
        // value would crash. Seed it only when the value is in range and round-trips cleanly.
        val safeInitialDate = remember(value, yearRange) {
            value?.takeIf {
                it.year in yearRange && runCatching {
                    NepaliDateConverter.getNepaliCalendar(it.year, it.month, it.dayOfMonth)
                }.isSuccess
            }
        }
        val pickerState = rememberNepaliDatePickerState(
            initialSelectedDate = safeInitialDate,
            yearRange = yearRange,
            nepaliSelectableDates = selectableDates,
            locale = locale,
            initialCalendarSystem = calendarSystem,
        )
        NepaliDatePickerDialog(
            onDismissRequest = { showDialog = false },
            confirmButton = {
                NepaliDatePickerDefaults.DialogButton(
                    text = confirmButtonText,
                    onButtonClick = {
                        showDialog = false
                        val picked = pickerState.selectedDate?.toSimpleDate()
                        if (picked != null) onValueChangeUpdated(picked)
                    }
                )
            },
            dismissButton = {
                NepaliDatePickerDefaults.DialogButton(
                    text = dismissButtonText,
                    onButtonClick = { showDialog = false }
                )
            },
            properties = dialogProperties,
        ) {
            NepaliDatePicker(
                state = pickerState,
                showCalendarSystemToggle = showCalendarSystemToggle,
                showAdjacentMonthDays = showAdjacentMonthDays,
                dayDecorator = dayDecorator
            )
        }
    }
}

// internals

/**
 * The Bikram Sambat date that [digits] spell in [dateFormat], typed in [adapter]'s calendar.
 *
 * `null` while the digits are incomplete, do not form a month 1..12 and day 1..32, fall outside
 * the adapter's year range, are not a real day in its calendar, or are rejected by
 * [selectableDates].
 */
private fun resolveTypedDate(
    digits: String,
    dateFormat: Pattern,
    adapter: CalendarViewAdapter,
    selectableDates: NepaliSelectableDates,
): SimpleDate? {
    // 8 ASCII digits in pattern order go straight to SimpleDate, without round-tripping through
    // NepaliDateFormatter.parse, which would re-validate the same envelope rules.
    val parsed = parseDigits(digits, dateFormat) ?: return null
    if (parsed.year !in adapter.yearRange) return null
    // Resolve to the canonical Bikram Sambat date: that is both what selectableDates judges and
    // what the caller receives, whichever calendar was typed.
    val canonicalCalendar: CustomCalendar =
        adapter.calendarOf(parsed)?.let(adapter::toCanonical) ?: return null
    if (!selectableDates.isSelectableYear(canonicalCalendar.year) ||
        !selectableDates.isSelectableDate(canonicalCalendar)
    ) {
        return null
    }
    return canonicalCalendar.toSimpleDate()
}

/**
 * Parse 8 ASCII digits in [pattern]'s field order into a [SimpleDate]. Envelope-only
 * validation - month 1..12 / day 1..32. Returns `null` for partial input or bad digits.
 * Tighter "real" totalDaysInMonth check is the caller's job, usually via the
 * subsequent `NepaliCalendarModel.getNepaliCalendar` + `NepaliSelectableDates`.
 */
private fun parseDigits(raw: String, pattern: Pattern): SimpleDate? {
    if (raw.length != pattern.digitCount) return null
    val (yyyy, mm, dd) = if (pattern.yearFirst) {
        Triple(raw.substring(0, 4), raw.substring(4, 6), raw.substring(6, 8))
    } else {
        Triple(raw.substring(4, 8), raw.substring(2, 4), raw.substring(0, 2))
    }
    val year = yyyy.toIntOrNull() ?: return null
    val month = mm.toIntOrNull() ?: return null
    val day = dd.toIntOrNull() ?: return null
    if (month !in 1..12 || day !in 1..32) return null
    return SimpleDate(year, month, day)
}

private fun SimpleDate.toDigitString(pattern: Pattern): String {
    val yyyy = year.toString().padStart(4, '0')
    val mm = month.toString().padStart(2, '0')
    val dd = dayOfMonth.toString().padStart(2, '0')
    return if (pattern.yearFirst) "$yyyy$mm$dd" else "$dd$mm$yyyy"
}

/**
 * A Bikram Sambat value rewritten in [adapter]'s calendar, for display.
 *
 * A Bikram Sambat adapter returns the value untouched rather than round-tripping it through the
 * converter, so a value that is not a real date still shows the digits the caller set.
 */
private fun SimpleDate?.toDisplayedDate(adapter: CalendarViewAdapter): SimpleDate? = when {
    this == null -> null
    adapter.calendarSystem == CalendarSystem.BIKRAM_SAMBAT -> this
    else -> runCatching { NepaliDateConverter.getNepaliCalendar(year, month, dayOfMonth) }
        .getOrNull()
        ?.let(adapter::fromCanonical)
        ?.toSimpleDate()
}
