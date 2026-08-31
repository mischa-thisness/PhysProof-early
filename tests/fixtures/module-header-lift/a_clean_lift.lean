/- @dashboard
id: clean_lift
label: Clean Lift Fixture
phase: 1
difficulty: easy
desc: A dashboard body that must move into a module doc
ref: none
---
# Clean Lift

This paragraph is the exposition that must end up inside a Lean-native
module doc after the imports.

## Main results

* `fixture_thm` -- the positive control
-/

import Mathlib.Logic.Basic

set_option linter.unusedVariables false

namespace Fixture

structure Widget where
  size : Nat

class Gadget (a : Type) where
  tag : a -> Nat

abbrev Small := Nat

axiom widget_axiom : True

def widgetSize (w : Widget) : Nat := w.size

instance : Inhabited Widget := ⟨⟨0⟩⟩

theorem fixture_thm : 1 + 1 = 2 := rfl

lemma fixture_lemma : 2 + 2 = 4 := rfl

example : True := trivial

end Fixture
