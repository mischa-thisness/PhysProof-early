#!/usr/bin/env node
// The Proof Atlas marks glossary terms with data-gloss="<id>", and the shared
// glossary reader (/glossary-tooltips.js) opens them. atlas/ui/gloss.js TERMS
// lists every id the Atlas marks: gloss() marks nothing for any other id, and
// legend.js writes its links as literal data-gloss attributes. This checks
// the list in both directions. Every listed id opens a complete definition
// in the reader; every literal data-gloss attribute, STATUS pill and literal
// gloss() id is listed, and so is every quoted glossary id in a module that
// imports gloss() (its table rows and note pairs pass ids through variables);
// and no listed id is dead (the baked popover this list replaced carried ten).
// A variable-fed id that names no glossary entry at all, such as a typo, is
// beyond this text scan. Reads the Atlas source as text; runs no browser and
// no build.
//
//   node tests/atlas-gloss-terms.mjs          # this checkout
//   node tests/atlas-gloss-terms.mjs ROOT     # another tree (mutant control)
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = process.argv[2] || join(dirname(fileURLToPath(import.meta.url)), '..');
const load = (rel) => import(pathToFileURL(join(ROOT, rel)).href);
const { TERMS, STATUS_GLOSS } = await load('dashboard/src/atlas/ui/gloss.js');
const { GLOSSARY_POPUPS } = await load('dashboard/src/lib/glossary-index.js');
const { createGlossaryMatcher } = await load('dashboard/src/lib/glossary-tooltips.js');

// 1. The reader resolves a curated term through matcher.byId (enhanceCurated)
//    and shows its popup_definition.
const byId = createGlossaryMatcher(GLOSSARY_POPUPS).byId;
for (const id of TERMS) {
  assert.ok(byId.get(id)?.popup_definition?.trim(), id + ' opens a complete definition in the shared reader');
}
for (const [status, id] of Object.entries(STATUS_GLOSS)) {
  assert.ok(TERMS.has(id), status + ' pill points at ' + id + ', which TERMS does not list');
}

// 2. What the source marks. gloss.js itself is the list, not a use of it.
const ATLAS = join(ROOT, 'dashboard/src/atlas');
const files = readdirSync(ATLAS, { recursive: true }).filter((f) => f.endsWith('.js')).map((f) => join(ATLAS, f))
  .filter((f) => relative(ATLAS, f) !== join('ui', 'gloss.js'));
// An id is in use when a literal attribute or a STATUS pill carries it, or
// when a module that imports gloss() quotes it (its call sites take ids from
// literals, table rows and note pairs).
const marked = new Set(Object.values(STATUS_GLOSS));
let attributes = 0, calls = 0, importers = 0, quoted = 0;
for (const file of files) {
  const text = readFileSync(file, 'utf8');
  const where = relative(ROOT, file);
  // Only gloss() sets the attribute from code; any other way of writing it
  // must be the literal form this test can read.
  const writes = text.match(/data-gloss|dataset\.gloss/g) || [];
  const literal = Array.from(text.matchAll(/data-gloss="([^"]*)"/g), (m) => m[1]);
  assert.equal(writes.length, literal.length, where + ' marks a term in a form this test cannot read; mark it with gloss() or a literal data-gloss="<id>"');
  for (const id of literal) { assert.ok(TERMS.has(id), where + ' marks data-gloss="' + id + '", which TERMS does not list'); marked.add(id); }
  attributes += literal.length;
  if (!/from '(?:\.\/|\.\/ui\/)gloss\.js'/.test(text)) continue;
  importers++;
  for (const m of text.matchAll(/\bgloss(?:Term)?\([^,()]+,\s*'([^']*)'\)/g)) {
    assert.ok(TERMS.has(m[1]), where + ' calls gloss() with ' + m[1] + ', which TERMS does not list, so it marks nothing');
    calls++;
  }
  // A table row or note pair reaches gloss() through a variable, so a quoted
  // glossary id here that TERMS does not list would silently mark nothing.
  for (const m of text.matchAll(/'([a-z0-9][a-z0-9-]*)'/g)) {
    if (byId.has(m[1])) {
      assert.ok(TERMS.has(m[1]), where + " quotes '" + m[1] + "', a glossary id TERMS does not list, so gloss() marks nothing for it");
      quoted++;
    }
    marked.add(m[1]);
  }
}
assert.ok(attributes > 0 && calls > 0 && importers > 0, 'the scan found the marks it exists to check');
for (const id of TERMS) assert.ok(marked.has(id), id + ' is listed in TERMS but nothing in the Atlas marks it');

console.log('PASS: ' + TERMS.size + ' Atlas glossary terms open complete shared definitions; ' + attributes
  + ' literal marks, ' + calls + ' literal gloss() calls and ' + quoted + ' quoted glossary ids in ' + importers
  + ' gloss() modules are listed; none is dead');
