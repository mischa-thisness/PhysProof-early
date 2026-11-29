---
name: project_road003_u4b_split
description: s895 — road-003 U4b split into i/ii/iii; (i) the rectangular geometry LANDED plus the first constructed W and the odd-loop Haar-point family theorem; (ii) positivity at beta>0 is the remaining hard half
metadata: 
  node_type: memory
  type: project
  originSessionId: 0aeff275-f962-4433-9ee9-d7d9abb06d6b
  modified: 2026-08-31T17:11:11.784Z
---

**s895** — road-003 `U4b` said *"multi-session; split further when picked up"*
and nobody had picked it up **in order to** split it — nine sessions of
declining the ranked #1 with no Lean work. `PlaquetteExpectation.lean` already
named the three ingredients in its module docstring: *"β > 0, real positivity
argument, rectangular-loop geometry"*. The third has no edge to the other two.

**Split (in `.roads.json`, `road.py validate` green):**

- `U4b-i-rectangle-geometry` — **LANDED s895**
- `U4b-ii-positivity-beta-pos` — **LANDED s895**
- `U4b-iii-instance-with-restriction` — open; `road.py next` points here

**Three new modules under `PhysProof/Physics/QFT/Constructive/`:**

- `LatticeRectangle.lean` — `Site d L := Fin d → ZMod L` (periodic *by
  construction*), `Edge`, `rectangleLoop` as `forwardLeg`/`reverseWalk`,
  `loopHolonomy` (plaqHolonomy generalized `Fin 4` → `List`), `IsWalk` +
  `rectangleLoop_isClosed` + the mutation-proved negative control. The
  load-bearing theorem is `loopHolonomy_eq_plaqHolonomy`: the 1×1 rectangle
  **is** the plaquette both existing layers already use.
- `RectangleExpectation.lean` — `wilsonW`, the **first constructed
  `W : ℕ → ℕ → ℝ`** in the tree (`creutzRatio`/`stringTension` had only ever
  been handed hypotheticals). `wilsonW_one_one` = the plaquette expectation;
  `wilsonW_zero_zero = 1` exactly.
- `RectangleHaarPoint.lean` — the s888 center trick for **any** odd loop; see
  [[feedback_wlog_hides_a_question]].

**(ii) IS MATHEMATICALLY CLOSED (s895).** All four obligations of the
single-plaquette route landed the same session:

| obligation | module |
|---|---|
| the normalizer is sign-irrelevant | `GibbsDensityIntegral.lean` |
| `g(0) = 0`, whole odd family | `RectangleHaarPoint.lean` |
| `g′ > 0` as a value | `LoopObservableNondegenerate.lean` |
| `g′` *is* the derivative | `HaarMomentDerivative.lean` |

**The pricing was wrong about where the mathematics sat, not about the
mathematics.** Three of the four were misfiled as analysis because they were
stated against the Gibbs measure, whose `Z⁻¹` is itself a β-dependent integral.
`integral_gibbsMeasure` unfolds it in eleven lines and `partitionZ_pos` (s888)
makes `Z` sign-irrelevant; the question becomes one about product Haar.

**The domination hypothesis was free** — normally where differentiating under
an integral lives or dies. `|f| ≤ 1` (the s888 unitarity entry bound, proved
for an unrelated purpose) makes the bound the *constant* `exp(|β|+1)`.

**The bookkeeping landed too** — `PlaquettePositivity.lean`.
`wilsonGibbsAction_singleton` (for a *one*-plaquette family `S = 1 − f`) and
`plaqIntegrand_eq` (`exp(−βS) = exp(−β)·exp(βf)`, constant factors out) reduce
it to the Haar moment. **`plaqExpectation_pos`: `0 < plaqExpectation {p} β p`
for every `β > 0`** — the `expectation_pos` s888 refuted at `β = 0` and priced
as multi-session. `su2_anchor_zero_at_haar_positive_beyond` puts both halves in
one theorem: the same anchor is exactly `0` at `β = 0` and positive beyond.

**Still NOT an instance of `WilsonLoopExpectation`** — that structure cannot
express a `β > 0` restriction at all, which is (iii), a change to a published
type and therefore a proposal.

Two Mathlib names whose failure modes lie: `strictMono_of_deriv_pos` is in
`Deriv/MeanValue` (not `Calculus/MeanValue`), and `HasDerivAt.exp` without
`SpecialFunctions/ExpDeriv` imported reports *"the environment does not contain
`HasFDerivAtFilter.exp`"* — a missing-**field** error for a missing **import**.

**Open design question for (iii):** `WilsonLoopExpectation` as written **cannot
express** a `β > 0` restriction, which is why s888 called every instance
spec-level data. Whether it should carry β as a field is a change to a
published structure — propose, do not edit.

**Both of that day's open geometry questions were closed the same session.**

- `rectangleLoop_hits_le_one` — the rectangle is **simple** (no link traversed
  twice) for `μ ≠ ν`, `I, J ≤ L`, `L ∤ I`, `L ∤ J`. Control
  `not_hits_le_one_wrapped` is a *witness*, not a mutation: the bound is
  provably false at `J = L`.
- `hits_rectangleLoop_base` / `_dual` — the odd-traversal condition is a
  theorem with hypotheses, not a `decide`. Two witnesses (`(x,μ)` and `(x,ν)`)
  cover every rectangle with `0 < I ≤ L`, `0 < J ≤ L` **except `I = J = L`**.

**What is genuinely open on the geometry:** at `I = J = L` both leg-pairs
coincide and every count the center trick can see is even. Whether the
expectation is nonzero there or merely invisible to the trick needs real Haar
integration — the holonomy is a word in which each link appears once as `U` and
once as `U⁻¹`, non-adjacently, and `E[tr(ABA⁻¹B⁻¹)]` is not zero in general.

**A correction worth remembering:** I first proved the base link's count is even
at `J = L` and wrote into a docstring that this is "a rectangle the argument
genuinely cannot reach". False — the `ν`-link is still hit once. Stating a limit
in the register of a result after proving only one half of it is the same shape
as the hypothesis this module spent the day removing. See
[[feedback_wlog_hides_a_question]].
