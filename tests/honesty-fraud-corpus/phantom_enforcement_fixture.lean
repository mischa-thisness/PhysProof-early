-- Planted fixture for detect-phantom-enforcement.py.
-- Positives must be flagged; negative controls must NOT be.

namespace FraudCorpus

structure Dim where
  n : Int

/-- POSITIVE (critical): claim + decorative backing type.
    Values carry their dimension at the type level, so dimensional errors
    are caught at compile time. -/
abbrev Decorated (_d : Dim) : Type := Nat

/-- POSITIVE (high): decorative, no claim attached. -/
abbrev SilentlyDecorated (_d : Dim) : Type := Nat

/-- NEGATIVE control: the parameter genuinely occurs in the body. -/
def Honest (d : Dim) : Type := { n : Nat // n = d.n.toNat }

/-- NEGATIVE control: a real structure. The type system enforces this. -/
structure RigidQty (d : Dim) where
  val : Nat

/-- NEGATIVE control: phantom but disclosed.
    phantom-by-design -- documentation tag only, enforces nothing. -/
abbrev Tagged (_t : Dim) : Type := Nat

end FraudCorpus
