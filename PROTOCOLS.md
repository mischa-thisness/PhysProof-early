# PROTOCOLS — PhysProof workflow rules

> Workflow rules carved out of `CLAUDE.md` in session 498 (EW-13).
> `CLAUDE.md` keeps identity + core principles; **this file** holds the
> protocols, conventions, and quality frameworks; `OPERATIONS.md` holds
> lifecycle, dashboard, and deploy.

---

## Honest-Count Framework (session 247; extended sessions 888, 920+)

Not every typechecking declaration counts as a "proof." The project tracks
<!-- AUTO-STATE:proof-kinds -->7<!-- /AUTO-STATE:proof-kinds --> structurally distinct kinds of "done" declarations, aggregated by
`scripts/classify-proof-kind.py` into `.proof-kind-summary.json`:

| Kind | Meaning | Detector |
|------|---------|----------|
| **genuine** | Proof does real mathematical work | default (what the dashboard's "honest proved" count shows) |
| **specified** | Conditional-form: theorem takes conclusion as input, projects via tuple | `detect-conditional-form.py` |
| **axiom-discharged** | Proof body is `some_axiom args` | `detect-axiom-discharge.py` |
| **vacuous** | `exfalso` from false hypothesis, or conclusion is `True`, or structured triviality | `detect-vacuous.py` + `detect-exfalso-vacuous.py` |
| **warrant-empty** *(s888, D3a of `prop-2026-08-26-001`)* | Transitive axiom closure carries a currently-declared KERNEL-REFUTED axiom — the proof form may be genuine, the warrant is void | `.refuted-axioms.json` × `.axiom-closure-census.json` via `scripts/_warrant_lib.py` (instrument: `detect-warrant-empty.py`; refutation artifacts excluded) |
| **inhabitation-only** *(s888, D3b / `prop-2026-08-20-002`)* | Constant witness AND the statement admits no failing input — closes by inhabiting the type, not by establishing the content | curated registry `.inhabitation-only.json` (s858 mode-b triage, Bucket C) |
| **sorry-transitive** *(s920+)* | Declaration has no local `sorry` token but its kernel transitive closure (`collectAxioms` / `.kernel-sorry-db`) depends on `sorryAx` | `.kernel-sorry-db` via `scripts/classify-proof-kind.py` |

The headline "done" = genuine + specified + axiom-discharged; vacuous,
warrant-empty, inhabitation-only, sorry-transitive, and stale are held out. The s888 landing
dropped the headline 677 → 657 (13 warrant-empty + 7 inhabitation-only) —
the honest direction, as with the s837 684→682 correction.

Run `make honest` for the markdown breakdown. Run `make honesty` to execute
all four detectors plus the classifier. The dashboard's "proved" pill is
clickable — the modal shows the same breakdown live.

**Policy**: Every headline-class theorem (capstone, milestone, Clay-class)
must have an honest `_unconditional` companion alongside its conditional-form
variant. The companion states the claim *without* taking the conclusion as
input and has a `sorry` body. Session 247 established this pattern (session 306
added `state_to_measurement_closure_via_A2_A3`); for the live count of flagged
capstones see `.conditional-form-report.json`. See `yang_mills_existence_and_mass_gap_unconditional`
and siblings as the template.

**Silent findings**: the session-247 audit exposed a class of "silent
axiom-discharged" theorems — detected by the scanner but not tracked in
`.sorry-db`. The silent count has been 0 since session 273: the 60 silent findings
flagged in 247 were converted into tracked sorrys or honest theorems across
sessions 248–265 (live: `.proof-kind-summary.json` `silent_findings`). Keep this at 0: any new axiom-discharge must either live
in `.sorry-db` or in `PhysProof/Axioms/MathLibDebt.lean` with a retirement
plan that names the **in-house** file the discharge will live in (per the
Yang-Mills construction charter, `docs/YANG-MILLS-CONSTRUCTION.md` §1).
"Retires when Mathlib gains X" is no longer an acceptable retirement
plan; the plan must name a PhysProof file and rough LOC.

## Plain-Language Discipline — the Plain-Language Gloss (PLG)

Every generated artifact (session journal, heartbeat, live-feed proof
emission, node-inspect detail / proof narrative) carries a required
**analogical "in plain language" explanation** plus a self-rated
**confidence 0–100** of how faithfully the metaphor preserves the real
math/physics — length flexible per item. The confidence number is the
honesty valve: a hard 100%-coverage gate is consistent with "never
fabricate to clear a floor" (Core Principle 5) precisely because it
requires *an analogy + a rating*, never a *high* rating. The honest
response to "I have no faithful metaphor here" is a low score with a
stated break-down (mandatory below 60), not invented filler. Confidence
is the *analogy's* fidelity — orthogonal to the proof's `.sorry-db`
proof_kind. Single source of truth for the scale + validation rule:
`scripts/plg_lib.py` (`validate_plg`, `parse_*`, `CONFIDENCE_BANDS`).
Full protocol + per-surface format: `docs/PLAIN-LANGUAGE-PROTOCOL.md`.

## Blocker Classification

When stuck on a sorry, classify it:

| Type | Symptom | Response |
|------|---------|----------|
| **Architectural** | Entire pipeline blocked, needs infrastructure not proof | Build the infrastructure first (historically e.g. `stepApprox_convergence`, deleted in s906 after the s913 Borel spectral pipeline superseded it) |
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
| **fatigued_blocker** | `mathlib-blocker` + status = `stuck` | Surfaced in a dedicated "Fatigued blockers (informational, well-invested)" block. Treated as awaiting an in-house build-queue layer (charter §3, `docs/YANG-MILLS-CONSTRUCTION.md`) rather than further retry. Named-referent blockers stable across sessions. |
| **attackable** | everything else | Normal Effort Protocol treatment (RED/YELLOW/GREEN, ladder, tokens-as-quota). |

The classifier is the one place in the codebase that owns the tag-to-class
mapping. `effort-check.py`, `strategy-card.py`, `compose-briefing.py`, and
`regime-detect.py` all consume it — extending the permanent set means
editing `PERMANENT_TAGS` in `scripts/_sorry_classify.py` and nothing else.

## Effort Protocol

Claude under-invests in proofs by default (concision bias + first-strategy anchoring + "deliver progress" pressure). Full protocol and rationale in **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)**. Core rules:

- **Per-target minimums before `sorry`:** ≥ 5 attempts · ≥ 3 distinct strategy families · ≥ 3 `example`/`#check` probes · ≥ 1 Mathlib search · ≥ 1 counterexample attempt · token spend per the difficulty-scaled quota table (TRIVIAL 10–30k … HARD 300k–1M; self-assessed — `effort-check.py` counts attempts/families/probes, not tokens). *(s713: the old blanket "≥ 200k tokens" contradicted the TRIVIAL/EASY bail thresholds; the table governs.)*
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
- **Detector hygiene (s439).** `scripts/axiom-contagion.py` uses word-boundary `\bsorry\b` matching with comment/string/docstring stripping, so identifier, enum-value, and docstring substrings no longer false-positive.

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

As of the session-247 audit all 20 flagged conditional-form capstones had companions; the live count tracks `.conditional-form-report.json`.

## Proof Patterns

Five reusable patterns (monotone-bounded → Cauchy, sorry proof-irrelevance, structure extensionality via `mk.injEq`, indicator truncation for dense domains, BF determinism for frame conditions) plus four ℂ/Matrix encoding hazards (`Complex.ext_iff` for `i²` leaves · scoped vs canonical `SMul ℝ ℂ` · `linear_combination (norm := abel)` for non-`CommRing` · disambiguating `mul_smul`) live in **[docs/PROOF-PATTERNS.md](docs/PROOF-PATTERNS.md)**. Consult before reinventing.

