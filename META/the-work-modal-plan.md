# "THE WORK" combined modal — implementation plan (session 577)

Status: **DEPLOYED LIVE; GIT COMMIT PENDING** (2026-05-29).
`make deploy` exit 0 and live HTML at physproof.thisness.us carries
renderTheWorkModal (x4), theWorkSetTab (x2), the 'the work' chip, and the
the-work-modal div (verified by curl + the deploy's own Puppeteer Layer-3,
10/10). Deploy builds from the WORKING TREE, so the live site reflects my
on-disk edits even though they are not yet committed.
NOT yet in git: my first commit attempt failed silently — I wrote
`git commit -- <files> -m "..."`, and the `--` turned `-m`+message into
pathspecs (exit 1). Last commit is still aaa226dca. Commit the working-tree
changes to shell.js + heartbeats.md + this file with `-m` BEFORE `--`.
(An interim edit of this file falsely claimed a commit hash that never existed;
the integrity classifier correctly blocked it. Corrected here.)
Build history: esbuild exit 0; render smoke 13/14 (the 14th was a bad assertion
in my own test — Trend tab is wired, confirmed separately). One self-inflicted
build break en route: a comment warning against dollar-brace interpolation,
written using dollar-brace interpolation, which esbuild parsed as real
interpolation inside the template literal. Fixed, rebuilt green. See Heartbeat 273.

### RESUME CHECKLIST (do these in order when the output channel is back)
1. `cd dashboard && node esbuild.config.mjs ; echo EXIT=$?` — must be EXIT=0
   (esbuild is SILENT on success; no output + exit 0 = good). A non-zero exit
   with a parse error means a template-literal break in my added code — fix it.
2. `grep -c 'renderTheWorkModal' dist/index.js` — must be >0 (proves the new
   code bundled into the minified artifact).
3. Open the dashboard locally / smoke: the header should show ONE "the work"
   chip (value `8/11`) instead of the 3 old chips; clicking it opens a modal
   with funnel + tabs Queue / Effort protocol / Permanent / Trend; clicking a
   Queue row's "read post-mortem" expands the attempt text.
4. If smoke passes: `git diff --cached` FIRST (shared-index committer guard,
   memory project_concurrent_committer_main), then commit ONLY shell.js +
   heartbeats.md + this plan, then `make deploy` (rebuilds + wrangler deploy).
   Do NOT `npm run deploy` (that does not rebuild). Do NOT push-dashboard.sh
   (data-only). Live URL: physproof.thisness.us.

### EDITS ALREADY APPLIED to dashboard/src/html/shell.js (3, all succeeded)
- (a) Added `<div id="the-work-modal" ...>` right before `#effort-modal`.
- (b) Inserted `var _theWorkTab` + `_twBareName` + `theWorkSetTab` +
  `theWorkToggle` + `renderTheWorkModal(initialTab)` immediately before
  `function showStatTip(which) {`, AND added a remap at the top of showStatTip:
  `if (which==='effort'||'unblocked'||'stuck') renderTheWorkModal({...}[which])`.
- (c) Replaced the effort pill + unblocked + stuck chips in `renderStats()` with
  ONE "the work" chip (`total_attackable/total_open`, color by effort verdict).
  blocked + in-progress chips kept as-is.
NOTE the old `effort`/`unblocked`/`stuck` showStatTip branches still exist but are
now unreachable via the remap (harmless dead code; can be deleted in a follow-up).
heartbeats.md got Heartbeat 273 this session (committable with the above).

## CRITICAL ARCHITECTURE NOTE (learned s577)
`dashboard/src/html/shell.js` is ONE giant template literal: `export const SHELL_HTML = \`...\``.
The JS inside runs in the BROWSER as plain global functions (that's why inline
`onclick="showStatTip(...)"` works with NO window. assignment — new fns theWorkSetTab/
theWorkToggleRow/renderTheWorkModal will be browser-globals the same way). CONSEQUENCES:
- NO backticks, NO `${...}` anywhere in added code (would close/interpolate the literal).
- NO single backslashes: the template-literal pass strips one level. To get ONE backslash
  in the browser JS, write TWO in source (existing code: `.replace(/'/g, '\\u0027')`).
  Easiest: AVOID backslashes entirely — use `new RegExp('^PhysProof/')` not `/^PhysProof\//`,
  use `&apos;`/`&quot;` in inline onclick, no `\n`.
- A single bad char blanks the ENTIRE page. MUST `cd dashboard && npm run build` and confirm
  exit 0 (esbuild parses the literal) BEFORE deploy. Do NOT deploy on an unverifiable build.
