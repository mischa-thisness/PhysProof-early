/- @dashboard
id: qd_broadcast_circuit
label: GHZ Broadcast Circuit
phase: 6
difficulty: medium
blocks:
blockedBy: qd_density_operator, qd_objectivity_bound
desc: The GHZ branching state (|000⟩+|111⟩)/√2 built in the kernel — an actual vector in ℂ² ⊗ (ℂ² ⊗ ℂ²), not an oracle entry — with the partial trace over the two-qubit environment COMPUTED and proved equal to the maximally mixed qubit I/2 that broadcastQubitSetup declares as its system state. The oracle's ρ_S assignment stops being a stipulation and becomes a kernel-checked consequence of the broadcast state itself.
relevance: broadcastQubitSetup (ObjectivityBound, Part V) carries the GHZ profile at the ORACLE level — its entropy table is asserted, and the state (|000⟩+|111⟩)/√2 lived only in prose. This module closes the system-marginal leg of that gap. ghzVec is the state, ghzDensity = |GHZ⟩⟨GHZ| its pure density operator, and ghz_reduced_system proves traceRight ghzDensity = mixedQubit — so the setup's system-entropy oracle transfers by rewriting (ghz_system_entropy_from_circuit). The stretch theorem ghz_reduced_environment computes the other marginal too: the environment decoheres to the classical mixture (|00⟩⟨00| + |11⟩⟨11|)/2, the broadcast record itself. "Simulation" here means kernel computation, not numerics.
diffRationale: Medium. The state construction and norm are routine once the tensor inner-product API (TensorProduct.inner_tmul, s2025 Mathlib) is located; the marginal computation is a finite double sum where the only content is bookkeeping — expanding matrix elements of |GHZ⟩⟨GHZ| against an abstract stdOrthonormalBasis of the environment and killing cross terms with OrthonormalBasis.sum_inner_mul_inner.
ref: Zurek (2009), Nature Physics 5, 181
url: https://doi.org/10.1038/nphys1202
links:
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - GHZ state (Wikipedia) | https://en.wikipedia.org/wiki/Greenberger%E2%80%93Horne%E2%80%93Zeilinger_state | wiki
  - Blume-Kohout & Zurek, QD entanglement (2006) | https://arxiv.org/abs/quant-ph/0505031 | paper
  - Nielsen & Chuang, Quantum Computation (2000) | https://doi.org/10.1017/CBO9780511976667 | textbook
---
# The GHZ Broadcast Circuit: the oracle's ρ_S, computed

`broadcastQubitSetup : QDarwinismSetup 2` declares that the GHZ branching
state (|000⟩+|111⟩)/√2 has system marginal I/2 — but the state itself
appeared only in docstrings. This module builds the state in the kernel:

  ghzVec        : ℂ² ⊗ (ℂ² ⊗ ℂ²)          (the vector, norm 1)
  ghzDensity    : |GHZ⟩⟨GHZ|               (pure density operator)
  traceRight    : Tr_E |GHZ⟩⟨GHZ| = I/2    (the HEADLINE, ghz_reduced_system)
  traceLeft     : Tr_S |GHZ⟩⟨GHZ| = (|00⟩⟨00| + |11⟩⟨11|)/2   (stretch)

## What this is NOT (non-claims)

1. This verifies the SYSTEM marginal (and, via the stretch theorem, the
   joint environment marginal) only. The full entropy-oracle derivation —
   S(ρ_SF) for proper fragments F and the per-fragment splits of the
   two-qubit environment — needs indexed tensor products over `Fin N`,
   the deferred upgrade documented in `Redundancy.lean` and
   `SpectrumBroadcast.lean`. The oracle entries for proper fragments
   remain oracle entries.
2. No entropy VALUE is computed here. `ghz_system_entropy_from_circuit`
   transfers the symbolic equality S(Tr_E |GHZ⟩⟨GHZ|) =
   `broadcastQubitSetup.system_entropy` by rewriting along the headline;
   the number ln 2 is neither computed nor needed (the setup itself
   proves positivity via non-purity, never by eigenvalue computation).
