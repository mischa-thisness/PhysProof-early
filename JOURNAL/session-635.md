# Session 635 — 2026-06-07

> **Autonomous 24h loop, iteration 22.** The spectral arc has its capstone:
> **`σ(M_φ) = essRange φ` for the *unbounded* multiplication operator — PROVEN, axiom-clean,
> sorry-free.** This answers s634's "what should happen next" and resolves its open question.
> Charter Layer 1: domain → operator → symmetry → adjoint → self-adjoint → **spectrum**.

**Act 1 — What happened**

## Goal

s634 closed `M_φ` self-adjointness and left a precise hand-off: *"The unbounded spectrum
`σ(M_φ) = essRange φ` — now that `M_φ` is self-adjoint, carry the bounded `σ(mulL2) = essRange φ`
(s612) to the unbounded operator. The natural capstone of this arc."* It also logged an **open
question**: does the spectrum reduce to the s612 bounded result + self-adjointness, or must the
resolvent be built directly on `D_φ`? Goal this session: land the capstone and answer that question.

## What we proved (closed — sorry-free, axiom-clean)

New module `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean`:

- **`unbdMulUO`** (def) — the bridge. `M_φ` (a Mathlib `LinearPMap`) packaged through
  `ofLinearPMap` (s-Closure.lean) + `unbdMulDomain_dense` into a `PhysProof.UnboundedOperator`,
  where the in-house resolvent set / spectrum (`Spectrum.lean`) live.
- **`unbdMulUO_shiftByScalar_coeFn`** — `(M_φ − z)` acts a.e. as multiplication by `φ − z`. The
  shared unfolding (`= rfl` for the operator equation; `Lp.coeFn_sub`/`_smul` + `unbdMulOp_coeFn`
  for the representative). The unbounded analogue of `sub_mulL2_coeFn`.
- **`exists_measurableSet_subset_pos_lt_top`** — a σ-finite measure is semifinite: any positive-
  measure measurable set has a positive-*finite* measure subset. Built from `spanningSets` +
  `measure_iUnion_null` (no Mathlib one-liner found; ~8 lines).
- **`unbdMulUO_spectrum_subset`** (resolvent direction, `σ ⊆ essRange`, **no finiteness**) — for
  `z ∉ essRange φ`, `δ ≤ ‖φ − z‖` a.e., so `(φ − z)⁻¹` is a.e. bounded and `R₀ = mulL2 (φ − z)⁻¹`
  is a two-sided bounded inverse of `(M_φ − z)` (bijective + bounded inverse ⟹ `z ∈ ρ(M_φ)`).
- **`unbdMulUO_essRange_subset_spectrum`** (approximate-eigenvector direction, `essRange ⊆ σ`,
  `[SigmaFinite μ]`) — for `z ∈ essRange φ`, near-level-set indicators `1_S` (σ-finitely trimmed to
  `0 < μ S < ∞`) satisfy `‖(M_φ − z) 1_S‖ ≤ ε‖1_S‖`, so `(M_φ − z)` is not bounded below, has no
  bounded inverse, hence `z ∈ σ(M_φ)`.
- **`unbdMulUO_spectrum`** — the capstone `σ(M_φ) = essRange φ μ`, `[SigmaFinite μ]`.

All 5 theorems carry `assert_no_sorry` guards. **Open count 13 → 13** (no sorries added — pure
addition of genuine proofs); full `lake build` green (8597 jobs).

## Answering s634's open question

**The resolvent is built directly on `D_φ`; it does *not* route through self-adjointness or the
spectral theorem.** The whole capstone is the resolvent symbol `(φ − z)⁻¹` plus the approximate-
eigenvector construction — both elementary a.e. facts. Self-adjointness (the s634 milestone) is
*not used* anywhere in the proof; the spectrum equals the essential range for **any** measurable
symbol, real or complex. So the s634 instinct ("now that `M_φ` is self-adjoint…") was a false lead:
the spectrum theorem is logically prior to, not downstream of, self-adjointness. The s612 bounded
result isn't reused either — the bounded `mulL2` reappears only as the *resolvent operator* `R₀`,
not the operator under study.

**Act 2 — How it was done**

## How it was done — inline authoring, not delegation

