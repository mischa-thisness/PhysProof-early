# U57 Validation/CondensedMatter — COMPLETE

DONE (all 7 files read in full, no sampling):
- CasimirQHETest.lean (420)              -> 001, 002, 003, 011
- GrapheneQHETest.lean (605)             -> 004, 005, 006
- FQHEFractionalChargeTest.lean (638)    -> 007, 008, 009, 010
- JosephsonTest.lean (737)               -> 012
- SuperconductorTest.lean (502)          -> 013, 014, 015, 016
- CondensedMatterClassicsTest.lean (795) -> 013, 014, 017
- CondensedMatterBenchmarksTest.lean(598)-> 015, 018
- unit-wide                              -> 019 (guards), 020 (mathlib/peer subsumption), 021 (new theorem)

21 findings. 5 major, 8 minor, 8 enhancement. Line numbers verified by grep after drafting.

Probes (all elaborate clean under `flock ... lake env lean`):
- agents/U57/p1.lean  7 examples (he-removability, hh-necessity counterexample,
  Dolev-interval-excludes-1/3, band-includes-1/3, graphene R_K identities exact for
  nu=2/nu=10 and NOT exact for nu=6, qhe_resistance.interval = {1})
- agents/U57/p2.lean  josephson_cgpm_1988.interval = the theorem's own bound; subset_rfl
- agents/U57/p3.lean  bcs_gap_ratio.disjointFrom bcs_ratio_aluminum

SELF-CORRECTION made mid-audit: an earlier draft of 005 claimed the R_K-plateau lock was
MISSING; `graphene_plateaus_pin_RK` already exists at CondensedMatterBenchmarksTest.lean:564
(the sibling module that imports GrapheneQHETest). 005 was rewritten as a discoverability /
back-reference finding, and 004 was rewritten to CITE that theorem's own docstring as evidence.

OPEN QUESTIONS (not resolvable read-only / without web):
- Decca PRL 91, 050402 (2003) title (finding 001) — WebSearch budget exhausted; the finding
  rests on the file's own internal contradiction, which is sufficient.
- Whether Tinkham Table 2.2 gives Al lambda_L(0) = 16 nm and the 50 nm is the effective value
  (finding 014) — the discrepancy is proved from the two in-repo texts; the resolution is a
  reading of the textbook.
- Townsend & Sutton 1961 Proc. R. Soc. A 264, 119 vs the 1962 Phys. Rev. 128, 591 paper of
  the same title — not verified, not reported.
