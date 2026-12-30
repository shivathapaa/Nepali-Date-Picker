/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { LitElement, css, html, nothing } from 'lit';
import type { PropertyValues, TemplateResult } from 'lit';
import { convertBsToAd } from '@nepali-date-picker/core';
import type {
  CalendarDate,
  CalendarSystem,
  NepaliDateFieldFormat,
  NepaliDatePredicate,
  NepaliDateRangeChangeDetail,
  NepaliLanguage,
} from './types.js';
import { parseIso, toIso } from './utils.js';
import { compare } from './internal/calendar-model.js';
import { tokens } from './internal/styles.js';
import './nepali-date-field.js';
import type { NepaliDateField } from './nepali-date-field.js';

/**
 * A pair of Bikram Sambat date text fields for a start / end range, with the same typed validation as
 * `<nepali-date-field>` plus a cross-field check that the end is not before the start.
 *
 * Every custom property set here also reaches the two inner `<nepali-date-field>` elements, since
 * custom properties inherit through the shadow boundary.
 *
 * To follow what is typed before it is committed, listen for the native `input` event, which reaches
 * the element, and read `typedStart` and `typedEnd`.
 *
 * @fires {CustomEvent<NepaliDateRangeChangeDetail>} change - Dispatched whenever a valid start or
 *   end changes, or either is emptied.
 * @fires {CustomEvent<NepaliDateFieldInvalidDetail>} invalid - Reaches listeners here from whichever
 *   inner field rejected what was typed.
 *
 * @cssprop [--ndp-font] - Font family for the labels, inputs and message.
 * @cssprop [--ndp-bg] - Input background.
 * @cssprop [--ndp-text] - Typed text color.
 * @cssprop [--ndp-muted] - Label and supporting text color.
 * @cssprop [--ndp-accent] - Focus outline color.
 * @cssprop [--ndp-border] - Input border color.
 * @cssprop [--ndp-error] - Border and message color when a typed date is rejected.
 */
export class NepaliDateRangeField extends LitElement {
  static override properties = {
    start: { type: String },
    end: { type: String },
    language: { type: String },
    min: { type: String },
    max: { type: String },
    isDateDisabled: { attribute: false },
    disabled: { type: Boolean, reflect: true },
    readOnly: { type: Boolean, attribute: 'readonly' },
    startLabel: { type: String, attribute: 'start-label' },
    endLabel: { type: String, attribute: 'end-label' },
    supportingText: { type: String, attribute: 'supporting-text' },
    startError: { type: Boolean, attribute: 'start-error' },
    endError: { type: Boolean, attribute: 'end-error' },
    format: { type: String },
    calendarSystem: { type: String, attribute: 'calendar-system' },
    _error: { state: true },
  };

  declare start: string;
  declare end: string;
  declare language: NepaliLanguage;
  declare min: string;
  declare max: string;
  /**
   * Refuses the days it returns `true` for as either end, on top of `min` and `max`. It is given each
   * day as a Bikram Sambat date whichever calendar is typed in. Set it from JavaScript; it has no
   * attribute.
   */
  declare isDateDisabled?: NepaliDatePredicate;
  declare disabled: boolean;
  /** Lets both dates be read, focused and copied but not changed. */
  declare readOnly: boolean;
  declare startLabel: string;
  declare endLabel: string;
  /** A line under the two fields, which gives way to the message when the end is before the start. */
  declare supportingText: string;
  /** Draws the start as rejected whatever it holds, for a rule your app checks itself. */
  declare startError: boolean;
  /** Draws the end as rejected whatever it holds, for a rule your app checks itself. */
  declare endError: boolean;
  /**
   * The order and separator both dates are written in, such as `dd/mm/yyyy`, which is also the order
   * they are read in. Either separator is accepted. Left empty, both read year, month, day.
   */
  declare format: NepaliDateFieldFormat | '';
  /**
   * Calendar both sides are typed in, `bs` (Bikram Sambat) or `ad` (Gregorian). `start`, `end`
   * and the `change` event stay Bikram Sambat either way.
   */
  declare calendarSystem: CalendarSystem;
  declare private _error: string;

  static override styles = [
    tokens,
    css`
      :host {
        display: inline-block;
      }
      .row {
        display: flex;
        gap: 12px;
        flex-wrap: wrap;
      }
      nepali-date-field {
        flex: 1 1 auto;
      }
      .message {
        font-size: 0.75rem;
        min-height: 1em;
        margin-top: 4px;
      }
      .supporting {
        color: var(--_ndp-muted);
      }
      .error,
      .supporting.invalid {
        color: var(--_ndp-error);
      }
    `,
  ];

