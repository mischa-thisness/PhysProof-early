#!/usr/bin/env node
// Semantic rendering of /roadmap with the dashboard's real markdown renderer
// (renderMd/inlineMd from the shipped CLIENT_APP_JS) and decision badges taken
// from a continuity fixture. No network: fetch is stubbed.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '..');
const T = '\x60'; // a backtick, kept out of this file's template-free strings

const fixtureMarkdown = [
  '# Example Roadmap',
  '',
  'Forward-looking view. Counts: <!-- AUTO-STATE:counts:open -->7<!-- /AUTO-STATE:counts:open --> open.',
  '',
  '## Current state (session <!-- AUTO-STATE:session -->999<!-- /AUTO-STATE:session -->)',
  '',
  '| Column | Value |',
  '|---|---|',
  '| a | b |',
  '',
  '## Open items from session 999',
  '',
  'Each entry names its decision id as (' + T + 'decision-id' + T + ').',
  '',
  '### From the close-out',
  '',
  '0. **Pull first.** Pull ' + T + 'main' + T + ' (at ' + T + 'abc1234' + T + '). (' + T + 'rx-resolved-item' + T + ', resolved.)',
  '1. **Repairs**, revised. The fleet',
  '   files are committed (' + T + 'rx-revised-item' + T + ', revised):',
  '   - A sub-bullet naming (' + T + 'scripts/end-session.sh' + T + ') and (' + T + 'main' + T + ').',
  '',
  '   EASY.',
  '2. **Citations** (' + T + 'rx-open-item' + T + '). MEDIUM.',
  '',
  '### Owner decisions',
  '',
  '6. **Unrecorded** (' + T + 'rx-missing-item' + T + '). A decision.',
  '7. **Contested** (' + T + 'rx-conflict-item' + T + '). <img src=x onerror=alert(1)> </script><script>alert(1)</script>',
  '',
  '```',
  'not a badge: (' + T + 'rx-in-code-block' + T + ')',
  '```',
  '',
  '## Invariants to protect',
  '',
  '- **Silent count = 0.** See [docs/STRATEGY.md](docs/STRATEGY.md).',
].join('\n');

const continuity = {
  schema_version: 1, generated_at: '2026-10-06T02:10:13Z', source_revision: '8bbb4b67399768c42cbbd2dc25c9d70498a007be',
  sessions: {}, investigations: [], followups: [], warnings: [],
  decisions: [
    { decision_id: 'rx-resolved-item', status: 'open', effective_status: 'resolved', session_id: '999', text: 'Resolved by a follow-up.', followup_ids: ['f1'] },
    { decision_id: 'rx-revised-item', status: 'open', effective_status: 'revised', session_id: '999', text: 'Revised.', followup_ids: ['f2'] },
    { decision_id: 'rx-open-item', status: 'open', session_id: '999', text: 'Still open.' },
    { decision_id: 'rx-conflict-item', status: 'open', effective_status: 'answered', conflict: true, session_id: '999', text: 'Two answers.' },
    { decision_id: 'rx-unnamed-open', status: 'open', session_id: '998', text: 'An open decision the roadmap omits.' },
    { decision_id: 'rx-unnamed-closed', status: 'open', effective_status: 'resolved', session_id: '998', text: 'Closed and omitted.' },
  ],
};
const synced = { schema_version: 1, source: 'sync', markdown: fixtureMarkdown, revision: 'abcdef0123456789abcdef0123456789abcdef01', uncommitted: false, synced_at: '2026-10-06T02:00:00Z' };

function badges(html) {
  const out = {};
  for (const m of html.matchAll(/data-roadmap-decision="([^"]+)" data-roadmap-status="([^"]+)"/g)) (out[m[1]] = out[m[1]] || []).push(m[2]);
  return out;
}

