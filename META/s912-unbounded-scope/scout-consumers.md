# s912 scout: CONSUMERS AND AXIOMS (unbounded Borel-grade calculus scoping)

## F1 (established) SpectralTheorem.lean declares NO axiom
`grep '^axiom'` on PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean: zero hits. Its former
spectral_theorem_axiom and constructSpectralPVM_domain_scalarMeasure_axiom are DELETED (s797, 2026-09-07).
The only "domain axiom" content left is the pure-kernel REFUTATION of the domain second-moment
characterisation (domain_secondMoment_characterisation_yields_false, l.1009) — it is refuted for EVERY
PVM, i.e. the integer-grid Σ k² ⟨x,E[k,k+1)x⟩ domain spelling is false (pushforward collapses).
=> the new unit must NOT state the domain as an integer-grid step-sum; state it as ∫‖f‖² dμ_x < ∞.
Also: an unbounded calculus ALREADY exists at all-sets grade: `pvmUnbOperator` (SpectralMeasure.lean,
from pvmBorelOp), used by PVMRepresentsBorel / pvmUnbFunctionalCalculus. Identification risk.

## Real axioms in UnboundedOperator/ + SpectralTheory/ (grep ^axiom, excludes docstring hits)
- AnalyticVector.lean:239 nelson_analytic_vector_ess_self_adjoint_axiom
- StonesTheorem.lean:2950 stones_theorem_bijection_nontrivial_axiom
- SpectralTheory/PVMBridge.lean:565 private spectralPVM_exists_axiom
(no others in those dirs)

## F2 (established) all-sets unbounded calculus ALREADY EXISTS — the new unit is a PORT, not a construction
SpectralMeasure.lean ~3890-4234 (road-001 U4, s902): pvmUnbDomain E f := {x | Integrable ‖f‖² (scalarPVMMeasure E x)}
(submodule via scalarPVMMeasure_add_le), exists_tendsto_pvmBorelOp_symTrunc, pvmUnbOp (limUnder of truncations),
additivity/homogeneity, bounded-symbol consistency, ⟪x,T_f x⟫ = ∫ f dμ_x, symmetry for real f, positivity,
pvmUnbDomain_dense (sublevel-set projections E({‖f‖≤n})), pvmUnbOperator : UnboundedOperator H (assert_pure_kernel l.4819).
Truncation used there is `symTrunc f n` (value-truncation on {‖f‖≤n}), NOT the journal's λ-window f·1_{[−n,n]}.
Borel-grade twin needed: pvmUnbDomainB/pvmUnbOpB/pvmUnbOperatorB over offDiagOpB + scalarPVMMeasureB.
Open at BOTH grades (SpectralTheorem.lean l.260-265 says so): closedness + self-adjointness of the unbounded
calculus operator, and a model of SpectralMeasure.RepresentsBorel.
IDENTIFICATION: BorelPVM.lean l.1156 ProjectionValuedMeasure.toBorelPVM exists (all-sets -> Borel), no map back;
no theorem in tree states offDiagOpB E.toBorelPVM f = pvmBorelOp E f (grep toBorelPVM in BorelGradeCalculus: only
comments l.17,1262,1909). BorelGradeCalculus l.1262: "a transfer would cover only restrictions".
If the new Borel unbounded op is built, an identification pvmUnbOperatorB E.toBorelPVM f = pvmUnbOperator E f
is a one-liner-class uniqueness (eq_offDiagOpB_of_inner + scalarPVMMeasureB E.toBorelPVM = scalarPVMMeasure E)
and lets PVMRepresentsBorel (all-sets) and the Borel-grade twin be compared.

## F3 (established) spectralPVM_exists_axiom (PVMBridge.lean:565, private)
Statement: ∀ T : BoundedSelfAdjoint H, ∃ E : ProjectionValuedMeasure H (ALL-SETS), ∀ x, stepApprox id n x → T x.
Grade: ALL-SETS; false under CH (Banach–Kuratowski) per its own docstring. Cannot be discharged at any grade.
Census carriers (.axiom-closure-census.json generated 2026-09-26T00:21Z): 5 = axiom, spectralPVM_exists,
spectralPVM, constructSpectralPVM, constructSpectralPVM_domain_scalarMeasure_axiom_yields_false (refutation artifact).
No consumer downstream of any unbounded calculus. Borel-grade analogue already PROVED: RMKSpectral.boundedBorelPVM_tie
(bounded, strong tie, +[Nontrivial H]). An unbounded Borel calculus does NOT discharge it and is NOT blocked by it.
prop-2026-09-20-001 (open, L2, gated): researched 2026-09-21 -> DELETE axiom + chain (not restate). Adversarial
verdict SOUND_WITH_CORRECTIONS: + delete pin PVMBridge.lean:2503, repair scripts/detect-allsets-quantification.py
positive control (l.465) + Makefile:1451 pipe mask, delete 29 vacuous pins in SpectralGeneralCaseAudit + add a live
positive control, assert_axiom_retired in PhysProof.lean; and do NOT demote Layer 1 (Nelson + Stones-bijection live).
Interaction with this unit: ORTHOGONAL in dependency; the unit neither needs nor retires the axiom. Only textual
overlap: SpectralTheorem.lean l.335-346 (constructSpectralPVM) and l.950-984 would be deleted by the proposal —
a new file / new section must not cite constructSpectralPVM. Also charter build-queue #1 text.

