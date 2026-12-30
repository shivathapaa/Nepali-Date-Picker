/*
 * Copyright © 2024 Shiva Thapa (@shivathapaa). All rights reserved.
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

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.focusable
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.input.InputMode
import androidx.compose.ui.input.key.Key
import androidx.compose.ui.input.key.KeyEventType
import androidx.compose.ui.input.key.key
import androidx.compose.ui.input.key.onKeyEvent
import androidx.compose.ui.input.key.type
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalInputModeManager
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.setProgress
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import dev.shivathapaa.nepalidatepickerkmp.annotations.ExperimentalNepaliDatePickerApi
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.CalendarViewAdapter
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliCalendarDefaults
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliCalendarModel
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDateConverter
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDatePickerColors
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.NepaliDatePickerDefaults
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.calendarViewAdapter
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.legiblyFadedColor
import dev.shivathapaa.nepalidatepickerkmp.calendar_model.rememberCalendarViewAdapter
import dev.shivathapaa.nepalidatepickerkmp.data.CalendarSystem
import dev.shivathapaa.nepalidatepickerkmp.data.CustomCalendar
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDateLocale
import dev.shivathapaa.nepalidatepickerkmp.data.NepaliDatePickerLang
import dev.shivathapaa.nepalidatepickerkmp.data.SimpleDate
import dev.shivathapaa.nepalidatepickerkmp.data.toSimpleDate
import kotlin.math.abs
import kotlin.math.roundToInt
import kotlin.math.sign

/**
 * A wheel / scroll date picker for Bikram Sambat dates - three snapping columns (Year, Month, Day).
 *
 * This is a lighter-weight alternative to the calendar-grid [NepaliDatePicker]: it is the pattern
 * users reach for when entering a birth date or a date far from today, and it is the native feel on
 * iOS. It also sidesteps the grid's heaviest paths - there is no ~1,500-item month pager and no
 * per-cell BS to AD conversion; each column is a bounded [LazyColumn] reading the day-count table
 * directly, so the day column always shows the correct 29 to 32 days for the chosen month.
 *
 * The composable is always in a selected state (a wheel cannot be "empty"); [onDateChange] fires
 * with the resolved [CustomCalendar] whenever the selection settles on a new date.
 *
 * The wheels can spin in either calendar. [onDateChange] always reports a Bikram Sambat
 * [CustomCalendar], whichever calendar is on the wheels, so switching keeps the same day selected.
 *
 * To a screen reader each column is one adjustable control, called Year, Month or Day in the
 * locale's language and read with its selected value, which it changes one value at a time. A column
 * holding the keyboard focus is outlined and follows the Up and Down keys.
 *
 * @param modifier the [Modifier] applied to the picker surface.
 * @param initialDate the Bikram Sambat [SimpleDate] shown centered on first composition. Defaults to today.
 * @param yearRange the selectable Bikram Sambat year range. A Gregorian wheel derives its own range
 *   from this so both calendars cover the same span of real days.
 * @param locale the [NepaliDateLocale] controlling language, month names, and digit script.
 * @param selectableDates consulted via [NepaliSelectableDates.isSelectableYear] to drop non-selectable
 *   years from the year wheel. Fine-grained per-day disabling is not expressed by a wheel by design.
 * @param colors the [NepaliDatePickerColors] used to theme the picker.
 * @param itemHeight the height of each wheel row.
 * @param visibleItemCount how many rows are visible at once; coerced to an odd number of at least 3.
 * @param shape the [Shape] of the wheel surface.
 * @param selectedTextStyle the [TextStyle] of the centered (selected) row.
 * @param unselectedTextStyle the [TextStyle] of the non-centered rows.
 * @param initialCalendarSystem the calendar the wheels start in.
 * @param showCalendarSystemToggle shows a `B.S.` / `A.D.` switch above the wheels. Unlike the grid
 *   pickers the wheel has no external state holder, so it owns the choice itself.
 * @param onDateChange invoked with the resolved Bikram Sambat [CustomCalendar] when the selected
 *   date changes.
 *
 * Example usage:
 * ```
 * NepaliWheelDatePicker(
 *     initialDate = NepaliDateConverter.todayNepaliSimpleDate,
 *     onDateChange = { selected -> /* ... */ }
 * )
 * ```
 *
 * @see NepaliDatePicker
 */
@ExperimentalNepaliDatePickerApi
@Composable
fun NepaliWheelDatePicker(
    modifier: Modifier = Modifier,
    initialDate: SimpleDate = NepaliDateConverter.todayNepaliSimpleDate,
    yearRange: IntRange = NepaliCalendarDefaults.NepaliYearRange,
    locale: NepaliDateLocale = NepaliDatePickerDefaults.DefaultLocale,
    selectableDates: NepaliSelectableDates = NepaliDatePickerDefaults.AllDates,
    colors: NepaliDatePickerColors = NepaliDatePickerDefaults.colors(),
    itemHeight: Dp = WheelItemHeight,
    visibleItemCount: Int = WheelVisibleCount,
    shape: Shape = RoundedCornerShape(WheelCornerRadius),
    selectedTextStyle: TextStyle = MaterialTheme.typography.titleMedium,
    unselectedTextStyle: TextStyle = MaterialTheme.typography.bodyLarge,
    initialCalendarSystem: CalendarSystem = CalendarSystem.BIKRAM_SAMBAT,
    showCalendarSystemToggle: Boolean = false,
    onDateChange: (CustomCalendar) -> Unit
) {
    val calendarModel = remember(locale) { NepaliCalendarModel(locale) }

    // Saved as the era rather than the ordinal so reordering the enum cannot silently restore the
    // wrong calendar.
    var calendarSystemEra by rememberSaveable { mutableIntStateOf(initialCalendarSystem.era) }
    val calendarSystem = CalendarSystem.fromEra(calendarSystemEra)
        ?: CalendarSystem.BIKRAM_SAMBAT
    val adapter = rememberCalendarViewAdapter(calendarSystem, calendarModel, yearRange)

    // Keep an odd count of at least 3 rows so a single center row is always well-defined.
    val visibleCount = visibleItemCount.coerceAtLeast(3).let { if (it % 2 == 0) it + 1 else it }

    // Year wheel entries - drop non-selectable years, but never present an empty wheel. In a
    // Gregorian wheel a year survives while either Bikram Sambat year it straddles is selectable.
    val yearList = remember(adapter, selectableDates) {
        adapter.yearRange
            .filter { year ->
                adapter.canonicalYearsIn(year).any { selectableDates.isSelectableYear(it) }
            }
            .ifEmpty { adapter.yearRange.toList() }
    }

    // The wheels spin in the displayed calendar; the date the caller gets is always Bikram Sambat.
    val initialDisplayedDate = remember(adapter, initialDate) {
        adapter.wheelPositionFor(initialDate, calendarModel)
    }

    var selectedYear by rememberSaveable {
        mutableIntStateOf(initialDisplayedDate.year.coerceIn(yearList.first(), yearList.last()))
    }
    var selectedMonth by rememberSaveable {
        mutableIntStateOf(initialDisplayedDate.month.coerceIn(1, MonthsInYear))
    }
    var selectedDay by rememberSaveable {
        mutableIntStateOf(initialDisplayedDate.dayOfMonth.coerceAtLeast(1))
    }

    val daysInMonth = remember(adapter, selectedYear, selectedMonth) {
        adapter.monthOf(selectedYear, selectedMonth).totalDaysInMonth
    }

    // A shorter month must not keep a stale higher day (e.g. leaving day 32 after switching months).
    LaunchedEffect(daysInMonth) {
        if (selectedDay > daysInMonth) selectedDay = daysInMonth
    }

    val clampedDay = selectedDay.coerceIn(1, daysInMonth)

    val columnWeights = rememberWheelColumnWeights(adapter, calendarModel, locale, selectedTextStyle)

    // Emit the resolved Bikram Sambat calendar whenever the settled selection changes. A Gregorian
    // day before the conversion anchor has no Bikram Sambat equivalent, so nothing is emitted.
    LaunchedEffect(adapter, selectedYear, selectedMonth, clampedDay) {
        adapter.canonicalDateAt(selectedYear, selectedMonth, clampedDay)?.let(onDateChange)
    }

    Surface(
        modifier = modifier,
        shape = shape,
        color = colors.containerColor
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            if (showCalendarSystemToggle) {
                NepaliCalendarSystemToggle(
                    calendarSystem = calendarSystem,
                    onCalendarSystemChange = { newSystem ->
                        // Re-anchor on the current selection so the switch keeps the same day. A
                        // Gregorian position before the conversion anchor has no Bikram Sambat date
                        // to carry over, so fall back to the start of the range rather than leaving
                        // the old calendar's numbers under the new calendar's labels.
                        val anchor = adapter
                            .canonicalDateAt(selectedYear, selectedMonth, clampedDay)
                            ?.toSimpleDate()
                            ?: SimpleDate(yearRange.first, 1, 1)
                        calendarSystemEra = newSystem.era

                        val moved = calendarViewAdapter(newSystem, calendarModel, yearRange)
                            .wheelPositionFor(anchor, calendarModel)
                        selectedYear = moved.year
                        selectedMonth = moved.month
                        selectedDay = moved.dayOfMonth
                    },
                    modifier = Modifier.padding(top = WheelTogglePadding),
                    language = locale.language,
                    colors = colors
                )
            }

            Box(contentAlignment = Alignment.Center) {
                // Center selection band drawn behind the wheels. A soft inset border defines the selected
                // row without full-width rules, which would overshoot the rounded band and read as clutter.
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = WheelBandHorizontalPadding)
                        .height(itemHeight)
                        .background(
                            color = colors.selectedDayContainerColor.copy(alpha = 0.18f),
                            shape = RoundedCornerShape(WheelBandCornerRadius)
                        )
                        .border(
                            width = 1.dp,
                            color = colors.dividerColor,
                            shape = RoundedCornerShape(WheelBandCornerRadius)
                        )
                )

                // A switch changes what every column holds and how many rows it has, so their
                // scroll state cannot be carried over; `key` rebuilds each one at the new index.
                // Reusing it lets a LazyColumn measure against content it no longer has.
                key(calendarSystem) {
                Row(
                    modifier = Modifier.padding(horizontal = WheelBandHorizontalPadding),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    WheelColumn(
                        name = WheelUnit.YEAR.nameIn(locale.language),
                        itemCount = yearList.size,
                        selectedIndex = yearList.indexOf(selectedYear).coerceAtLeast(0),
                        onSelectedIndexChange = { selectedYear = yearList[it] },
                        itemLabel = { index ->
                            calendarModel.localizeNumber(yearList[index].toString(), locale.language)
                        },
                        colors = colors,
                        itemHeight = itemHeight,
                        visibleCount = visibleCount,
                        selectedTextStyle = selectedTextStyle,
                        unselectedTextStyle = unselectedTextStyle,
                        modifier = Modifier.weight(columnWeights.year)
                    )
                    WheelColumn(
                        name = WheelUnit.MONTH.nameIn(locale.language),
                        itemCount = MonthsInYear,
                        selectedIndex = selectedMonth - 1,
                        onSelectedIndexChange = { selectedMonth = it + 1 },
                        itemLabel = { index ->
                            adapter.monthName(index + 1, locale.language, locale.monthName)
                        },
                        colors = colors,
                        itemHeight = itemHeight,
                        visibleCount = visibleCount,
                        selectedTextStyle = selectedTextStyle,
                        unselectedTextStyle = unselectedTextStyle,
                        modifier = Modifier.weight(columnWeights.month)
                    )
                    WheelColumn(
                        name = WheelUnit.DAY.nameIn(locale.language),
                        itemCount = daysInMonth,
                        selectedIndex = clampedDay - 1,
                        onSelectedIndexChange = { selectedDay = it + 1 },
                        itemLabel = { index ->
                            calendarModel.localizeNumber((index + 1).toString(), locale.language)
                        },
                        colors = colors,
                        itemHeight = itemHeight,
                        visibleCount = visibleCount,
                        selectedTextStyle = selectedTextStyle,
                        unselectedTextStyle = unselectedTextStyle,
                        modifier = Modifier.weight(columnWeights.day)
                    )
                }
                }
            }
        }
    }
}

/** What a wheel holds, and what a screen reader calls it. */
private enum class WheelUnit(private val english: String, private val nepali: String) {
    YEAR("Year", "वर्ष"),
    MONTH("Month", "महिना"),
    DAY("Day", "दिन");

    fun nameIn(language: NepaliDatePickerLang): String = when (language) {
        NepaliDatePickerLang.ENGLISH -> english
        NepaliDatePickerLang.NEPALI -> nepali
    }
}

/**
 * A single snapping wheel column. Reports the settled centered index and reflects external changes
 * (e.g. a day clamp) without fighting an in-progress drag.
 *
 * The centered item is derived from the scroll position rounded to the nearest item, which is
 * padding-independent and correct once [rememberSnapFlingBehavior] settles the fling.
 *
 * Assistive technology sees one control called [name] rather than a list of loose values.
 */
@Composable
private fun WheelColumn(
    name: String,
    itemCount: Int,
    selectedIndex: Int,
    onSelectedIndexChange: (Int) -> Unit,
    itemLabel: (Int) -> String,
    colors: NepaliDatePickerColors,
    selectedTextStyle: TextStyle,
    unselectedTextStyle: TextStyle,
    modifier: Modifier = Modifier,
    visibleCount: Int = WheelVisibleCount,
    itemHeight: Dp = WheelItemHeight
) {
    val lastIndex = (itemCount - 1).coerceAtLeast(0)
    val listState = rememberLazyListState(
        initialFirstVisibleItemIndex = selectedIndex.coerceIn(0, lastIndex)
    )
    val flingBehavior = rememberSnapFlingBehavior(lazyListState = listState)
    val halfItemPx = with(LocalDensity.current) { itemHeight.roundToPx() / 2 }

    val centeredIndex by remember(itemCount) {
        derivedStateOf {
            val first = listState.firstVisibleItemIndex
            val rounded = if (listState.firstVisibleItemScrollOffset > halfItemPx) first + 1 else first
            rounded.coerceIn(0, lastIndex)
        }
    }

    // Report the selection once the wheel settles (not on every intermediate frame of a fling).
    // The effect outlives many selections, so it compares against the latest one: a wheel scrolled
    // back to where it started reports that value again.
    val latestSelectedIndex by rememberUpdatedState(selectedIndex)
    val latestOnSelectedIndexChange by rememberUpdatedState(onSelectedIndexChange)
    LaunchedEffect(listState, itemCount) {
        snapshotFlow { listState.isScrollInProgress }.collect { scrolling ->
            if (!scrolling && centeredIndex != latestSelectedIndex) {
                latestOnSelectedIndexChange(centeredIndex)
            }
        }
    }

    // Reflect an externally driven selection change (e.g. day clamped after a month change).
    LaunchedEffect(selectedIndex) {
        if (!listState.isScrollInProgress && centeredIndex != selectedIndex) {
            listState.scrollToItem(selectedIndex.coerceIn(0, lastIndex))
        }
    }

    val background = colors.containerColor.compositeOver(MaterialTheme.colorScheme.surface)
    val unselectedColor = remember(colors.dayContentColor, background) {
        legiblyFadedColor(content = colors.dayContentColor, background = background)
    }

    val interactionSource = remember { MutableInteractionSource() }
    val isFocused by interactionSource.collectIsFocusedAsState()
    val isOutlined = isFocused && LocalInputModeManager.current.inputMode == InputMode.Keyboard

    LazyColumn(
        modifier = modifier
            .height(itemHeight * visibleCount)
            .then(
                if (isOutlined) {
                    Modifier.border(
                        width = WheelFocusBorderWidth,
                        color = colors.selectedDayContainerColor,
                        shape = RoundedCornerShape(WheelBandCornerRadius)
                    )
                } else {
                    Modifier
                }
            )
            .onKeyEvent { event ->
                val index = when (event.key) {
                    Key.DirectionDown -> selectedIndex + 1
                    Key.DirectionUp -> selectedIndex - 1
                    else -> selectedIndex
                }
                // At either end the key passes through, so it can move the focus on.
                val moves = event.type == KeyEventType.KeyDown &&
                    index != selectedIndex && index in 0..lastIndex
                if (moves) onSelectedIndexChange(index)
                moves
            }
            .focusable(interactionSource = interactionSource)
            .clearAndSetSemantics {
                contentDescription = name
                stateDescription = itemLabel(selectedIndex)
                progressBarRangeInfo = ProgressBarRangeInfo(
                    current = selectedIndex.toFloat(),
                    range = 0f..lastIndex.toFloat(),
                    steps = lastIndex
                )
                if (lastIndex > 0) {
                    setProgress { target ->
                        val index = wheelIndexFor(target, selectedIndex, lastIndex)
                        val moves = index != selectedIndex
                        if (moves) onSelectedIndexChange(index)
                        moves
                    }
                }
            },
        state = listState,
        flingBehavior = flingBehavior,
        contentPadding = PaddingValues(vertical = itemHeight * (visibleCount / 2)),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        items(count = itemCount, key = { it }) { index ->
            val selected = index == centeredIndex
            Box(
                modifier = Modifier.height(itemHeight).fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = itemLabel(index),
                    textAlign = TextAlign.Center,
                    maxLines = 1,
                    color = if (selected) colors.dayContentColor else unselectedColor,
                    style = if (selected) selectedTextStyle else unselectedTextStyle
                )
            }
        }
    }
}

/**
 * The index an assistive technology's request for [target] lands on.
 *
 * Platforms work out one swipe from the wheel's range on their own terms: with as many steps as the
 * wheel has moves, iOS asks for exactly the next value and Android and the web for a little less. A
 * request that falls short of the next value still moves to it, so every swipe is one value.
 */
private fun wheelIndexFor(target: Float, selectedIndex: Int, lastIndex: Int): Int {
    val distance = target - selectedIndex
    val moved = if (abs(distance) < 1f) sign(distance) else distance
    return (selectedIndex + moved).roundToInt().coerceIn(0, lastIndex)
}

/** The relative widths of the year, month, and day wheels. */
private data class WheelColumnWeights(val year: Float, val month: Float, val day: Float)

/**
 * Column weights proportional to the widest label each wheel can hold, measured in the selected
 * (largest) style.
 *
 * In these proportions every wheel gets at least the room its own longest label needs whenever the
 * picker is wide enough for all three, so a long month name such as "September" or "सेप्टेम्बर"
 * stays whole in whatever language, locale, and text style the caller asks for. Labels are drawn on
 * one line, so a wheel narrower than its label crops it.
 */
@Composable
private fun rememberWheelColumnWeights(
    adapter: CalendarViewAdapter,
    calendarModel: NepaliCalendarModel,
    locale: NepaliDateLocale,
    style: TextStyle
): WheelColumnWeights {
    val textMeasurer = rememberTextMeasurer()
    val gutter = with(LocalDensity.current) { WheelColumnGutter.toPx() }

    return remember(adapter, calendarModel, locale, style, textMeasurer, gutter) {
        fun widthOf(label: String): Float =
            textMeasurer.measure(label, style, softWrap = false, maxLines = 1).size.width.toFloat()

        // The widest digit scaled by a wheel's digit count is never narrower than a label on it,
        // which bounds the year wheel at ten measurements whatever its range covers.
        val widestDigit = (0..9)
            .maxOf { widthOf(calendarModel.localizeNumber(it.toString(), locale.language)) }
        val widestMonth = (1..MonthsInYear)
            .maxOf { widthOf(adapter.monthName(it, locale.language, locale.monthName)) }

        WheelColumnWeights(
            year = widestDigit * YearDigitCount + gutter,
            month = widestMonth + gutter,
            day = widestDigit * DayDigitCount + gutter
        )
    }
}

/**
 * The Bikram Sambat date the wheels are on, or `null` when that position has none: a Gregorian day
 * before the conversion anchor, or a day the table does not cover.
 */
private fun CalendarViewAdapter.canonicalDateAt(
    year: Int,
    month: Int,
    dayOfMonth: Int
): CustomCalendar? =
    calendarOf(SimpleDate(year, month, dayOfMonth))?.let { toCanonical(it) }

/**
 * Where the wheels should sit to show [canonicalDate] in this adapter's calendar.
 *
 * Falls back to the first of whatever month the date lands in when the date itself cannot be shown
 * there, so the wheels never rest on a position this calendar has no number for.
 */
private fun CalendarViewAdapter.wheelPositionFor(
    canonicalDate: SimpleDate,
    calendarModel: NepaliCalendarModel
): SimpleDate {
    val month = monthContaining(canonicalDate)
    val displayed = runCatching { calendarModel.getNepaliCalendar(canonicalDate) }
        .getOrNull()
        ?.let { fromCanonical(it) }
        ?.takeIf { it.year == month.year && it.month == month.month }
    return SimpleDate(
        year = month.year,
        month = month.month,
        dayOfMonth = displayed?.dayOfMonth ?: 1
    )
}

private val WheelItemHeight: Dp = 44.dp
private val WheelTogglePadding: Dp = 12.dp
private val WheelColumnGutter: Dp = 12.dp
private const val MonthsInYear: Int = 12
private const val YearDigitCount: Int = 4
private const val DayDigitCount: Int = 2
private const val WheelVisibleCount: Int = 5
private val WheelCornerRadius: Dp = 20.dp
private val WheelBandCornerRadius: Dp = 12.dp
private val WheelBandHorizontalPadding: Dp = 16.dp
private val WheelFocusBorderWidth: Dp = 2.dp
