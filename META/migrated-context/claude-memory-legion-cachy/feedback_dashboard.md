---
name: Dashboard editing — consolidated hazards and patterns
description: shell.js + styles/*.js template-literal traps (6 bug classes), apostrophe escaping, LF-in-template-literal, mobile event delegation, backticks-in-comments (incl. s584 EVEN-pair variant that builds clean but silently blanks the whole stylesheet — caught only by render), &sub;-is-⊂ entity trap, unminified vm.Script syntax check. Consolidated s356, expanded s469/s580/s584.
type: feedback
originSessionId: bdd585fd-ca63-445d-af7a-7f092148107b
---
`dashboard/src/html/shell.js` is one giant `HTML_BODY` backtick template literal that esbuild evaluates at build time. This produces several recurring bug classes; the validator (`validate-dashboard-js.js`) gates deploy on most of them, and `make deploy` runs it automatically.

**Why:** Multiple blank-page incidents (sessions 150–151, 195) cost real time and broke the live dashboard. The patterns below are the residue of those incidents.

**How to apply:**

### 1. Backslash escapes get consumed

Backslashes inside the template literal are escape characters — esbuild evaluates them at build time. Five classes of bug:

- **Regex escapes:** `\s` → `s`, `\d` → `d`, `\]` → `]`. Double them: `\\s`, `\\d`, `\\]`. **Worst sub-case (s612 — took down prod): the slash regex `/\//g` collapses to `///g`, a FATAL "missing ) after argument list" that kills the ENTIRE inline script** (not just a silently-wrong regex). esbuild's pre-deploy "JS valid" check AND `node --check shell.js` BOTH pass it through (it is valid template-literal text); only a parse of the *inline* page JS catches it — and in s612 only the deploy's *production* Layer-2 ran that parse, so it shipped broken before being caught. Prefer the existing convention `.split('/').join('.')` over any slash-regex; and after ANY regex/string edit, run the §87-99 inline-JS parse (or a local `wrangler dev` + curl + `node --check` on the extracted largest `<script>`) BEFORE `make deploy`, never relying on esbuild + the post-deploy gate alone. `/\.lean$/` survives harmlessly (`\.`→`.`, still a valid regex); it is the `\/` collapse that is fatal.
- **ASCII control escapes (LF, TAB, CR):** `\n`, `\t`, `\r` inside strings or comments survive as RAW newline/tab/CR bytes in the bundled output — turning a single-quoted string with `\n` into `'[raw LF]'`, an unterminated literal. Use `' | '` or `' · '` (via `·`) as separators. For runtime LF, build it via `String.fromCharCode(10)`. When writing a warning comment about this trap, refer to the escape descriptively ("backslash+n") rather than typing it literally.
- **Non-ASCII unicode escapes are safe:** `−`, `·`, etc. are re-encoded by esbuild's `charset: 'ascii'`.
- **Comment separators eating code:** `// ===function foo()` on one line makes `function` part of the comment. Use `// ===// Description` inline with the declaration; esbuild strips standalone newline-separator lines.
- **Unclosed braces / if-blocks:** Hard to spot in 12K+ lines. The brace-balance check in `validate-dashboard-js.js` catches this.

### 2. Apostrophe escaping (esbuild minification trap)

esbuild converts `'` to a literal `'` in built output. If that ends up inside a single-quoted JS string embedded in inline `<script>` HTML, the apostrophe breaks the string and blanks the page.

- Use double-quoted strings for text containing apostrophes: `"Sorry'd"` rather than `'Sorry'd'`.
- `&#39;` is an HTML entity, not a JS escape — it renders as literal text. Don't suggest it as a fix.
- The deploy script's inline-JS syntax gate (Layer 1.5) catches this before deploy.
- When the validator flags an apostrophe issue, the fix is always: switch to double quotes.

### 3. Mobile event delegation pattern

`renderDetailInDrawer()` copies `#detail-panel` innerHTML to the drawer, which strips all `addEventListener` bindings. Per-element binding is fragile; the project uses document-level event delegation via `initLinkDelegation()` instead.

Delegation handles:
- `.paper-link[data-file]` → `openPaper()`
- `[data-paper-file]` → `openPaper()` (claim cards, pipeline cards)
- `.lean-file-link[data-file]` and `[data-lean-file]` → `openLeanFile()`
- `.dep-nav-link[data-node-id]` → node navigation
- `.claim-contradiction-btn[data-claim-id]` → contradiction detector

When adding new interactive links to the detail panel or data view, use `data-*` attributes and add a handler in `initLinkDelegation()`. Delegation catches clicks regardless of which container rendered the link.

### 4. Backticks inside comments close the template literal (s469)

Sibling files in `dashboard/src/styles/*.js` (animations.js, components.js, base.js, etc.) follow the same pattern — `export const X_CSS = \`...\``. A literal backtick inside any comment in either shell.js or the styles modules closes the surrounding template literal early; the text after it is then parsed as JavaScript and produces either a build-time `Expected ";" but found "<ident>"` from esbuild, or a runtime `Uncaught ReferenceError: <ident> is not defined` reported against the *bundled* `dist/index.js` line, not the source line.

Both happened during the s469 OTS-autopilot indicator edit:

- A JS comment `// ...the standard \`sep\` divider).` in shell.js (esbuild caught it at parse time)
- A CSS comment `/* .ots-pulse-stat is the wrapping ... */` in animations.js (parse passed; failed at wrangler local startup with `pulse is not defined` against `dist/index.js:2458`)

**How to apply:**

- Before editing shell.js or any styles/*.js, scan new text for `` ` `` and replace with single quotes, dots, or italics-by-asterisk:
  - `` `.ots-pulse-stat` `` → `.ots-pulse-stat`
  - `` `sep` `` → `sep` or `*sep*`