3. Tracing over the environment JOINTLY is the bipartite S|(E₁E₂) split.
   It does not produce per-fragment marginals ρ_{E₁}, ρ_{E₂}; those are
   again blocked on the indexed-tensor-product upgrade of non-claim 1.
-/

/- NARRATIVE
This module closes a prose-to-kernel gap in the quantum-Darwinism stack. Since
session 841, broadcastQubitSetup has been the tree's first concrete
QDarwinismSetup instance, witnessing that the Redundancy module's hypotheses
are jointly satisfiable — but its entropy table was oracle data, justified by
a docstring narrative about the GHZ state (|000⟩+|111⟩)/√2 that existed
nowhere in the kernel. Here the state is built as an actual vector in
ℂ² ⊗ (ℂ² ⊗ ℂ²) from the computational basis, normalized (ghzVec_norm), and
packaged as the pure density operator |GHZ⟩⟨GHZ|. The headline theorem
ghz_reduced_system computes the partial trace over the two-qubit environment
and proves it equals mixedQubit — exactly the I/2 the oracle declares. The
proof is inner-product extensionality: inner_partialTraceRight_general
reduces the marginal's matrix elements to a finite sum over an abstract
orthonormal environment basis; expanding |GHZ⟩⟨GHZ| gives a 2×2 grid of
terms whose off-diagonal (cross-branch) contributions vanish by completeness
plus orthogonality of the branch records, while the two diagonal terms each
contribute half. A corollary transfers the setup's system-entropy oracle to
the computed state, and the stretch theorem ghz_reduced_environment computes
the complementary marginal: the environment side decoheres to the classical
record mixture (|00⟩⟨00| + |11⟩⟨11|)/2, built honestly as a DensityOperator
with its own hermiticity, positivity, and unit-trace proofs. Every theorem
in the file is kernel-pure: the chain routes entirely around the
axiom-discharged strong subadditivity.
-/

/- PLAIN
A broadcasting station claims its transmitter flips a fair coin and that two
tape recorders in the next room each hold a perfect copy of every flip. Until
now the station's logbook simply ASSERTED this. This module walks into the
studio and checks: it builds the actual three-part signal (the entangled
coin-plus-two-tapes state), then deliberately ignores the tapes and examines
only the transmitter — and proves it reads as an exactly fair coin (the
half-half mixture I/2). Ignoring instead the transmitter, the two tapes
together read as a classical archive: "both say heads" or "both say tails",
each with probability one half, no quantum interference between them. The
logbook entry is no longer a claim; it is a computed consequence of the
signal itself.
confidence: 76
breaks: the tape-recorder image suggests each recorder can be audited
separately, but the theorem only audits the transmitter alone and the two
tapes as one joint archive (per-tape marginals need the indexed tensor
upgrade); and "ignoring" understates the partial trace, which is a sum over
every readout of the ignored part, not mere omission.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof

namespace QuantumDarwinism

open scoped TensorProduct

/-! ## Part I: The spaces and the computational basis

The system is one qubit `Q2 = ℂ²`; the environment is two qubits
`E2 = Q2 ⊗ Q2`, matching `broadcastQubitSetup` (H_S = H_E k = ℂ²,
N = 2). We work with the computational basis `EuclideanSpace.basisFun`
bundled as an `OrthonormalBasis`, so orthonormality is API, not
computation. -/

/-- The single-qubit Hilbert space ℂ². -/
abbrev Q2 : Type := EuclideanSpace ℂ (Fin 2)

/-- The two-qubit environment ℂ² ⊗ ℂ² — the joint space of the two
recorders `broadcastQubitSetup` indexes by `Fin 2`. -/
abbrev E2 : Type := Q2 ⊗[ℂ] Q2

/-- The computational basis {|0⟩, |1⟩} of the qubit, as an orthonormal
basis. -/
noncomputable def qubitBasis : OrthonormalBasis (Fin 2) ℂ Q2 :=
  EuclideanSpace.basisFun (Fin 2) ℂ

/-- Computational-basis inner products: ⟨i|j⟩ = δᵢⱼ. -/
theorem qubitBasis_inner (i j : Fin 2) :
    inner ℂ (qubitBasis i) (qubitBasis j) = if i = j then 1 else 0 :=
  orthonormal_iff_ite.mp qubitBasis.orthonormal i j

