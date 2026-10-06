# Paper wiring plan: /learning-curve (session 917, wiring scout)

Role: paper wiring scout. This is a plan only; no tracked file was edited.
Paper: *The Steepness of the Learning Curve, Compiled*. Slug `learning-curve`,
directory `Papers/learning-curve/`, route `/learning-curve`. It is the fifteenth
companion paper. Call it "the fifteenth companion paper", not "the fifteenth 'X,
Compiled' paper": critic.md section D notes that not all fourteen use that title
form, and nobody has checked which do.

Templates: `28620fe70` (extractable-fraction, s902: HTML-only, inline SVG, no
canvas) is the closest. `d5c2cb567` (p-vs-np, s904) is the most recent, and it
fixed the current insertion points. Every line number below was read on
2026-10-05 against HEAD 00d707139.

## CP1: inputs read
- Read both landing commits in full (every non-dotfile they touch), plus the
  current state of each file they touched.
- Read DASHBOARD-GUIDE.md (Source viewer, Smoke test, Post-deploy, Editing rules,
  Glossary contract), SESSION-CONTINUITY.md, and the nine memory notes.
- Read scripts/deploy-dashboard.sh L1-112 and its post-deploy probes,
  scripts/check-dashboard-build.sh (the pre-commit hook), and the Makefile targets
  (deploy, mobile-audit, mobile-audit-prod, glossary-coverage).
- Incident: `python3 scripts/lei-audit.py --self-test` rewrote the `self_test`
  date stamp in `.lei-audit.json`, which is a state dotfile. I reverted it at once
  with `git checkout -- .lei-audit.json`. Tracked `git status` is again identical to
  the session-start set. `lei-audit.py --surface papers --summary --no-write`
  writes nothing (verified).

## (a) Is the slug free?

Yes, on every surface I checked.

| surface | check | result |
|---|---|---|
| directory | `ls Papers/learning-curve` | absent |
| tracked text | `git grep -i 'learning-curve\|LEARNING_CURVE\|learningCurve'` (excl. JOURNAL, *.json) | only META design notes |
| worker route | `grep learning-curve dashboard/src/index.js` | absent |
| live route | `curl -s -o /dev/null -w '%{http_code} %{size_download}' https://physproof.thisness.us/learning-curve` | `404 9` (plain "Not found") |
| site registry | `dashboard/src/lib/site-registry.js` | absent |
| client nav | `PP_PAPERS` in `dashboard/src/html/client-app.js` | absent |
| asset / bundler | `dashboard/src/assets/`, `scripts/bundle-*.js` | absent |
| manifests | `scripts/paper-manifests.py` PAPERS keys | absent |
| glossary ids | `<h3 id>` list in glossary.js | `learning-curve`, `compression-progress`, `curiosity-reward`, `bayesian-surprise` all free |
| near-collision | `/compression-intelligence` exists | the old slug `compression-progress` would have sat one word from it; `learning-curve` avoids that |

## (b) Files to create (5 tracked; no figures directory, no canvas, no data script)

1. `Papers/learning-curve/index.html`, the paper. Copy the `<head>` of
   `Papers/extractable-fraction/index.html` lines 1-16 **verbatim**. The bundler's
   font strip matches those exact `<link>` strings: the two preconnect links, then
   the `fonts.googleapis.com/css2?...` stylesheet. Then change only `<title>`.
   Keep:
   - the MathJax 3.2.2 `cdn.jsdelivr.net` script with its SRI hash (the CSP allows it);
   - a plain `<head>` tag (`withChrome` injects after the literal `<head>`);
   - the CSS variables `--paper/--ink/--ink-soft/--ink-dim/--rule/--quote-bg`
     (the injected `PAPER_DARK_CSS` remaps them for dark mode);
   - the masthead classes `.eyebrow`, `h1.title`, `h1.subtitle`, `.byline`,
     `.affil`, `.dateline`, `.disclaimer` (the injected `PAPER_SHORT_CSS`
     compacts them on short phones);
   - one `.abstract` block, which the mobile-audit PAPER_FOLD selector needs;
   - section headings as `h2[id]`. The injected TOC needs at least 4 of them.

   Plain-language boxes use `class="plain"`; lei-audit counts them. Lean anchors
   are written as `PhysProof/...lean` paths or `<code>` declaration names, which
   `withLeanRefs` linkifies only when the deploy-time decl index confirms they
   exist. Figures, if any, are inline `<svg>` (extractable-fraction has ten).
   Do not use `<canvas>`, `<img>` or external URLs other than MathJax.

