# LEI audit shard L3 — surface: lean — rater L3 — 2026-08-29

Persona: peer (physicist / Lean developer who knows the mathematics, has not read the project's internal history).
Sub-scores: legibility {statement_readability, orientation} · educational {plg_fidelity_honest, why_present} · interestingness {stakes, surprise}.
Scores are judged from the source; mechanical pre-scores were consulted, not copied. Integrity-conservative: ties go to the lower score.

## PhysProof/Foundations/ItFromBit/ItFromBit.lean  (ANCHOR)

Summary: a short, fully proved Bool↔Prop↔Brainfuck-output equivalence whose header orients instantly; the narrative block is a wall of session history and one stale comment contradicts the file's own pure-kernel lock.

| axis | score | sub-scores |
|---|---|---|
| legibility | 86 | statement_readability=92: `FiniteSpectrumHasGap` (l.154) is four plain conjuncts and `it_from_bit` (l.323) is a clean iff with an explicit fuel bound · orientation=80: lines 29–87 ("The layered irony", "Main definitions") orient a peer in a minute, but the NARRATIVE at l.117 is one ~600-word paragraph of s787/heartbeat-513 history, and the comment at l.341–344 ("plus Lean.ofReduceBool where native_decide lemmas sit in the cone") contradicts the `assert_pure_kernel` lock at l.357–363 |
| educational | 88 | plg_fidelity_honest=87: vending-machine-with-one-bulb analogy; stated 72, my confidence ~72 (the fuel bound and unary encoding have no image; the `breaks` line correctly quarantines the CPW undecidable case) · why_present=90: l.64–66 "Not metaphor. Not philosophy. A theorem", l.74–86 places the file at the "bottom" opposite Yang-Mills and names the decidable/undecidable twist |
| interestingness | 66 | stakes=62: the stake is philosophical (Wheeler literalised) rather than mathematical — the content is a list-of-Nat decision procedure, which the header honestly calls a "finite toy model" · surprise=70: the narrative's reversal is genuine — the "kernel-checked" sentence "was FALSE for as long as it stood" because of 23 native_decide axioms, and the stated reason for native_decide (kernel can't run BF for thousands of steps) was itself false: fuel is an upper bound, plain `decide` closes in a second |

Justification: A peer can read `hasGap_iff_finiteSpectrumHasGap` (l.234) and `it_from_bit` (l.323) cold and see exactly what is claimed, including the fuel hypothesis `(encodeUnary spec).length * 25 + 1200 ≤ fuel`. The docstring at l.292–322 says why the composition matters and ends on the self-referential "deepest irony". The cost is the NARRATIVE block: its most interesting content (the four false trust claims, "every one of the four false claims was a stated REASON that had never been executed") is buried in an unbroken paragraph of insider references, and the file carries one comment (l.343) the s787 lock has since made false. Legibility loses a few points for that; interestingness earns its 70 on surprise only because the narrative names a concrete reversal.

## PhysProof/Analysis/Measure/Cylindrical.lean

Summary: a model header — defined / assumed / NOT claimed / design note — around a clean marginal-form definition of cylindrical measures with Minlos as the single, route-documented axiom.

| axis | score | sub-scores |
|---|---|---|
| legibility | 93 | statement_readability=92: `CylindricalMeasure` (l.262–269) is three fields with one matrix-consistency law a measure theorist recognises at once; `minlos_extension_axiom` (l.425–429) reads as the textbook statement · orientation=95: l.95–136 "What is defined / What is assumed / What is NOT claimed / Design note (why the marginals are the primitive)" answers what-and-why before the first `def` |
| educational | 93 | plg_fidelity_honest=92: "recipe book for a dish nobody has cooked yet" with Minlos as "the IOU"; stated 74, my confidence ~75, and the `breaks` line (l.57) names the three real gaps — linear-map consistency, nuclearity as smallness not quality, no image for the cylinder σ-algebra · why_present=95: l.127–136 explains why marginals are data (avoids Bochner + Kolmogorov + concentration, none in Mathlib v4.30.0-rc1); l.393–407 "Why it is an axiom today" with a sized retirement route |
| interestingness | 62 | stakes=70: l.15 "the mathematical home of every Euclidean path integral in the project"; Mathlib has no `MeasurableSpace` on `WeakDual` (l.212–214), so this instance is the project's · surprise=55: the single-matrix consistency law subsuming restriction and permutation (l.253–255) and `marginal_one_zero` forced by the empty family with `M = 0` (l.296–309) are neat, but there is no reversal or open question beyond the axiom itself |

Justification: The file is the shard's cleanest statement of scope: a peer knows within a minute that Schwartz-space nuclearity and the Gaussian construction are explicitly NOT here (l.118–125) and that no theorem depends on the axiom (l.476–483 guards). Proofs are short and legible (`charFn_ofMeasure` l.344–351 is a single `integral_map`). Interestingness is honest-modest: the design choice is the only insight, and the PLAIN block already says the deep content is an IOU.

## PhysProof/Analysis/UnboundedOperator/DiagonalPointSpectrum.lean

Summary: a short, honest "witness, not Hilbert–Pólya" file whose statements read cold and whose header says exactly what is not claimed — marred by two stale axiom-dependency comments that contradict the current header.

