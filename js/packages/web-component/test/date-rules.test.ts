/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { describe, it, expect, afterEach } from 'vitest';
import '../src/index.js';
import type {
  NepaliDateField,
  NepaliDatePicker,
  NepaliDatePickerDialog,
  NepaliDatePickerDocked,
  NepaliDateRangePicker,
} from '../src/index.js';
import type { CalendarDate, NepaliDatePickerChangeDetail } from '../src/types.js';

type Picker = HTMLElement & { renderRoot: ParentNode; updateComplete: Promise<unknown> };

async function mount<T extends Picker>(tag: string, props: Record<string, unknown> = {}): Promise<T> {
  const element = document.createElement(tag) as T;
  Object.assign(element, props);
  document.body.appendChild(element);
  await element.updateComplete;
  return element;
}

function cell(root: ParentNode, day: number): HTMLButtonElement {
  const found = [...root.querySelectorAll<HTMLButtonElement>('button.day:not(.adjacent)')].find(
    (button) => button.textContent?.trim() === String(day),
  );
  if (!found) throw new Error(`no day cell "${day}"`);
  return found;
}

const refused = (root: ParentNode): number[] =>
  [...root.querySelectorAll('button.day[aria-disabled="true"]')].map((button) => Number(button.textContent));

/** The Tuesdays of Bhadra 2081, which starts on a Saturday. */
const isTuesday = (date: CalendarDate): boolean => (date.dayOfMonth + 6) % 7 === 3;

afterEach(() => {
  document.body.innerHTML = '';
});

describe('isDateDisabled', () => {
  it('disables the days it refuses and leaves the rest selectable', async () => {
    const picker = await mount<NepaliDatePicker>('nepali-date-picker', {
      value: '2081-05-24',
      isDateDisabled: (date: CalendarDate) => date.dayOfMonth % 10 === 0,
    });
    const picked: string[] = [];
    picker.addEventListener('change', (e) => picked.push((e as CustomEvent<NepaliDatePickerChangeDetail>).detail.bsIso));

    expect(refused(picker.renderRoot)).toEqual([10, 20, 30]);
    cell(picker.renderRoot, 20).click();
    cell(picker.renderRoot, 21).click();
    expect(picked).toEqual(['2081-05-21']);
  });

  it('adds to min and max rather than replacing them', async () => {
    const seen = new Set<string>();
    const picker = await mount<NepaliDatePicker>('nepali-date-picker', {
      value: '2081-05-12',
      min: '2081-05-05',
      max: '2081-05-25',
      isDateDisabled: (date: CalendarDate) => {
        seen.add(`${date.year}-${date.month}-${date.dayOfMonth}`);
        return date.dayOfMonth === 15;
      },
    });
    expect(refused(picker.renderRoot)).toEqual([1, 2, 3, 4, 15, 26, 27, 28, 29, 30, 31]);
    expect(seen.has('2081-5-4')).toBe(false);
    expect(seen.has('2081-5-5')).toBe(true);
  });

  it('is asked about the Bikram Sambat date behind a Gregorian cell', async () => {
    const picker = await mount<NepaliDatePicker>('nepali-date-picker', {
      value: '2081-05-24',
      calendarSystem: 'ad',
      isDateDisabled: (date: CalendarDate) => date.month === 5 && date.dayOfMonth === 24,
    });
    // 2081-05-24 is 2024-09-09.
    expect(refused(picker.renderRoot)).toEqual([9]);
  });

  it('applies when it is set after the calendar is on screen', async () => {
    const picker = await mount<NepaliDatePicker>('nepali-date-picker', { value: '2081-05-24' });
    expect(refused(picker.renderRoot)).toEqual([]);
    picker.isDateDisabled = (date) => date.dayOfMonth === 1;
    await picker.updateComplete;
    expect(refused(picker.renderRoot)).toEqual([1]);
    picker.isDateDisabled = undefined;
    await picker.updateComplete;
    expect(refused(picker.renderRoot)).toEqual([]);
  });

  it('keeps a refused day from starting or ending a range, but not from falling inside one', async () => {
    const picker = await mount<NepaliDateRangePicker>('nepali-date-range-picker', {
      start: '2081-05-02',
      isDateDisabled: (date: CalendarDate) => date.dayOfMonth === 5,
    });
    cell(picker.renderRoot, 5).click();
    expect(picker.end).toBe('');
    cell(picker.renderRoot, 8).click();
    await picker.updateComplete;
    expect([picker.start, picker.end]).toEqual(['2081-05-02', '2081-05-08']);
    expect(cell(picker.renderRoot, 5).classList.contains('in-range')).toBe(true);
  });

  it('reaches the dialog and the docked calendar', async () => {
    const isDateDisabled = isTuesday;
    const dialog = await mount<NepaliDatePickerDialog>('nepali-date-picker-dialog', {
      open: true,
      value: '2081-05-24',
      isDateDisabled,
    });
    const docked = await mount<NepaliDatePickerDocked>('nepali-date-picker-docked', { value: '2081-05-24', isDateDisabled });
    docked.renderRoot.querySelector<HTMLButtonElement>('.icon-button')!.click();
    await docked.updateComplete;
    expect(refused(dialog.renderRoot)).toEqual([4, 11, 18, 25]);
    expect(refused(docked.renderRoot)).toEqual([4, 11, 18, 25]);
  });

  it('refuses the date in a text field too', async () => {
    const field = await mount<NepaliDateField>('nepali-date-field', {
      isDateDisabled: (date: CalendarDate) => date.dayOfMonth === 24,
    });
    const input = field.renderRoot.querySelector('input')!;
    input.value = '2081/05/24';
    input.dispatchEvent(new Event('change'));
    await field.updateComplete;
    expect(field.value).toBe('');
    expect(field.renderRoot.querySelector('.error')?.textContent).toBe('Date is not allowed');
  });
});

describe('a disabled calendar', () => {
  it('keeps its selection when a day is activated from the keyboard', async () => {
    const picker = await mount<NepaliDatePicker>('nepali-date-picker', { value: '2081-05-24', disabled: true });
    cell(picker.renderRoot, 10).click();
    await picker.updateComplete;
    expect(picker.value).toBe('2081-05-24');
    expect(picker.renderRoot.querySelector('.day.selected')?.textContent?.trim()).toBe('24');
  });
});
