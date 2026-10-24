/- @dashboard
id: spectral_measure_uniqueness
label: Spectral Measure Uniqueness
phase: 1
difficulty: very-hard
blocks:
blockedBy: borel_pvm
desc: Stages 4-5 of the spectral general-case program, COMPLETE since s781. Opens with a kernel-checked statement finding — uniqueness FAILS at the landed scalar grade (RepresentsB): the Dirac Borel PVMs at +1 and -1 both represent the identity operator, and the negation pushforward doubles every asymmetric witness. Defines the repaired weak-operator grade RepresentsBW (scalar clauses + first-moment tie on the domain), proves it kills the mirror witness, proves EXISTENCE at the repaired grade (spectral_existsBW, s775, via the §16 first-moment chain), proves UNIQUENESS (spectral_uniqueBW, s781: resolvent agreement on the dense range of T-z, sampled-sum matrix elements, Poisson/Stieltjes inversion of the diagonal measures, per-band projection extensionality), and packages the exists-unique front theorem spectral_theoremB — the honest successor of the legacy spectral_theorem_axiom.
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
grade actually discriminates — the mirror Dirac witness FAILS it — and then
closes both Stage-4/5 targets over it: existence (s775, the
polarization-reduced diagonal first moment of the constructed lift) and
uniqueness (s781, the R-road: A1 vertical split → A2 dense range of `T − z`
via the adjoint domain → A3 resolvent agreement over the R4c left inverse →
B sampled-sum matrix elements → C Poisson/Stieltjes inversion of the
diagonal measures → per-band projection extensionality → `BorelPVM.ext`).
The C₀/Stone–Weierstrass leg of the banked route (ii) was replaced by the
route-(i) Stieltjes-inversion engine at the measure level after the C0
recon found no Mathlib shortcut; everything else is route (ii) as
pre-registered. `spectral_theoremB` packages `∃!` — Stage 5's front
theorem, the honest successor of the legacy `spectral_theorem_axiom`.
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
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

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
representation-predicate family (`PVMRepresents` — deleted s905 — `PVMRepresentsC`,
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

/-! ## Stage 4, part 3 — existence closed at the repaired grade (s775)

Both targets are stated over `RepresentsBW` — the grade at which the
exists-unique front theorem is the true classical statement (Reed & Simon
Thm VIII.6, Schmüdgen Thm 5.8). Existence closed in s775 via the §16
first-moment chain of `BoundedTransformLift.lean`; uniqueness closed in
s781 via the R-road (parts 4–6 below). -/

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

/-! ## Stage 4, part 4 — R4: the resolvent left-inverse (s780)

Route (ii)'s operator-analytic step, over the R0–R3 bounded-Borel
integration layer (`BoundedBorelIntegration.lean`). The chain: bounded
bands sit inside the domain (R4a, via clause (1) + the diagonal
band-restriction law), the first-moment clause localizes to bands (R4b,
via the diagonal band first moment `offDiagIntegralB_id_proj_self`), the
sampled identity operator converges strongly to `T` on the domain (the
tie `S_n(id)x → Tx`, by a Pythagoras + second-moment-oscillation
argument that consumes only the three `RepresentsBW` clauses), and the
level-`n` multiplicativity `S_n((t−z)⁻¹)∘S_n(t−z) = S_n(1) = E([−n,n))`
turns that tie into the left inverse `R_E(z)(T − z)x = x` (R4c). -/

/-- **Modulus bound for the resolvent symbol**: for `t` real and
`Im z ≠ 0`, `‖(t − z)⁻¹‖ ≤ 1/|Im z|` — a real point can approach the
pole no closer than the pole's distance from the axis. This is the `C`
that feeds `integralBoundedB` for the resolvent symbol. -/
theorem resolventSymbol_norm_le {z : ℂ} (hz : z.im ≠ 0) (t : ℝ) :
    ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im| := by
  have h := Complex.abs_im_le_norm ((t : ℂ) - z)
  have him : ((t : ℂ) - z).im = -z.im := by simp
  rw [him, abs_neg] at h
  rw [norm_inv, ← one_div]
  exact one_div_le_one_div_of_le (abs_pos.mpr hz) h

/-- **Uniform continuity of the resolvent symbol** on the reals: the
difference of resolvent values is `|a − b|/(|a−z||b−z|) ≤ |a−b|/Im²z`,
so `δ = ε·Im²z` works — the symbol is Lipschitz with constant
`1/Im²z`. Feeds the `huc` slot of `integralBoundedB`. -/
theorem resolventSymbol_uniformContinuous {z : ℂ} (hz : z.im ≠ 0) :
    UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹) := by
  have hne : ∀ t : ℝ, (t : ℂ) - z ≠ 0 := by
    intro t h
    apply hz
    have him := congrArg Complex.im h
    simpa using him
  have hlow : ∀ t : ℝ, |z.im| ≤ ‖(t : ℂ) - z‖ := by
    intro t
    have h := Complex.abs_im_le_norm ((t : ℂ) - z)
    have him : ((t : ℂ) - z).im = -z.im := by simp
    rwa [him, abs_neg] at h
  rw [Metric.uniformContinuous_iff]
  intro ε hε
  refine ⟨ε * (z.im * z.im), mul_pos hε (mul_self_pos.mpr hz), ?_⟩
  intro a b hab
  rw [dist_eq_norm, inv_sub_inv (hne a) (hne b), norm_div, norm_mul]
  have hD : (0 : ℝ) < ‖(a : ℂ) - z‖ * ‖(b : ℂ) - z‖ :=
    mul_pos (norm_pos_iff.mpr (hne a)) (norm_pos_iff.mpr (hne b))
  rw [div_lt_iff₀ hD]
  have hnum : ‖((b : ℂ) - z) - ((a : ℂ) - z)‖ = |b - a| := by
    rw [show ((b : ℂ) - z) - ((a : ℂ) - z) = (((b - a : ℝ)) : ℂ) from by
        push_cast; ring,
      Complex.norm_real, Real.norm_eq_abs]
  rw [hnum]
  have hDlow : z.im * z.im ≤ ‖(a : ℂ) - z‖ * ‖(b : ℂ) - z‖ :=
    calc z.im * z.im = |z.im| * |z.im| := (abs_mul_abs_self _).symm
      _ ≤ ‖(a : ℂ) - z‖ * ‖(b : ℂ) - z‖ :=
        mul_le_mul (hlow a) (hlow b) (abs_nonneg _) (norm_nonneg _)
  calc |b - a| = dist b a := (Real.dist_eq b a).symm
    _ = dist a b := dist_comm b a
    _ < ε * (z.im * z.im) := hab
    _ ≤ ε * (‖(a : ℂ) - z‖ * ‖(b : ℂ) - z‖) :=
        mul_le_mul_of_nonneg_left hDlow hε.le

/-- **R4a — bounded bands land in the domain**: for a scalar-grade
representing PVM, `E(S)w ∈ D(T)` for every state `w` and every bounded
measurable band `S ⊆ [−N, N]`. Clause (1) reduces membership to
integrability of `λ²` against `μ_{E(S)w}`, the band-restriction law
turns that measure into `μ_w|_S`, and on `S` the symbol `λ²` is bounded
by `N²` against a finite measure. Physically: cutting a state to a
finite energy window always yields a finite-energy state. -/
theorem proj_band_mem_domain (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (h : RepresentsB T hsa E) {S : Set ℝ} (hS : MeasurableSet S)
    {N : ℝ} (hSb : S ⊆ Set.Icc (-N) N) (w : H) :
    (E.proj S hS).toClm w ∈ (T.domain : Set H) := by
  refine (h.1 ((E.proj S hS).toClm w)).mpr ?_
  rw [BorelPVM.scalarPVMMeasureB_proj E w hS]
  refine (integrable_const (N ^ 2)).mono'
    ((continuous_pow 2).aestronglyMeasurable) ?_
  refine MeasureTheory.ae_restrict_of_forall_mem hS (fun t ht => ?_)
  have h1 := hSb ht
  rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg t)]
  exact sq_le_sq' h1.1 h1.2

/-- The identity symbol is integrable against the diagonal measure of
every domain state: clause (1) gives the second moment, and
`|λ| ≤ 1 + λ²` against a finite measure gives the first. -/
theorem integrable_id_of_representsB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (h : RepresentsB T hsa E) (x : T.domain) :
    MeasureTheory.Integrable (fun t : ℝ => t)
      (BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
  have hsq : MeasureTheory.Integrable (fun t : ℝ => t ^ 2)
      (BorelPVM.scalarPVMMeasureB E (↑x : H)) := (h.1 (↑x : H)).mp x.2
  refine ((integrable_const (1 : ℝ)).add hsq).mono'
    measurable_id.aestronglyMeasurable
    (Filter.Eventually.of_forall fun t => ?_)
  simp only [Pi.add_apply]
  rw [Real.norm_eq_abs]
  nlinarith [sq_nonneg (|t| - 1), sq_abs t, abs_nonneg t]

/-- **R4b — the per-band weak tie, general-state orientation**: for
`x ∈ D(T)`, any `w : H`, and a bounded band `S`,
`⟪w, E(S)(Tx)⟫ = conj (offDiagIntegralB E id x (E(S)w))`. The band
projection moves to the other side (self-adjointness), Hermitian
symmetry conjugates, and clause (2) of `RepresentsBW` applies because
R4a puts `E(S)w` in the domain. Conjugation convention: Mathlib's inner
product is conjugate-linear in the FIRST slot, and clause (2) carries
`Tx` in the first slot — moving it to the second costs one `conj`. -/
theorem inner_proj_toFun_eq_conj_offDiagIntegralB
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (x : T.domain) (w : H) {S : Set ℝ}
    (hS : MeasurableSet S) {N : ℝ} (hSb : S ⊆ Set.Icc (-N) N) :
    @inner ℂ H _ w ((E.proj S hS).toClm (T.toFun x)) =
      (starRingEnd ℂ) (BorelPVM.offDiagIntegralB E (fun lam => (lam : ℂ))
        (↑x : H) ((E.proj S hS).toClm w)) := by
  have hmem : (E.proj S hS).toClm w ∈ (T.domain : Set H) :=
    proj_band_mem_domain T hsa E hbw.1 hS hSb w
  have h2 := hbw.2 x ⟨(E.proj S hS).toClm w, hmem⟩
  calc @inner ℂ H _ w ((E.proj S hS).toClm (T.toFun x))
      = @inner ℂ H _ ((E.proj S hS).toClm w) (T.toFun x) :=
        ((E.proj S hS).self_adjoint w (T.toFun x)).symm
    _ = (starRingEnd ℂ) (@inner ℂ H _ (T.toFun x) ((E.proj S hS).toClm w)) :=
        (inner_conj_symm ((E.proj S hS).toClm w) (T.toFun x)).symm
    _ = (starRingEnd ℂ) (BorelPVM.offDiagIntegralB E (fun lam => (lam : ℂ))
          (↑x : H) ((E.proj S hS).toClm w)) := by rw [h2]

/-- **R4b — the per-band weak tie, diagonal orientation** (the form the
strong-tie argument consumes): for `x ∈ D(T)` and a bounded band `S`,
`⟪Tx, E(S)x⟫ = ∫_S λ dμ_x` — real-valued, and supported on the band.
Clause (2) of `RepresentsBW` at the pair `(x, E(S)x)` (in the domain by
R4a), evaluated by the diagonal band first moment
`offDiagIntegralB_id_proj_self`. -/
theorem inner_toFun_proj_self_eq_setIntegral
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (x : T.domain) {S : Set ℝ}
    (hS : MeasurableSet S) {N : ℝ} (hSb : S ⊆ Set.Icc (-N) N) :
    @inner ℂ H _ (T.toFun x) ((E.proj S hS).toClm (↑x : H)) =
      ((∫ t in S, t ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) : ℝ) : ℂ) := by
  have hmem : (E.proj S hS).toClm (↑x : H) ∈ (T.domain : Set H) :=
    proj_band_mem_domain T hsa E hbw.1 hS hSb (↑x : H)
  have h2 := hbw.2 x ⟨(E.proj S hS).toClm (↑x : H), hmem⟩
  rw [h2, BorelPVM.offDiagIntegralB_id_proj_self E (↑x : H) hS
    (integrable_id_of_representsB T hsa E hbw.1 x)]

