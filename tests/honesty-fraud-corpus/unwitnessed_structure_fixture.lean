/- Planted fixture for detect-unwitnessed-structure.py (session 845).
   POSITIVES: UnwitnessedGadget (3 binder sites, zero witnesses) must be
   flagged; AnonGadget must land in the anonymous-witness-only tier;
   ConsumerGadget's consumer def must NOT count as a witness.
   NEGATIVE CONTROLS: WitnessedGadget (def witness), InstanceGadget
   (instance witness), SuppressedGadget (human verdict) must NOT be
   flagged. Not built by lake — scanner input only. -/

structure UnwitnessedGadget (N : ℕ) where
  payload : ℕ
  nontrivial : 0 < payload

theorem unwitnessed_one (g : UnwitnessedGadget 2) : 0 < g.payload :=
  g.nontrivial

theorem unwitnessed_two {g : UnwitnessedGadget 3} : 0 < g.payload :=
  g.nontrivial

theorem unwitnessed_three (n : ℕ) (g : UnwitnessedGadget n) :
    0 < g.payload := g.nontrivial

structure WitnessedGadget where
  value : ℕ

def theWitness : WitnessedGadget := ⟨7⟩

theorem witnessed_one (w : WitnessedGadget) : w.value = w.value := rfl

theorem witnessed_two (w : WitnessedGadget) : True := trivial

theorem witnessed_three (w : WitnessedGadget) : True := trivial

class InstanceGadget (α : Type) where
  op : α → α

instance : InstanceGadget ℕ where
  op := id

theorem instance_one (α : Type) [InstanceGadget α] (a : α) : True := trivial

theorem instance_two (α : Type) [g : InstanceGadget α] : True := trivial

theorem instance_three {α : Type} [InstanceGadget α] : True := trivial

-- Deliberately abstract interface; unwitnessed-by-design.
structure SuppressedGadget where
  field1 : ℕ

theorem suppressed_one (s : SuppressedGadget) : True := trivial

theorem suppressed_two (s : SuppressedGadget) : True := trivial

theorem suppressed_three (s : SuppressedGadget) : True := trivial

structure AnonGadget where
  bit : Bool

example : AnonGadget := ⟨true⟩

theorem anon_one (a : AnonGadget) : True := trivial

theorem anon_two (a : AnonGadget) : True := trivial

theorem anon_three (a : AnonGadget) : True := trivial

class AnonBinderGadget (α : Type) where
  op : α → α

theorem anonbinder_one (α : Type) [AnonBinderGadget α] : True := trivial

theorem anonbinder_two (α : Type) [AnonBinderGadget α] (a : α) : True :=
  trivial

theorem anonbinder_three {α : Type} [AnonBinderGadget α] : True := trivial

-- A def CONSUMING the class through a binder must NOT count as a
-- witness of it (the binder colon is not the type ascription).
noncomputable def anonbinder_consumer {α : Type} [AnonBinderGadget α]
    (a : α) : ℕ := 0

structure ConsumerGadget where
  n : ℕ

def consumesOnly : ConsumerGadget → ℕ := fun c => c.n

theorem consumer_one (c : ConsumerGadget) : True := trivial

theorem consumer_two (c : ConsumerGadget) : True := trivial

theorem consumer_three (c : ConsumerGadget) : True := trivial

-- s904: Prop-valued structures. A theorem whose conclusion IS the structure
-- is its idiomatic producer and must count (PropGadget); a Prop-valued
-- structure with only consumers must still be a finding
-- (PropUnwitnessedGadget). The theorem-typed *consumers* of Type-valued
-- gadgets above (`theorem witnessed_one (w : WitnessedGadget) : …`) must
-- keep NOT counting — the theorem/lemma kinds are consulted only when the
-- structure header reads `: Prop`.
structure PropGadget (n : ℕ) : Prop where
  pos : 0 < n

theorem propGadget_one : PropGadget 1 := ⟨Nat.one_pos⟩

theorem prop_one (h : PropGadget 2) : True := trivial
theorem prop_two {h : PropGadget 3} : True := trivial
theorem prop_three (n : ℕ) (h : PropGadget n) : True := trivial

structure PropUnwitnessedGadget (n : ℕ) : Prop where
  pos : 0 < n

theorem propun_one (h : PropUnwitnessedGadget 2) : True := trivial
theorem propun_two {h : PropUnwitnessedGadget 3} : True := trivial
theorem propun_three (n : ℕ) (h : PropUnwitnessedGadget n) : True := trivial

-- A Type-valued structure whose only "producer" is a theorem
-- (`Nonempty …`) must remain a finding: theorem/lemma count only when the
-- header reads `: Prop`. Pins the other side of the s904 rule.
structure NonemptyOnlyGadget where
  k : ℕ

theorem nonemptyOnly_witness : Nonempty NonemptyOnlyGadget := ⟨⟨1⟩⟩

theorem nonemptyonly_one (g : NonemptyOnlyGadget) : True := trivial
theorem nonemptyonly_two {g : NonemptyOnlyGadget} : True := trivial
theorem nonemptyonly_three (n : ℕ) (g : NonemptyOnlyGadget) : True := trivial
