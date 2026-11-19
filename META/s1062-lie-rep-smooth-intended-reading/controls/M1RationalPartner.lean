import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.NumberTheory.Real.Irrational

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Replace the irrational partner `√2` by the rational `2` and run the same proof of
`ℚ`-linear independence that `one_sqrtTwo_linearIndepOn` uses. For `√2` the remaining goal
is closed by `irrational_sqrt_two`; for `2` the goal `False` from `hq : (q : ℝ) = 2` has no
proof, because `q = 2` satisfies it. The main file proves the negation of this mutant
(`one_two_not_linearIndepOn`), so irrationality is load-bearing: without it no Hamel basis
contains both vectors and the construction cannot start.
-/

example : LinearIndepOn ℚ id ({1, 2} : Set ℝ) :=
  linearIndepOn_id_pair one_ne_zero (fun q hq => by
    rw [Rat.smul_def, mul_one] at hq
    norm_num at hq)
