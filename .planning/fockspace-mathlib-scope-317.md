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

## Session 318 progress (step 2 done)

**Step 2 landed** — `bosonGramPerm_abs_le` proved in commit `309d998c`,
inserted as a `private lemma` between `bosonGramPerm_perm_right` and
`bosonGramMultilinear_right` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean`.

Came in at ~37 lines (vs. 80 estimated) — Mathlib's `norm_prod` and
`Fintype.prod_equiv` did more bookkeeping than expected. Proof structure:

1. Triangle inequality on the n! permutation sum (`norm_sum_le`)
2. `norm_prod` converts `‖∏ inner‖ = ∏ ‖inner‖` (ℂ is normed comm ring)
3. Cauchy-Schwarz per factor (`norm_inner_le_norm`) inside `Finset.prod_le_prod`
4. Permutation reindex `∏ i, ‖g (σ i)‖ = ∏ i, ‖g i‖` (`Fintype.prod_equiv`)
5. Constant-bound sum collapse `Finset.sum_const → Fintype.card_perm → n!`

Build clean, full project: 8525 jobs.

**Status of the 5-step ladder:**

- ☐ Step 1 (`creationComponent_bounded_zero`, ~40-120 lines, n=0 base case)
- ☑ Step 2 (`bosonGramPerm_abs_le`, ~37 lines, **landed s318 309d998c**)
- ☐ Step 3 (`bosonSectorInner_le`, ~150 lines, "hard part" — sesquilinear
  extension to the symmetric-power quotient via `AddCon.induction_on`)
- ☐ Step 4 (`annihilationComponent_bounded`, ~60 lines via step 3 +
  `annihilationFun_tprod`)
- ☐ Step 5 (`creationComponent_bounded`, 0 lines — uses session 315's
  `creation_bounded_of_annihilation_bounded`)

**Next dedicated session** (5-8 h block) starts with step 3. The
"sesquilinear extension to the quotient" needs:

1. Lift the bound from pure tensors to PiTensorProduct elements via
   `PiTensorProduct.induction_on`.
2. Lift from PiTensorProduct to `Sym[ℂ]^n h` via `AddCon.induction_on`
   (the symmetric-power quotient).
3. Bookkeeping: linear combinations expand the bound by triangle inequality
   on the inner product's sesquilinearity.

Step 4 then plugs (3) into `annihilationFun_tprod` to get the
annihilation bound; step 5 lifts it to creation via session 315's
adjoint reduction. Closes both attackable open sorrys.

If step 3 gets stuck on the sesquilinear-extension-to-quotient step,
the planned fallback is the Hybrid option (expose `creationFun_tprod`,
`annihilationFun_tprod`, `bosonGramPerm_cons_laplace` in FockSpace.lean,
move the closure to the harness).

## Session 319 progress (helper landed, CCR identity deferred)

Session 319 attempted **step 3 via the Reed-Simon CCR-on-pure-tensors
route**, going deeper than the original step-3 plan. Target identity:

  `bosonGramPerm h (Fin.cons f g) (Fin.cons f g)`
    `= ⟨f, f⟩ * bosonGramPerm h g g`
    `+ bosonSectorInner h n (annihilation f n (⨂ₛ g)) (annihilation f n (⨂ₛ g))`

This is Reed-Simon Vol II Ch X.7's sector-form CCR on pure tensors. Math
verified by hand at n=1. Combined with sesquilinearity (existing
infrastructure), induction on n closes `creationComponent_bounded`.

**Landed** (commit `d17426c9`): `cons_comp_succAbove_succ` helper —
  `(Fin.cons f g) ∘ Fin.succAbove (Fin.succ j) = Fin.cons f (g ∘ Fin.succAbove j)`
~9 lines via `Fin.eq_zero_or_eq_succ` + simp on
`Fin.succ_succAbove_zero` and `Fin.succ_succAbove_succ`. Step 4 of 6
in the proof skeleton.

**Deferred**: The full `bosonGramPerm_cons_self_decomp` (~150 lines).
Bounced off persistent dependent-elaboration issues with `Fin.cons`:
the dependent codomain `(i : Fin (n+1)) → ?α i` fails to unify against
non-dependent `Fin (n+1) → h` in fresh `have`-statements. Three
workarounds tried (explicit annotation, show/change, simp variants) —
all hit different parts of the same wall.

**Path forward (next session):**

1. **Matrix.vecCons refactor** — `Matrix.vecCons` is non-dependent
   (signature `α → (Fin n → α) → (Fin (n+1) → α)`) and definitionally
   equal to `Fin.cons`. Rewrite the helper and the big lemma using
   `Matrix.vecCons` to avoid the dependent-codomain trap. May require
   adapting how the lemma interacts with `bosonGramPerm_cons_laplace`
   (which uses `Fin.cons` in its statement).

2. **Term-level @-applications** — write the proof in term mode with
   `@Fin.cons (n+1) (fun _ => h) f g` everywhere, forcing the elaborator
   to see the constant-codomain `α`. More verbose but bypasses
   metavariable inference.

3. **Non-dependent wrapper** — define `prependCons (f : α) (g : Fin n → α)
   : Fin (n+1) → α := Fin.cons f g`, prove `prependCons_zero`,
   `prependCons_succ`, etc. Isolate the dependent-elaboration to one
   site; the rest of the proof works with `prependCons`.

The full 6-step proof skeleton was hand-derived this session and is
reusable verbatim for any of (1), (2), (3) above. **Estimated remaining
effort: 4-6 hours focused work** (≈ 150 lines proof + the workaround
infrastructure).

## Status of the 5-step ladder (post-session 320)

- ☐ Step 1 alt-path (`creationComponent_bounded_zero`, ~40-120 lines, n=0 base — independent path; deferred, not blocking)
- ☑ Step 2 (`bosonGramPerm_abs_le`, **landed s318 309d998c**)
- ☑ Step 3 split into the CCR identity + sesquilinear lift, all components landed s320:
  - ☑ helper `cons_comp_succAbove_succ` (s319 d17426c9)
  - ☑ Phase A wrapper `prependCons` + simp lemmas (s320 e0f80298)
  - ☑ Phase B step 1 sesquilinear-expansion auxiliaries (s320 1be9345f)
  - ☑ Phase B `bosonGramPerm_cons_self_decomp` (Reed-Simon CCR identity on pure tensors, s320 87d8c48f)
  - ☑ Phase C step 1 operator-form CCR `creationComponent_tprod_sq_decomp` (s320 0ded0f16)
  - ☑ Phase C step 2 pure-tensor real-valued bound (s320 4cb8b52a)
  - ☑ Phase C step 3a/b/c off-diagonal pure-tensor CCR variants (s320 66be7a0d, 8c77b27b, a6cef61e)
  - ☑ Phase C step 3d sesquilinear lift to general elements (s320 514d6914)
- ◓ Step 4 (`annihilationComponent_bounded`, inductive on n via lifted CCR; ~60-150 lines)
  - ☑ C4a diagonal CCR norm-squared identity (s320 e2ec7c6f)
  - ☐ C4b inductive operator bound (~150 lines mechanical, see "Path forward" below)
- ☐ Step 5 (`creationComponent_bounded`, 0 lines — free via s315 adjoint)

## Phase C progress (session 320)

| Step | Status | Commit |
|------|--------|--------|
| C1 | ☑ | `0ded0f16` — operator-form CCR on pure tensors (`creationComponent_tprod_sq_decomp`): `‖a*(f) ⊗ₛ g‖²_{Sym^(n+2)} = ⟨f,f⟩ · ‖⊗ₛ g‖²_{Sym^(n+1)} + ‖a(f) ⊗ₛ g‖²_{Sym^n}` |
| C2 | ☑ | `4cb8b52a` — pure-tensor real-valued bound (`creationComponent_tprod_norm_sq_le`): `‖a*(f) ⊗ₛ g‖² ≤ (n+1)! · ‖f‖² · ∏‖g_i‖²` |
| C3a | ☑ | `66be7a0d` — off-diagonal sesquilinear-expansion auxiliary (`bosonSectorInner_annihilation_pure_tensor_off_diag`) |
| C3b | ☑ | `8c77b27b` — off-diagonal Reed-Simon CCR identity (`bosonGramPerm_cons_decomp_off_diag`) |
| C3c | ☑ | `a6cef61e` — off-diagonal operator-form CCR (`creationComponent_tprod_inner_decomp_off_diag` + `creationComponent_tprod_inner_eq_gramPerm`) |
| C3d | ☑ | `514d6914` — sesquilinear lift to general elements (`creationComponent_inner_decomp_general`): off-diagonal CCR on all `(ψ, η) ∈ Sym^(n+1) × Sym^(n+1)` via double `AddCon.induction_on` + `PiTensorProduct.induction_on'` (~150 lines, mirrors `annihilationComponent_adjoint`) |
| C4a | ☑ | `e2ec7c6f` — diagonal CCR norm-squared identity (`creationComponent_norm_sq_decomp`): `‖a*(f) ψ‖² = ‖f‖² · ‖ψ‖² + ‖a(f) ψ‖²` for all ψ ∈ Sym^(n+1). Specializes the lift to ψ = η, takes RCLike.re using `inner_self_im` + `Complex.mul_re` |
| C4b-i | ☑ | `068c119a` — `sym_zero_pure_form`: every ψ ∈ Sym^0 h is `c • tprod Fin.elim0` for some `c : ℂ`. Workaround for ↑/mk' display mismatch: `calc + congr_arg₂ (· + ·)` |
| C4b-ii | ☑ | `7f91aed0` — `sym_zero_tprod_norm`: `‖tprod Fin.elim0‖_{Sym^0} = 1`. Workaround for def-unfolding-loses-instance: state with `@norm (BosonNParticleSpace h 0) (instNormedAddCommGroup h 0).toNorm` to pin the type |
| C4b-iii | ☐ | inductive operator bound `creationComponent_op_bounded`: `∃ C, ∀ ψ, ‖creation f n ψ‖ ≤ C · ‖ψ‖`. n=0 base case has all structural inputs — see "Path forward" below |
| C5 | ☐ | close both sorrys via s315 adjoint reduction |

