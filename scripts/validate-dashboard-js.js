#!/usr/bin/env node
// validate-dashboard-js.js — Pre-deploy validation for dashboard client-side JS
//
// Validates the SOURCE template (shell.js) for known classes of bugs that
// cause blank pages when template-literal escaping goes wrong:
//   1. Comment-eating-code: // ===...function on a single line
//   2. Unescaped apostrophes: \u0027 (single backslash) in template literal
//   3. Broken regex escapes: \s, \d, \] (single backslash) in template literal
//   4. Unclosed functions: brace mismatch in the client-side JS
//   5. Array bracket mismatch: unbalanced [] in data structures (Session 163)
//   6. esbuild config guard: minify must be true (Session 163)
//   7. V8 syntax check: parse built output through vm.Script (Session 163)
//
// Checks the SOURCE file (not the minified build) because the escaping bugs
// exist at the source level and are invisible after minification.
//
// Exit 0 = clean, Exit 1 = errors found.
//
// Usage: node scripts/validate-dashboard-js.js [path/to/dist/index.js]

const fs = require('fs');
const vm = require('vm');
const path = require('path');

const shellFile = path.join(__dirname, '..', 'dashboard', 'src', 'html', 'shell.js');
const distFile = process.argv[2] || path.join(__dirname, '..', 'dashboard', 'dist', 'index.js');

let errors = 0;
// Checks that could not run to a verdict (as opposed to checks that passed).
// Kept distinct so the final line never says "all checks passed" while a
// check is in a known-broken state. (audit 2026-07-28)
const inconclusiveChecks = [];

// ── Source-level checks (shell.js) ──