/-- Per-band second-moment expansion: for `x ∈ D(T)`, a bounded band `S`,
and any sample point `a`,
`‖E(S)(Tx) − a·E(S)x‖² = ‖E(S)(Tx)‖² + ∫_S ((t−a)² − t²) dμ_x`.
The cross term is the diagonal R4b band tie; the quadratic term is the
band mass. At `a = λ_k` on a dyadic cell the integrand is
`≤ (2⁻ⁿ)² − t²` — the per-cell engine of the strong-tie oscillation
argument. -/
private theorem norm_proj_toFun_sub_smul_sq (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (x : T.domain) {S : Set ℝ}
    (hS : MeasurableSet S) {N : ℝ} (hSb : S ⊆ Set.Icc (-N) N) (a : ℝ) :
    ‖(E.proj S hS).toClm (T.toFun x)
        - ((a : ℝ) : ℂ) • (E.proj S hS).toClm (↑x : H)‖
      * ‖(E.proj S hS).toClm (T.toFun x)
        - ((a : ℝ) : ℂ) • (E.proj S hS).toClm (↑x : H)‖
    = ‖(E.proj S hS).toClm (T.toFun x)‖
        * ‖(E.proj S hS).toClm (T.toFun x)‖
      + ∫ t in S, ((t - a) ^ 2 - t ^ 2)
          ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
  have hμ1 : MeasureTheory.Integrable (fun t : ℝ => t)
      (BorelPVM.scalarPVMMeasureB E (↑x : H)) :=
    integrable_id_of_representsB T hsa E hbw.1 x
  -- +- the band tie, collapsed to the projected pair
  have hpq : @inner ℂ H _ ((E.proj S hS).toClm (T.toFun x))
      ((E.proj S hS).toClm (↑x : H))
      = ((∫ t in S, t ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) : ℝ) : ℂ) := by
    rw [← E.inner_proj_collapse (T.toFun x) (↑x : H) hS]
    exact inner_toFun_proj_self_eq_setIntegral T hsa E hbw x hS hSb
  have hexp := norm_sub_sq (𝕜 := ℂ) ((E.proj S hS).toClm (T.toFun x))
    (((a : ℝ) : ℂ) • (E.proj S hS).toClm (↑x : H))
  rw [inner_smul_right, hpq, ← Complex.ofReal_mul, norm_smul] at hexp
  have hre : RCLike.re ((((a * ∫ t in S, t
      ∂(BorelPVM.scalarPVMMeasureB E (↑x : H))) : ℝ) : ℂ))
      = a * ∫ t in S, t ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by simp
  rw [hre] at hexp
  have hq : ‖(E.proj S hS).toClm (↑x : H)‖ * ‖(E.proj S hS).toClm (↑x : H)‖
      = (BorelPVM.scalarPVMMeasureB E (↑x : H) S).toReal := by
    rw [BorelPVM.scalarPVMMeasureB_apply E (↑x : H) S hS,
      ENNReal.toReal_ofReal (mul_self_nonneg _)]
  have hIntEq : ∫ t in S, ((t - a) ^ 2 - t ^ 2)
        ∂(BorelPVM.scalarPVMMeasureB E (↑x : H))
      = a * a * (BorelPVM.scalarPVMMeasureB E (↑x : H) S).toReal
        - 2 * a * ∫ t in S, t ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
    have hfun : (fun t : ℝ => (t - a) ^ 2 - t ^ 2)
        = (fun t : ℝ => a * a - 2 * a * t) := funext fun t => by ring
    rw [hfun, MeasureTheory.integral_sub
        ((integrable_const _).integrableOn)
        ((hμ1.integrableOn).const_mul _),
      MeasureTheory.setIntegral_const, MeasureTheory.integral_const_mul,
      MeasureTheory.measureReal_def, smul_eq_mul]
    ring
  have hna : ‖((a : ℝ) : ℂ)‖ = |a| := by
    rw [Complex.norm_real, Real.norm_eq_abs]
  rw [hIntEq, ← hq]
  rw [hna, mul_pow, sq_abs] at hexp
  simp only [pow_two] at hexp
  linarith [hexp]

/-- The window-vs-sampled second-moment identity at resolution `n`:
`‖E([−n,n))(Tx) − S_n(id)x‖²
  = ‖E([−n,n))(Tx)‖² + Σ_k ∫_{c_k} ((t−λ_k)² − t²) dμ_x` —
