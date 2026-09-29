# findings — unit skeptic (s913 support-converse)

## S1 recompile — PASS
- `META/s913-support-converse/skeptic/recompile.lean` is a byte-identical copy of build/deliverable.lean (md5 306155609f62df1339bfc5caf3f98fc6).
- `timeout 300 lake env lean -DmaxHeartbeats=500000 recompile.lean`: rc=0, no warnings, no sorry, output is exactly the 7 `#print axioms` lines:
    'PhysProof.BorelPVM.scalarPVMMeasureB_offDiagOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.BorelPVM.mem_unbDomainB_offDiagOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.BorelPVM.offDiagOpB_unbOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.BorelPVM.unbOpB_offDiagOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.spectralMeasureB_supportsSpectrumB' depends on axioms: [propext, Classical.choice, Quot.sound]
    'PhysProof.spectralMeasure_supportsSpectrum' depends on axioms: [propext, Classical.choice, Quot.sound]

## S2 non-vacuity on a real unbounded operator — PASS (probeA_instance_statement_refute.lean, pure kernel)
- `skeptic_numberOperatorMax_band_at_one_ne_zero (ε) (hε : 0 < ε) : (diagOpMaxSpectralMeasure (fun n => (n:ℝ)) _).pvm.proj (Ioo (1-ε) (1+ε)) ≠ 0`
  := spectralMeasure_supportsSpectrum (T := numberOperatorMax) (diagOpMaxSpectralMeasure _ _) 1 ⟨1 ∈ σ(N_max)⟩ ε hε
  → [propext, Classical.choice, Quot.sound]. The number operator on ℓ² is genuinely unbounded; l = 1 is its first excited eigenvalue.
- Borel grade too: `skeptic_numberOperatorMax_canonicalB_band_at_one_ne_zero` on `canonicalSpectralMeasureB numberOperatorMax _`
  (needs `Nontrivial DiagH`, supplied by `⟨stdHilbertBasis 0, 0, orthonormal.ne_zero 0⟩`) → pure kernel.
- CONTRAST (the fact is about spectral points, not all bands): `skeptic_numberOperatorMax_band_at_half_eq_zero :
  E(Ioo (1/2-1/4) (1/2+1/4)) = 0` via the s913-retired `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (1/2 ∉ σ(N_max)). Pure kernel.
  So on ONE operator both halves of σ = supp E are exercised non-vacuously: nonzero band at 1 ∈ σ, zero band at 1/2 ∉ σ.

## S3 statement review — PASS
- `#check @BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`: binders are exactly
  `(E : BorelPVM H) (l ε : ℝ), 0 < ε → E.proj (Ioo (l-ε) (l+ε)) ⋯ = OrthogonalProjection.zero → ↑l ∈ (E.unbOperatorB idℂ idℂ_measurable).resolventSet`.
  Hypothesis = the open band has projection zero (nothing stronger; E itself is a BorelPVM with E(univ)=id, so E=0 is not even expressible unless H trivial).
  Conclusion = `UnboundedOperator.resolventSet` of `unbOperatorB E idℂ` = `{z | Bijective (T.shiftByScalar z) ∧ ∃ R : H →L H, ∀ y, ∃ x ∈ D(T), (T−z)x = y ∧ R y = x}`
  (unfolded by `#print`; an `example` in probe A consumes P4 at that unfolded type, so no other operator is involved).
- `0 < ε` is load-bearing, not decorative: `skeptic_P4_no_hε_refuted` kernel-refutes the hε-dropped statement (ε = 0, band = ∅, would put 1 ∈ ρ(N_max)).
- P5: `#check` shows conclusions are literally `SpectralMeasureSupportsSpectrumB E` / `SpectralMeasureSupportsSpectrum E`;
  `#print` of both defs matches ItFromBitBridge.lean:185-190 / 308-314 character for character, and two `Iff.rfl` examples confirm
  definitional identity with the expanded ∀-statements. No `[Nontrivial H]` anywhere in the three headline signatures.
- The uncommitted tree diff of ItFromBitBridge.lean is docstring-only (no predicate changed), so the stale-olean compile is not misleading for P5's target.

## S4 mutation — kernel refutations of mutated STATEMENTS (probeB_refute.lean; independent of the deliverable's proofs)
- M1 (drop `0 < ε`): `skeptic_mutantM1_refuted` at N_max, l=1, ε=0 (Ioo 1 1 = ∅, proj_empty) → pure kernel.
- M2 (drop `l ∈ σ(T)`): `skeptic_mutantM2_refuted` at N_max, l=1/2, ε=1/4 → pure kernel.
- P4 minus hε: `skeptic_P4_no_hε_refuted` → pure kernel.
- M2 at Borel grade (`skeptic_mutantM2B_refuted`): first run left the PVM as a metavariable (my probe bug, `h _`); fixed by passing `E.pvm.toBorelPVM` explicitly → pure kernel (probeB2.out, rc=0). All four refutations: [propext, Classical.choice, Quot.sound].

