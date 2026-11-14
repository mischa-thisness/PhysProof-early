#!/usr/bin/env node
// validate-dashboard-js.js — Pre-deploy validation for dashboard client-side JS
//
// Validates the SOURCE template literals for known classes of bugs that
// cause blank pages when template-literal escaping goes wrong:
//   1. Comment-eating-code: // ===...function on a single line
//   2. Unescaped apostrophes: \u0027 (single backslash) in template literal
//   3. Broken regex escapes: an odd backslash run before s d w b S D W B or .
//   4. Unclosed functions: brace mismatch in the client-side JS
//   5. Array bracket mismatch: unbalanced [] in data structures (Session 163)
//   6. esbuild config guard: minify must be true (Session 163)
//   7. V8 syntax check: every inline <script> of the rendered SPA (Session 163)
//   8. Stray backtick inside a client-JS template literal
//   9. Template exports: every *_JS fragment parses, every *_CSS is a real string
//
// Checks the SOURCE modules (not the minified build) because the escaping bugs
// exist at the source level and are invisible after minification. Nothing here
// needs dashboard/dist; the optional dist argument adds a bad-pattern scan of
// the built worker.
//
// Exit 0 = clean, Exit 1 = errors found.
//
// Usage: node scripts/validate-dashboard-js.js [path/to/dist/index.js]

const fs = require('fs');
const vm = require('vm');
const path = require('path');
const { pathToFileURL } = require('url');

// The dashboard modules are ESM in a package.json without "type", so importing
// them prints MODULE_TYPELESS_PACKAGE_JSON once per module. Drop only that one.
{
  const defaultWarning = process.listeners('warning');
  process.removeAllListeners('warning');
  process.on('warning', w => {
    if (w.code !== 'MODULE_TYPELESS_PACKAGE_JSON') for (const l of defaultWarning) l(w);
  });
}

const shellFile = path.join(__dirname, '..', 'dashboard', 'src', 'html', 'shell.js');
const srcDir = path.join(__dirname, '..', 'dashboard', 'src');
const distFile = process.argv[2] || path.join(__dirname, '..', 'dashboard', 'dist', 'index.js');

// Source-level checks 1-4 and 8 scan the inside of a template literal, because
// that is where the escaping hazards live. They used to have exactly one target
// (shell.js's HTML_BODY, which held all 21,418 lines of client JS).
//
// 2026-07-29: the client JS moved to html/client-app.js. Left alone, all five
// checks would have kept passing while scanning a 750-line shell.js that no
// longer contains a single line of the code they exist to protect — a silently
// disabled gate, which is the exact failure mode this whole audit has been
// chasing. So the scan takes a LIST of (file, opening-marker) pairs, and a new
// file with a client-JS template literal must be added here.
const SOURCE_TARGETS = [
  { file: shellFile,
    marker: 'const HTML_BODY = `',
    label: 'shell.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'client-app.js'),
    marker: 'export const CLIENT_APP_JS = `',
    label: 'client-app.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'glossary.js'),
    marker: 'export const GLOSSARY_HTML = `',
    label: 'glossary.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'chsh.js'),
    marker: 'export const CHSH_HTML = `',
    label: 'chsh.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'darwinism.js'),
    marker: 'export const DARWINISM_HTML = `',
    label: 'darwinism.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'lib', 'satellite-chrome.js'),
    marker: 'const CHROME_SCRIPT = `',
    label: 'satellite-chrome.js (CHROME_SCRIPT)' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'lib', 'satellite-chrome.js'),
    marker: 'const PAPER_TOC_SCRIPT = `',
    label: 'satellite-chrome.js (PAPER_TOC_SCRIPT)' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'growth.js'),
    marker: 'export const GROWTH_HTML = `',
    label: 'growth.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'html', 'manifests.js'),
    marker: 'export const MANIFESTS_HTML = `',
    label: 'manifests.js' },
  { file: path.join(__dirname, '..', 'dashboard', 'src', 'labs', 'page.js'),
    marker: 'export const LABS_JS = String.raw`',
    label: 'labs/page.js',
    rawTemplate: true },
];

let errors = 0;
// Checks that could not run to a verdict (as opposed to checks that passed).
// Kept distinct so the final line never says "all checks passed" while a
// check is in a known-broken state. (audit 2026-07-28)
const inconclusiveChecks = [];

// ── Source-level checks (template literals) ──

