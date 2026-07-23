# Session 728 — 2026-07-23 (ST-A7 path-(b) program banked: the clamp route drops BOTH PVM axioms — BK witness endgame is Nelson-only; spectralUnitaryOp named as the half-session first move)

## Goal

Loop iteration 3: the ST-A7 path-(b) scoping brick — enumerate
`weighted_stepFun_L2_convergence`'s consumers, classify by
symbol-continuity, name the one-swap candidate; land the swap if
single-file-small, else land the classified work order.

**Outcome:** the work order landed, and it is strictly better than the
target. One read-only recon agent traced the full consumer tree and
returned: (1) the dominant mechanism is STATEMENT-level contagion
(`integralBounded` is the definitional root — theorem re-proofs cannot
shed the axiom; only body-swaps and parallel defs can); (2) the one-swap
candidate is `spectralUnitaryOp` (StonesTheorem, continuous-only
`expFun` symbols, no external consumers, ~100-150 LOC, every needed
continuous twin already exists axiom-free); (3) the asked-about clamp
route — replacing the hard truncation cut with the continuous ramp
`max(−N, min(N, t))` — is FEASIBLE as an additive parallel calculus,
and its density-leg replacement (window projections instead of
indicatorBdd) eliminates the SECOND PVM axiom too: the endgame closure
of `berryKeatingOperator_exists_diagonal` is **Nelson + kernel only**.
Program banked staged (0–3) in `META/st-a7-path-b-program-2026-07-23.md`
with land-time re-verification instructions per the s726 rot rule.
Also: the riemann pillar's "3 blockers" were re-derived as all
ledger-kind (drafted-not-filed entries) — gated on prop-2026-07-11-001's
decision, not on mathematics. This iteration ran on the stepwise
end→deploy→start fallback after the bundled resume wrapper was killed
twice externally (state checkpoint-verified consistent both times).

## What we proved

No new kernel theorems this iteration — a recon-and-bank iteration by
design (the s723 banked-specs-before-swings mode). The bank's load-bearing
verified claims: the two textual axiom-use sites (both inside
`cauchySeq_stepApprox_measurable_fixed`), the definitional-vs-theorem
consumer partition across six files, the continuous-only classification
of the entire Stone unitary-group half, and the clamp's break/survive
analysis (exact Pythagoras degrades to the monotone inequality
`Re⟪T_n x, T_m x⟫ ≥ ‖T_n x‖²` — still Cauchy; indicatorBdd density dies
and is replaced by `tendsto_proj_Ico_to_id` + a windowed bound).

## What we advanced but didn't complete

