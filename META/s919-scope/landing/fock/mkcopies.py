"""Generate the compiled Pristine/Patched copies of FockSpace.lean.

Each copy = the source file, with the lakefile leanOptions replicated right after the
last import (`lake env lean` ignores lakefile options), plus a measurement block
appended at the end. Usage: python3 -I mkcopies.py (run from this directory).
"""
import re

OPTS = """
-- s919 landing copy: lakefile leanOptions replicated (lake env lean ignores them)
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.mathlibStandardSet true
set_option maxSynthPendingDepth 3
set_option maxHeartbeats 500000
"""

PUBLIC = [
    "PhysProof.FermiFockSpace",
    "PhysProof.FermiFockSpace.car",
    "PhysProof.FermiFockSpace.pauli_exclusion",
    "PhysProof.FermiFockSpace.creation",
    "PhysProof.FermiFockSpace.annihilation",
    "PhysProof.FermiFockSpace.vacuum",
    "PhysProof.FermionNParticleSpace",
    "PhysProof.BoseFockSpace",
    "PhysProof.BoseFockSpace.ccr",
    "PhysProof.BoseFockSpace.creation_adjoint",
    "PhysProof.BoseFockSpace.annihilationComponent_adjoint",
    "PhysProof.BoseFockSpace.vacuum_norm",
    "PhysProof.BoseFockSpace.DomainEscaper.exists_creation_domain_escaper",
    "PhysProof.BoseFockSpace.DomainEscaper.segalFn_not_additive",
]
PRIVATE = [
    "bosonGramPerm_cons_laplace",
    "fermionDualMapExt",
    "fermionDualMapExt_ιMulti",
    "fermionDualMapExt_add",
    "fermionDualMapExt_smul",
    "fermionExteriorInner",
    "fermionSectorCore",
]

SCAN = r"""
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let kernel : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let locals : Array Name := env.constants.foldStage2 (fun acc n _ => acc.push n) #[]
  let mut bad : Array Name := #[]
  let mut perAx : NameMap Nat := {}
  for n in locals do
    let axs ← collectAxioms n
    let extra := axs.filter (fun a => !kernel.contains a)
    for a in extra do
      perAx := perAx.insert a ((perAx.find? a).getD 0 + 1)
    if !extra.isEmpty then bad := bad.push n
  let rows := perAx.toList.map (fun (a, k) => m!"{a}: {k}")
  logInfo m!"SCAN local constants: {locals.size}; carrying a non-kernel axiom: \
    {bad.size}; carriers per axiom: {rows}"
"""


def make(src, dst, extra_names):
    s = open(src).read()
    imports = list(re.finditer(r"^import .*$", s, re.M))
    cut = imports[-1].end()
    s = s[:cut] + "\n" + OPTS + s[cut:]
    tail = ["", "-- ===== s919 landing measurement (not part of the patch) ====="]
    for n in PUBLIC + extra_names:
        tail.append(f"#print axioms {n}")
    tail.append("namespace PhysProof")
    for n in PRIVATE:
        tail.append(f"#print axioms {n}")
    tail.append("end PhysProof")
    s = s.rstrip("\n") + "\n" + "\n".join(tail) + "\n" + SCAN
    open(dst, "w").write(s)


make("FockSpace.orig.lean", "FockSpacePristine.lean", [])
make("FockSpace.new.lean", "FockSpacePatched.lean", ["PhysProof.permSum_cons_laplace"])
