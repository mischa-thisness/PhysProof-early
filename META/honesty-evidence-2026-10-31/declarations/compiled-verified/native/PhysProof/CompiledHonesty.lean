import Lean
import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
theorem manufactured : (List.range 20).length = 20 := by native_decide
assert_pure_kernel manufactured
end PhysProof.CompiledHonesty
