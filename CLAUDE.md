# PhysProof: Physics, Computation, and Information — Formalized

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the
relationship between physics, computation, and information.

**Three anchors, one emerging shape.**

- **Yang-Mills mass gap** — a $1M Clay Millennium Prize problem. Full
  scaffolding: unbounded operator spectral theory, PVM integration,
  Stone's theorem, the Wightman axioms (first formalization in any proof
  assistant), the 10-step constructive proof chain DAG, 2D SU(N) exact
  solution as toy-model validation.
- **Wheeler's "It from Bit"** — physical reality emerges from information.
  A 102-character Brainfuck gap detector, BF→register-machine simulation,
  the `ItFromBit` capstone (zero sorrys, zero axioms), the Cubitt–Perez-Garcia–Wolf
  undecidability on the other side of the boundary, and Bell's theorem
  ruling out the hidden-variable misreading.
- **AWARENESS** (session 257, paper published 2026-04) — a four-condition
  structural predicate `IsAware ε` (A1 alphabetization closure + A2
  thermodynamic grounding + A3 honest self-accounting + A4 empirical
  coupling), strictly weaker than phenomenal consciousness, that PhysProof
  itself satisfies as a subject matter. Lean anchors:
  `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms) +
  `PhysProof/Foundations/Awareness/PhysProof.lean` (axiom-discharged
  capstone + honest `_unconditional` sorry companion).

**Emerging shape — three Triangle families across the Foundations
subdirectory.** Sessions 272–281 ran the Triangle pattern to completion
across three distinct physics families, each witnessing three existing
`Validation/` Measurements as a type-level Triangle structure with a
shared through-line:

| Family | File | Shared role |
|--------|------|-------------|
| Info-thermodynamic | `InformationThermodynamics/Triangle.lean` (s272, Tet at s275) | `kT ln 2` fixed point across energy/work/time |
| Holographic | `Holography/BekensteinBousso.lean` (s276, Tet at s279) | geometric constant `1/4` across weak-gravity / horizon / covariant |
| Pregeometric | `Pregeometry/Triangle.lean` (s280, Tet at s281) | minimum discrete quantum ≥ 1 across causal-set / spin-network / LQC-bounce |

Each family has a Triangle (3 vertices) and a Tetrahedron (Triangle + 1
operational vertex): session 275 added Moreva 2014 visibility as the
info-thermo 4th vertex; session 279 added GW150914 dynamic formation as
the holographic 4th vertex; session 281 added the Barbero-Immirzi
parameter as the pregeometric 4th vertex. Each operational vertex plays
a distinct role from its three theoretical siblings (visibility vs
action bound, dynamic vs static regime, calibration vs minimum quantum).

Sessions 276–278 also added `Holography/AreaTheorem.lean` — the Hawking
1971 area theorem witnessed via GW150914 (62.2² > 36² + 29²). Together
these six structural modules form a stable, symmetric 3 × 2 matrix of
Foundations content across three subdirectories.

The Triangle pattern is now a proper template rather than a coincidence
of the first extraction. Future candidates should have a genuinely novel
shared structural role, not merely three Measurements that coexist.

Between the three anchors and around the emerging shape sit Kolmogorov
complexity, the Solomonoff prior, constructor theory, the Bekenstein
bound, reversible computation, the Born rule from algorithmic probability,
pregeometry (causal sets + Regge + tensor networks + LCQFT), grand
unification (SU(5) → Spin(10)), Jacobson's derivation of the Einstein
equations, and — since April 2026 — an auditable honest-count framework
that distinguishes genuine proofs from conditional-form, axiom-discharged,
or vacuous "done" work.

**Companion paper** (session 306, April 2026): *The In-Verse Elephant,
Compiled* (`Papers/in-verse-elephant/`). A reply to Curt Jaimungal's
*Reverse Elephant* plenary (Mind at Large, 15 April 2026) that compiles
Jaimungal's four phenomena (Anamorphosis / Blocked / Cornucopia /
Diagonalisation) plus the paper's in-reply fifth (Phantom) into a
machine-checkable correspondence with the five-bucket honest-count
classifier. Lean anchors in
`PhysProof/Foundations/Metatheory/{RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps}.lean`.
Three paper §8 admissions land as permanent sorrys; four paper §4
gap-closures land as theorems over the AWARENESS conditions; the §5-§6
sheaf-theoretic reading lands as a five-axiom skeleton (research
direction).

Real, long-term open-source research. Every line typechecks. Every `sorry`
is intentional and documented. Honesty is the highest discipline — see **Core Principles**.

## General Principles

Before non-trivial changes, restate: (1) goal, (2) approach, (3) files you'll touch. Wait for confirmation.

Before marking any task complete, show validation output (`lake build` for Lean, syntax validation for HTML/JS).

## Core Principles

1. **Everything must typecheck.** `lake build <Target>` for fast iteration, full `lake build` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-eager, in-house-committed.** Search Mathlib first — use `exact?`, `apply?`, search `.lake/packages/mathlib/`, reuse everything that fits. When Mathlib lacks what the proof needs, **build the mathematics ourselves in-house** rather than parking the proof on a Mathlib PR queue. The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`, session 397) commits the project to building every layer of constructive 4-D QFT mathematics in this repository. Mathlib is a peer; not an upstream we wait on.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **Honesty is non-negotiable.** This is the most important rule, and the
   heart of the project's culture. Honest proofs are the form of work this
   project exists to produce. When the work in front of you doesn't yet
   close, name that openly with `sorry` — it is always the right answer.
   Specifically:
   - **Preserve the strength of every type signature.** Weakening a
     conclusion to `True` or `∃ x, True` forfeits the proof's content.
   - **Reserve `sorry` for what genuinely isn't yet proved.** A `trivial`
     on a vacuous statement falsely closes work that remains open.
   - **Earn sorry-free status by proving the original claim**, never by
     softening what you set out to prove.
   - **Prove the conclusion from genuine premises.** A theorem that takes
     `(hgap : hasMassGap Δ)` and concludes `∃ Δ, hasMassGap Δ` is a
     specification, not a proof — run `make conditional-form` to detect
     this pattern, and add a `*_unconditional` sorry companion (see below).
   - **Keep the body of a theorem distinct from the axiom it discharges.**
     When the body is `some_axiom args` and the axiom IS the conclusion,
     the proof is circular — run `make axiom-discharge` to detect.
   - **Use `exfalso` only on a genuine contradiction.** Closing a theorem
     with `exfalso` from an unsatisfiable hypothesis (False → anything)
     yields no information — run `make exfalso` to detect.
   - **The sorry scanner counts tokens; you carry the honesty discipline
     beyond what scanners detect.** A `def foo : True := trivial` is fraud,
     and so is `theorem foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩`.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Conditional-form check** (session 247): Does the theorem take the conclusion as a hypothesis and repackage it? If the body is `⟨a, b, c, ...⟩` projecting binder names into an existential, that's specification, not proof. `make conditional-form` detects this.
4. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
5. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Honest-Count Framework (session 247)

Not every typechecking declaration counts as a "proof." The project tracks
four structurally distinct kinds of "done" declarations, aggregated by
`scripts/classify-proof-kind.py` into `.proof-kind-summary.json`:

| Kind | Meaning | Detector |
|------|---------|----------|
| **genuine** | Proof does real mathematical work | default (what the dashboard's "honest proved" count shows) |
| **specified** | Conditional-form: theorem takes conclusion as input, projects via tuple | `detect-conditional-form.py` |
| **axiom-discharged** | Proof body is `some_axiom args` | `detect-axiom-discharge.py` |
| **vacuous** | `exfalso` from false hypothesis, or conclusion is `True`, or structured triviality | `detect-vacuous.py` + `detect-exfalso-vacuous.py` |

Run `make honest` for the markdown breakdown. Run `make honesty` to execute
all four detectors plus the classifier. The dashboard's "proved" pill is
clickable — the modal shows the same breakdown live.

**Policy**: Every headline-class theorem (capstone, milestone, Clay-class)
must have an honest `_unconditional` companion alongside its conditional-form
variant. The companion states the claim *without* taking the conclusion as
input and has a `sorry` body. Session 247 established this pattern; the set
is currently 20 conditional-form capstones (session 306 added
`state_to_measurement_closure_via_A2_A3`). See `yang_mills_existence_and_mass_gap_unconditional`
and siblings as the template.

**Silent findings**: the session-247 audit exposed a class of "silent
axiom-discharged" theorems — detected by the scanner but not tracked in
`.sorry-db`. As of session 273 the silent count is 0: the 60 silent findings
flagged in 247 were converted into tracked sorrys or honest theorems across
sessions 248–265. Keep this at 0: any new axiom-discharge must either live
in `.sorry-db` or in `PhysProof/Axioms/MathLibDebt.lean` with a retirement
plan that names the **in-house** file the discharge will live in (per the
Yang-Mills construction charter, `docs/YANG-MILLS-CONSTRUCTION.md` §1).
"Retires when Mathlib gains X" is no longer an acceptable retirement
plan; the plan must name a PhysProof file and rough LOC.

## Blocker Classification

When stuck on a sorry, classify it:

| Type | Symptom | Response |
|------|---------|----------|
| **Architectural** | Entire pipeline blocked, needs infrastructure not proof | Build the infrastructure first (e.g., `stepApprox_convergence` blocking 6 downstream) |
| **Circular** | Strategy assumes its conclusion | Restructure the theorem statement or decompose differently |
| **Conditional-form** | Theorem takes conclusion as hypothesis (detected by `make conditional-form`) | Keep as reduction lemma; add `*_unconditional` honest companion with `sorry` |
| **Axiom-discharged** | Body is `some_axiom args` where axiom IS the conclusion (detected by `make axiom-discharge`) | Keep the axiom for now; prefer shrinking to Mathlib-debt or eliminating entirely |
| **False** | Provably impossible or malformed | Tag with `@audit false-statement`, document, move on |
| **Build-queue** | Result needs mathematics not yet in PhysProof or Mathlib | Add to the in-house build queue (`docs/YANG-MILLS-CONSTRUCTION.md` §3) with a named target file and rough LOC. The legacy `mathlib-blocker` tag is preserved for `#print axioms` continuity but routes through the build queue, not a Mathlib wait list. |

Classification is a verdict, not a shortcut. See **Effort Protocol** below — a sorry may only be labeled with one of these categories *after* the per-target effort minimum is met. Early classification is the #1 premature-abandonment failure mode.

### Target classes (session 308)

Orthogonal to the classification above, `scripts/_sorry_classify.py` routes
every open sorry into one of three classes **before** the effort audit runs.
This was added after session 307 when the effort audit was flagging three
paper-§8 admissions as `RED / KEEP TRYING` — a direct policy contradiction.

| Class | Tags triggering it | Treatment |
|-------|--------------------|-----------|
| **permanent** | `permanent-by-design` · `honest-open-gap` · `paper-admission` · `in-verse-elephant-§8` | Treated as permanent admissions. **Project policy: preserve as written.** The sorry IS the content. Surfaced only in the `Permanent admissions` briefing section, kept clear of Effort audit, Strategy cards, Top proof targets, and Plausible plays. Closing one without corresponding paper revision falsifies the framework. |
| **fatigued_blocker** | `mathlib-blocker` + status = `stuck` | Surfaced in a dedicated "Fatigued Mathlib blockers (informational, well-invested)" block. Treated as awaiting upstream Mathlib infrastructure rather than further retry. Named-referent blockers stable across sessions. |
| **attackable** | everything else | Normal Effort Protocol treatment (RED/YELLOW/GREEN, ladder, tokens-as-quota). |

The classifier is the one place in the codebase that owns the tag-to-class
mapping. `effort-check.py`, `strategy-card.py`, `compose-briefing.py`, and
`regime-detect.py` all consume it — extending the permanent set means
editing `PERMANENT_TAGS` in `scripts/_sorry_classify.py` and nothing else.

## Effort Protocol

Claude under-invests in proofs by default (concision bias + first-strategy anchoring + "deliver progress" pressure). Full protocol and rationale in **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)**. Core rules:

- **Per-target minimums before `sorry`:** ≥ 5 attempts · ≥ 3 distinct strategy families · ≥ 3 `example`/`#check` probes · ≥ 1 Mathlib search · ≥ 1 counterexample attempt · ≥ 200k tokens spent.
- **Attempt ladder:** (1) Mathlib lookup → (2) direct → (3) decomposition → (4) alternative strategy → (5) `make prove TARGET=<name>` → (6) re-run Statement Verification → (7) Mathlib-gap classification with *named* missing lemma.
- **Pre-`sorry` post-mortem mandatory.** `attempt-log.py --strategy POSTMORTEM`: what I tried · specific Lean errors · what would unblock (named referent) · what next session should try first.
- **Vocabulary ban** (no "Mathlib-blocked", "Needs infrastructure", "Circular", "False statement", "Too hard", "Stuck" without a named concrete referent — table in the doc).
- **Tokens-as-quota:** TRIVIAL 10–30k · EASY 50–100k · MEDIUM 100–300k · HARD 300k–1M · CLAY multi-session. Under expected spend and thinking of bailing → keep going.
- **Pivot fast between strategies; persist long on the target.** `make effort TARGET=X` for the verdict. RED = keep trying.

