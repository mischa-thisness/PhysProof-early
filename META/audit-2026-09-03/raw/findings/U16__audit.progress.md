# U16 — PhysProof/Bridge/QuantumInfoBridge.lean (260 lines) — COMPLETE

## DONE
- File read in full (lines 1-260), no sampling.
- Context read: CLAUDE.md Core Principles + Statement Verification, PROTOCOLS.md 1-60,
  docs/WITNESS-DEPTH.md.
- Machine state checked: no .sorry-db record for this file (only same-basename
  QuantumDarwinism/QuantumInfoBridge.lean and other *Bridge* files); no entry in
  .axiom-closure-census.json impure map -> pure kernel, confirmed by `#print axioms`;
  no .refuted-axioms.json exposure; ZERO lines in mechanical-baseline.txt (every
  finding here is detector-invisible).
- Probes under agents/U16/: p1 (#print structures + axioms), p5 (badPVM counterexample,
  exit 0), p6 (isProjection_redundant, decayRate_dead, rogueGap, trivialGap, exit 0),
  p7 (unused-import test, exit 0), p8/p9 (uniqueExports name resolution).
- 11 findings appended, 001-011.

## NEXT
Nothing outstanding for this unit.

## OPEN QUESTIONS
- 007 vs 006: adding the six #checks would import the spectral stack for real and
  make the currently-decorative import load-bearing; the two fixes should land together.
- 001 is the root: 002, 007's restriction theorem and 011's toPOVM all depend on the
  selfAdjoint field being added first.
