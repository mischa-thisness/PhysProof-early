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
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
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
      simp only []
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

end Probes

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedTransformLift.spectral_existsBW
end PhysProof
-- ============================================================
