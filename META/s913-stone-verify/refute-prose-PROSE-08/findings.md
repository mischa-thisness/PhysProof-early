# findings — refute-prose-PROSE-08 (adversarial refuter of PROSE-08)

## R08-1 [info] Retirement independently KERNEL-CHECKED
- Probe `lensR08_01_stone_theorem.lean` (import StonesTheorem), rc=0, no "declaration uses 'sorry'".
- `#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom` -> [propext, Classical.choice, Quot.sound]; same for `stones_theorem_unconditional`.
- `run_cmd` env.find? -> thmInfo (a theorem). `example` with the statement re-typed verbatim from `git show 4ca183f9f:PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` :2987-2990 is closed by the theorem.
- So the ledger's :103 row names something that is no longer an axiom, and :88 ("Provable theorems nobody has written in Lean yet ... Stone's theorem bijection") is present-tense false.

## R08-2 [info] Cited locations reproduce (REASONED — read)
- docs/AXIOM-LEDGER.md:88 lists "Stone's theorem bijection" under 2a "Mathematical debt — retire by construction".
- :103 `| stones_theorem_bijection_nontrivial_axiom | 43 | Layer 1 |` unannotated.
- :101 and :106 are annotated in place ("deleted 2026-09-07 (s902) as kernel-refuted ... | 46 (at s887)", "deleted 2026-09-07 ... repaired s904 ... | 30 (at s887)").
- Convention is a maintained practice, not an accident: commit cc8e3f2aa "docs: AXIOM-LEDGER no longer lists the deleted adjointFieldMap_exists_axiom as live".
- docs/AXIOM-LEDGER.md untouched by b17079352 (`git show --stat` — the "ledger now 54 entries" hit is MathLibDebt.lean's mathlibDebtItems); no working-tree diff; no staged fix under META/s913-integrate/.

## R08-3 [info] Not covered by any detector (REASONED)
- `scripts/detect-refuted-called-debt.py` does scan docs/*.md but keys off `.refuted-axioms.json` (`axioms[]` + `retired[]`); the Stone axiom was retired BY PROOF, is in neither list, so the row cannot be flagged. No other script references AXIOM-LEDGER except axiom-closure-census.py (not a prose scanner).

## R08-4 [low] Suggested fix mis-locates the theorem (REASONED — read)
- `section StonePortB` = StonesTheorem.lean:2922-3681. The theorem `stones_theorem_bijection_nontrivial_axiom` is at :3723, AFTER `end StonePortB` (:3681), in the top-level `PhysProof` namespace; its proof is `⟨stonesEquivB, ...⟩` where `stonesEquivB` IS in StonePortB. The fix's parenthetical "(StonesTheorem.lean section StonePortB)" should read "StonesTheorem.lean:3723, via `stonesEquivB` of section `StonePortB`" (the charter's :125-130 wording attributes the retirement to the section's units, which is accurate; the theorem itself sits just below the section).

## R08-5 [info] Scope context: the table has another unannotated stale row (pre-s913)
- :102 `tendsto_product_tfc_axiom | 46 | Layer 1` — no declaration in the tree; MathLibDebt.lean:1065-1068: "entry REMOVED s905 (road-001 step B): the private axiom (SpectralTheorem.lean, session 239) was DELETED". Not an s913 regression; the "convention" is applied inconsistently, which does not rescue the Stone row but means the corrected fix should not imply the table is otherwise current. `su_n_simply_connected_axiom` IS live (`private axiom`, MatrixLieGroup.lean:1245) — an earlier loose grep of mine missed the modifier.

## Verdict: NOT refuted. Severity medium stands (stale docs prose; :88 is present-tense false). Fix text corrected for location (R08-4).
