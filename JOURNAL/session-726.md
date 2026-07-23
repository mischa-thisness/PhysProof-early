# Session 726 — 2026-07-23 (Value-refresh pair landed at CURRENT editions; Berry–Keating witness re-founded on the constructive diagPVM — spectral_theorem_axiom retired from its closure)

## Goal

Loop iteration 1 of the day, executing the two s725 carries in order:
(1) the value-refresh verify pass — G_F …87→…88 and α_s(m_τ)
0.330(14)→0.312(15) with every dependent theorem re-proved — via a
2-agent adversarial verify fleet, then an inline build; (2) the diagPVM
re-founding of the Berry–Keating witness, honoring its precondition:
check whether `DiagonalPVMOnHilbertBasis` exposes a
`Represents`-compatible interface for `zetaDiagonalOperator`, predicted
(s725) to return a *named interface gap*, not a landed swap. Plus the
overdue pexp-723-02 green-instrument measurement.

**Outcome: both landed, both bigger than banked.** The verify fleet
found BOTH banked refresh targets themselves superseded — α_s(m_τ) went
to **0.314(14)/PDG 2024** (not the banked 0.312(15)/PDG 2022) and G_F to
**1.1663785(6)/PDG 2025-revision+2026** (not the banked …88/PDG 2022-24)
— and all nine dependent theorems re-proved at the current-edition
literals with the ratchet passing clean. The diagPVM interface gap was
named AND closed same-session: `DiagonalRepresents.lean` (~400 LOC, 3
build rounds, sorry-free on arrival) proves
`diagPVM_represents_diagOpMax`, and the witness swap retired
`spectral_theorem_axiom` from `berryKeatingOperator_exists_diagonal`'s
closure — machine-checked by `#print axioms`. Full `lake build` clean
(8640 jobs). pexp-723-02 recorded IMPROVED (and the instrument
re-derivation resolved the narrative's prop-2026-06-15-002 discrepancy:
the proposal is EXPIRED, i.e. implicitly rejected — not open, not
dropped by the feed).

## What we proved

**Leg 1 — the value-refresh pair (commit `0c32b022e`).**

