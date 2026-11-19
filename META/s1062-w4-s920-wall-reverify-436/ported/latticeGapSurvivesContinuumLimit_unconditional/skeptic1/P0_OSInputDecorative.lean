import PhysProof.Physics.QFT.Axioms.Reconstruction
-- s1062 port (Lean v4.36.0-rc2), all inside `exists_not_integrable_mul`: one instance binder
-- in its signature renamed, three proof-level edits; no change of meaning. (1) Mathlib renamed
-- the class `NoAtoms` (singletons are null) to `NullSingletonClass` and kept
-- `alias NoAtoms := NullSingletonClass` (deprecated; NullSingletonClass.lean:35), which an
-- instance binder does not accept, so the binder `[NoAtoms μ]` became `[NullSingletonClass μ]`
-- (the same class under its new name; the binder line is wrapped to stay under 100 columns);
-- (2) `simpa [hPdef] using h0` no longer matches the new simp normal form and became
-- `exact h0` (the two sides agree by unfolding); (3) the lambda passed to
-- `Set.indicator_of_notMem` got the binder type `x ∈ B k`, which the elaborator no longer
-- infers; (4) `zero_le _` became `zero_le` (its argument is now implicit).
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): `OSTheory.hasMassGap` forces `S₂ ≡ 0`, so the
OS input of `os_reconstruction_with_mass_gap_and_nontriviality_axiom` is decorative

`OSTheory.schwinger_linear` makes `S₂` ℝ-linear on EVERY function `ℝ⁸ → ℝ`;
`OSTheory.hasMassGap` demands `∀ f, S₂ f = ∫ K·f` (Bochner, junk value `0` off
integrability). OsterwalderSchrader.lean:836-870 (s803) records the resulting
tension as `linear_functional_ne_junk_totalised_integral`, but states that the
stronger consequence `S₂ ≡ 0` "is not established here and is not obviously true:
it needs the support of `K` to have infinite measure".

It does not need infinite measure. If `S₂ f ≠ 0` then `h := K·f` is integrable
and not a.e. zero, so `{h ≠ 0}` has positive Lebesgue measure; around a point `c`
every neighbourhood of which meets that set in positive measure, the function
`Φ = Σ_k 1_{B_k} / μ(B_k)` (`B_k = {h ≠ 0} ∩ ball(c, 1/(k+1))`) is finite off `c`
and has `∫ Φ = Σ 1 = ∞`; with `u := Φ / h`, `h·u = Φ` on `{h ≠ 0}`, so
`K·(f·u)` is not integrable. Junk-totalisation sends `S₂ (f·u)` and `S₂ (f + f·u)`
to `0`, linearity then forces `S₂ f = 0`. Contradiction.

Consequence (`os_reconstruction_axiom_iff_existence`): the axiom is EQUIVALENT,
pure kernel, to "for every `Δ > 0` there is a nontrivial Wightman theory over `FI`
with spectral gap `Δ`". The s799 `OSReconstructionTwoPointTie` is met by `R = 0`
for every admissible input; the OS theory, its Schwinger functions and its kernel
contribute nothing.
-/

open MeasureTheory Metric
open scoped ENNReal

open PhysProof

namespace S919QFT