2. `Papers/learning-curve/README.md`. Copy the shape of
   `Papers/extractable-fraction/README.md`:
   - header lines `**Status:** V1.0 · 2026-10-05 · session 917 · LIVE`,
     `**Slug / URL:** /learning-curve → physproof.thisness.us/learning-curve`,
     source essay, license;
   - sections `## Thesis`, `## Lean anchors (built clean against the full
     library)`, `## Figures` (drop it if there are none), `## Reproduction`,
     `## What this paper does not claim`.

3. `Papers/learning-curve/refs.bib`. Put a `%` header naming the paper, its
   version and session 917, and how the identifiers were checked. Include only
   entries recorded FETCHED in `lit/citation_hygiene.md`, `lit/formal_framework.md`
   or `lit/prior_art.md`. Omit the identifier of anything recorded UNFETCHED
   (for example, the Kolmogorov 1965 translation record). The essay's own record
   is FETCHED: doi:10.11499/sicejl.48.21.

4. `scripts/bundle-learning-curve-paper.js`. Generate it from the
   extractable-fraction bundler (same transforms, no figures):
   ```sh
   cd /home/mischa/projects/PhysProof
   sed -e 's/bundle-extractable-fraction-paper/bundle-learning-curve-paper/g' \
       -e 's#Papers/extractable-fraction#Papers/learning-curve#g' \
       -e 's#assets/extractable-fraction-paper.js#assets/learning-curve-paper.js#g' \
       -e 's/EXTRACTABLE_FRACTION_PAPER_HTML/LEARNING_CURVE_PAPER_HTML/g' \
       scripts/bundle-extractable-fraction-paper.js > scripts/bundle-learning-curve-paper.js
   ```
   Then rewrite its header comment by hand: "Mirrors
   scripts/bundle-extractable-fraction-paper.js; the differences are the source
   directory and the export identifier." Afterwards,
   `grep -n extractable scripts/bundle-learning-curve-paper.js` must print only
   that "Mirrors" line. `deploy-dashboard.sh` L69-82 runs every
   `scripts/bundle-*.js` automatically and aborts the deploy if one fails, for
   example because the index.html is missing.

5. `dashboard/src/assets/learning-curve-paper.js`. This is generated, never
   hand-edited: `node scripts/bundle-learning-curve-paper.js`. Commit it, as both
   templates did. It uses `JSON.stringify`, so no template-literal escaping
   applies to the paper HTML.

Also regenerated and committed by both templates (state or generated files,
produced by scripts and never hand-edited): `.module-import-graph.json`,
`.paper-manifests.json`, `dashboard/src/assets/paper-manifests.js`. See (c)7.

Not needed for this paper: anything like `scripts/sat-hardness.py` (p-vs-np's
data run), a `figures/` directory, or a FIGURES export with an index.js
`/learning-curve/figures/*.svg` route (the `/common-model/figures/` pattern).
Whether a `PhysProof/Validation/CompressionProgressTest.lean` is added is the
Mercury/register workers' call. If it lands, add it to the manifest anchors in
(c)7.

## (c) Edits, file by file

Strings in `client-app.js` and `glossary.js` live **inside JS template
literals**. That means:
- write `\\u00b7`, `\\u2014`, `\\u2019` (double backslash), as the neighbours do;
- write no raw backtick and no `${`;
- in glossary MathJax, write `$\\mathrm{...}$` with doubled backslashes;
- in single-quoted JS strings, write no raw apostrophe (use `\\u2019`).

`site-registry.js` and `index.js` are plain modules, so literal `’`, `·` and `—`
are fine there (the neighbours use them).

### 1. `dashboard/src/index.js` (two edits)
- Import. Insert after L31
  (`import { P_VS_NP_PAPER_HTML } from './assets/p-vs-np-paper.js';`):
  ```js
  import { LEARNING_CURVE_PAPER_HTML } from './assets/learning-curve-paper.js';
  ```
- Route. Insert after the p-vs-np block, which ends at L588 (the `}` before the
  blank line and `if (path === "/common-model" ...`):
  ```js
      // The Steepness of the Learning Curve, Compiled (Papers/learning-curve/)
      if (path === "/learning-curve" || path === "/learning-curve/") {
        return new Response(withChrome(withLeanRefs(LEARNING_CURVE_PAPER_HTML), "/learning-curve"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
  ```
  This is not under `/api/`, so the `routes.js` allowlist trap
  (project_dashboard_route_allowlist) does not apply. Paper routes are explicit
  `if` blocks in index.js, as above. Without the block, the catch-all at
  index.js L874 returns 404 "Not found".

