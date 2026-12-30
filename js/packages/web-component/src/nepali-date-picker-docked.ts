/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { LitElement, css, html, nothing } from 'lit';
import type { PropertyValues, TemplateResult } from 'lit';
import { classMap } from 'lit/directives/class-map.js';
import { live } from 'lit/directives/live.js';
import type {
  CalendarDate,
  CalendarSystem,
  NepaliDateFieldFormat,
  NepaliDateFieldInvalidDetail,
  NepaliDatePickerChangeDetail,
  NepaliDatePredicate,
  NepaliLanguage,
} from './types.js';
import { parseEvents, parseIso, parseWeeklyOffDays, toIso } from './utils.js';
import { buildChangeDetail } from './nepali-date-picker.js';
import { CalendarController } from './internal/calendar-controller.js';
import { renderCalendar } from './internal/calendar-view.js';
import { calendarStyles, fieldStyles, overlayStyles, tokens } from './internal/styles.js';
import { TypedDateText, formatHint } from './internal/typed-date.js';

/**
 * A docked Bikram Sambat date picker: a text field the user can type into, plus a calendar button
 * that opens the month grid in an anchored popover.
 *
 * To follow what is typed before it is committed, listen for the native `input` event, which reaches
 * the element, and read `typedValue`.
 *
 * @fires {CustomEvent<NepaliDatePickerChangeDetail>} change - Dispatched when a valid date is
 *   chosen by typing or clicking.
 * @fires {CustomEvent} clear - Dispatched, with no detail, when the user empties a field that held a
 *   date. `value` is empty by then.
 * @fires {CustomEvent<NepaliDateFieldInvalidDetail>} invalid - Dispatched when the typed date is
 *   rejected. React does not deliver this event to an `onInvalid` prop, so use `addEventListener`.
 *
 * @cssprop [--ndp-font] - Font family for the whole element.
 * @cssprop [--ndp-bg] - Field and popover background.
 * @cssprop [--ndp-text] - Primary text color.
 * @cssprop [--ndp-muted] - Label, supporting text, weekday headers and out-of-month days.
 * @cssprop [--ndp-accent] - Selection background and the field focus outline.
 * @cssprop [--ndp-on-accent] - Text color on top of the accent.
 * @cssprop [--ndp-hover] - Hover wash over a selectable day.
 * @cssprop [--ndp-today-ring] - Ring color marking today.
 * @cssprop [--ndp-border] - Field border, divider and outline color.
 * @cssprop [--ndp-error] - Border and message color when the typed date is rejected.
 * @cssprop [--ndp-radius] - Corner radius of the popover, surface and day cells.
 */
export class NepaliDatePickerDocked extends LitElement {
  static override properties = {
    value: { type: String },
    language: { type: String },
    min: { type: String },
    max: { type: String },
    isDateDisabled: { attribute: false },
    disabled: { type: Boolean, reflect: true },
    readOnly: { type: Boolean, attribute: 'readonly' },
    showEnglish: { type: Boolean, attribute: 'show-english' },
    calendarSystem: { type: String, attribute: 'calendar-system' },
    showCalendarToggle: { type: Boolean, attribute: 'show-calendar-toggle' },
    showAdjacentMonthDays: { type: Boolean, attribute: 'show-adjacent-month-days' },
    showSecondaryDate: { type: Boolean, attribute: 'show-secondary-date' },
    hideTodayButton: { type: Boolean, attribute: 'hide-today-button' },
    label: { type: String },
    placeholder: { type: String },
    supportingText: { type: String, attribute: 'supporting-text' },
    error: { type: Boolean },
    format: { type: String },
    _open: { state: true },
    events: { type: String },
    weeklyOffDays: { type: String, attribute: 'weekly-off-days' },
  };

