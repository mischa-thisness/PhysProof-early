import Lean
import Std.Tactic.BVDecide

namespace TrustFixture

theorem pure : 7 + 8 = 15 := by decide

/-- This compiled evaluator introduces a native-evaluation axiom. -/
theorem native : 7 + 8 = 15 := by native_decide

/-- This compiled evaluator introduces a native-evaluation axiom. -/
theorem alias : 7 + 8 = 15 := by decide +native

/-- This compiled evaluator introduces a native-evaluation axiom. -/
theorem configured : 7 + 8 = 15 := by
  decide (config := { native := true })

/-- This compiled evaluator verifies a certificate with a native-evaluation axiom. -/
theorem bits (x y : BitVec 8) : (x ^^^ y) + ((x &&& y) <<< 1) = x + y := by bv_decide

theorem transitive : 7 + 8 = 15 := native

#print axioms pure
#print axioms native
#print axioms alias
#print axioms configured
#print axioms bits
#print axioms transitive

open Lean Elab Command in
run_cmd do
  let pureAxioms ← collectAxioms ``pure
  unless pureAxioms.isEmpty do
    throwError "pure fixture unexpectedly has axioms: {pureAxioms}"
  for n in [``native, ``alias, ``configured, ``bits, ``transitive] do
    let axs ← collectAxioms n
    unless axs.any (fun ax => (ax.toString.splitOn "._native.").length > 1) do
      throwError "native fixture has no generated native axiom: {n}: {axs}"
    if axs.contains `Lean.ofReduceBool then
      throwError "fixture unexpectedly uses legacy Lean.ofReduceBool: {n}"
  unless (← collectAxioms ``native) == (← collectAxioms ``transitive) do
    throwError "native axiom did not propagate through transitive theorem"

end TrustFixture
