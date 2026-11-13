# Worker Submission Receipt — `gemini-schwartz-yukawa-o4-control-2026-11-12`

- **Task ID**: `gemini-schwartz-yukawa-o4-control-2026-11-12`
- **Branch**: `gemini/schwartz-yukawa-o4-control-2026-11-12`
- **Owner / Byline**: `Gemini 4 Carbon (Antigravity worker)`
- **Base Commit (`origin/main`)**: `221e73044454f2a8a991b36c2a289ab453773d8f`
- **Worktree**: `/home/mischa/projects/PhysProof/.worktrees/gemini-schwartz-yukawa-o4-control-2026-11-12`
- **Owned Paths**:
  - `PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`
  - `META/gemini-schwartz-yukawa-o4-control-2026-11-12/receipt.md`
- **Preserved Existing Statements**: `100%` (new module + receipt only; zero existing files modified).

## Summary of Mathematical Construction

Prior positive controls on Schwartz space either had rank $\le 1$ with vanishing connected variance
(`zeroSchwartzTwoPoint` and `integralProductSchwartzTwoPoint` in `SchwartzOSTheory.lean`;
`reflectedProductForm L` and `timeKernelForm` in `SchwartzPositiveControls.lean`) or broke $O(4)$
time-space rotation symmetry via an axis-split kernel
(`massiveGaussianKernel m (x, y) = exp(-m |x₀ - y₀| - (1/2) ‖x⃗ - y⃗‖²)` in
`SchwartzMassiveControl.lean`).

`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean` constructs the genuine massive free-scalar
(Yukawa) Euclidean 2-point Schwinger functional in **100% pure Lean kernel** (`0 sorry`, `0` custom
axioms, `propext` / `Classical.choice` / `Quot.sound` only), across five sections (112 declarations):

1. **General $O(E)$-Invariant Momentum-Space Yukawa Form on $\mathcal{S}(E, \mathbb{R})$**:
   - `schwartzComplexify`, `schwartzFourierReal`, `schwartzFourierReal_injective`: continuous
     linear complexification $\mathcal{S}(E, \mathbb{R}) \toL[\mathbb{R}] \mathcal{S}(E, \mathbb{C})$
     and real-domain Schwartz Fourier transform via `SchwartzMap.fourierTransformCLM ℂ`, proved
     injective via `FourierTransformInv` on Schwartz space.
   - `schwartzOrthogonalPullback`, `schwartzFourierReal_orthogonal`,
     `schwartzFourierReal_compSubConst`: exact orthogonal equivariance
     $\mathcal{F}(f \circ R)(\xi) = \mathcal{F}(f)(R\xi)$ for any $R : E \simeqₗᵢ[\mathbb{R}] E$
     (via Haar measure preservation of linear isometries) and translation phase law
     $\mathcal{F}(\tau_a f)(\xi) = \mathbf{e}(-\langle a, \xi\rangle) \mathcal{F}(f)(\xi)$.
   - `yukawaMultiplier`, `yukawaIntegrand`, `integrable_yukawaIntegrand`, `yukawaFormGeneral`:
     bilinear form
     $S_{2,m}(f, g) = \operatorname{Re}\int_E \overline{\hat{f}(\xi)}\,\hat{g}(\xi)\,((2\pi)^2\|\xi\|^2 + m^2)^{-1}\,d\xi$
     for any finite-dimensional real inner-product Borel space $E$ and $m > 0$.
   - `yukawaFormGeneral_symm`, `yukawaFormGeneral_continuous_left`,
     `yukawaFormGeneral_continuous_right`, `yukawaFormGeneral_self_nonneg`,
     `yukawaFormGeneral_self_pos_of_ne_zero`, `yukawaFormGeneral_self_eq_zero_iff`,
     `yukawaFormGeneral_orthogonal_invariant`, `yukawaFormGeneral_translate_invariant`,
     `yukawaFormGeneral_cluster` (cocompact cluster decay via the Riemann-Lebesgue lemma
     `tendsto_integral_exp_inner_smul_cocompact`).

2. **1D Improper Cosine-Laplace Integral & Massive Slice Fourier Inversion**:
   - `integral_Ioi_exp_neg_mul_cos`:
     $\int_0^\infty e^{-\omega t}\cos(p_0 t)\,dt = \omega / (p_0^2 + \omega^2)$ for $\omega > 0$.
   - `fourier_exp_neg_abs`:
     $\mathcal{F}(t \mapsto (2\omega)^{-1} e^{-\omega |t|})(\xi_0) = ((2\pi \xi_0)^2 + \omega^2)^{-1}$.
   - `fourierInv_yukawaSlice`:
     $\int_{\mathbb{R}} \mathbf{e}(\xi_0 u) \cdot (((2\pi \xi_0)^2 + \omega^2)^{-1} : \mathbb{C})\,d\xi_0 = (2\omega)^{-1} e^{-\omega |u|}$
     via continuous $L^1$ Fourier inversion (`Continuous.fourierInv_fourier_eq`).

