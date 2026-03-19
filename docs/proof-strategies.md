# Proof Strategies for Priority Sorrys

A deep analysis of the most important open sorrys in PhysProof, with concrete mathematical
strategies and Lean4 implementation guidance.

## Priority 1: Free Scalar Field Mass Gap

**File:** `PhysProof/Physics/QFT/FreeField/ScalarField.lean`
**Target:** `freeScalarField_massGap`
**Difficulty:** Medium
**Why priority:** First complete proof target — sanity check that the Wightman framework
actually works for the simplest non-trivial case.

### Mathematical Strategy

The free scalar field with mass m > 0 satisfies the Wightman axioms and has mass gap = m.

**Construction:**
1. One-particle Hilbert space: H₁ = L²(H_m, dΩ_m) where H_m = {p : p² = m²} is the
   mass hyperboloid and dΩ_m is the Lorentz-invariant measure
2. Fock space: F(H₁) = ⊕ₙ H₁^{⊗n}_sym
3. Field operator: φ(f) = (a(f̂) + a*(f̂))/√2 where f̂ is the restriction of Fourier
   transform to H_m
4. Poincaré representation: second quantization of the natural action on H₁
5. Vacuum: the Fock vacuum Ω

**Mass gap proof:** The Hamiltonian H is the second quantization of the multiplication
operator ω(p) = √(|p|² + m²) on H₁. The spectrum of H on the n-particle subspace is
[nm, ∞). Therefore σ(H) = {0} ∪ [m, ∞), giving mass gap = m.

### Lean4 Approach

```
-- Key lemma chain:
-- 1. fock_hamiltonian_spectrum : σ(H) = {0} ∪ ⋃_n [nm, ∞)
-- 2. union_intervals_eq : ⋃_n [nm, ∞) = [m, ∞)
-- 3. Apply HasMassGap definition
```

The main technical challenge is defining the Fock space Hamiltonian rigorously and showing
its spectrum has the claimed form. This requires the one-particle energy operator
ω(p) ≥ m > 0.

---

## Priority 2: Lattice Yang-Mills Mass Gap (Finite Lattice)

**File:** `PhysProof/Targets/YangMillsMassGap.lean`
**Target:** `yang_mills_lattice_mass_gap`
**Difficulty:** Hard but known

### Mathematical Strategy

On a finite lattice Λ with spacing a and compact gauge group G:

1. **Configuration space:** A_Λ = G^{|edges|} is compact (product of compact group)
2. **Hilbert space:** H = L²(A_Λ, dμ_Haar) is finite-dimensional
3. **Transfer matrix:** T = exp(-aH_lat) where H_lat is the lattice Hamiltonian
4. **T is compact:** Because A_Λ is compact and T is an integral operator with
   continuous kernel
5. **T is positivity-improving:** exp(-βS) > 0 for the Wilson action S ≥ 0
6. **Perron-Frobenius:** The largest eigenvalue λ₀ of T is simple, with λ₀ > λ₁
7. **Mass gap:** Δ = -(1/a) log(λ₁/λ₀) > 0

### Key Lemma Chain

```
-- 1. compact_config_space : CompactSpace (G ^ edges)
-- 2. transfer_matrix_compact : IsCompact T
-- 3. transfer_matrix_positive : PositivityImproving T
-- 4. perron_frobenius : SimpleEigenvalue λ₀ ∧ λ₀ > λ₁
-- 5. mass_gap_from_eigenvalue_gap : Δ > 0
```

### Mathlib Resources

- `MeasureTheory.Measure.haar` for Haar measure on compact groups
- `Analysis.SpecificLimits.Basic` for eigenvalue estimates
- The Perron-Frobenius theorem is partially in Mathlib (for matrices)

---

## Priority 3: Bounded Transform (Spectral Theory)

**File:** `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean`
**Target:** Various sorrys in bounded transform construction
**Difficulty:** Hard

### Mathematical Strategy

