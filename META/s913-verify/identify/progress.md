# progress (identify lens)

- started: reading landed file
- read BorelGradeUnbounded.lean in full (1212 lines) + s913 block of BorelGradeCalculus (2100-2287)
- enumerated operator-valued defs taking spectral data (python multi-line scan); now checking each pair's identification theorem
- probes 01 (Fatou) and 03 (imports) GREEN; findings FATOU-01, IMPORT-01/02 written
- compiling probes 02 (bounded lift), 04 (diagGap), 05 (Stone unitary), 06 (trunc symbols)
- probes 02/04/05/06/07 GREEN; findings LIFT-01, STONE-01, DIAG-01, TRUNC-01, STEPB-01 written
- probe 08 (cfcApply vs offDiagOpB (spectralBorelPVM)) compiling; then table.md + .done
- probe 08 (CFC) GREEN pure kernel; CFC-01 written; table.md written
- DONE: 8 probes, all rc=0, all headline decls [propext, Classical.choice, Quot.sound]