## Path forward (post-C4a, session 321)

The diagonal CCR norm-squared identity is the load-bearing input for the
operator bound. With it in hand, the inductive bound proof needs:

**Base n=0** (~30-50 lines):
- Structural lemma `sym_zero_pure_form`: every `ψ ∈ Sym^0 h` equals
  `c • SymmetricPower.tprod ℂ Fin.elim0` for some `c : ℂ`.
  Proof via `AddCon.induction_on` + `PiTensorProduct.induction_on'`.
  *Issue encountered s320*: `(AddCon.mk' _).map_add a₁ a₂` rewrite did
  not match `↑(a₁ + a₂)` in the goal display. Workaround: use `change`
  to explicitly write the goal in `mk'` form before the rewrite.
- Then ‖creation f 0 (c • tprod Fin.elim0)‖ via:
  `creationComponent_tprod_norm_sq_le` at n=0 gives bound `‖f‖²` on
  `‖creation f 0 (tprod Fin.elim0)‖²`.
  Pull out scalar c via `LinearMap.map_smul + norm_smul`.
  ‖tprod Fin.elim0‖_{Sym^0} = 1 (computed in `vacuum_norm` proof).
  Combine to get `‖creation f 0 ψ‖ ≤ ‖f‖ · ‖ψ‖`.

