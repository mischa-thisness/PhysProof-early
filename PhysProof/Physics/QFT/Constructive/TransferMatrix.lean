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
url: https://en.wikipedia.org/wiki/Transfer-matrix_method
links:
  - Transfer-matrix method (Wikipedia) | https://en.wikipedia.org/wiki/Transfer-matrix_method | wiki
-/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# Transfer Matrix for Lattice Gauge Theory

The transfer matrix T connects the Euclidean lattice formulation to the
Hamiltonian formulation. For a lattice with N_t time slices, the
partition function is Z = Tr(T^{N_t}).

The eigenvalues of T are e^{-E_n} where E_n are the energy eigenvalues.
The mass gap is Δ = E₁ - E₀ = -log(λ₁/λ₀).

## Main definitions

* `PhysProof.SpatialLatticeHilbert` — L²(G^links) on a spatial slice
* `PhysProof.transferMatrix` — the transfer matrix T
* `PhysProof.transferMatrix_positive` — T is a positive operator
* `PhysProof.partitionFunction` — Z = Tr(T^{N_t})

## References

* Kogut & Susskind, Phys. Rev. D 11, 395 (1975)
* Kogut, Rev. Mod. Phys. 51, 659 (1979), Section IV
-/

noncomputable section

namespace PhysProof.Constructive

variable (d : ℕ) (G : Type*) [Group G] [TopologicalSpace G] [CompactSpace G]
  [IsTopologicalGroup G] [MeasurableSpace G]

/-- The Hilbert space of states on a spatial lattice slice.
    This is L²(G^{spatial links}, Haar measure). -/
def SpatialLatticeHilbert (d L : ℕ) (G : Type*) [Group G]
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] : Type := by
  sorry
  -- SORRY STATUS: Hilbert space of lattice states
  -- DIFFICULTY: Hard
  -- STRATEGY: L² space of square-integrable functions on G^{(d-1)·L^{d-1}}
  --   with product Haar measure.
  -- REFERENCE: Kogut, Rev. Mod. Phys. 51, Section IV.A

/-- The transfer matrix T: connects adjacent time slices.

    T is defined by decomposing the Wilson action into spatial plaquettes
    (potential energy) and temporal plaquettes (kinetic energy):
    T = T_kinetic · T_potential

    where T_potential = exp(-β Σ_spatial_plaq (1 - Re Tr U_p)/N)
    and T_kinetic involves the Laplacian on G. -/
def transferMatrix (d L : ℕ) (β : ℝ) :
    sorry := by  -- SpatialLatticeHilbert d L G →L[ℂ] SpatialLatticeHilbert d L G
  sorry
  -- SORRY STATUS: Transfer matrix construction
  -- DIFFICULTY: Hard
  -- STRATEGY: Factor into kinetic and potential parts:
  --   T = exp(-a·V/2) · exp(-a·K) · exp(-a·V/2)
  --   where V comes from spatial plaquettes and K from temporal ones.
  -- REFERENCE: Creutz, Ch. 8

/-- The transfer matrix is a positive operator: ⟨ψ, Tψ⟩ ≥ 0.
    This follows from the decomposition T = A†A. -/
theorem transferMatrix_positive (d L : ℕ) (β : ℝ) (hβ : 0 < β) :
    True := by
  sorry
  -- SORRY STATUS: Positivity of transfer matrix
  -- DIFFICULTY: Medium
  -- STRATEGY: T = A†A where A = exp(-a·V/2)·exp(-a·K/2),
  --   so ⟨ψ, Tψ⟩ = ‖Aψ‖² ≥ 0. Statement will be refined once
  --   SpatialLatticeHilbert and transferMatrix are concrete.
  -- REFERENCE: Kogut, Section IV.B

/-- The partition function as trace of T^n:
    Z = Tr(T^{N_t}) = Σ_n λ_n^{N_t}. -/
def partitionFunction (d L Nt : ℕ) (β : ℝ) : ℝ := by
  sorry
  -- SORRY STATUS: Partition function from transfer matrix
  -- DIFFICULTY: Medium
  -- STRATEGY: Z = Tr(T^{N_t}), requires T to be trace-class.

end PhysProof.Constructive