3. **4D Spacetime Split, Spatial-Momentum Laplace Representation & OS Reflection Positivity**:
   - `spacetimeSplit`, `measurePreserving_spacetimeSplit`: measure-preserving decomposition
     $\mathrm{Spacetime4} \simeq^m \mathbb{R} \times \mathrm{EuclideanSpace3}$.
   - `yukawaDispersion`, `spatialSliceFourier`, `yukawaLaplaceMode`, `continuous_yukawaLaplaceMode`:
     relativistic dispersion $\omega_m(\vec{\xi}) = \sqrt{(2\pi)^2\|\vec{\xi}\|^2 + m^2}$ and
     spatial-momentum Laplace mode $\mathcal{L}_m f(\vec{\xi})$.
   - `yukawaSlice_fubini_identity`, `yukawaForm_timeReflect_eq_laplace`,
     `yukawaForm_timeReflect_self_eq_laplace`, `yukawaForm_reflection_pos`: exact Fubini-Fourier
     bridge equating the momentum-space Yukawa form $S_{2,m}(\theta f, g)$ on positive-time
     Schwartz test functions to
     $\int_{\mathbb{R}^3} (2\omega_m(\vec{\xi}))^{-1}\operatorname{Re}(\overline{\mathcal{L}_m f(\vec{\xi})}\,\mathcal{L}_m g(\vec{\xi}))\,d\vec{\xi}$,
     yielding $S_{2,m}(\theta f, f) = \int_{\mathbb{R}^3} (2\omega_m(\vec{\xi}))^{-1}\|\mathcal{L}_m f(\vec{\xi})\|^2\,d\vec{\xi} \ge 0$.
   - `yukawaForm`, `yukawaForm_o4_invariant`, `yukawaForm_reflection_symm`,
     `yukawaForm_translation_invariant`, `yukawaSchwartzTwoPoint`,
     `isOSReflectionPositive_yukawaForm`, `isBlockTranslateInvariant_yukawaForm`.

4. **Mass-Gap Semigroup Decay, Strict Cauchy-Schwarz (`rank ≥ 2`), and $O(4)$ Discrimination**:
   - `yukawaLaplaceMode_timeShift`, `yukawa_semigroup_decay`: exact mode scaling
     $\mathcal{L}_m(\mathrm{timeShift}\,\tau\,f)(\vec{\xi}) = e^{-\omega_m(\vec{\xi})\tau}\mathcal{L}_m f(\vec{\xi})$
     and mass-gap bound $S_{2,m}(\theta f, \mathrm{timeShift}\,\tau\,f) \le e^{-m\tau} S_{2,m}(\theta f, f)$
     for $\tau \ge 0$ and positive-time $f$.
   - `yukawa_positiveTimeWitness_pos`, `yukawa_connected_variance_pos`,
     `yukawa_satisfies_massGapHypotheses`, `yukawaSchwartzTwoPoint_ne_zero`,
     `yukawaSchwartzTwoPoint_ne_integralProduct`.
   - `productTwoPoint`, `rankOne_cauchySchwarz_eq`, `reflectedRankOne_os_cauchySchwarz_eq`,
     `timeKernelForm_os_cauchySchwarz_eq`: rank-1 Cauchy-Schwarz equality laws.
   - `yukawaTwoPoint_strict_cauchySchwarz`, `yukawa_positiveTime_strict_cauchySchwarz`: strict
     Euclidean and positive-time OS Cauchy-Schwarz inequalities via cluster separation along
     `spatialRay`.
   - `yukawaForm_ne_productTwoPoint`, `yukawaForm_ne_reflectedProductForm`,
     `yukawaForm_ne_timeKernelForm`, `two_le_rank_osPreHilbert_yukawaForm`
     (`(2 : Cardinal) ≤ Module.rank ℝ (OSPreHilbert (yukawaForm m hm) ...)`).
   - `swapTimeSpace01`, `massiveGaussianKernel_not_o4_invariant`: explicit $O(4)$ symmetry breaking
     of the axis-split kernel from `SchwartzMassiveControl.lean`.

## Honest Scope & Directive Compliance

- **Directive Compliance (`DIRECTIVES.md`, "Schwartz OS prototype: controls before more generic lemmas")**:
  No generic lemmas on `OSPreHilbert` or `osTimeTranslate` for arbitrary `B` were added. Every
  theorem constructs or analyzes the concrete $O(d)$ / $O(4)$ Yukawa 2-point positive control and
  its discrimination from rank-1 / non-$O(4)$ controls.
- **2-Point Sector Scope**: `yukawaSchwartzTwoPoint m hm` formalizes the single-particle / 2-point
  Euclidean sector ($S_1 = 0$, $S_2 = (-\Delta + m^2)^{-1}$). Higher $n$-point Wick-factorized
  Gaussian Schwinger functionals, non-Gaussian interactions, and field-operator Wightman
  reconstruction (`qft.fieldMap`) are not constructed in this module.

## Validation Commands & Evidence

All commands were executed inside the isolated worktree
`/home/mischa/projects/PhysProof/.worktrees/gemini-schwartz-yukawa-o4-control-2026-11-12`:

1. **Targeted Lean Build (`LAKE_NO_EMIT=1`)**:
   ```sh
   LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.Axioms.SchwartzYukawaControl
   ```
   Output: `Build completed successfully (18267 jobs).` (`0` errors, `0` linter warnings; all 60
   `assert_no_sorry` and 60 `assert_pure_kernel` guards passed).

2. **Nuclear Import Gate (`0` `import Mathlib` added)**:
   ```sh
   bash scripts/check-imports.sh --gate
   ```
   Output: `imports GATE: green — 22 nuclear imports, at baseline.`

3. **Dashboard YAML & `PLAIN` Metadata Lint**:
   ```sh
   bash scripts/dashboard-yaml-lint.sh --summary
   ```
   Output: `dashboard-yaml-lint: 631/631 valid, 0 errors, 49 warnings`

4. **Conditional-Form Tautology Detector**:
   ```sh
   python3 scripts/detect-conditional-form.py --gate
   ```
   Output: `0` hits in `PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean` (26 baseline hits
   elsewhere; `.conditional-form-report.json` left clean in worktree).

## Integrator Handoff Requests

1. Add `import PhysProof.Physics.QFT.Axioms.SchwartzYukawaControl` to `PhysProof.lean` (root import
   umbrella) during integration.
2. Run full wrapper build, smoke checks, and canonical report/store regeneration at integrator
   closeout.
