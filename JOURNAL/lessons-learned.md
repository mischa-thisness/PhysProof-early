# Lessons Learned

Append generalizable insights here after each session.
Claude Code reads this at the start of every session via the session briefing.

## Lean4 / Mathlib Patterns

- Mathlib v4.29.0-rc6: `SmoothManifoldWithCorners` → `IsManifold`, `TopologicalGroup` → `IsTopologicalGroup`, `mul_left_inv` → `inv_mul_cancel`
- `Matrix.diagonal` unfolds to `Matrix.of` — use `Matrix.diagonal_apply` lemma before `split`/`simp`
- Transpose `ᵀ` and conjugate transpose `ᴴ` notation doesn't work inside subtype definitions — use `Matrix.transpose A.val` / `Matrix.conjTranspose A.val`
- `import Mathlib` is a safe catch-all for skeleton files but slow (~60s). Narrow imports for files you iterate on.
- `autoImplicit = false` catches bugs early but means every variable needs explicit declaration

## Proof Strategies That Work

- `fin_cases` for finite matrix/index computations (Fin 4, etc.) — brute-force but reliable
- `closure_eq` for closed-set arguments — if you know a set is closed, `hT.closure_eq` rewrites `closure S = S`
- For `Submodule` proofs: prove `add_mem'`, `zero_mem'`, `smul_mem'` individually using `obtain` to destructure existentials
- Submodule vs Set membership for `rw`: `hsa.1 : (↑T.domain : Set H) = ↑T.adjointDomain` can't rewrite `x ∈ T.domain`. Use `change x ∈ (T.domain : Set H)` first to expose Set coercion, then `rw`.
- `RCLike.conj_eq_iff_im` bypasses `starRingEnd ℂ` vs `conj` plumbing: directly gives `conj z = z ↔ im z = 0`
- Cauchy-Schwarz: `norm_inner_le_norm` (NOT `abs_inner_le_norm`)

## Proof Strategies That DON'T Work

- `split` directly on `Matrix.of` goals — need `diagonal_apply` first to expose the `if`
- Proving theorems that depend on sorry'd definitions (e.g., `adjoint.toFun` is sorry → can't prove `IsSelfAdjoint.isSymmetric`). Must prove bottom-up.
- `▸` rewrite with `congr_arg Prod.fst` on subtype membership — the types don't match up cleanly
- `simp [Complex.conj_im]` on `(starRingEnd ℂ z).im` — simp applies `inner_conj_symm` first, losing the conj structure. Use `simp only` or manual rewrites.
- `hsa.1 ▸ u.property` for Submodule membership — `hsa.1` is about Set coercions, `u.property` is Submodule-level. Use `change` first.

## Mathlib Gaps Discovered

- No unbounded operator library — our `UnboundedOperator` structure fills this gap
- `FiberBundle` API is designed for type families `E : B → Type*`, not simple `P → M` projections — principal bundles need a standalone structure
- No `LieGroup` with the old simple `[LieGroup G]` syntax — current API requires model-with-corners parameters

## Typeclass Diamonds

- `[NormedAddCommGroup gAlg] [LieRing gAlg]` creates two incompatible `AddCommGroup` instances. The `Neg` from each path differs, making `lie_skew` unusable in proofs about `fieldStrength`. Fix: ensure `LieRing` extends the same `AddCommGroup` as `NormedAddCommGroup`, or use a combined class like `NormedLieAlgebra`.

## Physics Formalization Gotchas

<!-- Example:
- Inner product convention: Mathlib is linear in first argument, physics convention
  is linear in second. We use Mathlib's convention in code, physics in comments.
- Every operator composition requires explicit domain management — the domain of AB
  is NOT just the intersection of domains.
-->
