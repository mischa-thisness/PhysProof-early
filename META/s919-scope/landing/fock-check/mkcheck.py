"""fock-check: build independent Pristine/Patched compile copies of FockSpace.lean.

Pristine = the real file (FockSpace.real.lean); Patched = the real file with the
preparer's fock.patch applied (FockSpace.applied.lean). Both get the lakefile
leanOptions replicated after the last import and the SAME measurement tail; the
patched copy additionally gets the structural-type dump of the five retired names
and verbatim-statement examples. Run: python3 -I mkcheck.py (from this directory).
"""
import re

OPTS = """
-- fock-check copy: lakefile leanOptions replicated (lake env lean ignores them)
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.mathlibStandardSet true
set_option maxSynthPendingDepth 3
set_option maxHeartbeats 500000
"""

MARK = "-- ===== fock-check measurement tail (not part of the patch) ====="

CONSUMERS = [
    "PhysProof.FermiFockSpace",
    "PhysProof.FermiFockSpace.car",
    "PhysProof.FermiFockSpace.pauli_exclusion",
    "PhysProof.FermiFockSpace.creation",
    "PhysProof.FermiFockSpace.annihilation",
    "PhysProof.FermiFockSpace.vacuum",
    "PhysProof.FermionNParticleSpace",
    "PhysProof.BoseFockSpace",
    "PhysProof.BoseFockSpace.ccr",
    "PhysProof.BoseFockSpace.creation",
    "PhysProof.BoseFockSpace.annihilation",
    "PhysProof.BoseFockSpace.creation_adjoint",
    "PhysProof.BoseFockSpace.annihilationComponent_adjoint",
    "PhysProof.BoseFockSpace.vacuum_norm",
    "PhysProof.BoseFockSpace.DomainEscaper.exists_creation_domain_escaper",
    "PhysProof.BoseFockSpace.DomainEscaper.segalFn_not_additive",
]

FIVE = [
    "bosonGramPerm_cons_laplace",
    "fermionDualMapExt",
    "fermionDualMapExt_ιMulti",
    "fermionDualMapExt_add",
    "fermionDualMapExt_smul",
]

# Scan first (before any measurement def exists), then the structural dump.
SCAN = r"""
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let kernel : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let locals : Array Name := env.constants.foldStage2 (fun acc n _ => acc.push n) #[]
  let mut carriers : Nat := 0
  let mut perAx : Std.HashMap Name Nat := {}
  for n in locals do
    let axs ← collectAxioms n
    let extra := axs.filter (fun a => !kernel.contains a)
    if !extra.isEmpty then carriers := carriers + 1
    for a in extra do
      perAx := perAx.insert a (perAx.getD a 0 + 1)
  let localAxioms := locals.filter (fun n => match env.find? n with
    | some (.axiomInfo _) => true | _ => false)
  logInfo (toString s!"CHECKSCAN locals={locals.size} carriers={carriers} \
    perAxiom={perAx.toList} localAxiomDecls={localAxioms.toList}")
"""

SER = r"""
namespace FockCheckSer
open Lean

def serBI : BinderInfo → String
  | .default => "d" | .implicit => "i" | .strictImplicit => "s" | .instImplicit => "I"

partial def serL : Level → String
  | .zero => "0"
  | .succ l => s!"(S {serL l})"
  | .max a b => s!"(max {serL a} {serL b})"
  | .imax a b => s!"(imax {serL a} {serL b})"
  | .param n => s!"(p {n})"
  | .mvar m => s!"(lmv {m.name})"

partial def serE : Expr → String
  | .bvar i => s!"(bv {i})"
  | .fvar f => s!"(fv {f.name})"
  | .mvar m => s!"(mv {m.name})"
  | .sort l => s!"(sort {serL l})"
  | .const n ls => s!"(c {privateToUserName n} {ls.map serL})"
  | .app f a => s!"(app {serE f} {serE a})"
  | .lam n t b bi => s!"(lam {n} {serBI bi} {serE t} {serE b})"
  | .forallE n t b bi => s!"(pi {n} {serBI bi} {serE t} {serE b})"
  | .letE n t v b nd => s!"(let {n} {nd} {serE t} {serE v} {serE b})"
  | .lit (.natVal v) => s!"(nat {v})"
  | .lit (.strVal s) => s!"(str {s.quote})"
  | .mdata _ e => s!"(md {serE e})"
  | .proj s i e => s!"(proj {privateToUserName s} {i} {serE e})"

def kindOf : ConstantInfo → String
  | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "theorem"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "inductive"
  | .ctorInfo _ => "ctor" | .recInfo _ => "rec"

end FockCheckSer
"""




def lean_list(xs):
    return "[" + ", ".join('"' + x + '"' for x in xs) + "]"


