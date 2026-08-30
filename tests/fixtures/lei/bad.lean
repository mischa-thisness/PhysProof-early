/- @dashboard
id: lei_fixture_bad
label: LEI fixture (bad)
phase: 0
difficulty: trivial
desc: The s888 brick priced by the s887 audit after the s886 draft superseded the s885 one; the s884 note below still reads as current and the s883 correction sits under it, so a reader meets three layers of history before any statement of what this file is for, and none of the identifiers is expanded (see prop-2026-08-26-001).
-/

-- The gap of a two-point spectrum, restated here without a module header so
-- that the first thing a reader meets is the dashboard block above.
def twoPointB : Finset ℝ := {0, 1}

theorem twoPointB_gap_pos : (0 : ℝ) < 1 := by norm_num

/-- The points differ. -/
theorem twoPointB_ne : (0 : ℝ) ≠ 1 := by norm_num

theorem twoPointB_le : (0 : ℝ) ≤ 1 := by norm_num
