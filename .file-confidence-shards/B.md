### PhysProof/Foundations/ItFromBit/ItFromBit.lean
**Confidence:** 84
**Summary:** It from Bit capstone meta-theorem; one transitive sorry from `gapDetectorUnary_correct`.

- Honest-count: 1 done genuine (`it_from_bit`)
- Open sorrys: 0 in this file (transitive sorry from `gapDetectorUnary_correct` upstream)
- Axioms: none local
- Statement integrity: pass (`hasGap_iff_finiteSpectrumHasGap` ↔, `it_from_bit` proven by `rw` + case-split)
- Contagion: clean (none of the chains touch this file)
- Physical realism: pass — Wheeler 1990 + Cubitt-Pérez-García-Wolf cited; `FiniteSpectrumHasGap` carries the standard ground-state + gap-width + excited-state conditions
- Witness depth: full at the finite-spectrum level (caveat: only finite spectra; infinite-lattice undecidability is the contrast cited inline)
- Documentation: pass — extensive Wheeler quote, references block, narrative block, dashboard YAML

**Justification:** The core equivalence `hasGap_iff_finiteSpectrumHasGap` is fully proven via the `hasGap_extract` lemma plus four `foldl_min` private auxiliaries; `it_from_bit` composes that with `gapDetectorUnary_correct` via a clean `rw + cases` pattern. The only opening is the sibling-file sorry on the BF tape-trace correctness, which is the documented project-level open task. Tests via `#check`/`#print axioms` are inline. The `assert_no_sorry it_from_bit` guard is commented out — the only minor blemish — because that transitive sorry surfaces.

### PhysProof/Foundations/ItFromBit/RegisterMachine.lean
**Confidence:** 92
**Summary:** Minsky machine model with fuel-bounded execution; sorry-free, clean infrastructure.

- Honest-count: 0 sorrys in DB, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `RMInstruction`, `RegisterMachine`, `rmStep`, `rmRun`, `rmTraceSmall` cleanly defined; two infrastructure lemmas (`rmTraceSmall_head`, `rmTraceSmall_tail`) close by case analysis
- Contagion: clean
- Physical realism: n/a (pure computation infrastructure for It from Bit)
- Witness depth: full
- Documentation: pass — Boehm 1964 + Jones 1997 + Turing 1936 references; narrative block

**Justification:** A small (217 LOC), self-contained file that defines the standard counter-machine variant and proves the `rmTraceSmall` invariant lemmas needed downstream by TuringComplete.lean. No sorrys, no axioms, full physics-context citations. The `rmTraceSmall` recursive `Prop` definition cleanly captures the UInt8-bound invariant required for the BF simulation.

### PhysProof/Foundations/ItFromBit/TuringComplete.lean
**Confidence:** 86
**Summary:** BF-simulates-register-machine compiler correctness; 4401 LOC, 16 done lemmas, sorry-free per `.sorry-db`.

- Honest-count: 16 genuine (haltSimulation, dispatchBlock_*, singleStepSimulation, multiStepSimulation, brainfuck_simulates_register_machine, etc.)
- Open sorrys: 0 per .sorry-db (all `assert_no_sorry` guards land at file end)
- Axioms: none local
- Statement integrity: pass — `brainfuck_simulates_register_machine_from_zero` properly restricts to `rmInitialState` (the FALSE-for-arbitrary-s₀ variant was deleted session 193 with documented counterexample)
- Contagion: clean
- Physical realism: n/a (pure simulation infrastructure)
- Witness depth: full (each dispatchBlock case analysed individually; `multiStepSimulation` carries the rmTraceSmall register-bound invariant through the inductive composition)
- Documentation: pass — narrative block, explicit reference to deleted false statement, dashboard ref

**Justification:** Massive but disciplined: ~30 dispatch and frame lemmas all close, the single-step and multi-step simulations compose cleanly, and the headline `brainfuck_simulates_register_machine_from_zero` proof concatenates one increment step (`+`) with the loop simulation via `bfMultiStep_trans`. Session 193 documented and removed a previously-FALSE generalisation, leaving the surviving statement honest. The wide assertion guard list (lines 4382-4399) confirms zero sorrys across all 18 listed declarations.

### PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean
**Confidence:** 78
**Summary:** Paper §4 four gap-closures as conditional-form reduction lemmas; one explicit specified-form theorem on record.

- Honest-count: 1 specified (`state_to_measurement_closure_via_A2_A3` tagged `conditional-form`/`reduction-lemma`/`in-verse-elephant-§4`/`session-306`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — module docstring openly flags the four `*_closure_via_*` theorems as reduction lemmas where content lives in the paper §4 paragraphs; `closureWitness` Type-level `Unit` vs `PLift Empty` partition encodes the 4+3 split structurally
- Contagion: clean
- Physical realism: pass — paper-anchored, Awareness-Core-imported
- Witness depth: declared-only at "structural identification of A_i with §4 paragraph" — explicitly so per docstring
- Documentation: pass — module-level § Reading guide flags the conditional-form shape openly; each theorem docstring names the paper §4 paragraph and the proof body

**Justification:** Compact (276 LOC) and unusually self-aware: the file's own docstring announces "These are conditional-form reduction lemmas" and warns sophomores not to over-read the `theorem` keyword. `state_to_measurement_closure_via_A2_A3` is on the conditional-form list; the other three (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`, `P_to_Q_partial_closure_via_awareness`) close by `rfl` or single-identifier projection. This is honest paper-compilation work, but the headline name `*_closure_via_A_i` would over-claim absent the embedded reading guide. The structural Type-level partition (Unit vs PLift Empty across 7 gaps) is the genuine kernel-checkable content.

### PhysProof/Foundations/Metatheory/HonestGaps.lean
**Confidence:** 86
**Summary:** Three permanent paper-§8 sorrys (Is→Ought, Predicate→Extension, Vagueness-Ontological); the sorrys ARE the content.

- Honest-count: 3 stuck (all permanent-by-design / honest-open-gap / paper-admission / in-verse-elephant-§8)
- Open sorrys: 3 permanent — `is_implies_ought_gap`, `predicate_extension_gap`, `vagueness_ontological_gap`. No `_unconditional` companion needed: these are themselves the unconditional honest admissions.
- Axioms: none local
- Statement integrity: pass — Williamson 1994 + Whitehead/Segall + Hume cited explicitly as the open-gap sources; "Why typed `sorry`, not `axiom`" rationale documented
- Contagion: clean
- Physical realism: pass — paper-published claims tied to the AWARENESS framework, with the four-condition `IsAware` structure in scope
- Witness depth: full as honest admissions; "DO NOT DISCHARGE" instruction repeated three times
- Documentation: pass — extensive policy block, explicit retirement policy ("Write a separate paper")

**Justification:** Anchored example for the rubric; matches the project's documented policy that paper §8 admissions are preserved. Each sorry has the right type signature for the gap it admits (e.g. `predicate_extension_gap` quantifies over models extending an intension to a Bool function and asserts uniqueness). Closing one would falsify the framework; the file documents this and the auditor toolchain (`_sorry_classify.py`'s `permanent` class) routes them out of the effort-protocol queue. Confidence is at the high end of the permanent-admission band by design.

### PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean
**Confidence:** 70
**Summary:** Local stub adapter for Mario Carneiro's Lean4Lean; 4 named L4-stratified discharge-target axioms with concrete retirement plan.

