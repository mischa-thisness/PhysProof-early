# U19 — PhysProof/Computable (1 file, 276 lines)

## DONE
- PhysProof/Computable/HydrogenSpectrum.lean — read IN FULL (lines 1-276), all 4 defs + 6 theorems statement-verified.
- Neighbours read for context: PhysProof/Validation/ParticlePhysics/HydrogenSpectrumTest.lean (664 lines, the s889 empirical home),
  PhysProof/Validation/ParticlePhysics/SpectralTest.lean (rydbergFrequency provenance),
  Papers/modules/PhysProof_Computable_HydrogenSpectrum.html + .papers-db:930 (the published module paper),
  .file-confidence.json, .axiom-closure-census.json, .sorry-db, .papers-render-audit.json, docs/ARCHITECTURE.md.
- Peer libraries checked: physlib (HydrogenAtom + LRL vector + HarmonicOscillator ladder ops — complementary, spectrum is their TODO),
  OSforGFF / gaussian-field / bochner (no overlap). Pinned Mathlib: no hydrogen/Rydberg content.
- Probes run (all under agents/U19/, all clean):
  p1.lean — #print axioms on all 9 decls (all pure kernel), all #evals, the 0.5-ppm refutation, the degenerate n=0 transition.
  p3.lean — rydberg_formula, hydrogen_transition_pos, hydrogen_transition_lt_series_limit ALL PROVED, pure kernel.
  p2.lean — ho_pos, ho_strictMono, box_gap_eq_three ALL PROVED, pure kernel.
- 17 findings appended to U19__audit.jsonl.

## NEXT
- Unit complete. No further files in scope.

## OPEN QUESTIONS
- U19__audit-002/-003/-004/-005 all live in Papers/modules/PhysProof_Computable_HydrogenSpectrum.html (mirrored in .papers-db:930),
  which is OUTSIDE my unit's file list but is the published artifact ABOUT my unit's file and was never regenerated after s889.
  Reported as separate defects (sign inversion, six-sig-fig claim, Paschen fraction, deleted declarations) because a single
  "regenerate the paper" note would hide four independently checkable falsehoods. The parent may prefer to merge them into one
  regeneration task; the evidence for each is independent.
- U19__audit-015 (phase: 2 vs Phase 7) — confidence 78. docs/ARCHITECTURE.md's Phase-7 node list does not name this module either,
  so the resolution may belong to ARCHITECTURE.md rather than to the file's dashboard block.