DUMP = r"""
open Lean Elab Command FockCheckSer in
run_cmd do
  let env ← getEnv
  let mut out : String := ""
  for u in (NAMES : List String) do
    let user : Name := (`PhysProof).str u
    let n := RESOLVE
    match env.find? n with
    | none => out := out ++ s!"{u}|MISSING\n"
    | some ci =>
      out := out ++ s!"{u}|{kindOf ci}|private={isPrivateName n}|lps={ci.levelParams}\n"
      out := out ++ s!"{u}|TYPE|{serE ci.type}\n"
  for u in (VALNAMES : List String) do
    let user : Name := (`PhysProof).str u
    let n := RESOLVE
    match env.find? n with
    | none => out := out ++ s!"{u}|MISSING\n"
    | some ci =>
      out := out ++ s!"{u}|{kindOf ci}|private={isPrivateName n}|lps={ci.levelParams}\n"
      out := out ++ s!"{u}|TYPE|{serE ci.type}\n"
      match ci.value? with
      | some v => out := out ++ s!"{u}|VALUE|{serE v}\n"
      | none => out := out ++ s!"{u}|NOVALUE\n"
  IO.FS.writeFile OUTPATH out
  logInfo (toString s!"DUMP written: {out.length} chars")
"""

# Private defs referenced by the five statements; their definitions must be unchanged.
VALNAMES = ["bosonGramPerm", "fermionExteriorInner", "fermionGramDet"]

EXAMPLES = r"""
namespace PhysProof
-- Verbatim copies of the ORIGINAL axiom statements (pristine lines 784-788, 1734-1754),
-- discharged by the patched declarations.
example (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (f : h) (g : Fin n → h) (k : Fin (n + 1) → h) :
    bosonGramPerm h (Fin.cons f g) k =
      ∑ j : Fin (n + 1), @inner ℂ h _ f (k j) *
        bosonGramPerm h g (fun i => k (j.succAbove i)) :=
  bosonGramPerm_cons_laplace h f g k
noncomputable example (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} :
    ⋀[ℂ]^n h → ⋀[ℂ]^n (Module.Dual ℂ h) :=
  fermionDualMapExt h
example (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (g : Fin n → h) :
    fermionDualMapExt h (exteriorPower.ιMulti ℂ n g) =
    exteriorPower.ιMulti ℂ n (fun i => innerₛₗ ℂ (g i)) :=
  fermionDualMapExt_ιMulti h g
example (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (x y : ⋀[ℂ]^n h) :
    fermionDualMapExt h (x + y) = fermionDualMapExt h x + fermionDualMapExt h y :=
  fermionDualMapExt_add h x y
example (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] {n : ℕ} (c : ℂ) (x : ⋀[ℂ]^n h) :
    fermionDualMapExt h (c • x) = (starRingEnd ℂ c) • fermionDualMapExt h x :=
  fermionDualMapExt_smul h c x
end PhysProof
"""


def make(src, dst, dump_out, extra_print, examples):
    s = open(src).read()
    imports = list(re.finditer(r"^import .*$", s, re.M))
    cut = imports[-1].end()
    s = s[:cut] + "\n" + OPTS + s[cut:]
    tail = ["", MARK]
    for n in CONSUMERS + extra_print:
        tail.append(f"#print axioms {n}")
    tail.append("namespace PhysProof")
    for n in FIVE + ["fermionExteriorInner", "fermionSectorCore", "bosonSectorCore"]:
        tail.append(f"#print axioms {n}")
    tail.append("end PhysProof")
    body = "\n".join(tail) + "\n" + SCAN + SER
    dump = (DUMP.replace("VALNAMES", lean_list(VALNAMES))
            .replace("NAMES", lean_list(FIVE))
            .replace("RESOLVE", "mkPrivateName env user")
            .replace("OUTPATH", '"' + dump_out + '"'))
    body += dump
    if examples:
        body += EXAMPLES
    s = s.rstrip("\n") + "\n" + body
    open(dst, "w").write(s)
    # report the tail's first line number so warning diffs can exclude it
    print(dst, "tail starts at line", s[: s.index(MARK)].count("\n") + 1)


D = "META/s919-scope/landing/fock-check/"
make("FockSpace.real.lean", "FockSpacePristine.lean", D + "dump.pristine.txt", [], False)
make("FockSpace.applied.lean", "FockSpacePatched.lean", D + "dump.patched.txt",
     ["PhysProof.permSum_cons_laplace"], True)

# Original types from the BUILT olean of the real module.
orig = ("import PhysProof.Physics.QFT.FreeField.FockSpace\n"
        "set_option autoImplicit false\n")
orig += SER + (DUMP.replace("VALNAMES", lean_list(VALNAMES))
               .replace("NAMES", lean_list(FIVE))
               .replace("RESOLVE",
                        "mkPrivateNameCore `PhysProof.Physics.QFT.FreeField.FockSpace user")
               .replace("OUTPATH", '"' + D + 'dump.olean.txt"'))
orig += r"""
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let m := `PhysProof.Physics.QFT.FreeField.FockSpace
  for u in ["bosonGramPerm_cons_laplace", "fermionDualMapExt", "fermionDualMapExt_ιMulti",
      "fermionDualMapExt_add", "fermionDualMapExt_smul"] do
    let n := mkPrivateNameCore m ((`PhysProof).str u)
    let axs ← collectAxioms n
    logInfo (toString s!"OLEAN {u}: {axs.toList}")
"""
open("OrigTypes.lean", "w").write(orig)
print("OrigTypes.lean written")
