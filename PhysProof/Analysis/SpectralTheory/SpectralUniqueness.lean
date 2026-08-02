/- @dashboard
id: spectral_measure_uniqueness
label: Spectral Measure Uniqueness
phase: 1
difficulty: very-hard
blocks:
blockedBy: borel_pvm
desc: Stage 4 of the spectral general-case program. Opens with a kernel-checked statement finding — uniqueness FAILS at the landed scalar grade (RepresentsB): the Dirac Borel PVMs at +1 and -1 both represent the identity operator, and the negation pushforward doubles every asymmetric witness. Defines the repaired weak-operator grade RepresentsBW (scalar clauses + first-moment tie on the domain), proves it kills the mirror witness, and — since s775 — proves EXISTENCE at the repaired grade (spectral_existsBW, via the §16 first-moment chain, pure kernel set). Uniqueness (spectral_uniqueBW, bank route (ii)) is the remaining typed sorry.
relevance: The bank (META/spectral-general-case-program-2026-07-23.md) priced Stage 4 against full Option C, whose first-moment clause s772 deliberately withheld from RepresentsB as unproved. This file is the s742 pattern applied at stage scale — fix the statement before the code: the exists-unique front theorem is FALSE over RepresentsB and lives one grade up. Route (ii) for spectral_uniqueBW is pre-registered in the bank; the existence brick reduces by polarization to the diagonal first moment of the constructed lift.
ref: META/spectral-general-case-program-2026-07-23.md, BoundedTransformLift.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.6 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Rudin, Real and Complex Analysis, 3rd ed., Thm 2.14 (RMK) | https://doi.org/10.1007/978-3-642-61715-9 | source
---
# Spectral measure uniqueness (Stage 4): the statement finding, and the repaired grade

Uniqueness of the representing Borel PVM fails at scalar grade — kernel-checked
counterexample — and is restored at the weak-operator grade `RepresentsBW`.
-/

/- NARRATIVE
Stage 4 of the spectral general-case program was banked as "uniqueness at
Borel grade": the front theorem `spectral_theoremB : ∃! E, RepresentsB T hsa E`.
The session-774 pricing recheck — the five-for-five discipline the arc's own
journals mandate — found the statement is FALSE as banked. `RepresentsB`
(landed s772) carries exactly two clauses, the domain characterization and the
energy identity, and both only ever see the scalar measures through `λ²`.
Squaring forgets signs: pushing any representing PVM forward along `t ↦ −t`
preserves both clauses, so every witness asymmetric about the origin doubles.
The concrete two-witness pair is the identity operator with the Dirac PVMs at
+1 and −1.

The repair is the clause s772 deliberately withheld because it was unproved:
the first-moment tie `⟪Tx, y⟫ = ∫ λ dμ_{x,y}`, stated here with BOTH states in
the domain (with `y` free in `H` the four polarization integrals can silently
degenerate to Bochner-junk `0` off the domain, making the clause false at the
intended witness — a second statement near-miss caught at design time).
`RepresentsBW` = `RepresentsB` + that clause. This file proves the repaired
grade actually discriminates — the mirror Dirac witness FAILS it — and states
the honest Stage-4/5 targets over it as typed sorrys: existence (the
polarization-reduced diagonal first moment of the constructed lift) and
uniqueness (the bank's route (ii): resolvent left-inverse at BorelPVM grade →
resolvent-algebra agreement → C₀ density → bounded-continuous agreement → D3
port → polarization → projection extensionality).
-/

/- REFERENCES
[1] Reed, M., Simon, B., "Methods of Modern Mathematical Physics I: Functional
    Analysis", Academic Press (1972), Thm VIII.6 — uniqueness of the spectral
    resolution for an unbounded self-adjoint operator.
    doi:10.1016/B978-0-12-585001-8.X5001-6
[2] Schmüdgen, K., "Unbounded Self-adjoint Operators on Hilbert Space",
    Springer GTM 265 (2012), Thm 5.8 — the spectral theorem, Borel-grade
    statement and uniqueness. doi:10.1007/978-94-007-4753-1