/-! ## Part II: The GHZ vector -/

/-- The environment record state |ii⟩ = |i⟩ ⊗ |i⟩ — both recorders
holding the same bit. -/
noncomputable def envPair (i : Fin 2) : E2 :=
  qubitBasis i ⊗ₜ[ℂ] qubitBasis i

/-- The GHZ branch |iii⟩ = |i⟩ ⊗ |ii⟩ — the system bit together with
its doubly-recorded environment copy. -/
noncomputable def ghzBranch (i : Fin 2) : Q2 ⊗[ℂ] E2 :=
  qubitBasis i ⊗ₜ[ℂ] envPair i

/-- **The GHZ branching state (|000⟩ + |111⟩)/√2** — the broadcast
state whose profile `broadcastQubitSetup` declares at the oracle level.
The scalar is the real `(√2)⁻¹` cast into ℂ (the Pattern-6 convention of
docs/COERCION-DISPLAY-PATTERNS.md: real-cast scalars keep `conj`/`re`
trivial via `Complex.conj_ofReal`). -/
noncomputable def ghzVec : Q2 ⊗[ℂ] E2 :=
  (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) • (ghzBranch 0 + ghzBranch 1)

/-- `ghzVec` is definitionally the literal (|000⟩+|111⟩)/√2 written out
in basis vectors — the named-branch packaging above is presentation,
not content. -/
theorem ghzVec_literal :
    ghzVec = (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) •
      (qubitBasis 0 ⊗ₜ[ℂ] (qubitBasis 0 ⊗ₜ[ℂ] qubitBasis 0) +
       qubitBasis 1 ⊗ₜ[ℂ] (qubitBasis 1 ⊗ₜ[ℂ] qubitBasis 1)) := rfl

/-- The two GHZ branches are orthonormal: ⟨iii|jjj⟩ = δᵢⱼ. -/
theorem ghzBranch_inner (i j : Fin 2) :
    inner ℂ (ghzBranch i) (ghzBranch j) = if i = j then 1 else 0 := by
  simp only [ghzBranch, envPair, TensorProduct.inner_tmul, qubitBasis_inner]
  by_cases h : i = j <;> simp [h]

/-- Each GHZ branch is a unit vector. -/
theorem ghzBranch_norm (i : Fin 2) : ‖ghzBranch i‖ = 1 := by
  simp [ghzBranch, envPair, TensorProduct.norm_tmul, qubitBasis.orthonormal.1 i]

/-- Each environment record |ii⟩ is a unit vector. -/
theorem envPair_norm (i : Fin 2) : ‖envPair i‖ = 1 := by
  simp [envPair, TensorProduct.norm_tmul, qubitBasis.orthonormal.1 i]

/-- **The GHZ state is normalized.** Two orthogonal unit branches give
‖|000⟩ + |111⟩‖² = 2, and the (√2)⁻¹ prefactor cancels it. -/
theorem ghzVec_norm : ‖ghzVec‖ = 1 := by
  have h01 : inner ℂ (ghzBranch 0) (ghzBranch 1) = 0 := by
    rw [ghzBranch_inner]; norm_num
  have hmul : ‖ghzBranch 0 + ghzBranch 1‖ * ‖ghzBranch 0 + ghzBranch 1‖ = 2 := by
    rw [norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ h01,
      ghzBranch_norm, ghzBranch_norm]
    norm_num
  have hs : ‖ghzBranch 0 + ghzBranch 1‖ = Real.sqrt 2 := by
    rw [← Real.sqrt_mul_self (norm_nonneg (ghzBranch 0 + ghzBranch 1)), hmul]
  rw [ghzVec, norm_smul, hs]
  have hnorm : ‖(((Real.sqrt 2)⁻¹ : ℝ) : ℂ)‖ = (Real.sqrt 2)⁻¹ := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  rw [hnorm]
  exact inv_mul_cancel₀ (by positivity)

/-! ## Part III: Statement verification probes (hb-557 protocol)

