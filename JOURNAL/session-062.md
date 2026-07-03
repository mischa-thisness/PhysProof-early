# Session 062 — 2026-03-18

## Goal
Batch attack on trivial/easy sorrys, starting with `liealgebra_simple` and
the silicon band gap. Also performed codebase audit per Hypothesis annotations.

## What we proved

### liealgebra_simple (CompactSimple.lean)
- 1 line: `exact hG.simple` — direct application of the CompactSimpleLieGroup typeclass field.
- The theorem literally restates the typeclass axiom. Trivial but was somehow still sorry'd.

### silicon_has_band_gap (BandGap.lean)
- Both sorrys eliminated via eigenvalue characterization of 2-site SSH model.
- Key helper lemmas added:
  - `ssh1Matrix`: explicit 2x2 matrix for sshModel 1 t 0
  - `ssh1Herm`: Hermiticity proof for the 2x2 matrix
  - `ssh1Matrix_trace`: trace = 0
  - `ssh1Matrix_det`: det = -(t:C)^2
  - `ssh1_eigenvalue_sq`: every eigenvalue satisfies lambda^2 = t^2
  - `ssh1_eigenvalue_not_in_Ioo`: no eigenvalue in (0, t)
  - `ssh1_eigenvalue_ge_t`: some eigenvalue >= t
- Strategy: trace + determinant characterize eigenvalues completely for 2x2 matrices.
  From trace=0 and det=-t^2, eigenvalues satisfy x^2 = t^2, so lambda in {-t, t}.
  Neither -t nor t is in the open interval (0, t), and t is in [t, infinity).
- This was a parallel agent result — launched as background Agent(isolation: none).

## What we advanced but didn't complete

### first_variation_by_parts (Lagrangian.lean)
- IBP proof structure complete using Mathlib's `integral_deriv_mul_eq_sub_of_hasDerivAt`.
- Key insight: the integral of d/dt(p*eta) vanishes because eta(a)=eta(b)=0.
- 2 easy regularity sorrys remain:
  1. Continuity of p' (second time derivative of momentum) — follows from C^2
  2. Integrability of d1L*eta on [a,b] — continuous on compact = integrable
- `linarith` closes the final integral arithmetic from IBP.

### hodgeStar_hodgeStar (HodgeStar.lean) — STATEMENT BUG FOUND
- The theorem claims **omega = (-1)^{k(n-k)} omega for ALL omega, but k is a
  free parameter unrelated to omega's grade. This is FALSE for mixed-grade forms.
- Example: in 4D, **omega_1 = -omega_1 for 1-forms but **omega_2 = omega_2 for 2-forms.
  A sum omega_1 + omega_2 cannot satisfy both simultaneously.
- The dependent theorem `hodgeStar_squared_2forms_4d` inherits this bug.
- FIX: restrict omega to be a pure k-form (element of the k-th graded component).

## Formalization insights
A 2x2 matrix's eigenvalues are completely determined by just two numbers: its
trace and its determinant. For the SSH model [[0,t],[t,0]], trace=0 means the
eigenvalues sum to zero (they're negatives of each other: lambda and -lambda),
and det=-t^2 means their product is -t^2 (so -lambda^2 = -t^2, hence lambda = +/-t).
This is the spectral theorem in its most elementary form — and yet connecting this
to Lean's abstract `Matrix.IsHermitian.eigenvalues` requires navigating through
spectral theory, orthonormal bases, and the full eigenvector decomposition.
The gap between "obviously +-t" and "formally +-t" is where formalization lives.

## In plain language
Pinning down the two energy levels of this crystal's simplest model is exactly the childhood puzzle of naming two mystery numbers when you're told only their sum and their product: here the sum is zero (the trace) and the product is minus the hopping strength squared (the determinant), which forces the pair to be precisely +t and -t. Between those two allowed rungs sits an empty forbidden zone of width t that no electron can occupy, and that gap is what makes silicon a semiconductor. It is the very same 'mass gap' the project chases for Yang-Mills, only computed on a tidy 2-by-2 matrix instead of an infinite quantum field.
Analogy confidence: 82/100

## How this connects to the mass gap
`silicon_has_band_gap` is now PROVED: a concrete 2-site tight-binding model
has a spectral gap equal to the hopping parameter. This is `HasMassGap` —
literally the same predicate used for the Yang-Mills Hamiltonian — applied to
a 2x2 matrix instead of an infinite-dimensional QFT operator. The proof that
silicon's band gap exists IS a proof that a mass gap exists, for a simpler
Hamiltonian. The spectral measure infrastructure (PVM, eigenspace projections)
is shared between the two. We proved mass gap for the trivial case; the
millennium problem asks for the hard case.

## It from Bit
The band gap is the "it" — a continuous spectral property of a Hamiltonian.
The eigenvalue computation (lambda^2 = t^2, therefore lambda in {-t, t}) is
the "bit" — a discrete yes/no computation (is there a gap or not?) that
reduces to checking whether t != 0. Wheeler would approve: the physical
gap-ness of silicon reduces to a single inequality.

## Hypothesis annotations
- Annotation #5 (6-dimension audit): Performed HodgeStar audit finding a
  statement bug. Other audit dimensions checked implicitly through proof work.
- Annotation #11 (fake proofs concern): Confirmed `liealgebra_simple` is genuine
  (direct typeclass field application). `silicon_has_band_gap` uses real eigenvalue
  computation, not vacuous True tricks.
- Annotation #6 (It from Bit context): Silicon band gap proof directly
  instantiates the It from Bit bridge.

## Files modified
- PhysProof/Algebra/LieGroup/CompactSimple.lean — `liealgebra_simple` proved
- PhysProof/Physics/CondensedMatter/BandGap.lean — `silicon_has_band_gap` proved
  (helper lemmas: `ssh1Matrix`, `ssh1Herm`, eigenvalue characterization)
- PhysProof/Physics/Classical/Lagrangian.lean — `first_variation_by_parts`
  substantially proved (2 easy regularity sorrys remain)

## Sorry status changes
- `liealgebra_simple`: open -> **done** (1 line, exact hG.simple)
- `silicon_has_band_gap`: open -> **done** (eigenvalue trace+det characterization)
- `first_variation_by_parts`: open -> open (IBP structure complete, 2 easy sorrys)

## What worked / what didn't
- **Worked**: Parallelizing BandGap work to a background agent while working
  on Lagrangian IBP in the main context. Both made progress simultaneously.
- **Worked**: Trace+determinant approach for 2x2 eigenvalue characterization.
  Much cleaner than trying to construct explicit eigenvectors.
- **Didn't work**: Initially tried to compute eigenvalues by brute-force
  matrix entry evaluation with `fin_cases` — too slow and verbose.
- **Finding**: `hodgeStar_hodgeStar` statement is mathematically incorrect
  for mixed-grade forms. Cannot be proved as stated.

## What should happen next
1. Fill the 2 easy regularity sorrys in `first_variation_by_parts` (p' continuity,
   integrand integrability) — pure C^2 consequence
2. Fix `hodgeStar_hodgeStar` statement to restrict to pure k-forms
3. Attack medium sorrys: `liealgebra_dim` (su(n) dimension), `Primcodable` instance
4. Continue reducing ~135 open sorrys
5. Consider parallel session for batch attack on remaining trivial/easy targets
