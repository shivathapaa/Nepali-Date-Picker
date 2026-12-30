/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import {
  formatBsDateText,
  getTotalDaysInAdMonth,
  getTotalDaysInBsMonth,
  toLatinDigits,
} from '@nepali-date-picker/core';
import type { CalendarDate, CalendarSystem, NepaliDatePredicate, NepaliLanguage } from '../types.js';
import { digitScript, parseIso, toIso } from '../utils.js';
import { fromCanonical, isSelectable, toCanonical, yearRangeOf } from './calendar-model.js';

/** What a text element accepts, and how it writes a date. */
export interface TypedDateRules {
  language: NepaliLanguage;
  /** Calendar the text is read and written in. */
  system: CalendarSystem;
  /** One of the `NepaliDateFieldFormat` names; anything else reads year, month, day. */
  format: string;
  min: CalendarDate | null;
  max: CalendarDate | null;
  isDateDisabled?: NepaliDatePredicate;
}

/** The Bikram Sambat date some text spells, or why it spells none. Both are empty for blank text. */
export interface TypedDate {
  date: CalendarDate | null;
  error: string;
}

/** What committing typed text did: it was a date, it was blank, or it was refused with a message. */
export type TypedCommit =
  | { kind: 'date'; date: CalendarDate }
  | { kind: 'blank' }
  | { kind: 'refused'; message: string };

const FORMATS = ['yyyy-mm-dd', 'yyyy/mm/dd', 'dd/mm/yyyy', 'dd-mm-yyyy'];
const YEAR_FIRST = /^(\d{1,4})[-/](\d{1,2})[-/](\d{1,2})$/;
const DAY_FIRST = /^(\d{1,2})[-/](\d{1,2})[-/](\d{1,4})$/;

function knownFormat(format: string): string | null {
  const name = format.toLowerCase();
  return FORMATS.includes(name) ? name : null;
}

const isDayFirst = (format: string): boolean => knownFormat(format)?.startsWith('dd') === true;

/** The format as a placeholder, in the element's language. */
export function formatHint(format: string, language: NepaliLanguage): string {
  const name = knownFormat(format) ?? 'yyyy/mm/dd';
  if (language !== 'ne') return name.toUpperCase();
  return name.replace('yyyy', 'वर्ष').replace('mm', 'महिना').replace('dd', 'दिन');
}

/** A Bikram Sambat date written in the calendar, order and digits the rules ask for. */
export function writeTypedDate(date: CalendarDate | null, rules: TypedDateRules): string {
  const displayed = date && fromCanonical(rules.system, date);
  if (!displayed) return '';
  return formatBsDateText(
    displayed.year,
    displayed.month,
    displayed.dayOfMonth,
    knownFormat(rules.format) ?? 'yyyy-mm-dd',
    digitScript(rules.language),
  );
}

/**
 * Read typed text in the calendar and order the rules name.
 *
 * Both separators are accepted whatever the format, and so are Devanagari digits. The year range and
 * the month's length are checked in the calendar that was typed, the bounds and `isDateDisabled` on
 * the Bikram Sambat date it stands for.
 */
export function readTypedDate(text: string, rules: TypedDateRules): TypedDate {
  const { language, system } = rules;
  const refuse = (en: string, ne: string): TypedDate => ({ date: null, error: language === 'ne' ? ne : en });

  const typed = toLatinDigits(text.trim());
  if (!typed) return { date: null, error: '' };
  const dayFirst = isDayFirst(rules.format);
  const match = (dayFirst ? DAY_FIRST : YEAR_FIRST).exec(typed);
  if (!match) {
    const hint = formatHint(rules.format, language);
    return refuse(`Enter a date as ${hint}`, `मिति ${hint} ढाँचामा लेख्नुहोस्`);
  }

  const year = Number(match[dayFirst ? 3 : 1]);
  const month = Number(match[2]);
  const dayOfMonth = Number(match[dayFirst ? 1 : 3]);
  if (month < 1 || month > 12) return refuse('Month or day is incorrect', 'महिना वा दिन गलत छ');

  const outOfRange = refuse('Date is out of the supported year range', 'मिति अपेक्षित वर्षहरूको सीमा बाहिर छ');
  const years = yearRangeOf(system);
  if (year < years.first || year > years.last) return outOfRange;
  const daysInMonth = system === 'ad' ? getTotalDaysInAdMonth(year, month) : getTotalDaysInBsMonth(year, month);
  if (dayOfMonth < 1 || dayOfMonth > daysInMonth) {
    return refuse('Day is invalid for this month', 'दिन मिलेन, महिनाको कुल दिन जाँच्नुहोस्');
  }

  const date = toCanonical(system, { year, month, dayOfMonth });
  if (!date) return outOfRange;
  if (!isSelectable(date, rules.min, rules.max, rules.isDateDisabled)) {
    return refuse('Date is not allowed', 'यो मिति छान्न दिइएको छैन');
  }
  return { date, error: '' };
}

/**
 * What the user is typing into a text element, held until it becomes the element's value, and why it
 * cannot when it is refused. The host renders again after every change.
 */
export class TypedDateText {
  /** Why the text is refused, in the element's language. Empty when it is not. */
  error = '';

  private readonly host: { requestUpdate(): void };
  private readonly rules: () => TypedDateRules;
  /** The text in the input, or `null` while the input shows the element's value. */
  private text: string | null = null;

  constructor(host: { requestUpdate(): void }, rules: () => TypedDateRules) {
    this.host = host;
    this.rules = rules;
  }

  /** What the input shows: the text being typed, or the element's `value` when there is none. */
  display(value: string): string {
    return this.text ?? writeTypedDate(parseIso(value), this.rules());
  }

  /** The date the input spells right now as `YYYY-MM-DD`, or empty when it is blank or refused. */
  valueAsTyped(value: string): string {
    const date = this.text === null ? parseIso(value) : readTypedDate(this.text, this.rules()).date;
    return date ? toIso(date) : '';
  }

  /** Follow a keystroke. */
  type(text: string): void {
    this.text = text;
    this.error = readTypedDate(text, this.rules()).error;
    this.host.requestUpdate();
  }

  /** Take the text as finished. Refused text stays in the input with its message. */
  commit(text: string): TypedCommit {
    const { date, error } = readTypedDate(text, this.rules());
    this.text = error ? text : null;
    this.error = error;
    this.host.requestUpdate();
    if (date) return { kind: 'date', date };
    return error ? { kind: 'refused', message: error } : { kind: 'blank' };
  }

  /** Drop what was typed, so the input shows the element's value again. */
  reset(): void {
    this.text = null;
    this.error = '';
  }
}
