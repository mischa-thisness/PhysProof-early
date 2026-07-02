# Session 336 — 2026-04-26 — "the count moved by deletion; the trust held by what we found we could not yet retire"

## Goal

Mischa cleared, asked for an audit of what would make math/physics more robust,
then said `make session && work on axiom trust`. Four cold-LAND iterations
had run sessions 332–335 — three under directive overrides
(HOUSEKEEPING-by-inspection in 334, HOUSEKEEPING-by-heartbeat-directive in
335), one a clean LAND. The s336 cold briefing classified LAND again: 0
attackable, 0 fatigued, 3 permanent, no housekeeping signals.

Mischa's directive overrode it. "Axiom trust" framed the work: 130 axioms,
average trust 2.34, the project's robustness flows from how few axioms it
has and how close they are to the kernel. The s336 question: what can be
retired today, and what are the named referents for what cannot?

## What we proved

**Two dead axioms retired.** `make axiom-debt` flagged exactly two UNUSED
axioms — both labeled RESERVED at session 269 "for future proofs," both
untouched in 67 sessions:

- **`inclSU5_Spin10_injective`** (L3, GUT/Spin10Model.lean): SU(5) ↪ Spin(10)
  injectivity. Parent `inclSU5_Spin10` retained (used in the Baez-Huerta
  diagram). The injectivity claim itself was never invoked.
- **`dilworth_statement`** (L4, Pregeometry/CausalSet.lean): Dilworth's
  theorem on finite posets, paired with `opaque DilworthHolds` Prop. Both
  deleted (the Prop had no users either).

The s269 reservation pattern was specific to a single session's "kept for
future use" decision, not a general accumulation. Exactly two dead axioms
existed; both were retired in one pass. The pattern is now exhausted.

**Numbers (regenerated via `make stratification`):**

| Metric | Before s336 | After s336 |
|---|---|---|
| Total axioms | 130 | **128** |
| L2 (mathlib-debt) | 21 | 21 |
| L3 (physics-standard) | 26 | 25 |
| L4 (physics-extended) | 14 | 13 |
| L5 (placeholder) | 69 | 69 |
| Avg trust level | 2.34 | 2.34 (unchanged — deleted L3+L4 averaged near 2.34) |

The count moved by 2; the trust didn't. Heartbeat 118 named this
distinction: deletion of dead axioms is honest cleanup but second-order
robustness. First-order trust improvement requires retiring *used* axioms
via genuine proofs.

## The 4-agent parallel dispatch

Per Mischa's "do both" directive (`Lean4Lean` dep + real trust improvement),
4 worktree-isolated Opus agents dispatched in parallel under Effort
Protocol mandate. Each had ≥3 strategy families, ≥5 attempts, named
referent on POSTMORTEM, atomic commit on success. Outcomes:

### Agent LEAN4LEAN — NEGATIVE (no source change)

Goal: add `digama0/lean4lean` as a Lake dependency, unlocking future
retirement of the four `*_through_adapter` L4 axioms in
`Lean4LeanAdapter.lean`. Their docstrings explicitly say "DISCHARGE:
replace with theorem delegating to `Lean4Lean.VEnv.IsDefEq.X` **when the
v4.30 branch lands**." Toolchain is `v4.30.0-rc1`.

**Blocker:** network egress unavailable. `git ls-remote
https://github.com/digama0/lean4lean.git` times out from both the
worktree AND main context (`curl github.com → rc=124`). Cannot verify
whether digama0 published a v4.30 branch since the s253 last-known
state (master at v4.29.0, no v4.30 branch, `List.splitOnP` clash on add).

**Carry-forward (named gating check):** `git ls-remote --heads
https://github.com/digama0/lean4lean.git` from a network-capable session.
~weekly polling cadence (s252 first checked, s253 verified, s336 third
attempt, all blocked or no-progress).

### Agent STONES — NEGATIVE-WITH-DOCS (+65 LOC POSTMORTEM merged)

