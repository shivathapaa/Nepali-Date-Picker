/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { describe, it, expect, afterEach } from 'vitest';
import type { LitElement } from 'lit';
import '../src/index.js';
import type { NepaliDatePickerDialog } from '../src/index.js';

type Rgb = [number, number, number];

/** The least contrast WCAG AA accepts for text at the calendar's size. */
const READABLE = 4.5;

/** One day of every kind, with the 11th closed by the weekly rule. */
const MARKS = {
  'weekly-off-days': '7',
  events: JSON.stringify([
    { date: '2083-09-10', name: 'Festival', kind: 'religious' },
    { date: '2083-09-12', name: 'District day', kind: 'regional' },
    { date: '2083-09-13', name: 'Observance', kind: 'observance' },
    { date: '2083-09-15', name: 'Public holiday', kind: 'governmentPublic' },
  ]),
};
const MARKED_DAYS = [10, 11, 12, 13, 15];

function iso(day: number): string {
  return `2083-09-${String(day).padStart(2, '0')}`;
}

async function mount<T extends LitElement>(tag: string, attrs: Record<string, string>): Promise<T> {
  const el = document.createElement(tag) as T;
  for (const [key, value] of Object.entries(attrs)) el.setAttribute(key, value);
  document.body.appendChild(el);
  await el.updateComplete;
  return el;
}

function dayCell(el: LitElement, day: number): HTMLElement {
  return el.renderRoot.querySelectorAll<HTMLElement>('button.day:not(.adjacent)')[day - 1]!;
}

/**
 * Puts the pointer on an element. jsdom never hovers, so the rules for it are pointed at a class. Fails
 * when that leaves the element's background as it was, which would measure the resting colours again.
 */
function hover(element: Element): void {
  const root = element.getRootNode() as ShadowRoot;
  const resting = getComputedStyle(element).backgroundColor;
  root.adoptedStyleSheets = root.adoptedStyleSheets.map((sheet) => {
    const hovered = new CSSStyleSheet();
    hovered.replaceSync([...sheet.cssRules].map((rule) => rule.cssText).join('\n').replaceAll(':hover', '.hovered'));
    return hovered;
  });
  element.classList.add('hovered');
  expect(getComputedStyle(element).backgroundColor).not.toBe(resting);
}

/** A computed colour, and how much of what lies beneath it covers. */
function parse(color: string): { channels: Rgb; alpha: number } {
  const [red, green, blue, alpha = 1] = color.match(/[\d.]+/g)!.map(Number);
  const scale = color.startsWith('color(') ? 255 : 1;
  return { channels: [red! * scale, green! * scale, blue! * scale], alpha };
}

/** What an element is drawn on, taking in each translucent background down to the first solid one. */
function backgroundOf(element: Element): Rgb {
  const { channels, alpha } = parse(getComputedStyle(element).backgroundColor);
  if (alpha === 1) return channels;
  const parent = element.parentElement ?? (element.getRootNode() as ShadowRoot).host;
  return backgroundOf(parent).map((under, index) => channels[index]! * alpha + under * (1 - alpha)) as Rgb;
}

function luminance(channels: Rgb): number {
  const [red, green, blue] = channels.map((channel) => {
    const value = channel / 255;
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * red! + 0.7152 * green! + 0.0722 * blue!;
}

function contrastOf(element: Element): number {
  const text = luminance(parse(getComputedStyle(element).color).channels);
  const background = luminance(backgroundOf(element));
  return (Math.max(text, background) + 0.05) / (Math.min(text, background) + 0.05);
}

afterEach(() => {
  document.body.innerHTML = '';
});

describe('contrast of the default theme', () => {
  it('keeps a marked day readable at rest and under the pointer', async () => {
    const el = await mount('nepali-date-picker', { ...MARKS, value: iso(20) });
    for (const day of MARKED_DAYS) {
      expect(contrastOf(dayCell(el, day)), `day ${day}`).toBeGreaterThanOrEqual(READABLE);
      hover(dayCell(el, day));
      expect(contrastOf(dayCell(el, day)), `day ${day} hovered`).toBeGreaterThanOrEqual(READABLE);
    }
  });

  // The default religious colour is the accent itself, so on a selected day it would hide the number.
  it.each(MARKED_DAYS)('keeps marked day %i readable when it is selected or ends a range', async (day) => {
    const picker = await mount('nepali-date-picker', { ...MARKS, value: iso(day) });
    const range = await mount('nepali-date-range-picker', { ...MARKS, start: iso(1), end: iso(day) });

    expect(dayCell(picker, day).classList).toContain('selected');
    expect(contrastOf(dayCell(picker, day))).toBeGreaterThanOrEqual(READABLE);
    expect(dayCell(range, day).classList).toContain('range-end');
    expect(contrastOf(dayCell(range, day))).toBeGreaterThanOrEqual(READABLE);
  });

  it('keeps a marked day readable inside a range', async () => {
    const el = await mount('nepali-date-range-picker', { ...MARKS, start: iso(8), end: iso(16) });
    for (const day of MARKED_DAYS) {
      expect(dayCell(el, day).classList).toContain('in-range');
      expect(contrastOf(dayCell(el, day)), `day ${day}`).toBeGreaterThanOrEqual(READABLE);
    }
  });

  it.each(['nepali-date-picker', 'nepali-wheel-date-picker'])('keeps the switch in %s readable at rest and under the pointer', async (tag) => {
    const el = await mount(tag, { 'show-calendar-toggle': '' });
    const [selected, unselected] = el.renderRoot.querySelectorAll('.segment');

    expect(contrastOf(selected!)).toBeGreaterThanOrEqual(READABLE);
    expect(contrastOf(unselected!)).toBeGreaterThanOrEqual(READABLE);
    hover(unselected!);
    expect(contrastOf(unselected!)).toBeGreaterThanOrEqual(READABLE);
  });

  it('keeps the Today link and the dialog buttons readable at rest and under the pointer', async () => {
    const picker = await mount('nepali-date-picker', { value: iso(20) });
    const dialog = await mount<NepaliDatePickerDialog>('nepali-date-picker-dialog', { value: iso(20) });
    dialog.open = true;
    await dialog.updateComplete;
    const links = [picker.renderRoot.querySelector('.link')!, ...dialog.renderRoot.querySelectorAll('.actions button')];

    expect(links.length).toBeGreaterThan(1);
    for (const link of links) {
      expect(contrastOf(link), link.textContent!.trim()).toBeGreaterThanOrEqual(READABLE);
      hover(link);
      expect(contrastOf(link), `${link.textContent!.trim()} hovered`).toBeGreaterThanOrEqual(READABLE);
    }
  });
});