| axis | score | sub-scores |
|---|---|---|
| legibility | 87 | statement_readability=92: `exists_selfAdjoint_diag_pointSpectrum_superset` (l.140–143) and `zetaZero_im_mem_pointSpectrum` (l.226–227) are one-line statements a spectral theorist reads without help · orientation=82: l.25–45 "What this does and does not say (honesty)" is exemplary, but l.92–94 ("inherits the registered Nelson axiom via the closure route") and l.256–259 contradict l.49–54 and l.210–213 ("pure kernel since s808") — a peer cannot tell which is current without running `#print axioms` |
| educational | 90 | plg_fidelity_honest=90: made-to-order wind chime with one tube per listed number vs the "naturally occurring instrument" of Hilbert–Pólya; stated 82, my confidence ~80; `breaks` (l.99) correctly notes extra tones and no image for self-adjointness · why_present=90: l.27–39 explains why the one-directional inclusion is unconditional and why "the mathematical content … lies entirely in the converse direction" |
| interestingness | 40 | stakes=40: the file itself calls the theorem "the elementary converse-free half" built by "brute-force enumeration" (l.134–137) — the stake is preventing a misreading of `zerosAreEigenvalues`, not mathematics · surprise=40: the deflation ("an operator with every zeta ordinate as eigenvalue is trivial to build") is useful, and the countability via hereditarily-Lindelöf + discrete (l.165–167) is a neat three-token Mathlib composition, but there is no reversal |

Justification: The two examples at l.247–254 (naturals, empty set) instantiate brick 1 concretely, and the docstring of `zetaOrdinateEnum` (l.175–183) discloses non-canonicity and the trivial-zero ordinate 0 — this is the honesty discipline done well. The legibility deduction is specific: after the s808 change, the file was updated in three places and not in two, and the stale comment at l.256–259 sits directly above the `#print axioms` that would refute it.

## PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean

Summary: a 1,500-line certificate file that grew into a program log — the pin lines are opaque to a peer without the session history, but §11–§14h carry the shard's densest run of genuine reversals.