[3] Rudin, W., "Real and Complex Analysis", 3rd ed., McGraw-Hill (1987),
    Thm 2.14 — Riesz–Markov–Kakutani, the construction underlying the
    existence witness. doi:10.1007/978-3-642-61715-9 (German ed.)
-/

import PhysProof.Analysis.SpectralTheory.BoundedTransformLift
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import Mathlib.Util.AssertNoSorry

open MeasureTheory Set
open scoped ENNReal

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-! ## The identity operator, as an unbounded operator

The cheapest everywhere-defined self-adjoint operator — the concrete stage on
which scalar-grade non-uniqueness is exhibited. -/

namespace UnboundedOperator

/-- The identity, wrapped as an `UnboundedOperator` with domain `⊤` via
`ofContinuousLinearMap`. Its second moment is total: `‖idOp x‖ = ‖x‖`, so a
representing measure at scalar grade only has to put the right mass at the
right *distance* from the origin — which side is invisible. That degeneracy
is what `representsB_not_unique` exhibits. -/
noncomputable def idOp : UnboundedOperator H :=
  ofContinuousLinearMap 1

/-- The identity operator is self-adjoint (the bounded-to-unbounded bridge at
the identity CLM, which is self-adjoint in the star algebra sense). -/
theorem idOp_isSelfAdjoint : (idOp (H := H)).IsSelfAdjoint :=
  ofContinuousLinearMap_isSelfAdjoint (_root_.IsSelfAdjoint.one (H →L[ℂ] H))

end UnboundedOperator

/-! ## The Dirac Borel PVM

The atomic PVM concentrated at one point `a : ℝ` — projection `id` on sets
containing `a`, `zero` elsewhere. The minimal nontrivial `BorelPVM` instance,
and (paired with `idOp`) one half of the non-uniqueness witness. -/

namespace BorelPVM

open Classical in
/-- **The Dirac Borel PVM at `a`**: `E(S) = 1` if `a ∈ S`, else `0`. The
σ-additivity law holds because the partial sums are eventually constant — a
disjoint family contains `a` in at most one member. -/
noncomputable def dirac (a : ℝ) : BorelPVM H where
  proj S _ := if a ∈ S then OrthogonalProjection.id else OrthogonalProjection.zero
  proj_empty := by simp
  proj_univ := by simp
  proj_inter := by
    intro S T hS hT
    by_cases haS : a ∈ S <;> by_cases haT : a ∈ T <;>
      simp [Set.mem_inter_iff, haS, haT, OrthogonalProjection.id,
        OrthogonalProjection.zero]
  proj_iUnion_disjoint := by
    intro f hf hdisj x
    by_cases ha : a ∈ ⋃ i, f i
    · obtain ⟨i₀, hi₀⟩ := Set.mem_iUnion.mp ha
      have hnot : ∀ j, j ≠ i₀ → a ∉ f j := by
        intro j hj haj
        exact Set.disjoint_left.mp (hdisj hj) haj hi₀
      have hstab : ∀ n, i₀ + 1 ≤ n →
          (Finset.range n).sum
            (fun i => ((if a ∈ f i then OrthogonalProjection.id
              else OrthogonalProjection.zero (H := H)).toClm x)) = x := by
        intro n hn
        rw [Finset.sum_eq_single i₀]
        · rw [if_pos hi₀]; simp [OrthogonalProjection.id]
        · intro j _ hj
          rw [if_neg (hnot j hj)]; simp [OrthogonalProjection.zero]
        · intro hi₀n
          exact absurd (Finset.mem_range.mpr (by omega)) hi₀n
      have htarget :
          ((if a ∈ ⋃ i, f i then OrthogonalProjection.id
            else OrthogonalProjection.zero (H := H)).toClm x) = x := by
        rw [if_pos ha]; simp [OrthogonalProjection.id]
      rw [htarget]
      exact tendsto_atTop_of_eventually_const hstab
    · have hnone : ∀ i, a ∉ f i := by
        intro i hai
        exact ha (Set.mem_iUnion.mpr ⟨i, hai⟩)
      have hzero : ∀ n, (Finset.range n).sum
          (fun i => ((if a ∈ f i then OrthogonalProjection.id
            else OrthogonalProjection.zero (H := H)).toClm x)) = 0 := by
        intro n
        apply Finset.sum_eq_zero
        intro j _
        rw [if_neg (hnone j)]; simp [OrthogonalProjection.zero]
      have htarget :
          ((if a ∈ ⋃ i, f i then OrthogonalProjection.id
            else OrthogonalProjection.zero (H := H)).toClm x) = 0 := by
        rw [if_neg ha]; simp [OrthogonalProjection.zero]
      rw [htarget]
      exact tendsto_atTop_of_eventually_const (fun n (_ : 0 ≤ n) => hzero n)