### 2. `dashboard/src/lib/site-registry.js`
Insert after the p-vs-np entry, which ends at L115 `},`, before the blank line
and `// ---- pillar / theorem papers`. Order is the prev/next order, so
`/p-vs-np` gains a "next" link to the new paper.
```js
  {
    href: '/learning-curve', label: 'The Steepness of the Learning Curve', section: 'paper', date: 'October 2026 · V1.0',
    thesis: '<one sentence; the gallery card and og:description; see the honesty rule below>',
  },
```
Without this entry, `withChrome` returns the HTML unchanged (satellite-chrome.js
L243-244: `sitePage(href)` is null). The page would then get no `#pp-sat-mast`,
no og meta, no dark-mode CSS and no TOC, and the mobile-audit CHROME assertion
would fail.

### 3. `dashboard/src/html/client-app.js` (PP_PAPERS, L6146-6161)
Append after the `/p-vs-np` entry at L6160, before `];`:
```js
  { href: '/learning-curve', label: 'The Steepness of the Learning Curve', date: 'October 2026 \\u00b7 V1.0', tip: '<one line, template-literal escaped>' },
```
Nothing else in client-app.js needs to change. The More menu, the header
"Papers" tip, the Cmd-K palette and the /papers gallery all derive their counts
and cards from `PP_PAPERS` (L6309, L7101, L13060, L18369, L18388). So does
`update-doc-state.py render_papers()`, which `make end` uses to refill
`<!-- AUTO-STATE:papers -->` in docs/QUICKSTART.md to 15. Do not hand-edit that
marker.

### 4. `dashboard/src/html/glossary.js` (terms + changelog card)
- New terms: the s902 template added 2 and the s904 template added 3. Each term
  takes the house triple from L243-249:
  - `<h3 id="SLUG">label <a class="anchor" href="#SLUG">¶</a></h3>`;
  - `<!--P:SLUG--><div class="plain"><div class="plain-svg" aria-hidden="true"><svg viewBox="0 0 80 80" ...>...</svg></div><p class="plain-text">analogy ... where the analogy bends</p></div><!--/P-->`;
  - a formal `<p>` that names the Lean file and declaration and links
    `<a href="/learning-curve" target="_blank">The Steepness of the Learning Curve, Compiled</a>`.

  Suggested ids (all free):
  - `compression-progress`: the eq. (1) reward; `CompressionProgress.lean`
    `stepReward`/`totalProgress`, and the ledger identity
    `totalProgress_eq_marginalCost_add_endpoints` (bookkeeping, labelled as such);
  - optionally `bayesian-surprise`: `BayesMixture.lean` `bayesSurprise`,
    `expected_bayesSurprise_eq_mutualInfo`. This is textbook (Lindley 1956) and
    must be said so.

  Placement: after `aixi` (L1448-1450) and before `bf-gap-detector` (L1452), in
  the algorithmic-information block.
- Changelog card: insert at the top of `<div id="changelog" class="changelog-cards">`
  (L2612), before the current first card (`Session 904m`). Copy the structure of
  L2613-2621 exactly:
  `<span class="cl-tag">Session 917</span>`, `<span class="cl-when">+N entries</span>`,
  then one `<p><strong>…</strong> The fifteenth companion paper, <a href="/learning-curve">…</a>, … Vocabulary that comes with it: <a href="#compression-progress">…</a> …</p>`.
- Any pinned numeral in glossary prose needs a same-line
  `<!-- freshness-ok: <reason> -->`, as L245 has. Examples: "19 instructions",
  "seven modules", a count of claims. Otherwise the pre-commit hook
  (check-dashboard-build.sh step 3, check-doc-freshness.py over client-app.js
  and glossary.js) may block the commit as a frozen statistic.

### 5. `scripts/check-glossary-coverage.py`
- `KNOWN_PAPER_DIRS`: after L82 `"p-vs-np",` add
  ```python
      # learning-curve (s917): glossary term(s) compression-progress
      # [+ bayesian-surprise] (landed with the Schmidhuber 2009 arc).
      "learning-curve",
  ```
- `KNOWN_PAPER_ASSETS`: in L98 (`"p-vs-np-paper", "proof-indigestion-paper", "riemann-paper",`)
  add `"learning-curve-paper",`, kept alphabetical, e.g.
  `"language-of-thought-paper", "learning-curve-paper", "objectivity-geometry-paper",`
  on L97.