Ground truth at pause: shell.js = 17625 lines, md5 66657388b6581e8c71c3b13acb59c675.

User decisions (via AskUserQuestion, s577):
- Scope: **Full redesign** (funnel + tabs + per-target rows + histogram + trend + protocol cards)
- Chip: **single "THE WORK" chip** replacing the 3 chips (effort/unblocked/stuck)
- Postmortems: **show inline** — and they are ALREADY client-side (see below), so NO push-dashboard.sh change needed.

## Audit finding (the "why")
The three header chips are three lenses on ONE set of 11 open targets:
- `8/11 EFFORT (RED)` ← `.effort-summary.json counts` (red=8, yellow=0, green=0 — YEL/GRN are ALWAYS 0 now)
- `8 UNBLOCKED` ← `sorry_db.stats.ready` = the 8 attackable (status `open`)
- `3 STUCK` ← `sorry_db.stats.stuck` = the 3 permanent HonestGaps (status `stuck`, verdict N/A)

**Honesty bug to fix in same pass:** the STUCK chip tooltip says "Effort-exhausted
sorrys — click for post-mortems" and the proof-kind modal defines stuck as
"cleared the Effort Protocol thresholds (>=5 attempts...)". But the 3 stuck items
are the §8 permanent-by-design HonestGaps (is_implies_ought_gap, predicate_extension_gap,
vagueness_ontological_gap) with 0 attempts, never meant to be proved (closing one
falsifies the In-Verse Elephant paper). Calling them "effort-exhausted" is false.
The combined modal must split **permanent-by-design** from genuinely **effort-exhausted** (currently 0).

## Data layer (all confirmed by join test, s577)
Front-end only. Sources already on the client:
- `appData.state.sorry_db.{stats, sorrys}` — from `/api/state`. sorrys[] carries
  `attempt_history[].{session,strategy,result,reason,timestamp}` and `last_attempt_notes`
  (the POSTMORTEM TEXT — already shipped via push-dashboard.sh L699, NO bundler change needed).
- `intelData.effort` — {generated_at, thresholds, counts, strategy_families, ladder, targets:{FULLNAME:obj}}
- `intelData.priority` — {BARENAME: {score, components, is_frontier, cascade_count, ...}}
- `intelData.triage` — {BARENAME: {blocks_count (=leverage), verdict, findings, ...}}
- `intelData.retrospective.sessions[]` — {session, targets_proved, emission_score, journal_score, target_hit_rate} (trend series, last 30)
- `sorry_db.stats.phases["0".."11"]` — {open, done, open_tokens, done_tokens} (phase histogram)

