# retire lens findings (s913 land verify)

## R1 — Statement identity (KERNEL-CHECKED, info)
Probe: META/s913-land-verify/retire/retire_01_statement_identity.lean, rc=0, no sorry.
- Textual: old axiom text (45a20ce86 ItFromBitBridge.lean:467-472) and landed theorem (460a785f1 :481-486) are byte-identical in binders and conclusion.
- Direction 1: old statement verbatim proved by `mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b _hab _hspec_empty` -> axioms [propext, Classical.choice, Quot.sound].
- Direction 2: `axiom oldVanishesCopy` (old text) -> landed statement derived -> axioms [propext, Classical.choice, oldVanishesCopy, Quot.sound].
- Direction 3: `example : type_of% @oldVanishesCopy.{u} = type_of% @mathlib_debt_...{u} := rfl` compiles — the Pi-types are DEFINITIONALLY equal (syntactically equal after universe pinning; without `.{u}` the only mismatch is the fresh universe parameter u_1 vs u_2 of two separate polymorphic declarations, which is not a statement difference).
- Direction 4/5: `example : type_of% @oldVanishesCopy.{u} := @mathlib_debt_...{u}` and the converse compile (each term inhabits the other's type with no unfolding).
- `#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum` = [propext, Classical.choice, Quot.sound]. Name-preserving retirement confirmed.

## R2 — Closure (KERNEL-CHECKED, info)
Probe A: retire_02a_closure_bridge.lean rc=0. ALL of the following print exactly [propext, Classical.choice, Quot.sound]:
  PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum, bit_implies_it_unconditional,
  mathlib_debt_spectralMeasure_Ici_nonzero_of_excited, it_from_bit_bridge, it_from_bit_bridgeB,
  spectrum_avoids_gap, spectrum_avoids_gapB, and the proof's four dependencies
  (eq_unbOperatorB_of_spectralMeasure, BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet,
  UnboundedOperator.norm_le_of_mem_resolventSet, ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM).
Carriers at 45a20ce86: `.axiom-closure-census.json` (query_scope declaring-module-v1) listed exactly 2 carriers:
  PhysProof.bit_implies_it_unconditional and the axiom itself. Both are now pure kernel. NO declaration still carries any other axiom.
Probe B: retire_02b_closure_experiments.lean rc=0. `.axiom-dependency-matrix.json` at 45a20ce86 attributed 19 experiments to the
  axiom (DigitalTest x3, LandauerTest x2, ParticleZooTest x14) — that attribution is SOURCE-GRAPH reachability (script Step 3),
  not #print axioms. All 19 `lean_def`s (planck_length_codata, holometer_null_result, hogan_holographic_noise_prediction,
  landauer_erasure_berut, landauer_erasure_jun, z_boson_mass, z_boson_width, tau_lepton_mass, electron_mass_mev, muon_mass_mev,
  proton_mass_mev, neutron_mass_mev, pion_charged_mass, pion_neutral_mass, kaon_charged_mass, jpsi_mass, upsilon_mass,
  neutron_lifetime, muon_lifetime_us) print [propext, Classical.choice, Quot.sound] (19/19; 5 matrix `name`s differ from `lean_def`).
  Note: none of the three Validation files imports ItFromBitBridge; they never carried the axiom at kernel level.

