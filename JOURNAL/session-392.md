# Session 392 — 2026-05-01 (Phase C headline retires: Yarotsky 2-layer ReLU MLP)

## Goal

`make loop-start` opened in PROOF regime with 1 attackable target —
`relu_squaring_of_yarotsky` (RED, 7 attempts, the longest single-target
arc in the project: session 346 → session 391). The carry-forward
(items 4, 6, 7, 11, 22) all pointed to the same composition: build
**PL interpolant uniqueness**, derive `uniformPLApprox K = yarotskyApprox K`
on `[0, 1]`, retire the headline. With s392 carrying ~15h of bridge
work in hand (s383–s391 closed `_at_zero`, `_at_one`, `_at_first_knot`,
`_at_last_inner_knot`, the variable-K `_at_knot K j`, the affine
identity for `uniformPLApprox`, and the K=1 specific `yarotskyApprox`
subinterval lemmas), the structural decomposition was finally
convergent enough to close in a single iteration.

The session retired the headline.

## What we advanced

Three new theorems (95 + 30 + 33 LOC) plus the headline retirement.
All in `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`.

### Tier 1 — `Yarotsky.yarotskyApprox_affine_on_subinterval`

Variable-K closed form for the recursive Yarotsky approximant:

```
yarotskyApprox K y = ((2j+1)/2^K)·y − j(j+1)/4^K
```

for `j ∈ {0, …, 2^K − 1}` and `y ∈ [j/2^K, (j+1)/2^K]`.

Induct on K via `yarotskyApprox_succ_recursion`. Two cases:

  - **Case A** (`j+1 ≤ 2^K`, subinterval ⊂ `[0, 1/2]`):
    `tooth y = 2y` from `tooth_on_left_dyadic_subinterval` (s389).
    IH at depth K with same j. Algebra closes via `field_simp + ring`.
  - **Case B** (`2^K ≤ j < 2^(K+1)`, subinterval ⊂ `[1/2, 1]`):
    `tooth y = 2 − 2y` from `tooth_on_right_dyadic_subinterval` (s389).
    IH at depth K with reflected index `j' = 2^(K+1) − j − 1`.
    Algebra closes after bridging `4^K = 2^K · 2^K`.

Subsumes `yarotskyApprox_one_on_{left,right}_dyadic_subinterval`
(s390, K=1 confirming instances). Pairs with the s384
`uniformPLApprox_affine_on_subinterval` analogue.

### Tier 2 — `uniformPLApprox_eq_yarotskyApprox_on_subinterval`

Direct equality `uniformPLApprox K y = yarotskyApprox K y` on
`[j/2^K, (j+1)/2^K]`. Both functions affine with the **same** closed
form ⇒ pointwise equal. ~3 line proof composing the two affine
identities.

### Tier 3 — `uniformPLApprox_eq_yarotskyApprox_on_unit_interval`

Pointwise equality on `[0, 1]`. For `y ∈ [0, 1)`, locate the dyadic
subinterval via `Nat.floor (y · 2^K)` clamped to `[0, 2^K − 1]`,
apply Tier 2. For `y = 1`, fall back to the rightmost knot
(`uniformPLApprox_eq_yarotskyApprox_at_knot K (2^K)`, s386).

### Headline — `relu_squaring_of_yarotsky` retires

```lean
theorem relu_squaring_of_yarotsky (M : ℝ) (k : ℕ) (hM : 0 < M) :
    ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin 1) ℝ) (b₁ : Fin m → ℝ)
      (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ),
      ∀ x : ℝ, |x| ≤ M →
        |reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0 - x^2| ≤ 2^(-(2 * k : ℤ)) * M^2
```

