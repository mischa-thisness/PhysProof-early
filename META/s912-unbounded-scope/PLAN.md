# s912 PLAN: the unbounded calculus at Borel grade (charter Layer 1)

Synthesis of scout-inventory, scout-consumers, scout-design and skeptic (same directory).
Three probe files were re-run by the synthesis step from the main tree on 2026-09-25: UnbB_selfAdjoint,
skeptic_clampBridge_control and UnbB_twoSpellings each gave rc=0, 0 sorry, and every `#print axioms`
= [propext, Classical.choice, Quot.sound]. skeptic_clampBridge_mutant gave rc=1 with 9 errors and
sorryAx in all 3 corollaries. Read-only so far: no tracked file edited, no `lake build`, no commit.

## 0. Verdict in one paragraph
The s911 journal described the unit as a construction. It is mostly a **port plus four identifications**.
The truncation argument is already fully built, pure kernel, at the all-sets grade (s902,
SpectralMeasure.lean ~3700-4235). Its symbol helpers never mention E, so they are reused unchanged. Every
headline statement has been kernel-checked in probes: the operator-form spectral theorem, self-adjointness,
and the bijection BorelPVM ≃ self-adjoint operators. The real work in landing is making sure the new
spelling `unbOperatorB` **arrives already identified** with the three existing spellings of ∫λ dE. No step
in units 0-3 needs a gated restatement. The gated items are listed in §5 and are not part of this plan.

## 1. What exists (identify before constructing)
| Object | Where | Grade | Status |
|---|---|---|---|
| symTrunc, symTrunc_* lemmas, symBddSet*, norm_symTrunc_sub_le_of_ge | SpectralMeasure 3725-3810 | grade-free | reuse as-is; do NOT add a 4th truncation |
| tendsto_tail_integral, cauchySeq_pvmBorelOp_symTrunc, pvmUnbDomain, pvmUnbOp, inner_pvmUnbOp_self, pvmUnbOp_symmetric, pvmUnbDomain_dense, pvmUnbOperator | SpectralMeasure 3764-4235 | all-sets | pure kernel; the template to port |
| clampedIntegralUnbounded (idℂ only), clampDomain (BddAbove) | ClampedIntegral 509/638 | all-sets | carried by legacy `SpectralMeasure` (Stone `_borel` twins, HasMassGap, vanishes_off_spectrum) |
| integrable_sq_of_bddAbove_clampIntegrals (the Fatou half of the clamp domain) | StonesTheorem 1585 | all-sets | misfiled: it sits above the landing module |
| diagOpMax (unbounded diagonal model) | DiagonalOperator / DiagonalRepresents | concrete | 4th spelling |
| offDiagOpB, offDiagOpB_sub/_mul/_inner/_isSelfAdjoint, norm_offDiagOpB_apply_sq | BorelGradeCalculus 685-1848 | Borel | bounded calculus, complete (s907-s911) |
| integralBoundedB (stepApprox-limit calculus, UC symbols) | BoundedBorelIntegration 1307 | Borel | 2nd bounded spelling; consumed by SpectralUniqueness, WickRotation; never identified with offDiagOpB |
| RepresentsB / RepresentsBW / spectral_theoremB (∃! E) | BoundedTransformLift 1462; SpectralUniqueness 319/1810 | Borel | pure kernel |
| tendsto_stepApprox_id_of_representsBW | SpectralUniqueness 712 | Borel | a sampled-window approximation theorem, not an operator; cite it, do not duplicate it |
| truncFun (PVMIntegration 4549), tfc (SpectralTheorem 1156) | | | dead duplicate spellings of symTrunc (cleanup candidate, not this unit) |

There is no existing Borel-grade unbounded calculus. The skeptic enumerated every `: UnboundedOperator H`
def and found that none takes a BorelPVM. None of the 23 proposed names occurs in PhysProof/ (`grep -w`).
SpectralTheorem.lean declares **no axiom**. Its old domain axiom is retired and refuted
(domain_secondMoment_characterisation_yields_false, l.1009). The domain here is genuine
`Integrable ‖f‖² μ_x`, never an integer-grid second moment.

