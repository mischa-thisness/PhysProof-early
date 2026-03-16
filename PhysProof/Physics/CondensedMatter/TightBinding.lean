/- @dashboard
id: tight_binding
label: Tight Binding
phase: 1
difficulty: medium
blocks: band_gap
blockedBy: crystal_lattice
desc: Tight-binding Hamiltonian as Hermitian matrix, wraps to UnboundedOperator
relevance: Simplest model producing band structure -- bounded operator on C^N with domain=top
diffRationale: 6 sorrys (sshModel, matrix_isHermitian, toCLM, toUnboundedOperator, isSelfAdjoint, spectrum_eq_eigenvalues). Key bridge from finite-dim to spectral framework.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 10
url: https://en.wikipedia.org/wiki/Tight_binding
links:
  - Matrix.IsHermitian | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Hermitian.html | mathlib
  - Su-Schrieffer-Heeger model (Wikipedia) | https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model | wiki
  - Hubbard model (Wikipedia) | https://en.wikipedia.org/wiki/Hubbard_model | wiki
---
# Tight-Binding Hamiltonian

This file defines the tight-binding Hamiltonian on a crystal lattice --
the simplest model that produces band structure and band gaps.

## Main definitions

* `PhysProof.TightBindingHamiltonian` -- a tight-binding Hamiltonian
  specified by hopping integrals and on-site energies.
* `PhysProof.TightBindingHamiltonian.toMatrix` -- the Hamiltonian as
  a Hermitian matrix.
* `PhysProof.TightBindingHamiltonian.toUnboundedOperator` -- wrapped
  as an UnboundedOperator with domain = top.

## Physics context

The tight-binding model approximates electrons in a crystal as hopping
between atomic orbitals on lattice sites:

  H = - sum_{<i,j>} t_{ij} |i><j| + sum_i V_i |i><i|

where t_{ij} is the hopping amplitude between sites i and j, and V_i
is the on-site energy at site i. This is a bounded self-adjoint
operator on C^N (finite-dimensional), making it the simplest nontrivial
instance of the spectral gap framework.

The key insight for PhysProof: a tight-binding Hamiltonian is a
BOUNDED operator, so it wraps into UnboundedOperator with domain = top.
Its spectral gap (= band gap) is exactly HasMassGap applied to this
operator. No new spectral theory needed -- the existing infrastructure
handles it directly.

## References

* Ashcroft & Mermin, *Solid State Physics*, Ch. 10
* Kittel, *Introduction to Solid State Physics*, Ch. 9
-/

import PhysProof.Physics.CondensedMatter.CrystalLattice
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.LinearAlgebra.Matrix.Hermitian

set_option autoImplicit false

noncomputable section

namespace PhysProof

/-- A tight-binding Hamiltonian on N sites.

The Hamiltonian is specified by:
- `hopping i j`: the hopping integral between sites i and j
- `onsite i`: the on-site energy at site i

The resulting operator is H = sum_{i,j} hopping(i,j) |i><j| + sum_i onsite(i) |i><i|
which is a Hermitian matrix on C^N. -/
structure TightBindingHamiltonian (N : ℕ) where
  /-- Hopping integrals t_{ij} between sites -/
  hopping : Fin N → Fin N → ℂ
  /-- On-site energies V_i -/
  onsite : Fin N → ℝ
  /-- Hermiticity: H_{ij} = conj(H_{ji}) -/
  hermitian : ∀ (i j : Fin N),
    hopping i j = starRingEnd ℂ (hopping j i)

/-- The SSH (Su-Schrieffer-Heeger) model: a 1D chain with alternating
hopping amplitudes t1, t2. This is the simplest model with a
topological band gap.

The chain has 2N sites with hopping pattern:
  --t1--t2--t1--t2--t1--t2--

When t1 /= t2, there is a band gap of size 2|t1 - t2|. -/
def sshModel (N : ℕ) (t1 t2 : ℝ) : TightBindingHamiltonian (2 * N) :=
  sorry
  -- SORRY STATUS: SSH model construction
  -- DIFFICULTY: Easy
  -- STRATEGY: Set hopping(2k, 2k+1) = t1, hopping(2k+1, 2k+2) = t2

