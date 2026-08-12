# Session 821 — 2026-08-12

## Goal

Loop iteration 2. The objective came from s820's own journal, which named the
next step and — unusually — forbade estimating it first:

> Start by reading `BoundedBorelIntegration`'s `stepApprox` and asking whether
> the `gapCell` argument transfers or needs restating. **No size estimate offered
> on purpose.**

The target: port the spectral-Laplace brick from the all-sets PVM grade to the
Borel grade. Not cosmetic — the all-sets grade is what forces the explicit `Eall`
extension hypothesis on `schwingerTwoPoint_decay`, and that hypothesis has a real
set-theoretic cost: under CH at continuous spectrum no such extension need exist
(Banach–Kuratowski, s733). The s797 audit surfaced that cost honestly by making
it explicit; removing it needs the Borel grade.

**Outcome: the port landed in one sitting. Seven new declarations, all pure
kernel, and the Wightman-level decay statement now exists with no `Eall`
parameter and no `hres` tie at all.** Full build clean, 8680 jobs.

## What we proved

| Declaration | Content |
|---|---|
| `BorelPVM.norm_laplaceKernelC_le_one` | the flat `∀ t, ‖f t‖ ≤ C` bound shape `integralBoundedB` consumes |
| `BorelPVM.laplaceKernelC_le_on_gapCellB` | per-cell bound at Borel grade |
| `BorelPVM.norm_inner_stepApprox_laplaceKernelC_le` | per-level gap estimate |
| `BorelPVM.spectralLaplaceB` | the transform over a `BorelPVM`, via `integralBoundedB` |
| `BorelPVM.norm_spectralLaplaceB_le_of_gapped` | **`‖⟨v, e^{−τP₀}v⟩‖ ≤ e^{−Δτ}‖v‖²`**, no extension |
| `schwingerTwoPointB` | two-point Schwinger function over the theory's own Borel measure |
| `schwingerTwoPointB_decay` | **the decay estimate with no `Eall`, no `hres`** |
| `exists_gapped_vector_schwingerTwoPointB_decay` | nonvacuity, now unconditional |

Every one returns `[propext, Classical.choice, Quot.sound]`. Pinned by 4
`assert_no_sorry` + 4 `assert_pure_kernel` guards, so "the CH residue is gone" is
a build invariant rather than a sentence in a docstring.

The contrast is the point. `#print axioms` on the two Wightman-level statements:

- `schwingerTwoPoint_decay` (s711/s797) — takes `Eall` and `hres`, and carries
  `weighted_stepFun_L2_convergence`, refuted in s800/s801.
- `schwingerTwoPointB_decay` (s821) — takes neither, carries neither.

Between s820 and s821 both documented costs of this brick have left the
statement rather than being disclosed in it.

## What we advanced but didn't complete

- **The old chain is still there and still should be.** `laplaceKernelC_eq_laplaceKernel_of_nonneg`
  shows the two kernels agree on `[0,∞)`, but agreement of kernels on a set is
  not agreement of operators — that needs `E` supported in `[0,∞)`, and
  `WightmanTheory` does not tie `spectralMeasureH` to the spectrum condition.
  Retiring `spectralLaplace` / `schwingerTwoPoint` is a separate, named step
  gated on that tie.
- **`Wightman_massGap_implies_OS_massGap` remains open and untouched**, for the
  same reason as s820: this is the two-point Laplace fragment, not the
  forward-tube analytic continuation.

## What worked / what didn't

