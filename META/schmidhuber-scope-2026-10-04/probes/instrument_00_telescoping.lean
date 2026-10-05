import PhysProof.Foundations.InformationTheory.JointDistribution
import PhysProof.Foundations.Probability.MartinLofRandomness

/-! Instrument check + first candidate (scoping probe, 2026-10-04).
`C s t` = code length of the length-`t` history under the compressor held at step `s`.
Schmidhuber's reward at step `t+1` is `C t (t+1) - C (t+1) (t+1)`:
same history, old compressor minus new compressor. -/

open Finset in
theorem cumulative_progress_eq_prequential_sub_hindsight
    (C : ℕ → ℕ → ℝ) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ih]; ring

#print axioms cumulative_progress_eq_prequential_sub_hindsight
-- Negative control (run 2026-10-04): a deliberately wrong name here made this file fail with
-- `Unknown identifier`, so a clean exit from this instrument is not vacuous.
#check @PhysProof.mlrandom_false
