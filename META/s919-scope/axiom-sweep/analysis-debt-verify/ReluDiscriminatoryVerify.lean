import PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `relu_discriminatory_axiom` is provable as stated

Route (Cybenko's half-space argument, no Fourier analysis beyond Mathlib's uniqueness
theorem for `charFunDual`):

1. `t ↦ relu (k t + 1) − relu (k t)` is a difference of two ramps, bounded by `1`, and
   converges pointwise (as `k → ∞`) to the indicator of `t ≥ 0`. With `P, N` the Jordan
   parts of `μ` (finite, concentrated on the compact `K`, so every ramp is integrable),
   dominated convergence turns the ramp hypothesis into `P {c ≤ L x} = N {c ≤ L x}` for every
   continuous linear form `L` and every `c`.
2. Hence `P.map L = N.map L` (`Measure.ext_of_Ici`), so `charFunDual P = charFunDual N`, so
   `P = N` (`Measure.ext_of_charFunDual`).
3. `P ⟂ N` and `P = N` force `P = N = 0`, so `μ = 0`.
-/

namespace S919Relu

open MeasureTheory Filter Topology PhysProof PhysProof.CybenkoLemma1

variable {n : ℕ}

theorem relu_succ_sub_relu_of_nonneg {t : ℝ} (ht : 0 ≤ t) : relu (t + 1) - relu t = 1 := by
  simp only [relu]
  rw [max_eq_right (by linarith), max_eq_right ht]
  ring

theorem relu_succ_sub_relu_of_le {t : ℝ} (ht : t + 1 ≤ 0) : relu (t + 1) - relu t = 0 := by
  simp only [relu]
  rw [max_eq_left ht, max_eq_left (by linarith)]
  ring