- Hard gate: the paper asset lives under `dashboard/src/`, so every
  `glossary#SLUG` written inside the paper HTML must resolve to an `<h3 id>`,
  or `--gate` exits 1 and `make integrity` goes red. Existing ids worth linking:
  `kolmogorov`, `solomonoff-prior`, `aixi`, `bf-gap-detector`, `kl-divergence`,
  `cross-entropy`, `mutual-information`, `surprisal`, `halting-problem`,
  `computability-decidability`, `compression-intelligence`, `it-from-bit`.

### 6. `scripts/lei-audit.py`
- L71: `"einselection-coarse-grained", "extractable-fraction", "p-vs-np"]` →
  `"einselection-coarse-grained", "extractable-fraction", "p-vs-np", "learning-curve"]`
- L86: `"/extractable-fraction", "/p-vs-np"]` →
  `"/extractable-fraction", "/p-vs-np", "/learning-curve"]`

### 7. `scripts/paper-manifests.py` (+ regenerate)
After the p-vs-np entry (L108-111), add an exact-module list. Do **not** use
the `PhysProof.Foundations.InformationTheory.` prefix: that would also sweep in
ShannonEntropy, SourceCoding, JointDistribution and the other pre-existing
files.
```python
    "learning-curve": ("The Steepness of the Learning Curve, Compiled",
                       ["PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable",
                        "PhysProof.Foundations.InformationTheory.CompressionProgress",
                        "PhysProof.Foundations.InformationTheory.BayesMixture",
                        "PhysProof.Foundations.InformationTheory.CuriosityRewards",
                        "PhysProof.Foundations.InformationTheory.PrequentialProgress",
                        "PhysProof.Foundations.InformationTheory.BayesLearnerProgress",
                        "PhysProof.Foundations.ItFromBit.ShortGapDetector",
                        "PhysProof.Foundations.Metatheory.SchmidhuberCompiled"]),
```
- The key must equal the route slug: `dashboard/src/html/manifests.js:26` builds
  the link as `'/' + slug`.
- Include `SchmidhuberCompiled` only if the register lands. Add
  `PhysProof.Validation.CompressionProgressTest` only if that file lands.
- Regenerate, in order. The current `.module-import-graph.json` was generated at
  2026-10-05T16:02Z, before the 10:56 -06:00 landing, and lacks all seven
  modules:
  ```sh
  cd /home/mischa/projects/PhysProof
  python3 scripts/export-module-import-graph.py
  python3 scripts/paper-manifests.py --emit-asset
  ```
  Expected: no `!! missing:` on the `learning-curve` row. My dry run against a
  scratch graph gave 7 anchors, closure 23 modules, 0 axioms, 0 sorrys and 0
  debt nodes, with SchmidhuberCompiled missing only because it does not yet
  exist.
- `make deploy` regenerates the import graph (refresh-dashboard-metrics.sh L28)
  but **not** the manifests asset. That must be run by hand, as above.

### 8. `tests/dashboard-mobile-audit.js` (three places)
- CHROME map: after L209 `'/p-vs-np': '#pp-sat-mast',` add
  `'/learning-curve': '#pp-sat-mast',`. Also update the comment at L227,
  "(/extractable-fraction and /p-vs-np above ...)", to name /learning-curve too.
- PAPER_FOLD: after L288 `'/p-vs-np': '.abstract',` add
  `'/learning-curve': '.abstract',`.
- L965 paperItems regex: `...|extractable|p-vs-np/` → `...|extractable|p-vs-np|learning-curve/`.

### 9. `Papers/README.md` (four places)
- L10-11: `` `extractable-fraction/` and `p-vs-np/` are HTML-first `` →
  `` `extractable-fraction/`, `p-vs-np/` and `learning-curve/` are HTML-first ``.
- After L40 (the `p-vs-np/` bullet) add a blank line and the bullet
  `- **`learning-curve/`** — *The Steepness of the Learning Curve, Compiled* (V1.0, 2026-10-05, session 917). <thesis; verdict tally from the register; what is textbook; what is formalised nowhere>`.
- Ledger: after L80 (the `| p-vs-np | ...` row) add
  `| learning-curve | V1.0 | 2026-10-05 | `Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean` + `Foundations/InformationTheory/` (CompressionProgress, BayesMixture, CuriosityRewards, PrequentialProgress, BayesLearnerProgress) + `Foundations/ItFromBit/ShortGapDetector.lean` [+ `Foundations/Metatheory/SchmidhuberCompiled.lean`] | LIVE |`.