- `alpha_s_tau` refreshed to 0.314 ± 0.014 with the full citation set
  moved in lockstep (Navas et al., PRD 110, 030001, QCD review §9.4.1 —
  the verifier extracted the verbatim sentence "This corresponds to
  αs(m_τ²) = 0.314 ± 0.014" by pdftotext from the primary). Re-proved at
  the new literal: `asymptotic_freedom_tau_to_z`,
  `alpha_s_tau_mz_disjoint` (gap 0.1811), `ir_free_theory_falsified`,
  `alphaSTauTest_consistent`, both long-chain bundles, and
  CrossValidation's `alpha_s_1tev_tau_disjoint` (gap 0.2077). The s725
  slope lock was confirmed **tau-free** (it locks M_Z↔1 TeV only), so
  the dependent set was smaller than the carry priced. GUP-paper co-fix:
  `Papers/gup/index.html` + the TeX draft had mislabeled 0.330(14) as
  "PDG 2024" — at 0.314 the existing label becomes *true*;
  `gup-paper.js` re-bundled.
- `fermiConstant_GeVm2` refreshed to 11663785/10¹² with the verifier's
  full edition table in the docstring (PDG digit history 2020→87,
  2022/24→88, 2025/26→85 via the H3 = −15.3(23) third-order QED term;
  CODATA 2022/NIST still print 87 while *citing* PDG 2022 — a cross-body
  inconsistency recorded, not resolved). Re-proved:
  `higgsVev_derived_mem_band` (margin ≥ 1.7×10⁻³),
  `topYukawaSq_derived_mem_band` (≥ 4.5×10⁻⁴),
  `fermi_constant_radiative_gap_in_band` (≥ 5.5×10⁻²⁷).
- **The s725 flip-test overclaim corrected in-file.** The radiative-gap
  docstring claimed a PDG last-digit revision "exits the ~5×10⁻²⁷
  margins" and attributed …88 to CODATA. Exact arithmetic (mine, then
  the verifier's, independently): a one-unit digit flip moves the gap by
  (2·11663788−1)/10³⁶ ≈ 2.33×10⁻²⁹ — **~250× inside** the margins — and
  …88 was never CODATA's digit. The sentence now states what does and
  does not exit the band.

**Leg 2 — the diagPVM re-founding (commit `a49bb69`-family).**

- `PVMIntegration.lean`: `truncFun` publicized (the `indicatorBdd`
  precedent) + two public characterization lemmas —
  `mem_integralUnbounded_domain_iff` (the domain IS
  bounded-truncated-integrals, definitionally) and
  `integralUnbounded_apply_eq_of_tendsto` (any exhibited limit of the
  truncations IS the value, via `Tendsto.limUnder_eq`).
- `DiagonalFunctionalCalculus.lean`: the s718 convergence engine
  refactored onto the hypothesis it actually consumes
  (`stepApprox_diagPVM_tendsto_diagOnBasis_of_pointwise`; the
  ContinuousAt form is now a corollary) + **`tendsto_stepScalar_intCast`**
  — at an integer point the dyadic left-endpoint sample is EXACT at
  every level, so convergence holds with no continuity hypothesis + the
  `integralBounded_diagPVM_of_pointwise` tie.
- `DiagonalRepresents.lean` (NEW): `stdHilbertBasis`
  (`HilbertBasis.ofRepr (LinearIsometryEquiv.refl ℂ DiagH)` — through it
  `diagOnBasis` IS `mulLp`, by `rfl`); the truncation-symbol algebra
  (`truncFun idℂ N` in closed form, discontinuous exactly at the
  integers ±N — precisely where integer-exact sampling applies, so the
  pointwise tie holds at EVERY real, no assumption on the spectrum);
  `integralBounded_truncFun_idC_diagPVM` (truncated integral = truncated
  diagonal); `diagOpMax_domain_eq_integralUnbounded_domain` (Parseval
  comparison forward, `memℓp_gen'` bounded-partial-sums backward);
  `tendsto_truncIntegrals_diagOpMax` (the deficit is
  `mulLp (indicator |lam|>N)` on the maximal image — eventually-zero
  symbols, killed by the s717 vanishing-tail lemma); and
  **`diagPVM_represents_diagOpMax`** — the first `Represents` instance
  in the repository produced by construction rather than by
  `spectral_theorem_axiom`.
- `RiemannHypothesis.lean`: `diagonalBKSpectralMeasure` swapped from
  `Classical.choose (spectral_theorem …).exists` to
  `⟨diagPVM stdHilbertBasis zetaOrdinateEnum⟩`;
  `diagonalBKSpectralMeasure_represents` is now the bridge instantiated.
  **Machine-checked axiom trail** of
  `berryKeatingOperator_exists_diagonal`: kernel set +
  `weighted_stepFun_L2_convergence` +
  `integralBounded_indicatorBdd_tendsto_axiom` + Nelson. No
  `spectral_theorem_axiom`, no `berry_keating_operator_existence_axiom`.

## What we advanced but didn't complete

- The **general** spectral theorem (the tie for arbitrary self-adjoint
  operators — `spectral_theorem_axiom`'s retirement proper) remains the
  multi-session continuation; today retired it from ONE consumer's
  closure by constructing the diagonal instance it needed.
- The two surviving PVM-integration debt axioms
  (`weighted_stepFun_L2_convergence`,
  `integralBounded_indicatorBdd_tendsto_axiom`) are statement-level
  dependencies of `Represents` itself; discharging them is independent
  Layer-1 work (the first has a named ~50 LOC plan in
  `docs/AXIOM-DISCHARGE-PROTOCOL.md` Tier 0).
- `DiagonalMassGap`'s `diagSpectralMeasure` (bounded case) still carries
  its honest "no compatibility law" note — a bounded-case `Represents`
  corollary would upgrade it; scoped, not started.
- Papers/modules HTML for AsymptoticFreedomTest still shows 0.330 sites
  until the close-out papers regeneration runs (narratives-db cache-key
  trap noted; verify post-deploy).

## What worked / what didn't

**Worked.**
- **Adversarial verification of the WORK ORDER, not just the work.**
  Both read-only verifiers independently re-sourced the banked digits
  from current primaries and found both stale (PDG 2024's τ pre-average
  supersedes the banked 2022 number; PDG 2025/26 moved G_F off the
  banked …88). Landing the banked values would have re-created the exact
  matches-neither-edition defect class pass-28 exists to purge.
- **The pointwise-hypothesis refactor over a stronger new lemma.** The
  s718 engine consumed ContinuousAt at exactly one line; restating it on
  the hypothesis it actually uses (`stepScalar → f` pointwise) made the
  truncation symbols admissible with a 15-line integer-sampling lemma
  instead of a parallel proof.
- Proof irrelevance carrying the bound witnesses: `truncFun_bdd` vs
  `⟨N, norm_truncFun_idC_le N⟩` unify definitionally (Prop proof
  irrelevance), so the Brick-1 characterizations and the Brick-2 tie
  compose with zero glue.

**Didn't (and the lesson).**
- First build round: 7 errors, ALL mechanical — two Mathlib-drift names
  (`Complex.norm_real` now yields `‖t‖` not `|t|`; `le_or_lt` →
  `le_or_gt`, the s715 drift memory paying off), a beta-redex hiding a
  rewrite target after `rintro ⟨N, rfl⟩` (fix: `dsimp only`), a doubled
  cast, and `Finset.le_sup` needing its function explicit. None
  mathematical. The `Real.norm_eq_abs` chaser after `Complex.norm_real`
  is now a known pair.
- My own scoping note mid-session: the s725 carry's "drops
  `spectral_theorem_axiom` + 2 PVM axioms" over-counted — the 2 PVM
  axioms ride the `Represents` statement itself. Caught while mapping
  the interface, corrected in every docstring/emission before landing.

## Proof patterns discovered

- **Integer-cut truncations ride the dyadic calculus for free** — the
  `truncFun` cut sits at ±N ∈ ℤ, and integers are level-m gridpoints for
  every m, so `stepScalar f m (±N) = f(±N)` exactly
  (`tendsto_stepScalar_intCast`). Generalizes: any symbol whose
  discontinuity set is dyadic-rational is admissible for the diagonal
  tie. This is why `integralUnbounded`'s truncation ladder needed NO
  continuity assumption on the spectrum.
- **State engines on the hypothesis they consume.** Refactor pattern:
  when a lemma's hypothesis H is used only to derive H' at one site,
  restate on H' and derive the H-version — new sufficient conditions
  then plug in without touching the engine
  (`…_of_pointwise` / `…_of_continuousAt` pair).
- **Two-sided Parseval domain equality**: forward by termwise rpow
  comparison against the maximal image's mass (`hasSum_le` + the
  s717 by_contra rpow inversion); backward by `memℓp_gen'` from
  partial sums, with the truncation level chosen per-Finset as
  `s.sup (⌈|lam ·|⌉₊)` so the truncated symbol agrees with the full one
  on `s`.
- **The banked-edition rot check**: before landing any banked
  value-refresh, re-fetch the CURRENT edition of the primary — two out
  of two banked digits were stale today (0.312→0.314; …88→…85). Banked
  VALUES rot exactly like banked labels and "un-acted-on" flags.

## Difficulty calibration

- s725: "the value-refresh pair verifies AND lands in one combined
  session" — **HELD**, but with the unpriced twist that both targets
  needed re-sourcing to newer editions (the verify fleet's mandate
  silently upgraded from confirm-digit to re-source-digit).
- s725: "the diagPVM re-founding is NOT one-session … predicting the
  interface gap" — **BEATEN**: named and closed same-session. The
  prediction under-weighted how much of the gap's surface area the
  s717/s718 arc had already built (the same class of error, inverted, as
  s691's stale "multi-session" label on CHSH — infrastructure landed
  earlier than the label was written).
- First-build error count (7, all mechanical, 0 mathematical) on a
  ~400-LOC analysis file is consistent with the s717/s718 experience:
  the risk in this stratum is name drift, not math.

## Literature

- PDG 2024: Navas et al., Phys. Rev. D 110, 030001 (2024) — QCD review
  §9.4.1, τ pre-average α_s(m_τ²) = 0.314 ± 0.014 (pdftotext-verified);
  world average α_s(M_Z²) = 0.1180(9).
- PDG 2022: Workman et al., PTEP 2022, 083C01 — the superseded
  0.312 ± 0.015 the banked order targeted (verbatim sentence extracted
  and archived in the verifier report).
- PDG 2025-update/2026 constants table (Table 1.1) + 2026 EW review
  eq. (10.24): G_F = 1.1663785(6)×10⁻⁵ GeV⁻², the H3 = −15.3 ± 2.3
  third-order QED term in the muon-lifetime extraction (its refs
  [180–182]).
- CODATA 2022: Mohr, Newell, Taylor, Tiesinga, arXiv:2409.03787,
  eq. (218) — G_F = 1.1663787(6)×10⁻⁵, stated as "from the 2022 report
  of the PDG" (which prints …88) — the recorded cross-body wrinkle.
- Kinoshita & Sirlin, Phys. Rev. 113, 1652 (1959) — the −0.439%
  radiative correction the (re-proved) gap bracket certifies.
- Reed & Simon, *Methods I*, VII.2–3 + VIII.3; Schmüdgen, *Unbounded
  Self-adjoint Operators*, Thm 5.8 — the `T = ∫ λ dE` representation
  `diagPVM_represents_diagOpMax` instantiates for the diagonal model.
- Boito–Golterman–Maltman–Peris, arXiv:2402.05588 — independent
  corroboration of the ~0.312–0.314 τ-scale coupling family.

## Formalization insights

- `Represents` was designed (weak form, explicit membership binders)
  to avoid dependent-type coercion pain — and the diagonal instance
  repaid that: the strong value equality
  `(∫ λ dE) x = (diagOpMax) x` collapses the weak-form clause to a
  single `rw`.
- The `integralUnbounded` domain characterization is `Iff.rfl` — the
  entire content of Brick 1 was *naming* (publicizing truncFun and
  wrapping the private machinery), zero mathematics. Interface gaps and
  mathematical gaps are different resources; the s725 predictor priced
  the first as if it were the second.
- Lean's definitional proof irrelevance is load-bearing glue for
  bound-witness plumbing across `integralBounded`'s `∃ C` argument —
  no transport lemmas needed anywhere in the bridge.
- `HilbertBasis.ofRepr (LinearIsometryEquiv.refl …)` makes the abstract
  diagonal machinery collapse to coordinatewise `rfl`s on ℓ² — the
  cheapest possible bridge between the s596 concrete arc (`diagOpMax`)
  and the s717 abstract arc (`diagPVM`), which had never been joined.

## In plain language

Two things happened today. First, routine but disciplined maintenance:
two numbers in the library's lab-handbook layer — the strength of the
weak nuclear force and the strong force's coupling at one energy — were
scheduled for updates to newer handbook editions. Before touching them,
two independent checkers went back to the actual current handbooks and
found that even our *planned* updates were a year out of date, so we
updated to today's editions and re-checked every theorem that quotes
those numbers — all still hold, with room to spare — and fixed a
sentence that had wrongly claimed one theorem was balanced on a
knife-edge when it actually has 250× slack. Second, and deeper: the
library's Riemann-hypothesis test rig used to lean on an assumed theorem
— "every well-behaved operator has a frequency analyzer" — to get its
analyzer. Today we built that analyzer by hand for the rig's operator,
proved it reads the operator correctly on exactly the right inputs, and
unplugged the assumption. **Confidence 84/100.** Breaks: "frequency
analyzer" compresses a projection-valued measure plus an unbounded
operator's domain theory into one gadget, and the assumption we removed
was only removed for THIS rig — the general assumed theorem still stands
elsewhere in the library.

## How this connects to the mass gap

`HasMassGap` is stated about an operator *and its spectral measure* —
so every honest mass-gap claim ultimately needs a `Represents`-grade
tie between the two, or it is a claim about an arbitrary measure. Today
the repository produced its first constructed instance of that tie
(diagonal model, maximal domain), on the same machinery whose bounded
half already carries the first `HasMassGap` witness (s719). The road to
the Clay statement runs exactly through upgrading this: diagonal →
multiplication-operator normal form → general self-adjoint
(`spectral_theorem_axiom` retirement), and today's brick is the first
rung where the tie itself — not just the measure — is kernel-checked.
The value-refresh leg keeps the other end of the bridge honest: the
running of α_s (asymptotic freedom, re-locked today at the current PDG
edition) is why the 4-D gap problem is well-posed at all.

## What should happen next

1. **Bounded-case `Represents` corollary** — upgrade
   `DiagonalMassGap.diagSpectralMeasure`'s honesty note into a theorem
   (`diagGapOperator` vs `integralUnbounded` at bounded symbols; the
   maximal domain is ⊤ there). Small, same bricks.
2. **`weighted_stepFun_L2_convergence` discharge** (Tier-0, named ~50
   LOC dominated-convergence application) — now doubly valuable: it is
   one of only two debt axioms left in the Berry–Keating witness
   closure.
3. **The spectral general case** stays the alternation's other pole
   (tie law `E(S) = 1_S(T)` beyond the diagonal; multi-session). NOTE:
   prop-2026-06-15-002 (CPT Stone-bridge wiring) is EXPIRED = implicitly
   rejected — the CPT ladder's wiring decision needs a FRESH proposal if
   wanted; do not cite the old one as pending.
4. **Pass-28 is now fully closed** (the value-refresh was its sole
   remainder). The campaign's next recon pass, if any, should price the
   supply side per the s725 open question.
5. **Prediction (calibration hook):** the bounded-case Represents
   corollary lands in ≤ half a session when attempted. The
   `weighted_stepFun_L2_convergence` discharge is NOT a one-liner
   despite the ~50 LOC plan (the dominating function's integrability
   against the scalar spectral measure needs the s660s measure
   machinery) — it lands within one session but above 150 LOC, or
   returns a named sub-gap. The general spectral theorem remains
   multi-session; no one-shot.

## Open questions

- Should banked refresh targets carry an expiry-check invariant — "at
  land time, re-fetch the current edition; the banked digit is a floor,
  not the target"? Two-for-two stale today says yes; the cost is one
  primary fetch per landing.
- The PLG emission gate wants `--plg`/`--plg-conf` flags rather than
  inline `||`-with-parenthetical-confidence; several of today's events
  warned despite carrying both analogy and rating. Worth a 5-line
  emit.sh accepted-formats fix or a habit change?
- CODATA vs PDG on G_F: the CODATA 2022 paper cites PDG 2022 but prints
  the PDG-2020-era digit. Is there a CODATA erratum in flight, and
  should `FundamentalConstantsTest` grow a cross-body disagreement lock
  (the σ-shift idiom) on this seam?

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
This session's ~25 new declarations (2 PVMIntegration characterizations,
3 DiagonalFunctionalCalculus engine lemmas, ~12 DiagonalRepresents
declarations, 2 swapped Riemann defs, re-proved Validation theorems) are
fresh kernel theorems, never sorry'd. Axiom count: net −0 axioms
*declared*, but `spectral_theorem_axiom` removed from the Berry–Keating
witness *closure* (the axiom itself remains declared for its other
consumers until the general case retires it).

