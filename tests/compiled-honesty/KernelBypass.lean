import Lean
import PhysProof.Util.AssertPureKernel
open Lean Elab Command
namespace PhysProof.CompiledHonesty
-- Planted kernel bypass. The option lets an ill-typed declaration into the
-- environment without the kernel ever seeing it, and leaves no axiom trace.
set_option debug.skipKernelTC true in
run_cmd liftCoreM <| addDecl (.thmDecl
  { name := `PhysProof.CompiledHonesty.bypassed, levelParams := [], type := mkConst ``False,
    value := mkConst ``Nat.zero })
theorem one_eq_two : (1 : Nat) = 2 := bypassed.elim
end PhysProof.CompiledHonesty
-- The build-time guard cannot see this class: it passes. Replay must reject.
assert_pure_kernel PhysProof.CompiledHonesty.one_eq_two
