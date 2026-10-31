# OPERATIONS — PhysProof lifecycle, dashboard, deploy

> Lifecycle / dashboard / deploy material carved out of `CLAUDE.md` in
> session 498 (EW-13). `CLAUDE.md` keeps identity + core principles;
> `PROTOCOLS.md` holds workflow rules and quality frameworks; **this
> file** holds session lifecycle, dashboard care, deploy plumbing,
> intelligence layer, and autonomous-loop machinery.

---

## Concurrent worker and integrator roles

Read [docs/COORDINATION.md](docs/COORDINATION.md) before parallel work,
integration or publication. All lifecycle, canonical regeneration, sync and
deploy procedures below belong to the explicitly named integrator. Workers
claim paths in their own worktrees, run scoped validation, push branches and
submit evidence. They do not invoke global lifecycle, auto-publish an old
heartbeat list, or copy deployment credentials into their checkout. Unassigned
investigations keep local receipts and use `LAKE_NO_EMIT=1` for builds.

Fresh work uses fetched `origin/main`; dependency/handoff work records its
reviewed exact predecessor. Canonical catch-up is fast-forward-only; preserve
dirty/diverged state for review. Integrator designation is explicit, and a
process listing is not an ownership grant. Shared same-host registry claims
are not universal lifecycle/publication fences; hook adoption and remaining
gate work are documented in the coordination contract.

## Connected session records (s916)

Read [docs/SESSION-CONTINUITY.md](docs/SESSION-CONTINUITY.md) at session start.
The journal explains verified outcomes, heartbeat retains reflection, and
activity records observable changes. Claude Fable, Codex and Gemini share
explicit attribution, immutable records and dated evidence-backed followups.
An authored capsule is required from session 916; closeout checks actual
placeholders and gloss defects. Current journal output is diagnostic: no length/prediction/bullet
floor and no scientific STUCK for editorial advice. Old scores stay historical.

## Dashboard / JavaScript / HTML Editing

Edit template literals with structural tools (the Edit tool, AST-aware replacement) rather than regex string replacement — regex passes routinely break the build. Full gotcha list (apostrophe escaping, comment separators, LF-in-template-literal, Puppeteer `--use-gl=swiftshader`, template-literal safety) lives in **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)**. Always run `node tests/dashboard-smoke.js` before and after dashboard edits. After edits touching template literals, fetch the deployed page and grep for blank-page / syntax-error symptoms before declaring done.

## Dashboard Sync

After integrating commits that change session journals, proof counts or
dashboard data, the integrator regenerates canonical stores, runs sync from
the landed revision and verifies live readback. Workers report publication
pending when submitting a branch. The verification of deployed code and data
is part of publication, distinct from a local successful build.

**Canonical-checkout auto-sync:** `Claude.Nature.md` and `heartbeats.md` may
auto-sync through the post-commit hook only in the canonical checkout on `main`.
Verify the active hook configuration; a branch-local fix does not update
running seats automatically. Workers submit reflections for integration. `scripts/sync-nature.sh` POSTs the Nature pointer-stub to `/api/claude-nature`; `scripts/sync-heartbeats.sh` regenerates `heartbeats.json` (via `scripts/extract-heartbeats.py`) and POSTs it to `/api/heartbeats` (the data source for the dashboard HEARTBEATS frame). Both dedup by content-hash. Manual re-sync: `bash scripts/sync-nature.sh` / `bash scripts/sync-heartbeats.sh`. Logs: `.sync-nature.log` / `.sync-heartbeats.log`. Heartbeats were extracted from `Claude.Nature.md` into `heartbeats.md` in session 575. Details in DASHBOARD-GUIDE.md.

## SVG Art Generation

