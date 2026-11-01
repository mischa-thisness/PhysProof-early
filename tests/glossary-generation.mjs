import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
import {execFileSync} from 'node:child_process';
import {GLOSSARY_INDEX, GLOSSARY_POPUPS} from '../dashboard/src/lib/glossary-index.js';
import {GLOSSARY_HTML} from '../dashboard/src/html/glossary.js';
import {TERMS as ATLAS_TERMS} from '../dashboard/src/atlas/ui/gloss.js';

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
  for (const field of ['review', 'editorial_review', 'source_review_status']) {
    assert.ok(!(field in entry), entry.id + ' omits unused review metadata from browser search');
  }
  if (/^\s*<svg\b/i.test(authored.html)) {
    const article = GLOSSARY_HTML.split('data-entry="' + entry.id + '"')[1].split('</article>')[0];
    assert.match(article, /^><div class="glossary-entry-heading"><div aria-hidden="true" class="plain-svg"><svg\b/i,
      entry.id + ' leading pictograph is bounded and hidden from assistive technology');
    assert.equal((article.match(/<svg\b/gi) || []).length, (authored.html.match(/<svg\b/gi) || []).length,
      entry.id + ' pictograph is preserved exactly once');
  }
}
assert.ok(source.some(e => /^\s*<svg\b/i.test(e.html)), 'bare-pictograph regression exercises authored entries');
const sidePictographs = JSON.parse(fs.readFileSync(new URL('../dashboard/src/data/glossary-pictographs.json', import.meta.url))).pictographs;
assert.ok(Object.keys(sidePictographs).length > 0, 'side-map pictographs exercise the restore path');
for (const [id, svg] of Object.entries(sidePictographs)) {
  const authored = source.find(e => e.id === id);
  assert.ok(authored, id + ' side-map pictograph names a glossary entry');
  assert.ok(!/<svg\b/i.test(authored.html), id + ' side-map pictograph does not duplicate an authored one');
  const article = GLOSSARY_HTML.split('data-entry="' + id + '"')[1].split('</article>')[0];
  assert.ok(article.startsWith('><div class="glossary-entry-heading"><div aria-hidden="true" class="plain-svg">' + svg + '</div>'),
    id + ' side-map pictograph renders as a hidden heading icon');
  assert.equal((article.match(/<svg\b/gi) || []).length, (svg.match(/<svg\b/gi) || []).length, id + ' pictograph appears exactly once');
}
assert.equal((GLOSSARY_HTML.match(/class="plain-svg"/g) || []).length,
  source.filter(e => /<svg\b/i.test(e.html)).length + Object.keys(sidePictographs).length,
  'every authored or side-map pictograph renders once');
assert.match(GLOSSARY_INDEX.find(e => e.id === 'empirical-lens').popup_definition, /^The Atlas empirical lens/,
  'the empirical-lens popup omits pictograph labels');
assert.ok(GLOSSARY_INDEX.some(e => e.popup_definition.length > 350), 'long scope qualifications are not clipped');
// The Atlas shows no definitions of its own; each term it marks opens in the
// shared reader, so each must have a complete one in the reader's payload.
for (const id of ATLAS_TERMS) {
  assert.ok(GLOSSARY_POPUPS.find(e => e.id === id)?.popup_definition.trim(), id + ' Atlas term has a complete shared definition');
}
assert.ok(!GLOSSARY_HTML.includes('{{GLOSSARY_VERSION}}'));
assert.match(GLOSSARY_HTML, /type:'glossary-version',version:'[0-9a-f]{16}'/);
for (const match of GLOSSARY_HTML.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/g)) {
  if (!match[0].includes('application/json')) new vm.Script(match[1]);
}
execFileSync('python3', ['scripts/build-glossary.py', '--check'], {stdio:'inherit'});
execFileSync('python3', ['-c', String.raw`
import runpy, sys
sys.argv = ['scripts/build-glossary.py', '--check']
generator = runpy.run_path(sys.argv[0])
definition, plain, wrap = (generator[k] for k in ('definition_text', 'plain', 'wrap_pictograph'))
prefix = '<p class="entry-definition">A conditional theorem.</p>'
scope = '<p>Its hypothesis remains unproved.</p>'
panel = '<details><summary>Intuition and <em>limits</em></summary><p>A lamp.</p><details><summary>Nested analogy</summary>Still a lamp.</details></details>'
assert definition(prefix + panel + scope) == 'A conditional theorem. Its hypothesis remains unproved.'
assert definition(prefix + '<details><summary>Proof scope</summary>' + scope + '</details>') == 'A conditional theorem. Proof scope Its hypothesis remains unproved.'
assert definition(prefix + '<!--P:test-->' + panel + '<!--/P-->' + scope) == definition(prefix + scope)
assert definition(prefix + '<p>x<sup>2</sup> and a<sub>i</sub></p>') == 'A conditional theorem. x^(2) and a_(i)'
svg = '<svg viewBox="0 0 80 80"><title>Glyph title</title><desc>Glyph description</desc><text>tight<tspan>room</tspan></text><svg><text>nested label</text></svg></svg>'
assert definition(svg + prefix + scope) == definition(prefix + scope)
assert plain(svg + prefix + scope) == plain(prefix + scope)
assert definition(prefix + '<svg/><p>Retained scope.</p>') == 'A conditional theorem. Retained scope.'
icon = '<svg viewBox="0 0 80 80"><text>tightroom</text></svg>'
wrapped = '<div aria-hidden="true" class="plain-svg">' + icon + '</div>'
assert wrap(' \n' + icon + prefix) == ' \n' + wrapped + prefix
assert wrap(wrapped + prefix) == wrapped + prefix
assert definition(wrapped + prefix) == definition(prefix)
assert wrap(svg + prefix) == '<div aria-hidden="true" class="plain-svg">' + svg + '</div>' + prefix
assert wrap('<svg/>' + prefix) == '<div aria-hidden="true" class="plain-svg"><svg/></div>' + prefix
assert wrap('<SVG data-label="a > b"><text>label</text></SVG>' + prefix) == '<div aria-hidden="true" class="plain-svg"><SVG data-label="a > b"><text>label</text></SVG></div>' + prefix
print('PASS: old and new intuition panels are omitted; nested panels, scope disclosures and mathematical scripts are handled separately.')
print('PASS: bare pictographs receive accessible wrappers; SVG labels are absent from popup and search text.')
`], {stdio:'inherit'});
console.log(`PASS: ${source.length} definitions retain scope, explicit match vocabulary, shared source, safe executable scripts, content version and deterministic generation.`);
