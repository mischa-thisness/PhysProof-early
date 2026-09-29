# mutate lens — progress (s913 verify)

- [x] Read BorelGradeUnbounded.lean in full (1211 lines) and the s913 block of BorelGradeCalculus.lean (2114-2167)
- [x] base.lean positive control (rc=0; instrument validated by ctrl_00_instrument.lean)
- [x] base_calc.lean positive control (rc=0)
- [x] m1..m8 mutants compiled (all killed; m8b calibration survived as expected)
- [x] extra mutants m7b, m7c, m9-m16 compiled (all killed)
- [x] refutation probes R3 R4 R6 R7 R7b R7c R9 R10 R11 R12 R14 R16 kernel-checked (standard axioms only)
- [x] m13 identified as a route-only kill (mutated statement true) — info
- [x] findings.md complete; .done written
