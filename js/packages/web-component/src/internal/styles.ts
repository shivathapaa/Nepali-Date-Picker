/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

import { css } from 'lit';

/** Themeable design tokens. Every element exposes the same `--ndp-*` custom properties. */
export const tokens = css`
  :host {
    --_ndp-font: var(--ndp-font, system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif);
    --_ndp-bg: var(--ndp-bg, #ffffff);
    --_ndp-text: var(--ndp-text, #1b1b1f);
    --_ndp-muted: var(--ndp-muted, #6b6b70);
    --_ndp-accent: var(--ndp-accent, #2f6fed);
    --_ndp-on-accent: var(--ndp-on-accent, #ffffff);
    --_ndp-hover: var(--ndp-hover, rgba(47, 111, 237, 0.12));
    --_ndp-in-range: var(--ndp-in-range, rgba(47, 111, 237, 0.14));
    --_ndp-today-ring: var(--ndp-today-ring, #2f6fed);
    --_ndp-border: var(--ndp-border, #d3d4d8);
    --_ndp-error: var(--ndp-error, #ba1a1a);
    --_ndp-weekly-off: var(--ndp-weekly-off, #ba1a1a);
    --_ndp-holiday-public: var(--ndp-holiday-public, #ba1a1a);
    --_ndp-holiday-religious: var(--ndp-holiday-religious, #2f6fed);
    --_ndp-holiday-regional: var(--ndp-holiday-regional, #7a5ea8);
    --_ndp-holiday-observance: var(--ndp-holiday-observance, #6b6b70);
    --_ndp-holiday-container: var(--ndp-holiday-container, rgba(186, 26, 26, 0.12));
    --_ndp-radius: var(--ndp-radius, 12px);
    font-family: var(--_ndp-font);
    color: var(--_ndp-text);
    box-sizing: border-box;
  }
  *,
  *::before,
  *::after {
    box-sizing: border-box;
  }
`;