## F4 (established) nelson_analytic_vector_ess_self_adjoint_axiom (AnalyticVector.lean:239)
Statement: T symmetric ∧ dense analytic vectors → T.IsEssSelfAdjoint. GRADE-NEUTRAL (no PVM in statement).
Carriers (census): axiom, diagOp_isEssSelfAdjoint (DiagonalOperator.lean:389), numberOperator_isEssSelfAdjoint (:397).
Unbounded Borel calculus: does NOT discharge it (premise is only symmetric; spectral theorem needs SA first).
Plan of record: charter Layer 1 ~360 LOC Nelson route (AnalyticVector header). Its two consumers are diagonal
(s808 Nelson-free diagOpMax_isSelfAdjoint exists) -> consumer migration may be cheaper than discharge. Not this unit.

## F5 (established) stones_theorem_bijection_nontrivial_axiom (StonesTheorem.lean:2950) — BEST TARGET
Statement: ¬Subsingleton H → ∃ Φ : {A // SA} ≃ StronglyContUnitaryGroup H, (∀G, (Φ.symm G).val SA) ∧ (∀A, (Φ A).generator = A).
GRADE-NEUTRAL (no PVM in statement) => discharge needs NO restatement, no gate.
Carriers: axiom, stones_theorem_unconditional (l.3343) only.
Why blocked today: forward direction in tree (stones_theorem_forward_borel[_unconditional], l.2239/2266) binds
E : SpectralMeasure A hsa (ALL-SETS structure, ClampedIntegral.lean:779) + hE : RepresentsBorel — such E does not
exist at continuous spectrum under CH, so it cannot supply Φ A for every SA A. spectral_theoremB gives a BorelPVM
for every SA A on nontrivial H (exactly ¬Subsingleton's regime), but no Borel-grade Stone forward exists.
Route with the new unit: (1) spectralUnitaryGroupB E t := offDiagOpB E (exp(itλ)) — group law from offDiagOpB_mul,
unitarity from offDiagOpB_adjoint, strong continuity from norm_offDiagOpB_apply_sq + dominated convergence (all
exist, s907–s911); (2) generator = A: needs the Borel UNBOUNDED calculus at f = id and the identification
RepresentsBW T E ⇒ T = pvmUnbOperatorB E id (see F6) — this is the unit's real deliverable;
(3) right_inv needs "two strongly continuous unitary groups with equal generators are equal" — NOT FOUND in tree
(grep generator_inj/eq_of_generator/ext_of_generator in Semigroup/HilleYosida/Stones: nothing). Spectral-free proof
(d/dt U(t)V(−t)x = 0 on D) — separate brick. stones_theorem_reverse (l.2659) sorry-free gives Φ.symm SA.

## F6 (PROBED, pure kernel) bounded identification all-sets -> Borel is ~15 lines
probes/scout_ident_restrict.lean (1.4 s, #print axioms = propext, Classical.choice, Quot.sound):
  scalarPVMMeasureB_toBorelPVM : scalarPVMMeasureB E.toBorelPVM x = scalarPVMMeasure E x   (ext + _apply + rfl)
  offDiagIntegralB_toBorelPVM  : offDiagIntegralB E.toBorelPVM f x y = offDiagIntegral E f x y (unfold + simp)
  offDiagOpB_toBorelPVM        : pvmBorelOp E f = offDiagOpB E.toBorelPVM f   (eq_offDiagOpB_of_inner + inner_pvmBorelOp)
Not in tree (grep). Consequence: after the Borel port, pvmUnbOperator E f = pvmUnbOperatorB E.toBorelPVM f is
immediate (same domain predicate by scalar-measure equality, same truncation sequence by offDiagOpB_toBorelPVM),
so every all-sets unbounded theorem becomes a restriction corollary of the Borel one. Direction matters:
Borel -> all-sets transfers; all-sets -> Borel does NOT (no map back). Build at Borel grade, derive all-sets.

## F7 (established) the `_borel` Stone twins' RepresentsBorel binder is DECORATIVE
StonesTheorem.lean:2114-2135 spectralGenerator_extends_borel: hE is used only to build `_hxE` (underscore, unused).
spectralGenerator_restriction_borel / stones_theorem_forward_borel[_unconditional] get hE only via extends_borel.
The real work runs through E.represents (PVMRepresentsC, CLAMP calculus: stone_quotient_tendsto l.1829-1843) and
integralBoundedContinuous (spectralUnitaryOp l.772). So "Stone forward over the Borel-grade tie" is really over the
clamp tie; the pvmUnbOperator tie does nothing. No theorem identifies clampedIntegralUnbounded E with
pvmUnbOperator E idℂ (grep: none). THREE spellings of "∫λ dE" at all-sets grade (clamp, pvmUnbOperator, and via
RepresentsBW's offDiagIntegralB first moment at Borel) with no bridges — the identification risk the briefing named.

## F8 (established) other spectral-adjacent axioms — NOT this unit
- mathlib_debt_spectralMeasure_vanishes_off_spectrum (Targets/ItFromBitBridge.lean:467): E : SpectralMeasure (ALL-SETS,
  clamp tie), ∀ S ⊆ Ioo a b (arbitrary, non-measurable too). Carriers: axiom + bit_implies_it_unconditional.
  Arbitrary-S is harmless (E(S)=E(S)E(Ioo a b) by proj_inter), so it reduces to the Borel set Ioo a b; the real
  gap is an energy identity ‖(T−λ₀)x‖² = ∫(λ−λ₀)²dμ_x under the CLAMP tie (needs clamp≡pvmUnbOperator bridge).
  A Borel twin over SpectralMeasureB is provable from RepresentsBW (first + second moment) + resolvent bound WITHOUT
  the unbounded calculus. Migrating bit_implies_it_unconditional = statement change = gated.
- transferMatrix_spectral_square_root_exists (TransferMatrix.lean:549): bounded/compact positive; Mathlib CFC sqrt or
  offDiagOpB(sqrt)+offDiagOpB_mul; unbounded unit irrelevant. Carrier: transferMatrix_positive_unconditional.
- freeScalarField_{energyMomentumOp,momentum_selfAdjoint,jointSpectralMeasure,spectralCondition,translations_generated}
  (ScalarField.lean 834-1153): OPAQUE DATA axioms (the operator is not constructed); already Borel grade (s797
  retyped jointSpectralMeasure to JointSpectralMeasureB). Unbounded calculus cannot discharge data axioms; joint
  (commuting-family) spectral theorem is separate. translations_generated would follow from a Borel Stone forward
  ONLY if P_μ were constructed. Carriers ~9-14 each (OS_reconstruction_unconditional, freeScalarField_isWightman, ...).
- OSHamiltonian_axiom (ReflectionPositivity.lean:548): data marker, no spectral content. berry_keating (RH): out.
- transferMatrix_contraction_axiom (MassGapFromLattice.lean:1030): bounded norm ≤ 1, not spectral calculus.
- Refuted/retired (never rebuild): constructSpectralPVM_domain_scalarMeasure_axiom (integer-grid domain),
  weighted_stepFun_L2_convergence, integralBounded_indicatorBdd_tendsto_axiom. => the new domain must be the
  integrability predicate, and convergence must be truncation-Cauchy via the isometry, never stepApprox-L².

## F9 scoping verdict
Unit = Borel port of SpectralMeasure.lean §U4 (≈3890-4234) over offDiagOpB/scalarPVMMeasureB (all bounded
prerequisites exist s907-s911), PLUS the identification theorem that makes it load-bearing:
  RepresentsBW T hsa E → (T.domain = pvmUnbDomainB E idℂ ∧ ∀ x∈D, T x = pvmUnbOpB E idℂ x)
(domain: RepresentsB clause 1 with ‖(t:ℂ)‖² = t²; values: RepresentsBW clause 2 + dominated convergence with an
INTEGRABLE dominator — offDiagIntegralB_tendsto_of_dominated l.1345 needs a uniform bound, so one new lemma — + density).
With spectral_theoremB this gives a MODEL for every SA T on nontrivial H (all-sets RepresentsBorel has none).
Discharge target: stones_theorem_bijection_nontrivial_axiom (grade-neutral, 1 real carrier) — needs this unit +
Borel spectral unitary group (offDiagOpB exp; exists-level lemmas present) + group-uniqueness-from-generator (absent).
Does NOT discharge: spectralPVM_exists_axiom (all-sets, CH-false; proposal says delete), Nelson (premise symmetric only),
ScalarField data axioms. Truncation: use symTrunc (value truncation) as the all-sets line did, or λ-window — either works
with the isometry; symTrunc makes the bounded-symbol consistency (eventually constant) free.
