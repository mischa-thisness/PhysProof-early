#!/usr/bin/env node
// scripts/fix-paper-mobile-math.js
//
// Mobile-audit P0 fixes applied uniformly to every paper source under Papers/:
//
//   [0] MathJax client-side typesetting froze the phone main thread for minutes
//       on heavy papers (/awareness 8+ min). Fix: add `loader:{load:['ui/lazy']}`
//       to the MathJax config so math typesets lazily as it scrolls into view
//       instead of the whole document up-front. (MathJax 3.2's own extension —
//       near-zero risk, recommended for long pages.)
//
//   [1] Inline/display math forced a 366-738px layout viewport at 320px (zoom-out)
//       because the served `mjx-container{max-width:100%;overflow-x:auto}` guard is
//       ineffective: MathJax sets an intrinsic min-width the non-!important rule
//       can't beat. Fix: a stronger ≤768px rule that caps width with !important,
//       zeroes the min-width on inline math, and lets over-wide formulas scroll.
//
// Edits Papers/<name>/index.html in place. Idempotent. After running, re-run the
// per-paper bundlers + `npm run build`. Standalone Papers/*/index.html keep their
// own (now-fixed) MathJax for direct viewing; the bundlers embed the same source.

'use strict';
const fs = require('fs');
const path = require('path');
const ROOT = path.resolve(__dirname, '..');

const PAPERS = [
  'Papers/awareness', 'Papers/bootstrap', 'Papers/chiang-reply',
  'Papers/compression-intelligence', 'Papers/gup', 'Papers/in-verse-elephant',
  'Papers/quantum-cyclic-universe', 'Papers/riemann',
  'Papers/theorem-shorts/signed-riesz', 'Papers/validation-as-proof',
  'Papers/yang-mills',
];

const OLD_CSS = 'mjx-container,.MathJax,math{max-width:100%;overflow-x:auto}';
// Stronger, effective containment. Display math (block) scrolls; inline math gets
// min-width:0 so MathJax's intrinsic min-width can't expand the page, and scrolls
// when a single formula is still wider than the column.
const NEW_CSS = 'mjx-container{max-width:100%!important}mjx-container[display="true"]{overflow-x:auto;overflow-y:hidden;max-width:100%!important}mjx-container:not([display="true"]){min-width:0!important;overflow-x:auto;overflow-y:hidden;vertical-align:middle}.MathJax,math{max-width:100%;overflow-x:auto}';

// A self-contained MathJax config for papers that ship none (chiang-reply,
// compression-intelligence, in-verse-elephant) — inserted before the tex-chtml
// <script>. Includes the lazy loader.
const INJECT_CONFIG = '<script>\n  window.MathJax = {\n    loader: { load: ["ui/lazy"] },\n    tex: { inlineMath: [["$","$"],["\\\\(","\\\\)"]], displayMath: [["$$","$$"],["\\\\[","\\\\]"]], tags: "none" }\n  };\n</script>\n';

const TEX_CHTML_RE = /<script id="MathJax-script"[^>]*src="[^"]*tex-chtml\.js"[^>]*><\/script>|<script async src="[^"]*tex-chtml\.js"[^>]*><\/script>/;

let changed = 0, skipped = 0;
for (const dir of PAPERS) {
  const file = path.join(ROOT, dir, 'index.html');
  if (!fs.existsSync(file)) { console.log('  (absent) ' + dir); continue; }
  let html = fs.readFileSync(file, 'utf8');
  const before = html;

  // --- [1] strengthen the mobile math CSS (every paper has the exact OLD_CSS) ---
  if (html.includes(OLD_CSS)) {
    html = html.split(OLD_CSS).join(NEW_CSS);
  } else if (!html.includes('mjx-container[display="true"]')) {
    console.log('  WARN no known mjx CSS in ' + dir);
  }

  // --- [0] add the lazy loader to the MathJax config ---
  if (/window\.MathJax\s*=\s*\{/.test(html)) {
    if (!/loader\s*:/.test(html)) {
      html = html.replace(/window\.MathJax\s*=\s*\{/, 'window.MathJax = {\n    loader: { load: ["ui/lazy"] },');
    }
  } else if (TEX_CHTML_RE.test(html)) {
    // No config block — inject one (with the loader) right before the script.
    html = html.replace(TEX_CHTML_RE, function(m) { return INJECT_CONFIG + m; });
  } else {
    console.log('  WARN no MathJax script in ' + dir);
  }

  if (html !== before) {
    fs.writeFileSync(file, html);
    console.log('  fixed   ' + dir);
    changed++;
  } else {
    console.log('  nochange ' + dir);
    skipped++;
  }
}
console.log('\nDone: ' + changed + ' changed, ' + skipped + ' unchanged.');