Before investing in the marginal computation: the |000⟩-branch overlap
of `ghzVec` is (√2)⁻¹-shaped, and a cross-branch tensor (system |0⟩
against environment record |11⟩) is orthogonal to `ghzVec`. Together
these pin the state to the intended physics — a first-draft state that
typechecked but got either wrong would be unphysical. -/

example : inner ℂ ghzVec (ghzBranch 0) = (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) := by
  rw [ghzVec, inner_smul_left, inner_add_left, ghzBranch_inner, ghzBranch_inner]
  simp

example : inner ℂ (qubitBasis 0 ⊗ₜ[ℂ] envPair 1) ghzVec = 0 := by
  rw [ghzVec, inner_smul_right, inner_add_right]
  simp only [ghzBranch, envPair, TensorProduct.inner_tmul, qubitBasis_inner]
  norm_num

/-! ## Part IV: The pure density operator and the system marginal -/

/-- The pure GHZ density operator |GHZ⟩⟨GHZ| on system ⊗ environment. -/
noncomputable def ghzDensity : DensityOperator (Q2 ⊗[ℂ] E2) :=
  pureStateDensity ghzVec ghzVec_norm

/-- Two density operators with equal underlying operators are equal:
the remaining fields are propositions, so proof irrelevance closes them.
This is the `ext` principle `DensityOperator` equality reduces to. -/
theorem DensityOperator.op_injective {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H]
    {ρ σ : DensityOperator H} (h : ρ.op = σ.op) : ρ = σ := by
  obtain ⟨op₁, h₁, p₁, t₁⟩ := ρ
  obtain ⟨op₂, h₂, p₂, t₂⟩ := σ
  obtain rfl : op₁ = op₂ := h
  rfl

/-- **The marginal computation.** Matrix elements of Tr_E |GHZ⟩⟨GHZ|
against arbitrary system vectors φ, ψ: the double sum over the abstract
environment basis collapses to (1/2)·⟨φ|ψ⟩. Cross-branch terms carry a
factor ⟨00|11⟩ = 0 after `OrthonormalBasis.sum_inner_mul_inner` resolves
the environment-basis completeness sum; the two diagonal terms each
contribute ⟨i|ψ⟩⟨φ|i⟩, and the computational-basis expansion of ⟨φ|ψ⟩
reassembles them. -/
theorem inner_ghz_partial (φ ψ : Q2) :
    (∑ j : Fin (Module.finrank ℂ E2),
      inner ℂ (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ E2 j)
        (ghzDensity.op (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ E2 j))) =
    ((2⁻¹ : ℝ) : ℂ) * inner ℂ φ ψ := by
  set fE := stdOrthonormalBasis ℂ E2 with hfE
  -- |GHZ⟩⟨GHZ| acts as χ ↦ ⟨GHZ|χ⟩ • |GHZ⟩ (defeq to `pureStateDensity`).
  have hop : ∀ χ : Q2 ⊗[ℂ] E2, ghzDensity.op χ = inner ℂ ghzVec χ • ghzVec :=
    fun χ => rfl
  -- The prefactor square: (√2)⁻¹ · (√2)⁻¹ = 2⁻¹, transported into ℂ.
  have hcc : (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) =
      ((2⁻¹ : ℝ) : ℂ) := by
    rw [← Complex.ofReal_mul]
    congr 1
    rw [← mul_inv, Real.mul_self_sqrt (by norm_num)]
  -- Environment-basis completeness: Σⱼ ⟨kk|fⱼ⟩⟨fⱼ|ll⟩ = ⟨kk|ll⟩ = δₖₗ.
  have hXY : ∀ k l : Fin 2,
      (∑ j : Fin (Module.finrank ℂ E2),
        inner ℂ (envPair k) (fE j) * inner ℂ (fE j) (envPair l)) =
      if k = l then 1 else 0 := by
    intro k l
    rw [fE.sum_inner_mul_inner]
    simp only [envPair, TensorProduct.inner_tmul, qubitBasis_inner]
    by_cases h : k = l <;> simp [h]
  calc (∑ j : Fin (Module.finrank ℂ E2),
        inner ℂ (φ ⊗ₜ[ℂ] fE j) (ghzDensity.op (ψ ⊗ₜ[ℂ] fE j)))
      -- Expand |GHZ⟩⟨GHZ| in each summand: a 2×2 grid of branch terms.
      = ∑ j : Fin (Module.finrank ℂ E2), ((2⁻¹ : ℝ) : ℂ) *
          (inner ℂ (qubitBasis 0) ψ * inner ℂ φ (qubitBasis 0) *
            (inner ℂ (envPair 0) (fE j) * inner ℂ (fE j) (envPair 0)) +
           inner ℂ (qubitBasis 0) ψ * inner ℂ φ (qubitBasis 1) *
            (inner ℂ (envPair 0) (fE j) * inner ℂ (fE j) (envPair 1)) +
           inner ℂ (qubitBasis 1) ψ * inner ℂ φ (qubitBasis 0) *
            (inner ℂ (envPair 1) (fE j) * inner ℂ (fE j) (envPair 0)) +
           inner ℂ (qubitBasis 1) ψ * inner ℂ φ (qubitBasis 1) *
            (inner ℂ (envPair 1) (fE j) * inner ℂ (fE j) (envPair 1))) := by
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [hop, inner_smul_right]
        simp only [ghzVec, ghzBranch, inner_smul_left, inner_smul_right,
          inner_add_left, inner_add_right, TensorProduct.inner_tmul,
          Complex.conj_ofReal]
        rw [← hcc]
        ring
      -- Swap Σⱼ inside; cross terms die (hXY k≠l = 0), diagonals give 1.
    _ = ((2⁻¹ : ℝ) : ℂ) *
          (inner ℂ (qubitBasis 0) ψ * inner ℂ φ (qubitBasis 0) +
           inner ℂ (qubitBasis 1) ψ * inner ℂ φ (qubitBasis 1)) := by
        rw [← Finset.mul_sum]
        congr 1
        simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
        rw [hXY 0 0, hXY 0 1, hXY 1 0, hXY 1 1]
        norm_num
      -- Reassemble ⟨φ|ψ⟩ from its computational-basis expansion.
    _ = ((2⁻¹ : ℝ) : ℂ) * inner ℂ φ ψ := by
        congr 1
        have h := qubitBasis.sum_inner_mul_inner φ ψ
        rw [Fin.sum_univ_two] at h
        rw [← h]
        ring

