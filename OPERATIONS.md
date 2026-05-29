# OPERATIONS — PhysProof lifecycle, dashboard, deploy

> Lifecycle / dashboard / deploy material carved out of `CLAUDE.md` in
> session 498 (EW-13). `CLAUDE.md` keeps identity + core principles;
> `PROTOCOLS.md` holds workflow rules and quality frameworks; **this
> file** holds session lifecycle, dashboard care, deploy plumbing,
> intelligence layer, and autonomous-loop machinery.

---

## Dashboard / JavaScript / HTML Editing

Edit template literals with structural tools (the Edit tool, AST-aware replacement) rather than regex string replacement — regex passes routinely break the build. Full gotcha list (apostrophe escaping, comment separators, LF-in-template-literal, Puppeteer `--use-gl=swiftshader`, template-literal safety) lives in **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)**. Always run `node tests/dashboard-smoke.js` before and after dashboard edits. After edits touching template literals, fetch the deployed page and grep for blank-page / syntax-error symptoms before declaring done.

## Dashboard Sync

After any commit that changes session journals, proofs count, or dashboard data, run the sync explicitly and check the live URL — propagation requires that explicit step beyond `make end`. The verification of "live and deployed" is part of the change.

**Exception: `Claude.Nature.md` and `heartbeats.md` auto-sync** via the post-commit hook. `scripts/sync-nature.sh` POSTs the Nature pointer-stub to `/api/claude-nature`; `scripts/sync-heartbeats.sh` regenerates `heartbeats.json` (via `scripts/extract-heartbeats.py`) and POSTs it to `/api/heartbeats` (the data source for the dashboard HEARTBEATS frame). Both dedup by content-hash. Manual re-sync: `bash scripts/sync-nature.sh` / `bash scripts/sync-heartbeats.sh`. Logs: `.sync-nature.log` / `.sync-heartbeats.log`. Heartbeats were extracted from `Claude.Nature.md` into `heartbeats.md` in session 575. Details in DASHBOARD-GUIDE.md.

## SVG Art Generation

**You are the primary SVG artist.** Three SVG moments per session — briefing (900×70), celebration per proved theorem (900×70), session end (900×300, mandatory, hand-composed to `JOURNAL/session-NNN.svg`). Layout rules, text-overlap guards, band structure, creature roster, and creative guidelines live in **[docs/SVG-PROTOCOL.md](docs/SVG-PROTOCOL.md)**.

Hand-compose SVGs yourself — your creativity is the resource here. Preserve every hand-crafted file. `scripts/generate-session-svg.py` is deprecated (archived in `scripts/archive/`, session 309).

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

**cwd discipline:** always `cd /home/mischa/projects/PhysProof` before calling `emit.sh`. Session 268 lost 3 manual insights because emit.sh ran from an agent worktree whose files were swept in Phase C cleanup. The worktree-guard in emit.sh redirects to canonical root, but running from repo root is the safe path.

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
| **LAND** *(s397: informational)* | 0 attackable sorrys AND no housekeeping signal AND (all remaining sorrys permanent-or-fatigued OR 3 consecutive zero-commit iterations) | The iteration's task is to pick from `make build-queue` — the in-house construction queue per `docs/YANG-MILLS-CONSTRUCTION.md` §3. The autonomous loop **continues**; LAND no longer halts. The charter commits PhysProof to building all 4-D YM mathematics in-house, so layer-build work is always available (32 L2 axioms, 15 layers, ~100 k LOC aggregate). Stop-reason logged as `regime_land_informational`. |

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

The loop auto-generates journals (`generate-auto-journal.py`), uses warm-start to skip redundant integrity checks (~10s vs ~90s), and emits 40-50 dashboard events per iteration. See `.session-loop-protocol.md` for the full autonomous protocol.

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

**Narrow ceiling ≈ 225 / 242 (93 %).** The gap is structurally honest: project-internal scaffolding nodes (Brainfuck gap-detector shards, `interactive_explore` REPL, `convention` metric-signature housekeeping, `ulift_inner_product` Mathlib implementation details) have *no* peer-reviewed primary literature because the primary source IS PhysProof. Empty `papers_to_add` is the correct verdict for those — the metric reflects what is, not a remediation backlog.

