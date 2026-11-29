---
name: project_plain_language_gloss
description: Plain-Language Gloss (PLG) — required analogy + confidence on every journal/heartbeat/emission/node-inspect; plg_lib.py is the source of truth
metadata: 
  node_type: memory
  type: project
  originSessionId: 7180dee7-b0c6-4b6f-9c98-5d90d529b3c6
---

**Plain-Language Gloss (PLG)** — every generated artifact carries an everyday-objects
**analogy** + a self-rated **confidence 0–100** of how faithfully the metaphor preserves
the real structure (the *analogy's* fidelity, NOT the proof's). Built this session
(user: "every journal/emission/heartbeat/node-inspect must include an analogical / plain-
language explanation"; chose hard-gate-everywhere + a numeric confidence qualifier + full
retroactive backfill + per-node metaphor SVGs).

**The honesty valve.** Confidence is what lets a 100%-coverage hard gate coexist with Core
Principle 5 ("never fabricate to clear a floor"): the gate requires *an analogy + a rating*,
never a *high* rating. A weak metaphor scores low; **below 60 a "breaks down where:" clause
is mandatory**. A low mean is an honest signal, not a failure.

**Single source of truth:** `scripts/plg_lib.py` (`validate_plg`, `parse_journal_plg`,
`parse_marker_plg`, `parse_lean_plg`, `heartbeat_plg`, `CONFIDENCE_BANDS`, `band_for`,
`confidence_badge_html`; `--self-test`). Bands: 90–100 faithful · 60–89 good · 30–59 lossy ·
0–29 mnemonic. Docs: `docs/PLAIN-LANGUAGE-PROTOCOL.md` (+ entries in CLAUDE.md always-load,
PROTOCOLS.md, AUDIT-PROTOCOL.md).

**Per-surface wiring + gates:**
- **Journals** — `## In plain language` section (Act 2, after Formalization insights) +
  `Analogy confidence: N/100` trailer. Added to the 3-way-duplicated required list
  (`journal-quality.py` REQUIRED_SLOTS, `session_helpers.py` REQUIRED_SECTIONS, TEMPLATE.md);
  generators `generate-auto-journal.py` + `generate-journal-stub.sh` emit it. Hard gate:
  `journal-quality.py --plg-gate`.
- **Heartbeats** — analogy in prose body + `<!-- plg: conf=N breaks="…" -->` marker (or
  inline `(analogy confidence N/100)`). `emit-heartbeat.sh --plg-conf/--plg-breaks`;
  `extract-heartbeats.py` adds `plg` field; `heartbeat-lint.py --strict` gates **from #400 on**
  (`PLG_REQUIRED_FROM_N=400` era threshold protects the pre-PLG backlog).
- **Emissions** — `emit.sh --plg "<analogy>" --plg-conf N [--plg-breaks]` (or `<formal> ||
  <analogy>` shorthand) → structured `analogy`/`analogy_conf` event fields + folds the analogy
  into the activity.log line as `|| … (plg N/100)`. Required types: proved/milestone/discovery/
  insight/connection/counterexample. `emission-schema.py` warns at emit; `emission-compliance.py
  --plg-gate` gates at close. Render: `ppPlainCard`/`confidencePlgBadge` in shell.js.
- **Node-inspect** — `sec_plain(ctx)` in shell.js (DETAIL_SECTIONS identity order 25), reuses
  `.plg-card` CSS (base.js, theme-aware). Content precedence: hand-authored Lean `/- PLAIN
  text / confidence: N / breaks: / <svg> -/` block (→ `scan-references.py` → `.references-db`,
  the ONLY source of the metaphor SVG) → LLM `plain`/`plain_confidence` field from
  `generate-narratives.py` (→ `.narratives-db`). Gate: `narrative-audit.py --plg-gate` (text
  hard; SVG advisory-ramp until 100%).

**Make targets:** `make plg-coverage` (ADVISORY, wired into INTEGRITY_CHECKS — reports
coverage + `.plg-confidence.json` distribution, never blocks); `make plg-gate` (HARD, all
surfaces, for CI/post-backfill). `plg-confidence-metric.py` aggregates mean+bands across
surfaces.

