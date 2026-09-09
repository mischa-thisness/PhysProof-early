# S6 — FiniteVolumeSchwingerFamily is empty  (COMPLETE)

verdict: confirmed_vacuous, still present at HEAD.

Probes (all run with flock + lake env lean from /home/mischa/projects/PhysProof):
- probes/S6-schwingerfamily-1.lean  — emptiness reproduced, #print of the structure
- probes/S6-schwingerfamily-2.lean  — repaired structure inhabited + full hypothesis set satisfiable
- probes/S6-schwingerfamily-3.lean  — BONUS: both remaining mathlib_debt_limit_* axioms are provable
- probes/S6-repaired-module.lean    — whole-module compile of the repair: 0 errors, warning set identical to baseline
- probes/S6-baseline-module.lean    — unmodified control

Repair = DELETE the field (lines 140-141), add hypothesis-form refutation + inhabitation witness.
Count impact: 9 of the public 549 "genuine" are vacuous today; the repair fixes them in place.
Secondary: two live axioms are redundant; MathLibDebt registry lists a ghost and omits both.