## R2-note — Working-tree census is stale (REASONED, low)
Uncommitted `.axiom-closure-census.json` (generated 2026-09-29T16:18Z, i.e. 10:18 local, BEFORE ItFromBitBridge.lean's 10:31 mtime)
still lists `PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum` as a live axiom with carriers
[bit_implies_it_unconditional, itself]; `.axiom-dependency-matrix.json` (2026-09-26) likewise. The committed copies at HEAD are the
2026-09-26 snapshot. Its `lean_max_mtime` (Sep 26) no longer matches the tree, so `cache_pair_usable` will miss and `make axiom-carriers`
regenerates. Not a Lean defect; a close-out-ordering note (run `make axiom-carriers` before any detector that reads the census — memory
feedback_detector_reads_cached_census).

## R3 — Negated control of the root gate (KERNEL-CHECKED, info)
retire_03a_gate_negated.lean (imports ONLY PhysProof.Util.AxiomCarriers; declares
`axiom PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum : True`; then the root's assert line): rc=1 with
  "error: assert_axiom_retired failed: an axiom matching 'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' IS declared
   in this environment. ... - PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum". The gate CAN fail.
retire_03b_gate_vacuous.lean (same import, no axiom declared): rc=0 — passes VACUOUSLY (name simply not imported).
Root non-vacuity: PhysProof.lean:456 `import PhysProof.Targets.ItFromBitBridge` (direct import), and the gate lines are at
PhysProof.lean:898-900 + :904, so in the root environment the theorem by that name IS present and the absence-of-axiom check is real.
Also the root pairs it with assert_pure_kernel (:900, :904), which is the non-vacuous half: a re-declared axiom would be caught by
assert_axiom_retired, a sorry or any other axiom in the closure by assert_pure_kernel.

## R3-note — Gate failure message cites a registry that does not record this name (REASONED, low)
PhysProof/Util/AxiomCarriers.lean:607 hardcodes "The registry (.refuted-axioms.json) records this name as retired" in the
assert_axiom_retired failure text, but the command does not read that file, and `grep -c vanishes_off_spectrum .refuted-axioms.json`
= 0: this axiom was retired by PROOF (not refuted) and is not in the registry. For this subject the message's second sentence is false.
Cosmetic; the gate's verdict is unaffected. Suggested wording: "This name is pinned as retired at the asserting site, so either ...".

## R4 — Planted mutant on the landed §10 support lemma (KERNEL-CHECKED, info)
Control retire_04a_support_control.lean: verbatim `_m` copies of norm_unbOpB_idℂ_sub_smul_le_of_band, exists_band_proj_zero_of_mem_resolventSet,
proj_Ioo_eq_zero_of_forall_band, proj_Ioo_eq_zero_of_forall_mem_resolventSet (BorelGradeUnbounded.lean:1638-1764): rc=0; all four print
[propext, Classical.choice, Quot.sound].
Mutant retire_04b_support_mutant.lean (diff vs control: ONLY δ → δ/2 at the pointwise bound `|t - r| ≤ δ/2`, propagated through hpt, hint,
hfinal, the band lemma's conclusion, and h2/h3/h4 of the consumer; see `diff` in transcript / files): rc=1. Errors at 59:35 (the planted
line) and nowhere else: "linarith failed to find a contradiction" with the residual goals `t - r < -(δ/2) ⊢ False` and `δ/2 < t - r ⊢ False`,
i.e. exactly the false half-band. #print axioms: band_m and exists_band_m and proj_Ioo_eq_zero_of_forall_mem_resolventSet_m carry
[propext, sorryAx, Classical.choice, Quot.sound]; the cover lemma proj_Ioo_eq_zero_of_forall_band_m stays pure (it does not use the
mutated lemma). sorryAx is NOT silently absent: the discharge's closure shows the hole. So the compile measures the mathematics at the
band estimate, and the landed proof is not route-insensitive at that site.
Classification: the planted site's statement is FALSE (t = r + 3δ/4 ∈ (r−δ, r+δ) has |t−r| = 3δ/4 > δ/2) — a kernel refutation of the
pointwise statement is in retire_04c (see below) so this is a FALSITY CONTROL at the pointwise level; at the operator level the
mutated theorem is refuted only if a Dirac PVM instance is available (see R4c note).

## R4c — The mutant is a FALSITY CONTROL, not a route-sensitivity kill (KERNEL-CHECKED, info)
retire_04c_mutant_refuted.lean rc=0, both pure kernel [propext, Classical.choice, Quot.sound]:
- `mutant_pointwise_band_false : ¬ (∀ r δ, 0 < δ → ∀ t ∈ Ioo (r-δ) (r+δ), |t - r| ≤ δ/2)` (witness r=0, δ=1, t=3/4).
- `mutant_band_lemma_false [Nontrivial H] : ¬ (∀ E r δ, 0 < δ → ∀ w, ‖unbOpB E idℂ _ (P w) - r•P w‖ ≤ δ/2 * ‖P w‖)` where P = E.proj (Ioo (r-δ) (r+δ)):
  witness E = BorelPVM.dirac (3/4), r = 0, δ = 1, w = x ≠ 0 — the band projection is the identity and ∫λ dδ_{3/4} = (3/4)·id, so
  the LHS is (3/4)‖x‖ > (1/2)‖x‖. So the mutated STATEMENT of the landed band lemma is false, and R4b's failure is a falsity control.

## R5 — Positive instance on an unbounded operator, against the LANDED theorem (KERNEL-CHECKED, info)
retire_05_positive_instance_landed.lean (imports PhysProof.Targets.ItFromBitBridge + PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum;
NO redeclared lemmas — uses the landed `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `numberOperatorMax`,
`numberOperatorMax_spectrum_gap`, `diagOpMaxSpectralMeasure`, `diagOpMax_isSelfAdjoint_direct`): rc=0, all three pure kernel
[propext, Classical.choice, Quot.sound]:
- retire_numberOperatorMax_spectrum_empty_Ioo_zero_one : ∀ r ∈ Ioo 0 1, (r:ℂ) ∉ numberOperatorMax.spectrum
- retire_numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one : ∀ S ⊆ Ioo 0 1, (diagOpMaxSpectralMeasure (n ↦ n) _).pvm.proj S = 0
  (direct application of the landed theorem with T = N_max, E = its legacy SpectralMeasure, a = 0, b = 1)
- retire_numberOperatorMax_spectralMeasure_univ_ne_zero : E(univ) ≠ 0 (non-vacuity of the instance; H = ℓ² is nontrivial).
So the discharge is inhabited on a genuinely unbounded self-adjoint operator with an actual gap.

## R5-landing — Where a positive-instance control could live (REASONED, info)
Import-closure scan (BFS over `^import PhysProof.*` lines): ItFromBitBridge's closure (42 modules) does NOT contain
DiagonalOperatorSpectrum; DiagonalOperatorSpectrum's closure does NOT contain ItFromBitBridge; NO module in the tree has both in
its closure (so nothing existing can host the control without a new import). DiagonalOperatorSpectrum's four PhysProof imports
(DiagonalOperator, Spectrum, Closure, DiagonalOperatorMaximal) are ALL already in ItFromBitBridge's closure, so the cheapest cycle-free
options are: (a) add `import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum` to ItFromBitBridge.lean (Targets importing
Analysis is the sanctioned direction; adds exactly one module + Mathlib.Topology.Sequences to the closure) and land the three R5 theorems
in its "Positive instance" section; or (b) a new leaf under Targets/ (e.g. `Targets/ItFromBitBridgeInstances.lean`) importing both,
pinned from PhysProof.lean with assert_pure_kernel. Adding the import to DiagonalOperatorSpectrum (Analysis → Targets) is the wrong direction.

## R6 — Opportunities (KERNEL-CHECKED sketch + REASONED, info)
1. No def named *VanishesOffSpectrum* exists (the docstring at ItFromBitBridge.lean:438 names `SpectralMeasureVanishesOffSpectrum` as if it
   were a predicate; it is prose only — the fact lives only in the theorem). Nothing in the tree takes a vanishing-off-spectrum HYPOTHESIS.
2. Borel-grade twin MISSING. The flagship grade (`SpectralMeasureB` / `HasMassGapB` / `it_from_bit_bridgeB` / `yang_mills_it_from_bit`) has
   no counterpart of the retired theorem. retire_06_borel_twin_opportunity.lean (rc=0, pure kernel) proves in 4 lines from the landed
   §10 lemma + `BorelPVM.eq_unbOperatorB_of_representsBW` (+ `BorelPVM.proj_subset_zero`):
     retire_spectralMeasureB_vanishes_off_spectrum (T hsa) (E : SpectralMeasureB T hsa) (a b) (hspec_empty : ∀ r ∈ Ioo a b, (r:ℂ) ∉ T.spectrum) :
       ∀ S (hS : MeasurableSet S), S ⊆ Ioo a b → E.pvm.proj S hS = 0
   With a = 0, b = Δ this is EXACTLY the second conjunct of `BorelPVM.HasGap` (BorelSpectralMeasure.lean:107-108), i.e. the gap-below
   clause of HasMassGapB follows from spectral emptiness — the Borel-grade `bit_implies_it` route needs no all-sets SpectralMeasure.
   Candidate home: ItFromBitBridge.lean next to the B twins (§ "Borel-grade twins", lines ~298-370), or BorelGradeUnbounded §10.
3. CorrelationDecay.lean:1463-1469 (`lsi_implies_mass_gap`-style theorem) takes `hcalc : (form gap on Ω⊥) → ∀ S ⊆ Ioo 0 (α/2), E.pvm.proj S = 0`
   as a hypothesis. The landed theorem can now discharge the CONSEQUENT from spectral emptiness, so hcalc could be weakened to the genuinely
   missing piece "(form gap on Ω⊥) → (0, α/2) ∩ σ(Ham) = ∅" — a strictly smaller hypothesis. Not a free discharge (spectrum-emptiness from a
   form gap is its own theorem), but the measure-theoretic half is now available.
4. `SpectralMeasureSupportsSpectrum` (the converse, supp(E) ⊇ σ(T)) is consumed as an explicit hypothesis `hE_support` by:
   ItFromBitBridge.lean: spectrum_avoids_gap (:205), it_from_bit_bridge (:262), mathlib_debt_spectralMeasure_Ici_nonzero_of_excited (:539),
   bit_implies_it_unconditional (:718); BandGap.lean:1215 (band_gap_it_from_bit passes it to it_from_bit_bridge). Its Borel twin
   `SpectralMeasureSupportsSpectrumB` is consumed by spectrum_avoids_gapB (:323), it_from_bit_bridgeB (:353), and
   YangMillsMassGap.lean:888 (yang_mills_it_from_bit). No declaration in the tree PROVES either predicate for a concrete E; the
   converse direction remains open (it needs: resolvent construction from E(band)=0, i.e. the ⊇ half of Reed-Simon VII.2).

## Overall — everything checked out (KERNEL-CHECKED)
No critical/high finding. The retirement is name-preserving and statement-identical (defeq types), pure kernel through every carrier
(2 census carriers + 19 matrix-attributed experiments), the root gate is non-vacuous and fails on a planted re-declaration, the landed
support lemma is mutation-sensitive at its band estimate with the mutant's statement kernel-refuted, and the discharge is inhabited on N_max.
Probe files (all under META/s913-land-verify/retire/): retire_01_statement_identity.lean, retire_02a_closure_bridge.lean,
retire_02b_closure_experiments.lean (+ .out), retire_03a_gate_negated.lean, retire_03b_gate_vacuous.lean, retire_04a_support_control.lean,
retire_04b_support_mutant.lean (+ .out), retire_04c_mutant_refuted.lean, retire_05_positive_instance_landed.lean,
retire_06_borel_twin_opportunity.lean.
