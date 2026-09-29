# support — Unit 4 (Borel-grade support lemma → discharge vanishes_off_spectrum)

Status: STARTED 2026-09-25. Reading PLAN.md §4, skeptic [3]/[6], axiom statement (ItFromBitBridge:467),
BorelGradeUnbounded.lean in full, Spectrum.lean resolventSet definition.

## Route being probed
(a) transfer: SpectralMeasure.representsBW_toBorelPVM + eq_unbOperatorB_of_representsBW
(b) support lemma: r ∈ ρ(T) ⇒ ∃ δ>0, E_B(Ioo (r-δ) (r+δ)) = 0
(c) cover (a,b) by such bands, countable subcover, E_B(Ioo a b) = 0
(d) all-sets proj_inter: E(S) = E(S ∩ Ioo a b) = E(S)E(Ioo a b) = 0

## Lemma log (kernel-checked = rc=0, no sorry, axioms ⊆ {propext, Classical.choice, Quot.sound})
- U4-01: resolvent bound + 3 measure/projection helpers — GREEN, pure kernel (lensU4_01_resolvent_bound.lean → lemmas.lean)
- U4-02: band estimate + support lemma `exists_band_proj_zero_of_mem_resolventSet` — GREEN, pure kernel (lensU4_02_support_lemma.lean → lemmas.lean)
- NEXT: probe 03 = cover lemma (countable_cover_nhdsWithin + measure_biUnion_null_iff), all-sets proj_subset_zero, discharge at identical statement
- U4-03: cover lemma + all-sets return + `spectralMeasure_vanishes_off_spectrum_discharged` — GREEN, pure kernel, statement identical to axiom (lensU4_03_discharge.lean → lemmas.lean)
- NEXT: planted-mutant control; landing-shape notes (consumers, imports); .done
- U4-04: planted mutant (δ → δ/2 in the band bound) — rc=1 at the planted line only, sorryAx reaches the discharge (lensU4_04_mutant.lean/.out)
- U4-05: closure check — HilleYosida and DiagonalOperatorSpectrum NOT in the landed leaf's closure (lensU4_05_closure_check.lean)
- U4-06: positive instance on N_max (number operator on ℓ²): E(S)=0 ∀ S ⊆ (0,1), E(univ) ≠ 0 — GREEN, pure kernel (lensU4_06_positive_instance.lean)
- FINAL: lemmas.lean recompiled standalone, rc=0, 0 sorry, all axioms = [propext, Classical.choice, Quot.sound]. DONE.
