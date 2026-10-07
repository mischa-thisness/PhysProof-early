import Lean

set_option autoImplicit false

/-- An opaque predicate declared as an axiom (the shape of `ArisesFromOrthogonalizingEvolution`). -/
axiom ArisesCtl : Nat → Prop

axiom hAx0 : ArisesCtl 0

structure CtlS00 where
  x : Nat
  h : ArisesCtl x

structure CtlS01 where
  x : Nat
  h : ArisesCtl x

structure CtlS02 where
  x : Nat
  h : ArisesCtl x

structure CtlS03 where
  x : Nat
  h : ArisesCtl x

structure CtlS04 where
  x : Nat
  h : ArisesCtl x

structure CtlS05 where
  x : Nat
  h : ArisesCtl x

structure CtlS06 where
  x : Nat
  h : ArisesCtl x

structure CtlS07 where
  x : Nat
  h : ArisesCtl x

structure CtlS08 where
  x : Nat
  h : ArisesCtl x

structure CtlS09 where
  x : Nat
  h : ArisesCtl x

structure CtlS10 where
  x : Nat
  h : ArisesCtl x

structure CtlS11 where
  x : Nat
  h : ArisesCtl x

structure CtlS12 where
  x : Nat
  h : ArisesCtl x

structure CtlS13 where
  x : Nat
  h : ArisesCtl x

structure CtlS14 where
  x : Nat
  h : ArisesCtl x

structure CtlS15 where
  x : Nat
  h : ArisesCtl x

structure CtlS16 where
  x : Nat
  h : ArisesCtl x

structure CtlS17 where
  x : Nat
  h : ArisesCtl x

structure CtlS18 where
  x : Nat
  h : ArisesCtl x

structure CtlS19 where
  x : Nat
  h : ArisesCtl x

structure CtlS20 where
  x : Nat
  h : ArisesCtl x

structure CtlS21 where
  x : Nat
  h : ArisesCtl x

structure CtlS22 where
  x : Nat
  h : ArisesCtl x

structure CtlS23 where
  x : Nat
  h : ArisesCtl x

structure CtlS24 where
  x : Nat
  h : ArisesCtl x

structure CtlS25 where
  x : Nat
  h : ArisesCtl x

structure CtlS26 where
  x : Nat
  h : ArisesCtl x

structure CtlS27 where
  x : Nat
  h : ArisesCtl x

structure CtlS28 where
  x : Nat
  h : ArisesCtl x

structure CtlS29 where
  x : Nat
  h : ArisesCtl x

structure CtlS30 where
  x : Nat
  h : ArisesCtl x

structure CtlS31 where
  x : Nat
  h : ArisesCtl x

structure CtlS32 where
  x : Nat
  h : ArisesCtl x

structure CtlS33 where
  x : Nat
  h : ArisesCtl x

structure CtlS34 where
  x : Nat
  h : ArisesCtl x

structure CtlS35 where
  x : Nat
  h : ArisesCtl x

structure CtlS36 where
  x : Nat
  h : ArisesCtl x

structure CtlS37 where
  x : Nat
  h : ArisesCtl x

structure CtlS38 where
  x : Nat
  h : ArisesCtl x

structure CtlS39 where
  x : Nat
  h : ArisesCtl x

structure NatS00 where
  x : Nat
  h : ArisesCtl x

structure NatS01 where
  x : Nat
  h : ArisesCtl x

structure NatS02 where
  x : Nat
  h : ArisesCtl x

structure NatS03 where
  x : Nat
  h : ArisesCtl x

structure NatS04 where
  x : Nat
  h : ArisesCtl x

structure NatS05 where
  x : Nat
  h : ArisesCtl x

structure NatS06 where
  x : Nat
  h : ArisesCtl x

structure NatS07 where
  x : Nat
  h : ArisesCtl x

structure NatS08 where
  x : Nat
  h : ArisesCtl x

structure NatS09 where
  x : Nat
  h : ArisesCtl x

structure NatS10 where
  x : Nat
  h : ArisesCtl x

structure NatS11 where
  x : Nat
  h : ArisesCtl x

structure NatS12 where
  x : Nat
  h : ArisesCtl x

structure NatS13 where
  x : Nat
  h : ArisesCtl x

structure NatS14 where
  x : Nat
  h : ArisesCtl x

structure NatS15 where
  x : Nat
  h : ArisesCtl x

