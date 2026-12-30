/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { LitElement, css, html, nothing } from 'lit';
import type { PropertyValues, TemplateResult } from 'lit';
import {
  getAdMonthName,
  getBsMonthName,
  getTodayBs,
  getTotalDaysInAdMonth,
  getTotalDaysInBsMonth,
  localizeDigits,
} from '@nepali-date-picker/core';
import type { CalendarDate, CalendarSystem, NepaliDatePickerChangeDetail, NepaliLanguage } from './types.js';
import { parseIso, toIso } from './utils.js';
import { buildChangeDetail } from './nepali-date-picker.js';
import { AD_YEAR_RANGE, YEAR_RANGE, compare, fromCanonical, toCanonical } from './internal/calendar-model.js';
import { calendarStyles, tokens } from './internal/styles.js';

type WheelPart = 'year' | 'month' | 'day';

interface WheelOption {
  value: number;
  label: string;
}

/** The first and last day the wheels offer, in the calendar they spin in. */
interface WheelBounds {
  first: CalendarDate;
  last: CalendarDate;
}

const FIRST_DATE: CalendarDate = { year: YEAR_RANGE.first, month: 1, dayOfMonth: 1 };
const LAST_DATE: CalendarDate = {
  year: YEAR_RANGE.last,
  month: 12,
  dayOfMonth: getTotalDaysInBsMonth(YEAR_RANGE.last, 12),
};
/** The last Gregorian day that converts back. The last Bikram Sambat year runs a few months past it. */
const LAST_AD_DATE: CalendarDate = { year: AD_YEAR_RANGE.last, month: 12, dayOfMonth: 31 };

/** How long a column has to hold still before the value in its centre counts as chosen. */
const SETTLE_MS = 120;

/** Which of two dates of the same calendar comes first: negative, zero or positive. */
const order = (a: CalendarDate, b: CalendarDate): number =>
  a.year - b.year || a.month - b.month || a.dayOfMonth - b.dayOfMonth;

const numbers = (from: number, to: number): number[] =>
  Array.from({ length: to - from + 1 }, (_, index) => from + index);

/**
 * A wheel (spinner) Bikram Sambat date picker: three scroll-snapping columns for year, month, and
 * day. The day column adjusts to the selected month's length. A column picks the value it is spun to,
 * and clicking an item or pressing Up / Down picks one without scrolling.
 *
 * @fires {CustomEvent<NepaliDatePickerChangeDetail>} change - Dispatched whenever the selected date
 *   changes.
 *
 * @cssprop [--ndp-font] - Font family for the whole element.
 * @cssprop [--ndp-bg] - Wheel background.
 * @cssprop [--ndp-text] - Color of the centered, selected value.
 * @cssprop [--ndp-muted] - Color of the values above and below the selection.
 * @cssprop [--ndp-accent] - Focus outline color of a column.
 * @cssprop [--ndp-hover] - Band behind the selected values.
 * @cssprop [--ndp-radius] - Corner radius of the wheel and its selection band.
 */
export class NepaliWheelDatePicker extends LitElement {
  static override properties = {
    value: { type: String },
    language: { type: String },
    min: { type: String },
    max: { type: String },
    disabled: { type: Boolean, reflect: true },
    calendarSystem: { type: String, attribute: 'calendar-system' },
    showCalendarToggle: { type: Boolean, attribute: 'show-calendar-toggle' },
    _year: { state: true },
    _month: { state: true },
    _day: { state: true },
  };

  declare value: string;
  declare language: NepaliLanguage;
  /** Earliest Bikram Sambat date the wheels offer as `YYYY-MM-DD`, or empty for no lower bound. */
  declare min: string;
  /** Latest Bikram Sambat date the wheels offer as `YYYY-MM-DD`, or empty for no upper bound. */
  declare max: string;
  declare disabled: boolean;
  /**
   * Calendar the wheels spin in, `bs` (Bikram Sambat) or `ad` (Gregorian). `value` and the
   * `change` event stay Bikram Sambat either way.
   */
  declare calendarSystem: CalendarSystem;
  /** Show a `B.S.` / `A.D.` switch above the wheels. */
  declare showCalendarToggle: boolean;
  declare private _year: number;
  declare private _month: number;
  declare private _day: number;

