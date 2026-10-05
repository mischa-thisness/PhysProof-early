/-
Scoping file (mathematical skeptic, candidate c12, 2026-10-05). NOT project source.
Second batch of attacks on probes/c12.lean. Self-contained over Mathlib.
-/
import Mathlib

set_option autoImplicit false

namespace SchmidhuberScope.C12Skeptic2

open Finset

def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
def frozenView (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ s i
def adaptiveView (ℓ : ℕ → ℕ → ℝ) (_s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ i i
def rawExtensionView (P : ℕ → ℝ) (raw : ℝ) (s t : ℕ) : ℝ := P s + raw * ((t : ℝ) - s)

/-! ## Worst-case instantiation of each "view" against the paper's own two qualitative
    requirements: (a) a compressor that never changes earns nothing (boredom, S3.4 / S3.5);
    (b) a compressor that strictly improves on old data earns something (principle 3). -/

/-- View (iii) fails (a): a coder that never changes (every symbol costs 1/2 in every state) is
    paid `n / 2` when `raw = 1`. Unbounded reward with no learning. The probe's
    `conventions_degenerate` checks the constant compressor only for the frozen view. -/
theorem rawExtension_pays_a_constant_coder (n : ℕ) :
    totalProgress (rawExtensionView
        (fun s => ∑ i ∈ range s, (fun (_ : ℕ) (_ : ℕ) => (1 / 2 : ℝ)) i i) 1) n = n / 2 := by
  unfold totalProgress
  have h : ∀ t : ℕ,
      rawExtensionView (fun s => ∑ i ∈ range s, (fun (_ : ℕ) (_ : ℕ) => (1 / 2 : ℝ)) i i) 1 t (t + 1)
        - rawExtensionView (fun s => ∑ i ∈ range s, (fun (_ : ℕ) (_ : ℕ) => (1 / 2 : ℝ)) i i) 1
            (t + 1) (t + 1) = 1 / 2 := by
    intro t
    simp [rawExtensionView]
    ring
  simp only [h]
  simp
  ring

/-- View (ii) fails (b): a learner that strictly improves on every old symbol at every step
    (`ℓ s i = 1/(s+1)`, strictly decreasing in the state) is paid exactly 0 at every horizon. -/
theorem adaptive_pays_nothing_to_a_strict_improver (n : ℕ) :
    (∀ s i : ℕ, (fun (s : ℕ) (_ : ℕ) => 1 / ((s : ℝ) + 1)) (s + 1) i
        < (fun (s : ℕ) (_ : ℕ) => 1 / ((s : ℝ) + 1)) s i) ∧
    totalProgress (adaptiveView (fun s _ => 1 / ((s : ℝ) + 1))) n = 0 := by
  refine ⟨fun s _ => ?_, by simp [totalProgress, adaptiveView]⟩
  have hs : (0 : ℝ) < (s : ℝ) + 1 := by positivity
  simp only
  apply one_div_lt_one_div_of_lt hs
  push_cast
  linarith

/-- Only the frozen view meets both: 0 for a state-independent table, and strictly positive at a
    step where the new state is strictly cheaper on some old symbol and no dearer on the rest. -/
theorem frozen_step_pos_of_improvement (ℓ : ℕ → ℕ → ℝ) (t : ℕ)
    (hle : ∀ i, i ≤ t → ℓ (t + 1) i ≤ ℓ t i) (hlt : ∃ i, i ≤ t ∧ ℓ (t + 1) i < ℓ t i) :
    0 < frozenView ℓ t (t + 1) - frozenView ℓ (t + 1) (t + 1) := by
  unfold frozenView
  rw [sub_pos]
  obtain ⟨i, hi, hlti⟩ := hlt
  apply Finset.sum_lt_sum
  · intro j hj
    exact hle j (Nat.lt_succ_iff.mp (Finset.mem_range.mp hj))
  · exact ⟨i, Finset.mem_range.mpr (Nat.lt_succ_of_le hi), hlti⟩

/-! ## (ii): the statement the paper needs is about `c * bits`, not bits -/

/-- Beauty is `c` times an integer bit count: still derivative zero wherever one exists.
    (Not in the probe; immediate from its lemma, proved here from scratch.) -/
theorem hasDerivAt_const_mul_intCast_eq_zero (c : ℝ) (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivAt (fun s => c * (f s : ℝ)) d t) : d = 0 := by
  by_cases hc : c = 0
  · subst hc
    have h0 : HasDerivAt (fun _ : ℝ => (0 : ℝ)) d t := by simpa using h
    exact h0.unique (hasDerivAt_const t (0 : ℝ))
  · have hcont : ContinuousAt (fun s => (f s : ℝ)) t := by
      have h1 : ContinuousAt (fun s => c⁻¹ * (c * (f s : ℝ))) t :=
        continuousAt_const.mul h.continuousAt
      have e : (fun s => c⁻¹ * (c * (f s : ℝ))) = (fun s => (f s : ℝ)) := by
        funext s
        field_simp
      rwa [e] at h1
    have hball := hcont.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
    have hev : (fun s => c * (f s : ℝ)) =ᶠ[nhds t] (fun _ => c * (f t : ℝ)) := by
      filter_upwards [hball] with s hs
      rw [Real.dist_eq] at hs
      have h1 : |f s - f t| < 1 := by exact_mod_cast hs
      have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
      have h3 : f s = f t := by omega
      simp [h3]
    have h0 : HasDerivAt (fun s => c * (f s : ℝ)) 0 t :=
      (hasDerivAt_const t (c * (f t : ℝ))).congr_of_eventuallyEq hev
    exact h.unique h0

/-! ## (iv): a realizable TWO-solution witness, and the discrete-domain collapse -/

/-- Integer-domain version of the collapse: on integer reward entries an integer-valued map with
    `|D a - D b| ≤ K |a - b|`, `K < 1`, is constant. -/
theorem int_contraction_is_const (D : ℤ → ℤ) (K : ℝ) (hK : K < 1)
    (hL : ∀ a b : ℤ, |((D a : ℤ) : ℝ) - (D b : ℝ)| ≤ K * |(a : ℝ) - (b : ℝ)|) :
    ∀ a : ℤ, D a = D 0 := by
  have step : ∀ a : ℤ, D (a + 1) = D a := by
    intro a
    have h := hL (a + 1) a
    have e : |((a + 1 : ℤ) : ℝ) - (a : ℝ)| = 1 := by push_cast; simp
    rw [e, mul_one] at h
    have hlt : |((D (a + 1) : ℤ) : ℝ) - (D a : ℝ)| < 1 := lt_of_le_of_lt h hK
    have h1 : |D (a + 1) - D a| < 1 := by exact_mod_cast hlt
    have h2 : D (a + 1) - D a = 0 := Int.abs_lt_one_iff.mp h1
    omega
  intro a
  induction a using Int.induction_on with
  | zero => rfl
  | succ i ih => rw [step, ih]
  | pred i ih =>
    have := step (-(i : ℤ) - 1)
    rw [sub_add_cancel] at this
    rw [← this, ih]

end SchmidhuberScope.C12Skeptic2

open SchmidhuberScope.C12Skeptic2
#print axioms rawExtension_pays_a_constant_coder
#print axioms adaptive_pays_nothing_to_a_strict_improver
#print axioms frozen_step_pos_of_improvement
#print axioms hasDerivAt_const_mul_intCast_eq_zero
#print axioms int_contraction_is_const
