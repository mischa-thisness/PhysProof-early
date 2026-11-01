import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
axiom inventedGap : ∃ n : Nat, 0 < n
private def gap : ∃ n : Nat, 0 < n := inventedGap
theorem manufactured : ∃ n : Nat, 0 < n := gap
assert_pure_kernel manufactured
end PhysProof.CompiledHonesty