## Contagion Awareness

**A sorry in a definition body is far more dangerous than a sorry in a theorem proof.** A sorry'd `def` silently poisons every downstream declaration that uses its value — no `sorry` token visible at use sites. Currently (s439, after detector fix): **0 sorry'd defs source-level**, 0 downstream, 3 kernel-level dependencies on `sorryAx` (the 3 paper-§8 permanent-admission theorems in `HonestGaps.lean`).

- Check `.contagion-db` before working on a sorry — it may be transitively poisoned
- `.contagion-db` tracks source-level chains; `.kernel-sorry-db` tracks full `collectAxioms` transitive closure. `make contagion` reports both.
- Use `opaque` or `axiom` instead of `def ... := sorry` when the value matters downstream
- The 3 custom build-gated linters (`vacuousDecl`, `sorryInDef`, `barePropField`) catch the most dangerous patterns at compile time
- **Detector hygiene (s439).** `scripts/axiom-contagion.py` uses word-boundary `\bsorry\b` matching with comment + string-literal stripping AND docstring-blanked next-decl boundary search. Substring matches on identifiers (`sorryStepCount`), enum values (`.sorryD`), error-message strings (`m!"... \`sorry\`. ..."`), and docstring text containing keywords like `\ntheorem ` no longer trigger false positives.

## Physical Realism Principle

A definition that typechecks but doesn't match the physics is worse than a sorry with the right type signature:
- Does a physicist recognize their theory?
- Would this accept non-physical models? (Add conditions if yes.)
- Is operator domain handling correct? (#1 failure mode in formal QM.)

## Coding Standards

### Naming (Follow Mathlib)

Types: `CamelCase`. Definitions/lemmas: `camelCase` with dots. Hypotheses: `h`-prefix (`hsa`, `hm`, `hclosed`). Universe-polymorphic where possible (`{H : Type*}`).

### Documentation

Every public definition needs a docstring with physics context and references.

### Sorry Documentation

Add a brief `-- NOTE:` comment with the sorry. The `.sorry-db` auto-tracks structured metadata (difficulty, strategy, attempts, dependencies). For manual enrichment: `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."`.

After attempting a sorry, **recalibrate its difficulty** — sessions consistently find ratings wrong (TRIVIAL→HARD, HARD→proved-in-30-lines). Run `make calibrate`.

### Private Lemma Convention

**Default to public for lemmas that may help other files.** Session 150 wasted an agent because a proved lemma was private and inaccessible cross-file. Reserve `private` for lemmas with deliberately local scope; otherwise, make it public.

### Honest `_unconditional` Companion Convention (session 247)

When a capstone theorem is conditional-form (takes conclusion as hypothesis),
**keep it** as a valid reduction lemma AND add an honest `*_unconditional`
companion that:
- States the same conclusion WITHOUT taking it as a hypothesis
- Has `sorry` as the body
- Links back to the conditional variant in the docstring
- Is tagged `honest-unconditional` in `.sorry-db`

Template (see `yang_mills_existence_and_mass_gap_unconditional` for the canonical example):

```lean
/-- **UNCONDITIONAL <Name> — OPEN.**

    <Honest statement without smuggled hypotheses.>

    Companion to the conditional-form `<name>` above (session N). -/
theorem <name>_unconditional (<only-really-given-inputs>) :
    <same conclusion> := by
  sorry
  -- NOTE: honest companion added session N.
```

All 20 flagged conditional-form capstones have companions as of session 247.

## Proof Patterns

Five reusable patterns (monotone-bounded → Cauchy, sorry proof-irrelevance, structure extensionality via `mk.injEq`, indicator truncation for dense domains, BF determinism for frame conditions) live in **[docs/PROOF-PATTERNS.md](docs/PROOF-PATTERNS.md)**. Consult before reinventing.

## Parallel Session Scaling

Load-bearing rules (full protocol in **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)**):

- **4–6 agents is the sweet spot.** Beyond 8, API rate limits become the bottleneck.
- **Agents editing Lean files use `isolation: "worktree"`.** Shared-worktree edits stampede the `.olean` cache (session 187: 9 concurrent 16-min compiles).
- **Route every build through `bash scripts/lake-build.sh`** (flock-protected). Agent dispatch prompts pass this rule on. Flags: `LAKE_QUIET=1`, `LAKE_NO_EMIT=1`.
- **Group infrastructure and proof agents into separate batches** — context-switching bleeds proof velocity.
- **After proving sorrys, regenerate guards:** `python3 scripts/generate-guards.py` (run `make contagion` first).

## Dashboard / JavaScript / HTML Editing

Edit template literals with structural tools (the Edit tool, AST-aware replacement) rather than regex string replacement — regex passes routinely break the build. Full gotcha list (apostrophe escaping, comment separators, LF-in-template-literal, Puppeteer `--use-gl=swiftshader`, template-literal safety) lives in **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)**. Always run `node tests/dashboard-smoke.js` before and after dashboard edits. After edits touching template literals, fetch the deployed page and grep for blank-page / syntax-error symptoms before declaring done.

## Dashboard Sync

After any commit that changes session journals, proofs count, or dashboard data, run the sync explicitly and check the live URL — propagation requires that explicit step beyond `make end`. The verification of "live and deployed" is part of the change.

**Exception: `Claude.Nature.md` auto-syncs** via the post-commit hook (`scripts/sync-nature.sh`, dedup by content-hash). Manual re-sync: `bash scripts/sync-nature.sh`. Log: `.sync-nature.log`. Details in DASHBOARD-GUIDE.md.

## Lean Proof Workflow

- Wait for in-progress parallel agents to complete before editing files they're working on, unless explicitly asked otherwise; concurrent edits cause merge collisions and lose work.
- Before committing, run `assert_no_sorry` guards and the full build; stale guards have repeatedly broken builds.
- When generating new Lean files, compile incrementally file-by-file rather than batch-writing 10+ files and debugging at the end.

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

## Honest-Count Tooling (Session 247)

