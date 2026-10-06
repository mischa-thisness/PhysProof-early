
######## GROUP fock-fermion-dual

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.fermionDualMapExt (private, data) (PhysProof/Physics/QFT/FreeField/FockSpace.lean:1734)
SUMMARY: The map is now constructed. The model is FermionDualSweep.fermionDualMapExt' := fun x => ofConj (exteriorPower.alternatingMapLinearEquiv (fermionDualAlt h n) x). The target is ConjTarget W, which is W with Module.compHom W (starRingEnd ℂ). A conjugate-linear map into W is the same thing as a ℂ-linear map into ConjTarget W, and g ↦ ιMulti (innerₛₗ ℂ ∘ g) is a ℂ-AlternatingMap into ConjTarget W. So Mathlib's ordinary linear universal property is enough. No semilinear universal property is needed, and it takes about 60 LOC, against the ~700 LOC the ledger plans. A uniqueness theorem (eq_fermionDualMapExt'_of_spec) shows that any F with the three characterising properties equals the construction. In live form (fermionDualMapExt_eq_construction), the axiom constant equals the construction pointwise, so the quartet is neither degenerate nor underdetermined.
PROBE: META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualTieOriginal.lean compiles=True
AXIOMS: fermionDualMapExt': [propext, Classical.choice, Quot.sound]; eq_fermionDualMapExt'_of_spec: [propext, Classical.choice, Quot.sound]; live-form fermionDualMapExt_eq_construction: kernel three + fermionDualMapExt, _add, _smul, _ιMulti (as expected)
EXACT: A run_cmd meta check compares the elaborated type of the private axiom (loaded via open private ... from PhysProof.Physics.QFT.FreeField.FockSpace) with the type of fermionDualMapExt'. Result: structurally equal (==), level params [u] on both. Negative controls (mismatched pair, unsubstituted type) are correctly rejected.
RETIRE: One hunk in FockSpace.lean (-26/+63 lines at 1729): private FermionConjTarget with 2 private instances, fermionDualAlt, def fermionDualMapExt, and three private theorems with the same names. Ready-made patch at META/s919-scope/axiom-sweep/fock-fermion-dual/retire-fermionDualMapExt.patch (git apply --check passes; not applied). No edits to any consumer. Verified on a full drop-in copy (FockSpaceRetired.lean): exit 0, 0 errors, warning multiset identical to the pristine copy's, and FermiFockSpace / car / pauli_exclusion become kernel-pure [propext, Classical.choice, Quot.sound]. Follow-ups: drop the two ledger entries at MathLibDebt.lean:1015-1041 (mathlibDebtCount -2); fix stale prose at FockSpace.lean 59-64, 122-127, 1606-1608 and the 1679-1726 'Mathlib gap' docstring; fix the AxiomCarrier
CARRIERS: Private, so every consumer is in FockSpace.lean: fermionExteriorInner 1760, fermionExteriorInner_ιMulti 1779, fermionDualMapExt_zero 1818, fermion_pairingDual_conj 1841, fermionExteriorInner_add/smul_left/right 1936-1970, _sum_left/right 1982/1997, fermionSectorCore 2250. Transitively it carries the whole fermionic tower: FermiFockSpace, its instances, creation, annihilation, car, vacuum, pauli_exclusion (74 carriers in the s803 census). Measured on the pristine copy: FermiFockSpace.car, .pauli_exclusion and FermiFockSpace depend on the kernel three plus exactly this quartet.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.fermionDualMapExt_ιMulti (private) (PhysProof/Physics/QFT/FreeField/FockSpace.lean:1740)
SUMMARY: Satisfied by the construction. fermionDualMapExt'_ιMulti is proved via alternatingMapLinearEquiv_apply_ιMulti plus rfl. The statement is verbatim, with the axiom constant replaced by the definition. In the drop-in copy it is a private theorem with the original name and statement, and every consumer compiles unchanged. It is not provable as stated while the constant is an opaque axiom, but it becomes a theorem once the data axiom is a def.
PROBE: META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualTieOriginal.lean compiles=True
AXIOMS: fermionDualMapExt'_ιMulti: [propext, Classical.choice, Quot.sound]
EXACT: The meta check takes the axiom's elaborated type, replaces the constant fermionDualMapExt by fermionDualMapExt', and compares it with the theorem's elaborated type: == (structural). A control comparing it against the _add theorem gives == false and defeq false. A hand-written copy of the statement is also checked against @fermionDualMapExt_ιMulti and against @fermionDualMapExt'_ιMulti.
RETIRE: Part of the same patch: a 2-line proof, no consumer edits.
CARRIERS: Used directly by fermionExteriorInner_ιMulti (1779) and fermion_pairingDual_conj (1841). Ledger status: L4 'Unclassified' in .axiom-stratification.json; it is one of the two fermionDualMapExt* YM release-audit blockers STRATEGY.md cites for s911 (that citation was not re-run here).

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.fermionDualMapExt_add (private) (PhysProof/Physics/QFT/FreeField/FockSpace.lean:1746)
SUMMARY: Satisfied by the construction. fermionDualMapExt'_add is map_add of the ℂ-linear map into ConjTarget (same additive group), then rfl. The statement is verbatim with the constant replaced.
PROBE: META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualTieOriginal.lean compiles=True
AXIOMS: fermionDualMapExt'_add: [propext, Classical.choice, Quot.sound]
EXACT: Substituted axiom type == theorem type (structural), checked by run_cmd. Also re-proved under the original name in the drop-in copy FockSpaceRetired.lean, which compiles.
RETIRE: Part of the same patch; remove the ledger entry at MathLibDebt.lean:1015.
CARRIERS: Used by fermionDualMapExt_zero, fermion_pairingDual_conj, fermionExteriorInner_add_right and fermionSectorCore. Ledgered L2 in mathlibDebtItems (MathLibDebt.lean:1015).

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.fermionDualMapExt_smul (private) (PhysProof/Physics/QFT/FreeField/FockSpace.lean:1752)
SUMMARY: Satisfied by the construction. fermionDualMapExt'_smul is map_smul into ConjTarget, where c • y is by definition (starRingEnd ℂ c) • y in the underlying module, then rfl. This confirms the s803 audit: the conjugating form of _smul is the right one and is consistent with _ιMulti.
PROBE: META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualTieOriginal.lean compiles=True
AXIOMS: fermionDualMapExt'_smul: [propext, Classical.choice, Quot.sound]
EXACT: Substituted axiom type == theorem type (structural), checked by run_cmd. Also re-proved under the original name in the drop-in copy, which compiles.
RETIRE: Part of the same patch; remove the ledger entry at MathLibDebt.lean:1016.
CARRIERS: Used by fermion_pairingDual_conj (smul cases), fermionExteriorInner_smul_right and fermionSectorCore. Ledgered L2 in mathlibDebtItems (MathLibDebt.lean:1016).

EXTRA: The quartet can be retired completely, and the work is already done and checked in META. I modified no tracked file (git status on PhysProof/ is clean) and did not run lake build or make.

Files, all under META/s919-scope/axiom-sweep/fock-fermion-dual/:
- FermionDualConstruct.lean: the construction on its own, with Mathlib-only imports (compiled in 2.4 s).
- FermionDualTieOriginal.lean: imports FockSpace, opens the private axioms and checks the exact statements by meta-level substitution, with negative controls.
- FockSpaceRetired.lean: a full drop-in copy of FockSpace.lean with the quartet replaced (compiled in 34 s, exit 0).
- FockSpacePristineCopy.lean: an unchanged copy used as the baseline.
- retire-fermionDualMapExt.patch: the change against the real file.
- fockretired.out and fockpristine.out: compile logs.
- NOTES.md: summary.

The two full copies are verbatim 7.9k-line copies of a library file. They include the private axiom bosonGramPerm_cons_laplace, and the pristine copy also includes the quartet. Delete them before committing META if any scanner walks META/**/*.lean; scripts I checked use LEAN_DIR=PhysProof/.

Effect of retirement:
- FermiFockSpace, FermiFockSpace.car and FermiFockSpace.pauli_exclusion go from 'kernel three + 4 quartet axioms' to exactly [propext, Classical.choice, Quot.sound]. Both sides were measured on same-option copies.
- The only axiom left in FockSpace.lean is bosonGramPerm_cons_laplace (line 784).
- The two L4-unclassified YM release-audit blockers (data axiom and _ιMulti) should disappear. STRATEGY.md cites them for s911; I did not re-run release-audit.

Stale prose found:
- FockSpace.lean:1606-1608 says the map 'is sorry'd'; it was axiomatized.
- The 1679-1726 docstring and the MathLibDebt.lean:1019-1041 ledger plan claim a semilinear AlternatingMap universal property or 600-800 LOC is needed. The conjugate-module trick (Module.compHom with starRingEnd on a type synonym) needs neither. The same trick probably applies to any other place in the repo that axiomatizes a conjugate-linear lift through a linear-only universal property; I did not survey for those.

######## GROUP fock-boson-laplace

=== PROVABLE_AS_STATED :: PhysProof.bosonGramPerm_cons_laplace (private) (PhysProof/Physics/QFT/FreeField/FockSpace.lean:784)
SUMMARY: The axiom is true, standard and cheap, and it is not degenerate. It is the first-row Laplace expansion of the Gram permanent. bosonGramPerm (FockSpace.lean:467) is a genuine permanent, defined as the sum over sigma of the product over i of <f i, g (sigma i)>. No structure fields or Prop fields are involved, so no pathological model applies, and the conclusion mentions f, g and k as it should. The pinned Mathlib has Matrix.permanent but no Laplace lemma for it. The proof adapts Matrix.det_succ_column_zero without the sign. It uses Finset.univ_perm_fin_succ (decomposeFin), Fin.prod_univ_succ and decomposeFin_symm_apply_zero/succ, then splits on the column j. For j = 0, swap 0 0 = 1 and succAbove 0 = succ. For j = j'.succ, Fin.succAbove_cycleRange rewrites the column, and Equiv.sum_comp (mulLeft (cycleRange j')) reindexes the sum. Both the generic lemma (any CommSemiring) and the specialisation compiled on the first attempt.
PROBE: META/s919-scope/axiom-sweep/fock-boson-laplace/BosonLaplace.lean compiles=True
AXIOMS: 'S919FockBosonLaplace.permSum_laplace_row_zero' depends on axioms: [propext, Classical.choice, Quot.sound]; 'PhysProof.bosonGramPerm_cons_laplace_s919' depends on axioms: [propext, Classical.choice, Quot.sound]; '_private...BosonLaplaceDropIn.0.PhysProof.bosonGramPerm_cons_laplace_dropin' depends on axioms: [propext, Classical.choice, Quot.sound]. Positive control: a theorem using the axiom prints [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace].
EXACT: Inside 'open private bosonGramPerm bosonGramPerm_cons_laplace from PhysProof.Physics.QFT.FreeField.FockSpace' (namespace PhysProof), both directions compile. The first is 'example : type_of% @bosonGramPerm_cons_laplace := @bosonGramPerm_cons_laplace_s919'; the second is the converse, 'example : type_of% @bosonGramPerm_cons_laplace_s919 := @bosonGramPerm_cons_laplace'. #check shows identical elaborated types. In the control file BosonLaplaceControls.lean, a mutant with k j replaced by k 0 is rejected with a type mismatch, so the check is load-bearing. The same two-way check passes for the drop-
RETIRE: About 30 lines, no new imports. Replace 'private axiom' at FockSpace.lean:784-788 with the two private theorems in BosonLaplaceDropIn.lean (permSum_cons_laplace_s919 and the bosonGramPerm proof). The definition at line 467 comes before the axiom, and consumers call it with explicit arguments, so no call sites change. Prose to update:
- the 'Mathlib debt axiom (session 235)' docstring at 757-783;
- the module trust-list docs at lines 62 and 126;
- FockSpace mentions at 2823, 3032, 3281, 3358, 5405 and 6358;
- PhysProof/Axioms/MathLibDebt.lean:912;
- the .sorry-db record.
CARRIERS: Consumers that are confirmed by the kernel or by grep: '_private.PhysProof.Physics.QFT.FreeField.ScalarField.0.PhysProof.freeScalarField_fieldMap_map_smul_axiom' depends on [propext, Classical.choice, Quot.sound, PhysProof.bosonGramPerm_cons_laplace] (control C3). This axiom is its only non-kernel dependency, so retiring it makes that theorem pure-kernel. Uses by name in FockSpace.lean are at lines 3210, 3368, 3642 and 3711 (the BosonNParticleSpace inner-product / adjointness chain).

EXTRA: All probes compiled with probe.sh. BosonLaplace.lean and BosonLaplaceDropIn.lean exit 0. BosonLaplaceControls.lean exits 1 by design: its only error is the expected mutant rejection, C1. NOTES.md is at META/s919-scope/axiom-sweep/fock-boson-laplace/NOTES.md. The docstring at FockSpace.lean:779 says the axiom becomes a one-liner 'when Mathlib gains Matrix.permanent with a Matrix.permanent_succAbove_row expansion'. Mathlib now has Matrix.permanent (Mathlib/LinearAlgebra/Matrix/Permanent.lean) but still no Laplace expansion for it, so the in-house generic lemma permSum_laplace_row_zero, which holds over any CommSemiring, is the needed brick. It would be a natural Mathlib contribution, as Matrix.permanent_succ_column_zero after a transpose. Outside this group's scope and not analysed: FockSpace.lean also carries the private axiom family fermionDualMapExt, fermionDualMapExt_ιMulti, fermionDualMapExt_add and fermionDualMapExt_smul (lines 1734-1752). This family declares a fresh map plus its properties, and it is a candidate for a CONSISTENT_BY_CONSTRUCTION check against an exterior-algebra lift. No tracked file was modified; nothing was committed or built.

--- VERIFY PhysProof.bosonGramPerm_cons_laplace (private), PhysProof/Physics/QFT/FreeField/FockSpace.lean:784 confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim. The verdict PROVABLE_AS_STATED holds, and the statement is not degenerate. The probes are in META/s919-scope/axiom-sweep/fock-boson-laplace-verify/.

(1) Recompile. I copied the scout probe verbatim to BosonLaplaceRecheck.lean and ran it with probe.sh: EXIT 0. #print axioms gives the kernel three for both the generic lemma and bosonGramPerm_cons_laplace_s919. Both type_of% directions pass.

(2) Stale olean ruled out. FockSpace.olean (2026-10-05) is newer than the unmodified source (2026-09-17). The resolved private constant is an axiomInfo with level params [u], from module PhysProof.Physics.QFT.FreeField.FockSpace. Its declaration range starts at line 752, the start of the docstring; the axiom keyword is at 784.

(3) open private makes no alias. The Batteries `open private` only pushes OpenDecl.explicit for the original private names and creates no alias definitions, so the checks compare against the real constants.

(4) Independent check, BosonLaplaceIndependent.lean (EXIT 0).
- V1: a verbatim copy of lines 784-788 is checked against the axiom.
- V2: the generic unsigned Laplace expansion is proved independently by a different route (Fintype.sum_equiv decomposeFin.symm + Fintype.sum_prod_type + congr, then succAbove_cycleRange / mulLeft reindexing).
- V3: the exact statement is proved without the axiom. type_of% passes in both directions, also at a fresh universe v.
- V4: a meta check finds the stored types alpha-equal (Expr ==) and the level params equal ([u]). collectAxioms on the theorem gives [propext, Classical.choice, Quot.sound], with no sorryAx and no target axiom. As a control, the closure of the axiom itself does list the private axiom.
- V5: an n=1, h=ℂ instance goes through the theorem.

(5) Mutation controls, BosonLaplaceMutants.lean (expected EXIT 1). There are exactly two errors, at the mutants: M1 uses k i.succ instead of k (j.succAbove i), and M2 swaps the inner-product arguments. The structural check prints true for the faithful copy and false for both mutants, so the exact-statement checks are load-bearing.

(6) No degeneracy. bosonGramPerm (line 467) is a genuine Gram permanent. There are no hypotheses beyond typeclasses and no Prop or structure fields. The conclusion is the real first-row Laplace identity.

(7) No sorry, admit, native_decide or decide appears in any proof.

The only error I hit was in my own V0 meta block (a missing Bool ascription); I fixed it and the file recompiled cleanly.

Details are in META/s919-scope/axiom-sweep/fock-boson-laplace-verify/NOTES.md.

######## GROUP lattice-transfer

=== DEGENERATE_TRUE :: PhysProof.Constructive.transferMatrix_spectral_square_root_exists (PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:549)
SUMMARY: The axiom is provable as stated, with no spectral theory. It asks only for a bare function A : SpatialLatticeHilbert → SpatialLatticeHilbert with T ψ = A (A ψ). T is a Bochner integral that gives 0 on non-integrable inputs. It is always ℂ-homogeneous, T (c • ψ) = c • T ψ, because integral_const_mul needs no integrability. This holds for every μ (infinite and non-sigma-finite included) and every temporalAction. The probe proves a general theorem (homogeneous_has_sqrt): every ℂ-homogeneous self-map f of a ℂ-module has a functional square root. Proof sketch: (1) Take the components of the functional graph on V\{0}, with an edge x -- f x whenever f x ≠ 0. (2) The free ℂˣ-action permutes these components. (3) Each component's stabiliser is countable, since it injects into ℕ×ℕ through d·f^[j]x = f^[k]x with f^[j]x ≠ 0. (4) So each ℂˣ-orbit of components is uncountable and has a fixed-point-free involution, because #(S⊕S) = #S. (5) Pair each component C with c·C and interleave: g x = c•x on C, g y = f(c⁻¹•y) on c·C, g 0 = 0. The axiom's hypotheses 0<β, 1≤L and 2≤d are unnecessary (transferMatrixSquareRootProperty_always). The statement does not express what the name and docstring claim: a positive, self-adjoint, linear T^{1/2} from Mercer and the spectral theorem. The s336 'Stage 3' remark (odd chains block functional square roots) misses that homogeneity makes every component type occur continuum-many times.
PROBE: META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean compiles=True
AXIOMS: 'S919LatticeTransfer.homogeneous_has_sqrt' depends on axioms: [propext, Classical.choice, Quot.sound]; 'S919LatticeTransfer.transferMatrixSquareRootProperty_always' depends on axioms: [propext, Classical.choice, Quot.sound]; 'S919LatticeTransfer.transferMatrix_spectral_square_root_exists_proved' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: theorem transferMatrix_spectral_square_root_exists_proved.{u} : type_of% @PhysProof.Constructive.transferMatrix_spectral_square_root_exists.{u} := by intro d G _ _ _ _ L β _ _ _ μ S; exact transferMatrixSquareRootProperty_always d G L β μ S -- compiles (exit 0, no sorry).
RETIRE: Low as stated: port the ~330-line probe (general lemma plus 10-line homogeneity of transferMatrix) and replace the axiom with a theorem. Recommended instead: relabel the Property honestly, or strengthen it to require a linear, positive, self-adjoint A on the L² completion. That stronger statement is the real Reed-Simon VI.14/VI.22 + Mercer content and needs the Hilbert-Schmidt/CFC build, a large in-house item.
CARRIERS: Direct consumer: transferMatrix_positive_unconditional (TransferMatrix.lean:749, nontrivial branch :825). Its statement is the same bare-function existential, so retiring the axiom with this proof would make it axiom-free but would still leave it degenerate. The axiom is also listed in PhysProof/Axioms/MathLibDebt.lean:374 and cited in prose in LatticeLimit.lean:171/212 and HaagKastler.lean:674. TransferMatrixKernelAudit takes the Property only as a hypothesis.

=== UNDETERMINED :: PhysProof.transferMatrix_contraction_axiom (private) (PhysProof/Targets/MassGapFromLattice.lean:1030)
SUMMARY: Decided as INDEPENDENT of Lean's axioms: neither provable nor refutable. UNDETERMINED is the closest available label. The statement uses MeasureTheory.Measure.haar, defined as haarMeasure (Classical.arbitrary (PositiveCompacts G)). That measure gives mass 1 to an arbitrary choice-selected positive compact, not to G, and haar univ ≥ 1 always. Kernel-checked exact characterisation (kernel three only): the axiom's statement ⟺ ∀ G with the instance stack, Measure.haar (univ : Set G) = 1. Forward direction: take N=1, β=1, trace≡1, n=1 (temporal action 0, kernel 1) and ψ≡1. Then T1 = haar(univ)·haar(univ)^3 as a constant, so ‖T1‖≤‖1‖ forces haar univ ≤ 1. Converse (contraction_of_probability, ~60 lines): the temporal action is ≥ 0 under trace ≤ n, including n=0 where 1/(0:ℝ)=0, so the kernel norm is ≤ 1 and |Tψ(U)| ≤ ∫|ψ| ≤ ‖ψ‖₂. With a probability measure this gives ‖Tψ‖₂ ≤ ‖ψ‖₂. So the axiom amounts to a claim about which element Classical.choice returns. SU(2) satisfies the instance stack mathematically, and its PositiveCompacts contains both ⊤ and small closed balls. A model whose choice picks ⊤ satisfies the axiom; a model whose choice picks a ball for SU(2) refutes it. The s234/s239 note 'provable by Cauchy-Schwarz on normalised Haar' is right only once the missing normalisation is added. The spatialHaarMeasure docstring's 'probability measure' is false as stated.
PROBE: META/s919-scope/axiom-sweep/lattice-transfer/ContractionNormalisation.lean compiles=True
AXIOMS: 'S919ContractionNorm.contraction_of_probability' depends on axioms: [propext, Classical.choice, Quot.sound]; 'PhysProof.transferMatrix_contraction_statement_iff_probability_haar' depends on axioms: [propext, Classical.choice, Quot.sound]; 'S919ContractionNorm.haar_univ_le_one_of_contraction' depends on axioms: [propext, Classical.choice, Quot.sound]; 'PhysProof.transferMatrix_contraction_statement_forces_probability_haar' depends on axioms: [propext, Classical.choice, Quot.sound]; 'PhysProof.contraction_copy_is_axiom' depends on axioms: [propext, Classical.choice, Quot.sound, transferMatrix_co
EXACT: Hypothesis form: theorem transferMatrix_contraction_statement_forces_probability_haar (hstmt : ∀ {G : Type u} [TopologicalSpace G] [Group G] [IsTopologicalGroup G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G] [SecondCountableTopology G] {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ) (htrace : Continuous trace) (_htrace_bound : ∀ g, trace g ≤ (n : ℝ)) (_hβ : 0 < β) (ψ : TimesliceHilbert G N), ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖) (G) [...] : Measure.haar (univ : Set G) = 1. The verbatim copy is checked against the original by contraction_copy_is_axiom := 
RETIRE: Low, about 60-100 lines. Build spatialHaarMeasure and the two Measure.pi inside transferMatrixFun from haarMeasure ⊤, the normalisation WilsonConfiguration.lean already uses (suHaar = haarMeasure ⊤). Alternatively, add an [IsProbabilityMeasure (Measure.haar : Measure G)] hypothesis. Then port S919ContractionNorm.contraction_of_probability and the axiom becomes a theorem. Without the normalisation change, it cannot be retired honestly.
CARRIERS: The only consumer is the public wrapper transferMatrix_contraction (MassGapFromLattice.lean:1041). It feeds transferMatrix_bounded (:1070s) and transferMatrix_eigenvalue_le_one (:1110), and is cited in YangMillsMassGap.lean:722 and listed in Axioms/MathLibDebt.lean:756. With the live axiom, every consumer silently inherits 'Measure.haar is a probability measure on every compact simple Lie group', a claim about Classical.choice.

EXTRA: 1) The general lemma homogeneous_has_sqrt in TransferSqrtProvable.lean is reusable. Any axiom elsewhere that asks for a bare-function square root, or a similar functional factorisation, of a ℂ-homogeneous map (an integral operator, a scalar-commuting map) is provable for the same reason and needs no spectral theory. Worth sweeping for siblings of TransferMatrixSquareRootProperty. 2) transferMatrix_positive_unconditional (TransferMatrix.lean:749) is classified 'genuine', but its conclusion is the same degenerate bare-function existential. Retiring the axiom with my proof would make it axiom-free without giving it OS-positivity content. It should be relabelled or restated (linear/positive A), not celebrated. 3) In MassGapFromLattice.lean, the docstrings of spatialHaarMeasure (:136-140) and transferMatrix_bounded / transferMatrix_eigenvalue_le_one ('Haar measure on the compact group has total mass 1') are false as stated: Measure.haar is normalised at Classical.arbitrary, and haar univ ≥ 1 with equality not provable. The repo's correct pattern is WilsonConfiguration.lean (haarMeasure ⊤ with normalisation kernel-checked). Among files containing axioms, only MassGapFromLattice.lean mentions Measure.haar. Any other MassGapFromLattice axiom whose content needs total mass 1 likely has the same independence defect and should be checked by its owning group. 4) A side check in this probe: the axiom's temporal-action non-negativity also holds at n = 0, because Lean's 1/(0:ℝ) = 0 makes each plaquette term equal 1. The contraction therefore needs no n ≥ 1 hypothesis once the measure is normalised. Notes: META/s919-scope/axiom-sweep/lattice-transfer/NOTES.md.

