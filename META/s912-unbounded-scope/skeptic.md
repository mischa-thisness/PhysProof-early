# s912 unbounded-scope — SKEPTIC checkpoint

Started 2026-09-25. Task: refute the emerging plan (Borel-grade unbounded calculus as port + identification).

## [1] Re-run of scout probes (18:5x, main tree, oleans fresher than every PhysProof source -- 0 stale by mtime)
- UnbB_proofs rc=0, UnbB_selfAdjoint rc=0, UnbB_twoSpellings rc=0, UnbB_gradeBridge rc=0, BorelUnbPortProbe rc=0,
  IntegralBoundedBIdentProbe rc=0, scout_ident_restrict rc=0: every headline #print axioms = [propext, Classical.choice, Quot.sound];
  0 "declaration uses sorry" in the three main probes.
- Mutants: UnbB_mutant rc=1 (unsolved goals l.267 + rewrite failure l.381; its dependants show sorryAx), UnbB_twoSpellings_mutant rc=1.
  Harness is load-bearing. REPRODUCED.
- AxiomInventory rc=1 only because `PhysProof.unbdMulOp_isSelfAdjoint` is not the name's namespace (cosmetic; not a finding against the plan).
- Checked defs: UnboundedOperator.IsSelfAdjoint (Adjoint.lean:330) is genuine (D(T)=D(T*) as sets + value agreement), not symmetry.
  UnboundedOperator.ext = graph equality. BorelPVM has proj_univ = id (so the complement/density route is sound).
## [2] Identification-risk grep (is there already a B-grade unbounded calculus?)
- NO. Every `UnboundedOperator H`-valued def in the tree enumerated (grep of `: UnboundedOperator H where` / `:=`):
  none takes a `BorelPVM`. No `unbB/UnbB/calculusB/unitaryGroupB/...` names. BorelGradeCalculus mentions "unbounded" once (l.1846, prose).
  `truncGram`/`cauchySeq_cfcApply_truncGram` (BoundedTransformLift ~674-1100) is the construction-internal Gram truncation
  for ONE T (bounded transform), not a general calculus. `pvmUnbFunctionalCalculus` (SpectralTheorem:1793) is a one-line
  wrapper `E.pvm.pvmUnbOperator f` -- not a new spelling, but it and `PVMRepresentsBorel` inherit the bridge for free.
- Existing UNBOUNDED spellings of "∫ λ dE": pvmUnbOperator (all-sets, symTrunc), clampedIntegralUnbounded (all-sets, clampId, idℂ only;
  SpectralMeasure.represents / PVMRepresentsC ride it), diagOpMax (diagonal model), unbdMulOp (L² model). The scouts' bridge
  closes only pvmUnbOperator <-> unbOperatorB∘toBorelPVM. The CLAMP calculus stays unbridged -- and it is the one the
  all-sets `SpectralMeasure` structure (hence Stone `_borel` twins, HasMassGap) actually carries.
- Bounded side at all-sets grade already has CalculusIdentification.lean (pvmBorelOp = offDiagOp, offDiagOp = integralBoundedContinuous),
  so clampIntegral E N = integralBoundedContinuous E (clampId N) = pvmBorelOp E (clampId N) is ALREADY a chain of tree theorems.
## [3] Consumer-axiom grade check (re-read statements, not the scouts' summaries)
- Live spectral-neighbourhood axioms (python scan of every `axiom` whose statement mentions PVM/spectrum/SA/generator):
  PVMBridge:565 spectralPVM_exists_axiom -- CONCLUSION is `∃ E : ProjectionValuedMeasure` (all-sets existential): the unit CANNOT
  retire it at any grade (restriction only goes all-sets -> Borel). Confirmed.
  ItFromBitBridge:467 mathlib_debt_spectralMeasure_vanishes_off_spectrum -- all-sets only in a HYPOTHESIS (`E : SpectralMeasure T hsa`,
  `∀ S ⊆ Ioo a b` arbitrary). REFINES the scouts: a universally-quantified all-sets binder is NOT a blocker, because
  E ↦ E.pvm.toBorelPVM transfers the hypothesis down, and the arbitrary-S conclusion reduces to the one Borel band Ioo a b
  via all-sets proj_inter (E(S) = E(S ∩ Ioo) = E(S)E(Ioo)). What it needs: (i) the clamp bridge (SpectralMeasure carries the
  CLAMP tie, PVMRepresentsC), (ii) the B-grade unit's (4)/(6), (iii) a B-grade support lemma (resolvent point r => E(band)=0,
  from the unbounded isometry ‖(T-r)x‖² = ∫(λ-r)² dμ_x). So the grade rule is: ∃-all-sets conclusion = blocked; ∀-all-sets hypothesis = fine.
  StonesTheorem:2950 stones_theorem_bijection_nontrivial_axiom -- grade-neutral (StonesBijectionNontrivialProperty mentions no PVM). Confirmed.
  Generator convention (StonesTheorem:274): (U(t)x - x)/(it) -> Ax, so U(t)=e^{itA} and the forward map needs offDiagOpB(e^{itλ}).
  NOT retirable by the unit alone: the existing forward proof (stones_theorem_forward_borel_unconditional, stone_quotient_*) binds the
  all-sets `SpectralMeasure` and cannot be instantiated for continuous spectrum; it must be re-proved at B grade, PLUS group-from-generator
  uniqueness (absent). The axiom's docstring (s336 postmortem) claims that uniqueness "is itself essentially Stone's theorem" -- that is
  false as mathematics (elementary: d/dt‖U(t)x - V(t)x‖² = 2Re⟨w, iAw⟩ = 0 on D(A)); it is a stated reason weaker than its conclusion.
  ScalarField.lean freeScalarField_* axioms: already JointSpectralMeasureB (Borel) data axioms; untouched by the unit. Confirmed.