- After editing, verify before deploying with `cd dashboard && npx esbuild src/html/shell.js --bundle --format=esm --outfile=/tmp/test.js`. If esbuild passes, run `timeout 10 npx wrangler dev --config ./wrangler.toml --port 87XX` and check for `ReferenceError` in the first 5 seconds — the smoke test alone misses this class because it only tests rendered output, not Worker startup.
- `make deploy`'s pre-deploy Worker startup test catches it but you burn a rebuild cycle.

**DANGEROUS sub-case — an EVEN number of stray backticks builds + starts CLEAN but silently blanks the whole stylesheet (s584).** The §4 cases above (ODD backticks) at least fail loudly (esbuild parse error or runtime ReferenceError). But a comment with a *balanced pair*, e.g. `` /* used to drop the `|` separators */ `` inside `export const BASE_CSS = \`...\``, parses as `BASE_CSS = \`css-before\` | \`css-after\`` → `string | string` → `ToInt32(NaN)|ToInt32(NaN)` → **`0`**. That is VALID JavaScript: esbuild builds with exit 0, wrangler starts fine, `vm.Script`/brace-balance/`node --check` all PASS, and `make deploy`'s Layer-1/2 gates pass. But `BASE_CSS` is now the number `0`, so the ENTIRE base stylesheet evaluates to the string `"0"` and vanishes. Symptom: page renders nearly unstyled — phone `@media` block gone, massive horizontal overflow (docW ~2300 at vw 360), `#content` un-clamped (scrollHeight == clientHeight in the thousands), tap-target/tiny-font counts explode. NO error anywhere in the toolchain. The ONLY thing that caught it was rendering: `node tests/dashboard-mobile-audit.js` showing `overflow=0` → suddenly `overflow=935px` + `minFont` dropping below the phone floor. **Lesson:** never type a raw backtick in these CSS-in-JS comments even in matched pairs; use `"|"` or `*sep*`. And after a styles/*.js edit, ALWAYS confirm with a real-render check (the mobile-audit harness), not just the build/lint gates — a green build does not prove the stylesheet survived.

### 5. Validation gate

After any shell.js edit, before deploy:
- `make deploy` runs `validate-dashboard-js.js dashboard/dist/index.js` automatically.
- For ad-hoc validation: `node scripts/validate-dashboard-js.js dashboard/dist/index.js` and parse-check new functions with `vm.Script`.
- Smoke test (`node tests/dashboard-smoke.js`) is the deploy gate — it must pass.
- Wrangler local startup (run via deploy's pre-deploy check) catches the backtick-in-comment class that smoke alone misses.

**`make deploy` can exit `Error 1` AFTER a successful deploy (s580).** The
wrangler deploy completes ("Deployed successfully"), Layer-2 JS-syntax passes,
but the Layer-3 post-deploy Puppeteer smoke races Cloudflare edge propagation
and fails with "Production missing app-shell / header / content — edge may still
be propagating", making the make target return non-zero. This is a TIMING race,
not a code bug. Don't panic / don't revert. Verify directly:
`curl -s https://physproof.thisness.us/ | grep -c app-shell` (should be ≥1), then
re-run `node tests/dashboard-smoke.js --skip-server --url https://physproof.thisness.us`
once propagated — it passes clean. The new code IS live.

**Mobile drawer check after header edits (s580):** `node tests/dashboard-mobile-audit.js
--skip-server --url https://physproof.thisness.us --widths 320,360,390,768 --routes /`
— the load-bearing metric is `overflow=0px` at every width; tap<44 / tinyFont
counts are pre-existing small-pill noise, not regressions.

**Authoritative fast syntax check without wrangler/puppeteer (s580).** The
deploy validator's `vm.Script` runs on the *minified* `dist/index.js` and
emits a known FALSE-POSITIVE "V8 syntax WARNING at line NNNN: Unexpected
token ','" from its `</script>`-escape extraction regex (the script itself
labels it non-blocking). To get a true verdict on the page JS, parse the
*unminified* source: `import('file://…/src/html/shell.js')`, call
`buildSpaHtml({})` (the export is a function, not a string), extract the
largest inline `<script>` (the SPA client JS, ~1.4 MB), and run
`new vm.Script(body)`. `vm.Script` OK ⇒ page JS is valid; this catches the
apostrophe/LF traps (§1–2) that `node --check shell.js` cannot (those are
valid *template-literal* text, only broken once re-parsed as page JS). Note
`new Function(body)` also works but false-rejects statement-position object
literals — prefer `vm.Script`.

### 6. HTML-entity correctness inside modal strings (s580)

Distinct from the build traps above — these PARSE fine but RENDER wrong. The
big offender: **`&sub;` is U+2282 SUBSET OF (⊂), not a subscript opener.**
`'log&sub;2;(N)'` renders as `log⊂2;(N)`. Subscripts need `<sub>2</sub>`;
superscripts `<sup>…</sup>` (and the superscript-minus / digits `&#x207B;`,
`&sup2;`, `&#x2070;` etc. are correct). The stat modals had 5 such bugs.
When writing math in the `renderMetricReport` specs (`showStatTip()` in
shell.js), use `<sub>`/`<sup>` tags, and cross-check the glossary (which
renders via MathJax `$…$` and so never hits this class) — a modal that
disagrees with the glossary is the tell.
