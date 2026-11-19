import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Run the proof of the positive control `singleton_isCausallyConvex` (a singleton is causally
convex) under the chaotic order on `Bool`. That proof closes with antisymmetry, which the
chaotic order lacks, so the case `z = false` stays open. The main file proves the negation
(`chaotic_singleton_not_causallyConvex`): the positive control rests on antisymmetry.
-/

open PhysProof.S1063LCQFTReadings

example : @IsCausallyConvex Bool (chaoticOrder Bool) {true} := by
  intro x y z hx hy hxz hzy
  rw [Set.mem_singleton_iff] at hx hy ⊢
  subst hx hy
  cases z <;> simp_all
