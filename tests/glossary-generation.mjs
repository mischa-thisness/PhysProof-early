import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
import {execFileSync} from 'node:child_process';
import {GLOSSARY_INDEX, GLOSSARY_POPUPS} from '../dashboard/src/lib/glossary-index.js';
import {GLOSSARY_HTML} from '../dashboard/src/html/glossary.js';
import {GLOSS} from '../dashboard/src/atlas/data/gloss.gen.js';

const source = JSON.parse(fs.readFileSync(new URL('../dashboard/src/data/glossary-entries.json', import.meta.url)));
assert.equal(GLOSSARY_INDEX.length, source.length);
assert.deepEqual(GLOSSARY_INDEX.map(e => e.id), source.map(e => e.id));
assert.deepEqual(GLOSSARY_POPUPS, GLOSSARY_INDEX.map(({id,title,match_terms,code_terms,popup_definition}) => ({id,title,match_terms,code_terms,popup_definition})), 'browser payload has complete definitions without unused search/review metadata');
const embedded = JSON.parse(GLOSSARY_HTML.match(/<script type="application\/json" id="glossary-index-data">([\s\S]*?)<\/script>/)[1]);
assert.deepEqual(embedded, GLOSSARY_INDEX, 'standalone search and popup registry must use the same source');
for (const entry of GLOSSARY_INDEX) {
  assert.ok(entry.popup_definition.trim(), entry.id + ' has a complete popup definition');
  // Inequalities such as 0<p<1 are plain text, not paragraph markup.
  assert.doesNotMatch(entry.popup_definition, /<\/?p(?:\s[^<>]*)?>/i, entry.id + ' popup is plain text');
  assert.ok(!entry.popup_definition.includes('Intuition and limits'), entry.id + ' definition excludes the analogy controls');
  assert.equal(entry.definition, [...entry.popup_definition].slice(0, 350).join(''));
  const authored = source.find(e => e.id === entry.id);
  assert.deepEqual(entry.match_terms, authored.match_terms ?? [authored.title]);
  assert.deepEqual(entry.code_terms, authored.code_terms ?? []);
  assert.deepEqual(entry.review, authored.review);
  assert.deepEqual(entry.editorial_review, authored.editorial_review ?? null);
}
assert.ok(GLOSSARY_INDEX.some(e => e.popup_definition.length > 350), 'long scope qualifications are not clipped');
for (const [id, entry] of Object.entries(GLOSS)) {
  const canonical = GLOSSARY_INDEX.find(e => e.id === id);
  assert.equal(entry.p, canonical.popup_definition, id + ' Atlas definition preserves all scope limits');
  assert.equal(entry.t, canonical.title);
}
assert.ok(!GLOSSARY_HTML.includes('{{GLOSSARY_VERSION}}'));
assert.match(GLOSSARY_HTML, /type:'glossary-version',version:'[0-9a-f]{16}'/);
for (const match of GLOSSARY_HTML.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/g)) {
  if (!match[0].includes('application/json')) new vm.Script(match[1]);
}
execFileSync('python3', ['scripts/build-glossary.py', '--check'], {stdio:'inherit'});
console.log(`PASS: ${source.length} definitions retain scope, explicit match vocabulary, shared source, safe executable scripts, content version and deterministic generation.`);