- L97 (Building a paper): `` `extractable-fraction/` and `p-vs-np/` are hand-authored HTML `` →
  `` `extractable-fraction/`, `p-vs-np/` and `learning-curve/` are hand-authored HTML ``.

### 10. `.claude/skills/papers-index/SKILL.md` and its mirror
- Frontmatter description L7: `objectivity-geometry, einselection-coarse-grained, extractable-fraction, p-vs-np.` →
  `objectivity-geometry, einselection-coarse-grained, extractable-fraction, p-vs-np, learning-curve.`
- Append after the p-vs-np entry (L84) one bullet in the same shape:
  `- **[Papers/learning-curve/](Papers/learning-curve/)** — *The Steepness of the Learning Curve, Compiled* (V1.0, session 917, 2026-10-05): ...`
  It needs: the thesis; the source with the FETCHED DOI 10.11499/sicejl.48.21;
  the published URL; the Lean anchors; the permanent sorrys (state "none" if
  none); and the headline findings with their honesty grades (textbook Bayes
  layer, the one 2009→2010 correction, third thesis not formalised).
- `.agents/skills/papers-index/SKILL.md` is a hand-maintained mirror (the Codex
  seat). It has already drifted from the .claude copy at L15 and L78
  (objectivity-geometry V1.1 vs V1.2), and no script syncs the two. Apply the
  same two edits there and leave the existing drift alone.

### 11. `CLAUDE.md` and `AGENTS.md` (the same two edits in each)
- L79-80:
  `**Companion papers.** Fourteen of them, from *The In-Verse Elephant, Compiled*`
  `(s306) through *The Polynomial Haystack, Compiled* (V1.0, s904m) — full index in`
  becomes
  `**Companion papers.** Fifteen of them, from *The In-Verse Elephant, Compiled*`
  `(s306) through *The Steepness of the Learning Curve, Compiled* (V1.0, s917) — full index in`.
- L198: `- **The fourteen companion papers** (awareness, ...` → `- **The fifteen companion papers** (awareness, ...`.
- L201-202: `objectivity-geometry, einselection-coarse-grained, extractable-fraction,`
  / `p-vs-np) — theses, publication` → `... extractable-fraction,` / `p-vs-np, learning-curve) — theses, publication`.
- AGENTS.md is the Codex mirror: the same lines, 79-81 and 198-203. Its L204
  says `.Codex/skills/...`; leave that as it is. Nothing syncs AGENTS.md
  automatically.
- Do not touch the AUTO-GENERATED "Current Project State" block of either file.

### 12. README.md and ROADMAP.md: no required edit, and a drift to report
README.md contains **no "Fourteen" wording**. Its "Published papers" table
(L152-163) says "Six papers are published" and lists six. That has been stale
since June, and neither template landing touched it. ROADMAP.md's paper table
(L83-93) stops at s763. Treat both as pre-existing drift. Either leave them and
note them in the journal, or fix them in a separate, clearly labelled commit.
Adding only a learning-curve row to a table that says "Six" would make it more
wrong.

### 13. docs
- `docs/POST-PUBLICATION-PLAN.md`:
  - L30-32 becomes "...the `extractable-fraction` row was added at session 902,
    the `p-vs-np` row at session 904 and the `learning-curve` row at session
    917, each without re-auditing the earlier rows:".
  - After L46 add
    `| learning-curve | V1.0 | HTML-only (no LaTeX source); not yet deposited; LIVE at /learning-curve | 2026-10-05 (s917 first publication) |`.
- `docs/ARCHITECTURE.md` (p-vs-np added its module tree; the 7 modules here are
  not listed anywhere yet):
  - under `ItFromBit/`, before `HardwareInTheLoop.lean` (L37), add
    `ShortGapDetector.lean  # 19-instruction BF gap detector; agrees with the 102-character one on encodeUnary images only (Phase 10, s917)`;
  - under `AlgorithmicInfo/` (L66-68), add
    `KolmogorovUncomputable.lean  # least-index K over Mathlib's Nat.Partrec.Code numbering is not Computable (one numbering) (s917)`;
  - add an `InformationTheory/` block listing only the five new files, with a
    note that the directory's older files are not listed in this tree;
  - add `Metatheory/SchmidhuberCompiled.lean` if it lands.
