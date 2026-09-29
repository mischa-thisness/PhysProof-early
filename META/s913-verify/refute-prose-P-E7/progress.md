# refute-prose-P-E7 — progress

Task: adversarially refute prose finding P-E7 (StonesTheorem.lean:2934-2941, Mathlib-gated
retirement path on `stones_theorem_bijection_nontrivial_axiom`).

- [x] Re-read StonesTheorem.lean 2880-3020 at HEAD (45a20ce86; s913 landing is 000be0c94, six commits below).
- [x] Verbatim quote reproduces at 2934-2941. Same form also at 2991-2995 (Verdict), 2997 (LOC "once Mathlib catches up"), 3018 (Path β prose).
- [x] PROTOCOLS.md:47-51 rule reproduces ("'Retires when Mathlib gains X' is no longer an acceptable retirement plan").
- [x] MathLibDebt.lean:266-279 registry entry DOES carry an in-house plan (StonesTheorem.lean, +~250 LOC, Layer 1) — so the defect is a stale in-file docstring, not a missing plan.
- [x] Prior audit 2026-09-03 U14__audit-003 (ii) already prescribed exactly this rewrite; PLAN.md:125 (s912) listed it as "prose that goes stale on landing"; neither applied at HEAD.
- [x] Kernel-checked (lensE7_01, lensE7_02: rc=0, pure kernel).
- [x] NEW text assessed: names verified; two gaps (no file+LOC; presupposes E8).
- [x] findings.md written; .done created.