**You are the primary SVG artist.** Three SVG moments per session — briefing (900×70), celebration per proved theorem (900×70), session end (900×300, mandatory, hand-composed to `JOURNAL/session-NNN.svg`). Since the 2026-06 overhaul: **physics over process** (the picture teaches the mathematics; process goes in prose), each load-bearing artwork ships a **portrait mobile twin** (`session-NNN.mobile.svg`, 460×820), and the **honesty discipline applies** — no SVG asserts a result the kernel has not checked. (The overhaul's tri-level intuitive/undergrad/grad toggle was removed in 2026-06 — one artwork per entry now.) Layout rules, the viewport convention, mobile font arithmetic, the honesty clause, creature roster, and creative guidelines live in **[docs/SVG-PROTOCOL.md](docs/SVG-PROTOCOL.md)**.

Hand-compose SVGs yourself — your creativity is the resource here. Preserve every hand-crafted file. `scripts/generate-session-svg.py` is deprecated (archived in `scripts/archive/`, session 309); the scripted strips (`generate-celebration-svg.py`, `generate-briefing-svg.py`, sharing `svg_physics_common.py`) are emitted automatically and stay under the 4 KB message cap.

## Emission Protocol (session 269, revised 310)

The live feed is the project's externally-visible reasoning trace. Silence reads as linear execution; a session with only `proved` events reads as a checkmark factory, not a scientific investigation. Emit when you have something to say — quality over quota. **Full event-type reference (11 primary + 6 deprecated types, command syntax, depth parameter, channels, SVG-in-events) in [docs/DASHBOARD-GUIDE.md § Live Feed Emit Protocol](docs/DASHBOARD-GUIDE.md#live-feed-emit-protocol).**

**Session 310 axis split.** The activity log is a union of a cognitive
stream (strategy/discovery/pivot/...) and a continuous telemetry stream
(context/limits/vitals/lakebuild pumped at ~65 s cadence by daemons).
`signal_to_noise = manual/total` is dominated by telemetry; the score
uses `cognitive_ratio = manual/(total − telemetry − lifecycle)` instead.
Target ≥ 40 %. Compliance target: **15 manual activity + 3 thinking + 1 SVG per session**.

**Session 310 vocabulary halving.** Primary set is 11 types
(strategy/discovery/pivot/stuck/counterexample/calibration/connection/insight/pattern/explain/milestone).
Six are deprecated but still accepted for backward compatibility
(wrong → calibration · question/translation → connection ·
difficulty_revision → calibration · axiom_alarm → stuck ·
struggle → stuck). `emission-schema.py` prints a non-fatal warning
when a deprecated type fires.

**Retro tagging.** Events emitted by `auto-emit-thinking.py` carry
target prefix `retro:` so analytics can distinguish live cognition
from end-of-session backfill. Retro events count toward the live feed
but NOT toward manual-emission compliance. Reserve the `retro:` prefix
for `auto-emit-thinking.py`; manual events use unprefixed targets.

**Lifecycle anchors:**
- **Session start:** `mark-briefing-ingested.sh` auto-emits one seed `strategy` event plus a briefing SVG (session 310). After ingesting the briefing, emit at least one more `strategy` specific to the session's plan.
- **During work:** emit each agent completion, merge-conflict resolution, build-status transition, and key finding as it happens — let the live feed reflect work in real time.
- **Proved events:** `emit.sh proved` auto-emits a celebration SVG (session 310) via `generate-celebration-svg.py`. Hand-compose only when a richer narrative SVG is warranted.
- **Session end:** `auto-emit-thinking.py --session-end` fills gaps from observable signals. Your manual emissions should still dominate. Auto events carry `retro:` prefix.
- **Autonomous loop:** `session-loop.sh resume` auto-emits a `calibration` event between iterations.

**Event attribution:** production workers invoke their worktree's `emit.sh`
with explicit assigned session, author and investigation identity; the relay
writes canonical events by design. Check attribution in the resulting event.
Workers do not change directory into the integrator's checkout for general
work. Unassigned investigations retain local evidence without emit fallback.
The s268 lost-event incident motivated canonical event storage; worktree
cleanup now requires preservation and owner review.

## Continuous Learning

A learning loop runs in `make end`: backfills attempt history, reclassifies unblocked sorrys, rebuilds the strategy index, auto-calibrates difficulty ratings, auto-emits thinking events, runs statement triage, extracts proof sketches, updates priority ranking, and refreshes axiom-debt bookkeeping. Entry points: `make knowledge` (per-target bundle), `make knowledge-query ARGS="--target NAME"`, `make strategies`, `make triage`, `make priority`, `make obligations TARGET=X`, `make prove TARGET=X` (3 parallel agents, first wins). Details in `docs/SESSION-PROTOCOL.md` and `docs/EFFORT-PROTOCOL.md`.

## Intelligence Layer

Automated quality monitoring at session boundaries. Summaries appear in the briefing. Core commands:

- `make compliance` — emission quality report
- `make freshness` — staleness check (REPAIR=1 to auto-fix)
- `make analytics` · `make journal-quality` · `make retro` · `make auto-calibrate`
- `python3 scripts/regime-detect.py` — PROOF / HOUSEKEEPING / LAND for the current session (writes `.regime.json`; see `docs/LAND-CRITERIA.md`).
- `python3 scripts/_sorry_classify.py` — per-sorry class routing (permanent / fatigued_blocker / attackable).

Dashboard intelligence (burndown timeline, prediction calibration, strategy effectiveness, narrative banner, cascade ripple, SVG gallery, node inspect panel with triage + priority + strategy journal per node) documented in **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)**. Lifecycle integration (what runs in session vs end vs loop) in **[docs/WORKFLOW-MAP.md](docs/WORKFLOW-MAP.md)**.