Pythagoras over the orthogonal per-cell components
`E(c_k)(Tx) − λ_k·E(c_k)x = E(c_k)(Tx − λ_k·x)` plus the per-cell band
expansion. The middle term is the oscillation payload: `(t−λ_k)² ≤ 4⁻ⁿ`
on the cell, while the `−t²` parts reassemble to the window energy. -/
private theorem window_diff_sq_eq (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (x : T.domain) (n : ℕ) :
    ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)‖
      * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)‖
    = ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
        * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      + Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
          ∫ t in Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
            ((t - ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) ^ 2
              - t ^ 2) ∂(BorelPVM.scalarPVMMeasureB E (↑x : H))) := by
  have hdiff : (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
      - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)
      = Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
          (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (T.toFun x)
          - ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
            • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
                ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
              measurableSet_Ico).toClm (↑x : H)) := by
    rw [BorelPVM.proj_window_apply_eq_sum E n (T.toFun x),
      BorelPVM.stepApprox_apply_dyadic E (fun t => (t : ℂ)) n (↑x : H),
      ← Finset.sum_sub_distrib]
  have hortho : ∀ i ∈ Finset.range (2 * n * 2^n),
      ∀ j ∈ Finset.range (2 * n * 2^n), i ≠ j →
      @inner ℂ H _
        ((E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
          measurableSet_Ico).toClm (T.toFun x)
          - ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
            • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
                ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
              measurableSet_Ico).toClm (↑x : H))
        ((E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
          measurableSet_Ico).toClm (T.toFun x)
          - ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
            • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
                ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
              measurableSet_Ico).toClm (↑x : H)) = 0 := by
    intro i _ j _ hij
    rw [show (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
        measurableSet_Ico).toClm (T.toFun x)
        - ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
          • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (↑x : H)
        = (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
          measurableSet_Ico).toClm (T.toFun x
            - ((((-(n : ℤ) * (2 : ℤ)^n + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
              • (↑x : H)) from by rw [map_sub, map_smul],
      show (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
        measurableSet_Ico).toClm (T.toFun x)
        - ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
          • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (↑x : H)
        = (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
          measurableSet_Ico).toClm (T.toFun x
            - ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
              • (↑x : H)) from by rw [map_sub, map_smul]]
    exact E.inner_proj_disjoint measurableSet_Ico measurableSet_Ico
      (ProjectionValuedMeasure.ico_dyadic_disjoint n _ _
        (fun hcon => hij (by exact_mod_cast add_left_cancel hcon))) _ _
  have hpyth := ProjectionValuedMeasure.norm_sq_sum_orthogonal
    (Finset.range (2 * n * 2^n))
    (fun k =>
      (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
        measurableSet_Ico).toClm (T.toFun x)
        - ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n : ℝ) : ℂ)
          • (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (↑x : H)) hortho
  have hWpyth : ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      = Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
          ‖(E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (T.toFun x)‖
          * ‖(E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm (T.toFun x)‖) := by
    rw [BorelPVM.proj_window_apply_eq_sum E n (T.toFun x)]
    exact ProjectionValuedMeasure.norm_sq_sum_orthogonal _ _
      (fun i _ j _ hij =>
        E.inner_proj_disjoint measurableSet_Ico measurableSet_Ico
          (ProjectionValuedMeasure.ico_dyadic_disjoint n _ _
            (fun hcon => hij (by exact_mod_cast add_left_cancel hcon))) _ _)
  rw [hdiff, hpyth, hWpyth, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl (fun k hk =>
    norm_proj_toFun_sub_smul_sq T hsa E hbw x measurableSet_Ico
      (BorelPVM.dyadic_cell_subset_Icc n (Finset.mem_range.mp hk)) _)

/-- **The strong sampled-identity tie on the domain**: for ANY Borel PVM
representing `T` at weak-operator grade, the dyadic sampled-identity
operators converge strongly to `T` on `D(T)` — `S_n(id)x → Tx`. The
square `‖E([−n,n))(Tx) − S_n(id)x‖²` splits (`window_diff_sq_eq`) into
the window energy of `Tx` (→ `‖Tx‖²` by window exhaustion), an
oscillation term (`≤ 4⁻ⁿ·‖x‖² → 0`), and minus the window second moment
(→ `∫λ²dμ_x = ‖Tx‖²` by the energy clause) — so it squeezes to zero,
consuming ALL three `RepresentsBW` clauses and nothing else. This is the
operator-analytic content of R4: an abstract weak-operator representation
already determines `T`'s action strongly. -/
theorem tendsto_stepApprox_id_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (x : T.domain) :
    Filter.Tendsto
      (fun n => (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H))
      Filter.atTop (nhds (T.toFun x)) := by
  have hμ2 : MeasureTheory.Integrable (fun t : ℝ => t ^ 2)
      (BorelPVM.scalarPVMMeasureB E (↑x : H)) := (hbw.1.1 (↑x : H)).mp x.2
  have hμ1 : MeasureTheory.Integrable (fun t : ℝ => t)
      (BorelPVM.scalarPVMMeasureB E (↑x : H)) :=
    integrable_id_of_representsB T hsa E hbw.1 x
  have hWTx := E.tendsto_proj_Ico_to_id (T.toFun x)
  -- +- X_n → ‖Tx‖²: window energies of Tx
  have hX : Filter.Tendsto (fun n : ℕ =>
      ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖)
      Filter.atTop (nhds (‖T.toFun x‖ * ‖T.toFun x‖)) :=
    hWTx.norm.mul hWTx.norm
  -- +- Z_n → ‖Tx‖²: window second moments, energy clause
  have hwin_union : (⋃ n : ℕ, Ico (-(n : ℝ)) (n : ℝ)) = univ := by
    ext t
    simp only [Set.mem_iUnion, Set.mem_univ, iff_true, Set.mem_Ico]
    obtain ⟨m, hm⟩ := exists_nat_gt |t|
    obtain ⟨h1, h2⟩ := abs_lt.mp hm
    exact ⟨m, h1.le, h2⟩
  have hZ0 := MeasureTheory.tendsto_setIntegral_of_monotone
    (s := fun n : ℕ => Ico (-(n : ℝ)) (n : ℝ))
    (f := fun t : ℝ => t ^ 2)
    (μ := BorelPVM.scalarPVMMeasureB E (↑x : H))
    (fun _ => measurableSet_Ico)
    (fun a b hab => Set.Ico_subset_Ico
      (neg_le_neg (by exact_mod_cast hab)) (by exact_mod_cast hab))
    (by rw [hwin_union]; exact MeasureTheory.integrableOn_univ.mpr hμ2)
  rw [hwin_union, MeasureTheory.setIntegral_univ, hbw.1.2 x] at hZ0
  rw [show ‖T.toFun x‖ ^ 2 = ‖T.toFun x‖ * ‖T.toFun x‖ from pow_two _] at hZ0
  -- +- Y_n ≤ 4⁻ⁿ·total mass: the oscillation bound
  have hY_le : ∀ n : ℕ,
      Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        ∫ t in Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
          ((t - ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) ^ 2
            - t ^ 2) ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)))
      ≤ ((1 : ℝ) / 2^n)^2
          * (BorelPVM.scalarPVMMeasureB E (↑x : H) univ).toReal
        - ∫ t in Ico (-(n : ℝ)) n, t ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
    intro n
    have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
    have hcell : ∀ k ∈ Finset.range (2 * n * 2^n),
        (∫ t in Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
          ((t - ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) ^ 2
            - t ^ 2) ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)))
        ≤ ∫ t in Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
          (((1 : ℝ) / 2^n)^2 - t ^ 2)
            ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
      intro k _
      apply MeasureTheory.setIntegral_mono_on
      · have heq : (fun t : ℝ =>
            (t - ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) ^ 2
              - t ^ 2)
            = (fun t : ℝ =>
              (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
                * ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n))
              - 2 * (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
                * t) := funext fun t => by ring
        rw [heq]
        exact ((integrable_const _).integrableOn).sub
          ((hμ1.integrableOn).const_mul _)
      · exact ((integrable_const _).integrableOn).sub (hμ2.integrableOn)
      · exact measurableSet_Ico
      · intro t ht
        have hlow : ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n
            ≤ t := ht.1
        have hhigh : t < ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n
            + 1 / 2^n := by
          have h := ht.2
          rw [add_div] at h
          exact h
        have hpos : (0 : ℝ) < 1 / 2^n := by positivity
        have hsq : (t - ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) ^ 2
            ≤ ((1 : ℝ) / 2^n)^2 :=
          sq_le_sq' (by linarith) (by linarith)
        linarith
    refine le_trans (Finset.sum_le_sum hcell) ?_
    have hsum_eq : Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        ∫ t in Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
          (((1 : ℝ) / 2^n)^2 - t ^ 2)
            ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)))
        = ∫ t in Ico (-(n : ℝ)) n, (((1 : ℝ) / 2^n)^2 - t ^ 2)
            ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) := by
      rw [← BorelPVM.dyadic_biUnion_eq_Ico n]
      exact (MeasureTheory.integral_biUnion_finset _
        (fun _ _ => measurableSet_Ico)
        (fun i _ j _ hij =>
          ProjectionValuedMeasure.ico_dyadic_disjoint n _ _
            (fun hcon => hij (by exact_mod_cast add_left_cancel hcon)))
        (fun _ _ => ((integrable_const _).integrableOn).sub
          (hμ2.integrableOn))).symm
    rw [hsum_eq, MeasureTheory.integral_sub
        ((integrable_const _).integrableOn) (hμ2.integrableOn),
      MeasureTheory.setIntegral_const, smul_eq_mul,
      MeasureTheory.measureReal_def]
    have hmr : (BorelPVM.scalarPVMMeasureB E (↑x : H)
          (Ico (-(n : ℝ)) n)).toReal
        ≤ (BorelPVM.scalarPVMMeasureB E (↑x : H) univ).toReal :=
      ENNReal.toReal_mono (measure_ne_top _ univ)
        (measure_mono (subset_univ _))
    have hnn : (0 : ℝ) ≤ ((1 : ℝ) / 2^n)^2 := by positivity
    have := mul_le_mul_of_nonneg_right hmr hnn
    linarith [this]
  -- +- the 4⁻ⁿ envelope vanishes
  have hpow_eq : ∀ n : ℕ, ((1 : ℝ) / 2^n)^2 = ((1 : ℝ) / 4)^n := by
    intro n
    rw [← one_div_pow, ← pow_mul, mul_comm n 2, pow_mul]
    norm_num
  have hpow : Filter.Tendsto (fun n : ℕ => ((1 : ℝ) / 2^n)^2
      * (BorelPVM.scalarPVMMeasureB E (↑x : H) univ).toReal)
      Filter.atTop (nhds 0) := by
    have h4 := (tendsto_pow_atTop_nhds_zero_of_lt_one
      (by norm_num : (0 : ℝ) ≤ 1/4) (by norm_num : (1 : ℝ)/4 < 1)).mul_const
      ((BorelPVM.scalarPVMMeasureB E (↑x : H) univ).toReal)
    rw [zero_mul] at h4
    exact h4.congr (fun n => by rw [hpow_eq n])
  -- +- squeeze the squared distance to zero
  have hθsq : Filter.Tendsto (fun n : ℕ =>
      ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)‖
      * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)‖)
      Filter.atTop (nhds 0) := by
    apply squeeze_zero (g := fun n : ℕ =>
      ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      * ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)‖
      + (((1 : ℝ) / 2^n)^2
          * (BorelPVM.scalarPVMMeasureB E (↑x : H) univ).toReal
        - ∫ t in Ico (-(n : ℝ)) n, t ^ 2
            ∂(BorelPVM.scalarPVMMeasureB E (↑x : H))))
      (fun n => mul_self_nonneg _)
      ?_ ?_
    · intro n
      rw [window_diff_sq_eq T hsa E hbw x n]
      have h := hY_le n
      linarith
    · have hcomb := hX.add (hpow.sub hZ0)
      rw [show ‖T.toFun x‖ * ‖T.toFun x‖
          + ((0 : ℝ) - ‖T.toFun x‖ * ‖T.toFun x‖) = 0 from by ring] at hcomb
      exact hcomb
  -- +- pass from the square to the vector limit
  have hθ : Filter.Tendsto (fun n : ℕ =>
      (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (T.toFun x)
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H))
      Filter.atTop (nhds 0) := by
    rw [tendsto_zero_iff_norm_tendsto_zero]
    have hsqrt := (Real.continuous_sqrt.tendsto 0).comp hθsq
    rw [Real.sqrt_zero] at hsqrt
    exact hsqrt.congr (fun n => Real.sqrt_mul_self (norm_nonneg _))
  have hfinal := hWTx.sub hθ
  rw [sub_zero] at hfinal
  exact hfinal.congr (fun n => sub_sub_cancel _ _)

/-- **R4c — the resolvent left-inverse over `RepresentsBW`** (route (ii)'s
R4 step; together with R5 — resolvent-algebra agreement, C₀ density,
bounded-continuous agreement, polarization, and projection
extensionality — it closes `spectral_uniqueBW`).

For `Im z ≠ 0` and any Borel PVM representing `T` at weak-operator
grade, the bounded Borel integral of the resolvent symbol is a LEFT
inverse of `T − z` on the domain:
`R_E(z)(Tx − z·x) = x` for `x ∈ D(T)`, where
`R_E(z) = ∫ (t − z)⁻¹ dE` is `integralBoundedB` at the resolvent symbol
with contraction constant `1/|Im z|`.

The proof is the strong tie plus level-`n` algebra:
`S_n((t−z)⁻¹)∘S_n(t−z) = S_n(1) = E([−n,n))`, so
`S_n((t−z)⁻¹)(Tx − z·x) = E([−n,n))x + S_n((t−z)⁻¹)(error_n)` with
`‖error_n‖ ≤ ‖Tx − S_n(id)x‖ + |z|·‖x − E([−n,n))x‖ → 0` — window
exhaustion and the strong tie kill the error, and the defining
convergence of `integralBoundedB` identifies the limit. -/
theorem resolvent_left_inverse_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹))
    (x : T.domain) :
    BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|)
      hC hf huc (T.toFun x - z • (↑x : H)) = (↑x : H) := by
  have hne : ∀ t : ℝ, (t : ℂ) - z ≠ 0 := by
    intro t h
    apply hz
    have him := congrArg Complex.im h
    simpa using him
  -- +- the sampled difference operator, split into id and window parts
  have hg : ∀ n : ℕ, (BorelPVM.stepApprox E (fun t => ((t : ℂ) - z)) n) (↑x : H)
      = (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)
        - z • (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H) := by
    intro n
    have h1 : (fun t : ℝ => ((t : ℂ) - z))
        = (fun t : ℝ => (t : ℂ)) - (fun _ : ℝ => z) := rfl
    have h2 : (fun _ : ℝ => z) = z • (fun _ : ℝ => (1 : ℂ)) := by
      funext t; simp
    rw [h1, BorelPVM.stepApprox_sub', h2, BorelPVM.stepApprox_smul]
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply]
    rw [BorelPVM.stepApprox_one_apply]
  -- +- level-n resolvent algebra: S_n(f)∘S_n(t−z) = window projection
  have hmul : ∀ n : ℕ, (BorelPVM.stepApprox E (fun t : ℝ => ((t : ℂ) - z)⁻¹) n)
      ((BorelPVM.stepApprox E (fun t => ((t : ℂ) - z)) n) (↑x : H))
      = (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H) := by
    intro n
    rw [BorelPVM.stepApprox_mul_apply]
    rw [show (fun t : ℝ => ((t : ℂ) - z)⁻¹ * ((t : ℂ) - z))
        = (fun _ : ℝ => (1 : ℂ)) from
      funext fun t => inv_mul_cancel₀ (hne t)]
    exact BorelPVM.stepApprox_one_apply E n (↑x : H)
  -- +- rewrite each sampled resolvent value through the algebra
  have hterm : ∀ n : ℕ,
      (BorelPVM.stepApprox E (fun t : ℝ => ((t : ℂ) - z)⁻¹) n)
        (T.toFun x - z • (↑x : H))
      = (BorelPVM.stepApprox E (fun t : ℝ => ((t : ℂ) - z)⁻¹) n)
          ((T.toFun x - z • (↑x : H))
            - ((BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)
              - z • (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm
                  (↑x : H)))
        + (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H) := by
    intro n
    rw [← hg n, ← hmul n, ← map_add, sub_add_cancel]
  -- +- the error term vanishes: strong tie + window exhaustion
  have hstrong := tendsto_stepApprox_id_of_representsBW T hsa E hbw x
  have hWx := E.tendsto_proj_Ico_to_id (↑x : H)
  have hres : Filter.Tendsto (fun n : ℕ =>
      (BorelPVM.stepApprox E (fun t : ℝ => ((t : ℂ) - z)⁻¹) n)
        ((T.toFun x - z • (↑x : H))
          - ((BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)
            - z • (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm
                (↑x : H))))
      Filter.atTop (nhds 0) := by
    have h1 : Filter.Tendsto (fun n : ℕ => T.toFun x
        - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H))
        Filter.atTop (nhds 0) := by
      have h : Filter.Tendsto (fun n : ℕ => T.toFun x
          - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H))
          Filter.atTop (nhds (T.toFun x - T.toFun x)) :=
        tendsto_const_nhds.sub hstrong
      rwa [sub_self] at h
    have h2 : Filter.Tendsto (fun n : ℕ => (↑x : H)
        - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H))
        Filter.atTop (nhds 0) := by
      have h : Filter.Tendsto (fun n : ℕ => (↑x : H)
          - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H))
          Filter.atTop (nhds ((↑x : H) - (↑x : H))) :=
        tendsto_const_nhds.sub hWx
      rwa [sub_self] at h
    apply squeeze_zero_norm (a := fun n : ℕ => (1 / |z.im|) *
      (‖T.toFun x - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)‖
        + ‖z‖ * ‖(↑x : H)
            - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H)‖))
    · intro n
      refine le_trans
        (BorelPVM.norm_stepApprox_le E _ (1 / |z.im|) hC hf n _) ?_
      have hrearr : (T.toFun x - z • (↑x : H))
          - ((BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H)
            - z • (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H))
          = (T.toFun x - (BorelPVM.stepApprox E (fun t => (t : ℂ)) n) (↑x : H))
            - z • ((↑x : H)
              - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm (↑x : H)) := by
        rw [smul_sub]; abel
      rw [hrearr]
      refine mul_le_mul_of_nonneg_left ?_ hC
      refine le_trans (norm_sub_le _ _) ?_
      rw [norm_smul]
    · have hcomb := ((h1.norm.add (h2.norm.const_mul ‖z‖)).const_mul
        (1 / |z.im|))
      simpa using hcomb
  -- +- assemble the two limits and identify with the integral
  have hkey : Filter.Tendsto (fun n : ℕ =>
      (BorelPVM.stepApprox E (fun t : ℝ => ((t : ℂ) - z)⁻¹) n)
        (T.toFun x - z • (↑x : H)))
      Filter.atTop (nhds (↑x : H)) := by
    have hsum := hres.add hWx
    rw [zero_add] at hsum
    exact hsum.congr (fun n => (hterm n).symm)
  exact tendsto_nhds_unique
    (BorelPVM.integralBoundedB_tendsto E _ (1 / |z.im|) hC hf huc
      (T.toFun x - z • (↑x : H)))
    hkey

