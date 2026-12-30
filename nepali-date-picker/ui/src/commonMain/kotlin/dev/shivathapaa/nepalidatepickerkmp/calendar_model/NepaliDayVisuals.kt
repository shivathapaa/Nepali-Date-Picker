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

package dev.shivathapaa.nepalidatepickerkmp.calendar_model

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.isSpecified
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.takeOrElse
import androidx.compose.ui.unit.dp
import androidx.compose.ui.util.fastForEach
import dev.shivathapaa.nepalidatepickerkmp.AdjacentMonthDayAlpha
import kotlin.math.max
import kotlin.math.min

/** Diameter of one indicator dot. */
internal val DayIndicatorSize = 4.dp

/** Gap between two indicator dots. */
internal val DayIndicatorSpacing = 2.dp

/** Distance from the dots to the edge of the day cell they sit against. */
internal val DayIndicatorPadding = 4.dp

/** Dots drawn on a cell that holds one day number. */
internal const val MaxDayIndicators = 3

/**
 * Dots drawn on a dual-date cell, where the second calendar's number already takes the bottom-end
 * corner and the dots move to the bottom-start one.
 */
internal const val MaxDualDateDayIndicators = 2

/** WCAG 2 minimum contrast for text, which a neighbouring month's day number still meets. */
internal const val MinimumTextContrast = 4.5f

/** The flare WCAG 2 adds to both luminances before taking their ratio. */
private const val ContrastLuminanceFlare = 0.05f

/** Halvings the fade search makes, which settles the opacity to well under a hundredth. */
private const val ContrastSearchSteps = 12

/** The colors one day cell is finally drawn in, after the theme and a decoration are reconciled. */
@Immutable
internal data class NepaliDayVisuals(
    val containerColor: Color,
    val contentColor: Color,
    val indicators: List<Color>
)

/**
 * Reconciles [decoration] with the colors the theme already resolved for the cell.
 *
 * Selection wins: on a selected day and on a day inside a selected range the theme's container and
 * content colors are kept, and the indicators are repainted in [selectedIndicatorColor] or
 * [inRangeIndicatorColor] so they stay legible on those containers. A disabled day keeps the
 * theme's colors too and fades its indicators, which leaves the day visibly marked without
 * suggesting it can be picked. Everywhere else, including today, a color the decoration specifies
 * replaces the theme's, and one left as [Color.Unspecified] falls through to it.
 *
 * A neighbouring month's day ([isAdjacentMonth]) that is enabled, unselected and outside a range
 * reads as context around the displayed month: it keeps the theme's container, draws its number in
 * [legiblyFadedColor] of the theme's content color against [backgroundColor], and keeps the
 * decoration's dots but not its colors. Without a [backgroundColor] the theme's container stands in.
 *
 * At most [maxIndicators] dots survive, so a day carrying more events than the cell can show reads
 * as "this many or more" rather than overflowing.
 */
internal fun resolveDayVisuals(
    decoration: NepaliDayDecoration?,
    themeContainerColor: Color,
    themeContentColor: Color,
    selectedIndicatorColor: Color,
    inRangeIndicatorColor: Color,
    isSelected: Boolean,
    isInRange: Boolean,
    isEnabled: Boolean,
    maxIndicators: Int = MaxDayIndicators,
    isAdjacentMonth: Boolean = false,
    backgroundColor: Color = Color.Unspecified
): NepaliDayVisuals {
    val shown = decoration?.indicators.orEmpty().let { indicators ->
        if (indicators.size > maxIndicators) indicators.subList(0, maxIndicators) else indicators
    }

    if (isAdjacentMonth && isEnabled && !isSelected && !isInRange) {
        val behindNumber = if (backgroundColor.isSpecified) backgroundColor else themeContainerColor
        return NepaliDayVisuals(
            containerColor = themeContainerColor,
            contentColor = legiblyFadedColor(themeContentColor, behindNumber),
            indicators = shown
        )
    }

    if (decoration == null) {
        return NepaliDayVisuals(themeContainerColor, themeContentColor, emptyList())
    }

    val indicators = when {
        isSelected -> shown.map { selectedIndicatorColor }
        isInRange -> shown.map { inRangeIndicatorColor }
        !isEnabled -> shown.map { it.copy(alpha = it.alpha * DisabledAlpha) }
        else -> shown
    }

    val keepsThemeColors = isSelected || isInRange || !isEnabled
    return NepaliDayVisuals(
        containerColor = if (keepsThemeColors) {
            themeContainerColor
        } else {
            decoration.containerColor.takeOrElse { themeContainerColor }
        },
        contentColor = if (keepsThemeColors) {
            themeContentColor
        } else {
            decoration.contentColor.takeOrElse { themeContentColor }
        },
        indicators = indicators
    )
}

/**
 * [content] faded toward [background] only as far as text contrast allows: the color of text that is
 * context for something else, such as a neighbouring month's day number or the values around a wheel's
 * selected one. It is faded to [AdjacentMonthDayAlpha] when that still keeps
 * [MinimumTextContrast] against [background], and otherwise only as far as keeps it. A [content]
 * that falls short of [MinimumTextContrast] even unfaded comes back at full strength. The result is
 * opaque.
 */
internal fun legiblyFadedColor(content: Color, background: Color): Color {
    val opaqueBackground = background.copy(alpha = 1f)
    fun faded(opacity: Float): Color =
        content.copy(alpha = content.alpha * opacity).compositeOver(opaqueBackground)

    val faintest = faded(AdjacentMonthDayAlpha)
    if (contrastRatio(faintest, opaqueBackground) >= MinimumTextContrast) return faintest
    val unfaded = faded(1f)
    if (contrastRatio(unfaded, opaqueBackground) < MinimumTextContrast) return unfaded

    var tooFaint = AdjacentMonthDayAlpha
    var legible = 1f
    repeat(ContrastSearchSteps) {
        val opacity = (tooFaint + legible) / 2
        if (contrastRatio(faded(opacity), opaqueBackground) >= MinimumTextContrast) {
            legible = opacity
        } else {
            tooFaint = opacity
        }
    }
    return faded(legible)
}

/** The WCAG 2 contrast ratio between two opaque colors: 1 for the same color, up to 21. */
internal fun contrastRatio(first: Color, second: Color): Float {
    val firstLuminance = first.luminance()
    val secondLuminance = second.luminance()
    return (max(firstLuminance, secondLuminance) + ContrastLuminanceFlare) /
        (min(firstLuminance, secondLuminance) + ContrastLuminanceFlare)
}

/**
 * The row of dots under a day number. Drawn inside the cell that is already laid out, so it changes
 * neither the size of the grid nor the touch target of a day.
 */
@Composable
internal fun NepaliDayIndicators(indicators: List<Color>, modifier: Modifier = Modifier) {
    Row(
        modifier = modifier,
        horizontalArrangement = Arrangement.spacedBy(DayIndicatorSpacing)
    ) {
        indicators.fastForEach { color ->
            Spacer(modifier = Modifier.size(DayIndicatorSize).background(color, CircleShape))
        }
    }
}
