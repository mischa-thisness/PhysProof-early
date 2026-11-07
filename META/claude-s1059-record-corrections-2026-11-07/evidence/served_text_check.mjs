// Fetch routes from the locally built worker and check the corrected strings.
// Usage: node served_text_check.mjs <path-to-dist/index.js>
import vm from 'node:vm';
const worker = (await import(process.argv[2])).default;
const env = { PHYSPROOF: { get: async () => null } };
const ctx = { waitUntil() {} };
const BAD = ['four minimal', 'FHJ', 'FJK', 'Δ ≥ 1', '\\u0394 \\u2265 1', 'diagonal ground-state gap',
  'universal spectral-gap', 'GridEntropySetup', 'hasAreaLaw_basisState',
  'gridHamiltonian_diagonal_basis_uniqueGround_and_gap', 'No spectral-gap bound for diagonal Hamiltonians',
  // Polish round: the paper's unreproduced counts and the over-broad no-gap clause.
  '10,275 Lean lines, 282 pure-kernel declarations, 94 controls', 'no spectral gap is assumed or proved'];
const COUNTS = '+11,216 net Lean lines, 283 new pure-kernel-guarded declarations, 108 inline examples';
const GOOD = {
  '/papers': ['two minimal 3-site recovery keys (FGH, FGK)', COUNTS],
  '/cluster-area-law': ['two 3-site keys FGH and FGK', 'the theorem neither assumes nor proves a spectral gap', COUNTS],
  '/': ['two minimal 3-site recovery keys (FGH, FGK)', COUNTS],
  '/argon.js': ['two minimal 3-site recovery keys (FGH, FGK)', 'No general spectral-gap bound for computational-basis diagonal Hamiltonians is proved', COUNTS],
};
let fail = 0;
for (const route of Object.keys(GOOD)) {
  const res = await worker.fetch(new Request('https://physproof.thisness.us' + route), env, ctx);
  const raw = await res.text();
  // Decode JS unicode escapes so both escaped and literal forms are searched.
  const text = raw.replace(/\\u([0-9a-fA-F]{4})/g, (_, h) => String.fromCharCode(parseInt(h, 16)));
  const bad = BAD.filter(b => raw.includes(b) || text.includes(b));
  const missing = GOOD[route].filter(g => !text.includes(g));
  let scripts = 0, parseErr = 0;
  if (!route.endsWith('.js')) {
    for (const m of raw.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)) {
      if (/src=|application\/ld\+json|application\/json/.test(m[1])) continue;
      try { new vm.Script(m[2]); scripts++; } catch (e) { parseErr++; console.log('PARSE', route, e.message); }
    }
  } else {
    try { new vm.Script(raw); scripts = 1; } catch (e) { parseErr++; console.log('PARSE', route, e.message); }
  }
  const ok = res.status === 200 && bad.length === 0 && missing.length === 0 && parseErr === 0;
  if (!ok) fail++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${route} status=${res.status} bytes=${raw.length} scripts_parsed=${scripts} parse_errors=${parseErr} stale=${JSON.stringify(bad)} missing=${JSON.stringify(missing)}`);
}
// The old dangling paper anchor still ships inside the bundled paper (out of claim; integrator request).
const paper = await (await worker.fetch(new Request('https://physproof.thisness.us/cluster-area-law'), env, ctx)).text();
console.log('INFO /cluster-area-law still contains threeBoxClusterCoherent_mutualInformation_eq_iff (paper body, outside claim):',
  paper.includes('threeBoxClusterCoherent_mutualInformation_eq_iff'));
process.exit(fail ? 1 : 0);
