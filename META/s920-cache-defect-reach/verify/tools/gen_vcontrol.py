#!/usr/bin/env python3
"""VERIFY control (independent of tools/gen_control.py): two scratch modules compiled to real
oleans, so both levels of exported entries come from Lean's real export pass.

VerifyScratch.B (ground truth by construction; every name under these prefixes carries the
named axiom, because each mentions the type, whose constructor's type mentions the axiom):
- VSii (60): structure (n : Nat) (h : VAx n), NO trigger defs           -> VAx
- VQii (30): structure (n : Nat) (h : SorryP), ten raw-proj triggers   -> sorryAx
- VIii (20): inductive | a | b (n : Nat) | c (h : VAx 1)               -> VAx
- VNii (20): structure (inner : VS<ii>) (nested: carries VAx only via VS<ii>) -> VAx
- VKii (20): class with field h : VAx 0, plus instance instVKii        -> VAx
VerifyScratch.C (imports B): theorems cS/cQ/cI/cN/cK ii, each mentioning one B type in its
statement only, so C's export computes them from B's exported entries.
"""
import sys, os
outdir = sys.argv[1]
os.makedirs(os.path.join(outdir, "VerifyScratch"), exist_ok=True)
B = ["import Lean\n\nset_option autoImplicit false\n",
     "axiom VAx : Nat → Prop\n", "axiom vAx0 : VAx 0\n",
     "def SorryP : Prop := sorry\n"]
for i in range(60):
    B.append(f"structure VS{i:02d} where\n  n : Nat\n  h : VAx n\n")
for i in range(30):
    B.append(f"structure VQ{i:02d} where\n  n : Nat\n  h : SorryP\n")
for i in range(20):
    B.append(f"inductive VI{i:02d} where\n  | a : VI{i:02d}\n  | b (n : Nat) : VI{i:02d}\n  | c (h : VAx 1) : VI{i:02d}\n")
for i in range(20):
    B.append(f"structure VN{i:02d} where\n  inner : VS{i:02d}\n")
for i in range(20):
    B.append(f"class VK{i:02d} where\n  h : VAx 0\n\ninstance instVK{i:02d} : VK{i:02d} := ⟨vAx0⟩\n")
B.append("""open Lean Elab Command in
/- Trigger defs for the sorry channel: value `Expr.proj VQii 0 (VQii.mk 0 (sorryAx SorryP false))`;
`getUsedConstants` meets the constructor, never the structure name. -/
run_cmd liftTermElabM do
  for i in [0:30] do
    let s := if i < 10 then s!"0{i}" else s!"{i}"
    let sName : Name := .mkSimple s!"VQ{s}"
    for k in [0:10] do
      let v := Expr.proj sName 0
        (mkApp2 (.const (sName ++ `mk) []) (mkNatLit 0)
          (mkApp2 (.const ``sorryAx [.zero]) (.const `SorryP []) (.const ``Bool.false [])))
      addDecl <| .defnDecl {
        name := .mkSimple s!"trigQ{s}_{k}", levelParams := [], type := .const ``Nat [],
        value := v, hints := .abbrev, safety := .safe }
""")
open(os.path.join(outdir, "VerifyScratch", "B.lean"), "w").write("\n".join(B))
C = ["import VerifyScratch.B\n\nset_option autoImplicit false\n"]
for i in range(60):
    C.append(f"theorem cS{i:02d} (s : VS{i:02d}) : s = s := rfl")
for i in range(30):
    C.append(f"theorem cQ{i:02d} (s : VQ{i:02d}) : s = s := rfl")
for i in range(20):
    C.append(f"theorem cI{i:02d} (s : VI{i:02d}) : s = s := rfl")
for i in range(20):
    C.append(f"theorem cN{i:02d} (s : VN{i:02d}) : s = s := rfl")
for i in range(20):
    C.append(f"theorem cK{i:02d} (s : VK{i:02d}) : s = s := rfl")
open(os.path.join(outdir, "VerifyScratch", "C.lean"), "w").write("\n".join(C) + "\n")
print("wrote", outdir)