**Phantom-session guard** (session 247, `start-session.sh:36`): if the previous journal is a fresh auto-stub (< 600 s) with no new `proved` events, reuse the session number. Prevents the 237/245 recurring bug.

**Stop-reason logging** (`session-loop.sh:75`): every non-trivial exit path calls `log_stop_reason`. Writes to `.session-loop-stops.log` + emits a pipeline event.

## Session Regimes (session 308)

Every session opens in one of three regimes, classified by
`scripts/regime-detect.py` at briefing compose time and surfaced in a
**BRIEF-tier "Regime & scope" section**. The classification is persisted to
`.regime.json` so both the briefing composer and the autonomous loop gate
consume the same signal.

| Regime | Trigger | Action |
|--------|---------|--------|
| **PROOF** | ≥ 1 attackable sorry | Normal autonomous-loop behaviour. Apply Effort Protocol. Landing before exhausting the attackable pool is under-scoping. |
| **HOUSEKEEPING** | 0 attackable sorrys AND ≥ 1 non-proof signal (benchmark domain gap, doc-freshness drift, SVG validator warnings) | Spend budget on the detected signal. Smaller arc shape (a few commits, not dozens). The autonomous loop continues into the next iteration — landing happens via rate-limit / `make loop-end`, not by regime alone. |
| **LAND** *(s397: informational)* | 0 attackable sorrys AND no housekeeping signal AND (all remaining sorrys permanent-or-fatigued OR 3 consecutive zero-commit iterations) | The iteration's task is to pick from `make build-queue` — the in-house construction queue per `docs/YANG-MILLS-CONSTRUCTION.md` §3. The autonomous loop **continues**; LAND no longer halts. The charter commits PhysProof to building all 4-D YM mathematics in-house, so layer-build work is always available (the L2 build-queue axioms span 15 layers, ~100 k LOC aggregate; live counts in `.axiom-stratification.json`). Stop-reason logged as `regime_land_informational`. |

See `docs/LAND-CRITERIA.md` for the full rule, the size-floor criterion, and
the policy implications (permanent admissions stay out of the target pool,
fatigued blockers stay informational rather than RED, heartbeat directives
can override).

This is the answer to session 307's *"arc under-scoped at 6 % budget; loop
mode no longer fits the remaining work; Size-floor rule missing from LAND
criteria."* — regime-detect is the missing rule.

## Autonomous Proof Loop

For unattended proving sessions:

- `make loop-start` — cold start + writes autonomous protocol to `.session-loop-protocol.md`
- `bash scripts/session-loop.sh resume "summary"` — warm end→start cycle.
  **Charter policy (s397):** the loop runs **until the 5h token budget is
  genuinely exhausted** (rate-limit hit 429/529, handled by retry/pivot/wait
  for window reset), `regime_error` (fail-closed: regime-detect.py produces
  no JSON), the SVG smoke gate fails, or the user runs `make loop-end`.
  Regime=LAND is **informational** — when no attackable sorrys / no
  housekeeping signals remain, the iteration redirects to charter
  build-queue work (`make build-queue`, see
  `docs/YANG-MILLS-CONSTRUCTION.md` §3) rather than halting. The 5h
  window's "remaining minutes" is a reset countdown, not a capacity cap.
  (Reframed session 320; LAND demoted to informational session 397.)
