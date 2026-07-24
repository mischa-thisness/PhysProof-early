# Session 736 — Stage 0 of the spectral general-case program: BorelPVM

**Date:** 2026-07-23 · **Regime:** PROOF (pillar: riemann) · **Commits:** 3 (+ close-out)

## Goal

Open the banked spectral general-case program
(`META/spectral-general-case-program-2026-07-23.md`) exactly as the s734/s735
handoffs and the briefing's LLM narrative directed: §8 re-verification first,
first commit the §0 independence recording, then Stage 0 (the `BorelPVM`
structure + the D5 scalar-layer port + bank-time certificates), with the
two-price test's interface-kind prediction logged BEFORE dispatch. Secondary:
the s733 detector question (all-sets-quantification lint, carried three
sessions) and the journal-quality streak's root cause.

**Outcome:** Stage 0 LANDED whole (structure + full D5 port + stepApprox +
certificate battery, sorry-free at birth, 0 new axioms, one build round lost
to one missing `rfl`). The §0 finding is now recorded in both axiom
docstrings. The lint is built (self-test 5/5) and its first live run produced
a genuine discovery: the all-sets typing reaches the Clay axiom itself
through a three-hop wrapper chain. The journal-quality streak's root cause
turned out to be a PLG-trailer *format* dimension, fixed in s735's journal
(now 100/100 clean). Pricing data point 1 recorded with an honest
complication: LOC landed in the (i) band by scope while difficulty tracked
(ii) archaeology exactly.

## What we proved

All in `PhysProof/Analysis/UnboundedOperator/BorelPVM.lean` (1,036 lines, 685
code LOC, zero sorrys, zero axioms — verified by the in-file
`assert_no_sorry` battery and the SpectralGeneralCaseAudit pins):

- **`structure BorelPVM H`** — projection-valued measures with
  `proj : ∀ S : Set ℝ, MeasurableSet S → OrthogonalProjection H` and the four
  PVM laws (empty / total / multiplicativity / σ-additivity) quantified over
  measurable sets only. This is the grade at which Reed–Simon VII.7-8/VIII.6
  and Schmüdgen 5.8 actually state the spectral theorem.
- **Support layer:** `proj_proof_irrel`, `proj_congr` (the dependent-rewrite
  transport), `inner_proj_disjoint`, `proj_finite_sum`, `proj_pair_add`,
  `proj_compl`, `hasSum_norm_sq_proj` (infinite Pythagoras).
- **Diagonal measure:** `scalarPVMMeasureB` via `Measure.ofMeasurable` — at
  Borel grade the set function is *natively* in `ofMeasurable` shape, no
  restriction convention needed — plus `_apply`, `_eq_re_inner` (Born rule),
  `_empty`, `_univ`, `IsFiniteMeasure`, `_smul`, `_parallelogram`, the
  measure-level and integral-level lifts, and `_integrable_of_bounded`.
- **Polarization chain:** `inner_proj_collapse`, `inner_proj_eq_polarization`,
  `scalarPVMMeasureB_polarization`, `inner_proj_conj_symm`,
  `inner_proj_pair_add`, `hasSum_inner_proj`.
- **`offDiagComplexMeasureB : ComplexMeasure ℝ`** — the Hermitian complex
  measure `S ↦ ⟨x, E(S)y⟩`, whose `not_measurable'` axiom is now discharged
  by the structure itself (the `dite` is forced, not a convention).
- **`offDiagIntegralB`** + the keystone `offDiagIntegralB_indicator`
  (`∫ 1_S dμ_{x,y} = ⟨x, E(S)y⟩`), symbol linearity (`_smul`, `_zero`,
  `_add`, `_sub`, `_of_bounded` forms), and the five grounded sesquilinearity
  lemmas (add/smul right, conj-symm, add/smul left).
- **`BorelPVM.stepApprox`** — the dyadic sampling sum; every `Ico` cell
  carries `measurableSet_Ico` for free — plus zero/congr/add/smul/neg/sub'.
- **`ProjectionValuedMeasure.toBorelPVM`** — the restriction map. Every
  all-sets instance (the entire diagonal program) flows through unchanged;
  the docstring records that no map can go back (§0). Three cross-structure
  consistency probes, including `stepApprox` agreeing *definitionally*
  (`rfl`) across the bridge.

Plus `SpectralGeneralCaseAudit.lean` (265 lines, 134 code LOC): the bank §7
certificate battery — positive controls (`bounded_spectral_theorem` USES
`spectralPVM_exists_axiom`; `spectral_theorem` USES `spectral_theorem_axiom`;
`integralUnbounded` USES both PVM-integration axioms), the nine-link
PVMBridge transform pipeline pinned clean of both PVM-integration axioms AND
the bounded existence axiom, the D5 originals pinned, and the newborn Borel
layer pinned clean of ALL FOUR axioms.

