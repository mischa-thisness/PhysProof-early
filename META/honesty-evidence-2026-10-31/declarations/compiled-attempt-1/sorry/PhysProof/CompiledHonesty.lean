import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
-- Intentional negative fixture: transitive term-mode admission, not project debt.
private def gap : ∃ n : Nat, 0 < n := sorry
theorem manufactured : ∃ n : Nat, 0 < n := gap
assert_pure_kernel manufactured
end PhysProof.CompiledHonesty