/-- On a proper, second-countable metric measure space with a locally finite atomless
measure, a function that is not a.e. zero has a multiplier making it non-integrable. -/
theorem exists_not_integrable_mul
    {E : Type*} [MetricSpace E] [ProperSpace E] [SecondCountableTopology E]
    [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [IsLocallyFiniteMeasure μ]
    [NullSingletonClass μ]
    (h : E → ℝ) (hm : AEStronglyMeasurable h μ) (hne : ¬ (h =ᵐ[μ] 0)) :
    ∃ u : E → ℝ, ¬ Integrable (fun x => h x * u x) μ := by
  set h' := hm.mk h with hh'def
  have hh' : h =ᵐ[μ] h' := hm.ae_eq_mk
  have h'meas : Measurable h' := hm.stronglyMeasurable_mk.measurable
  set P : Set E := h' ⁻¹' {0}ᶜ with hPdef
  have hPm : MeasurableSet P := h'meas (measurableSet_singleton 0).compl
  have hP0 : μ P ≠ 0 := by
    intro h0
    apply hne
    have : h' =ᵐ[μ] 0 := by
      rw [Filter.EventuallyEq, ae_iff]
      exact h0
    exact hh'.trans this
  obtain ⟨c, _, hc⟩ := exists_mem_forall_mem_nhdsWithin_pos_measure hP0
  set B : ℕ → Set E := fun k => P ∩ ball c (1 / ((k : ℝ) + 1)) with hBdef
  have hBm : ∀ k, MeasurableSet (B k) := fun k => hPm.inter measurableSet_ball
  have hBpos : ∀ k, 0 < μ (B k) := fun k =>
    hc _ (inter_mem_nhdsWithin P (ball_mem_nhds c (by positivity)))
  have hBfin : ∀ k, μ (B k) < ∞ := fun k =>
    (measure_mono Set.inter_subset_right).trans_lt measure_ball_lt_top
  set Φ : E → ℝ≥0∞ := fun x => ∑' k, (B k).indicator (fun _ => (μ (B k))⁻¹) x with hΦdef
  have hΦint : ∫⁻ x, Φ x ∂μ = ∞ := by
    rw [hΦdef, lintegral_tsum (fun k => (measurable_const.indicator (hBm k)).aemeasurable)]
    simp_rw [lintegral_indicator_const (hBm _)]
    have hone : ∀ k, (μ (B k))⁻¹ * μ (B k) = 1 := fun k =>
      ENNReal.inv_mul_cancel (hBpos k).ne' (hBfin k).ne
    simp_rw [hone]
    exact ENNReal.tsum_const_eq_top_of_ne_zero one_ne_zero
  have hΦfin : ∀ x, x ≠ c → Φ x < ∞ := by
    intro x hx
    have hd : 0 < dist x c := dist_pos.mpr hx
    obtain ⟨N, hN⟩ := exists_nat_one_div_lt hd
    have hzero : ∀ k ∉ Finset.range N,
        (B k).indicator (fun _ => (μ (B k))⁻¹) x = 0 := by
      intro k hk
      apply Set.indicator_of_notMem
      intro hxB
      have hk' : N ≤ k := by simpa using hk
      have h1 : dist x c < 1 / ((k : ℝ) + 1) := hxB.2
      have h2 : 1 / ((k : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
        apply one_div_le_one_div_of_le (by positivity)
        exact_mod_cast Nat.add_le_add_right hk' 1
      linarith
    show (∑' k, (B k).indicator (fun _ => (μ (B k))⁻¹) x) < ∞
    rw [tsum_eq_sum hzero]
    rw [ENNReal.sum_lt_top]
    intro k _
    by_cases hxk : x ∈ B k
    · rw [Set.indicator_of_mem hxk]
      exact ENNReal.inv_lt_top.mpr (hBpos k)
    · rw [Set.indicator_of_notMem hxk]
      exact ENNReal.zero_lt_top
  refine ⟨fun x => (Φ x).toReal / h x, ?_⟩
  intro hint
  have hfin := hint.2
  have hc0 : ∀ᵐ x ∂μ, x ≠ c := by
    rw [ae_iff]
    simp
  have hle : ∀ᵐ x ∂μ, Φ x ≤ ‖h x * ((Φ x).toReal / h x)‖ₑ := by
    filter_upwards [hh', hc0] with x hx hxc
    by_cases hxP : x ∈ P
    · have hx0 : h x ≠ 0 := by rw [hx]; exact hxP
      have hcancel : h x * ((Φ x).toReal / h x) = (Φ x).toReal := by field_simp
      rw [hcancel, Real.enorm_eq_ofReal ENNReal.toReal_nonneg,
        ENNReal.ofReal_toReal (hΦfin x hxc).ne]
    · have hΦ0 : Φ x = 0 := by
        show (∑' k, (B k).indicator (fun _ => (μ (B k))⁻¹) x) = 0
        apply ENNReal.tsum_eq_zero.mpr
        intro k
        exact Set.indicator_of_notMem (fun hB : x ∈ B k => hxP hB.1) _
      rw [hΦ0]
      exact zero_le
  have hmono := lintegral_mono_ae hle
  rw [hΦint, top_le_iff] at hmono
  exact absurd hfin (by rw [HasFiniteIntegral, hmono]; exact lt_irrefl _)

/-- **`hasMassGap` forces the two-point Schwinger functional to vanish identically.** -/
theorem os_hasMassGap_schwinger_two_eq_zero (os : OSTheory) (Δ : ℝ)
    (hgap : os.hasMassGap Δ) (f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ) :
    os.schwingerFn 2 f = 0 := by
  obtain ⟨_, _, K, hrep, _⟩ := hgap
  by_contra hne
  have hint : (∫ p, K p * f p) ≠ 0 := by rw [← hrep]; exact hne
  have hI : Integrable (fun p => K p * f p) := by
    by_contra hni
    exact hint (integral_undef hni)
  have hnz : ¬ ((fun p => K p * f p) =ᵐ[volume] 0) := fun h0 =>
    hint (by rw [integral_congr_ae h0]; simp)
  obtain ⟨u, hu⟩ := exists_not_integrable_mul volume _ hI.1 hnz
  set g : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ := fun p => f p * u p with hg
  have hKg : ¬ Integrable (fun p => K p * g p) := by
    intro hK
    apply hu
    refine hK.congr (Filter.Eventually.of_forall fun p => ?_)
    simp only [hg]; ring
  have hKfg : ¬ Integrable (fun p => K p * (f + g) p) := by
    intro hK
    apply hKg
    refine (hK.sub hI).congr (Filter.Eventually.of_forall fun p => ?_)
    simp only [Pi.add_apply, Pi.sub_apply]; ring
  have h1 : os.schwingerFn 2 g = 0 := by rw [hrep]; exact integral_undef hKg
  have h2 : os.schwingerFn 2 (f + g) = 0 := by rw [hrep]; exact integral_undef hKfg
  have h3 := os.schwinger_linear 2 1 1 f g
  simp only [one_smul, one_mul] at h3
  rw [h2, h1, add_zero] at h3
  exact hne h3.symm

/-- Non-vacuity of the hypothesis: `trivialOSTheory` has a gap of every positive size. -/
example : trivialOSTheory.hasMassGap 1 := trivialOSTheory_hasMassGap one_pos

/-- The s799 tie is met by `R = 0` for EVERY gapped OS input. -/
theorem twoPointTie_of_hasMassGap {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (os : OSTheory) (Δ : ℝ) (hos : os.hasMassGap Δ) (qft : WightmanTheory FI H) :
    OSReconstructionTwoPointTie os qft := by
  refine ⟨fun _ => 0, ?_, ?_⟩
  · intro f g _ _
    rw [os_hasMassGap_schwinger_two_eq_zero os Δ hos]
    simp
  · intro s _ f g _ _
    rw [os_hasMassGap_schwinger_two_eq_zero os Δ hos]
    simp [BorelPVM.offDiagIntegralB]

/-- **The OS reconstruction axiom, with its OS input removed.** For each fixed `FI`,
the axiom's statement is equivalent to bare existence of nontrivial gapped Wightman
theories, one for each `Δ > 0`. -/
theorem os_reconstruction_axiom_iff_existence
    (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI] :
    (∀ (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ),
        OSReconstructionWithMassGapProperty FI os Δ hΔ hos) ↔
    (∀ Δ : ℝ, 0 < Δ →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
        (_ : CompleteSpace H) (qft : WightmanTheory FI H),
        qft.isNontrivial ∧ qft.hasMassGap Δ) := by
  constructor
  · intro hax Δ hΔ
    obtain ⟨H, i1, i2, i3, qft, hnt, hgap, _⟩ :=
      hax trivialOSTheory Δ hΔ (trivialOSTheory_hasMassGap hΔ)
    exact ⟨H, i1, i2, i3, qft, hnt, hgap⟩
  · intro hex os Δ hΔ hos
    obtain ⟨H, i1, i2, i3, qft, hnt, hgap⟩ := hex Δ hΔ
    exact ⟨H, i1, i2, i3, qft, hnt, hgap, twoPointTie_of_hasMassGap os Δ hos qft⟩

/-- Exact-statement anchor: the left side above is the axiom's type at fixed `FI`. -/
example (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI] :
    ∀ (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ),
        OSReconstructionWithMassGapProperty FI os Δ hΔ hos :=
  @PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom FI _ _ _

#print axioms exists_not_integrable_mul
#print axioms os_hasMassGap_schwinger_two_eq_zero
#print axioms twoPointTie_of_hasMassGap
#print axioms os_reconstruction_axiom_iff_existence

end S919QFT
