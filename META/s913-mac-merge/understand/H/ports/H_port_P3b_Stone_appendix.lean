-- UNIT H port P3b (P3 + appendix): THEIRS' (bcf4c0c76) Stone additions, ported verbatim on top of OURS' oleans.
-- Renames (collisions with OURS only): eq_of_generator_eq -> eq_of_generator_eq_mac,
--   generator_injective -> generator_injective_mac, exp_diff_quot_tendsto (private in the module) -> copied as exp_diff_quot_tendsto_H,
--   stones_theorem_bijection_nontrivial_axiom -> stones_bijection_mac (THEIRS' proof body, BASE statement).
-- Source line ranges are of H/src/theirs/StonesTheorem.lean and H/src/theirs/BorelGradeUnbounded.lean.
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import Mathlib.Analysis.InnerProductSpace.Calculus
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ===== (0) THEIRS BorelGradeUnbounded l.622-640: offDiagOpB_tendsto_unbOpB_of_L2 (calls THEIRS' isometry, renamed _mac, l.580-620) =====
namespace BorelPVM
open Filter
open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le)
open ProjectionValuedMeasure in
/-- The spectral isometry also compares a bounded symbol with an unbounded one
on its full square-integrability domain. Passing bounded truncations to the
limit identifies the actual vector distance, not merely weak convergence. -/
theorem norm_offDiagOpB_sub_unbOpB_sq_mac (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ}
    (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (hf : Measurable f)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
      ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hd (n : ℕ) : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + (n : ℝ) := fun t =>
    (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
  have heq (n : ℕ) :
      ‖offDiagOpB E g hg hgb x -
        offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2 =
      ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    have h := congrArg (fun T : H →L[ℂ] H => T x)
      (offDiagOpB_sub E g (symTrunc f n) hg hgb
        (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (hg.sub (symTrunc_measurable hf n)) (hd n))
    simp only [ContinuousLinearMap.sub_apply] at h
    rw [← h, norm_offDiagOpB_apply_sq]
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x -
      offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    ((tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm).pow 2
  have hint : Integrable (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
      (scalarPVMMeasureB E x) :=
    ((mem_unbDomainB_of_bounded E hg hgb x : Integrable _ _).add hx).const_mul 2
  have hR := tendsto_integral_of_dominated_convergence
    (μ := scalarPVMMeasureB E x)
    (F := fun n t => ‖g t - symTrunc f n t‖ ^ 2)
    (f := fun t => ‖g t - f t‖ ^ 2)
    (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hint (fun n => Eventually.of_forall fun t => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      have hb : ‖g t - symTrunc f n t‖ ≤ ‖g t‖ + ‖f t‖ :=
        (norm_sub_le _ _).trans (add_le_add le_rfl (norm_symTrunc_le f n t))
      have hs := pow_le_pow_left₀ (norm_nonneg _) hb 2
      nlinarith [sq_nonneg (‖g t‖ - ‖f t‖)])
    (Eventually.of_forall fun t =>
      ((tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm).pow 2)
  exact tendsto_nhds_unique (hL.congr heq) hR

/-- Scalar `L²` convergence to a possibly unbounded symbol gives strong
convergence of the bounded spectral integrals on the symbol's domain. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq_mac E (g i) f (hg i) (hgb i) hf hx,
    Real.sqrt_sq (norm_nonneg _)]
end BorelPVM

-- ===== (1) THEIRS StonesTheorem l.1287-1392: orbit derivative + uniqueness =====
namespace StronglyContUnitaryGroup

/-- A state in the generator domain has a differentiable orbit, with velocity
`i U(t) A x`. The factor `i` comes from the defining quotient `(U(h)x - x)/(ih)`.
Only the group law, strong continuity, and that quotient limit are used.

This is the time-evolution equation on the domain of the Hamiltonian; no
boundedness of the generator is assumed. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  apply hasDerivAt_iff_tendsto_slope_zero.mpr
  have hlim := ((G.U t).toClm.continuous.tendsto _).comp
    (x.property.choose_spec.const_smul Complex.I)
  have heq : ∀ s : ℝ,
      s⁻¹ • ((G.U (t + s)).toClm (x : H) - (G.U t).toClm (x : H)) =
      (G.U t).toClm (Complex.I • (((s : ℂ) * Complex.I)⁻¹ •
        ((G.U s).toClm (x : H) - (x : H)))) := by
    intro s
    rw [G.map_add, ContinuousLinearMap.comp_apply, ← map_sub]
    rw [← (G.U t).toClm.map_smul_of_tower]
    congr 1
    rw [smul_smul, mul_inv_rev, ← mul_assoc, mul_inv_cancel₀ Complex.I_ne_zero, one_mul]
    rw [← Complex.ofReal_inv, Complex.coe_smul]
  simp_rw [heq]
  simpa only [Function.comp_def, map_smul] using hlim

/-- The orbit derivative is `i A (U(t)x)`, with domain invariance providing the
domain witness. This form of the evolution equation permits comparison of
different groups with the same generator. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply_generator (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • G.generator.toFun
        ⟨(G.U t).toClm (x : H), G.generator_domain_invariant t x x.property⟩) t := by
  rw [G.generator_commutes_value]
  exact G.hasDerivAt_apply x t

/-- A strongly continuous unitary group is uniquely determined by its generator.
Equality here includes the exact domains and values of the unbounded operators.

On their common dense domain, symmetry makes `⟨G(t)x, K(t)x⟩` have zero
derivative. This overlap stays equal to `⟨x,x⟩`; unitarity and the squared-distance
identity then force the two trajectories to agree. Continuity extends that
equality to every state. The proof uses neither a spectral construction nor the
admitted full Stone bijection. Reference: Reed & Simon I, VIII.8, uniqueness. -/
theorem eq_of_generator_eq_mac (G K : StronglyContUnitaryGroup H)
    (hgen : G.generator = K.generator) : G = K := by
  have hvalue {A B : UnboundedOperator H} (h : A = B) (z : H)
      (hzA : z ∈ A.domain) (hzB : z ∈ B.domain) :
      A.toFun ⟨z, hzA⟩ = B.toFun ⟨z, hzB⟩ := by
    subst B
    rfl
  have hdom : G.generator.domain = K.generator.domain := congrArg UnboundedOperator.domain hgen
  have hOnDomain (x : G.generator.domain) (t : ℝ) :
      (G.U t).toClm (x : H) = (K.U t).toClm (x : H) := by
    have hxK : (x : H) ∈ K.generator.domain := hdom ▸ x.property
    have hderiv : ∀ s : ℝ, HasDerivAt
        (fun r : ℝ => @inner ℂ H _ ((G.U r).toClm (x : H)) ((K.U r).toClm (x : H)))
        0 s := by
      intro s
      have hKmem := K.generator_domain_invariant s x hxK
      have hGmem : (K.U s).toClm (x : H) ∈ G.generator.domain :=
        le_of_eq hdom.symm hKmem
      have hsym := G.generator_isSymmetric
        ⟨(G.U s).toClm (x : H), G.generator_domain_invariant s x x.property⟩
        ⟨(K.U s).toClm (x : H), hGmem⟩
      have hU := G.hasDerivAt_apply_generator x s
      have hV := K.hasDerivAt_apply_generator ⟨(x : H), hxK⟩ s
      convert hU.inner ℂ hV using 1
      rw [inner_smul_right, inner_smul_left, Complex.conj_I, ← hvalue hgen _ hGmem hKmem,
        hsym]
      ring
    have hinner := is_const_of_deriv_eq_zero (fun s => (hderiv s).differentiableAt)
      (fun s => (hderiv s).deriv) t 0
    simp only [G.map_zero, K.map_zero, UnitaryOp.one, ContinuousLinearMap.id_apply] at hinner
    have hnorm : ‖(G.U t).toClm (x : H) - (K.U t).toClm (x : H)‖ ^ 2 = 0 := by
      rw [norm_sub_sq (𝕜 := ℂ), hinner, (G.U t).norm_apply, (K.U t).norm_apply,
        inner_self_eq_norm_sq]
      ring
    exact sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hnorm))
  have hU : G.U = K.U := by
    funext t
    apply UnitaryOp.ext'
    ext x
    exact G.generator.domain_dense.induction
      (fun z hz => hOnDomain ⟨z, hz⟩ t)
      (isClosed_eq (G.U t).toClm.continuous (K.U t).toClm.continuous) x
  cases G
  cases K
  cases hU
  rfl

/-- Taking the generator is injective: the Hamiltonian determines the entire
strongly continuous unitary evolution. Reference: Reed & Simon I, VIII.8. -/
theorem generator_injective_mac :
    Function.Injective (generator (H := H)) :=
  fun G K h => G.eq_of_generator_eq_mac K h

#check @hasDerivAt_apply
#check @hasDerivAt_apply_generator
#check @eq_of_generator_eq_mac
#check @generator_injective_mac

end StronglyContUnitaryGroup

-- ===== (2) copy of the module-private lemma exp_diff_quot_tendsto (THEIRS l.1394-1451 = BASE text) =====
/-- The exponential difference quotient (e^{iαt} - 1)/(it) converges to α as t → 0.

This is the key pointwise convergence underlying Stone's theorem: the spectral
integrand (e^{iλt}-1)/(it) converges to λ for each λ. Combined with the
dominated bound |(e^{iλt}-1)/(it)| ≤ |λ|, this gives PVM convergence.

The proof uses the derivative of t ↦ exp(iαt) at t=0, which is iα. -/
theorem exp_diff_quot_tendsto_H (α : ℝ) :
    Filter.Tendsto (fun t : ℝ => (Complex.exp (Complex.I * (t : ℂ) * (α : ℂ)) - 1) /
      (Complex.I * (t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (α : ℂ)) := by
  -- The derivative of f(t) = exp(iαt) at t=0 is iα
  -- So the slope (f(t) - f(0))/t → iα, and dividing by i gives → α
  set f : ℝ → ℂ := fun t => Complex.exp (Complex.I * (t : ℂ) * (α : ℂ))
  have hf0 : f 0 = 1 := by simp [f, Complex.exp_zero]
  -- Derivative: f'(t) = iα · exp(iαt), so f'(0) = iα · 1 = iα
  have hderiv : HasDerivAt f (Complex.I * (α : ℂ)) 0 := by
    -- g(t) = I * t * α has derivative I * α at any point
    have h1 : HasDerivAt (fun t : ℝ => Complex.I * (t : ℂ) * (α : ℂ))
        (Complex.I * 1 * (α : ℂ)) 0 := by
      apply HasDerivAt.mul_const
      exact (hasDerivAt_id (0 : ℝ)).ofReal_comp.const_mul Complex.I
    rw [mul_one] at h1
    -- exp(g(t)) has derivative exp(g(0)) * g'(0) = exp(0) * (I*α) = I*α
    have h2 := (Complex.hasDerivAt_exp (Complex.I * (0 : ℝ) * (α : ℂ))).comp 0 h1
    simp only [Complex.ofReal_zero, mul_zero, zero_mul, Complex.exp_zero, one_mul] at h2
    exact h2
  -- slope f 0 t = (f(t) - f(0))/(t - 0) = (f(t) - 1)/t → iα
  have hslope : Filter.Tendsto (fun t : ℝ => (f t - 1) / ((t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (Complex.I * (α : ℂ))) := by
    have h := hasDerivAt_iff_tendsto_slope.mp hderiv
    apply h.congr
    intro t
    simp only [slope, vsub_eq_sub, sub_zero, hf0]
    -- Goal: t⁻¹ • (f t - 1) = (f t - 1) / ↑t
    -- The LHS is ℝ-scalar action: (t⁻¹ : ℝ) • (v : ℂ)
    -- The RHS is ℂ-division: (v : ℂ) / (↑t : ℂ)
    change (t⁻¹ : ℝ) • (f t - 1) = (f t - 1) / ((t : ℝ) : ℂ)
    simp only [Complex.real_smul, div_eq_mul_inv, Complex.ofReal_inv, mul_comm]
  -- (f(t)-1)/(it) = (-I) · (f(t)-1)/t
  -- So multiply hslope by (-I) to get Tendsto of (-I)·(f(t)-1)/t,
  -- then use congr to switch to (f(t)-1)/(it).
  have hfactor : ∀ t : ℝ, t ≠ 0 →
      (f t - 1) / (Complex.I * (t : ℂ)) =
      (-Complex.I) * ((f t - 1) / ((t : ℂ))) := by
    intro t ht
    rw [div_eq_mul_inv, mul_inv_rev, ← mul_assoc, Complex.inv_I, div_eq_mul_inv]
    ring
  -- Step 1: (-I) · hslope → (-I)(I·α) = α
  have hscaled : Filter.Tendsto (fun t : ℝ => (-Complex.I) * ((f t - 1) / ((t : ℂ))))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((-Complex.I) * (Complex.I * (α : ℂ)))) :=
    hslope.const_mul (-Complex.I)
  -- Step 2: (-I)(I·α) = α
  rw [show (-Complex.I) * (Complex.I * (α : ℂ)) = (α : ℂ) from by
    rw [← mul_assoc]; simp [Complex.I_mul_I]] at hscaled
  -- Step 3: Use congr' to switch from (-I)·(f(t)-1)/t to (f(t)-1)/(it)
  exact hscaled.congr' (eventually_nhdsWithin_of_forall fun t ht =>
    (hfactor t ht).symm)

-- ===== (3) THEIRS StonesTheorem l.1453-1580: scalar phase controls =====
/-! ### Concrete controls for generator uniqueness

The scalar phase motions on the nontrivial Hilbert space `ℂ` certify that the
hypotheses are inhabited, check the generator sign, and refute the weakened
claim that equal domains alone determine the group. These controls are local
constructions; they do not use the full Stone bijection.
-/

private def scalarPhaseGroup (a : ℝ) : StronglyContUnitaryGroup ℂ where
  U t := {
    toClm := expFun t a • ContinuousLinearMap.id ℂ ℂ
    inner_preserving := by
      intro x y
      change inner ℂ (expFun t a • x) (expFun t a • y) = inner ℂ x y
      rw [inner_smul_left, inner_smul_right, ← mul_assoc]
      have h := congr_fun (expFun_conj_mul t) a
      change starRingEnd ℂ (expFun t a) * expFun t a = 1 at h
      rw [h, one_mul]
    surjective := by
      intro y
      refine ⟨expFun (-t) a • y, ?_⟩
      change expFun t a • (expFun (-t) a • y) = y
      rw [smul_smul]
      have h := congr_fun (expFun_mul t (-t)) a
      change expFun t a * expFun (-t) a = expFun (t + -t) a at h
      rw [h, add_neg_cancel, expFun_zero, one_smul]
  }
  map_zero := by
    apply UnitaryOp.ext'
    change expFun 0 a • ContinuousLinearMap.id ℂ ℂ = ContinuousLinearMap.id ℂ ℂ
    rw [expFun_zero, one_smul]
  map_add s t := by
    apply ContinuousLinearMap.ext
    intro z
    change expFun (s + t) a • z = expFun s a • (expFun t a • z)
    rw [smul_smul]
    have h := congr_fun (expFun_mul s t) a
    change expFun s a * expFun t a = expFun (s + t) a at h
    rw [h]
  strong_continuity := by
    intro z
    change Continuous (fun t : ℝ => Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) • z)
    exact (Complex.continuous_exp.comp
      ((continuous_const.mul Complex.continuous_ofReal).mul_const (a : ℂ))).smul continuous_const

private theorem scalarPhaseGroup_quotient (a : ℝ) (z : ℂ) :
    Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
        (((scalarPhaseGroup a).U t).toClm z - z))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((a : ℂ) * z)) := by
  apply ((exp_diff_quot_tendsto_H a).mul_const z).congr
  intro t
  change (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) - 1) /
      (Complex.I * (t : ℂ)) * z =
    ((t : ℂ) * Complex.I)⁻¹ *
      (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) * z - z)
  rw [div_eq_mul_inv, mul_comm (t : ℂ) Complex.I]
  ring

private theorem scalarPhaseGroup_mem_domain (a : ℝ) (z : ℂ) :
    z ∈ (scalarPhaseGroup a).generator.domain :=
  ⟨(a : ℂ) * z, scalarPhaseGroup_quotient a z⟩

private theorem scalarPhaseGroup_generator_apply (a : ℝ) (z : ℂ) :
    (scalarPhaseGroup a).generator.toFun ⟨z, scalarPhaseGroup_mem_domain a z⟩ =
      (a : ℂ) * z := by
  exact tendsto_nhds_unique (scalarPhaseGroup_mem_domain a z).choose_spec
    (scalarPhaseGroup_quotient a z)

private theorem scalarPhaseGroup_domain (a : ℝ) :
    (scalarPhaseGroup a).generator.domain = ⊤ := by
  apply top_unique
  intro z _
  exact scalarPhaseGroup_mem_domain a z

private theorem scalarPhaseGroup_zero_ne_one : scalarPhaseGroup 0 ≠ scalarPhaseGroup 1 := by
  intro h
  have h' := congr_arg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) h
  have hexp : Complex.exp (Complex.I * (Real.pi : ℂ)) = -1 := by
    rw [mul_comm]
    exact Complex.exp_pi_mul_I
  norm_num [scalarPhaseGroup, expFun, hexp] at h'

/-- Equal generator domains alone do not determine the motion: the stationary
and unit-speed scalar phase groups both have domain `ℂ`, but differ at `t = π`.
This is a concrete control for the value-agreement hypothesis in uniqueness. -/
theorem StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne :
    ∃ G K : StronglyContUnitaryGroup ℂ,
      G.generator.domain = K.generator.domain ∧ G ≠ K := by
  exact ⟨scalarPhaseGroup 0, scalarPhaseGroup 1,
    (scalarPhaseGroup_domain 0).trans (scalarPhaseGroup_domain 1).symm,
    scalarPhaseGroup_zero_ne_one⟩

/-- A nontrivial instance of the uniqueness hypotheses: scalar phase evolution
on `ℂ` has full generator domain, and its generator sends the vector `1` to `1`.
The generator sign convention and the nonzero carrier are checked concretely. -/
theorem StronglyContUnitaryGroup.exists_full_domain_nonzero_generator :
    ∃ (G : StronglyContUnitaryGroup ℂ) (hx : (1 : ℂ) ∈ G.generator.domain),
      G.generator.domain = ⊤ ∧ G.generator.toFun ⟨1, hx⟩ = 1 := by
  refine ⟨scalarPhaseGroup 1, scalarPhaseGroup_mem_domain 1 1, scalarPhaseGroup_domain 1, ?_⟩
  simpa using scalarPhaseGroup_generator_apply 1 1

example : (scalarPhaseGroup 1).generator.toFun ⟨(1 : ℂ), scalarPhaseGroup_mem_domain 1 1⟩ = 1 := by
  simpa using scalarPhaseGroup_generator_apply 1 1

-- Positive control: identify an arbitrary evolution from its scalar generator.
-- This invokes uniqueness on concrete operator data, rather than self-equality.
example (G : StronglyContUnitaryGroup ℂ) (a : ℝ)
    (hdom : G.generator.domain = ⊤)
    (hval : ∀ x : G.generator.domain, G.generator.toFun x = (a : ℂ) * (x : ℂ))
    (t : ℝ) (z : ℂ) :
    (G.U t).toClm z = expFun t a * z := by
  have hgen : G.generator = (scalarPhaseGroup a).generator := by
    apply UnboundedOperator.ext
    ext p
    constructor
    · rintro ⟨x, rfl⟩
      refine ⟨⟨(x : ℂ), scalarPhaseGroup_mem_domain a x⟩, ?_⟩
      simp only [hval, scalarPhaseGroup_generator_apply]
    · rintro ⟨x, rfl⟩
      have hx : (x : ℂ) ∈ G.generator.domain := by rw [hdom]; trivial
      refine ⟨⟨(x : ℂ), hx⟩, ?_⟩
      congr 1
      rw [hval]
      exact (scalarPhaseGroup_generator_apply a x).symm
  rw [G.eq_of_generator_eq_mac (scalarPhaseGroup a) hgen]
  rfl


-- ===== (4) THEIRS StonesTheorem l.2977-3210: native Borel exponential group, generator identification, forward direction =====
namespace BorelPVM

open Filter

/-- The spectral exponential has modulus one at every real spectral value. -/
theorem expFun_norm (t s : ℝ) : ‖expFun t s‖ = 1 := by
  simp [expFun, Complex.norm_exp, Complex.mul_re, Complex.mul_im]

/-- `exp(itA)` constructed from a genuine Borel PVM, with no all-sets extension. -/
noncomputable def expOp (E : BorelPVM H) (t : ℝ) : H →L[ℂ] H :=
  offDiagOpB E (expFun t) (expFun_measurable t) (fun s => (expFun_norm t s).le)

theorem expOp_zero (E : BorelPVM H) : expOp E 0 = 1 := by
  unfold expOp
  rw [offDiagOpB_congr E expFun_zero _ _ measurable_const (fun _ => le_rfl),
    offDiagOpB_one]

theorem expOp_comp (E : BorelPVM H) (s t : ℝ) :
    (expOp E s).comp (expOp E t) = expOp E (s + t) := by
  have hp : ∀ r, ‖expFun t r * expFun s r‖ ≤ 1 := fun r => by
    rw [norm_mul, expFun_norm, expFun_norm, one_mul]
  unfold expOp
  rw [offDiagOpB_mul E _ _ _ _ _ _ ((expFun_measurable t).mul (expFun_measurable s)) hp]
  apply offDiagOpB_congr
  exact (expFun_mul t s).trans (congrArg expFun (add_comm t s))

theorem expOp_adjoint (E : BorelPVM H) (t : ℝ) :
    ContinuousLinearMap.adjoint (expOp E t) = expOp E (-t) := by
  unfold expOp
  rw [offDiagOpB_adjoint]
  exact offDiagOpB_congr E (expFun_conj t) _ _ _ _

theorem expOp_inner_preserving (E : BorelPVM H) (t : ℝ) (x y : H) :
    @inner ℂ H _ (expOp E t x) (expOp E t y) = @inner ℂ H _ x y := by
  rw [← ContinuousLinearMap.adjoint_inner_right, expOp_adjoint]
  change @inner ℂ H _ x (((expOp E (-t)).comp (expOp E t)) y) = _
  rw [expOp_comp, neg_add_cancel, expOp_zero]
  rfl

theorem expOp_surjective (E : BorelPVM H) (t : ℝ) : Function.Surjective (expOp E t) := by
  intro y
  refine ⟨expOp E (-t) y, ?_⟩
  change ((expOp E t).comp (expOp E (-t))) y = y
  rw [expOp_comp, add_neg_cancel, expOp_zero]
  rfl

/-- Strong continuity follows from the scalar spectral isometry and the bound
`|exp(itλ) - exp(isλ)|² ≤ 4`, valid on every vector's finite scalar measure. -/
theorem expOp_strong_continuity (E : BorelPVM H) (x : H) :
    Continuous (fun t => expOp E t x) := by
  rw [continuous_iff_continuousAt]
  intro a
  have hL2 : Tendsto (fun t => ∫ r, ‖expFun t r - expFun a r‖ ^ 2
      ∂(scalarPVMMeasureB E x)) (nhds a) (nhds 0) := by
    have h := tendsto_integral_filter_of_dominated_convergence
      (μ := scalarPVMMeasureB E x) (l := nhds a)
      (F := fun t r => ‖expFun t r - expFun a r‖ ^ 2)
      (f := fun _ => (0 : ℝ)) (bound := fun _ => (4 : ℝ))
      (Eventually.of_forall fun t =>
        (((expFun_measurable t).sub (expFun_measurable a)).norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => Eventually.of_forall fun r => by
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
        have hb : ‖expFun t r - expFun a r‖ ≤ 2 := by
          simpa only [expFun_norm, one_add_one_eq_two] using norm_sub_le (expFun t r) (expFun a r)
        nlinarith [norm_nonneg (expFun t r - expFun a r)])
      (integrable_const 4)
      (Eventually.of_forall fun r => by
        have hc : Continuous (fun t : ℝ => expFun t r) := by unfold expFun; fun_prop
        simpa using (((hc.tendsto a).sub_const (expFun a r)).norm).pow 2)
    simpa using h
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E expFun (fun _ => 1)
    expFun_measurable (fun t r => (expFun_norm t r).le)
    (expFun a) (expFun_measurable a)
    (mem_unbDomainB_of_bounded E (expFun_measurable a) (fun r => (expFun_norm a r).le) x) hL2
  rw [unbOpB_eq_offDiagOpB E (expFun a) (expFun_measurable a)
    (fun r => (expFun_norm a r).le)] at h
  exact h

/-- The strongly continuous spectral evolution of a Borel PVM. -/
noncomputable def unitaryGroup (E : BorelPVM H) : StronglyContUnitaryGroup H where
  U t := ⟨expOp E t, expOp_inner_preserving E t, expOp_surjective E t⟩
  map_zero := UnitaryOp.ext' (expOp_zero E)
  map_add s t := (expOp_comp E s t).symm
  strong_continuity := expOp_strong_continuity E

#check @unitaryGroup

/-- Scalar dominated convergence for the Stone quotient at Borel grade.
The majorant is `4λ²`; its integrability is precisely the operator domain. -/
theorem stoneQuotFun_L2 (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb (t s : ℝ) : ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    calc ‖stoneQuotFun t s - idℂ s‖ ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
        simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using
          add_le_add (stoneQuotFun_norm_le_abs t s) (le_refl ‖idℂ s‖)
      _ = 2 * |s| := by ring
  have hint : Integrable (fun s : ℝ => (2 * |s|) ^ 2) (scalarPVMMeasureB E x) := by
    have hi : Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
      simpa only [mem_unbDomainB, norm_idℂ_sq] using hx
    convert hi.const_mul 4 using 1
    ext s
    rw [mul_pow, sq_abs]
    norm_num
  have h := tendsto_integral_filter_of_dominated_convergence
    (μ := scalarPVMMeasureB E x) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun t s => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ => (0 : ℝ)) (bound := fun s => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_continuous t).sub Complex.continuous_ofReal).norm.pow 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    hint (Eventually.of_forall fun s => by
      simpa [idℂ] using (((stoneQuotFun_tendsto s).sub_const (s : ℂ)).norm).pow 2)
  simpa using h

theorem unitaryGroup_quotient_eq (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  have hd : ∀ s, ‖expFun t s - (1 : ℂ)‖ ≤ 2 := fun s => by
    simpa only [expFun_norm, norm_one, one_add_one_eq_two] using norm_sub_le (expFun t s) (1 : ℂ)
  have hq : offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
      (stoneQuotFun_bdd t).choose_spec = ((t : ℂ) * Complex.I)⁻¹ • (expOp E t - 1) := by
    change offDiagOpB E (fun s => ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1)) _ _ = _
    rw [offDiagOpB_const_smul E _ _ ((expFun_measurable t).sub measurable_const) hd _ _]
    rw [offDiagOpB_sub E _ _ (expFun_measurable t) (fun s => (expFun_norm t s).le)
      measurable_const (fun _ => le_rfl) _ hd, offDiagOpB_one]
    rfl
  rw [hq]
  rfl

/-- Difference quotients converge strongly on the full second-moment domain. -/
theorem unitaryGroup_quotient_tendsto (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E stoneQuotFun
    (fun t => (stoneQuotFun_bdd t).choose) (fun t => (stoneQuotFun_continuous t).measurable)
    (fun t => (stoneQuotFun_bdd t).choose_spec) idℂ idℂ_measurable hx (stoneQuotFun_L2 E hx)
  exact h.congr fun t => (unitaryGroup_quotient_eq E t x).symm

end BorelPVM

/-- A self-adjoint operator has no proper symmetric extension. The graph
argument preserves the entire domain, not just the action on a dense core. -/
theorem UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
    {A B : UnboundedOperator H} (hA : A.IsSelfAdjoint) (hB : B.IsSymmetric)
    (hext : B.IsExtensionOf A) : B = A := by
  have hv : ∀ u : A.domain, ∃ hu : (u : H) ∈ B.domain, B.toFun ⟨u, hu⟩ = A.toFun u := by
    intro u
    obtain ⟨v, h⟩ := hext ⟨u, rfl⟩
    have hfst := congrArg Prod.fst h
    have hsnd := congrArg Prod.snd h
    rcases v with ⟨v, hv⟩
    dsimp at hfst hsnd
    subst v
    exact ⟨hv, hsnd⟩
  apply UnboundedOperator.ext
  apply Set.Subset.antisymm _ hext
  rintro _ ⟨x, rfl⟩
  have hxadj : (x : H) ∈ A.adjointDomain := by
    refine ⟨B.toFun x, fun u => ?_⟩
    obtain ⟨hu, hval⟩ := hv u
    rw [← hval]
    exact (hB x ⟨u, hu⟩).symm
  have hxA : (x : H) ∈ A.domain := by
    change (x : H) ∈ (A.domain : Set H)
    rw [hA.1]
    exact hxadj
  refine ⟨⟨x, hxA⟩, Prod.ext rfl ?_⟩
  apply A.domain_dense.eq_of_inner_left ℂ
  intro v hvA
  obtain ⟨hvB, hval⟩ := hv ⟨v, hvA⟩
  rw [hA.isSymmetric ⟨x, hxA⟩ ⟨v, hvA⟩, ← hval]
  exact (hB x ⟨v, hvB⟩).symm

namespace BorelPVM

/-- The generator of `∫ exp(itλ) dE` is exactly `∫ λ dE`, including its full
square-integrability domain. The inclusion from quotient convergence and the
reverse inclusion from maximal self-adjointness are both proved. -/
theorem unitaryGroup_generator (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real).eq_of_symmetric_extension
    (unitaryGroup E).generator_isSymmetric
  rintro _ ⟨x, rfl⟩
  have hlim := unitaryGroup_quotient_tendsto E x.property
  have hx : (x : H) ∈ (unitaryGroup E).generator.domain := ⟨_, hlim⟩
  refine ⟨⟨x, hx⟩, Prod.ext rfl ?_⟩
  exact tendsto_nhds_unique hx.choose_spec hlim

/-- The generator domain is the genuine finite second-moment domain. -/
theorem mem_unitaryGroup_generator_domain (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [unitaryGroup_generator]
  change x ∈ unbDomainB E idℂ ↔ _
  simp only [mem_unbDomainB, norm_idℂ_sq]

-- Positive control: the Dirac mass at 1 generates the identity operator.
example : (unitaryGroup (dirac 1 : BorelPVM ℂ)).generator = UnboundedOperator.idOp := by
  rw [unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one]

-- Negative control: reversing the spectral sign really changes the evolution.
example : unitaryGroup (dirac 1 : BorelPVM ℂ) ≠ unitaryGroup (dirac (-1)) := by
  intro h
  have hg := congrArg StronglyContUnitaryGroup.generator h
  rw [unitaryGroup_generator, unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one] at hg
  exact idOp_ne_unbOperatorB_dirac_neg hg

#check @unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.mem_unitaryGroup_generator_domain

end BorelPVM

/-- Every self-adjoint operator on a nontrivial Hilbert space is the exact
generator of its native Borel spectral evolution. -/
theorem stones_theorem_forward_nativeBorel [Nontrivial H]
    (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint) :
    ∃ G : StronglyContUnitaryGroup H, G.generator = A := by
  obtain ⟨E, ⟨_, hE⟩, _⟩ := BorelPVM.spectral_theoremB_operator A hsa
  exact ⟨BorelPVM.unitaryGroup E, (BorelPVM.unitaryGroup_generator E).trans hE.symm⟩

assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel


-- ===== (5) THEIRS' proof body of the Stone bijection (l.3271-3288) at the BASE axiom's statement =====
theorem stones_bijection_mac
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  classical
  letI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  let F : StronglyContUnitaryGroup H → {A : UnboundedOperator H // A.IsSelfAdjoint} :=
    fun G => ⟨G.generator, stones_theorem_reverse G⟩
  have hF : Function.Bijective F := by
    constructor
    · intro G K h
      exact StronglyContUnitaryGroup.generator_injective_mac (congrArg Subtype.val h)
    · intro A
      obtain ⟨G, hG⟩ := stones_theorem_forward_nativeBorel A.val A.property
      exact ⟨G, Subtype.ext hG⟩
  let Ψ := Equiv.ofBijective F hF
  refine ⟨Ψ.symm, fun G => (Ψ G).property, ?_⟩
  intro A
  exact congrArg Subtype.val (Ψ.apply_symm_apply A)

end PhysProof


-- private scalar-phase declarations: closures printed from inside the declaring file
namespace PhysProof
#print axioms scalarPhaseGroup
#print axioms scalarPhaseGroup_quotient
#print axioms scalarPhaseGroup_mem_domain
#print axioms scalarPhaseGroup_generator_apply
#print axioms scalarPhaseGroup_domain
#print axioms scalarPhaseGroup_zero_ne_one
end PhysProof

-- ===== UNIT H appendix (P3b): identity / identification / witness-depth checks =====
namespace PhysProof.HUnit
open PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- (i) STATEMENT IDENTITY: THEIRS' proofs inhabit the TYPE of OURS' same-named declarations (and v.v.)
example : type_of% @StronglyContUnitaryGroup.eq_of_generator_eq :=
  @StronglyContUnitaryGroup.eq_of_generator_eq_mac
example : type_of% @StronglyContUnitaryGroup.eq_of_generator_eq_mac :=
  @StronglyContUnitaryGroup.eq_of_generator_eq
example : type_of% @StronglyContUnitaryGroup.generator_injective :=
  @StronglyContUnitaryGroup.generator_injective_mac
example : type_of% @stones_theorem_bijection_nontrivial_axiom := @stones_bijection_mac
example : type_of% @stones_bijection_mac := @stones_theorem_bijection_nontrivial_axiom
-- THEIRS' `hasDerivAt_apply` is OURS' `hasDerivAt_orbit` (same statement, two names)
example : type_of% @StronglyContUnitaryGroup.hasDerivAt_orbit :=
  @StronglyContUnitaryGroup.hasDerivAt_apply
-- THEIRS' isometry (BorelGradeUnbounded) = OURS' isometry (StonesTheorem) up to argument order
example (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
      ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) :=
  norm_offDiagOpB_sub_unbOpB_sq E f g hf hg hgb hx   -- OURS' name, OURS' argument order

-- (ii) IDENTIFICATION: the two seats' Borel Stone groups are the same object
theorem expOp_eq_stoneOpB (E : BorelPVM H) (t : ℝ) : expOp E t = stoneOpB E t := rfl
theorem unitaryGroup_eq_stoneGroupB (E : BorelPVM H) : unitaryGroup E = stoneGroupB E :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _
    ((unitaryGroup_generator E).trans (generator_stoneGroupB E).symm)
-- THEIRS' generator identification is OURS' (same RHS)
example (E : BorelPVM H) : (unitaryGroup E).generator = (stoneGroupB E).generator :=
  (unitaryGroup_generator E).trans (generator_stoneGroupB E).symm

-- (iii) WITNESS DEPTH: THEIRS' generator identification instantiated at a GENUINELY UNBOUNDED
-- operator (number operator on ℓ²): generator = diagOpMax n, and its domain is a proper subspace.
open UnboundedOperator in
theorem unitaryGroup_number_generator :
    (unitaryGroup (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM).generator
      = diagOpMax (fun n : ℕ => (n : ℝ)) ∧
    (unitaryGroup (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM).generator.domain
      ≠ ⊤ := by
  have h : (unitaryGroup (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM).generator
      = diagOpMax (fun n : ℕ => (n : ℝ)) :=
    (unitaryGroup_generator _).trans (diagOpMax_eq_unbOperatorB _).symm
  exact ⟨h, by rw [h]; exact diagOpMax_natCast_domain_ne_top⟩

-- (iv) uniqueness applied NON-reflexively at that unbounded generator: any group whose generator is
-- the number operator IS THEIRS' spectral group.
open UnboundedOperator in
example (G : StronglyContUnitaryGroup DiagH)
    (hG : G.generator = diagOpMax (fun n : ℕ => (n : ℝ))) :
    G = unitaryGroup (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM :=
  StronglyContUnitaryGroup.eq_of_generator_eq_mac _ _ (hG.trans unitaryGroup_number_generator.1.symm)

-- (v) forward direction at the number operator (hypotheses of stones_theorem_forward_nativeBorel inhabited)
open UnboundedOperator in
example [Nontrivial DiagH] : ∃ G : StronglyContUnitaryGroup DiagH,
    G.generator = diagOpMax (fun n : ℕ => (n : ℝ)) :=
  stones_theorem_forward_nativeBorel _ (diagOpMax_isSelfAdjoint_direct _)

-- (vi) maximality lemma used non-reflexively: hypotheses satisfied by B := generator, A := ∫λ dE
example (E : BorelPVM H) (hext : (unitaryGroup E).generator.IsExtensionOf
      (unbOperatorB E idℂ idℂ_measurable)) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable :=
  (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real).eq_of_symmetric_extension
    (unitaryGroup E).generator_isSymmetric hext

end PhysProof.HUnit
#print axioms PhysProof.HUnit.expOp_eq_stoneOpB
#print axioms PhysProof.HUnit.unitaryGroup_eq_stoneGroupB
#print axioms PhysProof.HUnit.unitaryGroup_number_generator
