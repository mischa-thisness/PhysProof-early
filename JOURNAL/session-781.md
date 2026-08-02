# Session 781 — The arch closes: one operator, one catalog, kernel-checked

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean twice (8,668 full, before and after pins/guards) · **Open sorrys:** 9 → 8 (`spectral_uniqueBW` CLOSED) · **Done:** 684 · **Permanent:** 26

## Goal

R5 — the agreement argument — via the fourth fresh-context worktree shift,
after a recon that declined the shortcut and cheapened the classical leg.

**Outcome: STAGE 4 IS CLOSED.** `spectral_uniqueBW` proved (sorry
replaced, statement unchanged) and `spectral_theoremB : ∃! E,
RepresentsBW T hsa E` — the exists-unique spectral theorem at the
sign-reading Borel grade — packaged in the same motion. Full ladder, no
fallback taken, +1,016 LOC, kernel closure exactly
`{propext, Classical.choice, Quot.sound}` on both.

## What we proved

- **`spectral_uniqueBW`** — any two Borel PVMs representing the same
  unbounded self-adjoint operator at weak-operator grade are equal. The
  chain: resolvent lower bound (`‖(T−z)x‖² = ‖(T−Re z)x‖² + Im²z·‖x‖²`,
  cross term killed by symmetry-realness) → **dense range at every
  nonreal `z`** (the annihilator argument; `ker(T−z̄) = 0` — no
  surjectivity machinery, the recon's key cheapening) → resolvent
  agreement (`Continuous.ext_on` over the dense range, the R4
  left-inverse at both witnesses) → the DCT sampled-sum bridge → **the
  in-house Poisson engine**: imaginary parts of resolvent integrals are
  Poisson-kernel integrals; integrating the parameter gives arctan
  differences (FTC + `intervalIntegral_integral_swap` Fubini); the
  `y ↓ 0` limit (5-case pointwise analysis, DCT with bound π) recovers
  interval masses — with the feared boundary bookkeeping dissolved by a
  symmetric shrink (`Ioo(a−1/(n+1), b+1/(n+1)) ↓ Icc a b`: the *moving*
  endpoint atoms vanish because disjoint singleton masses of a finite
  measure are summable) — → **`Measure.ext_of_Icc`** (the drawer's key
  stone, found by the C0 recon at Mathlib `BorelSpace/Order.lean:570`) →
  measure equality at every state → diagonal-direct band assembly
  (`ext_of_diag_inner` per band; **polarization was never needed**) →
  `BorelPVM.ext` (written this shift).
- **`spectral_theoremB`** — the Stage-5 front theorem, free once
  uniqueness landed: existence (`representsBW_lift`, s775) + uniqueness.
  The honest successor of the private `spectral_theorem_axiom`, whose
  all-sets statement the s733 recon showed unprovable in ZFC.
- **Probe of record:** `BorelPVM.dirac 1 = spectralBorelPVMUnbounded idOp`
  **by uniqueness** — the s774 counterexample's positive twin. The pair
  that refuted the old grade now witnesses the new one.

## What we advanced but didn't complete

- Stage-5 endgame extras: the deletion-vs-banner decision for the four
  superseded private axioms/wrappers is **prop-2026-08-02-004** (filed,
  Mischa's). Audit §13 pins landed with the proofs.
- The consumer road (Stone bridge → `cpt_preserves_mass_gap`) is the next
  program; this bank closes with §13.

## What worked / what didn't

- **Declining the shortcut was the session's first proof.** Statement-first
  (seven-for-seven now) showed the bonus tie carries first-moment data
  only — precisely what both witnesses already share. Ten minutes of
  elaboration against the two sessions the false shortcut would have cost.
- **The recon's cheapening beat the bank's own route:** no
  `resolventAtI`-surjectivity dependency; the lower bound + annihilator
  gives density at every `z` in four design lines.
- **The C0 drawer recon collapsed the hardest step:** `Measure.ext_of_Icc`
  existed; the Stone–Weierstrass leg the bank priced was never needed.
  The first surviving risk term (s776) thus half-dissolved too.
- **Four shifts, four PASSes, zero walls reaching the ladder,** three
  agent improvements over my own routes across the arc. Purpose-carrying
  specifications license safe deviation — now a banked sentence.

## Proof patterns discovered

- **Symmetric shrink beats atom bookkeeping:** to recover `Icc a b` from
  open-interval data, shrink from outside with MOVING endpoints — the
  atoms at the moving endpoints are disjoint singletons of a finite
  measure, hence summable, hence vanishing. No countable-atom set, no
  continuity-point selection.
- **Density from the lower bound, not surjectivity:** for symmetric-real
  reasons, `ran(T−z)ᗮ = ker(T−z̄) = 0` — left-inverse agreement on a
  dense set + a uniform bound is full operator agreement.
- **When measure equality holds at ALL states, skip polarization:** the
  diagonal at each band already feeds projection extensionality.

## Difficulty calibration

- R5: predicted MEDIUM-HARD 300–500 LOC with the measure-uniqueness tail
  as the unknown; actual 1,016 LOC, zero walls, one shift. Same shape,
  fourth time: the naming layers (the six-lemma Poisson engine) were the
  size; the priced risk (SW) was never on the road. Stage-4 total vs the
  bank's pre-registered price: past both columns, fourth consecutive
  stage — recorded in bank §13 with the full pricing-test answer.

## Literature

- Reed & Simon Vol. I, Thm VIII.6 — the statement this session finished
  formalizing at Borel grade.
- Schmüdgen, GTM 265, Thm 5.8 + §5.2 — the uniqueness discipline.
- The Poisson/Stieltjes inversion is classical (Stieltjes 1894; the
  arctan form is the standard textbook route to inversion) — built
  in-house per the charter; Mathlib supplied `Measure.ext_of_Icc`,
  `intervalIntegral_integral_swap`, and the DCT.

## Formalization insights

- **A `Dense.eq_of_inner_left`-style pin turns Riesz-witness fights into
  one-liners** — the adjoint-domain membership was built directly from
  its defining property, never touching `choose`.
- **`Measure.ext_of_Icc` is the finite-measure uniqueness workhorse on ℝ**
  — cheaper than any density-of-functions route when interval data is
  available; remember it before pricing an SW leg.
- **The `.im`-projection of a complex integral against an instance-heavy
  measure resists `rw`** — go through `integral_im` early and stay real.

## In plain language

The arch closed tonight. For a week the project has been building, stone
by checked stone, toward one sentence: every machine of this kind owns
exactly one catalog of measurement outcomes. The last stone was showing
two catalogs that both pass every test must be the same catalog — and the
proof walks every tilt of the sun: tilt the light (the complex parameter),
watch each catalog's shadow (the resolvent), verify the shadows agree at
every angle, then invert the shadows back into the catalog pages (the
Poisson integral, an 1894 idea living happily inside a 2026 kernel). The
week's full story compresses into one detail: the two mirror catalogs
that broke the OLD checklist in session 774 are now the closing exhibit
of the NEW one — the fake pair that exposed the flaw became, for the true
grade, a checked example of the uniqueness that repairs it.

Analogy confidence: 87/100

Shadows-at-all-angles for the resolvent family and inversion for
Stieltjes/Poisson are faithful; "every tilt" is literally every nonreal
`z`. The picture omits the density subtlety (the shadows are compared on
a dense set of states and extended by continuity) and understates that
one Mathlib lemma — interval agreement suffices — carried the final step.

## How this connects to the mass gap

`spectral_theoremB` is the object the Stone road consumes
(`spectralGenerator_extends`, `stones_theorem_forward`) toward
`cpt_preserves_mass_gap`. The spectral leg of the Yang-Mills road — the
15-layer charter's operator-theory spine — is, as of tonight, complete at
the grade where the textbook theorem is true, on nothing but the three
classical logical axioms. What was an axiom for four months is a theorem
with a uniqueness clause.

## What should happen next

1. **782: the post-arc recon** — the briefing re-ranks with the spine
   complete. Candidates: the Stone-bridge consumer road (restating
   `spectralGenerator_extends`/`stones_theorem_forward` against
   `spectral_theoremB`), the Stage-5 pin extras, or the walls rotation.
   Fresh landscape; statement-first as always.
2. **Mischa's queue, now four proposals** (the 08-02 lifecycle trio +
   the Stage-5 deletion decision) + the standing cluster + the keyring
   one-liner (deploys still fail soft; everything ships when it lands).
3. A **Stage-4-complete review moment** for the meta-record: the arc
   s774–s781 is the strongest delegation-economy evidence the project
   has produced.

### Previous predictions

s780 predicted R5 MEDIUM-if-shortcut / MEDIUM-HARD-classical with "the
binding constraint will be a naming layer nobody priced" — exactly right,
including the self-reference.

### Predictions for next session

- Post-arc recon: LIGHT (mostly reading + one statement restated); if the
  Stone-bridge consumers restate cleanly, the first consumer brick is
  EASY-MEDIUM (~100–250 LOC). Risk: the Wightman-field decision gates
  (prop-2026-06-15-002 expired) — surface, don't swing.

## Open questions

- Should `spectral_theoremB` get a `BorelSpectralMeasure` wrapper (bank
  §4 Stage 5's original packaging sketch), or do consumers take the ∃!
  directly? Consumer-decides — answer at the first consumer restatement.

---

## Sorry status changes

`spectral_uniqueBW`: open → **done** (proved, pure kernel; success entry
logged with the full chain). Scanner: 8 open, 684 done. The R-road's
tracked names are all closed; the remaining 8 open are the pre-arc pool.

## Session audit (23 dimensions)

- **Build:** 8,668 green before and after the pins/guards commit; all new
  audit §13 pins pass; guards regenerated post-close.
- **Honesty:** the sorry was closed by proving the original statement;
  the superseded axioms remain (deletion is Mischa's, proposal filed);
  the shortcut's rejection is documented as a result, not hidden; the
  bank's pricing failure is recorded in its own §13 in the bank's words.
- **Parallelism:** fourth worktree shift, same discipline; five worktree
  commits preserved in the report; integration by copy.
- **Emissions:** strategy + proved + milestone with PLG; heartbeats
  503–504 bracket the close.

## Files modified

- `SpectralUniqueness.lean` — §part 5/6 + the closed theorem + Stage 5 (+~780)
- `BoundedBorelIntegration.lean` — §R5-support (+~230)
- `SpectralGeneralCaseAudit.lean` — s781 pins · `META/…bank…` — §13 close-out
- `.proposals.json` — prop-2026-08-02-004 · guards · journal + SVG pair

## Activity log highlights

- [08:2x] strategy **spectral_uniqueBW**: the last stone — shortcut declined, leg cheapened
- [09:5x] proved **spectral_theoremB**: STAGE 4 CLOSED, pure kernel
- [09:5x] milestone **spectral_general_case_program**: the spine is complete
