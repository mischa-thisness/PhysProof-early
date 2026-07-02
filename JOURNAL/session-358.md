# Session 358 — 2026-04-29 (the variable-K bridge: lifting two sanity checks to a single arbitrary-K identity)

## Goal

The active sorry `relu_squaring_of_yarotsky` (NeuralApproximation.lean:1973)
asks for an arbitrary-`K` 2-layer ReLU MLP that approximates `x²` on `[−M, M]`
to error `2^(-2K) · M²`. Sessions 346–348 closed `_k0`, `_k1`, `_k2`, `_k3`
case-by-case — explicit MLPs of width 2, 4, 8 with hand-rolled `Finset.sum`
unrolling. Session 357 found the **mathematical core**:
`plReluSum_scaled_eq_pos_neg_form` — a list-induction identity stating
`M² · plReluSum slope0 terms (|x|/M) = slope0·M·(relu(x)+relu(−x)) + Σⱼ M·jⱼ·(relu(x−tⱼM)+relu(−x−tⱼM))`,
plus two specialization "sanity bridges" for K=1, K=2 confirming the identity
agrees with the `_k2`/`_k3` hand-built MLPs.

The carry-forward target was **Step A**: lift the K=1, K=2 bridges to a single
arbitrary-`K` lemma — a direct specialization of the s357 identity to
`uniformPLApprox K`'s data. This is the prerequisite for Step B (matrix-form
encoding of variable-K MLP), which is what `relu_squaring_of_yarotsky` needs
to retire.

**Outcome:** Step A landed sorry-free in ~70 LOC. Three new public declarations:
`yarotskyTerms`, `uniformPLApprox_eq_plReluSum`, `uniformPLApprox_scaled_pos_neg`.
Build clean. One commit on `main`.

## What we proved

- `yarotskyTerms K : List (ℝ × ℝ)` (def, ~3 LOC) — factored out
  `uniformPLApprox K`'s underlying terms list. The subtle requirement: it
  must match the *exact* shape Lean's elaborator produces from the original
  `Yarotsky.uniformPLApprox` definition's `(j : ℝ)` lambda — namely a `do`-block
  that auto-coerces `List.range` from `List ℕ` to `List ℝ` via `pure ↑a`.

- `uniformPLApprox_eq_plReluSum (K y) :
   Yarotsky.uniformPLApprox K y = Yarotsky.plReluSum (1/2^K) (yarotskyTerms K) y`
  (lemma, 1 LOC). Proved by `rfl`: `yarotskyTerms K`'s definition was crafted
  to definitionally equal the inner terms list of `uniformPLApprox`. This
  required matching the `do let a ← List.range (2^K - 1); pure ↑a` form,
  not just the cleaner `(List.range _).map (Nat.cast)` form.

- `uniformPLApprox_scaled_pos_neg (M hM K x) :
    M² · Yarotsky.uniformPLApprox K (|x|/M)
      = (1/2^K) · M · (relu x + relu(-x))
        + ((yarotskyTerms K).map (fun jt => M·jt.1·(relu(x − jt.2·M) + relu(−x − jt.2·M)))).sum`
  (lemma, ~30 LOC). Direct specialization of `plReluSum_scaled_eq_pos_neg_form`
  to `yarotskyTerms K`. The threshold-non-negativity hypothesis is discharged
  by extracting the natural-number witness `n` from the `do`-block membership
  via `simp only [List.bind_eq_flatMap, List.mem_flatMap, List.mem_singleton,
  List.pure_def]`, then applying `Nat.cast_nonneg`.

The full headline lemma's identity in plain language: for any `K`, the
2-layer MLP that approximates `x²` consists of **one slope0 pair**
`(relu x, relu(−x))` with output weight `M/2^K`, plus **`2^K − 1` offset
pairs** at thresholds `M/2^K, 2M/2^K, …, (2^K−1)M/2^K`, each with output
weight `2M/2^K`. Total `2 · 2^K = 2^(K+1)` hidden units. The session SVG
visualizes this MLP architecture for variable K.

## What we advanced but didn't complete