/-- **HEADLINE: the GHZ system marginal is exactly the maximally mixed
qubit.** Tr_E |GHZ⟩⟨GHZ| = I/2 — the ρ_S that `broadcastQubitSetup`
declares as oracle data, now computed from the state in the kernel.
Proof: density-operator equality reduces to operator equality
(`DensityOperator.op_injective`), which reduces to matrix-element
equality (`ext_inner_left`), which `inner_partialTraceRight_general`
turns into the finite sum closed by `inner_ghz_partial`. -/
theorem ghz_reduced_system : ghzDensity.traceRight = mixedQubit := by
  apply DensityOperator.op_injective
  refine LinearMap.ext fun ψ => ?_
  refine ext_inner_left ℂ fun φ => ?_
  change inner ℂ φ (partialTraceRight ghzDensity.op ψ) =
    inner ℂ φ ((((2⁻¹ : ℝ) : ℂ)) • ψ)
  rw [inner_partialTraceRight_general, inner_smul_right, inner_ghz_partial]

/-- **The system-entropy oracle transfers to the computed state.** The
entropy of the computed GHZ system marginal IS the setup's declared
system entropy — a symbolic equality moved along `ghz_reduced_system`;
no entropy value is evaluated (see non-claim 2). -/
theorem ghz_system_entropy_from_circuit :
    vonNeumannEntropy ghzDensity.traceRight =
      broadcastQubitSetup.system_entropy := by
  rw [ghz_reduced_system]
  rfl

/-! ## Part V: The environment marginal (stretch)

The complementary trace: ignoring the system, the two-recorder
environment holds the classical record mixture — |00⟩ and |11⟩ with
probability ½ each, no coherence between them. This is the broadcast
record the quantum-Darwinism narrative is about, computed. -/