- **WORKED — obeying my own instruction not to price the job first.** s820 refused to estimate this port and named the single question the size turns on. Reading `BoundedBorelIntegration.stepApprox` answered it in about two minutes: the dyadic grid is *literally the same formula* at both grades (`(-n·2ⁿ + k)/2ⁿ`, cells `[val, val + 2⁻ⁿ)`), so `dyadicVal`, `ico_dyadic_disjoint`, `ico_interval_eq` and the whole gap argument transfer verbatim. Had I priced it in s820 I would have said multi-session.
- **WORKED — four probes before any arc, and the two riskiest first.** Probe A (a cell acting on a gapped vector through its gap-restricted part, at Borel grade with the `MeasurableSet` argument threaded) and probe B (unfolding the Borel `stepApprox` into an explicit sum) both compiled first try, and those two passing is what turned "the port looks feasible" into "the port is real".
- **WORKED — grepping the target grade for the shape I needed, including private declarations.** The Borel Bessel bound already existed, fully proved, as `sum_norm_sq_proj_le_of_disjoint`. It was `private`. That is a one-word diff and it is exactly what PROTOCOLS.md § Private Lemma Convention already prescribes.
- **DIDN'T WORK — assuming unqualified helper names resolve across namespaces.** `ico_interval_eq` and `ico_dyadic_disjoint` live in `ProjectionValuedMeasure`; inside `namespace BorelPVM` they need qualifying. One build cycle lost, and the *only* error in the whole port.
- **DIDN'T WORK, in the sense of being unnecessary — my mental model of what makes a grade port expensive.** I expected the measurability obligations to be the friction. They are the cheapest part: `Ico` and `Ici` are both measurable, so every obligation discharges by construction and the proof text barely changes.

## Proof patterns discovered

**`private` is a cross-file wall, and from outside it is indistinguishable from
absence.**

This is the s150 lesson (an agent lost to an inaccessible private lemma) arriving
from the opposite direction. Nothing was lost here — the cost was a *mispricing*.
A port whose only structural gap is a visibility keyword reads, from outside the
file, as a port with a missing lemma, and gets estimated accordingly.

*How to apply:* when estimating whether a result transfers to another grade or
module, grep the target for the shape you need **including `private`
declarations**. The difference between "does not exist" and "exists but is
private" is one word of diff and, apparently, several sessions of perceived
difficulty.

## Difficulty calibration

