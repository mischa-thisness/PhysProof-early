# Session 847 — 2026-08-15

## Goal

Loop iteration 6. The briefing ranked `horizontalLift_unique` #1 for the
third straight session; the s846 pre-flight verdict (not provable, not
refutable at grade) stands, so the genuine work on that wall's road was
the s840 item-2 falsifier — carried, named but unrun, for three
sessions. Also: reorient from disk after a mid-run context compaction
killed a batch of watchers.

**Outcome:** the falsifier RAN and came back positive —
`MatrixHorizontalLift.lean` (4 theorems, sorry-free, kernel-pure) proves
existence AND uniqueness for the matrix-group lift ODE from existing
Mathlib API. The ~900-LOC Layer-7 quote conflated the manifold-general
case with the matrix case; the matrix case is ~60 proof-LOC of library
application. Reorientation confirmed no work was ever at risk (HEAD =
s846 close, build stamp clean, no dirty files, no failed stops).

## What we proved

**`PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean`** (new, 4
theorems, `assert_no_sorry` + `assert_pure_kernel` on all):

- `lipschitzWith_neg_mulLeft` — the lift field g ↦ −A·g is Lipschitz
  with constant ‖A‖₊ (it is left multiplication; this is WHY the matrix
  grade is cheap).
- `isPicardLindelof_neg_mulLeft` — the lift ODE satisfies Mathlib's
  `IsPicardLindelof` on [0,T], assembled from four explicit
  physically-named bounds (continuity, Lipschitz ceiling C, field bound
  L, step arithmetic L·T ≤ a).
- `matrixLift_exists` — existence on the WHOLE `Icc` from ONE
  application of Mathlib's Picard–Lindelöf; "local existence only"
  enters solely through the ball arithmetic.
- `matrixLift_unique` — two solutions agreeing at 0 agree on [0,T], via
  Gronwall (`ODE_solution_unique_of_mem_Icc_right`, s := univ). This is
  `horizontalLift_unique`'s content for matrix groups.

## What we advanced

- **The Layer-7 pricing conversation now has a measured floor.** The
  claim "the twins' only road is ~900 LOC of manifold-valued
  Picard–Lindelöf" is corrected: that price belongs to the
  manifold-GENERAL case. For matrix gauge groups the analysis is
  library application; the remaining matrix-grade bricks are named with
  mechanisms (interval chaining — finite induction; unitary-stay —
  g·g† conservation via exactly the uniqueness theorem landed here).
  The bundle-grade twins remain open and untouched — their types carry
  no norm; the probe corrects the price, it does not close them.
- **Reorientation-from-disk after context compaction**: killed watchers
  ("third resume attempt", "rebuild 3") suggested a crisis; git
  log/reflog/worktrees/stops-log/build-stamp showed none ever reached
  the tree. Recorded in heartbeat 560.

## What worked / what didn't

- Reading the Mathlib source BEFORE writing (the `IsPicardLindelof`
  structure + the `Icc` existence theorem + the Gronwall uniqueness
  family) meant the module needed only three one-line fixes: the
  `open scoped NNReal` notation, a ℝ≥0→ℝ ball-radius coercion, and an
  explicit `(K := C)`.
- `noncomm_ring` closed the noncommutative rearrangement where `ring`
  would have failed — matrices are the reason the file exists.
- What didn't: the emission PLG parser rejected another
  well-formed-looking confidence marker; the exact inline form is
  brittle (recurring, minor).

## Difficulty calibration

- Priced ~200 LOC / one focused pass by the s840 note; actual: 230 file
  LOC (~60 proof), 4 build cycles. The three-sessions-carried claim
  cost more in carrying than in running.

## Literature

- Hartman, *Ordinary Differential Equations*, Ch. IV — linear systems:
  global solutions, the ‖A‖ Lipschitz structure.
- Kobayashi & Nomizu I, §II.3 — the lift ODE this re-prices.
- Mathlib `Analysis.ODE.PicardLindelof` / `Gronwall` — the measured API
  (docs links in the module header).

## Formalization insights

- **"Local existence" is an arithmetic fact, not an analytic one, in
  Mathlib's formulation**: `IsPicardLindelof` yields a solution on the
  entire requested interval; the interval length is only constrained by
  `L·(interval) ≤ a − r`. For linear fields that is a step bound, and
  chaining is bookkeeping — worth knowing before pricing any ODE work.
- **A falsifier carried is a claim compounding interest.** Three
  sessions repeated "~900 LOC, manifold PL, only road." Running the
  probe took under an hour and split the claim into a true half (the
  bundle grade) and a mispriced half (the matrix grade).

## In plain language

A renovation was quoted at custom-carpentry prices because "the
building code requires it." This session walked the inspector to the
actual staircase: it is a standard size — the existence part and the
uniqueness part both come off Mathlib's shelf and fit directly — and
only two small fittings remain, each named. The custom quote was for a
different staircase elsewhere in the building (the one whose types have
no notion of length at all); that one still costs what it costs. The
lesson kept: a price quoted three times is not a price measured once.

Analogy confidence: 80/100

## How this connects to the mass gap

Layer 7 (principal bundles / parallel transport) sits on the Yang–Mills
road. Yang–Mills gauge groups ARE matrix groups (SU(N)); today's
measurement says the transport analysis for them does not wait on
manifold-valued Picard–Lindelöf — the honest wall for the bundle-grade
statements is the `pathVelocity` type, not the ODE theory. That
re-aims the Layer-7 build at the statement-grade migration
(`mfderivWithin`-style velocity) rather than at ODE infrastructure.

## What should happen next

1. **The two named matrix-grade bricks**: interval chaining past the
   step bound (finite induction over a partition), and unitary-stay
   (d/dt(g·g†) = 0 for anti-Hermitian A via `matrixLift_unique` against
   the constant solution). Either is a clean one-session target.
2. **Correct the carried prose**: the s840/s838 stage-plan language
   quoting ~900 LOC for "the" road should cite the split price
   (matrix vs manifold) — fold into the next touch of those documents
   rather than a standalone sweep.
3. **Standing decisions for Mischa unchanged**: `prop-2026-08-08-006`,
   `prop-2026-08-16-001`; plus `prop-2026-08-08-005` as the bulk
   fallback.

## Open questions

- Does the chaining brick want a general `Icc`-partition combinator
  (reusable for any step-bounded flow) or the bespoke linear-ODE
  induction? The former is charter-shaped; the latter is one session.

## Sorry status changes

- None. The probe was born sorry-free; the bundle twins stay open with
  the corrected pricing recorded in both attempt logs.

## Session audit

- Build: clean (module 8265 jobs; full tree 8686 jobs).
- New guards: 4 `assert_no_sorry` + 4 `assert_pure_kernel`, all passing.
- Zero new axioms; zero sorry-db transitions.

## Files modified

- NEW `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` (+ root
  import).
- `heartbeats.md` (hb 560); attempt-log entries on both twins.

## Activity log highlights

- `strategy` matrix_lift_falsifier — the test-drive framing.
- `proved` matrixLift_exists — the falsifier's positive verdict.
- hb 560 — reorientation-from-disk after the compaction.
