# progress (identify lens, s913-land-verify)

- DONE: checkpoint init; read META/s913-verify/identify/table.md + findings.md; commit stat read
- NEXT: read BorelGradeUnbounded.lean in full; I1 table re-derivation
- DONE: read BorelGradeUnbounded.lean in full (1965 lines)
- NEXT: read landing diff in Spectrum/BorelGradeCalculus/StonesTheorem/SpectralTheorem/ItFromBitBridge; I1 scan
- DONE: probe 01 green (12 landed ids + A6/B12-Borel one-liners, all pure kernel); findings I1-LANDED, I1-IMPORTS written
- NEXT: probe 02 (duplicates I2), probe 03 (B19), then scan residuals + header check I4
- DONE: probe 02 green (5 decls pure kernel); findings I2-D1..D5 written
- NEXT: probe 03 result (B19); residual-family scan; I4 header; B20 attempt (<=1 probe)
- DONE: probe 03 green (B19 CLOSED, 4 decls pure kernel); I3-B19 + I1-SCAN written
- NEXT: B20 probe 04 (<=2 attempts), then I4 header check, then .done
- DONE: probe 04 green (B20 CLOSED, 3 decls pure kernel); I3-B20 written
- NEXT: probe 05 (#print axioms on every UNPINNED decl of BGU, header line 165 claim), then I4 findings, .done
- DONE: probe 05 green (40/40 unpinned decls pure kernel); I4-HEADER written
- DONE: all steps I1-I4; writing .done
