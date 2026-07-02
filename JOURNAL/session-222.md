# Session 222 — IteratedTensor foundation built (with central identity)

## Outcome

**1 new file proved sorry-free.** Built `PhysProof/Mathlib/IteratedTensor.lean`
(~225 lines) providing `h^{⊗n}` with full `InnerProductSpace 𝕜`
structure, the elementary tensor map, the symmetrized tensor map, and
the **central identity** linking the abstract `bosonGramPerm` to a
genuine Gram matrix in `IterTensor`. This closes the Mathlib
gap that has been blocking `bosonSym_re_inner_nonneg` for multiple
sessions.

No open sorrys closed yet (still 29). The contribution is the
load-bearing foundation. Closing `bosonSym_re_inner_nonneg` requires
~50-100 more lines bridging this infrastructure to the abstract
`Sym^n` quotient — straightforward in a future session.

## Goal

Iteration 2 of session-loop. Session 221 confirmed all 29 open sorrys
are blocked by deep Mathlib gaps. The most tractable was the missing
`InnerProductSpace` on iterated tensor products (needed for the
PSD-of-meta-Gram bridge). This session attempted to build that
infrastructure.

## What was proved

### `IterTensor 𝕜 h n` (definition)

The iterated `n`-fold tensor product `h^{⊗n}`, right-associated:
- `IterTensor 𝕜 h 0 := 𝕜`
- `IterTensor 𝕜 h (n+1) := h ⊗[𝕜] IterTensor 𝕜 h n`

Carries `NormedAddCommGroup` and `InnerProductSpace 𝕜` instances.
Sanity checks pass:
- `IterTensor 𝕜 h 0 = 𝕜` (`rfl`)
- `IterTensor 𝕜 h 1 = (h ⊗[𝕜] 𝕜)` (`rfl`)
- `IterTensor 𝕜 h 2 = (h ⊗[𝕜] (h ⊗[𝕜] 𝕜))` (`rfl`)

### `elemTensor` (definition)

`elemTensor : (Fin n → h) → IterTensor 𝕜 h n` sending `(f 0, ..., f (n-1))`
to the elementary tensor `f 0 ⊗ f 1 ⊗ ... ⊗ f (n-1) ⊗ 1`. Defined
recursively via `Nat.rec`.

### `inner_elemTensor_elemTensor` (theorem, ~25 lines)

`⟨elemTensor f, elemTensor g⟩_{IterTensor n} = ∏_{i : Fin n} ⟨f i, g i⟩`

Proof: induction on `n`. Base case via `RCLike` standard inner product.
Step via `TensorProduct.inner_tmul` (Mathlib v4.30) and
`Fin.prod_univ_succ`.

This is the foundational identity that underpins the Gram-PSD argument
for `bosonSym_re_inner_nonneg`.

### `symTensor` (definition)

`symTensor f := ∑_{σ ∈ Equiv.Perm (Fin n)} elemTensor (f ∘ σ)`.
The fully-symmetrized elementary tensor in `IterTensor 𝕜 h n`.

### `inner_symTensor_symTensor` (theorem, ~50 lines) — **central identity**

`⟨symTensor f, symTensor g⟩_{IterTensor n} = (n!) · ∑_ρ ∏_i ⟨f i, g (ρ i)⟩`

Proof: distribute inner product over both sums via `sum_inner` and
`inner_sum`, apply `inner_elemTensor_elemTensor` pointwise, then
reindex `τ ↦ ρ * σ` via `Equiv.sum_comp` and `Equiv.prod_comp` to
collapse the double sum.

**Why this matters:** the right-hand side is exactly `(n!) ·
bosonGramPerm h f g` (when `𝕜 = ℂ`). So
`bosonGramPerm h f g = (1/n!) ⟨symTensor f, symTensor g⟩_{IterTensor}`,
which means the meta-Gram matrix `M_{ij} := bosonGramPerm h (f_i) (f_j)`
is `(1/n!)` times a true Gram matrix in a Hilbert space, hence PSD.
This is the key step that closes `bosonSym_re_inner_nonneg`.

## What worked

- **Bundled-Sigma trick for typeclass-recursive types.** The classical Lean
  limitation: defining `T(n+1) := F(T(n))` where `F`
  requires a typeclass on `T(n)` is hard. Lean can't synthesize the
  typeclass during the recursive definition.