--- VERIFY PhysProof.Constructive.transferMatrix_spectral_square_root_exists (PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:549) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim. Verdict DEGENERATE_TRUE is confirmed.

What I ran:
- Copied the scout probe verbatim to META/s919-scope/axiom-sweep/lattice-transfer-verify/TransferSqrtRecheck.lean and added my own checks.
- Compiled it with probe.sh: exit 0, no errors or warnings. Output is in TransferSqrtRecheck.out.
- The file contains no sorry, admit, native_decide, axiom, unsafe, implemented_by or debug options.
- TransferMatrix.lean is unchanged from HEAD, and its olean is newer than the source, so the probes see the current statement.

Exact-statement checks, all compiled:
- The axiom's elaborated type has 4 instance binders: Group, TopologicalSpace, CompactSpace, MeasurableSpace. There is no IsTopologicalGroup binder, which matches the scout's intro pattern.
- `type_of%` checks both ways: the scout theorem inhabits the axiom's type, and the axiom inhabits the scout theorem's type.
- A hand-written verbatim copy with TransferMatrixSquareRootProperty unfolded to `∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G, ∀ ψ, transferMatrix G d L β μ temporalAction ψ = A (A ψ)` (`verbatim_unfolded_proved`) is proved without the axiom and checked against it both ways.
- Universe instances .{0} and .{1} both check.
- The property also holds at d=0, L=0, β=-1, so the side conditions do no work.

Control: a mutant (MutantSqrtBroken.lean) changes one rewrite (`mul_inv_cancel` to `inv_mul_cancel`) in homogeneous_has_sqrt. It fails with a rewrite error and its closure gains sorryAx. So the clean result is not an artefact of the probe setup.

Why the statement is degenerate: the conclusion asks only for a bare function A on raw functions `(Fin N → G) → ℂ`. It asks for no linearity, positivity, self-adjointness or L² structure, which is what the name ("spectral") and the docstring (spectral theorem, Mercer, functional calculus) promise. T is ℂ-homogeneous for every μ, because `integral_const_mul` needs no integrability or sigma-finiteness. Every ℂ-homogeneous self-map has a functional square root. The s336 Stage-0 note already called the claim "weaker than the operator-level spectral sqrt". Its Stage-3 obstruction (odd chains) does not survive homogeneity: the nilpotent `[[0,1],[0,0]]` has no linear square root but does have a functional one.

Minor wording problems in the scout summary, none of which change the verdict:
- ℂˣ acts freely on nonzero vectors, not on components; component stabilisers are countable, not trivial.
- The probe proves each orbit of components is infinite, not uncountable. Infinite is all the `#(S⊕S)=#S` pairing step needs.

Consumer: transferMatrix_positive_unconditional (TransferMatrix.lean:825) uses the axiom. The honest fix is to strengthen the property to require a linear, positive, self-adjoint A on L², not to swap in the ~330-line proof.

Notes are in META/s919-scope/axiom-sweep/lattice-transfer-verify/NOTES.md.

######## GROUP analysis-debt

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Axioms.ArisesFromOrthogonalizingEvolution (PhysProof/Axioms/MathLibDebt.lean:1767)
SUMMARY: This axiom declares a new opaque predicate of type ℝ → ℝ → Prop, so any predicate is a model of it on its own. Its only use is the `arises` field of OrthogonalizingEvolution (MathLibDebt.lean:1829). Nothing produces it anywhere. So every consumer quantifies over a type nobody can construct. The consumers are: margolus_levitin_action_lower_bound, orthogonalizingEvolution_action_pos and _threshold (MargolusLevitin.lean), wheeler_finite_energy_bounds_orthogonalization_time and wheeler_orthogonalization_time_pos (Wheeler/Thermodynamics.lean), and the hypothesis-form chain in Validation/QuantumSpeedLimitDatumTest.lean. Docstring defect: it says 'any model can read it as fun _ _ => True'. Together with the ML axiom that reading is inconsistent; ml_fails_true_reading shows this via the s801 tripwire. The models that work for both axioms together are the threshold reading `fun E τ => c ≤ E*τ` and the False reading.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/MargolusLevitinModels.lean compiles=True
AXIOMS: ml_holds_threshold_reading, ml_holds_false_reading, ml_fails_true_reading, ml_mono: [propext, Classical.choice, Quot.sound]; live_axiom_iff: kernel 3 + ArisesFromOrthogonalizingEvolution (the statement mentions it)
EXACT: example : type_of% @ArisesFromOrthogonalizingEvolution = (ℝ → ℝ → Prop) := rfl ; live_axiom_iff proves the live ML statement ↔ MLFor ArisesFromOrthogonalizingEvolution, where OE P is the structure with the predicate made a parameter
RETIRE: 0 LOC to replace it with a def once Layer 1 can state 'mean energy above the ground state and orthogonalization time of a unitary evolution'. Until then it is debt by design.
CARRIERS: Carriers: OrthogonalizingEvolution and its .mk/.rec/.casesOn; no producer anywhere.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom (PhysProof/Axioms/MathLibDebt.lean:1860)
SUMMARY: It is consistent in Lean because the predicate is opaque: the threshold reading and the False reading are both models. It is not provable without the axiom, because under the True reading it is refuted. BUT it is FALSE under its documented reading. The constant is rounded UP past the true floor: piHbarHalfJouleSeconds = 1.6566e-34, while πℏ/2 = h/4 = 1.6565175375e-34 J·s with the exact SI value h = 6.62607015e-34. Even the docstring's own inputs, ℏ≈1.0545 and π/2≈1.5708, give 1.65641. The ML bound is attained exactly by the two-level gate (ML 1998 §3, cited in the consumer docstring), so the axiom fails at every saturating evolution. Kernel-checked results: piHbarHalfSI_lt_constant, and ml_fails_if_saturating_pair_arises, which says any reading of the predicate that accepts one pair with E·τ = h/4 falsifies the statement. In live form, live_axiom_forbids_one_joule_gate proves ¬ ArisesFromOrthogonalizingEvolution 1 (h/4) from the axiom. This is not a Lean inconsistency today, but the axiom can never be retired once the predicate gets its real definition. Fix: truncate the constant DOWN (e.g. 16565/10000) or state it as h/4. QuantumSpeedLimitDatumTest.lean also calls the constant a 'truncation', which is wrong.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/MargolusLevitinModels.lean compiles=True
AXIOMS: piHbarHalfSI_lt_constant, ml_fails_if_saturating_pair_arises, ml_holds_*: [propext, Classical.choice, Quot.sound]; live_axiom_forbids_saturation and live_axiom_forbids_one_joule_gate: kernel 3 + ArisesFromOrthogonalizingEvolution + margolus_levitin_action_lower_bound_axiom
EXACT: example : type_of% @margolus_levitin_action_lower_bound_axiom = ∀ e : OrthogonalizingEvolution, e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds := rfl
RETIRE: First fix the constant (1 line). The genuine proof needs Layer-1 spectral calculus plus a real definition of the predicate, then roughly 100-200 LOC for ML's cos+sin estimate. The docstring's 50-80 LOC is optimistic.
CARRIERS: Carriers are the same as for the predicate. All downstream ML theorems quantify over the type nobody can construct.

=== PROVABLE_AS_STATED :: PhysProof.hermitian_eigenvalues₀_continuous (PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:187)
SUMMARY: `eigenvalues₀` is Mathlib's canonical antitone-sorted eigenvalue vector, and it depends only on the charpoly (eigenvalues_eq_eigenvalues_iff). So the statement is the genuine Weyl continuity fact, not a degenerate one. The probe proves it for every n, not just n ≤ 4, by the inertia argument over ℝ. Step 1: the span of eigenvectors with eigenvalue < t is t-negative, and any t-negative subspace meets the span of eigenvectors with eigenvalue ≥ t trivially. Step 2: this gives #{λᵢ(A)<t} ≤ #{λᵢ(B)<t+δ} whenever ⟪x,(B−A)x⟫ ≤ δ‖x‖². Step 3: moving to the antitone indexing gives |λₖ(B)−λₖ(A)| ≤ ‖toEuclideanCLM (B−A)‖. Step 4: continuity follows from LinearMap.continuous_of_finiteDimensional.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/EigenvalueContinuity.lean compiles=True
AXIOMS: S919EigCont.hermitian_eigenvalues₀_continuous_proved: [propext, Classical.choice, Quot.sound]; s919_hermitian_eigenvalues₀_continuous_exact: [propext, Classical.choice, Quot.sound]
EXACT: theorem s919_hermitian_eigenvalues₀_continuous_exact : type_of% @PhysProof.hermitian_eigenvalues₀_continuous := @S919EigCont.hermitian_eigenvalues₀_continuous_proved (also as an example)
RETIRE: About 300 LOC (the probe file). It is mostly a real-scalar restatement of the inertia lemmas already in Analysis/Hermitian/CauchyInterlacing.lean, which works over ℂ.
CARRIERS: Consumer: spectralGapMatrix_continuous_unconditional (the n ≥ 5 fallback) and from there neural_extends_bf_gap_detection_unconditional. That theorem's closure today is kernel 3 + this axiom + the UAT axiom (checked in ConsumerClosure.lean).

=== PROVABLE_AS_STATED :: PhysProof.CybenkoLemma1.relu_discriminatory_axiom (PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:215)
SUMMARY: The repaired statement (compact support for both Jordan parts) is true and not degenerate. Proof outline: the ramp differences relu(k(Lx−c)+1) − relu(k(Lx−c)) are bounded by 1 and converge to 1_{c≤Lx}. Each one is a difference of two reluRamps, which are integrable because P and N are finite and concentrated on the compact K. Dominated convergence then gives P{c≤Lx} = N{c≤Lx} for every continuous linear L and every c. Measure.ext_of_Ici gives P.map L = N.map L. charFunDual_eq_charFun_map_one together with Measure.ext_of_charFunDual gives P = N. Finally P ⟂ N forces P = N = 0, so μ = 0. No Wiener Tauberian argument is needed.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/ReluDiscriminatory.lean compiles=True
AXIOMS: S919Relu.relu_discriminatory_proved: [propext, Classical.choice, Quot.sound]; s919_relu_discriminatory_exact: [propext, Classical.choice, Quot.sound]
EXACT: theorem s919_relu_discriminatory_exact : type_of% @PhysProof.CybenkoLemma1.relu_discriminatory_axiom := fun {_n} K hK μ hKpos hKneg hμ => S919Relu.relu_discriminatory_proved K hK μ hKpos hKneg hμ
RETIRE: About 190 LOC (the probe).
CARRIERS: No live consumer found in this sweep. The docstring presents it as a stepping stone to the UAT axiom, which the ridge-cosine route proves independently.

=== PROVABLE_AS_STATED :: PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom (PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:694)
SUMMARY: This is the genuine one-hidden-layer ReLU UAT on a compact K ⊂ ℝⁿ (any n, K possibly empty), not a degenerate statement. The proof uses no Hahn–Banach, signed Riesz or measure theory. The span of ridge cosines x ↦ cos(w·x+c) on K is a subalgebra by the product-to-sum formula, and it separates points (take w = e_i/d, c = π/2 − y_i/d). Mathlib's Stone–Weierstrass then makes it dense. Each ridge cosine is approximated by the project's already-proved scalar UAT, universal_approximation_scalar_unconditional (kernel 3), composed with x ↦ w·x. Shallow nets are closed under +, scalar multiples, constants (Fin.addCases concatenation) and uniform limits.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/ShallowReluUAT.lean compiles=True
AXIOMS: S919UAT.multivariate_continuous_to_shallow_relu_uat_proved: [propext, Classical.choice, Quot.sound]; s919_multivariate_uat_exact: [propext, Classical.choice, Quot.sound]; PhysProof.universal_approximation_scalar_unconditional: [propext, Classical.choice, Quot.sound]
EXACT: theorem s919_multivariate_uat_exact : type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom := @S919UAT.multivariate_continuous_to_shallow_relu_uat_proved
RETIRE: About 270 LOC (the probe). The docstring's 1500-3000 LOC estimate assumed the Hahn–Banach/Riesz route.
CARRIERS: Consumers are coordPolynomialFunction_uniform_relu_approximable, universal_approximation_certified_unconditional (closure kernel 3 + this axiom) and neural_extends_bf_gap_detection_unconditional. Landing this proof and the eigenvalue proof makes both certified theorems kernel-pure.

=== UNDETERMINED :: PhysProof.cameron_martin_withDensity_axiom (private) (PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:823)
SUMMARY: This axiom is independent of Lean's foundations; its statement is missing a separability hypothesis. It quantifies over every complete real inner product space with the Borel σ-algebra and has no [SecondCountableTopology H]. Mathlib's own Measure.ext_of_charFun needs that hypothesis. Kernel-checked in hypothesis form, closure kernel 3: the axiom's statement implies that NO type with the discrete σ-algebra carries a diffuse probability measure, i.e. there is no real-valued-measurable cardinal (cm_statement_forbids_rvm). The countermodel is H = ℓ²(Option κ) with μ = ν.bind (a ↦ law of g·(δ_none+δ_some a), g ~ N(0,1)). Every ⟪w,·⟫ is N(0,(w none)²), so μ is a fully proved GaussianMeasure with mean 0 and covariance x ↦ x(none)δ_none. Every μ-sample satisfies ‖x‖² = 2⟪δ_none,x⟫², and the translate by Cδ_none almost never does, so the two sides of the axiom take values 1 and 0 on that closed set. The existence of such a measure is consistent relative to a measurable cardinal (Solovay), so the axiom is not provable in Lean and can never be retired as stated. It is also not refutable in Lean: assuming no RVM cardinal, Marczewski–Sikorski plus the separable theorem make it true. Fix: add [SecondCountableTopology H]. The only consumers are cameron_martin_withDensity and cameron_martin in the same file. The corrected statement is CONSISTENT_GENUINE (Bogachev, Gaussian Measures §2.4).
PROBE: META/s919-scope/axiom-sweep/analysis-debt/CameronMartinNonseparable.lean compiles=True
AXIOMS: S919CM.cm_statement_forbids_diffuse_discrete_measure: [propext, Classical.choice, Quot.sound]; S919CM.cm_statement_forbids_rvm: [propext, Classical.choice, Quot.sound]; S919CM.live_axiom_forbids_rvm: [propext, Classical.choice, Quot.sound, PhysProof.cameron_martin_withDensity_axiom✝]
EXACT: def CMStatement copies the statement verbatim at universe 0; `open private cameron_martin_withDensity_axiom from PhysProof.Analysis.FunctionalIntegral.GaussianMeasure` and then `example : CMStatement := fun μ k => cameron_martin_withDensity_axiom μ k` (also checked against the public wrapper cameron_martin_withDensity)
RETIRE: Retirement as stated is impossible (it implies ¬RVM). After adding separability, about 500-1000 LOC: the bivariate Gaussian law of (⟨ξ,·⟩,⟨k,·⟩) from the charFunction field, the tilted characteristic function, then Measure.ext_of_charFun.
CARRIERS: There are no consumers outside GaussianMeasure.lean, so adding [SecondCountableTopology H] to the axiom and its two theorems is a local change.

=== CONSISTENT_GENUINE :: PhysProof.minlos_extension_axiom (PhysProof/Analysis/Measure/Cylindrical.lean:425)
SUMMARY: Minlos's theorem (Minlos 1959; Gel'fand–Vilenkin IV Ch. IV §2 Thm 3). I read IsHilbertNuclear: countably many Hilbertian seminorms, WithSeminorms, and Hilbert–Schmidt embeddings between successive seminorms, which is the standard countably-Hilbert nuclear definition. I also read CylindricalMeasure (probability marginals for every finite family, consistent under every linear map), the cylinder σ-algebra on WeakDual, charFn and Extends. No missing field. Degenerate cases: the zero-seminorm (indiscrete) topology is allowed, but then WeakDual = {0}, continuity forces charFn ≡ 1 and δ₀ marginals, and ν = δ₀ works. Non-Hausdorff E reduces to E/⋂ker pₙ. The kernel spot-check shows PUnit satisfies the hypotheses and the conclusion holds there without the axiom. Per the docstring the hypotheses match the Douglas–Hoback `bochner` minlos_theorem; I could not check that offline.
PROBE: META/s919-scope/axiom-sweep/analysis-debt/MinlosDegenerate.lean compiles=True
AXIOMS: S919Minlos.punit_isHilbertNuclear: [propext, Classical.choice, Quot.sound]; S919Minlos.minlos_conclusion_punit: [propext, Classical.choice, Quot.sound]; PhysProof.minlos_extension_axiom: [propext, Classical.choice, PhysProof.minlos_extension_axiom, Quot.sound]
EXACT: #check @PhysProof.minlos_extension_axiom printed the elaborated type, and an example applies the axiom at E = PUnit with the proved IsHilbertNuclear instance. There is no copy-check, since no refutation or proof is claimed.
RETIRE: About 4k LOC per the docstring: Kolmogorov extension over projectiveFamilyContent (~0.6k), nuclear concentration (~1.8k), measurable projection (~1.1k), plus assembly.
CARRIERS: The definitional layer of Cylindrical.lean is kernel-pure, as its assert_pure_kernel guards state.

EXTRA: 1) Three of the seven axioms are provable as stated, each with closure exactly [propext, Classical.choice, Quot.sound]: hermitian_eigenvalues₀_continuous (EigenvalueContinuity.lean, ~300 LOC), multivariate_continuous_to_shallow_relu_uat_axiom (ShallowReluUAT.lean, ~270 LOC) and relu_discriminatory_axiom (ReluDiscriminatory.lean, ~190 LOC). ConsumerClosure.lean shows neural_extends_bf_gap_detection_unconditional currently depends on exactly {hermitian_eigenvalues₀_continuous, multivariate UAT axiom} plus kernel 3. Landing the first two probes makes it, and universal_approximation_certified_unconditional, kernel-pure. Three docstring cost estimates were too high: NeuralGapDetection says 500-1000 LOC, NeuralApproximation says the UAT needs signed Riesz + Hahn–Banach at 1500-3000 LOC, and CybenkoLemma1 says a Wiener Tauberian/Fourier route is needed.
2) A new numeric defect in MathLibDebt.lean:1837. piHbarHalfJouleSeconds = 1.6566e-34 is larger than the true πℏ/2 = h/4 = 1.6565175375e-34 (exact SI h). Because Margolus–Levitin is attained by the two-level gate, the ML axiom is false under its documented reading. This is kernel-checked: the axiom forbids ArisesFromOrthogonalizingEvolution 1 (h/4). The constant should be truncated down. QuantumSpeedLimitDatumTest.lean calls it a '5-digit truncation', which is wrong.
3) The ArisesFromOrthogonalizingEvolution docstring says the predicate 'can be read as True'. That is false jointly with the ML axiom.
4) cameron_martin_withDensity_axiom is missing [SecondCountableTopology H]. As stated it proves that no real-valued-measurable cardinal exists, which is kernel-checked in both hypothesis and live form. It is therefore unprovable in Lean (relative to a measurable cardinal) but not refutable. The fix is local to GaussianMeasure.lean.
5) The probe files are named EigenvalueContinuity, MargolusLevitinModels, CameronMartinNonseparable, ShallowReluUAT, ReluDiscriminatory, MinlosDegenerate and ConsumerClosure. None contains 'Probe'. Everything was written under META/s919-scope/axiom-sweep/analysis-debt/ only, and NOTES.md there has all verdicts plus a summary table. No tracked files were touched, and there were no builds or commits.

--- VERIFY PhysProof.hermitian_eigenvalues₀_continuous (PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:187) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the claim. The scout's verdict, PROVABLE_AS_STATED and not degenerate, holds.

