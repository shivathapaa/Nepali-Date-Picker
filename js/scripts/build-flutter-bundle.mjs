/*
 * Copyright © 2026 Shiva Thapa (@shivathapaa). All rights reserved.
 *
 * Licensed under the Mozilla Public License, Version 2.0 (the "License");
 * see http://mozilla.org/MPL/2.0/
 */

// Builds the JavaScript the Flutter plugin runs on the web: one module that exports the conversion
// engine and registers every picker element. The plugin ships it as an asset, so a Flutter app needs
// neither npm nor a CDN, and the file is committed because pub.dev serves the repository as it is.
//
// It bundles the built packages, so run it after `npm run build`. CI rebuilds it and fails when the
// committed copy differs.

import { build } from 'esbuild';
import { gzipSync } from 'node:zlib';
import { existsSync, readFileSync } from 'node:fs';
import { join, relative, resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const jsRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const pluginRoot = resolve(jsRoot, '..', 'flutter', 'nepali_date_picker_kmp');
const outfile = join(pluginRoot, 'assets', 'nepali_date_picker.js');

const manifest = join(jsRoot, 'packages', 'web-component', 'package.json');
const { version } = JSON.parse(readFileSync(manifest, 'utf8'));
if (!existsSync(join(jsRoot, 'packages', 'web-component', 'dist', 'index.js'))) {
  console.error('Missing build output. Run `npm run build` (from js/) first.');
  process.exit(1);
}

// What an engine call threw is read here, where it is an ordinary error: once compiled, Dart sees it
// under a name the minifier gave it.
const entry = `
import '@nepali-date-picker/web-component';
export * from '@nepali-date-picker/core';
export const failureOf = (call) => {
  try {
    call();
    return null;
  } catch (error) {
    return String(error?.message ?? error);
  }
};
`;

await build({
  stdin: { contents: entry, resolveDir: jsRoot },
  outfile,
  bundle: true,
  format: 'esm',
  target: 'es2021',
  minify: true,
  sourcemap: false,
  legalComments: 'inline',
  // The engine's entry re-imports its own standard library for effects it does not have.
  logOverride: { 'ignored-bare-import': 'silent' },
  banner: {
    js:
      `/*! nepali_date_picker_kmp ${version} | MPL-2.0 | https://github.com/shivathapaa/Nepali-Date-Picker\n` +
      ' * Generated from js/ by scripts/build-flutter-bundle.mjs. Do not edit by hand. */',
  },
});

const bytes = readFileSync(outfile);
const kb = (n) => `${(n / 1024).toFixed(1)} kB`;
console.log(`${relative(resolve(jsRoot, '..'), outfile)}  ${kb(bytes.length)} │ gzip: ${kb(gzipSync(bytes, { level: 9 }).length)}`);
