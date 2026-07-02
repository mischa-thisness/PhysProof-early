# Session 232 — Universe barrier dissolves, boson + fermion sectors unblocked

**Date:** 2026-04-19
**Budget used:** 12%, ~20 min elapsed
**Starting state:** 29 open / 658 done. Session 231 had closed out an 8-iteration autonomous arc with a null result: the IteratedTensor bridge built across sessions 221-230 (870 lines of infrastructure, 27 declarations, 0 sorrys) was blocked by a universe mismatch at the FockSpace call site. Strategy A (ULift IPS + 2-universe refactor) was estimated at 300-400 lines of prerequisite work. Strategy B (inline HTensor construction) estimated similar.

**Ending state:** 28 open / 659 done. Raw sorry tokens: 45 → 43 (two closed: `bosonSym_re_inner_nonneg` and `fermionSectorCore.re_inner_nonneg`). Build clean across all 8486 jobs.

## Goal

Close `bosonSym_re_inner_nonneg` at `FockSpace.lean:1097`. This target had survived 10 sessions (221-231) of autonomous-loop effort. Session 231's hand-off framed it as blocked by "universe-infrastructure prerequisite ~300 lines before the 150-line bridge proof."

## Outcome

**Both boson and fermion re_inner_nonneg PROVED.** Session 231's "300-400 line prerequisite" turned out to be 45 lines of new file (`PhysProof/Mathlib/ULiftInnerProduct.lean`) plus ~20 line touches across `IteratedTensor.lean`. The bridge itself was ~70 lines for boson + ~100 lines for fermion.

## What we proved

### Boson: `bosonSym_re_inner_nonneg`

Signature:
```lean
private lemma bosonSym_re_inner_nonneg (h : Type u)
    [NormedAddCommGroup h] [InnerProductSpace ℂ h] {k : ℕ}
    (x : Sym[ℂ]^(k + 1) h) :
    0 ≤ RCLike.re (conjGramOnSym_left h x x)
```

Proof via bilinear bridge `conjGramOnPiTensor_left_eq_inv_card_inner_symMap`:
```
conjGramOnPiTensor_left h (mk' a) b = (n!)⁻¹ * inner ℂ (symMap b) (symMap a)
```
Double induction on `(a, b)` via `PiTensorProduct.induction_on'`:
- **Generator pair** `(tprodCoeff c f, tprodCoeff d g)`: both sides reduce to `star(d) * c * bosonGramPerm h g f` via `bosonGramSym_right_of_tprod_mk_smul_tprod` + `inner_symTensor_symTensor` + `field_simp`.
- **Bilinear extensions**: `map_add` on `mk'`, `conjGramOnPiTensor_left_add_right`, `inner_add_{left,right}`, `map_add` on `symMap`.

The `re_inner_nonneg` follows directly: `AddCon.induction_on x` to get representative `a`, apply bridge, `Complex.mul_re` to factor out the positive real `(n!)⁻¹`, then `inner_self_nonneg`.

### Fermion: `fermionSectorCore.re_inner_nonneg`

Proved by a different path — **Finsupp expansion** instead of bilinear bridge:
1. `Finsupp.mem_span_range_iff_exists_finsupp` + `exteriorPower.ιMulti_span` → get `c : (Fin n → h) →₀ ℂ` with `x = c.sum (fun f a => a • ιMulti f)`.
2. `fermionExteriorInner_self_expand` (new helper): expand `⟨x,x⟩` via sesquilinearity to `∑_{i,j ∈ c.support} star(cᵢ) cⱼ * fermionGramDet h i j`.
3. `Finset.sum_attach` → convert Finset-indexed sum to Fintype-indexed over subtype `↥S`.
4. `fermionGramDet_eq_sum_sign_prod` (new helper): `fermionGramDet h f g = ∑_ρ sign(ρ) ∏_k ⟨f k, g (ρ k)⟩` via `σ ↔ σ⁻¹` reindex of `det_apply`.
5. Apply `fermionGramDet_quadForm_fintype_re_nonneg` (new, Fintype-indexed version of the `Fin d` theorem in IteratedTensor), divide out N = n! > 0.

The sesquilinearity of `fermionExteriorInner` (conj-linear in first, linear in second) was extracted into standalone helpers `fermionExteriorInner_{add,smul,sum}_{left,right}` so they're available before `fermionSectorCore` is constructed.

## What worked

- **Dissolving the universe barrier with 45 lines.** The blocker was `InnerProductSpace.Core` not being defined on `ULift E`. Mathlib v4.30 has `ULift.seminormedAddCommGroup` + `ULift.normedSpace` but omits the inner-product instance. One new file, one instance, four field definitions that delegate to the underlying E via `x.down`:
```lean
norm_sq_eq_re_inner x := by
  change ‖x.down‖ ^ 2 = RCLike.re (inner 𝕜 x.down x.down)
  exact InnerProductSpace.norm_sq_eq_re_inner x.down
```