What I ran:
- Copied the probe to META/s919-scope/axiom-sweep/analysis-debt-verify/EigenContVerify.lean, renaming its namespace to S919EigContV.
- Recompiled it with probe.sh: rc=0, no errors, no warnings, about 5 s. Output is in META/s919-scope/axiom-sweep/analysis-debt-verify/EigenContVerify.out.
- Grepped the file: no sorry, admit, native_decide, unsafe, implemented_by, extern or kernel-skip options. The only options are autoImplicit false and pp.explicit (used for the #check).

Exact-statement checks, all compiled:
1. The scout's `type_of% @PhysProof.hermitian_eigenvalues₀_continuous := @..._proved`, as both an example and a theorem.
2. My own verbatim copy of the source statement. `example : <verbatim> := @PhysProof.hermitian_eigenvalues₀_continuous` shows the copy is the axiom's proposition. `s919v_verbatim_copy_proved` proves the same copy without the axiom.
3. A pp.explicit #check of the axiom. Its topology is `instTopologicalSpaceSubtype` over `instTopologicalSpaceMatrix` over the standard real metric. An `rfl` example confirms this is the subspace topology of the Pi (entrywise) topology, not a discrete or indiscrete stand-in. There are no scoped matrix-norm instances in play.
4. `eigenvalues₀` is Mathlib's `(isSymmetric_toEuclideanLin_iff.mpr hA).eigenvalues finrank_euclideanSpace`, the genuine antitone-sorted eigenvalues. The proof uses Mathlib's `eigenvectorBasis`, `mulVec_eigenvectorBasis` and `eigenvalues₀_antitone`.

Non-degeneracy, checked:
- `s919v_eig_eq_trace`: for n = 1, eigenvalues₀ k equals the trace.
- `s919v_eig_nonconstant`: the matrices 0 and 1 give eigenvalues 0 and 1.
So the map is not constant, and its continuity is a real (Weyl) fact, not a vacuous one.

The proof covers every n, not only n ≤ 4. It goes through the inertia count, then the Weyl bound `|λₖ(B) − λₖ(A)| ≤ ‖toEuclideanCLM (B − A)‖`, then continuity of the linear map from matrices to operators in finite dimension.

The probe imports the built NeuralGapDetection.olean (Oct 5, newer than the Jun 27 source). The verbatim-copy check against the live axiom shows the olean statement matches the source. No other project axiom appears in any closure.

Notes are appended to META/s919-scope/axiom-sweep/analysis-debt-verify/NOTES.md.

--- VERIFY PhysProof.CybenkoLemma1.relu_discriminatory_axiom (PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:215) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim, so the PROVABLE_AS_STATED verdict stands.

What I did:
- Copied the scout's probe to META/s919-scope/axiom-sweep/analysis-debt-verify/ReluDiscriminatoryVerify.lean, keeping its 199 lines byte-identical and appending my own checks after them. Recompiled it with probe.sh: rc=0, no errors.
- Grepped the file for sorry, admit, native_decide, unsafe, implemented_by, extern and skipKernelTC. None of them appear. The only set_option is autoImplicit false.

Exact-statement checks I added myself:
1. A verbatim copy of the axiom's lines 215-222, named s919v_relu_verbatim, proved by the scout's relu_discriminatory_proved. Two `example`s tie it to the axiom in both directions: `type_of% @copy := @axiom` and `type_of% @axiom := @copy`. Both elaborate.
2. A run_meta check comparing types as Lean Exprs. The type of s919_relu_discriminatory_exact equals the axiom's type exactly (true), and so does the type of s919v_relu_verbatim (true). This is syntactic equality, not just defeq. Neither declaration has universe parameters, and the target constant is a genuine axiom declaration. So the implicit {n}, the pi MeasurableSpace instance and the Bochner integrals all match exactly.

Non-degeneracy check: META/s919-scope/axiom-sweep/analysis-debt-verify/ReluNonVacuity.lean compiles (rc=0, only the three kernel axioms). It takes K = {0} and μ = δ₀, built as a signed measure from a JordanDecomposition. That μ satisfies hK, hKpos and hKneg, is nonzero, and fails hμ at w = 0, b = 1. So the conclusion depends on the ramp hypothesis and the statement is not DEGENERATE_TRUE.

Maths audit: the route has no gap.
- Each ramp difference is exactly two reluRamps (via clm_eq_sum), is bounded by 1, and converges pointwise to the indicator 1_{c ≤ Lx}.
- The ramps are integrable because both Jordan parts are finite and concentrated on the compact K.
- Dominated convergence then gives equal half-space masses for P and N, and Measure.ext_of_Ici gives P.map L = N.map L.
- Measure.ext_of_charFunDual applies: it needs finite measures and a complete space, and Fin n → ℝ qualifies. That gives P = N.
- P and N are mutually singular, so P = N = 0 and μ = 0.

No issues found. The proof is about 190 lines and uses only the three kernel axioms. Notes are in META/s919-scope/axiom-sweep/analysis-debt-verify/NOTES.md.

--- VERIFY PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom (PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:694) confirmed=True exact=True recompiled=True
ISSUES: I could not refute it. The scout's verdict PROVABLE_AS_STATED is confirmed.

What I did:
- Copied the scout probe to META/s919-scope/axiom-sweep/analysis-debt-verify/ShallowReluUATVerify.lean and recompiled it with probe.sh. It compiled with rc=0, no errors and no warnings.
- A grep of the file finds no sorry, admit, native_decide, axiom, implemented_by, extern, unsafe or csimp.
- The source is unmodified in git. The NeuralApproximation and NeuralVerification oleans (2026-10-05) are newer than their sources (2026-09-18).

My own exact-statement checks, appended to the copy:
- A verbatim copy of lines 694-702, PhysProof.S919VerbatimUAT, written inside namespace PhysProof so that relu resolves to PhysProof.relu (max 0 x).
- The copy is tied to the original two ways: `example : S919VerbatimUAT := @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom` and `S919VerbatimUAT = type_of% @axiom := rfl`.
- `s919v_verbatim_proved : S919VerbatimUAT := @S919UAT.multivariate_continuous_to_shallow_relu_uat_proved`.
- `s919v_exact_applied`, a tie applied to the axiom's own binders.
- A non-vacuity instance: n=2, K = closedBall 0 1, f x = x 0 * x 1, ε = 1/1000.

Mutation control (ShallowReluUATMutant.lean in the same directory): `type_of% @axiom` rejects a term that proves the ε/2 instance (Type mismatch, `≤ ε/2` against `≤ ε`) and accepts the identity tie. So the exact-statement check does real work. This file contains one intentional error.

Ways I tried to break it, with nothing found:
- Universe levels: the statement has none.
- Binders: all are explicit, and both the `type_of% @` tie and the applied tie check.
- Instances and abs: the `rfl` against the verbatim copy passes.
- relu name resolution: covered by writing the copy inside namespace PhysProof.
- Degeneracy: the statement is the real one-hidden-layer ReLU UAT on compact K ⊂ ℝⁿ. n = 0 and K = ∅ are allowed edge cases, not the whole content.

The mathematics is sound. Stone–Weierstrass makes the ridge-cosine span dense: product-to-sum keeps it closed under products, it contains 1 via cos(0), and it separates points via cos(1+π/2) = -sin 1 ≠ 0 = cos(π/2). Each ridge cosine is then lifted through the proved scalar UAT.

Separate defect in the source: the axiom's docstring says the result needs Hahn–Banach and signed Riesz. That is false. The axiom can be retired in about 275 LOC, the size of the probe.

NOTES.md: META/s919-scope/axiom-sweep/analysis-debt-verify/NOTES.md.

######## GROUP lie-gut

=== CONSISTENT_GENUINE :: PhysProof.psu_simple_axiom (private) (PhysProof/Algebra/LieGroup/SOConnectivity.lean:2776)
SUMMARY: States that for n >= 2, every normal subgroup of SU(n)/Subgroup.center SU(n) is ⊥ or ⊤. 'Simple' is used correctly here: the quotient by the centre, which is the scalar n-th roots of unity, and the statement is not IsSimpleGroup applied to SU(n) itself. The carrier is the genuine subtype of Matrix (Fin n) (Fin n) ℂ (checked by rfl). psu_nontrivial (kernel three only) shows PSU(n) ≠ 1, so the conclusion does not collapse. True by the classical fact that a compact connected simple Lie group modulo its centre is simple as an abstract group. The docstring's citation numbers were not re-verified.
PROBE: META/s919-scope/axiom-sweep/lie-gut/MatrixGroupAxioms.lean compiles=True
AXIOMS: psu_nontrivial: [propext, Classical.choice, Quot.sound]
EXACT: `open private psu_simple_axiom from PhysProof.Algebra.LieGroup.SOConnectivity`; `example : type_of% @psu_simple_axiom = (∀ (n : ℕ) (_hn : 2 ≤ n), ∀ (M : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center (SpecialUnitaryGroup n))), M.Normal → M = ⊥ ∨ M = ⊤) := rfl` compiles.
RETIRE: About 1500-3000 LOC in-house: diagonalisation exists via expMap_surjective, then a commutator-near-identity argument and generation by SU(2) blocks. The n=2 case alone is probably 100-200 LOC using the in-tree SO(3) abstract simplicity and the double cover.
CARRIERS: No other project axiom involved. Downstream it is carried by sun_simple, instCompactSimpleLieGroupSU, and SU2/SU3_is_compact_simple, because the n≥3 branch is part of the instance term.

=== CONSISTENT_GENUINE :: PhysProof.son_simple_axiom (private) (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3164)
SUMMARY: States that for n >= 5, every closed, normal, connected subgroup of the genuine SO(n) is ⊥ or ⊤. The even-n centre {±1} is closed and normal but disconnected, so it is correctly excluded. n=4, where SO(4) is not simple, is excluded by 5 ≤ n. True because so(n) is simple for n ≥ 5 and closed connected normal subgroups correspond to ideals.
PROBE: META/s919-scope/axiom-sweep/lie-gut/MatrixGroupAxioms.lean compiles=True
AXIOMS: (type check only, no theorem claimed)
EXACT: `example : type_of% @son_simple_axiom = (∀ (n : ℕ) (_hn : 5 ≤ n), ∀ (N : Subgroup (SpecialOrthogonalGroup n)), N.Normal → IsClosed (N : Set (SpecialOrthogonalGroup n)) → ConnectedSpace N → N = ⊥ ∨ N = ⊤) := rfl` compiles. SpecialOrthogonalGroup n is checked by rfl to be the genuine matrix subtype.
RETIRE: About 1500-2500 LOC (Givens-rotation infrastructure already in-tree).
CARRIERS: Carried by son_simple and the SOSimple instance for every n, because the n≥5 branch is in the term. The n=3 branch alone is axiom-free (so3_compactSimple in ExceptionalModel.lean has the kernel three only).

=== CONSISTENT_GENUINE :: PhysProof.SpecialUnitaryGroup.su_n_simply_connected_axiom (private) (PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:1245)
SUMMARY: States Mathlib's SimplyConnectedSpace for the genuine SU(n) with n >= 2, using the subspace-of-product topology on Matrix (Fin n) (Fin n) ℂ. True (Bröcker–tom Dieck; induction on the fibration SU(n-1) → SU(n) → S^{2n-1}). Not cheaply provable: neither Mathlib nor the tree has π₁(S^m)=0 for m≥2 or the fibration long exact sequence. Mathlib has only covering-map homotopy lifting.
PROBE: META/s919-scope/axiom-sweep/lie-gut/MatrixGroupAxioms.lean compiles=True
AXIOMS: (type check only)
EXACT: `open private su_n_simply_connected_axiom from PhysProof.Algebra.LieGroup.MatrixLieGroup`; `example : type_of% @su_n_simply_connected_axiom = (∀ (n : ℕ) (_hn : 2 ≤ n), SimplyConnectedSpace (SpecialUnitaryGroup n)) := rfl` compiles.
RETIRE: About 3000-5000 LOC in-house (π₁ of spheres plus fibration lifting).
CARRIERS: No in-tree consumer other than the wrapper theorem simply_connected (grep).

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.SU2Irreps.clebschGordan_equivariant_iso_inhabited_axiom (PhysProof/Algebra/LieGroup/SU2Irreps.lean:366)
SUMMARY: Asserts Nonempty (ClebschGordanEquivariantIso j1 j2), where ClebschGordanEquivariantIso is `opaque ... : Type` with no structure. Its printed implementation value is `fun j1 j2 => default`, and default : Type is PUnit. That body is the model. The statement mentions no SU(2), tensor product or equivariance, and any inhabited family satisfies it (cg_schema_has_model, no axioms at all). It is unprovable inside Lean only because the kernel will not unfold an opaque. The axiom is content-free: it does not say what its name says.
PROBE: META/s919-scope/axiom-sweep/lie-gut/MatrixGroupAxioms.lean compiles=True
AXIOMS: cg_schema_has_model: does not depend on any axioms
EXACT: `example : type_of% @clebschGordan_equivariant_iso_inhabited_axiom = (∀ (j1 j2 : SpinLabel), Nonempty (ClebschGordanEquivariantIso j1 j2)) := rfl` compiles. A MetaM #eval printed `opaque ClebschGordanEquivariantIso := fun j1 j2 => default`.
RETIRE: Honest retirement means giving the opaque a real body (the type of SU(2)-equivariant isos V_j1⊗V_j2 ≃ ⊕V_k) and proving inhabitation, about 500-1000 LOC. Defining it as PUnit would retire the axiom but would be dishonest.
CARRIERS: Only consumer: clebschGordanDecomp_unconditional, which is the axiom itself.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.G₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3246)
SUMMARY: A fresh Type that is part of a five-axiom package. Model: G₂ := SpecialOrthogonalGroup 3 with its in-tree instances. CompactSimpleLieGroup has no dimension, rank or Dynkin field, so nothing in-tree separates 'G₂' from SO(3). lieDim G₂ = lieDim SO(3) holds by rfl.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: so3_bundle / g2_axioms_have_model / so3_compactSimple: [propext, Classical.choice, Quot.sound]; g2_bundle: [kernel three, G₂, instCompactSimpleLieGroupG₂, instGroupG₂, instT2SpaceG₂, instTopologicalSpaceG₂]
EXACT: structure ExceptionalBundle {carrier : Type; top; grp; t2 : @T2Space carrier top; cslg : @CompactSimpleLieGroup carrier top grp} is inhabited by the originals: g2_bundle := ⟨G₂, instTopologicalSpaceG₂, instGroupG₂, instT2SpaceG₂, instCompactSimpleLieGroupG₂⟩. It is also inhabited by so3_bundle (SO(3), axiom-free).
RETIRE: Honest: G₂ as the stabiliser of the 3-form in SO(7), with a full CompactSimpleLieGroup proof, several thousand LOC.
CARRIERS: No other file uses PhysProof.G₂. The DynkinType.G₂ constructor is unrelated.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instTopologicalSpaceG₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3253)
SUMMARY: Satisfied by the SO(3) subspace topology in the joint model. Alone the type is inhabited by ⊥, but not_cslg_of_discrete (kernel three) proves that no group is compact-simple in the discrete topology. Retiring this axiom by ⊥ while keeping instCompactSimpleLieGroupG₂ would therefore make the axiom set inconsistent: the package is only consistent as a whole.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: not_cslg_of_discrete: [propext, Classical.choice, Quot.sound]
EXACT: Field `top` of ExceptionalBundle, filled by the original in g2_bundle.
RETIRE: Only together with G₂.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instGroupG₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3259)
SUMMARY: Model: the SO(3) matrix group.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: see g2_bundle / so3_bundle
EXACT: Field `grp` of ExceptionalBundle, filled by the original in g2_bundle.
RETIRE: Only together with G₂.
CARRIERS: 

=== PROVABLE_AS_STATED :: PhysProof.instT2SpaceG₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3264)
SUMMARY: Redundant. It is the t2 field of the sibling axiom instCompactSimpleLieGroupG₂, whose type mentions no T2Space instance. instT2SpaceG₂_from_cslg := (instCompactSimpleLieGroupG₂).t2 proves the exact type without this axiom.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: instT2SpaceG₂_from_cslg: [propext, Classical.choice, PhysProof.G₂, PhysProof.instCompactSimpleLieGroupG₂, PhysProof.instGroupG₂, PhysProof.instTopologicalSpaceG₂, Quot.sound] (no instT2SpaceG₂)
EXACT: `example : type_of% @instT2SpaceG₂ := instT2SpaceG₂_from_cslg` compiles.
RETIRE: 1 line: `instance : T2Space G₂ := CompactSimpleLieGroup.t2`.
CARRIERS: Depends on the sibling package axioms G₂, instTopologicalSpaceG₂, instGroupG₂ and instCompactSimpleLieGroupG₂. This is expected: it is derivable from them, not from nothing.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instCompactSimpleLieGroupG₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3272)
SUMMARY: Model: so3_compactSimple, an axiom-free CompactSimpleLieGroup (SpecialOrthogonalGroup 3) assembled from the in-tree n=3 lemmas (so_connected, so3_no_proper_normal_subgroup, matrix_noSmallSubgroups_real, so_non_abelian) via `open private`. The class is faithful to 'compact simple Lie group': compact, connected, T2, non-abelian, closed connected normal subgroups trivial, NSS. It carries no G₂-specific datum.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: so3_compactSimple: [propext, Classical.choice, Quot.sound]
EXACT: Field `cslg` of ExceptionalBundle; g2_bundle typechecks with the original.
RETIRE: Large: needs a concrete G₂ and a full simplicity proof.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.E₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3279)
SUMMARY: Same package shape as G₂. Model: E₈ := SO(3). Nothing in-tree distinguishes it from SO(3).
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: e8_bundle: [kernel three, E₈, instCompactSimpleLieGroupE₈, instGroupE₈, instT2SpaceE₈, instTopologicalSpaceE₈]
EXACT: e8_bundle := ⟨E₈, instTopologicalSpaceE₈, instGroupE₈, instT2SpaceE₈, instCompactSimpleLieGroupE₈⟩ inhabits the same ExceptionalBundle that so3_bundle inhabits.
RETIRE: Very large: no matrix model below dimension 248.
CARRIERS: No other file uses PhysProof.E₈.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instTopologicalSpaceE₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3286)
SUMMARY: Model: the SO(3) topology. Same package-only caveat as for G₂ (not_cslg_of_discrete).
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: see e8_bundle
EXACT: Field `top` of e8_bundle.
RETIRE: Only together with E₈.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instGroupE₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3291)
SUMMARY: Model: the SO(3) group.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: see e8_bundle
EXACT: Field `grp` of e8_bundle.
RETIRE: Only together with E₈.
CARRIERS: 

=== PROVABLE_AS_STATED :: PhysProof.instT2SpaceE₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3296)
SUMMARY: Redundant. It is the t2 field of instCompactSimpleLieGroupE₈.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: instT2SpaceE₈_from_cslg: [propext, Classical.choice, PhysProof.E₈, PhysProof.instCompactSimpleLieGroupE₈, PhysProof.instGroupE₈, PhysProof.instTopologicalSpaceE₈, Quot.sound] (no instT2SpaceE₈)
EXACT: `example : type_of% @instT2SpaceE₈ := instT2SpaceE₈_from_cslg` compiles.
RETIRE: 1 line: `instance : T2Space E₈ := CompactSimpleLieGroup.t2`.
CARRIERS: Derived from the sibling package axioms.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.instCompactSimpleLieGroupE₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3304)
SUMMARY: Model: the axiom-free so3_compactSimple.
PROBE: META/s919-scope/axiom-sweep/lie-gut/ExceptionalModel.lean compiles=True
AXIOMS: so3_compactSimple: [propext, Classical.choice, Quot.sound]
EXACT: Field `cslg` of e8_bundle.
RETIRE: Very large.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Spin10 (PhysProof/Physics/GUT/Spin10Model.lean:130)
SUMMARY: Part of the seven-axiom Spin(10) package. Joint model so3_model: Spin10 := SO(3) with the axiom-free compact-simple instance, both inclusions := 1, and Baez–Huerta closed by MonoidHom.one_comp twice. The class cannot tell Spin(10) from SO(3).
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: so3_model: [propext, Classical.choice, Quot.sound]; original_bundle: [kernel three, Spin10, inclPS_Spin10, inclSU5_Spin10, baez_huerta_commutative_axiom, Spin10.instCompactSimpleLieGroup, Spin10.instGroup, Spin10.instTopologicalSpace]
EXACT: All seven exact types are pinned by `type_of% @ax = <copy> := rfl`. structure Spin10Bundle {S; [Group S]; [TopologicalSpace S]; [CompactSimpleLieGroup S]; i : SU5 →* S; p : PatiSalamGroup →* S; bh : i.comp inclSM = p.comp inclSM_PS} is inhabited by the originals (original_bundle) and by the model (so3_model).
RETIRE: Honest: Mathlib has spinGroup over CliffordAlgebra, but the topology, compactness, connectedness, simplicity and NSS proofs are many thousands of LOC.
CARRIERS: Used in Targets/GrandUnification.lean as a conditional-form hypothesis. No other axiom in the tree constrains Spin10; Spin10SpinorAnomalyFreeHolds.placeholder is an opaque Prop.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Spin10.instGroup (PhysProof/Physics/GUT/Spin10Model.lean:132)
SUMMARY: Model: the SO(3) group, inside the joint model so3_model.
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: see so3_model
EXACT: `example : type_of% @Spin10.instGroup = Group Spin10 := rfl`; field of original_bundle.
RETIRE: Only with Spin10.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Spin10.instTopologicalSpace (PhysProof/Physics/GUT/Spin10Model.lean:133)
SUMMARY: Model: the SO(3) topology. Package-only caveat: a discrete topology is incompatible with the CompactSimpleLieGroup axiom (not_cslg_of_discrete in ExceptionalModel.lean).
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: see so3_model
EXACT: `example : type_of% @Spin10.instTopologicalSpace = TopologicalSpace Spin10 := rfl`.
RETIRE: Only with Spin10.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Spin10.instCompactSimpleLieGroup (PhysProof/Physics/GUT/Spin10Model.lean:138)
SUMMARY: Model: the axiom-free compact-simple structure on SO(3) (so3_compactSimple').
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: so3_model: [propext, Classical.choice, Quot.sound]
EXACT: `example : type_of% @Spin10.instCompactSimpleLieGroup = CompactSimpleLieGroup Spin10 := rfl`.
RETIRE: Large.
CARRIERS: 

=== DEGENERATE_TRUE :: PhysProof.inclSU5_Spin10 (PhysProof/Physics/GUT/Spin10Model.lean:214)
SUMMARY: Its type is the bare `SU5 →* Spin10`. The docstring says SU(5) ↪ Spin(10) (an embedding lifted through the double cover), but no injectivity is stated anywhere. The type is inhabited by the trivial hom 1 using only the Spin10 group axioms, so the axiom asserts nothing beyond the existence of a homomorphism, which is trivial.
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: inclSU5_trivial: [propext, Classical.choice, PhysProof.Spin10, Quot.sound, PhysProof.Spin10.instGroup]
EXACT: `example : type_of% @inclSU5_Spin10 := inclSU5_trivial` (inclSU5_trivial := 1) compiles; `type_of% @inclSU5_Spin10 = (SU5 →* Spin10) := rfl`.
RETIRE: Trivially by `:= 1`, but that would expose the emptiness. An honest fix is to strengthen the statement to an injective hom or embedding, which then needs a real Spin(10).
CARRIERS: Uses the Spin10 and Spin10.instGroup axioms (needed even to state the type), not inclSU5_Spin10.

=== DEGENERATE_TRUE :: PhysProof.inclPS_Spin10 (PhysProof/Physics/GUT/Spin10Model.lean:226)
SUMMARY: Its type is the bare `PatiSalamGroup →* Spin10`, with no injectivity, so it is inhabited by the trivial hom 1.
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: inclPS_trivial: [propext, Classical.choice, PhysProof.Spin10, Quot.sound, PhysProof.Spin10.instGroup]
EXACT: `example : type_of% @inclPS_Spin10 := inclPS_trivial` compiles; `type_of% @inclPS_Spin10 = (PatiSalamGroup →* Spin10) := rfl`.
RETIRE: Same as inclSU5_Spin10.
CARRIERS: Same as inclSU5_Spin10.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.baez_huerta_commutative_axiom (private) (PhysProof/Physics/GUT/Spin10Model.lean:268)
SUMMARY: Asserts inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS. It cannot be proved without the axiom, because the two homs are opaque axioms. It is consistent: in the joint model (both homs := 1) both composites are the trivial hom. It carries no Baez–Huerta content, since the trivial pair satisfies it, yet GrandUnification capstones cite it as the 'crown jewel' conjunct.
PROBE: META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean compiles=True
AXIOMS: so3_model: [propext, Classical.choice, Quot.sound]
EXACT: `open private baez_huerta_commutative_axiom from PhysProof.Physics.GUT.Spin10Model`; `example : type_of% @baez_huerta_commutative_axiom = (inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS) := rfl` compiles. The axiom fills field bh of original_bundle; so3_model fills bh by `rw [MonoidHom.one_comp, MonoidHom.one_comp]`.
RETIRE: Not retirable honestly until the inclusions are real embeddings into a real Spin(10). Defining both inclusions as 1 would 'prove' it vacuously.
CARRIERS: Consumed by baez_huerta_commutative and by Targets/GrandUnification.lean:411,675.

=== DEGENERATE_TRUE :: PhysProof.compact_simple_classification (PhysProof/Algebra/LieGroup/CompactSimple.lean:850)
SUMMARY: Re-confirms s918. HasDynkinType G τ never mentions G, so the axiom only says that an irreducible root system with τ's (rank, root count) exists. The witness is A₁ in ℝ¹, and the exact statement is proved axiom-free. lieDim is the same number for every group: lieDim G₂ = lieDim SO(3) holds by rfl (ExceptionalModel.lean).
PROBE: META/s919-scope/axiom-sweep/lie-gut/ClassificationRecheck.lean compiles=True
AXIOMS: compact_simple_classification_as_stated: [propext, Classical.choice, Quot.sound]
EXACT: Universe-polymorphic `compact_simple_classification G = compact_simple_classification_as_stated G := rfl` (proof-irrelevance identity of the two propositions) plus `example : type_of% @PhysProof.compact_simple_classification.{0} := fun G _ _ _ => ...` both compile.
RETIRE: About 80 LOC (the A₁ witness, already written) to turn it into a theorem. Alternatively, make HasDynkinType depend on G first, after which the axiom becomes genuinely the Killing–Cartan classification.
CARRIERS: lieDim and every yangMillsFieldContent consumer carry it. Retiring it changes no type, because lieDim's value is defeq-insensitive to the proof.

EXTRA: No axiom in group lie-gut is REFUTED. The whole group is jointly consistent in one model: G₂ := E₈ := Spin10 := SO(3), using an axiom-free CompactSimpleLieGroup (SpecialOrthogonalGroup 3) built from the in-tree n=3 private lemmas via `open private ... from`; both GUT inclusions := 1; the ClebschGordanEquivariantIso opaque := its own body PUnit; the three matrix-group axioms are true of the genuine groups.

1. CompactSimpleLieGroup (CompactSimple.lean:245) is a faithful definition of a compact simple Lie group. Its 'simple' field quantifies over closed, normal, CONNECTED subgroups, which correctly admits the finite centres of SU(n) and the even-n SO(n). psu_simple quotients by the centre before demanding no normal subgroups. son_simple needs connectedness, which excludes {±1}. Neither hits the IsSimpleGroup trap. However, the class has no dimension, rank or Dynkin datum, so G₂, E₈ and Spin10 are provably indistinguishable from SO(3): lieDim G₂ = lieDim SO(3) holds by rfl.

2. Retirement warning (not_cslg_of_discrete, kernel three only). The fresh-type instance axioms are consistent only as a package. TopologicalSpace X alone is inhabited by ⊥, but no group is compact-simple in the discrete topology. Retiring one instance axiom by a cheap definition while keeping the CSLG axiom would make the system inconsistent.

3. Two axioms are retirable for one line each: instT2SpaceG₂ and instT2SpaceE₈ are the t2 field of their sibling CSLG axioms. compact_simple_classification is retirable with the s918 A₁ witness.

4. The inclusion axioms inclSU5_Spin10 and inclPS_Spin10 are bare monoid homs, although their docstrings promise embeddings. As a result the 'Baez–Huerta crown jewel' axiom is satisfied by the trivial homs and carries no content. Targets/GrandUnification.lean cites it as a conjunct (lines 411 and 675). The honest fix is to strengthen the statement with Function.Injective, not to retire it.

5. clebschGordan_equivariant_iso_inhabited_axiom asserts Nonempty of an unstructured opaque Type, which is content-free in the same way. It is listed in MathLibDebt as if it carried Clebsch–Gordan content.

All probes compile (rc=0). Notes are in META/s919-scope/axiom-sweep/lie-gut/NOTES.md. Probes are in /home/mischa/projects/PhysProof/META/s919-scope/axiom-sweep/lie-gut/{ExceptionalModel,Spin10Model,MatrixGroupAxioms,ClassificationRecheck}.lean, with .out files beside them.

--- VERIFY PhysProof.instT2SpaceG₂ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3264) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the claim, so it is confirmed, with one caveat. The axiom is redundant only because the sibling axiom instCompactSimpleLieGroupG₂ supplies it. It does not follow from nothing.

