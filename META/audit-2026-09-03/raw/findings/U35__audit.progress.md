# U35 — PhysProof/Geometry (small-dirs group)

## DONE
- PhysProof/Geometry/Riemannian/HodgeStar.lean (451 lines) — read IN FULL (1-160, 160-451).
  All 12 declarations statement-verified; 10 findings filed.

## Checks run
- mechanical-baseline.txt: NO entries for this file (all 10 findings are detector-missed).
- .axiom-closure-census.json: none of the 5 guarded decls appear in the 747-entry impure map;
  probe `#print axioms` confirms [propext, Classical.choice, Quot.sound] for all five.
- .sorry-db: 4 records (hodgeStar:298, hodgeStar_hodgeStar:353, hodgeStar_squared_2forms_4d:372,
  codifferential:421), all status=done proof_kind=genuine, no orphans, line numbers accurate.
  Note: 2 of the 4 are `def` records (project-wide: 171 of 557 "genuine" are defs).
- .refuted-axioms.json: no carrier in this unit. No `axiom`, no `sorry`, no `native_decide` in file.
- Probes (both compile clean): agents/U35/p1.lean (axioms + decide-check of the shuffleSign
  product identity for n=5 → true), agents/U35/p2.lean (DEGENERATE MODEL: -hodgeStar satisfies
  every theorem; `vol` binder inert by rfl).
- Mathlib pin: grep -rli 'hodge' Mathlib/ → 3 unrelated files. No Hodge star upstream.
- Peer libs (physlib / OSforGFF / gaussian-field / bochner): no 'hodge' match.

## NEXT
- none (unit complete)

## OPEN QUESTIONS
- Whether `shuffleSign n S = Equiv.Perm.sign (Set.powersetCard.permOfDisjoint h)` — I argued it
  on the inversion count (sum(S) − k(k−1)/2 = #{(s,t) : s∈S, t∈Sᶜ, t<s}) and verified the
  product identity numerically, but did not construct the Lean bridge. It is the crux of
  U35__audit-001 / -010; if it were FALSE the module's operator would be the wrong sign
  assignment entirely. Recommend the bridge be proved before the module is cited as "the Hodge
  star" anywhere.
- Curvature.lean:747 `IsAntiSelfDualBundle` unfolds to F = -F under the `id` placeholder star
  (satisfiable only at F = 0). That file belongs to the FiberBundle unit; flagged here only as
  the downstream consequence of U35__audit-002.
