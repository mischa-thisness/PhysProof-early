# Session 348 — 2026-04-29

## Goal

Iteration 1 of the autonomous loop. Briefing classified PROOF regime
with 4 attackable RED targets (3 of them statement-level findings from
session 347, the fourth a multi-iteration structural target). Build
arrived broken (1 stylelint error in StonesTheorem.lean). Plan: fix
the build first, then advance the most concrete proof target — the
`relu_squaring_of_yarotsky_k3` partial retirement, which the s347
carry-forward named explicitly as the "natural next" along the
`_k0 → _k1 → _k2 → _k3 → ...` series.

**Outcome:** Build green again; 1 partial retirement landed sorry-free
(`relu_squaring_of_yarotsky_k3`, ~220 LOC, foundational axioms only); 1
helper lemma lifted public (`relu_pos_neg_offset`, used inline in `_k2`
and now reused 3× in `_k3`, plus available for future `_k4+`). The
3 statement-level targets (Kraft, truncation, Clebsch) deferred —
they need PR-grade reformulation, not autonomous-loop work.

## What we proved

- **`relu_pos_neg_offset`** (helper, lifted public) — for any
  threshold `c ≥ 0`, `relu(x − c) + relu(−x − c) = relu(|x| − c)`.
  The companion to the existing `relu_add_relu_neg` (which is the
  `c = 0` special case). Used 3× in `_k3`'s pos-neg pair collapse.

- **`relu_squaring_of_yarotsky_k3`** (partial retirement, sorry-free)
  — the `k = 3` case of the main `relu_squaring_of_yarotsky` target.
  Construction: an 8-hidden-unit 2-layer ReLU MLP whose output equals

  ```
  M/4 · |x| + M/2 · relu(|x| − M/4)
            + M/2 · relu(|x| − M/2)
            + M/2 · relu(|x| − 3M/4)
  ```

  This equals `M² · g₃(|x|/M)` for the piecewise-linear `g₃` that
  interpolates `y²` exactly at the 5 knots `0, 1/4, 1/2, 3/4, 1`.
  The proof closes via a 4-case split on the subinterval `|x|`
  lies in. Each case factors `MLP(x) − x²` as a quadratic with
  zeros at the case boundaries, and AM-GM caps the product at
  `M²/64 = 2^(-(2·3)) · M²`. Depends on axioms `[propext,
  Classical.choice, Quot.sound]` only — no project-specific axioms,
  no sorry.

- **Build fix** — two stylelint errors in StonesTheorem.lean
  blocking the cold build: (a) docstring at L2385 closing on its
  own indented line `    -/` instead of joined onto preceding text;
  (b) `show` at L2412 was changing the goal (from
  `Dense (⊤ : Submodule ℂ H).carrier` to `Dense (Set.univ : Set H)`)
  rather than just rewording — replaced with `change`. Build clean
  after fix (8528 jobs).

## What we advanced but didn't complete

* **`relu_squaring_of_yarotsky`** (the headline). The partial-retirement
  series now reaches `_k3`. Pattern is confirmed to scale: at depth `k`
  the MLP needs `2^(k+1)` hidden units (ReLU pos+neg pairs at `k+1`
  thresholds `0, M/2^k, 2M/2^k, ..., (2^k − 1)M/2^k`); the proof is a
  `2^k`-case split, each case factors error as a quadratic with zeros
  at case boundaries, AM-GM caps the product at `M²/2^(2k)`. The
  general PL-to-2-layer encoding (any continuous PL function on `[a, b]`
  with `n` breakpoints is exactly a 2-layer ReLU MLP with `O(n)` hidden
  units) remains the structurally cleaner closure of the headline —
  estimated ~200–300 LOC, multi-iteration. The partials make the
  scaling explicit and provide concrete instances for any future
  PL-encoding need at fixed `k`.

* **The 3 statement-level findings** (Kraft, truncation, Clebsch) all
  remain open in the same shape s347 found them. Each needs PR-grade
  statement reformulation rather than proof effort:
  * Kraft: hypothesis `∃ _f : programs → S, True` is too weak to
    rule out a counterexample (any function works). Need
    length-preserving + injective.
  * Truncation: conclusion `∃ (lam : ℝ), lam = (some expression)` is
    trivially provable by `⟨expression, rfl⟩` — no actual constraint
    on `lam`. Need to bind `lam` to a spectrum element.
  * Clebsch: target asks for `Nonempty (ClebschGordanEquivariantIso
    j1 j2)` where the iso is declared `opaque ... : Type` without a
    body. Requires either (a) Mathlib's SU(2) Lie group + Wigner D
    + Clebsch-Gordan coefficient infrastructure (~500-1000 LOC,
    multi-iteration), or (b) reformulation to a different target type.
    Not autonomous-loop work.

## What we noticed

