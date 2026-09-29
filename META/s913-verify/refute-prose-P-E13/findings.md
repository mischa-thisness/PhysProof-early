# refute-prose-P-E13 — findings

## E13-verdict: NOT refuted (finding reproduced; suggested fix overstated in one place)

Repo state: HEAD 45a20ce86; 000be0c94 (s913 landing) is an ancestor. `git show --stat 000be0c94`
touched only PhysProof.lean, BorelGradeCalculus.lean, BorelGradeUnbounded.lean — the charter was
last touched at ec35722f1 (s911 v1.0.1 note). So the charter was not updated by the landing.

1. Charter text reproduced verbatim at HEAD: docs/YANG-MILLS-CONSTRUCTION.md:95-99 ("has scaffolding but
   the full closure is part of the YM build queue") and 611-613 ("finish the unbounded-operator spectral
   theorem and the named PVM convergence lemmas"). Line 85 says `StoneTheorem.lean`; the file is
   `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` (ls confirms; no `StoneTheorem.lean` exists).

2. Kernel-checked (probe e13_01_axioms.lean, rc=0, no sorry warnings, all `#print axioms` =
   [propext, Classical.choice, Quot.sound]):
   - `PhysProof.BorelPVM.spectral_theoremB_operator : ∀ … (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
     [Nontrivial H], ∃! E, BoundedTransformLift.RepresentsBW T hsa E ∧ T = E.unbOperatorB idℂ idℂ_measurable`
   - `PhysProof.BorelPVM.spectral_correspondenceB : ∀ … [Nontrivial H], Function.Bijective (fun E => ⟨E.unbOperatorB idℂ idℂ_measurable, ⋯⟩)`
   - also pure: unbOperatorB, unbOperatorB_isSelfAdjoint, pvmUnbOperator_eq_unbOperatorB,
     clampedIntegralUnbounded_eq_unbOperatorB, diagOpMax_eq_unbOperatorB, integralBoundedB_eq_offDiagOpB.
   `UnboundedOperator` carries `domain_dense` structurally (Basic.lean:169-176) and `IsSelfAdjoint`
   (Adjoint.lean:330) is D(T)=D(T*) + value agreement, so "for any densely-defined self-adjoint T" is the
   right gloss; dropping "closed" is harmless (self-adjoint ⇒ closed).

3. "named PVM convergence lemmas" in build-queue item 1: the only lemma the charter ever named was
   `weighted_stepFun_L2_convergence`, kernel-refuted (s800) and deleted (s906) per the charter's own v1.0.1
   revision-log entry (lines 754-758). `grep` finds zero live `sorry` tokens in PVMIntegration.lean. So
   the phrase is stale in the same way, and the suggested fix's dropping it is justified.

4. OVERSTATEMENT in the suggested fix's "Remaining Layer-1 items" list. It names only the Stone bijection
   axiom (`stones_theorem_bijection_nontrivial_axiom`, StonesTheorem.lean:2950, still live) and the support
   lemma (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`, Targets/ItFromBitBridge.lean:467, still live,
   stated on legacy all-sets `SpectralMeasure T hsa`). But Layer 1's "What we will build" list (charter
   lines 110-127) also carries Nelson's theorem, and `axiom nelson_analytic_vector_ess_self_adjoint_axiom`
   is still live at AnalyticVector.lean:239, plus the "clean theory of one-parameter unitary groups +
   generators" bullet. The corrected build-queue wording should say the spectral-theorem bullet is done and
   list Nelson among the remaining items, not present Layer 1 as closed except for two Stone/support items.
   (Whether a "Borel-grade Stone forward port" is a distinct open item is reasoned from the s912 PLAN /
   CLAUDE.md Next Priority, not kernel-checked here.)

5. Cosmetic: the suggested new text writes `T = unbOperatorB E idℂ`; the actual term is
   `unbOperatorB E idℂ idℂ_measurable` (the measurability proof is an explicit argument).

Severity stays medium (stale prose in an always-load charter; no Lean statement affected).