## Parallel Session Scaling

Load-bearing rules (full protocol in **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)**):

- **4–6 agents is the sweet spot.** Beyond 8, API rate limits become the bottleneck.
- **Agents editing Lean files use `isolation: "worktree"`.** Shared-worktree edits stampede the `.olean` cache (session 187: 9 concurrent 16-min compiles).
- **Route every build through `bash scripts/lake-build.sh`** (flock-protected). Agent dispatch prompts pass this rule on. Flags: `LAKE_QUIET=1`, `LAKE_NO_EMIT=1`.
- **Group infrastructure and proof agents into separate batches** — context-switching bleeds proof velocity.
- **After proving sorrys, regenerate guards:** `python3 scripts/generate-guards.py` (run `make contagion` first).

## Lean Proof Workflow

- Wait for in-progress parallel agents to complete before editing files they're working on, unless explicitly asked otherwise; concurrent edits cause merge collisions and lose work.
- Before committing, run `assert_no_sorry` guards and the full build; stale guards have repeatedly broken builds.
- When generating new Lean files, compile incrementally file-by-file rather than batch-writing 10+ files and debugging at the end.

## Honest-Count Tooling (Session 247)

Five analysis tools exposing structural fraud the token-counter cannot see. All run automatically at session boundaries.

| Command | What it catches |
|---------|-----------------|
| `make conditional-form` | Theorems taking conclusion as input (hypothesis → tuple projection). `make conditional-form-gate` (s849, in `INTEGRITY_CHECKS`) fails only on done-counted findings that are neither self-annotated in source nor in the reason-required `.conditional-form-allowlist.json`. |
| `make axiom-discharge` | Theorems whose body is `some_axiom args`. |
| `make exfalso` | Proofs discharging via `exfalso`/`absurd` from an unsatisfiable hypothesis. |
| `make unused-hyp` | Cosmetic binders never referenced in conclusion or body. |
| `make name-exists-lint` | Names and `.lean` paths the prose claims exist but which are absent from the implementation (the s738 *fabrication* axis — distinct from staleness; see `docs/AUDIT-PROTOCOL.md`). |
| `make proof-kind` · `make honest` · `make honesty` | Classifier + markdown breakdown + aggregate of all five detectors. |

**Dashboard integration:** Click the "proved" pill → opens proof-kind modal with the <!-- AUTO-STATE:proof-kinds -->7<!-- /AUTO-STATE:proof-kinds --> proof-kind cards (genuine / specified / axiom-discharged / vacuous / warrant-empty / inhabitation-only / sorry-transitive), open/permanent sorrys, headline→honest delta, and silent findings.

**`_unconditional` companion pattern:** Every capstone theorem flagged as conditional-form has an honest `*_unconditional` companion with `sorry` — see § Coding Standards.

**Lean modules:** `PhysProof/Axioms/MathLibDebt.lean` (principled axioms for Mathlib gaps), `PhysProof/Bridge/QuantumInfoBridge.lean` (cross-project exchange).

## File Confidence Rating (Session 438, protocol s439)

Honest-count tracks per-declaration verdicts; **file confidence** tracks per-file
quality across eight axes (`honest_count` · `open_sorrys` · `axioms` ·
`statement_integrity` · `contagion` · `physical_realism` · `witness_depth` ·
`documentation`). The session-438 audit rated 232 files with eight parallel
top-tier rater agents (Opus historically; Fable 5 going forward); the result lives in `.file-confidence.json` with the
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

## Parallel-Agent Protocol (Session 311)

Dispatch rules governing `scripts/meta-orchestrator.py` and
`scripts/parallel-prove.sh` (originated s311 to fix the April-15 1/27 yield;
full detail in `docs/PARALLEL-SESSIONS.md` and `docs/EFFORT-PROTOCOL.md`):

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