/-- The scalar spectral measure of the Dirac PVM is the mass `‖x‖²` at the
point `a`: the Born-rule distribution of a state against `dirac a` is a
point-mass, whatever the state. -/
theorem scalarPVMMeasureB_dirac (a : ℝ) (x : H) :
    scalarPVMMeasureB (dirac a) x
      = (ENNReal.ofReal (‖x‖ * ‖x‖)) • Measure.dirac a := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasureB_apply _ x S hS, Measure.smul_apply,
    Measure.dirac_apply' a hS]
  by_cases ha : a ∈ S
  · simp [dirac, ha, OrthogonalProjection.id, Set.indicator_of_mem]
  · simp [dirac, ha, OrthogonalProjection.zero, Set.indicator_of_notMem]

/-- Every ℂ-valued symbol integrates against the Dirac scalar measure to
`‖x‖² · f a`. -/
theorem integral_scalarPVMMeasureB_dirac (a : ℝ) (x : H) (f : ℝ → ℂ) :
    ∫ t, f t ∂(scalarPVMMeasureB (dirac a) x) = (‖x‖ * ‖x‖ : ℝ) • f a := by
  rw [scalarPVMMeasureB_dirac, integral_smul_measure, integral_dirac,
    ENNReal.toReal_ofReal (mul_self_nonneg _)]
  rfl

/-- **The off-diagonal spectral integral of the Dirac PVM is
`f(a) · ⟪x, y⟫`** — the four-diagonal polarization combination collapses to
the polarization identity for the inner product itself. This is the engine
behind both halves of the sign-discrimination story below: at `a = 1` it
*verifies* the first-moment tie for the identity operator, at `a = −1` it
*refutes* it. -/
theorem offDiagIntegralB_dirac (a : ℝ) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB (dirac a) f x y = f a * @inner ℂ H _ x y := by
  simp only [offDiagIntegralB, integral_scalarPVMMeasureB_dirac]
  rw [@inner_eq_sum_norm_sq_div_four ℂ]
  simp only [RCLike.I_to_complex, RCLike.real_smul_eq_coe_mul]
  push_cast
  ring

end BorelPVM

/-! ## Stage 4, part 1 — non-uniqueness at scalar grade

Three kernel-checked facts: the Dirac PVMs at `±1` both represent `idOp` at
scalar grade; the negation pushforward preserves `RepresentsB` for EVERY
operator and witness; and therefore the exists-unique front theorem the bank
scheduled for Stage 5 is false over `RepresentsB`. -/

namespace BoundedTransformLift

open UnboundedOperator BorelPVM

/-- **The Dirac PVM at any `a` with `a² = 1` represents the identity operator
at scalar grade.** Both clauses of `RepresentsB` see the point-mass only
through `λ²`, which cannot tell `+1` from `−1`. -/
theorem representsB_dirac_idOp (a : ℝ) (ha : a ^ 2 = 1) :
    RepresentsB idOp idOp_isSelfAdjoint (dirac (H := H) a) := by
  constructor
  · intro x
    constructor
    · intro _
      rw [scalarPVMMeasureB_dirac]
      exact (integrable_dirac enorm_lt_top).smul_measure ENNReal.ofReal_ne_top
    · intro _
      simp [idOp, UnboundedOperator.ofContinuousLinearMap]
  · intro x
    rw [scalarPVMMeasureB_dirac, integral_smul_measure, integral_dirac,
      ha, ENNReal.toReal_ofReal (mul_self_nonneg _)]
    show ‖x.1‖ * ‖x.1‖ * 1 = ‖(1 : H →L[ℂ] H) x.1‖ ^ 2
    simp [sq]

