# findings — refute-prose-F-P1-04

## R-01 (info, REASONED) — cited locations reproduce verbatim
- StonesTheorem.lean:2977-2979: "Home: a new leaf above both this file and `BorelGradeUnbounded.lean` (the leaf must not import this file), ~300-450 LOC". Same paragraph (2976-2977): "Then `Φ` is `Equiv.ofBijective` from the port and `stones_theorem_reverse`."
- MathLibDebt.lean:290-292: "Home. A new leaf above both StonesTheorem.lean and BorelGradeUnbounded.lean (import direction forces it: the leaf must not import StonesTheorem), ~300-450 LOC, charter Layer 1."
- StonesTheorem.lean:780-781 (spectralUnitaryOp_eq_pvmBorelOp docstring): "a module above both this file and `BorelGradeUnbounded.lean`" — no parenthetical.
- Both parentheticals were INTRODUCED by the landing commit 460a785f1 (git log -S confirms; git diff 45a20ce86 460a785f1 lines +131-133 StonesTheorem, +268-270 MathLibDebt).

## R-02 (info, REASONED) — the real constraint is as the finding says
- PLAN.md:44-45: BGU "sits below StonesTheorem. It must not import StonesTheorem, or a later Borel-grade Stone port could not import it."
- PLAN.md:177 (Risk 2): "Importing StonesTheorem or DiagonalRepresents into the leaf would block a later Borel-grade Stone port."
- `stones_theorem_reverse` is defined ONLY in StonesTheorem.lean:2674 (theorem, namespace PhysProof). Any module that builds Φ from it must import StonesTheorem. So "(the leaf must not import this file)" contradicts the same paragraph's "Φ is Equiv.ofBijective from the port and stones_theorem_reverse".

## R-03 (info, REASONED) — live import graph at HEAD
- StonesTheorem.lean imports: SpectralTheorem, ClampedIntegral, BoundedBorelIntegration (+Mathlib). Does NOT import BGU.
- BGU imports: BorelGradeCalculus, SpectralUniqueness, SpectralTheorem, ClampedIntegral, DiagonalRepresents, AssertPureKernel. Does NOT import StonesTheorem. (NB: BGU imports DiagonalRepresents, which PLAN.md:177 said to avoid; DiagonalRepresents does not import StonesTheorem, so no cycle — tangential to F-P1-04.)
- Neither file imports the other; both are imported by PhysProof.lean. Hence "import direction" alone does NOT forbid the port living in StonesTheorem.lean (StonesTheorem could add `import BorelGradeUnbounded` with no cycle). It only forbids the port living in BGU.

## R-04 (info, KERNEL-CHECKED) — BGU's closure does not reach StonesTheorem; StonesTheorem's closure does not reach BGU
- Probe lensP1_04_01_bgu_closure.lean (import BGU only), rc=0: env.contains PhysProof.stones_theorem_reverse = false, PhysProof.StronglyContUnitaryGroup = false, PhysProof.stones_theorem_bijection_nontrivial_axiom = false; PhysProof.BorelPVM.unbOperatorB = true, offDiagOpB = true.
- Probe lensP1_04_02_stones_closure.lean (import StonesTheorem only), rc=0: env.contains PhysProof.BorelPVM.unbOperatorB = false, offDiagOpB = false; stones_theorem_reverse = true, StronglyContUnitaryGroup = true. `#print axioms PhysProof.stones_theorem_reverse` = [propext, Classical.choice, Quot.sound] (the reverse half the paragraph builds Φ from is pure kernel — no circularity through the Stone axiom).
- Consequence: the constraint PLAN.md:44 / BGU header:151-155 state ("BGU must not import StonesTheorem") HOLDS at HEAD, and StonesTheorem.lean could import BGU without a cycle. Import direction alone therefore forbids only BGU as the port's home, not StonesTheorem.lean.

## R-05 (info, REASONED) — the port needs StonesTheorem's declarations, so it MUST import StonesTheorem
- `structure StronglyContUnitaryGroup` is defined at StonesTheorem.lean:252; `stones_theorem_reverse` at :2674. The paragraph's own Φ = Equiv.ofBijective from the port and stones_theorem_reverse cannot be typed without importing StonesTheorem.
- Practice confirms: the in-progress port drafts META/s913-stone-port/group/deliverable.lean (GREEN rc=0, 2026-09-29 10:52, 7 headline decls pure kernel per deliverable.log) and META/s913-stone-port/uniq/deliverable.lean (GREEN) both begin `import PhysProof.Analysis.UnboundedOperator.StonesTheorem` + `import …BorelGradeUnbounded`, and `stoneGroupB E : StronglyContUnitaryGroup H` is the group unit's headline. So "(the leaf must not import this file)" is contradicted by the port that is actually being built.

## R-06 (info, REASONED) — no third location carries the contradictory parenthetical
- `git grep "must not import"` over PhysProof/, docs/, README, ROADMAP hits ONLY StonesTheorem.lean:2979 and MathLibDebt.lean:292. The other Stone-port placement statements (StonesTheorem.lean:781, :3037, :3067, :3385; BGU:151-155, :1075; docs/YANG-MILLS-CONSTRUCTION.md:619-625) are consistent with "the port imports both files". The finding's "both files" scope is complete.

## R-07 (medium, REASONED) — the suggested fix's clause "so the port can live in neither file" overclaims
- Import direction forbids BGU as the home (R-04, R-05). It does NOT forbid StonesTheorem.lean: StonesTheorem could add `import BorelGradeUnbounded` with no cycle (R-04), and the uniqueness half needs no BGU at all — META/s913-stone-port/uniq/progress.md:18-19 names its integration target as "StonesTheorem.lean below generator_isSymmetric (or a new leaf importing StonesTheorem) — needs no BorelGradeUnbounded import". "Neither file" is a placement choice, not a consequence of import direction; a fix that asserts it as forced would replace one wrong constraint with another.

## R-08 (medium, REASONED) — the design tension the paragraph and the finding both leave unstated: in-place retirement needs the proof BELOW the axiom's consumer in StonesTheorem.lean
- The axiom (StonesTheorem.lean:2987) is consumed IN THE SAME FILE at :3405 (`exact stones_theorem_bijection_nontrivial_axiom hSub` inside `stones_theorem_unconditional`, :3393). Retiring the axiom in place with the same name and statement (the pattern used for vanishes_off_spectrum in the landing) requires the port's Φ to be available at line 2987 — i.e. in StonesTheorem.lean itself (after `import BorelGradeUnbounded`, no cycle per R-04) or in a module StonesTheorem imports.
- A leaf ABOVE StonesTheorem (the paragraph's "Home") cannot retire the axiom in place; it can only prove a sibling theorem, after which the axiom, `stones_theorem_unconditional` (:3393-3405) and the s336 postmortem would have to move up or be re-pointed. The parenthetical "(the leaf must not import this file)" reads as a garbled trace of exactly this tension (the proof must be reachable from this file), not only of PLAN.md:44.
- Neither the landed prose nor F-P1-04's suggested fix names this. A corrected fix should.

## VERDICT
- F-P1-04's CLAIM reproduces: both parentheticals are self-contradictory and were introduced by 460a785f1. refuted=false.
- Severity medium is right (the true constraint is stated correctly in BGU:151-155 and PLAN.md:44; the wrong sentence misdirects, it does not falsify a theorem).
- F-P1-04's SUGGESTED FIX is defective on one clause ("so the port can live in neither file" — not forced; R-07) and silent on the in-place-retirement tension (R-08). Corrected fix below.
