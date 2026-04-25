# FockSpace Continuity Harness — Mathlib Scope (session 317)

*Prepared iteration 3 of session 315's autonomous loop. The dispatched
research Explore agent failed with a 529 API overload; this document
is the inline-manual substitute.*

## The bound we need

`∃ C : ℝ, ∀ ψ : BosonNParticleSpace h n, ‖creationComponent h f n ψ‖ ≤ C * ‖ψ‖`

on `Sym[ℂ]^n h` with the *custom* inner-product norm from
`bosonSectorCore` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean`
— **not** the projective seminorm PiTensorProduct carries by default.

## Session 315 reduction (load-bearing)

Proved in `FockSpaceContinuityHarness.lean` (lines 118–336):

- `creationComponent_norm_sq_eq_inner_with_annihilation` (private)
- `creation_bounded_of_annihilation_bounded` (public)
- `annihilationComponent_norm_sq_eq_inner_with_creation` (private)
- `annihilation_bounded_of_creation_bounded` (public)

Net effect: closing **either** of the two open sorrys closes the other.
The remaining work is a single Gram-permanent norm bound on one operator.

## Mathlib referents found

### Present (usable infrastructure)

- `Matrix.permanent` — `.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean:32`
  `∑ σ : Perm n, ∏ i, M (σ i) i`. **Exact same shape** as PhysProof's
  `bosonGramPerm`. Mathlib has 14 theorems (transpose, diagonal,
  isEmpty, one, zero, linear-in-rows); *no absolute-value / norm
  bound* is proved.
- `PiTensorProduct.projectiveSeminorm` — `Mathlib/Analysis/Normed/Module/PiTensorProduct/ProjectiveSeminorm.lean`
- `PiTensorProduct.liftEquiv` — `Mathlib/Analysis/Normed/Module/PiTensorProduct/InjectiveSeminorm.lean:229` —
  bijection `ContinuousMultilinearMap 𝕜 E F ≃ (⨂[𝕜] i, E i) →L[𝕜] F`
  via `lift.mkContinuous`. Bound `‖l‖ ≤ ‖f‖` on projective side.
- `PiTensorProduct.projectiveSeminorm_tprod_le` — `‖⨂ₜ[𝕜] i, m i‖_proj ≤ ∏ ‖m i‖`.
- `PiTensorProduct.norm_eval_le_projectiveSeminorm` — `‖f.lift x‖ ≤ projectiveSeminorm x * ‖f‖`.
- `SemilinearMapClass.bound_of_continuous` — `Mathlib/Analysis/Normed/Operator/Basic.lean:116` —
  `Continuous f → ∃ C, 0 < C ∧ ∀ x, ‖f x‖ ≤ C * ‖x‖`.
  Only helps if we can *prove* continuity some other way.
- `norm_inner_le_norm`, `abs_inner_le_norm`, `RCLike.re_le_norm` —
  all present, all used in session 315's reduction.
- `LinearMap.continuous_of_finiteDimensional` — requires
  `[FiniteDimensional 𝕜 E]`. **Does not apply** for general `h`.

### Private to FockSpace.lean (would unblock the harness if public)

- `creationFun_tprod` — `creation f n (tprod g) = tprod (Fin.cons f g)`
- `annihilationFun_tprod` — `annihilation f n (tprod k) = ∑ j, ⟨f, k j⟩ • tprod (k ∘ succAbove j)`
- `bosonGramPerm h : (Fin n → h) → (Fin n → h) → ℂ`
- `bosonGramPerm_cons_laplace` (currently an **axiom**) — Laplace expansion identity
- `bosonSectorInner_tprod_tprod_zero/succ` — inner product on pure tensors = Gram permanent
- `symZeroToℂ`, `bosonZeroInner` (all for the n=0 case)

### Not present (genuine Mathlib gaps)

- **No normed / inner-product structure on `SymmetricPower`**. Mathlib's
  `TensorPower/Symmetric.lean` carries only the algebraic quotient.
- **No absolute-value bound on `Matrix.permanent`** (e.g.,
  `|permanent M| ≤ n! * ∏ row-norms`). Would be a straightforward
  C-S proof if anyone needed it; nobody in Mathlib does yet.
- **No Mathlib `Matrix.permanent_abs_le` or equivalent**. PhysProof
  would need to prove this itself (or unify `bosonGramPerm` with
  `Matrix.permanent` and prove the bound against that).

## Recommended ladder for the 5-8h session

**Quickest path to closure: the Reed-Simon Gram-permanent route.**
Rationale: it's self-contained inside FockSpace.lean, doesn't need
Mathlib upstream changes, and the operator-shape is explicit.

Ordered steps (estimated lines in parentheses):

1. **Make the n=0 case public.** Prove
   `creationComponent_bounded_zero : ∃ C, ∀ ψ : Sym^0 h,
    ‖creationComponent h f 0 ψ‖ ≤ ‖f‖ * ‖ψ‖` directly using
   `symZeroToℂ_tprod` + `bosonZeroInner` (currently private). (~40 lines
   if the helpers are exposed; ~120 if re-proved in harness.)
2. **Absolute-value bound on `bosonGramPerm`.** Prove
   `bosonGramPerm_abs_le : |bosonGramPerm h g k| ≤ n! * ∏ ‖g i‖ * ‖k i‖`
   via Cauchy-Schwarz on each inner product inside the permanent sum.
   (~80 lines, mostly `Finset.sum_le_sum` + `norm_mul` bookkeeping.)
3. **`bosonSectorInner_le`.** Extend (2) from pure tensors to sums via
   sesquilinearity + triangle inequality on the quotient. (~150 lines;
   this is the "hard part" per blueprint.)
4. **Bound on `annihilationComponent`.** Direct: using
   `annihilationFun_tprod` (private), bound
   `‖annihilation(f) (∑ c_α tprod g_α)‖² ≤ (n+1) * ‖f‖² * ‖ψ‖²` by
   substitution + (3). (~60 lines.)
5. **Use session 315's `creation_bounded_of_annihilation_bounded`**
   to lift the annihilation bound to creation. (0 lines — already
   proved.)

**Alternative path: sector-CCR lift from Fock.** Bootstrap the sector
identity `‖a*(f) ψ‖² = ‖f‖²‖ψ‖² + ‖a(f) ψ‖²` from the existing
`ccr_axiom` via `lp.single 2 n ψ` embedding + sector-projection via
`creation_component_eq` / `annihilation_component_eq`. Clean but
requires ~200 lines of `lp` bookkeeping. Reed-Simon path is shorter.

**Hybrid:** make `creationFun_tprod`, `annihilationFun_tprod`,
`bosonGramPerm_cons_laplace` public in FockSpace.lean. Touches the
cascade-isolation boundary but saves ~100 lines of duplication in the
harness. Decision: try the Reed-Simon Gram-permanent route first
without touching FockSpace.lean; if step 3 gets stuck on the
sesquilinear-extension-to-quotient step, expose the helpers then.

## Quickest-path verdict

**Reed-Simon Gram-permanent** is the highest-leverage route.
~300-400 lines total, all in the harness file, no upstream Mathlib
changes, no cascade-boundary breach. Step 2 (`bosonGramPerm_abs_le`)
is the natural first commit — a self-contained ~80-line proof that
doesn't depend on anything private and can be tested in isolation.

## What this session (316/317) contributed

- Session 315: the bidirectional adjoint reduction + the pattern
  for localizing chicken-and-egg sorrys via sub-lemma decomposition.
- Session 316: `sorry-scan.sh` preservation of `attempt_history`.
- Session 317: this scope document.

The next 5-8 h session starts with this ladder already written.