- `make loop-end MSG="final"` — clean teardown
- `bash scripts/session-loop.sh budget` — report the 5h reset countdown (informational telemetry)
- `make build-queue` — current charter §3 priority order; what to work on
  during a LAND iteration (`ARGS=--priority` for compact list, `--layer N`
  for one-layer detail).

The loop generates unreviewed journal drafts (`generate-auto-journal.py`); an author must verify the outcome and supply a capsule. It uses warm-start to skip redundant integrity checks (~10s vs ~90s), and emits 40-50 dashboard events per iteration. See `.session-loop-protocol.md` for the full autonomous protocol.

## Innovation Tooling (Session 192)

Seven new analysis tools, two new Lean modules, seven new Makefile targets:

| Command | Script | Purpose |
|---------|--------|---------|
| `make triage` | `triage-statements.py` | 6-dimension sorry triage (vacuity, circularity, contagion, fatigue, false patterns, types) |
| `make sketches` | `extract-sketches.py` | Proof sketch progress tracking (implicit partial proofs) |
| `make priority` | `contagion-priority.py` | Contagion-aware target ranking (frontier boost, poison penalty, sketch bonus) |
| `make obligations TARGET=X` | `proof-obligations.py` | Unified obligation extraction across 6 data stores |
| `make axiom-debt` | `axiom-debt.py` | Track Mathlib debt axioms (principled, not sorry'd) |
| `make prove TARGET=X` | `parallel-prove.sh` | Multi-strategy parallel proof search (3 agents, first-wins) |
| `make watch F=Module` | `watch-build.sh` | File watcher + incremental build + heartbeat monitoring |

## Cross-Surface Linting (Session 290)

`make glossary-semantic` (`scripts/check-glossary-semantic.py`) flags slug-shaped link text whose slug differs from the href anchor — the class of drift that structural integrity audits miss. Wired into `INTEGRITY_CHECKS` since session 292. Self-test: `python3 scripts/check-glossary-semantic.py --self-test`.

## Papers Coverage Audit (Session 467)

`make papers-coverage` (`scripts/papers-coverage-audit.py`) scores every node × three surfaces: literature citations (`node.links[type=paper]` narrow + dashboard-union wide), modal paper popup (`.papers-db` entry OR bespoke-pillar coverage via `docs/pillar-criteria.json` `scope_paths`), and KaTeX render correctness (static delimiter/tag balance always; dynamic `.katex-error` detection opt-in via `make papers-render-check`).

Surfaces in the AWARENESS briefing section as a gap signal. Outputs: `.papers-coverage-audit.json` + `reports/papers-coverage-YYYYMMDD.md`. Single-writer apply pipeline (`scripts/apply-paper-links.py`) consumes agent-emitted JSON to splice citations into Lean `@dashboard` blocks without worktree merges.

**Narrow ceiling** — live in `.papers-coverage-audit.json` at `stats.surface1.with_paper_link` over `node_count` (305 of 362 at the 2026-07-30 run; the note's old "≈ 225 / 242 (93 %)" predated two node-count growth arcs, and the JSON path had drifted a level since it was written — read `stats.surface1`, not `surface1`). The gap is structurally honest: project-internal scaffolding nodes (Brainfuck gap-detector shards, `interactive_explore` REPL, `convention` metric-signature housekeeping, `ulift_inner_product` Mathlib implementation details) have *no* peer-reviewed primary literature because the primary source IS PhysProof. Empty `papers_to_add` is the correct verdict for those — the metric reflects what is, not a remediation backlog.

## Empirical Grounding (Session 214, expanded through 294)

Benchmark: recorded comparisons from modules under `PhysProof/Validation/`, including apparatus measurements, fitted or compiled inputs, computations, reference values and negative controls. Current row/file totals and domain breakdowns come from `make benchmark` → `data/experiment-benchmark.json`: <!-- AUTO-STATE:experiments -->365<!-- /AUTO-STATE:experiments --> benchmark rows across <!-- AUTO-STATE:validation-files -->89<!-- /AUTO-STATE:validation-files --> Validation files (<!-- AUTO-STATE:experiments-passfail -->358 pass / 6 fail<!-- /AUTO-STATE:experiments-passfail -->).

Anchor modules: `Validation/ParticleZooTest.lean` (13 PDG 2024 masses + Z width + lifetimes), `Validation/FundamentalConstantsTest.lean` (8 CODATA 2022 constants, proves 3.1σ shift in α between 2018 and 2022), `Validation/MutationTest.lean` (deliberate-error testing), `Interactive/Explore.lean` (guided REPL), `Computable/HydrogenSpectrum.lean` (bridges computable/noncomputable gap).

For a new experimental comparison, use the `TestablePrediction` scaffold where appropriate: recorded input, explicit model bound, comparison and falsifier, with a separate derivation bridge. Enclosure and aggregate modules have different roles. Session 269–273 breadth arc dropped per-file cost from ~90 min to ~30 min once the template stabilized. See **[docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)** for the "benchmarks are theorems" framing.

## Empirical Alignment Tooling

These tools connect encoded benchmark inputs, registered comparison theorems and measured proof dependencies. The integrator runs the lifecycle; concurrent seats follow the ownership rules in [AGENTS.md](AGENTS.md).

| Command | Script | Purpose |
|---------|--------|---------|
| `make axiom-matrix` | `axiom-dependency-matrix.py` | Join registered validation witnesses to measured Lean axiom closures, with checked receipt reuse. Proof dependence is distinct from experimental confirmation; dashboard graph edges do not establish it. |
| `make stratification` | `axiom-stratification.py` | Classify all axioms by epistemic level (kernel/mathlib-debt/physics/placeholder). Per-node trust scores. |
| `make conditional-form` | `detect-conditional-form.py` | Find tautological theorems (P->P with existential wrapping) inflating done count. |
| `make benchmark` | `extract-experiment-benchmark.py` | Extract benchmark rows to `data/experiment-benchmark.json`. The corpus includes measurements, fitted inputs, computations and exact references; the row count is not an independent-experiment count. |
| `make omnibus` / `make omnibus-check` | `generate-validation-omnibus.py` | Regenerate `Validation/Omnibus.lean` and `data/validation-omnibus.json` from supported consistency, band and refutation statements. `make omnibus` runs extractor → generator → extractor so row coverage and `stats.omnibus` agree. `omnibus-check` is in `INTEGRITY_CHECKS` and fails when the generated registry differs from source. |

**Live counts — source of truth, regenerate via `make honesty` + `make axiom-matrix`.** Do not hardcode these here; they drift every session. Per-session closure history lives in `JOURNAL/`, not in this manual.
- **Headline done** = genuine + specified (conditional-form) + axiom-discharged, excluding vacuous, inhabitation-only and sorry-transitive entries, tracked in `.proof-kind-summary.json` and mirrored into CLAUDE.md § Current Project State. The attackable pool is routed live by `scripts/_sorry_classify.py`; the permanent paper-§8 admissions stay out of it.
- **Axiom total + stratification** (L2 mathlib-debt · L3 physics-standard · L4 physics-extended · L5 placeholder, plus the per-node trust-weighted average against the ≥ 2.20 target) tracked in `.axiom-stratification.json` (`make stratification`). Live: <!-- AUTO-STATE:axioms -->103 axioms<!-- /AUTO-STATE:axioms --> at <!-- AUTO-STATE:axioms:levels -->L2 23 · L3 12 · L4 67 · L5 1<!-- /AUTO-STATE:axioms:levels -->, average trust <!-- AUTO-STATE:axioms:trust-avg -->1.65<!-- /AUTO-STATE:axioms:trust-avg -->. L4 carries the frontier-research items tagged with DOI/arXiv handles (the s341–342 `frontierResearchItems` mechanism distinguishes deferred research-frontier physics from removable placeholders).
  - **L5 = 0 is the campaign target, not a standing fact.** This note asserted "L5 placeholder is held at 0" through s788, by which time it was false. A non-zero L5 means one of two things, and they need opposite responses: a genuinely removable placeholder, or a *ledger omission* — a properly-cited debt axiom that happens to match the `opaque P : Prop; axiom P.placeholder : P` shape and was never registered in `frontierResearchItems` / `mathlibDebtItems` (`scripts/axiom-stratification.py`, the two ledger checks that run before the name heuristic). The current single entry, `KillingFormNegativeDefinite.placeholder`, is the second kind: s648 created it by *removing* a degenerate-witness fake proof, so the level rose as the tree got more honest. Check the ledgers before reading L5 as a regression.
- **Dashboard node total** tracked in `.axiom-stratification.json` `stats.nodes_total`.
- **Registered-witness axiom coverage** (<!-- AUTO-STATE:axioms:coverage-pct -->0.0%<!-- /AUTO-STATE:axioms:coverage-pct -->) is tracked by `make axiom-matrix`: the fraction of project axioms in measured validation proof closures. It uses source/declaration joins and checked evidence receipts, not curated `blocks`/`blockedBy` reachability. An axiom-free comparison can be useful while adding no project-axiom coverage; no coverage percentage alone establishes empirical confirmation.
- Briefing shows: trust-level histogram, conditional-form warning, axiom-experiment coverage %, domain breakdown.

## Lifecycle Wiring (Session 311)

The four primary commands (`make session` / `end` / `loop-start` / `loop-end`)
auto-invoke every truth, depth, and governance tool that used to require
manual invocation. Core lifecycle, build, and deployment entry points:
`make build` (full build + error analysis), `make check F=...` (single module),
`make session` / `make end` / `make superend` (9-phase closeout with full integrity, calibration, regeneration, and deploy),
`make quick MSG="..."` (30s minimal cycle), `make parallel AGENTS=N` (canonical startup + advisory assignments),
`make audit-session` (read-only syntax/reference inventory of `scripts/`),
`make test-session` (isolated lifecycle/briefing/governance regressions), and
`make deploy` (integrator-only Cloudflare Worker deploy + live readback; full command reference in `docs/SESSION-PROTOCOL.md`).
Blocks wired by session 311 (see `docs/AUTONOMOUS-GOVERNANCE.md` and `docs/SESSION-PROTOCOL.md` for full detail):

- **`start-session.sh` Step 0c — Governance opening** (parallel, <5s):
  `temporal-check.sh`, `proposal-queue.py list`,
  `extract-heartbeat-signals.py`, `governance-state.py`. State files feed
  `compose-briefing.py`'s Governance + Temporal capsules.
- **`end-session.sh` Truth audit** (before integrity gate, parallel):
  `validate-statements.py` (catches the ~12 % vacuous/false-statement
  rate CLAUDE.md documents), `mathlib-gaps.py`, `check-glossary-semantic.py`,
  `check-doc-freshness.py`. Emits a `stuck` live-feed event on any
  `LIKELY_BUG` statement.
- **`end-session.sh` Governance closing** (after Effort Protocol gate,
  parallel): `governance-state.py` snapshot, `directive-audit.py`,
  `meta-review.py` (self-gates on cadence). Emits `stuck` on directive
  violations, `insight` on meta-review drift.
- **`superend-session.sh` Structural audits** (Phase B, parallel):
  `audit-scripts.py`, `audit-state-paths.py`, `check-orphans.py`,
  `export-module-import-graph.py`. Non-fatal — surface-only.

Manual aggregators: `make governance-full` (all 6 governance scripts),
`make integrity` (all <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone integrity checks; the live figure is
`$(words $(INTEGRITY_CHECKS))` — never 23, which is retired branding per
`docs/AUDIT-PROTOCOL.md`). Neither needs to
be invoked by hand in the normal flow — `make end` now reaches them.

### Doc-freshness enforcement (session 646)

The s646 audit found CLAUDE.md 33 sessions stale because sessions
614–645 closed out with hand-crafted commits that bypassed
`end-session.sh` Phase B. Four layers now keep the always-loaded docs
(CLAUDE.md, README, manuals, key docs/) accurate at every lifecycle
boundary:

- **Session/loop start** (`start-session.sh` Step 0c, runs on cold AND
  warm/loop iterations): `update-doc-state.py` self-heals `AUTO-STATE`
  regions, `check-doc-freshness.py` counts drift; on drift, CLAUDE.md +
  README are regenerated right after the build (once `BUILD_STATUS` is
  known). Every session *begins* accurate.
- **Session/loop end** (`end-session.sh` Phase B + `superend-session.sh`):
  `update-claude-context.sh` + `update-doc-state.py` + a post-heal
  `check-doc-freshness.py` whose findings are surfaced with ⚠ in the
  close-out report. A failed CLAUDE.md regeneration is now loud, with
  the fix command printed.
- **Pre-commit backstop** (`scripts/doc-freshness-guard.sh`, wired into
  `.git/hooks/pre-commit`): triggers when a `JOURNAL/session-NNN.md` is
  staged (the close-out signature), self-heals `AUTO-STATE`, attempts a
  cached-clean CLAUDE.md regeneration, and **blocks the commit** if the
  docs remain stale. This is the layer that catches lifecycle bypasses.
  Bypass: `SKIP_DOC_FRESHNESS=1`. Note: `.git/hooks/` is untracked — on
  a fresh clone, re-add the guard stanza to `pre-commit` (the tracked
  guard script documents the wiring in its header).
- **Detection**: `check-doc-freshness.py` and `update-doc-state.py --check`
  (wired into `make doc-freshness` in `INTEGRITY_CHECKS`, so `make integrity`
  runs both) compare numeric literals, `AUTO-STATE` regions, AND the
  "Sessions Completed" / "Development sessions" values against
  `.session-number` (lag ≤ 2 allowed — the completed count naturally
  trails the running session by 1).

Self-healing surface: status prose across README, ROADMAP, OPERATIONS,
CONTRIBUTING, STRATEGY, PITCHES and `docs/*.md` is wrapped in
`<!-- AUTO-STATE:KEY -->` regions (27 renderer keys — counts,
session, axioms + levels + trust-avg + coverage-pct, experiments, pass/fail,
domains, headline breakdown, open/stuck, integrity-checks, dashboard-nodes,
heartbeats, lean-files, lean-loc, narrative/reference files, nolint-entries,
sorry tokens/permanent, papers, proof-kinds, briefing-sections). Bare `python3 scripts/update-doc-state.py` covers
`DEFAULT_TARGETS` (the root manuals) as well as `docs/*.md`; before s789 the
root manuals could not host a marker at all, which is where the drift
concentrated. Prefer extending `update-doc-state.py` RENDERERS over
hand-writing a live count into any always-loaded doc.

## Briefing Audit Tooling (Session 308)

Session 308 audited the briefing system and landed five tools — full detail in **[docs/BRIEFING-SYSTEM.md § Session 308 audit](docs/BRIEFING-SYSTEM.md)**:

- `scripts/_sorry_classify.py` — shared `permanent` / `fatigued_blocker` / `attackable` router.
- `scripts/regime-detect.py [--loop-gate]` — PROOF / HOUSEKEEPING / LAND classifier; writes `.regime.json`; consumed by `session-loop.sh check_regime`.
- `scripts/papers-index.py --summary` — compact per-domain Papers summary (~1.2 KB vs 66 KB full dump).
- `scripts/llm-narrative-synthesis.py --dry-run` — assemble narrative digest without spending `claude -p` tokens.
- `scripts/mark-briefing-ingested.sh --verify` — closed-loop handshake check.

Artefacts at session start: `.regime.json`, `.llm-narrative.stats.json`, `.llm-narrative.error.log`, `.composer-crash.log` (all documented in the briefing-system doc).

**Policy implication.** Permanent-by-design sorrys (paper-§8 admissions) were
being flagged `RED / KEEP TRYING` by the effort audit before session 308 — a
direct contradiction of CLAUDE.md + HonestGaps.lean policy. The classifier
now routes them to a dedicated `Permanent admissions` section with
explicit "preserve as permanent" framing; they appear only in the
dedicated section, kept clear of Effort audit, Strategy cards, Top
proof targets, and Plausible plays.