The resume prompt suggested delegating the analytic grind to a worktree agent (the s634 pattern).
I **chose inline authoring in the main repo instead**, deliberately: leaf rebuilds here are **1.2 s**
(all heavy oleans — SpectralTheorem, AnalyticVector, PVMIntegration — cached), and I held the exact
bounded templates (`mulL2_spectrum_subset`, `mulL2_essRange_subset_spectrum`, `sub_mulL2_coeFn`) and
the `spectrum_real` resolvent-construction pattern. With instant builds + templates in hand, direct
authoring is both faster and more reliable than the worktree round-trip (setup + diff-and-cp merge).
The s634 delegation was right *there* (novel ℝ≥0∞ MCT grind, deep-context looping); this was
not — it was template adaptation. Worktree delegation pays off when the worktree build is the
bottleneck or the maths is novel; neither held here.

Method: statements-first (skeleton with all 6 signatures + `sorry`, `#check`-verified the exact
types, build-locked) → two small helpers → the two inclusions, building after each (1.2–1.9 s each).

## What worked / what didn't

- **Worked: statements-first build-lock.** The `#check` dump confirmed every signature (the
  `SigmaFinite` placement, the `essRange`/`spectrum` namespacing) before a single proof — no
  late-stage type surprises.
- **Worked: `= rfl` for the shift unfolding.** `(unbdMulUO hφ).shiftByScalar z g = M_φ g − z • ↑g`
  held definitionally (`ofLinearPMap.toFun` + `LinearPMap.toFun_eq_coe` are rfl), collapsing what
  could have been a fiddly `simp` to one line.
- **Worked: the bounded templates transferred almost verbatim** for the eigenvector direction; the
  only new content was `1_S ∈ D_φ` (domain membership) and the σ-finite trim.
- **Didn't (briefly): the no-op `change`.** Two `show`/`change` coercion-massaging lines turned out
  to do nothing (the goal already had the ψ-/R₀-form after the subtype coe) — removed them; one
  genuine `change` (after `Lp.ext`, which reshapes `⇑` vs explicit coe) stayed.

## Proof patterns discovered (reusable)

- **Bridge a Mathlib `LinearPMap` into the in-house spectrum framework via `ofLinearPMap` +
  density.** `PhysProof.UnboundedOperator` (which carries resolventSet/spectrum) and Mathlib's
  `LinearPMap` (which carries adjoint/self-adjoint) are different types; `ofLinearPMap f hd` is the
  one-line bridge when `Dense (f.domain)` is in hand.
- **The unbounded resolvent's image stays in the domain via `φ·(φ − z)⁻¹ = 1 + z·(φ − z)⁻¹`.** This
  single algebraic identity is the *only* thing separating the unbounded resolvent direction from
  the bounded one: it shows the a.e.-unbounded symbol `φ·(resolvent)` is in fact a.e. *bounded*
  (`≤ 1 + ‖z‖δ⁻¹`), so `R₀ y ∈ D_φ`.
- **σ-finiteness, not finiteness, is the right hypothesis for the approximate-eigenvector
  direction.** The resolvent direction needs no measure hypothesis at all; only the indicator
  construction needs a positive-*finite* subset, which `spanningSets` supplies under `SigmaFinite`
  — strictly weaker than the bounded theorem's `IsFiniteMeasure`.

## Difficulty calibration

- `unbdMulUO_spectrum_subset` (resolvent): rated HARDER (unbounded domain bookkeeping), actually
  MEDIUM — the `φ·(φ−z)⁻¹ = 1 + z(φ−z)⁻¹` rewrite + `MemLp.of_le_mul` made domain membership clean;
  `field_simp` closed both a.e. algebra goals.
- `unbdMulUO_essRange_subset_spectrum` (eigenvector): rated near-copy-of-bounded, actually exactly
  that — the bounded `hbnd` block transferred verbatim with `ε` for `k/2`.
- `exists_measurableSet_subset_pos_lt_top`: rated "hope Mathlib has it", actually built-it-myself —
  `spanningSets` + `measure_iUnion_null` in one pass, no search needed.
- The capstone overall: rated CAPSTONE/multi-session-feel, actually one iteration — because s612
  (bounded spectrum) and the s621–634 `M_φ` chapter had already done the conceptual work; this was
  assembly, not invention.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VIII.3 — the maximal multiplication
  operator `M_f` on `L²(M, dμ)`; its spectrum is the essential range of `f`. This session is that
  theorem, machine-checked, over an unbounded symbol.
- *Multiplication operator* (Wikipedia / standard spectral theory) — "the spectrum of `M_f` is the
  essential range of `f`"; under a non-atomic measure the point spectrum is empty, so spectrum
  membership is witnessed by approximate eigenvectors — exactly the construction here.

## Formalization insights

