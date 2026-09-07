# U17 — PhysProof/CategoryTheory/CechSetCohomology.lean (988 lines) — COMPLETE

DONE (the unit's only file, read in full, lines 1-988)
- Dashboard/NARRATIVE/PLAIN front-matter; module header; degree-0 layer; degrees 1-2 (Cochains section);
  PairWitness; TriangleWitness; TetrahedronWitness; inline #check/example regression block.
- Neighbours read for context: Foundations/Metatheory/SheafOfSorries.lean (sole capstone consumer),
  Foundations/Metatheory/LiveImportHollow.lean (s879 live-data consumer), Foundations/Awareness/Core.lean
  (ProofKind), docs/ARCHITECTURE.md, PROTOCOLS.md, docs/WITNESS-DEPTH.md, docs/AXIOM-DISCHARGE-PROTOCOL.md.
- Machine state: .axiom-closure-census.json has ZERO impure entries under any CategoryTheory module
  (module is pure kernel — claim verified, not merely narrated); .sorry-db has zero records for the file
  and the file has zero sorry tokens (only prose occurrences); no `axiom` declarations; no native_decide.
- mechanical-baseline.txt: the single lead for this file (H0_global_sections_axiom at :55) is an
  ALLOWLISTED historical-narration entry, verified correct — not a defect.
- Probes (all under scratchpad/agents/U17/): probe1 axioms + IsGlobalSection tautology; probe2
  h1_trivial_of_common_point PROVED; probe3 coboundaryOfOne_not_isTwoCocycle PROVED (nonabelian
  delta^2 != 0); probe4 coboundaryOfOne_isTwoCocycle PROVED for CommGroup.
- Mathlib subsumption checked against the pin (0c154d67, 2026-04-04): NonabelianCohomology/H1.lean and
  SheafCohomology/Cech.lean. Peer libs (physlib/OSforGFF/gaussian-field/bochner): no overlap.

FILED: 10 findings, U17__audit-001 .. -010.

NEXT: none — unit complete.

OPEN QUESTIONS (handed forward, not filed as defects)
- Does `H2Nontrivial` hold for a SOLID (common-point) cover under the nonabelian convention? If yes, the
  tetrahedron witness would not distinguish hollow from solid at degree 2 at all. Not resolved here; the
  abelian restatement in finding 009 sidesteps it.
