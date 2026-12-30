/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

// Bundles the built package the way an app does and checks the elements are still in it. A bundler
// drops any file `sideEffects` in package.json leaves out, and an element whose file is dropped is
// never registered: its tag renders nothing in production while working in every dev server.
//
// @vitest-environment node

import { describe, it, expect } from 'vitest';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { build } from 'esbuild';

const root = process.cwd();
const { name, exports } = JSON.parse(readFileSync(resolve(root, 'package.json'), 'utf8')) as {
  name: string;
  exports: Record<string, { import: string }>;
};
const elements = Object.keys(exports).filter((entry) => entry.startsWith('./nepali-'));

/** The tags a page that only runs [source] ends up registering once it is bundled. */
async function registered(source: string): Promise<string[]> {
  const app = mkdtempSync(join(tmpdir(), 'ndp-bundle-'));
  try {
    mkdirSync(join(app, 'node_modules', '@nepali-date-picker'), { recursive: true });
    symlinkSync(root, join(app, 'node_modules', name), 'dir');
    const { outputFiles } = await build({
      stdin: { contents: source, resolveDir: app },
      bundle: true,
      write: false,
      format: 'esm',
      logLevel: 'silent',
      external: ['lit', 'lit/*', '@nepali-date-picker/core'],
    });
    return [...outputFiles[0]!.text.matchAll(/customElements\.define\("([^"]+)"/g)].map((match) => match[1]!).sort();
  } finally {
    rmSync(app, { recursive: true, force: true });
  }
}

describe.skipIf(!existsSync(resolve(root, 'dist', 'index.js')))('a bundled app', () => {
  it('keeps every element when it imports the package', async () => {
    expect(await registered(`import '${name}';`)).toEqual(elements.map((entry) => entry.slice(2)).sort());
  });

  it.each(elements)('keeps the element behind %s', async (entry) => {
    expect(await registered(`import '${name}/${entry.slice(2)}';`)).toContain(entry.slice(2));
  });
});