for (const target of SOURCE_TARGETS) {
 if (!fs.existsSync(target.file)) {
  console.error(`WARNING: ${target.label} not found, skipping its source checks`);
 } else {
  const src = fs.readFileSync(target.file, 'utf8');
  const lines = src.split('\n');

  // Find the template literal boundaries (marker .. closing `;)
  let templateStart = -1;
  let templateEnd = lines.length - 1;
  for (let i = 0; i < lines.length; i++) {
    if (lines[i].includes(target.marker)) {
      templateStart = i;
      break;
    }
  }
  if (templateStart < 0) {
    console.error(`FAIL [missing-marker] ${target.label}: marker '${target.marker}' not found`);
    errors++;
    continue;
  }
  for (let i = templateStart + 1; i < lines.length; i++) {
    if (/^export function /.test(lines[i])) {
      templateEnd = i - 1;
      break;
    }
    if (lines[i].trimEnd().endsWith('`;')) {
      templateEnd = i;
      break;
    }
  }

  for (let i = templateStart; i <= templateEnd; i++) {
    const line = lines[i];
    const lineNum = i + 1;

    // Check 1: Comment separator eating code on the SAME line
    // Pattern: // ===...function or // ===...var (no newline between)
    if (/\/\/ =+(?:function |var |let |const |class )/.test(line)) {
      console.error(`FAIL [comment-eats-code] ${target.label}:${lineNum}: ${line.substring(0, 80)}`);
      errors++;
    }

    // Check 2: \u0027 inside single-quoted strings (non-String.raw templates)
    if (!target.rawTemplate && /[^\\]\\u0027/.test(line) && /^\s*\+?\s*'/.test(line)) {
      console.error(`FAIL [unescaped-apostrophe] ${target.label}:${lineNum}: \\u0027 in single-quoted string`);
      console.error(`  ${line.substring(0, 100)}`);
      console.error(`  Fix: use double quotes ("Sorry'd ...") or \\\\u0027`);
      errors++;
    }

    // Check 3: Regex escapes eaten by template literal (non-String.raw templates)
    if (!target.rawTemplate && !/^\s*(\/\/|\/\*|\*)/.test(line)) {
      for (const m of line.matchAll(/(\\+)([sdwbSDWB.])/g)) {
        if (m[1].length % 2 === 1) {
          console.error(`FAIL [regex-escape] ${target.label}:${lineNum}: odd backslash run before '${m[2]}' inside template literal`);
          console.error(`  ${line.substring(0, 100)}`);
          console.error(`  Fix: double the backslashes (\\\\s, \\\\d, \\\\. etc.)`);
          errors++;
        }
      }
    }
  }

  // Check 8: stray backtick inside the template literal.
  {
    const bt = [];
    for (let i = templateStart; i <= templateEnd; i++) {
      const ln = lines[i];
      for (let j = 0; j < ln.length; j++) {
        if (ln[j] === '`' && (j === 0 || ln[j - 1] !== '\\')) bt.push({ line: i + 1, text: ln });
      }
    }
    if (bt.length > 2) {
      for (const b of bt.slice(1, -1)) { // all but the opener (first) and closer (last)
        console.error(`FAIL [stray-backtick] line ${b.line}: unescaped backtick inside the ${target.label} template literal`);
        console.error(`  ${b.text.trim().substring(0, 90)}`);
        console.error('  A backtick here terminates the served string and breaks the build.');
        console.error('  Fix: remove it (do not backtick-quote identifiers in comments), or escape it as \\`.');
        errors++;
      }
    } else if (bt.length < 2) {
      console.error(`FAIL [stray-backtick] ${target.label} template span has <2 unescaped backticks — the literal scan looks malformed.`);
      errors++;
    }
  }

  // Check 4: Brace balance (original — full template)
  // Tracks ', ", and ` strings. Backtick template literals contain braces
  // (e.g., `${expr}`) that must not be counted as code braces.
  let depth = 0;
  let inString = false;
  let stringChar = '';
  let inLineComment = false;
  let inBlockComment = false;
  let prevChar = '';

  for (let i = templateStart; i <= templateEnd; i++) {
    const line = lines[i];

    inLineComment = false;

    for (let j = 0; j < line.length; j++) {
      const c = line[j];
      const next = j < line.length - 1 ? line[j + 1] : '';

      if (prevChar === '\\') { prevChar = ''; continue; }

      if (inBlockComment) {
        if (c === '*' && next === '/') { inBlockComment = false; j++; }
        prevChar = c;
        continue;
      }
      if (inLineComment) { prevChar = c; continue; }
      if (inString) {
        if (c === stringChar) inString = false;
        prevChar = c;
        continue;
      }

      if (c === '/' && next === '/') { inLineComment = true; prevChar = c; continue; }
      if (c === '/' && next === '*') { inBlockComment = true; j++; prevChar = c; continue; }
      if (c === "'" || c === '"' || c === '`') { inString = true; stringChar = c; prevChar = c; continue; }

      if (c === '{') depth++;
      if (c === '}') depth--;

      prevChar = c;
    }
  }

  let balanceOk = true;
  if (depth !== 0) {
    console.error(`FAIL [brace-balance] Template JS has ${depth > 0 ? depth + ' unclosed' : Math.abs(depth) + ' extra closing'} brace(s)`);
    console.error(`  This means a function body is missing its closing }`);
    errors++;
    balanceOk = false;
  }

  // Check 5: Bracket [] balance in data structures (Session 163)
  //
  // Session 163 root cause: NARRATIVE_CLAIMS evidence array was closed with `],`
  // then new entries were added OUTSIDE the array — a JS syntax error causing a
  // blank page. Full-template bracket counting has false positives from regex
  // char classes like /[^\s]/. Instead, scope to known data structure regions
  // where this class of bug occurs.
  // Both live in client-app.js. A marker that is not found fails, because a
  // renamed or removed structure would otherwise skip this check silently
  // (the two TIMELINE_* markers were removed with their code in round two of
  // the 2026-10-31 dashboard audit and had been skipping since).
  const DATA_STRUCTURES = target.label === 'client-app.js' ? [
    'var FORMAL_BOUNDS = [',
    'var NARRATIVE_CLAIMS = [',
  ] : [];

  for (const marker of DATA_STRUCTURES) {
    let bracketDepth = 0;
    let started = false;
    let startLine = 0;
    let bInString = false;
    let bStringChar = '';

    for (let i = 0; i < lines.length; i++) {
      if (!started) {
        if (lines[i].includes(marker)) { started = true; startLine = i + 1; bracketDepth = 0; }
        else continue;
      }

      for (let j = 0; j < lines[i].length; j++) {
        const c = lines[i][j];
        const prev = j > 0 ? lines[i][j - 1] : '';
        if (prev === '\\') continue;
        if (bInString) { if (c === bStringChar) bInString = false; continue; }
        if (c === "'" || c === '"') { bInString = true; bStringChar = c; continue; }
        if (c === '[') bracketDepth++;
        if (c === ']') bracketDepth--;
      }

      // When depth returns to 0, we've found the end of this data structure
      if (started && bracketDepth === 0) break;
    }

    if (!started) {
      console.error(`FAIL [bracket-balance] ${target.label} has no '${marker}': update DATA_STRUCTURES if the structure was renamed or removed`);
      errors++;
      balanceOk = false;
    } else if (bracketDepth !== 0) {
      const name = marker.match(/var (\w+)/)[1];
      console.error(`FAIL [bracket-balance] ${name} has ${bracketDepth > 0 ? bracketDepth + ' unclosed' : Math.abs(bracketDepth) + ' extra closing'} bracket(s)`);
      console.error(`  Starting at line ${startLine}. Check for entries placed outside array brackets.`);
      errors++;
      balanceOk = false;
    }
  }

  if (balanceOk) {
    console.log(`  Source checks (${target.label}): comment patterns OK, escaping OK, braces balanced, brackets balanced`);
  }
 }
}