**Backfill status:** journals = DONE (all 619 via `backfill-journal-plg.py`,
honest machine-drafted at conf 45 "lossy" + unreviewed caveat — hand-upgrade to raise).
**Node narratives = DONE (s696, 2026-06-26): `--plg-gate` now passes 289/289**, mean conf
74.0 (median 73, min 55, max 88; all good/lossy, 0 inflated-to-faithful, 0 conf<60 missing a
breaks clause). The serial `claude`-CLI loop (`backfill-narratives-loop.sh`, ~2 min/file) died
at 97/281 in s694; s696 finished the rest via a **parallel Workflow** — one agent per file,
each READING THE REAL Lean source (better-grounded than the serial loop's refs+docstring-only
input), writing a durable `scratchpad/plg-out/<idx>.json`, then `scripts/plg-merge-narratives.py`
(NEW; recomputes `input_hash` exactly like `generate-narratives.py` so entries are
cache-compatible) folds them into `.narratives-db`. `scripts/plg-prep-manifest.py` (NEW) builds
the per-index work inputs. The 8 dashboard-node files absent from `.references-db` (BCSGapRatio,
JosephsonRelation, MandelstamTammConstant, Pauli, TsirelsonBound, HorizontalLiftPicard,
NeutronInterferometryTest, AharonovBohmTest) were hand-authored (merge now accepts non-refs-db
files). **Lesson:** ~16 concurrent agents tripped a *transient server-side* rate-limit
("not your usage limit") — self-limiting to **chunks of 8** cleared it with 0 failures.
Committed c14aa5c8c (`.narratives-db` is gitignored → `git add -f`).

