# Session 784 — The bracket fits, the drawing was wrong, and the method survived its model

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean (8,668) · **Open sorrys:** 8 · **Done:** 684 · **Permanent:** 26

## Goal

Layer-7 Stage 1: execute the s711 banked glue brick. Mid-session the
Fable-5 credits exhausted and the work continued on Opus 5 — so the
session also became the first test of whether the delegation economy is a
property of the method or of the model (heartbeat 505 pre-registered the
question before the answer existed).

**Outcome:** Stage 1 complete — +367 LOC, zero walls, zero sorries, all
`{propext, Classical.choice, Quot.sound}` — with a **statement finding
that corrects the bank**, an unpriced bonus theorem, a better route than
the one designed, and a latent integrity trap caught and filed. The same
shape the four prior shifts produced. On this data point the economy is
**method**, not model.

## What we proved

In `HorizontalLiftPicard.lean` (647 → 1011 lines):

- **`hasDerivWithinAt_Icc_glue`** — two ODE solutions on `[0,t*]` and
  `[t*,1]` agreeing at the seam glue to a single solution on `[0,1]`.
  Landed **stronger than banked**: the field is state-dependent
  (`f : ℝ → E → E`), not the sketch's `F : ℝ → E`.
- **`hasDerivWithinAt_Icc_vacuous_of_gt` / `_of_lt`** — the ⊥-filter
  escape (off the closure, every vector is a within-derivative), closed
  by the *direct* Mathlib lemma `HasFDerivWithinAt.of_notMem_closure`
  rather than the sketched filter surgery.
- **`abelianLift_shiftedFTC_hasDerivWithinAt`** — free base point and
  offset; precisely the freedom the second chart consumes.
- **`abelianHorizontalLift_concat`** (gluing form) and
  **`_concat_exists`** (unconditional existence), the latter carrying a
  fourth conjunct the bank never priced: **the concatenated Wilson line**
  `g 1 = g₀ + hol₁(0,t*) + hol₂(t*,1)`.

## What we advanced but didn't complete

**Stage 2 — the local-triviality layer (the doorway itself)** is next:
the structure extension that gives `PrincipalBundle` an open cover with
equivariant fibrewise homeomorphisms, without which "chart" is not a
stateable word in this repository.

## What worked / what didn't

- **The ninth consecutive statement-class catch — the first found by an
  agent, not by me.** The banked two-chart corollary is FALSE as
  sketched: with different charts the splice has a genuine **corner** at
  the seam, where no two-sided within-`[0,1]` derivative exists for
  *any* value, so no restatement recovers it. The agent added the
  seam-field hypothesis, documented why it cannot be dropped, and then
  derived the bank's own named fallback (shared field — the case Stage 3
  actually consumes) as a probe. The design discipline propagated: it
  caught its author's error.
- **The model boundary cost nothing and changed nothing measurable.**
  The Fable shift died before its first commit; the worktree
  auto-cleaned, the main tree was untouched, recovery took thirty
  seconds. The Opus re-dispatch against the same spec produced one route
  improvement, one statement finding, one bonus theorem, zero walls —
  statistically indistinguishable from its four predecessors.
- **A latent integrity trap, caught by an agent doing something else:**
  `sorry-scan.sh` run standalone drops `proof_kind` from ~25
  permanent-admission records, and the pre-commit guard's advice text
  (`git add .sorry-db`) invites committing that erasure. The agent
  committed it, noticed, reverted, and reported. Live DB verified intact
  (26/26 carry `proof_kind` — `make end` always runs the classifier).
  Filed as prop-2026-08-02-005.

## Proof patterns discovered

- **A corner is not a statement bug you can restate away.** When two
  solutions of *different* fields meet, the glued function has no
  two-sided derivative at the seam for any candidate value — the fix is a
  hypothesis (fields agree at the seam), never a weaker conclusion. Test:
  ask whether the two one-sided derivative *values* coincide; if they
  cannot, no formulation saves the lemma.
- **Prefer the direct "off the closure" lemma to filter surgery:**
  `HasFDerivWithinAt.of_notMem_closure` closes the vacuity leg by defeq
  on a `HasDerivWithinAt` goal — no `nhdsWithin`-⊥ manipulation.

## Difficulty calibration

- Stage 1: priced (ii) 120–220 LOC; actual 367 (≈1.7× over). The
  **proof bodies total ~85 lines — under the low end**; the overshoot is
  docstrings and probes, and this time the prose is load-bearing (it
  carries the corner finding). Fifth consecutive stage where the argument
  was cheap and the naming/prose set the size.

## Literature