- `docs/QUICKSTART.md` L52 `<!-- AUTO-STATE:papers -->14...`: refilled to 15 by
  `make end`. Do not hand-edit it.
- `docs/DASHBOARD-GUIDE.md` L384 "(13 papers, 4 essays, glossary ...)" is
  historical and was stale before this landing. Optional.
- `docs/DASHBOARD-GLOSSARY.md` (non-authoritative): neither template added terms
  there. Not needed.

### Honesty rule for every one-liner (registry thesis, PP_PAPERS tip, glossary, papers-index, Papers/README bullet)
- Copy the claim register's verdicts as they are; do not upgrade any of them.
- Say "textbook" for the Bayes layer.
- Say "one numbering (Mathlib's `Nat.Partrec.Code`)" for uncomputability.
- Say "agrees with the 102-character detector on encodeUnary images only" for
  the 19-instruction program.
- Say that the essay's third thesis (curiosity as a reinforcement learner
  maximising expected future progress) is formalised nowhere.
- Make no novelty or priority claim.
- The title quotes the essay's own phrase. The thesis line must not suggest that
  PhysProof proved anything about maximising steepness (register row
  `maximizeLearningCurveSteepness` is not provenInHouse).

## (d) Local checks before deploy

```sh
cd /home/mischa/projects/PhysProof
# 1. bundle, then confirm the font strip worked (the CSP blocks fonts.googleapis.com)
node scripts/bundle-learning-curve-paper.js
grep -c 'fonts.googleapis' dashboard/src/assets/learning-curve-paper.js   # expect 0
# 2. syntax of every edited / created JS (all verified to work offline on node v26)
for f in dashboard/src/index.js dashboard/src/lib/site-registry.js dashboard/src/html/client-app.js \
         dashboard/src/html/glossary.js dashboard/src/assets/learning-curve-paper.js \
         dashboard/src/assets/paper-manifests.js scripts/bundle-learning-curve-paper.js \
         tests/dashboard-mobile-audit.js; do node --check "$f" || echo "FAIL $f"; done
python3 -m py_compile scripts/lei-audit.py scripts/check-glossary-coverage.py scripts/paper-manifests.py
# 3. glossary gates (hard + advisory) and link-target semantics
python3 scripts/check-glossary-coverage.py --gate; echo "gate=$?"        # expect 0
python3 scripts/check-glossary-coverage.py --summary                     # expect "glossary coverage: clean"
python3 scripts/check-glossary-coverage.py --self-test
python3 scripts/check-glossary-semantic.py | tail -1   # advisory, exits 1 at BASELINE: "115 semantic-link finding(s)"
#    on 2026-10-05; compare the count, which must not grow with the new links (Makefile wraps it in || true)
# 4. the pre-commit freshness gate, run ahead of the commit
python3 scripts/check-doc-freshness.py dashboard/src/html/client-app.js dashboard/src/html/glossary.js dashboard/src/lib/bundled-data.js
# 5. manifests (writes .module-import-graph.json, .paper-manifests.json, the asset)
python3 scripts/export-module-import-graph.py
python3 scripts/paper-manifests.py --self-test
python3 scripts/paper-manifests.py --emit-asset | grep -E 'learning-curve|missing'
# 6. real build + the deploy's own static validator (this is what the pre-commit hook runs)
(cd dashboard && npm run build) && node scripts/validate-dashboard-js.js dashboard/dist/index.js
#    expect "V8 syntax OK (... chars of client JS)" and "All pre-deploy validation checks passed"
# 7. serve the working-tree worker and read the route (wrangler dev serves dist/index.js; paper routes need no KV)
(cd dashboard && npx wrangler dev --config ./wrangler.toml --port 8791) &   # run_in_background; kill after
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8791/learning-curve           # 200
curl -s http://localhost:8791/learning-curve | grep -o -E '<title>[^<]*</title>|id="pp-sat-mast"|property="og:title" content="[^"]*"|pp-sat-sib" href="[^"]*"|fonts.googleapis' | sort | uniq -c
curl -s http://localhost:8791/p-vs-np | grep -o 'pp-sat-sib" href="[^"]*"'             # now includes /learning-curve
# 8. smoke (starts its own wrangler dev on 8787; do not overlap with step 9)
node tests/dashboard-smoke.js
# 9. paper render at phone/landscape/desktop against the LOCAL worker (no --local-shell:
#    --local-shell answers only SPA paths locally and passes /learning-curve through to
#    production, where it is still 404)
(cd tests && node dashboard-mobile-audit.js --routes /learning-curve,/p-vs-np --widths 390,844x390,1280 --out mobile-audit/learning-curve-local)
#    read tests/mobile-audit/learning-curve-local/*.json: overflow 0, chrome #pp-sat-mast found, paper fold .abstract found
# 10. SPA More menu / gallery (working-tree shell + live data) — counts the new PP_PAPERS item
make mobile-audit MOBILE_AUDIT_ROUTES=/,/papers MOBILE_AUDIT_WIDTHS=390,1280
# 11. LEI papers surface, report-only (verified: writes nothing)
python3 scripts/lei-audit.py --surface papers --summary --no-write
```
Do NOT run `python3 scripts/lei-audit.py --self-test` as a check: it rewrites
the `self_test` stamp in `.lei-audit.json`. No Lean check is needed for the
wiring itself.

