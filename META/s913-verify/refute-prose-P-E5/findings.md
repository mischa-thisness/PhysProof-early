# refute-prose-P-E5 -- findings

Task: adversarially refute P-E5 [high] (stale-prose) at StonesTheorem.lean:2897-2902.
Tree: main @ 45a20ce86 (landing commit 000be0c94 is an ancestor; leaf module present).

## PE5-R1 -- Clause (a) "spectralGenerator_extends_borel is a sorry'd dominated-convergence step" is FALSE (kernel-checked)

- Verbatim text is at StonesTheorem.lean:2898-2902 (line 2897 is the preceding stones_theorem_reverse line).
- Same file guards the theorem: line 2281 assert_no_sorry spectralGenerator_extends_borel; line 2309 assert_pure_kernel.
- Probe lensPE5_01_names.lean (rc=0, 0 sorry, 0 error; output lensPE5_01_names.out): #print axioms for
  spectralGenerator_extends_borel, spectralGenerator_extends_borel_unconditional, stones_theorem_forward_borel,
  stones_theorem_forward_borel_unconditional, spectral_stone_quot_conv, stone_quotient_tendsto all give
  [propext, Classical.choice, Quot.sound].
- History: phrase written s250 (9b270e3c1) about spectralGenerator_extends, which was already conditional-form
  (s209 hypothesis h_stone_quot_conv), not a sorry token. Discharged at the spectral group in the s797/s798 arc
  (commit 85abbe7ec 2026-08-07 titled s798 Bundle D; JOURNAL/session-798.md:7-14). Commit 41dda119a (s905)
  renamed the identifiers in this docstring to the _borel twins (born sorry-free s904, 4d835f988) but left the
  sorry prose. The sentence now asserts a sorry about a theorem never sorry-d under that name.

## PE5-R2 -- Clause (b) "the gap is Mathlib's lack of a BorelFunctionalCalculus for unbounded operators" is FALSE as of s913 (kernel-checked)

- Probe: PhysProof.BorelPVM.unbOperatorB, BorelPVM.unbOperatorB_isSelfAdjoint, BorelPVM.spectral_theoremB_operator,
  BorelPVM.spectral_correspondenceB exist; #print axioms = [propext, Classical.choice, Quot.sound] each.
- Namespace note: the calculus is PhysProof.BorelPVM.unbOperatorB, not PhysProof.unbOperatorB (first probe run
  failed on the bare name; corrected).
- Independently of s913 the clause was charter-noncompliant since s397 (PROTOCOLS.md:50) and audit U14__audit-003
  (2026-09-03) already named UNIQUENESS (group from generator), not the calculus, as the missing piece; the leaf
  header BorelGradeUnbounded.lean:116-117 says the same.

## PE5-R3 -- The finding's SUGGESTED FIX is itself stale: it names a deleted declaration (kernel-checked)

- Suggested NEW text cites stones_theorem_forward_unconditional. StonesTheorem.lean:2265: deleted s905 (road-001 step A).
- Probe: #check_failure on PhysProof.stones_theorem_forward_unconditional, stones_theorem_forward_unconditional,
  PhysProof.spectralGenerator_extends, PhysProof.spectralGenerator_extends_unconditional all SUCCEED (names absent).
- Live discharge chain for the _borel names: stone_quotient_tendsto (s797/798) -> spectral_stone_quot_conv
  (line 2059, s904) -> spectralGenerator_extends_borel_unconditional (2156) and
  stones_theorem_forward_borel_unconditional (2267). A fix must cite these or it plants a dangling name in a
  live axiom docstring -- the defect class P-E5 itself reports.
- Minor: discharge commit is titled s798; file header line 11 and the audit say s797.

## Verdict

refuted = false. Both clauses false; [high] stands (a live axiom docstring contradicting an assert_no_sorry guard
600 lines above it). Corrections: (i) range 2898-2902; (ii) replacement must not cite
stones_theorem_forward_unconditional -- cite spectral_stone_quot_conv / stones_theorem_forward_borel_unconditional /
spectralGenerator_extends_borel_unconditional; (iii) namespace-qualify BorelPVM.unbOperatorB etc.