* **Pattern confirmed scalable but with diminishing returns.** The
  `_k3` proof followed the `_k2` template mechanically — the only
  novelty was the 4-case split (vs `_k2`'s 2-case) and the additional
  pos-neg-pair collapses (3 instead of 1). Lifting `relu_pos_neg_offset`
  public made the case-handling cleaner. Each successive `_k(N)` would
  bring the same shape with `2^N`-fold case multiplication — at `_k4`
  this becomes 16 hidden units × 8 cases × 8 case-arms (32 relu
  evaluations to replace), a substantial mechanical transcription
  with no new mathematical content. The right next move is the general
  PL-to-2-layer encoding, not `_k4`.

* **Width-vs-depth as a bit-cost separation.** `relu_squaring_of_yarotsky_deep`
  (closed in s346) achieves the same `2^(-2k) · M²` bound with `O(k)`
  ReLU units in `O(k)` depth (3 units per layer × `k` layers). The
  2-layer width-`O(2^k)` form (this `_kN` series) is exponentially
  worse for the same precision. A clean Lean-checked instance of the
  depth-vs-width separation that motivates deep learning theory.
  The session SVG renders this directly: each bit of resolution `k`
  forces 4× more hidden units in the 2-layer form vs +1 layer in
  the deep form.

* **The Effort Protocol RED verdict on statement-level findings is a
  blunt instrument.** All 3 of the statement-level targets are flagged
  RED (KEEP TRYING) but the right action on them is *not* more proof
  attempts — it's reformulation, which is contract-changing work that
  belongs in a PR with review. Heartbeat 136 (s347) already noted this
  gap: the regime classifier doesn't distinguish "tractable proof
  target" from "open sorry awaiting reformulation". Until the briefing
  composer learns to read attempt-log fail reasons starting with
  "STATEMENT" or "ARCHITECTURE-BLOCKED" and route them to a separate
  bucket, these will keep showing up RED.

## In plain language
Picture tracing a smoothly curved arch (the parabola y = x²) with a run of straight wooden planks laid end to end, pinned to the true curve at evenly spaced nails — here five nails at 0, a quarter, a half, three-quarters, and the end. Each plank is built by stacking hinged flaps that lie flat until a threshold and then tilt up (that is what a ReLU unit is), and this session bolts together an eight-flap version and proves the resulting zigzag outline never strays from the real arch by more than a guaranteed tiny gap. It also shows the cost of this flat, side-by-side layout: every time you want to halve the gap by adding a finer set of nails, you have to quadruple the number of flaps — whereas a stacked, layered build would only need one more layer for the same sharpening.
Analogy confidence: 84/100

## What should happen next

1. **`relu_squaring_of_yarotsky_k4`** — natural mechanical next, but
   diminishing returns. 16 hidden units, 8-case proof. Only worth
   doing if the briefing in iter N+1 explicitly targets this as
   ranked work; otherwise prefer the general PL-to-2-layer encoding.

2. **General PL-to-2-layer encoding lemma** — the structurally clean
   close. Prove: any continuous piecewise-linear function on `[a, b]`
   with `n` breakpoints `x_0 < ... < x_n` and slopes `s_0, ..., s_{n-1}`
   is exactly representable as a 2-layer ReLU MLP with `≤ 2(n+1)`
   hidden units (1 ReLU pair per breakpoint + 1 for the initial slope).
   Construction: `f(x) = f(a) + s_0 · relu(x - a) - 0 · relu(-x + a)
   + Σ_k Δs_k · relu(x − x_k)` where `Δs_k = s_k − s_{k-1}`. Apply to
   `Yarotsky.yarotskyApprox k` (whose breakpoints are `j/2^k` for
   `j = 0, ..., 2^k`) to close `relu_squaring_of_yarotsky` in one
   stroke. Estimated ~200–300 LOC; multi-iteration MEDIUM-HARD.

3. **Mathlib PR draft for `relu_pos_neg_offset`** — small, generic,
   reusable utility. Could be paired with the s345 carry-forward
   sub-lemma family (`continuous_uncurry_unnormalized_rayleigh`, etc.)
   into a single Mathlib PR for general utility lemmas not specific
   to PhysProof.

4. **Statement reformulation pass** for the 3 stage-0 findings —
   PR-grade work. Defer to a Mischa-supervised session, not the
   autonomous loop.

5. **Cosmology_gravity benchmark extension** (Play 2 from briefing) —
   smallest non-`other` domain at 20 experiments. Adding 3-5 more
   would balance the empirical-grounding heatmap. Pattern-proven
   work (sessions 261-265 delivered 5 files this way).

## Literature

* Yarotsky, *Neural Networks* 94 (2017) 103–114, Proposition 2 — the
  origin of the deep ReLU MLP construction this series of partials
  approximates in 2-layer form.
* Hall, *Lie Groups, Lie Algebras, and Representations* Theorem 4.18
  (Clebsch-Gordan for SU(2)) — referenced by `clebschGordanDecomp_unconditional`.
* `relu_squaring_of_yarotsky_deep` (proved s346 iter 5) — the
  width-efficient companion to this series.
* `relu_squaring_of_yarotsky_k0/k1/k2` (proved s346/s347) — the
  preceding partials in the series this session extended.
* `Yarotsky.yarotskyApprox`, `Yarotsky.yarotskyDeepMLP` — the
  general infrastructure in `namespace Yarotsky` that the deep form
  composes through.
