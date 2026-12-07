#!/usr/bin/env node
// Package committed public files, giving CSS, JS and the logo content-addressed URLs.
// Cloudflare can keep caching static files without serving a previous theme.
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const destination = process.argv[2];
if (!destination) throw new Error('Usage: node nas/package-release.mjs OUTPUT.tar [REF]');
const output = resolve(destination);
const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const ref = process.argv[3] ?? 'HEAD';
const commit = execFileSync('git', ['rev-parse', '--verify', `${ref}^{commit}`], { cwd: repo, encoding: 'utf8' }).trim();
const scratch = mkdtempSync(join(tmpdir(), 'gamefeel-release-'));
// Constrain the recursive cleanup to the freshly allocated, named scratch directory.
if (!resolve(scratch).startsWith(resolve(tmpdir()) + sep) || !basename(scratch).startsWith('gamefeel-release-')) {
  throw new Error('Unexpected release scratch directory');
}
try {
  const source = join(scratch, 'source.tar');
  const release = join(scratch, 'site');
  mkdirSync(release);
  execFileSync('git', ['archive', '--format=tar', '-o', source, commit], { cwd: repo });
  execFileSync('tar', ['-xf', source, '-C', release]);
  const index = join(release, 'index.html');
  let html = readFileSync(index, 'utf8');
  for (const asset of ['assets/home.css', 'assets/theme.js', 'assets/brand/gamefeel-logo.svg']) {
    const file = join(release, asset);
    const hash = createHash('sha256').update(readFileSync(file)).digest('hex').slice(0, 12);
    const versioned = asset.replace(/\.(css|js|svg)$/, `.${hash}.$1`);
    if (!html.includes(`"${asset}"`) && !html.includes(`"${asset}#`)) throw new Error(`Missing home-page reference: ${asset}`);
    renameSync(file, join(release, versioned));
    html = html.replaceAll(`"${asset}"`, `"${versioned}"`).replaceAll(`"${asset}#`, `"${versioned}#`);
  }
  writeFileSync(index, html);
  mkdirSync(dirname(output), { recursive: true });
  execFileSync('tar', ['-cf', output, '-C', release, '.']);
  console.log(`Packaged ${commit.slice(0, 12)} with versioned CSS, JS and logo.`);
} finally {
  rmSync(scratch, { recursive: true, force: true });
}
