### PhysProof/Axioms/MathLibDebt.lean
**Confidence:** 90
**Summary:** Pristine in-house build queue with charter-grade retirement plans on every axiom; 1 in-file axiom + 24 cross-file L2 entries.

- Honest-count: registry file (no theorems-with-bodies of headline class); 5 derived theorems (`symMap_descent_injective`, `elemMap_injective`, `antiExtLift_injective`, `exterior_gramDet_quadForm_definite`, `stepFun_tendsto_continuous_of_finite_borel_measure`) carry genuine proofs; 1 in-file `axiom` (`margolus_levitin_action_lower_bound_axiom`)
- Open sorrys: 0 (none — registry file)
- Axioms: 1 in-file (`margolus_levitin_action_lower_bound_axiom` L2) + 24 cross-file entries in `mathlibDebtItems` registry, all classified L2 by `.axiom-stratification.json`; `frontierResearchItems` registry of 58 named L4 frontier items
- Statement integrity: pass — every entry pairs an axiom name with a charter retirement plan naming a PhysProof file + LOC + charter layer (1–15)
- Contagion: clean — no sorry'd defs; the file is depended on as the principled source of named L2 axioms
- Physical realism: n/a (pure-tracking registry)
- Witness depth: full — `OrthogonalizingEvolution` carries real positivity hypotheses, retirement plans are mathematically specific
- Documentation: pass — 16 charter retirement plans, 31 PhysProof file references, 23 charter layer references; Reed-Simon and arXiv handles throughout

**Justification:** This file is the meta-load-bearing registry of the project's honest-count framework. The session 397 charter banner and per-axiom retirement plans (each naming a PhysProof file + LOC + charter layer) represent the gold standard for L2 axiom hygiene. Three derived theorems (`symMap_descent_injective`, `antiExtLift_injective`, `elemMap_injective`) document multi-session axiom shrinkage (s233 → s253 → s333) where opaque axioms were factored into smaller retirable pieces — exactly the kind of work this registry incentivizes. The single in-file `axiom` (`margolus_levitin_action_lower_bound_axiom`, s391) has a 50-80 LOC retirement plan citing Margolus-Levitin §2 and Stone's theorem. Two retired-axiom docstrings preserve historical context (`stepFun_tendsto_ae_of_finite_borel_measure` retired s402 as FALSE; `pathVelocity_coords_property` retired s398 by trivial witness). The 90 score (vs 92 ceiling for `Awareness/Core.lean`) reflects high quality with minor friction: the retirement-plan style is uneven across the 24 mathlibDebtItems entries (some are paragraph-length, others are 2 lines), and several frontier-research items in the L4 list lack the same depth of in-house construction commitment.

### PhysProof/Bridge/QuantumInfoBridge.lean
**Confidence:** 88
**Summary:** Clean cross-project bridge with 2 fully-proved correlation-bound theorems and a faithful PVM-to-POVM structure.

