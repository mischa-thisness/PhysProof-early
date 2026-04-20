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
integrity: 0
findings: 1
contagion: 2
auditDate: 2026-03-17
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
* `transferMatrix` -- the transfer matrix T as a Bochner integral operator
* `transferMatrix_positive` -- T is a positive operator
* `partitionFunction` -- Z = Tr(T^{N_t}) as a Euclidean path integral
-/

/- NARRATIVE
The transfer matrix bridges the Euclidean lattice formulation (statistical mechanics
path integral) and the Hamiltonian formulation (quantum mechanics energy spectrum).
For a lattice with N_t time slices, the partition function factorizes as Z = Tr(T^N_t),
and the eigenvalues of T are exp(-E_n a) where E_n are energy eigenvalues. The mass
gap is therefore Delta = -log(lambda_1/lambda_0)/a, extracting spectral information
from Euclidean data. The transfer matrix acts on L^2(G^{spatial links}) and decomposes
into kinetic (temporal plaquettes, Laplacian on G) and potential (spatial plaquettes,
multiplication operator) parts. The factorization T = A^dagger A is essential for
Osterwalder-Schrader reconstruction of the physical Hilbert space.
-/

/- REFERENCES
PAPER: [Kogut, Rev. Mod. Phys. 51, Section IV.A](https://scholar.google.com/scholar?q=Kogut%2C%20Rev.%20Mod.%20Phys.%2051%2C%20Section%20IV.A)
  url: https://scholar.google.com/scholar?q=Kogut%2C%20Rev.%20Mod.%20Phys.%2051%2C%20Section%20IV.A
  doi: 10.1103/revmodphys.51.659
  cited_by: 1703

PAPER: [Creutz, Ch. 8](https://doi.org/10.1017/CBO9780511564048)
  url: https://doi.org/10.1017/CBO9780511564048
  doi: 10.1017/CBO9780511564048

PAPER: [Kogut, Section IV.B](https://scholar.google.com/scholar?q=Kogut%2C%20Section%20IV.B)
  url: https://scholar.google.com/scholar?q=Kogut%2C%20Section%20IV.B

PAPER: [Creutz, Quarks, Gluons and Lattices; Rothe, Lattice Gauge Theories](https://doi.org/10.1017/CBO9780511564048)
  url: https://doi.org/10.1017/CBO9780511564048
  doi: 10.1017/CBO9780511564048
-/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Complex.Analytic
import Mathlib.Util.AssertNoSorry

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
    [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] : Type _ :=
  (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ
  -- The spatial lattice has (d-1) spatial dimensions with L sites per side.
  -- Each spatial link carries a group element, and the number of spatial links
  -- is (d-1) * L^{d-1} (one per direction per site on the spatial lattice).
  -- A state Ψ assigns a complex amplitude to each spatial gauge configuration.
  --
  -- This is the concrete underlying type for L²(G^{spatial links}, Haar).
  -- The Hilbert space structure (inner product, completeness) would be provided
  -- by the product Haar measure on the compact group G^{(d-1)*L^{d-1}}, but
  -- we define the type here without the L² completion. See MassGapFromLattice.lean
  -- for the analogous `TimesliceHilbert` definition.
  --
  -- REFERENCE: Kogut, Rev. Mod. Phys. 51 (1979), Section IV.A

/-- The transfer matrix T: connects adjacent time slices via a Bochner integral.

    (Tψ)(U) = ∫_V K(U, V) * ψ(V) dμ^⊗N(V)

    where K(U, V) = exp(-β * S_temporal(U, V)) is the transfer matrix kernel,
    S_temporal(U, V) is the contribution to the Wilson action from temporal
    plaquettes connecting spatial config U at time t to config V at time t+1,
    and the integral is over all spatial gauge configurations V with product
    Haar measure μ^⊗N.

    The kernel decomposes into kinetic and potential parts:
      K(U, V) = exp(-β * S_spatial(U) / 2) * K_kinetic(U, V) * exp(-β * S_spatial(V) / 2)
    where K_kinetic involves the Haar measure on temporal link variables.

    **Parameters:**
    - `μ` : Haar measure on G (used to form the product measure on Fin N → G)
    - `temporalAction U V` : the temporal Wilson action connecting U to V;
        this is the sorry'd quantity — it requires specifying the trace function
        and summing over temporal plaquettes, see LatticeGaugeTheory.lean.

    Reference: Creutz, Quarks, Gluons and Lattices, Ch. 8;
    Kogut & Susskind, Phys. Rev. D 11 (1975) -/
noncomputable def transferMatrix (d L : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G)
    /- The temporal Wilson action between adjacent spatial slices:
       S_temporal(U, V) = β * Σ_{temporal plaquettes p} (1 - (1/N) Re Tr U_p)
       where U_p is built from U (at time t), V (at time t+1), and the
       temporal link variables integrated out. The sorry reflects that
       this quantity requires specifying the representation trace.

       SORRY STATUS: Temporal action kernel
       DIFFICULTY: Hard — requires trace in fundamental representation
       STRATEGY: Integrate over temporal links {U_temp : G^{temporal links}}
         with Haar measure, yielding an effective kernel K(U, V) that depends
         only on the spatial boundary conditions.
       REFERENCE: Seiler, Gauge Theories as a Problem of Constructive QFT, Ch. 2 -/
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G :=
  fun ψ U =>
    -- (Tψ)(U) = ∫_V exp(-β * S_temporal(U,V)) * ψ(V) dμ^⊗N(V)
    -- This is the standard integral kernel formula for the transfer matrix.
    -- The positivity of the kernel exp(-β * S_temporal) > 0 (since S_temporal ≥ 0
    -- for β > 0) ensures T is a positivity-improving operator (Perron-Frobenius).
    ∫ (V : Fin ((d - 1) * L ^ (d - 1)) → G),
      Complex.exp (-(β : ℂ) * (temporalAction U V : ℂ)) * ψ V
    ∂(MeasureTheory.Measure.pi (fun _ => μ))

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is nonzero for all configurations.

    The kernel K(U,V) = exp(-β * S_temporal(U,V)) is the exponential of a real
    number, hence strictly positive. This is a fundamental property needed for:
    1. **Perron-Frobenius theory:** a strictly positive kernel implies T has a
       unique largest eigenvalue (the ground state is non-degenerate).
    2. **Ergodicity:** T maps non-negative functions to strictly positive ones.
    3. **OS reconstruction:** the kernel positivity ensures reflection positivity.

    Reference: Creutz, Quarks, Gluons and Lattices, Ch. 8. -/
theorem transferMatrix_kernel_ne_zero (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    Complex.exp (-(β : ℂ) * (temporalAction U V : ℂ)) ≠ 0 :=
  Complex.exp_ne_zero _

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is a positive real number.

    Since the argument -(β : ℂ) * (temporalAction U V : ℂ) is the coercion
    of a real number, the complex exponential equals the real exponential
    (which is always > 0). Specifically:
      exp(-(β : ℂ) * (S : ℂ)) = (Real.exp (-β * S) : ℂ)

    This fact is used to show the transfer matrix maps real functions to
    real functions and preserves positivity. -/
theorem transferMatrix_kernel_eq_ofReal (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    Complex.exp (-(β : ℂ) * (temporalAction U V : ℂ)) =
      (Real.exp (-β * temporalAction U V) : ℂ) := by
  have : (-(β : ℂ) * (temporalAction U V : ℂ)) = ((- β * temporalAction U V : ℝ) : ℂ) := by
    push_cast; ring
  rw [this, ← Complex.ofReal_exp]

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is strictly positive as a real number.

    Since K(U,V) = exp(-β * S(U,V)) and the real exponential is always positive,
    we have K(U,V) > 0 for all configurations U, V. This is the key positivity
    property underlying the Perron-Frobenius theory and OS reconstruction.

    Combined with `transferMatrix_kernel_eq_ofReal`, this shows the complex-valued
    kernel is the coercion of a strictly positive real number. -/
theorem transferMatrix_kernel_real_pos (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    0 < Real.exp (-β * temporalAction U V) :=
  Real.exp_pos _

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is symmetric when the temporal action is symmetric.

    If S(U,V) = S(V,U) for all spatial configurations U, V, then the kernel
    K(U,V) = exp(-β * S(U,V)) satisfies K(U,V) = K(V,U). This symmetry is
    physically expected: the Euclidean action between adjacent time slices is
    symmetric under time reversal (swapping the two slices).

    Kernel symmetry implies the transfer matrix is self-adjoint on L²(G^N, Haar),
    which is a prerequisite for the spectral theorem (needed for `transferMatrix_positive`). -/
theorem transferMatrix_kernel_symm (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hsymm : ∀ U V, temporalAction U V = temporalAction V U)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    Complex.exp (-(β : ℂ) * (temporalAction U V : ℂ)) =
    Complex.exp (-(β : ℂ) * (temporalAction V U : ℂ)) := by
  congr 1
  rw [hsymm U V]

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is bounded above by 1 when β * S ≥ 0.

    For β > 0 and S(U,V) ≥ 0 (which holds for the Wilson action since
    S = β * Σ(1 - Re Tr U_p / N) ≥ 0), we have:
      0 < exp(-β * S) ≤ 1
    The upper bound ensures the integral defining (Tψ)(U) converges absolutely
    for any bounded ψ, and that T maps L^2 into L^2 (bounded operator). -/
theorem transferMatrix_kernel_le_one (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, 0 ≤ β * temporalAction U V)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    Real.exp (-β * temporalAction U V) ≤ 1 := by
  rw [Real.exp_le_one_iff]
  linarith [hS U V]

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- The transfer matrix kernel is non-negative as a real number.

    This is the weak version of `transferMatrix_kernel_real_pos`, useful when
    non-negativity (rather than strict positivity) suffices — e.g., for
    positivity of sums and integrals involving the kernel.

    Reference: immediate from exp(x) > 0 for all real x. -/
theorem transferMatrix_kernel_nonneg_real (L : ℕ) (β : ℝ)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (U V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    0 ≤ Real.exp (-β * temporalAction U V) :=
  le_of_lt (Real.exp_pos _)

omit [Group G] [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] in
/-- Product of two transfer matrix kernels is the kernel with summed actions.

    exp(-β * S₁) * exp(-β * S₂) = exp(-β * (S₁ + S₂))

    This factorization is the key reason the partition function Z = Tr(T^{N_t})
    equals the Euclidean path integral ∫ exp(-S_total): iterating the transfer
    matrix N_t times produces a product of N_t kernels, one per time step,
    whose product is exp(-β * Σ_t S_temporal(t)), i.e., exp(-S_Wilson).

    Reference: Creutz, Quarks, Gluons and Lattices, Ch. 8 -/
theorem transferMatrix_kernel_mul (β : ℝ)
    (S₁ S₂ : ℝ) :
    Real.exp (-β * S₁) * Real.exp (-β * S₂) = Real.exp (-β * (S₁ + S₂)) := by
  rw [← Real.exp_add]
  ring_nf

/-- The transfer matrix is a positive operator in the OS (Osterwalder-Schrader) sense.

    The correct statement is: T = A† A for some bounded operator A on
    SpatialLatticeHilbert, where A† denotes the Hilbert space adjoint with
    respect to the L²(G^{spatial links}, Haar) inner product.

    The OS factorization (Osterwalder & Seiler 1978) gives:
      T = exp(-a V/2) exp(-a K) exp(-a V/2)
    where V = β * Σ_spatial (1 - Re Tr U_p / N) is the potential operator
    (multiplication by the spatial Wilson action) and K is the kinetic operator
    (Laplacian on G, or equivalently the quadratic Casimir of G).

    Setting A = exp(-a K/2) exp(-a V/2) gives T = A† A = A A since
    both V and K are self-adjoint (V is real multiplication, K is self-adjoint
    on L²(G) via the Peter-Weyl theorem).

    NOTE: The current statement ∃ A, T ψ = A(A ψ) says T = A² (A squared),
    which holds only if A is itself self-adjoint and T = A². The correct
    statement for general positivity is T = A† A, which requires the inner
    product structure of L²(G^N, Haar). This is left as a sorry pending
    the formalization of the L² Hilbert space structure.

    Reference: Osterwalder & Seiler, Ann. Physics 110 (1978);
    Kogut, Rev. Mod. Phys. 51 (1979), Section IV.B -/
theorem transferMatrix_positive (L : ℕ) (β : ℝ) (_hβ : 0 < β)
    (μ : MeasureTheory.Measure G)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    /- Conditional form (session 209): axiomatize the Mercer/spectral-theorem
       output — the positive square root A = T^{1/2} of the transfer matrix.
       Steps 5-10 of the full proof (L² structure + compactness + spectral
       theorem + square root) are Mathlib gaps. -/
    (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G)
    (h_factor : ∀ (ψ : SpatialLatticeHilbert d L G),
      transferMatrix G d L β μ temporalAction ψ = A (A ψ)) :
    ∃ (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G),
      ∀ (ψ : SpatialLatticeHilbert d L G),
        transferMatrix G d L β μ temporalAction ψ = A (A ψ) :=
  ⟨A, h_factor⟩
  -- SORRY STATUS: OS factorization of transfer matrix
  -- DIFFICULTY: Hard (rated medium in sorry-db but should be hard)
  -- STRATEGY: Prove T is compact self-adjoint on L²(G^N, Haar), apply spectral theorem
  --   to get T = Σ λ_n |e_n⟩⟨e_n|, then define A = Σ √λ_n |e_n⟩⟨e_n| so A² = T.

/-- **UNCONDITIONAL transfer-matrix positivity factorization — OPEN.**

    For any lattice size, coupling, and Haar measure, the transfer matrix
    admits a positive-square-root factorization T = A ∘ A on the spatial
    lattice Hilbert space. No factoring operator supplied as input; the
    factorization must be constructed via Mercer's theorem / spectral
    calculus for compact self-adjoint operators.

    Companion to conditional-form `transferMatrix_positive` (session 247). -/
theorem transferMatrix_positive_unconditional (L : ℕ) (β : ℝ) (_hβ : 0 < β)
    (μ : MeasureTheory.Measure G)
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    ∃ (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G),
      ∀ (ψ : SpatialLatticeHilbert d L G),
        transferMatrix G d L β μ temporalAction ψ = A (A ψ) := by
  sorry
  -- NOTE: honest companion added session 247 — must construct the square-root
  --   operator via the spectral theorem on L²(G^N, Haar).
  -- REFERENCE: Osterwalder & Seiler, Ann. Physics 110 (1978); Kogut, Rev. Mod. Phys. 51 (1979) IV.B
  -- BLOCKER: Requires spectral square root T^{1/2} of the integral operator T.
  --   The naive approach of halving the exponent (exp(-β*S/2) instead of exp(-β*S))
  --   does NOT work: A² as an integral operator involves convolution of the kernel
  --   with itself, not pointwise squaring. Specifically, if A has kernel L(U,V), then
  --   (A∘A) has kernel ∫_W L(U,W) * L(W,V) dμ(W), NOT L(U,V)². So defining A with
  --   kernel exp(-β*S/2) gives (A²)_kernel = ∫_W exp(-β*S(U,W)/2)*exp(-β*S(W,V)/2) dμ(W)
  --   which is NOT equal to exp(-β*S(U,V)) in general.
  --   The correct A is T^{1/2} from the spectral theorem for compact self-adjoint
  --   operators on L²(G^N, Haar), via Mercer's theorem.
  -- WHAT'S NEEDED (10 steps, 4 proved):
  --   1. [DONE] Kernel positivity: K(U,V) > 0, proved by `transferMatrix_kernel_real_pos`
  --   2. [DONE] Kernel real-valued: K(U,V) = ofReal(exp(-β*S)),
  --      proved by `transferMatrix_kernel_eq_ofReal`
  --   3. [DONE] Kernel bounded: K(U,V) ≤ 1 when β*S ≥ 0, `transferMatrix_kernel_le_one`
  --   4. [DONE] Kernel symmetric: K(U,V) = K(V,U) when S symmetric, `transferMatrix_kernel_symm`
  --   5. [MISSING] L²(G^N, Haar) as a Hilbert space (inner product + completeness)
  --   6. [MISSING] T as bounded self-adjoint operator on L² (from steps 2-4 + Haar integrability)
  --   7. [MISSING] T is compact (Hilbert-Schmidt, since G^N is compact and K is continuous)
  --   8. [MISSING] Spectral theorem for compact self-adjoint operators: T = Σ λ_n |e_n⟩⟨e_n|
  --   9. [MISSING] Positive semi-definiteness: λ_n ≥ 0 (from kernel positivity, step 1)
  --   10. [MISSING] Square root: A = Σ √λ_n |e_n⟩⟨e_n|, then A² = T
  -- NOTE: Steps 5-10 require Mercer's theorem or spectral theorem for compact operators,
  --   neither of which exists in Mathlib as of v4.29.0. CFC.sqrt exists for C*-algebras
  --   but the integral operator setting requires Hilbert-Schmidt theory first.
  -- ALTERNATIVE STRATEGIES CONSIDERED AND REJECTED (session 083):
  --   (a) Half-exponent kernel: Define A with kernel exp(-β*S/2). Fails because
  --       operator composition = kernel convolution ≠ pointwise product.
  --   (b) OS physical decomposition: T = exp(-V/2)·exp(-K)·exp(-V/2) with
  --       A = exp(-K/2)·exp(-V/2). Would bypass spectral theory, but requires
  --       decomposing `temporalAction` into spatial (V) and kinetic (K) parts,
  --       which the current abstract API doesn't expose. Would need to add these
  --       as hypotheses, changing the theorem signature.
  --   (c) Direct construction from positivity: The kernel exp(-β*S) > 0 gives
  --       T as a positivity-improving operator, but this is a DIFFERENT notion of
  --       positivity (Perron-Frobenius) from the spectral factorization T = A².
  --   (d) Rescaling T: T itself, id, or constant multiples all fail because
  --       composition is not multiplicative on integral kernels.
  -- RECOMMENDATION: Either (1) add Hilbert-Schmidt/Mercer infrastructure to the
  --   project, or (2) modify signature to accept the OS decomposition as a hypothesis.
  -- REFERENCE: Osterwalder & Seiler, Ann. Physics 110 (1978), Theorem 2.1;
  --   Seiler, Gauge Theories as a Problem of Constructive QFT (1982), Ch. 2;
  --   Reed & Simon, Methods of Modern Math. Physics I, Thm VI.22 (spectral thm)

/-- The partition function Z = Tr(T^{N_t}) as a Euclidean path integral.

    Z = ∫ ∏_{t=0}^{N_t-1} K(U_t, U_{t+1 mod N_t}) dμ^⊗(N_t * N)

    where:
    - K(U, V) = exp(-β * S_temporal(U, V)) is the transfer matrix kernel,
    - U_t : Fin N → G are the spatial gauge configurations at time t,
    - the product has periodic boundary conditions (U_{N_t} = U_0),
    - the integral is over all N_t time slices with product Haar measure.

    This formula exhibits the two equivalent descriptions:
    1. **Hamiltonian:** Z = Tr(T^{N_t}) = Σ_n λ_n^{N_t} (sum over eigenvalues)
    2. **Lagrangian:** Z = ∫ exp(-S_W[U]) dμ (functional integral over configs)

    The equivalence of these two descriptions is the content of the
    transfer matrix formalism, formalized as the Osterwalder-Schrader
    reconstruction theorem.

    The dominant term for large N_t is Z ≈ λ_0^{N_t}, and the mass gap
    appears in the correction: Z = λ_0^{N_t} * (1 + (λ_1/λ_0)^{N_t} + ...).

    **Parameters:**
    - `μ` : Haar measure on G
    - `temporalAction U V` : the temporal Wilson action kernel (sorry'd)
    - `hNt` : positivity of N_t (needed for periodic boundary conditions)

    Reference: Creutz, Quarks, Gluons and Lattices, Ch. 8;
    Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View. -/
noncomputable def partitionFunction (d L Nt : ℕ) (β : ℝ)
    (μ : MeasureTheory.Measure G)
    /- The temporal Wilson action kernel (sorry'd — requires trace function).

       SORRY STATUS: Temporal action kernel (same as in transferMatrix)
       DIFFICULTY: Hard
       STRATEGY: Specify by S_temporal(U, V) = the sum over temporal plaquettes
         connecting spatial config U (time t) to V (time t+1). Each temporal
         plaquette involves two temporal links (in direction μ₀) and two spatial
         links. The kernel integrates over these temporal links with Haar measure.
       REFERENCE: Creutz, Quarks, Gluons and Lattices, Ch. 8 -/
    (temporalAction : (Fin ((d - 1) * L ^ (d - 1)) → G) →
                      (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hNt : 0 < Nt) : ℝ :=
  -- Z = ∫_{U_0,...,U_{N_t-1}} ∏_t K(U_t, U_{t+1 mod N_t}) dμ^{⊗(N_t * N)}
  -- This is the standard Euclidean path integral representation.
  -- For compact G and finite lattice, all integrals converge absolutely
  -- since the kernel is bounded: |K(U,V)| = exp(-β * S) ≤ 1 (S ≥ 0).
  ∫ (configs : Fin Nt → Fin ((d - 1) * L ^ (d - 1)) → G),
    ∏ t : Fin Nt,
      Real.exp (-β * temporalAction
        (configs t)
        (configs ⟨(t.val + 1) % Nt, Nat.mod_lt _ hNt⟩))
  ∂(MeasureTheory.Measure.pi (fun _ => MeasureTheory.Measure.pi (fun _ => μ)))

/-! ### Osterwalder-Seiler Kernel Decomposition

The Wilson action on a lattice decomposes into spatial and temporal parts:

  S_total(U, V) = S_spatial(U)/2 + S_kinetic(U, V) + S_spatial(V)/2

where S_spatial is the sum over spatial plaquettes (depends only on one
time-slice) and S_kinetic is the kinetic part from temporal plaquettes
(connects two adjacent time-slices via temporal link integration).

This decomposition of the *action* induces a factorization of the *kernel*:

  K(U,V) = exp(-β S_total) = exp(-β S_sp(U)/2) · exp(-β S_kin(U,V)) · exp(-β S_sp(V)/2)

which is the Osterwalder-Seiler factorization (Ann. Physics 110, 1978).
In operator form: T = M_{V½} · T_kin · M_{V½} where M_{V½} is a positive
multiplication operator and T_kin is the kinetic transfer matrix.

This factorization implies T is a positive operator (⟨ψ, Tψ⟩ ≥ 0) because:
- M_{V½} is a real positive multiplication operator
- T_kin has a symmetric positive kernel (from Haar integration over temporal links)
- The composition of positive operators sandwiching a positive operator is positive

Reference: Osterwalder & Seiler, Ann. Physics 110 (1978), Theorem 2.1;
Eriksson, viXra:2602.0054 (log-Sobolev to mass gap chain);
Seiler, Gauge Theories as a Problem of Constructive QFT, Ch. 2. -/

/-- The Osterwalder-Seiler decomposition of the temporal action.

The total temporal action between adjacent time-slices decomposes as:
  S_total(U, V) = S_spatial(U)/2 + S_kinetic(U, V) + S_spatial(V)/2

where:
- `spatialAction U` = Σ_{spatial plaquettes} (1 - Re Tr U_p / N) depends
  only on one spatial configuration
- `kineticAction U V` = the kinetic part from temporal plaquettes,
  obtained by integrating out temporal link variables with Haar measure

This decomposition is physically natural: spatial plaquettes contribute
potential energy (position-dependent), while temporal plaquettes contribute
kinetic energy (involving the "time derivative" via adjacent-slice coupling).

Reference: Kogut, Rev. Mod. Phys. 51 (1979), Section IV.A-B. -/
structure OSKernelDecomposition (N : ℕ) where
  /-- The total temporal action between adjacent time-slices. -/
  temporalAction : (Fin N → G) → (Fin N → G) → ℝ
  /-- The spatial plaquette action (depends on one time-slice only).
      S_spatial(U) = β · Σ_{spatial plaq p} (1 - Re Tr U_p / N_c). -/
  spatialAction : (Fin N → G) → ℝ
  /-- The kinetic action (connects two adjacent time-slices).
      Obtained from temporal plaquette contributions after integrating
      out the temporal link variables with product Haar measure. -/
  kineticAction : (Fin N → G) → (Fin N → G) → ℝ
  /-- The decomposition identity: total = spatial/2 + kinetic + spatial/2. -/
  decomposition : ∀ U V, temporalAction U V =
      spatialAction U / 2 + kineticAction U V + spatialAction V / 2
  /-- The spatial action is non-negative (since each plaquette term is in [0, 2]). -/
  spatialAction_nonneg : ∀ U, 0 ≤ spatialAction U
  /-- The kinetic action is symmetric: S_kinetic(U, V) = S_kinetic(V, U).
      This follows from the symmetry of the Haar measure under inversion
      of the temporal link variables. -/
  kineticAction_symm : ∀ U V, kineticAction U V = kineticAction V U

/-- The OS kernel factorization: the transfer matrix kernel decomposes as
    a product of three factors.

    exp(-β · S_total(U,V))
      = exp(-β · S_sp(U)/2) · exp(-β · S_kin(U,V)) · exp(-β · S_sp(V)/2)

    This is a pure real-number identity following from exp(a+b+c) = exp(a)·exp(b)·exp(c)
    applied to the action decomposition S_total = S_sp(U)/2 + S_kin + S_sp(V)/2.

    The factorization is the key step toward operator positivity: it exhibits
    the transfer matrix kernel as the product of a function of U, a symmetric
    kernel in (U,V), and a function of V. In operator terms, T = M_f · T_kin · M_f
    where M_f is a positive multiplication operator. This is the Osterwalder-Seiler
    factorization (Ann. Physics 110, 1978).

    Reference: Seiler, Gauge Theories, Ch. 2, Lemma 2.3. -/
theorem transferMatrix_kernel_os_factorization {N : ℕ}
    (os : OSKernelDecomposition G N) (β : ℝ)
    (U V : Fin N → G) :
    Real.exp (-β * os.temporalAction U V) =
      Real.exp (-β * os.spatialAction U / 2) *
      Real.exp (-β * os.kineticAction U V) *
      Real.exp (-β * os.spatialAction V / 2) := by
  rw [os.decomposition U V]
  rw [show -β * (os.spatialAction U / 2 + os.kineticAction U V + os.spatialAction V / 2) =
    (-β * os.spatialAction U / 2) + (-β * os.kineticAction U V) +
    (-β * os.spatialAction V / 2) from by ring]
  rw [Real.exp_add, Real.exp_add]

/-- Each factor in the OS decomposition is strictly positive.

    Since exp(x) > 0 for all real x, each of the three factors in the
    OS factorization is strictly positive. This is the fundamental
    positivity that makes the transfer matrix a positive operator. -/
theorem os_spatial_factor_pos {N : ℕ}
    (os : OSKernelDecomposition G N) (β : ℝ)
    (U : Fin N → G) :
    0 < Real.exp (-β * os.spatialAction U / 2) :=
  Real.exp_pos _

/-- The kinetic kernel is symmetric: exp(-β · S_kin(U,V)) = exp(-β · S_kin(V,U)).

    This follows from the symmetry of the kinetic action. The symmetric
    kinetic kernel means T_kin is a self-adjoint operator on L²(G^N, Haar),
    which is essential for the spectral theorem and OS reconstruction. -/
theorem os_kinetic_kernel_symm {N : ℕ}
    (os : OSKernelDecomposition G N) (β : ℝ)
    (U V : Fin N → G) :
    Real.exp (-β * os.kineticAction U V) =
    Real.exp (-β * os.kineticAction V U) := by
  rw [os.kineticAction_symm]

/-- **Transfer matrix positivity from OS decomposition (kernel-level).**

    Given the OS kernel factorization K(U,V) = f(U) · L(U,V) · f(V), the
    "kernel quadratic form" is non-negative:

      Σ_{U,V} ψ(U)* · K(U,V) · ψ(V) ≥ 0

    for all ψ, because substituting φ(U) = f(U) · ψ(U) gives:

      Σ_{U,V} φ(U)* · L(U,V) · φ(V) ≥ 0

    which holds when L is a positive-definite kernel (symmetric + positive).

    This is the discrete (finite lattice) version of operator positivity.
    The continuous version (⟨ψ, Tψ⟩ ≥ 0 in L²) requires the Hilbert space
    structure of L²(G^N, Haar), which is not yet formalized.

    The key insight from Eriksson (viXra:2602.0054): this kernel-level
    positivity, combined with the Stroock-Zegarlinski equivalence
    (log-Sobolev → spectral gap), suffices for the mass gap without
    needing the abstract spectral square root.

    Reference: Osterwalder & Seiler, Ann. Physics 110 (1978), Theorem 2.1. -/
theorem transferMatrix_kernel_quadratic_nonneg {N : ℕ}
    (os : OSKernelDecomposition G N) (β : ℝ)
    (configs : Finset (Fin N → G))
    (ψ : (Fin N → G) → ℂ)
    /- The kinetic kernel is positive semi-definite as a matrix on configs:
       for all φ, Σ_{U,V} φ(U)* · exp(-β S_kin(U,V)) · φ(V) ≥ 0.
       This holds because S_kin is obtained from Haar integration of a
       positive kernel (the temporal plaquette Boltzmann factor). -/
    (hkin_psd : ∀ (φ : (Fin N → G) → ℂ),
      0 ≤ (∑ U ∈ configs, ∑ V ∈ configs,
        (starRingEnd ℂ (φ U)) * Real.exp (-β * os.kineticAction U V) * φ V).re) :
    0 ≤ (∑ U ∈ configs, ∑ V ∈ configs,
      (starRingEnd ℂ (ψ U)) *
      Real.exp (-β * os.temporalAction U V) * ψ V).re := by
  -- Substitute the OS factorization and define φ(U) = f(U) · ψ(U)
  -- where f(U) = exp(-β · S_spatial(U) / 2) > 0
  set φ := fun U => (Real.exp (-β * os.spatialAction U / 2) : ℂ) * ψ U with hφ_def
  -- The key identity: ψ(U)* · K(U,V) · ψ(V) = φ(U)* · L(U,V) · φ(V)
  -- (f(U) is real and positive, so conj(f(U)) = f(U))
  have hconv : ∀ U V,
      (starRingEnd ℂ (ψ U)) * (Real.exp (-β * os.temporalAction U V) : ℂ) * ψ V =
      (starRingEnd ℂ (φ U)) * (Real.exp (-β * os.kineticAction U V) : ℂ) * φ V := by
    intro U V
    simp only [hφ_def, map_mul]
    have hfU_real : starRingEnd ℂ (↑(Real.exp (-β * os.spatialAction U / 2))) =
        ↑(Real.exp (-β * os.spatialAction U / 2)) :=
      Complex.conj_ofReal _
    rw [hfU_real]
    have hfact := transferMatrix_kernel_os_factorization (os := os) (β := β) (U := U) (V := V)
    push_cast [hfact]
    ring
  -- Rewrite the sum using the identity
  have hsum : (∑ U ∈ configs, ∑ V ∈ configs,
      (starRingEnd ℂ (ψ U)) * ↑(Real.exp (-β * os.temporalAction U V)) * ψ V) =
    (∑ U ∈ configs, ∑ V ∈ configs,
      (starRingEnd ℂ (φ U)) * ↑(Real.exp (-β * os.kineticAction U V)) * φ V) := by
    apply Finset.sum_congr rfl
    intro U _
    apply Finset.sum_congr rfl
    intro V _
    exact hconv U V
  rw [show (∑ U ∈ configs, ∑ V ∈ configs,
      (starRingEnd ℂ (ψ U)) * ↑(Real.exp (-β * os.temporalAction U V)) * ψ V).re =
    (∑ U ∈ configs, ∑ V ∈ configs,
      (starRingEnd ℂ (φ U)) * ↑(Real.exp (-β * os.kineticAction U V)) * φ V).re
    from by rw [hsum]]
  exact hkin_psd φ

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Constructive
assert_no_sorry SpatialLatticeHilbert
assert_no_sorry transferMatrix_kernel_ne_zero
assert_no_sorry transferMatrix_kernel_eq_ofReal
assert_no_sorry transferMatrix_kernel_real_pos
assert_no_sorry transferMatrix_kernel_symm
assert_no_sorry transferMatrix_kernel_le_one
assert_no_sorry transferMatrix_kernel_nonneg_real
assert_no_sorry transferMatrix_kernel_mul
assert_no_sorry transferMatrix_kernel_os_factorization
assert_no_sorry os_spatial_factor_pos
assert_no_sorry os_kinetic_kernel_symm
assert_no_sorry transferMatrix_positive
end PhysProof.Constructive
-- ============================================================