## S4 mutation — mutated statements with the deliverable's VERBATIM proof bodies (probeC_mutants_die.lean, rc=1 as required)
Appended to a copy of the deliverable, so the seven originals compile pure kernel in the same file while the mutants die:
- M1 legacy P5 minus `0 < ε`: dies at 472 (`intro l hl ε hε h0`: no binder left; `hε` captured the equality). sorryAx.
- M2 legacy P5 minus `l ∈ σ(T)`: dies at 487 (same shape; `ε : 0 < hl`). sorryAx.
- M3 Borel P5 with the band moved to `(l, l+2ε)`: dies at 505 (type mismatch feeding `h0` to P4). sorryAx.
- M4 P4 minus `hε`: dies at 516/521/522/526 = `bandInvSym_norm_le`, `bandInv_left_inverse`, `mem_unbDomainB_bandInvSym`, `bandInv_right_inverse` (every consumer of ε > 0). sorryAx.
Builder's own mutant (build/mutant_band_moved.lean) recompiled independently (probeD.out): dies at 388:40 and 393:41 exactly as claimed (+ downstream 417/432/447); mutated P4 = [propext, sorryAx, …]; `mutant_band_moved_refuted`, `mutant_drop_h0_refuted` = kernel three. Claims reproduced.

## S5 anything else
- Hidden hypotheses: none. `#check` of the three headlines shows only the H-instance triple; no `[Nontrivial H]` (probe A).
- Unused hypotheses: none. S1 emitted zero warnings, and the control probeE_linter_control.lean proves `lake env lean` DOES emit `unused variable` for unused theorem hypotheses (2 warnings on a 3-line control), so the silence is evidence.
- Name shadowing (grep of all 25 declared names across PhysProof/ and Mathlib): 0 collisions, except `indicator_mul_bound` which duplicates a `private theorem` of the same name+statement in SpectralMeasure.lean:3274 (namespace PhysProof.ProjectionValuedMeasure; `indicator_mul_meas` there = the deliverable's `indicator_mul_measurable`). Private ⇒ no clash; mild duplication only.
- STALE OLEANS / LANDING STATE (the one thing to watch): the deliverable and my S1 recompile both ran against oleans OLDER than the working-tree sources:
    BorelGradeUnbounded.lean src 11:10:11 vs olean 10:32:20; ItFromBitBridge.lean src 11:04:56 vs olean 10:35:03.
  I diffed both. ItFromBitBridge: docstring-only (no predicate moved). BorelGradeUnbounded: the uncommitted +556-line hunk contains the deliverable's P1–P4 block VERBATIM in `namespace BorelPVM` (diff = §A→§12.A heading renumbering + the inline `example` promoted to `mem_spectrum_unbOperatorB_idℂ_iff`), plus a separate BoundedTransformLift block; META/s913-integrate/bgu_source_compile2.out shows that integrated source compiling clean. Consequences:
    (a) once the tree is rebuilt, deliverable.lean / recompile.lean will FAIL with duplicate declarations in PhysProof.BorelPVM — expected for an integrated file, not a defect;
    (b) P5 (`spectralMeasureB_supportsSpectrumB`, `spectralMeasure_supportsSpectrum`) is NOT in the tree yet (grep: 0 hits under PhysProof/). Landing is half done; do not report it complete until P5 lands and a full `lake build` passes.
- Prose that becomes stale the moment P5 lands: ItFromBitBridge.lean:164-172 ("we take it as an explicit hypothesis"), :179 ("The converse also holds but is not needed"), :181-184, :458-459 ("still taken as the hypothesis hE_support by the callers"); BandGap.lean:11,169. And eight consumers still carry `hE_support` as a binder that P5 now discharges outright: ItFromBitBridge.lean:205,262,323,353,545,727; BandGap.lean:1215; YangMillsMassGap.lean:888 (`yang_mills_it_from_bit`, the Clay flagship — dischargeable by `spectralMeasureB_supportsSpectrumB qft.spectralMeasureH`). Follow-up, not a defect.

## VERDICT: sound
All five checks pass; no defect found in the mathematics or the statements. Two low-severity landing notes (stale-olean compile with P1–P4 already integrated but P5 not; prose + binders that P5 makes obsolete).