- **Finset-form variant.** I attempted a `uniformPLApprox_scaled_pos_neg_finset`
  lemma that converts the inner `List.sum` to a `Finset.sum (Finset.range
  (2^K − 1))`. The conversion path is conceptually simple: unfold
  `yarotskyTerms`, apply `List.flatMap_pure_eq_map`, then `List.map_map`,
  then `Finset.sum_range`. In practice the rewrite-pattern-match against
  the do-notation `flatMap (fun a => pure ↑a)` form vs the simpler
  `pure ∘ Nat.cast` form prevented `List.flatMap_pure_eq_map` from firing
  cleanly, and the proof grew unwieldy. Reverted to keep the session
  tight; the Finset-form bridge is a 30-min next-iteration task once
  the do-block ↔ flatMap-pure-cast translation is settled.

- **Matrix-form encoding (Step B).** Not attempted this session. The plan
  for next iteration:
  1. Define `yarotskyMLP_W₁`, `yarotskyMLP_b₁`, `yarotskyMLP_W₂`, `yarotskyMLP_b₂`
     as four explicit matrices over `Fin (2 · 2^K)`.
  2. Use `finProdFinEquiv` (or direct sum-splitting via knot/sign indexing)
     to relate `reluMLP yarotskyMLP K M (fun _ => x) 0` to the RHS of
     `uniformPLApprox_scaled_pos_neg`.
  3. Combine to retire `relu_squaring_of_yarotsky`.

  Estimated 150-300 LOC. The Finset-form variant would simplify Step B
  significantly.

## What worked / what didn't

**What worked.**
- **Direct specialization of the math identity.** The s357 identity was
  designed to take an arbitrary `(slope0, terms)` pair as input. This
  session's win was just *plumbing*: providing `slope0 = 1/2^K` and
  `terms = yarotskyTerms K` to that identity. No new mathematical content;
  pure structural lifting. Proof length: ~30 LOC of tactic glue, not
  hundreds of LOC of fresh case analysis.

- **Match the existing definition's shape.** Rather than defining
  `yarotskyTerms K = (List.range (2^K - 1)).map (fun (j : ℕ) => ...)` (clean
  form, but doesn't match `uniformPLApprox K`'s actual elaborated body), I
  matched the `do let a ← List.range _; pure ↑a` form. The bridge lemma
  `uniformPLApprox_eq_plReluSum` proves by `rfl` — instant validation that
  the shapes line up. This avoided fighting the `List.flatMap_pure_eq_map`
  rewrite pattern.

**What didn't work.**
- **Naive lambda-binder type inference.** My first attempt wrote
  `(fun j => ((2 : ℝ) / 2^K, ((j : ℝ) + 1) / 2^K))` expecting Lean to infer
  `j : ℕ` from `List.range _ : List ℕ`. Instead, Lean sees `(j : ℝ)` in
  the body, infers `j : ℝ`, and inserts an implicit Nat→ℝ cast at the
  list level via `do let a ← List.range _; pure ↑a`. Then `rcases` on
  membership returned a `j : ℝ` witness, not `j : ℕ`. **Fix:** match the
  shape exactly, then extract the natural witness via membership in the
  flatMap-pure form.

- **`positivity` failed on `(j : ℝ) + 1`.** When `j` was wrongly elaborated
  as ℝ (rather than ℕ-cast-to-ℝ), `positivity` had no axiomatic basis to
  conclude `0 ≤ j`. Replaced with explicit `add_nonneg (Nat.cast_nonneg n)
  zero_le_one` after extracting the natural witness.

- **`rfl` doesn't reduce `let`-bindings in goals.** My first
  `uniformPLApprox_eq_plReluSum` proof tried `rfl` against the let-bound
  body of `uniformPLApprox K`. The `let` blocked unification. Switching to
  `unfold` would have unfolded the lets but exposed the do-block. The
  cleaner path was to *re-define* `yarotskyTerms` to match the do-block
  shape, allowing `rfl` to work.