- **The IteratedTensor refactor was mechanical.** Bulk replace `(𝕜 : Type u)` → `(𝕜 : Type u_𝕜)` (48 occurrences), `(h : Type u)` → `(h : Type u_h)` (47 occurrences). Then three targeted fixes: `universe u` → `universe u_𝕜 u_h`, `carrier : Type u` → `carrier : Type (max u_𝕜 u_h)`, and the base case `iterTensorBundle 0 := ⟨𝕜, ...⟩` → `⟨ULift.{u_h} 𝕜, ...⟩`. Plus one example file-level adjustment for `IterTensor 𝕜 h 0 = ULift.{u_h} 𝕜` (was `= 𝕜`). Full file (938 lines, 27 declarations) recompiled in one shot after these changes.

- **Double-induction pattern via `PiTensorProduct.induction_on'`.** The boson bridge has two variables (a, b), and the existing code (`conjGramOnPiTensor_left_smul`) showed the refine-style pattern with `{c f}` implicits in the generator case. Nested induction → nested `refine a.induction_on' ... ... · refine b.induction_on' ... ...` falls out cleanly.

- **Extracting reusable sesquilinearity lemmas for fermion.** The boson sesquilinear helpers (conjGramOnPiTensor_left_add_right, etc.) already existed because session 218 needed them for `fermion_pairingDual_conj`. The fermion sesquilinear helpers didn't exist — they were inline fields of `fermionSectorCore.add_left/smul_left`. Extracting them as standalone lemmas (before the `fermionSectorCore` definition) unlocked the Finsupp expansion.

## What didn't work

**`tendsto_product_tfc` was a false-sketch.** Dashboard showed 98% sketch progress (score=28 in priority ranking). I checked first and found the inner `h_uniform_cauchy` sorry is documented FALSE-AS-STATED with explicit counterexample (h(t) = 1 if floor(4t) even else -1 on [0,1), bounded by 1 but makes S constant with dist > 0). Pivoted within 5 minutes. The sketch score counted proof-structure complete, not close-to-closure.

**`rw [hsplit]` pattern matching kept failing.** When the lemma's LHS equals the goal's LHS in print but rewrite says "did not find an occurrence of the pattern." Root cause: function application through `DFunLike` coercion creates subtle term differences that print identically but differ structurally. Escape: use `calc` chains or `exact`-with-conversion rather than trying to coerce `rw`. Three times this hour.

**Name-lookup churn.** `Submodule.mem_span_range_iff_exists_finsupp` was actually `Finsupp.mem_span_range_iff_exists_finsupp`. `Equiv.Perm.inv_apply_self` doesn't exist (use `Equiv.symm_apply_apply`). These burned ~10 minutes. Future sessions: `#check` first at the Lean REPL before writing.

## Formalization insights

**(a) What Lean forced us to notice:** The bridge identity shape. My first pass had `inner (symMap a) (symMap b)` but careful computation showed it should be `inner (symMap b) (symMap a)`. The boson inner product on the symmetric quotient is conjugate-linear in the **first** argument via `conjGramOnPiTensor_left`, and the tensor-side identity flips orientation. The fact that session 227's journal draft had the wrong order is what tipped me off — I re-derived from first principles.

**(b) What's surprising:** The fermion Finsupp-expansion proof avoided the full bilinear bridge entirely. I was initially planning to prove `fermion_inner_eq_inv_card_cubed_inner_antiMap_toTensorPower` (the fermion analog of the boson bilinear bridge) via `span_induction₂`. But once the sesquilinearity helpers were in place, direct expansion over the Finsupp representation of x was simpler: expand ⟨x,x⟩ into ∑ᵢⱼ star(cᵢ)cⱼ * fermionGramDet h fᵢ fⱼ, then apply the Fintype quadratic form positivity. No need to construct the wedge → tensor → iterated-tensor chain.

The lesson: **check if the direct PSD form is proved before building the bridge.** `fermionGramDet_quadForm_re_nonneg` was proved months ago in IteratedTensor.lean (for `Fin d` indexing). Generalizing to `Fintype α` was a copy-paste proof with `Fin d → α`. Then Finsupp-expansion over a Finset-indexed sum + `Finset.sum_attach` → Fintype-indexed sum → direct application.

**(c) Pattern for future re-use:** When an inner product on a quotient or submodule `Q` is defined via a bilinear lift to a bigger space, and we want `⟨x, x⟩ ≥ 0` for all `x ∈ Q`:
- If `Q` is generated by a spanning set `{eᵢ}`, express `x = Σ cᵢ eᵢ`.
- Expand via sesquilinearity to `Σᵢⱼ star(cᵢ) cⱼ * ⟨eᵢ, eⱼ⟩`.
- If `⟨eᵢ, eⱼ⟩` happens to be the Gram matrix of some inner product structure, invoke existing PSD theorems.