  declare value: string;
  declare language: NepaliLanguage;
  declare min: string;
  declare max: string;
  /**
   * Refuses the days it returns `true` for, on top of `min` and `max`, typed or clicked. It is given
   * each day as a Bikram Sambat date whichever calendar is on screen. Set it from JavaScript; it has
   * no attribute.
   */
  declare isDateDisabled?: NepaliDatePredicate;
  declare disabled: boolean;
  /** Lets the date be read, focused and copied but not changed, by typing or from the calendar. */
  declare readOnly: boolean;
  declare showEnglish: boolean;
  /**
   * Calendar the grid displays, `bs` (Bikram Sambat) or `ad` (Gregorian). Only the display
   * changes: `value` and the `change` event stay Bikram Sambat.
   */
  declare calendarSystem: CalendarSystem;
  /** Show a `B.S.` / `A.D.` switch above the month header. */
  declare showCalendarToggle: boolean;
  /**
   * Fill the grid's empty cells with the neighbouring months' days, drawn faded. Clicking one picks
   * that day and moves the grid to its month.
   */
  declare showAdjacentMonthDays: boolean;
  /**
   * Pair every day in the popover with the same day in the other calendar, drawn small in the
   * corner of the cell, and name that calendar's months under the month header.
   */
  declare showSecondaryDate: boolean;
  /** Leave out the shortcut under the grid that brings today's month back. */
  declare hideTodayButton: boolean;
  /** Optional field label. */
  declare label: string;
  /** Text shown while the field is empty; defaults to the format in the element's language. */
  declare placeholder: string;
  /** A line under the field, which gives way to the message while a typed date is rejected. */
  declare supportingText: string;
  /** Draws the field as rejected whatever it holds, for a rule your app checks itself. */
  declare error: boolean;
  /**
   * The order and separator the date is written in, such as `dd/mm/yyyy`, which is also the order it
   * is read in. Either separator is accepted. Left empty, the field reads year, month, day.
   */
  declare format: NepaliDateFieldFormat | '';
  declare private _open: boolean;
  /**
   * The days to mark, as JSON: `[{"date":"2083-06-03","name":"Constitution Day",
   * "kind":"governmentPublic"}]`. A holiday colours its day; add `"indicate": true` for an event
   * that should also draw a dot. Something that runs longer than a day takes `"endDate"` or
   * `"days"` and marks every day of the span. Malformed entries are ignored rather than thrown.
   */
  declare events: string;
  /**
   * The weekdays the institution never opens, as a comma-separated list. Sunday is 1 and Saturday
   * is 7, so Nepal's office week is `7` and a school closed Saturday and Sunday is `7,1`.
   */
  declare weeklyOffDays: string;

  private readonly cal = new CalendarController(this);
  private readonly typed = new TypedDateText(this, () => ({
    language: this.language,
    system: this.calendarSystem === 'ad' ? 'ad' : 'bs',
    format: this.format,
    min: parseIso(this.min),
    max: parseIso(this.max),
    isDateDisabled: this.isDateDisabled,
  }));
  /** Text already reported as rejected, which leaving the field after Enter commits again. */
  private rejected = '';
  private readonly onDocumentPointer = (event: Event): void => {
    if (!event.composedPath().includes(this)) this._open = false;
  };

  static override styles = [
    tokens,
    calendarStyles,
    fieldStyles,
    overlayStyles,
    css`
      :host {
        display: inline-block;
      }
      :host([disabled]) {
        opacity: 0.55;
        pointer-events: none;
      }
      .popover {
        padding: 8px;
        box-shadow: 0 4px 16px rgba(0, 0, 0, 0.18);
      }
    `,
  ];

  constructor() {
    super();
    this.value = '';
    this.language = 'en';
    this.min = '';
    this.max = '';
    this.disabled = false;
    this.readOnly = false;
    this.showEnglish = false;
    this.calendarSystem = 'bs';
    this.showCalendarToggle = false;
    this.showAdjacentMonthDays = false;
    this.showSecondaryDate = false;
    this.hideTodayButton = false;
    this.label = '';
    this.placeholder = '';
    this.supportingText = '';
    this.error = false;
    this.format = '';
    this._open = false;
    this.events = '';
    this.weeklyOffDays = '';
    this.cal.onSelect = () => this.onCalendarPick();
  }

  override disconnectedCallback(): void {
    super.disconnectedCallback();
    document.removeEventListener('pointerdown', this.onDocumentPointer, true);
  }

  override willUpdate(changed: PropertyValues<this>): void {
    if (changed.has('events') || changed.has('weeklyOffDays')) {
      this.cal.setCalendarEvents(parseWeeklyOffDays(this.weeklyOffDays), parseEvents(this.events));
    }
    if (changed.has('min') || changed.has('max') || changed.has('isDateDisabled')) {
      this.cal.configure({
        mode: 'single',
        min: parseIso(this.min),
        max: parseIso(this.max),
        isDateDisabled: this.isDateDisabled,
      });
    }
    // Applied before the value so the grid lands on the selection in the right calendar.
    if (changed.has('calendarSystem')) {
      this.cal.setSystem(this.calendarSystem === 'ad' ? 'ad' : 'bs');
    }
    if (changed.has('value')) {
      this.cal.setSelected(parseIso(this.value));
    }
    // Text typed for one calendar or order does not carry over to another, and a value set from
    // outside replaces what was being typed.
    if (changed.has('value') || changed.has('calendarSystem') || changed.has('format')) this.typed.reset();
  }

