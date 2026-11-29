---
name: project_spectral_junk_hygiene_s751
description: "s751 — junk-set hygiene E_B({1<=|t|})=0 LANDED; the brick five journals named (\"±1 ∉ σ(B)\") was FALSE — the true condition is ker(I−B²)=0; plus I−B²=(I+T²)⁻¹ and atoms-are-eigenvectors"
metadata: 
  node_type: memory
  type: project
  originSessionId: 52d6d0cd-220c-40ac-a5e8-1ff313d75f80
  modified: 2026-07-29T02:22:46.187Z
---

**Session 751 (2026-07-28).** Stage-2 junk-set hygiene closed, sorry-free,
25 declarations across 3 files, full build clean.

**The statement finding — the load-bearing part.** Five consecutive journals
(s747–s750) named the brick as *"`±1 ∉ σ(B)`, i.e. injectivity of `I − B²`"*.
Those are two theorems joined by "i.e." and only the second is true.
`σ(B) ⊆ [−1,1]` but the endpoints are typically **in** the spectrum (spectra
are closed; the values pile up against them). Counterexample: `T` = mult by `x`
on `L²(ℝ)` → `B` = mult by `x/√(1+x²)`, essential range `[−1,1]`. Kaufman's
characterisation of the bounded transform (1978) uses the *pure contraction*
condition `ker(I − A*A) = 0` and never the spectral one.

**What landed** (see [[project_spectral_stage1_closed]] for the arc before it):

- `PVMBridge` §11 — `one_sub_boundedTransformClm_sq : 1 − B*B = gramResolvent`,
  i.e. `I − B² = (I+T²)⁻¹`. Proved by matching quadratic forms + Mathlib's
  `ext_inner_map` (complex polarisation). **This route avoids commuting an
  unbounded `T` past `(I+T²)^{-1/2}` entirely** — the repo's commutation lemmas
  only hold on `D(T)`. Also `norm_sq_energy` (the on-domain energy identity
  extended to all of `H` by `Continuous.ext_on`), `gramResolvent_injective`,
  `boundedTransformClm_norm_le_one`, and the sharpness pair
  `domain_eq_top_of_notMem_spectrum` / `one_or_neg_one_mem_spectrum_of_domain_ne_top`.
- `RMKSpectralConstruction` §10.17 — `T_specProj_singleton`: **atoms are
  eigenvectors**, `E({λ})` projects onto the λ-eigenspace for every real λ.
  Proof = the §10.14 cross term at a singleton (integrand collapses to a
  constant × indicator; cutoff ≡ 1 on the spectrum makes the constant λ).
  Plus `specProj_eq_zero_of_subset` (null set's measurable subsets are null,
  purely additive).
- `BoundedTransformLift` §3 — `specProj_junk_eq_zero` and
  `specProj_preimage_eq_restrict`.

**Next brick, recon done s751 (read-only):** the "scalar change of variables"
is NOT transform-specific. `BorelPVM.pushforward` is `proj S := E.proj (f⁻¹'S)`
and `scalarPVMMeasureB` is `Measure.ofMeasurable` on `S ↦ ‖E(S)x‖²`, so the
statement is `scalarPVMMeasureB (E.pushforward f hf) x = Measure.map f (…)`
— general, belongs in `BorelPVM.lean`, short (`Measure.map_apply` + `rfl`).
Draft in the s751 scratchpad. **Priced ahead:** the energy identity after it
needs Kaufman's inversion `T = B(I−B²)^{-1/2}`, whose right factor is
UNBOUNDED — the square root of an unbounded inverse does not exist in the repo.
Expect a new unbounded-functional-calculus brick BEFORE the energy identity.

See also [[feedback_new_detector_first_run]], [[project_spectral_borelpvm_constructed]].
