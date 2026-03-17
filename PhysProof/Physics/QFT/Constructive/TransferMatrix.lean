/- @dashboard
id: transfer
label: Transfer Matrix
phase: 4
difficulty: hard
blocks: lattice_gap
blockedBy: wilson
desc: Transfer matrix connects Euclidean lattice to Hamiltonian formulation
relevance: Connects the Euclidean lattice partition function to the Hamiltonian via Z = Tr(T^n), with eigenvalues exp(-E_n). The mass gap equals -log(lambda1/lambda0). This is how Euclidean lattice data yields spectral information.
diffRationale: Constructing the transfer matrix requires defining the Hilbert space of states on a spatial lattice slice, decomposing the Wilson action into spatial/temporal plaquettes, and proving T is a positive self-adjoint trace-class operator.
ref: Kogut & Susskind (1975)
url: https://en.wikipedia.org/wiki/Transfer-matrix_method_(statistical_mechanics)
links:
  - Transfer matrix method (Wikipedia) | https://en.wikipedia.org/wiki/Transfer-matrix_method_(statistical_mechanics) | wiki
  - Lattice gauge theory (Wikipedia) | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Partition function (Wikipedia) | https://en.wikipedia.org/wiki/Partition_function_(quantum_field_theory) | wiki
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - InnerProductSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Haar measure (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/Haar/Basic.html | mathlib
---
# Transfer Matrix for Lattice Gauge Theory

The transfer matrix T is the bridge between the Euclidean lattice formulation
(statistical mechanics) and the Hamiltonian formulation (quantum mechanics).
For a lattice with N_t time slices and periodic boundary conditions, the
partition function factorizes as Z = Tr(T^{N_t}).

The key insight: the eigenvalues of T are exp(-E_n * a) where E_n are the
energy eigenvalues and a is the lattice spacing. The mass gap is therefore
Delta = (E_1 - E_0) = -log(lambda_1 / lambda_0) / a, where lambda_0 > lambda_1
are the two largest eigenvalues.

The transfer matrix acts on the Hilbert space of states on a single spatial
time-slice: L^2(G^{spatial links}, product Haar measure). It decomposes into
a "kinetic" part (from temporal plaquettes, involving the Laplacian on G) and
a "potential" part (from spatial plaquettes, a multiplication operator).
The positivity T = A^dagger A (where A = exp(-a V/2) exp(-a K/2)) is
essential for the OS reconstruction to work.

## Main definitions

* `SpatialLatticeHilbert` -- L^2(G^{spatial links}) on a spatial slice
* `transferMatrix` -- the transfer matrix T
* `transferMatrix_positive` -- T is a positive operator
* `partitionFunction` -- Z = Tr(T^{N_t})
-/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import Mathlib.Analysis.InnerProductSpace.Basic

noncomputable section

namespace PhysProof.Constructive

variable (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G]
  [IsTopologicalGroup G] [MeasurableSpace G]

/-- The Hilbert space of states on a spatial lattice slice.

This is L^2(G^{links}, mu_Haar) where the product runs over all spatial
links on a single time slice of the lattice, and mu_Haar is the product
Haar measure on the compact group G. Each state Psi : G^{links} -> ℂ
represents a quantum state of the gauge field on the spatial lattice.

The transfer matrix T acts on this Hilbert space, propagating states
forward by one lattice time step. Its eigenvalues lambda_n = exp(-E_n a)
encode the energy spectrum, where a is the lattice spacing.

For SU(N) gauge theory on a (d-1)-dimensional spatial lattice of side L,
the Hilbert space is L^2(SU(N)^{(d-1) L^{d-1}}, mu_Haar), which is
infinite-dimensional even on a finite lattice.

Reference: Kogut, Rev. Mod. Phys. 51 (1979), Section IV.A;
Creutz, Quarks, Gluons and Lattices, Ch. 8. -/
def SpatialLatticeHilbert (d L : ℕ) (G : Type*) [Group G]
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] : Type := by
  sorry
  -- SORRY STATUS: Hilbert space of lattice states
  -- DIFFICULTY: hard
  -- STRATEGY: L^2 space of square-integrable functions on G^{(d-1)*L^{d-1}}
  --   with product Haar measure
  -- REFERENCE: Kogut, Rev. Mod. Phys. 51, Section IV.A

/-- The transfer matrix T: connects adjacent time slices.

    T is defined by decomposing the Wilson action into spatial plaquettes
    (potential energy) and temporal plaquettes (kinetic energy):
    T = T_kinetic · T_potential

    where T_potential = exp(-β Σ_spatial_plaq (1 - Re Tr U_p)/N)
    and T_kinetic involves the Laplacian on G. -/
noncomputable def transferMatrix (d L : ℕ) (β : ℝ) :
    SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G :=
  sorry
  -- SORRY STATUS: Transfer matrix construction
  -- DIFFICULTY: hard
  -- STRATEGY: Factor into kinetic and potential parts:
  --   T = exp(-a*V/2) * exp(-a*K) * exp(-a*V/2)
  --   where V comes from spatial plaquettes and K from temporal ones
  -- REFERENCE: Creutz, Quarks, Gluons and Lattices, Ch. 8

/-- The transfer matrix is a positive operator: <psi, T psi> >= 0.

Positivity follows from the Osterwalder-Schrader factorization T = A^dagger A,
where A = exp(-a V/2) exp(-a K/2). Since <psi, T psi> = ||A psi||^2 >= 0,
the transfer matrix is positive semi-definite. This positivity is essential
for the OS reconstruction: it ensures the reconstructed Hilbert space has a
positive-definite inner product and the Hamiltonian H = -log(T)/a is
well-defined with non-negative spectrum.

Reference: Kogut, Rev. Mod. Phys. 51 (1979), Section IV.B;
Osterwalder & Seiler, Ann. Physics 110 (1978). -/
theorem transferMatrix_positive (d L : ℕ) (β : ℝ) (hβ : 0 < β) :
    True := by
  sorry
  -- SORRY STATUS: Positivity of transfer matrix
  -- DIFFICULTY: medium
  -- STRATEGY: T = A^dagger A where A = exp(-a*V/2)*exp(-a*K/2),
  --   so <psi, T psi> = ||A psi||^2 >= 0
  -- REFERENCE: Kogut, Rev. Mod. Phys. 51, Section IV.B

/-- The partition function as the trace of T^{N_t}.

Z = Tr(T^{N_t}) = sum_n lambda_n^{N_t}

where lambda_n are the eigenvalues of the transfer matrix T and N_t is the
number of time slices. This formula connects the Euclidean partition function
(a functional integral over gauge configurations on the full lattice) to the
Hamiltonian formulation (the spectrum of the transfer matrix). The dominant
contribution comes from the largest eigenvalue lambda_0 = exp(-E_0 a), and
the mass gap controls the rate at which corrections from excited states
decay: lambda_1/lambda_0 = exp(-Delta a).

Reference: Creutz, Quarks, Gluons and Lattices, Ch. 8. -/
def partitionFunction (d L Nt : ℕ) (β : ℝ) : ℝ := by
  sorry
  -- SORRY STATUS: Partition function from transfer matrix
  -- DIFFICULTY: medium
  -- STRATEGY: Z = Tr(T^{N_t}), requires T to be trace-class
  -- REFERENCE: Creutz, Quarks, Gluons and Lattices, Ch. 8

end PhysProof.Constructive
