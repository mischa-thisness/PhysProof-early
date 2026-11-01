import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
-- A correct conditional specification, not an unconditional constructed gap.
theorem conditionalGap (n : Nat) (h : 0 < n) : ∃ gap : Nat, 0 < gap := ⟨n, h⟩
-- A correct implication with an impossible premise, not evidence that 1 = 2.
theorem impossiblePremise (h : False) : 1 = 2 := False.elim h
assert_pure_kernel conditionalGap
assert_pure_kernel impossiblePremise
end PhysProof.CompiledHonesty