/-- The classical record mixture (|00⟩⟨00| + |11⟩⟨11|)/2 on the
environment, built honestly as a `DensityOperator` (hermitian, positive,
unit trace — each proved from the `pureStateDensity` components). -/
noncomputable def ghzEnvMixture : DensityOperator E2 where
  op := ((2⁻¹ : ℝ) : ℂ) •
    ((pureStateDensity (envPair 0) (envPair_norm 0)).op +
     (pureStateDensity (envPair 1) (envPair_norm 1)).op)
  hermitian := by
    intro φ ψ
    simp only [LinearMap.smul_apply, LinearMap.add_apply,
      inner_smul_left, inner_smul_right, inner_add_left, inner_add_right,
      Complex.conj_ofReal,
      (pureStateDensity (envPair 0) (envPair_norm 0)).hermitian φ ψ,
      (pureStateDensity (envPair 1) (envPair_norm 1)).hermitian φ ψ]
  pos := by
    intro ψ
    simp only [LinearMap.smul_apply, LinearMap.add_apply,
      inner_smul_right, inner_add_right, Complex.re_ofReal_mul, Complex.add_re]
    have h0 := (pureStateDensity (envPair 0) (envPair_norm 0)).pos ψ
    have h1 := (pureStateDensity (envPair 1) (envPair_norm 1)).pos ψ
    positivity
  trace_one := by
    rw [map_smul, map_add,
      (pureStateDensity (envPair 0) (envPair_norm 0)).trace_one,
      (pureStateDensity (envPair 1) (envPair_norm 1)).trace_one,
      smul_eq_mul]
    push_cast
    norm_num

/-- **STRETCH: the GHZ environment marginal is the classical record
mixture.** Tr_S |GHZ⟩⟨GHZ| = (|00⟩⟨00| + |11⟩⟨11|)/2 — after ignoring
the system, the two recorders jointly hold a decohered classical copy
of the bit. Same proof shape as the headline, mirrored through
`inner_partialTraceLeft_general` with the completeness sum now running
over the abstract SYSTEM basis. -/
theorem ghz_reduced_environment : ghzDensity.traceLeft = ghzEnvMixture := by
  apply DensityOperator.op_injective
  refine LinearMap.ext fun ψ => ?_
  refine ext_inner_left ℂ fun χ => ?_
  change inner ℂ χ (partialTraceLeft ghzDensity.op ψ) =
    inner ℂ χ ((((2⁻¹ : ℝ) : ℂ)) •
      ((inner ℂ (envPair 0) ψ • envPair 0) + (inner ℂ (envPair 1) ψ • envPair 1)))
  rw [inner_partialTraceLeft_general]
  set bA := stdOrthonormalBasis ℂ Q2 with hbA
  have hop : ∀ χ' : Q2 ⊗[ℂ] E2, ghzDensity.op χ' = inner ℂ ghzVec χ' • ghzVec :=
    fun χ' => rfl
  have hcc : (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) =
      ((2⁻¹ : ℝ) : ℂ) := by
    rw [← Complex.ofReal_mul]
    congr 1
    rw [← mul_inv, Real.mul_self_sqrt (by norm_num)]
  -- System-basis completeness: Σₐ ⟨k|bₐ⟩⟨bₐ|l⟩ = ⟨k|l⟩ = δₖₗ.
  have hAB : ∀ k l : Fin 2,
      (∑ a : Fin (Module.finrank ℂ Q2),
        inner ℂ (qubitBasis k) (bA a) * inner ℂ (bA a) (qubitBasis l)) =
      if k = l then 1 else 0 := by
    intro k l
    rw [bA.sum_inner_mul_inner, qubitBasis_inner]
  calc (∑ a : Fin (Module.finrank ℂ Q2),
        inner ℂ (bA a ⊗ₜ[ℂ] χ) (ghzDensity.op (bA a ⊗ₜ[ℂ] ψ)))
      = ∑ a : Fin (Module.finrank ℂ Q2), ((2⁻¹ : ℝ) : ℂ) *
          (inner ℂ (envPair 0) ψ * inner ℂ χ (envPair 0) *
            (inner ℂ (qubitBasis 0) (bA a) * inner ℂ (bA a) (qubitBasis 0)) +
           inner ℂ (envPair 0) ψ * inner ℂ χ (envPair 1) *
            (inner ℂ (qubitBasis 0) (bA a) * inner ℂ (bA a) (qubitBasis 1)) +
           inner ℂ (envPair 1) ψ * inner ℂ χ (envPair 0) *
            (inner ℂ (qubitBasis 1) (bA a) * inner ℂ (bA a) (qubitBasis 0)) +
           inner ℂ (envPair 1) ψ * inner ℂ χ (envPair 1) *
            (inner ℂ (qubitBasis 1) (bA a) * inner ℂ (bA a) (qubitBasis 1))) := by
        refine Finset.sum_congr rfl fun a _ => ?_
        rw [hop, inner_smul_right]
        simp only [ghzVec, ghzBranch, inner_smul_left, inner_smul_right,
          inner_add_left, inner_add_right, TensorProduct.inner_tmul,
          Complex.conj_ofReal]
        rw [← hcc]
        ring
    _ = ((2⁻¹ : ℝ) : ℂ) *
          (inner ℂ (envPair 0) ψ * inner ℂ χ (envPair 0) +
           inner ℂ (envPair 1) ψ * inner ℂ χ (envPair 1)) := by
        rw [← Finset.mul_sum]
        congr 1
        simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
        rw [hAB 0 0, hAB 0 1, hAB 1 0, hAB 1 1]
        norm_num
    _ = inner ℂ χ ((((2⁻¹ : ℝ) : ℂ)) •
          ((inner ℂ (envPair 0) ψ • envPair 0) +
           (inner ℂ (envPair 1) ψ • envPair 1))) := by
        rw [inner_smul_right, inner_add_right, inner_smul_right, inner_smul_right]