  /** Calendar the three numbers above are in, which trails `calendarSystem` until they move over. */
  private positionSystem: CalendarSystem = 'bs';
  /** Columns on the move, with the timer that notices one has stopped. */
  private readonly moving = new Map<WheelPart, ReturnType<typeof setTimeout>>();
  /** Whether a finger rests on the wheels, which holds a column where it is without settling it. */
  private touched = false;
  private readonly onTouch = {
    handleEvent: (event: TouchEvent): void => {
      this.touched = event.touches.length > 0;
    },
    passive: true,
  };
  /** Centres the wheels once they have a size, such as when a hidden panel holding them opens. */
  private readonly sizes =
    typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(() => this.centreColumns());

  static override styles = [
    tokens,
    calendarStyles,
    css`
      :host {
        display: inline-block;
        background: var(--_ndp-bg);
        border-radius: var(--_ndp-radius);
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.12), 0 1px 2px rgba(0, 0, 0, 0.06);
        padding: 8px;
      }
      :host([disabled]) {
        opacity: 0.55;
        pointer-events: none;
      }
      .wheels {
        display: flex;
        gap: 8px;
        position: relative;
      }
      .wheels::before {
        content: '';
        position: absolute;
        left: 0;
        right: 0;
        top: 50%;
        transform: translateY(-50%);
        height: 40px;
        background: var(--_ndp-hover);
        border-radius: 8px;
        pointer-events: none;
      }
      /* Positioned, so the values paint over the band behind them whatever colour it takes. */
      .column {
        position: relative;
        height: 200px;
        overflow-y: auto;
        scroll-snap-type: y mandatory;
        scrollbar-width: none;
        text-align: center;
        outline: none;
        flex: 1 1 auto;
        min-width: 4.5rem;
      }
      .column::-webkit-scrollbar {
        display: none;
      }
      .column:focus-visible {
        outline: 2px solid var(--_ndp-accent);
        outline-offset: -2px;
        border-radius: 8px;
      }
      .pad {
        height: 80px;
      }
      .option {
        height: 40px;
        display: grid;
        place-items: center;
        scroll-snap-align: center;
        font: inherit;
        color: var(--_ndp-muted);
        background: transparent;
        border: 0;
        width: 100%;
        padding: 0 6px;
        white-space: nowrap;
        cursor: pointer;
      }
      /* Every row also reserves the width its label takes once selected, where it is bold and
         wider, so a column holds one width as the selection moves through it and its neighbours
         stay put. The reserved copy is hidden from the screen and from assistive tech. */
      .option > span,
      .option::after {
        grid-area: 1 / 1;
      }
      .option::after {
        content: attr(data-label);
        font-weight: 700;
        visibility: hidden;
      }
      .option[aria-selected='true'] {
        color: var(--_ndp-text);
        font-weight: 700;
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
    this.calendarSystem = 'bs';
    this.showCalendarToggle = false;
    const today = getTodayBs();
    this._year = today.year;
    this._month = today.month;
    this._day = today.dayOfMonth;
  }

  override connectedCallback(): void {
    super.connectedCallback();
    this.syncWheelsToValue();
    this.sizes?.observe(this);
  }

  override disconnectedCallback(): void {
    super.disconnectedCallback();
    this.sizes?.disconnect();
    for (const timer of this.moving.values()) clearTimeout(timer);
    this.moving.clear();
    this.touched = false;
  }

  override willUpdate(changed: PropertyValues<this>): void {
    // Re-anchor on the current position before the value re-seeds the wheels, so a switch with no
    // value set still keeps the same day.
    if (changed.has('calendarSystem')) this.reanchor();
    if (changed.has('value')) this.syncWheelsToValue();
    this.keepWithinBounds();
  }

  /** The wheels' current position read as a Bikram Sambat date, or `null` when it has none. */
  private canonicalPosition(): CalendarDate | null {
    return toCanonical(this.positionSystem, this.position());
  }

  private position(): CalendarDate {
    return { year: this._year, month: this._month, dayOfMonth: this._day };
  }

  private system(): CalendarSystem {
    return this.calendarSystem === 'ad' ? 'ad' : 'bs';
  }

  /**
   * What the wheels offer once `min` and `max` have narrowed the supported dates. A `max` before
   * `min` leaves the one day, `min`, since a wheel always holds a date.
   */
  private bounds(): WheelBounds {
    const min = parseIso(this.min);
    const max = parseIso(this.max);
    const first = min && compare(min, FIRST_DATE) > 0 ? min : FIRST_DATE;
    const last = max && compare(max, LAST_DATE) < 0 ? max : LAST_DATE;
    const system = this.system();
    const displayed = (date: CalendarDate): CalendarDate => {
      const day = fromCanonical(system, date) ?? date;
      return system === 'ad' && order(day, LAST_AD_DATE) > 0 ? LAST_AD_DATE : day;
    };
    return { first: displayed(first), last: displayed(compare(last, first) < 0 ? first : last) };
  }

  private daysInSelectedMonth(): number {
    return this.system() === 'ad'
      ? getTotalDaysInAdMonth(this._year, this._month)
      : getTotalDaysInBsMonth(this._year, this._month);
  }

  /** Moves a position the wheels do not offer to the nearest one they do. */
  private keepWithinBounds(): void {
    const { first, last } = this.bounds();
    if (order(this.position(), first) < 0) this.moveWheelsTo(first);
    else if (order(this.position(), last) > 0) this.moveWheelsTo(last);
    else this._day = Math.min(this._day, this.daysInSelectedMonth());
  }

  private moveWheelsTo(date: CalendarDate | null): void {
    if (!date) return;
    this._year = date.year;
    this._month = date.month;
    this._day = date.dayOfMonth;
    this.positionSystem = this.system();
  }

  private syncWheelsToValue(): void {
    const parsed = parseIso(this.value);
    this.moveWheelsTo(parsed && fromCanonical(this.system(), parsed));
  }

  private reanchor(): void {
    const canonical = this.canonicalPosition();
    this.moveWheelsTo(canonical && fromCanonical(this.system(), canonical));
  }

  private select(part: WheelPart, value: number): void {
    if (part === 'year') this._year = value;
    else if (part === 'month') this._month = value;
    else this._day = value;
    this.keepWithinBounds();

    const canonical = this.canonicalPosition();
    if (!canonical) return;

    this.value = toIso(canonical);
    this.dispatchEvent(
      new CustomEvent<NepaliDatePickerChangeDetail>('change', {
        detail: buildChangeDetail(canonical, this.language),
        bubbles: true,
        composed: true,
      }),
    );
  }

  private setSystem(system: CalendarSystem): void {
    if (system === this.system()) return;
    const canonical = this.canonicalPosition();
    this.calendarSystem = system;
    this.moveWheelsTo(canonical ? fromCanonical(system, canonical) : null);
  }

  private onColumnKeydown(event: KeyboardEvent, part: WheelPart, options: WheelOption[], current: number): void {
    if (this.disabled) return;
    const index = options.findIndex((o) => o.value === current);
    if (event.key === 'ArrowDown' && index < options.length - 1) {
      this.select(part, options[index + 1]!.value);
      event.preventDefault();
    } else if (event.key === 'ArrowUp' && index > 0) {
      this.select(part, options[index - 1]!.value);
      event.preventDefault();
    }
  }

  /** Follows a column the user is spinning until it holds still. */
  private onColumnScroll(part: WheelPart, column: HTMLElement): void {
    clearTimeout(this.moving.get(part));
    this.moving.set(
      part,
      setTimeout(() => {
        if (this.touched) this.onColumnScroll(part, column);
        else this.settle(part, column);
      }, SETTLE_MS),
    );
  }

  /** Picks the value a column stopped on, which is the one nearest its centre. */
  private settle(part: WheelPart, column: HTMLElement): void {
    this.moving.delete(part);
    // A column hidden while it was moving has no centre to read.
    if (column.clientHeight === 0) return;
    const centre = column.scrollTop + column.clientHeight / 2;
    const distance = (option: HTMLElement): number =>
      Math.abs(option.offsetTop + option.offsetHeight / 2 - centre);
    const options = [...column.querySelectorAll<HTMLElement>('.option')];
    const nearest = options.reduce((best, option) => (distance(option) < distance(best) ? option : best));
    if (nearest.getAttribute('aria-selected') === 'true') return;
    this.select(part, Number(nearest.dataset.value));
  }

  override updated(): void {
    this.centreColumns();
  }

  /** Brings each column's value to its centre without scrolling anything outside the wheels. */
  private centreColumns(): void {
    for (const column of this.renderRoot.querySelectorAll<HTMLElement>('.column')) {
      // A column still moving is under the user's finger, and settles on its own value.
      if (this.moving.has(column.dataset.part as WheelPart)) continue;
      const selected = column.querySelector<HTMLElement>('[aria-selected="true"]');
      if (!selected) continue;
      column.scrollTop = selected.offsetTop - (column.clientHeight - selected.offsetHeight) / 2;
    }
  }

  private renderColumn(part: WheelPart, options: WheelOption[], current: number, ariaLabel: string): TemplateResult {
    return html`
      <div
        class="column"
        role="listbox"
        tabindex=${this.disabled ? -1 : 0}
        data-part=${part}
        aria-label=${ariaLabel}
        aria-disabled=${this.disabled ? 'true' : nothing}
        @scroll=${(e: Event) => this.onColumnScroll(part, e.currentTarget as HTMLElement)}
        @touchstart=${this.onTouch}
        @touchend=${this.onTouch}
        @touchcancel=${this.onTouch}
        @keydown=${(e: KeyboardEvent) => this.onColumnKeydown(e, part, options, current)}
      >
        <div class="pad"></div>
        ${options.map(
          (o) => html`
            <button
              class="option"
              role="option"
              tabindex="-1"
              data-value=${o.value}
              data-label=${o.label}
              aria-selected=${o.value === current ? 'true' : 'false'}
              @click=${() => this.select(part, o.value)}
            >
              <span>${o.label}</span>
            </button>
          `,
        )}
        <div class="pad"></div>
      </div>
    `;
  }

  private renderCalendarToggle(): TemplateResult {
    const system = this.system();
    const segment = (target: CalendarSystem, label: string, description: string): TemplateResult => html`
      <button
        class=${target === system ? 'segment active' : 'segment'}
        type="button"
        role="radio"
        aria-checked=${target === system ? 'true' : 'false'}
        aria-label=${`${label}, ${description}`}
        ?disabled=${this.disabled}
        @click=${() => this.setSystem(target)}
      >
        ${label}
      </button>
    `;
    return html`
      <div class="calendar-toggle" role="radiogroup" aria-label=${this.language === 'ne' ? 'पात्रो' : 'Calendar'}>
        ${segment(
          'bs',
          this.language === 'ne' ? 'बि.सं.' : 'B.S.',
          this.language === 'ne' ? 'बिक्रम सम्बत् क्यालेन्डर हेर्नुहोस्' : 'Show the Bikram Sambat calendar',
        )}
        ${segment(
          'ad',
          this.language === 'ne' ? 'ई.सं.' : 'A.D.',
          this.language === 'ne' ? 'ईस्वी सम्बत् क्यालेन्डर हेर्नुहोस्' : 'Show the Gregorian calendar',
        )}
      </div>
    `;
  }

  override render(): TemplateResult {
    const script = this.language === 'ne' ? 'devanagari' : 'latin';
    const monthName = this.system() === 'ad' ? getAdMonthName : getBsMonthName;
    const written = (value: number): WheelOption => ({ value, label: localizeDigits(String(value), script) });

    // Only the bounds' own year, and in it only their own month, is cut short.
    const { first, last } = this.bounds();
    const inFirstYear = this._year === first.year;
    const inLastYear = this._year === last.year;
    const inFirstMonth = inFirstYear && this._month === first.month;
    const inLastMonth = inLastYear && this._month === last.month;
    const years = numbers(first.year, last.year).map(written);
    const months = numbers(inFirstYear ? first.month : 1, inLastYear ? last.month : 12).map(
      (value): WheelOption => ({ value, label: monthName(value, 'full', this.language) }),
    );
    const days = numbers(
      inFirstMonth ? first.dayOfMonth : 1,
      inLastMonth ? last.dayOfMonth : this.daysInSelectedMonth(),
    ).map(written);

    return html`
      ${this.showCalendarToggle ? this.renderCalendarToggle() : nothing}
      <div class="wheels">
        ${this.renderColumn('year', years, this._year, this.language === 'ne' ? 'वर्ष' : 'Year')}
        ${this.renderColumn('month', months, this._month, this.language === 'ne' ? 'महिना' : 'Month')}
        ${this.renderColumn('day', days, this._day, this.language === 'ne' ? 'दिन' : 'Day')}
      </div>
    `;
  }
}

if (!customElements.get('nepali-wheel-date-picker')) {
  customElements.define('nepali-wheel-date-picker', NepaliWheelDatePicker);
}

declare global {
  interface HTMLElementTagNameMap {
    'nepali-wheel-date-picker': NepaliWheelDatePicker;
  }
}