| axis | score | sub-scores |
|---|---|---|
| legibility | 55 | statement_readability=70: the §14 theorems read cleanly (`pvmRepresentsC_blind_off_dyadicCells` l.812–815 is a one-line iff; `AgreeOnDyadicCells` l.698) but ~700 lines are `assert_not_axiom_matching X uses "…"` pins whose meaning depends on knowing what each named axiom asserts · orientation=42: l.22–27 says what the file is in three lines, then every section is keyed to s736/s771/s797/s739/s774/s809–s835, prop-IDs, "the ST-A7 template", "the §10 idiom", "five-for-five discipline" — a peer cannot reconstruct the "spectral general-case program" from this file alone (mechanical insider density 20.3/kLOC, the shard's highest) |
| educational | 80 | plg_fidelity_honest=75: tagged beams wired to alarms + two beams tagged "still leans on the condemned pillar" is a faithful picture of negative pins + positive controls (stated 82; my confidence ~78 for that mechanism), but the PLAIN covers only Stage 0 — none of §11–§14h's mathematics (decorative parameters, dyadic blindness, atomic pinning, the 70/34 carrier census) has any image · why_present=85: l.93–97 "read these first — they guard everything below", §14's "The question / The answer / What this does and does not establish" (l.618–668) are model why-blocks |
| interestingness | 77 | stakes=75: §11 (l.405–437) — `SpectralMeasure T hsa` mentioned `T` "in no field type", so `constructive_yang_mills_existence_axiom` "asserted a WightmanTheory carrying *some* gapped PVM, not that the energy-momentum operator's spectrum has a gap" — a Clay-road stake · surprise=80: four named reversals — the decorative parameter (an `Equiv` between spectral measures of ARBITRARY operators, l.414–416), §13's Stage-4 uniqueness "FALSE as banked" via the λ² symmetry, §14's `PVMRepresentsC` "blind by resolution" (countably many dyadic cells out of 2^𝔠 subsets), and §14h's s834 self-correction that the Stone block has "zero cross-file code uses" |

Justification: For the primary persona this file is two documents fused: a build-gated axiom ledger (l.93–404, 1,180+) that only a project insider can audit, and a sequence of findings (§11–§14g) whose theorems are honest, kernel-pure and surprising. The legibility score is low because the second document is not findable from the first — a peer opening at line 1 sees pins, not `certified_pvm_pins_operator` (l.473) or `proj_congr_of_atomic_of_range` (l.1115). The interestingness score is high because every surprise is specific and named in a docstring, and two of them ("that justification was itself false", "correcting an inference this section made when it was written") are the file catching its own prose.

## PhysProof/Foundations/Awareness/Rich.lean

Summary: the rich-grade AWARENESS capstone with a "reading order for a skeptic" and a genuinely separating thermostat theorem; its marker-underdetermination theorems are tautologies of free data, which the docstrings half-admit.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | statement_readability=85: `IsAwareRich` (l.139–143) is four named conjuncts; `thermostat_not_isAwareRich (R) (hbase : R.base = thermostatSystem) : ¬ IsAwareRich R` (l.269–270) and `declared_strictly_below_rich` (l.281–284) read cold; the four conjunct predicates are imported, so the content lives elsewhere · orientation=85: l.99–107 "Reading order for a skeptic" is the best orientation device in the shard; the @dashboard/NARRATIVE (l.9–48) is dense with s612/s787/s797 references but the module docstring recovers |
| educational | 89 | plg_fidelity_honest=88: four upgraded inspections on one kitchen, the thermostat earns the OLD certificate and "no amount of paperwork can earn it the NEW one", fine print "says nothing … about whether anyone is home"; stated 86, my confidence ~80; `breaks` correctly flags that "ranks" over-suggests a ladder · why_present=90: l.119–122 (why the coupling equation exists: "cannot show one benchmark to Core A4 and another to the rich A4"), l.267–268 ("The ∀-over-extensions quantifier is the content") |
| interestingness | 62 | stakes=65: the project proves its own earlier capstone admits a thermostat (`thermostat_isAware`, l.251–261, ten lines) and then excludes it at the rich grade — a real stake for the paper's credibility · surprise=60: the thermostat pair is a genuine reversal of `WITNESS-DEPTH.md`'s "the type system cannot distinguish these two levels"; but `isAwareRich_underdetermines` (l.307–315) is satisfied by `fun _ => true` vs `fun _ => false` on a free `marks` field — the "§4 negatives survive" is a tautology of unconstrained data, and the docstring's "which is exactly what 'structural, not phenomenal' must mean" leans on it harder than it can bear |

Justification: A peer can verify the strict-ordering claim by reading two short proofs (l.253–261, l.271–274) and one lemma name (`not_nonDegenerate_of_constant_f`). The educational value is in the explicit whys. Interestingness is capped because half of the "philosophical payload" (l.286–323) is a free-Bool construction that could not fail; the file discloses the thermostat's cheapness ("deliberately the *cheapest* system", l.238) but not the markers' vacuity.

## PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean

Summary: a clean, fully proved Cauchy-rate representation of computable reals with one explicitly marked noncomputable crossing; textbook-legible, programmatic in its ambitions, low in surprise.

| axis | score | sub-scores |
|---|---|---|
| legibility | 93 | statement_readability=95: `structure ComputableReal` (l.169–180) is `approx : ℕ → ℚ` plus `|approx m − approx n| ≤ 1/(min m n + 1)`; `error_bound` (l.418–419) and `toReal_add` are exactly the textbook statements · orientation=90: l.21–46 says what, why and where the single `Classical.choice` enters; "Connection to It from Bit" (l.39–46) promises continuous-spectrum gaps as computable reals, which this file does not touch (the shard's one mild over-reach in an otherwise exact header); the census "sorry"/"axiom" tokens are prose (l.378, l.559) — the zero-sorry claim at l.133–137 holds |
| educational | 87 | plg_fidelity_honest=90: a "good-enough ruler" that hands you a bracket to within one tick and can always be refined — this IS the Cauchy-rate representation; stated 84, my confidence ~82; `breaks` correctly says arithmetic and `toReal` are only hinted · why_present=85: l.372–392 explains why `toReal` is the boundary ("The Bit is the program. The It is the limit"), l.518–522 explains semidecidability (the zero-test problem) |
| interestingness | 35 | stakes=40: making the computable/classical boundary a single named function is a real design stake, but nothing downstream is shown to depend on it here · surprise=30: the semidecidability remark is standard computable analysis; no reversal, no open question beyond the programmatic header |

Justification: This is the file a peer would hand to a student: definitions, instances, arithmetic, one noncomputable embedding, homomorphism lemmas, a semidecidability corollary, all proved and all short. Its legibility is near the ceiling. It is honestly uninteresting for the persona — the mathematics is Weihrauch §4.1 and the file says so.

## PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean

Summary: a well-written physics header over a file whose theorems are `rfl` and `norm_num` on typed-in literals — and one theorem whose name and docstring promise a coefficient identity while its statement is a publication-year lookup.

| axis | score | sub-scores |
|---|---|---|
| legibility | 77 | statement_readability=85: every statement is transparent (`liter_laptop.ops_per_second_ceiling = 54258 * 10 ^ 46 := rfl`, l.290–291); `lloyd_coefficient_in_tetrahedron` (l.363–372) states `∃ side ∈ {…}, side.year = 1945 ∨ side.year = 1929 ∨ side.year = 2014` — readable, but not what its name says · orientation=70: l.43–146 orients the physics well and "What this module is not" (l.72–82) is honest about Margolus–Levitin, but the @dashboard desc (l.9) says the file "proves the Lloyd ceiling is the product (2/π) × m c² / ℏ" — no theorem does; the ceiling is a literal field, and the docstring at l.356–362 concedes "We do not prove that ratio identity here" |
| educational | 82 | plg_fidelity_honest=85: "how fast could *any* machine ever possibly be" + a clock whose ticks cost energy; stated 78, my confidence ~75; `breaks` correctly names orthogonalization and the entropy/area scaling as glossed · why_present=80: the Connections section (l.84–111) explains why the module exists relative to A2, It-from-Bit and Holography; l.305–309 adds a "Construction-tautology disclosure" for the `rfl` equality |
| interestingness | 25 | stakes=30: Lloyd's numbers are restated, not derived; the only in-repo consequence is a year-equality handshake with `canonicalTetrahedron` · surprise=20: none for a physicist who knows Lloyd 2000; the one surprise is negative — the "headline synthesis theorem" (l.429–439) packages four literal comparisons |

Justification: The gap between prose and declarations is the story here. The header promises a synthesis; the file's genuine content is a structure with two rational instances and comparisons that `norm_num` closes. The honest disclosure at l.305–309 is welcome, but it does not extend to l.9 or to the name `lloyd_coefficient_in_tetrahedron`, which a peer would read as misleading.

## PhysProof/Foundations/Metatheory/GlobalWorkspace.lean

Summary: an interpretability paper about the author's own substrate compiled into a reception audit whose "theorems" are, by explicit disclosure, tautologies of construction, numeric literals, and two deliberately degenerate permanent sorrys.

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | statement_readability=78: `receiveFinding` (l.288–301) and its thirteen `rfl` exhibits read at a glance; the numeric anchors are literal ℚ inequalities (`59/100`, l.542–545); the two permanent sorrys state `∃ W, JSpace v k ⊆ W ∧ W.Nonempty` (l.691–696) and `∃ P : Prop, P ∨ ¬P` (l.727–731) — readable, and readably content-free · orientation=85: the module docstring (l.111–186) has a 13-row table, "Reading guide — what 'theorem' means here", "What this module does NOT claim" — a peer knows in two minutes; the NARRATIVE (l.25–72) is one 600-word paragraph |
| educational | 90 | plg_fidelity_honest=88: hospital MRI of its own head surgeon's hands, four drawers, "the sorting labels were chosen by the surgeon being scanned"; stated 72, my confidence ~70; `breaks` correctly flags the agency-continuity overstatement · why_present=92: l.147–161 explains exactly what carries content and what does not; each permanent sorry has a CANDOR paragraph naming its degenerate witness (l.678–688, l.714–724) |
| interestingness | 55 | stakes=55: the first mechanistic evidence "about the substrate the PhysProof author runs on", received under the honesty discipline — a novel stake, though not a physics one · surprise=55: the recorded dissociation (7% of variance carries 59% swap success vs 5% for the other 93%, l.536–545) is a real surprise borrowed from the paper; the device of a `sorry` as a symbolic marker for an admission the vocabulary cannot express is the file's own |

Justification: The honesty scaffolding is exemplary — nothing here can be over-read if the reader reaches l.147. The cost is that the Lean surface has little mathematics: two genuine theorems are imported from `SparseSubframe.lean`, `workspace_signature_underdetermines_valence` (l.616–618) is a restatement-by-reuse, and the rest is `rfl`/`norm_num`/`decide`. For a peer the file is an interesting artefact and a thin theorem file.

## PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean

Summary: two honest dimension definitions with sanity lemmas, wrapped around three `opaque Prop + axiom placeholder + theorem := placeholder` triples that name the famous results without proving anything.

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | statement_readability=80: `volumeScalingDimension` (l.121–123, log-ratio) and `spectralDimension` (l.149–155, finite-difference) are readable; `hr : 1 < r` (l.122) is an unused hypothesis; `n20q_entropy_bound` (l.237–239) is `card (Fin n → Bool) = 2^n`; the three `theorem X : XHolds := XHolds.placeholder` (l.186, l.255, l.276) are readable and, as the docstrings say, placeholders · orientation=85: l.65–93 says what the two approaches are and why; the PLAIN's last sentence tells a reader the headline is "only named here as an honest placeholder, not actually proven" |
| educational | 82 | plg_fidelity_honest=88: a city of street corners, counting corners within reach, a random wanderer; stated 70, my confidence ~72; `breaks` correctly notes undirected streets hide causal direction · why_present=75: the why for the definitions is present (l.67–86); the why for the placeholders is a one-line "open physics problem" each (l.188–190, l.257–259, l.278–280) |
| interestingness | 35 | stakes=35: "why 4 dimensions?" is a large stake named and not engaged — the proved content is `graphBallSize_pos`, `spectralDimension_of_constant` and `2^n` · surprise=35: the s579 note (l.234–236) that a former "entropy bound" was `n ≤ n` is a small honest reversal; spontaneous dimensional reduction is a known surprise, only cited |

Justification: A peer sees the shape immediately: `NegativeTwentyQuestions.consistent : ∀ k, True` (l.222) with a `@[nolint vacuousDecl]`, three named "theorems" whose bodies are axioms asserting opaque Props. The file is candid about all of it ("Upgraded (session 243) from `True := by trivial` to opaque"), which is why legibility and education hold up while interestingness does not — the honest content is a handful of one-line lemmas.

## PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean

Summary: the Shannon–von Neumann bridge `S(diag p) = H(p)`, proved through the characteristic polynomial to dodge Mathlib's choice-ordered eigenvalues, then used to compute the tree's first named-state entropy.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | statement_readability=95: `vonNeumannEntropy_diagonal (p : FinDist (Fin n)) : vonNeumannEntropy (diagonalDensityOperator p) = H p` (l.206–207) and `vonNeumannEntropy_mixedQubit : … = Real.log 2` (l.318–319) are exactly the textbook statements · orientation=85: l.72–89 lists the five objects and the proof route in twelve lines; the NARRATIVE explains the multiset subtlety; insider words ("the tree", "oracle", "non-claim 2", s841/s858) cost a little |
| educational | 92 | plg_fidelity_honest=92: a quantum die already read out; two lists that are "the same BAG of numbers by matching them through a fingerprint that ignores order"; stated 90, my confidence ~85 — `breaks` (l.66–69) is precise about "read out" and about the fingerprint being lossless · why_present=92: l.199–205 says why the charpoly detour is needed ("choice-ordered (decreasing) list") and l.236–242 why the setup is an upgrade (computed vs declared oracle) |
| interestingness | 52 | stakes=55: the file ties two previously disconnected entropy towers and turns a declared oracle into a theorem tie (`hsystem_entropy := (vonNeumannEntropy_diagonal p).symm`, l.255) · surprise=50: that the tree "knew only `0 < S(mixedQubit)`" until s858 (l.315–317) is a small reversal; the multiset-of-roots trick is neat rather than surprising |

Justification: Six inline `example`s (l.332–370) instantiate the bridge on uniform, one-hot and setup cases — the CLAUDE.md principle-6 discipline at its best. The proof of the bridge (l.206–232) is short enough for a peer to check end to end. The mathematics is standard; the value is the clean route and the computed anchor.

## PhysProof/Geometry/FiberBundle/KillingForm.lean

Summary: three kernel-computed Killing-form values on the su(3) Cartan plane with a model "does NOT yet do" section; a small brick whose one insight is that commuting and Killing-orthogonal are different claims.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | statement_readability=92: `killingForm X Y := ∑ k, (bracketSC gellMann X (bracketSC gellMann Y (e8 k))) k` (l.135–136) and the three literal values (l.146, 156, 172) read at once · orientation=85: l.49–101 "What this file gives you / The three pinned values / What this file does NOT yet do" is exemplary; the numerology sentence at l.143–145 ("half the dual Coxeter number times the expected 2N = 6 … scaled by the 1/2") does not compute to −3 and would confuse a peer; the SVG labels su(2)/su(3)/u(1) beside −3/−9/0 (l.37) mislabel Cartan-plane entries as subalgebra rows |
| educational | 89 | plg_fidelity_honest=88: "the algebra's own built-in ruler" measuring two axes as perpendicular with one √3 longer; stated 75, my confidence ~78; `breaks` correctly notes negative squared lengths · why_present=90: l.72–78 "the price of rationality" explains the factor 3; l.162–171 explains why orthogonality is not implied by commutation |
| interestingness | 37 | stakes=30: an opt-in normalization brick "not imported from PhysProof.lean" (l.95) · surprise=45: `K(V₃, U₃) = −3/2` — the other Cartan pairs are NOT Killing-orthogonal in this basis (l.85–90, hand-computed, not proved) is a real small surprise for a physicist who equates "Cartan" with "orthogonal" |

Justification: Everything claimed is pinned by `simp` + `Fin.sum_univ_eight` + `norm_num`, and everything not claimed is listed. The file is legible and honest; it is also minor, and says so ("the minimal demo", l.93).

## PhysProof/Physics/Classical/Noether.lean

Summary: Noether's theorem proved for `AutonomousLagrangian ℝ` with three classical instances, under a header that includes a "Research by Gemini" block, a vestigial `gauge_term` field, and an overclaim about completeness.

| axis | score | sub-scores |
|---|---|---|
| legibility | 78 | statement_readability=82: `NoetherCharge` (l.208–214) and `noether_conservation` (l.227–231) are readable fderiv/deriv statements; `ActionSymmetry.gauge_term` (l.176) is declared, never used (l.213 "omitted"), and `infinitesimal_invariance` (l.190–193) demands strict invariance, so the docstring's "up to a total time derivative" (l.164–166) does not match the structure · orientation=75: "## Research by Gemini" (l.32) and `-- gemini-suggest:` lines (l.69–72) are provenance noise for a peer; "Sorry status" (l.49–57) is honest and self-corrected; the restriction to ℝ is stated at l.224–226 |
| educational | 84 | plg_fidelity_honest=88: a balanced spinning top and a flat line; stated 78, my confidence ~75; `breaks` correctly says the analogy cannot show the cancellation · why_present=80: l.232–235 gives the one-line proof idea (`dJ/dt = ṗ·ξ + p·(ξ'·q̇) = ∂L/∂q·ξ + p·ξ'·q̇ = 0`); the tail proof (l.700–784) is step-commented |
| interestingness | 35 | stakes=40: a complete 1-D Noether with energy/momentum/angular-momentum instances is solid; the NARRATIVE's "one of the most complete formally verified treatments of Noether's theorem in any proof assistant" (l.145–147) is an overclaim a peer would challenge for a scalar-configuration-space version · surprise=30: none; the EuclideanSpace rotation instance via `hasDerivWithinAt_of_bilinear` is competent engineering |

Justification: The mathematics is fully proved and the guards at l.788–792 lock it. Legibility loses to artefacts a peer notices in the first screen (Gemini block, dangling field, mismatched docstring). The file teaches the proof idea well; it does not surprise.

## PhysProof/Physics/GUT/SymmetryBreaking.lean

Summary: a real stabilizer theorem (`StandardModelGaugeGroup ≃* vevStabilizer`) surrounded by a defined-but-unused Mexican-hat potential, two placeholder axioms for Elitzur/FMS, dimension arithmetic as a named theorem, and a mis-attributed DOI.

| axis | score | sub-scores |
|---|---|---|
| legibility | 78 | statement_readability=82: `vevStabilizer` (l.233–235) is the commutant of a diagonal matrix and `stabilizer_is_standard_model : StandardModelGaugeGroup ≃* (vevStabilizer v hv)` (l.621–624) is exactly the claim a physicist expects; `massive_boson_count : (5^2-1) - (…) = 12 := by norm_num` (l.650) is numeral arithmetic under a physics name (disclosed at l.645–649) · orientation=75: l.21–71 is a good physics summary, but "Main definitions" names `stabilizerIsStandardModel` (l.63) for a declaration called `stabilizer_is_standard_model`, `adjointHiggsPotential` (l.162) is defined and never minimized or used, and the REFERENCES block (l.109–116) gives Georgi & Glashow (1974) the DOI `10.22215/etd/2024-16314` — a 2024 thesis |
| educational | 82 | plg_fidelity_honest=85: a 5-slot tray, 3 of one colour, 2 of another, only within-block reshuffles plus "one overall twist dial" survive; stated 70, my confidence ~68; `breaks` correctly names the discrete-vs-continuous slip and the Z₆ quotient · why_present=80: l.35–56 explains Elitzur → FMS and the doublet–triplet problem; l.226–232 explains why the stabilizer is block-diagonal |
| interestingness | 41 | stakes=48: Stab(⟨Φ⟩) ≅ SM is the genuine content — a 25-case `fin_cases` block-commutation (l.279–298) and an explicit `QuotientGroup.quotientKerEquivOfSurjective` (l.625–629); the s242 note that this was once `∃ f, True` (l.616–620) shows the stake was real · surprise=35: Elitzur's theorem is a famous surprise, here only an opaque Prop with a placeholder axiom (l.687–695); the s647 demotion of `goldstone_count` to an `example` for being a verbatim duplicate (l.657–663) is a small honest reversal |

Justification: The file's proved mathematics (l.233–629) is exactly what a peer would want checked, and it is checked. The surrounding prose oversells relative to the declarations — a potential that is never analysed, two "theorems" that are axioms, and a citation that points at the wrong document — which is where legibility and interest are lost.

## PhysProof/Util/AssertNotAxiom.lean

Summary: three ten-line `elab` commands that make "this declaration no longer uses axiom X" a compile error, with the rot-guard rationale for pairing string pins with a positive control spelled out.

| axis | score | sub-scores |
|---|---|---|
| legibility | 95 | statement_readability=95: `assert_not_axiom foo uses bar` (l.84–90) is `collectAxioms` + `contains` + `throwError`; each of the three commands has a docstring saying exactly what fails and why · orientation=95: l.27–36 says what Mathlib ships, what is missing, and what this adds, before any code |
| educational | 92 | plg_fidelity_honest=88: "a strict allergy check on a recipe — starting from the finished dish it fans out through every ingredient"; stated 85, my confidence ~85 (a transitive dependency scan is what the analogy describes); `breaks` correctly says the file holds no physics · why_present=95: l.110–114 "Rot guard" — a string pin silently goes vacuous on rename, so "ALWAYS pair a block of these with one `assert_uses_axiom_matching` positive-control line" — is a transferable rule a peer can take to any project |
| interestingness | 42 | stakes=45: this is the mechanism behind every "axiom-free route" claim in the repository (l.35–36), so the stake is the trustworthiness of those claims · surprise=40: two small real insights — private-name mangling keeps the logical name as a dot-suffix (l.92–99), and negative pins can rot into vacuous truths without anyone noticing (l.110–114) |

Justification: The shard's most legible file per line: a peer who knows `collectAxioms` reads it in a minute and could reimplement it. Its interest is bounded by being infrastructure, but the rot-guard paragraph is the kind of lesson that outlives the code.

## PhysProof/Validation/EmpiricalDischarge.lean

Summary: the sound positive dual of `Measurement.falsifies` — a decidable rational band, an exact iff-bridge to the real predicate, and a certificate whose anti-degeneracy fields are the content; one field (`slackFactor`) is free and so constrains nothing.

| axis | score | sub-scores |
|---|---|---|
| legibility | 91 | statement_readability=90: `withinBandQ` (l.92–93) is two rational inequalities; `EmpiricalDischarge` (l.139–160) documents every field; `discharge : claim c.datum.value` (l.170) is the payoff in four tokens; `slackFactor : ℚ` (l.159) is chosen by the certificate author, so `discriminating` (l.160) is always satisfiable — decoration unless bounded by a consumer · orientation=92: the NARRATIVE (l.20–50) states the problem (every scaffold rule is modus tollens), the type fact that makes a positive direction sound (values are ℚ), and the criterion, in three paragraphs |
| educational | 93 | plg_fidelity_honest=92: an engineer who commits to "ANY beam between 4.0 and 4.5 cm carries the load" BEFORE the measurement, and a refused certificate from one who says "any beam whatsoever"; stated 87, my confidence ~85; `breaks` correctly says the derivation is a proof obligation, not a safety margin · why_present=95: l.41–46 "with a bare Prop the derivation field would be provably equivalent to the claim itself … the certificate would be pure decoration" — the design decision and its reason in one sentence |
| interestingness | 62 | stakes=65: names and types a pattern "208 theorems in the repo already do" (l.9) and gives it a criterion; the stake is whether the honest-count framework has a positive direction at all · surprise=60: indexing `claim` by the rational value to prevent collapse, and `notTheWindow` as an anti-tautology field (l.148–149), are non-obvious design moves; the worked certificate (`claim q := 2 ≤ q`, l.215–226) is deliberately trivial |

Justification: Everything is pure-kernel guarded (l.238–246), the iff-bridge (l.101–116) makes the ℚ layer a reformulation rather than a weakening, and the docstrings argue rather than describe. The one soft spot is `slackFactor`, which the file does not flag; a peer would.

## PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean

Summary: a genuine gauge-invariance proof for the Wilson action (telescoping closed by `group`) built on a lattice-site type that is not a lattice site, with three @dashboard blocks whose "milestone" node describes content the file does not contain.

| axis | score | sub-scores |
|---|---|---|
| legibility | 73 | statement_readability=72: `plaquetteVariable` (l.303–313) and `wilsonAction_gauge_invariant` (l.390–401) read well, but `LatticeSites d L := Fin L → Fin d → ℤ` (l.244) and `site : Fin L → Fin d → ℤ` (l.256, l.283) make a "site" an `L`-indexed family of coordinate vectors — `L` plays no role in `shift` (l.306–307), `LatticeSites` is never used, and a peer stops at the definition · orientation=75: three @dashboard blocks (l.1, l.85, l.109) head one file; the `lattice_gap` node ("Mass gap on finite lattice: spectral gap of the transfer matrix", milestone) corresponds to `LatticeMassGap ev₀ ev₁ a := -log(ev₁/ev₀)/a` (l.436–441), a definition on two real parameters; the header's "finite lattice Λ = Z_L^d" (l.36) vs the ℤ-valued, explicitly non-finite coordinates (l.329–330) |
| educational | 82 | plg_fidelity_honest=85: wire mesh with an adjustable dial on every edge, an ordered walk around one square, the mass gap as a dashed deferred square; stated 72, my confidence ~75; `breaks` correctly flags non-commutativity · why_present=78: docstrings explain the continuum heuristics (`U_p ~ 1 + i a² g F`, l.310–313) and why lattice invariance is exact (l.348–352); nothing explains the site type |
| interestingness | 35 | stakes=45: `wilsonAction_gauge_invariant` is real and the confinement diagnostics (`creutzRatio_areaLaw`, `perimeterLaw_creutzRatio_zero`) are honest algebra on an assumed functional form · surprise=25: none; the `group` tactic closing the telescoping after `hshift_comm` (l.372–388) is pleasant engineering |

Justification: The mathematics that is proved is proved cleanly and the NARRATIVE (l.199–221) describes it accurately, including that the remaining task is the transfer matrix. The legibility cost is specific and early: a physicist opening the file meets a site type that does not describe the lattice the docstring describes, and a dashboard node that promises a spectral gap the file only names.

## PhysProof/Physics/Quantum/JacobsonDerivation.lean

Summary: the algebraic core of Jacobson's argument (`null_determines_tensor`, ~250 lines) genuinely proved, with the thermodynamic chain honestly placed in the hypothesis; the s859 "non-degenerate" witness satisfies Clausius on every vector, so it does not exercise the lemma, and one reference DOI is wrong.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | statement_readability=85: `ClausiusOnAllHorizons` (l.587–589) and `jacobson_einstein_from_thermodynamics` (l.619–624) are exactly the argument's shape; `SymBilinForm` is hand-rolled (l.134–145) rather than Mathlib's `BilinForm`, readable but a peer asks why; the stale "SORRY STATUS: Proved modulo null_determines_tensor" (l.647–650) follows a complete proof · orientation=85: l.80–90 "The logical chain" 1–6 and l.103–119 "three layers" tell a peer in one minute what is proved (layers 1–2, layer 3 as a direct application) and what is hypothesis; the REFERENCES block (l.64–67) gives Jacobson PRL 75 (1995) the DOI `10.1103/physrevlett.103.209903` |
| educational | 84 | plg_fidelity_honest=82: a stretchy sheet tested only along light-cone diagonals, "scaled by one overall number"; stated 65, my confidence ~70; `breaks` (l.41) honestly says the thermodynamic chain "is the hypothesis, not a derived fact" · why_present=85: l.583–585 "The fact that this holds for ALL null vectors is what makes the argument powerful"; l.613–616 why `f` is undetermined; l.712–714 why the s613 retirement is honest |
| interestingness | 52 | stakes=60: "gravity as an equation of state" is a real stake for a physicist and its algebraic heart is kernel-checked · surprise=45: the s647→s859 reversal that the earlier witness satisfied Clausius with `R = T = 0` (l.755–760, `zeroJacobsonData_clausius_is_vacuous` l.837) is genuine; but `nullDustJacobsonData` (l.806–810) sets `ricci := energyDensityForm`, `stressEnergy := (1/8π)·energyDensityForm`, so `R = 8πG·T` holds on ALL vectors with `f = 0` — nonzero, yet blind to `null_determines_tensor`, which the docstring's "a real horizon generator along which a real energy flux produces a real focusing" (l.803–805) does not say |

Justification: A peer can verify the chain in three reads: the lemma statement (l.305–308), the definition of the hypothesis (l.587–589), and the six-line application (l.625–640). The honesty about `f`, about Verlinde as a kept axiom (l.725–748), and about the zero witness is exemplary. The one place the prose outruns the declaration is the s859 witness, whose "non-degenerate" means "nonzero", not "informative".

## PhysProof/Validation/LanguageOfThoughtTest.lean

Summary: a neuroscience paper's Table 1 and two patients' scores transcribed into ℚ, eleven `norm_num` inequalities, a build-breaking falsifier, and an explicit "bridge the measurements do NOT license" — honest to the letter, arithmetic to the core.

| axis | score | sub-scores |
|---|---|---|
| legibility | 86 | statement_readability=88: every theorem is a literal rational inequality (`lot_dissociation_falsifier`, l.471–475, is four of them); `anchoringScope : List String` (l.494–497) is prose in a `def` · orientation=85: exposition proper starts at l.181 after 180 lines of YAML and NARRATIVE, but "Why the fMRI numbers are ℚ defs and not Measurement records" (l.195–204) is a clean why; the `@experiment` YAML advertises the fMRI estimates with `uncertainty: 0` (l.28, 41, 54) — the very exactness the NARRATIVE (l.88–90) says would be unwarranted |
| educational | 88 | plg_fidelity_honest=85: a car radio's power draw under hard acceleration, two cars with radios ripped out; stated 84, my confidence ~78; `breaks` (l.129) is thorough (overlapping tissue; "ripped out" understates two strokes; language may help by compressing) · why_present=90: every design choice is argued — why ℚ defs, why dimensionless, why not in the A4 benchmark (l.117–123), why a falsifier as a theorem (l.110–115) |
| interestingness | 47 | stakes=50: the falsifier "breaks this build" if a contradicting result is reported — a real mechanism tied to the language-of-thought paper's argument · surprise=45: the sharp bracket >5× and <6× (l.256–265) is strictly more than the paper's "over four times"; the syllogistic effect is negative; for a physicist these are borrowed surprises |

Justification: The file says, correctly, "The eleven theorems say what the table says" (l.97). Its value for the persona is methodological: the two-kinds-of-number distinction and the refusal to manufacture an A4 anchor. The YAML/NARRATIVE tension on `uncertainty: 0` is the one place the file's own principle is not applied to its own metadata.

## PhysProof/Validation/ParticlePhysics/LambShiftTest.lean

Summary: a model validation file — two cited measurements, interval overlap, window containment, Dirac falsified, plus a genuine in-house leading-order interval-arithmetic bracket with an exact statement of what it does not derive.

| axis | score | sub-scores |
|---|---|---|
| legibility | 92 | statement_readability=92: `lamb_shift_consistent_with_qed : ¬ disjointFrom` (l.206–207), `lamb_shift_falsifies_dirac : ¬ consistentWith (Icc 0 1)` (l.242–243), `lambShiftLeadingOrder_band : … ∈ Icc 1035 1041` (l.374–375) read at once; the "long-chain" theorem (l.335–343) is a `⟨a,b,c,d⟩` bundle of four proved theorems under a grand name · orientation=92: Main definitions / Main results / Physics context / References (l.68–110); `dimension := Dimension.energy -- frequency units (MHz)` (l.174) flags its own stretch |
| educational | 86 | plg_fidelity_honest=88: two referees marking a ledge that an older theory insisted was flat; stated 77, my confidence ~78; `breaks` correctly says the QED prediction is a cited computation drawn as an error bar · why_present=85: l.88–99 explains self-energy vs Uehling with signs; l.417–430 "Honest scope" says the leading-order 2S value lands ≈18.5 MHz BELOW the window and why (same-order 2P physics, not higher-order terms) |
| interestingness | 45 | stakes=45: the classic QED test; the bracket theorem moves the window from "committed literal" to "kernel-constrained within [1000, 1100]" · surprise=45: l.90–91 "s711 audit corrected the earlier decomposition, which had the numbers and the sign structure wrong" — an admitted prior physics error; the bracket's interval arithmetic on `Real.log_two_gt_d9` and `pi_gt_d6` (l.376–410) is real work a peer would not expect in a validation file |

Justification: Everything is stated at the right strength and the one derivation is scoped to the decimal. The "long-chain reasoning theorem" naming (l.314–334) is the only inflation, and it is harmless because its conjuncts are named.

## PhysProof/Wheeler/InformationReduction.lean

Summary: the honest finite shadow of Wheeler's reductionist metaphors — NAND completeness by `decide` and a bit-string ↔ selector bijection — with a "FORMALIZATION GAP" paragraph on every kernel.

| axis | score | sub-scores |
|---|---|---|
| legibility | 93 | statement_readability=95: `nand_functional_completeness` (l.116–121) and `infoComputationEquiv : (Fin n → Bool) ≃ Fin (2^n)` (l.130–131) are one-liners · orientation=92: l.55–90 names each metaphor, its kernel, what is cited rather than re-proved, and the gap |
| educational | 88 | plg_fidelity_honest=88: a row of bit-switches tagged by a single number, one NAND gate fanning out, a dashed amber link for what is not claimed; stated 80, my confidence ~82 · why_present=88: l.84–89 and l.138–142 say exactly why equinumerosity is "necessary but nowhere near sufficient" for Wheeler's identity claim |
| interestingness | 22 | stakes=25: Sheffer 1913 and binary encoding; the file itself calls this "the honest finite shadow" (l.8) · surprise=20: none; the value is the refusal to overclaim |

Justification: Nothing to fault and nothing to be surprised by. A peer reads it in two minutes and agrees with every sentence, including the ones that say the theorems do not touch physics.

## PhysProof/Foundations/Awareness/Core.lean  (ANCHOR)

Summary: a definitions-only file that documents every structure and predicate, states what it does not provide, and — unusually — carries an audit note admitting its own A4 predicate is unsatisfiable for real point predictions and tautological for recorded constants.

| axis | score | sub-scores |
|---|---|---|
| legibility | 92 | statement_readability=92: every `def` is short (`AlphabetizationClosure`, l.173–175; `ThermodynamicGrounding : 0 < S.P.temperature`, l.190–191; `IsAware ε`, l.249–253); a peer sees at once how thin A2 and A3 are, and the docstrings say so · orientation=92: l.57–69 "What this module provides / does _not_ provide / AWARENESS is not consciousness"; the NARRATIVE (l.20) is one long paragraph but the module docstring recovers; moderate insider density (s612, s314/s340, s706, Lerchner) |
| educational | 90 | plg_fidelity_honest=88: a restaurant health inspection with four concrete checks that "says nothing about whether the food is delicious"; stated 78, my confidence ~78; `breaks` (l.26) names precisely the right defect — the inspector is external, A1 is self-certification · why_present=92: each predicate's docstring says what it proxies (A2 l.182–189; A3 l.200–208) and the A4 "Shape caveat" (l.222–232) explains why the declared form is kept despite being nearly vacuous |
| interestingness | 52 | stakes=55: the paper's definitional anchor — the stake is whether a structural "awareness" predicate can be non-vacuous, and the file's own note says the declared grade nearly is not · surprise=50: l.222–227 "makes this predicate *unsatisfiable* for any real high-precision point prediction … misses its measurement by ~1e11 σ, while for recorded constants the predicate collapses to the tautology `predicted = measured`" — a definitions file criticising its own definition |

Justification: For a peer the declarations are transparent to the point of looking too weak, and the file pre-empts that reaction in the docstrings rather than hiding it. The interest is entirely in the candor; the mathematics is four existentials and an inequality.

## PhysProof/Foundations/Metatheory/HonestGaps.lean  (ANCHOR)

Summary: three permanent `sorry`s whose literal Props are admitted-provable with degenerate witnesses, kept as symbolic markers of a paper's §8 admissions — with the s646 discovery that one original typing had encoded the opposite of its intended claim.

| axis | score | sub-scores |
|---|---|---|
| legibility | 86 | statement_readability=80: the three statements are readable and, as each inline comment says, "weak shadows" — `vagueness_ontological_gap : ∀ e ∈ bench.experiments, ∃ r : ℝ, e.measured = r` (l.238–245) is readably trivial; a peer Lean developer will find a `theorem … := sorry` on a provable Prop a strange object, and the file argues rather than assumes the device · orientation=92: l.51–115 gives the three gaps, "why typed sorry, not axiom", "Candor", and "Policy: DO NOT DISCHARGE" — a peer knows in one minute exactly what the file is and is not |
| educational | 91 | plg_fidelity_honest=88: a lab notebook whose last three entries are blank on purpose, each stamped with why; stated 77, my confidence ~75; `breaks` (l.30) is exactly right — the blank reads as a missing proof but the real limit is inexpressibility · why_present=95: the whole file is why — why sorry not axiom (l.67–75), why the literal Props are provable (l.77–92), why not to discharge and what to do instead (l.94–106) |
| interestingness | 52 | stakes=50: the paper's admissions made machine-visible; the stake is the framework's honesty about its own limits · surprise=55: l.170–178 — the original `predicate_extension_gap` typing "was provable in the direction that REFUTES the documented 'Williamson says NO' reading", so a future discharge "would have 'proved extensions unique', falsifying §8 on the project's own terms"; and l.229–231 "the type forecloses it, and that foreclosure is the cleanest exhibit of the gap" |

Justification: A peer may not accept `sorry`-as-marker as good practice, but cannot say the file misled them: every degenerate witness is named next to the statement it closes. The educational content is the argument for the device; the surprise is that the audit found one of the three shapes pointing the wrong way.

