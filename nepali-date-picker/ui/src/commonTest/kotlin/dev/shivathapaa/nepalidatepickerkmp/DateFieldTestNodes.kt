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

import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeUiTest
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.hasSetTextAction

/** The single editable node of a date field. */
internal fun ComposeUiTest.dateField(): SemanticsNodeInteraction = onNode(hasSetTextAction())

/** What the field shows: the typed digits with the pattern's delimiters, in the locale's script. */
internal fun SemanticsNodeInteraction.shownText(): String =
    fetchSemanticsNode().config[SemanticsProperties.EditableText].text

/** What the field holds: the typed digits alone, before the mask is drawn over them. */
internal fun SemanticsNodeInteraction.typedDigits(): String =
    fetchSemanticsNode().config[SemanticsProperties.InputText].text
