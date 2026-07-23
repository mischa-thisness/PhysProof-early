# Session 727 — 2026-07-23 (Bounded-case Represents corollary lands first-try; the s719 honesty note closes to a theorem; the Tier-0 "~50 LOC" price tag on weighted_stepFun was stale doc-lore)

## Goal

Loop iteration 2, executing the s726 journal's Next Priority in order:
(1) the bounded-case `Represents` corollary — upgrade
`DiagonalMassGap.diagSpectralMeasure`'s "no compatibility law" honesty
note into a theorem; (2) attempt the `weighted_stepFun_L2_convergence`
discharge (billed by `docs/AXIOM-DISCHARGE-PROTOCOL.md` Tier-0 as a
~50 LOC DCT application). Plus the overdue pexp-724-01 measurement.

**Outcome:** (1) LANDED first-build-try (~110 LOC + a congruence lemma):
`diagGapOperator_represents` proves the s719 witness's spectral measure
satisfies `Represents` over ANY Hilbert basis; the honesty note is
retired to a theorem pointer. (2) resolved by ARCHAEOLOGY, not attempt:
the axiom's own in-file ST-A7 scoping (s573) documents that the factored
pointwise step was proved FALSE (s342) and both honest closures are
multi-session — six sessions (161–252) hit this wall. The stale actor
was the PROTOCOL DOC's price tag, corrected this session. pexp-724-01
recorded IMPROVED (0 foreground-kill loop stops).

## What we proved

- **`diagOnBasis_congr`** (+ `diagOnBasis_bound_irrel` corollary): the
  abstract diagonal operator depends only on its symbol — not the bound
  witness pair. Eight lines through `b.repr.injective`; the glue that
  lets truncation-evaluation results change bound witnesses freely.
- **`truncFun_idC_comp_eq_of_le`**: above the bound (`M ≤ N`), level-`N`
  truncation is the identity on a bounded symbol.
- **`integralBounded_truncFun_idC_diagPVM'`**: the s726 truncated-integral
  evaluation generalized from `stdHilbertBasis` to ANY Hilbert basis
  (the s726 proof was already basis-generic; the specialization was
  unnecessary — the std version is now a one-line instance).
- **`diagGapOperator_represents`**: for bounded real symbols,
  `SpectralMeasure.Represents (diagGapOperator b lam M hM) hsa
  ⟨diagPVM b lam⟩`. The whole proof is eventual constancy: for
  `N ≥ ⌈M⌉₊` truncation does nothing, so the truncated-integral sequence
  is constant at `diagOnBasis b lam` — domain equality reduces to the
  uniform bound `M·‖x‖` (both domains are ⊤), value agreement to an
  eventually-constant limit. No Parseval, no tail lemma: the maximal
  case (s726) was the hard direction, and the bounded case rides it.
- **`DiagonalMassGap.diagSpectralMeasure`'s docstring**: the s719
  honesty note ("the in-house `SpectralMeasure` carries NO compatibility
  law tying `pvm` to `T`") now closes to a pointer at the theorem, with
  the honest remainder named: the STRUCTURE-level law for arbitrary
  `(T, pvm)` pairs is the general spectral theorem, multi-session.

## What we advanced but didn't complete

- `weighted_stepFun_L2_convergence` stays an axiom — correctly. ST-A7's
  two closure paths (dyadic-martingale averaging; resolvent-first
  consumer rerouting via `resolventFun_continuous`) remain the named
  multi-session referents. What changed: the stale Tier-0 entry in
  `docs/AXIOM-DISCHARGE-PROTOCOL.md` no longer mis-prices it at ~50 LOC.
- The general spectral theorem (arbitrary self-adjoint `T`) — untouched,
  multi-session, the alternation's standing other pole.

## What worked / what didn't

**Worked.** Pre-scouting the corollary during the previous iteration's
cycle wait: the eventual-constancy design was fully formed before the
briefing landed, and the section built first-try after one missing
import (`DiagonalMassGap` for `diagGapOperator`). Also: the s726 SVG
smoke-gate spec, banked to memory yesterday-hour, cost this iteration
zero rounds — the 727 SVG was composed against the spec directly.

**Didn't (and the lesson).** My first draft of the eventual-constancy
step used a convoluted `▸`-rewrite; replacing it with a proper
congruence lemma (`diagOnBasis_congr` via `subst`) before ever building
saved a round. The recurring shape: when two structure-valued terms
differ in both a function argument and a proof argument, write the
two-argument congruence lemma — don't fight the elaborator inline.

## Proof patterns discovered

- **Eventual-constancy Represents**: for any operator whose symbol is
  bounded, the `integralUnbounded` truncation ladder is eventually
  constant, so `Represents` needs no analytic machinery at all. This is
  the degenerate-but-honest end of the same scale whose maximal end
  (s726) needed Parseval + the vanishing-tail lemma.
- **Doc price tags rot like banked values** (hb 453's lesson, third
  instance in two sessions): the Tier-0 "~50 LOC" claim was written
  before s342 falsified the plan's key step and never updated, while the
  axiom's own docstring carried the true multi-session verdict. The
  in-file postmortem outranks the protocol doc's price tag; when they
  disagree, fix the doc in the same session you notice.

## Difficulty calibration

- s726 prediction: "the bounded-case Represents corollary lands in
  ≤ half a session when attempted" — **HELD** (well under; one build
  round + one import fix).
