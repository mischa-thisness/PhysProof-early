# Session 583 — 2026-06-02 ("the cliff gets a drawn route")

## Goal

Continuation iteration of a long autonomous run (s581→s582→s583 in one invocation).
The bounded-class Stone arc was completed in s582 (0 → identity → tight-binding Hermitian).
The genuine next frontier is the *unbounded* case — a concrete unbounded self-adjoint
operator whose density input is real work, not free. Rather than rush a large build at
the tail of a 3-hour run, this iteration's goal was to **de-risk** that frontier: nail the
exact construction path and validate it against Mathlib, so a fresh session can execute
cleanly. No proof landed by design; the deliverable is a validated build plan.

## What we proved

Nothing new in Lean (intentional — see Goal). Open-sorry count unchanged at 11.

## What we advanced but didn't complete

The unbounded diagonal/number operator on `lp²(ℕ)` — fully *planned and validated*, not yet
built. Two parallel Opus recon agents produced a concrete, Mathlib-checked 7-step build
order (~250–320 LOC, no axiom, no sorry) for the first genuinely-unbounded (non-⊤-domain)
`UnboundedOperator` in the project. Captured durably in
`memory/project_unbounded_diagonal_build_plan.md`.

Key recon findings:
- **The feared blocker dissolved.** "Finite combinations dense in ℓ²" — filed as the crux
  that would force the spectral theorem — is solved off-the-shelf by `lp.hasSum_single`
  (Mathlib `lpSpace.lean:1148`): every vector is the lp-limit of its own finite-support
  truncations. Density falls out in ~40 LOC, no spectral theorem.
- **The real crux moved** to the orbit norm bound `‖Dⁿx‖ ≤ Mⁿ‖x‖` (~60–90 LOC), reducible
  to a finite `Finset` sum because the support is D-invariant.
- **No existing scaffold:** the repo has zero non-⊤-domain `UnboundedOperator`; the
  HarmonicOscillator `numberOp` is a raw `(ℝ→ℂ)→(ℝ→ℂ)`, FockSpace creation/annihilation are
  raw functions. The `BoseFockSpace = lp(BosonNParticleSpace)2` carrier (FockSpace.lean:2331)
  is a reusable genuine Hilbert space for a richer (bosonic number operator) variant.

## What worked / what didn't

- **Worked: recon-as-de-risking.** Front-loading the construction-path question turned a
  vague "multi-session build" into a concrete, ordered, lemma-validated plan with the single
  hardest step identified. This is the s573/576/578/580 statement-verification discipline
  applied to a *build* rather than a sorry.
- **Restraint over momentum.** The plan is completable in one session, and the user wanted
  motion — but starting a 300-LOC `lp`-plumbing build at hour 3 of a long run is the exact
  overreach the quality mandate warns against. Handed the mapped route forward instead.
  (Reasoned through in heartbeat 292.)

## Proof patterns discovered

- **De-risk before building.** For a known-multi-session construction, a focused parallel
  recon that (a) validates every primitive against the upstream library with file:line and
  (b) names the single hardest step converts "named frontier" into "mapped frontier" — and
  is itself a completable, sorry-free deliverable.

## Difficulty calibration

The recon was EASY/MEDIUM (2 parallel agents, ~1 build-free hour). The *planned* build is
MEDIUM with one HARD pitch (the orbit norm bound). This is a sharp downgrade from the prior
"CLAY-adjacent / needs the spectral theorem" framing of the unbounded case — the diagonal
operator's explicit entire vectors sidestep the spectral-theorem circularity entirely.

## Literature

