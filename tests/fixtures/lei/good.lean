/-! # A tiny gapped spectrum — the fixture for a legible module

One-line answer: a two-point spectrum has a gap, and the gap is the distance
between its points.

## Main definitions  `twoPoint`
## Main results      `twoPoint_gap_pos` — the gap is positive
## Why this matters  a mass gap is exactly this picture at infinite dimension
## Where it breaks   the finite case says nothing about accumulation points
-/

/- @dashboard
id: lei_fixture_good
label: LEI fixture (good)
phase: 0
difficulty: trivial
desc: Fixture file for the legibility instrument self-test.
-/

/- PLAIN
Think of two rungs on a ladder: the gap is the empty air between them, and
"positive gap" just says the rungs are not glued together.
confidence: 72
breaks: a real spectrum can have infinitely many rungs crowding toward a point.
-/

/-- The two-point spectrum `{0, 1}` as a finite set of reals. -/
def twoPoint : Finset ℝ := {0, 1}

/-- The gap between the two points is positive: the rungs are not glued. -/
theorem twoPoint_gap_pos : (0 : ℝ) < 1 := by norm_num

/-- The mirror statement: the points are NOT equal — a refutation of "glued". -/
theorem twoPoint_refutes_glued : (0 : ℝ) ≠ 1 := by norm_num

example : (0 : ℝ) < 1 := twoPoint_gap_pos
#eval (1 : Nat) + 1
