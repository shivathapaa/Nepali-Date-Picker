/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { LitElement, css, html, nothing } from 'lit';
import type { PropertyValues, TemplateResult } from 'lit';
import { live } from 'lit/directives/live.js';
import type {
  CalendarSystem,
  NepaliDateFieldFormat,
  NepaliDateFieldInvalidDetail,
  NepaliDatePickerChangeDetail,
  NepaliDatePredicate,
  NepaliLanguage,
} from './types.js';
import { parseIso, toIso } from './utils.js';
import { buildChangeDetail } from './nepali-date-picker.js';
import { fieldStyles, tokens } from './internal/styles.js';
import { TypedDateText, formatHint } from './internal/typed-date.js';

/**
 * A text field for typing a Bikram Sambat date (`YYYY/MM/DD`) with inline validation and localized
 * error messages. Devanagari digits are accepted. No calendar UI, so it is ideal inside forms.
 *
 * To follow what is typed before it is committed, listen for the native `input` event, which reaches
 * the element, and read `typedValue`.
 *
 * @fires {CustomEvent<NepaliDatePickerChangeDetail>} change - Dispatched when the typed date becomes
 *   valid.
 * @fires {CustomEvent} clear - Dispatched, with no detail, when the user empties a field that held a
 *   date. `value` is empty by then.
 * @fires {CustomEvent<NepaliDateFieldInvalidDetail>} invalid - Dispatched when the typed date is
 *   rejected. React does not deliver this event to an `onInvalid` prop, so use `addEventListener`.
 *
 * @cssprop [--ndp-font] - Font family for the label, input and message.
 * @cssprop [--ndp-bg] - Input background.
 * @cssprop [--ndp-text] - Typed text color.
 * @cssprop [--ndp-muted] - Label and supporting text color.
 * @cssprop [--ndp-accent] - Focus outline color.
 * @cssprop [--ndp-border] - Input border color.
 * @cssprop [--ndp-error] - Border and message color when the typed date is rejected.
 */
export class NepaliDateField extends LitElement {
  static override properties = {
    value: { type: String },
    language: { type: String },
    min: { type: String },
    max: { type: String },
    isDateDisabled: { attribute: false },
    disabled: { type: Boolean, reflect: true },
    readOnly: { type: Boolean, attribute: 'readonly' },
    label: { type: String },
    placeholder: { type: String },
    supportingText: { type: String, attribute: 'supporting-text' },
    error: { type: Boolean },
    format: { type: String },
    calendarSystem: { type: String, attribute: 'calendar-system' },
  };

  declare value: string;
  declare language: NepaliLanguage;
  declare min: string;
  declare max: string;
  /**
   * Refuses the days it returns `true` for, on top of `min` and `max`. It is given each day as a
   * Bikram Sambat date whichever calendar is typed in. Set it from JavaScript; it has no attribute.
   */
  declare isDateDisabled?: NepaliDatePredicate;
  declare disabled: boolean;
  /** Lets the date be read, focused and copied but not changed. */
  declare readOnly: boolean;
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
  /**
   * Calendar the user types in, `bs` (Bikram Sambat) or `ad` (Gregorian). `value` and the
   * `change` event stay Bikram Sambat either way.
   */
  declare calendarSystem: CalendarSystem;

  private readonly typed = new TypedDateText(this, () => ({
    language: this.language,
    system: this.calendarSystem === 'ad' ? 'ad' : 'bs',
    format: this.format,
    min: parseIso(this.min),
    max: parseIso(this.max),
    isDateDisabled: this.isDateDisabled,
  }));
  private drawnInvalid = false;

  static override styles = [
    tokens,
    fieldStyles,
    css`
      :host {
        display: inline-block;
      }
      :host([disabled]) {
        opacity: 0.55;
        pointer-events: none;
      }
      :host(.invalid) input {
        border-color: var(--_ndp-error);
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
    this.label = '';
    this.placeholder = '';
    this.supportingText = '';
    this.error = false;
    this.format = '';
    this.calendarSystem = 'bs';
  }

  /**
   * The date the text spells right now as a `YYYY-MM-DD` Bikram Sambat string, or empty when it is
   * blank or not an accepted date. `value` only follows once the user commits what they typed.
   */
  get typedValue(): string {
    return this.typed.valueAsTyped(this.value);
  }

  private onInput(event: Event): void {
    this.typed.type((event.target as HTMLInputElement).value);
  }

  private onChange(event: Event): void {
    const result = this.typed.commit((event.target as HTMLInputElement).value);
    if (result.kind === 'date') {
      this.value = toIso(result.date);
      this.dispatchEvent(
        new CustomEvent<NepaliDatePickerChangeDetail>('change', {
          detail: buildChangeDetail(result.date, this.language),
          bubbles: true,
          composed: true,
        }),
      );
    } else if (result.kind === 'refused') {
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

  override willUpdate(changed: PropertyValues<this>): void {
    // Text typed for one calendar or order does not carry over to another, and a value set from
    // outside replaces what was being typed.
    if (changed.has('value') || changed.has('calendarSystem') || changed.has('format')) this.typed.reset();
  }

  override updated(): void {
    const invalid = this.error || this.typed.error !== '';
    if (invalid === this.drawnInvalid) return;
    this.drawnInvalid = invalid;
    this.classList.toggle('invalid', invalid);
  }

  override render(): TemplateResult {
    const message = this.typed.error;
    const invalid = this.error || message !== '';
    const described = message !== '' || this.supportingText !== '';
    return html`
      <div class=${invalid ? 'field invalid' : 'field'}>
        ${this.label ? html`<label id="ndp-field-label">${this.label}</label>` : nothing}
        <input
          type="text"
          inputmode="numeric"
          placeholder=${this.placeholder || formatHint(this.format, this.language)}
          aria-labelledby=${this.label ? 'ndp-field-label' : nothing}
          aria-describedby=${described ? 'ndp-field-message' : nothing}
          aria-invalid=${invalid ? 'true' : 'false'}
          .value=${live(this.typed.display(this.value))}
          ?disabled=${this.disabled}
          ?readonly=${this.readOnly}
          @input=${this.onInput}
          @change=${this.onChange}
        />
        <span class="message" id="ndp-field-message">
          <span class="error" role="alert">${message}</span>
          ${message || !this.supportingText ? nothing : html`<span class="supporting">${this.supportingText}</span>`}
        </span>
      </div>
    `;
  }
}

if (!customElements.get('nepali-date-field')) {
  customElements.define('nepali-date-field', NepaliDateField);
}

declare global {
  interface HTMLElementTagNameMap {
    'nepali-date-field': NepaliDateField;
  }
}
