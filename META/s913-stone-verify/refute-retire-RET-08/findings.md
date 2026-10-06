# findings — refute-retire-RET-08 (HEAD fa82c1040, landing b17079352)

## RET-08-R1 (info, KERNEL-CHECKED) The name is a pure-kernel theorem
- lensRET08_01_retired_kernel.lean rc=0, 0 "declaration uses 'sorry'".
  `#print` shows `theorem PhysProof.stones_theorem_bijection_nontrivial_axiom`; axioms
  [propext, Classical.choice, Quot.sound] for it and for stones_theorem_unconditional.
- So any prose calling it a live "Mathlib-debt axiom" is stale. RET-08's premise holds.

## RET-08-R2 (info, REASONED) All three cited sites reproduce verbatim
- StonesTheorem.lean:11 diffRationale: "stones_theorem_unconditional closed s250 via case-split + the
  Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom" (phrase dates from s648, df4022966).
- StonesTheorem.lean:3809-3815 (NOT 3812-3816): "Estimated LOC for full retirement (s336 estimate, in-house
  since s397): ~80 LOC … ~40 LOC". Sandwiched between the s913-updated Verdict (3800-3807) and the s913-updated
  Path β paragraph (3829-3834), so a reader already sees "and by s913 … is a theorem" 8 lines above.
- HaagKastler.lean:674-677, SpectralGapUndecidability.lean:691-693: "session-250 template … +
  `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean)". Neither file is in b17079352's stat.
- git diff 4ca183f9f b17079352 -- StonesTheorem.lean has NO hunk touching the line-11 phrase, line 167, or
  "Estimated LOC" — the landing did not update them.

## RET-08-R3 (low, REASONED) The finding is under-scoped: three further live sites say the same thing
- StonesTheorem.lean:165-167 (the file's own header docstring, before `import`): "stones_theorem_unconditional
  is closed (session 250) via a case-split against the Mathlib-debt axiom
  stones_theorem_bijection_nontrivial_axiom, an axiom-discharged result, not a sorry." Not in RET-08.
- dashboard/src/html/glossary.js:1147: "closed via a case split plus the Mathlib-debt
  stones_theorem_bijection_nontrivial_axiom (axiom-discharged, not a sorry)". Not in RET-08 (prose lens F-05, high).
- docs/AXIOM-LEDGER.md:103: "| `stones_theorem_bijection_nontrivial_axiom` | 43 | Layer 1 |" with no retirement
  annotation, while rows :101 and :106 annotate their retirements in place. Not in RET-08 (prose lens F-08, counts lens).
- The sibling lenses META/s913-stone-verify/prose/findings.md (lines 16-17, 45-48, 58-59, 84) and
  counts/findings.md (53-57) already cover every RET-08 site plus these three: RET-08 is a partial duplicate.

## RET-08-R4 (low, REASONED) The .sorry-db "mirror" is a derived artefact, not a fourth edit site
- .sorry-db `nodes[]` entry id=stones_thm is the @dashboard front-matter of StonesTheorem.lean parsed by
  scripts/sorry-scan.sh (DASHBOARD_RE, line 42). It regenerates from line 11 on the next scan; hand-editing
  .sorry-db is wrong and unnecessary. RET-08's fix text does not say to edit it, but the claim lists it as a site.

## RET-08-R5 (low, REASONED) The suggested fix's first branch for HK/SGU would rewrite history
- The two cross-references are labelled "session-250 template" and already cite
  `multivariate_UAT_relu_mlp_certified`, which has been a THEOREM since s345 (9c440e919, 2026-04-28).
  They are a dated citation of the s250 composition pattern, not a live axiom list; "repoint at a still-live
  Mathlib-debt axiom" would replace a historical exemplar with a different one. The finding's second branch
  ("note the name is now a theorem") is the right repair. The other template names (`transferMatrix_spectral_square_root_exists`,
  `borchers_wightman_hk_net`, `borchers_wightman_hk_gap_transfer`) are still `axiom` declarations.

## RET-08-R6 (info, REASONED) The line-11 site is not a published surface
- No dashboard JS reads `diffRationale` (git grep over dashboard/ + scripts/: only scripts/mathlib-gaps.py:134, whose
  regex needs "no Mathlib | not (yet) in Mathlib | Mathlib lacks | Mathlib SVD/missing" — "Mathlib-debt axiom" does not match).
- The embedded fallback node list in client-app.js has no `stones_thm` entry; the Papers module page
  Papers/modules/PhysProof_Analysis_UnboundedOperator_StonesTheorem.html and .papers-db carry 0 copies of the phrase.
- So RET-08's own three sites are header/docstring prose only → severity "low" stands. The published/doc sites that
  say the same thing (glossary.js:1147, AXIOM-LEDGER.md:103) are outside RET-08 and already filed by the prose lens
  (F-05 high, F-08 medium) and the counts lens.

## VERDICT: refuted=false, severity low (unchanged); location, scope and fix corrected
- Claim reproduces: all three sites are verbatim present at HEAD and untouched by b17079352; the name is a
  KERNEL-CHECKED pure-kernel theorem, so calling it a live Mathlib-debt axiom is stale.
- Corrections: (1) LOC paragraph is :3809-3815, not :3812-3816; (2) the same-file header docstring :165-167 is a
  fourth site the finding omits; (3) .sorry-db:42969 is a derived mirror (sorry-scan.sh @dashboard parser), not an
  edit site; (4) fix branch "repoint at a still-live Mathlib-debt axiom" would rewrite a dated s250 citation that
  already names a theorem (UAT, s345) — use the "note the name is now a theorem" branch only.