**Considered and rejected.**
- **Refactor `Yarotsky.uniformPLApprox`** to use `(fun (j : ℕ) => ((j : ℝ) + 1) / n)`
  (cleaner, no implicit list cast). This is a level-2 change to a public
  def with downstream consumers (the K=1, K=2 sanity bridges, the `_k1`,
  `_k2`, `_k3` partial retirements). Backwards-compatibility risk too
  high for a session-A lift; deferred to a future cleanup pass.

## Proof patterns discovered

**Pattern: type-ascription-vs-coercion in Lean lambda binders** (session 358,
captured in `pattern` event). When a lambda `(fun j => f (j : ℝ))` has its
binder type unconstrained, Lean's elaborator sees `(j : ℝ)` as a *type
ascription* (j has type ℝ), not as a coercion `Nat.cast j : ℝ` from `ℕ`.
This causes Lean to elaborate `j : ℝ` directly and insert a list-level
`Nat→ℝ` cast at the point of `List.map` application — desugared as
`do let a ← List.range _; pure ↑a`.

**Workaround:** match the shape exactly when bridging. To extract the
natural-number witness from membership in such a list:
```
simp only [List.bind_eq_flatMap, List.mem_flatMap, List.mem_singleton,
           List.pure_def] at hj_mem
rcases hj_mem with ⟨n, _, rfl⟩
-- n : ℕ, j has been substituted for ↑n
```

This pattern is reusable for any future variable-K Yarotsky proof working
with the existing `uniformPLApprox` definition without refactoring it.

## Difficulty calibration

- `relu_squaring_of_yarotsky` Step A (variable-K scaled pos-neg form):
  rated MEDIUM (200-400k tokens), actual EASY-MEDIUM (~200k tokens, 6 build
  iterations on the membership-extraction proof). Once the do-block / type
  inference issue was diagnosed, the lemma fell out of the math identity
  with ~30 LOC of glue.

## Literature

**Yarotsky (2017)** — Dmitry Yarotsky, *Error bounds for approximations
with deep ReLU networks*, Neural Networks 94, 103-114 (2017),
[doi:10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002).
Proposition 2 gives the depth-`K` ReLU squaring approximation with
`2^(-2K) · M²` error on `[-M, M]`. Yarotsky's original construction is
the deep `O(K)` form; this project's headline `relu_squaring_of_yarotsky`
asks for the **width-blowup 2-layer form** with `O(2^K)` hidden units.