- .refuted-axioms.json: axioms[] empty; retired[] = adjointFieldMap_exists, constructSpectralPVM_domain_scalarMeasure, bisect*,
  freeScalarField_fieldMap_map_add, integralBounded_indicatorBdd_tendsto, weighted_stepFun_L2_convergence. The probes use none
  (no stepApprox sampling, no integralBounded, no integer-grid BddAbove domain). Confirmed.
- .sorry-db open (7): none is a spectral-calculus statement, so no sorry'd target is being silently duplicated under a new name.
## [4] CLAMP BRIDGE -- closed (probes/skeptic_clampBridge.lean, _control.lean, _mutant.lean)
- `clampedIntegralUnbounded_eq_pvmUnbOperator (E) : clampedIntegralUnbounded E = pvmUnbOperator E idℂ _` -- PURE KERNEL, first compile.
  ~90 lines: clampIntegral = pvmBorelOp (clampId N) via tree's pvmBorelOp_eq_integralBoundedContinuous (PVMIntegration:3614);
  domain iff (⇒ is the tree's StonesTheorem:1585 Fatou lemma + scalarPVMMeasure_eq_toBorelPVM; ⇐ is ‖clampId N‖ ≤ |t| + isometry);
  value: ‖clamp_N x − trunc_N x‖² = ∫‖clampId N − symTrunc idℂ N‖² dμ_x → 0 by DCT (dominator ‖idℂ‖², eventually 0 pointwise).
- Corollaries, all pure kernel: `pvmRepresentsC_iff_pvmRepresentsBorel` (the two all-sets tie predicates are ONE predicate),
  `eq_of_pvmRepresentsBorel` (weak tie pins the operator), `SpectralMeasure.representsBW_toBorelPVM` (every legacy all-sets
  SpectralMeasure restricts to a RepresentsBW witness), `SpectralMeasure.toBorelPVM_eq_lift` [Nontrivial H] (its restriction IS
  spectralBorelPVMUnbounded T hsa), `SpectralMeasure.representsBorel_of_structure` (the Stone `_borel` twins' `hE : E.RepresentsBorel`
  binder is a theorem of the structure -- not merely decorative, REDUNDANT), `skeptic_selfSpectralMeasure` (the SpectralMeasure-level
  model SpectralTheorem.lean:260-268 says "is not yet available").
- Controls: positive `skeptic_diag_representsBW` (UNBOUNDED diagOpMax on ℓ² gets a B-grade RepresentsBW from its legacy clamp
  structure, pure kernel, no Nelson). Triple mutant (limit ×2, pointwise bound /2, t^2→t^4 in the domain iff): errors at each
  planted site (708, 729/735, 773/784) and sorryAx propagates to all three corollaries. Harness load-bearing.
- Consequence for the plan: the "three spellings of ∫λ dE with no bridges" risk is fully retired (clamp = s902 truncation = B calculus
  of the restriction). Without this bridge the unit would NOT reach any consumer that binds the all-sets SpectralMeasure (Stone twins,
  HasMassGap, vanishes_off_spectrum): they all see the calculus through the clamp tie, not pvmUnbOperator.
- Minor duplication noted: StonesTheorem:1527 norm_sq_integralBoundedContinuous_eq_integral is a third isometry spelling
  (integralBoundedContinuous vs pvmBorelOp vs offDiagOpB); and the clamp Fatou lemma lives in StonesTheorem (misfiled), so a landing
  module that imports StonesTheorem cannot later be imported BY StonesTheorem -- land the clamp bridge in a module StonesTheorem can import
  (re-prove the 30-line Fatou half there, or move it) if a B-grade Stone port is next.
- Name collisions: none of the 23 proposed names (scouts' + mine) occurs anywhere in PhysProof/ (grep -w).
## [5] Fourth spelling (concrete model) + import shape
- `skeptic_diagOpMax_eq_unbOperatorB (lam) : diagOpMax lam = unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ _` -- pure kernel,
  3 lines on top of the clamp bridge (uses diagOpMax_isSelfAdjoint_direct, Nelson-free). So the concrete unbounded diagonal model is
  also the B calculus. unbdMulOp (L² multiplication) has no PVM in the tree, so it is a separate model, not a competing spelling.
- No other B-grade "∫ λ dE" spelling found: SpectralMeasureB is {pvm, RepresentsBW} (= {E // T = unbOperatorB E idℂ} after the unit);
  tendsto_stepApprox_id_of_representsBW (SpectralUniqueness:712) is an approximation theorem, not an operator.
## [6] Scout claims refined / corrected
- Scout-inventory's "action half needs a new L¹-dominated offDiagIntegralB lemma, 100-150 lines" and "density needs a ~60-line B twin of
  tendsto_proj_iUnion_of_monotone": both OVERESTIMATES, superseded by the design scout's probes (four Mathlib DCT calls on the polarisation
  terms, ~25 lines; measure route ‖x−E(A)x‖² = μ_x(Aᶜ), ~20 lines). Neither new lemma is needed.
- Scout-consumers' "RepresentsBorel binder in the Stone `_borel` twins is decorative": stronger -- it is REDUNDANT, a theorem of the structure
  (representsBorel_of_structure). Those twins can drop the hypothesis.
- Scout-consumers' "retiring vanishes_off_spectrum means migrating its consumer, a gated statement change": NOT required. The ∀-all-sets
  binder transfers down by restriction; with the clamp bridge the axiom is dischargeable AT ITS OWN STATEMENT. The remaining brick (support
  lemma: r ∉ σ(T) ⇒ E(band around r)=0) needs only RepresentsBW's energy + first-moment clauses
  (‖(T−r)x‖² = ∫λ² − 2r∫λ + r²∫1 = ∫(λ−r)² dμ_x ≤ δ²‖x‖² on E(band)H; resolvent bound ⇒ x = 0; Lindelöf cover of (a,b)). Reasoned, not probed.
- Stone bijection axiom: its docstring's retirement path ("when Mathlib ships a Borel functional calculus for unbounded SA operators") is
  made STALE by the unit under the in-house charter; its "spectralGenerator_extends_borel is a sorry'd DCT step" is already stale (0 sorry).
  Retiring it still needs (i) a B-grade Stone forward port (offDiagOpB(e^{itλ}): mul/adjoint give the unitary group, DCT gives strong
  continuity, the unit at idℂ gives generator = A) and (ii) the PVM-free group-from-generator uniqueness; the unit supplies neither alone.
- Scout-design's (3) design point (both slots in D_f) is RIGHT and the reason can be made concrete: x ∈ D_f, y = y₁ + y₂ with y₂ spectrally
  disjoint from x and ∫|f| dμ_{y₂} = ∞ (possible for unbounded f) makes all four polarisation measures carry μ_{y₂}, so all four Bochner
  integrals are junk 0 while ⟪y, T_f x⟫ = ⟪y₁, T_f x⟫ can be ≠ 0. The y-arbitrary statement would be FALSE. Reasoned, not kernel-checked.
## VERDICT
The plan SURVIVES. No hidden B-grade unbounded calculus; no false or vacuous headline statement (inhabited both sides, negative control,
mutants fail); Cauchy leg never uses boundedness of f (only symTrunc's bound n and ∫‖f‖² < ∞); D_f = H only claimed for bounded f.
One real gap in the plan: it bridged only ONE of the three all-sets spellings. The clamp calculus -- the one the legacy SpectralMeasure
structure actually carries -- needed its own bridge; now closed pure-kernel in probes/skeptic_clampBridge*.lean. Land it with the unit
(new spelling born identified: unbOperatorB + pvmUnbOperator_eq_unbOperatorB + clampedIntegralUnbounded_eq_pvmUnbOperator in one commit).