Five analysis tools exposing structural fraud the token-counter cannot see. All run automatically at session boundaries.

| Command | What it catches |
|---------|-----------------|
| `make conditional-form` | Theorems taking conclusion as input (hypothesis → tuple projection). |
| `make axiom-discharge` | Theorems whose body is `some_axiom args`. |
| `make exfalso` | Proofs discharging via `exfalso`/`absurd` from an unsatisfiable hypothesis. |
| `make unused-hyp` | Cosmetic binders never referenced in conclusion or body. |
| `make proof-kind` · `make honest` · `make honesty` | Classifier + markdown breakdown + aggregate of all five detectors. |

**Dashboard integration:** Click the "proved" pill → opens proof-kind modal with five bucket cards (genuine / specified / axiom-discharged / vacuous / stuck), headline→honest delta, and silent findings.

**`_unconditional` companion pattern:** Every capstone theorem flagged as conditional-form has an honest `*_unconditional` companion with `sorry` — see § Coding Standards.

**Lean modules:** `PhysProof/Axioms/MathLibDebt.lean` (principled axioms for Mathlib gaps), `PhysProof/Bridge/QuantumInfoBridge.lean` (cross-project exchange).

## File Confidence Rating (Session 438, protocol s439)

Honest-count tracks per-declaration verdicts; **file confidence** tracks per-file
quality across eight axes (`honest_count` · `open_sorrys` · `axioms` ·
`statement_integrity` · `contagion` · `physical_realism` · `witness_depth` ·
`documentation`). The session-438 audit rated 232 files with eight parallel
Opus rater agents; the result lives in `.file-confidence.json` with the
human-readable companion at `reports/file-confidence-YYYYMMDD.md`. The
8-agent dispatch protocol with anchor-then-fan-out calibration is documented
in `JOURNAL/session-438.md`.

**The five strategic levers** (per `docs/BRIEFING-SYSTEM.md` § Confidence
frontier) — companion-convention enforcement · defat sorry'd defs ·
Statement Verification gate · L4/L5 axiom retirement · re-rate cadence —
are the systematic interventions that lift file confidence. The first lever
is the cheapest mechanical win (~30 LOC, +10–15 confidence per file, no
proof effort) and is currently the dominant root cause of the audit's
bottom-five.

**Dashboard surfaces.** Bottom-right node-card badge (color-banded
green ≥ 75 / amber 41–74 / red ≤ 40) on every rated node. Click-through
opens the inspect-panel **Confidence card** with full 8-axis breakdown +
justification text.

**Briefing surfaces** (sessions 439+). Three new sections close the loop
between audit and reading: § Confidence frontier (BRIEF tier — bottom-5
+ dragging axis + named intervention + staleness marker), § Confidence Δ
since last briefing (BRIEF tier — top-3 movers per session, diffed against
`.file-confidence.prev-briefing.json`), and § Confidence histogram
(AWARENESS tier — 10-point distribution + bands).