## 2. Import shape (the s906 sibling trap)
- BorelGradeCalculus imports only BorelPVM and BoundedBorelIntegration. The only module that imports it is PhysProof.lean:152.
- SpectralUniqueness does NOT import BorelGradeCalculus. It reaches SpectralTheorem through BoundedTransformLift.
- Neither module's closure reaches StonesTheorem. StonesTheorem imports SpectralTheorem and is imported by
  AntiunitaryBorelConjugation, PVMIntegrationAxiomAudit and WightmanAxioms.
- So the new leaf **`PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean`**, importing
  BorelGradeCalculus + SpectralUniqueness, sits below StonesTheorem. It must not import StonesTheorem,
  or a later Borel-grade Stone port could not import it.
- Add the new leaf to PhysProof.lean. Put any `assert_pure_kernel` pins in the leaf AND a whole-environment
  check in PhysProof.lean, because a leaf-module gate passes vacuously (s906).

## 3. Salvage units, in landing order
Estimates are landed lines including docstrings. Code-only counts come from the probe files. The "×1.3"
docstring factor is a guess.

**Unit 0: the bounded two-spellings bridge.** Target: BorelGradeCalculus.lean (append; it already imports
BoundedBorelIntegration). About 40 lines. Source: probes/UnbB_twoSpellings.lean (~30 code lines).
- `inner_eq_offDiagIntegralB_of_diag`: any CLM whose diagonal reads match the Borel ones has the Borel
  off-diagonal matrix elements (general polarisation: simp, ring_nf, I_sq).
- `integralBoundedB_eq_offDiagOpB`: for uniformly continuous bounded f, `integralBoundedB E f C hC hf huc = offDiagOpB E f _ hf`.
- Payoff: mul, adjoint, sharp bound and isometry transfer to the operator that SpectralUniqueness and WickRotation consume.
- It uses the live `stepApprox`/`integralBoundedB` only through `inner_integralBoundedB_eq_lim`. It does not
  use the retired `weighted_stepFun_L2_convergence` or `integralBounded_indicatorBdd_tendsto` routes.

**Unit 1: construction and operator-form spectral theorem.** Target: new BorelGradeUnbounded.lean.
About 450-550 lines. Source: probes/UnbB_proofs.lean (~410 code lines excluding controls).
1. `scalarPVMMeasureB_zero_state`, `scalarPVMMeasureB_add_le`, `norm_idℂ_sq`, `idℂ_real`: small helpers.
2. `tendsto_tail_integral_measure`: the s902 tail lemma generalised to any measure (grade-free).
   Consider stating the all-sets `tendsto_tail_integral` as its instance later, not in this unit.
3. `unbDomainB E f : Submodule ℂ H := {x | Integrable (‖f‖²) μ_x}`, plus `mem_unbDomainB`, `mem_unbDomainB_of_bounded`.
4. `cauchySeq_offDiagOpB_symTrunc`: a verbatim port (pvmBorelOp_sub→offDiagOpB_sub,
   norm_pvmBorelOp_apply_sq→norm_offDiagOpB_apply_sq). It uses only ‖symTrunc f n‖ ≤ n and ∫‖f‖² < ∞; f may be unbounded.
5. `unbOpB` (limUnder), `tendsto_unbOpB`, `unbOpB_add/_smul`, `unbOpB_eq_offDiagOpB` (bounded f).
6. `tendsto_offDiagIntegralB_symTrunc` + `inner_unbOpB`: ⟪y, T_f x⟫ = offDiagIntegralB E f y x for **x, y ∈ D_f**.
   Each of the four polarisation terms goes through Mathlib's `tendsto_integral_of_dominated_convergence`.
   This is new at both grades. No L¹-dominated offDiagIntegralB lemma is needed; the scout-inventory's
   100-150-line estimate was superseded.
