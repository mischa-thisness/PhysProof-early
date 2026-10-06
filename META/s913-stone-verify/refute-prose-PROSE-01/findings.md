# refute-prose-PROSE-01 findings

## RP1-F1 [KERNEL-CHECKED] Reproduced: header stale, theorem pure kernel
- StonesTheorem.lean:11 (diffRationale) reads "...stones_theorem_unconditional closed s250 via case-split + the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom."  Verbatim, confirmed.
- StonesTheorem.lean:162-167 reads "...stones_theorem_unconditional is closed (session 250) via a case-split against the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom, an axiom-discharged result, not a sorry."  Verbatim, confirmed.
- `git diff 4ca183f9f b17079352 -- StonesTheorem.lean`: first hunk is @@ -173 (the import); lines 1-172 UNTOUCHED by the landing. Confirmed.
- Probe lensRP1_01_pure_kernel.lean rc=0, no sorry: 
  'PhysProof.stones_theorem_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.stones_theorem_bijection_nontrivial_axiom' depends on axioms: [propext, Classical.choice, Quot.sound]
  #check: stones_theorem_bijection_nontrivial_axiom : ∀ ... (_hH : ¬Subsingleton H), StonesBijectionNontrivialProperty H _hH  (a theorem; decl at :3723)
- Fix-cited roles exist: BorelPVM.stoneGroupB (:3131), BorelPVM.generator_stoneGroupB (:3397, = unbOperatorB idℂ), StronglyContUnitaryGroup.eq_of_generator_eq (:3559), stonesEquivB (:3650), section StonePortB (:2922).
- The theorem-level docstring at :2833-2836 WAS updated by the landing ("a Mathlib-debt axiom from session 250 to session 913 and a THEOREM since s913"); only the file header (:11, :162-167) was left behind.

## RP1-F2 [REASONED] Propagation: :162-167 reaches node-inspect; :11 does NOT
- scan-references.py:30,180 harvests the `/- NARRATIVE -/` block (:142-168) verbatim into `.references-db` files[...].narrative (WT :3380; HEAD :3371). push-dashboard.sh:419 ships it. client-app.js `sec_combined_prose` (:12160-12169) renders it in node-inspect (renderDetail; Makefile:1183) as the FALLBACK when `.narratives-db` has no entry — and `.narratives-db` has NO entry for StonesTheorem.lean (python check). So the stale NARRATIVE is the effective narrative shown. CONFIRMED for :162-167.
- :11 (diffRationale) is parsed by sorry-scan.sh (@dashboard block parser :41-45) into `.sorry-db` nodes[stones_thm].diffRationale (:42969). No dashboard renderer reads `diffRationale`: shell.js 0 hits; client-app.js 17 hits all inside the static legacy node array :6447-6477 (no stones_thm entry there); tests/node-inspect-regression.js 0 hits. Only readers: scripts/mathlib-gaps.py:134 (regex for "no Mathlib"/"Mathlib lacks" — does not match "Mathlib-debt axiom") and scripts/statement-audit-scaffold.py. The finding's "harvested into ... node-inspect" is OVERSTATED for :11 (data-file only, unrendered).
- Papers/modules/PhysProof_Analysis_UnboundedOperator_StonesTheorem.html: 0 hits for either stale phrase (module page clean).

## RP1-F3 [REASONED] Severity: medium, not high
- The header was TRUE until b17079352 (2026-09-29 11:33 -0600): the s903 audit U14__audit-002 (META/audit-2026-09-03) reproduced "axiom-discharged" as the honest bucket, and prop-2026-08-08-001 (expired 2026-09-09) asked whether to reclassify sorry-db to match it. s913 inverted the situation; the header is stale in the PESSIMISTIC direction (says axiom-discharged where the theorem is pure kernel).
- The repository's own instrument (scripts/narrative-audit.py:18-27) ranks a pessimistic stale status claim as UNDERCLAIM = medium; OVERCLAIM = high. No count is computed from this prose (proof_kind comes from the census), so no honest-count number is corrupted. Rubric "medium (stale ... prose)" fits.

## RP1-F4 [REASONED] The suggested fix is correct in content but mis-scoped
- Content checks: "closed s250 via case split" (NOTE :4168-4170) OK; "same statement" — `git show 4ca183f9f` :2987-2990 axiom vs live :3723-3726 theorem, binder/statement text identical OK; section StonePortB :2922 OK; stoneGroupB :3131 / generator_stoneGroupB :3397 (= unbOperatorB idℂ) / eq_of_generator_eq :3559 OK; pure kernel (probe) OK.
- Scope defect (i): "Rewrite :11 and :162-167" with one sentence would drop :162-165's still-true conditional-form description (`stones_theorem` :2805-2820 and `spectralGenerator_extends_borel` :2139 still take hypotheses). Replace only the clauses: :11 "stones_theorem_unconditional closed s250 via case-split + the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom" and :165-167 "and stones_theorem_unconditional is closed (session 250) ... an axiom-discharged result, not a sorry."
- Scope defect (ii): :11 is stale in a SECOND way the fix leaves in place — it cites three declarations that no longer exist: `spectralGenerator_extends_unconditional`, `spectralGenerator_restriction_unconditional`, `stones_theorem_forward_unconditional` (no `theorem` line in the file; s905 road-001 successors are `spectralGenerator_extends_borel_unconditional` :2181, `spectralGenerator_restriction_borel_unconditional` :2251, `stones_theorem_forward_borel_unconditional` :2292).
- Do not hand-edit `.references-db` / `.sorry-db`: both regenerate from the Lean blocks (scan-references.py, sorry-scan.sh) at the next lifecycle scan.

## RP1-INFO-1 tracked `.axiom-stratification.json` predates the landing
- "generated": 2026-09-29T17:00:04Z < landing 17:33:29Z; still lists stones_theorem_bijection_nontrivial_axiom as Level-2 "Mathlib Debt" at pre-landing line 2987 (:397) and in 2 closures. Cached census, counts-lens matter (memory: detector_reads_cached_census). Not part of PROSE-01.

## VERDICT: refuted=false; corrected severity medium; claim narrowed (node-inspect leg holds for :162-167 only); fix re-scoped to the two clauses + dead names at :11.
