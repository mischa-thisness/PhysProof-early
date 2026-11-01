import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
def bound : Nat := 1
theorem surface : bound = bound := rfl
assert_pure_kernel surface
end PhysProof.CompiledHonesty