- Honest-count: structural conversion + 4 `axiom` discharge targets + opaque `OnCtx`/`WFEnv`/`AgreesWithLean4Lean` predicates; no `theorem` claims new metatheory
- Open sorrys: 0
- Axioms: 4 local at L4 (`uniq_through_adapter`, `closedN'_through_adapter`, `weakN_through_adapter`, `isType_through_adapter`)
- Statement integrity: pass — each axiom carries DISCHARGE/REFERENCE comments naming `Lean4Lean.VEnv.IsDefEq.*` and the relevant arXiv:2403.14064 lemma
- Contagion: clean — `toVExpr`/`toVExprCtx` defs are total (no sorry-in-def)
- Physical realism: n/a (kernel-metatheory adapter)
- Witness depth: declared-only — the adapter does not prove the metatheorems; it pre-stages a single-edit replacement when Lean4Lean publishes a v4.30 branch
- Documentation: pass — extensive Part I-V structure, four divergence categories named, session-253 verification of upstream commit `9e068dc` (2026-04-13)

**Justification:** This is honest scaffolding work: the file announces in its docstring that no metatheorems are proved here, the four axioms are the only new mathematical content, and each carries a named upstream theorem to be replaced by a one-line `theorem ... := adapter.foo args` once the `[[require]]` collision at `Batteries.List.splitOnP` resolves. The L4 stratification is appropriate (referenced as `lean4lean` keyword) but slightly weak — these are arguably L2 Mathlib-debt under the project's "in-house construction" policy. The `OnCtx`/`WFEnv` opaque Props avoid silent True-discharge. Lower-bound 70 reflects that it is not *yet* mathematics, only adapter shape.

### PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean
**Confidence:** 80
**Summary:** Five-to-four correspondence between proof-kind buckets and Jaimungal phenomena; tautology-of-construction openly admitted.

- Honest-count: 5 `rfl` exhibits + 1 omnibus theorem `five_to_four_correspondence`, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — module docstring's "Reading guide" explicitly says "Every theorem in this module is a tautology of construction" and points readers to the exhibit-citation docstrings
- Contagion: clean
- Physical realism: pass — links to concrete PhysProof anchors per row (`spectral_gap_implies_exponential_decay`, `yang_mills_existence_and_mass_gap`, GUT embeddings, `honest_count_pipeline_live_axiom`, session-270 scanner fix)
- Witness depth: declared-only — the bijection is what the function `classifyPhenomenon` makes it; the load-bearing content is the exhibit citations in the five `*_exhibit` docstrings
- Documentation: pass — Part by part section, "What this module does NOT do" section, regression-fence comment for adding a 6th bucket

**Justification:** The module is unusually candid: docstrings say in plain English that the omnibus is a tautology and the content lives in the exhibit citations. This is exactly what the rubric's "honesty is non-negotiable" principle requires when the kernel-proof is shallow but the kind-bucket-vs-phenomenon labelling is the publishable claim. The 5×5 case-split for injection (`first | rfl | (simp [...] at h)`) closes cleanly. Confidence sits 5 below `Awareness/Core` because the tautology-of-construction shape limits how much the file's typechecking actually pays for.

### PhysProof/Foundations/Metatheory/SheafOfSorries.lean
**Confidence:** 65
**Summary:** Paper §5-§6 cohomological skeleton; five L4 `axiom`s naming research-direction propositions explicitly as research direction.

- Honest-count: structure + 5 axioms (3 H^i propositions + 2 §6 falsifiers); no `theorem` claims
- Open sorrys: 0
- Axioms: 5 local at L4 (`H0_global_sections_axiom`, `H1_cech_blocked_axiom`, `H2_cech_cornucopia_axiom`, `correspondence_falsifier_specified_to_H1`, `correspondence_falsifier_axiom_discharged_to_H2`)
- Statement integrity: pass — module docstring quotes the paper's own "research directions, not theorems" disclaimer; each axiom docstring names a Mathlib retirement path (Alexandrov sheaf cohomology) and explicitly disclaims attempt
- Contagion: clean
- Physical realism: pass — `ModuleDAG`/`ImportLE` carry concrete content; the cohomology classes themselves are stated abstractly per the paper
- Witness depth: declared-only — explicitly so; full Tier 4 noted as ~5 session-blocks of work
- Documentation: pass — explicit "Why skeleton, not full Tier 4" rationale, paper falsifier list, retirement plan named per axiom

**Justification:** Honest research-direction placement: an `axiom` rather than `theorem ... := sorry` is the project's preferred idiom for "we are stating but not attempting." The 5-axiom load is sizeable for a 246-LOC leaf but each names a precise Mathlib retirement target and is bounded by paper §6's own disclaimer that the cohomological reading is conjectural. Confidence is 15 below RevElephantTaxonomy because the L4 axiom load is heavier and the kernel-checkable content (a `ModuleDAG` structure plus `Module := String`) is thinner.

### PhysProof/Foundations/Metatheory/Soundness.lean
**Confidence:** 72
**Summary:** Lean4Lean metatheorem statements as L2 Mathlib-debt axioms + two weak BF-simulability theorems with documented restrictions.

- Honest-count: 6 axioms (L2) + 2 weak `theorem`s (`typeCheck_rm_simulable`, `verified_typeCheck_bf_simulable`) marked as weak existentials in their own docstrings + 1 conditional-form `self_verification_chain`
- Open sorrys: 0
- Axioms: 6 local at L2 Mathlib-debt (`IsDefEq`, `IsDefEq.closedN'`, `IsDefEq.isType`, `IsDefEq.uniq`, `IsDefEq.weakN`, `typeCheck_sound`) — proved upstream in Lean4Lean
- Statement integrity: finding — `typeCheck_rm_simulable` and `verified_typeCheck_bf_simulable` admit trivial halt-only / empty-program witnesses; the docstrings flag this openly ("WEAK statement: it asserts only that some RM halts on all inputs, NOT that the RM computes the same result as `typeCheck`"). `self_verification_chain` takes its conclusions as hypotheses (h_sound, h_bf, h_itfrombit) and projects.
- Contagion: clean (per .contagion-db)
- Physical realism: pass — Carneiro 2024 + Church 1936 + Cutland 1980 cited; the four metatheorems are the standard kernel ones
- Witness depth: declared-only on the simulability theorems (the strong simulation-correctness statement is documented but not formalised)
- Documentation: pass — "WEAK statement" warnings, future architectural change documented inline, narrative block calls out the caveat

**Justification:** The 6 L2 axioms are appropriately stratified ("Mathlib Debt — Lean kernel metatheory proved in Lean4Lean") and each names a discharge target in `Lean4LeanAdapter`. The two weak simulability theorems are scientifically delicate: their type signatures admit trivial witnesses, and the docstrings document this openly with "the strong statement requires finite VEnv encoding". This is borderline conditional-form-via-vacuous-existential, but the open admission via a NOTE in the body is the right honesty move and the underlying scaffolding (Cantor pairing, encodeVLevel, godelEncode) is real downstream-useful content. The file pulls weight as the kernel-soundness anchor for the project.

### PhysProof/Foundations/Metatheory/VExpr.lean
**Confidence:** 88
**Summary:** Lean4Lean type-theoretic ports (VLevel, VExpr, VEnv, VConstant); honest `outOfFuel` typechecker stub.