structure NatS16 where
  x : Nat
  h : ArisesCtl x

structure NatS17 where
  x : Nat
  h : ArisesCtl x

structure NatS18 where
  x : Nat
  h : ArisesCtl x

structure NatS19 where
  x : Nat
  h : ArisesCtl x

structure NatS20 where
  x : Nat
  h : ArisesCtl x

structure NatS21 where
  x : Nat
  h : ArisesCtl x

structure NatS22 where
  x : Nat
  h : ArisesCtl x

structure NatS23 where
  x : Nat
  h : ArisesCtl x

structure NatS24 where
  x : Nat
  h : ArisesCtl x

structure NatS25 where
  x : Nat
  h : ArisesCtl x

structure NatS26 where
  x : Nat
  h : ArisesCtl x

structure NatS27 where
  x : Nat
  h : ArisesCtl x

structure NatS28 where
  x : Nat
  h : ArisesCtl x

structure NatS29 where
  x : Nat
  h : ArisesCtl x

structure NatS30 where
  x : Nat
  h : ArisesCtl x

structure NatS31 where
  x : Nat
  h : ArisesCtl x

structure NatS32 where
  x : Nat
  h : ArisesCtl x

structure NatS33 where
  x : Nat
  h : ArisesCtl x

structure NatS34 where
  x : Nat
  h : ArisesCtl x

structure NatS35 where
  x : Nat
  h : ArisesCtl x

structure NatS36 where
  x : Nat
  h : ArisesCtl x

structure NatS37 where
  x : Nat
  h : ArisesCtl x

structure NatS38 where
  x : Nat
  h : ArisesCtl x

structure NatS39 where
  x : Nat
  h : ArisesCtl x

inductive CtlT00 where
  | a : CtlT00
  | b : ArisesCtl 0 → CtlT00

inductive CtlT01 where
  | a : CtlT01
  | b : ArisesCtl 0 → CtlT01

inductive CtlT02 where
  | a : CtlT02
  | b : ArisesCtl 0 → CtlT02

inductive CtlT03 where
  | a : CtlT03
  | b : ArisesCtl 0 → CtlT03

inductive CtlT04 where
  | a : CtlT04
  | b : ArisesCtl 0 → CtlT04

inductive CtlT05 where
  | a : CtlT05
  | b : ArisesCtl 0 → CtlT05

inductive CtlT06 where
  | a : CtlT06
  | b : ArisesCtl 0 → CtlT06

inductive CtlT07 where
  | a : CtlT07
  | b : ArisesCtl 0 → CtlT07

inductive CtlT08 where
  | a : CtlT08
  | b : ArisesCtl 0 → CtlT08

inductive CtlT09 where
  | a : CtlT09
  | b : ArisesCtl 0 → CtlT09

inductive CtlT10 where
  | a : CtlT10
  | b : ArisesCtl 0 → CtlT10

inductive CtlT11 where
  | a : CtlT11
  | b : ArisesCtl 0 → CtlT11

inductive CtlT12 where
  | a : CtlT12
  | b : ArisesCtl 0 → CtlT12

inductive CtlT13 where
  | a : CtlT13
  | b : ArisesCtl 0 → CtlT13

inductive CtlT14 where
  | a : CtlT14
  | b : ArisesCtl 0 → CtlT14

inductive CtlT15 where
  | a : CtlT15
  | b : ArisesCtl 0 → CtlT15

inductive CtlT16 where
  | a : CtlT16
  | b : ArisesCtl 0 → CtlT16

inductive CtlT17 where
  | a : CtlT17
  | b : ArisesCtl 0 → CtlT17

inductive CtlT18 where
  | a : CtlT18
  | b : ArisesCtl 0 → CtlT18

inductive CtlT19 where
  | a : CtlT19
  | b : ArisesCtl 0 → CtlT19

mutual
inductive CtlM0 where
  | m0 : CtlM1 → CtlM0
  | z : CtlM0
inductive CtlM1 where
  | m1 : ArisesCtl 0 → CtlM0 → CtlM1
end

mutual
unsafe def uf (n : Nat) : Nat := ug n
unsafe def ug (n : Nat) : Nat :=
  have _h : ArisesCtl 0 := hAx0
  uf n
end

open Lean Elab Command in
/- Trigger defs: value `Expr.proj CtlSii 0 (CtlSii.mk 0 hAx0)`; the first constant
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
