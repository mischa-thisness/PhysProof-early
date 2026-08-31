import Mathlib.Data.Nat.Basic

/-! This block sits in header position and carries no markdown heading at all.

It is not a `# Title` module header and it is not a `##` section header, so
`first_heading` returns its third arm, `untitled`. That arm decides the
classification of a live file — the sole untitled block in the corpus, at
PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:702 — and had no
fixture until s894, when a mutant crediting it as a module header left the
self-test at PASS.

Deliberately heading-free: a single `##` line anywhere here would send
`first_heading` down the `section` arm instead, and the fixture would certify
a rule it does not reach.
-/

theorem three_pos : (0 : Nat) < 3 := by decide