A visual check of the paper with no server:
`node -e` puppeteer on `file:///home/mischa/projects/PhysProof/Papers/learning-curve/index.html`,
with the launch args `--no-sandbox --disable-setuid-sandbox --disable-dev-shm-usage --disable-gpu --use-gl=swiftshader`
(project_papers_export_traps). MathJax then loads from the CDN. Check for
`mjx-merror` and `.MathJax_Error`.

## (e) How `make deploy` works, and how to verify the live page

`make deploy` runs `bash scripts/deploy-dashboard.sh`. It is a single
long-running script, so run it with `run_in_background`. Its steps:
1. esbuild minify guard.
2. `refresh-dashboard-metrics.sh`, which also runs export-module-import-graph.py.
3. **Source atlas preflight** (`build-proof-atlas.py`). It fails if any `.ilean`
   is older than its `.lean`, so a **complete `lake build` must follow the last
   `.lean` edit**. That includes a docstring-only edit to the register or the
   Mercury module.
4. Regenerate every `scripts/bundle-*.js`; the new bundler is included
   automatically.
5. `npm run build`.
6. `validate-dashboard-js.js`.
7. Narrative-overclaim gate.
8. Pre-deploy `wrangler dev` smoke.
9. Cloudflare API upload, not `wrangler deploy` (deploying with wrangler from
   `dashboard/` publishes Papers/ as assets: the s163 incident).
10. KV sync of the Lean files and the decl index.
11. Post-deploy layers 1-4: curl structure, V8 parse of the inline JS, Puppeteer
    smoke against production, API probes plus the atlas hash.

Exit codes: 0 means verified, 1 means a gate or upload failed, 2 means deployed
but verification failed. Exit 2 together with "edge may still be propagating"
is usually a timing race (feedback_dashboard s580). In that case re-verify; do
not revert.

Verify publication after deploy by reading the public bytes and comparing them
with the source (SESSION-CONTINUITY "verified publication"):
```sh
U=https://physproof.thisness.us
curl -s -o /dev/null -w '%{http_code} %{size_download}\n' $U/learning-curve          # 200, roughly the bundled size
curl -s -o /dev/null -w '%{http_code}\n' $U/learning-curve/                          # 200
curl -sI $U/learning-curve | grep -i -E 'content-type|cache-control|content-security-policy'
#   text/html; charset=utf-8 · public, max-age=300 · CSP with script-src ... https://cdn.jsdelivr.net
curl -s $U/learning-curve | grep -o -E '<title>[^<]*</title>|id="pp-sat-mast"|property="og:title" content="[^"]*"|pp-sat-sib" href="[^"]*"|fonts.googleapis|lean-ref-scan' | sort | uniq -c
#   expect: <title>The Steepness of the Learning Curve, Compiled — PhysProof</title>; id="pp-sat-mast";
#           og:title "The Steepness of the Learning Curve — PhysProof"; prev sib /p-vs-np; NO fonts.googleapis; lean-ref-scan present
# byte comparison: a distinctive abstract sentence from Papers/learning-curve/index.html must appear verbatim
curl -s $U/learning-curve | grep -c -F '<distinctive abstract phrase>'                # 1
curl -s $U/p-vs-np | grep -o 'pp-sat-sib" href="[^"]*"'                              # now lists /learning-curve as next
curl -s $U/ | grep -c "href: '/learning-curve'"                                        # 1 (PP_PAPERS in the SPA client)
curl -s $U/glossary | grep -o -E 'id="compression-progress"|href="/learning-curve"|cl-tag">Session 917' | sort | uniq -c
curl -s $U/paper-manifests | grep -c 'learning-curve'                                 # >= 1
node tests/dashboard-smoke.js --url $U --skip-server
make mobile-audit-prod MOBILE_AUDIT_ROUTES=/learning-curve,/papers MOBILE_AUDIT_WIDTHS=390,844x390,1280
```
If the first curls return 404 or old bytes, wait 30-60 s for the edge and
re-run before diagnosing.