7. `inner_unbOpB_self` (Born rule), `unbOpB_symmetric`.
8. `tendsto_proj_of_monotone_univB` (the measure route ‖x−E(A)x‖² = μ_x(Aᶜ), ~20 lines),
   `proj_mem_unbDomainB`, `unbDomainB_dense`. No B-grade twin of tendsto_proj_iUnion_of_monotone is needed.
9. `unbOperatorB E f hf : UnboundedOperator H`.
10. `eq_unbOperatorB_of_representsBW`: RepresentsBW T hsa E → T = unbOperatorB E idℂ. Ingredients: the
    domain clause via norm_idℂ_sq, the tie, (6), (7), `T.domain_dense.eq_of_inner_left ℂ` (𝕜 is explicit),
    and UnboundedOperator.ext.
11. `spectral_theoremB_operator`: ∃! E, RepresentsBW T hsa E ∧ T = unbOperatorB E idℂ.
12. The controls in §6 go in the same file as `example`/theorem instances.

**Unit 2: self-adjointness, the bijection, and the grade bridge.** Target: BorelGradeUnbounded.lean.
About 280-320 lines. Source: probes/UnbB_selfAdjoint.lean (lines ~450-683).
1. `unbOpB_proj_symBddSet`: on E({‖f‖≤n})w the calculus is offDiagOpB (symTrunc f n) w.
2. `mem_unbDomainB_of_adjoint`: T_n y = E(A_n)z, so ∫‖f_n‖² dμ_y ≤ ‖z‖², then Fatou via Mathlib `integrable_of_tendsto`.
3. `unbOperatorB_isSelfAdjoint` (real measurable f, **any** BorelPVM E). This is the item s902 left open.
   Closedness follows because self-adjoint implies closed (Adjoint.lean).
