#!/usr/bin/env node
// Exercise the shipped script through its controls without launching a browser.
// Visual/browser integration is checked separately against the served Worker.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '..');
const html = fs.readFileSync(path.join(root, 'Papers/validation-as-proof/index.html'), 'utf8');
const scripts = [...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/g)];
assert.equal(scripts.length, 1);
const source = scripts[0][1];
const ids = [...html.matchAll(/\bid="([^"]+)"/g)].map(m => m[1]);
assert.equal(ids.length, new Set(ids).size, 'Every HTML/SVG id must be unique');
for (const [, fragment] of html.matchAll(/href="#([^"]+)"/g)) {
  assert(ids.includes(fragment), `Missing fragment: ${fragment}`);
}
for (const [, names] of html.matchAll(/aria-(?:labelledby|describedby)="([^"]+)"/g)) {
  for (const name of names.split(' ')) assert(ids.includes(name), `Missing accessible label: ${name}`);
}
assert(!/on(?:click|input|change)=/.test(html), 'No inline event handlers');

function element(attrs = {}) {
  return { textContent: '', dataset: {}, disabled: true, events: {}, children: {}, ...attrs,
    addEventListener(name, fn) { this.events[name] = fn; },
    setAttribute(name, value) { this[name] = value; },
    querySelector(selector) { return this.children[selector] ||= element(); },
  };
}
const elements = Object.fromEntries(ids.map(id => [id, element()]));
const presetNames = [...html.matchAll(/data-preset="([^"]+)"/g)].map(m => m[1]);
const presets = presetNames.map(preset => element({dataset:{preset}}));
const center = elements['interval-center'], radius = elements['interval-radius'];
center.value = '50'; radius.value = '10';
const data = elements['mutation-data'], bound = elements['mutation-bound'];
data.value = 'original'; bound.value = 'canonical';
const controls = [center, radius, data, bound, ...presets];
const document = {
  getElementById(id) { assert(elements[id], `Unknown element ${id}`); return elements[id]; },
  querySelectorAll(selector) {
    if (selector === '[data-preset]') return presets;
    assert.equal(selector, '#interval-lab button, #interval-lab input, #mutation-lab select');
    return controls;
  },
};
new vm.Script(source, {filename:'vp-experience'}).runInNewContext({document});
assert(controls.every(e => !e.disabled), 'Successful initialization enables controls');
function text(id) { return elements[id].textContent; }
function interval(v, u, expected, equation) {
  center.value = String(v); radius.value = String(u); center.events.input();
  assert.equal(elements['interval-result'].dataset.state, expected);
  assert.equal(text('interval-equation'), equation);
}
interval(50, 10, 'contained', '[4.0, 6.0] ⊆ [2, 8]');
interval(80, 10, 'overlap', '[7.0, 9.0] ⊈ [2, 8]');
interval(90, 5, 'disjoint', '[8.5, 9.5] ⊈ [2, 8]');
interval(70, 10, 'contained', '[6.0, 8.0] ⊆ [2, 8]');
interval(90, 10, 'overlap', '[8.0, 10.0] ⊈ [2, 8]'); // One shared endpoint is not disjoint.
interval(20, 0, 'contained', '[2.0, 2.0] ⊆ [2, 8]');
interval(20, 1, 'overlap', '[1.9, 2.1] ⊈ [2, 8]');
interval(95, 20, 'overlap', '[7.5, 11.5] ⊈ [2, 8]');
assert.equal(elements['interval-whisker'].children.circle.cx, 515);
for (const preset of presets) {
  preset.events.click();
  assert.equal(elements['interval-result'].dataset.state, preset.dataset.preset === 'touching' ? 'contained' : preset.dataset.preset);
}
const expected = [
  ['original', 'canonical', 'contained', '[0.1171, 0.1189] ⊆ [0.100, 0.130]'],
  ['mutant', 'canonical', 'contained', '[0.1216, 0.1234] ⊆ [0.100, 0.130]'],
  ['original', 'repair', 'contained', '[0.1171, 0.1189] ⊆ [0.115, 0.121]'],
  ['mutant', 'repair', 'disjoint', '[0.1216, 0.1234] ⊈ [0.115, 0.121]'],
];
for (const [record, band, state, equation] of expected) {
  data.value = record; bound.value = band; data.events.change();
  assert.equal(elements['mutation-result'].dataset.state, state);
  assert.equal(text('mutation-equation'), equation);
  assert(text('mutation-plot-desc').includes(equation.split(' ')[0]));
}
// The default source remains meaningful before JavaScript runs.
assert(html.includes('[0.1171, 0.1189] ⊆ [0.100, 0.130]'));
assert(html.includes('Browser illustration · Lean is not running here'));
assert(html.includes('prefers-reduced-motion:reduce'));
assert(html.includes('<noscript>'));
console.log('PASS: unique ids, accessible references, fragments, script syntax, 8 interval boundary cases, 4 presets, all 4 mutation combinations, and static fallback');