**After `make end`:** close-out rewrites AUTO-STATE markers inside
`dashboard/src/html/glossary.js` (end-session.sh ~L860) and commits them. It
never deploys code (feedback_make_end_never_deploys_code). Then run
`git diff --name-only <pre-end-sha>..HEAD | grep -E '^dashboard'`. If that is
non-empty, run `make deploy` again and re-run the glossary curl. The URL is
physproof.thisness.us. Never cite the `*.workers.dev` URL that wrangler prints.

## (f) Traps

1. **Missing site-registry entry.** The page serves with no chrome, no og meta,
   no dark mode and no TOC, and mobile-audit fails on `#pp-sat-mast`. The route
   block and the registry entry must land together.
2. **Template-literal escaping** in client-app.js and glossary.js. A raw
   backtick, `${`, a raw apostrophe in a single-quoted string, single-backslash
   `·` or single-backslash MathJax all break the page. An even number of
   backticks can build clean and blank a whole block (s584). Only
   `validate-dashboard-js.js` plus a real render catch it, not `node --check`.
3. **Font strip** matches exact `<link>` strings. Paraphrase the head and the
   strip silently does nothing: the fonts are CSP-blocked, console errors
   appear, and the page uses fallback fonts. Check that the bundled asset
   contains 0 `fonts.googleapis`.
4. **Glossary hard gate.** Every `glossary#slug` in the paper HTML is scanned,
   because the asset sits in `dashboard/src/`. A dangling one turns
   `make integrity` red.
5. **Freshness pre-commit gate.** Literal counts in client-app.js or glossary.js
   ("seven modules", "19 instructions", "40 claims") need a same-line
   `freshness-ok:` comment, or the commit is blocked.
6. **Stale manifests.** The import graph predates the landing.
   `paper-manifests.py --emit-asset` run before `export-module-import-graph.py`
   reports every anchor missing. Deploy does not regenerate the manifests asset.
7. **Atlas preflight** refuses to deploy after any `.lean` edit without a full
   `lake build`. The `lake env lean` probe checks do not refresh `.ilean`
   files (feedback_lake_env_lean_ignores_lakefile_options).
8. **Deploy ships the working tree.** All bundlers re-run, so any uncommitted
   edit under `Papers/*/index.html` or `dashboard/src/` goes live. Check
   `git status --short dashboard Papers` before `make deploy`.
9. **`make end` and new files.** It ignores untracked files, and its guard
   drops pre-staged new files outside its keep-list
   (feedback_git_add_new_files, feedback_closeout_guard_drops_new_files).
   Commit the 5 new files explicitly with `git commit -- <paths>`
   (feedback_commit_pathspec_not_index) before close-out.
10. **`make end` does not deploy code.** Its glossary AUTO-STATE refresh
    leaves the live glossary stale until another `make deploy`.
11. **`--local-shell` mobile audit** measures production for paper routes.
    Before deploy it reports /learning-curve as a 404, which is not a layout
    finding. Use the local wrangler run of (d)9.
12. **The mobile audit's More-menu regex** contains `compression`. That already
    matches `/compression-intelligence`, so adding `learning-curve` to the regex
    is required for the new item to be counted.
13. **`lei-audit.py --self-test` writes `.lei-audit.json`.** This happened
    during scouting and was reverted.
14. **The mirror files** (`AGENTS.md`, `.agents/skills/papers-index/SKILL.md`)
    are not synced by any script. Edit them by hand or they drift further.
15. **Wording.** Call it the "fifteenth companion paper", not the "fifteenth 'X,
    Compiled'". Do not claim that README.md had "Fourteen" wording; it had none.
    Its "Six papers" table is pre-existing drift.
16. **Two seats.** The Mac seat pushes only to sourcehut. Before deploy, run
    `git fetch sourcehut && git rev-list --left-right --count main...sourcehut/main`
    (project_dashboard_published_from_absent_clone) so a deploy from this seat
    does not overwrite a Mac-side dashboard change that main lacks.
17. **The session label** in every new record (README status, papers-index,
    changelog card, POST-PUBLICATION row) is `917`. Do not use `904m`-style
    suffixes or any other number.

DONE
