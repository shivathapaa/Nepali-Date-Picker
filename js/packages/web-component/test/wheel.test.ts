/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { describe, it, expect, afterEach, beforeEach, vi } from 'vitest';
import { getAdMonthName, getTodayAd } from '@nepali-date-picker/core';
import '../src/index.js';
import type { NepaliWheelDatePicker } from '../src/index.js';
import type { NepaliDatePickerChangeDetail } from '../src/types.js';

type Part = 'year' | 'month' | 'day';

const ROW = 40;
const COLUMN = 200;
const PAD = (COLUMN - ROW) / 2;

async function mount(props: Record<string, unknown> = {}): Promise<NepaliWheelDatePicker> {
  const wheel = document.createElement('nepali-wheel-date-picker');
  Object.assign(wheel, props);
  document.body.appendChild(wheel);
  await wheel.updateComplete;
  return wheel;
}

const column = (wheel: NepaliWheelDatePicker, part: Part): HTMLElement =>
  wheel.renderRoot.querySelector<HTMLElement>(`.column[data-part="${part}"]`)!;

const options = (wheel: NepaliWheelDatePicker, part: Part): string[] =>
  [...column(wheel, part).querySelectorAll('.option')].map((option) => option.textContent!.trim());

const selected = (wheel: NepaliWheelDatePicker): string[] =>
  (['year', 'month', 'day'] as const).map(
    (part) => column(wheel, part).querySelector('[aria-selected="true"]')!.textContent!.trim(),
  );

const choose = async (wheel: NepaliWheelDatePicker, part: Part, text: string): Promise<void> => {
  const option = [...column(wheel, part).querySelectorAll<HTMLButtonElement>('.option')].find(
    (candidate) => candidate.textContent!.trim() === text,
  );
  if (!option) throw new Error(`the ${part} column does not offer "${text}"`);
  option.click();
  await wheel.updateComplete;
};

afterEach(() => {
  document.body.innerHTML = '';
});

describe('min and max on the wheel', () => {
  it('leave out the years, months and days beyond them', async () => {
    const wheel = await mount({ min: '2080-11-05', max: '2082-02-10', value: '2081-06-15' });
    expect(options(wheel, 'year')).toEqual(['2080', '2081', '2082']);
    expect(options(wheel, 'month')).toHaveLength(12);

    await choose(wheel, 'year', '2080');
    expect(options(wheel, 'month')).toEqual(['Falgun', 'Chaitra']);
    expect(options(wheel, 'day')[0]).toBe('5');

    await choose(wheel, 'year', '2082');
    expect(options(wheel, 'month')).toEqual(['Baisakh', 'Jestha']);
    expect(options(wheel, 'day').at(-1)).toBe('10');
  });

  it('report the nearest date they allow when a choice would pass them', async () => {
    const wheel = await mount({ min: '2080-11-05', max: '2082-02-10', value: '2081-06-15' });
    const reported: string[] = [];
    wheel.addEventListener('change', (e) => reported.push((e as CustomEvent<NepaliDatePickerChangeDetail>).detail.bsIso));
    await choose(wheel, 'year', '2080');
    await choose(wheel, 'year', '2082');
    expect(reported).toEqual(['2080-11-05', '2082-02-10']);
  });

  it('start the wheels on the nearest date they allow, without setting the value', async () => {
    const early = await mount({ min: '2090-03-04' });
    expect(selected(early)).toEqual(['2090', 'Asar', '4']);
    expect(early.value).toBe('');
    const late = await mount({ max: '2070-01-02', value: '2081-05-24' });
    expect(selected(late)).toEqual(['2070', 'Baisakh', '2']);
    expect(late.value).toBe('2081-05-24');
  });

  it('hold the same days when the wheels spin in the Gregorian calendar', async () => {
    // 2081-05-24 is 2024-09-09.
    const wheel = await mount({ min: '2081-05-24', max: '2081-05-24', calendarSystem: 'ad' });
    expect(selected(wheel)).toEqual(['2024', 'September', '9']);
    expect([options(wheel, 'year'), options(wheel, 'month'), options(wheel, 'day')]).toEqual([['2024'], ['September'], ['9']]);
  });

  it('leave one day when they contradict each other', async () => {
    const wheel = await mount({ min: '2081-05-24', max: '2081-05-01' });
    expect(selected(wheel)).toEqual(['2081', 'Bhadra', '24']);
    expect(options(wheel, 'day')).toEqual(['24']);
  });
});

