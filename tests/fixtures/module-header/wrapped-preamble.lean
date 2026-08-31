import Mathlib.Data.Real.Basic

open MeasureTheory Set

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace Complex H]
  [CompleteSpace H]

/-! # Wrapped preamble

One-line answer: the `variable` above wraps onto a second line.

## Main definitions  `f`
## Main results      `f_ok`
## Why this matters  the wrap is formatting, not content
## Where it breaks   a non-indented continuation would be real code
-/

theorem f_ok : True := trivial
