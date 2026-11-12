# Decisions that wait on the owner

Generated 2026-11-12 from `JOURNAL/continuity/`. 57 recorded decisions are pending; 13 are listed here, chosen because their text names the owner or an owner-level call.

Answer by number, for example "3 yes, 5 no". An agent then records each answer as a followup.

1. **s917-merge-test-events** (open; session 917, 2026-10-06, Claude Opus)
   Should the six test note events that a merge verification run wrote on 2026-10-04 at 18:03-18:04 MDT and a later emit flushed to the live feed (sessions 913, 916 and 917, each already marked by a correction follow-up record) be deleted from the live store or kept beside their corrections; the observation needed is the owner's choice, and afterwards a read of /api/events showing them gone or still present.
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`

2. **s917-emission-targets** (open; session 917, 2026-10-06, Claude Opus)
   Does the per-session target of 15 manual activity + 3 thinking + 1 SVG events, stated in OPERATIONS.md and DIRECTIVES.md and scored by scripts/emission-compliance.py (MIN_ACTIVITY_EVENTS = 15), still stand against docs/SESSION-CONTINUITY.md's rule that frequency is not an event quota; the observation needed is the owner's ruling, after which one side is aligned with the other.
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`, `scripts/emission-compliance.py`, `docs/SESSION-CONTINUITY.md`

3. **s917-seat-session-numbering** (conflict; session 917, 2026-10-06, Claude Opus)
   What permanent mechanism should let the Linux and Mac seats coordinate session numbers, given that scripts/start-session.sh allocates the highest JOURNAL/session-N.md plus one and nothing reserves a number across seats; the observation needed is the owner's choice of mechanism, then a test in which two seats starting from the same tree cannot both take the same number.
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`, `scripts/start-session.sh`

4. **s917-regioncapacity-import-edge** (revised; session 917, 2026-10-06, Claude Opus)
   Should the upward import edge Foundations.QuantumDarwinism.RegionCapacity -> Physics.Quantum.DirichletBox, which the Mac seat registered as explicit debt in .architecture-layers-baseline.json with a note asking for a human decision, be accepted or healed by moving the resonator mathematics below Foundations; the observation needed is the owner's choice, and for healing a build in which the baseline no longer lists t…
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`

5. **s917-mac-proposal-expirations** (open; session 917, 2026-10-06, Claude Opus)
   Does the owner confirm the Mac seat's expiration of proposals prop-2026-08-30-001, prop-2026-08-31-001 and prop-2026-09-01-001 (resolved_at 2026-10-04T00:32:05Z in .proposals.json, kept by the merge), or should any of them be reopened; the observation needed is the owner's answer per proposal.
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`

6. **s917-merge-leftovers-cleanup** (open; session 917, 2026-10-06, Claude Opus)
   Is the owner satisfied with the two-seat merge, so that its leftovers can be deleted: /home/mischa/projects/.physproof-merge-s913 (2.2 GB), /home/mischa/projects/.physproof-merge-s913-landing-backup (27 MB) and .lake/build.pre-merge-20261005T101442 (1.6 GB), measured with du -sh on 2026-10-05; the observation needed is the owner's go-ahead, then the three paths no longer existing.
   Evidence: `META/s913-mac-merge/MERGE-RECORD.md`

7. **s918-node-trust-kernel-census** (open; session 918, 2026-10-06, Claude Opus)
   The per-node trust levels in .axiom-stratification.json (trust_scores, scripts/axiom-stratification.py) walk the blockedBy metadata graph rather than the kernel census, and an s918 audit found 10 nodes shown as L1 'fully trusted' whose modules are kernel-impure: schrodinger (hydrogen_hamiltonian_selfadjoint_unconditional depends on all 16 free-scalar axioms, compiled), mass_gap_os, spectral_thm and causal_mixin thro…
   Evidence: `META/s918-scope/ym-closure-audit/node_vs_kernel.out`, `META/s918-scope/ym-closure-audit/false_pure_nodes.out`, `META/s918-scope/ym-closure-audit/axioms_schrodinger.out`

8. **s919-free-scalar-gap-normalisation** (open; session 919, 2026-10-06, Claude Opus 5.5)
   After the s919 sign repair of massShellRestrictionFn, the free scalar field's one-particle energy satisfies Re<P0 psi, psi> >= 2 pi m ||f||^2 (kernel-checked, FreeScalarSignDefect.repaired_oneParticle_energy_ge). Under Mathlib's 2 pi-normalised Fourier kernel the intended spectrum is {0} union [2 pi m, inf) (paper-level), so freeScalarField_massGap's conclusion hasMassGap m is true but not sharp. Options, each a sta…
   Evidence: `META/s919-scope/repair/freescalar-sign/FOLLOWUPS.md`, `PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean`

9. **s919-published-paper-revisions** (open; session 919, 2026-10-06, Claude Opus 5.5)
   Several PUBLISHED companion papers now state things s919 showed false or out of date; each needs a dated revision or erratum, which is an owner decision. (1) The Riemann paper (Papers/riemann: 08-bk-axiom.tex whole chapter, 06-stack.tex, 07-gaps.tex, 02/03/04, index.html, Figure 1) presents berry_keating_operator_existence_axiom as operator existence; it was RH (now riemann_hypothesis_axiom; berryKeatingConjecture_u…
   Evidence: `META/s919-scope/repair/berry-keating/FOLLOWUPS.md`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`, `META/s919-scope/landing/uat/FOLLOWUPS.md`, `META/s919-scope/landing/ssa/FOLLOWUPS.md`