/-- **The negation pushforward preserves scalar-grade representation** — for
every operator, every self-adjointness witness, every representing PVM. This
is the general mechanism behind non-uniqueness: both `RepresentsB` clauses
factor through `λ²`, and `(−λ)² = λ²`. Any representing PVM not symmetric
about the origin therefore has a distinct mirror twin representing the same
operator. -/
theorem representsB_negPushforward {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (h : RepresentsB T hsa E) :
    RepresentsB T hsa (E.pushforward (fun t => -t) measurable_neg) := by
  obtain ⟨h1, h2⟩ := h
  have hg2 : Measurable fun lam : ℝ => lam ^ 2 := by fun_prop
  constructor
  · intro x
    rw [h1 x, BorelPVM.scalarPVMMeasureB_pushforward]
    have hmap := integrable_map_measure (μ := E.scalarPVMMeasureB x)
      (f := fun t : ℝ => -t) (g := fun lam : ℝ => lam ^ 2)
      hg2.aestronglyMeasurable measurable_neg.aemeasurable
    simp only [Function.comp_def, neg_sq] at hmap
    exact hmap.symm
  · intro x
    have hcov := BorelPVM.integral_scalarPVMMeasureB_pushforward_of_measurable
      E (fun t : ℝ => -t) measurable_neg (↑x : H)
      (g := fun lam : ℝ => lam ^ 2) hg2
    simp only [neg_sq] at hcov
    exact hcov.trans (h2 x)

/-- **Non-uniqueness at scalar grade** (session 774 statement finding). The
front theorem the bank scheduled for Stage 5, `∃! E, RepresentsB T hsa E`, is
FALSE: the identity operator is represented at scalar grade by both the Dirac
PVM at `+1` and the Dirac PVM at `−1`, which differ on the band `{1}`.

Uniqueness of the spectral resolution is real mathematics (Reed & Simon
Thm VIII.6) — but it is a theorem about a *stronger* predicate than the
scalar grade. The repaired grade is `RepresentsBW` below. -/
theorem representsB_not_unique [Nontrivial H] :
    ∃ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E₁ E₂ : BorelPVM H),
      RepresentsB T hsa E₁ ∧ RepresentsB T hsa E₂ ∧ E₁ ≠ E₂ := by
  refine ⟨idOp, idOp_isSelfAdjoint, dirac 1, dirac (-1),
    representsB_dirac_idOp 1 (by norm_num),
    representsB_dirac_idOp (-1) (by norm_num), ?_⟩
  intro heq
  obtain ⟨x₀, hx₀⟩ := exists_ne (0 : H)
  have happ := congrArg
    (fun E : BorelPVM H =>
      (E.proj {1} (measurableSet_singleton 1)).toClm x₀) heq
  simp only [dirac, Set.mem_singleton_iff] at happ
  norm_num [OrthogonalProjection.id, OrthogonalProjection.zero] at happ
  exact hx₀ happ

/-! ## Stage 4, part 2 — the repaired grade `RepresentsBW`

The clause that restores uniqueness is the first-moment (weak-operator) tie —
Option C's clause (2), which s772 deliberately withheld from `RepresentsB`
because it was unproved at the constructed lift. Stating it costs nothing and
makes the honest Stage-4/5 targets statable; proving it at the lift is the
next brick. -/

/-- **Weak-operator-grade representation** (the s148 "Option C" statement,
both clauses): scalar-grade representation PLUS the first-moment tie
`⟪Tx, y⟫ = ∫ λ dμ_{x,y}` for `x, y ∈ D(T)`, with the right-hand side the
four-diagonal polarization combination `offDiagIntegralB`.

**Why `y` ranges over the domain, not `H`.** `offDiagIntegralB` is a
combination of four Bochner integrals against the diagonal measures at
`x ± y` and `x ± iy`. For `y` outside `D(T)` those states leave the domain,
their first moments need not converge, and the Bochner convention silently
returns `0` — the clause would then be *false at the intended witness*. On
`D(T) × D(T)` every polarization state stays in the domain (a subspace), and
clause (1) of the scalar grade makes each first moment finite (`|λ| ≤ 1 + λ²`
against a finite measure with finite second moment). Nothing is lost for
uniqueness: for a bounded band `S`, clause (1) puts `E(S)v` in `D(T)` for
EVERY `v : H`, so the route-(ii) resolvent argument lives entirely inside
`D(T) × D(T)`.

