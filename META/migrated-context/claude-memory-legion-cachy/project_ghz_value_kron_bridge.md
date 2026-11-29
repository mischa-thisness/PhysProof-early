---
name: project_ghz_value_kron_bridge
description: "s686 — GHZ state value M|GHZ⟩=4|GHZ⟩ landed via an in-house vector Kronecker mixed-product bridge; the s684 'Mathlib-blocked' referent was wrong (verify blockers by grepping)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6a600452-2770-43d6-9982-35b2edc33ecf
---

**s686 (2026-06-21).** Landed the GHZ state value `mermin_ghz_value : merminOp *ᵥ ghzState = (4:ℂ) • ghzState` in `PhysProof/Physics/Quantum/MerminGHZ.lean` — the quantitative companion to `mermin_all_versus_nothing`. Full build 8620 clean, axiom-clean (standard `[propext, Classical.choice, Quot.sound]`). Committed `ddd5787d7`, pushed both remotes.

**The reusable brick:** `kron_mulVec_vKron : (A ⊗ₖ B) *ᵥ vKron a b = vKron (A *ᵥ a) (B *ᵥ b)` — the **vector mixed-product property** for matrix-vector mult, over `[CommSemiring R]`. New defs in the same file: `vKron` (vector Kronecker product, `(a ⊗ᵥ b)(i,j)=a i*b j`) + `vKron_apply` + `smul_vKron_left/right`; basis kets `e0=![1,0]`, `e1=![0,1]`; the four Pauli basis-actions `σX_mulVec_e0/e1`, `σY_mulVec_e0/e1`. Reuse these for ANY tensor-observable-on-product-state computation (Mermin higher-arity, etc.).

**Proof shape that worked (first build):** the σ-actions are `funext i; fin_cases i <;> simp [σX, e0, e1, Matrix.mulVec, dotProduct, Fin.sum_univ_two]` (the Pauli 2×2 idiom, vector flavor). Each eigenvalue lemma `XYY_mulVec_ghz` etc. is `simp only [ghzState, XYY, Matrix.mulVec_sub, kron_mulVec_vKron, σ-actions, smul_vKron_left/right, smul_smul, neg_mul_neg, Complex.I_mul_I]` then **`module`** (closes the ℂ-linear combo treating the two product kets as atoms). The final M theorem: `simp only [merminOp, Matrix.add_mulVec, Matrix.sub_mulVec, <four eigen-lemmas>]; module`. GHZ state used = **unnormalized `|000⟩−|111⟩`** (eigenvalue scale-invariant, dodges `1/√2`); with this sign the three correlations are `+1` and `XXX` is `−1`, giving `+4`.

**Gotchas:** `dotProduct` is ROOT namespace, not `Matrix.dotProduct` (simp `[dotProduct]`). The `*ᵥ` mulVec notation needs `open scoped Matrix` (the file only had `open scoped Kronecker`). Mathlib has NO vector Kronecker product (`⊗ᵥ`), only the matrix `vec` (vectorization) operator + `kronecker_mulVec_vec` (the vec-trick `(B⊗ₖA)*ᵥ vec X = vec(A X Bᵀ)`) in `Mathlib/LinearAlgebra/Matrix/Vec.lean`.

**The durable lesson (heartbeat 395):** s684 logged GHZ M=4 as "Mathlib-blocked — no lemma connecting a Kronecker product to matrix-vector multiplication." That referent was **wrong**: `kronecker_mulVec_vec` exists; the real gap was only the *vector* form, a ~6-line in-house lemma. A vocabulary-ban "named referent" can be **named AND wrong, then inherited unverified across sessions** — hardening a tractable brick into a "multi-session analytic frontier" label that stops anyone from grepping. **Before trusting a fatigued/Mathlib-blocked verdict, spend ten minutes actually grepping the Mathlib file the blocker names.** The dead pool may be less dead than its labels say. See [[project_diagonal_spectral_arc]], [[feedback_in_house_construction]], [[project_dry_pool_charter_bricks_2026_06_19]].