**Cybenko (1989)** — George Cybenko, *Approximation by Superpositions of
a Sigmoidal Function*, Math. Control Signals Systems 2, 303-314 (1989),
[doi:10.1007/BF02551274](https://doi.org/10.1007/BF02551274). The original
Universal Approximation Theorem; the 2-layer form is its native architecture.
Yarotsky's depth-`K` construction trades width for depth.

**What formalization revealed.** The `do let a ← List.range _; pure ↑a`
elaboration of a single `(fun j => (jumpAmount, ((j : ℝ) + 1) / n))` lambda
body is invisible in any textbook treatment. Yarotsky's paper writes
"`f(y) = y/2^K + (2/2^K) · Σⱼ relu(y − j/2^K)`" and is done. Lean's elaborator
doesn't permit that level of compression: the type of `j` must be settled
before the list-comprehension can resolve, and a single `(j : ℝ)` ascription
rewires the whole pipeline. This is a clean instance of "formalization forces
explicit attention to elaboration order" — the math is the same, but the
*Lean code* exposes a syntactic seam the paper version hides.

## Formalization insights

**(a) What Lean forced us to be more precise about than any textbook:**

- **Lambda binder elaboration vs. type ascription.** A textbook proof of
  Yarotsky's PL approximant would write the formula and move on. Lean
  forces the question: does `(j : ℝ)` *coerce* a ℕ-typed binder, or does
  it *constrain* an unbound binder to ℝ? The answer is the latter, with
  cascade consequences for the underlying list type. Section 2 of any
  approximation theory paper hides this entirely.

- **`do`-notation desugaring as a hidden infrastructure.** Lean's `do let
  a ← l; pure (f a)` desugars to `l.flatMap (fun a => [f a])`, not directly
  to `l.map f`. The two are equal by `List.flatMap_pure_eq_map`, but only
  after a syntactic rewrite step that doesn't always trigger. This is
  invisible in any informal treatment of `λ` and `map`.

- **`rfl` vs `let`-binding unfolding.** A definition with `let n := ...; let
  h := ...; ...` is *syntactically* a `let` expression, not a flat
  expression. `rfl` on its body doesn't reduce the lets unless asked.
  This forces a choice between (i) writing helper definitions whose body
  matches the let-form exactly (so `rfl` works definitionally) and (ii)
  using `unfold` and absorbing the let-soup into the goal.

**(b) Surprising / counterintuitive:**

- The "math identity" of session 357 was supposed to be the *hard part*.
  Step A — its specialization to variable K — was supposed to be *plumbing*.
  In practice, the plumbing took six build iterations because of the lambda
  type-inference issue. The hard math worked first try. Lesson: with a
  clean abstract identity in hand, the type system is the bottleneck for
  parameterization, not the mathematics.

## In plain language
Picture tracing a smooth curved ramp (the parabola x-squared) using a row of flat rulers, each hinged so it lies flat until a marked point on the track and then tilts upward past it — that hinge behavior is exactly what a ReLU unit does. Earlier sessions built these fans of hinged rulers by hand for 2, 4, and 8 rulers, checking each size on its own. This session wrote one master blueprint that stamps out a fan of any size at once — one central pair of rulers plus a row of hinges spaced evenly along the track, doubling as you demand a finer trace — and proved that this single recipe reproduces exactly the same shapes the hand-built fans had, so no size ever has to be assembled by hand again.
Analogy confidence: 85/100

## How this connects to the mass gap

This session's work pulls the thread on **Wheeler's "It from Bit"**
substrate, not directly on Yang-Mills. The relu_squaring target sits on
the path: `BF gap detector → CertifiedNeuralApprox → multi-layer ReLU
UAT → spectral gap detection by neural network → continuous extension of
the discrete BF gap detector to physical Hamiltonians`. The variable-K
ReLU squaring approximation is the **width-blowup half of Yarotsky's
construction** — the 2-layer form needed to make the neural-net side of
gap detection arbitrarily precise without depth, which matches Cybenko's
original UAT architecture. Once `relu_squaring_of_yarotsky` retires,
`relu_multiplication_of_yarotsky` (already proved, axiom-discharged
against the squaring axiom) becomes axiom-free, which in turn frees
`polynomial_uniform_relu_approximable_via_yarotsky` and
`multivariate_UAT_relu_mlp_certified` from the same chain. The Yang-Mills
side benefits indirectly: the project's `It from Bit ↔ Yang-Mills` triangle
becomes more honest as the It-from-Bit side closes its remaining axioms.

## What should happen next

### Predictions for next session

- **`uniformPLApprox_scaled_pos_neg_finset`** (NeuralApproximation.lean,
  near line 2330): EASY-MEDIUM, ~50 LOC. The conversion from `List.sum
  ((yarotskyTerms K).map f)` to `Finset.sum (Finset.range (2^K - 1)) g`.
  The do-block ↔ `List.map Nat.cast` translation is the only hard part;
  once settled, `Finset.sum_range` closes it. Risk: figuring out the
  right simp lemma sequence to handle the do-block desugaring. 30-60 min.

- **`yarotskyMLP_W₁` etc.** (Step B, matrix-form encoding):
  MEDIUM, ~150-300 LOC. Define four explicit matrices indexed by `Fin (2·2^K)`.
  Use `Fin (2·2^K) ≃ Fin (2^K) × Fin 2` (via `finProdFinEquiv` + a `mul_comm`
  cast) to split the MLP sum into knot × sign. The `Fin 2` part collapses
  via `Fin.sum_univ_two`. Risk: the `Fin` index manipulation may need
  several intermediate helper lemmas. Multi-iteration target.

- **`relu_squaring_of_yarotsky`** retirement: depends on Step B. Once the
  matrix-form encoding equals `M² · uniformPLApprox K (|x|/M)` (Step A
  + Step B), combine with `yarotskyApprox_error_bound_scaled` (already
  proved) to discharge the headline. ~30 LOC composition, but only after
  Step B lands.

### Previous predictions

The session 357 carry-forward predicted "Matrix-form encoding for variable
K" as the next session's primary target. This session attempted Step A
of that two-step plan (variable-K math identity first, matrix encoding
second). Step A is the prerequisite for the matrix-encoding proof; the
forecast for "land variable-K matrix encoding in 1-2 sessions" remains
plausible but tight — Step B is the substantive 150-300 LOC work, and
this session's experience suggests the `Fin (2·2^K)` indexing will have
its own seams.

## Open questions

- **Should `Yarotsky.uniformPLApprox` be refactored to use an explicit
  `(fun (j : ℕ) => ...)` binder?** It would make all downstream proofs
  cleaner (no `List.flatMap_pure_eq_map` dance). It's a level-2 change
  with downstream consumers (the existing K=1, K=2 sanity bridges plus
  the `_k1, _k2, _k3` partial retirements). The cost is ~1 hour of
  cascading edits; the benefit is every future variable-K proof becomes
  ~10 LOC cleaner. Worth proposing for the next housekeeping iteration.

- **Is there a Mathlib lemma `List.flatMap_singleton_eq_map`?** I found
  `List.flatMap_pure_eq_map` (using `pure ∘ f`), but the form
  `l.flatMap (fun a => [f a]) = l.map f` (without `pure`) might be
  more directly usable when the do-block desugaring produces literal
  brackets rather than `pure` calls.

---

## Sorry status changes

- `relu_squaring_of_yarotsky` (NeuralApproximation.lean:1973): unchanged status (open).
  Session 358 added 3 supporting lemmas (`yarotskyTerms`, `uniformPLApprox_eq_plReluSum`,
  `uniformPLApprox_scaled_pos_neg`) — the variable-K bridge that Step B will consume.
  Attempts logged: 5 → 7 (one partial start + one success).

Scanner: 7 open, 778 done (unchanged this session — no sorrys retired, but
3 new sorry-free declarations).

## Session audit (22 dimensions)

**12/22 PASS** | 5 warnings | 2 critical | 3 skipped

PASS: Audit scan, Dependency graph, #lint, Full axiom audit, Environment
replay, Proof metrics, Noncomputable audit, Structure fields, Tautology audit,
Instance sorrys, Citation lint, @[nolint] audit

SKIP: Vacuous declarations, Dashboard YAML, Proof chain

### CRITICAL: Axiom contagion
Contagion: 5 sorry'd defs, 23 downstream poisoned, 8 kernel-poisoned, 1 critical, 0 high | 0/8 milestones affected. Unchanged from briefing.

### CRITICAL: Signature drift
Signatures: 4326 tracked, no drift detected since 2026-04-29T17:29:14.

### WARNING: Sorry docs
Docs: 9/13 sorrys documented (69%). 4 missing. Unchanged this session.

### WARNING: @[csimp] scan
3 compiler-trust declarations. native_decide uses: 164. Unchanged.

### WARNING: Import hygiene
225 files, 889 imports. Nuclear ('import Mathlib'): 44. Unchanged.

### WARNING: Vacuous axioms
1 structure with 3 bare Prop fields, 0 tainted done. Unchanged.

Manual observations:
- Build clean across 8529 jobs.
- One commit on `main`, atomic.
- New SVG `JOURNAL/session-358.svg` passes smoke validator (1 SVG clean).

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean` (+74 lines)
- `JOURNAL/session-358.svg` (new file, hand-composed 900×300)
- `JOURNAL/session-358.md` (this file)

## Activity log highlights

- session_start: PROOF regime, attackable=1, target=relu_squaring_of_yarotsky
- strategy: Step A — generalize s357 sanity bridges via direct specialization
- decomposition:variable-K-scaled-pos-neg-list (attempt #6, partial)
- (6 build iterations chasing lambda type elaboration & do-block desugaring)
- decomposition:variable-K-scaled-pos-neg (attempt #7, success)
- discovery: Step A landed sorry-free
- pattern: type-ascription-vs-coercion in Lean lambdas
- commit `46d60674`: session 358 step A: variable-K scaled pos-neg form for uniformPLApprox
