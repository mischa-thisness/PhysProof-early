# refute-prose-P-E7 — findings

Tree at HEAD 45a20ce86 (s913 landing 000be0c94 six commits below; that commit touched only
PhysProof.lean, BorelGradeCalculus.lean, BorelGradeUnbounded.lean, so StonesTheorem.lean is
byte-identical to its pre-s913 state).

## E7-R1 — the finding REPRODUCES (refuted = false)
- Verbatim text confirmed at StonesTheorem.lean:2934-2941.
- PROTOCOLS.md:47-51 confirmed: "'Retires when Mathlib gains X' is no longer an acceptable retirement
  plan; the plan must name a PhysProof file and rough LOC."
- "The calculus exists in-house" is KERNEL-CHECKED. lensE7_01_axioms_and_signatures.lean (rc=0):
  BorelPVM.unbOperatorB, unbOperatorB_isSelfAdjoint, eq_unbOperatorB_of_representsBW,
  spectral_theoremB_operator [Nontrivial H], spectral_correspondenceB [Nontrivial H] all depend on
  [propext, Classical.choice, Quot.sound] only.
- Available AT THE AXIOM'S OWN GATE. lensE7_02_gate_and_forward.lean (rc=0): theorem
  e7_spectral_at_axiom_gate (hH : ¬ Subsingleton H) (T) (hsa) : ∃! E : BorelPVM H, RepresentsBW T hsa E ∧
  T = unbOperatorB E idℂ _ — pure kernel via not_subsingleton_iff_nontrivial.mp hH.

## E7-R2 — mis-located: the defect spans the whole docstring + postmortem + Path β prose
Same framing at 2873-2874, 2892-2901, 2913-2917, 2934-2941 (cited), 2991-2995, 2997, 3018-3020.
FALSE sentences (not merely stale plan): 2900-2901 "`spectralGenerator_extends_borel` is a sorry'd
dominated-convergence step). The gap is Mathlib's lack of a `BorelFunctionalCalculus` for unbounded
operators." — probe 2: spectralGenerator_extends_borel, _unconditional, stones_theorem_forward_borel,
_unconditional are all pure kernel; and 2913-2917 "no parallel sorry-free witness — it IS the Mathlib gap".
Applying only the E7 OLD→NEW leaves the docstring asserting the gap twenty lines above the new paragraph.

## E7-R3 — overstated on PROTOCOLS: the compliance surface is already compliant
MathLibDebt.lean:266-279 carries a charter-form in-house plan (StonesTheorem.lean, EXTEND, +~250 LOC,
Layer 1). The in-file docstring is a stale surface disagreeing with a compliant registry. Same ruling
already made by audit 2026-09-03 U14__audit-003 (ii) and listed at META/s912-unbounded-scope/PLAN.md:125;
neither applied at HEAD. "flagged and not applied" is correct.

## E7-R4 — suggested NEW text: names verified; two gaps
offDiagOpB_mul (BorelGradeCalculus.lean:1754) and offDiagOpB_adjoint (:940) exist, pure kernel;
PLAN.md §4:139-142 says exactly "Unit 5+" with (i)/(ii); grep confirms no group-from-generator uniqueness
in StonesTheorem/HilleYosida/Semigroup; PLAN.md is git-tracked. Gaps: (a) no PhysProof file + rough LOC
named for the Stone port (PROTOCOLS requires both; PLAN.md §2:44-45 implies a new module above the leaf);
(b) edits.md NEW opening "(Verdict of s336; see the postmortem correction below.)" presupposes E8 lands.

## Verdict
refuted = false; correct and kernel-supported, but under-located (fix the whole 2873-3020 span; 2900-2901
and 2913-2917 are the false sentences) and slightly overstated on PROTOCOLS. Severity high stands, re-anchored.