/** The month calendar (header, weekday row, day grid, footer). Shared by every calendar-based element. */
export const calendarStyles = css`
  /* A marked day takes one colour. A selected day and both ends of a range keep the on-accent number
     instead, with their dots repainted to match. Between those ends, and under the pointer, the colour
     leans towards the text, which keeps the number readable on the wash in light and dark themes. */
  .day.weekly-off { --_ndp-mark: var(--_ndp-weekly-off); }
  .day.kind-governmentPublic { --_ndp-mark: var(--_ndp-holiday-public); }
  .day.kind-religious { --_ndp-mark: var(--_ndp-holiday-religious); }
  .day.kind-regional { --_ndp-mark: var(--_ndp-holiday-regional); }
  .day.kind-observance { --_ndp-mark: var(--_ndp-holiday-observance); }
  .day.marked:not(.selected, .range-start, .range-end) { color: var(--_ndp-mark); }
  .day.marked.in-range:not(.selected, .range-start, .range-end),
  .day.marked:hover:not([aria-disabled='true']):not(.selected, .range-start, .range-end, .adjacent) {
    color: color-mix(in srgb, var(--_ndp-mark) 80%, var(--_ndp-text));
  }
  .day.marked.tinted { background: var(--_ndp-holiday-container); }

  .day { position: relative; }

  .event-dots {
    position: absolute;
    bottom: 4px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    gap: 2px;
    pointer-events: none;
  }

  .day.dual .event-dots { left: 6px; transform: none; }

  .event-dot {
    width: 4px;
    height: 4px;
    border-radius: 50%;
    background: var(--_ndp-holiday-observance);
  }

  .event-dot[data-kind='governmentPublic'] { background: var(--_ndp-holiday-public); }
  .event-dot[data-kind='religious'] { background: var(--_ndp-holiday-religious); }
  .event-dot[data-kind='regional'] { background: var(--_ndp-holiday-regional); }

  .day.selected .event-dot,
  .day.range-start .event-dot,
  .day.range-end .event-dot { background: var(--_ndp-on-accent); }

  .surface {
    background: var(--_ndp-bg);
    border-radius: var(--_ndp-radius);
    padding: 12px;
    user-select: none;
  }
  .header {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 8px;
  }
  .label {
    flex: 1;
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 6px;
    font-weight: 600;
    font-size: 0.95rem;
  }
  /* A full basis is what drops the second line under the month name instead of beside it. */
  .secondary-month {
    flex-basis: 100%;
    color: var(--_ndp-muted);
    font-size: 0.72rem;
    font-weight: 500;
  }
  button {
    font: inherit;
    color: inherit;
    background: transparent;
    border: 0;
    cursor: pointer;
    border-radius: 999px;
  }
  select {
    font: inherit;
    color: inherit;
    background: transparent;
    border: 1px solid var(--_ndp-border);
    border-radius: 8px;
    padding: 2px 4px;
    cursor: pointer;
  }
  .nav {
    width: 32px;
    height: 32px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-size: 1.1rem;
    line-height: 1;
  }
  .nav:hover:not(:disabled) {
    background: var(--_ndp-hover);
  }
  .nav:disabled {
    opacity: 0.35;
    cursor: default;
  }
  [role='grid'] {
    display: flex;
    flex-direction: column;
    gap: 2px;
  }
  [role='grid'] [role='row'] {
    display: grid;
    grid-template-columns: repeat(7, 1fr);
    gap: 2px;
  }
  .weekday {
    text-align: center;
    font-size: 0.72rem;
    font-weight: 600;
    color: var(--_ndp-muted);
    padding: 4px 0;
  }
  .day {
    aspect-ratio: 1;
    min-width: 36px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-size: 0.9rem;
    border-radius: 999px;
    position: relative;
  }
  /* A selected day and both ends of a range keep their accent under the pointer, so the on-accent
     number stays readable. */
  .day:hover:not([aria-disabled='true']):not(.selected, .range-start, .range-end) {
    background: var(--_ndp-hover);
  }
  .day:focus-visible {
    outline: 2px solid var(--_ndp-accent);
    outline-offset: 1px;
  }
  .day[aria-disabled='true'] {
    color: var(--_ndp-muted);
    opacity: 0.4;
    cursor: default;
  }
  /* A neighbouring month's day is drawn in the muted colour, which keeps text contrast, so it reads
     as context around the displayed month. A selected, range-end or in-range day keeps its own
     colours, and event colours give way on it while its dots stay. */
  .day.adjacent:not(.selected, .range-start, .range-end, .in-range) {
    color: var(--_ndp-muted);
  }
  /* A cell carrying two dates is a rounded square rather than a circle, so the corner number has
     somewhere to sit. Matches the Compose dual-date cell. */
  .day.dual {
    min-width: 40px;
    border-radius: 4px;
  }
  .day .primary {
    transform: translate(-2px, -2px);
  }
  /* The corner number takes the cell's own colour at full strength, so it keeps the large number's
     contrast on a selected, range-end or marked day; its size and corner set it apart. */
  .day .secondary {
    position: absolute;
    right: 4px;
    bottom: 3px;
    font-size: 0.62rem;
    line-height: 1;
  }
  .day.today {
    box-shadow: inset 0 0 0 1.5px var(--_ndp-today-ring);
  }
  .day.selected,
  .day.range-start,
  .day.range-end {
    background: var(--_ndp-accent);
    color: var(--_ndp-on-accent);
  }
  .day.in-range:not(.range-start):not(.range-end) {
    background: var(--_ndp-in-range);
    border-radius: 0;
  }
  .blank {
    visibility: hidden;
  }
  .footer {
    margin-top: 8px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 8px;
  }
  .english {
    color: var(--_ndp-muted);
    font-size: 0.78rem;
  }
  .link {
    padding: 4px 10px;
    color: var(--_ndp-accent);
    font-weight: 600;
    font-size: 0.85rem;
  }
  /* The hover wash takes contrast from accent text, so the text leans towards the text colour on it. */
  .link:hover {
    background: var(--_ndp-hover);
    color: color-mix(in srgb, var(--_ndp-accent) 80%, var(--_ndp-text));
  }
  /* The track is the pill behind the two segments, so it has to hug them. Left as a block-level
     flex it stretches to the calendar's width and reads as a banner rather than a switch. */
  .calendar-toggle {
    display: flex;
    gap: 2px;
    width: fit-content;
    margin: 0 auto 8px;
    padding: 3px;
    border-radius: 999px;
    background: var(--_ndp-in-range);
  }
  .segment {
    min-width: 44px;
    padding: 5px 10px;
    font-size: 0.8rem;
    font-weight: 600;
    color: var(--_ndp-text);
  }
  .segment:hover:not(:disabled):not(.active) {
    background: var(--_ndp-hover);
  }
  .segment.active {
    background: var(--_ndp-accent);
    color: var(--_ndp-on-accent);
  }
  .segment:disabled {
    opacity: 0.4;
    cursor: default;
  }
  .segment:focus-visible {
    outline: 2px solid var(--_ndp-accent);
    outline-offset: 1px;
  }
`;