Target: `stones_theorem_bijection_nontrivial_axiom` (L2, used×6).

Ran the natural decomposition: `spectral_theorem` + new
`stones_quotient_convergence_axiom` + new
`stones_unitary_uniqueness_axiom` + existing sorry-free
`stones_theorem_reverse` → bijection.

**Verdict: bundled-minimal.** The decomposition does not shrink trust-
level depth: `stones_unitary_uniqueness_axiom` is essentially Stone's
theorem itself in disguise (uniqueness of unitary group from generator
requires Borel functional calculus or Hille-Yosida — both absent in
Mathlib v4.30). Splitting adds plumbing without reducing the upstream gap.

**New blocker class surfaced.** Beyond the existing taxonomy
(Architectural / Circular / Conditional-form / Axiom-discharged / False /
Mathlib-blocked), Agent STONES named a fourth: **Bundled-minimal** — the
axiom statement is itself the smallest content modulo the upstream gap;
decomposing creates same-trust pieces. This applies generally to any axiom
whose natural decomposition factors through the same upstream API.

**Named upstream referent:** `Mathlib.Analysis.CStarAlgebra.
ContinuousFunctionalCalculus.Unbounded` (does not exist in v4.30; bounded
variant lives at `.Unital`). Estimated retirement LOC once Mathlib catches
up: ~120 (~80 forward direction wiring + ~40 `Equiv` plumbing).

**Landed:** commit `0af59665` — +65 LOC POSTMORTEM block in
`StonesTheorem.lean` documenting the analysis. Build clean.

### Agent STEPFUN — PARTIAL-WITH-HELPERS (+64 LOC reduction merged)

Target: `weighted_stepFun_L2_convergence` (L2, used×11 — highest-leverage
outstanding mathlib-debt per s333 carry-forward).

Ran Stage 3 decomposition. Landed a private helper that reduces the
axiom logically to "(stepApprox E f k) y is Cauchy in H":

```lean
private theorem weighted_stepFun_sum_eq_norm_sq_diff
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n m N : ℕ)
    (hnN : N ≤ n) (hnm : n ≤ m) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    Finset.sum (Finset.range (2 * m * 2^m)) (...)
    = ‖(stepApprox E f m) y - (stepApprox E f n) y‖²
```

Built non-circularly from `stepApprox_stepFun_eq` + `stepApprox_sub` +
`weighted_sum_eq_norm_sq`. The axiom is now logically equivalent to the
Cauchy condition — a cleaner statement that surfaces exactly what's still
missing.

**Named gap:** bridge lemma `lintegral_diff_stepFun_eq_norm_sq_diff_
clmStepApprox` connecting Pythagorean sum to lintegral over
`scalarPVMMeasure`, plus structural import (`PVMMeasureIntegration` into
`PVMIntegration`), plus DCT application via Mathlib's
`tendsto_lintegral_of_dominated_convergence` (at
`.lake/packages/mathlib/Mathlib/MeasureTheory/Integral/Lebesgue/
DominatedConvergence.lean:46`). Estimated 150–300 LOC ENNReal-Real
bridging, 2-3 sessions of focused work.

**Reusable pattern.** When an axiom about a Pythagorean weighted sum can
be reduced to a norm² of a difference via existing structural lemmas,
extract the reduction as a private helper. Converts a monolithic finite-
sum claim into a Cauchy property — same content, cleaner statement.
Generalizes to any future axiom of form
`Σ_k |coefficient diff|² · ‖projection y‖² < ε`.

**Landed:** commit `f4beff75` — +64 LOC private helper. Build clean.

### Agent TRANSFER — NEGATIVE (no source change)

Target: `transferMatrix_spectral_square_root_exists` (L2, used×6).

Ran the full ladder. `CFC.sqrt` exists in Mathlib but only for C\*-algebra
elements; the raw `(SpatialLatticeHilbert d L G → V)` function space is
not a C\*-algebra. No `Mercer` theorem in Mathlib. No
`Mathlib.Analysis.HilbertSpace.HilbertSchmidt` file.