- `BorelPVM.norm_inner_stepApprox_laplaceKernelC_le`: rated hard (the port's whole risk — I expected `gapCell` to need restating around the `MeasurableSet` argument and the Bessel bound to need building), actually easy — the grid is identical, so the proof is the all-sets one with two names qualified and one measurability argument threaded.
- `BorelPVM.spectralLaplaceB` + `norm_spectralLaplaceB_le_of_gapped`: rated medium, actually easy — `integralBoundedB` wants the flat `∀ t, ‖f t‖ ≤ C` shape instead of the existential, which is one four-line lemma; the limit argument transferred unchanged.
- `schwingerTwoPointB_decay`: rated medium (expected to need a bridge from the theory's measure to whatever the brick was stated over), actually trivial — `qft.spectralMeasureH.pvm` has *been* a `BorelPVM` since s797. Nothing but the brick's grade was ever in the way.
- Whole port: rated hard at multi-session in s820's own words ("real work, not a retype"), actually medium at one sitting. **The estimate I deliberately withheld would have been wrong, which is the fifth consecutive instance and the reason I withheld it.**

## Literature

- **Osterwalder & Schrader**, Commun. Math. Phys. **31** (1973) 83 / **42** (1975) 281.
  The reconstruction context; the non-negative spectrum their theorem produces is
  what makes the clamp physically invisible. Overview:
  [Osterwalder–Schrader axioms (MathWorld)](https://mathworld.wolfram.com/Osterwalder-SchraderAxioms.html).
- **Projection-valued measures and the Borel functional calculus.** The
  construction this port lives in — simple functions `f = Σ αⱼ 𝟙_{Aⱼ} ⇒ Φ(f) = Σ αⱼ E(Aⱼ)`
  extended by uniform approximation — is standard; see
  [The functional calculus approach to the spectral theorem, arXiv:2003.06130](https://arxiv.org/pdf/2003.06130)
  and [Haase, *Lectures on Functional Calculus*](https://www.mathematik.tu-darmstadt.de/media/analysis/lehrmaterial_anapde/hallerd/ISem21complete.pdf).
  The textbook treatment defines a PVM on the **Borel** σ-algebra as a matter of
  course; PhysProof's all-sets grade was a formalization convenience, and this
  port is the tree catching up to the standard definition. Background:
  [PVM (Wikipedia)](https://en.wikipedia.org/wiki/Projection-valued_measure),
  [A general theory of operator-valued measures, arXiv:2410.19306](https://arxiv.org/html/2410.19306v1).
- **Why the all-sets grade was a genuine hazard and not pedantry.** A projection
  *valued* measure defined on **all** subsets of ℝ is subject to the same
  obstruction as a real-valued one: Banach–Kuratowski (1929) shows that under CH
  no nontrivial countably-additive measure exists on the full power set of a set
  of continuum cardinality. That is the s733 finding this port's `Eall`
  hypothesis was making visible, and why removing the hypothesis — rather than
  documenting it — is the honest end state.

## Formalization insights

**What Lean forced precision on.** "The same theorem at the Borel grade" sounds
like a retype, and mostly it is — but Lean makes visible exactly which parts are
*not*. Three things had to be supplied rather than copied: a measurability proof
for every set handed to `proj` (cheap, `Ico`/`Ici`), a bound in the flat rather
than existential shape (`integralBoundedB` vs `integralBounded` take different
hypothesis forms for the same fact), and a Bessel bound at the target grade. Only
the third was potentially real work, and it turned out to be a visibility keyword.

**What was surprising.** The measurability obligations — the thing I had named in
s820 as the reason this was "real work, not a retype" — are the *cheapest* part
of the port. What I had actually been unable to see was not their difficulty but
their triviality, and there is no way to tell those apart without opening the file.
That is a sharper form of s820's own finding: I keep collapsing "I cannot see
through this" into "this is hard", and they are different claims.

## In plain language

A projection-valued measure is the instruction book a quantum observable uses to
answer "did the measurement land in this range?" — hand it a set of possible
readings, it hands back a projection. This library used to let you ask that
question about **any** set of readings whatsoever, which is more generous than it
sounds: a 1929 theorem of Banach and Kuratowski says that, under a standard
assumption about the sizes of infinite sets, no consistent way of measuring
*every* subset of the line exists at all. So a theorem that quietly needed such
an all-encompassing instruction book might be describing something that cannot
exist.

An earlier session noticed this and did the honest thing: rather than hide the
assumption, it made it a visible precondition — "this holds *provided* such an
instruction book exists" — and wrote down why it could not be removed. Today
removed it. The estimate now holds over the ordinary, well-behaved kind of
instruction book that mathematicians actually use, and the caveat is gone from
the statement rather than explained beneath it.

The pleasant surprise was how little had to change. The two versions turned out
to chop the energy axis into exactly the same intervals; almost everything
carried across untouched, and the one genuinely missing piece already existed a
few files away, marked "internal use only".

Analogy confidence: 79/100
Breaks down where: "no consistent way of measuring every subset exists" is
Banach–Kuratowski under CH and concerns *real-valued* measures; the transfer to
projection-valued ones is the s733 argument, not a quotation of the 1929 theorem.
And "instruction book" flattens the fact that a PVM's outputs are projections
composing multiplicatively on intersections — the structure that makes the whole
gap argument work — into something that sounds like a lookup table.

## How this connects to the mass gap

`hasMassGap Δ` says `E([Δ,∞))` is nontrivial. `schwingerTwoPointB_decay` says a
state that projection fixes has its Euclidean two-point function decaying at
least as fast as `e^{−Δτ}` — spectral condition becomes Euclidean decay rate, the
two-point content of the Wightman→OS transfer.

As of yesterday that implication existed only in a form resting on a refuted
axiom. As of s820 it existed axiom-free but conditional on a set-theoretically
hazardous extension. As of today it holds outright, over the theory's own
spectral measure, with the kernel three and nothing else. The Clay road is no
shorter; the part of it that exists is now load-bearing at both grades.

## What should happen next

1. **Tie `spectralMeasureH` to the spectrum condition** — i.e. prove `E` is
   supported in `[0,∞)` for a Wightman theory. It is the gate on retiring the old
   `spectralLaplace` / `schwingerTwoPoint` chain (kernel agreement is not operator
   agreement without it), it is named in the `laplaceKernel` docstring as already
   missing, and it is small. This is the highest-value next brick in the file.
2. **Sweep for other `private` cross-file walls.** This session's mispricing came
   from one; the same shape could be inflating other "needs building" estimates.
   A mechanical version: for each `private theorem` in `Analysis/`, check whether
   a public sibling of the same shape exists at another grade — the concrete
   pair here was `ProjectionValuedMeasure.sum_norm_sq_proj_disjoint_le` (public)
   against `BorelPVM.sum_norm_sq_proj_le_of_disjoint` (was private).
3. **Sweep for stale "Mathlib-debt" prose on refuted axioms** (carried from
   s820's list, still not done). Any declaration whose closure holds
   `weighted_stepFun_L2_convergence` while its docstring calls it debt is the
   same defect s820 found twice in one file.
4. **`pexp-813-01` remains unrecorded**; `pexp-820-01` rechecks ~s823.
5. **For Mischa:** the queue is 17 — `prop-2026-08-08-006` and `-005` first, then
   `-003` (which now also makes the published done count honest with no code
   change), `-001`, `-002`, and `prop-2026-08-12-011`.

## Open questions

- **Is the all-sets `ProjectionValuedMeasure` grade now retirable project-wide,
  or only here?** This port shows the Borel grade suffices for one brick. The
  general question — how much of `Analysis/UnboundedOperator/` still *needs*
  all-sets — has never been measured, and the answer determines whether s733's
  finding is a local caveat or a standing structural debt.
- **How many `private` declarations are load-bearing for a port nobody has
  attempted?** Unknown, and cheap to measure. The interesting number is not how
  many private lemmas exist but how many have a public consumer waiting at
  another grade.
- **Why did the identical dyadic grid at two grades never get factored?** Both
  `stepApprox` implementations write out the same formula. That duplication is
  what made the port cheap *and* what hid its cheapness; a shared grid definition
  would have made the transfer obvious at a glance.

## Sorry status changes

- Open: 6 → 6 (none closed, none targeted — the ranked pool is unchanged FATIGUED
  walls (`Wightman_massGap_implies_OS_massGap`, `uv_stability`,
  `horizontalLift_exists_unconditional`, `haagKastler_is_lcqft_on_minkowski_unconditional`,
  `latticeGapSurvivesContinuumLimit_unconditional`, `self_verification_chain`);
  this session worked the referent road)
- Permanent: 26 → 26
- Done: unchanged. The s820 finding stands: the scanner publishes 684, the honest
  figure is 682, and the divergence is filed as `prop-2026-08-12-011`.

## Session audit

- Build: **clean, 8680 jobs**
- New declarations: 8 public + 3 private helpers
- Axiom closure of every new declaration: `[propext, Classical.choice, Quot.sound]`
- Guards added: 4 × `assert_no_sorry`, 4 × `assert_pure_kernel`
- Visibility changes: 1 (`sum_norm_sq_proj_le_of_disjoint`, private → public, per
  PROTOCOLS.md § Private Lemma Convention)
- Probes before Lean: 4; build failures during the arc: 1 (unqualified helper names)
- Commits: 1

## Files modified

- `PhysProof/Physics/QFT/Constructive/WickRotation.lean` — the Borel section (+~230 lines)
- `PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean` — one `private` removed

## Activity log highlights

- `proved BorelPVM.norm_spectralLaplaceB_le_of_gapped` — the port; CH residue out
  of the statement
- `calibration borel_port_size` — the estimate I withheld would have been wrong
- `pattern private_is_a_cross_file_wall` — the s150 lesson from the other side