theorem abs_relu_succ_sub_relu_le (t : ℝ) : |relu (t + 1) - relu t| ≤ 1 := by
  simp only [relu]
  rcases le_total 0 t with h | h
  · rw [max_eq_right (by linarith), max_eq_right h]; norm_num
  · rcases le_total 0 (t + 1) with h' | h'
    · rw [max_eq_right h', max_eq_left h, abs_le]; constructor <;> linarith
    · rw [max_eq_left h', max_eq_left h]; norm_num

/-- Every continuous linear form on `Fin n → ℝ` is a dot product. -/
theorem clm_eq_sum (L : StrongDual ℝ (Fin n → ℝ)) (x : Fin n → ℝ) :
    L x = ∑ i, L (Pi.single i 1) * x i := by
  conv_lhs => rw [← Finset.univ_sum_single x]
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  have : (Pi.single i (x i) : Fin n → ℝ) = x i • (Pi.single i 1 : Fin n → ℝ) := by
    ext j; simp [Pi.single_apply]
  rw [this, map_smul, smul_eq_mul, mul_comm]

/-- The ramp difference `relu (k (L x − c) + 1) − relu (k (L x − c))` as two `reluRamp`s. -/
theorem ramp_diff_eq (L : StrongDual ℝ (Fin n → ℝ)) (c : ℝ) (k : ℝ) (x : Fin n → ℝ) :
    relu (k * (L x - c) + 1) - relu (k * (L x - c))
      = reluRamp (fun i => k * L (Pi.single i 1)) (-(k * c) + 1) x
        - reluRamp (fun i => k * L (Pi.single i 1)) (-(k * c)) x := by
  have h : ∑ i, k * L (Pi.single i 1) * x i = k * L x := by
    rw [clm_eq_sum L x, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  simp only [reluRamp, h]
  congr 2 <;> ring

theorem tendsto_ramp_diff (s : ℝ) :
    Tendsto (fun k : ℕ => relu ((k : ℝ) * s + 1) - relu ((k : ℝ) * s)) atTop
      (𝓝 (Set.indicator {t : ℝ | 0 ≤ t} (fun _ => (1 : ℝ)) s)) := by
  by_cases hs : 0 ≤ s
  · rw [Set.indicator_of_mem (show s ∈ {t : ℝ | 0 ≤ t} from hs)]
    refine tendsto_const_nhds.congr (fun k => ?_)
    exact (relu_succ_sub_relu_of_nonneg (mul_nonneg (Nat.cast_nonneg k) hs)).symm
  · rw [Set.indicator_of_notMem (show s ∉ {t : ℝ | 0 ≤ t} from hs)]
    push Not at hs
    obtain ⟨N, hN⟩ := exists_nat_gt (1 / (-s))
    refine tendsto_atTop_of_eventually_const (i₀ := N) (fun k hk => ?_)
    apply relu_succ_sub_relu_of_le
    have hpos : 0 < -s := by linarith
    have h1 : (1 : ℝ) / (-s) < k := lt_of_lt_of_le hN (by exact_mod_cast hk)
    rw [div_lt_iff₀ hpos] at h1
    nlinarith

section Main

variable (K : Set (Fin n → ℝ)) (hK : IsCompact K) (μ : SignedMeasure (Fin n → ℝ))
  (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
  (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)

include hK in
theorem integrable_ramp_of_compact_support (ρ : Measure (Fin n → ℝ)) [IsFiniteMeasure ρ]
    (hρ : ρ Kᶜ = 0) (w : Fin n → ℝ) (b : ℝ) : Integrable (reluRamp w b) ρ := by
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn (reluRamp_continuous w b).continuousOn
  refine Integrable.of_bound (reluRamp_continuous w b).aestronglyMeasurable C ?_
  have hae : ∀ᵐ x ∂ρ, x ∈ K := by
    rw [ae_iff]
    simpa [Set.compl_def] using hρ
  filter_upwards [hae] with x hx
  exact hC x hx

include hK hKpos hKneg in
/-- Half-space masses agree. -/
theorem halfspace_eq
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0)
    (L : StrongDual ℝ (Fin n → ℝ)) (c : ℝ) :
    μ.toJordanDecomposition.posPart {x | c ≤ L x}
      = μ.toJordanDecomposition.negPart {x | c ≤ L x} := by
  set P := μ.toJordanDecomposition.posPart
  set N := μ.toJordanDecomposition.negPart
  set S : Set (Fin n → ℝ) := {x | c ≤ L x} with hS
  have hSmeas : MeasurableSet S :=
    measurableSet_le measurable_const L.continuous.measurable
  let F : ℕ → (Fin n → ℝ) → ℝ := fun k x => relu ((k : ℝ) * (L x - c) + 1) - relu ((k : ℝ) * (L x - c))
  have hFcont : ∀ k, Continuous (F k) := by
    intro k
    simp only [F, relu]
    fun_prop
  have hFeq : ∀ k, ∫ x, F k x ∂P = ∫ x, F k x ∂N := by
    intro k
    have e : F k = fun x => reluRamp (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c) + 1) x
        - reluRamp (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c)) x := by
      funext x; exact ramp_diff_eq L c k x
    rw [e, integral_sub (integrable_ramp_of_compact_support K hK P hKpos _ _)
        (integrable_ramp_of_compact_support K hK P hKpos _ _),
      integral_sub (integrable_ramp_of_compact_support K hK N hKneg _ _)
        (integrable_ramp_of_compact_support K hK N hKneg _ _)]
    have h1 := hμ (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c) + 1)
    have h2 := hμ (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c))
    linarith
  have hlim : ∀ (ρ : Measure (Fin n → ℝ)) [IsFiniteMeasure ρ],
      Tendsto (fun k => ∫ x, F k x ∂ρ) atTop (𝓝 (ρ.real S)) := by
    intro ρ _
    have hind : ∫ x, S.indicator (fun _ => (1 : ℝ)) x ∂ρ = ρ.real S :=
      integral_indicator_one hSmeas
    rw [← hind]
    refine tendsto_integral_of_dominated_convergence (fun _ => (1 : ℝ))
      (fun k => (hFcont k).aestronglyMeasurable) (integrable_const 1)
      (fun k => Eventually.of_forall fun x => ?_) (Eventually.of_forall fun x => ?_)
    · rw [Real.norm_eq_abs]
      exact abs_relu_succ_sub_relu_le _
    · have := tendsto_ramp_diff (L x - c)
      have hindx : Set.indicator {t : ℝ | 0 ≤ t} (fun _ => (1 : ℝ)) (L x - c)
          = S.indicator (fun _ => (1 : ℝ)) x := by
        by_cases hx : c ≤ L x
        · rw [Set.indicator_of_mem (show L x - c ∈ {t : ℝ | 0 ≤ t} by simp; linarith),
            Set.indicator_of_mem (show x ∈ S from hx)]
        · rw [Set.indicator_of_notMem (show L x - c ∉ {t : ℝ | 0 ≤ t} by simp; linarith),
            Set.indicator_of_notMem (show x ∉ S from hx)]
      rw [hindx] at this
      exact this
  have hP := hlim P
  have hN := hlim N
  simp_rw [hFeq] at hP
  have hreal : P.real S = N.real S := tendsto_nhds_unique hP hN
  rw [measureReal_def, measureReal_def] at hreal
  exact (ENNReal.toReal_eq_toReal_iff' (measure_ne_top P S) (measure_ne_top N S)).mp hreal

include hK hKpos hKneg in
/-- **The axiom's statement, proved.** -/
theorem relu_discriminatory_proved
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0) :
    μ = 0 := by
  set P := μ.toJordanDecomposition.posPart with hPdef
  set N := μ.toJordanDecomposition.negPart with hNdef
  have hmap : ∀ L : StrongDual ℝ (Fin n → ℝ), P.map L = N.map L := by
    intro L
    refine Measure.ext_of_Ici _ _ (fun c => ?_)
    rw [Measure.map_apply L.continuous.measurable measurableSet_Ici,
      Measure.map_apply L.continuous.measurable measurableSet_Ici]
    exact halfspace_eq K hK μ hKpos hKneg hμ L c
  have hPN : P = N := by
    refine Measure.ext_of_charFunDual (funext fun L => ?_)
    rw [charFunDual_eq_charFun_map_one, charFunDual_eq_charFun_map_one, hmap L]
  have hsing : P ⟂ₘ N := μ.toJordanDecomposition.mutuallySingular
  rw [← hPN] at hsing
  have hP0 : P = 0 := (Measure.MutuallySingular.self_iff P).mp hsing
  have hN0 : N = 0 := hPN ▸ hP0
  have hj : μ.toJordanDecomposition = 0 :=
    JordanDecomposition.ext (hP0.trans JordanDecomposition.zero_posPart.symm)
      (hN0.trans JordanDecomposition.zero_negPart.symm)
  rw [← SignedMeasure.toSignedMeasure_toJordanDecomposition μ, hj,
    JordanDecomposition.toSignedMeasure_zero]