And `scripts/detect-allsets-quantification.py` (~330 lines): the
over-quantified set-domain lint. Self-test 5/5 (a BorelPVM-shaped structure
is the negative-control fixture); the disclosed legacy family doubles as
in-repo positive controls (2 structures + 9 axioms KNOWN).

## What we advanced but didn't complete

- **The lint's 11 NEW findings need triage** before any gate wiring: 4
  structures (`JointSpectralMeasure`, `WightmanTheory`, `WickRotation`,
  `BerryKeatingOperator`) + 7 axioms (including
  `constructive_yang_mills_existence_axiom`) statement-inherit the all-sets
  typing through wrapper chains. These are *reach* measurements — which
  declarations the eventual migration touches — not new falsity findings.
  Wiring filed as `prop-2026-07-24-001` with the triage precondition.
- **Stage 1** (the program's center of mass: bounded spectral PVM via
  Riesz–Markov at Borel grade, superseding `spectralPVM_exists_axiom`) is
  untouched — deliberately; it is the next dedicated session's target with
  its own pre-registered price ((ii) 700–1,100 LOC, 1.5–2.5 sessions,
  pre-named risk term: RMK API shape).

## What worked / what didn't

- **Worked — the banked-spec discipline end to end.** §8 re-verification
  found all 11 axiom-table rows exact, visibility column included, Mathlib
  rev unmoved, zero live consumers confirmed. Nothing in the bank had
  rotted; the anchors relocated by name in minutes.
- **Worked — porting against a proof-irrelevant witness.** The entire D5
  drawer transferred with only mechanical threading of `MeasurableSet`
  hypotheses; not one mathematical argument needed to change. The bank's
  §0 slogan ("sources only sample measurable sets") was exactly true.
- **Worked — guards as the failure-surfacer.** The one real defect (a
  missing `rfl` after `Measure.ofMeasurable_apply`) produced *no* visible
  elaboration error in the summary; the `assert_no_sorry` battery caught it
  as "contains sorry" on the two downstream theorems. Certificates written
  before/with the code did their job on day one.
- **Didn't work — trusting a piped exit code.** `lake-build.sh ... | tail`
  swallowed the failure status; the background task reported exit 0 while
  the log said `error: Lean exited with code 1`. Same H5 class as the
  `grep`-under-`pipefail` hazard. Rule re-learned: read `.last-build-output`
  for the verdict, never the pipe's status.
- **Didn't work (first try) — reusing `_lean_decl_re.DECL_RE` for
  next-declaration scanning.** The canonical instance is compiled without
  `re.MULTILINE`, so `^` never matches mid-string and declaration bodies ran
  to EOF. The lint's self-test caught it before the live run (two fixture
  verdicts wrong); fix was the `decl_re(multiline=True)` factory. The
  self-test-first convention earned its keep.

## Proof patterns discovered