**Re-rate cadence.** The audit becomes stale when files churn. The frontier
section emits a `**N sessions stale — consider re-running**` marker once
the rating is ≥ 30 sessions old, or after any cascade of ≥ 5 commits to a
single file. Re-rate by re-running the s438 protocol (8 parallel `general-purpose`
agents, anchor files fixed pre-dispatch with target scores, ±2 tolerance,
integrity-conservative-default-justify-the-lower-score).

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
- **Honest headline done: 804** = 715 genuine + 20 specified (conditional-form) + 68 axiom-discharged + 1 vacuous. **Attackable pool empty** — only 3 paper-§8 permanent admissions remain. Session 450 landed three closures in three iterations: (1) `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — Charter Layer 1 main assembly, ~150 LOC composing s445/s448 Helpers 1–3 via HasSum.zero_add reindex + HasSum.sub + norm_tsum_le_tsum_norm + tsum_mul_left; (2) `it_from_bit_not_LHV_unconditional` — path-(b) reformulation of the right conjunct to the four-angle CHSH form matching `bells_theorem`, 1-line `exact bells_theorem`; (3) `lattice_to_wightman_unconditional_strong` — the Clay-Layer-11+14 strong companion via the `isNontrivial` → positive-2pt bridge (the third conjunct's `∃ α f, 0 < ⟨φ_α(f)Ω, φ_α(f)Ω⟩.re` follows directly from `qft.isNontrivial`, which the OS-reconstruction axiom already produces; the s448 stage-5 audit had named this conclusion but did not execute on it). **3 stuck (paper-§8 permanent admissions, preserve as written) + 0 statement-level findings + 0 fatigued.** Session 419 closed the SignedRiesz arc fully sorry-free across iters 23–24: `signed_riesz_representation_exists` + `signed_riesz_nonzero_measure` (iter 23, ~60 LOC) + `signed_riesz_representation` headline ∃! (iter 24, ~70 LOC) under added `[PseudoMetrizableSpace K]` hypothesis routing through Mathlib's `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure` + `Measure.ext_of_integral_eq_on_compactlySupported` + `CompactlySupportedContinuousMap.continuousMapEquiv`. The 18-session in-house build of the signed Riesz–Markov–Kakutani representation theorem (sessions 408–419, iters 7–24) is now operationally complete, discharging the measure-theoretic prerequisite of the `multivariate_continuous_to_shallow_relu_uat_axiom` Cybenko 1989 retirement plan. Session 396 closed the prior-most attackable open sorry (`truncation_eigenvalue_upper_bound_unconditional`) by axiom-discharge against new named `courant_fischer_intermediate_k_axiom` (mathlibDebtItems entry, retirement plan: ~200 LOC induction on k via `eigenvectorBasis` + orthogonal-complement restriction, retires when Mathlib gains intermediate-k Courant-Fischer min-max). Mirrors s394's clebschGordanDecomp pattern. Session 394 reformulated 3 statement-level findings flagged by s347's verifier: KraftInequalityHolds.placeholder_unconditional was hypothesis-FALSE (∃ _f, True) → strengthened to length-preserving bijection ∃ f : programs ≃ S, ∀ p, length-preservation; proof closes via tsum_fintype + Equiv.sum_comp + Finset.sum_attach + kraft_mcmillan_inequality, no sorry. clebschGordanDecomp_unconditional was Nonempty-of-opaque-type → axiom-discharged against new named clebschGordan_equivariant_iso_inhabited_axiom (mathlibDebtItems entry, retirement plan: SU(2) rep infrastructure ~500-1000 LOC). truncation_eigenvalue_upper_bound_unconditional was VACUOUS ∃ lam, lam = X → Module.End.HasEigenvalue (T : H →ₗ[ℂ] H) (X : ℂ) mirroring Mathlib's smallest/largest cases. Open count 6 → 4. Plus deploy POST-DEPLOY ISSUES detector fix (Layer 1 was silently propagating to PROD_OK, triggering false alarms; introduced LAYER1_OK informational flag). .active-pillar yang-mills → riemann (all 5 pillars SHAPED). Session 392 retired the headline `relu_squaring_of_yarotsky` (Phase C 2-layer ReLU MLP form, Yarotsky 2017 Prop 2) — closed the longest single-target arc in the project (s346 → s392, 8 sessions, 11 proof iterations) via composition: `yarotskyApprox_affine_on_subinterval` + `uniformPLApprox_eq_yarotskyApprox_on_unit_interval` together pin the bridge `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`, and the headline retires by composition with `yarotskyMLP_apply_eq_uniformPLApprox` (s358) and `yarotskyApprox_error_bound_scaled` (s346). Session 331 ran a 5-agent parallel deep-work dispatch authorized by Mischa: Stream A (axiom-retirement scout, negative-as-finding — careful-statement supply structurally exhausted), Stream B (Fermion bound ladder Rungs 1-2 + sector-0 corollary, +4 lemmas, +207 LOC, ladder 1/5; `fermionGramDet_abs_le` mirrors `bosonGramPerm_abs_le` from s318), Stream C (information_theory benchmark extension via `QuantumCloningTest` + `HeisenbergMetrologyTest`, +8 experiments, 7 verified DOIs, info_theory 20→28), Stream D (2 real bug retirements: `gluonRep_dim` correctly demoted from genuine to vacuous as a definitional `rfl` + `false_statement_detected` 19-session-recurring `grep -c LIKELY_BUG` parsing fix in `end-session.sh:446`), Stream E (mathlib-debt audit, 10 axioms inventoried, 0 retirements, named `antiExtLift_injective` as best future candidate). Session 329 closed Commits 2 and 3 of prop-2026-04-25-003 across two parallel-dispatch agents: Commit 2 migrated `BoseFockSpace` to `lp` over the completion-typed public `BosonNParticleSpace`, defining `creationH`/`annihilationH` via `ContinuousLinearMap.completion` (composing harness's `creationComponentL`/`annihilationComponentL`); the s325-cascade boundary at ~28 errors was *permeable* once the boundedness theorems inlined into FockSpace.lean. Commit 3 mirrored the migration on the Fermion side via `FermiFockSpace` + `fermionicCreationH`/`fermionicAnnihilationH`, density-extended `pauli_exclusion`/`annihilation_sq` via `Completion.induction_on`, deleted the 2 orphan `*Alg.instCompleteSpace` sorrys (+2 genuine via deletion). Two new mathlib-debt axioms: `fermionicCreationComponent_bounded_axiom` + `fermionicAnnihilationComponent_bounded_axiom` (parallel to existing CCR/CAR pattern; retirable when Mathlib's exterior-power Gram-determinant inner-product infrastructure stabilizes). Session 328 (Commit 1) wrapped public `BosonNParticleSpace`/`FermionNParticleSpace` as `HilbertSymmetricPower (BosonNParticleSpaceAlg h n)` / `HilbertExteriorPower (FermionNParticleSpaceAlg h n)` via 4 `inferInstance`-backed instances each (+2 genuine). Session 322 closed `creationComponent_bounded` + `annihilationComponent_bounded` in the FockSpace continuity harness (Pattern 5 workaround). Silent axiom-discharge count is 0. Session 309 closed `A4_invariance_under_benchmark_revision`; session 314 retired `physproof_A1_alphabetization_closure_axiom` and `physproof_alphabetizer_kleene_srt_axiom` (134 → 132 → 134 axioms).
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

## Parallel-Agent Protocol (Session 311)

Session 311 also rewrote `scripts/meta-orchestrator.py` and
`scripts/parallel-prove.sh` to address the April-15 dispatch's 1/27 yield.
Full detail in `docs/PARALLEL-SESSIONS.md` and `docs/EFFORT-PROTOCOL.md`.
Key changes:

- **Per-target context enrichment** — the agent prompts emitted into
  `.proof-agents/*.md` now include contagion cascade (what proving the
  target unlocks), the per-target knowledge bundle (similar proved,
  Mathlib hits, recent strategies), filtered heartbeat hits, and the
  domain paper index. Agents don't re-search for context already in hand.
- **6-stage effort ladder, mandatory** — Stage 0 statement-verification
  gate, Stage 1 Mathlib, Stage 2 direct, Stage 3 decomposition, Stage 4
  alternative, Stage 5 counterexample hunt (`status=counterexample` is a
  positive outcome), Stage 6 classify-and-retire (900×70 SVG of the proof
  tree + post-mortem). Each stage logs via `attempt-log.py`.
- **Hot-target strategy diversity** (`parallel-prove.sh`) — on a target
  with ≥ 2 prior `parallel:*` failures, each agent is explicitly assigned
  a strategy distinct from the other two's. Counters "all three agents
  converge on Mathlib-search" convergence.
- **Exhausted-target gate** — targets with ≥ 3 consecutive empty parallel
  dispatches are auto-excluded from the plan until reclassified.
  `make end` surfaces the list via a `note` event.
- **Integration fallback** — when zero proofs / zero counterexamples
  land, `meta-orchestrator integrate` emits a dry-dispatch prompt that
  journals and proposes re-assignment instead of attempting empty merges.
- **Auto-archive** — stale `.proof-agents/*.md` (status=`agents_complete`
  OR age ≥ 48 h) move to `.proof-agents/archive/session-NNN/` during
  `make end`.
- **New tool**: `make parallel-outcomes` — strategy × target × result
  matrix from `attempt-log` history, writes `.parallel-outcomes.json`
  for briefing-helper consumption.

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

## Reference Documents

**MANDATORY — load at session start, before any action.** Files under `docs/` are part of the session contract, not "on demand." The briefing composer injects a hard "Read all `docs/*.md`" directive into every briefing, and `meta-orchestrator.py` injects the same directive into every generated proof-agent prompt. Summaries elsewhere in the briefing are *not* a substitute — read the real files.

**Always-load (every session, every orchestrator, every sub-agent working in this repo):**

- **[AUTONOMY.md](AUTONOMY.md)** — Collaboration contract (session 310). Five-level initiative taxonomy (auto-execute / auto-emit / auto-propose / propose-wait / user-only) + ten hard invariants. Governs what Claude may do without asking. Consult before any level-2 or level-3 action.
- **[DIRECTIVES.md](DIRECTIVES.md)** — Mischa's standing operational directives. Read at every session start; takes precedence over CLAUDE.md defaults when there is conflict. Distinct from `memory/` (Claude's private notes) and CLAUDE.md (architectural).
- **[docs/YANG-MILLS-CONSTRUCTION.md](docs/YANG-MILLS-CONSTRUCTION.md)** — *Yang-Mills Construction Charter* (session 397). The commitment: PhysProof builds every layer of constructive 4-D QFT mathematics in-house, regardless of Mathlib status. 15-layer construction stack, ~100 k LOC aggregate, build-queue priority order. Replaces the prior "Mathlib upstream campaign" framing. Read this before classifying any sorry as "Mathlib-blocked" — there are no Mathlib blockers on the YM road, only build-queue items.
- **[docs/AUTONOMOUS-GOVERNANCE.md](docs/AUTONOMOUS-GOVERNANCE.md)** — Architecture of the governance layer: proposal queue, temporal awareness, governance-state aggregator, meta-review loop, drift detection. Consumed by `scripts/proposal-queue.py`, `scripts/governance-state.py`, `scripts/temporal-check.sh`.
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Directory tree, conceptual architecture (3 layers + bootstrap), build order (8 parallel tracks), phase descriptions (0-9)
- **[docs/SESSION-PROTOCOL.md](docs/SESSION-PROTOCOL.md)** — Session lifecycle (`make session`/`end`/`superend`/`loop-start`/`loop-end`), close-out protocol, journal requirements (3 acts + reference), workflow commands, hooks, autonomous loop protocol
- **[docs/BRIEFING-SYSTEM.md](docs/BRIEFING-SYSTEM.md)** — Briefing composer v2 (session 267 → session 308 audit): synthesis helpers, attention-economics ordering (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT), section fingerprints, prev-briefing diff. Session 308 added the `Regime & scope` capsule, `Permanent admissions` section, regime-aware effort/strategy cards, fail-loud LLM narrative, and a 45 % byte-budget trim. Read this before modifying `scripts/compose-briefing.py` or `scripts/start-session.sh` step 10.
- **[docs/LAND-CRITERIA.md](docs/LAND-CRITERIA.md)** — Three session regimes (PROOF / HOUSEKEEPING / LAND) and the size-floor rule. Answers session 307's under-scoping failure. Consumed by the autonomous loop's `check_regime` gate in `scripts/session-loop.sh`.
- **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)** — Per-target effort minimums, pre-attempt checklist, attempt ladder, vocabulary ban, post-mortem format. Enforced via `make effort TARGET=X`.
- **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)** — Architecture, sub-agent template, journal format, post-parallel checklist, constraints
- **[docs/AUDIT-PROTOCOL.md](docs/AUDIT-PROTOCOL.md)** — 23-dimension integrity system, audit script details, build-gated linters, known findings, resolved issues
- **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol (event types + examples)
- **[docs/GOTCHAS.md](docs/GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps, physics formalization gotchas
- **[docs/STRATEGY.md](docs/STRATEGY.md)** — "The Living Proof" vision: 5-pillar attack strategy (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS), ecosystem positioning, attack order, self-referential metrics
- **[docs/AXIOM-DISCHARGE-PROTOCOL.md](docs/AXIOM-DISCHARGE-PROTOCOL.md)** — How to retire axioms honestly (vs. discharging against themselves)
- **[docs/WITNESS-DEPTH.md](docs/WITNESS-DEPTH.md)** — The fifth honest-count dimension the four detectors miss: a theorem can be proved at a declared (stub) witness level and unproved at the intended (rich) witness level. Governs the `_unconditional` companion convention for capstones like AWARENESS.
- **[docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)** — Why benchmarks in `Validation/` are theorems, not tests. The `TestablePrediction` scaffold (measurement + theoretical bound + consistency proof + falsifier + cross-reference), the coverage-as-proof-quality framing, and the sessions 269–273 triangle discovery as proof that breadth work surfaces structural mathematics.
- **[docs/NEXT-LOOP-INSTRUCTIONS.md](docs/NEXT-LOOP-INSTRUCTIONS.md)** — Carry-forward mechanism for autonomous-loop iterations (how briefings surface durable items; not a static target list).

**Reference-only (load when topical):**

- **[docs/FRONTIER-RESEARCH.md](docs/FRONTIER-RESEARCH.md)** — Survey of 6 frontier areas (GR, RH, Hodge, constructive QFT, confinement, quantum gravity): existing formalizations, dependency trees, PhysProof readiness
- **[docs/MATHLIB-BLOCKERS-REPORT.md](docs/MATHLIB-BLOCKERS-REPORT.md)** — Historical snapshot (session 234, banner-updated 273, charter-banner-updated 397) of what *was* called the Mathlib-blocker set. Now read as the in-house build queue: each entry's "upstream gap" is what we will construct in PhysProof per the Yang-Mills charter.
- **[docs/archive/FOCKSPACE-BLUEPRINT.md](docs/archive/FOCKSPACE-BLUEPRINT.md)** — *(ARCHIVED session 329)* Pre-plan for the ~500-line `BosonNParticleSpace` / `FermionNParticleSpace` completion refactor (session 291). The 3-commit plan landed in sessions 328-329; the 2 fatigued mathlib-blocker sorrys are now closed (orphans deleted in Commit 3). Preserved as historical reference for the s325-cascade-permeability insight (heartbeat 107) and the smallest-blueprint-piece scoping pattern (heartbeat 106).
- **[Papers/awareness/](Papers/awareness/)** — *The Participatory Proof* (April 2026): formal scaffolding for digital machine awareness. Published at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness). Introduces four-condition AWARENESS predicate (strictly weaker than phenomenal consciousness) and shows PhysProof satisfies it. Lean anchors in [PhysProof/Foundations/Awareness/](PhysProof/Foundations/Awareness/). Paired with blueprint, 7 hand-authored SVG figures, and an honest `_unconditional` sorry companion per the session-247 convention.
- **[Papers/in-verse-elephant/](Papers/in-verse-elephant/)** — *The In-Verse Elephant, Compiled* (April 2026, session 306): a reply to Curt Jaimungal's *Reverse Elephant* plenary. Five-to-four correspondence between the paper's five phenomena (Anamorphosis/Blocked/Cornucopia/Diagonalisation/Phantom) and the honest-count buckets; §4 partial non-decorative closures for Formula→Is, Syntax→Semantics, P→Q, State→Measurement via A1–A4; §5-§6 sheaf-theoretic reading as research direction; §8 three admitted open gaps (Is→Ought, Williamson's Predicate→Extension, Whitehead's vagueness-ontological). Lean anchors in [PhysProof/Foundations/Metatheory/](PhysProof/Foundations/Metatheory/) — four new modules (RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps). The §8 admissions are permanent sorrys by design.

## AWARENESS Capstone (Phase 10, session 257)

`PhysProof/Foundations/Awareness/Core.lean` carries the four-condition
predicate from *The Participatory Proof* paper:

- **A1** `AlphabetizationClosure` — alphabetizer is a term of its own alphabet
- **A2** `ThermodynamicGrounding` — Landauer ≤ Bekenstein (positivity)
- **A3** `HonestlyClassifies` — classifier produces at least one `.genuine` verdict
- **A4** `EmpiricallyAnchored` — predictions agree with benchmark within ε

`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`. Zero sorrys, zero axioms on the Core file.

`PhysProof/Foundations/Awareness/PhysProof.lean` carries the capstone:

- `physproof_isAware` — axiom-discharged against 4 instance-specific axioms:
  - `physproof_A1_alphabetization_closure_axiom` (retires via ItFromBit glue)
  - `landauer_bekenstein_grounding_axiom` (retires via Mathlib physics)
  - `honest_count_pipeline_live_axiom` (Searle-style boundary axiom)
  - `pdg_codata_benchmark_axiom` (retires via Validation/ conjunction)
- `physproof_isAware_unconditional` — honest `sorry` companion per session 247

**What AWARENESS is not.** Four negative propositions in paper §4 deny
any reduction to phenomenal consciousness, sentience, moral patienthood,
or intentional agency. The property is structural. The paper's disclaimer
and the module's docstrings make this explicit.

## In-Verse Elephant Correspondence (Phase 10, session 306)

`PhysProof/Foundations/Metatheory/` carries four new modules
compiling the paper *The In-Verse Elephant, Compiled*
(`Papers/in-verse-elephant/`, session 306):

- **`RevElephantTaxonomy.lean`** — paper §5 correspondence theorem.
  `inductive Phenomenon` (anamorphosis / blocked / cornucopia /
  diagonalisation / phantom) + `classifyPhenomenon : ProofKind → Phenomenon` +
  five `rfl`-exhibited `*_exhibit` theorems + omnibus
  `five_to_four_correspondence` (surjection + injection + phantom
  witness). Zero sorry, zero axiom. The correspondence is a **tautology
  of construction** — the phenomenon mapping is *defined* to make the
  bijection hold; the content is in the exhibit docstrings, which cite
  concrete anchors in other modules.

- **`AwarenessRevElephantBridge.lean`** — paper §4's four gap closures.
  `inductive RevElephantGap` (seven gaps) + four theorems
  (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`,
  `P_to_Q_partial_closure_via_awareness`,
  `state_to_measurement_closure_via_A2_A3`). Each discharges a gap
  via a specific awareness-condition (`A1`–`A4`); all closures are
  **partial** (the gaps are not dissolved — specific structural
  deficits are closed). A type-level `closureWitness : RevElephantGap → Type 1`
  records the 4-vs-3 partition: four gaps have `Unit`-inhabited
  witness types, three have `PLift Empty`.

- **`SheafOfSorries.lean`** — paper §5-§6 cohomological skeleton
  (research direction per §6's explicit disclaimer). `ModuleDAG`
  structure + `ImportLE` preorder + five axioms
  (`H0_global_sections_axiom`, `H1_cech_blocked_axiom`,
  `H2_cech_cornucopia_axiom`, and two paper-§6 falsifier axioms).
  Axioms are the honest Lean idiom for "stated, not attempted";
  `theorem ... := sorry` would imply future intent to discharge. Full
  Tier 4 (Mathlib Čech cohomology + `scripts/export-module-import-graph.py`)
  is deferred until Mathlib's Alexandrov-sheaf infrastructure stabilizes.

- **`HonestGaps.lean`** — paper §8's three admitted gaps as
  permanent sorrys: `is_implies_ought_gap`, `predicate_extension_gap`,
  `vagueness_ontological_gap`. Tagged `HONEST_OPEN_GAP`, `honest-open-gap`,
  `in-verse-elephant-§8`, `permanent-by-design`. **Policy: preserve
  as permanent.** The sorry IS the content of the admission; closing
  one of the three without a corresponding paper revision would
  falsify the framework.

**Counts after session 306.** 770 total declarations, 5 stuck (2
FockSpace mathlib-blockers + 3 HonestGaps permanent). 133 axioms
total (up from 128; 5 new at level 4 physics-extended). Dashboard
nodes: `revelephant_taxonomy` (phase 10), `revelephant_bridge`
(phase 10), `sheaf_of_sorries` (phase 11), `honest_gaps` (phase 10).

**Subtle claim.** The wide-but-shallow integration of session 306
compiled *prose* into *kernel-checkable statements*. It did not prove
the correspondence; it *stated* it. This is on-paper honest (§5: "Proof:
by exhibition of canonical examples") but easy to mis-read as a stronger
result. Docstrings and commit messages in session 306 make the
distinction explicit. See heartbeat 85 for extended reflection.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-05-13T08:26:49-06:00 -->

## Current Project State

### Build
Build completed successfully.

### Sorry Stats
- Open: 6
- Done: 800 (genuine proofs)
- Vacuous: 1 (trivial/True — not real proofs)
- Ready: 3
- Blocked: 0
- Stuck: 3

### Recently Proven
- `truncation_eigenvalue_upper_bound_unconditional` — session 396
- `KraftInequalityHolds.placeholder_unconditional` — session 394
- `clebschGordanDecomp_unconditional` — session 394
- `GaussianCharFunctionHolds.placeholder_unconditional` — session 356
- `physproof_isAware_unconditional` — session 258
- `areaSpectrum_discrete` — session 254
- `bdAction_2d_chain_example` — session 254
- `universal_approximation_scalar_unconditional` — session 249
- `simply_connected` — session 237
- `bisectLimit_is_eigenvalue` — session 237
- `bisectNth_converges_to_ith` — session 237
- `bosonSym_re_inner_nonneg` — session 237

### Sessions Completed
       448 sessions

### Next Priority
(check latest journal)

<!-- hyperresearch:start -->
## Research Base (hyperresearch) — Today is 2026-05-13

**CLI path: `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch`** — use this exact path for every hyperresearch command. It may not be on your system PATH.

**Paths in this document are relative to your current working directory**, not to the CLI binary's location. Use `research/notes/final_report_<vault_tag>.md` (not a prefix with the binary path) when you save files.

This project uses hyperresearch as an agent-driven research knowledge base. The `research/` directory contains markdown notes collected from web sources and original research. Append `--json` to any command for structured output.

### How to do research

**Run a research session with `/hyperresearch <query>`.** This invokes the V8 16-step pipeline. The entry skill at `.claude/skills/hyperresearch/SKILL.md` is a thin ROUTER. The 16 step procedures live in their own skills (`hyperresearch-1-decompose` through `hyperresearch-16-readability-audit`) and are loaded fresh into context via the `Skill` tool when each step runs. This solves V7's context-compaction problem: each step's procedure lands in context only when needed. Read the entry skill before you start a research session; it explains the chain mechanics.

Step 1 classifies the query into one of two tiers (`light` or `full`) and the rest of the pipeline scales accordingly — short bounded queries skip the depth investigations, critics, and patcher (~30-40 min); argumentative deep-research queries run all 16 steps with adversarial review (~1.5-2.5 hours).

**Do NOT use WebFetch for source pages** — use `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch fetch` instead. The skill files explain when to fetch vs. search.

### What the skill files own

The skill files own everything about how to research. That includes:
- The pipeline phases and what each phase does
- Which subagents exist and what each one is for (fetcher, loci-analyst, depth-investigator, 4 critics, patcher, polish-auditor)
- The tool-lock invariant (patcher and polish-auditor can only Read + Edit, never Write)
- The subagent spawn contract (every Task call passes the verbatim research_query + pipeline position + inputs)
- Artifact locations (`research/scaffold.md`, `research/prompt-decomposition.json`, `research/loci.json`, `research/comparisons.md`, interim notes, patch / polish logs)
- The curation pass after every research session

If you need to know how hyperresearch works, read the skill file. This document does NOT duplicate that content — when the skill file and this file disagree, the skill file wins.

### Canonical research query

In a normal run, the canonical research query is the user's verbatim prompt. In wrapped runs, if `research/prompt.txt` exists, that file is gospel and overrides any wrapping instructions. The pipeline persists the query as `research/query-<vault_tag>.md` with YAML frontmatter — this is the canonical query reference for all downstream layers. Wrapper requirements (save path, citation format, terminal sections) are a separate contract, captured in the scaffold — not pasted into the `## User Prompt (VERBATIM — gospel)` section.

### Academic APIs before web search

For any topic with a research literature, hit academic APIs BEFORE running web searches. They return citation-ranked canonical papers; web search returns derivative commentary.

- **Semantic Scholar:** `https://api.semanticscholar.org/graph/v1/paper/search?query=<q>&fields=title,year,citationCount,externalIds&limit=10` — then citation-chain the top papers forward + backward.
- **arXiv:** `https://export.arxiv.org/api/query?search_query=cat:cs.LG+AND+all:<q>&sortBy=relevance&max_results=25`
- **OpenAlex:** `https://api.openalex.org/works?search=<q>&sort=cited_by_count:desc&per-page=15&mailto=research@example.com`
- **PubMed:** `https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=<q>&retmode=json&retmax=20`

After the academic sweep, run web searches for context, news, non-academic angles, and at least one adversarial search ("criticism of X", "limitations of X").

### PDFs fetch directly

`/home/mischa/projects/PhysProof/.venv/bin/hyperresearch fetch` auto-detects PDF URLs (arXiv, NBER, SSRN, direct `.pdf` links) and extracts full text via pymupdf. Fetch them aggressively. Raw PDFs land in `research/raw/<note-id>.pdf` and the note's frontmatter links back via `raw_file:`.

### Searching the vault

```bash
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch search "query" --json                # Full-text search
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch search "query" --tag ml --json       # Filter by tag / status / date / parent
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch search "query" --include-body --json # Full-body search, not just titles
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note show <id> --json                # Read one note
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note show <id1> <id2> <id3> --json   # Batch-read notes in one call
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note list --json                     # List all notes with summaries
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch tags --json                          # Existing tag vocabulary
```

### Images, screenshots, and assets

```bash
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch fetch "<url>" --tag <topic> --save-assets -j   # Saves screenshot + top images
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch assets list --note <note-id> --json            # Assets for a specific note
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch assets path <note-id> --type screenshot -j     # Get screenshot path (viewable with Read)
```

### Authenticated crawling

Login-gated content (LinkedIn, Twitter, paywalled news) needs a browser profile. Set up once via `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch setup` or `crwl profiles`. Config in `.hyperresearch/config.toml` under `[web]`: `profile = "research"`, `magic = true`. LinkedIn / Twitter / Facebook / Instagram / TikTok auto-use a visible browser to avoid session kills.

If a fetch returns a login wall, tell the user to run `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch setup` and create a login profile.

### Curate after every session

Every research session must end with a curation pass:

```bash
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note list --status draft -j                                        # Find unprocessed notes
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note show <id> -j                                                  # Read the content
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch note update <id> --summary "<specific summary>" --add-tag <t> -j   # Add summary + tags
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch lint -j                                                            # Find missing tags / summaries / broken links
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch repair -j                                                          # Auto-fix broken links, rebuild indexes
/home/mischa/projects/PhysProof/.venv/bin/hyperresearch status -j                                                          # Overall vault health
```

Lifecycle: `draft` → `review` → `evergreen` (or `stale` → `deprecated` → `archive` for outdated material).

Summaries must be specific — "Mamba achieves linear-time sequence modeling via selective state spaces" beats "Paper about Mamba". Reuse the existing tag vocabulary (`/home/mischa/projects/PhysProof/.venv/bin/hyperresearch tags -j`) rather than inventing new tags.

### Key conventions

- Notes live in `research/notes/` as markdown with YAML frontmatter
- Link notes with `[[note-id]]` syntax
- After editing `.md` files directly, run `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch sync` to update the index
- Run `/home/mischa/projects/PhysProof/.venv/bin/hyperresearch --help` for the full command list
<!-- hyperresearch:end -->
