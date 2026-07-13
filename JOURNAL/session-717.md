# Session 717 — 2026-07-13 (autonomous loop iteration 4: the dial that never leaks)

## Goal

Loop iteration 4. My own s716 prediction set the target: "the
spectral-theorem construction for the diagonal-operator model lands in ≤2
sessions once attempted." Attempt it — construct the diagonal model's
projection-valued measure, the first concrete instance of the tie
`E(S) = 1_S(T)` that the CPT ladder (s711 → s714 → s716) and
`spectral_theorem_axiom` both wait on.

**Outcome:** landed in ONE session (prediction beat by half) —
`DiagonalPVMOnHilbertBasis.lean`, ~460 LOC, **zero sorrys, axioms
propext/choice/quot only**: `diagPVM b lam` is a genuine
`ProjectionValuedMeasure`, σ-additivity included. Five build iterations;
three new Lean traps logged.

## What we proved

- **`indSymbol` algebra** — the 0/1 symbol `1_S(lam ·)` with mem/notMem
  evaluation, norm ≤ 1, reality, multiplicativity (`1_S·1_T = 1_{S∩T}`),
  disjoint-union additivity, and difference subtractivity.
- **`diagOnBasis` calculus** — coordinatewise extensionality
  (`eq_of_repr_eq`), composition-multiplies-symbols, congruence, and
  additivity in the symbol.
- **`diagProj b lam S`** — `1_S(diag lam)` is an honest
  `OrthogonalProjection`: idempotent by the indicator algebra;
  self-adjoint via the s6xx real-symbol transport
  (`diagOnBasis_isSelfAdjoint`) + `adjoint_inner_left`.
- **`tendsto_mulLp_norm_zero`** — the vanishing-tail lemma and the
  file's analytic heart: 0/1-bounded symbols that die pointwise
  (each coordinate eventually 0) kill any `ℓ²` vector in norm. The
  ε/Finset argument: capture all but ε² of the Parseval mass
  (`lp.hasSum_norm`) in a Finset via `tendsto_tsum_compl_atTop_zero` —
  which, pleasingly, requires NO summability hypothesis — kill the
  Finset coordinates by taking `n` past their vanishing indices, and
  dominate the rest by the off-Finset tail.
- **`sum_diagProj_apply`** — finite additivity: on the first `n` sets
  of a disjoint family the projection sum collapses to the projection
  of the finite union (exactly one summand fires per coordinate).
- **`diagProj_iUnion_disjoint`** — **σ-additivity**: partial sums
  converge strongly to the union projection. The deficit after `n`
  steps is the diagonal operator of the tail indicator
  (`indSymbol_diff`); disjointness gives each covered coordinate a
  unique owner, so the tail dies pointwise, and the vanishing-tail
  lemma finishes in norm.
- **`diagPVM b lam`** — the assembled `ProjectionValuedMeasure`, plus
  **`diagPVM_singleton_repr`**: `E({r})` keeps exactly the
  eigencoordinates `lam i = r` — the eigenprojection reading the
  spectral theorem demands.

## What we advanced but didn't complete

- The **functional-calculus tie** `integralBounded (diagPVM b lam) f
  = diagOnBasis b (f ∘ lam)` — named as the next brick in the module
  header. With it, the diagonal model becomes a complete worked
  spectral theorem (measure + calculus + operator recovery).
- The **general self-adjoint case** (`spectral_theorem_axiom`
  retirement) remains multi-session; the diagonal model is its normal
  form and now exists as a template.

## What worked / what didn't

- **Worked: predict-then-attempt.** The s716 calibration hook priced
  this at ≤2 sessions; writing the prediction the session before made
  the scoping (which lemmas, which order) nearly mechanical this
  session.
- **Didn't (then did), three trap classes:**
  1. `IsSelfAdjoint` inside `namespace UnboundedOperator` resolves to
     the project's unbounded-operator predicate, not Mathlib's —
     `_root_.` qualification (third instance of the s714
     local-names-have-nonlocal-prices class).
  2. `let`-bound definitions under binders hide rewrite patterns from
     `rw` but not `simp only` (second instance of the s716 class).
  3. The `lp`-zero coercion `(0 : lp E 2) i` closes by `rfl`, not by
     `lp.coeFn_zero` inside `simp`.
- **Worked: probe-before-write for uncertain Mathlib names.**
  `tendsto_tsum_compl_atTop_zero`'s signature (no summability needed!)
  and `Summable.tsum_le_tsum`'s method form were confirmed by 2-minute
  probe files before use, avoiding two more build cycles.

## Proof patterns discovered

- **`unique-owner-tail`**: for pairwise-disjoint covers, "which set
  owns this point" is a function, so tail indicators
  `1_{⋃f \ ⋃_{k<n}f}` die pointwise with explicit vanishing index
  `k_owner + 1`. Turns σ-additivity into the vanishing-tail lemma.