This avoids the full bilinear bridge (which requires `span_induction₂` on both arguments).

## In plain language
Think of measuring the squared length of an arrow you have built by gluing together several component arrows, one per particle. The rule for that length reads off a table showing how much every pair of components overlaps. This session verified that the rule never reports a negative length, no matter which combination of particle-arrows you assemble, for the two ways nature stacks identical particles: bosons, where reordering the components changes nothing, and fermions, where swapping two of them flips a sign so a repeat cancels to zero. Proving that a squared length is never negative is exactly what certifies these particle spaces come with an honest ruler, a genuine inner-product geometry.
Analogy confidence: 80/100

## What should happen next

**Primary target for next session: `bosonSectorCore.definite` and `fermionSectorCore.definite`.**

With re_inner_nonneg proved, the InnerProductSpace.Core structure still has `definite := sorry` for n ≥ 1. The definite property: `⟨x, x⟩ = 0 → x = 0`. For boson, using the bridge: `⟨x, x⟩ = (n!)⁻¹ * inner (symMap a) (symMap a) = 0` iff `symMap a = 0` in IterTensor. Then need: `symMap a = 0 → (mk' a) = 0 in Sym`, i.e., kernel of `symMap` on PiTensor equals the Sym-quotient relation. This is a non-trivial theorem — the forward direction (Sym relation → symMap kills) is easy; the reverse requires structure of the symmetric power.

**Secondary targets:**
- `BosonNParticleSpace.instCompleteSpace`: completeness of the n-particle boson space. S^n(h) is closed in the completed tensor product.
- `FermionNParticleSpace.instCompleteSpace`: fermion analog.

**Open questions from this session:**

1. **Should `PhysProof.ULift.instInnerProductSpace` be upstreamed to Mathlib?** It's 45 lines, entirely mechanical. The only reason Mathlib doesn't have it is probably that no downstream user has needed `InnerProductSpace (ULift E)` yet. Worth filing a PR.

2. **Is there a cleaner way to prove `fermionGramDet_eq_sum_sign_prod`?** The σ ↔ σ⁻¹ reindex via `Equiv.inv` + `Equiv.prod_comp` works but is verbose (10 lines). Mathlib likely has a "det via inverse permutation" variant that would be a one-liner.

3. **Why did session 231 estimate the refactor at 300-400 lines when it turned out to be <70?** Session 231 wrote "Predicted difficulty: MEDIUM, predicted lines: 300-400." In hindsight, the overestimate came from counting each of the 27 declarations as potentially needing rework. But because the declarations all use `(𝕜 : Type u)` and `(h : Type u)` in uniform positions, a global bulk replacement handled it.

## Hypothesis annotations

None pending for this session.

## Sorry status changes

Sorry tokens: 45 → 43 (−2).
Sorry count (structure-level): 29 → 28 (−1; `bosonSym_re_inner_nonneg`).
Done: 658 → 659 (+1).

Newly closed:
- `bosonSym_re_inner_nonneg` (standalone lemma, via bilinear bridge)
- `fermionSectorCore.re_inner_nonneg` (struct field, via Finsupp expansion)

The structure-level entries for `bosonSectorCore` and `fermionSectorCore` remain open (both still have `definite := sorry`).

## New infrastructure added

- `PhysProof/Mathlib/ULiftInnerProduct.lean` — new file, 45 lines.
- `PhysProof/Mathlib/IteratedTensor.lean`:
  - Two-universe signature refactor across 938 lines.
  - `bosonGramPerm_quadForm_fintype_re_nonneg` (new, generalizes Fin d version).
  - `fermionGramDet_quadForm_fintype_re_nonneg` (new, generalizes Fin d version).
- `PhysProof/Physics/QFT/FreeField/FockSpace.lean`:
  - `conjGramOnPiTensor_left_eq_inv_card_inner_symMap` (bilinear bridge, ~50 lines).
  - `fermionExteriorInner_{add,smul,sum}_{left,right}` (6 sesquilinearity helpers).
  - `fermionGramDet_eq_sum_sign_prod` (σ ↔ σ⁻¹ reindex).
  - `fermionExteriorInner_self_expand` (Finsupp expansion of ⟨x,x⟩).
  - `fermionExteriorInner_self_re_nonneg` (closes the field).

## Literature

- Reed, M. & Simon, B. (1980). *Methods of Modern Mathematical Physics, Vol. II: Fourier Analysis, Self-Adjointness*. Academic Press. §X.7, Prop X.26 (positivity of inner products on symmetric and antisymmetric tensor powers).
- Bogachev, V. (1998). *Gaussian Measures*. AMS. Thm 2.4.1, 2.6.1 (Cameron-Martin, not used here but adjacent in PhysProof).
- The computation `antiMap (toTensorPower (ιMulti f)) = (n!) • antiTensor f` used the Mathlib lemma `exteriorPower.toTensorPower_apply_ιMulti` (Pairing.lean, Mathlib v4.30).
