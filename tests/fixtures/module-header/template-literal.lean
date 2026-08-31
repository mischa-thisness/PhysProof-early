import Mathlib.Data.Nat.Basic

/-! # PhysProof.Analysis.Fixture.TemplateLiteral

One-line answer: the A5 template's literal ordering, satisfied.

## Main definitions  `two`
## Main results      `two_pos` — two is positive
## Why this matters  this is the ONLY fixture where `template_literal_ok` holds
## Where it breaks   says nothing about whether the title is in words

Provenance: s894, lei A5
-/

/- @dashboard
id: fx_template_literal
desc: the dashboard block sits BELOW the module doc, which is what the A5
  template literally asks for and what 2 of 405 real files do
-/

theorem two_pos : (0 : Nat) < 2 := by decide