/-! ## Stage 4, part 5 — R5: the agreement argument (s781)

Route (ii)'s closing chain. Step A: the A1 vertical-component split
`‖(T−z)x‖² = ‖(T−Re z)x‖² + Im²z·‖x‖²` (cross term killed by symmetry),
its lower-bound corollary A1′, the dense-range theorem A2 for `T − z`
off the real axis (orthogonal-complement + adjoint-domain + A1′ at `z̄`),
and the resolvent-agreement theorem A3: two weak-operator-grade
representing PVMs have the same resolvent at every non-real `z`,
because both resolvents are left inverses of `T − z` (R4c) on a dense
range (A2). -/

omit [CompleteSpace H] in
/-- The ℂ-valued self-inner-product is the coerced squared norm. Complex
twin of `inner_self_eq_norm_mul_norm`, stated with the `Complex.ofReal`
coercion the polarization plumbing in this file uses. -/
private theorem inner_self_complex (v : H) :
    @inner ℂ H _ v v = ((‖v‖ ^ 2 : ℝ) : ℂ) := by
  apply Complex.ext
  · rw [Complex.ofReal_re, pow_two]
    exact inner_self_eq_norm_mul_norm (𝕜 := ℂ) v
  · rw [Complex.ofReal_im]
    exact inner_self_im (𝕜 := ℂ) v

