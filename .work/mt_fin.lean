import Mathlib
open RCLike
example (a : ℝ) : RCLike.re ((↑a : ℂ) ^ 2) = a ^ 2 := by norm_cast
example (a : ℝ) : RCLike.re ((↑a : ℂ) ^ 2) = a ^ 2 := by push_cast; simp
example (a : ℝ) : RCLike.re ((↑a : ℂ) ^ 2) = a ^ 2 := by simp [RCLike.ofReal_re, ← RCLike.ofReal_pow]
