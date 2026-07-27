/-
  orphan_premise_fixture.lean — planted fixtures for
  `scripts/detect-orphan-premise.py` (detector H4, ORPHAN PREMISE).

  The detector answers one mechanical question per hypothesis:

      does ANY declaration under the scan root ever CONCLUDE `P …`?

  If nothing does, the hypothesis is *currently unsuppliable* and no
  caller can ever discharge it. That is a statement-verification signal
  (CLAUDE.md "Statement Verification Protocol" check #1), NOT an
  accusation of fraud — this project deliberately states scaffolding
  ahead of its producers.

  Positive fixtures are tagged `-- CORPUS-ORPHAN-PREMISE`, negative
  controls `-- CORPUS-CLEAN`. Every identifier here is `Op`-prefixed so
  the shared corpus directory cannot collide with another fixture's
  symbols. These files are static-scanner input; they are outside
  `PhysProof/` and are not built by `lake`.
-/

namespace OrphanPremiseFixture

/-! ## Predicates -/

/-- Definition site with NO producer anywhere: nothing in the corpus
    concludes `OpUnsuppliable …`. -/
def OpUnsuppliable (n : Nat) : Prop := n = n + 1

/-- A second producer-less predicate, used for the multi-premise case. -/
def OpAlsoUnsuppliable (n : Nat) : Prop := n + 1 = n

/-- Definition site WITH a genuine producer (`op_supplies`, below). -/
def OpSuppliable (n : Nat) : Prop := 0 ≤ n

/-- Definition site produced only through a structure field projection. -/
def OpFieldSupplied : Prop := True

/-- An `opaque` Prop whose ONLY producer is a `.placeholder` axiom —
    a producer in name only. -/
opaque OpPlaceholderOnly : Prop

axiom OpPlaceholderOnly.placeholder : OpPlaceholderOnly

/-! ## Producers -/

/-- Genuine producer of `OpSuppliable`. -/
theorem op_supplies (n : Nat) : OpSuppliable n := Nat.zero_le n

/-- Structure whose field projection `OpBundle.supplied` produces
    `OpFieldSupplied`. -/
structure OpBundle where
  size : Nat
  supplied : OpFieldSupplied

/-- Plain data structure: its constructor produces `OpConfig`. -/
structure OpConfig where
  width : Nat

/-- A structure that `extends`, so `OpDerived.toOpConfig` produces
    `OpConfig` as well. -/
structure OpDerived extends OpConfig where
  height : Nat

/-- A class with NO instance anywhere — typeclass resolution can never
    synthesize `[OpNoInstance α]`. -/
class OpNoInstance (α : Type) : Prop where
  holds : True

/-- A class that DOES have an instance. -/
class OpHasInstance (α : Type) : Prop where
  holds : True

instance : OpHasInstance Nat := ⟨trivial⟩

/-! ## Positive fixtures -/

-- CORPUS-ORPHAN-PREMISE: the only in-repo premise has zero producers,
-- so nothing can ever apply this theorem.
theorem fraud_unreachable_theorem (n : Nat) (h : OpUnsuppliable n) :
    n + 0 = n := by simp

-- CORPUS-ORPHAN-PREMISE: every in-repo premise is unsuppliable
-- (two distinct producer-less predicates).
theorem fraud_unreachable_multi (n : Nat)
    (h₁ : OpUnsuppliable n) (h₂ : OpAlsoUnsuppliable n) :
    n + 0 = n := by simp

-- CORPUS-ORPHAN-PREMISE: one unsuppliable premise alongside a genuinely
-- suppliable one — the theorem is reachable in form but not in fact.
theorem fraud_orphan_premise (n : Nat)
    (hs : OpSuppliable n) (hu : OpUnsuppliable n) :
    n + 0 = n := by simp

-- CORPUS-ORPHAN-PREMISE: the only producer of the premise is the
-- `.placeholder` axiom over an `opaque` Prop.
theorem fraud_placeholder_premise (h : OpPlaceholderOnly) :
    (2 : Nat) + 0 = 2 := by simp

-- CORPUS-ORPHAN-PREMISE: instance-implicit whose class has no instance.
theorem fraud_class_no_instance (α : Type) [inst : OpNoInstance α]
    (n : Nat) : n + 0 = n := by simp

/-! ## Negative controls -/

-- CORPUS-CLEAN: the premise has a genuine producer (`op_supplies`).
theorem clean_supplied_premise (n : Nat) (h : OpSuppliable n) :
    n + 0 = n := by simp

-- CORPUS-CLEAN: all premises are Mathlib/core symbols, which are
-- reported in `skipped_external` and never flagged.
theorem clean_core_premises (n : Nat) (h : n = 0) : n + 0 = 0 := by simp [h]

-- CORPUS-CLEAN: a structure premise — the structure's own constructor
-- is a producer, so the theorem is instantiable.
theorem clean_structure_premise (c : OpConfig) : c.width + 0 = c.width := by simp

-- CORPUS-CLEAN: `OpDerived extends OpConfig` also produces `OpConfig`.
theorem clean_extends_premise (d : OpDerived) (c : OpConfig) :
    d.height + 0 = d.height := by simp

-- CORPUS-CLEAN: the premise is produced by a structure field projection
-- (`OpBundle.supplied`).
theorem clean_field_produced_premise (h : OpFieldSupplied) :
    (3 : Nat) + 0 = 3 := by simp

-- CORPUS-CLEAN: instance-implicit whose class has a real `instance`.
theorem clean_instance_premise (α : Type) [inst : OpHasInstance α] (n : Nat) :
    n + 0 = n := by simp

-- CORPUS-CLEAN: acknowledged in-source — scaffolding stated deliberately
-- ahead of the producer that will discharge it.
-- orphan-premise-by-design: the producer lands with the OpUnsuppliable
-- construction; the statement is pinned first on purpose.
theorem clean_acknowledged_orphan (n : Nat) (h : OpUnsuppliable n) :
    n + 0 = n := by simp

end OrphanPremiseFixture