For self-adjoint T, define B = T(I + T²)^{-1/2}.

**Key steps:**
1. Show (I + T²) is invertible: Since T is self-adjoint, T² ≥ 0, so I + T² ≥ I,
   hence (I + T²)^{-1} exists as bounded operator
2. Show (I + T²)^{-1/2} exists: by continuous functional calculus on the bounded
   positive operator (I + T²)^{-1}
3. B = T(I + T²)^{-1/2} is bounded with ‖B‖ ≤ 1: because
   |t/√(1+t²)| ≤ 1 for all t
4. B is self-adjoint: follows from T self-adjoint and functional calculus
5. σ(B) determines σ(T): the map t ↦ t/√(1+t²) is a homeomorphism
   ℝ → (-1,1), so σ(T) = {t/√(1-t²) : t ∈ σ(B)}

### Lean4 Approach

The key insight is to use Mathlib's `ContinuousFunctionalCalculus` (CFC) on the
bounded operator (I + T²)^{-1}, which is positive and bounded. Then B can be defined
via CFC applied to the function f(s) = √s · (1/√(1+1/s) - 1 + 1).

Actually simpler: define B directly via the resolvent. Since ±i are in the resolvent
set of T (proved in Spectrum.lean), we can form:

```
B = T · (I + T²)^{-1/2}
  = T · resolvent(T², -1)^{1/2}  -- via CFC
```

---

## Priority 4: Stone's Theorem

**File:** `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`
**Target:** `stones_theorem`
**Difficulty:** Very Hard (500-800 lines)

### Mathematical Strategy

**Forward direction** (H self-adjoint → U(t) = e^{-iHt} is strongly continuous unitary group):
1. Define U(t) via spectral theorem: U(t) = ∫ e^{-iλt} dE(λ)
2. U(t) is unitary: |e^{-iλt}| = 1
3. Strong continuity: dominated convergence (|e^{-iλt}ψ - ψ|² → 0)

**Reverse direction** (U(t) strongly continuous unitary → ∃ unique self-adjoint H):
1. Define Hψ = lim_{t→0} (U(t)ψ - ψ)/(it) on appropriate domain
2. Show H is self-adjoint (not just symmetric)
3. Show U(t) = e^{-iHt}

### Mathlib Resources

- The forward direction requires the spectral theorem (already axiomatized)
- `MeasureTheory.Integral.Bochner` for Bochner integrals
- `Topology.ContinuousFunction` for continuity arguments

---

## Priority 5: Reflection Positivity

**File:** `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean`
**Target:** Various sorrys
**Difficulty:** Hard

### Mathematical Strategy

Reflection positivity (RP) is the key condition in the OS axioms. It says:

For the time-reflection θ (which maps (τ, x) ↦ (-τ, x)):
- ⟨θf, f⟩ ≥ 0 for all f supported in the half-space τ > 0

This is the condition that enables reconstruction of a positive-definite inner product
on the Minkowski Hilbert space.

**Why it implies a mass gap:**
If the Schwinger 2-point function decays exponentially:
  S₂(x, y) ≤ C · e^{-Δ|x-y|}
then RP + this decay gives a mass gap Δ in the reconstructed Wightman theory.

---

## Easy Wins (Batch Targets)

### Regularity sorrys in Lagrangian.lean
- `first_variation_by_parts` p' continuity: follows from C² path assumption
- `first_variation_by_parts` integrand integrability: follows from continuity on [0,1]
- These are pure analysis lemmas, each ~10-20 lines

### MatrixLieGroup.lean instances
- Various `Fintype`, `DecidableEq` instances for matrix groups
- Mostly `inferInstance` or simple derivations

### CompactSimple.lean
- `liealgebra_dim`: dimension of su(n) = n² - 1
- Can be proved by counting basis elements of skew-Hermitian traceless matrices

### Convention.lean
- `Primcodable` instance for `SpacetimeIndex`
- Should be derivable from `Fin 4` Primcodable