// Check 6 runs ONCE, not once per source target — it inspects the build config,
// not a template literal, so it does not belong inside the per-file loop.
{
  // esbuild.config.mjs guard — minify must be true
  // Session 163: minify was changed to false, breaking the build output format.
  // This is a critical setting that must never change.
  const esbuildConfig = path.join(__dirname, '..', 'dashboard', 'esbuild.config.mjs');
  if (fs.existsSync(esbuildConfig)) {
    const configSrc = fs.readFileSync(esbuildConfig, 'utf8');
    if (/minify\s*:\s*false/.test(configSrc)) {
      console.error('FAIL [esbuild-config] minify is set to false in esbuild.config.mjs');
      console.error('  minify MUST be true — changing it breaks the build output format');
      console.error('  Session 163: this caused a blank page in production');
      errors++;
    } else if (!/minify\s*:\s*true/.test(configSrc)) {
      console.error('FAIL [esbuild-config] minify setting not found in esbuild.config.mjs');
      errors++;
    } else {
      console.log('  esbuild config: minify is true');
    }
  }
}

// Check 7: V8 syntax of every inline <script> the SPA actually serves.
//
// Session 163 shipped a worker whose inline <script> had a syntax error. The
// original check regex-sliced <script> blocks out of the minified bundle and
// paired tags from different embedded paper documents; the next version parsed
// only CLIENT_APP_JS, in a child process with a 15 s timeout and a blind retry
// (the "hangs then clears" behaviour, a Node 26 teardown stall). Rendering
// buildSpaHtml in-process and parsing each inline script covers all of them
// (theme bootstrap, client app, hypotheses panel, Lean refs) with no child.
async function checkServedSpaScripts() {
  let html;
  try {
    const { buildSpaHtml } = await import(pathToFileURL(shellFile).href);
    html = buildSpaHtml({});
  } catch (e) {
    console.error('  ERROR: shell.js could not be imported and rendered: ' + e.message);
    errors++;
    return;
  }
  let parsed = 0, chars = 0, n = 0;
  for (const m of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)) {
    n++;
    const attrs = m[1];
    if (/\bsrc\s*=/i.test(attrs)) continue;
    if (/\btype\s*=/i.test(attrs) && !/\btype\s*=\s*["']?(text|application)\/javascript/i.test(attrs)) {
      inconclusiveChecks.push(`V8 syntax of SPA <script${attrs}> (non-classic script type)`);
      continue;
    }
    try {
      new vm.Script(m[2], { filename: `spa-inline-script-${n}.js` });
      parsed++;
      chars += m[2].length;
    } catch (e) {
      console.error(`  ERROR: SPA inline <script> #${n} fails V8 parse: ${e.message}`);
      errors++;
    }
  }
  if (parsed === 0) {
    console.error('  ERROR: rendered SPA has no inline script to parse; the scan looks broken');
    errors++;
  } else {
    // Mirror scripts/deploy-dashboard.sh Layer 2 exact regex: <script>(.*?)</script>
    const bareScripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
    const mainScript = bareScripts.reduce((best, cur) => (cur.length > best.length ? cur : best), '');
    if (mainScript.length < 50000) {
      console.error(`  ERROR: deploy-dashboard.sh Layer 2 check would fail or only parse helper script: largest bare <script>...</script> is ${mainScript.length} chars (< 50,000)`);
      errors++;
    } else {
      try {
        new vm.Script(mainScript, { filename: 'spa-deploy-layer2-main.js' });
        console.log(`  SPA inline scripts: V8 syntax OK (${parsed} scripts, ${chars.toLocaleString()} chars; Layer 2 main inline script ${mainScript.length.toLocaleString()} chars)`);
      } catch (e) {
        console.error(`  ERROR: deploy-dashboard.sh Layer 2 main inline <script> fails V8 parse: ${e.message}`);
        errors++;
      }
    }
  }
}