- s726 prediction on weighted_stepFun: "lands within one session but
  above 150 LOC, OR returns a named sub-gap" — resolved to the
  named-sub-gap leg, but by archaeology rather than attempt; the gap was
  named in s573. Scored as HELD-with-asterisk: the prediction's option
  space again omitted "already answered in-file" (the s725 riemann-carry
  fourth-outcome, recurring). Predictions about walls should carry an
  archaeology-first clause.

## Literature

- Reed & Simon, *Methods I*, Thm VII.2 (spectral integral convergence)
  and VIII.3 — the bounded multiplication-operator case this corollary
  instantiates; the axiom's docstring cites the same for the open
  measurable case.
- Mathlib referents for the open ST-A7 paths:
  `MeasureTheory.Submartingale.ae_tendsto_limitProcess` (martingale
  route), `MeasureTheory.tendsto_integral_of_dominated_convergence`.
- s342's falsifying counterexample class: indicator of the dyadic
  rationals under left-endpoint dyadic sampling (same class as the s718
  module-header counterexample).

## Formalization insights

- Lean's `subst`-based congruence beats `▸` gymnastics whenever a
  dependent pair (function, proof-about-function) must be rewritten —
  the congruence lemma is 8 lines once and pays at every future
  bound-witness seam.
- The s726 basis-specialization of the truncation evaluation was
  unnecessary generality-loss: the proof never used `stdHilbertBasis`.
  Generalizing cost two signature lines. Worth a habit: after landing,
  ask which hypotheses the proof actually consumed (the same reflex that
  produced the `_of_pointwise` refactor).

## In plain language

Yesterday we built a certified frequency analyzer for an infinite
mixing board. Today, two small things. First: the smaller bounded
boards — where no channel exceeds a known volume — get their
certificates almost for free, because the analyzer's safety-cutoff
test never triggers above that volume; the reading is just steady. The
warning label on the s719 board ("analyzer compatibility not certified")
comes off, replaced by the certificate number. Second: a to-do entry
claiming a fifty-line fix for an old assumption turned out to be a
price tag printed before the repair plan was proven impossible — the
repair manual's own margin notes had the true story for a year. We
corrected the price tag rather than attempting the fifty-line fix.
**Confidence 86/100.** Breaks: "safety-cutoff never triggers" compresses
domain-equality-at-⊤; and the "impossible repair" is only impossible
along the falsified plan — two priced multi-session routes remain open.

## How this connects to the mass gap

`diagPVM_hasMassGap` (s719) — the repository's first constructed
`HasMassGap` witness — was honest but carried a named IOU: its
`SpectralMeasure` had no proved tie to its operator. That IOU is now
paid: the witness's measure `Represents` its operator, so the first
mass-gap instance in the library is now gap + operator + measure + tie,
all kernel-checked. Every later rung (multiplication-operator normal
form, the general self-adjoint case, ultimately the YM Hamiltonian)
must discharge exactly this four-part shape; the diagonal model now
exhibits it complete.

## What should happen next

1. **The spectral general case** (tie law beyond the diagonal;
   `spectral_theorem_axiom` retirement proper) — the standing
   multi-session pole. The diagonal `Represents` pair (maximal s726,
   bounded s727) is its worked model.
2. **ST-A7 path (b) scoping brick**: enumerate the measurable-calculus
   consumers that only ever feed continuous symbols
   (`resolventFun`-shaped) and re-route one through the axiom-free
   continuous calculus — a bounded recon-then-one-swap iteration.
3. **The CPT diagonal rung**: the wiring decision died with
   prop-2026-06-15-002's expiry; if the ladder is wanted, draft the
   FRESH proposal (level 2) rather than citing the dead one.
4. **Prediction (calibration hook, with the archaeology-first clause):**
   before any attempt on a wall-class target, a grep of its in-file
   postmortem happens first; under that clause, the ST-A7 path-(b)
   scoping brick returns either one re-routed consumer or a named
   blocking consumer in ≤ one iteration. The general spectral theorem
   stays multi-session; no one-shot.

## Open questions

- Should `docs/AXIOM-DISCHARGE-PROTOCOL.md`'s Tier lists carry
  last-verified session stamps per entry, the way Measurements carry
  editions? Two stale price tags in one arc (FOCKSPACE historical, now
  weighted_stepFun) suggest the doc needs the same rot-discipline as
  banked values.

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
~5 new kernel declarations (congr pair, comp-eq lemma, generalized
evaluation, the corollary), never sorry'd. Zero new axioms; one new
`assert_no_sorry` guard (`diagGapOperator_represents`).

## Session audit (22 dimensions)

Targeted builds clean (2901 jobs DiagonalRepresents; 8287 jobs with
MassGap + RiemannHypothesis). Warm-start integrity skipped by design;
close-out runs the standard battery. No bound endpoints touched — no
ratchet exposure. pexp-724-01 recorded IMPROVED (1.0→0.0); pexp-726-01
pending at horizon s729. Meta-review ran at the s726→727 boundary and
filed prop-2026-07-23-001 (L2, moderate drift: vacuous=1, emission
averages, stop-reason noise) — open in the queue for Mischa.

## Files modified

`PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean` (+~150:
Bounded section + generalized evaluation + import),
`DiagonalMassGap.lean` (docstring closure),
`docs/AXIOM-DISCHARGE-PROTOCOL.md` (stale Tier-0 entry corrected).
Commit: `1043b5d16` (+ artifacts commit).

## Activity log highlights

- `session_start 727` — the two-item plan.
- `strategy diagGapOperator_represents` — the eventual-constancy
  collapse, called before building.
- `proved diagGapOperator_represents` — first-build-try landing.
- `calibration weighted_stepFun_discharge` — the archaeology
  resolution + the stale price-tag correction (plans rot like values).
