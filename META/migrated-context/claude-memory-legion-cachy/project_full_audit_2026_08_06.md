---
name: full_audit_2026_08_06
description: Full-tree 10-agent audit (all 364 Lean files + tooling) — durable top findings; semantic fraud shapes the 4 detectors miss; false axioms; Clay-statement gaps; Stone bridge status
metadata: 
  node_type: memory
  type: project
  originSessionId: f0d0cc1d-1c15-4edc-86c8-810640f0b8ab
  modified: 2026-08-06T15:38:14.692Z
---

**2026-08-06 (between s797/s798): user-requested full-project ingestion + audit.** 10 read-only agents read every Lean file (251,636 LOC) + tooling; I read contracts/anchors. Full reports were in session scratchpad (ephemeral); durable summary here.

**False/inconsistent axioms found (beyond the known ODE pair):**
- `weighted_stepFun_L2_convergence` (PVMIntegration.lean:1898) — argued FALSE (Dirac PVM at Liouville number, indicator alternating on dyadic approach path; left-endpoint Riemann ≠ Borel calculus). NOT yet kernel-checked; ~200–400 LOC to formalize. Blast radius: measurable-grade chain only; clamp/Borel chain unaffected. Counterexample germ existed since s718 (DiagonalFunctionalCalculus.lean:28–39).
- `strongSubadditivity_axiom` (QuantumDarwinism/DensityOperator.lean:1046) — FALSE by reading: `TripartiteEntropy` leaves ρ_BC unconstrained; countermodel asserts ln8+ln2≤ln4. Zero consumers.
- `relu_discriminatory_axiom` (CybenkoLemma1.lean:195, missing compactness → junk-value refutable) + `countEigsBelow_eq_spectrum_count` (FiniteDimSpectral.lean:572, refuted at diag(0,1), t=0). Both zero consumers.
- "Junk-entangled" class (neither provable nor refutable — constrain `limUnder` junk): `integralBounded_indicatorBdd_tendsto_axiom` (PVMIntegration:4371), `tendsto_product_tfc_axiom` (SpectralTheorem:2935).

**Clay-statement encoding gaps (all repairable by fields/hypotheses):**
- `HasMassGap` typed over all-sets PVM ⇒ under CH unsatisfiable at the physical YM Hamiltonian (continuous spectrum; s733 Banach–Kuratowski). Migrate SpectralMeasure/HasMassGap/JointSpectralMeasure to BorelPVM grade (mechanical).
- `schwingerDysonCondition` (WightmanAxioms.lean:722–759) universally true via junk ⟨−I,1⟩ — sole conjunct tying QFT to classical action.
- W6 `covariance` ∃x′ unpinned (WightmanAxioms:618) — x′ never related to x.
- OS-reconstruction axiom binds input `_os`, never ties output to input (found independently by 2 agents) — trivial-vacuum inputs in 3 closures decorative.

**Honest-count leaks:** 3 millennium `_unconditional` closures carry self-documented classifier-evasion comments ("so not flagged by detect-axiom-discharge.py" — YangMillsMassGap:462–465, MassGapFromOS:629–631, MassGapFromLattice:1507–1509; also cpt_theorem_unconditional CPT:1562) yet are proof_kind:genuine. Undisclosed vacuous/junk set inside genuine:591: `spectral_gap_dichotomy` (CorrelationDecay:1466, pure excluded middle), `quantumDiscord` identically 0 (SpectrumBroadcast:302–398; flagship proves 0≤0), `neural_simulation_thesis`, `verified_digital_physics_bootstrap` (h_sound unused), `wilsonAction_continuum_limit`, `proton_decay_dimension6_operator` (GeorgiGlashow:632), `bennett_reversibility` (junk witness), `solomonoff_dominance` (definitionally circular), `SplitProperty` (C=1 for every HKTheory), `happy_ryu_takayanagi` (unfold;ring). Plus 10 ⚠-flagged floor-witness companions (HolographicEntropy/PregeometryTarget) unremediated 150–230 sessions; `_unconditional` suffix ambiguous project-wide.

**Prose-rot runs BOTH directions; dominant direction is self-deprecating** (code stronger than prose): Mandelstam–Tamm QSL fully proved (HilbertSpaceQM:1240/:1263) while MandelstamTammConstant.lean:66–68 says "remain open"; HarmonicOscillator (3,039 LOC) proved but orphaned + phantom "remaining sorrys" + unguarded; FockSpace headers claim pre-s329 sorrys, 3 disabled guards re-enableable; Rich.lean claims native_decide posture its own s787 assert_pure_kernel guards disprove. Citation auto-enrichment grafted WRONG papers onto flagships (Wilson 1974→LHCb charm / solar-physics; Balaban→Desalination DOI; Seiler→Saturn's rings) — s738 scrub was partial. Convention.lean:31–95 has P&S/Weinberg signature attributions swapped.

**Stone bridge (prop-2026-06-15-002) verified on BOTH sides:** UnboundedOperator side = ONE DCT lemma ((e^{iλt}−1)/(it)→λ in L²(μ_x), ~300–500 LOC, h_stone_quot_conv at StonesTheorem:1381/1587); QFT side = `poincareRep_domain` + clamp-grade `translations_generated` field (also repairs W6). Lands cpt_preserves_mass_gap (31 attempts).

**Genuinely strong (verified):** spectral uniqueness arc (spectral_theoremB ∃! RepresentsBW, sorry-free), Hille–Yosida + Lumer–Phillips full iffs, σ(M_φ)=essRange, Stone reverse, clamp calculus, it_from_bit pure-kernel capstone, Awareness rich layer, CyclicUniverse, Bell exact norms, Validation corpus (only 2 false statements in 39k LOC — GlueballTest:205 source-drift w/ dropped systematics, SpectralTest:210 wrong paper), Cognition s763+, HorizontalLiftPicard.

**Tooling:** 278 scripts ~103.5k LOC (40% of library size), 27 dead, honesty GATES never invoked by lifecycle, check-doc-freshness green on zero files scanned, loop-wedge class (network calls without timeouts under held locks), .governance-state.json write-only despite 2 documented readers, ~92 MB reclaimable dotfiles (~90 MB build logs git-tracked), tests/ 4/21 ever run, no CI. Ghost-session fix sits verbatim in proposals unapplied; .session-number=797 vs max journal 796 corruption visible.

**Stale memories corrected by this audit:** [[sourcehut_remote_diverged]] (mirror current through s796); `budget_paced_loop`'s claim that budget-guard.py is "the GATE" — it is fail-open AND has zero call sites (directive stands; wiring rotted).

**Meta-lesson:** all 4 honesty detectors are token/syntax-level; every fraud shape found here is semantic (lawless structures, always-true conjuncts, junk witnesses, false axioms, excluded-middle dichotomies, conclusion-defeq-to-axiom). Next-gen detectors + the audit itself are strong material for a methodology paper.
