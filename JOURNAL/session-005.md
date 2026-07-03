# Session 005 — 2026-03-13

## Goal
Re-apply session 004 proofs (reverted by linter) and advance Phase 1B/1C.

## What we advanced

### IsSelfAdjoint.isClosable (Adjoint.lean) — NEW
- **Strategy**: Show graph(T) ⊆ closed set S = ⋂ x, {p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩}. Then closure(graph) ⊆ S (closure_minimal). For (0,y) ∈ S: ⟨0, Tx⟩ = ⟨y, ↑x⟩ gives ⟨y, ↑x⟩ = 0 for all x ∈ D(T). By density (eq_of_inner_left), y = 0.
- Uses `hsa.isSymmetric` for graph inclusion, `isClosed_iInter` for closedness.
- Key fix: `(hsa.isSymmetric u x).symm` — symmetry gives ⟨Tu, ↑x⟩ = ⟨↑u, Tx⟩ but we need the reverse.

### IsSelfAdjoint.isClosed — graph equality sorry filled (Adjoint.lean)
- **Strategy**: `ext p` on `graph(T) = graph(T*)`. Forward: u ∈ D(T) → u ∈ D(T*) via domain equality, value agreement gives T*u = Tu. Reverse: same in other direction.
- **Key Lean pattern**: `change (↑v : H) ∈ (T.domain : Set H); rw [hsa.1]` to bridge Submodule/Set membership for `rw`. Direct `rw [← hsa.1]` fails because `hsa.1` talks about Set coercions but membership is Submodule-level. `change` aligns the syntactic form.
- Uses `hsa.2 u hmem` for value agreement, `Prod.ext rfl (...)` for pair equality.

### IsSymmetric.inner_apply_self_conj (Spectrum.lean) — NEW helper
- One-liner: `rw [inner_conj_symm]; exact (hsym x x).symm`

### IsSymmetric.inner_apply_self_im (Spectrum.lean) — NEW helper
- One-liner: `RCLike.conj_eq_iff_im.mp (hsym.inner_apply_self_conj x)`
- Mirrors Mathlib's `LinearMap.IsSymmetric.im_inner_apply_self` but for unbounded operators.

## What I tried but didn't complete

### norm_shiftByScalar_le (Spectrum.lean)
- Proof structure is correct and mathematically verified.
- **Blocker**: Im computation step. After `Complex.sub_im` + `Complex.mul_im`, need to simplify `(starRingEnd ℂ z).re` and `(starRingEnd ℂ z).im` (conj components) and `⟨↑x, ↑x⟩.im` (= 0) and `re ⟨↑x, ↑x⟩` (= ‖x‖²). The simp lemmas `Complex.conj_re`, `Complex.conj_im`, `inner_self_im`, `inner_self_eq_norm_sq` exist but `starRingEnd ℂ` vs `conj` syntactic mismatch causes `simp` issues. Also `RCLike.re` vs `.re` field notation mismatch in `inner_self_eq_norm_sq`.
- Left as detailed sorry with exact proof recipe.

## Formalization insights
- **Submodule vs Set membership for `rw`**: `hsa.1 : (T.domain : Set H) = (T.adjointDomain : Set H)` can't rewrite `x ∈ T.domain` directly. Use `change x ∈ (T.domain : Set H)` first to expose the Set coercion, then `rw`.
- **`starRingEnd ℂ` vs `conj`**: These are definitionally equal but syntactically different. `simp [Complex.conj_im]` won't match `(starRingEnd ℂ z).im`. Use `RCLike.conj_eq_iff_im` to bypass the conjugation plumbing entirely.
- **`inner_conj_symm` argument order**: `inner_conj_symm a b : conj ⟪a, b⟫ = ⟪b, a⟫`. Use `rw [inner_conj_symm]` in tactic mode rather than term-mode `.trans` to avoid argument confusion.
- **Cauchy-Schwarz**: `norm_inner_le_norm` (not `abs_inner_le_norm`).

## Files modified
- `PhysProof/Analysis/UnboundedOperator/Adjoint.lean` — proved isClosable + graph equality
- `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` — added 3 lemmas (2 proven, 1 sorry)

## Sorry status changes
- `IsSelfAdjoint.isClosable`: open → **done**
- `IsSelfAdjoint.isClosed` (graph equality): open → **done**
- `IsSymmetric.inner_apply_self_conj`: new → **done**
- `IsSymmetric.inner_apply_self_im`: new → **done**
- `IsSymmetric.norm_shiftByScalar_le`: new → **open** (detailed sorry with proof recipe)
- Net: 316 → 315 open sorrys (scanner counts 2 resolved from Adjoint.lean)

## In plain language
Picture the operator as a curve traced through all its matched input-and-output points — its "graph." This session proves that if you fill in every missing point by taking limits of nearby ones (closing the curve), the completed curve never doubles back to send a single input to two different outputs, so it still passes the vertical-line test of a genuine function (that is "closable"), and it coincides exactly with the curve of the operator's paired partner, the adjoint. A separate pair of helpers shows that when such a symmetric operator's output is weighed against its own input on the balance, the reading always lands as a plain real number with no leftover imaginary tilt.
Analogy confidence: 80/100

## What should happen next
1. **Prove norm_shiftByScalar_le**: The Im computation is the only blocker. Try: after `Complex.sub_im` + `Complex.mul_im`, use `simp only [starRingEnd_apply, Complex.conj_re, Complex.conj_im, inner_self_im]` to clear conj terms and inner self im. Then for `re ⟨x,x⟩ = ‖x‖²`, try `have := @inner_self_eq_norm_sq ℂ H _ (↑x)` and `rw` or `convert`. The rest (Cauchy-Schwarz chain + divide by ‖x‖) is straightforward.
2. **Prove spectrum_real**: Once norm estimate compiles, the proof needs injectivity (from estimate), dense range (orthogonal complement of range = ker(T-z̄) = {0}), and constructing the bounded inverse.
3. Consider tackling `hellinger_toeplitz` (closed graph theorem approach) or `residualSpectrum_empty_of_isSelfAdjoint` (orthogonal complement argument).