- **`parseval-finset-capture`**: any "coordinatewise-small kills the
  vector" claim on `ℓ²` reduces to: capture mass in a Finset
  (`tendsto_tsum_compl_atTop_zero` — no summability hypothesis),
  finitely many coordinates die by `Finset.sup` of their indices,
  dominate the rest. Reusable for any strong-convergence claim about
  multiplication operators.

## Difficulty calibration

- s716 prediction: ≤2 sessions. Actual: 1 session, 5 build iterations,
  ~90 min. The 460-LOC estimate was not made in advance; for the next
  brick (calculus tie) I predict ~150 LOC, 1 session, since
  `stepApprox` of an indicator symbol evaluates termwise by
  `diagProj_repr_apply`.

## Literature

- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics I*,
  VII.2–3 — multiplication operators as the normal form; the spectral
  measure of a multiplication operator is indicator multiplication
  (this module, in basis coordinates).
- Conway, J.B., *A Course in Functional Analysis*, IX.2, X.4 —
  diagonalizable operators and their spectral measures
  ([overview](https://en.wikipedia.org/wiki/Spectral_theorem)).
- Halmos, P., *What does the spectral theorem say?* (Am. Math. Monthly
  70, 1963) — the "every self-adjoint operator is multiplication"
  framing that makes the diagonal model the theorem's true content.

## Formalization insights

σ-additivity of a PVM sounds measure-theoretic, but in the diagonal
model it is exactly one fact about `ℓ²`: summable mass has vanishing
tails. Everything else is bookkeeping — and the bookkeeping is where
Lean pushed back (namespace shadowing, `let`-opacity, coercion
normal forms), not the analysis. Notably `tendsto_tsum_compl_atTop_zero`
holds for ARBITRARY functions into a topological group because `tsum`
junk-values non-summable families to 0 — the formalization is *simpler*
than the textbook statement, a rare inversion.

## In plain language

A prism sorts light by wavelength. We built the complete sorting dial
for the case where light arrives pre-labeled by channel (the diagonal
model): for any collection of wavelength windows — even infinitely many
at once — the dial routes each labeled ray to exactly the right bins,
never leaks a ray between bins, and we machine-checked the
never-leaks claim including the infinite case, where "no leak" means
the routed energy adds up across infinitely many bins to exactly the
energy sent in.

Analogy confidence: 80/100
Breaks down where: real prisms split continuous spectra without labels
— the unlabeled case IS the general spectral theorem, still open here;
and "energy adds up" is convergence in the Hilbert norm, not literal
energy bookkeeping.

## How this connects to the mass gap

`HasMassGap` (PVMIntegration.lean) is stated ABOUT a
`ProjectionValuedMeasure` — until today the repository had theorems
about PVMs but no nontrivially-constructed one. `diagPVM` is the first:
mass-gap statements can now be *instantiated* (a diagonal operator with
`lam` avoiding `(0,Δ)` has a gap by construction — the s588–s604 toy
model can be re-founded on it). On the CPT road, the missing rung
"intertwining ⟹ PVM fixity" can now be PROVED in the diagonal model
(where `E(S)` is explicit), giving the ladder a complete worked
instance while the general case waits on prop-2026-06-15-002 + the
full spectral theorem.

## What should happen next

1. **The calculus tie** `integralBounded (diagPVM b lam) f =
   diagOnBasis b (f ∘ lam)` (~150 LOC predicted) — completes the
   diagonal spectral theorem.
2. **Re-found `MassGapToyModel`** on `diagPVM` (the s588 arc's gap
   statement becomes a `HasMassGap` instance of a real PVM).
3. **CPT ladder, diagonal instance**: prove intertwining ⟹ fixity for
   `diagPVM` — the full ladder worked end-to-end in the model.
4. **pexp horizons at s718**: gap_detector_emits, directive_fail_count,
   manual_metrics_overdue, loop_failclosed_stops (all due next session).
5. **Prediction (calibration hook):** the calculus tie lands in 1
   session at ≤200 LOC; the toy-model re-founding is ≤1 session more.

## Sorry status changes

- None closed (additive construction). Scanner: 7 open, 682 done.

## Session audit

Full `lake build` green (8636 jobs). New module: zero sorrys, zero
project axioms (propext/choice/quot only — no L2-debt inheritance,
since `integralBounded` is not involved). Seven `assert_no_sorry`
guards shipped in-file.

## Files modified

`PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean`
(new, ~460 LOC), `PhysProof.lean` (registration), `.sorry-db`
(attempts).

## Activity log highlights

- `attempt cpt_preserves_mass_gap` — diagonal-spectral-measure scope
- `discovery diagPVM` — the sieve lemma + the no-summability surprise
- `proved diagPVM` — the dial that never leaks
