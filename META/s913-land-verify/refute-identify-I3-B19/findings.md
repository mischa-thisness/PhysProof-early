# refute-identify-I3-B19 — findings

## R-01 [info] KERNEL-CHECKED — the I3-B19 probe reproduces independently
Copied identify/lensX_03_B19_resolvent.lean to refute-identify-I3-B19/rB19_01_rerun.lean (identifiers renamed lensX_→rB19_), compiled with
`timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I3-B19/rB19_01_rerun.lean` → rc=0, no sorry warning.
#print axioms, all four: `depends on axioms: [propext, Classical.choice, Quot.sound]`
  rB19_resolvent_eq_integralBoundedB / _integralBoundedB' / _offDiagOpB / _offDiagOpB_lift.
Proof route checked against Spectrum.lean:190-203: `resolvent z hz := hz.2.choose`, and `hz.2.choose_spec y` yields x with (T−z)x = y ∧ R y = x;
the left-inverse theorem (SpectralUniqueness.lean:894) then gives ∫(t−z)⁻¹dE (y) = ∫(t−z)⁻¹dE ((T−z)x) = x = R y. No right-inverse or density needed. The finding's math is sound.

## R-02 [info] REASONED (grep + read) — the identification is NOT already in the tree; the tree's own route explains the table's misjudgement
grep over PhysProof/ for `resolvent.*=.*integralBoundedB|resolvent.*=.*offDiagOpB|resolvent_eq_|resolventAtI_eq`: no theorem equates `T.resolvent z hz` (Spectrum.lean:202) with any Borel integral.
Nearest prior art: `resolvent_agree` (SpectralUniqueness.lean:1173) proves ∫(t−z)⁻¹dE₁ = ∫(t−z)⁻¹dE₂ for two representing PVMs — via `dense_range_sub_smul` + `Continuous.ext_on` (density), NOT via the abstract resolvent; `integral_resolvent_eq_of_representsBW` (:1205) is its diagonal-measure corollary; HilleYosida.lean:689 `resolvent_left_inverse` is about the abstract resolvent only; PVMBridge `T_resolventAtI_eq` (:833) is the right-inverse identity at i. So the table's "would need the right-inverse … density" reflects the route the tree itself took (density) rather than the one that is free (`z ∈ ρ(T)` = surjectivity by definition, Spectrum.lean:190-194). The finding's "misjudgement" characterisation is fair. Side note (info): once landed, the identification gives `resolvent_agree` as a one-line corollary (both sides = `T.resolvent z _`), without the density lemma.

## R-03 [info] REASONED (python import walk) — the SUGGESTED FIX's homes are import-legal
closure(SpectralUniqueness) ∋ PVMBridge (True), ∋ BoundedBorelIntegration (True; `integralBoundedB` def at :1307), ∌ BorelGradeCalculus (False), and closure(BorelGradeCalculus) ∌ SpectralUniqueness. Hence:
  - the `integralBoundedB` forms + the `resolventAtI`/`resolventAtNegI` (PVMBridge.lean:671/:687) instantiations CAN live in SpectralUniqueness §R4c after :894, as the fix says;
  - the `offDiagOpB` forms CANNOT live in SpectralUniqueness (needs `integralBoundedB_eq_offDiagOpB`, BorelGradeCalculus.lean:2156) — the first module seeing both is BorelGradeUnbounded (imports both, :168-169); the fix already says "BorelGradeUnbounded §11 for the offDiagOpB forms". Correct as written.

## R-04 [info] KERNEL-CHECKED — the fix's ±i step, which the identify lens only REASONED, holds
Probe META/s913-land-verify/refute-identify-I3-B19/rB19_02_fix_pm_i.lean (imports only BorelGradeUnbounded), rc=0, no sorry:
  'PhysProof.rB19_resolvent_eq_integralBoundedB' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.rB19_resolventAtI_eq_offDiagOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.rB19_resolventAtNegI_eq_offDiagOpB' depends on axioms: [propext, Classical.choice, Quot.sound]
Statements: `resolventAtI T hsa = offDiagOpB (spectralBorelPVMUnbounded T hsa) (t − i)⁻¹ _ _` and `resolventAtNegI T hsa = offDiagOpB (…) (t − (−i))⁻¹ _ _`, `[Nontrivial H]`. `resolventAtI`'s own membership proof (`selfAdjoint_imagUnit_in_resolventSet`) differs from `selfAdjoint_nonreal_in_resolventSet`; proof irrelevance absorbs it (rw closes by rfl). Non-vacuity control: `RepresentsBW T hsa (spectralBorelPVMUnbounded T hsa)` is inhabited (`representsBW_lift`, example in the probe).

## R-05 [info] REASONED — locations, wording and the "already addressed" check
- Location BorelGradeUnbounded.lean:147-149: the sentence "The sweep's residual unidentified pairs are named in its table (the resolvent as an operator equality, the bounded transform), each reasoned only." sits at :147-149 (grep -n: 148-149 carry the quoted phrase, the sentence opens on 147). Correct.
- Location SpectralUniqueness.lean:894 = `theorem resolvent_left_inverse_of_representsBW`. Correct. table.md row B19 (META/s913-verify/identify/table.md:49) does say "two-sided identification would need the right-inverse; … LOW". Quote accurate.
- "weak-grade" = the tree's own "weak-operator grade" for `RepresentsBW` (SpectralUniqueness.lean:319 docstring). Accurate.
- Only other `resolventAtI` mention outside PVMBridge is SpectralGeneralCaseAudit.lean (pins), no identification. Not already addressed anywhere.
- Minor imprecisions in the finding's CLAIM/TITLE (not defects): (i) the spectral-measure instance needs `[Nontrivial H]` (present in the evidence, absent from the claim sentence); (ii) "10 lines" is the first theorem's proof (5 tactic lines); the four-theorem package is ~35 lines excluding docstrings; (iii) the fix's "SpectralUniqueness §R4c … or BorelGradeUnbounded §11 for the offDiagOpB forms" should be read as a split, not an either/or: the `integralBoundedB` forms and the ±i instantiations fit §R4c; the `offDiagOpB` forms need BorelGradeUnbounded (R-03).

## VERDICT — refuted = false
The finding reproduces independently (R-01), its math is sound (surjectivity is part of `resolventSet`'s definition; the left-inverse theorem pins the operator), nothing in the tree already states it (R-02), the fix's homes are import-legal (R-03) and its only unprobed step (±i instantiation of `resolventAtI`/`resolventAtNegI`) is now KERNEL-CHECKED (R-04). Severity medium stands under the rubric ("a missing identification between live spellings"); the header sentence was true at landing and is stale only relative to this probe.