describe('the Gregorian wheel', () => {
  it('offers only days that have a Bikram Sambat date', async () => {
    const wheel = await mount({ calendarSystem: 'ad', value: '1970-01-01' });
    expect(selected(wheel)).toEqual(['1913', 'April', '13']);
    expect(options(wheel, 'month')[0]).toBe('April');
    expect(options(wheel, 'day')[0]).toBe('13');
  });

  it('starts on today, and keeps its day when the calendar is changed from outside', async () => {
    const today = getTodayAd();
    const written = [String(today.year), getAdMonthName(today.month, 'full', 'en'), String(today.dayOfMonth)];
    expect(selected(await mount({ calendarSystem: 'ad' }))).toEqual(written);

    const wheel = await mount();
    wheel.calendarSystem = 'ad';
    await wheel.updateComplete;
    expect(selected(wheel)).toEqual(written);

    // 2081-05-24 is 2024-09-09.
    const holding = await mount({ value: '2081-05-24' });
    holding.calendarSystem = 'ad';
    await holding.updateComplete;
    expect(selected(holding)).toEqual(['2024', 'September', '9']);
    holding.calendarSystem = 'bs';
    await holding.updateComplete;
    expect(selected(holding)).toEqual(['2081', 'Bhadra', '24']);
  });

  it('ends in 2043, the last Gregorian year that converts back, although 2100 runs past it', async () => {
    // 2100-12-01 is in March 2044.
    const wheel = await mount({ calendarSystem: 'ad', value: '2100-12-01' });
    expect(options(wheel, 'year').at(-1)).toBe('2043');
    expect(selected(wheel)).toEqual(['2043', 'December', '31']);

    const reported: string[] = [];
    wheel.addEventListener('change', (e) => reported.push((e as CustomEvent<NepaliDatePickerChangeDetail>).detail.adIso));
    await choose(wheel, 'day', '30');
    expect(reported).toEqual(['2043-12-30']);
  });

  it('stays on the last day it can report when `min` lies beyond it', async () => {
    const wheel = await mount({ calendarSystem: 'ad', min: '2100-12-01' });
    expect(selected(wheel)).toEqual(['2043', 'December', '31']);
    expect(options(wheel, 'year')).toEqual(['2043']);
  });
});

describe('a disabled wheel', () => {
  it('takes no tab stop and ignores the arrow keys', async () => {
    const wheel = await mount({ value: '2081-05-24', disabled: true });
    expect(column(wheel, 'day').tabIndex).toBe(-1);
    column(wheel, 'day').dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true }));
    expect(wheel.value).toBe('2081-05-24');
  });
});

// jsdom lays nothing out, so the rows get the sizes a browser gives them.
describe('spinning a column', () => {
  let reported: string[];

  const rowsOf = (element: HTMLElement): HTMLElement[] => [
    ...element.closest('.column')!.querySelectorAll<HTMLElement>('.option'),
  ];

  const spin = (wheel: NepaliWheelDatePicker, part: Part, text: string): void => {
    column(wheel, part).scrollTop = options(wheel, part).indexOf(text) * ROW;
    column(wheel, part).dispatchEvent(new Event('scroll'));
  };

  const touch = (wheel: NepaliWheelDatePicker, name: string, fingers: number): void => {
    column(wheel, 'day').dispatchEvent(Object.assign(new Event(name), { touches: Array.from({ length: fingers }) }));
  };

  beforeEach(() => {
    vi.useFakeTimers();
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(COLUMN);
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(ROW);
    vi.spyOn(HTMLElement.prototype, 'offsetTop', 'get').mockImplementation(function (this: HTMLElement) {
      return PAD + rowsOf(this).indexOf(this) * ROW;
    });
    reported = [];
  });

  afterEach(() => {
    vi.useRealTimers();
    vi.restoreAllMocks();
  });

  const listen = (wheel: NepaliWheelDatePicker): void =>
    wheel.addEventListener('change', (e) => reported.push((e as CustomEvent<NepaliDatePickerChangeDetail>).detail.bsIso));

  it('picks the value it stops on, once', async () => {
    const wheel = await mount({ value: '2081-05-24' });
    listen(wheel);
    for (const month of ['Asoj', 'Kartik', 'Mangsir']) {
      spin(wheel, 'month', month);
      vi.advanceTimersByTime(50);
    }
    expect(reported).toEqual([]);
    vi.advanceTimersByTime(200);
    await wheel.updateComplete;
    expect(reported).toEqual(['2081-08-24']);
    expect(selected(wheel)).toEqual(['2081', 'Mangsir', '24']);
  });

  it('says nothing when it stops where it was', async () => {
    const wheel = await mount({ value: '2081-05-24' });
    listen(wheel);
    spin(wheel, 'day', '24');
    vi.advanceTimersByTime(500);
    expect(reported).toEqual([]);
  });

  it('waits for the finger resting on it', async () => {
    const wheel = await mount({ value: '2081-05-24' });
    listen(wheel);
    touch(wheel, 'touchstart', 1);
    spin(wheel, 'day', '28');
    vi.advanceTimersByTime(2000);
    expect(reported).toEqual([]);
    touch(wheel, 'touchend', 0);
    vi.advanceTimersByTime(200);
    expect(reported).toEqual(['2081-05-28']);
  });

  it('centres the selected values itself, so nothing around the wheel scrolls', async () => {
    const scrollIntoView = vi.fn();
    Object.defineProperty(HTMLElement.prototype, 'scrollIntoView', { value: scrollIntoView, configurable: true });
    const wheel = await mount({ value: '2081-05-24' });
    expect(column(wheel, 'year').scrollTop).toBe((2081 - 1970) * ROW);
    expect(column(wheel, 'month').scrollTop).toBe(4 * ROW);
    expect(column(wheel, 'day').scrollTop).toBe(23 * ROW);
    expect(scrollIntoView).not.toHaveBeenCalled();
    Reflect.deleteProperty(HTMLElement.prototype, 'scrollIntoView');
  });

  it('is left alone while another column settles', async () => {
    const wheel = await mount({ value: '2081-05-24' });
    spin(wheel, 'year', '2085');
    vi.advanceTimersByTime(100);
    spin(wheel, 'month', 'Magh');
    vi.advanceTimersByTime(30);
    await wheel.updateComplete;
    expect(selected(wheel)[0]).toBe('2085');
    expect(column(wheel, 'month').scrollTop).toBe(9 * ROW);
    vi.advanceTimersByTime(200);
    await wheel.updateComplete;
    expect(wheel.value).toBe('2085-10-24');
  });
});