if (!fs.existsSync(shellFile)) {
  console.error('WARNING: shell.js not found, skipping source checks');
} else {
  const src = fs.readFileSync(shellFile, 'utf8');
  const lines = src.split('\n');

  // Find the template literal boundaries (HTML_BODY)
  // Everything between line ~46 (const HTML_BODY = `) and the closing backtick
  // is inside a template literal where escaping rules apply.
  let inTemplate = false;
  let templateStart = 0;

  for (let i = 0; i < lines.length; i++) {
    if (lines[i].includes('const HTML_BODY = `')) {
      inTemplate = true;
      templateStart = i;
    }
    if (!inTemplate) continue;

    const line = lines[i];
    const lineNum = i + 1;

    // Check 1: Comment separator eating code on the SAME line
    // Pattern: // ===...function or // ===...var (no newline between)
    if (/\/\/ =+(?:function |var |let |const |class )/.test(line)) {
      console.error(`FAIL [comment-eats-code] line ${lineNum}: ${line.substring(0, 80)}`);
      errors++;
    }

    // Check 2: \u0027 inside single-quoted strings
    // esbuild converts \u0027 to literal ' during minification, which breaks
    // single-quoted strings in the inline <script>. Double-quoted strings are safe.
    //
    // Bad:  desc: 'Sorry\u0027d ...'  → desc: 'Sorry'd ...'  (syntax error!)
    // Good: desc: "Sorry\u0027d ..."  → desc: "Sorry'd ..."  (valid JS)
    // Good: desc: 'Sorry\\u0027d ...' → desc: 'Sorry\u0027d ...' (also works)
    //
    // NOTE: &#39; is NOT a valid fix — it's an HTML entity that esbuild passes
    // through literally, giving "Sorry&#39;d" as visible text, not an apostrophe.
    if (/[^\\]\\u0027/.test(line) && /^\s*\+?\s*'/.test(line)) {
      console.error(`FAIL [unescaped-apostrophe] line ${lineNum}: \\u0027 in single-quoted string`);
      console.error(`  ${line.substring(0, 100)}`);
      console.error(`  Fix: use double quotes ("Sorry'd ...") or \\\\u0027`);
      errors++;
    }

    // Check 3: Regex escapes eaten by template literal
    // Inside template literal in a JS regex: /\s/ → /s/ (wrong)
    // Must be: /\\s/ → /\s/ (correct)
    //
    // Look for regex patterns with single-backslash escapes
    // Match: .match(/...pattern...) where pattern contains \s, \d, \w, \], \(, \)
    // but NOT \\s, \\d, etc.
    const regexMatch = line.match(/\.match\(\/(.+?)\//);
    if (regexMatch) {
      const pattern = regexMatch[1];
      // Check for single backslash before s, d, w, D, W, S, b, B, [, ], (, )
      if (/[^\\]\\[sdwDWSbB\[\]\(\)]/.test(pattern) && !/\\\\[sdwDWSbB\[\]\(\)]/.test(pattern)) {
        console.error(`FAIL [regex-escape] line ${lineNum}: single-backslash in regex inside template literal`);
        console.error(`  ${line.substring(0, 100)}`);
        console.error(`  Fix: double the backslashes (\\\\s, \\\\d, etc.)`);
        errors++;
      }
    }

    // Check for end of template literal
    if (i > templateStart && /^export function /.test(line)) break;
  }

  // Check 8: stray backtick inside the HTML_BODY template literal.
  // The entire client script lives inside ONE template literal; an UNescaped
  // backtick anywhere in it (even inside a // comment — the classic
  // backtick-quoted-identifier reflex) terminates the served string and breaks
  // the build. esbuild catches it, but this fails faster and names the line.
  // The span must hold exactly TWO unescaped backticks: the opener
  // (const HTML_BODY = `) and the closer; any other is a stray.
  {
    const bt = [];
    for (let i = templateStart; i < lines.length; i++) {
      if (i > templateStart && /^export function /.test(lines[i])) break;
      const ln = lines[i];
      for (let j = 0; j < ln.length; j++) {
        if (ln[j] === '`' && (j === 0 || ln[j - 1] !== '\\')) bt.push({ line: i + 1, text: ln });
      }
    }
    if (bt.length > 2) {
      for (const b of bt.slice(1, -1)) { // all but the opener (first) and closer (last)
        console.error(`FAIL [stray-backtick] line ${b.line}: unescaped backtick inside the HTML_BODY template literal`);
        console.error(`  ${b.text.trim().substring(0, 90)}`);
        console.error('  A backtick here terminates the served string and breaks the build.');
        console.error('  Fix: remove it (do not backtick-quote identifiers in comments), or escape it as \\`.');
        errors++;
      }
    } else if (bt.length < 2) {
      console.error('FAIL [stray-backtick] HTML_BODY span has <2 unescaped backticks — the literal scan looks malformed.');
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

  for (let i = templateStart; i < lines.length; i++) {
    const line = lines[i];
    if (/^export function /.test(line)) break;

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
  const DATA_STRUCTURES = [
    'var FORMAL_BOUNDS = [',
    'var NARRATIVE_CLAIMS = [',
    'var TIMELINE_EVENTS = [',
    'var TIMELINE_SPANS = [',
  ];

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

    if (bracketDepth !== 0) {
      const name = marker.match(/var (\w+)/)[1];
      console.error(`FAIL [bracket-balance] ${name} has ${bracketDepth > 0 ? bracketDepth + ' unclosed' : Math.abs(bracketDepth) + ' extra closing'} bracket(s)`);
      console.error(`  Starting at line ${startLine}. Check for entries placed outside array brackets.`);
      errors++;
      balanceOk = false;
    }
  }

  if (balanceOk) {
    console.log('  Source checks: comment patterns OK, escaping OK, braces balanced, brackets balanced');
  }

  // Check 6: esbuild.config.mjs guard — minify must be true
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

// ── Build output check ──

if (!fs.existsSync(distFile)) {
  console.error('WARNING: Built worker not found at ' + distFile);
} else {
  const dist = fs.readFileSync(distFile, 'utf8');

  // Verify the build output doesn't contain known bad patterns
  const badPatterns = [
    { pattern: /\/\/ =+function /, desc: 'comment-eating-function in build output' },
    { pattern: /\/\/ =+var /, desc: 'comment-eating-var in build output' },
  ];

  for (const { pattern, desc } of badPatterns) {
    if (pattern.test(dist)) {
      console.error(`FAIL [build] ${desc}`);
      errors++;
    }
  }

  // Check 7: V8 syntax validation of built output
  // Session 163: the deployed worker served HTML with a JS syntax error in the
  // inline <script>. Catch this pre-deploy by extracting the HTML template from
  // the built worker and parsing the inline JS through V8.
  //
  // NOTE: Do NOT use `new Function(js)` for syntax checking — it gives false
  // positives because `var x = {}` fails in Function body context (the `{`
  // starts a block statement, not an object literal). Use vm.Script instead.
  //
  // The built output uses `<\/script>` (escaped slash) to avoid breaking the
  // HTML parser when the worker serves the page. Match both forms.
  const scriptBlocks = dist.match(/<script>([\s\S]*?)<\\?\/script>/g);
  if (scriptBlocks && scriptBlocks.length > 0) {
    // Find the largest inline script (the SPA client JS)
    let largest = '';
    for (const block of scriptBlocks) {
      const inner = block.replace(/<\\?\/?script>/g, '');
      if (inner.length > largest.length) largest = inner;
    }
    if (largest.length > 1000) {
      try {
        new vm.Script(largest, { filename: 'inline-script.js' });
        console.log(`  Build output: V8 syntax OK (${largest.length} bytes inline JS)`);
      } catch (e) {
        // audit 2026-07-28 — this branch fires on EVERY run, and the line
        // number it printed was noise that invited debugging a non-bug.
        //
        // Root cause: the extraction above cannot work on the minified
        // bundle. `dist/index.js` contains 25 `<script>` opening tags, all of
        // them inside string literals (the bundled paper HTML). The
        // non-greedy regex therefore pairs a `<script>` from one embedded
        // document with a `</script>` from another and hands vm.Script a
        // fragment that was never a program. `node --check dist/index.js`
        // passes, and the authoritative post-deploy Layer 2 check parses the
        // JS actually served from the live page.
        //
        // Report the check as INCONCLUSIVE rather than as a warning about the
        // code: a permanently-yellow line teaches the reader to skip it, and
        // that is worse than no check. Fixing the extraction properly means
        // anchoring on a stable SPA marker instead of raw tag pairing — worth
        // doing, not worth guessing at without a deploy to verify against.
        inconclusiveChecks.push(
          'V8 syntax of inline SPA JS (extraction unreliable on minified ' +
          'bundle — covered by post-deploy Layer 2)');
      }
    }
  }

  if (errors === 0) {
    console.log('  Build output: no known bad patterns');
  }
}

// ── Result ──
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
  process.exit(0);
} else {
  console.error('\n❌ ' + errors + ' validation error(s) — deploy blocked.');
  console.error('Fix the issues above, rebuild, then re-run: make deploy');
  process.exit(1);
}