**Step n=k+1** (~40-60 lines):
- Use `creationComponent_norm_sq_decomp` (proved s320) for the diagonal CCR.
- Bound `‖annihilation f k ψ‖`:
  - `‖ann ψ‖²_{Sym^k} = re ⟨creation f k (ann ψ), ψ⟩_{Sym^(k+1)}` (via adjoint).
  - Cauchy-Schwarz: `≤ ‖creation f k (ann ψ)‖ · ‖ψ‖`.
  - IH at level k: `‖creation f k (ann ψ)‖ ≤ K · ‖ann ψ‖`.
  - Combine: `‖ann ψ‖ ≤ K · ‖ψ‖` (for `‖ann ψ‖ > 0`; else trivial).
- Plug into diagonal CCR: `‖creation ψ‖² = ‖f‖²‖ψ‖² + ‖ann ψ‖² ≤ (‖f‖²+K²)‖ψ‖²`.
- Take sqrt: `‖creation ψ‖ ≤ √(‖f‖²+K²) · ‖ψ‖`.
- C(k+1) = √(‖f‖²+K²); inductively C(n) = √(n+1)·‖f‖ (Reed-Simon).

The whole bound proof is ~150 lines; both sub-pieces are mechanical
given the structural inputs from session 320.

After C4 lands, C5 is trivial (~10 lines) using the harness's
`creation_bounded_of_annihilation_bounded` and
`annihilation_bounded_of_creation_bounded` reductions (s315 work).

