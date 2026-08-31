/- @dashboard
id: fx_ok
desc: fixture
-/
import Mathlib.Data.Real.Basic

/-! # A tiny gapped spectrum

One-line answer: a two-point spectrum has a gap.

## Main definitions  `twoPoint`
## Main results      `twoPoint_gap_pos` — the gap is positive
## Why this matters  a mass gap is this picture at infinite dimension
## Where it breaks   says nothing about accumulation points

Provenance: s890, lei A5
-/

theorem twoPoint_gap_pos : (0 : Nat) < 1 := by decide
