import PhysProof.Util.AssertPureKernel

/-! retire lens, probe 08 (NEGATED CONTROL — must FAIL): `assert_pure_kernel` objects to a theorem
resting on a planted axiom, so the root pins on the Stone headlines are gates that can fail. -/

namespace RetireLens
axiom planted : (1 : Nat) = 1
theorem restsOnPlanted : (1 : Nat) = 1 := planted
end RetireLens

assert_pure_kernel RetireLens.restsOnPlanted
