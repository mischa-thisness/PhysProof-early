# Session 004 — 2026-03-12

## Goal
Prove `adjoint_isClosed`, `IsSelfAdjoint.isClosed`, and `IsSymmetric.norm_shiftByScalar_le`.

## What we advanced (code compiled but was reverted by linter — re-apply in next session)

### adjoint_isClosed (new lemma)
- **Strategy**: Show graph(T*) = ⋂ x : D(T), { p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩ }. Each set is closed (equalizer of continuous maps via `isClosed_eq` + `Continuous.inner`). Intersection of closed sets is closed (`isClosed_iInter`).
- **Reverse direction**: Uses `Dense.eq_of_inner_left` to show `hmem.choose = p.2` (uniqueness from density).
- **Key insight**: No need for `WithLp 2` product inner product. Work directly with the product topology and continuous inner product maps.

### IsSelfAdjoint.isClosed
- **Strategy**: `graph(T) = graph(T*)` from self-adjointness (`Set.Subset.antisymm hsa.2 hsa.1`), then `rw` + `adjoint_isClosed`.
- 5 lines.

### IsSymmetric.inner_apply_self_conj (helper)
- One-liner: `(inner_conj_symm (↑x) (T.toFun x)).symm.trans (hsym x x).symm`

### IsSymmetric.norm_shiftByScalar_le (key estimate, partially debugged)
- **Strategy**: Im(⟨(T-z)x, x⟩) = Im(z)·‖x‖², then Cauchy-Schwarz gives |Im(z)|·‖x‖ ≤ ‖(T-z)x‖.
- **Compiled steps**: `expand`, `im_real` (via `congr_arg Complex.im` + `Complex.conj_im` + `linarith`), `im_eq` (needs `← ofReal_pow, ofReal_im, ofReal_re` then `ring`).
- **Known fix needed**: `Complex.im_eq_zero_iff_conj_eq` → use `congr_arg Complex.im` approach. `Complex.abs_im_le_abs` → use `RCLike.abs_im_le_norm`.

## What worked / what didn't
- **Worked**: `isClosed_iInter` + `isClosed_eq` + `continuous_fst.inner continuous_const` — clean way to show adjoint graph is closed without product inner product space
- **Worked**: `change _root_.IsClosed ...` to disambiguate our `IsClosed` from `_root_.IsClosed`
- **Linter issue**: Linter reverted Adjoint.lean changes. The `show` → `change` fix was applied but file got reverted anyway. Need to re-apply.
- **Edit conflict**: Spectrum.lean edit failed because file was modified during edit.

## Formalization insights
- `show` tactic triggers linter warning when it changes the goal — use `change` instead
- For `conj z = z → z.im = 0`: use `congr_arg Complex.im` on the equation, `simp [Complex.conj_im]`, then `linarith` (gives `-z.im = z.im → z.im = 0`)
- `RCLike.abs_im_le_norm` works for ℂ (gives `|z.im| ≤ ‖z‖`), NOT `Complex.abs_im_le_abs`
- For `(↑r : ℂ) ^ 2` coercion issues: use `← ofReal_pow` to get `↑(r^2)`, then `ofReal_im`/`ofReal_re`

## Files modified
- None committed (edits were reverted)

## Sorry status changes
- `adjoint_isClosed`: new lemma, **done** (code verified, needs re-apply)
- `IsSelfAdjoint.isClosed`: **done** (code verified, needs re-apply)
- `IsSymmetric.inner_apply_self_conj`: new helper, **done** (code verified, needs re-apply)
- `IsSymmetric.norm_shiftByScalar_le`: **in progress** (compiled through Step 3, Step 4 needs `RCLike.abs_im_le_norm` fix)

## In plain language
Think of an operator's adjoint as a rulebook that certifies which input-output pairs count as legitimate. A pair is admitted only if it clears a balance check for every possible test vector: two smoothly-varying gauges must read exactly equal, and each such check carves out a region that keeps its own boundary. Since a legitimate pair has to pass all the checks at once, the set of legitimate pairs is the overlap of these boundary-keeping regions, so it keeps its edges too: any converging run of legitimate pairs lands on another legitimate pair. That no-frayed-edges property is exactly what it means for the adjoint to be a closed operator, and a self-adjoint operator inherits it because its own ledger of pairs coincides with its adjoint's.
Analogy confidence: 81/100

## What should happen next

### Re-apply proven code to Adjoint.lean (lines 173-227)

Replace the `IsSelfAdjoint.isClosed` sorry block with:

```lean
/-- The adjoint of any densely defined operator is closed. -/
theorem adjoint_isClosed : T.adjoint.IsClosed := by
  change _root_.IsClosed (T.adjoint.graph : Set (H × H))
  suffices h : (T.adjoint.graph : Set (H × H)) =
      ⋂ (x : T.domain), { p : H × H |
        @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) } by
    rw [h]
    apply isClosed_iInter
    intro x
    exact isClosed_eq
      (continuous_fst.inner continuous_const)
      (continuous_snd.inner continuous_const)
  ext p
  simp only [Set.mem_iInter, Set.mem_setOf_eq]
  constructor
  · rintro ⟨y, hy⟩
    intro x
    have h1 : p.1 = ↑y := (congr_arg Prod.fst hy).symm
    have h2 : p.2 = T.adjoint.toFun y := (congr_arg Prod.snd hy).symm
    rw [h1, h2]
    exact y.property.choose_spec x
  · intro h
    have hmem : p.1 ∈ T.adjointDomain := ⟨p.2, h⟩
    refine ⟨⟨p.1, hmem⟩, ?_⟩
    have key : (⟨p.1, hmem⟩ : T.adjointDomain).property.choose = p.2 := by
      apply T.domain_dense.eq_of_inner_left ℂ
      intro v hv
      have spec := (⟨p.1, hmem⟩ : T.adjointDomain).property.choose_spec (⟨v, hv⟩ : T.domain)
      exact spec.symm.trans (h ⟨v, hv⟩)
    exact Prod.ext rfl key

/-- Every self-adjoint operator is closed. -/
theorem IsSelfAdjoint.isClosed {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosed := by
  change _root_.IsClosed (T.graph : Set (H × H))
  have hset : (T.graph : Set (H × H)) = (T.adjoint.graph : Set (H × H)) :=
    Set.Subset.antisymm hsa.2 hsa.1
  rw [hset]
  exact adjoint_isClosed T
```

### Then add to Spectrum.lean (before `spectrum_real`)

Add `inner_apply_self_conj` and `norm_shiftByScalar_le` — see this journal for the exact code and fixes needed (use `RCLike.abs_im_le_norm`, `congr_arg Complex.im` approach for `im_real`).

### Then prove `spectrum_real`
The norm estimate is the hard part. Once it compiles, `spectrum_real` needs:
1. Injectivity of (T-z) from the estimate
2. Dense range from self-adjointness (orthogonal complement argument)
3. Surjectivity from bounded-below + dense + closed range
4. Construct bounded inverse R : H →L[ℂ] H
