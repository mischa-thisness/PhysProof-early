// Run after the dashboard build; catches missing editorial data and broken
// emitted reader scripts across every companion and pillar paper.
import assert from 'node:assert/strict';
import vm from 'node:vm';
import worker from '../dashboard/dist/index.js';
import { SITE_PAGES } from '../dashboard/src/lib/site-registry.js';
import { PAPER_GUIDES, PAPER_TOPICS, READING_PATHS } from '../dashboard/src/lib/reading-guide.js';

const papers = SITE_PAGES.filter(p => ['paper', 'pillar'].includes(p.section));
assert.deepEqual(Object.keys(PAPER_GUIDES).sort(), papers.map(p => p.href).sort());
for (const path of READING_PATHS) {
  assert.equal(new Set(path.steps.map(p => p.href)).size, path.steps.length);
  for (const step of path.steps) assert(SITE_PAGES.some(p => p.href === step.href), step.href);
}
let scripts = 0;
for (const paper of papers) {
  const guide = PAPER_GUIDES[paper.href];
  assert(guide.contribution && guide.limit && guide.topics.length, paper.href);
  for (const topic of guide.topics) assert(PAPER_TOPICS[topic], topic);
  const res = await worker.fetch(new Request('https://physproof.thisness.us' + paper.href), {PHYSPROOF:{get:async()=>null}}, {waitUntil(){}});
  assert.equal(res.status, 200, paper.href);
  const html = await res.text();
  assert.match(html, /class="pp-sat-sec pp-back-papers" href="\/papers"/);
  assert.match(html, /aria-label="Continue reading"/);
  for (const match of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)) {
    if (/src=|application\/ld\+json|application\/json/.test(match[1])) continue;
    new vm.Script(match[2], { filename:paper.href });
    scripts++;
  }
}
console.log(`PASS: ${papers.length} research routes, complete scope/topic coverage, reading-path destinations, return links, related reading, ${scripts} emitted scripts`);
