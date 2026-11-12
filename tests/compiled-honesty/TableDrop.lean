/-! Planted for the axiom-table cross-check (leanprover/lean4#15226). A sorry'd type and
a test axiom are reached only through structure field types. Lean's stored axiom tables
can drop them for some of these names in an importer, depending on name hash order;
the census's kernel walk must report every such drop. -/
namespace PhysProof.CompiledHonesty
def Bad : Type := sorry
axiom Opq : Type

structure W0 where
  x : Bad
theorem t0 (s : W0) : s = s := rfl
structure V0 where
  x : Opq
theorem s0 (v : V0) : v = v := rfl
structure W1 where
  x : Bad
theorem t1 (s : W1) : s = s := rfl
structure V1 where
  x : Opq
theorem s1 (v : V1) : v = v := rfl
structure W2 where
  x : Bad
theorem t2 (s : W2) : s = s := rfl
structure V2 where
  x : Opq
theorem s2 (v : V2) : v = v := rfl
structure W3 where
  x : Bad
theorem t3 (s : W3) : s = s := rfl
structure V3 where
  x : Opq
theorem s3 (v : V3) : v = v := rfl
structure W4 where
  x : Bad
theorem t4 (s : W4) : s = s := rfl
structure V4 where
  x : Opq
theorem s4 (v : V4) : v = v := rfl
structure W5 where
  x : Bad
theorem t5 (s : W5) : s = s := rfl
structure V5 where
  x : Opq
theorem s5 (v : V5) : v = v := rfl
structure W6 where
  x : Bad
theorem t6 (s : W6) : s = s := rfl
structure V6 where
  x : Opq
theorem s6 (v : V6) : v = v := rfl
structure W7 where
  x : Bad
theorem t7 (s : W7) : s = s := rfl
structure V7 where
  x : Opq
theorem s7 (v : V7) : v = v := rfl
structure W8 where
  x : Bad
theorem t8 (s : W8) : s = s := rfl
structure V8 where
  x : Opq
theorem s8 (v : V8) : v = v := rfl
structure W9 where
  x : Bad
theorem t9 (s : W9) : s = s := rfl
structure V9 where
  x : Opq
theorem s9 (v : V9) : v = v := rfl
structure W10 where
  x : Bad
theorem t10 (s : W10) : s = s := rfl
structure V10 where
  x : Opq
theorem s10 (v : V10) : v = v := rfl
structure W11 where
  x : Bad
theorem t11 (s : W11) : s = s := rfl
structure V11 where
  x : Opq
theorem s11 (v : V11) : v = v := rfl
structure W12 where
  x : Bad
theorem t12 (s : W12) : s = s := rfl
structure V12 where
  x : Opq
theorem s12 (v : V12) : v = v := rfl
structure W13 where
  x : Bad
theorem t13 (s : W13) : s = s := rfl
structure V13 where
  x : Opq
theorem s13 (v : V13) : v = v := rfl
structure W14 where
  x : Bad
theorem t14 (s : W14) : s = s := rfl
structure V14 where
  x : Opq
theorem s14 (v : V14) : v = v := rfl
structure W15 where
  x : Bad
theorem t15 (s : W15) : s = s := rfl
structure V15 where
  x : Opq
theorem s15 (v : V15) : v = v := rfl
structure W16 where
  x : Bad
theorem t16 (s : W16) : s = s := rfl
structure V16 where
  x : Opq
theorem s16 (v : V16) : v = v := rfl
structure W17 where
  x : Bad
theorem t17 (s : W17) : s = s := rfl
structure V17 where
  x : Opq
theorem s17 (v : V17) : v = v := rfl
structure W18 where
  x : Bad
theorem t18 (s : W18) : s = s := rfl
structure V18 where
  x : Opq
theorem s18 (v : V18) : v = v := rfl
structure W19 where
  x : Bad
theorem t19 (s : W19) : s = s := rfl
structure V19 where
  x : Opq
theorem s19 (v : V19) : v = v := rfl
structure W20 where
  x : Bad
theorem t20 (s : W20) : s = s := rfl
structure V20 where
  x : Opq
theorem s20 (v : V20) : v = v := rfl
structure W21 where
  x : Bad
theorem t21 (s : W21) : s = s := rfl
structure V21 where
  x : Opq
theorem s21 (v : V21) : v = v := rfl
structure W22 where
  x : Bad
theorem t22 (s : W22) : s = s := rfl
structure V22 where
  x : Opq
theorem s22 (v : V22) : v = v := rfl
structure W23 where
  x : Bad
theorem t23 (s : W23) : s = s := rfl
structure V23 where
  x : Opq
theorem s23 (v : V23) : v = v := rfl
end PhysProof.CompiledHonesty