## Empirical Grounding (Session 214, expanded through 294)

Benchmark: **198 experiments across 56 `PhysProof/Validation/*.lean` files in 7 domains** (as of session 450). All five physics domains ≥ 20 experiments (condensed_matter 27 · cosmology_gravity 25 · information_theory 31 · quantum_info 23 · quantum_gravity 24 · particle_physics 66).

Anchor modules: `Validation/ParticleZooTest.lean` (13 PDG 2024 masses + Z width + lifetimes), `Validation/FundamentalConstantsTest.lean` (8 CODATA 2022 constants, proves 3.1σ shift in α between 2018 and 2022), `Validation/MutationTest.lean` (deliberate-error testing), `Interactive/Explore.lean` (guided REPL), `Computable/HydrogenSpectrum.lean` (bridges computable/noncomputable gap).

Each new Validation file follows the `TestablePrediction` scaffold: measurement + theoretical bound + consistency proof + Popper falsifier. Session 269–273 breadth arc dropped per-file cost from ~90 min to ~30 min once the template stabilized. See **[docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)** for the "benchmarks are theorems" framing.

## Empirical Alignment Tooling (Session 213, refreshed through 273)

Four tools bridging formal proofs to physical reality. All integrated into session lifecycle (steps 5g-5j in `make session`, learning loop in `make end`).

| Command | Script | Purpose |
|---------|--------|---------|
| `make axiom-matrix` | `axiom-dependency-matrix.py` | Which experiments validate which axioms. "If axiom X is wrong, which experiments break?" |
| `make stratification` | `axiom-stratification.py` | Classify 128 axioms by epistemic level (kernel/mathlib-debt/physics/placeholder). Per-node trust scores. |
| `make conditional-form` | `detect-conditional-form.py` | Find tautological theorems (P->P with existential wrapping) inflating done count. 20 found. |
| `make benchmark` | `extract-experiment-benchmark.py` | Extract 198 experiments to `data/experiment-benchmark.json`. "PDG for proof assistants." |