- Honest-count: 2 done genuine `def` (`typeCheck` stub, `VEnv.size` noncomputable) + 1 trivial `theorem typeCheck_total`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `typeCheck` returns `.outOfFuel` always, the docstring says "the stub is honest: it says I couldn't decide", `typeCheck_sound` (in Soundness.lean) is then vacuously satisfied — this is documented and intentional
- Contagion: clean — both sorry'd defs were eliminated; `typeCheck` and `VEnv.size` are now total
- Physical realism: pass — Carneiro 2024 + Coquand-Abel 2020 + Carneiro 2019 thesis cited
- Witness depth: declared-only at the stub level — the real fuel-bounded checker lives in Lean4Lean upstream; the project documents the toolchain mismatch
- Documentation: pass — Part I-V section structure, full constructor-by-constructor docstrings on each inductive

**Justification:** A clean port of Lean4Lean's verified-typechecker types, with the right inductives (`VLevel` 5 constructors, `VExpr` 6 constructors, `Reduction` 5 constructors, `TypeCheckResult`), the right structures (`VConstant`, `VDefEq`, `VEnv`, `VLocalDecl`), and the `Closed` predicate that Soundness consumes. The `typeCheck := .outOfFuel` stub is the right honest move to eliminate sorry-in-def contagion while documenting the toolchain mismatch. The `noncomputable VEnv.size` via `Set.ncard` is honest about the infinite-domain `constants : Lean.Name → ...` field. Tests via `#check` / `example`. 88 reflects strong infrastructure with the stub as the only declared-only portion.

### PhysProof/Foundations/PhysicalConstants.lean
**Confidence:** 90
**Summary:** Fundamental constants (ℏ, c, G, e, k_B) typed via `Quantity`; positivity proved; NaturalUnits/PlanckUnits typeclasses.

- Honest-count: 5 def + 3 positivity theorems + 2 typeclasses, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — constants set to 1 in natural/Planck units, only positivity is load-bearing for downstream proofs (documented inline); `G_dim` and `kB_dim` carry correct SI exponents
- Contagion: clean
- Physical realism: pass — CODATA 2018 cited + Weinberg + Peskin-Schroeder; SI numerical values in docstrings ("ℏ ≈ 1.054571817 × 10⁻³⁴ J·s"); dimensions match standard conventions
- Witness depth: full at the natural-units level (the only level the project uses)
- Documentation: pass — full dashboard YAML, narrative block, references block

**Justification:** Foundational, sorry-free, well-anchored. The "constants set to 1" is the standard QFT convention and is documented; what is load-bearing is the type-level dimensional tagging, which propagates correctly into `Units.lean`. The three positivity theorems (`hbar_pos`, `c_pos`, `G_pos`) close by `norm_num`. The `NaturalUnits`/`PlanckUnits` typeclasses correctly capture the convention via `hbar_eq_one`/`c_eq_one`/`G_eq_one` fields. 90 is appropriate for a clean foundational file.

### PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean
**Confidence:** 80
**Summary:** BD action on causal sets with explicit 2D coefficients + Glaser closed-form general-d coefficients; 2-chain example proved.

- Honest-count: 1 def `bdCoefficient`, 1 done `bdAction_singleton`, 1 axiom-discharged `bdAction_continuum_limit`, 1 done `bdAction_2d_chain_example` (proved s254)
- Open sorrys: 0
- Axioms: 1 L4 frontier-research (`BDActionContinuumLimitHolds.placeholder`)
- Statement integrity: pass — `bdAction_singleton` previously had wrong statement (Subsingleton); session 165 corrected to `IsEmpty C` — false-statement caught and fixed; `bdAction_2d_chain_example` proves an existential at value 6, computed via three contributions of `bdCoefficient2d 0 = 2`
- Contagion: clean
- Physical realism: pass — Benincasa-Dowker 2010 + Surya 2019 + Dowker-Glaser 2013; correct BD coefficients C_0=2, C_1=-8, C_2=8 for d=2; Cayley-Menger Glaser closed-form for general d
- Witness depth: full on the 2D 2-chain instance + structural definitions; declared-only at the continuum-limit (frontier-research)
- Documentation: pass — references block + narrative + per-definition docstrings

**Justification:** The Glaser closed-form coefficient definition (general-d formula via Gamma functions) is real mathematical content; the d=2 special case is exactly proved (`bdAction_2d_chain_example` walks through powerset filtering, Cayley-Menger, and three `if_pos`/`if_neg` cases for the canonical Fin 2 chain). The continuum-limit axiom is the only frontier-research item, properly stratified. False-statement-fix history (session 165) is documented. 80 reflects strong foundational work with one frontier-research axiom load and one Cayley-Menger general-d branch that defaults to `.toList` (correct but not exercised in this file).

### PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean
**Confidence:** 76
**Summary:** Foliated mesh + CDT action; 2 frontier-research axiom-discharges (phase structure, spectral dimension reduction).

- Honest-count: 1 done `cdtReggeLimit`, 2 axiom-discharged (`cdtPhaseStructure`, `cdtSpectralDimensionReduction`), 1 done `CDTAction_zero`
- Open sorrys: 0
- Axioms: 2 L4 frontier-research (`CdtPhaseStructureHolds.placeholder`, `CdtSpectralDimensionReductionHolds.placeholder`)
- Statement integrity: pass — `cdtReggeLimit` carries linear-decomposition content (kappa0 vs kappad+Delta) restructured s251 from a silent True placeholder; `FoliatedMesh` correctly carries Lorentzian signature via `timelike_neg` and `spacelike_pos`
- Contagion: clean
- Physical realism: pass — Ambjorn-Jurkiewicz-Loll 2000/2005 + Loll 2019; phase structure A/B/C named correctly; dimensional reduction matched against asymptotic safety / Horava-Lifshitz / causal sets
- Witness depth: full at the structural level; declared-only at the simulation-result axioms (correct since phase structure is known only from Monte Carlo)
- Documentation: pass — phase A/B/C plus dimensional reduction context

**Justification:** Two simulation-result axioms (Phase structure / d_s running 4→2) are the right L4 admission — these are open physics, no analytic proof exists. The Lorentzian-signature constraint is correctly imposed at the type level. `cdtReggeLimit` was upgraded session 251 from a silent axiom-discharge to provable linear decomposition (`ring`) — a positive shift. 76 reflects 2 frontier-research axioms in a 280-LOC file.

### PhysProof/Foundations/Pregeometry/CausalSet.lean
**Confidence:** 86
**Summary:** Bombelli-Lee-Meyer-Sorkin causal sets; rich theorem library + one L3 physics-standard axiom.

- Honest-count: 12+ done genuine theorems (chain/antichain emptiness, link-interval card, monotonicity, etc.), 1 axiom (`order_plus_number_eq_geometry`)
- Open sorrys: 0
- Axioms: 1 L3 physics-standard (`order_plus_number_eq_geometry` — Malament 1977 + volume-from-counting)
- Statement integrity: pass — `IsLink`/`IsChain`/`IsAntichain` correctly stated; `causalVolume_self = 1`, `causalVolume_pos_of_le`, `causalPast_mono`, `causalFuture_mono` all close cleanly
- Contagion: clean
- Physical realism: pass — Bombelli et al. 1987 + Malament 1977 + Surya 2019 + Sorkin 2003; `CausalSet` extends `PartialOrder` + `LocallyFiniteOrder` + `Countable` exactly
- Witness depth: full on the kinematic side (chain/antichain/volume); declared-only at the geometry-determines axiom (since Lorentzian differential geometry is not in Mathlib)
- Documentation: pass — quoted Wheeler context, explicit "It from Bit" connection, per-definition docstrings