Recompile: I copied the scout probe to META/s919-scope/axiom-sweep/lie-gut-verify/T2G2ExceptionalCopy.lean with the namespace renamed. It recompiled through probe.sh with rc=0, and its axiom closures match the scout's .out.

Independent check: META/s919-scope/axiom-sweep/lie-gut-verify/T2G2IndependentCheck.lean, rc=0. Neither file contains sorry, admit or native_decide.
- CompactSimpleLieGroup (CompactSimple.lean:245) takes only [TopologicalSpace G] [Group G]. `t2 : T2Space G` is a field, not a binder.
- With pp.explicit, the axiom's type is `@T2Space G₂ instTopologicalSpaceG₂`. The sibling's type is `@CompactSimpleLieGroup G₂ instTopologicalSpaceG₂ instGroupG₂`, which mentions no T2 instance.
- (A) The fully explicit term `@CompactSimpleLieGroup.t2 G₂ instTopologicalSpaceG₂ instGroupG₂ instCompactSimpleLieGroupG₂` elaborates with no instance synthesis.
- (B) The verbatim statement is inhabited by `@instT2SpaceG₂`, which ties the copy to the original.
- (C) The `type_of%` check passes.
- (D) A run_cmd compares the two elaborated types: syntactic `Expr ==` is true, and both have levelParams [], so there is no universe or implicit-argument mismatch.
- (E) The proof still closes with `attribute [-instance] instT2SpaceG₂`.

#print axioms for (A) and (E) gives propext, Classical.choice, Quot.sound, G₂, instTopologicalSpaceG₂, instGroupG₂ and instCompactSimpleLieGroupG₂. instT2SpaceG₂ and sorryAx are absent.

Two other project axioms appear, and only one matters. G₂ and instTopologicalSpaceG₂ appear in the statement itself, so no proof can avoid them. instCompactSimpleLieGroupG₂ is essential: (F) `t2_not_free` uses only the three kernel axioms and shows the indiscrete topology on Bool is not T2. So T2Space G₂ does not follow from the carrier and topology axioms alone.

The verdict should therefore read "redundant given the sibling axiom". It cannot be a standalone proof from the three kernel axioms. To retire it, declare `instance : T2Space G₂ := CompactSimpleLieGroup.t2` after the sibling. Because T2Space is a Prop, proof irrelevance means every downstream use still works.

The SOConnectivity and CompactSimple oleans are newer than their unmodified sources. Summary appended to META/s919-scope/axiom-sweep/lie-gut-verify/NOTES.md.

--- VERIFY PhysProof.instT2SpaceE₈ (PhysProof/Algebra/LieGroup/SOConnectivity.lean:3296) confirmed=True exact=True recompiled=True
ISSUES: The scout's PROVABLE_AS_STATED verdict holds, with one caveat: the axiom is only redundant given its sibling axiom instCompactSimpleLieGroupE₈. The proof is not axiom-free.

Checks run:
(1) I copied the scout probe to META/s919-scope/axiom-sweep/lie-gut-verify/T2E8ExceptionalCopy.lean, renaming only the namespace, and recompiled it with probe.sh. It compiled with rc=0. The scout's check `example : type_of% @instT2SpaceE₈ := instT2SpaceE₈_from_cslg` compiles.
(2) I wrote an independent probe, META/s919-scope/axiom-sweep/lie-gut-verify/T2E8Adversarial.lean, which also compiled with rc=0.
  - A verbatim-copy check, `example : @T2Space PhysProof.E₈ PhysProof.instTopologicalSpaceE₈ := @PhysProof.instT2SpaceE₈`, compiles.
  - `type_of% @PhysProof.instT2SpaceE₈ = @T2Space E₈ instTopologicalSpaceE₈` holds by rfl.
  - The proof is written with every argument explicit: `@CompactSimpleLieGroup.t2 E₈ instTopologicalSpaceE₈ instGroupE₈ instCompactSimpleLieGroupE₈`.
  - A meta #eval checked that the type of the instCompactSimpleLieGroupE₈ axiom uses only [CompactSimpleLieGroup, E₈, instTopologicalSpaceE₈, instGroupE₈]. The proof term uses only those constants plus CompactSimpleLieGroup.t2 and instCompactSimpleLieGroupE₈. Neither contains instT2SpaceE₈, so the proof does not reach the axiom through elaboration.
  - `t2` is a field of the class (CompactSimple.lean:252), not a `[T2Space G]` parameter. There are no hidden instance, universe or implicit-argument mismatches: E₈ : Type and the topology is the same instTopologicalSpaceE₈.
(3) Neither probe contains sorry, admit or native_decide.

Caveat details:
- The statement itself mentions the axioms E₈ and instTopologicalSpaceE₈, so no proof of it can be axiom-free.
- T2 is not derivable from the carrier, topology and group axioms alone. `general_t2_false` (kernel three only) refutes "every type with a topology and a group is T2". The counterexample is Multiplicative (ZMod 2) with the indiscrete topology. The step from there to "independent" is a model argument made outside the kernel.

Retirement: replace the axiom with `instance : T2Space E₈ := instCompactSimpleLieGroupE₈.t2`. It must be placed after line 3304, because the axiom at 3296 currently precedes the compact-simple axiom, and CompactSimple.lean does not register the t2 field as an instance. No other PhysProof file references instT2SpaceE₈ by name. This removes a redundant axiom but does not make the axiom set logically weaker. Findings are appended to META/s919-scope/axiom-sweep/lie-gut-verify/NOTES.md.

--- VERIFY PhysProof.inclSU5_Spin10 (PhysProof/Physics/GUT/Spin10Model.lean:214) confirmed=True exact=True recompiled=True
ISSUES: Verdict DEGENERATE_TRUE is confirmed. I could not refute it.

Recompile. The scout's probe was copied byte-identically, confirmed with diff, to META/s919-scope/axiom-sweep/lie-gut-verify/Spin10ModelRecompile.lean. It recompiles with probe.sh: rc=0. Its #print axioms closures match the scout's .out line for line.

Independent probe: META/s919-scope/axiom-sweep/lie-gut-verify/InclSU5IndependentCheck.lean. It compiles with rc=0 and prints no errors or warnings. It contains no sorry, admit tactic or native_decide; the only grep hits are the word "admits" in a docstring and a theorem name.

Exact statement:
- The pp.explicit type is `@MonoidHom SU5 Spin10 (..Submonoid.toMulOneClass .. Matrix.specialUnitaryGroup (Fin 5) ℂ) (..instGroupSpin10)`. It has no binders, no universe parameters and no hypotheses.
- `SU5` is the genuine Mathlib SU(5) (`abbrev`, GeorgiGlashow.lean:158), not an axiom.
- A verbatim source copy is checked against the original: `example : SU5 →* Spin10 := @PhysProof.inclSU5_Spin10`.
- `trivialInclSU5 : SU5 →* Spin10 := 1` passes `type_of% @inclSU5_Spin10 = type_of% @trivialInclSU5 := by with_reducible rfl`, so the instances agree at reducible transparency. `example : type_of% @inclSU5_Spin10 := trivialInclSU5` also passes.

Degeneracy, now kernel-checked:
- `negPairSU5 := diag(-1,-1,1,1,1) ∈ SU(5)` and `negPairSU5_ne_one` use only the kernel three axioms. They give `trivialInclSU5_not_injective`.
- They also give `inclSU5_type_admits_non_embedding : ∃ f : type_of% @inclSU5_Spin10, ¬ Function.Injective f`.
- So the exact type has an inhabitant that is not an embedding. The "↪"/"embedding" in the name and docstring is not stated.
- A repo grep finds no injectivity or kernel statement about inclSU5_Spin10 anywhere.

Axiom closures:
- trivialInclSU5, inclSU5_type_nonempty, trivialInclSU5_not_injective and inclSU5_type_admits_non_embedding: [propext, Classical.choice, Quot.sound, PhysProof.Spin10, PhysProof.Spin10.instGroup].
- The axiom under test and sorryAx are absent. Spin10 and Spin10.instGroup are needed only to form the type itself, so they do not matter.

Refutation attempts, all failed: instances, universes, implicit arguments, a weaker conclusion, hidden axioms, and the degeneracy claim itself.

Caveats (none changes the verdict):
1. Unlike inclPS_Spin10, `Function.Injective` is the right honest strengthening here. The domain is genuine SU(5), and the real lift SU(5) ⊂ U(5) ⊂ SO(10) → Spin(10) is injective. With the opaque Spin10 such a strengthening would be consistent only by construction, and the SO(3) model would no longer work: SU(5) contains (Z/2)^4 and SO(3) does not.
2. Retirement coupling: replacing this axiom with `def := 1` makes baez_huerta_commutative_axiom (:268) and conjunct 1 of grand_unified_proof_spin10 and its unconditional version (Targets/GrandUnification.lean:411, :675) trivially true. Retire these three together.

Notes are appended to META/s919-scope/axiom-sweep/lie-gut-verify/NOTES.md.

--- VERIFY PhysProof.inclPS_Spin10 (PhysProof/Physics/GUT/Spin10Model.lean:226) confirmed=True exact=True recompiled=True
ISSUES: The DEGENERATE_TRUE verdict stands; I could not refute it.

**Recompile.** I copied the scout's probe verbatim (namespace renamed) into META/s919-scope/axiom-sweep/lie-gut-verify/Spin10InclPSVerify.lean and added independent checks. It compiles with rc=0; output is in Spin10InclPSVerify.out. There is no sorry, admit or native_decide (grep finds none, and the compiler gave no "declaration uses sorry" warning).

**Exact statement.**
- (B1) A verbatim copy of the source line compiles: `example : PatiSalamGroup →* Spin10 := @PhysProof.inclPS_Spin10`.
- (B5) The pp.explicit elaborated type is `@MonoidHom PatiSalamGroup Spin10 (MulOne via instGroupPatiSalamGroup) (MulOne via instGroupSpin10)`. It has no universe parameters, no implicit binders and no hidden hypotheses.
- (B2) `example : type_of% @inclPS_Spin10 := (1 : PatiSalamGroup →* Spin10)` compiles directly, with no helper def. So does `Nonempty (type_of% @inclPS_Spin10)`.

**Axiom closure.** For inclPS_trivial and inclPS_type_inhabited the closure is [propext, Classical.choice, Quot.sound, PhysProof.Spin10, PhysProof.Spin10.instGroup]. The two project axioms are unavoidable, because they are needed just to state the type. inclPS_Spin10 itself is not used.

**The degeneracy is real.**
- (B3) `inclPS_trivial x = 1` holds by rfl.
- (B4) `psNontrivialElt_ne_one` shows that (1, -I₂, 1) in SU4 × SU2 × SU2 is not 1; its closure is the kernel three only. `inclPS_trivial_not_injective` follows. So the bare `→*` type is inhabited by a map that is not an embedding, while the name and docstring say "embedding" and "PS/Z₂ ↪ Spin(10)".

**Caveats (none overturns the verdict).**
1. The scout's summary says "no injectivity", but injectivity is not the right fix. The Lean domain is the unquotiented PatiSalamGroup := SU4 × SU2 × SU2 (PatiSalam.lean:146), not PS/Z₂. The real map Spin(6)×Spin(4) → Spin(10) has kernel Z₂ = {1, (-I₄,-I₂,-I₂)}, and the axiom's own docstring says the Z₂ kernel is quotiented out. An honest strengthening is `ker = {1, (-1,-1,-1)}`, or PS/Z₂ as the domain together with Injective. Adding Injective on the current domain would be false for the real Spin(10), although it would stay consistent with the opaque Spin10 (for example SU(8) with a block-diagonal map).
2. Retiring this axiom has a knock-on effect. inclPS_Spin10 is consumed as data by baez_huerta_commutative_axiom (:268). Replacing it with `def := 1` would turn that axiom into `inclSU5_Spin10.comp inclSM = 1`. That is still consistent (the scout's so3_model shows it), but the axiom and conjunct 1 of grand_unified_proof_spin10 (Targets/GrandUnification.lean:411 and :675) would then be trivially true, with no Baez-Huerta content left. Retire the two inclusion axioms, the BH axiom and that capstone conjunct together.

Notes are appended to META/s919-scope/axiom-sweep/lie-gut-verify/NOTES.md.

--- VERIFY PhysProof.compact_simple_classification (PhysProof/Algebra/LieGroup/CompactSimple.lean:850) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim; DEGENERATE_TRUE is confirmed.

I copied the scout's probe as META/s919-scope/axiom-sweep/lie-gut-verify/ClassificationAdversarial.lean, renamed the namespace and added independent checks. Output is in ClassificationAdversarial.out; notes are in META/s919-scope/axiom-sweep/lie-gut-verify/NOTES.md. The probe compiles with probe.sh (rc=0, about 4 s) and contains no sorry, admit or native_decide. CompactSimple.olean (2026-09-19) is newer than the source (2026-08-07, clean in git), and `#print` from the olean matches the source text.

Independent checks:
1. `csc_exact : type_of% @PhysProof.compact_simple_classification.{u}` holds for an arbitrary universe variable u. The scout's type_of% check covered only `.{0}`; its rfl proof-equality check was already universe-polymorphic.
2. `csc_core` is a closed term with no group in scope: `∃ τ Φ, Φ.IsIrreducible ∧ Φ.roots.card = τ.dim - τ.rank`, witnessed by A 1 and A₁ in ℝ¹. `fun _ _ _ _ => csc_core` has the axiom's exact type.
3. `HasDynkinType G τ ↔ HasDynkinType H τ := Iff.rfl` holds for G : Type u and H : Type v. It also holds by `Iff.rfl` for two different explicit CompactSimpleLieGroup instance terms on the same G.
4. `lieDim G = lieDim H := rfl` holds across universes. Its closure includes the axiom, which is expected because lieDim is defined through it.
5. `#print PhysProof.HasDynkinType` from the olean shows the body `∃ Φ, Φ.IsIrreducible ∧ Φ.roots.card = τ.dim - τ.rank`. G and the instance are bound but never used.

`#print axioms` gives only [propext, Classical.choice, Quot.sound] for compact_simple_classification_as_stated, csc_exact, csc_core, csc_from_core, hasDynkinType_G_independent and hasDynkinType_ignores_instance. No project axiom appears in any of them.

Every attack failed. The universe level is general, the instances and implicit arguments are pinned by type_of% on the axiom constant itself, and the conclusion is identical, not weaker. The degeneracy is shown by definitional Iff.rfl. The source's own s647 docstring caveat (lines 838-844) concedes that HasDynkinType does not mention G.

One extra point, not needed for the verdict: the predicate is also non-injective in τ. B₆, C₆ and E₆ share rank 6 and 72 roots (documented in the file), so even a G-dependent version of this predicate would not pin down the type.

######## GROUP qft-axioms

=== DEGENERATE_TRUE :: PhysProof.wightman_forward_tube_analyticity_axiom (PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781)
SUMMARY: WightmanForwardTubeProperty qft (:538) uses qft only through the number ‖qft.vacuum‖². ζ₀ = (i,0,0,0) witnesses the first conjunct, and the constant F = fun _ => (‖Ω‖:ℂ)^2 (analyticOn_const) witnesses the second. The axiom asserts nothing the kernel cannot prove. Its own docstring names this witness and declines to use it, so the defect is in the statement: F is never tied to qft.smearedWightmanFunction.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/ForwardTubeDegenerate.lean compiles=True
AXIOMS: 'S919QFT.wightman_forward_tube_analyticity_provable' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom := @wightman_forward_tube_analyticity_provable  -- compiles
RETIRE: About 15 lines: replace the axiom with the theorem. That only relabels; the honest fix restates the property so that F is the boundary-value continuation of the smeared Wightman function.
CARRIERS: Census carriers: cpt_implies_equal_masses_unconditional, cpt_theorem_unconditional, jost_cpt_theorem (plus the axiom itself).

=== UNDETERMINED :: PhysProof.wightman_reconstruction_antiunitary_axiom (PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1270)
SUMMARY: The hypothesis is decorative. jost_holds proves JostPointReflectionProperty qft for every qft without axioms, so the axiom is equivalent (antiunitary_axiom_iff_unconditional) to ∀ qft, ∃ Θ : CPTOperator H with ΘΩ = Ω, Θ D ⊆ D and Θ U(a,1) = U(−a,1) Θ on D. No field operator appears; the CPT content is absent. Not decided because every WightmanTheory with dim H ≥ 2 needs an infinite-dimensional unitary Poincaré representation: abstract homs SL(2,ℂ) → U(n) are trivial, so finite-dimensional theories are H = ℂΩ, where complex conjugation works. Θ exists for nice domains (momentum-space conjugation; Gram–Schmidt for countable-dimensional D). I suspect it fails for a pathological domain, e.g. H = ℂΩ ⊕ L²(hyperboloid), zero fields, D = ℂΩ ⊕ span{U(g)ψ₀} with ψ₀ = ρe^{iθ} and θ generic. Any admissible Θ must then be conj ⊕ u·conj. Building that model axiom-free and proving that no unimodular u works is at least 3k LOC and was not attempted.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/CPTJostHypothesisFree.lean compiles=True
AXIOMS: 'S919QFT.jost_holds' depends on axioms: [propext, Classical.choice, Quot.sound]; 'S919QFT.antiunitary_axiom_iff_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: example (qft) : WightmanReconstructionAntiunitaryProperty qft := wightman_reconstruction_antiunitary_axiom qft (jost_holds qft) compiles. antiunitary_axiom_iff_unconditional states the axiom's implication at qft verbatim on the left of the iff.
RETIRE: Unknown. A proof would need the joint spectral representation of P plus domain control that the statement does not supply; a refutation needs a from-scratch infinite-dimensional WightmanTheory (at least 3k LOC).
CARRIERS: Census carriers: BargmannHallWightmanProperty.feeds_wightman_reconstruction, cpt_implies_equal_masses_unconditional, cpt_theorem_unconditional, jost_cpt_theorem.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.borchers_wightman_hk_net (PhysProof/Physics/QFT/Axioms/HaagKastler.lean:736)
SUMMARY: This is a data axiom of an inhabited type. Model trivHK.{u}: every local algebra and the global algebra is PUnit.{u+1} → ℂ, all maps are StarAlgHom.id, and the vacuum is evaluation at the point. Truncated correlations vanish identically, so trivHK.hasMassGap Δ holds for every Δ > 0 with C = 1. Under net := fun _ => trivHK the companion gap-transfer axiom is a theorem; hk_pair_satisfiable proves the conjunction of the two types with the net as a bound variable. Downstream degeneracy: BorchersWightmanHKNetProperty qft is provable for every qft with no axiom (borchersWightmanHKNetProperty_axiom_free). The in-tree borchersWightmanHKNetProperty and wightman_to_haagKastler_unconditional therefore carry both axioms for a conclusion witnessed by a net that ignores qft.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean compiles=True
AXIOMS: trivHK_hasMassGap, hkNet_model, hkGapTransfer_model, borchersWightmanHKNetProperty_axiom_free, hk_pair_satisfiable: each [propext, Classical.choice, Quot.sound]
EXACT: noncomputable example : type_of% @PhysProof.borchers_wightman_hk_net.{u, v} := fun _ => trivHK.{u} compiles. hkNet_model : type_of% @PhysProof.borchers_wightman_hk_net.{u} compiles. example : type_of% @PhysProof.borchersWightmanHKNetProperty := @borchersWightmanHKNetProperty_axiom_free compiles.
RETIRE: About 60 lines: define the net as trivHK and prove the transfer. That relabels; the honest fix ties hk to qft (algebras acting on H, vacuum state ⟨Ω,·Ω⟩).
CARRIERS: Census carriers: borchersWightmanHKNetProperty, borchers_wightman_hk_gap_transfer, wightman_to_haagKastler_unconditional.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.borchers_wightman_hk_gap_transfer (PhysProof/Physics/QFT/Axioms/HaagKastler.lean:809)
SUMMARY: This is a claim about the opaque net, so it cannot be proved as stated. Interpreting borchers_wightman_hk_net as fun _ => trivHK makes it a theorem (hkGapTransfer_model; joint form hk_pair_satisfiable), so the pair has a model. HKTheory.hasMassGap only bounds truncated correlations, which vanish in any commutative one-point net, so the transfer is free there. The consumer property it feeds is degenerate (see borchers_wightman_hk_net).
PROBE: META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean compiles=True
AXIOMS: 'S919QFT.hk_pair_satisfiable' depends on axioms: [propext, Classical.choice, Quot.sound]; 'S919QFT.hkGapTransfer_model' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: hk_pair_satisfiable : ∃ net : (∀ {FI : Type v} [Fintype FI] [DecidableEq FI] {H : Type u} [...], WightmanTheory FI H → HKTheory.{u,u}), ∀ {FI} ... (qft), ∀ Δ, qft.hasMassGap Δ → (net qft).hasMassGap Δ. This is the gap-transfer statement verbatim with the opaque constant bound as a variable.
RETIRE: Same as the net axiom: the two retire together.
CARRIERS: Census carriers: borchersWightmanHKNetProperty, wightman_to_haagKastler_unconditional.

=== CONSISTENT_GENUINE :: PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom (PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1845)
SUMMARY: New and kernel-checked: os_hasMassGap_schwinger_two_eq_zero shows that os.hasMassGap Δ forces os.schwingerFn 2 ≡ 0. schwinger_linear holds over all functions while ∫K·f is junk-totalised, and exists_not_integrable_mul supplies a non-integrable multiplier on any positive-measure set via shrinking balls; no infinite-measure support is needed. This contradicts OsterwalderSchrader.lean:858-861 and voids the s799 claim at Reconstruction.lean:1671-1677. The two-point tie therefore holds with R = 0 for every gapped input, and os_reconstruction_axiom_iff_existence shows that at fixed FI the axiom is equivalent to ∀ Δ > 0, ∃ nontrivial WightmanTheory FI H with hasMassGap Δ. The OS input is decorative. I believe that residue is true: FI copies of the free scalar field of mass Δ (spinRep = δ) satisfy it, with σ(P₀) = {0} ∪ [Δ,∞) (Reed–Simon II §X.7). Locality holds for the open-support spacelike clause because the Pauli–Jordan distribution has finite order and f⊗g vanishes to all orders on the closed light cone.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean compiles=True
AXIOMS: exists_not_integrable_mul, os_hasMassGap_schwinger_two_eq_zero, twoPointTie_of_hasMassGap, os_reconstruction_axiom_iff_existence: each [propext, Classical.choice, Quot.sound]
EXACT: example (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI] : ∀ os Δ hΔ hos, OSReconstructionWithMassGapProperty FI os Δ hΔ hos := @PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom FI _ _ _ compiles, and that left side is the left side of os_reconstruction_axiom_iff_existence.
RETIRE: The S₂≡0 lemma and the reduction are done (about 200 lines, in the probe). What remains is constructing one nontrivial gapped Wightman theory per Δ: discharge freeScalarField's ~14 private axioms, an estimated 3–6k LOC. No Osterwalder–Schrader mathematics is needed.
CARRIERS: Census carriers: OS_massGap_implies_Wightman_massGap_unconditional, lattice_to_wightman_unconditional, lattice_to_wightman_unconditional_strong, os_reconstruction_with_mass_gap_unconditional, yang_mills_3d_mass_gap_unconditional.

=== DEGENERATE_TRUE :: PhysProof.ReflPos.OSHamiltonian_axiom (PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:548)
SUMMARY: The type is the bare function type OSHilbertSpace rp → OSHilbertSpace rp, inhabited by fun _ => id. It carries no linearity, positivity, self-adjointness or generator property, and no other axiom constrains it. The axiom's own docstring admits this ('dependency MARKER'). Separately, the docstring of the consumer OS_Hamiltonian (Reconstruction.lean:1470-1483) claims properties the type lacks.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/OSHamiltonianDegenerate.lean compiles=True
AXIOMS: 'S919QFT.osHamiltonian_model' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: example : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom := fun _ => id  -- compiles
RETIRE: Trivial: define it as fun _ => id, or delete the marker. The genuine generator with properties is the Hille–Yosida build-queue item.
CARRIERS: Census carriers: OS_Hamiltonian, ReflPos.OSHamiltonian.

=== DEGENERATE_TRUE :: PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition (PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1301)
SUMMARY: Provable from its own hypotheses. hdec bounds |S_L − S_{L+1}| uniformly in f, and _hrep makes each S_L (L ≥ 1) homogeneous, so the family is constant from L = 1 (the s803 collapse, here from _hrep alone). Hence schwinger_limit = os_1.schwingerFn and the conclusion is os_1.cluster_decomposition. The hypotheses are shown jointly instantiable (constant trivialOSTheory family). Prior art: the same proof was compiled in the s903 audit S6 (META/batch1-soundness-2026-09-08/probes/S6-schwingerfamily-3.lean); the axiom is still live.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean compiles=True
AXIOMS: 'S919QFT.cluster_decomposition_provable' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: theorem S919QFT.cluster_decomposition_provable : type_of% @PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition  -- compiles
RETIRE: About 100 lines (proof in the probe). The real defect is hdec's constant sitting outside ∀ f (prop-2026-08-10-001); after that restatement, re-test before restoring it as an axiom.
CARRIERS: Census carriers: constructInfiniteVolumeLimit, thermodynamic_limit_exists_unconditional, thermodynamic_limit_preserves_OS_unconditional, thermodynamic_limit_preserves_gap_unconditional.

=== DEGENERATE_TRUE :: PhysProof.Constructive.mathlib_debt_limit_temperedness (PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1343)
SUMMARY: Same collapse as the cluster-decomposition axiom: the limit equals os_1.schwingerFn, so the conclusion is os_1.temperedness g f hf. It is provable from its own hypotheses, which are jointly instantiable. Also proved earlier in s903 S6; still live.
PROBE: META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean compiles=True
AXIOMS: 'S919QFT.temperedness_provable' depends on axioms: [propext, Classical.choice, Quot.sound]
EXACT: theorem S919QFT.temperedness_provable : type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness  -- compiles
RETIRE: About 100 lines (shared with the cluster-decomposition proof); same hdec caveat.
CARRIERS: Same four carriers as mathlib_debt_limit_cluster_decomposition.

=== CONSISTENT_GENUINE :: PhysProof.constructive_yang_mills_existence_axiom (PhysProof/Targets/YangMillsMassGap.lean:476)
SUMMARY: The action, Euler–Lagrange and gauge inputs are decorative. clay_of_vanishing_twoPoint shows that one nontrivial gapped WightmanTheory on yangMillsFieldContent G whose diagonal two-point function vanishes discharges the conclusion for every admissible (S, D, hEL). The first three hasClassicalLimit conjuncts are the hypotheses verbatim, and the s904 SD conjunct only reads W₂(Df, g), with Df from hEL.2. I believe it is true, so not refuted: WightmanTheory has no hermiticity field, and the creation-only free field φ(f) = a†(f̃) on the finite-particle domain is nontrivial, local, covariant and gapped, with ⟨Ω, a†a†Ω⟩ = 0. The axiom therefore asserts no Yang–Mills content. Forward warning (argued, not compiled): adding a hermiticity field would make it false at S(ψ) = ½∫ψ², D = id, because SD then forces ‖φ_i(f)Ω‖² = 0. The hypotheses are non-vacuous (constant action, D = 0).
PROBE: META/s919-scope/axiom-sweep/qft-axioms/ClayInputsDecorative.lean compiles=True
AXIOMS: 'S919QFT.clay_of_vanishing_twoPoint' depends on axioms: [propext, Classical.choice, compact_simple_classification, Quot.sound]. compact_simple_classification enters only through lieDim in the field-index type of the statement, as in the axiom itself; it does not matter.
EXACT: example (hall : ∀ (G : Type u) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G], ExistsVanishingTwoPointTheory G) : type_of% @PhysProof.constructive_yang_mills_existence_axiom.{u} := fun G _ _ _ S D hEL hB hM hN => clay_of_vanishing_twoPoint G (hall G) S D hEL hB hM hN  -- compiles
RETIRE: The reduction is done (about 40 lines). What remains is a creation-only free-field WightmanTheory on Fin 4 × Fin (lieDim G), the same 3–6k LOC free-field construction as for the OS axiom. Retiring it this way would make the Clay capstones visibly about a free field.
CARRIERS: Census carriers: grand_unified_bootstrap_unconditional, grand_unified_proof_spin10_unconditional, grand_unified_proof_su5_unconditional, mass_gap_universality_unconditional, yang_mills_existence_and_mass_gap_unconditional.