- Stage 1 (`spectralUnitaryOp` swap) — fully specified, not executed
  (context-tail discipline: no half-started edits; it is the next
  iteration's opening move).
- Stage 0's third lemma requires extracting window-localization
  machinery from a private proof (~1428-1652 of PVMIntegration) —
  named as a prerequisite, not free.

## What worked / what didn't

**Worked.** Asking the recon agent the speculative question ("could a
continuous clamp replace truncFun in integralUnbounded's definition?")
alongside the mechanical one — the speculative answer reshaped the wall's
price and found the double-axiom drop. Also: the stepwise
end→deploy→start fallback replaced the killed wrapper cleanly both
times; checkpoint-inspection before every re-entry (the s714/s724
discipline) confirmed zero lost state.

**Didn't.** The bundled `session-loop.sh resume` wrapper was killed
twice with zero durable side effects and no stop-reason — cause unknown
(no teardown marker, no user signal legible from the repo). Two kills =
the pattern threshold; the third attempt went stepwise rather than
identical-retry. If the wrapper kills persist next session, the loop
should adopt stepwise as its default cycle mode and log a proper
stop_reason for the wrapper class.

## Proof patterns discovered

- **Statement-level contagion partitions retirement moves**: for an
  axiom baked into a definition's body, the ONLY honest retirement moves
  are (a) body-swap where symbols permit, (b) parallel definition +
  restated consumers. Theorem-level re-proofs are structurally unable to
  help. This generalizes the s573 ST-A6 lesson into a checklist item for
  every future axiom-retirement plan.
- **Ramp-vs-cut**: hard cutoffs buy exact algebra (Pythagoras) at the
  cost of continuity; ramps buy continuity at the cost of degrading
  exact identities to monotone inequalities — which is exactly enough
  for Cauchy arguments. Choosing the cut was the historical source of
  this axiom; the ramp was always available.

## Difficulty calibration

- s727 prediction ("the ST-A7 path-(b) scoping brick returns either one
  re-routed consumer or a named blocking consumer in ≤ one iteration,
  under the archaeology-first clause") — **HELD**, third leg: it
  returned a full staged program (better than either predicted outcome;
  the option space keeps being one leg short, but this time in the
  generative direction).
- The recon priced Stage 1 as interface-shaped (half-session) and
  Stages 0/2 as mathematical (2-4 sessions total) — the first program
  banked WITH the gap-kind taxonomy applied at bank time (hb 453's dial,
  first live use).

## Literature

- Reed & Simon, *Methods I*, VIII.4 (Stone's theorem — the unitary
  group whose calculus Stage 1 makes axiom-free), VII.2-3.
- The clamp is the standard bounded-continuous approximation of the
  identity (Reed–Simon VIII.3 exercises; Schmüdgen Prop 5.9 uses the
  same φ(t) = t/√(1+t²)-style bounded transforms — the repo's
  `invBoundedTransformFun` is the smooth cousin already in-tree).
- PVMIntegrationAxiomAudit.lean (s573) — the `assert_not_axiom`
  fail-closed certificate pattern Stages 1-3 extend.

## Formalization insights

- Lean's `collectAxioms` follows definition BODIES, so a Prop-valued
  statement naming `integralUnbounded` carries the axiom even when its
  proof is `rfl` — the audit-file's s498/s573 lesson, now confirmed as
  the shape of the entire remaining ST-A7 debt.
- The second PVM axiom (`integralBounded_indicatorBdd_tendsto_axiom`)
  was entangled with the first through its own STATEMENT — retiring
  axioms one-at-a-time would have hit an invisible floor; the recon's
  tree view found the two fall together on the clamp route.

## In plain language

The library's integral-against-a-spectrum machinery was built years ago
around a guillotine: chop every function off sharply at height N. The
sharp chop made two sums match exactly (nice) but produced a jagged edge
that one assumed-theorem has been smoothing over ever since. Today's
survey established that a wheelchair ramp — slope to N and stay there —
fits the same machine: the exact sum-matching degrades to an inequality
that still does the job, the jagged-edge assumption becomes unnecessary,
and a second assumption that only existed to manage the chop's crumbs
falls with it. Nobody rebuilt the machine today; the survey crew staked
out every wall stud, priced the rebuild in stages, and identified one
door (the clock-evolution operator) that can be re-hung this week.
**Confidence 81/100.** Breaks: "exactly enough for Cauchy" compresses a
positivity prerequisite that itself needs 60-120 lines; and the ramp
rescues only functions that were continuous to begin with — the fully
general measurable case keeps its assumption.

## How this connects to the mass gap

`HasMassGap` statements ride `SpectralMeasure` + (since s726-s727)
`Represents`. Every axiom in that chain is debt the Clay-facing claim
carries. This iteration converted the chain's two remaining PVM debts
from "open-ended" to "priced, staged, double-retirement program" — and
the Stone unitary group U(t) = e^{-iHt}, the time-evolution operator at
the heart of every Hamiltonian claim, is the named first door: after
Stage 1 its calculus is axiom-free.

## What should happen next

1. **Stage 1: the `spectralUnitaryOp` swap** (per the bank; re-verify
   anchors by declaration name first). Half-session, single file,
   certificate pins included.
2. **Stage 0: the three continuous-namespace API lemmas** (norm bound,
   positivity, windowed bound + private-proof extraction) — the
   mathematical prerequisites for Stage 2.
3. **Stages 2-3: the clamp calculus + RepresentsC + BK restatement** —
   2-3 further sessions; never one-shot.
4. **Prediction (calibration hook, gap-kinds declared):** Stage 1
   (interface-kind) lands in ≤ half a session with all five re-pointed
   proofs closing on existing twins. Stage 0 (mathematical-kind) does
   NOT fit the same session as Stage 1's remainder — the private-proof
   extraction alone exceeds it; it produces either all three lemmas in
   one dedicated session or a named sub-gap in the windowed bound.

## Open questions

- The wrapper kills: infrastructure or operator? If operator — is the
  signal "stop cycling" or "stop using the wrapper"? The stepwise path
  honors the loop contract while being interruptible at three seams
  instead of zero; next session should watch whether stepwise also draws
  kills.
- Should `assert_not_axiom` certificates become mandatory at BANK time
  for every staged program (pinning what is ALREADY axiom-free before
  the build starts), so a mid-program regression fails loudly?

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
Zero new declarations (recon iteration). Zero new axioms.

## Session audit (22 dimensions)

No Lean edits this iteration — build state carries s727's clean 8287-job
verdict; close-out re-verifies. The two wrapper kills are logged in the
feed (`stuck loop_cycle_727_728`) with checkpoint verdicts; stepwise
end (462s) + deploy (verified live, 653 journals) + warm start (154s)
all completed. prop-2026-07-23-001 (meta-review drift, L2) remains open
for Mischa alongside -07-05-002, -07-11-001, -07-12-001.

## Files modified

`META/st-a7-path-b-program-2026-07-23.md` (NEW — the banked program),
`JOURNAL/session-728.md` + SVG pair. No Lean changes.

## Activity log highlights

- `session_start 728` — the scoping-brick plan.
- `stuck loop_cycle_727_728` — the wrapper-kill checkpoint (×2, state
  verified consistent both times).
- `insight riemann_pillar_blockers` — all three are ledger-kind, gated
  on prop-2026-07-11-001, not mathematics.
- `discovery st_a7_path_b` — the clamp program: both PVM axioms fall;
  BK endgame is Nelson-only.