  constructor() {
    super();
    this.start = '';
    this.end = '';
    this.language = 'en';
    this.min = '';
    this.max = '';
    this.disabled = false;
    this.readOnly = false;
    this.startLabel = '';
    this.endLabel = '';
    this.supportingText = '';
    this.startError = false;
    this.endError = false;
    this.format = '';
    this.calendarSystem = 'bs';
    this._error = '';
  }

  override willUpdate(changed: PropertyValues<this>): void {
    if (changed.has('startLabel') && !this.startLabel) this.startLabel = this.language === 'ne' ? 'सुरु मिति' : 'Start date';
    if (changed.has('endLabel') && !this.endLabel) this.endLabel = this.language === 'ne' ? 'अन्त्य मिति' : 'End date';
  }

  /**
   * The start date its text spells right now as a `YYYY-MM-DD` Bikram Sambat string, or empty when it
   * is blank or not an accepted date. `start` only follows once the user commits what they typed.
   */
  get typedStart(): string {
    return this.shadowRoot?.querySelector<NepaliDateField>('.start')?.typedValue ?? this.start;
  }

  /** The end date its text spells right now, in the same way as [typedStart]. */
  get typedEnd(): string {
    return this.shadowRoot?.querySelector<NepaliDateField>('.end')?.typedValue ?? this.end;
  }

  private onStart(event: Event): void {
    // Keep the nested field's own events from leaking out as the range's.
    event.stopPropagation();
    this.start = (event.target as NepaliDateField).value || '';
    this.emit();
  }

  private onEnd(event: Event): void {
    event.stopPropagation();
    this.end = (event.target as NepaliDateField).value || '';
    this.emit();
  }

  private emit(): void {
    const start = parseIso(this.start);
    const end = parseIso(this.end);
    if (start && end && compare(end, start) < 0) {
      this._error = this.language === 'ne' ? 'अन्त्य मिति सुरु मिति भन्दा पछि हुनुपर्छ' : 'End date must not be before the start date';
      return;
    }
    this._error = '';
    this.dispatchEvent(
      new CustomEvent<NepaliDateRangeChangeDetail>('change', {
        detail: {
          start,
          end,
          startBsIso: start ? toIso(start) : null,
          endBsIso: end ? toIso(end) : null,
          startAdIso: start ? toIso(adOf(start)) : null,
          endAdIso: end ? toIso(adOf(end)) : null,
        },
        bubbles: true,
        composed: true,
      }),
    );
  }

  override render(): TemplateResult {
    return html`
      <div class="row">
        <nepali-date-field
          class="start"
          label=${this.startLabel}
          language=${this.language}
          .value=${this.start}
          min=${this.min}
          max=${this.max}
          .isDateDisabled=${this.isDateDisabled}
          ?disabled=${this.disabled}
          ?readonly=${this.readOnly}
          ?error=${this.startError}
          format=${this.format}
          calendar-system=${this.calendarSystem}
          @change=${this.onStart}
          @clear=${this.onStart}
        ></nepali-date-field>
        <nepali-date-field
          class="end"
          label=${this.endLabel}
          language=${this.language}
          .value=${this.end}
          min=${this.start || this.min}
          max=${this.max}
          .isDateDisabled=${this.isDateDisabled}
          ?disabled=${this.disabled}
          ?readonly=${this.readOnly}
          ?error=${this.endError}
          format=${this.format}
          calendar-system=${this.calendarSystem}
          @change=${this.onEnd}
          @clear=${this.onEnd}
        ></nepali-date-field>
      </div>
      <div class="message">
        <span class="error" role="alert">${this._error}</span>
        ${this._error || !this.supportingText
          ? nothing
          : html`<span class=${this.startError || this.endError ? 'supporting invalid' : 'supporting'}
              >${this.supportingText}</span
            >`}
      </div>
    `;
  }
}

function adOf(date: CalendarDate): CalendarDate {
  const ad = convertBsToAd(date.year, date.month, date.dayOfMonth);
  return { year: ad.year, month: ad.month, dayOfMonth: ad.dayOfMonth };
}

if (!customElements.get('nepali-date-range-field')) {
  customElements.define('nepali-date-range-field', NepaliDateRangeField);
}

declare global {
  interface HTMLElementTagNameMap {
    'nepali-date-range-field': NepaliDateRangeField;
  }
}