**Cross-axiom meta-finding.** Agent TRANSFER observed that the SAME
upstream blocker — missing `Mathlib.Analysis.HilbertSpace.HilbertSchmidt` —
gates four PhysProof axioms simultaneously: `transferMatrix_spectral_
square_root_exists`, the CPT-related axioms (`jost_cpt_theorem`),
`os_reconstruction_with_mass_gap_and_nontriviality_axiom`, and parts of
`berry_keating_operator_existence_axiom`. Coordinating a single Mathlib
PR for `HilbertSchmidt` would unblock multiple PhysProof axioms at once.
This is a project-level strategic finding, not a per-axiom retirement.

**No commits** — worktree clean. Estimated post-`v4.30` Mathlib
milestones away.

## Numbers

| Metric | Before s336 | After s336 |
|---|---|---|
| Open sorrys | 3 (paper-§8 permanent) | 3 (unchanged) |
| Axioms total | 130 | **128** |
| L3 axioms | 26 | 25 |
| L4 axioms | 14 | 13 |
| Avg trust level | 2.34 | 2.34 |
| Genuine proofs | 689 | 689 |
| New private structural lemmas | 0 | 1 (`weighted_stepFun_sum_eq_norm_sq_diff`) |
| New POSTMORTEM analysis (LOC) | 0 | 65 (StonesTheorem.lean) |
| New blocker classes named | 6 | 7 (+Bundled-minimal) |
| Cross-axiom meta-findings | – | 1 (HilbertSchmidt unblocks 4 axioms) |
| Build | clean (8528) | clean (8528) |
| Commits | – | 5 atomic (98705694, e3769628, 0af59665, f4beff75, this journal) |

## What I noticed about my own process

- **The count-vs-trust distinction held cleanly.** I framed deletion of
  dead axioms as "second-order robustness" before doing the deletion, and
  followed up with a real first-order attempt via parallel dispatch. The
  framing prevented me from claiming the deletion as the trust improvement
  Mischa's directive named.
- **The dispatch shape continues to earn its place.** 4 parallel agents
  produced: 1 negative-by-network, 2 negative-by-Mathlib (one with +65 LOC
  docs, one with cross-axiom finding), 1 partial-with-helpers (+64 LOC).
  Net: 0 axioms retired, +129 LOC structural content, 1 new blocker class,
  1 meta-finding. The dispatch is *not* a retirement guarantee — it's a
  surface-illumination tool. Treating its negatives as failures rather
  than findings is the wrong frame.
- **Bundled-minimal is a real category.** Sessions 248–335 had been
  treating "decomposition" as the universal next move when direct proof
  fails. STONES showed that decomposition can *fail to help* even when
  the parts look smaller, because the same upstream API gates all the
  parts. The taxonomy now reflects this.
- **Network outage as a constraint.** LEAN4LEAN's negative is not a
  failure of effort; it's a hard constraint. The honest move was to
  document the gating check + cadence and stop. The Effort Protocol's
  "named referent" rule covers this — `git ls-remote --heads` is the
  named test that resolves the question.

## The Heartbeat 118 self-prediction, in retrospect

Heartbeat 118 wondered: "whether to land here [after deletion] or push
for a real live-axiom retirement this session ... The trust-improvement
honest move is a parallel-agent dispatch on a named L2 candidate." Mischa
said do both. The dispatch happened. Zero axioms retired. The honest read:
the dispatch produced real value (structural lemma + POSTMORTEM
documentation + cross-axiom finding) but did NOT improve trust. The
trust improvement is on the other side of upstream Mathlib progress,
specifically `HilbertSchmidt` + `UnboundedContinuousFunctionalCalculus`.
That's a Mathlib-version cadence, not a per-session cadence — the same
pattern heartbeat 117 named.

