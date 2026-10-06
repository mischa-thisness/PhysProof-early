import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Util.AxiomCarriers
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
s919 landing (fock), NEGATED CONTROL, run against the PRISTINE built olean, where the five
axioms are still declared. EXPECTED: exit 1, with exactly one error per line below.
Each error shows that the proposed root pin (`assert_axiom_retired "<name>"`) and the
proposed in-file `assert_pure_kernel` consumer guards are load-bearing: they fail while the
axioms exist, so their passing in the patched copy is not vacuous.
-/

assert_axiom_retired "PhysProof.bosonGramPerm_cons_laplace"
assert_axiom_retired "PhysProof.fermionDualMapExt"
assert_axiom_retired "PhysProof.fermionDualMapExt_ιMulti"
assert_axiom_retired "PhysProof.fermionDualMapExt_add"
assert_axiom_retired "PhysProof.fermionDualMapExt_smul"
assert_pure_kernel PhysProof.BoseFockSpace.creation_adjoint
assert_pure_kernel PhysProof.BoseFockSpace.ccr
assert_pure_kernel PhysProof.FermiFockSpace.car
assert_pure_kernel PhysProof.FermiFockSpace.pauli_exclusion