end Main

end S919Relu

/-- Exact-statement tie (the axiom's `n` is implicit). -/
theorem s919_relu_discriminatory_exact :
    type_of% @PhysProof.CybenkoLemma1.relu_discriminatory_axiom :=
  fun {_n} K hK μ hKpos hKneg hμ => S919Relu.relu_discriminatory_proved K hK μ hKpos hKneg hμ

#print axioms S919Relu.relu_discriminatory_proved
#print axioms s919_relu_discriminatory_exact

/-! ## Independent verifier checks (s919 analysis-debt-verify) -/

/-- Verbatim copy of the axiom statement (copied from CybenkoLemma1.lean:215-222),
proved by the scout's theorem, with no reference to the axiom. -/
theorem s919v_relu_verbatim {n : ℕ}
    (K : Set (Fin n → ℝ)) (hK : IsCompact K)
    (μ : MeasureTheory.SignedMeasure (Fin n → ℝ))
    (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
    (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, PhysProof.CybenkoLemma1.reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, PhysProof.CybenkoLemma1.reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0) :
    μ = 0 :=
  S919Relu.relu_discriminatory_proved K hK μ hKpos hKneg hμ

-- copy checked against the original in both directions (defeq)
example : type_of% @s919v_relu_verbatim := @PhysProof.CybenkoLemma1.relu_discriminatory_axiom
example : type_of% @PhysProof.CybenkoLemma1.relu_discriminatory_axiom := @s919v_relu_verbatim

-- syntactic (Expr ==) equality of the elaborated types, stronger than defeq
open Lean in
run_meta do
  let ax ← getConstInfo ``PhysProof.CybenkoLemma1.relu_discriminatory_axiom
  let sc ← getConstInfo ``s919_relu_discriminatory_exact
  let vb ← getConstInfo ``s919v_relu_verbatim
  logInfo m!"axiom levelParams={ax.levelParams} scoutExact levelParams={sc.levelParams} verbatim levelParams={vb.levelParams}"
  logInfo m!"scout exact type == axiom type (syntactic): {toString (sc.type == ax.type)}"
  logInfo m!"verbatim type == axiom type (syntactic): {toString (vb.type == ax.type)}"
  let isAx := match ax with | .axiomInfo _ => true | _ => false
  logInfo m!"relu_discriminatory_axiom is an axiom decl: {toString isAx}"

#print axioms s919v_relu_verbatim