Composition (no new heavy infrastructure):

  reluMLP yarotskyMLP_W₁ yarotskyMLP_b₁ yarotskyMLP_W₂ yarotskyMLP_b₂ x
  =  M² · uniformPLApprox k (|x|/M)         [yarotskyMLP_apply_eq_uniformPLApprox, s358]
  =  M² · yarotskyApprox k (|x|/M)          [today's bridge, on |x|/M ∈ [0,1]]
  ≤  M² · 4^(-k) = 2^(-2k) · M²             [yarotskyApprox_error_bound_scaled, s346]

The headline declaration moved from line 2811 to after
`yarotskyMLP_apply_eq_uniformPLApprox` (line 4347) to satisfy Lean's
top-down dependency requirement on the `yarotskyMLP_*` matrix
definitions. The original section header now carries a brief stub
pointing forward.

Four new `assert_no_sorry` guards added (the three Tier theorems +
the headline).

## Calibration

Predicted roughly 3 hours for the bridge stack composition. Actual: ~25
minutes from `make loop-start` to commit `1b6ab8ce`. The under-spend
is calibrated by recognizing that **all the structural work was done
in s383–s391**: today was a composition session, not a discovery
session. The carry-forward correctly identified the convergent path
(item 11: "composition of `_at_knot K j` (knot-value agreement) +
interpolant uniqueness + continuity of both sides"). Heartbeat 142's
"the headline is now one error-bound theorem away" was correct;
heartbeat 144's bridge-stack pivot landed; today applied them.

The single proof attempt that bounced (the affine subinterval proof,
3 build-error iterations) was Lean elaborator friction not mathematical
content: (1) `induction K generalizing j` didn't generalize `y`,
`h_left`, `h_right`; switched to ∀-quantified induction. (2) `omega`
couldn't infer `2^(K+1) ≥ 1`; supplied `Nat.one_le_two_pow` hint.
(3) `nlinarith` couldn't multiply through `2*y ≤ (j+1)/2^K`; supplied
flat-form `(le_div_iff₀ h_pow_K1_pos).mp` translations. (4) `ring`
couldn't reconcile `4^K` with `2^K · 2^K`; supplied explicit
`(4 : ℝ) = 2 * 2` lemma. Each fix was 1 line.

Rated: TRIVIAL composition · MEDIUM Lean elaboration. Total spend ~2k
tokens, well under the EASY 50–100k floor. KEEP TRYING was the right
verdict over the 8-session arc.

## Literature

- Yarotsky 2017, *Neural Networks* 94, 103–114, "Error bounds for
  approximations with deep ReLU networks." Proposition 2 on p.106
  states the exponential error rate `O(M² · 2^(-2k))` for x²
  approximation by 2-layer width-`O(2^k)` ReLU MLPs. **Today closed
  the constructive Lean version of this proposition**, with the
  same hidden-unit count (`2 · 2^k`, matching Yarotsky's `O(2^k)`).
  DOI 10.1016/j.neunet.2017.07.002.
- Cybenko 1989, *MoCSS* 2, 303–314, "Approximation by superpositions
  of a sigmoidal function." The classical UAT predates Yarotsky's
  rate result; Yarotsky strengthens UAT from existence to explicit
  exponential rate, and PhysProof's `relu_squaring_of_yarotsky_deep`
  + today's 2-layer retirement carry both forms sorry-free.
- The PL-interpolant uniqueness pattern matches the classical
  Schoenberg cardinal-spline framework (Schoenberg 1969, *J Approx
  Theory* 2). Today's `uniformPLApprox_eq_yarotskyApprox_on_unit_interval`
  is the depth-K specialization for the dyadic Yarotsky lattice.

## Open Questions

1. **Generalized PL-to-2-layer encoding lemma**. The carry-forward
   originally pointed to a *general* PL-to-2-layer encoding (any 1D
   continuous PL function with `n` breakpoints in `[a, b]` is a
   2-layer ReLU MLP with `O(n)` hidden units). Today's retirement
   used the *specific* Yarotsky encoding via `yarotskyMLP_*`. A
   general lemma would unblock other constructive UAT proofs (e.g.
   Cybenko-style for arbitrary continuous targets via PL
   approximation). ~150–250 LOC, MEDIUM. Not blocking anything in
   the current pillar set.

2. **The pattern's third confirmation**. PhysProof has now needed
   PL-interpolant identification three times: knot-value (s385),
   affine-on-subinterval (today, both sides), full equality (today).
   The structural shape is: define an explicit construction via
   plReluSum, define a recursive construction via tooth iteration,
   prove they agree on the relevant interval. This is now a proper
   pattern, not a coincidence.

3. **Statement-level findings (3 remaining)**. After today's closure,
   the only "open" sorrys are 3 statement-level findings (not proof
   targets — they need *reformulation*) plus 3 paper-§8 permanent
   admissions. The autonomous loop is now at HOUSEKEEPING regime
   (regime-detect.py classification). Next iteration should either
   work the doc-freshness drift signal or land at the natural seam.

## Session audit

- ✅ Build clean: 8532 jobs, no errors (one warning: `push_neg`
  deprecation suggestion, non-blocking).
- ✅ Three commits landed atomically:
  - `8742ff23` Tier 1: `yarotskyApprox_affine_on_subinterval`
  - `5f93bed5` Tier 2 + 3: subinterval + unit-interval equality
  - `1b6ab8ce` Headline: `relu_squaring_of_yarotsky` retires
- ✅ Four `assert_no_sorry` guards added at end of file.
- ✅ No new axioms (zero `axiom` keywords introduced).
- ✅ No new sorrys.
- ✅ `relu_squaring_of_yarotsky` is now sorry-free in BOTH the deep
  form (s346 `_deep`) AND the natural 2-layer form (today).

## Honest count delta

- Open: 7 → 6 (relu_squaring_of_yarotsky moves from open to done).
- Genuine: 693 → 696 (three new theorems all in the genuine bucket).
  - `Yarotsky.yarotskyApprox_affine_on_subinterval` (genuine).
  - `uniformPLApprox_eq_yarotskyApprox_on_subinterval` (genuine).
  - `uniformPLApprox_eq_yarotskyApprox_on_unit_interval` (genuine).
  - `relu_squaring_of_yarotsky` body now real composition (was sorry).
- Specified: 20 (unchanged).
- Axiom-discharged: 66 (unchanged).
- Vacuous: 1 (unchanged).
- Stuck: 3 → 3 (only paper-§8 permanent admissions remain stuck).

## Pillar status

The Phase C 2-layer width-blowup gap (named in s346 docstring as the
remaining Lean-engineering deficit) is now closed. The
`relu_squaring_of_yarotsky` is the natural Yarotsky 2017 Proposition 2
in 2-layer form. Both forms (deep and 2-layer) are now sorry-free.

The neural-approximation infrastructure is now complete enough that
**any future "approximate target via 2-layer ReLU MLP with explicit
error bound" target reuses the bridge stack and the
`yarotskyMLP_apply_eq_uniformPLApprox` matrix encoding** without
needing to rebuild the PL interpolant theory.

This was the longest single-target arc in the project (session 346
through session 392, ~46 sessions, 11 proof iterations on the
headline alone).

## Connections

- Yarotsky's 2017 result is one of two foundational rate theorems for
  ReLU networks (the other being Cybenko's universal approximation,
  s347 `multivariate_continuous_to_shallow_relu_uat_axiom`). PhysProof
  now formalizes Yarotsky in two architectures (deep + 2-layer width-
  blowup) — the project is one of the few formalizations carrying
  *constructive* rate bounds for neural approximation, not just
  existence theorems.
- The `uniformPLApprox = yarotskyApprox` bridge is the third instance
  of the *constructive infrastructure compounds* pattern (heartbeat
  130, AWARENESS s257, s306 In-Verse Elephant): independently-built
  explicit and recursive constructions merge via algebraic
  identification on a common lattice. The pattern generalizes.
- The `yarotskyMLP_apply_eq_uniformPLApprox` matrix encoding (s358)
  + today's bridge gives a complete *kernel-checked* construction of
  Yarotsky's PL approximant as an explicit ReLU MLP. This was the
  Phase C iter 5 (s346) carry-forward; finally landed today.

## Carry-forward (next iteration)

1. **Statement-level findings (3 remaining)** — reformulation work,
   not proof. `clebschGordanDecomp_unconditional` needs Nonempty
   strengthening. `KraftInequalityHolds.placeholder_unconditional`
   needs the programs ≃ S length-preservation hypothesis.
   `truncation_eigenvalue_upper_bound_unconditional` needs lam to
   bind to the k-th eigenvalue, not just exist as a real. PR-grade
   work, not autonomous-loop work.
2. **Doc-freshness drift** (HOUSEKEEPING signal active). Next loop
   iteration enters HOUSEKEEPING regime; should run
   `make freshness REPAIR=1` and inspect the output.
3. **Headline-class candidates** for the next pillar arc. The
   `relu_squaring_of_yarotsky` retirement closes the only outstanding
   item in the neural-approximation track. Active pillar
   (`yang-mills`) is SHAPED — phase transition to next pillar
   (likely Riemann or AWARENESS) is the natural arc shape.

## Reference

- Heartbeat 142 — "the headline is now one error-bound theorem away"
  (correct prediction; the bridge stack closure was the missing
  piece).
- Heartbeat 143 — "PL interpolant uniqueness lemma named as next
  bottleneck" (correct prediction; today's `_on_subinterval` +
  `_on_unit_interval` realize that lemma).
- Heartbeat 144 — "the bridge stack made the closure loop-tractable.
  The frame was wrong" (correct; today retired in 1 iteration of
  composition rather than the multi-session focused block predicted
  in heartbeat 100).
- Yarotsky 2017 reference: section docstring of `relu_squaring_of_yarotsky`.

## In plain language
Picture tracing a smooth stone archway (the parabola x-squared) with a chain of tiny straight sticks laid end to end. Two workshops built that chain by completely different methods: one by folding a strip in half again and again to stamp out ever-finer zigzag teeth, the other by piling up a stack of plain straight ramps. This session proves that on every little segment the two chains land in exactly the same place, so they are secretly the same object. And because each doubling of the sticks quarters the gap between the zigzag and the true arch, adding more of them (a wider neural network) pins the parabola down to within a guaranteed, shrinking error.
Analogy confidence: 88/100
