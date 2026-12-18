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

import androidx.compose.foundation.text.KeyboardActionScope
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.input.InputTransformation
import androidx.compose.foundation.text.input.KeyboardActionHandler
import androidx.compose.foundation.text.input.TextFieldBuffer
import androidx.compose.foundation.text.input.TextFieldState
import androidx.compose.foundation.text.input.placeCursorAtEnd
import androidx.compose.foundation.text.input.setTextAndPlaceCursorAtEnd
import androidx.compose.runtime.Stable
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.focus.FocusDirection
import androidx.compose.ui.focus.FocusManager
import androidx.compose.ui.platform.SoftwareKeyboardController
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.input.ImeAction
import dev.shivathapaa.nepalidatepickerkmp.data.latinDigitOrNull

/**
 * Input transformation for [NepaliDateTextField]: keeps only the digits of an edit, Latin or
 * Devanagari, stored as Latin and cut to [maxDigits]. Pasting `2082/02/14` or `२०८२-०२-१४`
 * therefore lands as `20820214`.
 *
 * A caret left at the end of the edit stays at the end; any other caret or selection keeps its
 * position, clamped to the digits that remain.
 */
internal class NepaliDateDigitsInputTransformation(private val maxDigits: Int) : InputTransformation {

    override fun TextFieldBuffer.transformInput() {
        val edited = asCharSequence()
        val digits = sanitizeDigits(edited, maxDigits)
        if (digits.contentEquals(edited)) return

        val caretAtEnd = selection.collapsed && selection.end == length
        val kept = selection
        replace(0, length, digits)
        if (caretAtEnd) {
            placeCursorAtEnd()
        } else {
            selection = TextRange(
                kept.start.coerceAtMost(digits.length),
                kept.end.coerceAtMost(digits.length)
            )
        }
    }
}

/**
 * Input transformation for the typed field of the pickers' input mode: an edit that would leave
 * more than [maxDigits] characters, or anything that is not a digit, is rejected whole.
 */
internal class NepaliDateStrictDigitsInputTransformation(private val maxDigits: Int) : InputTransformation {

    override fun TextFieldBuffer.transformInput() {
        if (length > maxDigits || !asCharSequence().all { it.isDigit() }) revertAllChanges()
    }
}

/**
 * The edits a date field's user makes to [state], told apart from the text the field writes itself.
 *
 * Every user change reaches [collect], including undo and redo, which skip the field's input
 * transformation. The text [state] starts with, and any text set through [write], is treated as
 * already known and is never reported.
 */
@Stable
internal class NepaliDateFieldEdits(private val state: TextFieldState) {

    private var known: String = state.text.toString()

    /** Replaces the field's text with [digits] and places the caret after them, without reporting it. */
    fun write(digits: String) {
        known = digits
        state.setTextAndPlaceCursorAtEnd(digits)
    }

    /** Calls [onEdit] with the field's text after each change that neither [write] nor the start made. */
    suspend fun collect(onEdit: (String) -> Unit) {
        snapshotFlow { state.text.toString() }.collect { text ->
            if (text != known) {
                known = text
                onEdit(text)
            }
        }
    }
}

/**
 * This [KeyboardActions] as a [KeyboardActionHandler] for a field whose IME action is [imeAction].
 *
 * The action registered for [imeAction] runs when the user presses the IME action; without one the
 * handler is `null` and the field runs its default action. Inside an action,
 * [KeyboardActionScope.defaultKeyboardAction] behaves as on a field that takes [KeyboardActions]:
 * Next and Previous move focus through [focusManager], Done hides the keyboard through
 * [keyboardController], and the other actions do nothing.
 */
internal fun KeyboardActions.toKeyboardActionHandler(
    imeAction: ImeAction,
    focusManager: FocusManager,
    keyboardController: SoftwareKeyboardController?,
): KeyboardActionHandler? {
    val action: (KeyboardActionScope.() -> Unit) = when (imeAction) {
        ImeAction.Done -> onDone
        ImeAction.Go -> onGo
        ImeAction.Next -> onNext
        ImeAction.Previous -> onPrevious
        ImeAction.Search -> onSearch
        ImeAction.Send -> onSend
        else -> null
    } ?: return null
    val scope = object : KeyboardActionScope {
        override fun defaultKeyboardAction(imeAction: ImeAction) {
            when (imeAction) {
                ImeAction.Next -> focusManager.moveFocus(FocusDirection.Next)
                ImeAction.Previous -> focusManager.moveFocus(FocusDirection.Previous)
                ImeAction.Done -> keyboardController?.hide()
                else -> Unit
            }
        }
    }
    return KeyboardActionHandler { scope.action() }
}

/** The digits of [raw], Latin or Devanagari, written as Latin and cut to [maxDigits]. */
private fun sanitizeDigits(raw: CharSequence, maxDigits: Int): String {
    val builder = StringBuilder(raw.length)
    for (ch in raw) {
        if (builder.length >= maxDigits) break
        val latin = ch.latinDigitOrNull() ?: continue
        builder.append(latin)
    }
    return builder.toString()
}