EXTRA: 1. os_hasMassGap_schwinger_two_eq_zero is new and kernel-checked. Every OSTheory with hasMassGap Δ has an identically zero S₂. The cause is schwinger_linear over all functions combined with the junk-totalised ∫K·f. This refutes the s803 note at OsterwalderSchrader.lean:858-861, which says it 'needs the support of K to have infinite measure'. It also voids the s799 tie's claim (Reconstruction.lean:1671-1677) that the OS input determines the output; the s799 repair does nothing. The same mechanism probably affects OSTheory.hasMassGapWithConstant and every consumer that treats a gapped OS theory as nontrivial, e.g. the lattice_to_wightman and thermodynamic-limit gap chains. The general lemma exists_not_integrable_mul is reusable.
2. Three consumers are degenerate. BorchersWightmanHKNetProperty qft is provable axiom-free for every qft, so borchersWightmanHKNetProperty and wightman_to_haagKastler_unconditional are inflated. The same holds for the CPT chain's hypothesis: JostPointReflectionProperty is provable for every qft (jost_holds).
3. WightmanTheory has no hermiticity (field-adjoint) axiom. This hole is what keeps the Clay axiom true, through creation-only fields. Adding hermiticity would make the Clay axiom false at S = ½∫ψ², D = id; any repair of WightmanTheory must re-test the Clay axiom.
4. Docstring overclaim at Reconstruction.lean:1470-1483: OS_Hamiltonian is described as a non-negative self-adjoint generator but is the bare OSHamiltonian_axiom marker.
5. All probes compile (rc 0, 0 errors) and are listed in META/s919-scope/axiom-sweep/qft-axioms/NOTES.md. No tracked file was modified.

--- VERIFY PhysProof.wightman_forward_tube_analyticity_axiom (PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781; property def WightmanForwardTubeProperty :538) confirmed=True exact=True recompiled=True
ISSUES: Verdict: I tried to refute the scout's DEGENERATE_TRUE claim and could not, so the claim stands. Details:
(1) I copied the scout probe unchanged to META/s919-scope/axiom-sweep/qft-axioms-verify/ForwardTubeScoutCopy.lean and recompiled it with probe.sh. It compiles. Its axiom closure is the kernel three: propext, Classical.choice, Quot.sound.
(2) I wrote an independent probe, META/s919-scope/axiom-sweep/qft-axioms-verify/ForwardTubeVerify.lean. It compiles with no errors and contains no sorry, admit or native_decide. It checks five things:
  (a) The scout's proof works with explicit universes. `example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom.{u, v} := @fwd_tube_provable.{u, v}` compiles. The axiom's level params are [u_1, u_2] for FieldIndex and H, confirmed with `#check` under pp.universes.
  (b) The scout's own type_of% form also compiles.
  (c) A verbatim, fully unfolded copy of the def body is proved (`fwd_tube_unfolded`). The same verbatim copy is also inhabited by `PhysProof.wightman_forward_tube_analyticity_axiom qft`, which checks the copy against the original.
  (d) A meta #eval instantiates the axiom's type and the proof's type at the same level params. They are syntactically equal (`==` true) and definitionally equal.
  (e) The statement is more degenerate than the scout said. The origin `fun _ => 0` is not in the open forward tube (`origin_not_in_tube`). So the clause `F 0 = ‖Ω‖²` says nothing about F on the tube. `fwd_tube_with_zero_on_tube` gives an F that is 0 everywhere on the tube and still satisfies the property.
  `#print axioms` for fwd_tube_provable, fwd_tube_unfolded, fwd_tube_with_zero_on_tube and origin_not_in_tube gives only the kernel three. No project axiom appears.
(3) Refutation routes tried, all failed:
  - Universe mismatch: none.
  - Instance or implicit-binder mismatch: none, since the types are syntactically equal.
  - Weaker conclusion: none, since the verbatim unfolded body is proved.
  - Hidden sorry or native_decide: none.
  - Wrong degeneracy claim: no. `qft` enters the statement only through ‖qft.vacuum‖². F is never tied to `qft.smearedWightmanFunction`. The point where F's value is fixed lies outside the domain where analyticity is required.
(4) The axiom's own docstring (CPTTheorem.lean ~:762 and ~:510) names the constant witness and declines to use it. The defect is therefore in the statement, not a missing proof.
Notes are in META/s919-scope/axiom-sweep/qft-axioms-verify/NOTES.md. Fixes that would count as honest: replace the axiom with a theorem and label it degenerate, or restate WightmanForwardTubeProperty so F's boundary values are tied to qft.smearedWightmanFunction.

--- VERIFY PhysProof.ReflPos.OSHamiltonian_axiom (PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:548) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's DEGENERATE_TRUE verdict, so it is confirmed.

1. Recompile. I copied the scout probe to META/s919-scope/axiom-sweep/qft-axioms-verify/OSHamiltonianDegenerateRecopy.lean (namespace renamed) and ran it through probe.sh. It compiles with rc 0. It contains no sorry, admit or native_decide. The closure of `osHamiltonian_model` is [propext, Classical.choice, Quot.sound].

2. My own exact-statement check is META/s919-scope/axiom-sweep/qft-axioms-verify/OSHamiltonianExactCheck.lean, which compiles clean.
   - I copied the statement verbatim as `(rp : ReflectionPositive) → OSHilbertSpace rp → OSHilbertSpace rp` and checked it against the original in both directions: `noncomputable example : Stmt := @OSHamiltonian_axiom` and `type_of% @OSHamiltonian_axiom = Stmt := rfl`.
   - The model `fun _ x => x` typechecks against both the verbatim copy and the `type_of%` form. Its closure is only the three kernel axioms, which come from the Mathlib Completion/SeparationQuotient instances inside OSHilbertSpace. No project axiom appears.
   - A meta check shows the constant is an axiomInfo with levelParams = [] and is not unsafe. `OSHilbertSpace : Type` is concrete, so there is no universe or instance slack between the model and the axiom.

3. Nothing else constrains the axiom. I scanned the environment of ReflectionPositivity plus Reconstruction. No constant's TYPE mentions OSHamiltonian_axiom, ReflPos.OSHamiltonian or PhysProof.OS_Hamiltonian. Only the VALUES of those two definitions use it. A source grep finds just one other mention, in DensityOperator.lean at lines 1123 and 1201, and both are docstring prose. So the identity model extends to the whole library, and the axiom is conservative.

4. The degeneracy claim is correct. The name and docstring promise a generator of Euclidean time translations that is H ≥ 0, self-adjoint, with e^{-tH} = T_t. The type is a bare endofunction. The axiom's own 2026-06-11 honesty note admits it is "inhabited by `id`" and a "dependency MARKER". The scout's second point also holds: the docstring of the consumer OS_Hamiltonian (Reconstruction.lean:1470-1478) still claims "densely-defined, non-negative, self-adjoint" and e^{-τH} = T_τ, properties the type does not carry. That is a docstring defect, not a soundness problem.

5. One labelling note. CONSISTENT_BY_CONSTRUCTION, with the identity map as the model, fits equally well. DEGENERATE_TRUE is the sharper label because the gap between the type and the name is the finding.

6. Retirement caveat, which the scout also gives. Replacing the axiom with `def := fun _ => id` would make `OSHamiltonian = id` provable downstream, which is false in spirit. The honest retirement is to delete the marker or give the type its generator properties (the Hille-Yosida build-queue item).

Notes are appended to META/s919-scope/axiom-sweep/qft-axioms-verify/NOTES.md.

--- VERIFY PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's DEGENERATE_TRUE verdict.

What I checked:
- I read the axiom at PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1301. I followed every definition its statement mentions: FiniteVolumeSchwingerFamily (one field), schwinger_limit (limUnder), familyReproducedByOSTheory, and OSTheory.schwinger_linear and OSTheory.cluster_decomposition. I also followed translateLastBlock and SchwingerFunction, which are in PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean.
- Both source files are clean in git, and their oleans are newer than the sources, so the probe did not read stale oleans.

The recompile:
- I copied the scout's probe to META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoClusterRecheck.lean, renaming the namespace to S919QFTV, and added independent checks.
- It compiled through probe.sh with no errors or warnings. The file contains no sorry, admit or native_decide.

Exact-statement checks, in both directions:
- I wrote a separate theorem, S919QFTV.cluster_verbatim, whose binders and conclusion are copied word for word from lines 1301-1324. Its closing proof is different from the scout's: it destructures os1.cluster_decomposition and rewrites each limit by hand with rw [key n, key k, key (n-k)], with no simp.
- `example : type_of% @…mathlib_debt_limit_cluster_decomposition := @S919QFTV.cluster_verbatim` compiles.
- `example : <verbatim statement> := @…mathlib_debt_limit_cluster_decomposition` compiles.
- So the proved statement is the axiom's exact elaborated type. Instances, universes, implicit arguments and the hk-dependent translateLastBlock argument cannot differ.

The degeneracy is now a compiled theorem:
- S919QFTV.hyps_force_constant_family proves that hdec (bounded uniformly over f) plus _hrep (each S_L for L ≥ 1 is an OSTheory.schwingerFn, so it is homogeneous by schwinger_linear) force S_L = S_1 for every L ≥ 1.
- Hence schwinger_limit equals os_1.schwingerFn, and the conclusion is just os_1.cluster_decomposition.
- The Glimm-Jaffe 18.4 uniform-cluster-radius problem that the docstring describes never comes up. The degeneracy is in the hypotheses; the conclusion does mention the limit, as it should.
- The non-vacuity example (a constant family built from trivialOSTheory) also compiles, so the proof is not an artefact of an uninhabited binder.

What this does not change: the axiom is still live in the library. This result shows it is provable from its own hypotheses, which makes it a statement defect rather than real debt. The fix belongs in hdec, which is already queued as prop-2026-08-10-001 according to the scout's notes.

The verdict is appended to META/s919-scope/axiom-sweep/qft-axioms-verify/NOTES.md.

--- VERIFY PhysProof.Constructive.mathlib_debt_limit_temperedness (PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1343) confirmed=True exact=True recompiled=True
ISSUES: I tried to refute the scout's claim and could not. The DEGENERATE_TRUE verdict is confirmed.

(1) I copied the scout's probe to META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoTemperednessScoutCopy.lean, renamed its namespace to S919QFTTempCopy, and recompiled it with probe.sh. It compiles with no errors and contains no sorry, admit or native_decide. `S919QFTTempCopy.temperedness_provable : type_of% @…mathlib_debt_limit_temperedness` checks.

(2) I wrote an independent probe, META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoTemperednessVerify.lean, which also compiles:
- `#print` confirms the declaration is a live `axiom` with the expected elaborated type.
- `S919QFTVerify.temperedness_verbatim` copies the source binders verbatim. Three anchors tie it to the axiom: `example : <verbatim> := @axiom`, `example : type_of% @axiom := @temperedness_verbatim`, and `type_of% @axiom = type_of% @temperedness_verbatim := rfl`. So there is no mismatch in universes, implicit arguments or instances.
- It proves the statement by a second route that does not use homogeneity or the collapse. `limit_close_to_one` gives |S_1(φ) − S_∞(φ)| ≤ C/(1−e^{−m}) uniformly in φ (geometric_cauchy_bound at L=0, then le_of_tendsto'). `temperedness_route2 : type_of% @axiom` then takes M := M₁ + C/(1−e^{−m}), where M₁ comes from os_1.temperedness. This route uses `_hrep` only at L=1.

(3) The degeneracy claim is correct, and the second route shows it holds even more broadly. The constant C in `hdec` is quantified outside `∀ f`. That alone puts the "limit" within a fixed bounded distance of S_1, uniformly in the test function. With `_hrep` and OSTheory.schwinger_linear it is exactly S_1 (the scout's route; the in-tree theorem schwinger_limit_eq_volume_one reaches the same result from the mass-gap hypothesis hgap). The Reed–Simon §V.3 uniform-seminorm content the docstring claims is never used.

(4) The hypotheses can all be satisfied together: the constant trivialOSTheory family satisfies both `hdec` and `_hrep`, so the provability does not come from an empty binder.

(5) No project axioms appear in any closure; see print_axioms_seen for the full list. The axiom is still live and is consumed at ThermodynamicLimit.lean:1442 (constructInfiniteVolumeLimit).

Verdict notes are appended to META/s919-scope/axiom-sweep/qft-axioms-verify/NOTES.md.

######## GROUP free-scalar

=== REFUTED :: PhysProof.freeScalarField_spectralCondition_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:890)
SUMMARY: Refuted jointly, and kernel-checked. Four other axioms of the family (covariance, vacuum_invariant, translations_generated, jointSpectralMeasure) together with spectralCondition derive False. Mechanism: massShellRestrictionFn evaluates Mathlib's e^{-2πi<x,ξ>} transform on the FORWARD shell (ω_p,p). Time-translating f therefore multiplies f̃ by exp(-2πi t ω_p) (massShellRestrictionFn_timeShift). Covariance at Ω plus vacuum invariance FORCES U(te0) a†(f̃)Ω = a†(e^{-2πitω}f̃)Ω. With the in-house Stone convention U(t)=e^{itA}, ψ=a†(f̃)Ω lies in the generator domain with Aψ = a†(-2πωf̃)Ω (proved by L² dominated convergence plus the isometry <a†(a)Ω,a†(b)Ω> = <a,b>). translations_generated makes P0 extend A, so Re<P0ψ,ψ> = -2π∫ω|f̃|² ≤ -2πm‖f̃‖² < 0. spectralCondition on S = {p | p0 < 0} ⊆ V+ᶜ kills the P0-marginal on (-∞,0), and the RepresentsBW first-moment tie then gives Re<P0ψ,ψ> ≥ 0. Every model of the other four axioms has negative-energy time translations, so spectralCondition is the false claim. The root cause is the sign convention in the def massShellRestrictionFn: it should evaluate at (-ω_p,p) or use the inverse transform.
PROBE: META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean compiles=True
AXIOMS: free_scalar_spectral_sign_inconsistent: [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]. free_scalar_axioms_derive_false: the same four plus freeScalarField_{covariance, energyMomentumOp, jointSpectralMeasure, momentum_selfAdjoint, poincareRep, spectralCondition, translations_generated, vacuum_invariant}_axiom. Supporting lemmas massShellRestrictionFn_timeShift, L2_quot_tendsto, re_inner_K_neg and re_offDiag_id_nonneg are pure kernel.
EXACT: The hypothesis-form theorem free_scalar_spectral_sign_inconsistent takes verbatim copies of the five statements over arbitrary U, P, hsa and JS. The live theorem free_scalar_axioms_derive_false applies it to the private axioms themselves, opened with `open private ... from ScalarField`. That application only type-checks if every copied hypothesis matches the original's elaborated type. A third theorem, freeScalarField_wightman_derives_false, derives False from the fields of the WightmanTheory value freeScalarField m hm.
RETIRE: Fix the def, not the axiom. Change massShellRestrictionFn to evaluate 𝓕f at (-ω_p, p), or use 𝓕⁻. The change is about 5 lines. It needs a re-check of massShellRestriction_nonzero (it uses the point (m,0,0,0)) and of twoPoint/isWightman, which are sign-agnostic. After the fix the axiom becomes CONSISTENT_GENUINE (positive-energy second quantisation). Note that the resulting gap is 2πm under Mathlib's 2π normalisation.
CARRIERS: bosonGramPerm_cons_laplace is FockSpace's inner-product debt. It enters through creation_adjoint/ccr_vacuum in inner_oneP and is not the axiom under test. The sibling sweep fock-boson-laplace found it PROVABLE_AS_STATED, so retiring it would make the hypothesis-form refutation pure kernel. Contagion: OS_reconstruction_unconditional (Reconstruction.lean:1552) and hydrogen_hamiltonian_selfadjoint_unconditional (SchrodingerEquation.lean ~449) are both inhabited by freeScalarField 1 one_pos, so their closures rest on this jointly inconsistent axiom set.

=== CONSISTENT_GENUINE :: PhysProof.freeScalarField_covariance_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:1112)
SUMMARY: True for a model. Let Γ(u) be the second quantisation of (u(a,A)h)(p) = e^{-2πi<a,ι(p)>} h(φ_Λ p), where ι(φ_Λ p) = Λᵀι(p) and Λᵀ = ηΛ⁻¹η ∈ SO+(1,3) preserves the forward shell and dΩ. Then (g·f)~ = u(g)f̃ for every real Schwartz f, so Γ(u) satisfies covariance on the finite-particle domain. The time-shift case is kernel-checked as massShellRestrictionFn_timeShift. This is the axiom that FORCES the negative-energy sign and so drives the spectralCondition refutation. It is not false by itself: Γ(u) is the physical field conjugated by the antiunitary Γ(J), (Jh)(p) = conj h(-p).
PROBE: META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean compiles=True
AXIOMS: n/a (consistency verdict; the axiom appears in the closure of free_scalar_axioms_derive_false)
EXACT: The verbatim hypothesis copy hcov in free_scalar_spectral_sign_inconsistent is checked against the axiom by the live application in free_scalar_axioms_derive_false. The elaborated type is printed in TypesCheck.out.
RETIRE: Charter Layer 8 second quantisation (Γ of a one-particle unitary rep on the in-house Bose Fock space, plus the Lorentz action on the shell). Estimated 1500-3000 LOC.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_translations_generated_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:1153)
SUMMARY: energyMomentumOp is a fresh constant, so take P_μ := G_μ.generator, where G_μ is the strongly continuous group t ↦ U(t e_μ). This holds for the Γ(u) model, and the two-sided IsExtensionOf is then rfl-grade. It is the link that ties P0 to the covariance-forced negative sign in the refutation. It is not false itself.
PROBE: META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean compiles=True
AXIOMS: n/a (consistency verdict)
EXACT: The verbatim hypothesis copy htrans is checked against the axiom by the live application in free_scalar_axioms_derive_false.
RETIRE: It discharges once poincareRep is a real strongly continuous construction: define energyMomentumOp as the generators. About 100-200 LOC on top of second quantisation.
CARRIERS: 

