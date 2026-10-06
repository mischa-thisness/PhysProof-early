# retire lens findings (s913 Stone retirement)

## R1-text (info, REASONED via git diff): statement text identical
`diff` of 4ca183f9f:StonesTheorem.lean:2987-2990 vs b17079352:3723-3726 differs only in
`axiom`→`theorem` and the trailing `:= by`. Binders `{H : Type*} [NormedAddCommGroup H]
[InnerProductSpace ℂ H] [CompleteSpace H] (_hH : ¬ Subsingleton H)` and conclusion
`StonesBijectionNontrivialProperty H _hH` are character-identical. The `def
StonesBijectionNontrivialProperty` (10 lines) is byte-identical across the two commits.
No `structure`/`def`/`class` in the diff of StonesTheorem.lean touches UnboundedOperator,
IsSelfAdjoint, StronglyContUnitaryGroup or generator (only new StonePortB defs).

## R2-census (info, REASONED): pre-landing census carriers of the Stone axiom
`git show 4ca183f9f:.axiom-closure-census.json` lists exactly two impure declarations
resting on `PhysProof.stones_theorem_bijection_nontrivial_axiom`: the axiom itself and
`PhysProof.stones_theorem_unconditional`. The Path-β projections take the property as a
hypothesis `h` and were never carriers. No Lean file outside StonesTheorem.lean /
PhysProof.lean references stones_theorem_unconditional / stonesEquivB in code (only prose
in HaagKastler, SpectralGapUndecidability, RiemannHypothesis, MathLibDebt, AxiomCarriers).
## R1-kernel (info, KERNEL-CHECKED): theorem inhabits the old axiom's Pi-type
`META/s913-stone-verify/retire/retire_01_identity_closure.lean` rc=0, no sorry. `OldAxiomType.{u}`
transcribed from the 4ca183f9f axiom, universe-pinned; `old_from_new : OldAxiomType.{u}`,
`new_from_old (h : OldAxiomType.{u}) … : StonesBijectionNontrivialProperty H _hH`, and the strict
`example : OldAxiomType.{u} := @stones_theorem_bijection_nontrivial_axiom.{u}` all elaborate
(defeq). Both directions: `[propext, Classical.choice, Quot.sound]`. `env.find?` reports
`KIND: thmInfo` for the retired name.

## R2-closure (info, KERNEL-CHECKED): every listed declaration is the kernel three
Same probe. `#print axioms` = `[propext, Classical.choice, Quot.sound]` for:
stones_theorem_bijection_nontrivial_axiom, stones_theorem_unconditional (the only two
pre-landing census carriers), stonesEquivB, stonesEquivB_generator, all 12
StonesBijectionNontrivialProperty.equiv* Path-β projections (equiv, equiv_symm_isSelfAdjoint,
equiv_generator, equiv_bijective, equiv_injective, equiv_surjective,
equiv_symm_generator_round_trip, equiv_apply_map_zero, equiv_apply_norm_preserving,
equiv_apply_injective, equiv_apply_strong_continuity, equiv_apply_map_add), BorelPVM.stoneGroupB,
BorelPVM.generator_stoneGroupB, StronglyContUnitaryGroup.eq_of_generator_eq,
generator_injective, spectralUnitaryGroup_eq_stoneUnitaryB, spectralUnitaryOp_eq_offDiagOpB,
stones_theorem_reverse, stoneSpectralPVMB.
## R3-gate (info, KERNEL-CHECKED): assert_axiom_retired fails on a re-planted axiom; root placement non-vacuous
`retire_02_gate_negated.lean` (imports only PhysProof.Util.AxiomCarriers, declares
`axiom PhysProof.stones_theorem_bijection_nontrivial_axiom : True`, then
`assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"`) → rc=1 with
"assert_axiom_retired failed: an axiom matching '…' IS declared in this environment … -
PhysProof.stones_theorem_bijection_nontrivial_axiom". `retire_03_gate_vacuous.lean` (same
import, no planted axiom) → rc=0: the gate passes vacuously in a leaf, exactly as the
AxiomCarriers docstring warns. The live pin sits in PhysProof.lean:948, and PhysProof.lean:162
imports PhysProof.Analysis.UnboundedOperator.StonesTheorem, so the root gate sees the
declaration and is non-vacuous. Pins 949-956 (assert_no_sorry + assert_pure_kernel on the
theorem, stones_theorem_unconditional, stonesEquivB, stoneGroupB, generator_stoneGroupB,
eq_of_generator_eq, spectralUnitaryGroup_eq_stoneUnitaryB) match the probe-01 closure.
## R4 (info, KERNEL-CHECKED): sign convention and content at E = dirac a; stonesEquivB non-constant
`retire_04_dirac_sign.lean` rc=0, all six results on the kernel three:
- `stoneGroupB_dirac_apply (a t) (x : H)`: `((stoneGroupB (dirac a)).U t).toClm x = exp(I·t·a) • x`
  on every complete H (proof: ext_inner_left + offDiagOpB_inner + offDiagIntegralB_dirac).
