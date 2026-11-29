---
name: project_offdiagonal_spectral_form
description: "s660–s668 — off-diagonal sesquilinear spectral form ⟨x,E(S)y⟩ in SpectralMeasure.lean. Diagonal μ_x lifted to off-diagonal μ_{x,y} via polarization; s664 packaged as literal ComplexMeasure ℝ; s665 the INTEGRAL layer (offDiagIntegral ∫f dμ_{x,y} + keystone offDiagIntegral_indicator). s668: 6 more axiom-clean bricks — the J-vN INPUTS: bounded⇒integrable, measure-level + integral parallelogram law, bounded-symbol add/sub. NEXT = general-f sesquilinearity (J-vN/simple-density, now has both analytic inputs) then Riesz f(A)."
metadata:
  node_type: memory
  type: project
  originSessionId: d4c9d810-2787-4442-81f9-29110f76eeb3
---

**The off-diagonal arc** lives in `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`,
namespace `ProjectionValuedMeasure`, right after `scalarPVMMeasure_parallelogram`.
It lifts the **diagonal** scalar spectral measure `μ_x(S) = ‖E(S)x‖² = Re⟨x,E(S)x⟩`
(the s660–s661 diagonal layer: `scalarPVMMeasure_eq_re_inner`, `_smul`, `_parallelogram`)
up to the **off-diagonal** sesquilinear form `⟨x, E(S) y⟩`, the complex measure
`μ_{x,y}`. Continues the diagonal work in [[project_diagonal_spectral_arc]].

**s662 (5 axiom-clean theorems):**
- `inner_proj_collapse` — `⟨x,E(S)y⟩ = ⟨E(S)x,E(S)y⟩` (self_adjoint + apply_apply).
- `inner_proj_eq_polarization` — off-diag = polarization of `‖E(S)(x±y)‖²,‖E(S)(x±iy)‖²`
  via Mathlib `inner_eq_sum_norm_sq_div_four` on `(E(S)x,E(S)y)` + `map_add/sub/smul`.
  **The keystone**: every later off-diagonal fact reduces to this.
- `scalarPVMMeasure_polarization` — `⟨x,E(S)y⟩` from the diagonal measures
  `(μ_{x±y} S).toReal`, `(μ_{x±iy} S).toReal`.
- `inner_proj_conj_symm` — Hermitian symmetry `⟨y,E(S)x⟩ = conj⟨x,E(S)y⟩`.
- `inner_proj_pair_add` — finite additivity on disjoint bands (proj_pair_add + inner_add_right).

**s663 (1 axiom-clean theorem):**
- `hasSum_inner_proj` — countable additivity
  `HasSum (i↦⟨x,E(f i)y⟩) ⟨x,E(⋃f i)y⟩`. **Polarized-iUnion route**: each term is the
  polarization (`inner_proj_eq_polarization`) of four diagonal norm-square `HasSum`s
  (`hasSum_norm_sq_proj`); `HasSum` is closed under `(A−B+(C−D)i)/4`
  (`Complex.hasSum_ofReal.mpr` + `HasSum.sub/.add/.mul_right Complex.I/.div_const 4`);
  `convert hcomb using 2 with i` then `push_cast; ring` re-folds both leaves. First build.

With conj_symm + pair_add + hasSum, `S↦⟨x,E(S)y⟩` is now a **complete Hermitian
complex measure** `μ_{x,y}`.

**Key reusable pattern:** *polarization transports measure structure, not just values* —
once a complex set function is the fixed linear combination of finitely many real
positive ones, it inherits every measure-theoretic limit property (finite +
σ-additivity) by `HasSum`/limit linear-closure, no new analysis.

