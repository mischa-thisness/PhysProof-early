# Audit Protocol

Reference document for the integrity system (22 dimensions documented below; `make integrity` runs every target in the Makefile's `INTEGRITY_CHECKS`, whose size the suite's closing line computes from the list itself — carry no literal here), audit script descriptions, known findings, and historical resolutions.
Read during integrity checks or when investigating audit failures.

## Automated Integrity System (22 documented dimensions)

The session briefing (`make session`) runs the integrity checks in parallel waves (Wave 1: read-only + Wave 2: build-dependent + Wave 3: lint). `make end` re-runs core scans but skips read-only checks if no .lean files changed (via `.session-scan-stamp`). Run standalone checks manually with `make integrity` (which runs every check in the Makefile's `INTEGRITY_CHECKS`). **Count note (canonicalized s580; hand-recounts retired s713 — the Makefile's closing line now prints `$(words $(INTEGRITY_CHECKS))`, so the list itself is the source of truth):** this table's 22 dimensions match `integrity-summary.py`'s `CHECKS` list exactly (the reported integrity dimensions). `make integrity` runs <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone targets = these 22, minus the build-embedded `axiom-trace`, plus the standalone-only checks (`glossary-semantic`, `glossary-coverage`, `doc-freshness`, `check-bounds`, `honesty-self-test`, `test-bound-widening`, `plg-coverage`, `admission-tags`, `axiom-gate`, `degenerate-witness`, `name-claim-lint`, `trust-factor`, `name-exists-lint`, plus two wired 2026-07-29: `allsets-lint` — prop-2026-07-24-001, advisory, its NEW-findings precondition already met — and `construction-tautology-gate` — a real gate, added only after the 22-high undisclosed queue was cleared to 0 (commit c0c6a3867), so a red run means a NEW undisclosed high-severity construction tautology and the fix is one disclosure sentence — and `phantom-params-gate` (2026-07-30, prop-2026-07-29-003 completed): green-first after the 8-site triage left 0 NEW (3 gated on proposals, 5 by-design with evidence notes); a red run means a NEW structure parameter that no field, sibling binder type, or disposition accounts for — and `orphan-check` (s850: `scripts/check-orphans.sh`, existed since 2026-05-29 as `make orphan-check` and as the `audit:` prerequisite — a Makefile edge the lifecycle scripts never traverse, so `MatrixHorizontalLift.lean` sat unreachable from `PhysProof.lean` for two sessions with 18 `assert_*` guards that never ran while integrity read green; now an explicit suite member and folded into `start-session.sh` Wave 1's `audit.out` with a `!!` line on any non-allowlisted orphan) — and `conditional-form-gate` (s849, Grok-review Phase 1.3): `detect-conditional-form.py --gate` fires only on done-counted conditional-form/tautological theorems that are neither self-annotated in source ("conditional form" / "CONDITIONAL", the `_unconditional`-companion convention) nor covered by a reason-required entry in `.conditional-form-allowlist.json`; green at wiring (21 done-counted = 20 self-annotated + 1 allowlisted + 0 undisclosed), so a red run means a NEW undisclosed reduction lemma counted as done and the fix is the in-source disclosure + companion, not the allowlist — and `docstring-kind-lint` (s903m, prop-2026-08-12-008: `scripts/detect-docstring-kind-mismatch.py`, landed s814 after four declarations — the Clay headline among them — carried a docstring claiming `genuine` over an in-body `axiom_discharged` classification for 15–17 sessions; a docstring that asserts its own proof-kind must agree with the classify-proof-kind ledger. ADVISORY report-only, wired after the three-clean-run graduation — 0 hits at s814 and 0/0/0 at s903m; `--strict` is the future gate) — five wired s711: `admission-tags`/`axiom-gate` per prop-2026-07-05-003 / prop-2026-06-15-001, the last three from Mischa's s711 honesty-detectors directive; degenerate-witness runs report-form in the suite — its `--gate` form waits on the 8-site mode-b triage; `plg-coverage` is the advisory PLG backfill ramp). Three of those are gates (no `|| true` — a red one fails the suite): `glossary-coverage --gate` (fires when a dashboard `glossary#slug` link has no `<h3 id>` entry — the coverage companion to the link-target check `glossary-semantic`), plus the two regression harnesses wired in by the 2026-06-10 audit — the honesty-machinery self-test (five detectors vs. the planted-fraud corpus in `tests/honesty-fraud-corpus/`) and the bound-widening checker's smoke test (throwaway git repo under mktemp). The old "23-dimension" branding was stale and has been retired across the docs — use **22** (reported dimensions) or the live `$(words $(INTEGRITY_CHECKS))` target count, never 23. (Through s788 this very sentence carried a stale "(34 at s738)" parenthetical while the same line said 37 — the retired-branding warning contradicting itself is why no literal belongs here.) **s738 addition:** `name-exists-lint` (`scripts/lint-name-existence.py`) is standalone-only check #13 — the fabrication axis, documented below under Detailed Script Descriptions. It is deliberately *not* a 23rd dimension: the table's 22 rows must keep their exact alignment with `integrity-summary.py`'s `CHECKS`, the same treatment the s711 honesty detectors received. `make test` is the fail-fast umbrella outside the suite: paradigm-data schema test + the three gate self-tests in sequence.

| Check | Script | What it catches | Standalone |
|-------|--------|-----------------|------------|
| **Audit scan** | `audit-scan.sh` | `@audit` tags parsed into `.audit-db` with severity scores | `make audit` |
| **Vacuous scan** | `detect-vacuous.py` + `Linter.lean` | `True` conclusions, `∃ x, True`, `True` structure fields | `make vacuous` |
| **Axiom trace** | Embedded in `start-session.sh` | `#print axioms` on 5 milestone theorems, flags unexpected axioms | (Wave 2, build-dependent) |
| **Axiom contagion** | `axiom-contagion.py` | Sorry'd **definitions** whose values propagate downstream | `make contagion` |
| **Dependency graph** | `validate-deps.py` | Dangling refs, circular deps, transitively blocked sorrys, asymmetric blocks | `make deps` |
| **Signature drift** | `signature-registry.py` | Type signatures weakened across sessions | `make sig-drift` |
| **Sorry docs + noncomputable** | `sorry-doc-audit.py` | Missing SORRY STATUS blocks, noncomputable creep in ItFromBit | `make sorry-docs` |
| **@[csimp] scan** | `csimp-scan.sh` | `@[csimp]`, `@[implemented_by]`, `@[extern]` that can smuggle axioms | `make csimp` |
| **#lint (all env_linters)** | `run-lint.sh` | ALL 19 Batteries+Mathlib `@[env_linter]` checks | `make lint` |
| **Import hygiene** | `check-imports.sh` | Nuclear `import Mathlib`, heavy imports (>8), duplicates | `make imports` |
| **Full axiom audit** | `axiom-audit.sh` | All PhysProof declarations for sorry in proof terms; false-done detection | `make axioms` |
| **Environment replay** | `envcheck.sh` | Bundled LeanChecker replays safe, non-partial project declarations; imported environments remain trusted and project/native axioms are permitted | `make envcheck` / `make envcheck-force` |
| **Proof metrics** | `proof-metrics.sh` | Proof term depth/complexity; detects bloat or suspicious shrinkage | `make proof-metrics` |
| **Noncomputable audit** | `noncomputable-audit.py` | Classifies `noncomputable` by layer; flags Layer 1 violations | `make noncomputable` |
| **Structure field audit** | `structure-field-audit.py` | `True` placeholder fields in structures | `make struct-fields` |
| **Tautology audit** | `tautology-audit.py` | Proofs that typecheck but prove nothing meaningful | `make tautologies` |
| **Instance sorry audit** | `instance-sorry-audit.py` | Sorry'd typeclass instances propagating via resolution | `make instance-sorrys` |
| **Vacuous axiom audit** | `vacuous-axiom-audit.py` | Structures with bare `Prop` fields (no mathematical content) | `make vacuous-axioms` |
| **Citation lint** | `citation-lint.sh` | Sorry'd theorems missing `-- REFERENCE:` documentation | `make citation-lint` |
| **Dashboard YAML lint** | `dashboard-yaml-lint.sh` | `@dashboard` YAML header validation | `make dashboard-yaml-lint` |
| **Proof chain lint** | `proof-chain-lint.py` | Stale entries in `ConstructiveProofChain.lean` vs `.sorry-db` | `make proof-chain-lint` |
| **@[nolint] suppression audit** | `nolint-audit.sh` | New `@[nolint]` suppressions since last snapshot; tracks all suppressions in `.nolint-registry` | `make nolint-audit` |

## Empirical Alignment Checks (Session 213)

Four additional analysis tools run during session lifecycle (steps 5g-5j in `make session`, learning loop in `make end`). These are not integrity gates but provide critical context for proof target selection and project health assessment.

| Check | Script | What it provides | Standalone |
|-------|--------|-----------------|------------|
| **Axiom dependency matrix** | `axiom-dependency-matrix.py` | Maps registered validation witnesses to measured Lean axiom closures, with checked receipt reuse. Proof dependence, not experimental confirmation; unregistered rows are unmeasured. Registered-witness dependency coverage: <!-- AUTO-STATE:axioms:coverage-pct -->0.0%<!-- /AUTO-STATE:axioms:coverage-pct -->. | `make axiom-matrix` |
| **Axiom stratification** | `axiom-stratification.py` | Classifies <!-- AUTO-STATE:axioms -->105 axioms<!-- /AUTO-STATE:axioms --> into epistemic levels (kernel/mathlib-debt/physics-standard/physics-extended/placeholder), currently <!-- AUTO-STATE:axioms:levels -->L2 24 · L3 13 · L4 67 · L5 1<!-- /AUTO-STATE:axioms:levels -->. Computes per-node trust scores across <!-- AUTO-STATE:dashboard-nodes -->580<!-- /AUTO-STATE:dashboard-nodes --> nodes. | `make stratification` |
| **Conditional-form detection** | `detect-conditional-form.py` | Finds tautological theorems (P->P with existential wrapping) that pass `assert_no_sorry` while proving nothing. The s247 run found 22, all of which had been counted as "done" — the finding that split *genuine* from *specified*. Live split: <!-- AUTO-STATE:counts:headline -->652 = 566 genuine + 21 specified + 65 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->. | `make conditional-form` |
| **Experiment benchmark** | `extract-experiment-benchmark.py` | Extracts <!-- AUTO-STATE:experiments -->365<!-- /AUTO-STATE:experiments --> benchmark rows to `data/experiment-benchmark.json` across <!-- AUTO-STATE:validation-files -->89<!-- /AUTO-STATE:validation-files --> files in 7 domains. Rows include measurements, fitted inputs, computational results and exact references. | `make benchmark` |

## Environment replay: reading the verdict

On Lean 4.36, the wrapper invokes the bundled `LeanChecker.replayFromImports`
sequentially for every discovered project module, including orphan project
artifacts and required private/server parts of split modules. It checks safe,
non-partial declarations against trusted imported environments. Upstream replay
skips unsafe and partial constants; existing project and native-evaluation axioms
are permitted. `CLEAN` therefore records acceptance within that scope, not strict
whole-project certification or proof that physical assumptions are true.
The module census and completion list are retained in
`.lake/envcheck-coverage.json`. Separate selected theorem checks rebuild their
import closures and require acceptance from all six bundled checkers under a
strict axiom policy; see [the verification contract](REPRODUCIBILITY.md#selected-theorem-verification-with-the-bundled-kernels).
Older toolchains without the bundled checker use the pinned legacy helper.

**Historical resource measurement.** The session-803 replay loaded the full
transitive environment (Mathlib's ~7.9k oleans / 5.5 GB) to check PhysProof's
then ~370 modules: ~360 s wall, **48 GB RSS + 10 GB swap**, about two thirds
of that `make loop-start` runtime. These figures are not a measurement of the
current bundled sequential adapter. Coordinate resource-intensive replays and
builds; the replay lock serializes replay invocations, not other build jobs.

Replay runs `--async` at session start and synchronously at close-out.
Only `CLEAN` verdicts report success within the replay scope described above:

| Verdict | Means | Classified |
|---|---|---|
| `CLEAN (…)` | fresh replay accepted the covered safe, non-partial project declarations; imports remain trusted | PASS |
| `CLEAN … [cached <ts>]` | the fingerprinted inputs match the completed run at `<ts>`; no kernel ran now | PASS `(cached)` |
| `STARTED IN BACKGROUND` | inputs changed; a detached replay is running, with no completed verdict yet | **warning** |
| `IN PROGRESS` | a replay is mid-flight | **warning** |
| `TIMEOUT after Ns` | did not finish — **not** verified, and **not** evidence of a rejected proof | **warning** |
| `N ERRORS detected` or process failure | replay failed; a nonzero process exit remains failure even with no parsed diagnostic text | **failure**, never PASS |

A timeout never populates the cache, so the next run starts over. Force a real
replay with `make envcheck-force`; raise the bound with `ENVCHECK_TIMEOUT=`
(seconds, `0` = unlimited).

**The failure this replaced.** Before s803 there was no timeout at any call
site, so a wedged replay presented as an indefinite hang rather than a failure
— `--summary` exits 0 even when it counts errors, which left the callers'
`|| echo "(envcheck failed)"` branch dead. Worse, `integrity-summary.py`'s
`classify()` defaults to `pass`, and `Environment replay: N ERRORS detected`
matched no pattern at all: **a failing deepest gate was reported as a passing
one.** Both are fixed; the general shape (an unrecognised verdict reads as
PASS) is still there for the other checks and is worth a sweep.

## Honest-Count Checks (Session 247)

Four new detectors target structural fraud patterns that the token-counting
`detect-vacuous.py` scanner cannot see. All run in parallel during
`make session` (steps 5k-5n), `make end` / `make superend` (Phase A
"Honesty audit" block), and by extension `make loop-start` / `make loop-end`.
Wall-clock cost: ~1-2 seconds.

| Check | Script | Report | What it catches | Standalone |
|-------|--------|--------|-----------------|------------|
| **Axiom-discharge** | `detect-axiom-discharge.py` | `.axiom-discharge-report.json` | Theorems whose body is `some_axiom args` (term-mode, `by exact`, `by apply`, or `by refine`). Session 247: 71 findings, 60 silent (not in .sorry-db). | `make axiom-discharge` |
| **Exfalso-vacuous** | `detect-exfalso-vacuous.py` | `.exfalso-vacuous-report.json` | Proofs opening with `exfalso`/`absurd` from an unsatisfiable hypothesis (False → anything). Session 247: 1 high-severity (`bit_implies_it`). | `make exfalso` |
| **Unused-hypothesis** | `detect-unused-hypothesis.py` | `.unused-hypothesis-report.json` | Theorems with cosmetic binders that never appear in conclusion, proof body, or any other binder's type. Session 247: 76 findings, 7 with 3+ unused. | `make unused-hyp` |
| **Proof-kind classifier** | `classify-proof-kind.py` | `.proof-kind-summary.json` | Joins the above + conditional-form + vacuous into a bucketed breakdown per `.sorry-db` entry: `genuine` / `specified` / `axiom_discharged` / `vacuous` / `warrant_empty` / `inhabitation_only` / `sorry_transitive`. The last is the 2026-09-07 addition and is read off the kernel census (`.axiom-closure-census.json`, `collectAxioms`) rather than from a source scan: a declaration whose transitive closure contains `sorryAx` is not proved, however clean its own body, which is precisely why the token-counting scanner had been bucketing eight of them as `genuine`. It is checked FIRST among the refinements, because warrant-empty and inhabitation-only describe a *complete* proof with a bad warrant or witness while this one is unfinished. **It fails open** — a missing or stale census silently returns every member to `genuine` — so regenerate the census (`make axiom-carriers`, ~6 s) before the classifier or the number is meaningless. The s247 run that established the split saw 653 genuine / 20 specified / 12 axiom_discharged / 1 vacuous of 686 "done"; live split: <!-- AUTO-STATE:counts:headline -->652 = 566 genuine + 21 specified + 65 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->. | `make proof-kind` (or `make honest` for markdown) | <!-- freshness-ok: the 653/686 figures are the s247 run that first split genuine from specified — a record of the finding, not a current claim; the live split sits beside them in an AUTO-STATE marker -->
| **Modesty audit** | `detect-modesty-drift.py` | `.modesty-audit-report.json` | The INVERSE direction: under-claiming staleness — retired axioms narrated as live, closed sorrys advertised as open, stale "axiom-discharged" capstone stories. Born from the 2026-06-10 all-papers audit (65 findings, all under-claims). Advisory standalone (not in `INTEGRITY_CHECKS`); `STRICT=1` gates; allowlist `.modesty-allowlist.json` (reason-required). | `make modesty-audit` |
| **Degenerate-witness** (s711) | `detect-degenerate-witness.py` | `.degenerate-witness-report.json` + `.refused-escapes.json` registry | Dual-mode: (a) advisory — OPEN sorries with degenerately-inhabitable conclusions (Nonempty-Σ, ∃-over-Type, stub-inhabitable); (b) DONE theorems whose proofs used degenerate witnesses (PEmpty/Empty.elim positive closures, witness-position constant lambdas, stub-structure heads, registry-refused escapes = CRITICAL). The class every prior detector missed (docs/WITNESS-DEPTH.md, s649 haagKastler finding). `degenerate-by-design` in-source acknowledgment suppresses. | `make degenerate-witness` (report) / `make degenerate-witness-gate` (gate; wire into CI only after the 8-site mode-b triage) |
| **Name-claim lint** (s711) | `lint-name-claim.py` | `.name-claim-report.json` | Name-vs-statement contradiction (the hb-428 m87 compiled-false-identifier class): POLARITY (positive-claim name, negative conclusion), NUMERIC-INTERVAL (exact-fraction recompute of `consistentWith (Set.Icc a b)` vs the same-file Measurement literal), DOC-CONTRADICTION (info). Advisory. | `make name-claim-lint` |
| **Trust factor** (s711) | `trust-factor.py` | `.trust-factors.json` (+ `.prev` diff) | Per-DECLARATION composite trust 0-100: multiplicative penalties (proof_kind base × closure-min-axiom-level × contagion × native_decide × detector findings) + bounded bonuses (Validation-anchored, stable). Every factor recorded — the score decomposes or it is itself an overclaim. | `make trust-factor` |

`make honesty` runs all four plus the classifier with human-readable output.
Every capstone theorem flagged as conditional-form has an honest `*_unconditional`
companion (session 247 established this pattern for all 20 flagged theorems).

## Plain-Language Gloss (PLG) Checks

Every generated artifact — session journals, heartbeats, live-feed proof
emissions, and node-inspect details — carries a Plain-Language Gloss: an
everyday-objects analogy + a self-rated **confidence 0-100** of how faithfully
the metaphor preserves the real structure (the *analogy's* fidelity, not the
proof's). The confidence number is the honesty valve that lets a 100%-coverage
hard gate coexist with Core Principle 5 ("never fabricate to clear a floor"):
the gate requires *an analogy + a rating*, never a *high* rating, and below 60 a
"breaks down where" clause is mandatory. Single source of truth for the rule:
`scripts/plg_lib.py` (`validate_plg`). Full protocol: `docs/PLAIN-LANGUAGE-PROTOCOL.md`.

| Surface | Gate (hard) | Advisory | Where it fires |
|---------|-------------|----------|----------------|
| Journals | `journal-quality.py --plg-gate` (section + valid gloss) | scored in coverage + `--diagnose` | close-out warns; `make plg-gate` blocks |
| Heartbeats | `heartbeat-lint.py --strict` (PLG from #400 on) | `--check` reports PLG-missing | close-out (#400+) |
| Emissions | `emission-compliance.py --plg-gate` (cognitive/result events) | `emission-schema.py` warns at emit; summary flag | close-out summary; `make plg-gate` |
| Node narratives | `narrative-audit.py --plg-gate` (analogy text) | `--plg-summary`; metaphor-SVG ramp | `make plg-gate` (post-backfill) |

`make plg-coverage` (wired into `INTEGRITY_CHECKS`) is the **advisory ramp**:
it reports analogy + confidence coverage across all surfaces and the confidence
distribution (`plg-confidence-metric.py`) without blocking, so `make integrity`
surfaces backfill progress. `make plg-gate` runs every hard gate at once (for CI
/ post-backfill). The per-node **metaphor SVG** coverage stays advisory until
backfill reaches 100%, then flips to hard (a metaphor SVG cannot be honestly
auto-generated, so it is hand-authored in Lean `/- PLAIN -/` blocks).
`plg-confidence-metric.py` writes `.plg-confidence.json` (mean + band histogram)
— a low mean is an honest signal that ideas are hard to analogize, not a failure.

## Truth Audit (Session 311)

Session 311 wired four truth-critical checks into `end-session.sh` that
previously lived only as standalone `make` targets. These run in parallel
right before the integrity gate, so they cannot be skipped:

| Check | Script | What it catches |
|-------|--------|-----------------|
| **Statement validation** | `validate-statements.py` | Vacuous / circular / false statements. CLAUDE.md: sessions 148-153 found a 12 % false-statement rate. Emits a `stuck` live-feed event on any `LIKELY_BUG` finding. |
| **Mathlib gaps** | `mathlib-gaps.py --summary` | Upstream Mathlib features blocking PhysProof sorrys. |
| **Glossary semantic** | `check-glossary-semantic.py` | Cross-surface link drift (link text slug ≠ href anchor). |
| **Doc freshness** | `check-doc-freshness.py` | Numeric staleness in `docs/*.md` versus current `.sorry-db` / proof counts. |

The Truth audit is non-blocking (reports counts, emits events) but its
output appears above the integrity-gate summary so regressions are visible
before the commit decision.

## Governance Closing (Session 311)

Three governance checks run in parallel after the Effort Protocol gate in
`end-session.sh`: `governance-state.py` (end-of-session snapshot),
`directive-audit.py` (did the session honour `DIRECTIVES.md`?),
`meta-review.py` (drift detection, self-gates on cadence). Emits `stuck`
on directive violations, `insight` on meta-review drift. See
`docs/AUTONOMOUS-GOVERNANCE.md` for the full framework.

## Structural Audits (Session 311, via Session 308-309 tooling)

Four deep-depth audits run in parallel in `superend-session.sh` Phase B
after the honesty audit: `audit-scripts.py` (script-inventory classifier),
`audit-state-paths.py` (dotfile-migration surface), `check-orphans.py`
(multi-source orphan detector), `export-module-import-graph.py` (Lean
topology snapshot). Non-fatal — surface-only.

## Briefing Self-Audit Plausibility Checks (Session 308)

`scripts/briefing-self-audit.py` historically caught **absence** (missing
files, stale timestamps, invalid JSON). Session 308 added four plausibility
checks that catch **wrongness** — data present but semantically off. Output
lands in the briefing's closing `Known blind spots` section.

| Check | Trigger | What it protects |
|-------|---------|------------------|
| **POLICY VIOLATION** | `.effort-summary.json` has a target with `class: "permanent"` AND `verdict: "RED"` | Guards against regressions in `_sorry_classify.py` or `effort-check.py` that would re-flag paper-§8 admissions as "keep trying" (directly contradicting project policy). |
| **LLM NARRATIVE DEGRADED** | `.llm-narrative.stats.json` shows ≥ 3 consecutive failures AND `.llm-narrative-cache/` has entries | Ensures stale-cache fallback is actually running (via the ⚠ banner path) rather than the briefing going silently blank. |
| **CARRYFORWARD RACE** | Most recent journal file mtime is newer than `.session-briefing.md` | Flags the classic parallel-job race where `extract-carryforward.py` ran before the latest journal finished writing. Carry-forward items added after compose time will not appear until the next briefing. |
| **REGIME MISSING** | `.sorry-db` present but `.regime.json` absent | Confirms `regime-detect.py` ran during compose. The autonomous loop's LAND gate depends on this file; its absence is a pre-flight fail. |

These checks run at the tail of the briefing render pipeline, so they see
final state (not intermediate). Add new plausibility checks by extending
the Python list in `briefing-self-audit.py`; the output is free-form
markdown so new findings just need to surface as `- **LABEL:** body`.

## Scan Deduplication

`make end` skips redundant read-only checks when no `.lean` files changed since `make session`:

1. `start-session.sh` touches `.session-scan-stamp` after Wave 1 completes
2. `end-session.sh` checks `find PhysProof/ -name '*.lean' -newer .session-scan-stamp`
3. If no changes found: vacuous, sig-drift, contagion, struct-fields, instance-sorry, tautology, vacuous-axiom, and nolint checks are skipped (~15s saved)
4. Sorry-scan and reference-scan ALWAYS run (they update databases)

`.session-scan-stamp` is ephemeral (gitignored).

## Detailed Script Descriptions

### Axiom Contagion (`axiom-contagion.py`)

A sorry in a **definition body** is dangerous: downstream code inherits a silent axiom dependency. This script:
1. Finds all sorry'd `def`/`instance`/`abbrev` declarations
2. Traces references (with cycle detection)
3. Builds transitive "poison graph"
4. Flags poisoned milestone theorems
5. Outputs `.contagion-db` (JSON)

Historical contagion chains (all resolved — illustrate the shape the scan looks for; run `make contagion` for live state):
- `sl2c_to_lorentz := sorry` → `PoincareCover.mul` → Wightman covariance (W6)
- `BosonNParticleSpace := sorry` → 13 downstream dependents in FockSpace
- `freeScalarField := sorry` → mass gap theorem and axiom verification

### Dependency Graph Validation (`validate-deps.py`)

Validates `blocked_by`/`blocks` relationships in `.sorry-db`:
- **Dangling refs** (with Levenshtein typo suggestions)
- **Circular deps** (DFS cycle detection)
- **Transitively blocked** sorrys marked "ready"
- **Asymmetric blocks** (auto-fixable with `--fix`)
- **Untracked def sorrys** (invisible cascade risk)

### Type Signature Drift (`signature-registry.py`)

Prevents weakening type signatures to make a sorry disappear. Detection patterns:
- `true_injection` (CRITICAL): `True` appeared where it wasn't
- `trivial_injection` (HIGH): `trivial` appeared in signature
- `exists_weakened` (HIGH): existential body significantly shortened
- `condition_removed` (MEDIUM): signature lost >50% of its length
- `forall_removed` (MEDIUM): universal quantifiers dropped

### @[csimp] / Compiler Trust Scan (`csimp-scan.sh`)

`@[csimp]` can **smuggle axioms into proofs** without `#print axioms` detecting them ([lean4#7463](https://github.com/leanprover/lean4/issues/7463)). Also checks `@[implemented_by]` and `@[extern]`. For the live escape-site census read `.kernel-trust-report.json` `stats.escapes_by_kind` (`make kernel-trust`) — deliberately no literal here: through s788 this line claimed "0 compiler-trust declarations but 165 `native_decide` uses" and **both halves were wrong**, and the four defensible ways to count (disclosure-aware escape sites, raw grep lines, per-declaration, per-module) do not agree with each other. Pick the one the report names, or cite none.

### #lint — All Env Linters (`run-lint.sh`)

**6 build-gated linters** (block compilation if unsuppressed errors):

| Linter | Source | What it catches | Suppressed |
|--------|--------|----------------|-----------|
| `vacuousDecl` | PhysProof Linter.lean | True conclusions, ∃ x True, True struct fields | 8 |
| `sorryInDef` | PhysProof Linter.lean | sorry in def/instance/abbrev bodies | 2 |
| `barePropField` | PhysProof Linter.lean | bare Prop structure fields | 0 |
| `impossibleInstance` | Batteries | instances with uninferrable arguments | 3 |
| `synTaut` | Batteries | syntactic tautologies (`a = a`) | 3 |
| `checkUnivs` | Batteries | bad `max u v` universe levels | 6 |

The `Suppressed` counts are a snapshot — run `make nolint-audit` for the live tally tracked in `.nolint-registry` (<!-- AUTO-STATE:nolint-entries -->19<!-- /AUTO-STATE:nolint-entries --> entries).

**13 informational linters** (don't block build): unusedArguments (~156), docBlame (~75), simpNF/simpVarHead/simpComm, dupNamespace, defLemma, unusedHavesSuffices, structureInType, checkType/nonClassInstance, deprecatedNoSince/tacticDocs.

### Noncomputable Audit (`noncomputable-audit.py`)

Three layers:
- **Layer 1 (Computation):** MUST have 0 noncomputable declarations
- **Layer 2 (Information Bridge):** SHOULD favor constructive definitions
- **Layer 3 (Physics):** Expected noncomputable (analysis on ℝ, ℂ, Hilbert spaces)

### Structure Field Audit (`structure-field-audit.py`)

Detects `True` placeholder fields invisible to sorry scanning. Severity: critical (smoothness), high (inequalities), medium (generic). Cross-references with `.sorry-db` for tainted-done count.

### Tautology Audit (`tautology-audit.py`)

Four detection patterns: `definitional_rfl`, `tautology`, `placeholder_dep`, `trivial_existence`. Cross-references with `.sorry-db` to flag false-done entries.

### Instance Sorry Audit (`instance-sorry-audit.py`)

Sorry'd typeclass instances propagate via silent resolution. Different from axiom-contagion (which tracks `def` values). Severity: critical (3+ sorry'd fields or fundamental typeclasses), high (1-2 fields).

### Manual Audit Dimensions

1. **Translation Problems** — Does formalization faithfully capture physics? Check against Reed & Simon, Streater & Wightman, Kobayashi-Nomizu.
2. **Simp Attribute Exhaustion** — Check for simp loops (LHS matches subterm of RHS).
3. **Typeclass Resolution Lag** — Trace with `set_option trace.Meta.synthInstance true`. Watch for `NormedAddCommGroup` + `LieRing` diamond.
4. **Hypothesis-type closure** (s815–s817) — `#axiom_carriers` answers *which
   declarations transitively use axiom A*. It does **not** answer *which would
   still use A after their proofs were repaired*, because that depends on the
   axiom closure of their **hypothesis types**. A `Prop`-valued definition used
   as a hypothesis binder injects its own closure into the type of every
   theorem quantifying over it, so no proof-level repair can remove it.

   *How to run it.* Enumerate `Prop`-valued defs, keep those matching
   `[({] h… : Name` somewhere in the tree, and take `#print axioms` of each.
   Measured s816–s817 over the complete population: **251 `Prop`-valued defs ·
   90 used as hypothesis binders · 88 clean** (12 depending on no axioms at
   all) · `PVMRepresents` carrying two REFUTED axioms · `GaugeEquivalent`
   carrying a disclosed Mathlib-debt placeholder. The three heaviest clean
   ones are pinned in `SpectralGeneralCaseAudit.lean` §14f.

   *Why it earned a row.* s815 planned a repair — re-routing four proofs off
   the axiom-carrying integral — and measurement showed it would have changed
   no closure at all, because the contamination arrives through
   `PVMRepresents` in the hypotheses. `prop-2026-08-12-009` is the migration
   that actually reaches it, and it is a predicate swap rather than a proof
   reroute.

   *Two instrument traps, both hit on the first run.* A namespace-stack
   reconstruction must tolerate `section`/`end` interleaving or it produces
   wrong qualified names; and `#print axioms` has **two** output shapes —
   `depends on axioms: [...]` and `does not depend on any axioms` — so a
   parser matching only the first is blind to every perfectly clean
   declaration and reports safety as missing data. (No script in the tree has
   this bug: every honesty instrument reads `collectAxioms` directly rather
   than parsing text. It is a hazard for ad-hoc probes only.)

   **This is deliberately a manual dimension, not a 23rd automated one** — the
   table's 22 rows must keep their exact alignment with
   `integrity-summary.py`'s `CHECKS`, the same treatment `name-exists-lint`
   received.

### `lint-name-existence.py` — fabrication lint (s738, standalone-only #13)

`make name-exists-lint` · report: `.name-existence-report.json` ·
allowlist: `.name-existence-allowlist.json` · self-test:
`make name-exists-selftest`

Asks the question the other detectors do not: **does the referent the prose
names exist?** The s738 all-papers audit found four shipped instances —
23 axiom names in the Yang-Mills §7 table attributed to
`PhysProof/Foundations/Pregeometry/RPI.lean`, a file that has never existed
at any commit; `sun_restEnergy_suffices_wholeEarth_quantum` listed in the
Aware Sun's anchor table as *genuine*; and two nonexistent Yang-Mills
identifiers. Each reached the live dashboard.

Why the existing detectors could not see it. `detect-modesty-drift.py`
scans `Papers/` but only for the *under*-claim direction (an axiom narrated
as live after retirement). `lint-name-claim.py` catches
name-vs-statement contradictions, but only inside Lean and never in
`Papers/`. `verify-paper-quotes.py` checks quotations against dated
sources. Fabrication is a distinct failure class from staleness, vacuity,
conditional form, axiom discharge, and a lying identifier — the referent
is simply absent.

Buckets: `fabricated-name` (identifier-shaped token absent from the whole
implementation) · `fabricated-path` (`.lean` path that does not exist and
never did, per `git log --all`) · `moved-path` (existed once — honest
staleness, advisory) · `planned` (planning vocabulary in the left context:
"a future X.lean module" is a plan, and the construction charter *requires*
naming unbuilt target files) · `advisory` (predraft / chapter-plan
scaffolding).

Four design constraints, each learned from a false negative during
ground-truth validation rather than from theory:

1. **Head, not tail, discriminates a dotted name.**
   `WilsonActionGaugeInvariant.placeholder` otherwise passes on the
   strength of `placeholder`, which occurs in dozens of real
   `*.placeholder` axioms.
2. **The universe is the whole implementation, not just Lean.** A
   Lean-only token set produced 759 false positives — JSON keys, Makefile
   variables, Python helpers. The question is language-agnostic.
3. **The prose surfaces are excluded from the universe** — otherwise a
   fabricated name certifies itself by appearing in the paper that invented
   it. This bites twice: the lint's own source (docstring + self-test
   fixtures) and `dashboard/src/assets/*-paper.js`, which are bundled
   copies of the prose.
4. **A named future file is a plan, not a claim.** Flagging it would
   punish the build-queue discipline of
   `docs/YANG-MILLS-CONSTRUCTION.md`.

`--self-test` replays the s738 fabrications plus a control set that must
*not* be flagged; run it after touching any filter. Stdlib only.

## Database Layer

| Database | Persistence | Written by | Purpose |
|----------|-------------|-----------|---------|
| `.audit-db` | Committed | `audit-scan.sh` | `@audit` tag findings with severity (case-normalized at parse time) |
| `.contagion-db` | Committed | `axiom-contagion.py` | Sorry'd def poison graph (source-level); summary includes `.kernel-sorry-db` transitive closure count |
| `.kernel-sorry-db` | Committed | `axiom-audit.sh` | Full kernel `sorryAx` transitive closure (all declarations depending on sorry) |
| `.sorry-db` | Committed | `sorry-scan.sh` | Master sorry registry |
| `.signature-registry` | Committed | `signature-registry.py` | Type signature snapshots |
| `.proof-metrics-db` | Committed | `proof-metrics.sh` | Proof term size/complexity (validated: skips write on extraction failure) |
| `.nolint-registry` | Committed | `nolint-audit.sh --snapshot` | Current @[nolint] suppressions |
| `.references-db` | Committed | `scan-references.py` | Parsed from Lean `/- REFERENCES -/` blocks |
| `.session-scan-stamp` | **Ephemeral** | `start-session.sh` | Dedup timestamp |

### Source-Embedded Metadata

Audit-relevant metadata lives directly in Lean source files:

- **`/- REFERENCES -/` blocks** — Academic citations enriched with DOIs, abstracts, citation counts (<!-- AUTO-STATE:reference-files -->310<!-- /AUTO-STATE:reference-files --> files). Enriched by `scripts/enrich-references.py` via scholarly APIs.
- **`/- NARRATIVE -/` blocks** — AI-generated module descriptions (<!-- AUTO-STATE:narrative-files -->396<!-- /AUTO-STATE:narrative-files --> files).
- **`/- @dashboard -/` blocks** — Node metadata (id, label, phase, difficulty, ref, url).

## Known Audit Findings

Run `make integrity` for the full suite. Prioritized actions in `docs/audit-archive/AUDIT-ACTIONS.md` (archived).

### Open Issues

These are point-in-time findings — run `make integrity` for live state.

**Axiom contagion:** 0 sorry'd defs, 0 downstream poisoned at last scan. The
former chains (`segalFieldFn`/`freeScalarField` → `free_scalar_has_mass_gap`,
the FockSpace cluster) resolved sessions 328-333; see Resolved Issues. Run
`make contagion` for live numbers.

**True placeholder fields:** restructured to opaque Prop + named placeholder
axiom (the `feedback_true_placeholder_fix_pattern` convention) — the former
`LieGroupRep.smooth`, `LieAlgValued{1,2}Form.smooth`, and
`PrefixFreeSet.kraft_inequality` `: True` fields are now visible in
`#print axioms`. Run `make struct-fields` / `make vacuous-axioms` for any live
bare-Prop findings.

**Tautological proofs:** `gluonRep_dim` (definitional rfl), `quantum_classical_without_LHV` (restates hypotheses)

**Instance sorry contagion:** 0 at last scan (the former FockSpace + GrandUnification clusters resolved).

**Vacuous axiomatizations:** 1 HIGH at last scan — `SheafOfSorriesAgenda` (3 bare-Prop fields), the In-Verse Elephant §5-§6 cohomological skeleton (intentional research direction; see `Foundations/Metatheory/SheafOfSorries.lean`). Run `make vacuous-axioms` for live state.

**False/deprecated statements:**
- `haltSimulation` → use `haltSimulation_of_halt`
- `brainfuck_simulates_register_machine` → use `brainfuck_simulates_register_machine_from_zero`
- `kraft_counting_lemma` → use `kraft_counting_restricted`
- `martin_lof_random_incompressible` backward direction: vacuously false
- `stepApprox_succ`: legacy, needs reformulation

### Resolved Issues (historical)

- **Session 051** — vacuous True attack: 11 declarations. Now prevented by `signature-registry.py`.
- **Session 133** — HorizontalPath.is_horizontal upgraded; Boson/Fermion instances fixed; JacobsonAxioms restructured.
- **Session 134** — ym_exponential_decay proved.
- **Session 143** — Full security audit: 22 fixes across dashboard, scripts, Lean, infrastructure.
- **Session 146** — Lint audit: build gate expanded 3→6 linters. 79 nolint suppressions tracked.
- **Session 151** — Dashboard apostrophe/esbuild blank-page bug. Added Layer 1.5 JS syntax gate.
- **Session 152** — esbuild comment-separator blank-page bug. Added `--use-gl=swiftshader` for Puppeteer.
- **Session 214** — Gemini cross-audit fixes: `.audit-db` tally bug (case-sensitive severity counting masked 1 critical + 2 high), `.proof-metrics-db` corruption (16 `?` entries pruned, guard added), `.contagion-db` now surfaces `.kernel-sorry-db` transitive closure (139 vs 33), `end-session.sh` guards `write_loop_state` against `?` SID.
- **Session 156** — Dashboard node inspect overhaul: kind badges, tags, statement_typechecks, missing_typeclasses, hover hints on all sections. Reference deduplication across 4 sources (SRC, links, REFERENCES, sorry-db) with DOI/arXiv/citation badges. Narratives migrated to `/- NARRATIVE -/` blocks. `.references-db` made ephemeral (later re-committed; it is git-tracked now — see the Database Layer table). Scan deduplication via `.session-scan-stamp`. Smoke test `/data` crash fixed. Removed ~580 lines dead code (renderDataView, /data tests).
