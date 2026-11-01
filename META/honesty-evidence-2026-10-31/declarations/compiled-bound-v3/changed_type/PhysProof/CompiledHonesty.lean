import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
def bound : Nat := 1
theorem surface (h : True) : bound = bound := rfl
theorem surface_unconditional : ∃ n : Nat, n = bound := ⟨bound, rfl⟩
assert_pure_kernel surface
assert_pure_kernel surface_unconditional
end PhysProof.CompiledHonesty