**Current numbers (session 443, regenerated via `make honesty` + `make axiom-matrix`):**
- **Honest headline done: 803** = 714 genuine + 20 specified (conditional-form) + 68 axiom-discharged + 1 vacuous (2026-05-20 audit reconciled 804→803: pruned the `BosonNParticleSpace.commit1_refactor` orphan task-marker — a non-proof, created s328 via `attempt-log --allow-orphan`, that had silently counted as genuine). **Attackable pool empty** — only 3 paper-§8 permanent admissions remain. Session 450 landed three closures in three iterations: (1) `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — Charter Layer 1 main assembly, ~150 LOC composing s445/s448 Helpers 1–3 via HasSum.zero_add reindex + HasSum.sub + norm_tsum_le_tsum_norm + tsum_mul_left; (2) `it_from_bit_not_LHV_unconditional` — path-(b) reformulation of the right conjunct to the four-angle CHSH form matching `bells_theorem`, 1-line `exact bells_theorem`; (3) `lattice_to_wightman_unconditional_strong` — the Clay-Layer-11+14 strong companion via the `isNontrivial` → positive-2pt bridge (the third conjunct's `∃ α f, 0 < ⟨φ_α(f)Ω, φ_α(f)Ω⟩.re` follows directly from `qft.isNontrivial`, which the OS-reconstruction axiom already produces; the s448 stage-5 audit had named this conclusion but did not execute on it). **3 stuck (paper-§8 permanent admissions, preserve as written) + 0 statement-level findings + 0 fatigued.** Session 419 closed the SignedRiesz arc fully sorry-free across iters 23–24: `signed_riesz_representation_exists` + `signed_riesz_nonzero_measure` (iter 23, ~60 LOC) + `signed_riesz_representation` headline ∃! (iter 24, ~70 LOC) under added `[PseudoMetrizableSpace K]` hypothesis routing through Mathlib's `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure` + `Measure.ext_of_integral_eq_on_compactlySupported` + `CompactlySupportedContinuousMap.continuousMapEquiv`. The 18-session in-house build of the signed Riesz–Markov–Kakutani representation theorem (sessions 408–419, iters 7–24) is now operationally complete, discharging the measure-theoretic prerequisite of the `multivariate_continuous_to_shallow_relu_uat_axiom` Cybenko 1989 retirement plan. Session 396 closed the prior-most attackable open sorry (`truncation_eigenvalue_upper_bound_unconditional`) by axiom-discharge against new named `courant_fischer_intermediate_k_axiom` (mathlibDebtItems entry, retirement plan: ~200 LOC induction on k via `eigenvectorBasis` + orthogonal-complement restriction, retires when Mathlib gains intermediate-k Courant-Fischer min-max). Mirrors s394's clebschGordanDecomp pattern. Session 394 reformulated 3 statement-level findings flagged by s347's verifier: KraftInequalityHolds.placeholder_unconditional was hypothesis-FALSE (∃ _f, True) → strengthened to length-preserving bijection ∃ f : programs ≃ S, ∀ p, length-preservation; proof closes via tsum_fintype + Equiv.sum_comp + Finset.sum_attach + kraft_mcmillan_inequality, no sorry. clebschGordanDecomp_unconditional was Nonempty-of-opaque-type → axiom-discharged against new named clebschGordan_equivariant_iso_inhabited_axiom (mathlibDebtItems entry, retirement plan: SU(2) rep infrastructure ~500-1000 LOC). truncation_eigenvalue_upper_bound_unconditional was VACUOUS ∃ lam, lam = X → Module.End.HasEigenvalue (T : H →ₗ[ℂ] H) (X : ℂ) mirroring Mathlib's smallest/largest cases. Open count 6 → 4. Plus deploy POST-DEPLOY ISSUES detector fix (Layer 1 was silently propagating to PROD_OK, triggering false alarms; introduced LAYER1_OK informational flag). .active-pillar yang-mills → riemann (all 5 pillars SHAPED). Session 392 retired the headline `relu_squaring_of_yarotsky` (Phase C 2-layer ReLU MLP form, Yarotsky 2017 Prop 2) — closed the longest single-target arc in the project (s346 → s392, 8 sessions, 11 proof iterations) via composition: `yarotskyApprox_affine_on_subinterval` + `uniformPLApprox_eq_yarotskyApprox_on_unit_interval` together pin the bridge `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`, and the headline retires by composition with `yarotskyMLP_apply_eq_uniformPLApprox` (s358) and `yarotskyApprox_error_bound_scaled` (s346). Session 331 ran a 5-agent parallel deep-work dispatch authorized by Mischa: Stream A (axiom-retirement scout, negative-as-finding — careful-statement supply structurally exhausted), Stream B (Fermion bound ladder Rungs 1-2 + sector-0 corollary, +4 lemmas, +207 LOC, ladder 1/5; `fermionGramDet_abs_le` mirrors `bosonGramPerm_abs_le` from s318), Stream C (information_theory benchmark extension via `QuantumCloningTest` + `HeisenbergMetrologyTest`, +8 experiments, 7 verified DOIs, info_theory 20→28), Stream D (2 real bug retirements: `gluonRep_dim` correctly demoted from genuine to vacuous as a definitional `rfl` + `false_statement_detected` 19-session-recurring `grep -c LIKELY_BUG` parsing fix in `end-session.sh:446`), Stream E (mathlib-debt audit, 10 axioms inventoried, 0 retirements, named `antiExtLift_injective` as best future candidate). Session 329 closed Commits 2 and 3 of prop-2026-04-25-003 across two parallel-dispatch agents: Commit 2 migrated `BoseFockSpace` to `lp` over the completion-typed public `BosonNParticleSpace`, defining `creationH`/`annihilationH` via `ContinuousLinearMap.completion` (composing harness's `creationComponentL`/`annihilationComponentL`); the s325-cascade boundary at ~28 errors was *permeable* once the boundedness theorems inlined into FockSpace.lean. Commit 3 mirrored the migration on the Fermion side via `FermiFockSpace` + `fermionicCreationH`/`fermionicAnnihilationH`, density-extended `pauli_exclusion`/`annihilation_sq` via `Completion.induction_on`, deleted the 2 orphan `*Alg.instCompleteSpace` sorrys (+2 genuine via deletion). Two new mathlib-debt axioms: `fermionicCreationComponent_bounded_axiom` + `fermionicAnnihilationComponent_bounded_axiom` (parallel to existing CCR/CAR pattern; retirable when Mathlib's exterior-power Gram-determinant inner-product infrastructure stabilizes). Session 328 (Commit 1) wrapped public `BosonNParticleSpace`/`FermionNParticleSpace` as `HilbertSymmetricPower (BosonNParticleSpaceAlg h n)` / `HilbertExteriorPower (FermionNParticleSpaceAlg h n)` via 4 `inferInstance`-backed instances each (+2 genuine). Session 322 closed `creationComponent_bounded` + `annihilationComponent_bounded` in the FockSpace continuity harness (Pattern 5 workaround). Silent axiom-discharge count is 0. Session 309 closed `A4_invariance_under_benchmark_revision`; session 314 retired `physproof_A1_alphabetization_closure_axiom` and `physproof_alphabetizer_kleene_srt_axiom` (134 → 132 → 134 axioms).
- **123 axioms across ≈55 files** (s422 added `nelson_analytic_vector_ess_self_adjoint_axiom` in `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` — Nelson 1959 / Reed-Simon Vol II Thm X.39 essential self-adjointness from a dense set of analytic vectors, charter Layer 1 build target with named ~360 LOC retirement plan. s402 retired the FALSE `stepFun_tendsto_ae_of_finite_borel_measure` axiom from mathlibDebtItems — provably wrong for f = indicator of dyadic rationals per s342 Statement Verification Protocol; zero live consumers; honest replacement plan named in retirement note: continuous-f variant for downstream + averaged Lebesgue-differentiation form for measurable-f. s398 retired `pathVelocity_coords_property` from mathlibDebtItems via Stage-0 inline witness ⟨fun _ _ _ => 0, fun _ _ => rfl⟩, charter Layer 7. Stratification levels: **31 at mathlib-debt (L2)**, 24 at physics-standard (L3), 68 at physics-extended (L4 — includes 58 frontier-research items tagged with literature handles), **0 at placeholder (L5)** (the s340–s348 all-pillars-shaped campaign keeps the L5 audit at 0; per-node trust-weighted average **≈1.86** by `axiom-stratification.py`'s per-node distribution metric, exceeding the 2.20 target). The L4 expansion came from session 341–342's `frontierResearchItems` mechanism: 58 placeholder axioms tagged with DOI/arXiv handles distinguishing deliberately-deferred research-frontier physics from removable L5 placeholders.
- **240 nodes total** (up from 218 with session-306 Metatheory additions; +18 from sessions 309–423; the +1 over s422's 239 is the s423 `analytic_vector` dashboard node).
- **~33% of axioms have experimental coverage** via the dependency graph. This is the *honest* figure after the session-270 scanner fix, which eliminated 51 phantom edges that had inflated the number to 71.1%. The drop is a credibility upgrade, not a regression.
- Briefing shows: trust level histogram, conditional-form warning, axiom-experiment coverage %, domain breakdown.

## Lifecycle Wiring (Session 311)

The four primary commands (`make session` / `end` / `loop-start` / `loop-end`)
auto-invoke every truth, depth, and governance tool that used to require
manual invocation. Blocks wired by session 311 (see
`docs/AUTONOMOUS-GOVERNANCE.md` and `docs/SESSION-PROTOCOL.md` for full
detail):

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
`make integrity` (all 23 standalone integrity checks). Neither needs to
be invoked by hand in the normal flow — `make end` now reaches them.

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


