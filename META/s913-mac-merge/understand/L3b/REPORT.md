# L3b REPORT — MathLibDebt.lean, SpectralMeasure.lean, SpectralTheorem.lean (status: COMPLETE)

Stage copies in this dir: X.base.lean (:1), X.ours.lean (:2), X.theirs.lean (:3). All MEASURED unless marked.

## F1 Every conflict hunk in all three files is comment/docstring prose, except one list entry
- MathLibDebt hunks 1-5 (worktree lines 266-304, 475-486, 703-716, 808-845, 924-932): all inside `def mathlibDebtItems : List String := [ ... ]`.
  The only non-comment difference: hunk 4. BASE and THEIRS keep the string entry
  `"mathlib_debt_spectralMeasure_vanishes_off_spectrum",` (THEIRS: "keep the registry identifier for tooling continuity"); OURS deletes it.
  Hunk 1: both sides delete `"stones_theorem_bijection_nontrivial_axiom",` and write a RETIRED comment (OURS s913, 16 lines naming the route; THEIRS s914, 5 lines).
  Hunks 2,3: the two "Depends on: stones_theorem_bijection_nontrivial_axiom" notes; OURS appends "a theorem since s913 ... dependency is met", THEIRS rewrites to "available as a pure-kernel theorem (s914)". Same claim.
  Hunk 5: sister-consumer note; OURS "(above; a theorem since s913, not a ledger entry)", THEIRS "(above, now a proved support theorem; existence remains separate)".
- SpectralMeasure hunks 1,2 (3908-3926, 4094-4106): docstring prose. Both say self-adjointness of pvmUnbOperator is now proved in BorelGradeUnbounded (`pvmUnbOperator_isSelfAdjoint`). OURS is a strict superset in content.
- SpectralTheorem hunk (265-286): docstring of `SpectralMeasure.RepresentsBorel`. Both name `SpectralMeasure.ofBorelCalculus` and `SpectralMeasure.representsBorel_of_structure`. OURS superset.

## F2 THEIRS edits outside the hunks (worktree with OURS side of each hunk, diffed against OURS)
- MathLibDebt: NONE. SpectralMeasure: NONE.
- SpectralTheorem: ONE auto-merged THEIRS edit, line 278 of OURS:
  `/-- The twin is exactly ...` becomes `/-- Definitional unfolding: the twin is \`PVMRepresentsBorel\` of the carried PVM. -/`. Docstring only; carried in the resolved file.
- OURS-only edits outside hunks (kept, no THEIRS counterpart): MathLibDebt s647/648 provenance note; SpectralMeasure `pvmBorelOp_mul_indicator` docstring and `pvmUnbOp_symmetric` docstring; SpectralTheorem two new theorems `tfc_eq_symTrunc`, `truncFun_eq_symTrunc` (:1164-1171). THEIRS has neither name (no collision).

## F3 Names cited by OURS prose exist on OURS (git grep main): pvmUnbOperator_isSelfAdjoint, pvmUnbOperator_eq_unbOperatorB, unbOperatorB_isSelfAdjoint, mem_unbDomainB_of_adjoint, SpectralMeasure.ofBorelCalculus, representsBorel_of_structure, pvmRepresentsC_iff_pvmRepresentsBorel, IsSelfAdjoint.isClosed (Adjoint.lean:501), eq_unbOperatorB_of_spectralMeasure, proj_Ioo_eq_zero_of_forall_mem_resolventSet, stoneGroupB, generator_stoneGroupB, eq_of_generator_eq, stonesEquivB, stones_theorem_reverse, section StonePortB, BorelGradeUnbounded §10 (:1563), PhysProof.lean:898/900/948/950 asserts.
  THEIRS lacks: eq_unbOperatorB_of_spectralMeasure, proj_Ioo_eq_zero_of_forall_mem_resolventSet, stoneGroupB, generator_stoneGroupB, stonesEquivB, StonePortB. So OURS ledger prose is true only if OURS route is canonical in StonesTheorem / BorelGradeUnbounded / ItFromBitBridge (the working hypothesis).
  Mac-only names cited in my added prose: BorelSpectralSupport.lean (THEIRS-added file; `BorelPVM.proj_Ioo_eq_zero_of_off_spectrum` :194, `SpectralMeasure.proj_eq_zero_of_off_spectrum` :215) and `stones_theorem_forward_nativeBorel` (THEIRS StonesTheorem.lean:3199; absent on OURS, so no collision).
  INFERRED: /home/mischa/projects/PhysProof/META/s913-integrate/mac_BSS_check.out (not my probe) shows the Mac support module checked against OURS.

## F4 Ledger counts (parser = scripts/_ledger_lists.py from OURS, copied here; count_ledger.py; self-test 6/6)
| file | mathlibDebtItems list_block / entry_lines | frontierResearchItems | pre-s913 regex (BASE/THEIRS axiom-stratification) |
| base | 56 / 56 | 58 | 53 |
| ours | 54 / 54 | 58 | 51 |
| theirs | 55 / 55 | 58 | 52 |
| resolved | 54 / 54 | 58 | 51 |
ours vs theirs entry diff: exactly `mathlib_debt_spectralMeasure_vanishes_off_spectrum`. resolved entry list == ours (diff empty).
push-dashboard.sh `_reg_body` emulation (regbody_count.py/.out): quoted-identifier tokens 63/61/62/61 (base/ours/theirs/resolved); resolved == ours.
axiom-stratification.py itself NOT run: it reads the fixed path PhysProof/Axioms/MathLibDebt.lean under the project and writes tracked report files; only its ledger reader (the library) was run on copies.
No count is stated in MathLibDebt.lean prose (grep for 5[3-7]: none relevant), `mathlibDebtCount` is `.length` with no asserted literal. "54 entries" lives in OURS commit message b17079352 and possibly other docs (outside this unit).
Both sides list 6 entries with no `axiom` declaration my grep could find (same 6 on both) — pre-existing, not merge-related.

## F5 Resolution
- MathLibDebt.resolved.lean = OURS + 3 comment-only edits (MathLibDebt.resolved-vs-ours.diff): Mac-route note after the Stone RETIRED block; Mac-route note after the spectral RETIRED block (also records that the Mac line kept the string entry and the merge drops it); hunk 5 gains THEIRS "existence remains separate" content.
- SpectralMeasure.resolved.lean = OURS byte-identical (cmp).
- SpectralTheorem.resolved.lean = OURS + the one THEIRS docstring line (F2).
- All three: COMMENT-ONLY relative to OURS. Probes: MathLibDebt.resolved.probe.out exit=0, SpectralTheorem.resolved.probe.out exit=0, 0 errors (lake env lean from main checkout).
- No "+/-" and no "/-" introduced; no brackets or quoted identifiers introduced in ledger comments.

## F6 Hypothesis verdict
Holds. One point where OURS-canonical is a real choice and not a tie: hunk 4 (THEIRS keeps the retired name as a list entry, 55 vs 54). Chosen 54 because both lines removed the Stone entry on retirement and OURS scripts/prose say 54. Conditional sentences: the two added Mac-route notes are true only if the other units keep BorelSpectralSupport.lean and port stones_theorem_forward_nativeBorel.