## In plain language
Think of the whole proof as a building held up by a set of borrowed support props — the axioms, things trusted rather than built up brick by brick from the ground. This session took inventory of those props: two turned out to be holding up nothing at all, so they were pulled (dropping the prop count from 130 to 128) without making the building one bit sturdier, because nobody was leaning on them. A four-person crew then tried to swap four genuinely load-bearing props for permanent brick columns (real proofs), but found the bricks they needed haven't been manufactured yet by the supplier upstream, so they carefully labelled exactly which brick is missing and left the props standing.
Analogy confidence: 84/100

## What should happen next

1. **`weighted_stepFun_L2_convergence` retirement is now bounded at 150–300
   LOC.** The bridge lemma + DCT + import shape is fully named. A
   future 5-hour focused session could close it.
2. **Mathlib `HilbertSchmidt` PR coordination is a strategic move.** One
   upstream contribution unblocks 4 PhysProof axioms. This is bigger
   leverage than per-axiom retirement attempts.
3. **`Lean4Lean` weekly polling.** Resume from a network-capable session
   with `git ls-remote --heads digama0/lean4lean`.
4. **The `Bundled-minimal` blocker class needs a place to live.** The
   blocker taxonomy in CLAUDE.md (§ Blocker Classification) currently
   has 5 rows; should grow to 6 with this session's finding.
5. **Doc-freshness will surface the s336 axiom-count drift on next
   cold cycle** — the s335 tracker extension specifically tracks
   `stats.by_level.{2,3,4,5}` and `stats.avg_trust_level`. CLAUDE.md
   was refreshed in the same arc (commit `e3769628`) so freshness is
   clean now.
6. **`make axiom-debt` UNUSED detection should run more often.**
   Today's pass found exactly 2 dead axioms; if it ran weekly, dead
   axioms would surface within their first week of disuse rather than
   waiting 67 sessions.

## Reference

- **Commit chain.** `98705694` (retire 2 dead axioms · 130 → 128) →
  `e3769628` (CLAUDE.md axiom-count refresh) → `0af59665` (STONES
  POSTMORTEM, +65 LOC) → `f4beff75` (STEPFUN reduction lemma, +64 LOC) →
  this journal.
- **Worktrees.** Four agents in worktrees:
  `agent-a4a78c5a842b979c1` (LEAN4LEAN, clean, archive),
  `agent-a55028c44e6880561` (STONES, doc-only commit `dc3a01a3`,
  cherry-picked),
  `agent-ae96148f0bd0726b3` (STEPFUN, helper commit `72bfa5f8`,
  cherry-picked),
  `agent-aefcd850821ebdcff` (TRANSFER, clean, archive).
- **Heartbeats this session.** 117 (LAND-streak-broken) and 118
  (count-vs-trust). Open wondering at end-of-118 was answered by
  the dispatch (no retirement, but real surface-illumination value).
- **Live feed events.** dispatch strategy + 2 insights (STONES, STEPFUN)
  + 2 stuck (LEAN4LEAN, TRANSFER) + heartbeats × 2 + briefing-stats.
- **Permanent admissions count.** 3 paper-§8 admissions (DO NOT
  DISCHARGE), unchanged.

## Literature

- Stone, *Ann. Math.* 33 (1932), 643–648. (`stones_theorem_bijection`)
- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I (1980),
  Theorems VI.14, VI.22, VII.2, VIII.8.
- Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*
  (Springer, 2012), Theorem 6.1.
- Osterwalder & Seiler, *Ann. Phys.* 110 (1978), Theorem 2.1.
  (`transferMatrix_spectral_square_root`)
- Dilworth, *Ann. Math.* 51 (1950), 161–166. (now-deleted axiom)
- Baez & Huerta, *Bull. Amer. Math. Soc.* 47 (2010), 483–552 §5.
  (`inclSU5_Spin10_injective`, now-deleted).
- de Moura & Carneiro, "Lean4Lean: Formalising the Type Theory of Lean
  in Lean 4," *arXiv:2403.14064*. (carry-forward target for adapter
  axioms)