4. `norm_unbOpB_sq` (unbounded isometry), `representsBW_unbOperatorB`, `representsBW_of_eq_unbOperatorB`,
   and `spectral_correspondenceB` [Nontrivial H]: E ↦ ⟨∫λ dE, sa⟩ is a bijection from BorelPVM H onto {T // T.IsSelfAdjoint}.
5. Grade bridge: `scalarPVMMeasure_eq_toBorelPVM`, `offDiagIntegral_eq_toBorelPVM`, `pvmBorelOp_eq_offDiagOpB`,
   `pvmUnbDomain_eq_unbDomainB`, `pvmUnbOp_eq_unbOpB`, `pvmUnbOperator_eq_unbOperatorB`, and
   `pvmUnbOperator_isSelfAdjoint`, which closes the s902 open item at all-sets grade by transfer.
   Transfer runs Borel→all-sets for results. It does not run back for PVMs.

**Unit 3: the clamp bridge. Land it in the SAME commit as Units 1-2 so the new spelling is born identified.**
Target: BorelGradeUnbounded.lean. About 200 lines. Source: probes/skeptic_clampBridge_control.lean (lines ~685-905).
1. First, relocate the Fatou half: move `integrable_sq_of_bddAbove_clampIntegrals` (~30 lines) from StonesTheorem
   down into BorelGradeUnbounded, and have StonesTheorem import the leaf. There is no cycle (checked closures).
   Moving beats re-proving because re-proving would create another duplicate spelling. The move is
   name-preserving, not a statement change.
2. `clampIntegral_eq_pvmBorelOp`, via the tree's pvmBorelOp_eq_integralBoundedContinuous (PVMIntegration 3614).
   Also `norm_clampIntegral_apply_sq`, `mem_clampDomain_iff_integrable`, `norm_clampId_sub_symTrunc_le`,
   `tendsto_clampIntegral_pvmUnbOp` (DCT with dominator ‖idℂ‖²).
3. `clampedIntegralUnbounded_eq_pvmUnbOperator`, the headline of this unit.
4. Corollaries: `pvmRepresentsC_iff_pvmRepresentsBorel` (the two all-sets tie predicates are one predicate),
   `eq_of_pvmRepresentsBorel`, `SpectralMeasure.representsBW_toBorelPVM`, `SpectralMeasure.toBorelPVM_eq_lift`
   [Nontrivial H], `SpectralMeasure.representsBorel_of_structure`, and a SpectralMeasure-level model of
   E.pvmUnbOperator idℂ (rename the probe's `skeptic_selfSpectralMeasure`, e.g. `SpectralMeasure.ofBorelCalculus`).
5. Concrete model: `diagOpMax_eq_unbOperatorB`, Nelson-free via diagOpMax_isSelfAdjoint_direct.
   Import note: this needs DiagonalRepresents, which imports StonesTheorem. Put this ONE theorem in a module
   above StonesTheorem (DiagonalRepresents itself, or a tiny audit leaf), not in BorelGradeUnbounded.

Totals: Unit 0 about 40 lines. Units 1-3 about 950-1,070 lines in one new leaf. Also the 30-line move and one
import line in StonesTheorem, and 1 root import. The probes compile in ~2.5 s each, so the landing risk is
elaboration drift on renaming, not proof search.

Prose that goes stale on landing (docstring edits only, not statement edits):
- SpectralMeasure.lean:3908 ("closedness/self-adjointness still open").
- SpectralMeasure.lean:4071 ("symmetry, not self-adjointness").
- SpectralTheorem.lean:260-268 ("RepresentsBorel has no SpectralMeasure-level model"; "needs self-adjointness of pvmUnbOperator").
- BorelGradeCalculus:1262 ("no map goes back"; add that results do flow forward).
- The StonesTheorem axiom docstring near 2950: its "wait for Mathlib's Borel calculus" retirement path; "sorry'd DCT step" is already stale.
- The s336 postmortem claims group-from-generator uniqueness is "essentially Stone's theorem". It is elementary (d/dt‖U(t)x−V(t)x‖² = 0 on D(A)). Correct the prose; this claim is reasoned, not probed.

## 4. Axioms and consumers touched
- **None retired by Units 0-3.** They add theorems and one relocation. No live axiom enters any probe closure.
- `spectralPVM_exists_axiom` (PVMBridge:565, all-sets ∃ in the CONCLUSION): out of reach at any grade. The
  grade rule is: an ∃-all-sets conclusion blocks; a ∀-all-sets hypothesis transfers down. prop-2026-09-20-001
  (delete that chain, open, L2) is independent of this unit. New code must not cite constructSpectralPVM or
  spectralPVM (the probes do not).
- `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (ItFromBitBridge:467): its all-sets binder is a
  hypothesis, so it can be discharged AT ITS OWN STATEMENT (no gate) after Unit 3. It needs one more brick,
  a Borel-grade support lemma (r in the resolvent set ⇒ E_B(band)=0), from ‖(T−r)x‖² = ∫(λ−r)² dμ_x, the
  resolvent bound and a Lindelöf cover. Then the all-sets proj_inter gives the result for arbitrary S ⊆ Ioo a b.
  **Reasoned, not probed.** This is the next unit (Unit 4). Probe it before claiming it.
- `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem:2950): grade-neutral, but NOT retirable by this
  unit alone. It also needs (i) a Borel-grade Stone forward port (offDiagOpB(e^{itλ}) + mul/adjoint + DCT +
  Unit 1 at idℂ for generator = A) and (ii) group-from-generator uniqueness, which is absent from Semigroup,
  HilleYosida and StonesTheorem. That is Unit 5+.
- `nelson_analytic_vector_ess_self_adjoint_axiom`: untouched (its premise is symmetry only).
  freeScalarField_*, transferMatrix_*: untouched.
- Retired entries in .refuted-axioms.json: none rebuilt. There is no integer-grid domain, no stepApprox-L²
  route and no integralBounded indicator axiom.

## 5. Gated steps: named here and not planned further
- Dropping the redundant `hE : E.RepresentsBorel` binder from the Stone `_borel` twins
  (spectralGenerator_extends_borel, restriction_borel, forward_borel). Unit 3 proves it is a theorem of the
  structure, but removing a binder changes published signatures. **Gated: propose, then stop.** Units 0-3
  land without touching those signatures.
- Deleting the dead truncation spellings truncFun and tfc, and demoting the all-sets unbounded theorems to
  one-line corollaries of the Borel ones. These are statement/API churn on published names. Propose separately.

## 6. Controls (non-vacuity and can-fail)
- Positive: `idOp_eq_unbOperatorB_dirac_one` (idOp = ∫λ dδ₁ on any H) inhabits the hypothesis of (10).
  `skeptic_diag_representsBW` inhabits RepresentsBW with an UNBOUNDED operator (diagOpMax).
  `spectral_theoremB` inhabits it for every self-adjoint T.
- Negative: `idOp_ne_unbOperatorB_dirac_neg` [Nontrivial H]. The calculus reads the sign that λ² erases, so
  (10) is not true for a degenerate reason.
- Mutants, all rc=1:
  - UnbB_mutant: symmetry step dropped → rewrite failure; Born-rule sign flipped → unsolved goals.
  - UnbB_twoSpellings_mutant: x/y slots swapped in the polarisation target.
  - skeptic_clampBridge_mutant: limit ×2, pointwise bound /2, t²→t⁴ in the domain iff. Errors at each site; sorryAx reaches all 3 corollaries.
  Land at least one planted-mutant fixture per unit in the landing notes, so the ~2 s compile is shown to be load-bearing.
- Scope control: (5) uses the genuine `UnboundedOperator.IsSelfAdjoint` (Adjoint.lean:330: D(T)=D(T*) as
  sets plus value agreement), not symmetry. D_f = H is claimed only for bounded f.
- Design control (reasoned, not kernel-checked): (6) must require **both** x, y ∈ D_f. With y ∉ D_f the
  statement is false: all four Bochner polarisation terms can be junk 0 while ⟪y, T_f x⟫ ≠ 0.
  RepresentsBW's tie quantifies over D×D for the same reason.

## 7. Risks
1. **A new spelling that is not identified.** Mitigation: Units 1-3 go in ONE commit. The acceptance gate is
   that `unbOperatorB`, `pvmUnbOperator_eq_unbOperatorB` and `clampedIntegralUnbounded_eq_pvmUnbOperator` all land together.
2. **Import placement.** Importing StonesTheorem or DiagonalRepresents into the leaf would block a later
   Borel-grade Stone port. Mitigation: relocate the Fatou half and keep diagOpMax_eq_unbOperatorB above StonesTheorem.
3. **Leaf-module gate vacuity** (s906). Put the pure-kernel pins in PhysProof.lean too.
4. **Probe drift.** The probes ran against the current oleans (0 sources newer than their oleans, per the
   skeptic). Before landing, re-run a full build and then the probes. Use `lake build` in a worktree for the
   two-file change: the StonesTheorem move plus the new leaf (per the s904 memory: `lake env lean` reads stale upstream oleans).
5. **Overclaiming.** Units 0-3 retire no axiom. The vanishes_off_spectrum discharge and the Stone bijection
   are follow-ons with unprobed bricks. Word the commit messages and journal accordingly.
6. **Duplicate isometries.** There are three: norm_pvmBorelOp_apply_sq, norm_offDiagOpB_apply_sq and
   StonesTheorem:1527. After Unit 2 the first follows from the second by restriction. Record this, but do not rename published lemmas in this unit.
7. **Line estimate.** The ×1.3 docstring factor is a guess. The code-only counts come from the probe files.
