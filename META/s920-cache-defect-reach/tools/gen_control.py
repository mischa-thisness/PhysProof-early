#!/usr/bin/env python3
"""Generate the scratch module CacheDefectScratch.A: shapes whose TRUE closure is known by
construction, so the Lean export cache's errors can be measured against ground truth.

- CtlSii (40): structure with field `h : ArisesCtl x`; true closure {ArisesCtl}. Ten raw
  `Expr.proj` defs per structure reference `CtlSii.mk` BEFORE `CtlSii` (proj's struct name is
  not a constant), so whenever one of them precedes the structure in export hash order the
  constructor becomes the SCC root and the structure is cached as the in-progress sentinel.
- NatSii (40): same structure, no trigger defs (natural rate).
- CtlTii (20): `| a | b : ArisesCtl 0 -> CtlTii`; true closure of the type and BOTH
  constructors is {ArisesCtl}.
- CtlM0/CtlM1: mutual inductive, axiom only in CtlM1.m1.
- uf/ug: mutual unsafe defs, axiom hAx0 only in ug's body.
"""
import sys
out = sys.argv[1]
L = []
L.append("import Lean\n\nset_option autoImplicit false\n")
L.append("/-- An opaque predicate declared as an axiom (the shape of `ArisesFromOrthogonalizingEvolution`). -/")
L.append("axiom ArisesCtl : Nat → Prop\n")
L.append("axiom hAx0 : ArisesCtl 0\n")
for i in range(40):
    L.append(f"structure CtlS{i:02d} where\n  x : Nat\n  h : ArisesCtl x\n")
for i in range(40):
    L.append(f"structure NatS{i:02d} where\n  x : Nat\n  h : ArisesCtl x\n")
for i in range(20):
    L.append(f"inductive CtlT{i:02d} where\n  | a : CtlT{i:02d}\n  | b : ArisesCtl 0 → CtlT{i:02d}\n")
L.append("mutual\ninductive CtlM0 where\n  | m0 : CtlM1 → CtlM0\n  | z : CtlM0\ninductive CtlM1 where\n  | m1 : ArisesCtl 0 → CtlM0 → CtlM1\nend\n")
L.append("mutual\nunsafe def uf (n : Nat) : Nat := ug n\nunsafe def ug (n : Nat) : Nat :=\n  have _h : ArisesCtl 0 := hAx0\n  uf n\nend\n")
L.append("""open Lean Elab Command in
/-- Trigger defs: value `Expr.proj CtlSii 0 (CtlSii.mk 0 hAx0)`; the first constant
`getUsedConstants` meets is the constructor. -/
run_cmd liftTermElabM do
  for i in [0:40] do
    let s := if i < 10 then s!"0{i}" else s!"{i}"
    let sName : Name := .mkSimple s!"CtlS{s}"
    for k in [0:10] do
      let v := Expr.proj sName 0
        (mkApp2 (.const (sName ++ `mk) []) (mkNatLit 0) (.const ``hAx0 []))
      addDecl <| .defnDecl {
        name := .mkSimple s!"earlyS{s}_{k}", levelParams := [], type := .const ``Nat [],
        value := v, hints := .abbrev, safety := .safe }
""")
open(out, 'w').write("\n".join(L))
print("wrote", out)