/** Text fields and their labels / error messages. Shared by the field and input elements. */
export const fieldStyles = css`
  /* The element shrinks to its input until it is given a width, which the input then fills. */
  .field {
    display: flex;
    flex-direction: column;
    gap: 4px;
  }
  .field label {
    font-size: 0.78rem;
    color: var(--_ndp-muted);
  }
  .row {
    display: flex;
    align-items: center;
    gap: 6px;
  }
  input {
    flex: 1 1 auto;
    font: inherit;
    color: var(--_ndp-text);
    background: var(--_ndp-bg);
    border: 1px solid var(--_ndp-border);
    border-radius: 8px;
    padding: 8px 10px;
    min-width: 9.5rem;
  }
  input:focus-visible {
    outline: 2px solid var(--_ndp-accent);
    outline-offset: 0;
    border-color: var(--_ndp-accent);
  }
  .invalid input {
    border-color: var(--_ndp-error);
  }
  .message {
    font-size: 0.75rem;
    min-height: 1em;
  }
  .supporting {
    color: var(--_ndp-muted);
  }
  .error,
  .invalid .supporting {
    color: var(--_ndp-error);
  }
  .icon-button {
    width: 36px;
    height: 36px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    border: 1px solid var(--_ndp-border);
    border-radius: 8px;
    background: var(--_ndp-bg);
    cursor: pointer;
    color: var(--_ndp-text);
  }
  .icon-button:hover {
    background: var(--_ndp-hover);
  }
`;

/** Dialog backdrop / surface and the docked popover positioning. */
export const overlayStyles = css`
  .backdrop {
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.4);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 16px;
    z-index: 1000;
  }
  /* The card takes the focus as it opens, to be announced; its controls show where the focus goes. */
  .dialog {
    outline: none;
    background: var(--_ndp-bg);
    border-radius: calc(var(--_ndp-radius) + 4px);
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.24);
    max-width: 360px;
    width: 100%;
    padding: 16px;
  }
  .dialog.fullscreen {
    max-width: none;
    width: 100%;
    height: 100%;
    border-radius: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .dialog.fullscreen .dialog-title,
  .dialog.fullscreen .dialog-headline,
  .dialog.fullscreen .dialog-headline-secondary,
  .dialog.fullscreen .header,
  .dialog.fullscreen [role='grid'],
  .dialog.fullscreen .footer,
  .dialog.fullscreen .actions {
    width: 100%;
    max-width: 360px;
  }
  .dialog.fullscreen .actions {
    margin-top: auto;
  }
  .dialog-title {
    font-size: 0.8rem;
    color: var(--_ndp-muted);
  }
  .dialog-headline {
    font-size: 1.5rem;
    font-weight: 600;
    margin: 4px 0 12px;
  }
  /* The Gregorian half follows the headline, so the gap belongs under the pair, not between them. */
  .dialog-headline:has(+ .dialog-headline-secondary) {
    margin-bottom: 2px;
  }
  .dialog-headline-secondary {
    color: var(--_ndp-muted);
    font-size: 0.85rem;
    margin-bottom: 12px;
  }
  .actions {
    display: flex;
    justify-content: flex-end;
    gap: 8px;
    margin-top: 12px;
  }
  .actions button {
    padding: 8px 14px;
    color: var(--_ndp-accent);
    font-weight: 600;
    border-radius: 8px;
    background: transparent;
    border: 0;
    cursor: pointer;
    font: inherit;
  }
  .actions button:hover:not(:disabled) {
    background: var(--_ndp-hover);
    color: color-mix(in srgb, var(--_ndp-accent) 80%, var(--_ndp-text));
  }
  .actions button:disabled {
    color: var(--_ndp-muted);
    cursor: default;
  }
  /* The label sits beside the input while there is room and above it when there is not. */
  .anchor {
    position: relative;
    flex-flow: row wrap;
    align-items: center;
  }
  .anchor .row {
    flex: 1 1 auto;
  }
  .anchor .message {
    flex-basis: 100%;
  }
  .popover {
    position: absolute;
    top: calc(100% + 4px);
    left: 0;
    z-index: 900;
    background: var(--_ndp-bg);
    border-radius: var(--_ndp-radius);
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.18);
  }
`;