// Check 9: template exports. A stray backtick pair inside a plain template
// literal splits it into an expression: the build stays green while the module
// throws a ReferenceError at import, or the value silently becomes a number
// (s469 in animations.js, s584 in responsive.js blanked the stylesheet). So
// import every module that exports a template and require each *_CSS to be a
// non-trivial string and each *_JS fragment to parse.
async function checkTemplateExports() {
  let modules = 0, css = 0, js = 0, htmlPages = 0;
  for (const dir of ['styles', 'html', 'lib', 'labs']) {
    const dirPath = path.join(srcDir, dir);
    if (!fs.existsSync(dirPath)) continue;
    for (const f of fs.readdirSync(dirPath).filter(f => f.endsWith('.js')).sort()) {
      const file = path.join(dirPath, f);
      const names = [...fs.readFileSync(file, 'utf8').matchAll(/^export const ([A-Z0-9_]+_(?:CSS|JS|HTML))\s*=/gm)].map(m => m[1]);
      if (!names.length) continue;
      let mod;
      try {
        mod = await import(pathToFileURL(file).href);
      } catch (e) {
        console.error(`  ERROR: ${dir}/${f} throws on import: ${e.message}`);
        errors++;
        continue;
      }
      modules++;
      for (const name of names) {
        const v = mod[name];
        if (typeof v !== 'string' || v.trim().length < 64) {
          console.error(`  ERROR: ${dir}/${f} ${name} is ${typeof v === 'string' ? 'a ' + v.trim().length + '-char string' : 'a ' + typeof v}, not a stylesheet or script (stray backtick?)`);
          errors++;
        } else if (name.endsWith('_JS')) {
          try { new vm.Script(v, { filename: `${dir}/${f}:${name}` }); js++; }
          catch (e) { console.error(`  ERROR: ${dir}/${f} ${name} fails V8 parse: ${e.message}`); errors++; }
        } else if (name.endsWith('_HTML')) {
          let idx = 0;
          for (const sm of v.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)) {
            idx++;
            const attrs = sm[1];
            if (/\bsrc\s*=/i.test(attrs)) continue;
            if (/\btype\s*=/i.test(attrs) && !/\btype\s*=\s*["']?(text|application)\/javascript/i.test(attrs)) continue;
            try { new vm.Script(sm[2], { filename: `${dir}/${f}:${name}#script-${idx}` }); }
            catch (e) { console.error(`  ERROR: ${dir}/${f} ${name} inline <script> #${idx} fails V8 parse: ${e.message}`); errors++; }
          }
          htmlPages++;
        } else {
          css++;
        }
      }
    }
  }
  console.log(`  Template exports: ${css} stylesheets, ${js} script fragments, and ${htmlPages} HTML templates OK across ${modules} modules`);
}

// Check 10: Typography floor gate (DESIGN.md 11px / 0.6875rem minimum).
// Guards swept stylesheet modules against sub-11px CSS font-size or font
// shorthand regressions while ignoring attribute selectors like [style*="9px"].
function checkTypographyFloor() {
  const targets = [
    path.join(srcDir, 'styles', 'base.js'),
    path.join(srcDir, 'styles', 'design-system.js'),
    path.join(srcDir, 'styles', 'responsive.js'),
    path.join(srcDir, 'results', 'style.js'),
  ];
  const fsRe = /(?:^|[;{])\s*font-size\s*:\s*(?<![0-9.])(?:0|[0-9](?:\.[0-9]+)?|10(?:\.[0-9]+)?)px\b/;
  const fnRe = /(?:^|[;{])\s*font\s*:[^;}]*?(?<![0-9.])(?:0|[0-9](?:\.[0-9]+)?|10(?:\.[0-9]+)?)px\b/;
  let violations = 0;
  for (const file of targets) {
    if (!fs.existsSync(file)) continue;
    const rel = path.relative(process.cwd(), file);
    const raw = fs.readFileSync(file, 'utf8')
      .replace(/\/\*[\s\S]*?\*\//g, m => m.replace(/[^\n]/g, ' '));
    const lines = raw.split('\n');
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];
      if (/^\s*\/\//.test(line)) continue;
      const cleaned = line.replace(/\[style\*=[^\]]+\]/g, '');
      const hit = cleaned.match(fsRe) || cleaned.match(fnRe);
      if (hit) {
        console.error(`FAIL [font-floor] ${rel}:${i + 1} sub-11px declaration (${hit[0].trim()})`);
        violations++;
      }
    }
  }
  errors += violations;
  if (violations === 0) {
    console.log(`  Typography floor: ${targets.length} core stylesheets >= 11px OK`);
  }
}

// Check 11: /labs & satellite Lean declaration truthfulness + Theory-Bound Interval Strip gate.
// Fails closed if any cited .lean file or declaration is missing, or if any "Proved" pill on /labs
// cites a non-theorem, a structure field projection, or a declaration flagged in .sorry-db,
// .vacuous-truth-report.json, .proof-kind-summary.json, .conditional-form-report.json,
// .axiom-closure-census.json (impure), or .axiom-discharge-report.json.
function stripLeanCommentsForGate(src) {
  let out = '';
  let i = 0;
  let blockDepth = 0;
  while (i < src.length) {
    if (blockDepth === 0 && src[i] === '-' && src[i + 1] === '-') {
      while (i < src.length && src[i] !== '\n') i++;
      continue;
    }
    if (src[i] === '/' && src[i + 1] === '-') {
      blockDepth++;
      i += 2;
      continue;
    }
    if (blockDepth > 0 && src[i] === '-' && src[i + 1] === '/') {
      blockDepth--;
      i += 2;
      continue;
    }
    if (blockDepth > 0) {
      if (src[i] === '\n') out += '\n';
      i++;
      continue;
    }
    out += src[i++];
  }
  return out;
}

function scanLeanDeclsWithBodies(absFile) {
  const clean = stripLeanCommentsForGate(fs.readFileSync(absFile, 'utf8'));
  const lines = clean.split('\n');
  const scopeStack = [];
  const entries = [];
  const curNs = () => scopeStack.filter(s => s.type === 'namespace' && s.name).map(s => s.name).join('.');
  const declRe = /^\s*(?:@[A-Za-z0-9_.,\s[\]]+\s+)*(?:noncomputable\s+|private\s+|protected\s+|unsafe\s+|partial\s+)*(theorem|lemma|def|abbrev|structure|inductive|class|axiom|opaque)\s+([A-Za-z0-9_'.]+)/;
  const nsRe = /^\s*namespace\s+([A-Za-z0-9_'.]+)/;
  const secRe = /^\s*section(?:\s+([A-Za-z0-9_'.]+))?\s*$/;
  const endRe = /^\s*end(?:\s+([A-Za-z0-9_'.]+))?\s*$/;

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const mNs = line.match(nsRe);
    if (mNs) { scopeStack.push({ type: 'namespace', name: mNs[1], line: i }); continue; }
    const mSec = line.match(secRe);
    if (mSec) { scopeStack.push({ type: 'section', name: mSec[1] || '', line: i }); continue; }
    const mEnd = line.match(endRe);
    if (mEnd) {
      const target = mEnd[1] || '';
      if (!target) scopeStack.pop();
      else {
        while (scopeStack.length > 0) {
          const popped = scopeStack.pop();
          if (popped.name === target || target.endsWith('.' + popped.name)) break;
        }
      }
      continue;
    }
    const mDecl = line.match(declRe);
    if (mDecl) {
      const ns = curNs();
      const rawName = mDecl[2];
      const fqn = ns ? `${ns}.${rawName}` : rawName;
      entries.push({ kind: mDecl[1], rawName, fqn, startLine: i });
    }
  }

  const declMap = new Map();
  for (let idx = 0; idx < entries.length; idx++) {
    const cur = entries[idx];
    const nextLine = idx + 1 < entries.length ? entries[idx + 1].startLine : lines.length;
    const spanLines = lines.slice(cur.startLine, nextLine);
    const header = spanLines.slice(0, Math.min(spanLines.length, 12)).join(' ');
    const body = spanLines.join('\n');
    const rec = { kind: cur.kind, rawName: cur.rawName, fqn: cur.fqn, line: cur.startLine + 1, header, body };
    declMap.set(cur.fqn, rec);
    if (!declMap.has(cur.rawName)) declMap.set(cur.rawName, rec);
  }
  return declMap;
}

function checkLabsAndTruthfulnessGates() {
  const rootDir = path.join(__dirname, '..');
  let gateErrors = 0;
  const fail = (tag, msg) => { console.error(`FAIL [${tag}] ${msg}`); gateErrors++; };

  // 11a. Ensure dashboard/src/index.js never serves GET / with externalAssets: true
  const workerEntry = path.join(srcDir, 'index.js');
  if (fs.existsSync(workerEntry)) {
    const idxSrc = fs.readFileSync(workerEntry, 'utf8');
    if (/buildSpaHtml\s*\(\s*\{[^}]*externalAssets\s*:\s*true/.test(idxSrc)) {
      fail('layer2-spa-inline', 'dashboard/src/index.js calls buildSpaHtml with externalAssets: true, which breaks deploy Layer 2 inline <script> verification');
    }
  }

  // 11b. Load honesty stores for fail-closed "Proved" pill verification
  const readJsonIfExists = (rel) => {
    const p = path.join(rootDir, rel);
    if (!fs.existsSync(p)) return null;
    try { return JSON.parse(fs.readFileSync(p, 'utf8')); } catch { return null; }
  };

  const flaggedFqnReasons = new Map(); // fqn -> reason
  const flaggedFileShortReasons = new Map(); // `${file}::${shortName}` -> reason
  const markFlagged = (name, file, reason) => {
    if (!name) return;
    if (!flaggedFqnReasons.has(name)) flaggedFqnReasons.set(name, reason);
    if (file) {
      const normFile = String(file).startsWith('PhysProof/') ? String(file) : `PhysProof/${file}`;
      const short = String(name).split('.').pop();
      const k1 = `${normFile}::${name}`;
      const k2 = `${normFile}::${short}`;
      if (!flaggedFileShortReasons.has(k1)) flaggedFileShortReasons.set(k1, reason);
      if (!flaggedFileShortReasons.has(k2)) flaggedFileShortReasons.set(k2, reason);
    }
  };

  const sorryDb = readJsonIfExists('.sorry-db');
  if (sorryDb && Array.isArray(sorryDb.sorrys)) {
    for (const s of sorryDb.sorrys) {
      if (s.vacuous === true) markFlagged(s.name, s.file, '.sorry-db vacuous=true');
      if (s.status && s.status !== 'done') markFlagged(s.name, s.file, `.sorry-db status=${s.status}`);
    }
  }
  const vacReport = readJsonIfExists('.vacuous-truth-report.json');
  if (vacReport) {
    const items = vacReport.findings || vacReport.vacuous || vacReport.theorems || (Array.isArray(vacReport) ? vacReport : []);
    for (const it of items) {
      if (typeof it === 'string') markFlagged(it, null, '.vacuous-truth-report.json');
      else if (it && typeof it === 'object') markFlagged(it.theorem || it.name || it.decl, it.file, '.vacuous-truth-report.json');
    }
  }
  const pkSummary = readJsonIfExists('.proof-kind-summary.json');
  if (pkSummary) {
    for (const key of ['vacuous_detail', 'warrant_empty_detail', 'inhabitation_only_detail', 'vacuous_undisclosed']) {
      for (const it of (pkSummary[key] || [])) {
        if (typeof it === 'string') markFlagged(it, null, `.proof-kind-summary.json (${key})`);
        else if (it && typeof it === 'object') markFlagged(it.name || it.theorem, it.file, `.proof-kind-summary.json (${key})`);
      }
    }
  }
  const cfReport = readJsonIfExists('.conditional-form-report.json');
  if (cfReport) {
    for (const key of ['conditional_form', 'tautological', 'undisclosed', 'findings']) {
      for (const it of (cfReport[key] || [])) {
        if (typeof it === 'string') markFlagged(it, null, `.conditional-form-report.json (${key})`);
        else if (it && typeof it === 'object') markFlagged(it.theorem || it.name, it.file, `.conditional-form-report.json (${key})`);
      }
    }
  }
  const axCensus = readJsonIfExists('.axiom-closure-census.json');
  if (axCensus && axCensus.impure && typeof axCensus.impure === 'object') {
    for (const [fqn, info] of Object.entries(axCensus.impure)) {
      const axs = info && Array.isArray(info.axioms) ? info.axioms.join(', ') : 'impure';
      const modFile = info && info.module ? info.module.replace(/\./g, '/') + '.lean' : null;
      markFlagged(fqn, modFile, `.axiom-closure-census.json impure (${axs})`);
    }
  }
  const axDischarge = readJsonIfExists('.axiom-discharge-report.json');
  if (axDischarge && Array.isArray(axDischarge.findings)) {
    for (const it of axDischarge.findings) {
      markFlagged(it.theorem || it.name, it.file, '.axiom-discharge-report.json');
    }
  }

  // 11c. Parse dashboard/src/labs/page.js declarations and exact per-item .lean paths
  const labsFile = path.join(srcDir, 'labs', 'page.js');
  let labsDeclCount = 0;
  let labsFileCount = 0;
  if (fs.existsSync(labsFile)) {
    const labsSrc = fs.readFileSync(labsFile, 'utf8');
    const citedPaths = new Set([...labsSrc.matchAll(/PhysProof\/[A-Za-z0-9_/]+\.lean/g)].map(m => m[0]));
    labsFileCount = citedPaths.size;

    for (const m of labsSrc.matchAll(/\b([A-Z][A-Za-z0-9_]*\.lean)\b/g)) {
      const bare = m[1];
      if (![...citedPaths].some(p => p.endsWith('/' + bare))) {
        fail('labs-bare-lean', `Bare filename "${bare}" in labs/page.js has no matching PhysProof/.../${bare} path`);
      }
    }

    const fileDeclMaps = new Map();
    const allDecls = new Map();
    for (const relPath of citedPaths) {
      const absPath = path.join(rootDir, relPath);
      if (!fs.existsSync(absPath)) {
        fail('labs-missing-file', `Cited Lean file in labs/page.js does not exist: ${relPath}`);
        continue;
      }
      const dmap = scanLeanDeclsWithBodies(absPath);
      fileDeclMaps.set(relPath, dmap);
      for (const [k, v] of dmap.entries()) allDecls.set(k, { ...v, file: relPath });
    }

    // Verify each <li class="labs-decl-item"> pairs declarations with THAT item's exact .lean file & status pill
    const liMatches = [...labsSrc.matchAll(/<li class="labs-decl-item">([\s\S]*?)<\/li>/g)];
    if (liMatches.length === 0) {
      fail('labs-decl-items', 'No <li class="labs-decl-item"> rows found in dashboard/src/labs/page.js');
    }
    for (const lm of liMatches) {
      const liHtml = lm[1];
      const fileM = liHtml.match(/<span>(PhysProof\/[A-Za-z0-9_/]+\.lean)<\/span>/);
      const pillM = liHtml.match(/class="labs-status-pill\s+(proved|open)"/);
      const fqns = [...liHtml.matchAll(/<code class="decl-fqn">([^<]+)<\/code>/g)].map(m => m[1].trim());
      if (!fileM || !pillM || fqns.length === 0) {
        fail('labs-decl-item-shape', `Malformed labs-decl-item in labs/page.js: ${liHtml.substring(0, 100)}`);
        continue;
      }
      const itemFile = fileM[1];
      const pillKind = pillM[1];
      const dmap = fileDeclMaps.get(itemFile);
      if (!dmap) continue;
      for (const fqn of fqns) {
        labsDeclCount++;
        const rec = dmap.get(fqn);
        if (!rec) {
          fail('labs-missing-decl', `Declaration "${fqn}" does not exist in its cited file ${itemFile}`);
          continue;
        }
        if (pillKind === 'proved') {
          if (rec.kind !== 'theorem' && rec.kind !== 'lemma') {
            fail('labs-proved-kind', `"Proved" pill in labs/page.js cites ${rec.kind} "${fqn}" (${itemFile}:${rec.line}); only kernel theorems/lemmas allowed`);
          }
          if (/\bsorry\b/.test(rec.body) || /:\s*True\s*:=/.test(rec.header) || /0\s*(?:<=|≤)\s*0/.test(rec.header)) {
            fail('labs-proved-vacuous-src', `"Proved" pill in labs/page.js cites sorry/vacuous declaration "${fqn}" (${itemFile}:${rec.line})`);
          }
          // Reject bare structure field projections (`:= h.foo` or `:= by exact h.foo`)
          const rhsM = rec.body.match(/:=\s*([\s\S]*)$/);
          if (rhsM) {
            const rhs = rhsM[1].trim();
            if (/^(?:by\s+exact\s+)?[A-Za-z0-9_']+\.[A-Za-z0-9_']+\s*$/.test(rhs)) {
              fail('labs-proved-projection', `"Proved" pill in labs/page.js cites structure field projection "${fqn}" (${itemFile}:${rec.line}: := ${rhs})`);
            }
          }
          const flagReason =
            flaggedFqnReasons.get(fqn) ||
            flaggedFqnReasons.get(rec.rawName) ||
            flaggedFileShortReasons.get(`${itemFile}::${fqn}`) ||
            flaggedFileShortReasons.get(`${itemFile}::${rec.rawName}`);
          if (flagReason) {
            fail('labs-proved-honesty-flag', `"Proved" pill in labs/page.js cites "${fqn}" (${itemFile}:${rec.line}) flagged in ${flagReason}`);
          }
        }
      }
    }

    // Also verify prose PhysProof.<ident> references in labs/page.js exist in cited files
    for (const pm of labsSrc.matchAll(/\b(PhysProof\.[A-Za-z0-9_'.]+)\b/g)) {
      const id = pm[1].trim();
      if (!allDecls.has(id)) {
        fail('labs-prose-decl', `Identifier "${id}" in labs/page.js not found in any cited PhysProof/*.lean file`);
      }
    }
  }

  // 11d. Verify spectral-gap.html #window-scene (System A/B unformalized plots) carries no data-lean-decl
  const sgFile = path.join(srcDir, 'html', 'spectral-gap.html');
  if (fs.existsSync(sgFile)) {
    const sgSrc = fs.readFileSync(sgFile, 'utf8');
    const winScene = sgSrc.match(/<section[^>]*id="window-scene"[\s\S]*?<\/section>/);
    if (winScene && /data-lean-decl=/.test(winScene[0])) {
      fail('spectral-gap-plot-a', 'spectral-gap.html #window-scene (System A/B unformalized plots) must not carry data-lean-decl');
    }
  }

  // 11e. Replay Theory-Bound Interval Strip renderer over data/experiment-benchmark.json
  const clientAppFile = path.join(srcDir, 'html', 'client-app.js');
  const benchFile = path.join(rootDir, 'data', 'experiment-benchmark.json');
  if (fs.existsSync(clientAppFile) && fs.existsSync(benchFile)) {
    const clientRaw = fs.readFileSync(clientAppFile, 'utf8');
    const mStart = clientRaw.indexOf('function _finiteWhiskerNum(v)');
    const mEnd = clientRaw.indexOf('function sec_physics_grounding(ctx)');
    if (mStart >= 0 && mEnd > mStart) {
      // Unescape template-literal doubled backslashes inside CLIENT_APP_JS via import or Function eval:
      // evaluate the extracted pure functions after cooking template escapes via vm on shell/client-app export if needed
      const bench = JSON.parse(fs.readFileSync(benchFile, 'utf8'));
      const rows = Array.isArray(bench) ? bench : (bench.experiments || bench.measurements || bench.rows || []);
      if (rows.length < 373) {
        fail('whisker-benchmark-rows', `Expected >= 373 rows in data/experiment-benchmark.json, got ${rows.length}`);
      } else {
        // Cook template string slice safely using String.raw-compatible JS literal evaluation
        const sliceSrc = clientRaw.slice(mStart, mEnd);
        try {
          const cooked = vm.runInNewContext('`' + sliceSrc + '`');
          const ctx = vm.createContext({ esc: s => String(s) });
          vm.runInContext(cooked, ctx);
          let noRefHits = 0, zZeroHits = 0, svgCount = 0;
          for (const r of rows) {
            const out = ctx.renderResidualWhiskerSvg(r);
            if (out.includes('No experimental reference')) noRefHits++;
            if (out.includes('z=0.00')) zZeroHits++;
            if (out.includes('<svg')) svgCount++;
          }
          const noBoundOut = ctx.renderResidualWhiskerSvg({ value: 1.0, uncertainty: 0.1 });
          if (noRefHits > 0 || zZeroHits > 0 || svgCount < 350 || noBoundOut !== '') {
            fail('whisker-benchmark', `renderResidualWhiskerSvg on ${rows.length} benchmark rows produced noRef=${noRefHits}, zZero=${zZeroHits}, svgCount=${svgCount}, noBoundOut=${JSON.stringify(noBoundOut)}`);
          }
        } catch (e) {
          fail('whisker-eval', `Could not evaluate renderResidualWhiskerSvg from client-app.js: ${e.message}`);
        }
      }
    }
  }

  errors += gateErrors;
  if (gateErrors === 0) {
    console.log(`  Truthfulness & /labs gate: ${labsFileCount} Lean files & ${labsDeclCount} pill declarations verified pure/non-vacuous, interval strip clean`);
  }
}

// Optional: the built worker must not carry the comment-eats-code pattern, AND
// must serve the >1.5 MB inline main <script> on actual GET / (deploy Layer 2).
async function checkBuiltWorker() {
  if (!fs.existsSync(distFile)) {
    inconclusiveChecks.push('built-worker scan & GET / Layer 2 check (' + path.relative(process.cwd(), distFile) + ' not found; build first to include it)');
    return;
  }
  const dist = fs.readFileSync(distFile, 'utf8');
  const badPatterns = [
    { pattern: /\/\/ =+function /, desc: 'comment-eating-function in build output' },
    { pattern: /\/\/ =+var /, desc: 'comment-eating-var in build output' },
  ];
  let bad = 0;
  for (const { pattern, desc } of badPatterns) {
    if (pattern.test(dist)) {
      console.error(`FAIL [build] ${desc}`);
      bad++;
    }
  }
  try {
    const mod = await import(pathToFileURL(distFile).href);
    const worker = mod.default || mod;
    const mockKV = {
      async get() { return null; },
      async getWithMetadata() { return { value: null, metadata: null }; },
      async put() {},
      async delete() {},
      async list() { return { keys: [] }; },
    };
    const rootRes = await worker.fetch(new Request('https://physproof.thisness.us/'), { PHYSPROOF: mockKV });
    if (rootRes.status !== 200) {
      console.error(`FAIL [build-worker-get] Built worker GET / returned status ${rootRes.status}`);
      bad++;
    } else {
      const rootHtml = await rootRes.text();
      const bareScripts = [...rootHtml.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
      const mainScript = bareScripts.reduce((best, cur) => (cur.length > best.length ? cur : best), '');
      if (mainScript.length < 50000 || mainScript.length < 1500000) {
        console.error(`FAIL [build-worker-layer2] Built worker GET / largest bare <script> is ${mainScript.length} chars (expected >1,500,000 for deploy Layer 2)`);
        bad++;
      } else {
        new vm.Script(mainScript, { filename: 'built-worker-get-root-main.js' });
      }
    }
  } catch (e) {
    console.error(`FAIL [build-worker-fetch] Built worker GET / verification threw: ${e.message}`);
    bad++;
  }
  errors += bad;
  if (bad === 0) console.log('  Build output: no known bad patterns; bundled worker GET / serves full inline main <script> OK');
}

// ── Result ──
(async () => {
  await checkServedSpaScripts();
  await checkTemplateExports();
  checkTypographyFloor();
  checkLabsAndTruthfulnessGates();
  await checkBuiltWorker();
  if (errors === 0) {
    if (inconclusiveChecks.length) {
      for (const c of inconclusiveChecks) {
        console.log(`  ~ INCONCLUSIVE: ${c}`);
      }
      console.log(`  ✅ Pre-deploy validation passed `
        + `(${inconclusiveChecks.length} check(s) inconclusive, see above)`);
    } else {
      console.log('  ✅ All pre-deploy validation checks passed');
    }
    process.exitCode = 0;
  } else {
    console.error('\n❌ ' + errors + ' validation error(s) — deploy blocked.');
    console.error('Fix the issues above, rebuild, then re-run: make deploy');
    process.exitCode = 1;
  }
})().catch(e => {
  console.error('❌ validator crashed: ' + (e && e.stack || e));
  process.exitCode = 1;
});
