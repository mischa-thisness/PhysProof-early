import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
def bound : Nat := 2
theorem surface : bound = bound := rfl
theorem surface_unconditional : ∃ n : Nat, n = bound := ⟨bound, rfl⟩
assert_pure_kernel surface
assert_pure_kernel surface_unconditional
end PhysProof.CompiledHonesty
