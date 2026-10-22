# Actual positive mass-shell Lorentz transformations

Scope: one new mathematical support module. This branch retires no axioms by itself.
The integrator will combine it with the independent Fourier pullback and bosonic
second-quantization constructions before replacing any ScalarField data.

## Exact construction

For m>0, energy(p)=sqrt(||p||^2+m^2) and shell(p)=(energy(p),p).
For a proper orthochronous Lorentz matrix Lambda, shellMap is the spatial part
of Lambda*shell(p). Lorentz preservation supplies the squared energy identity;
Cauchy-Schwarz and Lambda00>0 supply positive time, so transformed vectors stay
on the positive sheet. Matrix multiplication and inverse then give a genuine
homeomorphism, without an assumed action or measure-preservation witness.

The derivative matrix is Lambda_ss + Lambda_s0*p^T/energy(p). Multiplication
on the right by a determinant-one upper shear makes that matrix a lower-right
minor. Since det(Lambda)=1, its determinant is the (0,0) entry of the inverse
of the sheared matrix. The metric inverse formula eta*Lambda^T*eta gives
exactly energy(shellMap(p))/energy(p), a positive number.

The nonnegative Jacobian change-of-variables theorem applies to the preimage
of every measurable set, including sets of infinite measure. Multiplying the
Jacobian by the transformed density 1/(2*energy(shellMap(p))) recovers the
original density 1/(2*energy(p)). No integrability of that density over all
space, finite total measure, spectral theorem, or representation axiom is
assumed. Transposition is proved to remain proper orthochronous and exported
for the actual inverse-Fourier convention.

## Controls and statement validity

The identity map is instantiated at arbitrary momentum. A real rational boost
with cosh=5/3, sinh=4/3 moves mass-three rest momentum to (4,0,0). Its Jacobian
at rest is 5/3, so the construction does not silently replace Lorentz boosts
by Euclidean rotations or Lebesgue-volume-preserving maps. Actual weighted
measure preservation is instantiated at this same boost.

All proof bodies are checked by the kernel. The headline closure is exactly
propext, Classical.choice, Quot.sound. There is no ScalarField import, no new
axiom or admitted proof, and no change to any existing declaration.

## Lookup and implementation evidence

Mathlib searches found the nonnegative change-of-variable theorem
lintegral_image_eq_lintegral_abs_det_fderiv_mul in Function/Jacobian.lean,
adjugate_fin_succ_eq_det_submatrix, inv_eq_left_inv, mul_inv_rev, and
LinearMap.det_toLin. No existing in-house WignerRep module was found; its
mention in MathLibDebt was a proposed construction, not a usable theorem.

Initial iterations retain import-path, finite-coordinate normalization, and
continuous-linear-map elaboration failures. Builds08/09 had a simplifier loop
only in the boost control, fixed by using the sufficient smaller simp set.
The final successful build10 has source-bound before/after input hashes.

## Audit classifications

Four logical-honesty scans report zero findings. The unused-hypothesis scan
reports two low-confidence findings: energy_pos and energy_contDiff. Both
use m>0 through positivity to establish strictly positive sqrt arguments;
these are tactic-hidden uses, not missing mathematical premises. energy_sq
explicitly names its redundant positive-mass hypothesis with an underscore:
the algebraic square identity also holds at zero mass, while all downstream
inverse/Jacobian and positive-sheet theorems require positive mass.