**Metaphor-SVG backfill IN PROGRESS (s700-era, 2026-06-27):** the per-node metaphor *SVGs*
(the `<svg>` inside a hand-authored Lean `/- PLAIN -/` block — ONLY honest source, via
`scan-references.py` → `.references-db`, which IS tracked, not gitignored) are being filled by
the SAME parallel-Workflow pattern as the narrative backfill: one agent per file READING THE
REAL Lean source + the existing analogy, composing a bespoke 80×80 theme-aware line-art SVG
(`var(--green)`=genuine/proved, `var(--amber)`/`var(--red)`=open/speculative, `var(--text2)`=
neutral; match `ShannonEntropy.lean`'s block exactly), with an HONEST confidence = the
*analogy's* fidelity (low + a breaks clause beats an inflated high). Two NEW scripts:
`scripts/plg-svg-manifest.py` (enumerates text-only nodes = effective_plain has text, no svg;
writes `<scratch>/plg-svg/{plg-svg-work.json,plg-svg-in/<idx>.json}`) + `scripts/plg-svg-insert.py`
(deterministic comment-safety GATE — rejects any `/-`/`-/` in text/svg/breaks, requires
well-formed `<svg viewBox>`, breaks-if-conf<60; idempotent: skips files that already have a
`/- PLAIN`; inserts the block right after `/- @dashboard -/` (+ `/- NARRATIVE -/` if it
immediately follows), BEFORE imports — comments-before-import is legal Lean here). Workflow
script persisted at `…/workflows/scripts/plg-svg-author-wf_e61b9a6f-f89.js` (edit RANGE_START/
RANGE_END, re-invoke by `scriptPath`). **Progress (2026-06-27): SVG coverage 5 → 89 → 177 / 289** (PLG mean conf 54.5 → 56.4).
**Wave 1** (89): commit `7e8155e4b` — the concurrent autonomous **session 700** close-out
absorbed all 84 of my comment-only `.lean` edits + the 2 scripts + regenerated `.references-db`
into ITS commit and full-built **8620 clean**, so my PLG work rode their `make end` (shared-index/
concurrent-committer pattern, [[project_concurrent_committer_main]]). **Wave 2** (+88, `83f98a93a`) + **Wave 3** (+96, `0cdfb5438`): the loop
went idle/fragile ("runaway resume loop" reset 702→701), so I HAND-committed each myself —
partial commit of ONLY my `.lean` + `.references-db` (staged explicitly; the tree had many
FOREIGN modified files: dashboard/src/assets/*.js, README, state DBs `.sorry-db`/`.daemon-registry.json`
— NEVER `git add -A`), pushed to BOTH origin (`git@forgejo`) + sourcehut. **Wave 4** (+16, `212401f05`): **metaphor-SVG
backfill DONE — 289/289, 0 text-only** (2026-06-28). `narrative-audit --gate` PLG line now passes
HARD ("every node file has an analogy ✓ 289/289"); PLG mean confidence 54.5 → **59.3**. The session
USAGE limit was hit across the backfill (each ~200-agent wave ≈ one budget window): ~67 before
1:20pm, +88 before 6:30pm, +96 before 1:20am, final +16 in the next window. Reflection in **Heartbeat
409** (`acfc7a3be`). **STILL RED after this (NOT mine, do NOT fix as part of this task):** `make
plg-gate` overall still fails on `heartbeat-lint --strict` because heartbeats **#403–408** (the
autonomous loop's own sessions 700–702) lack PLG markers — retrofitting analogies onto the loop's
reflections would be inauthentic; that debt is the loop's to clear. Also pre-existing: 6
narrative-audit OVERCLAIMs = stale `.narratives-db` sorry/axiom counts (Sun/CompressionIntelligence/
Soundness/Connection/RenormalizationGroup/SpectralGapUndecidability) — resync debt, not my files.
**"DO ALL" FOLLOW-UP (2026-06-29→07-01, commits `9c7f4f9ce`/`0e14f1d14`/`e2ac79f37`):** (a) **QA** —
44-node adversarial Workflow audit of the SVGs (`plg-qa/`): **0 generic, 0 unfaithful, 0 unsafe**; 9
high-band confidences trimmed to the auditor's honest value. Visual QA via headless `rsvg-convert`
montage (substitute `var(--…)`→hex, since CSS vars need a browser). (b) **The "6 overclaims" were
NOT dishonest — they were `narrative-audit.py` FALSE POSITIVES on honest prose.** The narratives
correctly disclosed their sorrys/axioms; the claim-regex misread a subset/historical "sorry-free"
("five declarations are sorry-free"; "its prior sorry-free form"), "satisfying two axioms" (a
connection form's defining conditions), and "single". FIX = harden the DETECTOR, not contort honest
prose: `_SORRY_N`/`_AXIOM_N` now tolerate ``[`'"*_]`` punct + "single"→1 in NUM_WORDS + `_excluded`
skips "satisfying/obeying/defining N axioms"; regression-checked (genuine overclaims still fire).
Only SpectralGapUndecidability needed a prose clarify (three+one→"four"). `narrative-audit --gate`:
no overclaims. (Lesson → Heartbeat 412: appeasing a red gate by rewording honest prose is itself a
small dishonesty; fix the tool.) (c) **DEPLOYED live** — `SKIP_BUILD=1 BUILD_STATUS=clean bash
scripts/push-dashboard.sh` (reads `.references-db`/`.narratives-db`, POSTs `/api/sync`, does NOT
touch `.last-lean-sync` → race-safe vs the loop; `.env` has the URL+key). 289 SVGs live on node
cards. (d) **Journal PLG upgrade STARTED** — 619 journals were stamped conf 45 (generic
machine-drafts). NEW `scripts/plg-journal-{manifest,insert}.py` (recent-first; insert rewrites the
`## In plain language` body + `Analogy confidence:` trailer, breaks-if-<60) + workflow
`plg-journal-upgrade-wf_d5ba97a9-85d.js`. **Journal PLG backfill COMPLETE (2026-07-03):** all
619 machine-draft conf-45 analogies replaced with genuine everyday-objects metaphors across **7
budget-window waves** (commits `0e14f1d14`→`c089522d6`); **journal PLG mean 45.4 → 79.8**, 0 left at
45, 615 ≥60, 11 honestly <60 with a breaks clause (the valve held under grind). Reflection = Heartbeat
415. **Emit directive (2026-07-03):** Mischa said "emit often to the live activity feed" — emit a
cognitive event (`scripts/emit.sh <type> <target> "<msg>" --plg "<analogy>" --plg-conf N`) at each
wave/milestone/insight; feed shows `type | target | msg || analogy (plg N/100)`. **Gotcha:** the
journal-upgrade workflow's `RANGE_END=120` spawns 120 agents even when the final manifest has <120
items → idx≥count produce GARBAGE out files (no input → hallucinated file/analogy); delete
`out/<idx>.json` for idx≥manifest-count before insert (insert rejects empty/no-file, but a
hallucinated valid-looking entry could target a real journal). **The whole "do all" is DONE:** QA +
detector-hardening + deploy + 619 journals. **STILL open (NOT mine):** the loop's own heartbeat-PLG
debt (#403–411) still reds `make plg-gate` heartbeat surface — the loop is separately paying down
narrative debt (found the same false-positives + a `.narratives-db` evict-then-regen cache bug,
16→3). **Lessons:** (1) Workflow `args` arrived NOT as a usable object (`args.indices`
undefined) — drive the range by in-script `RANGE_*` constants. (2) Each ~200-agent author wave
exhausts the session usage budget (~88-67 SVGs ≈ one budget); plan one wave per reset. Durable
`out/<idx>.json` + idempotent insert make it fully resumable: to continue → `rm out/*.json`, regen
manifest (re-indexes the still-text-only set 0..N-1), edit the persisted workflow script's
`RANGE_END`, re-invoke by `scriptPath`, then `plg-svg-insert.py` + `scan-references.py`. (3)
comment-only `/- PLAIN -/` inserts CANNOT break a build once the deterministic gate passes (0
internal `/-`/`-/`, balanced) — wave-1 full-build proved the format. **REMAINING after SVGs:**
journal hand-upgrades (mean conf still lossy ~56); heartbeats forward-gated (#400+), historical
exempt by design.

**Gotchas:** shell.js is one big HTML_BODY template literal — a backtick in a COMMENT breaks
it (hit `\`plain\``; the validate-dashboard-js.js stray-backtick check caught it). Lean block
comments nest, so a `/-` or `-/` inside a `/- PLAIN -/` SVG/text would break parsing (scan
before commit). Long-line lint warns on the single-line analogy prose (matches NARRATIVE
convention — tolerated, non-blocking). See [[feedback_loop_never_stop_early]] — the journal
PLG gate WARNS at close-out (doesn't deadlock the loop); hard enforcement is `make plg-gate`.