/-- **A1 — the vertical-component split**: for self-adjoint `T` and any
`z : ℂ`, `‖(T − z)x‖² = ‖(T − Re z)x‖² + (Im z)²·‖x‖²` on the domain.
Expanding `‖u − (Im z·i)·x‖²`, the cross term is
`2·Re[(Im z·i)·⟪u, x⟫]` with `u = (T − Re z)x`; symmetry of `T` makes
`⟪Tx, x⟫` — hence `⟪u, x⟫` — real, and multiplying a real by `i` has no
real part. Physically: the defect of a self-adjoint operator against a
non-real spectral parameter splits orthogonally into a horizontal
(real-shift) and a vertical (imaginary) component — the vertical one
can never be cancelled. -/
theorem norm_sub_smul_sq (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (z : ℂ) (x : T.domain) :
    ‖T.toFun x - z • (↑x : H)‖ ^ 2
      = ‖T.toFun x - (z.re : ℂ) • (↑x : H)‖ ^ 2
        + z.im ^ 2 * ‖(↑x : H)‖ ^ 2 := by
  have hsplit : T.toFun x - z • (↑x : H)
      = (T.toFun x - (z.re : ℂ) • (↑x : H))
        - ((z.im : ℂ) * Complex.I) • (↑x : H) := by
    rw [show z • (↑x : H) = (z.re : ℂ) • (↑x : H)
        + ((z.im : ℂ) * Complex.I) • (↑x : H) from by
      rw [← add_smul, Complex.re_add_im]]
    abel
  -- +- the diagonal form ⟪(T − Re z)x, x⟫ is real, by symmetry
  have hreal : ∃ r : ℝ,
      @inner ℂ H _ (T.toFun x - (z.re : ℂ) • (↑x : H)) (↑x : H)
        = (r : ℂ) := by
    have hsym : @inner ℂ H _ (T.toFun x) (↑x : H)
        = @inner ℂ H _ (↑x : H) (T.toFun x) := hsa.isSymmetric x x
    have hconj : (starRingEnd ℂ) (@inner ℂ H _ (T.toFun x) (↑x : H))
        = @inner ℂ H _ (T.toFun x) (↑x : H) := by
      rw [inner_conj_symm]
      exact hsym.symm
    have hre := Complex.conj_eq_iff_re.mp hconj
    refine ⟨(@inner ℂ H _ (T.toFun x) (↑x : H)).re
      - z.re * ‖(↑x : H)‖ ^ 2, ?_⟩
    rw [inner_sub_left, inner_smul_left, Complex.conj_ofReal,
      inner_self_complex]
    conv_lhs => rw [← hre]
    push_cast
    ring
  obtain ⟨r, hr⟩ := hreal
  rw [hsplit, norm_sub_sq (𝕜 := ℂ), inner_smul_right, hr]
  have hcross : RCLike.re (((z.im : ℂ) * Complex.I) * (r : ℂ)) = 0 := by
    simp
  rw [hcross, mul_zero, sub_zero]
  have hnormw : ‖((z.im : ℂ) * Complex.I) • (↑x : H)‖ ^ 2
      = z.im ^ 2 * ‖(↑x : H)‖ ^ 2 := by
    rw [norm_smul, mul_pow, norm_mul, Complex.norm_I, mul_one,
      Complex.norm_real, Real.norm_eq_abs, sq_abs]
  rw [hnormw]

/-- **A1′ — the resolvent-defect lower bound**: `|Im z|·‖x‖ ≤ ‖(T − z)x‖`
on the domain of a self-adjoint operator — the vertical component of the
A1 split alone. Both the injectivity of `T − z` and (through the adjoint
at `z̄`) the dense-range leg A2 consume exactly this estimate. -/
theorem abs_im_mul_norm_le_norm_sub_smul (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (z : ℂ) (x : T.domain) :
    |z.im| * ‖(↑x : H)‖ ≤ ‖T.toFun x - z • (↑x : H)‖ := by
  have h := norm_sub_smul_sq T hsa z x
  have h1 : (|z.im| * ‖(↑x : H)‖) ^ 2
      ≤ ‖T.toFun x - z • (↑x : H)‖ ^ 2 := by
    rw [h, mul_pow, sq_abs]
    nlinarith [sq_nonneg ‖T.toFun x - (z.re : ℂ) • (↑x : H)‖]
  nlinarith [mul_nonneg (abs_nonneg z.im) (norm_nonneg (↑x : H)),
    norm_nonneg (T.toFun x - z • (↑x : H))]

/-- **A2 — dense range of `T − z` off the real axis**: for self-adjoint
`T` and `Im z ≠ 0`, `{Tx − z·x : x ∈ D(T)}` is dense in `H`.

Orthogonal-complement argument: a vector `w` annihilating the range
satisfies `⟪w, Tx⟫ = ⟪z̄·w, x⟫` for all `x ∈ D(T)` — which is literally
the defining property of membership in `D(T*)` with Riesz witness
`z̄·w`; self-adjointness (domain equality + value agreement, with the
witness pinned by density) turns `w` into a domain element with
`Tw = z̄·w`, and the A1′ lower bound at `z̄` (imaginary part `−Im z ≠ 0`)
collapses `w = 0`. Physically: a self-adjoint Hamiltonian admits no
approximate eigenstate at a non-real energy, so driving the system at a
complex frequency reaches every target state to arbitrary precision. -/
theorem dense_range_sub_smul (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (z : ℂ) (hz : z.im ≠ 0) :
    Dense (Set.range (fun x : T.domain => T.toFun x - z • (↑x : H))) := by
  set L : T.domain →ₗ[ℂ] H := T.toFun - z • T.domain.subtype with hL_def
  have hLapply : ∀ x : T.domain, L x = T.toFun x - z • (↑x : H) := by
    intro x
    simp [hL_def, LinearMap.sub_apply, LinearMap.smul_apply,
      Submodule.subtype_apply]
  have hrange_eq : ((LinearMap.range L : Submodule ℂ H) : Set H)
      = Set.range (fun x : T.domain => T.toFun x - z • (↑x : H)) := by
    ext w
    simp only [SetLike.mem_coe, LinearMap.mem_range, Set.mem_range]
    constructor
    · rintro ⟨x, hx⟩
      exact ⟨x, by rw [← hLapply x]; exact hx⟩
    · rintro ⟨x, hx⟩
      exact ⟨x, by rw [hLapply x]; exact hx⟩
  rw [← hrange_eq, Submodule.dense_iff_topologicalClosure_eq_top,
    ← Submodule.orthogonal_orthogonal_eq_closure]
  have horth : (LinearMap.range L)ᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro w hw
    rw [Submodule.mem_orthogonal] at hw
    -- +- annihilating the range = the adjoint-domain shape at witness z̄·w
    have hw' : ∀ x : T.domain, @inner ℂ H _ w (T.toFun x)
        = @inner ℂ H _ ((starRingEnd ℂ) z • w) (↑x : H) := by
      intro x
      have h0 : @inner ℂ H _ (T.toFun x - z • (↑x : H)) w = 0 := by
        have hLx := hw (L x) (LinearMap.mem_range_self L x)
        rwa [hLapply x] at hLx
      have h1 : @inner ℂ H _ w (T.toFun x - z • (↑x : H)) = 0 := by
        have hc := congrArg (starRingEnd ℂ) h0
        rwa [inner_conj_symm, map_zero] at hc
      rw [inner_sub_right, sub_eq_zero] at h1
      rw [h1, inner_smul_right, inner_smul_left, Complex.conj_conj]
    have hmem : w ∈ T.adjointDomain := ⟨(starRingEnd ℂ) z • w, hw'⟩
    have hw_dom : w ∈ (T.domain : Set H) := by
      rw [hsa.1]
      exact hmem
    -- +- the Riesz witness is pinned by density, so Tw = z̄·w
    have hval := hsa.2 ⟨w, hw_dom⟩ hmem
    have hchoose : (⟨w, hmem⟩ : T.adjointDomain).property.choose
        = (starRingEnd ℂ) z • w := by
      apply T.domain_dense.eq_of_inner_left ℂ
      intro v hv
      rw [← (⟨w, hmem⟩ : T.adjointDomain).property.choose_spec ⟨v, hv⟩,
        hw' ⟨v, hv⟩]
    have hTw : T.toFun ⟨w, hw_dom⟩ = (starRingEnd ℂ) z • w :=
      hval.symm.trans hchoose
    -- +- A1′ at z̄ collapses w
    have hzero : T.toFun ⟨w, hw_dom⟩
        - (starRingEnd ℂ) z • ((⟨w, hw_dom⟩ : T.domain) : H) = 0 := by
      rw [show ((⟨w, hw_dom⟩ : T.domain) : H) = w from rfl, hTw, sub_self]
    have hlow := abs_im_mul_norm_le_norm_sub_smul T hsa ((starRingEnd ℂ) z)
      ⟨w, hw_dom⟩
    rw [hzero, norm_zero, Complex.conj_im, abs_neg] at hlow
    have hnorm : ‖w‖ = 0 := by
      have habs : 0 < |z.im| := abs_pos.mpr hz
      have hle : |z.im| * ‖w‖ ≤ 0 := hlow
      nlinarith [norm_nonneg w]
    exact norm_eq_zero.mp hnorm
  rw [horth, Submodule.bot_orthogonal_eq_top]

/-- **A3 — resolvent agreement**: two Borel PVMs representing `T` at
weak-operator grade have the SAME resolvent operator at every non-real
`z` — `∫ (t−z)⁻¹ dE₁ = ∫ (t−z)⁻¹ dE₂` as continuous linear maps. Both
are left inverses of `T − z` on the domain (R4c), so they agree on
`range (T − z)`; that range is dense (A2), and continuous maps agreeing
on a dense set agree everywhere. This is the operator-level half of the
agreement argument; B2 pushes it down to the diagonal spectral
measures. -/
theorem resolvent_agree (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂)
    (z : ℂ) (hz : z.im ≠ 0)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)) :
    BorelPVM.integralBoundedB E₁ (fun t : ℝ => ((t : ℂ) - z)⁻¹)
        (1 / |z.im|) hC hf huc
      = BorelPVM.integralBoundedB E₂ (fun t : ℝ => ((t : ℂ) - z)⁻¹)
        (1 / |z.im|) hC hf huc := by
  have hdense := dense_range_sub_smul T hsa z hz
  have hfun : ⇑(BorelPVM.integralBoundedB E₁ (fun t : ℝ => ((t : ℂ) - z)⁻¹)
        (1 / |z.im|) hC hf huc)
      = ⇑(BorelPVM.integralBoundedB E₂ (fun t : ℝ => ((t : ℂ) - z)⁻¹)
        (1 / |z.im|) hC hf huc) := by
    refine Continuous.ext_on hdense (ContinuousLinearMap.continuous _)
      (ContinuousLinearMap.continuous _) ?_
    rintro v ⟨x, rfl⟩
    rw [resolvent_left_inverse_of_representsBW T hsa E₁ h₁ z hz hC hf huc x,
      resolvent_left_inverse_of_representsBW T hsa E₂ h₂ z hz hC hf huc x]
  exact ContinuousLinearMap.ext (fun w => congrFun hfun w)

/-- **B2 — the diagonal resolvent integrals agree**: for two Borel PVMs
representing `T` at weak-operator grade, every state `x`, and every
non-real `z`, `∫ (t−z)⁻¹ dμ¹_x = ∫ (t−z)⁻¹ dμ²_x` — the operator-level
agreement (A3), read through the matrix-element bridge. The chain: the
sampled sums `pvmSumB` at `(x, x)` converge BOTH to the matrix element
`⟪x, R_E(z)x⟫` (R3b) and to the genuine integral `∫ (t−z)⁻¹ dμ_x`
(R5-support B1), so the two are equal; A3 makes the matrix elements
agree across the two PVMs. This is the step where uniqueness leaves
operator theory and becomes a statement about measures on ℝ. -/
theorem integral_resolvent_eq_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂)
    (z : ℂ) (hz : z.im ≠ 0) (x : H) :
    ∫ t, ((t : ℂ) - z)⁻¹ ∂(BorelPVM.scalarPVMMeasureB E₁ x)
      = ∫ t, ((t : ℂ) - z)⁻¹ ∂(BorelPVM.scalarPVMMeasureB E₂ x) := by
  have hC : (0 : ℝ) ≤ 1 / |z.im| := by positivity
  have hf := resolventSymbol_norm_le hz
  have huc := resolventSymbol_uniformContinuous hz
  -- +- matrix element = genuine integral, per PVM (R3b + B1 + limit uniqueness)
  have hkey : ∀ E : BorelPVM H,
      @inner ℂ H _ x (BorelPVM.integralBoundedB E
          (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|) hC hf huc x)
        = ∫ t, ((t : ℂ) - z)⁻¹ ∂(BorelPVM.scalarPVMMeasureB E x) :=
    fun E => tendsto_nhds_unique
      (BorelPVM.inner_integralBoundedB_eq_lim E _ _ hC hf huc x x)
      (BorelPVM.tendsto_pvmSumB_self_integral E _ _ hC hf huc x)
  rw [← hkey E₁, ← hkey E₂,
    resolvent_agree T hsa E₁ E₂ h₁ h₂ z hz hC hf huc]

/-! ## Stage 4, part 6 — R5, step C: measure uniqueness from resolvent
integrals (s781)

The drawer decides (bank §12 C0 recon): Mathlib has no
Stieltjes-from-resolvent tool — `Measure.ext_of_charFun` needs Fourier
data and `ext_of_forall_lintegral_eq_of_IsFiniteMeasure` needs ALL
bounded continuous functions (a Stone–Weierstrass leg away). Route β is
therefore built here in full: the imaginary part of the resolvent
transform is the Poisson kernel; integrating over `[a, b]` and swapping
(Fubini for the explicit bounded kernel) yields
`∫ arctan((b−t)/y) − arctan((a−t)/y) dμ`; as `y ↓ 0` dominated
convergence produces `π·μ(Ioo a b) + (π/2)·μ{a} + (π/2)·μ{b}`; a
symmetric shrink at both endpoints then recovers every `μ(Icc a b)` —
the moving endpoint atoms vanish because disjoint singletons of a
finite measure are summable — and `Measure.ext_of_Icc` closes. -/

/-- **The Poisson kernel is the imaginary part of the resolvent symbol**:
`Im (t − (s + iy))⁻¹ = y/((t−s)² + y²)`. -/
private theorem im_resolventSymbol (y s t : ℝ) :
    (((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I))⁻¹).im
      = y / ((t - s) ^ 2 + y ^ 2) := by
  rw [Complex.inv_im]
  have hre : ((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I)).re = t - s := by simp
  have him : ((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I)).im = -y := by simp
  rw [Complex.normSq_apply, hre, him]
  ring_nf

/-- **The Poisson transform is computable from the resolvent transform**:
against any finite measure, `∫ y/((t−s)²+y²) dμ = Im ∫ (t−(s+iy))⁻¹ dμ`.
`integral_im` moves `Im` through the Bochner integral (the resolvent
symbol is bounded continuous, hence integrable). -/
private theorem integral_poisson_eq_im_integral (μ : Measure ℝ)
    [IsFiniteMeasure μ] (y s : ℝ) (hy : y ≠ 0) :
    ∫ t, y / ((t - s) ^ 2 + y ^ 2) ∂μ
      = (∫ t, ((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I))⁻¹ ∂μ).im := by
  have hzim : ((s : ℂ) + (y : ℂ) * Complex.I).im ≠ 0 := by
    simpa using hy
  have hint : Integrable
      (fun t : ℝ => ((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I))⁻¹) μ := by
    refine (integrable_const (1 / |((s : ℂ) + (y : ℂ) * Complex.I).im|)).mono'
      ((resolventSymbol_uniformContinuous hzim).continuous.aestronglyMeasurable) ?_
    exact Filter.Eventually.of_forall (fun t => resolventSymbol_norm_le hzim t)
  have h2 := integral_im hint
  simp only [RCLike.im_to_complex] at h2
  calc ∫ t, y / ((t - s) ^ 2 + y ^ 2) ∂μ
      = ∫ t, (((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I))⁻¹).im ∂μ :=
        integral_congr_ae (Filter.Eventually.of_forall fun t =>
          (im_resolventSymbol y s t).symm)
    _ = (∫ t, ((t : ℂ) - ((s : ℂ) + (y : ℂ) * Complex.I))⁻¹ ∂μ).im := h2

/-- **The window integral of the Poisson kernel is an arctan difference**:
`∫_a^b y/((t−s)²+y²) ds = arctan((b−t)/y) − arctan((a−t)/y)` for `y > 0`.
Fundamental theorem of calculus at the antiderivative
`s ↦ arctan((s−t)/y)`. -/
private theorem integral_poissonKernel_eq_arctan (y t a b : ℝ) (hy : 0 < y) :
    ∫ s in a..b, y / ((t - s) ^ 2 + y ^ 2)
      = Real.arctan ((b - t) / y) - Real.arctan ((a - t) / y) := by
  have hy' : y ≠ 0 := hy.ne'
  have hderiv : ∀ s ∈ Set.uIcc a b,
      HasDerivAt (fun u : ℝ => Real.arctan ((u - t) / y))
        (y / ((t - s) ^ 2 + y ^ 2)) s := by
    intro s _
    have h1 : HasDerivAt (fun u : ℝ => (u - t) / y) (1 / y) s := by
      simpa using ((hasDerivAt_id s).sub_const t).div_const y
    have h2 := (Real.hasDerivAt_arctan ((s - t) / y)).comp s h1
    have heq : 1 / (1 + ((s - t) / y) ^ 2) * (1 / y)
        = y / ((t - s) ^ 2 + y ^ 2) := by
      have hD1 : (1 : ℝ) + ((s - t) / y) ^ 2 ≠ 0 := by positivity
      have hD2 : (t - s) ^ 2 + y ^ 2 ≠ 0 := by positivity
      field_simp
      ring
    rw [heq] at h2
    exact h2
  have hcont : Continuous fun s : ℝ => y / ((t - s) ^ 2 + y ^ 2) := by
    refine continuous_const.div (by fun_prop) (fun s => ?_)
    positivity
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv
    (hcont.intervalIntegrable a b)]

/-- **Fubini for the Poisson kernel**: the `μ`-integral of the arctan
difference is the window integral of the Poisson transform. The kernel
is jointly continuous and bounded by `1/y`, and both measures (Lebesgue
on the window, `μ` on ℝ) are finite, so `intervalIntegral_integral_swap`
applies. -/
private theorem integral_arctan_diff_eq (μ : Measure ℝ) [IsFiniteMeasure μ]
    (y a b : ℝ) (hy : 0 < y) (hab : a ≤ b) :
    ∫ t, (Real.arctan ((b - t) / y) - Real.arctan ((a - t) / y)) ∂μ
      = ∫ s in a..b, (∫ t, y / ((t - s) ^ 2 + y ^ 2) ∂μ) := by
  haveI hfin : IsFiniteMeasure (volume.restrict (Set.uIoc a b)) := by
    constructor
    rw [Measure.restrict_apply_univ, Set.uIoc_of_le hab]
    exact measure_Ioc_lt_top
  have hker_cont : Continuous fun p : ℝ × ℝ =>
      y / ((p.2 - p.1) ^ 2 + y ^ 2) := by
    refine continuous_const.div (by fun_prop) (fun p => ?_)
    positivity
  have hint : Integrable
      (Function.uncurry fun s t => y / ((t - s) ^ 2 + y ^ 2))
      ((volume.restrict (Set.uIoc a b)).prod μ) := by
    refine (integrable_const (1 / y)).mono'
      hker_cont.aestronglyMeasurable ?_
    refine Filter.Eventually.of_forall fun p => ?_
    show ‖y / ((p.2 - p.1) ^ 2 + y ^ 2)‖ ≤ 1 / y
    rw [Real.norm_eq_abs, abs_of_nonneg (div_nonneg hy.le (by positivity))]
    rw [div_le_div_iff₀ (by positivity) hy]
    nlinarith [sq_nonneg (p.2 - p.1)]
  rw [MeasureTheory.intervalIntegral_integral_swap hint]
  refine integral_congr_ae (Filter.Eventually.of_forall fun t => ?_)
  show Real.arctan ((b - t) / y) - Real.arctan ((a - t) / y)
    = ∫ s in a..b, y / ((t - s) ^ 2 + y ^ 2)
  rw [integral_poissonKernel_eq_arctan y t a b hy]

