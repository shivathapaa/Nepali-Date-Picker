/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { describe, it, expect, afterEach } from 'vitest';
import '../src/index.js';
import type { NepaliDatePicker } from '../src/index.js';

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

afterEach(() => {
  document.body.innerHTML = '';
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