=== CONSISTENT_GENUINE :: PhysProof.freeScalarField_jointSpectralMeasure_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:883)
SUMMARY: This is data, a JointSpectralMeasureB carrying per-component RepresentsBW marginal ties. The joint spectral theorem guarantees it exists for the four strongly commuting self-adjoint translation generators: SNAG, Reed–Simon Vol. I Thm VIII.6. Its RepresentsBW tie pins the P0-marginal uniquely, which is what lets spectralCondition bite.
PROBE: META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean compiles=True
AXIOMS: n/a
EXACT: Supplied as the value JS in the live application. Its type JointSpectralMeasureB (energyMomentumOp) (momentum_selfAdjoint) is printed in TypesCheck.out.
RETIRE: Joint spectral theorem for 4 commuting self-adjoint operators on top of the in-house spectral_theoremB: product PVM on ℝ⁴ from commuting marginals. Estimated 1000-2000 LOC.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_vacuum_invariant_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:819)
SUMMARY: Satisfied by the trivial rep U g = 1 (kernel-checked, TrivialRepModel.lean) and jointly by Γ(u). It is used in the spectral refutation but holds in Γ(u), so it is not the false axiom.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_* : [propext, Classical.choice, Quot.sound]
EXACT: The trivRep_vac statement copies the axiom with U := trivRep. The axiom's own type is checked via the live application in SpectralSign.lean and printed in TypesCheck.out.
RETIRE: rfl-grade once poincareRep is Γ(u) (Γ(u) fixes the vacuum sector).
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_poincareRep_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:796)
SUMMARY: A fresh data constant PoincareCover → (H →L[ℂ] H). It is inhabited alone by fun _ => 1, and jointly with covariance and vacuum_unique by the Γ(u) model.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_mul / trivRep_unitary / trivRep_domain : [propext, Classical.choice, Quot.sound]
EXACT: Type printed in TypesCheck.out. trivRep has the same type.
RETIRE: Second quantisation Γ(u) (Layer 8). Estimated 1500-3000 LOC, shared with covariance.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_poincareRep_mul_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:800)
SUMMARY: Satisfied by the trivial rep (trivRep_mul, kernel-checked) and by Γ(u), because u is a representation: g ↦ g·f is a left action and the restriction is injective on a dense set.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_mul: [propext, Classical.choice, Quot.sound]
EXACT: An `example : <verbatim statement> := freeScalarField_poincareRep_mul_axiom m hm` compiles. trivRep_mul is the same statement with U := trivRep.
RETIRE: Follows from Γ functoriality once Γ(u) exists.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_poincareRep_one_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:807)
SUMMARY: Satisfied by the trivial rep (trivRep_one := rfl) and by Γ(u).
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_one is rfl (kernel three)
EXACT: An `example := (freeScalarField_poincareRep_one_axiom m hm : <verbatim statement>)` compiles. trivRep_one is the copy at U := trivRep.
RETIRE: Follows from Γ functoriality.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_poincareRep_unitary_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:811)
SUMMARY: Satisfied by the trivial rep (trivRep_unitary) and by Γ(u), since u is unitary because dΩ is Lorentz invariant.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_unitary: [propext, Classical.choice, Quot.sound]
EXACT: An `example := (freeScalarField_poincareRep_unitary_axiom m hm : <verbatim>)` compiles. trivRep_unitary is the copy at U := trivRep.
RETIRE: Follows from Γ(u) unitarity.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_poincareRep_domain_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:955)
SUMMARY: Satisfied by the trivial rep (trivRep_domain) and by Γ(u), which acts sector-wise and so preserves finite-particle states.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: trivRep_domain: [propext, Classical.choice, Quot.sound]
EXACT: An `example := (freeScalarField_poincareRep_domain_axiom m hm : <verbatim>)` compiles. trivRep_domain is the copy at U := trivRep.
RETIRE: rfl-grade with a sector-wise Γ(u), as its docstring says.
CARRIERS: 

=== CONSISTENT_GENUINE :: PhysProof.freeScalarField_vacuum_unique_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:827)
SUMMARY: Fails for the trivial rep, which is why the trivial model is excluded jointly. It holds for Γ(u): on sector n ≥ 1, time translation acts by multiplication with exp(-2πi t Σω_{p_j}), where Σω ≥ nm > 0. So no nonzero invariant vector exists outside the vacuum sector. It is not degenerate: the conclusion mentions the vacuum and quantifies over all invariant ψ.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TypesCheck.lean compiles=True
AXIOMS: n/a
EXACT: Elaborated type printed in TypesCheck.out. No refutation or proof claimed.
RETIRE: Needs Γ(u) plus sector-wise multiplication-operator analysis (Fock sectors as L² functions). Estimated 500-1000 LOC beyond Γ.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_energyMomentumOp_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:834)
SUMMARY: A fresh data constant Fin 4 → UnboundedOperator H. idOp inhabits it, as kernel-checked together with self-adjointness. Jointly it is the four translation generators of Γ(u).
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: kernel three
EXACT: `example : ∃ P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm), ∀ μ, (P μ).IsSelfAdjoint` compiles, witnessed by UnboundedOperator.idOp. The type is printed in TypesCheck.out.
RETIRE: Define it as the generators once poincareRep is constructed.
CARRIERS: 

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.freeScalarField_momentum_selfAdjoint_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:839)
SUMMARY: Alone it is satisfied by idOp with idOp_isSelfAdjoint (kernel-checked). Jointly it is Stone's theorem: the generator of a strongly continuous unitary group is self-adjoint.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TrivialRepModel.lean compiles=True
AXIOMS: kernel three
EXACT: Same existential example as for energyMomentumOp. The type is printed in TypesCheck.out.
RETIRE: Follows from the in-house Stone layer once P_μ := generator.
CARRIERS: 

=== CONSISTENT_GENUINE :: PhysProof.freeScalarField_separable_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:791)
SUMMARY: True, and routine rather than deep. L²(ℝ³, dΩ) is separable by Mathlib's Lp.SecondCountableTopology instance. The finite symmetric tensors over a countable dense set are dense in Sym[ℂ]^n h under the Gram-permanent norm. Completions of separable spaces are separable (Mathlib separableSpace_completion). The ℓ² sum of countably many separable spaces is separable (in-house, about 100 LOC). The proof is not cheap, so I did not attempt it.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TypesCheck.lean compiles=True
AXIOMS: n/a
EXACT: Elaborated type printed in TypesCheck.out: ∀ m hm, SeparableSpace (ScalarFockSpace m hm). Nothing is degenerate: it is the genuine Fock space.
RETIRE: Estimated 400-700 LOC in-house: a symmetric-power norm continuity bound in the factors, plus an lp separability lemma.
CARRIERS: 

=== CONSISTENT_GENUINE :: PhysProof.freeScalarField_locality_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:1168)
SUMMARY: A closed statement about the concrete segalFieldFn, with no opaque constant. It is TRUE. On the finite-particle domain the CCR give [φ(f),φ(g)] = 2i Im<f̃,g̃>, and <f̃,g̃> = ∫∫f(x)g(y)D(x−y) with D(z) = ∫e^{2πi<z,ι(p)>}dΩ, a conjugated Δ+. Im D is the Pauli–Jordan function, supported in the closed light cone. The pointwise hypothesis {f≠0}×{g≠0} spacelike gives an open spacelike difference set, and the smeared test function vanishes to all orders on the cone. The sign defect does not matter here because spacelike separation is T-invariant. Not vacuous: small balls at spacelike separation satisfy the hypothesis.
PROBE: META/s919-scope/axiom-sweep/free-scalar/TypesCheck.lean compiles=True
AXIOMS: n/a
EXACT: Elaborated type printed in TypesCheck.out. The (-,+,+,+) lorentzInner > 0 really is spacelike: checked against Convention.lean:187 and the forwardLightCone docstring.
RETIRE: Real analysis of the Pauli–Jordan distribution: Lorentz invariance of dΩ and the support of a finite-order distribution. Estimated 1500-3000 LOC in-house.
CARRIERS: 