## Step C3 — what the sesquilinear lift actually needs (session 320 finding)

The naive approach via `AddCon.induction_on` does NOT work for the
operator bound. For `ψ = ψ₁ + ψ₂`:
- `‖a*(f) (ψ₁ + ψ₂)‖² = ‖a*(f) ψ₁‖² + 2 Re ⟨a*(f) ψ₁, a*(f) ψ₂⟩ + ‖a*(f) ψ₂‖²`
- ≤ `(‖a*(f) ψ₁‖ + ‖a*(f) ψ₂‖)²` ≤ `(C ‖ψ₁‖ + C ‖ψ₂‖)²`
- = `C² (‖ψ₁‖ + ‖ψ₂‖)²`

But `(‖ψ₁‖ + ‖ψ₂‖)² ≥ ‖ψ₁ + ψ₂‖²` (the triangle inequality goes the
*wrong* way for the operator bound). So per-summand bounds don't
compose into an operator bound.

The two viable closure paths:

**Path 1 — Polarized (off-diagonal) CCR identity.** Prove the
sesquilinear-extension form:
  `bSI (a*(f) ⊗ₛ g) (a*(f) ⊗ₛ k) = ⟨f,f⟩ · bSI (⊗ₛ g) (⊗ₛ k) + bSI (a(f) ⊗ₛ g) (a(f) ⊗ₛ k)`
for all `g, k : Fin (n+1) → h` (not just `k = g`). This requires extending
`bosonGramPerm_cons_self_decomp` to the off-diagonal `bgp h (cons f g) (cons f k)`.
Then by sesquilinearity of both sides in (ψ, ψ), the diagonal CCR
identity holds for *all* ψ ∈ Sym^(n+1) (not just pure tensors). Strong
induction on n then gives the operator bound. Estimate: ~200 lines for
the off-diagonal CCR + ~100 for the inductive bound + ~50 for the
sesquilinear lift via polarization.

**Path 2 — `mkContinuousOfExistsBound` via `LinearMap.continuous_of_finiteDimensional`
for the n=0 base case + recursive step.** The n=0 case has 1-dim domain
(Sym^0 ≅ ℂ), so `creationComponent f 0` is automatically continuous if
`FiniteDimensional ℂ (BosonNParticleSpace h 0)` is established. Then
recursive bound via the diagonal CCR + induction. Estimate: ~80 lines
for the FiniteDim instance + ~150 for the recursive bound.

Path 1 is the more general approach (yields the right asymptotic bound
`√(n+1)·‖f‖`); path 2 yields a worse constant but lands faster.

## Status of attackable open sorrys

Still 2 (`creationComponent_bounded` and `annihilationComponent_bounded`
in `FockSpaceContinuityHarness.lean`). Phase C steps 1+2 are structural
progress — they give the recursion building block + the pure-tensor
bound, but do not close either sorry yet. The next session needs path 1
or path 2 above.

## Lesson learned (session 319)

When proving identities involving `Fin.cons`, **always check first**
whether the proof will need fresh `have`-statements typed at non-dependent
codomain. If yes, plan around the dependent-elaboration issue from the
start — either by using `Matrix.vecCons` from the outset, or by
isolating `Fin.cons` to one site behind a non-dependent abstraction.
Don't try to brute-force through with explicit annotations; the
elaborator wins.

## Lesson learned (session 320)

The original plan estimate ("~50-100 lines mechanical sesquilinear
lift after the CCR identity") understated the complexity of the
inductive structure. The CCR identity gives the *recursion* on n, but
the *base case* (annihilation bound at n=0) and the *lift to general
elements* (via `AddCon.induction_on` with cross-term Cauchy-Schwarz)
are independent pieces of work each. The right shape is one structural
commit per pure-tensor identity, then the inductive proof + sesquilinear
lift as a separate focused arc. Phase C step 1 (operator-form CCR
on pure tensors) lands the recursion infrastructure; the next session
attacks the induction.