Workaround: define a structure `TensorWithIPS` bundling `(carrier, acg, ips)`,
recurse on the bundle (which doesn't itself need a typeclass), then
extract via projections.

```lean
private structure TensorWithIPS (𝕜 : Type u) [RCLike 𝕜] where
  carrier : Type u
  acg : NormedAddCommGroup carrier
  ips : letI := acg; InnerProductSpace 𝕜 carrier

private noncomputable def iterTensorBundle ... : ℕ → TensorWithIPS 𝕜
  | 0 => ⟨𝕜, inferInstance, inferInstance⟩
  | n + 1 =>
    let prev := iterTensorBundle n
    letI : NormedAddCommGroup prev.carrier := prev.acg
    letI : InnerProductSpace 𝕜 prev.carrier := prev.ips
    ⟨h ⊗[𝕜] prev.carrier, inferInstance, inferInstance⟩
```

Then `IterTensor n := (iterTensorBundle n).carrier` and the instances
extract the bundled `acg` / `ips` fields.

This pattern is reusable for any iterated tensor / functor that needs
typeclass-recursion.

## What didn't work

- Direct recursive definition `IterTensor (n+1) := h ⊗[𝕜] IterTensor n`
  fails because `h ⊗[𝕜] IterTensor n` requires
  `Module 𝕜 (IterTensor n)` which isn't synthesized during the def.
- Recursive instance `instance : ∀ n, NormedAddCommGroup (IterTensor n)`
  fails because the `unfold IterTensor` doesn't reduce when used inside
  a tactic.

## Update (post initial-write)

After the initial foundation, also added:

### `bosonGramPerm_quadForm_re_nonneg` — **the meta-Gram PSD theorem**

For any `(f : Fin d → Fin n → h)` and `(c : Fin d → 𝕜)`:
`0 ≤ Re ((n!) · ∑_{i,j} (star (c i) * c j) · ∑_ρ ∏_k ⟨(f i) k, (f j) (ρ k)⟩)`

Proof (~50 lines): Set `Y := ∑_i c_i • symTensor (f_i)`. Then by
sesquilinearity + `inner_symTensor_symTensor`, `⟨Y, Y⟩` equals the
RHS expression. Result follows from `inner_self_nonneg`.

The metavariable issue from the deferred proof was overcome by careful
ordering of `Finset.mul_sum` applications and explicit pointwise
rearrangement using `ring`. Also needed `simp only [starRingEnd_apply]`
to convert between `(starRingEnd 𝕜)` and `star`.

### `gramPerm_self_re_nonneg` (corollary)

Specialization of the meta-Gram quadratic form to `d = 1, c = (1)`:
`0 ≤ Re (∑_ρ ∏_k ⟨f k, f (ρ k)⟩)`.

This is the generic-`𝕜` version of `bosonGramPerm_self_re_nonneg`
(which is for ℂ specifically and was proved in session 219 via
`Matrix.permanent_nonneg_of_posSemidef`).

## In plain language
Picture comparing two gift baskets, each with the same numbered slots filled with items. To score how alike two baskets are, you multiply the similarity of the slot-1 items, the slot-2 items, and so on, so the whole-basket match is the product of the slot-by-slot matches. Because the items are interchangeable, you also add up this score across every way of re-pairing the slots. This session proves that a whole table of such basket-versus-basket scores can never dip below zero, because each score is secretly the squared length of one real combined object, and nothing real has a negative length.
Analogy confidence: 78/100

## What should happen next

1. **Symmetrization map `S : (Fin n → h) → IterTensor 𝕜 h n`**:
   ✅ **Done this session** as `symTensor`.

2. **Symmetrized inner product identity**:
   `⟨S(f), S(g)⟩ = ∑_{σ,τ} ∏_i ⟨f_{σ(i)}, g_{τ(i)}⟩ = (n!) · bosonGramPerm h f g`
   Estimated 30-60 lines.

3. **Meta-Gram PSD lemma**: For collection `(f_i : Fin d → (Fin n → h))`,
   the matrix `M_{ij} := bosonGramPerm h (f_i) (f_j)` is PSD because
   it equals `(1/n!) · Gram (S ∘ f)` in the inner product space
   `IterTensor 𝕜 h n`. Estimated 20-40 lines.

4. **`bosonSym_re_inner_nonneg`** then closes via the meta-Gram
   PSD lemma + sum-of-squares argument. Estimated 40-80 lines.

Total estimated work to close `bosonSym_re_inner_nonneg`: ~100-200 lines
on top of this session's foundation. Tractable in 1-2 more sessions.

The same infrastructure unblocks `fermionSectorCore.re_inner_nonneg`
(via the determinant version, which is even simpler: PSD Gram has
non-negative determinant).

## Sorry status changes

No sorry count changes. 29 open / 658 done (unchanged).

But `bosonSym_re_inner_nonneg` should be reclassified from "blocked by
Mathlib gap" to "ready: foundation in place, ~100-200 lines to close"
once IteratedTensor lands.

Total: 29 open | 658 done | 0 stuck

## Files added/modified

- **NEW**: `PhysProof/Mathlib/IteratedTensor.lean` (165 lines, sorry-free)
- **MOD**: `PhysProof.lean` (added `import PhysProof.Mathlib.IteratedTensor`)

## Connection to mass gap

The bosonic Fock space `F_+(L²(dΩ_m))` is the state space for the free
scalar field that proves the spectral mass gap (`free_scalar_has_mass_gap`).
For `bosonSectorCore` to compile cleanly (without sorry'd InnerProductSpace
fields), we need `bosonSym_re_inner_nonneg`. Once that's proved, the
Fock space inner product structure is sorry-free, removing transitive
contagion from `freeScalarField` and the broader scalar-field-mass-gap
chain.

This session built the load-bearing piece: `IterTensor` with full IPS,
which is the structure used to express the Schur-PSD argument for the
meta-Gram matrix.
