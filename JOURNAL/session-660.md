# Session 660 — 2026-06-15

**The functional calculus, both sides.** Two genuine, axiom-clean gaps in the
charter Layer-1 spectral stack — the Born-rule inner-product identity (measure
side) and the ℂ-linearity of the axiom-free continuous functional calculus
(operator side).

## Goal

The attackable sorry pool has been confirmed dry for five straight sessions
(s655–s659): the 12 "attackable" sorrys are degenerate phantoms (`haagKastler`,
~9 refusals), FATIGUED charter-layer blockers (`horizontalLift`), or deep
multi-session walls. Per invariant #11 and the s397 charter directive, a dry
pool **redirects the iteration to the in-house build queue**, treated as
PROOF-regime work. Build-queue #1 is *Layer-1 closure — finish the
unbounded-operator spectral theorem and the named PVM convergence lemmas;
highest leverage, underpins everything else.* The s659 LLM narrative
independently pointed here: "start the functional calculus."

The goal was therefore **a genuine, single-session, axiom-clean theorem on the
Layer-1 functional-calculus surface** — net-new charter construction, not the
closure of a tracked sorry.

**Outcome:** 4 new genuine theorems + 3 bound-helper lemmas landed, all
axiom-clean (`#print axioms` shows only `propext`/`Classical.choice`/`Quot` —
no `sorryAx`, no `weighted_stepFun_L2_convergence`), all `assert_no_sorry`-
guarded, full build green (8606 jobs). **No open sorry was closed** (the 20
open are deep walls + permanent admissions); the open count is unchanged at 20.
This is honest charter-layer construction, which the dry-pool directive
explicitly intends — a session that builds Layer 1 journals it as charter work,
not as sorry-closure.

## What we proved

A 5-agent read-only recon workflow (`layer1-spectral-recon`, ~470k subagent
tokens) mapped the spectral stack and an adversarial synthesis agent vetted the
candidates before any proving. Two complementary genuine gaps were closed:

- `scalarPVMMeasure_eq_re_inner` (`SpectralMeasure.lean:941`) proves the
  Born-rule identity `μ_x(S) = ENNReal.ofReal (Re ⟨x, E(S) x⟩)` — the
  inner-product half of the scalar spectral measure that the docstring (line
  901) promised but left unproved, only the `‖E(S)x‖²` half being established.
- The equality is genuine mathematics, not a `rfl`: `‖E(S)x‖²` and `Re⟨x,E(S)x⟩`
  are definitionally distinct objects, equated only because `E(S)` is a
  self-adjoint idempotent (the `inner_self → self_adjoint → apply_apply` collapse
  reused verbatim from `OrthogonalProjection.norm_apply_le`).
- `integralBoundedContinuous_smul` proves `∫(c·f) dE = c · ∫f dE` — scalar
  homogeneity of the axiom-free continuous functional calculus, the substantive
  member of the linearity trio, mirroring the proved `_add` step-for-step.
- `integralBoundedContinuous_neg` (`∫(−f)dE = −∫f dE`) and
  `integralBoundedContinuous_sub` (`∫(f−g)dE = ∫f dE − ∫g dE`) complete the
  ℂ-linearity of `f ↦ ∫f dE`; with `_comp`/`_adjoint` it is now a full ℂ-linear
  *-homomorphism on bounded continuous symbols, all on the Heine-Cantor path.
- Three bound-helper lemmas `smul_bdd`/`neg_bdd`/`sub_bdd` (mirroring the
  existing `add_bdd`) supply the boundedness witnesses the functional-calculus
  def requires for `c•f`, `−f`, and `f−g`.

## What we advanced but didn't complete

Nothing was attempted-and-abandoned this session. The deliberate non-attempts
were all honestly classified as out-of-scope, not bailed mid-proof:

- The four deep spectral axioms — `weighted_stepFun_L2_convergence` (Lebesgue
  differentiation; eight prior sessions hit the same cross-file plumbing wall),
  `spectral_theorem_axiom`, `scalarMeasure_agree_Ico…` (Herglotz/Stieltjes,
  ~500–800 LOC), `spectralPVM_exists_axiom` (Riesz–Markov for PVMs) — stay
  multi-session charter walls, all honestly documented in-source.
