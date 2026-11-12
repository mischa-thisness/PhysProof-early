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

// Optional: the built worker must not carry the comment-eats-code pattern.
function checkBuiltWorker() {
  if (!fs.existsSync(distFile)) {
    inconclusiveChecks.push('bad-pattern scan of the built worker (' + path.relative(process.cwd(), distFile) + ' not found; build first to include it)');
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
  errors += bad;
  if (bad === 0) console.log('  Build output: no known bad patterns');
}

// ── Result ──
(async () => {
  await checkServedSpaScripts();
  await checkTemplateExports();
  checkTypographyFloor();
  checkBuiltWorker();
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