Mathlib's `HasDerivWithinAt.union` (Deriv/Basic.lean:407),
`HasFDerivWithinAt.of_notMem_closure` (FDeriv/Basic.lean:368),
`Set.Icc_union_Icc_eq_Icc`, `intervalIntegral.integral_hasDerivAt_right` —
all re-verified at the pinned rev before use. The gluing-of-integral-
curves idea is standard ODE practice (Hartman Ch. II); the corner
obstruction is the elementary fact textbooks handle by assuming a single
continuous field.

## Formalization insights

- **The seam is where a design's optimism shows.** A prose sketch can say
  "glue two charts" because prose does not evaluate the derivative at the
  junction; the elaborator does, and it asks which value.
- **`assert_no_sorry` guard blocks make `grep -c sorry` lie** — the
  guards contain the token. Count real tokens by excluding the guard
  lines (this session's integration check).

## In plain language

The bracket drawn seventy sessions ago fits — but the fitter noticed the
drawing joined two panels of different thickness, which no bracket can
span. The corrected drawing says the panels must be milled to meet at the
join, and the job that actually needs the bracket always used one panel
anyway. Separately: the workshop's power was cut mid-shift and a
different crew finished the job with the same drawings, to the same
standard, catching the same class of error — which is the most
interesting fact of the day, because it means the standard lives in the
drawings and the workshop's habits, not in any one crew.

Analogy confidence: 88/100

Panels-of-different-thickness for two fields disagreeing at the seam is
structurally exact (the corner is a mismatch of slopes, i.e. thicknesses
at the join). Power-cut/different-crew maps onto the credit exhaustion
and model switch. Understated: the "same standard" claim rests on one
data point, which the journal and heartbeat both say plainly.

## How this connects to the mass gap

Stage 1 is the interval-gluing layer of the Layer-7 horizontal-lift
program — parallel transport is the geometric half of the gauge theory
whose spectral half closed last night. The concatenated Wilson line that
fell out unpriced is, in physics terms, exactly what a lattice gauge
theory computes along a path; having it kernel-checked at the continuum
chart level is a small brick on the road where the two halves meet.

## What should happen next

1. **785: Stage 2** — the `LocallyTrivialPrincipalBundle` layer, with its
   write-time recon on the Mathlib-`Trivialization`-shape reuse question
   (steal the field layout, keep independence).
2. Then Stage 3 (chart-local `[0,1]` existence by subdivision — the first
   consumer of today's glue).
3. **Mischa: six proposals now** (the 08-02 lifecycle trio, the Stage-5
   spectral deletion, the sorry-db integrity fix, plus annotated 30-003),
   the standing cluster, the Stage-3 valve, the keyring credential.

### Previous predictions

s783 predicted Stage 1 EASY-MEDIUM with the seam-filter vacuity as the
loosest sketched piece — right about the difficulty, wrong about the
risk: the vacuity was a one-liner and the *corollary's premise* was the
defect.

### Predictions for next session

- Stage 2: MEDIUM, 250–400 LOC (bank's (ii) column) — a structure plus
  its basic API. Key risk (named, and per the record likely wrong): the
  equivariance-field shape for transitions. Watch instead for the naming
  layer around local sections.

## Open questions

- Does Stage 2's structure need the cover indexed by a type, or is a
  `Set (Set M)` with a covering hypothesis cheaper for Stage 4's
  Lebesgue-number subdivision? (Consumer-decides: write Stage 4's first
  line before Stage 2's fields — the rule that has gone nine-for-nine.)

---

## Sorry status changes

None. 8 open, 684 done. The target's ledger carries the Stage-1 landing.

## Session audit (23 dimensions)

- **Build:** 8,668 green after integration by copy; all six new guards
  pass; three kernel-closure checks pure.
- **Honesty:** the bank was corrected rather than the lemma weakened; the
  false module-header clause ("no interval gluing beyond Picard-Lindelöf")
  retired per the docstring-is-a-proposition rule; the integrity trap
  reported and filed rather than quietly worked around; the model-boundary
  claim rests on one data point and says so.
- **Parallelism:** fifth and sixth shifts (one died to credits, one
  passed); integration by copy; the dead shift's worktree verified gone.
- **Emissions:** strategy + calibration + proved with PLG; heartbeat 505.

## Files modified

- `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean` (+367 −3)
- `META/horizontallift-program-2026-08-02.md` — §5b/5c/5d
- `.proposals.json` — prop-2026-08-02-005 · journal + SVG pair · memory

## Activity log highlights

- [15:0x] calibration **loop_infra**: model boundary crossed, cost zero
- [15:3x] proved **hasDerivWithinAt_Icc_glue**: Stage 1, ninth catch, agent-found