- `generator_stoneGroupB_dirac_domain` (every x is in the domain) and
  `generator_stoneGroupB_dirac_apply`: generator.toFun ⟨x,_⟩ = (a:ℂ) • x. So the convention
  `(U(t)x − x)/(it) → a·x` for `U(t) = e^{ita}` is the one landed (generator = a·id, not −a·id).
- `stonesEquivB_idOp_eq [Nontrivial H]`: `stonesEquivB ⟨idOp, idOp_isSelfAdjoint⟩ = stoneGroupB (dirac 1)`
  (via eq_of_generator_eq + stonesEquivB_generator + generator_stoneGroupB +
  idOp_eq_unbOperatorB_dirac_one), hence `stonesEquivB_idOp_apply`: the top-level bijection sends
  the identity operator to multiplication by e^{it}.
- `stonesEquivB_not_constant : ∃ A B : {A // IsSelfAdjoint}, stonesEquivB A ≠ stonesEquivB B` on ℂ
  and `two_distinct_selfadjoint_on_C` (the operator side has two distinct inhabitants).
## R5 (info, KERNEL-CHECKED): both mutants die AND their statements are kernel-refuted (falsity controls)
`retire_05_mutant_refutations.lean` rc=0, kernel three on all three:
- M1 (eq_of_generator_eq with hypothesis weakened to equal generator DOMAINS):
  `mutant_M1_domain_refuted : ¬ ∀ G₁ G₂ : SCUG ℂ, G₁.generator.domain = G₂.generator.domain → G₁ = G₂`.
  Route: phaseGroup = stoneGroupB (dirac 1) and trivialGroup = stoneGroupB (dirac 0) on ℂ (new
  identifications, via R4a), both generator domains = ⊤, groups differ (phaseGroup_ne_trivialGroup).
- M1' (agreement at t=0): `mutant_M1'_U0_refuted` likewise.
- M2 (generator_stoneGroupB with conclusion `∫ (−λ) dE`):
  `mutant_M2_neg_refuted : ¬ ∀ E : BorelPVM ℂ, (stoneGroupB E).generator = unbOperatorB E (fun t => -(t:ℂ)) _`
  at E = dirac 1, x = 1: the true theorem gives ⟪x,Tx⟫ = ⟪x,x⟫, the mutant gives −⟪x,x⟫, so x = 0.
Planted mutants (landed proof bodies under the mutated statements) both fail to elaborate:
`retire_06_planted_M1.lean` → "Application type mismatch … h has type G₁.generator.domain =
G₂.generator.domain but is expected to have type G₁.generator = G₂.generator";
`retire_07_planted_M2.lean` → two type mismatches at mem_unbDomainB_idℂ_of_mem_generator_domain
(x ∈ E.unbDomainB idℂ vs x ∈ (E.unbOperatorB (fun t => -↑t) _).domain). Since the mutated
statements are refuted, these are genuine falsity controls, not route-sensitivity kills.
## R6-a (info, REASONED): no hidden [Nontrivial H] beyond the bounded-transform lift
Every `[Nontrivial H]` added by the landing (StonesTheorem: stoneSpectralPVMB,
val_eq_unbOperatorB_stoneSpectralPVMB, generator_stoneGroupB_stoneSpectralPVMB, stonesEquivB,
stonesEquivB_apply/_symm_apply/_generator, two StoneChecksB examples; BorelGradeUnbounded:
resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded, inner_offDiagOpB_unitClip,
boundedTransformClm_eq_offDiagOpB, boundedTransform_toClm_eq_offDiagOpB) mentions
`BoundedTransformLift.spectralBorelPVMUnbounded`, whose signature
(BoundedTransformLift.lean:175-176) requires `[Nontrivial H]`; the binder is needed for the
STATEMENT to typecheck, not smuggled into a proof. stoneGroupB, generator_stoneGroupB,
eq_of_generator_eq, spectralUnitaryGroup_eq_stoneUnitaryB carry no Nontrivial (probe 04 used
stoneGroupB on an arbitrary complete H).

## R6-b (info, REASONED): the case split in stones_theorem_unconditional is still needed
The statement quantifies over every complete H with no nontriviality hypothesis, while
stonesEquivB needs `[Nontrivial H]` (inherited as above). The Subsingleton branch is proved
honestly (`stones_theorem_unconditional_of_subsingleton`, private, unchanged) and the
nontrivial branch is the theorem; the split cannot be removed without a Nontrivial-free lift.
Prose at StonesTheorem.lean:4145-4147 says exactly this.

## R6-c (info, KERNEL-CHECKED + grep): downstream consumers
No Lean file outside StonesTheorem.lean/PhysProof.lean uses stones_theorem_unconditional,
stonesEquivB or the retired name in code (only prose). The pre-landing census's two carriers
are both pure kernel now (probe 01). `#print axioms` of stones_theorem_unconditional and the
Path-β surface: kernel three.