async function main() {
  const { CLIENT_APP_JS } = await import(path.join(root, 'dashboard/src/html/client-app.js'));
  const mod = await import(path.join(root, 'dashboard/src/html/roadmap.js'));
  assert.equal(typeof mod.ROADMAP_JS, 'string');
  assert.ok(CLIENT_APP_JS.includes(mod.ROADMAP_JS), 'the roadmap client code ships inside the SPA script');
  for (const bad of [T, '<!' + '--', '</scr' + 'ipt']) assert.ok(!mod.ROADMAP_JS.includes(bad), 'client code is safe to inline: ' + bad);
  function functionSource(name) {
    const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
    assert.ok(start >= 0, 'production function exists: ' + name);
    const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function |\n\/\/ ===/);
    return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
  }
  const context = vm.createContext({ console, URL, AbortController, setTimeout, clearTimeout, linkifyLeanProse: s => s });
  for (const name of ['esc', 'renderMd', 'inlineMd']) vm.runInContext(functionSource(name), context);
  new vm.Script(mod.ROADMAP_JS, { filename: 'roadmap-client.js' }).runInContext(context);

  // Sections, numbering, comments and the real renderer.
  const html = context.renderRoadmap(synced, continuity, null);
  assert.ok(html.includes('<h1>Example Roadmap</h1>'), 'the document title becomes the page title');
  assert.ok(!html.includes('AUTO-STATE') && !html.includes('&lt;!--'), 'AUTO-STATE markers are not shown');
  assert.ok(html.includes('Current state (session 999)'));
  assert.ok(html.includes('<table'), 'tables use the shared renderer');
  assert.match(html, /<section class="rm-section rm-open" aria-labelledby="roadmap-open-items-from-session-999">/);
  assert.match(html, /<section class="rm-section" aria-labelledby="roadmap-invariants-to-protect">/, 'later sections are not marked open');
  assert.equal((html.match(/<section /g) || []).length, (html.match(/<\/section>/g) || []).length, 'sections are balanced');
  assert.equal((html.match(/<section /g) || []).length, 3, 'one section per second-level heading');
  assert.ok(html.includes('<h3 id="roadmap-owner-decisions">'), 'third-level headings stay inside their section');
  assert.ok(html.includes('<ol start="0"'), 'a list that starts at 0 keeps its number');
  assert.ok(html.includes('<ol start="2"'), 'a list resumed after sub-bullets keeps its number');
  assert.ok(html.includes('<ol start="6"'), 'numbering continues across sub-headings');
  assert.ok(html.includes('loadDoc(&apos;STRATEGY'), 'doc links keep the shared renderer behaviour');
  assert.ok(html.includes('class="rm-jump-open"'), 'the jump bar marks the open-items section');

  // Badges: one per named decision, status from the records.
  const b = badges(html);
  assert.deepEqual(b['rx-resolved-item'], ['resolved'], 'effective_status wins over the original status');
  assert.deepEqual(b['rx-revised-item'], ['revised']);
  assert.deepEqual(b['rx-open-item'], ['open']);
  assert.deepEqual(b['rx-missing-item'], ['none'], 'an id without a record says so');
  assert.deepEqual(b['rx-conflict-item'], ['conflict'], 'conflicting records are not collapsed to one answer');
  assert.ok(!b['scripts/end-session.sh'] && !b.main && !b.abc1234, 'file names, branches and commits are not decisions');
  assert.ok(!b['rx-in-code-block'], 'code blocks carry no badges');
  assert.ok(html.includes('>no record<') && html.includes('>conflicting records<'));
  assert.ok(html.includes('5 decisions named in this roadmap'), 'the tally is computed from the text');
  assert.ok(html.includes('data-roadmap-detail="unnamed"') && html.includes('rx-unnamed-open'), 'open decisions the roadmap omits are listed');
  assert.ok(!html.includes('rx-unnamed-closed'), 'closed omitted decisions are not listed');
  assert.ok(html.includes('data-roadmap-source="sync"') && html.includes('Synced 2026-10-06 02:00 UTC'));
  assert.ok(html.includes('/tree/abcdef0123456789abcdef0123456789abcdef01/item/ROADMAP.md'), 'the text links to its revision');
  assert.ok(html.includes('data-roadmap-records="available"'));

  assert.equal(b['decision-id'], undefined, 'prose that explains the convention carries no badge');

  // Escaping of hostile text from the roadmap.
  assert.ok(!html.includes('<img src=x') && html.includes('&lt;img src=x'));
  assert.ok(!html.includes('</script><script>'));

  // Records unavailable: statuses are unknown, never "no record".
  const noRecords = context.renderRoadmap(synced, null, 'HTTP 503');
  const nb = badges(noRecords);
  assert.ok(Object.values(nb).flat().every(s => s === 'unknown'), 'without records every badge is unknown');
  assert.ok(noRecords.includes('data-roadmap-records="unavailable"') && noRecords.includes('HTTP 503'));
  assert.ok(!noRecords.includes('data-roadmap-detail="unnamed"'));

  // Before the first sync: the bundled copy says so.
  const bundled = context.renderRoadmap({ ...synced, source: 'bundled', synced_at: null, uncommitted: true }, continuity, null);
  assert.ok(bundled.includes('data-roadmap-source="bundled"') && bundled.includes('Not yet synced from the repository'));
  assert.ok(bundled.includes('edits not yet committed'));
  const nothing = context.renderRoadmap(null, null, null);
  assert.ok(nothing.includes('has not been loaded') && !nothing.includes('rm-badge'));

  // Stats-line link.
  assert.ok(context.renderRoadmapSummary().includes('href="/roadmap"'));
  assert.ok(mod.ROADMAP_CSS.includes('prefers-reduced-motion') && mod.ROADMAP_CSS.includes('max-width:599px'));

  // The real ROADMAP.md against the committed continuity report: every
  // decision it names has a record.
  const real = { schema_version: 1, source: 'sync', markdown: fs.readFileSync(path.join(root, 'ROADMAP.md'), 'utf8'), revision: null, synced_at: null };
  const report = JSON.parse(fs.readFileSync(path.join(root, '.session-continuity.json'), 'utf8'));
  const realHTML = context.renderRoadmap(real, report, null);
  const rb = badges(realHTML);
  assert.ok(Object.keys(rb).length > 0, 'the real roadmap names decisions');
  const missing = Object.keys(rb).filter(id => rb[id].includes('none'));
  assert.deepEqual(missing, [], 'every decision named in ROADMAP.md has a record');
  assert.ok(!realHTML.includes('[object Object]') && !realHTML.includes('@@RMB'));

  // Fetch lifecycle: two endpoints, one load, failures kept separate.
  let calls = [];
  const document = { getElementById: () => null, createElement: () => ({}), head: { appendChild() {} }, addEventListener() {} };
  context.document = document;
  const respond = (status, body) => ({ ok: status < 400, status, json: async () => body });
  context.fetch = async url => { calls.push(url); return url === '/api/roadmap' ? respond(200, synced) : respond(200, continuity); };
  await Promise.all([context.initRoadmapView(), context.initRoadmapView()]);
  assert.deepEqual(calls.sort(), ['/api/roadmap', '/api/session-continuity'], 'one fetch per endpoint');
  await context.initRoadmapView();
  assert.equal(calls.length, 2, 'a redraw does not refetch');
  assert.ok(badges(context.renderRoadmap())['rx-open-item'][0] === 'open');
  context.fetch = async url => url === '/api/roadmap' ? respond(200, synced) : respond(503, { status: 'unavailable', error: 'Connected session records have not been published.' });
  await context.rmLoad(true);
  assert.ok(Object.values(badges(context.renderRoadmap())).flat().every(s => s === 'unknown'), 'a failed records fetch makes statuses unknown');
  assert.ok(context.renderRoadmap().includes('Connected session records have not been published.'));
  context.fetch = async url => url === '/api/roadmap' ? respond(503, { status: 'unavailable', error: 'The roadmap has not been synced yet, and this deployment carries no bundled copy.' }) : respond(200, continuity);
  context.PP_ROADMAP.roadmap = null;
  await context.rmLoad(true);
  const unsynced = context.renderRoadmap();
  assert.ok(unsynced.includes('The roadmap has not been synced yet'), 'the unsynced state is stated plainly');
  assert.ok(unsynced.includes('role="alert"'));
  context.fetch = async url => url === '/api/roadmap' ? respond(200, synced) : respond(200, continuity);
  await context.rmLoad(true);
  assert.equal(context.PP_ROADMAP.error, null, 'retry recovers');

  // s920 C7: "unverified" has its own badge; an unrecognised status with
  // records available is not described as "records are not available".
  const withUnverified = { ...continuity, decisions: [...continuity.decisions,
    { decision_id: 'rx-open-item', status: 'open', effective_status: 'unverified', session_id: '999', text: 'Claimed, evidence missing.' }] };
  withUnverified.decisions = withUnverified.decisions.filter(d => !(d.decision_id === 'rx-open-item' && !d.effective_status));
  const uvHTML = context.renderRoadmap(synced, withUnverified, null);
  assert.deepEqual(badges(uvHTML)['rx-open-item'], ['unverified'], 'unverified keeps its own status');
  assert.ok(uvHTML.includes('class="rm-badge rm-badge-unverified"') && uvHTML.includes('>unverified<'), 'unverified badge and label');
  assert.ok(uvHTML.includes('could not be verified on the publishing seat'), 'the unverified tooltip says what it means');
  assert.ok(!/rx-open-item[^>]*title="Decision records are not available/.test(uvHTML), 'unverified is not described as missing records');
  assert.match(uvHTML, /<li><span class="rm-badge rm-badge-unverified">unverified<\/span> 1<\/li>/, 'the tally counts unverified');
  assert.ok(mod.ROADMAP_CSS.includes('.rm-badge-unverified'), 'unverified has a style');
  const oddStatus = { ...continuity, decisions: [{ decision_id: 'rx-open-item', status: 'mystery', session_id: '999', text: 'x' }] };
  const oddHTML = context.renderRoadmap(synced, oddStatus, null);
  assert.deepEqual(badges(oddHTML)['rx-open-item'], ['unknown']);
  assert.ok(oddHTML.includes('a status this page does not recognise (mystery)'), 'records available, status unrecognised');

  // s920 C7: the text receipt names the tree the latest data sync published.
  const fullHead = '50f5f1589674f48ff9809d2718bbdab00e9d2a68';
  context.appData = { lastSync: synced.synced_at, state: { git_hash: '50f5f1589', synced_at: synced.synced_at, sorry_db: { publish: { git_hash_full: fullHead, tree_dirty: true } } } };
  const pubHTML = context.renderRoadmap(synced, continuity, null);
  assert.ok(pubHTML.includes('The same sync published the tree at commit'), 'same sync stamp says so');
  // A publish without source_dirty measured tree_dirty over PhysProof/ only and is worded so.
  assert.ok(pubHTML.includes('/commit/' + fullHead) && pubHTML.includes(', with uncommitted changes under PhysProof/.'), 'full revision and dirty flag');
  assert.ok(!pubHTML.includes('PhysProof.lean'), 'a tree_dirty-only publish makes no claim about the root module');
  // 2026-10-11: source_dirty covers PhysProof/ and PhysProof.lean and wins when present.
  context.appData.state.sorry_db.publish = { git_hash_full: fullHead, tree_dirty: false, source_dirty: true };
  assert.ok(context.renderRoadmap(synced, continuity, null).includes(', with uncommitted changes under PhysProof/ or to PhysProof.lean.'), 'source_dirty names the root module');
  context.appData.state.sorry_db.publish = { git_hash_full: fullHead, tree_dirty: true, source_dirty: false };
  assert.ok(!context.renderRoadmap(synced, continuity, null).includes('uncommitted changes'), 'a clean source_dirty overrides tree_dirty');
  context.appData = { lastSync: '2026-10-06T05:00:00Z', state: { git_hash: '50f5f1589', synced_at: '2026-10-06T05:00:00Z', sorry_db: { stats: {} } } };
  const laterHTML = context.renderRoadmap(synced, continuity, null);
  assert.ok(laterHTML.includes('The latest data sync (2026-10-06 05:00 UTC) published the tree at commit') && laterHTML.includes('/commit/50f5f1589'), 'a later sync is named with its own stamp');
  assert.ok(!laterHTML.includes('uncommitted changes under PhysProof/'), 'no dirty claim without provenance');
  context.appData = { lastSync: null, state: { git_hash: 'not-a-hash' } };
  assert.ok(!context.renderRoadmap(synced, continuity, null).includes('published the tree'), 'an invalid revision is not shown');

  // s920 C7: an open tab soft-reloads when a new sync lands; a failed soft
  // reload keeps the previous copies and says so.
  calls = [];
  context.fetch = async url => { calls.push(url); return url === '/api/roadmap' ? respond(200, synced) : respond(200, continuity); };
  context.appData = { lastSync: 'S1' };
  await context.rmLoad(true);
  assert.equal(context.PP_ROADMAP.loadedSync, 'S1', 'the copy records the sync it was fetched under');
  calls = [];
  await context.initRoadmapView();
  assert.equal(calls.length, 0, 'same sync: a redraw does not refetch');
  context.appData.lastSync = 'S2';
  context.fetch = async url => { calls.push(url); return respond(503, { status: 'unavailable', error: 'Edge hiccup.' }); };
  await context.initRoadmapView();
  assert.equal(calls.length, 2, 'a new sync triggers one soft reload of both reports');
  assert.ok(context.PP_ROADMAP.roadmap && context.PP_ROADMAP.continuity, 'a failed soft reload keeps both previous copies');
  const softFail = context.renderRoadmap();
  assert.ok(softFail.includes('The previous copy remains below.'), 'the roadmap failure is disclosed');
  assert.ok(softFail.includes('data-roadmap-records-refresh="failed"') && softFail.includes('this is the previous report'), 'the records failure is disclosed');
  assert.ok(Object.values(badges(softFail)).flat().every(st => st !== 'unknown'), 'statuses stay on the previous records');
  calls = [];
  await context.initRoadmapView();
  assert.equal(calls.length, 0, 'a failed soft reload is not retried until the next sync or a click');
  context.fetch = async url => { calls.push(url); return url === '/api/roadmap' ? respond(200, synced) : respond(503, { error: 'still down' }); };
  await context.rmLoad(true);
  assert.equal(context.PP_ROADMAP.continuity, null, 'the explicit Refresh still clears records it cannot re-read');
  delete context.appData;
  console.log('PASS roadmap rendering: shared markdown renderer, sections, list numbering, decision badges, unknown vs missing records, bundled and unsynced states, real ROADMAP.md coverage, fetch lifecycle, unverified badge, published-tree receipt, soft reload on a new sync');
}
main().catch(error => { console.error(error); process.exitCode = 1; });