10. **s919-ssa-subadditivity-misnomer** (open; session 919, 2026-10-06, Claude Opus 5.5)
   DensityOperator.lean's subadditivity_from_strongSubadditivity is named and was documented as subadditivity S(AB) <= S(A)+S(B), but its statement is strong subadditivity rearranged from a hypothesis hSSA (conditional form; flagged by the 2026-09-03 audit, U34__audit-003). s919 fixed its docstring and added the genuine corollaries vonNeumannEntropy_subadditivity and vonNeumannEntropy_triangle_ineq_one_way (pure kernel…
   Evidence: `META/s919-scope/landing/ssa/FOLLOWUPS.md`

11. **s919-degenerate-restatement-queue** (open; session 919, 2026-10-06, Claude Opus 5.5)
   Per the owner's s919 answer (keep the nine degenerate axioms, relabel honestly, file restatements as build-queue items), seven restatement items are filed: RQ-1 compact_simple_classification (G-dependent HasDynkinType by Cartan matrix; needs a Lie-algebra datum on CompactSimpleLieGroup; 2-4k LOC), RQ-2 GUT inclusions (injective SU5 map; Pati-Salam with kernel {1,(-1,-1,-1)}; joint-model probe first), RQ-3 typeCheck_…
   Evidence: `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`, `META/s919-scope/axiom-sweep/DIGEST.md`

12. **s919-rh-ledger-placement** (open; session 919, 2026-10-06, Claude Opus 5.5)
   Under the approved Berry-Keating relabel, the orchestrator applied the repair's Option B provisionally: the axiom is renamed riemann_hypothesis_axiom (statement Mathlib's RiemannHypothesis; old name kept as a deprecated theorem) and its ledger entry moved from mathlibDebtItems (level 2, defined as known math) to frontierResearchItems (level 4). This moves one axiom L2 -> L4 in the stratification. Owner to confirm th…
   Evidence: `META/s919-scope/repair/berry-keating/FOLLOWUPS.md`

13. **s920-statement-finding-walls-open-count** (open; session 920, 2026-10-07, Claude Opus 5.5)
   All seven open (non-permanent) sorrys are statement findings as of s920: two are choice-dependent and jointly unsatisfiable (the horizontal-lift pair), five are provable as typed only by a degenerate reading (Wightman_massGap_implies_OS_massGap, haagKastler_is_lcqft_on_minkowski_unconditional, self_verification_chain, latticeGapSurvivesContinuumLimit_unconditional, uv_stability). None is open mathematics as typed. T…
   Evidence: `META/s920-wall-reverify/VERDICTS.md`