**Gotcha:** `RCLike.I` (Mathlib's `IK` in `inner_eq_sum_norm_sq_div_four`) vs
`Complex.I` is defeq via the `RCLike ℂ` instance — close the residual with a bare `rfl`.
`inner_conj_symm` is `⟪y,x⟫† = ⟪x,y⟫` (conj on the LEFT) — forward form
`inner_conj_symm (E(S)y) x`, not `←`.

**s664 — wrapper LANDED (`offDiagComplexMeasure`):** the s663 fork ("Measure.ofMeasurable
restriction vs E.proj-convention off Borel") resolved to restriction — the convention arm
is **provably dead** (E.proj total ⟹ ⟨x,E(S)y⟩ generically ≠0 off Borel ⟹ not_measurable'
can ONLY be the if-guard). There is **NO `VectorMeasure.ofMeasurable`** in Mathlib
(measureOf' is total `Set α→M`), so build a DIRECT guarded `VectorMeasure.mk`:
set fn `fun S => if MeasurableSet S then ⟨x,E(S)y⟩ else 0`, decidability via inline
`letI := Classical.propDecidable (MeasurableSet S)` (NOT `open scoped Classical in` —
parse-errors between docstring and `private def`). Fields: empty'=E(∅)=0,
not_measurable'=if_neg, **m_iUnion'=hasSum_inner_proj**. apply lemma = `if_pos hS`.
Import `Mathlib.MeasureTheory.Measure.Complex` (gives `ComplexMeasure α := VectorMeasure α ℂ`).
Alt route NOT taken: `(μ_{x±y}).toSignedMeasure` linear combo → `SignedMeasure.toComplexMeasure`
(free not_measurable'/m_iUnion', but doesn't reuse hasSum_inner_proj; use if `re`/`im` wanted).

**s665 — the INTEGRAL layer LANDED.** Mathlib has NO Bochner integration vs complex/vector
measures (only positive `Measure`), so `∫f dμ_{x,y}` is defined as the **polarization of 4
ordinary Bochner integrals** against the 4 positive diagonal measures — the textbook route.
Added to `SpectralMeasure.lean` (after the `scalarPVMMeasure_isFiniteMeasure` instance):
- `offDiagIntegral E f x y := (∫f∂μ_{x+y} − ∫f∂μ_{x−y} + (∫f∂μ_{x−iy} − ∫f∂μ_{x+iy})·I)/4`
- **`offDiagIntegral_indicator` (KEYSTONE)**: `∫ 1_S dμ_{x,y} = ⟨x,E(S)y⟩` — grounds the def
  as genuinely `∫·dμ_{x,y}`. Via `integral_indicator_const` + `scalarPVMMeasure_polarization`.
- `offDiagIntegral_indicator_eq_measure` (= `offDiagComplexMeasure E x y S`, explicit bridge)
- `offDiagIntegral_smul` (ℂ-homogeneity in f, no hyps), `offDiagIntegral_zero`
- grounded sesquilinearity: `_indicator_add_right`/`_smul_right`/`_conj_symm`
- `scalarPVMMeasure_smul_measure` (μ_{c•x}=‖c‖²•μ_x as measures, `Measure.ext`) +
  `integral_scalarPVMMeasure_smul` (∫f dμ_{c•x}=‖c‖²·∫f dμ_x). All axiom-clean (full build 0 errors).
**REQUIRED import:** `Mathlib.MeasureTheory.Integral.Bochner.Set` — the file only had
`Measure.*` modules, so `∫…∂μ` parsed as "expected token" and `integral_*` were Unknown.

**Big s665 gotcha — the real-smul instance diamond.** `integral_indicator_const` yields
`μ.real S • (1:ℂ)` in the `NormedSpace ℝ ℂ` Module-smul instance, which matches **NO** named
real-smul lemma's discrimination tree — `Complex.real_smul`, `RCLike.real_smul_eq_coe_mul`,
full `simp`, explicit `rw` ALL miss (`?r • ?z` "pattern not found"). **Fix idiom:** `show` the
goal into a freshly-written canonical `r • (1:ℂ)` (defeq retype) — THEN `RCLike.real_smul_eq_coe_mul`
fires; finish with `simp` (RCLike.ofReal vs Complex.ofReal coercion-defeq). Also: `unfold` leaves
a beta-redex `(fun t'=>…)t` that `rw` sees but the pretty-printer hides → use `simp only [offDiagIntegral]`
(beta-reduces) then `rw [integral_smul c f]` (EXPLICIT args dodge higher-order `?f a` matching).

**s668 — the Jordan–von Neumann INPUT bricks LANDED (6 axiom-clean lemmas).** Land the
inputs the general-f wall consumes, not the wall (bank-clean-layer, s605). After
`integral_scalarPVMMeasure_smul`:
- `scalarPVMMeasure_integrable_of_bounded` — bounded a.e.-s.m. f ⇒ Integrable vs any μ_v
  (`(integrable_const C).mono' hf_meas (Filter.Eventually.of_forall hbdd)`; uses the
  `IsFiniteMeasure` instance). The one lemma that discharges integrability everywhere.
- `scalarPVMMeasure_parallelogram_measure` — `μ_{x+y}+μ_{x−y} = (2:ENNReal)•(μ_x+μ_y)`
  (`ext S hS; simp [Measure.add_apply, Measure.smul_apply, smul_eq_mul]; exact <set-lemma>`;
  the `scalarPVMMeasure_smul_measure` template). NOTE file does NOT `open scoped ENNReal` →
  write `ENNReal`, not `ℝ≥0∞`.
- `integral_scalarPVMMeasure_parallelogram` (+ `_of_bounded`) — `∫f dμ_{x+y}+∫f dμ_{x−y}=2(∫f dμ_x+∫f dμ_y)`.
- `offDiagIntegral_add_of_bounded`, `offDiagIntegral_sub_of_bounded` — the existing add/sub with
  the 8 Integrable hyps discharged from `Measurable f`+bound via `.aestronglyMeasurable` (one
  witness covers all 4 measures — measurability MUST be measure-free, not AEStronglyMeasurable vs one μ).

**s668 refinement of the smul-diamond fix (the s665 gotcha RECURS at the integral level).**
`integral_smul_measure` yields `c.toReal • ∫…` in the **`Module ℝ ℂ` (NormedSpace)** smul; the
`Complex.real_smul` / `RCLike.real_smul_eq_coe_mul` lemmas are keyed on **`Algebra.toSMul`** —
defeq, different discrimination tree, so `rw` AND `simp` AND a defeq `change (2:ℝ)•_` ALL miss
(change re-resolves to the same Module instance). **The robust escape is a Module-keyed lemma:**
`rw [ENNReal.toReal_ofNat, two_smul (R := ℝ), two_mul]` turns both `(2:ℝ)•Z` and `2*Z` into `Z+Z`,
no coercion dance. **General lesson:** when an integral hands you a real-smul a tactic won't fire
on, ask which INSTANCE produced it (`integral_smul_measure`→`Module ℝ ℂ`) and pick the lemma keyed
on THAT (`two_smul`/`add_smul`/`smul_add`), not the Algebra/RCLike coercion lemmas.

**NEXT bricks (carry-forward):**
1. **Sesquilinearity in (x,y) for GENERAL bounded Borel f** — the genuinely HARD analytic step
   (NOT free): `v↦∫f dμ_v` is a QUADRATIC functional, so polarization→sesquilinear is the
   Jordan–von Neumann / simple-function-density argument. **s668 gave it BOTH analytic inputs**:
   the integral parallelogram law (additive) + `integral_scalarPVMMeasure_smul` (quadratic homog).
   Residual = the JvN bookkeeping (real-polarisation additivity, then ℝ- then ℂ-homogeneity by a
   density/continuity step). The residual is the DENSITY/CONTINUITY argument, not the algebra.
2. Then **Riesz-represent** `(x,y)↦⟨x,f(A)y⟩` to recover bounded `f(A)` off-diagonal —
   terminal capstone (Reed & Simon §VII; HARD/multi-session). `SpectralTheorem.lean:604-607/700-713`
   reconstruction fix-path wants `⟨Tx,y⟩=∫λ dμ_{x,y}`.

Downstream consumer confirmed by recon: `SpectralTheorem.lean` reconstruction.
Charter Layer 1 (in-house spectral theory). See [[heartbeats-data-source]].