The `hsa` parameter is carried for signature uniformity with the
representation-predicate family (`PVMRepresents`, `PVMRepresentsC`,
`RepresentsC`, `RepresentsB`) — explicit binder, per the s772 lesson on
variable-inclusion. -/
def RepresentsBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) : Prop :=
  RepresentsB T hsa E ∧
  ∀ (x y : T.domain),
    @inner ℂ H _ (T.toFun x) (↑y : H)
      = BorelPVM.offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)

/-- **The repaired grade is inhabited**: the Dirac PVM at `+1` represents the
identity operator at weak-operator grade. The first-moment tie holds with
value `1 · ⟪x, y⟫`. -/
theorem representsBW_dirac_one_idOp :
    RepresentsBW idOp idOp_isSelfAdjoint (dirac (H := H) 1) := by
  refine ⟨representsB_dirac_idOp 1 (by norm_num), ?_⟩
  intro x y
  rw [BorelPVM.offDiagIntegralB_dirac]
  show @inner ℂ H _ ((1 : H →L[ℂ] H) x.1) (↑y : H) = _
  simp

/-- **The repaired grade discriminates**: the mirror Dirac witness at `−1`
FAILS weak-operator-grade representation of the identity. The first-moment
tie sees the sign that `λ²` erased — this is the kernel-checked verification
that `RepresentsBW` actually repairs the non-uniqueness defect exhibited by
`representsB_not_unique`, rather than merely adding a clause. -/
theorem not_representsBW_dirac_neg_idOp [Nontrivial H] :
    ¬ RepresentsBW idOp idOp_isSelfAdjoint (dirac (H := H) (-1)) := by
  rintro ⟨-, htie⟩
  obtain ⟨x₀, hx₀⟩ := exists_ne (0 : H)
  have hx₀' : x₀ ∈ (idOp (H := H)).domain := by
    simp [idOp, UnboundedOperator.ofContinuousLinearMap]
  have h := htie ⟨x₀, hx₀'⟩ ⟨x₀, hx₀'⟩
  rw [BorelPVM.offDiagIntegralB_dirac] at h
  have hlhs : @inner ℂ H _ ((idOp (H := H)).toFun ⟨x₀, hx₀'⟩) x₀
      = @inner ℂ H _ x₀ x₀ := by
    show @inner ℂ H _ ((1 : H →L[ℂ] H) x₀) x₀ = _
    simp
  rw [hlhs] at h
  push_cast at h
  have hinner : @inner ℂ H _ x₀ x₀ = 0 := by linear_combination h / 2
  exact hx₀ (inner_self_eq_zero.mp hinner)

/-! ## Stage 4, part 3 — existence closed at the repaired grade; uniqueness open

Both targets are stated over `RepresentsBW` — the grade at which the
exists-unique front theorem is the true classical statement (Reed & Simon
Thm VIII.6, Schmüdgen Thm 5.8). Existence closed in s775 via the §16
first-moment chain of `BoundedTransformLift.lean`; uniqueness remains the
genuinely open Stage-4 leg. -/

/-- **The constructed lift represents at weak-operator grade** (s775).

The scalar clauses are `spectral_existsB`'s pair (s772); the first-moment
clause is `inner_toFun_eq_offDiagIntegralB` (§16 of the lift file, s775) —
proved with NO truncation ladder: the density law turns the unbounded
symbol into `t·√(1 − t²)`, bounded, and the RMK identity applies directly. -/
theorem representsBW_lift (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    RepresentsBW T hsa (spectralBorelPVMUnbounded T hsa) :=
  ⟨⟨fun x => mem_domain_iff_integrable_sq T hsa x,
    fun x => energy_identity T hsa x⟩,
   fun x y => inner_toFun_eq_offDiagIntegralB T hsa x y⟩

/-- **Weak-operator-grade existence** — the Stage-4 existence half, CLOSED
(s775): every unbounded self-adjoint operator has a Borel PVM representing
it at the grade that reads signs. Companion to `spectral_existsB` (scalar
grade, s772); the witness is the same constructed lift. -/
theorem spectral_existsBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃ E : BorelPVM H, RepresentsBW T hsa E :=
  ⟨spectralBorelPVMUnbounded T hsa, representsBW_lift T hsa⟩

/-- **UNCONDITIONAL weak-operator-grade uniqueness — OPEN. The genuine
Stage-4 leg.**

Route (ii), pre-registered in the program bank: resolvent left-inverse at
BorelPVM grade (D4 re-plumb, dodging the legacy transitive sorry through
`integralBounded_indicatorBdd_tendsto`) → resolvent-algebra agreement →
Stone–Weierstrass / C₀ density → bounded-continuous agreement → the D3
`scalarMeasure_eq_of_bounded_integrals_agree` port → polarization →
`OrthogonalProjection.ext_of_diag_inner`. The first-moment clause supplies
the measure-level tie `dμ_{Tx,v} = λ · dμ_{x,v}` on bands (via clause (1),
which puts `E(S)v` in the domain for bounded `S`), which is what the
resolvent leg consumes.

The scalar-grade analogue of this statement is FALSE
(`representsB_not_unique`) — the strengthened hypothesis is not decorative. -/
theorem spectral_uniqueBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂) :
    E₁ = E₂ := by
  sorry
  -- NOTE: session 774 (Stage-4 opening). Bank route (ii), priced 550-900 LOC
  -- over 1.5-2.5 sessions BEFORE the s774 statement repair; re-price at the
  -- first uniqueness brick. The pre-registered sub-risk is the
  -- resolvent-algebra → C₀ leg; named fallback is route (i) Stieltjes
  -- inversion (~500-800 LOC).

end BoundedTransformLift

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

-- The Dirac PVM projects to the identity exactly on bands containing its atom.
example (x : H) :
    ((BorelPVM.dirac (H := H) 1).proj {1}
      (measurableSet_singleton 1)).toClm x = x := by
  simp [BorelPVM.dirac, OrthogonalProjection.id]

example (x : H) :
    ((BorelPVM.dirac (H := H) (-1)).proj {1}
      (measurableSet_singleton 1)).toClm x = 0 := by
  norm_num [BorelPVM.dirac, OrthogonalProjection.zero]

-- The scalar measure of the Dirac PVM has total mass ‖x‖² and second moment
-- ‖x‖² at a = ±1 — exactly what RepresentsB checks, sign-blind.
example (x : H) :
    ∫ lam, lam ^ 2
      ∂(BorelPVM.scalarPVMMeasureB (BorelPVM.dirac (H := H) (-1)) x)
    = ‖x‖ * ‖x‖ := by
  rw [BorelPVM.scalarPVMMeasureB_dirac, integral_smul_measure, integral_dirac,
    ENNReal.toReal_ofReal (mul_self_nonneg _)]
  norm_num

-- The first moment at −1 carries the sign the second moment erased.
example (x : H) :
    ∫ lam : ℝ, lam
      ∂(BorelPVM.scalarPVMMeasureB (BorelPVM.dirac (H := H) (-1)) x)
    = -(‖x‖ * ‖x‖) := by
  rw [BorelPVM.scalarPVMMeasureB_dirac, integral_smul_measure, integral_dirac,
    ENNReal.toReal_ofReal (mul_self_nonneg _)]
  norm_num

-- The two-witness pair, projected back out of the existential: scalar grade
-- accepts the mirror witness…
example [Nontrivial H] :
    BoundedTransformLift.RepresentsB UnboundedOperator.idOp
      UnboundedOperator.idOp_isSelfAdjoint (BorelPVM.dirac (H := H) (-1)) :=
  BoundedTransformLift.representsB_dirac_idOp (-1) (by norm_num)

-- …and weak-operator grade refuses it.
example [Nontrivial H] :
    ¬ BoundedTransformLift.RepresentsBW UnboundedOperator.idOp
      UnboundedOperator.idOp_isSelfAdjoint (BorelPVM.dirac (H := H) (-1)) :=
  BoundedTransformLift.not_representsBW_dirac_neg_idOp

end Probes

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedTransformLift.spectral_existsBW
end PhysProof
-- ============================================================