**Justification:** The class definition `CausalSet C extends PartialOrder C, LocallyFiniteOrder C` with `[countable : Countable C]` is the textbook formalisation. The 12 elementary theorems all close by `Finset` reasoning + `simp [...]`. The single axiom (`order_plus_number_eq_geometry : CausalSetDeterminesGeometry`) is properly stratified L3 physics-standard with named retirement target (Lorentzian manifolds in Mathlib) and is the appropriate placement of a deep physical claim. 86 reflects strong foundational work.

### PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean
**Confidence:** 78
**Summary:** Rideout-Sorkin growth dynamics; Bell causality + general covariance structures + one frontier-research classification axiom.

- Honest-count: 1 axiom-discharged `rideoutSorkinClassification`, 1 done `csg_originary` (proved from BellCausality field), 1 done `csg_preserves_causet`
- Open sorrys: 0
- Axioms: 1 L4 frontier-research (`RideoutSorkinClassificationHolds.placeholder`)
- Statement integrity: pass — `BellCausality.past_determines_prob` correctly captures the past-only dependence; `GeneralCovariance.label_invariance` requires bijectivity + order-iso + transports the past set via `Finset.map`. Session 258 restructured `csg_originary` from True-placeholder to the concrete Bell-causality conclusion.
- Contagion: clean
- Physical realism: pass — Rideout-Sorkin 2000 + Varadarajan-Rideout 2006 + Surya 2019; `LabeledCauset` carries the three partial-order axioms explicitly
- Witness depth: full at the structural level; declared-only at the classification theorem (the parametric family of t_k coupling constants)
- Documentation: pass — references block + narrative block

**Justification:** Cleanly factored: `BellCausality` and `GeneralCovariance` are `structure`s carrying the actual physical-content fields (not bare `True`), and the proved `csg_originary` lemma exploits `BellCausality.past_determines_prob` directly. The single frontier-research axiom is the deep Rideout-Sorkin classification, which is hard combinatorial physics and properly admitted. 78 reflects one L4 axiom in 290 LOC.

### PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean
**Confidence:** 70
**Summary:** Volume + spectral dimension definitions; three frontier-research axioms; one `vacuousDecl`-flagged structure.

- Honest-count: 1 def `spectralDimension`, 3 axiom-discharged (`spontaneous_dimensional_reduction`, `law_without_law`, `bit_count_determines_dimension`), 1 done `n20q_entropy_bound`
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: finding — `NegativeTwentyQuestions.consistent` field is `∀ k, True`, flagged with `@[nolint vacuousDecl]`; `n20q_entropy_bound` concludes `numQuestions ≤ numQuestions := le_refl`. These are intentional placeholders documented in the docstring
- Contagion: clean
- Physical realism: pass — Carlip 2017 + Ambjorn-Jurkiewicz-Loll 2005 + Wheeler 1980 cited; `volumeScalingDimension` and `spectralDimension` definitions match the textbook formulas; `spectralDimension_zero` and `spectralDimension_of_constant` close by `simp`
- Witness depth: declared-only at the three physics axioms; the `NegativeTwentyQuestions` structure is genuinely vacuous (`consistent : ∀ k, True`), with the docstring noting "consistency requires a constraint function"
- Documentation: pass — Wheeler quote, references, per-axiom retirement targets

**Justification:** Strong on the kinematic side (`graphBallSize`, `volumeScalingDimension`, `spectralDimension` plus `graphBallSize_pos`, `spectralDimension_zero`, `spectralDimension_of_constant`). However the `NegativeTwentyQuestions.consistent : ∀ k, True` field is openly vacuous — the `@[nolint vacuousDecl]` is honest, and the docstring says so, but it does drag down witness depth. Three L4 frontier-research axioms in a 252-LOC file is a heavier load than CausalSet's one L3. The spontaneous dimensional reduction is a genuine open physics problem (no analytic proof exists across CDT/asymptotic-safety/etc.), making the L4 placement honest.

### PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean
**Confidence:** 74
**Summary:** Lorentzian manifold axiomatisation + faithful embedding; three frontier-research conjecture axioms.

