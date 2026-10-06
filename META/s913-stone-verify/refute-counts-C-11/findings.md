# refute-counts-C-11 findings (refuter of counts-lens C-11)

## R-01 [REASONED, reproduced] git grep evidence reproduces
`git grep -n stones_theorem_bijection_nontrivial_axiom -- . ':!META' ':!JOURNAL' ':!PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'`
hits every location C-11 cites: Papers/modules/PhysProof_Axioms_MathLibDebt.html:156, .papers-db:916,
Papers/yang-mills/index.html:899 and :1187, Papers/yang-mills/predrafting/03-axiom-use-counts.md:109,
Papers/riemann/index.html:461/675/872, Papers/riemann/predrafting/02-module-paths.md:61/239/278.
Module page :156 reads verbatim "The axiom <code>stones_theorem_bijection_nontrivial_axiom</code> encodes ...
<em>Retirement plan:</em> extend ... by roughly 250 line[s]" inside a `thm-open-problem` div. Live-axiom framing confirmed.

## R-02 [REASONED] C-11 mis-states which page 3edb8ba2b updated
`git show --stat 3edb8ba2b` touched `.papers-db` and `Papers/modules/PhysProof_Targets_ItFromBitBridge.html` only.
It did NOT touch `Papers/modules/PhysProof_Axioms_MathLibDebt.html`. C-11's phrase "the same page was updated
for vanishes_off_spectrum in 3edb8ba2b but not for Stone" is wrong about the page: a sibling module page was
updated. The MathLibDebt module page has zero mentions of vanishes_off_spectrum (grep). Substance of C-11
(MathLibDebt page still presents Stone as live) unaffected; the claim wording is inaccurate.

## R-03 [REASONED] 75135d1ac convention is real and is what C-11's fix cites
75135d1ac = bootstrap paper V0.2: bracketed version annotations at every site, dateline bump (original date kept),
new "Version history" section, LaTeX drafts annotated, dashboard bundle regenerated via
`node scripts/bundle-bootstrap-paper.js` (manual step). C-11's "annotate (not rewrite)" fix correctly names the convention
but omits the dashboard-bundle regeneration step that the convention includes.