/-- The tight-binding Hamiltonian as a Hermitian matrix on C^N. -/
def TightBindingHamiltonian.toMatrix {N : ℕ}
    (H : TightBindingHamiltonian N) : Matrix (Fin N) (Fin N) ℂ :=
  Matrix.of (fun i j => H.hopping i j + if i = j then (H.onsite i : ℂ) else 0)

/-- The matrix of a tight-binding Hamiltonian is Hermitian. -/
theorem TightBindingHamiltonian.matrix_isHermitian {N : ℕ}
    (H : TightBindingHamiltonian N) :
    H.toMatrix.IsHermitian :=
  sorry
  -- SORRY STATUS: Hermiticity of tight-binding matrix
  -- DIFFICULTY: Easy
  -- STRATEGY: Unfold toMatrix, use H.hermitian and onsite being real

/-- The tight-binding Hamiltonian as a continuous linear map on C^N.
Since the space is finite-dimensional, this is automatically bounded. -/
def TightBindingHamiltonian.toCLM {N : ℕ}
    (H : TightBindingHamiltonian N) :
    EuclideanSpace ℂ (Fin N) →L[ℂ] EuclideanSpace ℂ (Fin N) :=
  sorry
  -- SORRY STATUS: Matrix to CLM conversion
  -- DIFFICULTY: Easy
  -- STRATEGY: Use Matrix.toLin' composed with the toMatrix

/-- The tight-binding Hamiltonian as an UnboundedOperator with domain = top.

This is the key bridge: a bounded operator on a finite-dimensional space
is trivially an unbounded operator with full domain. This lets us apply
the entire spectral gap / HasMassGap framework to band gap problems. -/
def TightBindingHamiltonian.toUnboundedOperator {N : ℕ}
    (H : TightBindingHamiltonian N)
    [Fact (0 < N)] :
    UnboundedOperator (EuclideanSpace ℂ (Fin N)) :=
  sorry
  -- SORRY STATUS: Wrap CLM as UnboundedOperator
  -- DIFFICULTY: Easy
  -- STRATEGY: Set domain = top, domain_dense is trivial for top,
  --   toFun is the CLM restricted to the (trivial) submodule inclusion

/-- The wrapped UnboundedOperator is self-adjoint.
(Self-adjointness for bounded operators with full domain
reduces to symmetry, which follows from Hermiticity.) -/
theorem TightBindingHamiltonian.isSelfAdjoint {N : ℕ}
    (H : TightBindingHamiltonian N)
    [Fact (0 < N)] :
    H.toUnboundedOperator.IsSelfAdjoint :=
  sorry
  -- SORRY STATUS: Self-adjointness of tight-binding operator
  -- DIFFICULTY: Medium
  -- STRATEGY: For bounded operators on full domain, self-adjoint = symmetric.
  --   Symmetry follows from Hermiticity of the matrix.
  -- REFERENCE: Reed & Simon Vol. I, Thm VIII.2 (Hellinger-Toeplitz)

/-- The spectrum of a tight-binding Hamiltonian is the set of eigenvalues
of the Hermitian matrix. (Finite-dimensional spectral theorem.) -/
theorem TightBindingHamiltonian.spectrum_eq_eigenvalues {N : ℕ}
    (H : TightBindingHamiltonian N) [Fact (0 < N)] :
    H.toUnboundedOperator.spectrum =
      { z : ℂ | ∃ (v : EuclideanSpace ℂ (Fin N)),
        v ≠ 0 ∧ H.toCLM v = z • v } :=
  sorry
  -- SORRY STATUS: Spectrum = eigenvalues for finite-dim
  -- DIFFICULTY: Medium
  -- STRATEGY: Standard finite-dimensional spectral theorem.
  --   Every Hermitian matrix is diagonalizable with real eigenvalues.

end PhysProof
