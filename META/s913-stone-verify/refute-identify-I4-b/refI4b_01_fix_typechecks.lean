import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-!
Refuter probe for finding I4-b (expFun_norm_one repeats the body of expFun_bdd).

Checks:
 (1) the full names of the three declarations (the landing's two live under
     `PhysProof.BorelPVM`, the tree's `expFun_bdd` under `PhysProof`);
 (2) the finding's suggested fix body `⟨1, expFun_bdd_one t⟩` typechecks against
     the EXACT statement of `expFun_bdd`;
 (3) the third copy of the rw-chain (`have h1` inside `stoneQuotFun_bdd`, :1454)
     is exactly `expFun_bdd_one t s`;
 (4) Mathlib's `Complex.norm_exp_I_mul_ofReal` gives a one-line proof of
     `expFun_norm_one`, so all three copies of the four-line rw-chain can go;
 (5) axioms of the three declarations.
-/

open PhysProof

-- (1) full names
#check @PhysProof.BorelPVM.expFun_norm_one
#check @PhysProof.BorelPVM.expFun_bdd_one
#check @PhysProof.expFun_bdd

run_cmd do
  let env ← Lean.getEnv
  Lean.logInfo m!"PhysProof.expFun_norm_one exists: {env.contains `PhysProof.expFun_norm_one}"
  Lean.logInfo m!"PhysProof.BorelPVM.expFun_norm_one exists: {env.contains `PhysProof.BorelPVM.expFun_norm_one}"
  Lean.logInfo m!"PhysProof.expFun_bdd_one exists: {env.contains `PhysProof.expFun_bdd_one}"
  Lean.logInfo m!"PhysProof.BorelPVM.expFun_bdd_one exists: {env.contains `PhysProof.BorelPVM.expFun_bdd_one}"

-- (2) suggested fix body against the exact statement of expFun_bdd
example (t : ℝ) : ∃ (C : ℝ), ∀ (s : ℝ), ‖expFun t s‖ ≤ C := ⟨1, BorelPVM.expFun_bdd_one t⟩

-- (3) the :1454 inline `h1` statement is exactly expFun_bdd_one t s
example (t s : ℝ) : ‖expFun t s‖ ≤ 1 := BorelPVM.expFun_bdd_one t s

-- (4) Mathlib one-liner for the equality (replaces the four-line rw chain)
example (t s : ℝ) : ‖expFun t s‖ = 1 := by
  unfold expFun
  rw [mul_assoc, ← Complex.ofReal_mul, Complex.norm_exp_I_mul_ofReal]

-- (5) axioms
#print axioms PhysProof.BorelPVM.expFun_norm_one
#print axioms PhysProof.BorelPVM.expFun_bdd_one
#print axioms PhysProof.expFun_bdd