  override updated(changed: PropertyValues): void {
    if (changed.has('_open')) {
      if (this._open) document.addEventListener('pointerdown', this.onDocumentPointer, true);
      else document.removeEventListener('pointerdown', this.onDocumentPointer, true);
    }
  }

  /**
   * The date the text spells right now as a `YYYY-MM-DD` Bikram Sambat string, or empty when it is
   * blank or not an accepted date. `value` only follows once the user commits what they typed.
   */
  get typedValue(): string {
    return this.typed.valueAsTyped(this.value);
  }

  private choose(date: CalendarDate): void {
    this.value = toIso(date);
    this.dispatchEvent(
      new CustomEvent<NepaliDatePickerChangeDetail>('change', {
        detail: buildChangeDetail(date, this.language),
        bubbles: true,
        composed: true,
      }),
    );
  }

  /** Takes the typed text as finished. Enter commits it and so does leaving the field, once each. */
  private commit(text: string): void {
    const result = this.typed.commit(text);
    if (result.kind === 'date') {
      if (toIso(result.date) !== this.value) this.choose(result.date);
    } else if (result.kind === 'refused') {
      if (text === this.rejected) return;
      this.rejected = text;
      this.dispatchEvent(
        new CustomEvent<NepaliDateFieldInvalidDetail>('invalid', {
          detail: { message: result.message },
          bubbles: true,
          composed: true,
        }),
      );
    } else if (this.value) {
      this.value = '';
      this.dispatchEvent(new CustomEvent('clear', { bubbles: true, composed: true }));
    }
  }

  private onInput(event: Event): void {
    this.rejected = '';
    this.typed.type((event.target as HTMLInputElement).value);
  }

  private onInputChange(event: Event): void {
    this.commit((event.target as HTMLInputElement).value);
  }

  private onInputKeydown(event: KeyboardEvent): void {
    if (event.key === 'Enter') this.commit((event.target as HTMLInputElement).value);
    else if (event.key === 'Escape') this._open = false;
  }

  private onCalendarPick(): void {
    const date = this.cal.selected;
    if (!date) return;
    this._open = false;
    this.typed.reset();
    this.choose(date);
  }

  override render(): TemplateResult {
    const toggleLabel = this.language === 'ne' ? 'पात्रो खोल्नुहोस्' : 'Open calendar';
    const message = this.typed.error;
    const invalid = this.error || message !== '';
    const described = message !== '' || this.supportingText !== '';
    return html`
      <div class=${classMap({ field: true, anchor: true, invalid })}>
        ${this.label ? html`<label id="ndp-docked-label">${this.label}</label>` : nothing}
        <div class="row">
          <input
            type="text"
            inputmode="numeric"
            placeholder=${this.placeholder || formatHint(this.format, this.language)}
            aria-labelledby=${this.label ? 'ndp-docked-label' : nothing}
            aria-describedby=${described ? 'ndp-docked-message' : nothing}
            aria-invalid=${invalid ? 'true' : 'false'}
            .value=${live(this.typed.display(this.value))}
            ?disabled=${this.disabled}
            ?readonly=${this.readOnly}
            @input=${this.onInput}
            @change=${this.onInputChange}
            @keydown=${this.onInputKeydown}
          />
          <button
            class="icon-button"
            aria-label=${toggleLabel}
            aria-haspopup="dialog"
            aria-expanded=${this._open ? 'true' : 'false'}
            ?disabled=${this.disabled || this.readOnly}
            @click=${() => {
              this._open = !this._open;
            }}
          >
            📅
          </button>
        </div>
        ${described
          ? html`<span class="message" id="ndp-docked-message">
              ${message
                ? html`<span class="error" role="alert">${message}</span>`
                : html`<span class="supporting">${this.supportingText}</span>`}
            </span>`
          : nothing}
        ${this._open
          ? html`
              <div class="popover" role="dialog" aria-label=${this.language === 'ne' ? 'नेपाली मिति' : 'Nepali date'}>
                ${renderCalendar(this.cal, {
                  language: this.language,
                  disabled: false,
                  showToday: !this.hideTodayButton,
                  showEnglish: this.showEnglish,
                  showCalendarToggle: this.showCalendarToggle,
                  showAdjacentDays: this.showAdjacentMonthDays,
                  showSecondaryDate: this.showSecondaryDate,
                })}
              </div>
            `
          : nothing}
      </div>
    `;
  }
}

if (!customElements.get('nepali-date-picker-docked')) {
  customElements.define('nepali-date-picker-docked', NepaliDatePickerDocked);
}

declare global {
  interface HTMLElementTagNameMap {
    'nepali-date-picker-docked': NepaliDatePickerDocked;
  }
}
