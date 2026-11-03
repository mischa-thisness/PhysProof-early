#!/usr/bin/env node
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { webcrypto, createHash } = require('node:crypto');

async function main() {
  const source = fs.readFileSync(path.join(__dirname, '../dashboard/src/html/session-continuity.js'), 'utf8');
  const mod = await import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'));
  const context = vm.createContext({ console, URL, URLSearchParams, Date, setTimeout, clearTimeout, AbortController, crypto: webcrypto, TextEncoder });
  new vm.Script(mod.SESSION_CONTINUITY_JS, { filename: 'session-continuity-client.js' }).runInContext(context);
  context.renderMd = text => '<p>' + context.scEsc(text) + '</p>';
  context.ppSvgSlotsHtml = () => '<svg aria-label="preserved artwork"></svg>';
  context.renderHeartbeatCardHTML = e => '<article class="hb-card">' + context.scEsc(e.body_md) + context.scHeartbeatFollowups(e) + '</article>';
  const events = [
    { type: 'note', target: 'orphan', message: 'No anchor', timestamp: '2026-10-01T00:00:00Z' },
    { type: 'session_start', target: 'session_913', timestamp: '2026-10-01T01:00:00Z' },
    { type: 'stuck', target: 'Stone', message: 'Original obstacle || A locked clock', analogy: 'A locked clock', timestamp: '2026-10-01T02:00:00Z' },
    { type: 'session_end', target: 'session_913', timestamp: '2026-10-01T03:00:00Z' },
    { type: 'session_start', target: 'session_914', timestamp: '2026-10-02T01:00:00Z' },
    { event_id: 'proof-914', session_id: '914', investigation_id: 'stone', type: 'proved', target: 'Stone', message: 'The exact claim passed', timestamp: '2026-10-02T02:00:00Z' },
    { type: 'session_end', target: 'session_914', timestamp: '2026-10-02T03:00:00Z' },
    { type: 'note', target: 'Stone', message: 'Outside bounds', timestamp: '2026-10-02T04:00:00Z' }
  ];
  const report = {
    schema_version: 1, generated_at: '2026-10-02T04:00:00Z', source_revision: 'a'.repeat(40), events: [], warnings: [],
    sessions: { '914': { id: 'capsule-914', session_id: '914', title: 'The whole clock', outcome: 'The domain is exact.', changes: ['A stronger construction'], uncertainty: 'Publication not checked.', next_decision: 'Check publication.', author: 'Codex', recorded_at: '2026-10-02T04:00:00Z', evidence: [] } },
    investigations: [{ id: 'record-stone', investigation_id: 'stone', title: 'Stone correspondence', question: 'Can the full generator be identified?', session_ids: ['913', '914'], targets: ['Stone'], status: 'answered', evidence: [] }],
    decisions: [{ id: 'decision-record', decision_id: 'publish', session_id: '914', text: 'Check the exact deployment.', status: 'open', evidence: [] }],
    followups: [{ id: 'followup', session_id: '915', recorded_at: '2026-10-03T00:00:00Z', subject: { kind: 'event', session_id: '913', target: 'Stone', type: 'stuck' }, status: 'resolved', summary: 'The later proof closes this obstacle.', match_status: 'unresolved', evidence_valid: true, evidence: [{ label: 'Proof source', path: 'PhysProof/Analysis/Stone.lean' }] }]
  };
  context.SC.data = report;
  const attributed = context.scAttributeEvents(events);
  assert.equal(attributed[0]._scSession, '', 'unbounded earlier activity stays unassigned');
  assert.equal(attributed[2]._scSession, '913');
  assert.equal(attributed[2]._scAttribution, 'inferred');
  assert.equal(attributed[5]._scAttribution, 'explicit');
  assert.equal(attributed[7]._scSession, '', 'activity after a closed session is not assigned forward');
  const missingEnd = context.scAttributeEvents(events.slice(0, 3));
  assert.equal(missingEnd[2]._scSession, '', 'an open anchor alone cannot assign unbounded legacy history');
  context.SC.allEvents = attributed;
  assert.equal(context.scInvestigationFor(attributed[2]).id, 'stone', 'reviewed exact session+target link is visible');
  assert.equal(context.scInvestigationFor(attributed[7]), null, 'same target without session cannot cross-link');
  const unrelated = { ...attributed[5], session_id: '999', _scSession: '999', investigation_id: undefined };
  assert.equal(context.scInvestigationFor(unrelated), null, 'same target in another session stays unrelated');
  const nonconsecutive = [attributed[5], { ...unrelated, event_id: 'other', message: 'Unrelated step' }, attributed[2]];
  const grouped = context.scRenderEventGroups(nonconsecutive, e => '<p>' + context.scEsc(e.message) + '</p>', () => null);
  assert.equal((grouped.match(/data-sc-investigation="stone"/g) || []).length, 1, 'nonconsecutive linked steps form one investigation');
  assert.ok(grouped.includes('Unrelated step'));
  assert.ok(grouped.includes('2 linked steps'));
  const reserved = context.scRenderEventGroups(nonconsecutive.map(e => ({ ...e, investigation_id: 'constructor' })), e => '<p>' + context.scEsc(e.message) + '</p>', () => null);
  assert.ok(reserved.includes('3 linked steps'), 'valid reserved-property names group without prototype collisions');
  assert.equal(context.scEventMessage(attributed[2]), 'Original obstacle', 'the separately shown PLG is not repeated inline');
  assert.equal(context.scEventMessage({ message: 'Claim || A different layer', analogy: 'Another analogy' }), 'Claim || A different layer');
  const linked = context.scEventFollowups(attributed[2]);
  assert.ok(linked.includes('The later proof closes this obstacle.'));
  assert.ok(linked.includes('Resolved'));
  assert.ok(linked.includes('2026-10-03'), 'later follow-up carries its own date');
  assert.ok(linked.includes('Inferred session'), 'legacy follow-up inference remains disclosed');
  assert.ok(!context.scEventFollowups({ ...attributed[2], _scConflict: true }).includes('>Resolved<'), 'identity conflicts cannot resolve historical alerts');
  context.SC.allEvents = attributed.concat([{ ...attributed[2], timestamp: '2026-10-01T02:30:00Z' }]);
  assert.ok(!context.scEventFollowups(attributed[2]).includes('>Resolved<'), 'ambiguous target selectors cannot resolve both events');
  context.SC.allEvents = attributed;
  report.followups[0].evidence_valid = false;
  assert.ok(!context.scEventFollowups(attributed[2]).includes('>Resolved<'), 'invalid evidence cannot resolve an alert');
  report.followups[0].evidence_valid = true;
  report.followups.push(
    { id: 'hb-bare', session_id: '968', recorded_at: '2026-10-18T00:00:00Z', subject: { kind: 'heartbeat', id: '752' }, status: 'revised', summary: 'Bare heartbeat ID matched.', match_status: 'unresolved', evidence_valid: true, evidence: [{ label: 'Journal', path: 'JOURNAL/session-966.md' }] },
    { id: 'hb-prefixed', session_id: '967', recorded_at: '2026-10-17T00:00:00Z', subject: { kind: 'heartbeat', id: 'heartbeat-752' }, status: 'revised', summary: 'Prefixed heartbeat-752 ID matched.', match_status: 'unresolved', evidence_valid: true, evidence: [{ label: 'Journal', path: 'JOURNAL/session-966.md' }] }
  );
  const hbRendered = context.scHeartbeatFollowups({ n: 752, label: '752', session: '966' });
  assert.ok(hbRendered.includes('Bare heartbeat ID matched.') && hbRendered.includes('Prefixed heartbeat-752 ID matched.'), 'scHeartbeatFollowups matches both bare NNN and heartbeat-NNN');
  const session = { id: '914', markdown: '---\nsorrys_proved: 0\n---\n# Session 914 — Original title\n\nFull technical record.\n\n```lean\n#check Stone\n```' };
  const journal = context.scRenderJournal(session);
  assert.ok(journal.includes('The whole clock'));
  assert.ok(journal.includes('The domain is exact.'));
  assert.ok(!journal.includes('sorrys_proved:'), 'frontmatter is hidden from reading content');
  assert.ok(journal.indexOf('The domain is exact.') < journal.indexOf('preserved artwork'), 'capsule precedes artwork and technical detail');
  assert.ok(journal.includes('<summary>Full technical record</summary>'));
  assert.ok(journal.includes('Full technical record.'));
  const legacy = context.scRenderJournal({ ...session, id: '912' });
  assert.ok(legacy.includes('No authored reader capsule'));
  assert.ok(legacy.includes('Full technical record.'));
  assert.ok(context.scRenderJournal({ ...session, id: '916' }).includes('Required reader capsule missing'), 'new sessions are not mislabeled legacy');
  const cached = context.SC.data; context.SC.data = null;
  assert.ok(context.scRenderJournal({ ...session, id: '912' }).includes('capsule presence is unknown'), 'unavailable report cannot establish a missing legacy capsule');
  context.SC.data = cached;
  report.sessions['914'].conflict = true;
  assert.ok(!context.scRenderJournal(session).includes('research-lede">The domain is exact.'), 'conflicting outcome is not promoted into the reading summary');
  assert.ok(context.scRenderJournal(session).includes('Conflicting capsule records'));
  report.sessions['914'].conflict = false;
  report.sessions['914'].evidence_valid = false;
  assert.ok(!context.scRenderJournal(session).includes('research-lede">The domain is exact.'), 'unverified evidence is not promoted into the reading summary');
  assert.ok(context.scRenderJournal(session).includes('The domain is exact.'), 'unverified account remains in the original sources');
  report.sessions['914'].evidence_valid = true;
  const originalCapsule = report.sessions['914'];
  const geometry = { ...originalCapsule, investigation_id: 'geometry', title: 'Geometry account', outcome: 'A derivative was checked.' };
  const tooling = { ...originalCapsule, id: 'tooling-account', author: 'Claude Fable', investigation_ids: ['tooling'], title: 'Tooling account', outcome: 'The tool passed.' };
  report.sessions['914'] = { ...tooling, records: [geometry, tooling], conflict: false };
  const shared = context.scRenderJournal(session);
  assert.ok(shared.includes('A derivative was checked.') && shared.includes('The tool passed.'), 'all independent accounts remain visible');
  assert.ok(shared.includes('Codex') && shared.includes('Claude Fable'), 'each account retains authorship');
  assert.ok(shared.includes('Investigation: geometry') && shared.includes('Investigation: tooling'));
  assert.ok(!shared.includes('Conflicting capsule records'), 'independent work is not displayed as disagreement');
  assert.ok(shared.includes('Session 914 — Original title'), 'the latest account does not replace the shared journal title');
  context.SC.session = '914';
  assert.ok(context.scLatestFinding([]).finding.includes('no single finding'), 'context does not choose the latest author');
  context.SC.investigation = 'geometry';
  assert.equal(context.scLatestFinding([]).finding, geometry.outcome, 'explicit scope selects its own finding');
  context.SC.session = '';
  assert.ok(context.scInvestigationSessions().includes('914'), 'capsule-only investigation retains its session');
  assert.equal(context.scLatestFinding([]).finding, geometry.outcome, 'investigation-only selection finds its account');
  context.SC.investigation = 'tooling';
  assert.equal(context.scLatestFinding([]).finding, tooling.outcome, 'plural scope is selectable');
  context.SC.investigation = 'unrelated';
  assert.ok(!context.scLatestFinding([]).finding.includes(tooling.outcome), 'unrelated scope cannot inherit latest capsule');
  context.SC.investigation = '';
  geometry.evidence_valid = false;
  assert.ok(context.scRenderJournal(session).includes('Recorded evidence is missing.'));
  context.SC.investigation = 'geometry';
  assert.equal(context.scContextCapsule(report.sessions['914']), null, 'missing evidence cannot supply a verified context');
  context.SC.investigation = ''; context.SC.session = '';
  report.sessions['914'] = originalCapsule;
  // The editorial explanation is separately authored and exactly scoped; all
  // historical accounts remain in Sources and full journal.
  context.PP_RESEARCH_EXPLAINERS = [{ id: 'lesson-914', session_ids: ['914'], investigation_ids: ['stone'],
    title: 'A source-guided explanation', question: 'What changed?', summary: 'The full domain is identified.',
    mechanism: 'The original theorem explains the mechanism.', why: 'The scope is explicit.', limitation: 'Publication remains unchecked.',
    author: 'Editorial author', recorded_at: '2026-10-05T00:00:00Z', sources: [{label:'Proof source',path:'PhysProof/Analysis/Stone.lean'}],
    analogy: {text:'A clock with a complete face.',confidence:81,breaks:'The clock is only a metaphor.'}, steps: [{label:'Read',text:'Check the cited statement.'}] }];
  context.SC.investigation = 'stone';
  const edition = context.scRenderJournal(session);
  assert.ok(edition.includes('A source-guided explanation') && edition.includes('Editorial author'));
  assert.ok(edition.includes('2026-10-05') && edition.includes('not a new verification receipt'));
  assert.ok(edition.includes('Publication remains unchecked.') && edition.includes('Analogy fidelity 81/100'));
  assert.ok(edition.includes('Sources and full journal') && edition.includes('Full technical record.'));
  assert.ok(edition.includes('data-sc-source="PhysProof/Analysis/Stone.lean"'), 'editorial source opens the existing source reader');
  context.SC.investigation = 'unrelated';
  assert.ok(!context.scRenderJournal(session).includes('A source-guided explanation'), 'editorial note never leaks to a different investigation');
  context.SC.investigation = '';
  assert.ok(!context.scRenderJournal({...session,id:'915'}).includes('A source-guided explanation'), 'editorial note never leaks to a different session');
  context.PP_RESEARCH_EXPLAINERS = [];
  context.heartbeatsData = {entries:[
    {n:752,session:'914',body_md:'Original reflection body.'},
    {n:753,session:'915',body_md:'Different session.'},
    {n:754,body_md:'Unassigned reflection.'}
  ]};
  const reflections=context.scResearchReflections('914');
  assert.ok(reflections.includes('Original reflection body.') && reflections.includes('Prefixed heartbeat-752 ID matched.'));
  assert.ok(reflections.includes('dated follow-up') && reflections.includes('reflection-914-752'));
  assert.ok(!reflections.includes('Different session.') && !reflections.includes('Unassigned reflection.'));
  assert.ok(context.scResearchReflections('').includes('Unassigned reflection.'), 'unassigned records retain a separate home');
  context.SC.session='914';
  assert.ok(!context.scResearchReflections('').includes('Unassigned reflection.'), 'unassigned records do not imply selected-session ownership');
  context.SC.investigation='stone';
  assert.ok(context.scResearchReflections('914').includes('not linked to this investigation individually'), 'unscoped reflections remain labelled as session context');
  context.heartbeatsData.entries.push({n:755,session:'914',investigation_id:'other',body_md:'Other investigation reflection.'}, {n:756,session:'920',investigation_ids:['stone'],body_md:'Heartbeat-only investigation session.'});
  assert.ok(!context.scResearchReflections('914').includes('Other investigation reflection.'), 'explicit other-investigation reflection is excluded');
  context.SC.session='';
  assert.ok(context.scResearchReflections('920').includes('Heartbeat-only investigation session.'), 'explicit heartbeat scope contributes session membership without a journal or capsule');
  context.SC.investigation='';context.SC.session='';
  context.heartbeatsData=null;
  const hostile = context.scEvidence([{ label: '<img src=x>', url: 'javascript:alert(1)' }, { path: '../../private', label: 'unsafe' }, { path: '/Users/m/private', label: 'absolute' }]);
  assert.ok(!hostile.includes('href='));
  assert.ok(!hostile.includes('<img'));
  for (const value of ['heartbeats.md', 'PhysProof.lean', 'Papers/p-vs-np/index.html', 'dashboard/src/html/client-app.js', 'tests/example.js', '.roads.json']) {
    assert.equal(context.scSafePath(value), value, 'public producer evidence path stays linked: ' + value);
  }
  for (const value of ['.env', 'docs/.secret.json', 'docs/../private.md', 'docs/%2e%2e/private.md', 'docs//file.md']) assert.equal(context.scSafePath(value), '');
  report.decisions[0].effective_status = 'verified';
  assert.equal(context.scPendingDecisions().length, 0, 'verified decisions are no longer pending');
  report.decisions[0].effective_status = 'open';
  context.SC.investigation = 'stone';
  report.decisions.push({ ...report.decisions[0], id: 'another-decision', investigation_id: 'unrelated' });
  assert.equal(context.scPendingDecisions().length, 1, 'another investigation decision in the same session is excluded');
  assert.ok(context.scDecisionTrail().includes('Session-level context'), 'unassigned decisions remain visibly session context');
  context.SC.investigation = '';
  const contextHTML = context.scContextHTML(attributed);
  assert.ok(contextHTML.includes('Recorded target'));
  assert.ok(contextHTML.includes('Stone'));
  assert.equal(context.scFreshness('2000-01-01T00:00:00Z').status, 'stale');
  assert.equal(context.scFreshness('not a date').status, 'unknown');
  assert.ok(mod.SESSION_CONTINUITY_CSS.includes('prefers-reduced-motion'));
  assert.match(mod.SESSION_CONTINUITY_CSS, /(?:font-family|--sc-prose):system-ui/);
  assert.ok(mod.SESSION_CONTINUITY_CSS.includes('monospace'));
  const merged = context.scMergeEvents([events[5]], [events[5]]);
  assert.equal(merged.length, 1, 'immutable event retry is deduplicated by explicit identity');
  const original = { event_id: 'long-event', session_id: '914', attribution: 'explicit', type: 'insight', target: 'T'.repeat(150), message: '[hypothesis] ' + 'M'.repeat(2500), agent: 'Codex', progress: 0.5, detail: { received_at: 'retain nested value', text: 'λ → 一' } };
  function canonical(value) { if (Array.isArray(value)) return value.map(canonical); if (value && typeof value === 'object') return Object.fromEntries(Object.keys(value).sort().map(k => [k, canonical(value[k])])); return value; }
  const digest = value => createHash('sha256').update(JSON.stringify(canonical(Object.fromEntries(Object.entries(value).filter(([k]) => !['received_at', '_identity_sha256'].includes(k)))))).digest('hex');
  const normalized = { ...original, target: 'T'.repeat(120) + '...', type: 'hypothesis', message: 'M'.repeat(2000) + '...', received_at: '2026-10-04T00:00:00Z', _identity_sha256: digest(original) };
  await context.scHashArchiveEvents([original]);
  const mergedLong = context.scMergeEvents([normalized], [original]);
  assert.ok(!mergedLong[0]._scConflict, 'exact server display normalization is not a false conflict');
  assert.equal(mergedLong[0].message, original.message, 'full archived source remains displayed');
  assert.ok(mergedLong[0]._scDisplayNormalized);
  assert.ok(!mergedLong[0]._scIdentityUnverified, 'preserved original attribution, nested metadata, Unicode and floats match the backend fingerprint');
  assert.ok(context.scMergeEvents([{ ...normalized, _identity_sha256: digest({ ...original, message: original.message + 'different suffix' }) }], [original])[0]._scConflict, 'different originals with identical shortened displays remain conflicting');
  assert.ok(context.scMergeEvents([{ ...normalized, _identity_sha256: undefined }], [original])[0]._scIdentityUnverified, 'lossy normalization without fingerprint remains unverified');
  const noAttribution = { ...original }; delete noAttribution.attribution;
  await context.scHashArchiveEvents([noAttribution]);
  assert.ok(!context.scMergeEvents([{ ...normalized, attribution: undefined, _identity_sha256: digest(noAttribution) }], [noAttribution])[0]._scConflict, 'legacy originals without attribution retain their exact identity');
  assert.ok(context.scMergeEvents([{ ...normalized, agent: 'Other' }], [original])[0]._scConflict, 'normalization does not excuse changed identity fields');
  assert.ok(context.scMergeEvents([], [original, { ...original, message: original.message + 'different suffix' }])[0]._scConflict, 'distinct original archives do not merge through a common shortened prefix');
  console.log('PASS session continuity rendering: attribution bounds, linked investigations, immutable followups, evidence controls, journal reading, PLG deduplication');
}
main().catch(error => { console.error(error); process.exitCode = 1; });