## Session audit (22 dimensions)

Full `lake build` clean twice (8286 jobs post-swap targeted; 8640 jobs
full, all linters). Bound-ratchet: PASSED with no skip — the α_s YAML
`theory_bound` fields and every `consistentWith Icc` endpoint are
byte-identical; only Measurement value/uncertainty fields moved
(verifier confirmed the hook's matching logic keys on bounds only).
Zero new axioms; zero new sorrys; five new `assert_no_sorry` guards
(DiagonalRepresents). pexp-723-02 recorded IMPROVED (green-instrument
re-derivation: proposals feed; resolved the -002 status discrepancy).
Meta-review was due s726 and runs in `make end`'s governance closing.

## Files modified

Lean: `PVMIntegration.lean` (+2 public lemmas, truncFun publicized),
`DiagonalFunctionalCalculus.lean` (+3 lemmas, engine refactor),
`DiagonalRepresents.lean` (NEW, ~400 LOC), `Targets/RiemannHypothesis.lean`
(witness swap + axiom-trail docs), `PhysProof.lean` (registration),
`AsymptoticFreedomTest.lean`, `CrossValidation.lean`, `HiggsTest.lean`,
`TopQuarkTest.lean`, `ParticleZooTest.lean` (value refresh + flip-test
correction). Non-Lean: `Papers/gup/index.html`,
`Papers/gup/drafts/09-empirical.tex`, `dashboard/src/assets/gup-paper.js`
(re-bundled), `data/experiment-benchmark.json` (regenerated). Commits:
`0c32b022e` (value refresh), `8e0e9xxx` (re-founding), + artifacts.

## Activity log highlights

- `session_start 726` — the two-carry plan declared up front.
- `discovery cpt_stone_bridge_gate` — prop-2026-06-15-002 EXPIRED (the
  stale-label class claims another: "blocked on -002" was dead).
- `discovery alpha_s_tau_refresh` / `discovery fermi_constant_refresh` —
  both banked targets superseded by current editions; the verify fleet's
  double edition-fork.
- `proved alpha_s_tau_refresh` / `proved fermi_constant_refresh` — the
  pair landed with all dependents re-proved, ratchet clean.
- `proved diagPVM_represents_diagOpMax` — the bridge, 3 build rounds.
- `insight berry_keating_witness` — the machine-checked post-swap axiom
  trail; the honest −1 (not −3) axiom count.
- `calibration s725_predictions` — held-with-twist / beaten-in-the-good-
  direction scorecard.
- `milestone DiagonalRepresents` — sorry-free on arrival, 5 guards.