/-- **The Stieltjes inversion limit**: as `y = 1/(n+1) ↓ 0`, the arctan
integrals converge to `π·μ(Ioo a b) + (π/2)·μ{a} + (π/2)·μ{b}` —
dominated convergence under the constant bound `π`, with the pointwise
limit `π` strictly inside, `π/2` at the endpoints, `0` outside. -/
private theorem tendsto_integral_arctan_diff (μ : Measure ℝ)
    [IsFiniteMeasure μ] (a b : ℝ) (hab : a < b) :
    Filter.Tendsto (fun n : ℕ =>
      ∫ t, (Real.arctan ((b - t) / (1 / ((n : ℝ) + 1)))
        - Real.arctan ((a - t) / (1 / ((n : ℝ) + 1)))) ∂μ)
      Filter.atTop
      (nhds (Real.pi * (μ (Set.Ioo a b)).toReal
        + Real.pi / 2 * (μ {a}).toReal
        + Real.pi / 2 * (μ {b}).toReal)) := by
  set f : ℝ → ℝ := fun t =>
    Real.pi * (Set.Ioo a b).indicator (fun _ => (1 : ℝ)) t
    + Real.pi / 2 * ({a} : Set ℝ).indicator (fun _ => (1 : ℝ)) t
    + Real.pi / 2 * ({b} : Set ℝ).indicator (fun _ => (1 : ℝ)) t with hf_def
  have hint_f : ∫ t, f t ∂μ
      = Real.pi * (μ (Set.Ioo a b)).toReal
        + Real.pi / 2 * (μ {a}).toReal + Real.pi / 2 * (μ {b}).toReal := by
    have hI1 : Integrable ((Set.Ioo a b).indicator (fun _ => (1 : ℝ))) μ :=
      (integrable_const _).indicator measurableSet_Ioo
    have hI2 : Integrable (({a} : Set ℝ).indicator (fun _ => (1 : ℝ))) μ :=
      (integrable_const _).indicator (measurableSet_singleton a)
    have hI3 : Integrable (({b} : Set ℝ).indicator (fun _ => (1 : ℝ))) μ :=
      (integrable_const _).indicator (measurableSet_singleton b)
    have hI1' : Integrable (fun t : ℝ =>
        Real.pi * (Set.Ioo a b).indicator (fun _ => (1 : ℝ)) t) μ :=
      hI1.const_mul _
    have hI2' : Integrable (fun t : ℝ =>
        Real.pi / 2 * ({a} : Set ℝ).indicator (fun _ => (1 : ℝ)) t) μ :=
      hI2.const_mul _
    have hI3' : Integrable (fun t : ℝ =>
        Real.pi / 2 * ({b} : Set ℝ).indicator (fun _ => (1 : ℝ)) t) μ :=
      hI3.const_mul _
    have hI12' : Integrable (fun t : ℝ =>
        Real.pi * (Set.Ioo a b).indicator (fun _ => (1 : ℝ)) t
          + Real.pi / 2 * ({a} : Set ℝ).indicator (fun _ => (1 : ℝ)) t) μ :=
      hI1'.add hI2'
    simp only [hf_def]
    rw [integral_add hI12' hI3', integral_add hI1' hI2',
      integral_const_mul, integral_const_mul, integral_const_mul,
      integral_indicator_const _ measurableSet_Ioo,
      integral_indicator_const _ (measurableSet_singleton a),
      integral_indicator_const _ (measurableSet_singleton b)]
    simp [MeasureTheory.measureReal_def]
  -- +- limits of the arctan arguments
  have harg : ∀ c : ℝ, 0 < c → Filter.Tendsto
      (fun n : ℕ => c / (1 / ((n : ℝ) + 1))) Filter.atTop Filter.atTop := by
    intro c hc
    have h1 : Filter.Tendsto (fun n : ℕ => (n : ℝ) + 1)
        Filter.atTop Filter.atTop :=
      Filter.tendsto_atTop_add_const_right _ 1 tendsto_natCast_atTop_atTop
    have h2 := h1.const_mul_atTop hc
    refine h2.congr fun n => ?_
    rw [one_div, div_inv_eq_mul, mul_comm]
  have hargneg : ∀ c : ℝ, c < 0 → Filter.Tendsto
      (fun n : ℕ => c / (1 / ((n : ℝ) + 1))) Filter.atTop Filter.atBot := by
    intro c hc
    have h1 : Filter.Tendsto (fun n : ℕ => (n : ℝ) + 1)
        Filter.atTop Filter.atTop :=
      Filter.tendsto_atTop_add_const_right _ 1 tendsto_natCast_atTop_atTop
    have h2 := h1.const_mul_atTop_of_neg hc
    refine h2.congr fun n => ?_
    rw [one_div, div_inv_eq_mul, mul_comm]
  have htop : ∀ c : ℝ, 0 < c → Filter.Tendsto
      (fun n : ℕ => Real.arctan (c / (1 / ((n : ℝ) + 1))))
      Filter.atTop (nhds (Real.pi / 2)) :=
    fun c hc => (Real.tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds).comp
      (harg c hc)
  have hbot : ∀ c : ℝ, c < 0 → Filter.Tendsto
      (fun n : ℕ => Real.arctan (c / (1 / ((n : ℝ) + 1))))
      Filter.atTop (nhds (-(Real.pi / 2))) :=
    fun c hc => (Real.tendsto_arctan_atBot.mono_right nhdsWithin_le_nhds).comp
      (hargneg c hc)
  have hzero : Filter.Tendsto
      (fun n : ℕ => Real.arctan ((0 : ℝ) / (1 / ((n : ℝ) + 1))))
      Filter.atTop (nhds 0) := by
    simp only [zero_div, Real.arctan_zero]
    exact tendsto_const_nhds
  -- +- the pointwise limit, five cases
  have hlim : ∀ t : ℝ, Filter.Tendsto (fun n : ℕ =>
      Real.arctan ((b - t) / (1 / ((n : ℝ) + 1)))
        - Real.arctan ((a - t) / (1 / ((n : ℝ) + 1))))
      Filter.atTop (nhds (f t)) := by
    intro t
    rcases lt_trichotomy t a with hta | hta | hta
    · have hfval : f t = 0 := by
        simp only [hf_def]
        rw [Set.indicator_of_notMem (fun (h : t ∈ Set.Ioo a b) => lt_asymm hta h.1),
          Set.indicator_of_notMem
            (by simp only [Set.mem_singleton_iff]; exact hta.ne),
          Set.indicator_of_notMem
            (by simp only [Set.mem_singleton_iff]; exact (hta.trans hab).ne)]
        ring
      rw [hfval]
      have h3 := (htop (b - t) (by linarith)).sub (htop (a - t) (by linarith))
      rw [sub_self] at h3
      exact h3
    · subst hta
      have hfval : f t = Real.pi / 2 := by
        simp only [hf_def]
        rw [Set.indicator_of_notMem (fun (h : t ∈ Set.Ioo t b) => lt_irrefl t h.1),
          Set.indicator_of_mem (Set.mem_singleton t),
          Set.indicator_of_notMem
            (by simp only [Set.mem_singleton_iff]; exact hab.ne)]
        ring
      rw [hfval]
      have h2 : Filter.Tendsto (fun n : ℕ =>
          Real.arctan ((t - t) / (1 / ((n : ℝ) + 1))))
          Filter.atTop (nhds 0) := by
        simp only [sub_self]
        exact hzero
      have h3 := (htop (b - t) (by linarith)).sub h2
      rw [sub_zero] at h3
      exact h3
    · rcases lt_trichotomy t b with htb | htb | htb
      · have hfval : f t = Real.pi := by
          simp only [hf_def]
          rw [Set.indicator_of_mem (Set.mem_Ioo.mpr ⟨hta, htb⟩),
            Set.indicator_of_notMem
              (by simp only [Set.mem_singleton_iff]; exact hta.ne'),
            Set.indicator_of_notMem
              (by simp only [Set.mem_singleton_iff]; exact htb.ne)]
          ring
        rw [hfval]
        have h3 := (htop (b - t) (by linarith)).sub (hbot (a - t) (by linarith))
        have hval : Real.pi / 2 - -(Real.pi / 2) = Real.pi := by ring
        rw [hval] at h3
        exact h3
      · subst htb
        have hfval : f t = Real.pi / 2 := by
          simp only [hf_def]
          rw [Set.indicator_of_notMem (fun (h : t ∈ Set.Ioo a t) => lt_irrefl t h.2),
            Set.indicator_of_notMem
              (by simp only [Set.mem_singleton_iff]; exact hab.ne'),
            Set.indicator_of_mem (Set.mem_singleton t)]
          ring
        rw [hfval]
        have h1 : Filter.Tendsto (fun n : ℕ =>
            Real.arctan ((t - t) / (1 / ((n : ℝ) + 1))))
            Filter.atTop (nhds 0) := by
          simp only [sub_self]
          exact hzero
        have h3 := h1.sub (hbot (a - t) (by linarith))
        have hval : (0 : ℝ) - -(Real.pi / 2) = Real.pi / 2 := by ring
        rw [hval] at h3
        exact h3
      · have hfval : f t = 0 := by
          simp only [hf_def]
          rw [Set.indicator_of_notMem (fun (h : t ∈ Set.Ioo a b) => lt_asymm htb h.2),
            Set.indicator_of_notMem
              (by simp only [Set.mem_singleton_iff]
                  exact (hab.trans htb).ne'),
            Set.indicator_of_notMem
              (by simp only [Set.mem_singleton_iff]; exact htb.ne')]
          ring
        rw [hfval]
        have h3 := (hbot (b - t) (by linarith)).sub (hbot (a - t) (by linarith))
        rw [sub_self] at h3
        exact h3
  -- +- dominated convergence under the constant bound π
  have hbdd : ∀ (n : ℕ) (t : ℝ),
      ‖Real.arctan ((b - t) / (1 / ((n : ℝ) + 1)))
        - Real.arctan ((a - t) / (1 / ((n : ℝ) + 1)))‖ ≤ Real.pi := by
    intro n t
    rw [Real.norm_eq_abs, abs_le]
    have h1 := Real.arctan_lt_pi_div_two ((b - t) / (1 / ((n : ℝ) + 1)))
    have h2 := Real.neg_pi_div_two_lt_arctan ((b - t) / (1 / ((n : ℝ) + 1)))
    have h3 := Real.arctan_lt_pi_div_two ((a - t) / (1 / ((n : ℝ) + 1)))
    have h4 := Real.neg_pi_div_two_lt_arctan ((a - t) / (1 / ((n : ℝ) + 1)))
    constructor <;> linarith
  have hdct := MeasureTheory.tendsto_integral_of_dominated_convergence
    (F := fun n t => Real.arctan ((b - t) / (1 / ((n : ℝ) + 1)))
      - Real.arctan ((a - t) / (1 / ((n : ℝ) + 1))))
    (f := f) (μ := μ) (bound := fun _ => Real.pi)
    (fun n => ((Real.continuous_arctan.comp (by fun_prop)).sub
      (Real.continuous_arctan.comp (by fun_prop))).aestronglyMeasurable)
    (integrable_const Real.pi)
    (fun n => Filter.Eventually.of_forall (hbdd n))
    (Filter.Eventually.of_forall hlim)
  rw [hint_f] at hdct
  exact hdct

/-- **C — measure uniqueness from resolvent-integral agreement** (the R5
Poisson/Stieltjes-inversion engine): two finite Borel measures on ℝ with
equal resolvent transforms at every non-real `z` are EQUAL. Chain:
imaginary parts give Poisson-transform agreement; the arctan/Fubini
identity gives agreement of `π·μ(Ioo a b) + ½π·(endpoint atoms)` for all
`a < b`; a symmetric shrink `(a − 1/(n+1), b + 1/(n+1)) ↓ [a, b]` kills
the moving endpoint atoms (disjoint singletons of a finite measure are
summable, so their masses tend to zero) and recovers every closed
interval; `Measure.ext_of_Icc` closes. -/
theorem measure_ext_of_integral_resolvent_eq (μ ν : Measure ℝ)
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (h : ∀ z : ℂ, z.im ≠ 0 →
      ∫ t, ((t : ℂ) - z)⁻¹ ∂μ = ∫ t, ((t : ℂ) - z)⁻¹ ∂ν) :
    μ = ν := by
  -- +- 1. the Poisson transforms agree
  have hpoisson : ∀ y : ℝ, 0 < y → ∀ s : ℝ,
      ∫ t, y / ((t - s) ^ 2 + y ^ 2) ∂μ
        = ∫ t, y / ((t - s) ^ 2 + y ^ 2) ∂ν := by
    intro y hy s
    have hzim : ((s : ℂ) + (y : ℂ) * Complex.I).im ≠ 0 := by
      simpa using hy.ne'
    rw [integral_poisson_eq_im_integral μ y s hy.ne',
      integral_poisson_eq_im_integral ν y s hy.ne', h _ hzim]
  -- +- 2. the arctan-difference integrals agree
  have hG : ∀ (a b : ℝ), a ≤ b → ∀ y : ℝ, 0 < y →
      ∫ t, (Real.arctan ((b - t) / y) - Real.arctan ((a - t) / y)) ∂μ
        = ∫ t, (Real.arctan ((b - t) / y)
            - Real.arctan ((a - t) / y)) ∂ν := by
    intro a b hab y hy
    rw [integral_arctan_diff_eq μ y a b hy hab,
      integral_arctan_diff_eq ν y a b hy hab]
    apply intervalIntegral.integral_congr
    intro s _
    exact hpoisson y hy s
  -- +- 3. the G-functional agrees at every a < b
  have hGlim : ∀ (a b : ℝ), a < b →
      Real.pi * (μ (Set.Ioo a b)).toReal + Real.pi / 2 * (μ {a}).toReal
        + Real.pi / 2 * (μ {b}).toReal
      = Real.pi * (ν (Set.Ioo a b)).toReal + Real.pi / 2 * (ν {a}).toReal
        + Real.pi / 2 * (ν {b}).toReal := by
    intro a b hab
    refine tendsto_nhds_unique
      ((tendsto_integral_arctan_diff μ a b hab).congr fun n => ?_)
      (tendsto_integral_arctan_diff ν a b hab)
    exact hG a b hab.le _ (by positivity)
  -- +- 4. equality on every closed interval, by symmetric shrink
  have hIcc : ∀ ⦃a b : ℝ⦄, a ≤ b → μ (Set.Icc a b) = ν (Set.Icc a b) := by
    intro a b hab
    have he_pos : ∀ n : ℕ, (0 : ℝ) < 1 / ((n : ℝ) + 1) :=
      fun n => by positivity
    set s : ℕ → Set ℝ :=
      fun n => Set.Ioo (a - 1 / ((n : ℝ) + 1)) (b + 1 / ((n : ℝ) + 1))
      with hs_def
    have hanti : Antitone s := by
      intro m n hmn
      have hstep : 1 / ((n : ℝ) + 1) ≤ 1 / ((m : ℝ) + 1) :=
        one_div_le_one_div_of_le (by positivity)
          (by exact_mod_cast Nat.succ_le_succ hmn)
      simp only [hs_def]
      exact Set.Ioo_subset_Ioo (by linarith) (by linarith)
    have hinter : ⋂ n, s n = Set.Icc a b := by
      ext t
      simp only [hs_def, Set.mem_iInter, Set.mem_Ioo, Set.mem_Icc]
      constructor
      · intro hall
        constructor
        · by_contra hlt
          rw [not_le] at hlt
          obtain ⟨n, hn⟩ := exists_nat_one_div_lt
            (show (0 : ℝ) < a - t by linarith)
          have hcon := (hall n).1
          linarith
        · by_contra hlt
          rw [not_le] at hlt
          obtain ⟨n, hn⟩ := exists_nat_one_div_lt
            (show (0 : ℝ) < t - b by linarith)
          have hcon := (hall n).2
          linarith
      · intro ht n
        exact ⟨by linarith [he_pos n, ht.1], by linarith [he_pos n, ht.2]⟩
    -- continuity from above, in toReal form
    have hcont : ∀ (ρ : Measure ℝ), IsFiniteMeasure ρ →
        Filter.Tendsto (fun n => (ρ (s n)).toReal) Filter.atTop
          (nhds ((ρ (Set.Icc a b)).toReal)) := by
      intro ρ hρ
      haveI := hρ
      have h0 := MeasureTheory.tendsto_measure_iInter_atTop (μ := ρ)
        (fun n => measurableSet_Ioo.nullMeasurableSet) hanti
        ⟨0, measure_ne_top ρ _⟩
      rw [hinter] at h0
      exact (ENNReal.tendsto_toReal (measure_ne_top ρ _)).comp h0
    -- the moving endpoint atoms vanish
    have hatom : ∀ (ρ : Measure ℝ), IsFiniteMeasure ρ →
        ∀ g : ℕ → ℝ, Function.Injective g →
        Filter.Tendsto (fun n => (ρ {g n}).toReal) Filter.atTop (nhds 0) := by
      intro ρ hρ g hg
      haveI := hρ
      have hdisj : Pairwise (Function.onFun Disjoint
          fun n => ({g n} : Set ℝ)) := by
        intro m n hmn
        simp only [Function.onFun, Set.disjoint_singleton_left,
          Set.mem_singleton_iff]
        exact fun hcon => hmn (hg hcon)
      have htsum : (∑' n, ρ {g n}) ≠ ⊤ := by
        rw [← MeasureTheory.measure_iUnion hdisj
          (fun n => measurableSet_singleton (g n))]
        exact measure_ne_top ρ _
      have h0 := ENNReal.tendsto_atTop_zero_of_tsum_ne_top htsum
      have h1 := (ENNReal.tendsto_toReal (by simp)).comp h0
      simpa only [Function.comp_def, ENNReal.toReal_zero] using h1
    have hinjA : Function.Injective
        (fun n : ℕ => a - 1 / ((n : ℝ) + 1)) := by
      intro m n hmn
      simp only at hmn
      have h1 : 1 / ((m : ℝ) + 1) = 1 / ((n : ℝ) + 1) := by linarith
      have hm0 : ((m : ℝ) + 1) ≠ 0 := by positivity
      have hn0 : ((n : ℝ) + 1) ≠ 0 := by positivity
      field_simp at h1
      have h2 : (m : ℝ) = (n : ℝ) := by linarith
      exact_mod_cast h2
    have hinjB : Function.Injective
        (fun n : ℕ => b + 1 / ((n : ℝ) + 1)) := by
      intro m n hmn
      simp only at hmn
      have h1 : 1 / ((m : ℝ) + 1) = 1 / ((n : ℝ) + 1) := by linarith
      have hm0 : ((m : ℝ) + 1) ≠ 0 := by positivity
      have hn0 : ((n : ℝ) + 1) ≠ 0 := by positivity
      field_simp at h1
      have h2 : (m : ℝ) = (n : ℝ) := by linarith
      exact_mod_cast h2
    have hμlim := (((hcont μ ‹_›).const_mul Real.pi).add
        ((hatom μ ‹_› _ hinjA).const_mul (Real.pi / 2))).add
        ((hatom μ ‹_› _ hinjB).const_mul (Real.pi / 2))
    have hνlim := (((hcont ν ‹_›).const_mul Real.pi).add
        ((hatom ν ‹_› _ hinjA).const_mul (Real.pi / 2))).add
        ((hatom ν ‹_› _ hinjB).const_mul (Real.pi / 2))
    have hterm : ∀ n : ℕ,
        Real.pi * (μ (s n)).toReal
          + Real.pi / 2 * (μ {a - 1 / ((n : ℝ) + 1)}).toReal
          + Real.pi / 2 * (μ {b + 1 / ((n : ℝ) + 1)}).toReal
        = Real.pi * (ν (s n)).toReal
          + Real.pi / 2 * (ν {a - 1 / ((n : ℝ) + 1)}).toReal
          + Real.pi / 2 * (ν {b + 1 / ((n : ℝ) + 1)}).toReal := by
      intro n
      have hab' : a - 1 / ((n : ℝ) + 1) < b + 1 / ((n : ℝ) + 1) := by
        have := he_pos n
        linarith
      simpa only [hs_def] using
        hGlim (a - 1 / ((n : ℝ) + 1)) (b + 1 / ((n : ℝ) + 1)) hab'
    have hlimeq := tendsto_nhds_unique (hμlim.congr hterm) hνlim
    simp only [mul_zero, add_zero] at hlimeq
    have htoReal : (μ (Set.Icc a b)).toReal = (ν (Set.Icc a b)).toReal :=
      mul_left_cancel₀ Real.pi_ne_zero hlimeq
    exact (ENNReal.toReal_eq_toReal_iff' (measure_ne_top μ _)
      (measure_ne_top ν _)).mp htoReal
  -- +- 5. closed intervals determine the measure
  exact MeasureTheory.Measure.ext_of_Icc μ ν hIcc

/-! ### The diagonal-measure step, named (s832)

Through s831 the composition of C with B2 lived only as an anonymous `have`
inside `spectral_uniqueBW`'s proof, so the fact it establishes — *two PVMs
representing the same operator induce the same diagonal spectral measure* —
was proved and unreachable. That fact is exactly what the legacy
measurable-grade chain in `SpectralTheorem.lean` **axiomatized**, as the
private `scalarMeasure_agree_Ico_of_represents` — deleted in s839 with the rest
of that warrant-empty chain (`prop-2026-08-13-001`), the deletion this naming
made safe — whose docstring said
the warrant is missing because "the Stieltjes inversion formula and
Herglotz–Nevanlinna representation are not in Mathlib v4.30" and would cost
"~500–800 lines of complex-analytic infrastructure". Sessions 775–781 built
that infrastructure in-house, one file over; nobody connected the two
because the connecting statement had no name.

The two theorems below are that name. They add no mathematics — the proof of
the first is the `have` verbatim — and they are what makes the axiom's
content *citable* rather than merely present. -/

/-- **The diagonal spectral measures agree** (B2 ∘ C, named s832): two Borel
PVMs representing the same self-adjoint operator at weak-operator grade
induce the *same* scalar spectral measure at every state.

This is the measure-level heart of `spectral_uniqueBW`, extracted so it can
be cited. It is strictly stronger than the legacy private axiom
`SpectralTheorem.scalarMeasure_agree_Ico_of_represents` (deleted s839), which
asserted the same agreement only on half-open intervals and only at the
measurable grade (whose predicate `PVMRepresents` carried two REFUTED axioms in
its type; deleted s905). -/
theorem scalarPVMMeasureB_agree_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂) (x : H) :
    BorelPVM.scalarPVMMeasureB E₁ x = BorelPVM.scalarPVMMeasureB E₂ x :=
  measure_ext_of_integral_resolvent_eq _ _
    (fun z hz => integral_resolvent_eq_of_representsBW T hsa E₁ E₂ h₁ h₂ z hz x)

/-- **The legacy axiom's conclusion, proved at the successor grade** (s832).

`SpectralTheorem.scalarMeasure_agree_Ico_of_represents` was a private *axiom*
(deleted s839) asserting exactly this equality — scalar spectral measures of two
representing PVMs agree on `Ico a b` — over the measurable-grade predicate.
Here it is a *theorem* over `RepresentsBW`, with the standard kernel closure
and nothing else, and without the `a < b` side condition the axiom carries.

Stated separately from `scalarPVMMeasureB_agree_of_representsBW` because the
interval form is the one the legacy chain consumes, so the correspondence
between the axiom and its built replacement is visible at a glance rather
than reconstructed by a reader. -/
theorem scalarPVMMeasureB_Ico_agree_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂)
    (x : H) (a b : ℝ) :
    BorelPVM.scalarPVMMeasureB E₁ x (Set.Ico a b)
      = BorelPVM.scalarPVMMeasureB E₂ x (Set.Ico a b) := by
  rw [scalarPVMMeasureB_agree_of_representsBW T hsa E₁ E₂ h₁ h₂ x]

/-- **Weak-operator-grade uniqueness — the Stage-4 R-road, CLOSED (s781).**

Two Borel PVMs representing the same self-adjoint operator at
weak-operator grade are EQUAL. The agreement chain, R0–R5 end to end:
lower bound `‖(T−z)x‖ ≥ |Im z|·‖x‖` (A1, symmetry kills the cross term)
→ dense range of `T − z` off the real axis (A2, adjoint-domain
membership + A1′ at `z̄`) → resolvent agreement `R_{E₁}(z) = R_{E₂}(z)`
(A3: both are R4c left inverses on the dense range) → equal diagonal
resolvent transforms (B2: matrix elements are limits of sampled sums,
R3b + B1) → equal diagonal spectral measures (C: Poisson-kernel
Stieltjes inversion, symmetric shrink, `Measure.ext_of_Icc`) → equal
band projections (diagonal collapse +
`OrthogonalProjection.ext_of_diag_inner`) → equal PVMs (`BorelPVM.ext`).

Physically: the energy content a self-adjoint Hamiltonian assigns to
every state at every complex driving frequency pins down the full
band-resolved spectral decomposition — there is exactly one way to
distribute a self-adjoint operator over energy bands.

The scalar-grade analogue of this statement is FALSE
(`representsB_not_unique`) — the strengthened hypothesis is not
decorative: the first-moment clause is exactly what the strong tie
`tendsto_stepApprox_id_of_representsBW` consumes. Route (ii) of the
program bank, with the C₀/Stone–Weierstrass leg replaced by the
pre-registered route-(i) fallback engine at the measure level (Stieltjes
inversion) — the C0 recon found no Mathlib shortcut and the Poisson
route is self-contained. -/
theorem spectral_uniqueBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E₁ E₂ : BorelPVM H)
    (h₁ : RepresentsBW T hsa E₁) (h₂ : RepresentsBW T hsa E₂) :
    E₁ = E₂ := by
  -- +- the diagonal spectral measures agree at every state (B2 + C).
  -- s832: this step is now the named `scalarPVMMeasureB_agree_of_representsBW`
  -- above rather than an anonymous `have`, so the fact is citable outside
  -- this proof — it is the content the legacy measurable-grade chain
  -- axiomatizes.
  have hμ : ∀ x : H, BorelPVM.scalarPVMMeasureB E₁ x
      = BorelPVM.scalarPVMMeasureB E₂ x :=
    fun x => scalarPVMMeasureB_agree_of_representsBW T hsa E₁ E₂ h₁ h₂ x
  -- +- band projections agree: diagonal matrix elements are measure masses
  refine BorelPVM.ext (fun S hS => ?_)
  refine OrthogonalProjection.ext_of_diag_inner _ _ (fun x => ?_)
  rw [E₁.inner_proj_collapse x x hS, E₂.inner_proj_collapse x x hS,
    inner_self_complex, inner_self_complex]
  have h1 := congrArg (fun ρ : MeasureTheory.Measure ℝ => ρ S) (hμ x)
  rw [BorelPVM.scalarPVMMeasureB_apply E₁ x S hS,
    BorelPVM.scalarPVMMeasureB_apply E₂ x S hS] at h1
  have h2 : ‖(E₁.proj S hS).toClm x‖ * ‖(E₁.proj S hS).toClm x‖
      = ‖(E₂.proj S hS).toClm x‖ * ‖(E₂.proj S hS).toClm x‖ :=
    (ENNReal.ofReal_eq_ofReal_iff (mul_self_nonneg _)
      (mul_self_nonneg _)).mp h1
  have h3 : ‖(E₁.proj S hS).toClm x‖ ^ 2 = ‖(E₂.proj S hS).toClm x‖ ^ 2 := by
    rw [pow_two, pow_two]
    exact h2
  exact_mod_cast h3

/-! ## Stage 5 — the exists-unique front theorem -/

/-- **The spectral theorem at Borel grade** (Stage 5's front theorem,
s781): every unbounded self-adjoint operator on a nontrivial complex
Hilbert space is represented by EXACTLY ONE Borel PVM at the
sign-reading weak-operator grade. Existence is the constructed lift
(`representsBW_lift`, s775 — RMK + bounded transform + the §16
first-moment chain); uniqueness is the R-road agreement argument
(`spectral_uniqueBW`, s781).

Per the program bank §0/§5 this is the honest successor of the legacy
private `spectral_theorem_axiom`: the exists-unique statement that axiom
asserted — at the grade where it is actually true (`RepresentsB`
uniqueness is FALSE, `representsB_not_unique`) — now carried by a
kernel-checked term with no spectral axioms, over measurable bands only
(the all-sets `proj` field is what made the axiom's existence half
unprovable in ZFC). Its deprecation remains a level-2 proposal. -/
theorem spectral_theoremB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃! E : BorelPVM H, RepresentsBW T hsa E :=
  ⟨spectralBorelPVMUnbounded T hsa, representsBW_lift T hsa,
   fun E hE => spectral_uniqueBW T hsa E (spectralBorelPVMUnbounded T hsa)
     hE (representsBW_lift T hsa)⟩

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

-- R4: the resolvent symbol at z = i is bounded by 1 and uniformly
-- continuous — the two integralBoundedB hypotheses are dischargeable.
example (t : ℝ) : ‖((t : ℂ) - Complex.I)⁻¹‖ ≤ 1 / |Complex.I.im| :=
  BoundedTransformLift.resolventSymbol_norm_le (by simp) t

example : UniformContinuous (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹) :=
  BoundedTransformLift.resolventSymbol_uniformContinuous (z := Complex.I)
    (by simp)

-- R4: the left inverse, fully instantiated at z = i for any
-- weak-operator-grade representation.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : BorelPVM H)
    (hbw : BoundedTransformLift.RepresentsBW T hsa E) (x : T.domain) :
    BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹)
      (1 / |Complex.I.im|) (by positivity)
      (BoundedTransformLift.resolventSymbol_norm_le (by simp))
      (BoundedTransformLift.resolventSymbol_uniformContinuous (by simp))
      (T.toFun x - Complex.I • (↑x : H)) = (↑x : H) :=
  BoundedTransformLift.resolvent_left_inverse_of_representsBW T hsa E hbw
    Complex.I (by simp) _ _ _ x

-- R5/A1′: the resolvent-defect lower bound, instantiated at z = i.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (x : T.domain) :
    |Complex.I.im| * ‖(↑x : H)‖ ≤ ‖T.toFun x - Complex.I • (↑x : H)‖ :=
  BoundedTransformLift.abs_im_mul_norm_le_norm_sub_smul T hsa Complex.I x

-- R5/C: the measure-uniqueness engine's hypothesis is reflexively
-- dischargeable — the statement is not vacuously strong.
example (μ : MeasureTheory.Measure ℝ) [MeasureTheory.IsFiniteMeasure μ] :
    μ = μ :=
  BoundedTransformLift.measure_ext_of_integral_resolvent_eq μ μ
    (fun _ _ => rfl)

-- R5: uniqueness pins the two known representations of the identity to
-- each other — the Dirac PVM at +1 IS the constructed lift.
example [Nontrivial H] :
    BorelPVM.dirac (H := H) 1
      = BoundedTransformLift.spectralBorelPVMUnbounded
          UnboundedOperator.idOp UnboundedOperator.idOp_isSelfAdjoint :=
  BoundedTransformLift.spectral_uniqueBW _ _ _ _
    BoundedTransformLift.representsBW_dirac_one_idOp
    (BoundedTransformLift.representsBW_lift _ _)

-- Stage 5: the front theorem projects back to weak-operator existence.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    ∃ E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E :=
  (BoundedTransformLift.spectral_theoremB T hsa).exists

-- s832: the named diagonal-measure step is reachable from outside the
-- uniqueness proof — the property the extraction exists to give it.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E₁ E₂ : BorelPVM H)
    (h₁ : BoundedTransformLift.RepresentsBW T hsa E₁)
    (h₂ : BoundedTransformLift.RepresentsBW T hsa E₂) (x : H) :
    BorelPVM.scalarPVMMeasureB E₁ x (Set.Ico 0 1)
      = BorelPVM.scalarPVMMeasureB E₂ x (Set.Ico 0 1) :=
  BoundedTransformLift.scalarPVMMeasureB_Ico_agree_of_representsBW
    T hsa E₁ E₂ h₁ h₂ x 0 1

end Probes

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedTransformLift.spectral_existsBW
assert_no_sorry BoundedTransformLift.spectral_uniqueBW

-- s832: the extracted diagonal-measure step. Pinned pure-kernel because the
-- whole point of naming it is that it is the axiom-free replacement for a
-- private axiom in `SpectralTheorem.lean`; if it ever acquires an axiom the
-- claim in `SpectralGeneralCaseAudit.lean` §14g stops being true and the
-- build says so.
assert_no_sorry BoundedTransformLift.scalarPVMMeasureB_agree_of_representsBW
assert_no_sorry BoundedTransformLift.scalarPVMMeasureB_Ico_agree_of_representsBW
assert_pure_kernel BoundedTransformLift.scalarPVMMeasureB_agree_of_representsBW
assert_pure_kernel BoundedTransformLift.scalarPVMMeasureB_Ico_agree_of_representsBW
end PhysProof
-- ============================================================
