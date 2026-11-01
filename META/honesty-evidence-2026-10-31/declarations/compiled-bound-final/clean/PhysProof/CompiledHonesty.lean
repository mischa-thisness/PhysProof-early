import PhysProof.Util.AssertPureKernel
namespace PhysProof.CompiledHonesty
private theorem helper (n : Nat) : n + 0 = n := Nat.add_zero n
theorem clean (n : Nat) : n + 0 = n := helper n
assert_pure_kernel clean
end PhysProof.CompiledHonesty
