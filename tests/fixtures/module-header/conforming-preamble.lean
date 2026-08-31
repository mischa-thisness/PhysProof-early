import Mathlib.Data.Real.Basic

set_option linter.unusedVariables false
open Nat

/-! # Preamble variant

One-line answer: the doc still opens the module body.

## Main definitions  `f`
## Main results      `f_ok` — /- a nested comment inside the body -/ holds
## Why this matters  it is the shape most Mathlib files use
## Where it breaks   nothing is claimed about `g`
-/

theorem f_ok : True := trivial