/-! ## Part VI: Consequences derived from the headline (not recomputed) -/

-- The computed marginal inherits every mixedQubit theorem by rewriting.
example : ¬ ghzDensity.traceRight.IsPure := by
  rw [ghz_reduced_system]; exact mixedQubit_not_pure

example : 0 < vonNeumannEntropy ghzDensity.traceRight := by
  rw [ghz_reduced_system]; exact mixedQubit_entropy_pos

-- The setup's oracle entropy is therefore positive AS the entropy of the
-- computed state — the broadcast circuit realizes the oracle's `hsys`.
example : 0 < vonNeumannEntropy ghzDensity.traceRight ∧
    vonNeumannEntropy ghzDensity.traceRight =
      broadcastQubitSetup.system_entropy :=
  ⟨by rw [ghz_reduced_system]; exact mixedQubit_entropy_pos,
   ghz_system_entropy_from_circuit⟩

-- Type-check verification
#check @qubitBasis
#check @qubitBasis_inner
#check @envPair
#check @ghzBranch
#check @ghzVec
#check @ghzVec_literal
#check @ghzBranch_inner
#check @ghzBranch_norm
#check @envPair_norm
#check @ghzVec_norm
#check @ghzDensity
#check @DensityOperator.op_injective
#check @inner_ghz_partial
#check @ghz_reduced_system
#check @ghz_system_entropy_from_circuit
#check @ghzEnvMixture
#check @ghz_reduced_environment

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.ghzVec_norm
assert_no_sorry QuantumDarwinism.inner_ghz_partial
assert_no_sorry QuantumDarwinism.ghz_reduced_system
assert_no_sorry QuantumDarwinism.ghz_system_entropy_from_circuit
assert_no_sorry QuantumDarwinism.ghz_reduced_environment
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards.
-- The broadcast-circuit chain never touches the axiom-discharged
-- `strongSubadditivity`: the marginals are computed directly from the
-- partial-trace definitions, so every theorem here rests on nothing but
-- propext, Classical.choice and Quot.sound. These guards make that a
-- build invariant (cf. the ObjectivityBound guards, session 841).
namespace PhysProof.QuantumDarwinism
assert_pure_kernel ghz_reduced_system
assert_pure_kernel ghz_system_entropy_from_circuit
assert_pure_kernel ghz_reduced_environment
end PhysProof.QuantumDarwinism
-- ============================================================