- Honest-count: 1 structure `LorentzianManifold`, 1 structure `FaithfulEmbedding`, 3 axiom-discharged (`hauptvermutung`, `malament_theorem`, `kleitman_rothschild_statement`), 2 done (`faithful_order_preserving`, `faithful_order_reflecting`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `LorentzianManifold` carries causal_refl/antisymm/trans + volume_nonneg; `FaithfulEmbedding` requires injectivity + order_preserving (in both directions, via ↔)
- Contagion: clean
- Physical realism: pass — Malament 1977 + Bombelli-Meyer 2004 + Hawking-King-McCarthy 1976; opaque Hauptvermutung correctly parametrised over `(C M₁ M₂)` with two hypotheses `_e₁ _e₂ : FaithfulEmbedding`
- Witness depth: declared-only at the three named conjectures (Hauptvermutung is open in physics, Malament needs Lorentzian differential geometry, Kleitman-Rothschild needs poset counting)
- Documentation: pass — three named theorems with retirement targets

**Justification:** The structural definitions are honest; the three L4 axioms admit deep open results from physics literature. Hauptvermutung is *the* main conjecture of causal-set theory, properly admitted. The `Lorentzian manifold` axiomatisation (since Mathlib lacks Lorentzian geometry) is necessary scaffolding rather than a load-bearing physical claim. 74 reflects 3 L4 axioms in 221 LOC.

### PhysProof/Foundations/Pregeometry/ReggeCalculus.lean
**Confidence:** 78
**Summary:** Discrete GR via simplicial complexes; deficit angle + hinge area + Regge action; two frontier-research convergence/parallel axioms.

- Honest-count: 3 done genuine (`deficitAngle_eq_zero_iff`, `deficitAngle_of_flat`, `hingeArea_vertex`, `reggeAction_of_flat`, `reggeAction_disjUnion`, `reggeAction_empty`, `edgeLengthSq_symm`, `edgeLengthSq_self`), 2 axiom-discharged (`cheeger_muller_schrader`, `regge_parallels_wilson`)
- Open sorrys: 0
- Axioms: 2 L4 frontier-research (`CheegerMullerSchraderHolds`, `ReggeParallelsWilsonHolds`)
- Statement integrity: pass — `Hinge.card_eq : hingeVertices.card = d - 1` correct; `simplexVolume` cases for k=0/1/2/3 use Heron's formula; general k uses `cayleyMengerVolume`
- Contagion: clean
- Physical realism: pass — Regge 1961 + Cheeger-Muller-Schrader 1984 + Blumenthal 1953 cited; deficit angle 2π−Σθ_i correct; lattice-gauge-theory parallel table (Regge↔Wilson, deficit-angle↔plaquette-holonomy) documented
- Witness depth: full at the structural level (definition of Cayley-Menger, simplexVolume, hingeArea, reggeAction, and many elementary theorems); declared-only at convergence (deep differential geometry) and Wilson-parallel (conceptual)
- Documentation: pass — extensive references + side-by-side gravity/gauge theory table

**Justification:** Strong infrastructure: `Hinge` carries dihedral angles + cardinality witness; deficit angle + hingeArea + reggeAction definitions; many proved elementary theorems including additivity over disjoint unions and the trivial flat-mesh-zero-action. The general-k Cayley-Menger volume is implemented (not stub). Two frontier-research axioms (Cheeger-Muller-Schrader convergence + Regge-Wilson parallel) are properly admitted. 78 reflects 2 L4 axioms in 386 LOC, balanced by genuinely deep computational geometry definitions.

### PhysProof/Foundations/Pregeometry/SpinfoamModel.lean
**Confidence:** 68
**Summary:** Spinfoam models for LQG; 7 frontier-research axioms (Barrett-Crane, EPRL, Regge limit, partition function, etc.).

- Honest-count: 7 axiom-discharged theorems
- Open sorrys: 0
- Axioms: 7 L4 frontier-research (one per major spinfoam claim)
- Statement integrity: pass — `TwoComplex` structure carries Vertices/Edges/Faces with finiteness instances + edgeSource/Target/faceBoundary; `Spinfoam` structure correctly labels each face with `SpinLabel`
- Contagion: clean
- Physical realism: pass — Barrett-Crane 1998 + EPRL 2008 + Perez 2013 cited; structural definitions match Perez review
- Witness depth: declared-only across all 7 named results (the most heavy-axiom file in this shard)
- Documentation: pass — Part-by-Part structure, references block, retirement targets named per axiom

**Justification:** The 7-axiom load (Barrett-Crane / EPRL / Regge limit / boundary / partition function / cosmological constant / composition) is a heavy load but each names a deep open or convergence-conjectural physics result with a concrete retirement target (e.g., the Regge limit needs SL(2,C) representations + asymptotic analysis of oscillatory integrals). The `TwoComplex` infrastructure is real and downstream-useful. 68 reflects the 7 L4 axioms in 387 LOC — properly admitted but a high admission count.

### PhysProof/Foundations/Pregeometry/SpinNetwork.lean
**Confidence:** 80
**Summary:** Spin networks + area/volume operators; one done area-spectrum-discreteness theorem + 3 frontier-research axioms.

- Honest-count: 1 done `areaSpectrum_discrete` (proved s254 via `List.single_le_sum`), 1 done `volumeZero_lowValence` (proved s258 from definitional case-split), 3 axiom-discharged (`volumeOperator_selfAdjoint`, `spinNetwork_from_triangulation`, `spinNetwork_holonomy`), various elementary theorems (`areaEigenvalue_nonneg`, `areaEigenvalue_empty`, `area_gap_eq`, `area_gap_pos`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `areaEigenvalue` matches Ashtekar-Lewandowski 1997 Theorem 3.1 in twice-spin encoding; `volumeEigenvalue` definition correctly restricts to `4 ≤ edges.length`; `areaSpectrum_discrete` requires `0 < gamma_lP2` and a positive-spin witness
- Contagion: clean
- Physical realism: pass — Penrose 1971 + Rovelli-Smolin 1995 + Ashtekar-Lewandowski 1997 + Thiemann textbook; `area_gap = 8π γ ℓ_P² √(3/4)` matches LQG result for j=1/2
- Witness depth: full on the discrete-spectrum content (areaSpectrum_discrete proves the lower bound `area_gap ≤ areaEigenvalue` for nonzero spin lists); declared-only on the kinematic-Hilbert-space results (volume self-adjointness needs L²(A/G, μ_AL))
- Documentation: pass — extensive operator + spectrum context, retirement targets

**Justification:** The session-251 → session-254 lineage on `areaSpectrum_discrete` is a positive history: from a silent axiom-discharge `placeholder` through restructuring to a tracked sorry to a closed proof via `List.single_le_sum`, with the witness `j ≥ 1 ⟹ j(j+2) ≥ 3` via `nlinarith`. Similarly `volumeZero_lowValence` was upgraded session 258 from True-placeholder to a proper definitional case-split. The remaining 3 axioms (volume operator self-adjointness, triangulation-spin-network duality, holonomy correspondence) are appropriately L4 frontier. 80 is robust.

### PhysProof/Foundations/Pregeometry/Sprinkling.lean
**Confidence:** 80
**Summary:** Poisson sprinkling structure + induced causal order; two genuine theorems and 3 frontier-research axioms.

- Honest-count: 1 structure, 4 done genuine (`sprinklingCausalOrder_refl/trans/antisymm`, `sprinklingIsFaithful`, `sprinklingLocallyFinite`), 3 axiom-discharged (`sprinklingExpectedCount`, `myrheimMeyerDimension`, `myrheimMeyer_2d`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `Sprinkling` carries embedding injectivity + density positivity; `sprinklingIsFaithful` proven in s251 from `S.embed_injective` (deterministic skeleton — full probabilistic Hauptvermutung is admitted separately); `sprinklingLocallyFinite` proven from `Set.toFinite`
- Contagion: clean
- Physical realism: pass — Bombelli-Lee-Meyer-Sorkin 1987 + Myrheim 1978 + Surya 2019; sprinkling at density ρ matches the standard kinematic framework
- Witness depth: full on the deterministic skeleton (3 order-theoretic theorems closed cleanly); declared-only on the probabilistic content (Poisson process measure on locally-finite point configurations is beyond Mathlib)
- Documentation: pass — explicit "session 251 restructure" notes on the now-proved theorems

**Justification:** Session-251 conversion of `sprinklingIsFaithful` and `sprinklingLocallyFinite` from silent axiom-discharges to provable statements is a model of the project's honesty discipline. The remaining 3 axioms (expected count, Myrheim-Meyer dimension estimator, 2D causal fraction = 1/2) are deep probabilistic results properly admitted. The deterministic `Sprinkling` structure cleanly separates kinematic from probabilistic. 80 reflects strong infrastructure.

### PhysProof/Foundations/Pregeometry/TensorNetwork.lean
**Confidence:** 76
**Summary:** Tensor networks + MERA + HaPPY codes; 3 frontier-research axioms (perfect tensor, area law, Bekenstein bridge).

- Honest-count: 1 done genuine (`happy_ryu_takayanagi`), 3 axiom-discharged (`mera_entanglement_area_law`, `bond_dimension_is_bekenstein`, perfect-tensor placeholder for HaPPY data), various elementary `bondDim_*` theorems
- Open sorrys: 0
- Axioms: 3 L4 frontier-research (`MeraEntanglementAreaLawHolds`, `BondIsBekenstein`, `IsPerfectHaPPY`)
- Statement integrity: pass — `TensorNetwork` requires `bondDim_symm` + `bondDim_zero` for non-edges; `HaPPYCode` carries `bondDim_ge : 2 ≤ bondDim` + `IsPerfectHaPPY` discharge; `happy_ryu_takayanagi` proves `holographicEntropy = minCut · log bondDim` by `unfold + ring`
- Contagion: clean
- Physical realism: pass — Swingle 2012 + PYHP 2015 + Vidal 2007; bond-dimension-as-information-capacity matches Bekenstein bound
- Witness depth: full on the structure side; declared-only at MERA area law (entanglement entropy needs definition) + Bekenstein bridge (formal log χ ↔ Area/4G needs metric area)
- Documentation: pass — Swingle/PYHP context, MERA scale-layer construction

**Justification:** `happy_ryu_takayanagi` is the one cleanly proved theorem (a definitional unfold + `ring`); the rest are appropriately admitted as frontier physics. The `IsPerfectHaPPY` opaque + axiom-discharge pattern matches the project's idiom for "research-direction kinematic axioms". 76 reflects 3 L4 axioms in 289 LOC.

### PhysProof/Foundations/Pregeometry/Triangle.lean
**Confidence:** 90
**Summary:** Pregeometric Triangle + Tetrahedron — three discrete-minimum measurements with structural-unity theorems.

- Honest-count: 2 structures, 1 def `canonicalTriangle`, 1 def `canonicalTetrahedron`, 14 done genuine theorems (rfl accessors + value identities + minimum-quantum unity + dimensional-types + tetrahedron projection), all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `triangle_minimum_quantum` proves all three sides ≥ 1 via `simp + norm_num`; `triangle_all_positive`, `triangle_sides_dimensional_types`, `tetrahedron_all_positive`, `operational_below_minimum_quantum_threshold` all close cleanly
- Contagion: clean
- Physical realism: pass — Benincasa-Dowker 2010 + Rovelli-Smolin 1995 + Ashtekar-Lewandowski 2004 + Bojowald 2001 cited; the three measurements (BD 2-chain action = 6, min nonzero spin = 1, area gap ≈ 5.17) come from existing Validation/ files; Barbero-Immirzi γ ≈ 0.2375 (Meissner 2004) as Tetrahedron 4th vertex
- Witness depth: full — the structural-unity theorems are kernel-checkable
- Documentation: pass — extensive Triangle-pattern context, third in the family (after info-thermo + holographic), Tetrahedron extension pattern

**Justification:** Excellent file by the project's own structural-foundations pattern: Triangle takes three existing Validation/ Measurements and makes their structural unity ("there is a smallest quantum") visible at the type level; Tetrahedron extends with the Barbero-Immirzi operational vertex. All 14 theorems close by `simp + norm_num` or `rfl`, and the structural claim ("operational vertex < 1 vs three Triangle vertices ≥ 1") is genuinely informative. Zero sorry, zero axiom, zero contagion, full witness depth. 90 sits at the high end of the rubric's healthy band.

### PhysProof/Foundations/Probability/BornRuleFromBits.lean
**Confidence:** 78
**Summary:** Born rule consistency with algorithmic probability; one specified-form theorem with weak existential.

- Honest-count: 1 def `bornProbability`, 5 done genuine theorems (nonneg, self, orthogonal, QM-consistent, Solomonoff bounds), 1 done genuine `born_rule_from_algorithmic_probability` with documented caveat, 1 def `EnvariancePrinciple` (specified-form)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding — `born_rule_from_algorithmic_probability` takes the normalisation hypothesis and concludes (∀ i, 0 ≤ |αᵢ|²) ∧ (∑ |αᵢ|² = 1) — this is essentially restating the hypothesis. The docstring openly admits "This is a CONSISTENCY result, not a derivation" and the caveats list. Borderline conditional-form-via-tuple-projection.
- Contagion: clean
- Physical realism: pass — Born 1926 + Zurek 2005 + Deutsch 1999 + Wallace 2012 + Gleason 1957 + Solomonoff 1964 cited
- Witness depth: declared-only on the algorithmic-probability bridge (Solomonoff dominance not transferred); full on the inner-product / Born rule standard properties
- Documentation: pass — extensive Born/Zurek/Deutsch/Solomonoff context, three-approach taxonomy, explicit caveats list

**Justification:** The auxiliary theorems (`bornProbability_nonneg`, `bornProbability_self`, `bornProbability_orthogonal`, `born_probability_consistent_with_QM`, `solomonoff_bounds_born_probability`) are honest definitional consequences. The headline `born_rule_from_algorithmic_probability` is the one that triggers the integrity finding — its conclusion is implied directly by the hypothesis, and the docstring openly admits this ("CONSISTENCY result, not a derivation"). The honest in-line caveat is the right move per the project's honesty principle, but the type signature still carries less than the name suggests. 78 reflects this self-aware specified-form pattern.

### PhysProof/Foundations/Probability/MartinLofRandomness.lean
**Confidence:** 84
**Summary:** ML-randomness with explicit vacuity discovery (`mlrandom_false`); EffectiveMLRandom + Schnorr backward direction proved.

- Honest-count: 3 done genuine — `MLRandom` defined, `mlrandom_false` (proved vacuously false), `incompressible_implies_effective_random` (Schnorr backward), plus full Kraft counting infrastructure (`compressible_at_length_bounded_pow`, `kraft_counting_restricted`, etc.); 1 def `singletonTest` (witness for vacuity); 1 def `MLRandom`; many bridge theorems
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass with caveat — `MLRandom` is provably vacuously false (`mlrandom_false`); `EffectiveMLRandom` is the corrected non-vacuous version; the file deletes earlier false `kraft_counting_lemma` (session 193) with documented counterexample
- Contagion: clean
- Physical realism: pass — Martin-Löf 1966 + Schnorr 1971 + Li-Vitanyi 2019 + Nies-Scholz 2019 cited
- Witness depth: full — the project's most disciplined witness-depth example: `MLRandom` is openly false, `EffectiveMLRandom` carries the correct restriction, the backward direction of Schnorr (incompressible → effectively-random) is proven via a clean contradiction argument
- Documentation: pass — "CRITICAL DISCOVERY (session 130)" block, "Removed false statements (session 193)" block, full Schnorr theorem status summary at end

**Justification:** This is an excellent exemplar of the project's honesty discipline: discovering that `MLRandom` is vacuously false, naming the discovery (`mlrandom_false`), constructing the explicit witness (`singletonTest`), and re-formulating the corrected non-vacuous version (`EffectiveMLRandom`). The backward direction of Schnorr's theorem closes as a real proof. The Kraft counting infrastructure (compressible_at_length_bounded_pow, kraft_counting_restricted, K_bits_injective_of_universal) is substantial. The session-193 deletion of false `kraft_counting_lemma` with a documented counterexample is part of the project's culture. 84 reflects exactly the "honest open-recovery" pattern.

### PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean
**Confidence:** 84
**Summary:** Density operators + von Neumann entropy + partial trace + strong subadditivity (axiom-discharged through Lean-QuantumInfo bridge).

- Honest-count: 8 done — `pureStateDensity_isPure`, `vonNeumannEntropy_nonneg/zero_iff_pure/le_log_finrank`, `inner_partialTraceLeft/Right` and general variants, `strongSubadditivity_iff_conditionalEntropy_mono`, `subadditivity_from_strongSubadditivity`, `strongSubadditivity` (axiom-discharged from `strongSubadditivity_axiom`)
- Open sorrys: 0
- Axioms: 1 L3 physics-standard (`strongSubadditivity_axiom` — Lieb-Ruskai 1973)
- Statement integrity: pass — `DensityOperator` requires hermitian + positive + trace_one (all explicit fields); `pureStateDensity` constructs from a unit vector via concrete linear-map proofs; partial trace is built from an orthonormal-basis sum and the inner-product key identity is proven
- Contagion: clean
- Physical realism: pass — von Neumann 1932 + Nielsen-Chuang 2000 + Wilde 2017 + Lieb-Ruskai 1973 + Araki-Lieb 1970 cited
- Witness depth: full at the FD level — eigenvalue infrastructure used genuinely (`isSymmetric.eigenvalues`, `apply_eigenvectorBasis`); declared-only at strong subadditivity (which is proven *upstream* in Lean-QuantumInfo as `qcmi_nonneg` zero sorry — the bridge map exists but transfer is sorry'd)
- Documentation: pass — long Part I-V structure, explicit "Why this is an axiom (not a sorry)" explanation, Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity` cited as the upstream proof

**Justification:** Genuinely strong work: `pureStateDensity_isPure` (eigenvector basis approach), `vonNeumannEntropy_zero_iff_pure` (proved both directions via eigenvalue 0/1 case analysis), `inner_partialTraceRight_general` (off-diagonal inner product identity). The `strongSubadditivity_axiom` is L3 physics-standard rather than L2 Mathlib-debt because the underlying Lean-QuantumInfo proof exists with zero sorry — the bridge `densityOperator_equiv_MState` gets the basis-free statement; the project deliberately keeps the abstract version axiom-stated rather than transferring through the equivalence (a pragmatic decision documented at length). 84 reflects 1106 LOC of substantial QM infrastructure with one well-justified L3 axiom.

### PhysProof/Foundations/QuantumDarwinism/Einselection.lean
**Confidence:** 86
**Summary:** Pure decoherence model + einselection (off-diagonal coherences vanish) + no-broadcasting + predictability sieve.

- Honest-count: 4 done genuine — `einselection`, `no_broadcast_superposition`, `pointer_states_minimize_entropy`, plus reduced-density-operator infrastructure (`reducedDensityOp_isSymmetric`, `envSlice_tmul`, `reducedDensityOp_tmul`, `reducedDensityOp_tmul_idempotent`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `PointerObservable` requires explicit commutation `[Π ⊗ 1_E, H_int] = 0`; `PureDecoherenceModel` carries pointer states + amplitudes + env_init + env_evolved + the orthonormality axioms; `HasDecoherence` is a real `Filter.Tendsto` condition; `no_broadcast_superposition` proven via inner-product argument with explicit `α ≠ 0`, `β ≠ 0`, `‖α‖² + ‖β‖² = 1`
- Contagion: clean
- Physical realism: pass — Zurek 1981/2003/2009 + Wootters-Zurek 1982 + Joos textbook + Schlosshauer 2005 cited
- Witness depth: full — `einselection` proves `Tendsto … (nhds 0)` via filter multiplication on a constant times the inner product; `no_broadcast_superposition` works through the inner-product evaluation in three steps with explicit orthonormality-based scalar extractions
- Documentation: pass — Zurek quote, four-stage classical-emergence chain, explicit pointer-states-vs-superpositions distinction

**Justification:** Strong, careful proof work. The decoherence-induced vanishing is proven via filter limits (not just stated). No-broadcasting unwraps the unitary's action via `TensorProduct.add_tmul`/`smul_tmul'`/`map_add` and forces the contradiction by showing the inner products of the alleged product state must satisfy two incompatible equations. `pointer_states_minimize_entropy` proves entropy = 0 via the same eigenvalue ∈ {0,1} argument as `vonNeumannEntropy_zero_iff_pure`. 86 reflects 762 LOC of genuine QM-derivation work.

### PhysProof/Foundations/QuantumDarwinism/Envariance.lean
**Confidence:** 86
**Summary:** Schmidt decomposition + envariance + Born rule from envariance; substantial proof work via T†T-Gram-spectral approach.

- Honest-count: 6 done genuine — `gram_eigenvalue_sum_eq_norm_sq`, `tensorToLinearMap_basis_indep` (subsumed; bypassed via reducedDensity), `schmidt_decomposition_exists`, `envariance_equal_coefficients`, `born_rule_from_envariance`, `quantum_darwinism_implies_born_rule`
- Open sorrys: 0
- Axioms: none local — `EnvarianceAxiom` and `FineGrainingAxiom` are `def Prop` predicates the consumer provides, NOT `axiom` declarations
- Statement integrity: pass — `IsEnvariant` correctly captures `(U_S ⊗ U_E)|Ψ⟩ = |Ψ⟩` via `TensorProduct.map`; `SchmidtDecomposition` requires orthonormal bases + nonneg coefficients + normalisation; `tensorToLinearMap` is the SVD-uncurrying construction, with proved reconstruction lemma
- Contagion: clean
- Physical realism: pass — Zurek 2005 + Nielsen-Chuang 2000 + Barnum 2003 cited; the `EnvarianceAxiom` is an `def`-predicate (the consumer hands in the Zurek symmetry premise), and the proven `born_rule_from_envariance` discharges the Born conclusion from envariance + fine-graining + normalisation
- Contagion: clean
- Witness depth: full — `schmidt_decomposition_exists` proven via spectral theorem on T†T (`eigenvalues_gram_nonneg`, `inner_gram_eigenvectors`, `gram_eq_reducedDensity`, `reconstruction_with_eigenbasis`, `norm_sq_tensor_sum`)
- Documentation: pass — Part I-V structure, explicit infrastructure-listing in section header

**Justification:** Substantial QM proof work — 1082 LOC. `schmidt_decomposition_exists` is a real proof of a textbook theorem (Nielsen-Chuang Theorem 2.7) via the Gram operator T†T spectral approach with proven non-negativity of eigenvalues and orthogonality of T-images of eigenvectors, plus reduced-density-operator bypass for the basis-independence step. `born_rule_from_envariance` proves p(i) = αᵢ² from envariance + fine-graining + normalisation by extracting the proportionality constant and forcing c=1 via `Σ p(i) = 1` and `Σ αᵢ² = 1`. 86 reflects that the headline "Born rule from envariance" theorem is a *real* proof rather than a conditional-form rebrand.

### PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean
**Confidence:** 88
**Summary:** Bell + QD synthesis; three theorems all closing via genuine Bell-theorem appeal.

- Honest-count: 3 done genuine — `wheeler_bit_not_hidden_variable`, `quantum_classical_without_LHV`, `wheeler_survives_bell`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `wheeler_bit_not_hidden_variable` takes the LHV-existence hypothesis and derives `False` by appealing to `bells_theorem`; `quantum_classical_without_LHV` requires a `QuantumToClassicalChain` whose `no_hidden_variables` field is itself a real Bell-derived negation; `QuantumToClassicalChain` carries `decoherence_model.HasDecoherence` + `EnvarianceAxiom` + the LHV-negation
- Contagion: clean
- Physical realism: pass — Bell 1964 + Zurek 2003/2009 cited; CHSH measurement angles (0, π/4, -π/4, π/2) explicit; the singlet correlation `quantumCorrelation_singlet` named correctly
- Witness depth: full — the `QuantumToClassicalChain` structure carries non-vacuous fields (an actual decoherence model, an actual Schmidt decomposition, an actual envariance axiom) per session-204+ rebuild from bare-Prop
- Documentation: pass — Wheeler-vs-Zuse distinction, "bridges Bell to Darwinism", four-stage chain documented

**Justification:** This is the formal answer to "Is It from Bit hidden-variable theory?": no, by Bell's theorem. The three theorems each close by a clean Bell-theorem appeal (`bells_theorem` itself is provided upstream in `BellTheorem.lean`). The `QuantumToClassicalChain` structure carries the decoherence model + envariance axiom + LHV-negation as genuine fields, removing the previous bare-Prop concern. 88 reflects strong, focused synthesis work.

### PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean
**Confidence:** 78
**Summary:** Bridge to Lean-QuantumInfo (Timeroot); re-export + matrix/abstract isomorphism via toMatrix.

- Honest-count: 1 done genuine `strongSubadditivity_matrix` (re-export of `qcmi_nonneg`), 1 def `densityOperator_equiv_MState` (the matrix-bridge map, no sorry — uses `LinearMap.posSemidef_toMatrix_iff` + `LinearMap.trace_eq_matrix_trace`)
- Open sorrys: 0 in this file (one bridge map sorry'd in DensityOperator.lean's strong-subadditivity transfer)
- Axioms: none local
- Statement integrity: pass — `densityOperator_equiv_MState` requires an `OrthonormalBasis` argument, with the constructed `MState` carrying real PosSemidef + trace=1 proofs from the Mathlib infrastructure
- Contagion: clean
- Physical realism: pass — Lean-QuantumInfo's CPTP / SSA / VonNeumann re-exports
- Witness depth: full on the matrix bridge (no sorry, real construction); declared-only on the abstract-side strong-subadditivity transfer (the strategy is documented but the actual transfer through the equivalence is left for a future session)
- Documentation: pass — Part I-V structure, "what this unlocks" summary, abstract vs matrix transfer strategy

**Justification:** A bridge module rather than original mathematics, but the bridge is real: `densityOperator_equiv_MState` constructs a non-trivial `MState d` from a `DensityOperator (EuclideanSpace ℂ d)` via `LinearMap.toMatrix` + the Mathlib PosSemidef ↔ IsPositive equivalence + the trace identity. The re-export of `strongSubadditivity_matrix` from `qcmi_nonneg` is honest and named. 78 reflects bridge work without much new mathematical content, plus the strong-subadditivity-transfer step that remains to be threaded through `densityOperator_equiv_MState` in DensityOperator.lean.

### PhysProof/Foundations/QuantumDarwinism/Redundancy.lean
**Confidence:** 80
**Summary:** Mutual information + redundancy scaling + complementary redundancy; one frontier-research generic-emergence theorem (Brandão-Piani-Horodecki 2015).

- Honest-count: 2 def, 4 done genuine (`fragmentMutualInfo_nonneg`, `redundancy_scales_linearly`, `complementary_redundancy`, plus elementary structure infrastructure), 1 axiom-discharged `generic_quantum_darwinism`
- Open sorrys: 0
- Axioms: none local; oracles `S_fragment` and `S_system_fragment` are entropy *fields* of `QDarwinismSetup`, not axioms
- Statement integrity: pass — `redundancy_scales_linearly` is fully proved via Blume-Kohout-Zurek 2006 inf-bounding argument (per the narrative block); `complementary_redundancy` proven via Schmidt-complement symmetry in three lines
- Contagion: clean
- Physical realism: pass — Zurek 2009 + Blume-Kohout-Zurek 2006 + Brandão-Piani-Horodecki 2015 + Korbicz 2021 + 2025 superconducting-circuits experiment cited
- Witness depth: full at the algebraic level (entropy oracles capture content the indexed-tensor-product definitions can't yet supply); declared-only on `generic_quantum_darwinism` (Haar concentration / Lévy lemma needed)
- Documentation: pass — Zurek quote + Brandão et al. context + entropy-oracle rationale

**Justification:** The entropy-oracles approach (`S_fragment` and `S_system_fragment` as `Finset (Fin N) → ℝ` fields with explicit non-negativity / Schmidt-complement / pure-state algebraic axioms) is a clean way to algebraically reason about redundancy without the indexed-tensor-product / partial-trace infrastructure Mathlib lacks. `redundancy_scales_linearly` (Blume-Kohout-Zurek 2006 Theorem 1) is fully proved per the narrative; `complementary_redundancy` proven from `PureGlobalState`'s Schmidt-complement axiom. The single `generic_quantum_darwinism` axiom-discharge for Brandão-Piani-Horodecki 2015 is appropriate (Haar concentration). 80 reflects strong algebraic infrastructure with one frontier-research result honestly admitted.

### PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean
**Confidence:** 80
**Summary:** Strong QD + spectrum-broadcast structure + quantum discord; one done structural theorem.

- Honest-count: 1 def `quantumDiscord`, 1 done genuine `quantumDiscord_nonneg`, 1 done genuine `strong_qd_implies_approx_sbs` (proved per attestation), `sbs_characterization`, `sbs_born_probabilities`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `SpectrumBroadcastStructure` carries spectra + N + the SBS form; `StrongQuantumDarwinism` requires the redundancy condition; `strong_qd_implies_approx_sbs` is the load-bearing implication
- Contagion: clean
- Physical realism: pass — Korbicz roads-to-objectivity; quantum discord (Ollivier-Zurek) named correctly
- Witness depth: full at the structural level
- Documentation: pass

**Justification:** The 507-LOC file factors strong QD into structural-broadcast form via genuine theorems. `quantumDiscord_nonneg` and `strong_qd_implies_approx_sbs` close the conceptual circle from redundancy → spectrum-broadcast → objective measurement. 80 reflects sound structural work.

### PhysProof/Foundations/ReversibleComputation.lean
**Confidence:** 78
**Summary:** Fredkin/Toffoli gates + Bennett reversibility + unitary-reversibility bridge; one weak-existential theorem with documented caveat.

- Honest-count: 6 done genuine — `fredkinGate_bijective`, `fredkinGate_involutive`, `fredkinGate_conservative`, `toffoliGate_bijective`, `toffoliGate_involutive`, `unitary_is_reversible`; 1 done genuine-with-caveat `bennett_reversibility`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding — `bennett_reversibility` quantifies over ALL `f : ℕ → ℕ` (not just computable) and the proof gives a trivial witness `State := ℕ, steps := fun _ => [], init := f, final := id`. The docstring openly admits "the existential is too weak — it doesn't capture the computational content. A stronger formalization would use Mathlib.Computability.TuringMachine."
- Contagion: clean
- Physical realism: pass — Fredkin-Toffoli 1982 + Bennett 1973 + Landauer 1961 + Toffoli 1980 + Bennett 1989 cited
- Witness depth: full on Fredkin/Toffoli (genuine 8-case bijection proofs); declared-only on Bennett reversibility (vacuous-witness theorem with explicit NOTE)
- Documentation: pass — narrative block calls out the Bennett caveat

**Justification:** Fredkin/Toffoli gate proofs are real (full 8-input case analysis for bijection + 8-case involution + bit-conservation). `unitary_is_reversible` follows from `LinearIsometryEquiv.bijective`. The lone soft spot is `bennett_reversibility`: the type signature is too permissive, the trivial witness suffices, and the docstring is openly honest about this — a borderline conditional-form-via-vacuous-existential pattern. 78 reflects the weak-existential admission balanced by genuinely strong gate-bijection work.

### PhysProof/Foundations/Units.lean
**Confidence:** 92
**Summary:** SI dimensional analysis as integer 7-vector AddCommGroup; sorry-free, axiom-free, all algebraic laws proved.

- Honest-count: 1 structure `Dimension`, 1 abbrev `Quantity`, full AddCommGroup instance with all 10 fields proved, 49 simp lemmas + 7 dimension equalities (e.g. `force_add_velocity = power`), all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `Dimension.ext` extensionality theorem + componentwise field projections; `AddCommGroup` instance closes via `ext + simp + ring`
- Contagion: clean
- Physical realism: pass — Buckingham 1914 + Gibbings 2011 + Novak-Escardio 2023 cited; SI base dimensions (length, mass, time, current, temperature, amount, luminosity); NIST conventions
- Witness depth: full
- Documentation: pass — Buckingham-Pi context, Yang-Mills connection block, full dashboard YAML

**Justification:** Foundational, sorry-free, full algebraic structure (AddCommGroup) proved. The seven theorems on dimensional consistency (force × velocity = power, pressure × area = force, momentum × velocity = energy, energy × time = action, momentum × frequency = force, current × time = charge, frequency + time = 0) are all proven via `ext + simp` chained extensions. 92 reflects model foundational infrastructure.