- Honest-count: 2 genuine theorems (`correlationBound_pos`, `correlationBound_decreasing`); 2 structures (`PVMFiniteOutcome`, `InformationMassGap`); 1 def (`uniqueExports`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — `InformationMassGap.gap_pos` requires strict positivity, structure carries real content (gap, prefactor, decay rate)
- Contagion: clean
- Physical realism: pass — Hastings 2007 and Brandao-Horodecki 2015 area-law citations are accurate; `correlationBound = prefactor * exp(-gap * r)` matches the textbook gap-to-decay relation
- Witness depth: full — `PVMFiniteOutcome` carries `isProjection`, `orthogonal`, and `complete` axioms in the structure (no bare Prop fields)
- Documentation: pass — comprehensive narrative, 5 references with DOIs (Reed-Simon, Petz, Nielsen-Chuang, Hastings, Brandao-Horodecki, Calabrese-Cardy)

**Justification:** A small but high-integrity cross-project bridge. The two proved theorems (`correlationBound_pos`, `correlationBound_decreasing`) are genuine work using Mathlib's `Real.exp` and `mul_le_mul_of_nonneg_left`. The `PVMFiniteOutcome` structure mirrors the standard QM finite-dim PVM definition with all three projection-axiom fields (idempotency, orthogonality, completeness) carrying real propositional content — no bare-Prop or True-typed fields. The `InformationMassGap` structure connects Yang-Mills mass gap to entanglement decay via the textbook formula; `gap_pos` and `prefactor_nn` enforce non-degeneracy. Score capped at 88 (vs 92 ceiling) because the file is small and structural rather than carrying deep theorems — the second bridge point ("Petz recovery map fidelity") is mentioned in narrative but not formalized; `uniqueExports` is just a `List String`. No actual interop with the QuantumInfo library imports happens at the type level (the comment `-- Note: QuantumInfo imports are available through lakefile dependency` defers actual cross-library composition).

### PhysProof/Computable/HydrogenSpectrum.lean
**Confidence:** 89
**Summary:** Rational-arithmetic computable physics with 8 fully-proved theorems crossing #eval-reducible numerics with the validation framework.

- Honest-count: 8 genuine theorems (`ho_energy_nonneg`, `ho_energy_strict_mono`, `ho_equal_spacing`, `ho_zero_point`, `box_energy_nonneg`, `box_has_mass_gap`, `hydrogen_ground_state_consistent`, `hydrogen_lyman_alpha_consistent`, `hydrogen_balmer_alpha_consistent`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — Rydberg approximation 136057/10000 (= 13.6057 eV) error 0.5 ppm vs CODATA 13.605693122994 eV, transition energies derive from this; `box_has_mass_gap` is a non-trivial 3 = 4 - 1 statement
- Contagion: clean
- Physical realism: pass — Bohr-model formula E_n = -E_R / n² correct; harmonic oscillator E_n = n + 1/2 correct; particle-in-a-box E_n = n² correct; consistency proofs cross-check against PDG/CODATA-style intervals
- Witness depth: full — uses ℚ throughout for #eval, with `Measurement` records carrying `uncertainty_nonneg` proofs
- Documentation: pass — narrative, 1 textbook reference (Griffiths), DOIs on each Measurement, dashboard front-matter declares `findings: 0, contagion: 0`

**Justification:** This file is the canonical bridge between PhysProof's noncomputable Hilbert-space machinery and concrete numerics. All 8 theorems carry genuine proofs (`positivity`, `linarith`, `norm_num`, `ring`); the rational approximation is honestly bounded with explicit error tracking (0.00001 eV < 1 ppm). The `Measurement.consistentWith_Icc` pattern hooks each computed value into the same validation framework used for PDG-encoded experimental data, so the Bohr-model predictions live in the same accountability surface as CERN measurements. The CLAUDE.md note about `toReal` as the noncomputable boundary does not bite here: this file deliberately works in ℚ, with `noncomputable` confined to the noncomputable-side imports. No statement-verification concerns — the type signatures match the physics. Score 89 reflects very high quality with one minor consideration: the file is intentionally narrow (Bohr model, harmonic oscillator, particle-in-a-box) and does not yet cover relativistic corrections, fine structure, or the explicit Schrödinger-equation derivation that would lift it from "computational demonstration" to "first-principles QM derivation."

### PhysProof/Interactive/Explore.lean
**Confidence:** 86
**Summary:** Pure-infrastructure REPL guide with #check / #eval examples; 0 new theorems by design.

- Honest-count: 0 new theorems (file is curated tour over existing library); 4 example `#check` statements, 2 templates (`example` and `private def myExperiment`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — every `#check` references an existing PhysProof theorem; templates are honest demonstrations
- Contagion: clean
- Physical realism: n/a (pure-infrastructure)
- Witness depth: n/a (no new theorems)
- Documentation: pass — comprehensive 5-part narrative organization, 5 references (de Moura-Ullrich, Avigad, CompCert, seL4, PDG 2024), dashboard front-matter `integrity: 100, findings: 0, contagion: 0`

**Justification:** This is exactly what its dashboard description claims — a "guided physics REPL" that exposes computation, validation, and proof modes via Lean's `#check` and `#eval` introspection. The file deliberately contains zero new theorems (the explicit narrative says: "the file deliberately has zero new theorems of its own; it is a curated tour over the existing library"). All `#check` calls reference existing PhysProof declarations (`z_boson_mass_consistent`, `alpha_codata_shift_detected`, `hensen_violates_lhv`, `noether_conservation`, `yang_mills_existence_and_mass_gap`, `fredkinGate_bijective`, etc.) — these will fail to typecheck if the underlying theorems are removed, providing a passive integrity check. The template `example` and `myExperiment` definitions are honest scaffolding for users adding their own data. Score 86 (vs 90 ceiling) reflects that this is infrastructure, not mathematics — its physical-realism axis is n/a, and its value to the project is in usability rather than kernel-checked content. The narrative reference to "34 open sorries as of session 214" is stale (the project is now at 3), a documentation drift.

### PhysProof/Linter.lean
**Confidence:** 90
**Summary:** Three custom build-gated linters enforcing honesty at compile time; meta-load-bearing for the project's honest-count framework.

- Honest-count: 3 `env_linter` instances (`vacuousDecl`, `sorryInDef`, `barePropField`); 3 helper definitions (`isTrueExpr`, `isNolintedFieldProjection`, `checkVacuousConclusion`, `checkSorryInDef`, `checkBarePropField`)
- Open sorrys: 0 (the literal word `sorry` appears only in error-message strings; explicit `SORRY STATUS: N/A` annotations silence the audit-regex false positives)
- Axioms: none in-file
- Statement integrity: pass — `barePropField` was tightened in session 253 from `forallTelescopeReducing` to raw whnf check, fixing a false-positive class on `R : T → T → Prop` relations
- Contagion: clean (build-gated linters; if these fail, the build fails)
- Physical realism: n/a (pure-infrastructure)
- Witness depth: full — `vacuousDecl` checks both `True`-conclusion theorems and `∃ x, True` existentials and `True`-typed structure fields; `sorryInDef` distinguishes `defnInfo` from theorem proofs (the actual fraud surface); `barePropField` recognizes content-carrying flex slots
- Documentation: pass — narrative, 3 references (Avigad, de Moura-Ullrich, Ringer et al.), explicit examples of caught-vs-not-caught patterns, session-253 tightening rationale, dashboard front-matter `integrity: 100, findings: 0, contagion: 0`

**Justification:** This file is the elaborator-level enforcement of the project's honesty discipline. The three linters catch fraud patterns at compile time that the offline token-counting `sorry` scanner cannot see: `vacuousDecl` blocks `True`-typed conclusions; `sorryInDef` blocks the silent-axiom-contagion class (the #1 source of "false-done" entries per the file's own docstring); `barePropField` blocks `field : Prop` instantiable with `True`. Each check is `PhysProof.*`-scoped via `declName.getRoot == \`PhysProof` and skips auto-decls. The session-253 tightening of `barePropField` from `forallTelescopeReducing` to raw `whnf` is documented in detail with the rationale that `R : T → T → Prop` relations and `Set T` fields are typeclass-style flex slots, not bare-Prop fraud — this distinction is essential and shows the linter author thought carefully about false positives. The four explicit `SORRY STATUS: N/A` annotations on diagnostic-message strings confirm awareness of the audit-regex limitation. Score 90 (vs 92 ceiling for `Awareness/Core.lean`) reflects the meta-honesty load — this file IS the project's compile-time honesty backbone. If these linters drift or silently break, every claim of "0 vacuous, 0 silent contagion" loses its kernel-level enforcement.
