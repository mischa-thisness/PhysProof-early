import PhysProof.Axioms.MathLibDebt

set_option autoImplicit false

-- s919 landing (fock): the ledger count before removing the three FockSpace entries.
open PhysProof.Axioms in
#eval (mathlibDebtCount, mathlibDebtItems.contains "bosonGramPerm_cons_laplace",
  mathlibDebtItems.contains "fermionDualMapExt_add",
  mathlibDebtItems.contains "fermionDualMapExt_smul")