**JOIN KEY GOTCHA:** `.effort-summary` targets are keyed with the `theorem `/`def `
prefix; priority/triage/sorry_db use the bare name. Strip leading kw with:
`function bareName(nm){var p=(nm||'').split(' ');return (p.length>1 && /^(theorem|lemma|def|instance|abbrev|structure)$/.test(p[0]))?p.slice(1).join(' '):nm;}`
(regex has NO backslash — safe for esbuild's single-backslash-stripping pipeline.)

The 11 targets and their joins (verified):
| bare | class | verdict | score | leverage(blocks) | attempt_hist |
|---|---|---|---|---|---|
| horizontalLift_exists_unconditional | attackable | RED | 16 | 3 | 1 |
| haagKastler_is_lcqft_on_minkowski_unconditional | attackable | RED | 8 | 2 | 0 |
| latticeGapSurvivesContinuumLimit_unconditional | attackable | RED | -6 | 1 | 2 |
| H0_global_sections_unconditional | attackable | RED | -5 | 0 | 1 |
| correspondence_falsifier_specified_to_* | attackable | RED | -5 | 0 | 1 |
| H1_cech_blocked_unconditional | attackable | RED | -5 | 0 | 1 |
| H2_cech_cornucopia_unconditional | attackable | RED | -14 | 0 | 1 |
| correspondence_falsifier_axiom_discharged_* | attackable | RED | -14 | 0 | 1 |
| is_implies_ought_gap | permanent | N/A | -12 | 0 | 0 |
| predicate_extension_gap | permanent | N/A | -12 | 0 | 0 |
| vagueness_ontological_gap | permanent | N/A | -12 | 0 | 0 |

## Edit sites in dashboard/src/html/shell.js (RE-VERIFY line numbers on resume — they drift)
1. **Modal div**: add `<div id="the-work-modal" class="modal-overlay" ...><div class="modal-content modal-content-report"><button class="modal-close mreport-close" onclick="closeModal('the-work-modal')">&times;</button><div class="modal-body" id="the-work-modal-body" style="white-space:normal"></div></div></div>` next to `#effort-modal` (~L382).
2. **Dispatcher remap**: at top of `showStatTip(which)` (~L2139) add
   `if (which === 'effort' || which === 'unblocked' || which === 'stuck') which = 'the-work';`
   (leaves blocked/in-progress in their shared branch; reroutes the related-pills too).
3. **New branch**: add `} else if (which === 'the-work') { renderTheWorkModal(); ` in the showStatTip chain (insert before the `unblocked|blocked|stuck|in-progress` branch ~L2597).
4. **Chip swap**: in `renderStats()` (~L5275), replace the effort pill block (~L5393-5408)
   AND drop the separate unblocked/stuck chips (keep blocked/in-progress conditional, route to the-work),
   with ONE chip: value `total_attackable/total_open` (8/11), label "the work", color red if red>0.

## renderTheWorkModal() structure (custom body, reuse .mreport-*/.pp-progress CSS)
- **Funnel header**: 11 open = 8 attackable + 3 permanent; effort 8 RED / 0 YEL / 0 GRN.
- **Tab bar** (sticky): Queue | Effort | Permanent | Trend. State var `_theWorkTab`, switch via global `theWorkTab(name)` (re-render). Expand postmortems via `theWorkToggle(id)`.
- **Queue tab**: attackable rows sorted by priority score desc. Each row: rank, bare name (code),
  leverage "unblocks N" (⛓), effort pip-bar (●●○○○ attempts/5 + fams/3), difficulty,
  last-attempt outcome + ▸ expandable postmortem (from sdb.attempt_history[].reason / last_attempt_notes).
  Surface #1 (horizontalLift, score16) as "do this next".
- **Effort tab**: protocol explainer — 6 thresholds table (attempts>=5, families>=3, probes>=3,
  mathlib>=1, counterexample>=1, postmortem) + WHY each; ladder (mathlib-lookup→direct→decomposition→alt→parallel→verification);
  RED/YEL/GRN formula; token quotas (TRIVIAL 10-30k / EASY 50-100k / MEDIUM 100-300k / HARD 300k-1M / CLAY multi-session);
  vocabulary ban (no "Mathlib-blocked"/"Stuck"/"Too hard" without a NAMED referent);
  statement-verification 5 checks (vacuity/circularity/conditional-form/type-constraint/counterexample).
  Voice: "RED is not a verdict on the problem — it's the ground truth that we haven't actually tried."
- **Permanent tab**: the 3 HonestGaps as "permanent by design, do NOT attempt" cards (tags honest-open-gap, in-verse-elephant-§8). Link docs + paper.
- **Trend tab**: sparkline of retro.sessions[].targets_proved via `sparklineSvg(vals,w,h,color)` (def ~L11544);
  phase histogram from stats.phases (open vs done bars, shows concentration in P10/P11);
  emission/journal score sparklines.
- Refs: docs/EFFORT-PROTOCOL.md, docs/LAND-CRITERIA.md, CLAUDE.md Statement Verification, scripts/effort-check.py, scripts/attempt-log.py.

## Helpers available (confirmed)
`openModal(id)`, `closeModal(id)`, `esc(s)` (L2083), `intelData`+`loadIntelData()` (L3728/3730),
`renderMetricReport(id,spec)` (L672), `sparklineSvg(vals,w,h,color)` (~L11544), `relTime`/`absTime`,
`pkTrustBar`. `.pp-progress`/`.pp-progress-bar`/`.pp-progress-fill` for bars. Modal scrolls at
.modal-content max-height:92vh; inner long lists use `.mreport-drill {max-height:48vh;overflow:auto}`.

## Build/deploy (CONFIRMED)
- Edit `src/html/shell.js` ONLY. `dist/index.js` is a minified esbuild artifact — never hand-edit.
- `cd dashboard && npm run build` (node esbuild.config.mjs — minify MUST stay true) → validate (`node validate-dashboard-js.js` if present / smoke) → `make deploy` (rebuilds + wrangler deploy via 1Password Cloudflare global key). `npm run deploy` does NOT rebuild.
- Live URL: physproof.thisness.us. push-dashboard.sh = data-only, NOT code.
- WATCH: concurrent loop shares the git index — `git diff --cached` before any commit; never amend/rebase main.