## R6-d (info, KERNEL-CHECKED): assert_pure_kernel can fail
`retire_08_pure_kernel_negated.lean` (theorem resting on a planted local axiom) →
"assert_pure_kernel failed: 'RetireLens.restsOnPlanted' depends on non-standard axiom(s)
[RetireLens.planted]". So the eight PhysProof.lean:949-956 pins are gates that can fail.

## R6-e (low, REASONED): tracked report artifacts at b17079352 are pre-landing and still list the Stone axiom as live
`.axiom-closure-census.json` at HEAD (generated 2026-09-26; commit is 2026-09-29T17:33Z) lists
`PhysProof.stones_theorem_bijection_nontrivial_axiom` under `impure` and `carriers`; the working-tree
copy (generated 2026-09-29T16:44Z, also pre-commit) does too. `.axiom-stratification.json` (HEAD
2026-09-26; working tree 2026-09-29T17:00Z, mtime 11:00 -0600 < commit 11:33) lists it as axiom
"level 2 Mathlib Debt … line 2987" with 43 trust-score node closures containing it. Re-running
scripts/axiom-stratification.py with OUTPUT redirected to the scratchpad (tracked file untouched,
mtime unchanged) gives total_axioms 147, Stone absent, 0 closures: the reports are stale, not
wrong about the tree they read. Detectors that read the cached census (`make warrant-empty`,
genuine-closure-check) will report the retired name until `make axiom-carriers` / `make end`
regenerates. Not a landing defect; a lifecycle note.

## R6-f (low, REASONED): stale prose that still frames the retired name as an axiom template
- StonesTheorem.lean:3812-3816 (end of the s336 postmortem): "Estimated LOC for full retirement
  (s336 estimate, in-house since s397): ~80 LOC … ~40 LOC" — the retirement has landed; the
  estimate paragraph is historical and should say so (the paragraphs above it were updated).
- HaagKastler.lean:673-677 and SpectralGapUndecidability.lean:691-693 cite
  `stones_theorem_bijection_nontrivial_axiom (StonesTheorem.lean)` as a "session-250 template"
  for the Mathlib-debt-axiom pattern; it is now a theorem, so the template pointer is stale.
- StonesTheorem.lean:11 (diffRationale header): "stones_theorem_unconditional closed s250 via
  case-split + the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom" — no s913 note
  in the header line (the .sorry-db diffRationale mirrors it).

## R6-g (info, REASONED): no axiom or sorry tokens in the two changed analysis files
grep `^axiom|^private axiom` over StonesTheorem.lean and BorelGradeUnbounded.lean: none. The
4ca183f9f→b17079352 diff adds no `sorry` token outside guard/prose lines.