- **E. Nelson, "Analytic vectors", Ann. Math. 70 (1959)** + **Reed–Simon II, X.39** — the
  analytic-vector machinery; for a diagonal operator the entire vectors (finite spectral
  combinations) are explicit, so density is elementary rather than spectral. See
  [Reed–Simon II](https://books.google.com/books/about/II_Fourier_Analysis_Self_Adjointness.html?id=Kz7s7bgVe8gC).
- **M. H. Stone, Ann. Math. 33 (1932)** — the one-parameter-unitary-group correspondence the
  whole chain reconstructs; [overview](https://en.wikipedia.org/wiki/Stone's_theorem_on_one-parameter_unitary_groups).
- Mathlib `lp`/`l2Space`: `lp.hasSum_single`, `lp.instInnerProductSpace`, `lp.single` API —
  the upstream raw material the plan rests on.

## Formalization insights

- `lp (fun _:ℕ=>ℂ) 2` is a ready complete ℂ-Hilbert space (instances in
  `Mathlib/Analysis/InnerProductSpace/l2Space.lean` + `Normed/Lp/lpSpace.lean`); FockSpace
  already typechecks `lp _ 2` as a Hilbert space by `inferInstance`.
- `domain := Submodule.span ℂ (Set.range (fun i => lp.single 2 i 1))` + `lp.hasSum_single`
  is the clean dense finite-support core; no `HilbertBasis` construction needed.
- The diagonal `toFun` must be hand-built (no Mathlib `lp` diagonal-multiplication map);
  finite support ⟹ `Memℓp.of_exponent_ge` lands the scaled vector back in `lp 2`.

## In plain language
Before hauling gear up an unclimbed cliff, this session sent two scouts ahead to draw the exact route instead of starting the climb tired at dusk. They checked that every handhold really exists by matching each move to a page in the standard climbing guide (each construction step to a specific Mathlib lemma at file:line), discovered that the overhang everyone had dreaded is already spanned by an existing bridge (the feared "finite combinations dense in the space" step is solved off-the-shelf), and pinned down that the single genuinely hard stretch lies elsewhere (bounding how fast the operator can stretch a vector under repeated application). Nobody climbed today; the whole deliverable is the drawn map, handed to a fresh team so they can make the ascent cleanly.
Analogy confidence: 80/100

## How this connects to the mass gap

The bounded class (s581/s582) was the easy half of Stone reconstruction — bounded generators
make every vector entire, so density is free. The unbounded diagonal operator is the first
case where density is *genuine* work but still tractable (explicit entire vectors), making it
the natural stepping stone from the bounded toy models toward the unbounded YM Hamiltonian,
where the spectral measure that *defines* the mass gap lives. De-risking it is incremental
progress along the Charter Layer 1 (Stone) road.

## What should happen next

### Previous predictions
- s582 predicted the unbounded diagonal as the next target and flagged the lp-density
  question as the crux. Confirmed the target; the density question is now *answered*
  (solved by Mathlib), and the crux relocated to the orbit norm bound.

### Predictions for next session
- Execute `memory/project_unbounded_diagonal_build_plan.md`: build the unbounded diagonal
  operator on `lp²(ℕ)` in a new `DiagonalOperator.lean` (import AnalyticVector + l2Space; add
  to PhysProof.lean to avoid orphaning). Build order: setup → domain+density → toFun →
  symmetry → **orbit+norm-bound (the hard pitch)** → uniform-analytic density → capstone +
  `λ n = n` example. Budget ~⅓ of the session on the norm bound.

## Open questions

- Will the `lp 2` `Submodule.span` lift for `toFun`'s `map_add`/`map_smul` be as clean as the
  recon estimates, or does the `lp` subtype/coercion friction inflate it?
- For the diagonal `N`, does `HasDenseUniformAnalyticVectorsAbove N c` at `c>0` follow purely
  from finite-support density (every finite-support vector is entire), with no `e^{-εN²}`
  heat-operator argument needed? (Recon suggests yes — worth confirming first.)

## Sorry status changes

None. 11 open → 11 open. No Lean changes this iteration. Deliverables: validated build plan
(memory), 2 heartbeats (291, 292), recon emits.

## Session audit (22 dimensions)

No Lean edits → no build/signature/honest-count/contagion changes; full build was last
verified clean in s582 (0 errors / 8557 jobs / 6 linters). Heartbeats 291–292 written + synced
(HTTP 200). Memory: `project_unbounded_diagonal_build_plan.md` added + indexed;
`project_stone_stage4_gluing.md`, `project_vacuity_a1_gap_closed.md` updated. **Git-hygiene
flag raised:** the s582 `resume` auto-commit `e7e03d3c5` swept an uncommitted teaching-page
retirement (teaching.js −785, generate-teaching-svg.py −737, dashboard edits) into a
mislabeled commit — surfaced to Mischa, not amended (L4); subsequent `resume` deliberately
avoided to prevent further sweeping.

## Files modified

- No Lean files. `heartbeats.md` (291, 292). Memory files (outside repo). This journal +
  `JOURNAL/session-583.svg`.

## Activity log highlights

`session_start` (de-risk the unbounded frontier) · `discovery` (recon verdict: buildable
~300 LOC, density solved by lp.hasSum_single, crux = orbit norm bound) · `connection`
(de-risks the YM-relevant unbounded case) · 2 heartbeats.