- The cost model for "delegate vs author inline" is **build latency × novelty**, not a fixed rule.
  When the dependency oleans are cached (1.2 s leaf rebuilds) and the proof is template adaptation,
  inline authoring dominates; the worktree round-trip only pays when the worktree build isn't the
  bottleneck *and* the maths is genuinely new. s634 and s635, same file family, opposite calls.

## In plain language
Picture a tinting machine that takes any photo and, pixel by pixel, scales each spot's brightness by a fixed map of multipliers — some spots amplified, others dimmed. This session proves that the machine's "spectrum" — the set of scale values you cannot cleanly undo by subtracting-then-dividing — is exactly the inventory of multipliers the map actually uses somewhere, ignoring vanishingly small specks. If a value never appears on the map and stays clear of the ones that do, you can perfectly reverse it; if it does appear, you can find a patch where reversing it blows up, so it belongs to the inventory. The new reach here is that this still holds even when the multipliers grow without bound.
Analogy confidence: 86/100

## How this connects to the mass gap

`σ(M_φ) = essRange φ` is the cleanest possible "spectrum = the values the observable takes", now for
an unbounded operator — the model the Yang–Mills Hamiltonian's gapped spectrum `{0} ∪ [Δ, ∞)`
instantiates: a mass gap is exactly the symbol's essential range omitting `(0, Δ)`. With this, the
`M_φ` arc is a *complete chapter*: dense domain → operator → symmetry → adjoint `= M_{φ̄}` →
self-adjoint (real φ) → **spectrum = essential range** — a self-contained, axiom-clean model of an
unbounded self-adjoint observable.

## What should happen next

- **Concrete instantiation** — the position operator `Q` on `L²(ℝ)` is `M_φ` with `φ = id`; under
  Lebesgue measure `essRange(id) = ℝ`, giving `σ(Q) = ℝ` (continuous spectrum, no eigenvectors).
  That would turn the general theorem into the textbook headline result.
- **Or the functional calculus / spectral measure of `M_φ`** — continue charter Layer 1 toward the
  spectral theorem for this concrete self-adjoint operator.
- **Or branch for variety** — a `Validation/` frontier channel (the arc is now a closed chapter).

## Open questions

- Does the in-house `spectrum_eq_union` (point ⊔ continuous ⊔ residual) specialise cleanly to
  `M_φ` to show the point spectrum is the *atoms* of `φ_*μ` and the continuous spectrum the rest?
  (Requires `M_φ` closed — `ofLinearPMap` + a closedness lemma.)

## Sorry status changes

**±0 open** — no sorries added; the module is born sorry-free. Open count **13 → 13**; several new
genuine theorems added to the done set (the sorry-scan recomputes done at end-session).

## Session audit

- Build: green; new module builds with **zero sorries** and zero own warnings (long-line,
  deprecation, and no-op-`change` style nits all cleaned); all 5 theorems `assert_no_sorry`-guarded;
  `unbdMulUO_spectrum` axiom-clean `[propext, Classical.choice, Quot.sound]` (verified `#print
  axioms`). Full `lake build` 8597 jobs green.
- Honesty: genuine set-equality conclusion (`spectrum = essRange`), not vacuous/conditional-form;
  no `True`/`trivial`; resolvent direction has real constructive content, eigenvector direction real
  approximate-eigenvector content. Self-adjointness *not* smuggled in (the theorem is symbol-generic).
- Budget: `ok · full speed`; chose inline authoring over worktree delegation (justified by 1.2 s
  cached-olean leaf rebuilds + bounded templates in hand).
- Commit: 421a61a78 (Lean proof + PhysProof.lean wiring).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean` (new; 309 lines; the
  bridge + shift unfolding + σ-finite helper + both spectral inclusions + the capstone)
- `PhysProof.lean` (+1 import wiring the new module into the build root)

## Activity log highlights

`unbdMulUO_spectrum` **PROVEN** axiom-clean (421a61a78) — `σ(M_φ) = essRange φ` for the unbounded
multiplication operator, the spectral-arc capstone; resolvent direction (no finiteness) + approximate-
eigenvector direction (σ-finite); built inline in the main repo (1.2 s leaf rebuilds beat the worktree
round-trip), statements-first. Answered s634's open question: the resolvent is built directly on `D_φ`,
self-adjointness is *not* used. Open 13→13. Live-feed: connection/strategy/discovery emitted. Next:
the position operator `σ(Q) = ℝ`, or the spectral measure of `M_φ`.