- **`proj_congr` transport for dependent set-rewrites.** Rewriting `S = T`
  under `E.proj S hS` with raw `rw` produces the ill-typed-motive failure
  (the measurability proof's type mentions `S`). The pattern: a one-line
  `proj_congr (h : S = T) : E.proj S hS = E.proj T hT := by subst h; rfl`
  (proof irrelevance closes the residue), then rewrite with the *equation
  between projections* instead of the equation between sets. Used at every
  place the all-sets proofs rewrote sets in place (`proj_pair_add`,
  `proj_compl`, `proj_finite_sum`, `inner_proj_disjoint`). Any future
  Borel-grade port will need it verbatim.
- **Certificates-at-birth for a parallel layer.** Pin the new layer against
  the axioms it is designed to dodge *in the same session it is born*, with
  positive controls on the axioms' live consumers. The pin battery converted
  a silent elaboration failure into a named build error within one build.

## Difficulty calibration

- `spectral_general_case_stage0`: rated medium (interface-kind, 0.5–1 session, (ii) 300–450 LOC), actually easy-but-long (< 1 session, 819 code LOC = 685 + 134 certificates).
  Session-count and difficulty tracked the archaeology column (ii) exactly
  (proofs transferred near-verbatim, zero walls, the pre-named risk terms
  correctly silent), while LOC landed in the all-new column (i) because the
  *scope choice* was the full D5 surface (incl. `of_bounded` variants and
  all five sesquilinearity lemmas) where the bank's (ii) priced a minimal
  port. Instrument lesson: LOC measures typing volume, not wall height;
  keep the bank §6 per-stage split frame at Stage 1.
- `BorelPVM.scalarPVMMeasureB_apply`: rated trivial (mechanical port), actually trivial-plus-one-forgotten-`rfl`.
  The session's only lost build round, surfaced by the `assert_no_sorry`
  guards as "contains sorry" two theorems downstream rather than as a
  visible elaboration error.
- `detect-allsets-quantification`: rated easy ("cheap, high-yield", three sessions of carry), actually easy (~330 lines, two bugs caught by its own self-test before first live use).
  The bugs: non-MULTILINE `DECL_RE`, per-file classification losing
  cross-file references. "Cheap" was correct, and the yield (the 11-finding
  blast radius) exceeded the rating.

## Literature

- Banach, S. & Kuratowski, K., *Sur une généralisation du problème de la
  mesure*, [Fundamenta Mathematicae 14 (1929) 127–131](https://eudml.org/doc/212126)
  ([journal page](https://www.impan.pl/en/publishing-house/journals-and-series/fundamenta-mathematicae/all/14/0/92766/sur-une-generalisation-du-probleme-de-la-mesure))
  — under CH, no σ-additive total-mass-1 extension of Lebesgue measure to
  all subsets of [0,1] vanishing on singletons. The impossibility leg of
  the §0 finding recorded in both axiom docstrings this session.
- Ulam, S., *Zur Masstheorie in der allgemeinen Mengenlehre*,
  [Fundamenta Mathematicae 16 (1930) 140–150](https://eudml.org/doc/212487)
  ([Semantic Scholar](https://www.semanticscholar.org/paper/Zur-Masstheorie-in-der-allgemeinen-Mengenlehre-Ulam/49c5588c44ae736dec145a6e74e405f36e246d16))
  — real-valued measurable cardinals; the consistency-strength leg (in ZFC
  alone, such an extension has RVM-cardinal strength).
- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics I*,
  Thm VII.7-VII.8 (bounded PVM form) and VIII.6 (unbounded) — the *Borel*
  statements `BorelPVM` now types faithfully.
- Schmüdgen, K., *Unbounded Self-adjoint Operators on Hilbert Space*,
  Springer GTM 265 (2012), Thm 5.8 — same.

## Formalization insights

- **The Borel grade is not a weakening; it is where the mathematics lives.**
  The most striking mechanical fact of the port: `scalarPVMMeasureB` is
  *simpler* than its all-sets original — the raw set function is literally
  of the shape `Measure.ofMeasurable` consumes, and `offDiagComplexMeasureB`
  discharges the `VectorMeasure.not_measurable'` axiom by construction
  where the all-sets version needed a restriction convention bolted on. The
  all-sets structure was paying for generality nobody used: every
  restriction idiom in the old file was the Borel grade trying to happen.
- **Proof irrelevance is the port's load-bearing floor.** `E.proj S h₁ =
  E.proj S h₂ := rfl` means the measurability witnesses thread through
  proofs without ever appearing in equalities — which is why 730 LOC of
  measure theory transferred without a mathematical edit.
- **A definitional bridge is stronger than a propositional one.** The
  restriction map's `stepApprox` probe closes by `rfl`: the Borel dyadic
  sum IS the all-sets dyadic sum, term for term. Stage 1 can therefore
  state its tie theorem in the axiom's exact statement shape with no
  translation layer.

## In plain language

For a year the project's spectral theorem rested on an axiom that said, in
effect: "there is an instrument that reports how much of the signal falls in
region V — for EVERY conceivable region V, including dust clouds no
laboratory could delimit." Session 733 discovered that this spec is not the
famous theorem from the textbooks but an over-ask: for ordinary continuous
signals, an instrument meeting it cannot exist under the standard extra
axiom of set theory (CH) — the demand secretly requires measuring the
unmeasurable. This session built the corrected instrument panel: every
question now comes with a "surveyable region" certificate attached, which is
all any actual theorem ever used. Every existing instrument plugs into the
new panel by forgetting the impossible promise (a one-way adapter — going
back would resurrect the impossibility), and all the bookkeeping the old
panel supported — total probability, additivity, interference between
states — was re-verified on the new one, checked by the kernel, with alarms
wired so nothing can quietly lean on the condemned spec again. A new
automated inspector then walked the whole factory and listed exactly which
other machines were built against the old spec's socket — eleven of them,
including the biggest one in the building — not because they are broken,
but so the retrofit's full work order is now written down.

Analogy confidence: 80/100

## How this connects to the mass gap (and the anchors)

Charter build-queue priority #1 is "Layer 1 closure — finish the
unbounded-operator spectral theorem." This session is that item's
foundation move: the general spectral theorem (`spectral_theoremB`, Stage 5)
will be *proved* over `BorelPVM` rather than axiomatized over a type that
cannot express it. The lint's blast-radius finding makes the connection
concrete and honest: `WightmanTheory` — the type in which
`yang_mills_existence_and_mass_gap` is stated — carries a field of the
all-sets `SpectralMeasure` type, so the Clay-facing statement itself
inherits the over-quantified typing, three wrappers deep. The road to an
unconditional mass gap now visibly runs through this migration: bounded
case (Stage 1) → unbounded tie (Stage 2) → uniqueness (Stage 4) → front
theorem (Stage 5) → then the Wightman-side field migration (a design
decision, newly measured, not yet scheduled). On the riemann pillar, the
same finding lands on `BerryKeatingOperator` and merges with the open
witness-shape decision `prop-2026-07-23-002` — one decision now covers both
the RepresentsC retarget and the all-sets migration for that type.

## What should happen next

1. **Stage 1** — the bounded spectral PVM at Borel grade via Mathlib
   Riesz–Markov (`f ↦ ⟨x, cfcApply f T x⟩` → μ_x → polarization → E₀ →
   `boundedBorelPVM_tie` in the axiom's statement shape). Pre-registered:
   (ii) 700–1,100 LOC, 1.5–2.5 sessions, risk term = RMK API shape
   (interface risk). Report the per-stage LOC split against both columns.
2. **Mischa: six proposals now open** — the five carried
   (`prop-2026-07-05-002` ~12 days from expiry; `prop-2026-07-23-002`, the
   BK gate, now *doubly* loaded per the lint finding) plus the new
   `prop-2026-07-24-001` (lint wiring, triage-gated).
3. **Triage the 11 lint findings** (cheap, mechanical): each becomes
   known-with-note after a per-site migration decision; then the `--gate`
   flip is safe.
4. **Prediction (calibration hook):** Stage 1 lands in ≤ 2 dedicated
   sessions; if it walls, the wall is the RMK plumbing (C_c vs C(compact)),
   not the measure theory. Per-stage LOC split will again exceed the (ii)
   column if the full lemma surface is ported — watch whether that scope
   choice repeats before calling the pricing conservative.

## Open questions

- Should the lint's wrapper-hop reach include *axiom statements that
  quantify over flagged types' fields* (deeper than name-mention)? Current
  matching is name-based; a binder-aware pass would sharpen the 7 axiom
  findings into per-field migration items.
- The `ProjectionValuedMeasure4` sibling (PVMIntegration.lean): fold into
  the migration or leave as a documented historical variant? (No consumer
  pressure found this session; not urgent.)

## Sorry status changes

None — 7 open / 682 done before, 7 open / 682 done after (this session's
output is new sorry-free declarations plus docstring/tooling work, not
sorry closures). No new sorrys introduced; no new axioms introduced.

## Session audit

- Full `lake build`: **clean, 0 errors, 8644 jobs, all linters passed**
  (after the one-`rfl` fix; verified in `.last-build-output`, not via pipe
  status).
- `assert_no_sorry` battery: 9/9 green in BorelPVM.lean.
- Certificate battery: all pins + 4 positive controls green in
  SpectralGeneralCaseAudit.lean.
- Lint self-test: 5/5; live run: positive controls present, 11 NEW findings
  recorded in `.allsets-quantification-report.json`.
- SVG smoke: `session-736.svg` + mobile twin **clean** (contrast pass
  required one palette brightening round).
- s735 journal: 100/100 **clean** after the PLG-trailer format fix.

## Files modified

```
PhysProof/Analysis/SpectralTheory/PVMBridge.lean   |   39 +-
PhysProof/Analysis/UnboundedOperator/BorelPVM.lean | 1036 ++++++++++++++++
.../UnboundedOperator/SpectralGeneralCaseAudit.lean|  265 +++++
.../UnboundedOperator/SpectralTheorem.lean         |   33 +-
PhysProof.lean                                     |    2 +
scripts/detect-allsets-quantification.py           |  new (~330)
JOURNAL/session-735.md                             |  PLG trailer fix
```

## Activity log highlights

- `discovery spectralPVM_exists_axiom` — the §0 recording upgrade
  ("unformalized textbook mathematics" → "not the textbook statement").
- `strategy spectral_general_case_stage0` — certificates before
  construction (ST-A7 lesson applied).
- `milestone BorelPVM` — Stage 0 landed, sorry-free at birth.
- `discovery allsets_lint` — the blast-radius measurement (3-hop wrapper
  chain; Clay axiom statement-inherits the typing).
- `insight proj_congr` · `connection BerryKeatingOperator` ·
  `calibration spectral_general_case_stage0` (pricing data point 1).