- The antiunitary PVM-conjugation lemmas (the s659 open question) were caught by
  the synthesis as **type-incorrect**: `UnboundedOperator.conjugate` requires a
  *linear* isometry equivalence, but `CPTOperator` is *antilinear*, so
  `conjugate Θ T` does not even typecheck; the honest law needs the unbuilt
  antiunitary-PVM layer (`CPTTheorem.lean:1833`).

## What worked / what didn't

- The recon → adversarial-synthesis pattern worked: four parallel read-only
  agents enumerated candidates, and the synthesis agent re-verified each against
  source, catching two mathematical errors in the recon sketches before I spent
  any proof effort on them.
- The synthesis caught a `rfl`-rename (`scalarMeasure_indicator_integral`) as
  honest-count noise and rejected it — the padding-discipline from s657 held,
  and I did not land a content-free lemma to pad the count.
- Mirroring a proved in-file template made both deliverables near-certain to
  compile: the Born-rule calc was lifted from `norm_apply_le`, and the linearity
  trio from `integralBoundedContinuous_add`; both files compiled first try.
- What did not fit a single session: every higher-leverage target (E(S)=1_S(A),
  the Stone bridge, the four axioms) needs cross-file scalar-PVM-measure
  infrastructure or complex-analytic machinery Mathlib v4.30 lacks — correctly
  left alone rather than half-started behind a sorry.

## Proof patterns discovered

- "Name the promised-but-unstated content" (the s655/s657 dry-pool engine): the
  `scalarPVMMeasure` docstring asserted `μ_x(S)=⟨x,E(S)x⟩`; the new lemma states
  exactly that promised equality, and the discipline rejected the rename variant.
- "Complete an algebraic structure by mirroring its sibling law": when a map has
  `_add` but lacks `_smul`/`_neg`/`_sub`, the missing laws follow by swapping
  `stepApprox_add → stepApprox_{smul,neg,sub'}` and
  `Tendsto.add → Tendsto.{const_smul,neg,sub}` in the identical skeleton.
- The file's workhorse limit pattern, reused four times: get
  `integralBoundedContinuous_tendsto_stepApprox`, prove a step-level identity,
  `Filter.Tendsto.congr` the scaled/negated/subtracted sequence, then
  `tendsto_nhds_unique` to identify the limits in the Hausdorff space `H`.

## Difficulty calibration

- `scalarPVMMeasure_eq_re_inner`: rated trivial-easy (panel ~25 LOC), actually trivial — ~10 LOC, calc reused verbatim from `norm_apply_le`.
- `integralBoundedContinuous_smul`: rated easy (mirror of `_add`), actually easy — first-try compile, no friction on `const_smul`/Pi-smul unification.
- `integralBoundedContinuous_neg` / `_sub`: rated trivial (corollary-shape), actually trivial — first-try compile each.
- `antiunitary_conjugate_spectrum_eq` (recon candidate): rated medium/single-session by recon, actually multi-session — the statement is type-incorrect (antilinear vs linear `conjugate`), a mis-pricing in the favorable direction that the synthesis caught.

## Literature

- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I (Functional
  Analysis), Thm VII.2 — the spectral integral and Borel functional calculus;
  the operator `∫f dE` and its `*`-homomorphism algebra.
  [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
- Born rule via the spectral measure: the probability that a measurement of a
  self-adjoint observable on state `φ` lands in a Borel set `Δ` is
  `⟨φ, E_A(Δ)φ⟩ / ‖φ‖²` — exactly the (unnormalised) inner-product form
  `scalarPVMMeasure_eq_re_inner` proves.
  [Projection-valued measure](https://en.wikipedia.org/wiki/Projection-valued_measure) ·
  [Born rule](https://en.wikipedia.org/wiki/Born_rule)
- PhysProof builds the PVM-integration / functional-calculus story in-house per
  the Yang-Mills charter (2026) rather than waiting on Mathlib's (absent)
  unbounded spectral theorem.

## Formalization insights

- The axiom-free continuous path is the genuinely-advanceable Layer-1 surface:
  `integralBoundedContinuous` (Heine-Cantor, s498/s573) and the PVM-projection
  algebra in `SpectralMeasure.lean` are entirely axiom-free, whereas the
  *measurable* calculus rests on `weighted_stepFun_L2` (Lebesgue differentiation).
- Lean made the Born-rule content conspicuous: `‖E(S)x‖²` and `Re⟨x,E(S)x⟩` are
  not the same term, so the equality is real mathematics — the honest-count
  "is this a rename?" question has a crisp `no`.
- `Continuous.const_smul`/`.neg`/`.sub` unify with the Pi-smul function form
  `c • f` directly — the def's `Continuous (c • f)` hypothesis accepts
  `hfc.const_smul c` without massaging.

## In plain language
This session checked two parts of the measurement machinery. First, the chance of finding a state inside some region can be read two ways — as the area of the state's shadow cast onto that region, or as how far the state leans into that region's direction — and the session proved these always give the identical number, because such shadows are flat and look the same from both sides (casting the shadow twice does nothing new, and it reads equally from front or back). Second, it showed that the device which turns a function-recipe into an operator behaves like an honest scale: double the recipe and the output doubles, subtract one recipe from another and the outputs subtract, so the converter respects all the basic arithmetic.
Analogy confidence: 78/100

## How this connects to the mass gap

The mass-gap condition is `E((0,Δ)) = 0` for the energy PVM, whose probabilistic
content is `μ_x((0,Δ)) = 0` for all states `x`. `scalarPVMMeasure_eq_re_inner` is
precisely the bridge from the projection form to that expectation-value
(Born-rule) form. On the operator side, the resolvent-first reconstruction of
the spectral calculus (the ST-A7 lever — `resolventFun z` is continuous, so it
routes through the axiom-free `integralBoundedContinuous`) needs the ℂ-linearity
of the continuous calculus to run the resolvent identity, which this session
completes. Both halves are charter Layer 1 — the highest-leverage build-queue
item under both the Yang-Mills road and the Riemann (Berry–Keating) pillar.

## What should happen next

- Runner-up, same vein: `scalarPVMMeasure` finite-additivity on disjoint
  measurable sets — `μ_x(S∪T)=μ_x(S)+μ_x(T)` — via `proj_pair_add` +
  `inner_proj_disjoint` (Pythagorean cross-term vanishing) + `ENNReal.ofReal_add`;
  genuine, single-session, builds directly on today's Born-rule identity.
- Continue the continuous functional-calculus algebra toward the resolvent-first
  reconstruction (ST-A7), aiming to discharge `weighted_stepFun_L2` for the
  mass-gap road using only the continuous symbols it actually needs.
- Keep the four deep axioms multi-session; do not single-shot them.
- `prop-2026-06-15-002` (Gap-1 structural choice) still gates the Stone bridge;
  `prop-2026-06-15-001` (axiom-gate live wiring) still awaits a decision — both
  owner calls.

## Open questions

- Can the now-complete ℂ-linearity of `integralBoundedContinuous` plus the
  resolvent symbol's continuity carry a resolvent-first proof of the spectral
  calculus for the mass-gap road, sidestepping the Lebesgue-differentiation
  axiom for the continuous symbols the road actually uses? Worth a scoped probe.

## Sorry status changes

- Open sorrys: **20 → 20 (unchanged)** — no tracked sorry was closed; the deep
  walls and permanent admissions remain.
- Net-new genuine theorems: **+7** (4 functional-calculus theorems + 3 bound
  helpers), all `assert_no_sorry`-guarded, all axiom-clean.
- Honest-count breakdown unchanged: genuine 715 / specified 20 /
  axiom-discharged 76 / vacuous 1 / open 20 / silent 0.

## Session audit

- Full `lake build`: clean, 8606 jobs, 0 errors.
- `#print axioms` on all four theorems: only `propext` / `Classical.choice` /
  `Quot.sound` — no `sorryAx`, no `weighted_stepFun_L2_convergence`.
- Proof-kind classifier: no regression (vacuous 1, specified 20,
  axiom-discharged 76 unchanged).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` —
  `+scalarPVMMeasure_eq_re_inner` + its `assert_no_sorry` guard.
- `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` —
  `+smul_bdd`/`neg_bdd`/`sub_bdd` + `integralBoundedContinuous_{smul,neg,sub}`
  + 6 `assert_no_sorry` guards.

## Activity log highlights

- `session_start` — dry pool (5 sessions) → charter build-queue #1.
- `strategy` — recon mapped the stack; picked the Born-rule identity.
- `proved` ×4 — `scalarPVMMeasure_eq_re_inner`,
  `integralBoundedContinuous_{smul,neg,sub}`.
- `calibration` — recon mis-priced the antiunitary candidates (type-incorrect);
  the adversarial synthesis caught it.
- `connection` — operator side and measure side are two readings of one
  functional calculus.
- `deadend` — the four deep axioms left as honest multi-session walls.