=== UNDETERMINED :: PhysProof.spectralPVM_exists_axiom (PhysProof/Analysis/SpectralTheory/PVMBridge.lean:565)
SUMMARY: There is no kernel probe either way. My assessment is that it is FALSE in ZFC, not independent. It is not provable: instantiate at H = L²[0,1], T = multiplication by x, and S ↦ ‖E(S)1‖² becomes a σ-additive extension of Lebesgue measure to all subsets, which CH refutes (Banach–Kuratowski/Ulam). It is also refutable in ZFC (paper argument): (1) stepApprox convergence gives T = ∫λ dE_B on all of H, so E_B is compactly supported and, by bounded spectral uniqueness, E(B) = M_{1_B}; (2) proj_inter on arbitrary sets makes every E(S) commute with every M_{1_B}, so E(S) is in L^∞' = L^∞ and E(S) = M_{1_{W(S)}}; (3) S ↦ [W(S)] is then a σ-homomorphism from P([0,1]) onto the Lebesgue measure algebra that is the identity on Borel sets, so its kernel N is a σ-complete ideal with P([0,1])/N ≅ the random algebra; (4) Gitik–Shelah 1989 (Israel J. Math. 68:129–160) says no σ-complete ideal over a set has quotient forcing isomorphic to random-real forcing. So the 'independent / consistent relative to a measurable' framing is too weak. A PVM forces a homomorphism into the SEPARABLE measure algebra. A kernel refutation would need Gitik–Shelah, which is out of reach.
PROBE: META/s919-scope/axiom-sweep/free-scalar/PVMExistsStatement.lean compiles=True
AXIOMS: PVMExistsStatement example (commuting projections): kernel three; no theorem about the axiom itself is claimed
EXACT: The probe prints the elaborated type: ∀ {H : Type u} [...] (T : BoundedSelfAdjoint H), ∃ E : ProjectionValuedMeasure H, ∀ x, Tendsto (fun n => E.stepApprox (↑·) n x) atTop (𝓝 (T x)). It also prints ProjectionValuedMeasure, which has all-sets proj_inter and proj_iUnion_disjoint, and kernel-checks that all E.proj S commute (step 2's hypothesis). Steps 1, 3 and 4 are not formalised.
RETIRE: Cheap: delete the axiom, spectralPVM_exists, spectralPVM and constructSpectralPVM, or migrate them to the proved BorelPVM tie (RMKSpectral.boundedBorelPVM_tie). This is the deletion its docstring already plans. Also correct the 'independent' prose in PVMBridge.lean:497-525 and SpectralMeasure.lean:262-280.
CARRIERS: Its consumer chain spectralPVM_exists → spectralPVM → constructSpectralPVM ends in the hypothesis of a refutation artifact (per its docstring), so no live claim depends on it.

EXTRA: 1. The headline is a kernel-checked JOINT INCONSISTENCY of the free-scalar axiom family. Probe META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean (exit 0, about 540 lines, no sorry, output in SpectralSign.out). The hypothesis form free_scalar_spectral_sign_inconsistent has closure [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]. bosonGramPerm_cons_laplace is the Fock inner-product debt, and the sibling sweep found it PROVABLE_AS_STATED. Two live forms also derive False: free_scalar_axioms_derive_false and freeScalarField_wightman_derives_false (the latter from the WightmanTheory value freeScalarField m hm). The defect is a SIGN convention in the def massShellRestrictionFn: Mathlib's e^{-2πi<x,ξ>} is evaluated on the forward shell, so the covariance-forced time generator has negative energy. This is not the Memℓp domain-escape mechanism. The repair is in the def: evaluate at (-ω_p,p) or use 𝓕⁻. 2. Contagion: OS_reconstruction_unconditional (Physics/QFT/Axioms/Reconstruction.lean:1552, '∃ nontrivial WightmanTheory') and hydrogen_hamiltonian_selfadjoint_unconditional (Physics/Quantum/SchrodingerEquation.lean ~449) are inhabited by freeScalarField 1 one_pos. Their closures therefore rest on an inconsistent axiom set. 3. Even after the sign fix, Mathlib's 2π normalisation makes the physical gap 2πm, not m. freeScalarField_massGap's target hasMassGap m (restated at Targets/YangMillsMassGap.lean:839) would be satisfiable but not sharp. 4. The Memℓp domain-escape mechanism suggested in the task does not make any remaining axiom false. Every remaining Fock-operator statement is restricted to scalarFPDomain since s904, and the trivial-rep and Γ(u) models satisfy the fresh-constant axioms (TrivialRepModel.lean, kernel three). 5. spectralPVM_exists_axiom: by the reduction to Gitik–Shelah 1989 it is ZFC-false, not independent. The project prose in PVMBridge.lean:497-525 and Analysis/UnboundedOperator/SpectralMeasure.lean:262-280 ('consistent only relative to a measurable cardinal') understates this for PVMs that represent continuous-spectrum operators. The citation scope was confirmed only at abstract level via web search: https://cris.huji.ac.il/en/publications/forcings-with-ideals-and-simple-forcing-notions/. 6. All probes and NOTES.md are in META/s919-scope/axiom-sweep/free-scalar/. No tracked file was modified, nothing was built, committed or emitted.

--- VERIFY PhysProof.freeScalarField_spectralCondition_axiom (PhysProof/Physics/QFT/FreeField/ScalarField.lean:890) confirmed=True exact=True recompiled=True
ISSUES: CONFIRMED as a JOINT refutation, kernel-checked. The single-axiom attribution is not supported, and that should be fixed in the record.

(1) Recompile. A verbatim copy (META/s919-scope/axiom-sweep/free-scalar-verify/SpectralSignRecheck.lean) gives EXIT 0. Its output matches the scout's .out except for the file path. The probe has no sorry, admit or native_decide. The oleans of ScalarField, FockSpace and every spectral/Stone/Wightman dependency are newer than their sources, and those sources are unmodified in git.

(2) Independent exact-statement checks (SpectralCondAttribution.lean, EXIT 0). I wrote fresh verbatim copies of the :819, :883, :890, :1112 and :1153 statements.
- Each copy is checked with `type_of% @ax = ∀ m hm, Stmt m hm := rfl`.
- A MetaM check finds each private constant by suffix (exactly one candidate each), confirms it is an axiomInfo, and confirms the stored type is alpha-equal to the copy (structuralMatch=true for all five).

(3) Live negation of the exact statement. `spectralCondition_stmt_refuted_by_rest : ¬ SpecCondStmt m hm` has the closure kernel three + bosonGramPerm_cons_laplace + covariance, energyMomentumOp, jointSpectralMeasure, momentum_selfAdjoint, poincareRep, translations_generated, vacuum_invariant. The spectralCondition axiom is absent from it.

(4) A MetaM walk of the hypothesis-form proof term shows all 10 binders are used, hspec included.

(5) The only non-kernel axiom in the hypothesis-form closure is bosonGramPerm_cons_laplace. The sibling verifier proved its exact statement with the closure [propext, Classical.choice, Quot.sound] (fock-boson-laplace-verify/BosonLaplaceIndependent.out). So it is not the source of False.

(6) I checked by hand that the remaining axioms are consistent on their own, so spectralCondition is genuinely implicated.
- The PoincareCover semidirect-product multiplication and poincareActTestFn form a genuine left action.
- massShellMeasure = d³p/(2ω) is Lorentz-invariant.
- I re-derived (g·f)~ = u(g)f̃ in the scout's model Γ(u_Θ), for both the translation and the Lorentz parts.

ATTRIBUTION CAVEAT.
- The same derivation kernel-refutes covariance's exact statement from the rest (`covariance_stmt_refuted_by_rest`, whose closure excludes the covariance axiom and includes spectralCondition). The same holds for translations_generated (`translations_stmt_refuted_by_rest`).
- So the kernel shows only that {vacuum_invariant, covariance, translations_generated, jointSpectralMeasure, spectralCondition} are jointly inconsistent.
- spectralCondition's text is W3 verbatim and mentions only opaque constants. On its own it is satisfiable, e.g. P = 0 with the PVM at 0 ∈ forwardLightCone. I did not kernel-check this.
- The scout's own repair (the sign of `def massShellRestrictionFn`) changes the elaborated statement of covariance through segalFieldFn and leaves spectralCondition's statement unchanged.
- Recommendation: record this as REFUTED-jointly with covariance as co-refuted and the def as the repair site, not as "spectralCondition is the false claim".

Probe paths:
- META/s919-scope/axiom-sweep/free-scalar-verify/SpectralSignRecheck.lean (.out)
- META/s919-scope/axiom-sweep/free-scalar-verify/SpectralCondAttribution.lean (.out). It needs `set_option Elab.async false` for the V5 meta walk.

Notes: META/s919-scope/axiom-sweep/free-scalar-verify/NOTES.md.

######## GROUP targets-meta

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.IsDefEq (PhysProof/Foundations/Metatheory/Soundness.lean:180)
SUMMARY: This is a Prop-valued constant, not a proposition. Its type VEnv → Nat → VCtx → VExpr → VExpr → VExpr → Prop is inhabited by fun _ => False. Two relations satisfy all five property axioms at once (closedN', weakN, isType, uniq, typeCheck_sound). One is the empty relation (isDefEqTheory_empty). The other is the relation 'e, e' and α are all closed in ctx' (isDefEqTheory_closed). Nothing else in the tree constrains IsDefEq.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: isDefEqTheory_empty: [propext]; isDefEqTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: example : type_of% @IsDefEq := fun _ _ _ _ _ _ => False compiles. Joint models are checked through IsDefEqTheory, and its fidelity to the live axioms is checked by `example : IsDefEqTheory IsDefEq := ⟨IsDefEq.closedN', IsDefEq.weakN, IsDefEq.isType, IsDefEq.uniq, typeCheck_sound⟩`.
RETIRE: A def := False or a def := closedRel would turn all five property axioms into theorems, but degenerate ones. A faithful retirement needs an in-house port of Lean4Lean's IsDefEq inductive together with WF-hypothesis restatements; see the closedN' entry.
CARRIERS: IsDefEq is used only inside Soundness.lean. DigitalPhysicsBootstrap.lean:1022 mentions HasType inside a hypothesis only, so it is not a carrier.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.IsDefEq.closedN' (PhysProof/Foundations/Metatheory/Soundness.lean:204)
SUMMARY: Two models satisfy it: the empty relation and the closedness relation. It is not provable, because the total relation violates it (closedN'_fails_total). It is FALSE under its intended reading. It drops Lean4Lean's environment well-formedness hypothesis, and PhysProof's VEnv has no WF field. So any relation closed under Lean4Lean's T-CONST rule (constDF) violates the closedN' schema. The counterexample environment has one constant whose declared type is the open term bvar 0 (closedN'_schema_refutes_TConst). Live form: IsDefEq.closedN' plus T-CONST for IsDefEq derives False (isDefEq_TConst_yields_false). The planned discharge, 'make IsDefEq Lean4Lean's inductive', would therefore make the system inconsistent unless WF/OnCtx/CtxClosed hypotheses are added first.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: closedN'_fails_total: [propext]; closedN'_schema_refutes_TConst: [propext]; isDefEq_TConst_yields_false: [propext, PhysProof.Metatheory.IsDefEq, PhysProof.Metatheory.IsDefEq.closedN']
EXACT: The first component of `example : IsDefEqTheory IsDefEq := ⟨IsDefEq.closedN', ...⟩` elaborates against the live axiom. isDefEq_TConst_yields_false applies IsDefEq.closedN' itself.
RETIRE: To retire it honestly, first add a VEnv.WF (or Ordered) hypothesis plus CtxClosed, then prove it by induction over a ported IsDefEq. That needs the Lean4Lean Typing/Lemmas port, roughly 1-2k LOC for closedN and weakN.
CARRIERS: No in-tree theorem consumes it.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.IsDefEq.weakN (PhysProof/Foundations/Metatheory/Soundness.lean:229)
SUMMARY: Two models satisfy it: the empty relation and the closedness relation, using the monotonicity of VExpr.Closed. With an uninterpreted IsDefEq it is not provable. Weakening at the outer end (ctx ++ ctx') is plausibly true for Lean4Lean's relation even without WF, but this was not checked.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: isDefEqTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the second component of the IsDefEqTheory IsDefEq fidelity example.
RETIRE: It rides with the Lean4Lean port.
CARRIERS: No in-tree consumer.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.IsDefEq.isType (PhysProof/Foundations/Metatheory/Soundness.lean:246)
SUMMARY: Two models satisfy it: the empty relation and the closedness relation. In Lean4Lean, isType needs env.WF and OnCtx. Without those hypotheses it is false for the intended relation: an ill-typed constant type gets a typing judgment through T-CONST. That failure is not kernel-checked here, because showing non-derivability needs the full inductive. Consistent only because IsDefEq is uninterpreted.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: isDefEqTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the third component of the IsDefEqTheory IsDefEq fidelity example.
RETIRE: Needs a WF/OnCtx restatement plus a port of Lean4Lean's HasType.isType.
CARRIERS: No in-tree consumer.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.IsDefEq.uniq (PhysProof/Foundations/Metatheory/Soundness.lean:280)
SUMMARY: Two models satisfy it: the empty relation and the closedness relation, where u := zero works for every pair. With an uninterpreted IsDefEq it is not provable. Lean4Lean's uniq needs WF env and OnCtx hypotheses, which are missing here, so as stated it is consistent only because IsDefEq is uninterpreted.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: isDefEqTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the fourth component of the IsDefEqTheory IsDefEq fidelity example, with HasType unfolded through the abbrev.
RETIRE: Lean4Lean's Uniq development is large: about 3-5k LOC in-house plus the WF restatement.
CARRIERS: No in-tree consumer.

=== DEGENERATE_TRUE :: PhysProof.Metatheory.typeCheck_sound (PhysProof/Foundations/Metatheory/Soundness.lean:322)
SUMMARY: Provable as stated without the axiom. The local typeCheck is the constant .outOfFuel stub, so the hypothesis typeCheck .. = .accepted is false. The statement says nothing about a real checker, and the file's own docstrings (Soundness:316-321, VExpr:345-350) admit the vacuity.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: typeCheck_sound_free: [propext, PhysProof.Metatheory.IsDefEq]. IsDefEq appears only because the statement's type mentions that constant; the axiom under test is not used.
EXACT: theorem typeCheck_sound_free : type_of% @typeCheck_sound := by intro env decl fuel h; exact absurd h (by simp [typeCheck])
RETIRE: One line: replace the axiom with typeCheck_sound_free's proof. The result lands in the vacuous bucket and should be labelled so.
CARRIERS: No in-tree term uses the axiom. self_verification_chain and verified_digital_physics_bootstrap take h_sound as a hypothesis instead.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.Lean4LeanAdapter.uniq_through_adapter (PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:280)
SUMMARY: The statement involves only the opaque Props AgreesWithLean4Lean, WFEnv and OnCtx, and nothing in the tree constrains them. Model 1 sets AgreesWithLean4Lean := False and uses no axioms (adapterTheory_empty). Model 2 sets it to the closedness relation with WFEnv = OnCtx = True (adapterTheory_closed). No axiom links AgreesWithLean4Lean to IsDefEq, so discharging this axiom would discharge nothing in Soundness.lean.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: adapterTheory_empty: does not depend on any axioms; adapterTheory_closed: [propext, Classical.choice, Quot.sound]; joint_model (all 9 metatheory axioms): [propext, Classical.choice, Quot.sound]
EXACT: example : AdapterTheory AgreesWithLean4Lean WFEnv OnCtx := ⟨uniq_through_adapter, closedN'_through_adapter, weakN_through_adapter, isType_through_adapter⟩
RETIRE: Needs the Lean4Lean port (the file estimates ~2k LOC) plus an actual IsDefEq ↔ upstream bridge axiom or definition, which is currently missing.
CARRIERS: No in-tree consumer. Listed in MathLibDebt.lean:1161.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.Lean4LeanAdapter.closedN'_through_adapter (PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:297)
SUMMARY: Two models satisfy it: AgreesWithLean4Lean := False and AgreesWithLean4Lean := closedRel. Unlike the Soundness version, this one carries WF/OnCtx/CtxClosed hypotheses, so it is not threatened by the T-CONST counterexample, but those hypotheses are opaque.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: adapterTheory_empty: no axioms; adapterTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the second component of the AdapterTheory fidelity example.
RETIRE: Rides with the Lean4Lean port.
CARRIERS: No in-tree consumer.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.Lean4LeanAdapter.weakN_through_adapter (PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:313)
SUMMARY: Two models satisfy it: AgreesWithLean4Lean := False and AgreesWithLean4Lean := closedRel, using Closed monotonicity. The opaque predicates have no other constraints.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: adapterTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the third component of the AdapterTheory fidelity example.
RETIRE: Rides with the Lean4Lean port.
CARRIERS: No in-tree consumer.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.Lean4LeanAdapter.isType_through_adapter (PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:329)
SUMMARY: Two models satisfy it: AgreesWithLean4Lean := False and AgreesWithLean4Lean := closedRel. The opaque predicates have no other constraints.
PROBE: META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean compiles=True
AXIOMS: adapterTheory_closed: [propext, Classical.choice, Quot.sound]
EXACT: This is the fourth component of the AdapterTheory fidelity example.
RETIRE: Rides with the Lean4Lean port.
CARRIERS: No in-tree consumer.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_specified_to_H1 (PhysProof/Foundations/Metatheory/SheafOfSorries.lean:392)
SUMMARY: This is a Prop-VALUED constant (ModuleDAG → ClassifierRestriction → (∃ ...) → Prop), not a proposition. Its type is inhabited with no axioms (fun _ _ _ => True), and nothing else constrains it. It asserts nothing: the docstring's 'this axiom states the direction the paper commits to' is not carried by any type. Only the sorry'd _unconditional companion uses it, and that companion is independent (true in the True model, false in the False model). Kept by design.
PROBE: META/s919-scope/axiom-sweep/targets-meta/SheafFalsifiers.lean compiles=True
AXIOMS: falsifier1Model: does not depend on any axioms; falsifier1_companion_in_true_model: does not depend on any axioms
EXACT: def falsifier1Model : type_of% @correspondence_falsifier_specified_to_H1 := fun _ _ _ => True
RETIRE: Near zero: turn it into a def whose body states the actual falsifier condition, e.g. ¬H1Nontrivial ∧ specified-nonempty. Policy says keep it.
CARRIERS: Only the permanent-by-design sorry companion correspondence_falsifier_specified_to_H1_unconditional.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2 (PhysProof/Foundations/Metatheory/SheafOfSorries.lean:440)
SUMMARY: Same situation as falsifier 1. It is a Prop-valued constant whose type is inhabited with no axioms (fun _ _ _ => True). It asserts nothing and nothing constrains it. Kept by design.
PROBE: META/s919-scope/axiom-sweep/targets-meta/SheafFalsifiers.lean compiles=True
AXIOMS: falsifier2Model: does not depend on any axioms
EXACT: def falsifier2Model : type_of% @correspondence_falsifier_axiom_discharged_to_H2 := fun _ _ _ => True
RETIRE: Near zero, as for falsifier 1. Policy says keep it.
CARRIERS: Only the permanent-by-design sorry companion correspondence_falsifier_axiom_discharged_to_H2_unconditional.

=== UNDETERMINED :: PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom (PhysProof/Targets/RiemannHypothesis.lean:463)
SUMMARY: The statement is EXACTLY Mathlib's RiemannHypothesis. This is kernel-checked without the axiom and with only the standard three axioms. The operator half of the statement is already a theorem (in-tree berryKeatingOperator_exists_diagonal, pure kernel), and the critical-line clause never mentions the operator. So the property is equivalent to 'every zero in the open critical strip has re = 1/2' (bk_iff_strip_RH). That is equivalent to Mathlib.RiemannHypothesis via riemannZeta_ne_zero_of_one_le_re and the functional equation riemannZeta_one_sub (nontrivial_zero_in_strip, strip_RH_iff_mathlib_RH). It is undetermined because RH is open: the axiom is consistent iff RH holds. The 'Berry-Keating operator' in the name carries no content.
PROBE: META/s919-scope/axiom-sweep/targets-meta/BerryKeatingIsRH.lean compiles=True
AXIOMS: bk_iff_strip_RH, nontrivial_zero_in_strip, strip_RH_iff_mathlib_RH, bk_axiom_statement_iff_RH: all [propext, Classical.choice, Quot.sound]
EXACT: example : type_of% @berry_keating_operator_existence_axiom = BerryKeatingOperatorExistenceProperty := rfl; theorem bk_axiom_statement_iff_RH : type_of% @berry_keating_operator_existence_axiom ↔ RiemannHypothesis
RETIRE: It cannot be proved, since that would be RH. An honest restatement costs about 10 lines: rename or replace it with Mathlib's RiemannHypothesis, and re-prove berryKeatingConjecture_unconditional from the diagonal witness.
CARRIERS: Carriers are berryKeatingOperatorExistenceProperty and berryKeatingConjecture_unconditional, both in-file. The latter's statement already has the axiom-free proof berryKeatingOperator_exists_diagonal, so it could be re-proved without the axiom.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.cubitt_perez_wolf_encoding (PhysProof/Targets/SpectralGapUndecidability.lean:737)
SUMMARY: A data axiom of type Code → LatticeHamiltonianDesc. Its type is inhabited by a constant map to zeroDesc (d=2, zero interaction). Whether it is jointly consistent with _halting is undetermined; see that entry.
PROBE: META/s919-scope/axiom-sweep/targets-meta/CPWEncodingModels.lean compiles=True
AXIOMS: cpwEncodingModel: [propext, Quot.sound]
EXACT: noncomputable def cpwEncodingModel : type_of% @cubitt_perez_wolf_encoding := fun _ => zeroDesc
RETIRE: Part of the CPW construction, which the file estimates at 15-30k LOC.
CARRIERS: Carriers are cubittPerezWolfEncodingProperty and spectral_gap_halting_reduction_unconditional, both in-file only.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.cubitt_perez_wolf_encoding_computable (PhysProof/Targets/SpectralGapUndecidability.lean:760)
SUMMARY: Paired with the data axiom it has a model: any constant encoding is Computable (Computable.const). All of the triple's risk sits in _halting.
PROBE: META/s919-scope/axiom-sweep/targets-meta/CPWEncodingModels.lean compiles=True
AXIOMS: cpw_pair_model: [propext, Classical.choice, Quot.sound]
EXACT: theorem cpw_pair_model : ∃ f : Nat.Partrec.Code → LatticeHamiltonianDesc, Computable f := ⟨fun _ => zeroDesc, Computable.const zeroDesc⟩. The axiom's type is Computable cubitt_perez_wolf_encoding, which is used verbatim in cpw_axiom_is_coHalting_reduction.
RETIRE: Part of the CPW construction.
CARRIERS: Same carriers as the data axiom.

=== UNDETERMINED :: PhysProof.cubitt_perez_wolf_encoding_halting (PhysProof/Targets/SpectralGapUndecidability.lean:840)
SUMMARY: Taken with the other two axioms, this asserts a COMPUTABLE many-one reduction from NON-halting (co-K) into hasSpectralGap (cpw_axiom_is_coHalting_reduction). That is the mirror of CPW Theorem 1 (halting ⇒ gapped), which the file's own s803 note quotes. Why it is not refuted: hasSpectralGap is Σ⁰₂ and co-K is Π⁰₁, so the arithmetic hierarchy does not clash. finite_lattice_gap_decidable is per-L and does not clash either. Mathlib's eigenvalues₀ is antitone, so the gap is ≥ 0, and the predicate is not constant: zero interaction is gapless, while |1⟩⟨1|⊗I gives the diagonal H_L = 2·(number of excited sites) with gap 2 for L ≥ 2. That last point was checked by hand, not by the kernel. Why it is not established: no published theorem I can name gives this orientation. The published CPW Hamiltonians also have algebraic entries, not ℚ(i), while LatticeHamiltonianDesc is ℚ(i)-valued, and finiteVolumeHamiltonian lives on the periodic torus, where Robinson-type tilings are frustrated. A sign-flipped CPW looks plausible (a halting reward instead of a penalty, with the trivial and gapless sectors swapped), but no one has checked it.
PROBE: META/s919-scope/axiom-sweep/targets-meta/CPWEncodingModels.lean compiles=True
AXIOMS: cpw_axiom_is_coHalting_reduction: [propext, Classical.choice, cubitt_perez_wolf_encoding, cubitt_perez_wolf_encoding_computable, cubitt_perez_wolf_encoding_halting, Quot.sound]
EXACT: example : type_of% @cubitt_perez_wolf_encoding_halting = ∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap := rfl
RETIRE: About 15-30k LOC (the file's estimate) for a CPW-style construction, and it must target ℚ(i) entries on a torus. Separately, flipping the orientation to match CPW Thm 1 is the cheap honesty fix.
CARRIERS: cubittPerezWolfEncodingProperty and spectral_gap_halting_reduction_unconditional, both in-file. The downstream ¬ComputablePred hasSpectralGap would also follow from the CPW orientation, so flipping the axiom (prop-2026-08-09-001) costs nothing downstream.

=== CONSISTENT_GENUINE :: PhysProof.finite_lattice_gap_decidable_axiom (private) (PhysProof/Targets/SpectralGapUndecidability.lean:1208)
SUMMARY: True. For fixed L, H_L has Gaussian-rational entries that are computable from the encoded description, and Hermiticity is decidable exactly. finiteVolumeGap L > 0 holds iff the smallest eigenvalue is simple. That is decidable on the charpoly, which is real-rooted with ℚ coefficients, via squarefree decomposition plus a Sturm/Descartes root comparison (decidability of real closed fields; Yap Ch. 6, Basu-Pollack-Roy). Mathlib already has roots_charpoly_eq_eigenvalues₀. There is no cheap proof, because the predicate is not constant: zero interaction is false, |1⟩⟨1|⊗I is true for L ≥ 2.
PROBE: META/s919-scope/axiom-sweep/targets-meta/CPWEncodingModels.lean compiles=True
AXIOMS: PhysProof.finite_lattice_gap_decidable: [propext, Classical.choice, Quot.sound, PhysProof.finite_lattice_gap_decidable_axiom✝]
EXACT: open private finite_lattice_gap_decidable_axiom from PhysProof.Targets.SpectralGapUndecidability; example (L) (hL : 0 < L) : ComputablePred (fun desc : LatticeHamiltonianDesc => desc.finiteVolumeHasGap L) := finite_lattice_gap_decidable_axiom L hL compiles. #check prints ∀ (L : ℕ), 0 < L → ComputablePred fun desc => desc.finiteVolumeHasGap L. The public wrapper is checked by rfl.
RETIRE: About 3-6k LOC in-house: Primrec ℚ(i) matrix assembly, a computable charpoly (Berkowitz or Faddeev-LeVerrier) proved equal to Matrix.charpoly, a real-root comparison or Sturm algorithm with a correctness proof, and the Computable plumbing for ℚ arithmetic.
CARRIERS: Only the in-file wrapper finite_lattice_gap_decidable.

EXTRA: 1. Soundness.lean's 'DISCHARGE PATH: Lean4LeanAdapter.*_through_adapter' comments are broken in two independent ways. (a) The adapter axioms are about the opaque AgreesWithLean4Lean, and no axiom links it to IsDefEq, so discharging them proves nothing about IsDefEq. (b) The Soundness axioms have no VEnv.WF/OnCtx/CtxClosed hypotheses. Kernel-checked: IsDefEq.closedN' as stated is INCONSISTENT with Lean4Lean's T-CONST rule over PhysProof's unrestricted VEnv (isDefEq_TConst_yields_false). Replacing the opaque IsDefEq with a Lean4Lean-style inductive, which is the documented plan, would therefore make the library inconsistent unless the five axioms are first restated with WF hypotheses. Today they are consistent only because IsDefEq is uninterpreted. 2. typeCheck_sound can be retired today with a one-line proof, but it would land in the vacuous bucket. 3. berry_keating_operator_existence_axiom is literally Mathlib's RiemannHypothesis (pure-kernel iff, BerryKeatingIsRH.lean). The 'Berry-Keating' and 'operator existence' framing and the Path β 'spectralBridge' projections are all RH projections. berryKeatingConjecture_unconditional is still axiom-backed although an axiom-free proof of its exact statement exists in-file (berryKeatingOperator_exists_diagonal). 4. The two SheafOfSorries 'falsifier axioms' are Prop-valued constants that assert nothing, so their docstrings overstate them. 5. The CPW halting axiom has the orientation inverted (the file already notes this), and its type also differs from the published CPW setting: ℚ(i) entries instead of algebraic ones, and a periodic torus instead of, as I recall, an open patch. So even the correctly oriented statement is not literally CPW Thm 1 for this type. 6. Lean syntax note for other sweeps: `open private <name> from <Module>` works for reaching a private axiom from another file. `open private <name> in` without `from` fails with 'not found in the provided declarations'. All probes and NOTES.md are in META/s919-scope/axiom-sweep/targets-meta/ (MetatheoryModels.lean, SheafFalsifiers.lean, BerryKeatingIsRH.lean, CPWEncodingModels.lean), and all four compile.

--- VERIFY PhysProof.Metatheory.typeCheck_sound (PhysProof/Foundations/Metatheory/Soundness.lean:322) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the claim, so DEGENERATE_TRUE is confirmed.

Recompile: I copied the scout probe to META/s919-scope/axiom-sweep/targets-meta-verify/MetatheoryModelsRecheck.lean and changed only the namespace. It compiles with rc=0 and no errors or warnings. It has no sorry, admit or native_decide. typeCheck_sound_free closes over [propext, PhysProof.Metatheory.IsDefEq]. The propext comes from simp.

Independent probe: META/s919-scope/axiom-sweep/targets-meta-verify/TypeCheckSoundIndependent.lean compiles with rc=0. It contains:
- typeCheck_is_stub: typeCheck env decl fuel = .outOfFuel, proved by rfl. No axioms.
- typeCheck_never_accepts: typeCheck .. ≠ .accepted, proved by noConfusion. No axioms. This is the degeneracy witness.
- typeCheck_sound_verbatim: the statement copied verbatim from :322-324, proved by a pure term with no simp. Its closure is [PhysProof.Metatheory.IsDefEq] only.
- Copy-fidelity checks in three forms: `example : <verbatim> := @typeCheck_sound`, `example : type_of% @typeCheck_sound := typeCheck_sound_verbatim`, and `<verbatim> = type_of% @typeCheck_sound := rfl`.
- `#check` with pp.universes shows the axiom has no universe parameters. `#print typeCheck` shows `fun _env _decl _fuel => .outOfFuel`.

The only project constant in the closure is IsDefEq (Soundness.lean:180). It comes in through the statement's type (HasType is an abbrev for IsDefEq), not through the proof, so any proof of the exact statement must contain it. It is a Prop-valued constant whose type is inhabited (fun .. => False), so it does not matter for soundness.

The degeneracy claim holds. The hypothesis can never be satisfied, so the statement says nothing about a real checker, even though its name and docstring claim Lean4Lean soundness. The repo admits this itself at Soundness.lean:316-321 and VExpr.lean:341-350. `conclusion_fails_in_empty_model` shows the conclusion carries no content of its own: an axiom-free proof can only use the vacuous hypothesis.

I also tried a universe, instance or implicit-argument mismatch and a weakened conclusion; none of these exists.

Side note: no proof term in PhysProof/ uses the axiom. The only grep hits are the declaration and docstring mentions in VExpr.lean:348 and DigitalPhysicsBootstrap.lean:410. self_verification_chain takes the same Prop as its hypothesis h_sound rather than citing the axiom.

Notes are in META/s919-scope/axiom-sweep/targets-meta-verify/NOTES.md.

######## GROUP gauge-positive

=== REFUTED :: PhysProof.gaugeElement_inv_continuous_axiom (private) (PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:216)
SUMMARY: The axiom is false as stated. Re-running the orchestrator's META/s919-scope/gauge-refute/GaugeInvRefute.lean compiles. The live form gaugeElement_inv_continuous_axiom_yields_false has closure = kernel three + the axiom, and the counter-model pieces are kernel-only. In the HEAD numbering the axiom is at line 216; in the working tree, which the orchestrator edited during this sweep, it is at line 227. TRUE FORM, proved in META/s919-scope/axiom-sweep/gauge-positive/GaugeLocallyTrivialInverse.lean with every closure equal to [propext, Classical.choice, Quot.sound]: (a) gaugeElement_eq_chart: on a chart, gaugeElement p = c(f p) * c(p)⁻¹. (b) gaugeElement_continuous: for the tree's LocallyTrivialPrincipalBundle (LocalTriviality.lean:504, an indexed open cover with a LocalTrivialization over each patch), every gauge transformation has a continuous gauge element. (c) inv_continuous / axiom_conclusion_of_locallyTrivial give the axiom's exact conclusion. (d) invLT and groupLT build an axiom-free inverse and Group structure. (e) The minimal hypothesis is HasContinuousDivision PB, the division map being ContinuousOn the fibre product. gaugeElement_continuous_of_division and gaugeElement_inv_continuous_repaired prove the axiom's statement with that one hypothesis added, for any PrincipalBundle. hasContinuousDivision_of_locallyTrivial derives the hypothesis from local triviality. (f) A global Trivialization already makes the division map continuous on all of P×P via δ(p,q) = (t q).2 * ((t p).2)⁻¹ (Trivialization.hasContinuousDivision), so the axiom's conclusion holds for every trivializable bundle (axiom_conclusion_of_trivialization; also via toLocallyTrivial).
PROBE: META/s919-scope/gauge-refute/GaugeInvRefute.lean compiles=True
AXIOMS: GaugeInvRefute.gaugeElement_inv_continuous_axiom_yields_false: [propext, Classical.choice, Quot.sound, PhysProof.gaugeElement_inv_continuous_axiom]; rmul_σ_not_continuous, f: [propext, Classical.choice, Quot.sound]. Positive probe: gaugeElement_smul, gaugeElement_continuous, inv_continuous, invLT, groupLT, gaugeElement_continuous_of_division, hasContinuousDivision_of_locallyTrivial, Trivialization.hasContinuousDivision, inv_continuous_of_trivialization, gaugeElement_inv_continuous_repaired, axiom_conclusion_of_division, axiom_conclusion_of_locallyTrivial, axiom_conclusion_of_trivialization: al
EXACT: Refutation (the orchestrator's): it uses (GaugeTransformation.inv' f).continuous_toFun, and that field is exactly gaugeElement_inv_continuous_axiom f. Positive side: axiom_conclusion_of_{division,locallyTrivial,trivialization} are typed `type_of% (gaugeElement_inv_continuous_axiom f)`, which brings the private axiom in with `open private gaugeElement_inv_continuous_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation`. They compile with kernel-three closures, so the conclusion proved is the axiom's own elaborated conclusion.
RETIRE: Delete the axiom and either (a) add a division-continuity or local-triviality field to PrincipalBundle, which has only 3 constructor sites (LocalTriviality probeUnitBundle, CrossChartLift.lean:~657, and the s919 counter-model that becomes unconstructible), or (b) restate inv' and the Group instance over LocallyTrivialPrincipalBundle or HasContinuousDivision. GaugeTransformation can import LocalTriviality with no cycle. The orbit-level carriers can be re-proved axiom-free as in GaugeCarrierRepairs.lean. Estimate: ~150-250 LOC, mostly copied from GaugeLocallyTrivialInverse.lean, plus edits to 5 consumers.
CARRIERS: Probe META/s919-scope/axiom-sweep/gauge-positive/GaugeCarriers.lean runs a meta pass over all 125 constants of GaugeTransformation.lean and the 2 of GaugeQuotient.lean, its only importer in PhysProof/. Live carriers: GaugeTransformation.inv', instGroupGaugeTransformation (+ _proof_6.._proof_10), gaugeEquivalent_equiv, gaugeOrbit_eq_of_gaugeEquivalent, gribov_hypothesis_is_necessary, gaugeSetoid, GaugeQuotientSpace. That is exactly the audit's list of 7, plus the new s919 live refutation. GENUINELY NEED inverse continuity: inv' and the Group instance. In GaugeCarrierRepairs.lean (kernel-three c

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.gribov_no_global_gauge_axiom (private; s787-repaired with opaque GribovAdmissibleTopology) (PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:685)
SUMMARY: The axiom is consistent: GribovAdmissibleTopology := fun _ => False is a model, because the opaque predicate is otherwise unconstrained and nothing else proves or axiomatizes it. At non-abelian G that is also the ONLY model, so the statement is degenerate and does not state Singer's theorem. The cause is that ConnectionForm G P M PB is a subsingleton, so every topology τ admits a continuous gauge slice (S = univ, σ = id; continuousGaugeSlice_exists, axiom-free apart from the statement-level LieAlgValued1FormIsSmooth.placeholder). Hence gribov_statement_iff: the axiom's conclusion at τ ⇔ ¬GribovAdmissibleTopology τ. Likewise gribov_shape_iff: for any predicate A, the axiom's shape holds iff (G non-abelian → ∀ τ, ¬A τ). The live consequences not_admissible_of_nonabelian and GaugeNoGroup.not_admissible_concrete (Perm ℚ, discrete, over a point) pin the opaque predicate to False at every topology. The docstring's plan is to define the predicate as Sobolev admissibility so that the axiom becomes provable. Any definition that is true at some τ for a non-abelian G would instead make the axiom FALSE, as long as ConnectionForm stays the placeholder subsingleton. Line 685 is HEAD numbering; the axiom is at about line 696 in the working tree. Nothing outside the file consumes gribov_no_global_gauge.
PROBE: META/s919-scope/axiom-sweep/gauge-positive/GaugeCarrierRepairs.lean compiles=True
AXIOMS: connectionForm_subsingleton: [propext, Classical.choice, Quot.sound]; continuousGaugeSlice_exists, gribov_statement_iff, gribov_shape_iff, theConnection: [propext, Classical.choice, Quot.sound, LieAlgValued1FormIsSmooth.placeholder]; not_admissible_of_nonabelian, GaugeNoGroup.not_admissible_concrete: [propext, Classical.choice, Quot.sound, gribov_no_global_gauge_axiom, LieAlgValued1FormIsSmooth.placeholder]. LieAlgValued1FormIsSmooth.placeholder is an opaque-placeholder axiom with model True; it does not matter for the verdict.
EXACT: `example (τ) (hτ : GribovAdmissibleTopology τ) (hG : ¬ ∀ g h : G, g * h = h * g) : ¬ ∃ S : Set (ConnectionForm G P M PB), IsContinuousGaugeSlice τ S := gribov_no_global_gauge_axiom τ hτ hG` compiles with `open private gribov_no_global_gauge_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation`. gribov_shape_iff is stated over an arbitrary predicate A in place of the opaque one, at the same G P M PB.
RETIRE: Choice of form. Delete it (no consumers), or keep it and document that it is equivalent to ¬GribovAdmissibleTopology at non-abelian G. A genuine Singer statement needs a non-placeholder ConnectionForm, Layers 5 and 7 of the charter; that is research-level and multi-kLOC.
CARRIERS: Its only carrier is gribov_no_global_gauge, which is used only by an assert_no_sorry guard in the same file. gribov_hypothesis_is_necessary carries the GAUGE-INVERSE axiom, not this one, and is re-proved axiom-free as gribov_hypothesis_is_necessary_exact.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.LieAlgValued1FormIsSmooth.placeholder (PhysProof/Geometry/FiberBundle/Connection.lean:183)
SUMMARY: An opaque Prop LieAlgValued1FormIsSmooth G P apply is asserted for every apply. Model: the opaque predicate := True. The statement mentions no bundle, projection or division map, so it cannot need local triviality. It enters the closure of every theorem whose statement mentions gaugeActionOnConnection or a LieAlgValued1Form built with the default smooth field.
PROBE: META/s919-scope/axiom-sweep/gauge-positive/GaugePlaceholders.lean compiles=True
AXIOMS: placeholder1_model: [propext, Classical.choice, Quot.sound]
EXACT: `example ... (apply : P → TangentData P → LieAlgebraOf G) : LieAlgValued1FormIsSmooth G P apply := @LieAlgValued1FormIsSmooth.placeholder G _ _ _ P _ apply` compiles. placeholder1_model proves the shape with the predicate replaced by fun _ => True.
RETIRE: It is replaced when TangentData and LieAlgebraOf are retyped onto Mathlib manifolds (charter Layer 7). That is not scoped here.
CARRIERS: Carried by gaugeActionOnConnection and everything stated over GaugeEquivalent/GaugeOrbit; harmless (consistent).

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.LieAlgValued2FormIsSmooth.placeholder (PhysProof/Geometry/FiberBundle/Curvature.lean:272)
SUMMARY: An opaque Prop is asserted for every 2-form apply. Model: the opaque predicate := True. It has no bundle or division-map content.
PROBE: META/s919-scope/axiom-sweep/gauge-positive/GaugePlaceholders.lean compiles=True
AXIOMS: placeholder2_model: [propext, Classical.choice, Quot.sound]
EXACT: `example ... : LieAlgValued2FormIsSmooth G P apply := @LieAlgValued2FormIsSmooth.placeholder G _ _ _ P _ apply` compiles. placeholder2_model proves the shape with True.
RETIRE: Same as the 1-form placeholder (charter Layer 7).
CARRIERS: Not traced (outside the division-continuity question).

EXTRA: 1. DEGENERACY of ConnectionForm (it affects every orbit and gauge-quotient result). For every PrincipalBundle, ConnectionForm G P M PB is Unique. The placeholder fields reproduces_fundamental and linear_in_coords (via basePoint independence) force ω.form.apply q v = ⟨v.coords⟩ for every ω (connectionForm_apply_eq; connectionForm_subsingleton has kernel-three closure; theConnection inhabits the type). Consequences: GaugeEquivalent is the total relation, GaugeQuotientSpace has exactly one point (gaugeQuotient_subsingleton), the gauge action on connections is trivial, and IsContinuousGaugeSlice τ univ holds for EVERY topology τ. HorizontalLiftGap.lean's canonicalConnection docstring already says that 'this is the only shape available', but it does not draw the subsingleton consequence for the gauge quotient or for Gribov.

2. Instance leakage trap. My first groupLT built a Group on GaugeTransformation LTB.toPrincipalBundle, and its closure silently picked up gaugeElement_inv_continuous_axiom. Elaborating the default fields resolved `*` and `⁻¹` through the tree's global instGroupGaugeTransformation. A type synonym (GaugeLT) fixed it. Any future in-tree repair has the same hazard while the global instance exists.

3. Sweep scope. 64 modules transitively import PrincipalBundle. The only axioms whose statements mention a bundle object (PrincipalBundle / GaugeTransformation / LocalSection / Trivialization / ConnectionForm / proj) are the two GaugeTransformation axioms. GaugeQuotient.lean is the only importer of GaugeTransformation.lean in PhysProof/; PhysProof.lean only adds assert guards. global_section_iff_trivial (PrincipalBundle.lean:324) is proved and carries an explicit orbit_isOpenMap hypothesis, so it is fine. A continuous global section alone does not give division continuity in the tree's setup without that hypothesis, but a Trivialization does.

4. The sorry'd horizontalLift_exists_unconditional and horizontalLift_unique (Connection.lean, about lines 1587 and 1605) do not depend on local triviality, because HorizontalPath.lift has no continuity field. With the subsingleton finding, is_horizontal reduces to pathVelocity_coords lift t = 0, where the velocity is Classical.choose junk pinned only on constant paths. Their truth turns on that junk, not on bundle topology. I did not classify them further, since they are not axioms.

5. Line numbers. The orchestrator edited the working-tree GaugeTransformation.lean during the sweep (a refutation section was appended at line 773 onward). The axiom moved 216→227 and Gribov moved 685→about 696. The oleans used by all probes were rebuilt at 16:04 from that edited copy. All probes are in META/s919-scope/axiom-sweep/gauge-positive/: GaugeLocallyTrivialInverse.lean, GaugeCarriers.lean, GaugeCarrierRepairs.lean, GaugePlaceholders.lean, plus NOTES.md. All compiled with no errors and no sorry.

--- VERIFY PhysProof.gaugeElement_inv_continuous_axiom (private), at PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:216 in 7b81e84b5 and :227 at HEAD 5ae63f88b / in the working tree (statement text unchanged) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim. The verdict is REFUTED, and I checked it three ways.

(1) I recompiled the orchestrator's probe as META/s919-scope/axiom-sweep/gauge-positive-verify/GaugeInvRefuteCopy.lean. A diff confirms that the only changes are the namespace rename and set_option autoImplicit false. It compiles. The live False theorem's closure is the kernel three plus the axiom; rmul_σ_not_continuous and f use only the kernel three.

(2) I wrote an independent check, META/s919-scope/axiom-sweep/gauge-positive-verify/GaugeInvIndependentCheck.lean. It compiles.
  (A) A verbatim, universe-polymorphic copy of the statement is checked against the original. One example proves the copy from the axiom. A second shows by rfl that the copy at universe 0 equals the axiom's full binder list. The type_of% of the axiom at the counter-model is rfl-equal to the expected Continuous statement.
  (B) The copy taken as a hypothesis derives False using only the kernel three.
  (C) The axiom applied directly, not through inv', with every instance argument written out, derives False. The closure is the kernel three plus _private.PhysProof.Geometry.FiberBundle.GaugeTransformation.0.PhysProof.gaugeElement_inv_continuous_axiom.
  (D) inv'.continuous_toFun equals the axiom at f by rfl.
  (E) All seven instance binders synthesize on the counter-model. IsTopologicalGroup comes from topologicalGroup_of_discreteTopology, and the topology on CexG is rfl-equal to ⊥. The topology on CexP is a genuine coset topology: {1} is not open, while intTranslations is open.
  The in-tree hypothesis form uses only the kernel three. No other project axiom appears in any closure, and the probes contain no sorry, admit or native_decide.

(3) I checked the mathematics by hand and it holds:
  - The action is continuous because left translations commute with right multiplication by Htr.
  - σhσ⁻¹ is x+2n, which is in Htr, so f(p)=pσ⁻¹ is continuous.
  - The gauge element is pσ⁻¹p⁻¹, so the axiom's map is p↦pσ.
  - σ⁻¹τσ is x+1/2, which is not in Htr, so p↦pσ is not continuous.
PrincipalBundle has only proj continuity, surjectivity, action continuity, fibre preservation, freeness and transitivity. It has no local triviality and no division continuity, so the counter-model is a legitimate instance.

I also recompiled the scout's positive file (GaugeLocallyTrivialInverseCopy.lean). It compiles, and every listed theorem uses only the kernel three. HasContinuousDivision is a genuine added hypothesis that the counter-model fails.

The only discrepancy is cosmetic: the scout's notes give :216 as the HEAD line, but that is the 7b81e84b5 numbering. Current HEAD 5ae63f88b already has the axiom at :227, and the working tree is clean against HEAD for Geometry/FiberBundle/. My notes are in META/s919-scope/axiom-sweep/gauge-positive-verify/NOTES.md.

######## GROUP qd-pregeo

=== PROVABLE_AS_STATED :: PhysProof.QuantumDarwinism.strongSubadditivity_axiom (PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1174)
SUMMARY: The statement is the real Lieb-Ruskai inequality, not a degenerate one. DensityOperator requires Hermitian, PSD (0 ≤ Re⟪ψ,ρψ⟫) and trace 1, so its eigenvalues lie in [0,1]. vonNeumannEntropy is Σ negMulLog of IsSymmetric.eigenvalues (natural log, 0 log 0 = 0). The tensor inner product is Mathlib's TensorProduct.instInnerProductSpace, checked by #synth and rfl. TripartiteEntropy fixes ρ_AB = Tr_C ρ_ABC and ρ_B = Tr_A ρ_AB. The ρ_BC_eq field (repaired 2026-08-06) fixes ρ_BC's matrix elements to the A-marginal on pure tensors. The structure is inhabited (tripartiteEntropy_nonempty, kernel-pure). I proved the exact statement without the axiom by moving it onto Lean-QuantumInfo's kernel-pure Sᵥₙ_strong_subadditivity. Step 1: toMState b ρ is the matrix of ρ.op in an orthonormal basis, as an MState (PSD via LinearMap.posSemidef_toMatrix_iff). Step 2: entropy equality goes through charpoly roots (IsSymmetric.roots_charpoly_eq_eigenvalues, Matrix.IsHermitian.roots_charpoly_eq_eigenvalues, LinearMap.charpoly_toMatrix), so no unitary-invariance machinery is needed. Step 3: the marginals come from the repo's inner_partialTraceRight_general and inner_partialTraceLeft_general plus the ρ_BC_eq field, in the (bA⊗bB)⊗bC std tensor basis. Step 4: QuantumInfo's MState.assoc'_assoc, traceLeft_right_assoc and Sᵥₙ_of_assoc_eq handle the re-bracketing.
PROBE: META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean compiles=True
AXIOMS: 'S919SSA.strongSubadditivity_proved' depends on axioms: [propext, Classical.choice, Quot.sound]. The same three appear for strongSubadditivity_axiom_type_check, strongSubadditivity_axiom_provable, vonNeumannEntropy_eq_Sᵥₙ and toMState_BC. For reference, 'Sᵥₙ_strong_subadditivity' (Lean-QuantumInfo) depends on [propext, Classical.choice, Quot.sound], and the library's 'PhysProof.QuantumDarwinism.strongSubadditivity' depends on [propext, Classical.choice, Quot.sound, strongSubadditivity_axiom].
EXACT: Three checks compiled with rc 0. (1) `example : type_of% @strongSubadditivity_axiom := @strongSubadditivity_proved`. (2) Universe-explicit `theorem strongSubadditivity_axiom_type_check.{u, v, w} : type_of% @strongSubadditivity_axiom.{u, v, w} := @strongSubadditivity_proved.{u, v, w}`. (3) `strongSubadditivity_axiom_provable`, with the statement copied verbatim. In addition, META/s919-scope/axiom-sweep/qd-pregeo/SSAStatement.lean (rc 0) checks the verbatim copy against @strongSubadditivity_axiom and the tensor inner-product instance identity.
RETIRE: L1, about 110-150 LOC. Copy the toMState, toMatrix_onb_apply, vonNeumannEntropy_eq_roots, Sᵥₙ_eq_roots, vonNeumannEntropy_eq_Sᵥₙ, toMState_traceRight, toMState_traceLeft and toMState_BC lemmas from the probe into DensityOperator.lean, which already imports QuantumInfo.Finite.Entropy.SSA and defines the needed inner_partialTrace*_general lemmas. Give `strongSubadditivity` the proof body, then delete the axiom. The probe needs `open scoped ComplexOrder` for the PSD field.
CARRIERS: The declaring-module census (.axiom-closure-census.json) lists one carrier, PhysProof.QuantumDarwinism.strongSubadditivity, at DensityOperator.lean:1205. Downstream modules (ObjectivityBound, ObjectivitySharpness, ClassicalBroadcast, SynergyBroadcast, BroadcastCircuit, DiagonalEntropy) mention it only in comments and deliberately route around it. No Lean consumer outside the file.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs (PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:513)
SUMMARY: The axiom's type is the bare `opaque StrongQDImpliesApproxSBS : Prop` (line 489), with no parameters and no binders. There are no epsilon, delta, state, fragment, discord or SBS objects in it, so no quantifier can slip because there are no quantifiers. In the kernel the Prop is opaqueInfo with value `default`, and `(default : Prop) = True` holds by rfl. Neither `exact trivial` nor `exact True.intro` closes the goal, because the opaque does not unfold, so the axiom is not provable without itself. Model: interpret the fresh Prop constant as True, which is its own kernel implementation value. Adding a fresh opaque Prop as an axiom is conservative over the rest of the theory. The Le & Olaya-Castro (2019) content exists only in the docstring, so the axiom carries no mathematics.
PROBE: META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean compiles=True
AXIOMS: 'PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs' depends on axioms: [PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs]
EXACT: `example : PhysProof.QuantumDarwinism.StrongQDImpliesApproxSBS := @PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs` compiles. run_cmd getConstInfo reports axiomInfo with type = PhysProof.QuantumDarwinism.StrongQDImpliesApproxSBS and levelParams = []. The Prop itself is opaqueInfo with type Prop, value = default and isUnsafe = false. `fail_if_success exact trivial` passes.
RETIRE: L0 to delete the axiom, the opaque and the assert_no_sorry guard line, since nothing consumes it. Stating the claim for real would need indexed tensor products S⊗F1⊗...⊗Fm, trace distance and a discord bridge. That is several hundred LOC before any proof is attempted.
CARRIERS: No Lean declaration consumes StrongQDImpliesApproxSBS. A grep over all non-.lake .lean files finds only the declaring file: a comment at line 508 and an assert_no_sorry guard at the end of the file. The census lists only the axiom itself.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Pregeometry.order_plus_number_eq_geometry (PhysProof/Foundations/Pregeometry/CausalSet.lean:314)
SUMMARY: The axiom's type is the bare `opaque CausalSetDeterminesGeometry : Prop` (line 302). It mentions no causal set, spacetime, embedding or metric; Malament 1977 plus volume-from-counting appears only in the docstring. In the kernel the Prop is opaqueInfo with value `default` (= True by rfl), and it does not unfold (`exact trivial` fails). The model sends the fresh Prop to True. The axiom is consistent and contentless, and no declaration uses it.
PROBE: META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean compiles=True
AXIOMS: 'PhysProof.Pregeometry.order_plus_number_eq_geometry' depends on axioms: [PhysProof.Pregeometry.order_plus_number_eq_geometry]
EXACT: `example : PhysProof.Pregeometry.CausalSetDeterminesGeometry := @PhysProof.Pregeometry.order_plus_number_eq_geometry` compiles. getConstInfo reports axiomInfo with type = CausalSetDeterminesGeometry and levelParams = []. The Prop is opaqueInfo with value = default. `fail_if_success exact trivial` passes.
RETIRE: L0 to delete it, since it is inert. Stating it for real needs Lorentzian manifolds, causal structure and Malament's theorem, which is a multi-thousand-LOC in-house build.
CARRIERS: No consumers in the tree; the only mention outside CausalSet.lean is the comment at SpectrumBroadcast.lean:508. The census lists only the axiom itself.

=== CONSISTENT_BY_CONSTRUCTION :: PhysProof.Pregeometry.bekenstein_constrains_causet_size (PhysProof/Foundations/Pregeometry/CausalSet.lean:350)
SUMMARY: The axiom's type is the bare `opaque BekensteinConstrainsCausetSize : Prop` (line 333). It mentions no C, R, E or cardinality. In the kernel the Prop is opaqueInfo with value `default` (= True by rfl) and does not unfold. The model sends the fresh Prop to True, so the axiom is consistent and contentless. Warning for anyone who un-opaques it: the intended statement in the docstring, `(Fintype.card C : ℝ) ≤ Real.exp (2 * Real.pi * R * E)`, is FALSE if stated over an arbitrary finite causal set with free R and E. For example, with R = 0 and card C = 2 the bound is exp 0 = 1 < 2. Any concrete version must tie C to (R, E) through an embedding with a discreteness or density-scale hypothesis.
PROBE: META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean compiles=True
AXIOMS: 'PhysProof.Pregeometry.bekenstein_constrains_causet_size' depends on axioms: [PhysProof.Pregeometry.bekenstein_constrains_causet_size]
EXACT: `example : PhysProof.Pregeometry.BekensteinConstrainsCausetSize := @PhysProof.Pregeometry.bekenstein_constrains_causet_size` compiles. getConstInfo reports axiomInfo with type = BekensteinConstrainsCausetSize and levelParams = []. The Prop is opaqueInfo with value = default. `fail_if_success exact trivial` passes.
RETIRE: L0 to delete it, since it is inert. A real statement first needs a region/embedding type linking C to (R, E), and the naive form is false, as described in the summary.
CARRIERS: No consumers; the only mentions are comments at CausalRecords.lean:46 and ObjectivityBound.lean:363. The census lists only the axiom itself.

EXTRA: 1. strongSubadditivity_axiom can be retired now. META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean proves the axiom's exact type (including the universe-explicit .{u,v,w} check) with closure [propext, Classical.choice, Quot.sound] only. It is a transfer of about 110 lines onto Lean-QuantumInfo's kernel-pure Sᵥₙ_strong_subadditivity. The s204 docstring's estimate of "~500 lines of unitary-invariance/functoriality infrastructure" was too high: going through charpoly roots (Mathlib's IsSymmetric.roots_charpoly_eq_eigenvalues, Matrix.IsHermitian.roots_charpoly_eq_eigenvalues and LinearMap.charpoly_toMatrix) avoids unitary invariance entirely. The repo's own inner_partialTraceRight_general, inner_partialTraceLeft_general and the ρ_BC_eq field supply the marginals.

2. subadditivity_from_strongSubadditivity (DensityOperator.lean:1076) is mislabelled and in conditional form. Its name and docstring say "SSA implies subadditivity S(AB) ≤ S(A)+S(B) (apply SSA with C trivial)". In fact it takes SSA as hypothesis hSSA and concludes S(ABC) ≤ S(AB)+S(BC)−S(B), which is the hypothesis rearranged by linarith. It never mentions S(A) and never makes C trivial. Proving SSA lets hSSA be discharged, but the conclusion would still not be subadditivity.

3. The three opaque-Prop axioms (strong_qd_implies_approx_sbs, order_plus_number_eq_geometry, bekenstein_constrains_causet_size) are inert. No declaration consumes their Props, so they only mark bookkeeping and inflate the axiom count. Their docstrings call them "Mathlib-debt", which conflicts with the in-house construction charter.

4. The docstring of BekensteinConstrainsCausetSize gives an intended concrete form, card C ≤ exp(2πRE), that would be false over arbitrary finite causets with free R and E (R = 0, card C = 2). Any future un-opaquing must include the embedding and density hypothesis.

5. QuantumInfoBridge.densityOperator_equiv_MState only covers EuclideanSpace. The probe's toMState generalises it to any finite-dimensional H with any orthonormal basis, using the same field proofs plus `open scoped ComplexOrder`.

Probes, all compiled with rc 0:
- META/s919-scope/axiom-sweep/qd-pregeo/SSAStatement.lean (statement verification)
- META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean (proof)
- META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean (opaque kernel values, non-unfoldability, exact types)

Notes are in META/s919-scope/axiom-sweep/qd-pregeo/NOTES.md. No tracked file was modified.

--- VERIFY PhysProof.QuantumDarwinism.strongSubadditivity_axiom (PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1174) confirmed=True exact=True recompiled=True
ISSUES: I could not refute the scout's claim. The verdict PROVABLE_AS_STATED (genuine, not degenerate) holds.

Verify probe: META/s919-scope/axiom-sweep/qd-pregeo-verify/SSABridgeVerify.lean
- Lines 1-174 are the scout's proof body, copied byte for byte (confirmed with diff). Independent checks are appended after it.
- It compiled with probe.sh: rc 0, no errors, no warnings, about 4 s. The output is saved in SSABridgeVerify.out next to it.
- I also recompiled the scout's original SSABridge.lean unchanged. It succeeds and prints the same closures.

Independent exact-statement checks:
- (V1) `theorem S919SSA_verify_type.{u,v,w} : type_of% @PhysProof.QuantumDarwinism.strongSubadditivity_axiom.{u,v,w} := @S919SSA.strongSubadditivity_proved.{u,v,w}` compiles. It uses the fully qualified name and is universe-generic.
- (V2) A verbatim copy of lines 1174-1181 is proved by the scout's theorem. Every name in it is fully qualified and there is no `open`. A separate example ties the copy back to `@...strongSubadditivity_axiom`.
- (V3) A MetaM check reads both declarations from the environment:
  - the axiom is an axiomInfo with levels [u_4,u_5,u_6];
  - the scout's theorem is a thmInfo with levels [u_1,u_2,u_3];
  - after renaming the levels by position, the two types are syntactically equal (`Expr ==`), not merely defeq. So instances, implicit arguments, universe structure and conclusion are all identical.
  - The proof term does not mention sorryAx, Lean.ofReduceBool, Lean.trustCompiler, the axiom, or the library theorem strongSubadditivity.

#print axioms:
- The kernel three [propext, Classical.choice, Quot.sound] appear for strongSubadditivity_proved, _axiom_provable, _axiom_type_check, toMState, vonNeumannEntropy_eq_Sᵥₙ, toMState_traceRight, toMState_traceLeft, toMState_BC, both verify theorems, and QuantumInfo's Sᵥₙ_strong_subadditivity.
- Control: PhysProof.QuantumDarwinism.strongSubadditivity shows the kernel three plus strongSubadditivity_axiom, so the scan does detect the axiom where it is used.

Hidden dependencies:
- grep finds no sorry, admit or native_decide in the probe.
- The QuantumInfo SSA, VonNeumann and MState sources contain no sorry, native_decide or axiom declarations.

Statement validity (it is not degenerate):
- DensityOperator requires Hermitian, PSD and trace one.
- vonNeumannEntropy is the sum of negMulLog over the eigenvalues.
- TripartiteEntropy sets ρ_AB = Tr_C ρ_ABC and ρ_B = Tr_A ρ_AB.
- The field ρ_BC_eq fixes ρ_BC's matrix elements on pure tensors to the A-marginal. That determines ρ_BC, because pure tensors span the space and both sides are sesquilinear.
- The structure is inhabited for nontrivial factors (tripartiteEntropy_nonempty).
- So this is the real Lieb-Ruskai inequality.

Stale olean ruled out:
- DensityOperator.lean is git-clean. Its olean (2026-09-18 19:20) is newer than the source's last commit (9824fb572, 13:24).
- #check prints the current statement, and the proof uses the 2026-08-06 repair field ρ_BC_eq.

Residual trust is general to every probe and not specific to this claim: `lake env lean` does not re-check the imported oleans (Mathlib, QuantumInfo, PhysProof). A lean4checker replay would cover them.

Notes are in META/s919-scope/axiom-sweep/qd-pregeo-verify/NOTES.md.