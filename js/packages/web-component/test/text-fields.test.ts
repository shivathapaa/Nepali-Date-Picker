/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { describe, it, expect, afterEach } from 'vitest';
import '../src/index.js';
import type { NepaliDateField, NepaliDatePickerDocked, NepaliDateRangeField } from '../src/index.js';

type TextElement = NepaliDateField | NepaliDatePickerDocked;

async function mount<T extends HTMLElement & { updateComplete: Promise<unknown> }>(
  tag: string,
  attributes: Record<string, string> = {},
): Promise<T> {
  const element = document.createElement(tag) as T;
  for (const [name, value] of Object.entries(attributes)) element.setAttribute(name, value);
  document.body.appendChild(element);
  await element.updateComplete;
  return element;
}

const inputOf = (element: { renderRoot: ParentNode }): HTMLInputElement => element.renderRoot.querySelector('input')!;

/** Every event an element reports, by name, with what it says. */
function record(element: HTMLElement): string[] {
  const log: string[] = [];
  for (const type of ['change', 'clear', 'invalid']) {
    element.addEventListener(type, (event) => {
      const detail = (event as CustomEvent).detail as Record<string, unknown> | null;
      log.push(detail ? `${type} ${String(detail.bsIso ?? detail.message ?? `${detail.startBsIso}..${detail.endBsIso}`)}` : type);
    });
  }
  return log;
}

/** Type as a user does: `input` on every keystroke, `change` on leaving the field. */
async function type(element: TextElement, text: string, leave = true): Promise<void> {
  const input = inputOf(element);
  input.value = text;
  input.dispatchEvent(new Event('input', { bubbles: true, composed: true }));
  await element.updateComplete;
  if (!leave) return;
  input.dispatchEvent(new Event('change', { bubbles: true }));
  await element.updateComplete;
}

afterEach(() => {
  document.body.innerHTML = '';
});

describe.each(['nepali-date-field', 'nepali-date-picker-docked'])('typing into <%s>', (tag) => {
  const message = (element: TextElement): string => element.renderRoot.querySelector('.error')?.textContent ?? '';

  it('reports what the text spells on every keystroke, before the value changes', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24' });
    const typed: string[] = [];
    element.addEventListener('input', () => typed.push(element.typedValue));

    expect(element.typedValue).toBe('2081-05-24');
    for (const text of ['2081/06', '2081/06/1', '2081/06/10', '2081/06/40', '']) await type(element, text, false);
    expect(typed).toEqual(['', '2081-06-01', '2081-06-10', '', '']);
    expect(element.value).toBe('2081-05-24');
  });

  it('empties the value when the text is emptied, and says so', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24' });
    const log = record(element);
    await type(element, '');
    expect(element.value).toBe('');
    expect(inputOf(element).value).toBe('');
    await type(element, '');
    expect(log).toEqual(['clear']);
  });

  it('keeps refused text on screen with its message, and drops both for a new value', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24' });
    const log = record(element);
    await type(element, '2081-13-01');
    expect(log).toEqual(['invalid Month or day is incorrect']);
    expect(message(element)).toBe('Month or day is incorrect');
    expect(inputOf(element).value).toBe('2081-13-01');
    expect(inputOf(element).getAttribute('aria-invalid')).toBe('true');
    expect(element.value).toBe('2081-05-24');

    element.value = '2081-06-01';
    await element.updateComplete;
    expect(message(element)).toBe('');
    expect(inputOf(element).value).toBe('2081-06-01');
    expect(inputOf(element).getAttribute('aria-invalid')).toBe('false');
  });

  it('describes the input by its message while there is one', async () => {
    const element = await mount<TextElement>(tag);
    expect(inputOf(element).hasAttribute('aria-describedby')).toBe(false);
    await type(element, 'soon');
    const id = inputOf(element).getAttribute('aria-describedby')!;
    expect(element.renderRoot.querySelector(`#${id}`)?.textContent?.trim()).toBe('Enter a date as YYYY/MM/DD');
  });

  it('reads and writes the order it is given', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24', format: 'dd/mm/yyyy' });
    expect(inputOf(element).value).toBe('24/05/2081');
    expect(inputOf(element).placeholder).toBe('DD/MM/YYYY');
    await type(element, '3-6-2081');
    expect(element.value).toBe('2081-06-03');
    expect(inputOf(element).value).toBe('03/06/2081');
    await type(element, '2081/06/10');
    expect(message(element)).toBe('Enter a date as DD/MM/YYYY');
  });

  it('names the order in Nepali too', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24', format: 'dd-mm-yyyy', language: 'ne' });
    expect(inputOf(element).value).toBe('२४-०५-२०८१');
    expect(inputOf(element).placeholder).toBe('दिन-महिना-वर्ष');
    await type(element, 'भोलि');
    expect(message(element)).toBe('मिति दिन-महिना-वर्ष ढाँचामा लेख्नुहोस्');
  });

  it('writes the way it always has when no order is given', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24', format: 'whatever' });
    expect(inputOf(element).value).toBe('2081-05-24');
    expect(inputOf(element).placeholder).toBe('YYYY/MM/DD');
  });

  it('shows supporting text until a message takes its place', async () => {
    const element = await mount<TextElement>(tag, { 'supporting-text': 'As on your citizenship' });
    const supporting = (): string | undefined => element.renderRoot.querySelector('.supporting')?.textContent ?? undefined;
    expect(supporting()).toBe('As on your citizenship');
    expect(inputOf(element).hasAttribute('aria-describedby')).toBe(true);
    await type(element, 'soon');
    expect(supporting()).toBeUndefined();
    await type(element, '2081/06/10');
    expect(supporting()).toBe('As on your citizenship');
  });

  it('draws the error state an app asks for, whatever it holds', async () => {
    const element = await mount<TextElement>(tag, { value: '2081-05-24', error: '' });
    expect(inputOf(element).getAttribute('aria-invalid')).toBe('true');
    expect(element.renderRoot.querySelector('.invalid input')).not.toBeNull();
    element.error = false;
    await element.updateComplete;
    expect(inputOf(element).getAttribute('aria-invalid')).toBe('false');
    expect(element.renderRoot.querySelector('.invalid input')).toBeNull();
  });

  it('takes its own placeholder and can be read-only', async () => {
    const element = await mount<TextElement>(tag, { placeholder: 'Joined on', readonly: '' });
    expect(inputOf(element).placeholder).toBe('Joined on');
    expect(inputOf(element).readOnly).toBe(true);
  });
});

describe('<nepali-date-picker-docked> beyond typing', () => {
  it('commits once for Enter and the change event that follows it', async () => {
    const docked = await mount<NepaliDatePickerDocked>('nepali-date-picker-docked');
    const log = record(docked);
    const input = inputOf(docked);
    input.value = '2081/05/24';
    input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
    input.dispatchEvent(new Event('change', { bubbles: true }));
    expect(log).toEqual(['change 2081-05-24']);
  });

  it('refuses once for Enter and the change event that follows it', async () => {
    const docked = await mount<NepaliDatePickerDocked>('nepali-date-picker-docked');
    const log = record(docked);
    const input = inputOf(docked);
    for (let attempt = 0; attempt < 2; attempt += 1) {
      input.value = 'soon';
      input.dispatchEvent(new Event('input', { bubbles: true, composed: true }));
      input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
      input.dispatchEvent(new Event('change', { bubbles: true }));
    }
    // Typed twice, so refused twice, and not once more for leaving the field.
    expect(log).toEqual(Array(2).fill('invalid Enter a date as YYYY/MM/DD'));
  });

  it('drops refused text when a day is picked from the calendar', async () => {
    const docked = await mount<NepaliDatePickerDocked>('nepali-date-picker-docked', { value: '2081-05-24' });
    await type(docked, 'soon');
    docked.renderRoot.querySelector<HTMLButtonElement>('.icon-button')!.click();
    await docked.updateComplete;
    docked.renderRoot.querySelector<HTMLButtonElement>('.day.selected')!.click();
    await docked.updateComplete;
    expect(inputOf(docked).value).toBe('2081-05-24');
    expect(docked.renderRoot.querySelector('.error')).toBeNull();
  });

  it('keeps the calendar shut while it is read-only', async () => {
    const docked = await mount<NepaliDatePickerDocked>('nepali-date-picker-docked', { readonly: '' });
    expect(docked.renderRoot.querySelector<HTMLButtonElement>('.icon-button')!.disabled).toBe(true);
  });
});

describe('<nepali-date-range-field>', () => {
  const side = (element: NepaliDateRangeField, name: 'start' | 'end'): NepaliDateField =>
    element.renderRoot.querySelector<NepaliDateField>(`.${name}`)!;

  it('reports a side that was emptied as null, once', async () => {
    const element = await mount<NepaliDateRangeField>('nepali-date-range-field', { start: '2081-05-10', end: '2081-05-20' });
    const log = record(element);
    await type(side(element, 'end'), '');
    expect(element.end).toBe('');
    await type(side(element, 'start'), '');
    expect(log).toEqual(['change 2081-05-10..null', 'change null..null']);
  });

  it('answers with its value before it is on the page', () => {
    const element = document.createElement('nepali-date-range-field');
    element.start = '2081-05-10';
    expect([element.typedStart, element.typedEnd]).toEqual(['2081-05-10', '']);
  });

  it('follows both sides on every keystroke', async () => {
    const element = await mount<NepaliDateRangeField>('nepali-date-range-field', { start: '2081-05-10' });
    expect([element.typedStart, element.typedEnd]).toEqual(['2081-05-10', '']);
    await type(side(element, 'end'), '2081/05/20', false);
    expect([element.typedStart, element.typedEnd]).toEqual(['2081-05-10', '2081-05-20']);
    // Before the start, so not an accepted end.
    await type(side(element, 'end'), '2081/05/02', false);
    expect(element.typedEnd).toBe('');
    expect(element.end).toBe('');
  });

  it('hands its options to both sides', async () => {
    const element = await mount<NepaliDateRangeField>('nepali-date-range-field', {
      start: '2081-05-10',
      format: 'dd/mm/yyyy',
      readonly: '',
      'end-error': '',
      'supporting-text': 'Both days included',
    });
    element.isDateDisabled = (date) => date.dayOfMonth === 1;
    await element.updateComplete;
    for (const name of ['start', 'end'] as const) await side(element, name).updateComplete;

    expect(inputOf(side(element, 'start')).value).toBe('10/05/2081');
    expect([side(element, 'start').readOnly, side(element, 'end').readOnly]).toEqual([true, true]);
    expect([side(element, 'start').error, side(element, 'end').error]).toEqual([false, true]);
    expect(side(element, 'end').isDateDisabled?.({ year: 2081, month: 5, dayOfMonth: 1 })).toBe(true);
    expect(element.renderRoot.querySelector('.supporting')?.textContent).toBe('Both days included');
  });
});
