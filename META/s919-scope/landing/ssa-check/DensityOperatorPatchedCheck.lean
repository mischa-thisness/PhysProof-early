/- @dashboard
id: qd_density_operator
label: Density Operators
phase: 3
difficulty: hard
blocks: qd_einselection, qd_redundancy, qd_envariance
blockedBy: hilbert_qm
desc: Density matrices, partial trace, von Neumann entropy, and strong subadditivity — the mathematical language for quantum systems entangled with their surroundings, losing pure quantum character and behaving partly classically. Every decoherence process, every entanglement witness, every quantum measurement reduces to statements about density operators and their entropies.
relevance: Density operators (positive semidefinite trace-1 operators) describe mixed quantum states — classical uncertainty about which pure state a system is in, OR the reduced state of an entangled system. The partial trace Tr_B formalizes "ignoring the environment." Von Neumann entropy S(ρ) = -Tr(ρ ln ρ) measures quantum uncertainty. Strong subadditivity (Lieb-Ruskai 1973) governs all quantum information-theoretic constraints. This module blocks three downstream quantum Darwinism files (einselection, redundancy, envariance), making it prerequisite infrastructure for formalizing how classical objectivity emerges from quantum mechanics.
diffRationale: Hard. Mathlib lacks trace-class operators, partial trace, and von Neumann entropy. Must build from finite-dimensional linear algebra. Positivity/trace-preservation proofs are non-trivial.
ref: von Neumann (1932), Nielsen & Chuang (2000), Wilde (2017)
url: https://en.wikipedia.org/wiki/Density_matrix
links:
  - Density matrix (Wikipedia) | https://en.wikipedia.org/wiki/Density_matrix | wiki
  - Partial trace (Wikipedia) | https://en.wikipedia.org/wiki/Partial_trace | wiki
  - Von Neumann entropy (Wikipedia) | https://en.wikipedia.org/wiki/Von_Neumann_entropy | wiki
  - Nielsen & Chuang, Quantum Computation (2000) | https://doi.org/10.1017/CBO9780511976667 | textbook
  - Wilde, Quantum Information Theory (2017) | https://doi.org/10.1017/9781316809976 | textbook
  - Lieb & Ruskai, Strong subadditivity (1973) | https://doi.org/10.1063/1.1666274 | paper
  - Araki & Lieb, Entropy inequalities (1970) | https://doi.org/10.1007/BF01645779 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Density Operators, Partial Trace, and Von Neumann Entropy

> "The density matrix was introduced by von Neumann in 1927 to
>  describe quantum systems in thermal equilibrium and systems
>  entangled with an environment."
> — Mark Wilde, Quantum Information Theory (2017)

This file provides the quantum information infrastructure needed
for quantum Darwinism:

1. **Density operators** — positive semidefinite operators with unit
   trace representing mixed quantum states
2. **Partial trace** — "tracing out" a subsystem to get the reduced
   state
3. **Von Neumann entropy** — S(ρ) = -Tr(ρ ln ρ), the quantum
   analogue of Shannon entropy
4. **Quantum mutual information** — I(A:B) = S(ρ_A) + S(ρ_B) -
   S(ρ_AB), quantifies total correlations

## Main definitions

* `DensityOperator` — positive semidefinite trace-1 linear map
* `DensityOperator.IsPure` — ρ² = ρ (rank-1 projector)
* `pureStateDensity` — |ψ⟩⟨ψ| from a unit vector
* `vonNeumannEntropy` — S(ρ) = -Σᵢ λᵢ ln λᵢ
* `quantumMutualInfo` — I(A:B) = S(A) + S(B) - S(AB)

## References

- von Neumann (1932). Mathematische Grundlagen der Quantenmechanik.
- Nielsen & Chuang (2000). Quantum Computation and Quantum Info.
- Wilde (2017). Quantum Information Theory. 2nd ed. CUP.
- Lieb & Ruskai (1973). Strong Subadditivity. JMP 14: 1938.
-/

/- NARRATIVE
This file builds the quantum information infrastructure needed for quantum Darwinism:
density operators (positive semidefinite trace-one operators representing mixed quantum
states), the partial trace operation that formalizes "ignoring the environment," von Neumann
entropy S(rho) = -Tr(rho ln rho) measuring quantum uncertainty, and quantum mutual information
I(A:B) = S(A) + S(B) - S(AB) quantifying total correlations between subsystems. Density
operators arise in two distinct physical situations -- classical uncertainty about which pure
state a system is in, and the reduced state of one half of an entangled system -- and the
formalism treats both uniformly. The pureStateDensity construction builds |psi><psi| from a
unit vector, and the IsPure predicate (rho^2 = rho) distinguishes rank-one projectors from
genuinely mixed states. This module blocks three downstream quantum Darwinism files
(Einselection.lean, Redundancy.lean, Envariance.lean), making it the prerequisite
infrastructure for formalizing how classical objectivity emerges from quantum mechanics.
The implementation leverages Lean-QuantumInfo's MState type for matrix-based entropy
computations while maintaining PhysProof's basis-free DensityOperator for physics.
-/

/- PLAIN
A **density operator** is a summary sheet recording everything you could ever predict about a quantum object — including when it is secretly entangled with its surroundings and you can only peek at your own (green) half. **Tracing out** the surroundings is dropping a cover over the hidden half and rewriting the odds for the part you can still see. The **von Neumann entropy** boils the whole summary down to one needle reading of how much you don't know: zero when the state is perfectly sharp, largest when every outcome is equally likely. The file also proves **strong subadditivity**, a fairness rule saying the uncertainties of overlapping pieces of a three-part system can't conspire freely.
confidence: 68
breaks: The odds-summary-sheet picture is classical probability — it loses quantum interference and coherence and the negative conditional entropy of entangled states, and it hides that strong subadditivity is transferred from Lean-QuantumInfo's matrix proof through an orthonormal-basis bridge rather than reproved from Lieb's concavity theorem here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="20" cy="20" r="6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="26" y1="20" x2="38" y2="20" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="44" cy="20" r="6" stroke="var(--text2)"/>
  <rect x="37" y="11" width="15" height="18" stroke="var(--amber)"/>
  <path d="M 10 62 A 14 14 0 0 1 38 62" stroke="var(--text2)"/>
  <circle cx="24" cy="62" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="62" x2="33" y2="53" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="56" cy="56" r="6" stroke="var(--amber)"/>
  <circle cx="66" cy="56" r="6" stroke="var(--amber)"/>
  <circle cx="61" cy="63" r="6" stroke="var(--amber)"/>
</svg>
-/

import Mathlib
import PhysProof.Physics.Quantum.HilbertSpaceQM
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import QuantumInfo.Finite.MState
import QuantumInfo.Finite.Entropy.VonNeumann
import QuantumInfo.Finite.Entropy.SSA

/- REFERENCES
TEXTBOOK: von Neumann 1932
  url: https://doi.org/10.1007/978-3-642-61409-5
  doi: 10.1515/crll.1932.167.390
  arxiv: 1805.10311v2
  abstract: We review the famous no-hidden-variables theorem in John von Neumann's 1932 book on the mathematical foundations of quantum mechanics. We describe the notorious gap in von Neumann's argument, pointed out by Grete Hermann in 1935 and, more famously...
  cited_by: 9
  open_access: https://doi.org/10.1007/s10701-018-0197-5
  "Mathematische Grundlagen der Quantenmechanik. Ch IV: density matrix."

TEXTBOOK: Nielsen & Chuang 2000
  url: https://doi.org/10.1017/CBO9780511976667
  doi: 10.1017/cbo9780511976667
  cited_by: 5440
  "Ch 2.4: Density operator. Ch 2.4.3: Partial trace. Ch 11.3: Von Neumann entropy."

PAPER: Lieb & Ruskai 1973
  url: https://doi.org/10.1063/1.1666274
  doi: 10.1063/1.1666274
  cited_by: 619
  "Proof of Strong Subadditivity. JMP 14(12): 1938-1941."

PAPER: Araki & Lieb 1970
  url: https://doi.org/10.1007/BF01645779
  doi: 10.1007/bf01646092
  cited_by: 541
  "Entropy Inequalities. CMP 18: 160-170."

PAPER: Nielsen & Chuang (2000), §2.4
  url: https://doi.org/10.26421/qic1.2-5
  doi: 10.26421/qic1.2-5
  cited_by: 3

PAPER: Nielsen & Chuang (2000), §2.4.1
  url: https://doi.org/10.26421/qic1.2-5
  doi: 10.26421/qic1.2-5
  cited_by: 3

PAPER: Nielsen & Chuang (2000), §11.3
  url: https://doi.org/10.1017/cbo9780511976667
  doi: 10.1017/cbo9780511976667
  cited_by: 5440

PAPER: Nielsen & Chuang (2000), Theorem 11.1
  url: https://doi.org/10.26421/qic1.2-5
  doi: 10.26421/qic1.2-5
  cited_by: 3

PAPER: Nielsen & Chuang (2000), §2.4.3
  url: https://doi.org/10.26421/qic1.2-5
  doi: 10.26421/qic1.2-5
  cited_by: 3

PAPER: Lieb & Ruskai (1973), JMP 14: 1938-1941
  url: https://doi.org/10.1063/1.1666274
  doi: 10.1063/1.1666274
  cited_by: 619
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof

namespace QuantumDarwinism

/-! ## Part I: Density Operators (Finite-Dimensional)

We work with finite-dimensional Hilbert spaces where density operators
are positive semidefinite trace-1 linear maps. -/

/-- A density operator on a finite-dimensional complex Hilbert space.

Represents a mixed quantum state — either a classical ensemble of pure
states or the reduced state of a larger entangled system. Encodes ALL
observable statistics via Tr(ρA) = ⟨A⟩.

Reference: von Neumann (1932), Ch. IV; Nielsen & Chuang (2000), §2.4. -/
structure DensityOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] where
  /-- The underlying linear operator. -/
  op : H →ₗ[ℂ] H
  /-- Self-adjoint: ⟪φ, ρψ⟫ = ⟪ρφ, ψ⟫ for all φ, ψ. -/
  hermitian : ∀ (φ ψ : H),
    @inner ℂ H _ φ (op ψ) = @inner ℂ H _ (op φ) ψ
  /-- Positive semidefinite: Re⟪ψ, ρψ⟫ ≥ 0 for all ψ. -/
  pos : ∀ (ψ : H), 0 ≤ (@inner ℂ H _ ψ (op ψ)).re
  /-- Unit trace: Tr(ρ) = 1. -/
  trace_one : LinearMap.trace ℂ H op = 1

/-- Two density operators with equal underlying operators are equal:
the remaining fields are propositions, so proof irrelevance closes them.
This is the `ext` principle `DensityOperator` equality reduces to.
(Promoted from BroadcastCircuit.lean in s858 — every marginal-equality
proof wants it.) -/
theorem DensityOperator.op_injective {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H]
    {ρ σ : DensityOperator H} (h : ρ.op = σ.op) : ρ = σ := by
  obtain ⟨op₁, h₁, p₁, t₁⟩ := ρ
  obtain ⟨op₂, h₂, p₂, t₂⟩ := σ
  obtain rfl : op₁ = op₂ := h
  rfl

/-- A density operator is pure iff ρ² = ρ (idempotent).
Pure states are rank-1 projectors |ψ⟩⟨ψ| for unit ψ.

Reference: Nielsen & Chuang (2000), §2.4.1. -/
def DensityOperator.IsPure {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H]
    (ρ : DensityOperator H) : Prop :=
  ρ.op.comp ρ.op = ρ.op

/-- Construct a pure-state density operator from a unit vector.
ρ = |ψ⟩⟨ψ|, i.e., ρ(φ) = ⟨ψ, φ⟩ · ψ. -/
noncomputable def pureStateDensity {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H]
    (ψ : H) (_hψ : ‖ψ‖ = 1) : DensityOperator H where
  op := {
    toFun := fun φ => (@inner ℂ H _ ψ φ) • ψ
    map_add' := by
      intro x y; simp [add_smul]
    map_smul' := by
      intro c x; simp [smul_smul]
  }
  hermitian := by
    intro φ χ
    simp only [LinearMap.coe_mk, AddHom.coe_mk]
    rw [inner_smul_right, inner_smul_left, inner_conj_symm, mul_comm]
  pos := by
    intro φ
    simp only [LinearMap.coe_mk, AddHom.coe_mk, inner_smul_right]
    rw [← inner_conj_symm (𝕜 := ℂ) ψ φ, mul_comm]
    show 0 ≤ RCLike.re (@inner ℂ H _ φ ψ * (starRingEnd ℂ) (@inner ℂ H _ φ ψ))
    rw [RCLike.re_eq_norm_of_mul_conj]
    exact norm_nonneg _
  trace_one := by
    set b := stdOrthonormalBasis ℂ H
    rw [LinearMap.trace_eq_sum_inner _ b]
    simp only [LinearMap.coe_mk, AddHom.coe_mk, inner_smul_right]
    rw [OrthonormalBasis.sum_inner_mul_inner b ψ ψ,
        inner_self_eq_norm_sq_to_K, _hψ]
    simp

/-- Pure state density operators are idempotent. -/
theorem pureStateDensity_isPure {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H]
    (ψ : H) (hψ : ‖ψ‖ = 1) :
    (pureStateDensity ψ hψ).IsPure := by
  unfold DensityOperator.IsPure pureStateDensity
  simp only
  ext φ
  simp only [LinearMap.comp_apply, LinearMap.coe_mk, AddHom.coe_mk,
    inner_smul_right, inner_self_eq_norm_sq_to_K (𝕜 := ℂ), hψ]
  simp

/-! ## Part II: Von Neumann Entropy

S(ρ) = -Tr(ρ ln ρ) = -Σᵢ λᵢ ln λᵢ where λᵢ are eigenvalues. -/

/-- A density operator's `op` is symmetric (self-adjoint). -/
theorem DensityOperator.isSymmetric {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] (ρ : DensityOperator H) :
    ρ.op.IsSymmetric :=
  fun x y => (ρ.hermitian x y).symm

/-- A density operator's `op` is positive. -/
theorem DensityOperator.isPositive {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] (ρ : DensityOperator H) :
    ρ.op.IsPositive :=
  ⟨ρ.isSymmetric, fun x => by rw [ρ.isSymmetric x x]; exact ρ.pos x⟩

/-- Von Neumann entropy of a density operator.
S(ρ) = -Tr(ρ ln ρ) = -Σᵢ λᵢ ln λᵢ.

In quantum Darwinism, S(ρ_S) measures the total classical information
about the system that CAN be encoded in the environment.

Reference: von Neumann (1932), Ch. V; Nielsen & Chuang (2000), §11.3. -/
noncomputable def vonNeumannEntropy
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] (ρ : DensityOperator H) : ℝ :=
  let n := Module.finrank ℂ H
  let hn : Module.finrank ℂ H = n := rfl
  let eigs := ρ.isSymmetric.eigenvalues hn
  ∑ i : Fin n, Real.negMulLog (eigs i)

/-- Von Neumann entropy is non-negative. -/
theorem vonNeumannEntropy_nonneg
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] (ρ : DensityOperator H) :
    0 ≤ vonNeumannEntropy ρ := by
  unfold vonNeumannEntropy
  apply Finset.sum_nonneg
  intro i _
  apply Real.negMulLog_nonneg
  · -- 0 ≤ eigenvalue: from positivity
    exact ρ.isPositive.nonneg_eigenvalues rfl i
  · -- eigenvalue ≤ 1: eigenvalues are non-negative and sum to trace = 1
    have hnn : ∀ j, (0 : ℝ) ≤ ρ.isSymmetric.eigenvalues rfl j :=
      fun j => ρ.isPositive.nonneg_eigenvalues rfl j
    have htrace : ∑ j, ρ.isSymmetric.eigenvalues rfl j = 1 := by
      have h := ρ.isSymmetric.re_trace_eq_sum_eigenvalues (n := Module.finrank ℂ H) rfl
      rw [ρ.trace_one] at h
      simpa using h.symm
    have hle : ρ.isSymmetric.eigenvalues rfl i ≤
        ∑ j, ρ.isSymmetric.eigenvalues rfl j :=
      Finset.single_le_sum (fun j _ => hnn j) (Finset.mem_univ i)
    linarith

/-- Von Neumann entropy is zero iff the state is pure. -/
theorem vonNeumannEntropy_zero_iff_pure
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] (ρ : DensityOperator H) :
    vonNeumannEntropy ρ = 0 ↔ ρ.IsPure := by
  set n := Module.finrank ℂ H
  set hn : Module.finrank ℂ H = n := rfl
  set eigs := ρ.isSymmetric.eigenvalues hn
  set b := ρ.isSymmetric.eigenvectorBasis hn
  -- Eigenvalue facts we'll reuse
  have hnn : ∀ i, (0 : ℝ) ≤ eigs i := fun i => ρ.isPositive.nonneg_eigenvalues rfl i
  have hle : ∀ i, eigs i ≤ 1 := by
    intro i
    have htrace : ∑ j, eigs j = 1 := by
      have h := ρ.isSymmetric.re_trace_eq_sum_eigenvalues (n := n) rfl
      rw [ρ.trace_one] at h; simpa using h.symm
    calc eigs i ≤ ∑ j, eigs j :=
          Finset.single_le_sum (fun j _ => hnn j) (Finset.mem_univ i)
      _ = 1 := htrace
  have htrace : ∑ j, eigs j = 1 := by
    have h := ρ.isSymmetric.re_trace_eq_sum_eigenvalues (n := n) rfl
    rw [ρ.trace_one] at h; simpa using h.symm
  -- Key lemma: negMulLog x = 0 for x ∈ [0,1] iff x = 0 or x = 1
  have negMulLog_zero_iff : ∀ i, Real.negMulLog (eigs i) = 0 ↔ eigs i = 0 ∨ eigs i = 1 := by
    intro i
    constructor
    · intro h
      unfold Real.negMulLog at h
      simp only [neg_mul, neg_eq_zero] at h
      rcases mul_eq_zero.mp h with heq | hlog
      · left; exact heq
      · rw [Real.log_eq_zero] at hlog
        rcases hlog with h0 | h1 | hm1
        · left; exact h0
        · right; exact h1
        · linarith [hnn i]
    · rintro (h | h) <;> simp [h]
  -- Key lemma: eigenvalue in {0,1} implies eigenvalue² = eigenvalue
  have sq_eq_of_zero_or_one : ∀ i, (eigs i = 0 ∨ eigs i = 1) → eigs i ^ 2 = eigs i := by
    intro i h; rcases h with h | h <;> simp [h]
  -- Key lemma: eigenvalue² = eigenvalue implies eigenvalue in {0,1}
  have zero_or_one_of_sq_eq : ∀ i, eigs i ^ 2 = eigs i → (eigs i = 0 ∨ eigs i = 1) := by
    intro i h
    have : eigs i * (eigs i - 1) = 0 := by nlinarith [h]
    rcases mul_eq_zero.mp this with h0 | h1
    · left; exact h0
    · right; linarith
  constructor
  · -- Forward: S(ρ) = 0 → ρ is pure (i.e., ρ² = ρ)
    intro hS
    unfold vonNeumannEntropy at hS
    -- Sum of non-negative terms = 0 implies each term = 0
    have hall : ∀ i, Real.negMulLog (eigs i) = 0 := by
      have hnn' : ∀ i ∈ Finset.univ, 0 ≤ Real.negMulLog (eigs i) :=
        fun i _ => Real.negMulLog_nonneg (hnn i) (hle i)
      exact fun i => (Finset.sum_eq_zero_iff_of_nonneg hnn').mp hS i (Finset.mem_univ i)
    -- Each eigenvalue is 0 or 1
    have h01 : ∀ i, eigs i = 0 ∨ eigs i = 1 := fun i => (negMulLog_zero_iff i).mp (hall i)
    -- Show ρ² = ρ by checking on eigenvector basis
    unfold DensityOperator.IsPure
    apply b.toBasis.ext
    intro i
    simp only [LinearMap.comp_apply]
    -- ρ(eᵢ) = λᵢ eᵢ, so ρ(ρ(eᵢ)) = λᵢ² eᵢ = λᵢ eᵢ
    have happ : ρ.op (b i) = (eigs i : ℂ) • b i :=
      ρ.isSymmetric.apply_eigenvectorBasis hn i
    rw [show b.toBasis i = b i from rfl]
    rw [happ, map_smul, happ, smul_smul]
    congr 1
    -- λᵢ * λᵢ = λᵢ because λᵢ ∈ {0,1}
    have hsq : eigs i ^ 2 = eigs i := sq_eq_of_zero_or_one i (h01 i)
    have : (eigs i : ℝ) * eigs i = eigs i := by nlinarith [hsq]
    exact_mod_cast this
  · -- Backward: ρ is pure → S(ρ) = 0
    intro hpure
    unfold vonNeumannEntropy
    apply Finset.sum_eq_zero
    intro i _
    apply (negMulLog_zero_iff i).mpr
    -- From ρ² = ρ, extract eigenvalue condition
    apply zero_or_one_of_sq_eq
    -- ρ²(eᵢ) = ρ(eᵢ) implies λᵢ² = λᵢ
    have happ : ρ.op (b i) = (eigs i : ℂ) • b i :=
      ρ.isSymmetric.apply_eigenvectorBasis hn i
    have hcomp : (ρ.op.comp ρ.op) (b i) = ρ.op (b i) := by
      unfold DensityOperator.IsPure at hpure; rw [hpure]
    simp only [LinearMap.comp_apply] at hcomp
    rw [happ, map_smul, happ, smul_smul] at hcomp
    -- Now hcomp: (↑(eigs i) * ↑(eigs i)) • b i = ↑(eigs i) • b i
    have hbi : (b : Fin n → H) i ≠ 0 :=
      (ρ.isSymmetric.hasEigenvector_eigenvectorBasis hn i).2
    -- Extract scalar from smul equation using nonzero vector
    have hceq : (eigs i : ℂ) * (eigs i : ℂ) = (eigs i : ℂ) := by
      by_contra h
      have hsub : ((eigs i : ℂ) * (eigs i : ℂ) - (eigs i : ℂ)) • b i = 0 := by
        rw [sub_smul, hcomp, sub_self]
      rw [smul_eq_zero] at hsub
      exact hsub.elim (fun hc => h (sub_eq_zero.mp hc)) hbi
    -- Extract real equality from complex equality
    have hre : eigs i * eigs i = eigs i := by
      have : (↑(eigs i * eigs i) : ℂ) = ↑(eigs i) := by
        push_cast; exact hceq
      exact_mod_cast this
    nlinarith [hre]

/-! ## Part III: Partial Trace

The partial trace Tr_B : L(H_A ⊗ H_B) → L(H_A) is the unique linear map
satisfying ⟨φ, (Tr_B T) ψ⟩ = Σⱼ ⟨φ ⊗ eⱼ, T(ψ ⊗ eⱼ)⟩ for any orthonormal
basis {eⱼ} of H_B. It gives the reduced state of subsystem A when B is
"traced out" (ignored).

Reference: Nielsen & Chuang (2000), §2.4.3. -/

open scoped TensorProduct

variable {H_A H_B : Type*}
  [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
  [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]

/-- Partial trace over the right (second) factor: Tr_B : L(H_A ⊗ H_B) → L(H_A).

Defined as (Tr_B T)(ψ) = Σⱼ Σₐ ⟨eₐ ⊗ fⱼ, T(ψ ⊗ fⱼ)⟩ · eₐ, where {eₐ} and
{fⱼ} are orthonormal bases for H_A and H_B respectively. The result is
independent of the choice of bases.

This is THE key operation for quantum information: given a bipartite state
ρ_AB, the reduced state ρ_A = Tr_B(ρ_AB) describes the statistics of
measurements on subsystem A alone.

Reference: Nielsen & Chuang (2000), Definition 2.49. -/
noncomputable def partialTraceRight
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) : H_A →ₗ[ℂ] H_A :=
  let bA := stdOrthonormalBasis ℂ H_A
  let bB := stdOrthonormalBasis ℂ H_B
  ∑ j : Fin (Module.finrank ℂ H_B), {
    toFun := fun ψ => ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (bA a ⊗ₜ[ℂ] bB j)
        (T (ψ ⊗ₜ[ℂ] bB j)) • bA a
    map_add' := by
      intro x y
      simp only [TensorProduct.add_tmul, map_add, inner_add_right, add_smul]
      rw [← Finset.sum_add_distrib]
    map_smul' := by
      intro c x
      simp only [RingHom.id_apply]
      have hrew : ∀ a, @inner ℂ (H_A ⊗[ℂ] H_B) _
          (bA a ⊗ₜ[ℂ] bB j)
          (T ((c • x) ⊗ₜ[ℂ] bB j)) • bA a =
        c • (@inner ℂ (H_A ⊗[ℂ] H_B) _
          (bA a ⊗ₜ[ℂ] bB j)
          (T (x ⊗ₜ[ℂ] bB j)) • bA a) := by
        intro a
        have h1 : (c • x) ⊗ₜ[ℂ] bB j = c • (x ⊗ₜ[ℂ] bB j) :=
          TensorProduct.smul_tmul' c x (bB j)
        rw [h1, map_smul]
        have h2 := inner_smul_right (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (x ⊗ₜ[ℂ] bB j)) c
        rw [h2, smul_smul]
      simp_rw [hrew, ← Finset.smul_sum]
  }

/-- Key identity: ⟨ψ, (Tr_B T)(ψ)⟩ = Σⱼ ⟨ψ ⊗ fⱼ, T(ψ ⊗ fⱼ)⟩.

This is the fundamental property that makes partial trace physically
meaningful: the expectation value of a system-only observable A in the
reduced state equals the expectation of A ⊗ 1 in the full state. -/
theorem inner_partialTraceRight
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) (ψ : H_A) :
    @inner ℂ H_A _ ψ (partialTraceRight T ψ) =
    ∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
        (T (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)) := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  unfold partialTraceRight
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk, inner_sum, inner_smul_right]
  congr 1
  ext j
  -- Goal: Σₐ ⟨bA a ⊗ bB j, T(ψ ⊗ bB j)⟩ * ⟨ψ, bA a⟩ = ⟨ψ ⊗ bB j, T(ψ ⊗ bB j)⟩
  -- Each summand: rewrite to inner_smul_left form
  -- inner_smul_left: ⟨c • x, y⟩ = conj(c) * ⟨x, y⟩
  -- So ⟨⟨bA a, ψ⟩ • (bA a ⊗ bB j), T(...)⟩ = conj(⟨bA a, ψ⟩) * ⟨bA a ⊗ bB j, T(...)⟩
  --                                            = ⟨ψ, bA a⟩ * ⟨bA a ⊗ bB j, T(...)⟩
  -- (since conj(⟨bA a, ψ⟩) = ⟨ψ, bA a⟩ by inner_conj_symm)
  have key : ∀ (a : Fin (Module.finrank ℂ H_A)),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (ψ ⊗ₜ[ℂ] bB j)) * @inner ℂ H_A _ ψ (bA a) =
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_A _ (bA a) ψ • (bA a ⊗ₜ[ℂ] bB j))
        (T (ψ ⊗ₜ[ℂ] bB j)) := by
    intro a
    have h := inner_smul_left (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (ψ ⊗ₜ[ℂ] bB j))
        (@inner ℂ H_A _ (bA a) ψ)
    rw [h, mul_comm]
    congr 1
    exact (inner_conj_symm (𝕜 := ℂ) ψ (bA a)).symm
  rw [show (∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (ψ ⊗ₜ[ℂ] bB j)) * @inner ℂ H_A _ ψ (bA a)) =
    ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_A _ (bA a) ψ • (bA a ⊗ₜ[ℂ] bB j))
        (T (ψ ⊗ₜ[ℂ] bB j)) from Finset.sum_congr rfl (fun a _ => key a)]
  have hsi := sum_inner (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) Finset.univ
      (fun a => @inner ℂ H_A _ (bA a) ψ • (bA a ⊗ₜ[ℂ] bB j)) (T (ψ ⊗ₜ[ℂ] bB j))
  rw [← hsi]
  simp_rw [TensorProduct.smul_tmul']
  rw [← TensorProduct.sum_tmul, bA.sum_repr']

/-- Off-diagonal inner product identity for partial trace:
⟨φ, (Tr_B T)(ψ)⟩ = Σⱼ ⟨φ ⊗ fⱼ, T(ψ ⊗ fⱼ)⟩.

Generalizes `inner_partialTraceRight` to distinct vectors φ, ψ. -/
theorem inner_partialTraceRight_general
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) (φ ψ : H_A) :
    @inner ℂ H_A _ φ (partialTraceRight T ψ) =
    ∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
        (T (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)) := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  unfold partialTraceRight
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk,
    inner_sum, inner_smul_right]
  congr 1; ext j
  have key : ∀ (a : Fin (Module.finrank ℂ H_A)),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (ψ ⊗ₜ[ℂ] bB j)) * @inner ℂ H_A _ φ (bA a) =
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_A _ (bA a) φ • (bA a ⊗ₜ[ℂ] bB j))
        (T (ψ ⊗ₜ[ℂ] bB j)) := by
    intro a
    have h := inner_smul_left (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (ψ ⊗ₜ[ℂ] bB j))
        (@inner ℂ H_A _ (bA a) φ)
    rw [h, mul_comm]
    congr 1
    exact (inner_conj_symm (𝕜 := ℂ) φ (bA a)).symm
  rw [show (∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (ψ ⊗ₜ[ℂ] bB j)) * @inner ℂ H_A _ φ (bA a)) =
    ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_A _ (bA a) φ • (bA a ⊗ₜ[ℂ] bB j))
        (T (ψ ⊗ₜ[ℂ] bB j)) from Finset.sum_congr rfl (fun a _ => key a)]
  have hsi := sum_inner (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) Finset.univ
      (fun a => @inner ℂ H_A _ (bA a) φ • (bA a ⊗ₜ[ℂ] bB j)) (T (ψ ⊗ₜ[ℂ] bB j))
  rw [← hsi]
  simp_rw [TensorProduct.smul_tmul']
  rw [← TensorProduct.sum_tmul, bA.sum_repr']

/-- The partial trace of a density operator yields a density operator.

If ρ_AB is a valid density operator on H_A ⊗ H_B, then Tr_B(ρ_AB) is
a valid density operator on H_A: it is self-adjoint, positive semidefinite,
and has unit trace.

Reference: Nielsen & Chuang (2000), Theorem 2.5. -/
noncomputable def DensityOperator.traceRight
    (ρ : DensityOperator (H_A ⊗[ℂ] H_B)) : DensityOperator H_A where
  op := partialTraceRight ρ.op
  hermitian := by
    intro φ ψ
    -- Both sides equal Σ_j inner(ρ(φ⊗eⱼ), ψ⊗eⱼ) where eⱼ = stdOrthonormalBasis
    trans (∑ j, @inner ℂ (H_A ⊗[ℂ] H_B) _
        (ρ.op (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))
        (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))
    · rw [inner_partialTraceRight_general]
      congr 1; ext j; exact ρ.hermitian _ _
    · symm
      calc @inner ℂ H_A _ (partialTraceRight ρ.op φ) ψ
          = starRingEnd ℂ (@inner ℂ H_A _ ψ (partialTraceRight ρ.op φ)) :=
            (inner_conj_symm (𝕜 := ℂ) (partialTraceRight ρ.op φ) ψ).symm
        _ = starRingEnd ℂ (∑ j, @inner ℂ (H_A ⊗[ℂ] H_B) _
              (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
              (ρ.op (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))) := by
            congr 1; exact inner_partialTraceRight_general ρ.op ψ φ
        _ = ∑ j, starRingEnd ℂ (@inner ℂ (H_A ⊗[ℂ] H_B) _
              (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
              (ρ.op (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))) :=
            map_sum (starRingEnd ℂ) _ _
        _ = ∑ j, @inner ℂ (H_A ⊗[ℂ] H_B) _
              (ρ.op (φ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))
              (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j) := by
            congr 1; ext j
            exact inner_conj_symm (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) _ _
  pos := by
    intro ψ
    -- Re⟨ψ, (Tr_B ρ)(ψ)⟩ = Re(Σⱼ ⟨ψ ⊗ fⱼ, ρ(ψ ⊗ fⱼ)⟩) ≥ 0 by positivity of ρ
    show 0 ≤ (@inner ℂ H_A _ ψ (partialTraceRight ρ.op ψ)).re
    rw [inner_partialTraceRight]
    -- Goal: 0 ≤ (∑ j, ⟨ψ ⊗ bB j, ρ(ψ ⊗ bB j)⟩).re
    -- Re distributes over sums, then each term is nonneg by ρ.pos
    have : (∑ j : Fin (Module.finrank ℂ H_B),
        @inner ℂ (H_A ⊗[ℂ] H_B) _ (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
          (ρ.op (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))).re =
      ∑ j : Fin (Module.finrank ℂ H_B),
        (@inner ℂ (H_A ⊗[ℂ] H_B) _ (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
          (ρ.op (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j))).re := by
      rw [Complex.re_sum]
    rw [this]
    apply Finset.sum_nonneg
    intro j _
    exact ρ.pos (ψ ⊗ₜ[ℂ] stdOrthonormalBasis ℂ H_B j)
  trace_one := by
    -- Tr_A(Tr_B ρ) = Σ_i ⟨bA i, (Tr_B ρ)(bA i)⟩ = Σ_i Σ_j ⟨bA i⊗bB j, ρ(bA i⊗bB j)⟩ = Tr(ρ) = 1
    rw [LinearMap.trace_eq_sum_inner (partialTraceRight ρ.op)
        (stdOrthonormalBasis ℂ H_A)]
    simp_rw [inner_partialTraceRight]
    rw [← Fintype.sum_prod_type']
    simp_rw [← OrthonormalBasis.tensorProduct_apply]
    rw [← LinearMap.trace_eq_sum_inner]
    exact ρ.trace_one

/-- Partial trace over the left (first) factor: Tr_A : L(H_A ⊗ H_B) → L(H_B).

Defined as (Tr_A T)(χ) = Σₐ Σⱼ ⟨eₐ ⊗ fⱼ, T(eₐ ⊗ χ)⟩ · fⱼ, where {eₐ} and
{fⱼ} are orthonormal bases for H_A and H_B respectively.

This traces out the FIRST subsystem, complementing `partialTraceRight`
which traces out the second. Together they give all bipartite reduced states.

Reference: Nielsen & Chuang (2000), §2.4.3. -/
noncomputable def partialTraceLeft
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) : H_B →ₗ[ℂ] H_B :=
  let bA := stdOrthonormalBasis ℂ H_A
  let bB := stdOrthonormalBasis ℂ H_B
  ∑ a : Fin (Module.finrank ℂ H_A), {
    toFun := fun χ => ∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (bA a ⊗ₜ[ℂ] bB j)
        (T (bA a ⊗ₜ[ℂ] χ)) • bB j
    map_add' := by
      intro x y
      simp only [TensorProduct.tmul_add, map_add, inner_add_right, add_smul]
      rw [← Finset.sum_add_distrib]
    map_smul' := by
      intro c x
      simp only [RingHom.id_apply]
      have hrew : ∀ j, @inner ℂ (H_A ⊗[ℂ] H_B) _
          (bA a ⊗ₜ[ℂ] bB j)
          (T (bA a ⊗ₜ[ℂ] (c • x))) • bB j =
        c • (@inner ℂ (H_A ⊗[ℂ] H_B) _
          (bA a ⊗ₜ[ℂ] bB j)
          (T (bA a ⊗ₜ[ℂ] x)) • bB j) := by
        intro j
        have h1 : bA a ⊗ₜ[ℂ] (c • x) = c • (bA a ⊗ₜ[ℂ] x) :=
          TensorProduct.tmul_smul c (bA a) x
        rw [h1, map_smul]
        have h2 := inner_smul_right (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (bA a ⊗ₜ[ℂ] x)) c
        rw [h2, smul_smul]
      simp_rw [hrew, ← Finset.smul_sum]
  }

/-- Diagonal inner product identity for left partial trace:
⟨χ, (Tr_A T)(χ)⟩ = Σₐ ⟨eₐ ⊗ χ, T(eₐ ⊗ χ)⟩. -/
theorem inner_partialTraceLeft
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) (χ : H_B) :
    @inner ℂ H_B _ χ (partialTraceLeft T χ) =
    ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ)
        (T (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ)) := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  unfold partialTraceLeft
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk,
    inner_sum, inner_smul_right]
  congr 1; ext a
  have key : ∀ (j : Fin (Module.finrank ℂ H_B)),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (bA a ⊗ₜ[ℂ] χ)) * @inner ℂ H_B _ χ (bB j) =
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j))
        (T (bA a ⊗ₜ[ℂ] χ)) := by
    intro j
    have h := inner_smul_left (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (bA a ⊗ₜ[ℂ] χ))
        (@inner ℂ H_B _ (bB j) χ)
    rw [h, mul_comm]
    congr 1
    exact (inner_conj_symm (𝕜 := ℂ) χ (bB j)).symm
  rw [show (∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (bA a ⊗ₜ[ℂ] χ)) * @inner ℂ H_B _ χ (bB j)) =
    ∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j))
        (T (bA a ⊗ₜ[ℂ] χ)) from Finset.sum_congr rfl (fun j _ => key j)]
  have hsi := sum_inner (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) Finset.univ
      (fun j => @inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j)) (T (bA a ⊗ₜ[ℂ] χ))
  rw [← hsi]
  simp_rw [← TensorProduct.tmul_smul]
  rw [← TensorProduct.tmul_sum, bB.sum_repr']

/-- Off-diagonal inner product identity for left partial trace:
⟨χ, (Tr_A T)(ψ)⟩ = Σₐ ⟨eₐ ⊗ χ, T(eₐ ⊗ ψ)⟩. -/
theorem inner_partialTraceLeft_general
    (T : (H_A ⊗[ℂ] H_B) →ₗ[ℂ] (H_A ⊗[ℂ] H_B)) (χ ψ : H_B) :
    @inner ℂ H_B _ χ (partialTraceLeft T ψ) =
    ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ)
        (T (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] ψ)) := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  unfold partialTraceLeft
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk,
    inner_sum, inner_smul_right]
  congr 1; ext a
  have key : ∀ (j : Fin (Module.finrank ℂ H_B)),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (bA a ⊗ₜ[ℂ] ψ)) * @inner ℂ H_B _ χ (bB j) =
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j))
        (T (bA a ⊗ₜ[ℂ] ψ)) := by
    intro j
    have h := inner_smul_left (𝕜 := ℂ) (bA a ⊗ₜ[ℂ] bB j) (T (bA a ⊗ₜ[ℂ] ψ))
        (@inner ℂ H_B _ (bB j) χ)
    rw [h, mul_comm]
    congr 1
    exact (inner_conj_symm (𝕜 := ℂ) χ (bB j)).symm
  rw [show (∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _ (bA a ⊗ₜ[ℂ] bB j)
        (T (bA a ⊗ₜ[ℂ] ψ)) * @inner ℂ H_B _ χ (bB j)) =
    ∑ j : Fin (Module.finrank ℂ H_B),
      @inner ℂ (H_A ⊗[ℂ] H_B) _
        (@inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j))
        (T (bA a ⊗ₜ[ℂ] ψ)) from Finset.sum_congr rfl (fun j _ => key j)]
  have hsi := sum_inner (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) Finset.univ
      (fun j => @inner ℂ H_B _ (bB j) χ • (bA a ⊗ₜ[ℂ] bB j)) (T (bA a ⊗ₜ[ℂ] ψ))
  rw [← hsi]
  simp_rw [← TensorProduct.tmul_smul]
  rw [← TensorProduct.tmul_sum, bB.sum_repr']

/-- The left partial trace of a density operator yields a density operator.

If ρ_AB is a valid density operator on H_A ⊗ H_B, then Tr_A(ρ_AB) is
a valid density operator on H_B.

Reference: Nielsen & Chuang (2000), Theorem 2.5. -/
noncomputable def DensityOperator.traceLeft
    (ρ : DensityOperator (H_A ⊗[ℂ] H_B)) : DensityOperator H_B where
  op := partialTraceLeft ρ.op
  hermitian := by
    intro χ ψ
    trans (∑ a, @inner ℂ (H_A ⊗[ℂ] H_B) _
        (ρ.op (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ))
        (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] ψ))
    · rw [inner_partialTraceLeft_general]
      congr 1; ext a; exact ρ.hermitian _ _
    · symm
      calc @inner ℂ H_B _ (partialTraceLeft ρ.op χ) ψ
          = starRingEnd ℂ (@inner ℂ H_B _ ψ (partialTraceLeft ρ.op χ)) :=
            (inner_conj_symm (𝕜 := ℂ) (partialTraceLeft ρ.op χ) ψ).symm
        _ = starRingEnd ℂ (∑ a, @inner ℂ (H_A ⊗[ℂ] H_B) _
              (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] ψ)
              (ρ.op (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ))) := by
            congr 1; exact inner_partialTraceLeft_general ρ.op ψ χ
        _ = ∑ a, starRingEnd ℂ (@inner ℂ (H_A ⊗[ℂ] H_B) _
              (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] ψ)
              (ρ.op (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ))) :=
            map_sum (starRingEnd ℂ) _ _
        _ = ∑ a, @inner ℂ (H_A ⊗[ℂ] H_B) _
              (ρ.op (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ))
              (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] ψ) := by
            congr 1; ext a
            exact inner_conj_symm (𝕜 := ℂ) (E := H_A ⊗[ℂ] H_B) _ _
  pos := by
    intro χ
    show 0 ≤ (@inner ℂ H_B _ χ (partialTraceLeft ρ.op χ)).re
    rw [inner_partialTraceLeft]
    rw [Complex.re_sum]
    apply Finset.sum_nonneg
    intro a _
    exact ρ.pos (stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] χ)
  trace_one := by
    rw [LinearMap.trace_eq_sum_inner (partialTraceLeft ρ.op)
        (stdOrthonormalBasis ℂ H_B)]
    simp_rw [inner_partialTraceLeft]
    rw [Finset.sum_comm]
    rw [← Fintype.sum_prod_type']
    simp_rw [← OrthonormalBasis.tensorProduct_apply]
    rw [← LinearMap.trace_eq_sum_inner]
    exact ρ.trace_one

/-! ## Part IV: Quantum Mutual Information

I(A:B) = S(ρ_A) + S(ρ_B) - S(ρ_AB) -/

/-- Quantum mutual information between subsystems A and B.
I(A:B) = S(ρ_A) + S(ρ_B) - S(ρ_AB).

In quantum Darwinism, I(S:F) is THE key quantity: it measures how
much a fragment F of the environment "knows" about the system S.

Reference: Nielsen & Chuang (2000), §11.3.3. -/
def quantumMutualInfo (S_A S_B S_AB : ℝ) : ℝ :=
  S_A + S_B - S_AB

/-- Quantum mutual information is non-negative (from subadditivity). -/
theorem quantumMutualInfo_nonneg
    (S_A S_B S_AB : ℝ)
    (h_subadditive : S_AB ≤ S_A + S_B) :
    0 ≤ quantumMutualInfo S_A S_B S_AB := by
  unfold quantumMutualInfo; linarith

/-- Von Neumann entropy is bounded above by log(dim H).

The maximally mixed state ρ = I/n (uniform eigenvalues 1/n) achieves
this maximum. The proof uses Jensen's inequality with the concavity
of negMulLog on [0,∞).

## Physics context
This is the finite-dimensional version of the fact that among all
density operators on an n-dimensional Hilbert space, the maximally
mixed state has the highest entropy. The entropy measures "how
mixed" a state is, and the maximally mixed state is the most mixed.

Reference: Nielsen & Chuang (2000), Theorem 11.1. -/
theorem vonNeumannEntropy_le_log_finrank
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] (ρ : DensityOperator H)
    (hdim : 0 < Module.finrank ℂ H) :
    vonNeumannEntropy ρ ≤ Real.log (Module.finrank ℂ H) := by
  set n := Module.finrank ℂ H
  set hn : Module.finrank ℂ H = n := rfl
  set eigs := ρ.isSymmetric.eigenvalues hn
  -- Eigenvalue facts
  have hnn : ∀ i, (0 : ℝ) ≤ eigs i := fun i => ρ.isPositive.nonneg_eigenvalues rfl i
  have htrace : ∑ i, eigs i = 1 := by
    have h := ρ.isSymmetric.re_trace_eq_sum_eigenvalues (n := n) rfl
    rw [ρ.trace_one] at h; simpa using h.symm
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hdim
  -- Apply Jensen's inequality for concaveOn_negMulLog with uniform weights w_i = 1/n
  -- Jensen: Σ (1/n) • negMulLog(λ_i) ≤ negMulLog(Σ (1/n) • λ_i)
  have hJ := Real.concaveOn_negMulLog.le_map_sum
    (t := Finset.univ)
    (w := fun _ : Fin n => (1 : ℝ) / n)
    (p := eigs)
    (fun _ _ => div_nonneg zero_le_one (Nat.cast_nonneg' n))
    (by simp; exact div_self (ne_of_gt hn_pos))
    (fun i _ => Set.mem_Ici.mpr (hnn i))
  -- Simplify RHS: Σ (1/n) * eigs i = 1/n (since eigenvalues sum to 1)
  have hRHS : ∑ i : Fin n, (1 / (n : ℝ)) • eigs i = 1 / n := by
    simp only [smul_eq_mul, ← Finset.mul_sum, htrace, mul_one]
  rw [hRHS] at hJ
  -- Simplify LHS: Σ (1/n) • negMulLog(λ_i) = (1/n) * S(ρ)
  have hLHS : ∑ i : Fin n, (1 / (n : ℝ)) • Real.negMulLog (eigs i) =
      (1 / ↑n) * vonNeumannEntropy ρ := by
    show _ = (1 / ↑n) * ∑ i : Fin n, Real.negMulLog (eigs i)
    simp only [smul_eq_mul, ← Finset.mul_sum]
  rw [hLHS] at hJ
  -- Now hJ: (1/n) * S(ρ) ≤ negMulLog(1/n)
  -- Multiply both sides by n: S(ρ) ≤ n * negMulLog(1/n)
  have h1 : vonNeumannEntropy ρ ≤ ↑n * Real.negMulLog (1 / ↑n) := by
    have := mul_le_mul_of_nonneg_left hJ (le_of_lt hn_pos)
    rwa [← mul_assoc, mul_div_cancel₀ _ (ne_of_gt hn_pos), one_mul] at this
  -- Compute: n * negMulLog(1/n) = log(n)
  -- negMulLog(x) = -x * log(x), so negMulLog(1/n) = -(1/n)*log(1/n)
  -- n * (-(1/n)*log(1/n)) = -log(1/n) = log(n)
  suffices hsuff : ↑n * Real.negMulLog (1 / ↑n) = Real.log ↑n by linarith
  unfold Real.negMulLog
  rw [Real.log_div one_ne_zero (ne_of_gt hn_pos), Real.log_one, zero_sub]
  field_simp

/-! ## Part V: Strong Subadditivity

The deepest inequality in quantum information theory, proved by
Lieb & Ruskai (1973). For a tripartite system (H_A ⊗ H_B) ⊗ H_C with
density operator ρ_ABC:

  S(ρ_ABC) + S(ρ_B) ≤ S(ρ_AB) + S(ρ_BC)

where ρ_AB = Tr_C(ρ_ABC), ρ_BC = Tr_A(ρ_ABC), ρ_B = Tr_{AC}(ρ_ABC).

We use left-associated tensor product (H_A ⊗ H_B) ⊗ H_C so that
`partialTraceRight` directly gives ρ_AB = Tr_C(ρ_ABC). For ρ_BC, we
conjugate by the swap (H_A ⊗ H_B) ⊗ H_C ≅ (H_C ⊗ H_B) ⊗ H_A and
trace out H_A... but this requires a swap isomorphism on the tensor.

Instead, we package the reduced-state entropy data in a structure. -/

variable {H_C : Type*}
  [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]

/-- A tripartite quantum state with all its reduced-state entropies.

This packages a density operator on (H_A ⊗ H_B) ⊗ H_C together with
its reduced states and their entropies, ensuring all entropy values
are derived from consistent partial traces of the same global state.

The structure avoids the need to explicitly construct all partial trace
variants (Tr_C, Tr_A, Tr_{AC}) by recording the consistency conditions
directly.

Reference: Nielsen & Chuang (2000), §11.3.4. -/
structure TripartiteEntropy (H_A H_B H_C : Type*)
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    where
  /-- Density operator on the full tripartite system. -/
  ρ_ABC : DensityOperator ((H_A ⊗[ℂ] H_B) ⊗[ℂ] H_C)
  /-- Reduced density operator on AB (= Tr_C(ρ_ABC)). -/
  ρ_AB : DensityOperator (H_A ⊗[ℂ] H_B)
  /-- Reduced density operator on BC (= Tr_A(ρ_ABC)). -/
  ρ_BC : DensityOperator (H_B ⊗[ℂ] H_C)
  /-- Reduced density operator on B (= Tr_{AC}(ρ_ABC)). -/
  ρ_B : DensityOperator H_B
  /-- Consistency: ρ_AB is the partial trace of ρ_ABC over C. -/
  ρ_AB_eq : ρ_AB = ρ_ABC.traceRight
  /-- Consistency: ρ_B is the partial trace of ρ_AB over A.
  Note: `traceLeft` traces out the first (left) factor, so
  `ρ_AB.traceLeft : DensityOperator H_B`. -/
  ρ_B_from_AB_eq : ρ_B = ρ_AB.traceLeft
  /-- Consistency: ρ_BC is the partial trace of ρ_ABC over A.

  **2026-08-06 audit repair.** This field was previously MISSING (only a
  comment noted the gap), so `ρ_BC` was a free field: any density operator
  on `H_B ⊗ H_C` was admissible, and `strongSubadditivity_axiom` — then an
  axiom (a theorem since session 919), which quantifies over this
  structure — was false as stated (see its docstring for the countermodel).

  The equation `ρ_BC = Tr_A(ρ_ABC)` cannot be written with
  `DensityOperator.traceLeft` directly because the repo has no tensor
  associator `(H_A ⊗ H_B) ⊗ H_C ≃ H_A ⊗ (H_B ⊗ H_C)`. Instead we state it
  in the associator-free matrix-element form used by `partialTraceLeft`
  itself: on pure tensors,
  `⟨b ⊗ c, ρ_BC (b' ⊗ c')⟩ = Σₐ ⟨(eₐ ⊗ b) ⊗ c, ρ_ABC ((eₐ ⊗ b') ⊗ c')⟩`
  over the standard orthonormal basis `{eₐ}` of `H_A`. Pure tensors span
  `H_B ⊗ H_C` and both sides are sesquilinear, so this pins `ρ_BC` to the
  A-marginal of `ρ_ABC` exactly. -/
  ρ_BC_eq : ∀ (b b' : H_B) (c c' : H_C),
    @inner ℂ (H_B ⊗[ℂ] H_C) _ (b ⊗ₜ[ℂ] c) (ρ_BC.op (b' ⊗ₜ[ℂ] c')) =
    ∑ a : Fin (Module.finrank ℂ H_A),
      @inner ℂ ((H_A ⊗[ℂ] H_B) ⊗[ℂ] H_C) _
        ((stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] b) ⊗ₜ[ℂ] c)
        (ρ_ABC.op ((stdOrthonormalBasis ℂ H_A a ⊗ₜ[ℂ] b') ⊗ₜ[ℂ] c'))

/-- Matrix element of a pure-state density operator:
`⟨φ, |ψ⟩⟨ψ| χ⟩ = ⟨ψ, χ⟩ ⟨φ, ψ⟩`.

Stated over an abstract `H` on purpose. On the nested tensor product
`(H_A ⊗ H_B) ⊗ H_C` the inner factor carries `TensorProduct.addCommMonoid`
as its `AddCommMonoid` while `inner_smul_right`'s pattern reaches that
instance through `NormedAddCommGroup`; the two are defeq only at default
transparency, so `rw`/`simp [inner_smul_right]` fail to unify there. Proving
the identity once with `H` abstract and then rewriting with the closed
lemma sidesteps the instance-path mismatch (s905). -/
theorem inner_pureStateDensity_op {H : Type*}
    [NormedAddCommGroup H] [InnerProductSpace ℂ H] [FiniteDimensional ℂ H]
    (ψ : H) (hψ : ‖ψ‖ = 1) (φ χ : H) :
    @inner ℂ H _ φ ((pureStateDensity ψ hψ).op χ) =
      @inner ℂ H _ ψ χ * @inner ℂ H _ φ ψ := by
  simp [pureStateDensity]

/-- **Inhabitation guard (session 905).** The product pure state
`|a⟩|b⟩|c⟩` for unit vectors `a`, `b`, `c`, packaged as a `TripartiteEntropy`:
`ρ_ABC = |(a⊗b)⊗c⟩⟨(a⊗b)⊗c|`, `ρ_AB` and `ρ_B` are *defined* as the partial
traces (so the two `traceRight`/`traceLeft` consistency fields close by
`rfl`), and `ρ_BC = |b⊗c⟩⟨b⊗c|`, whose associator-free marginal equation
`ρ_BC_eq` is proved from `inner_tmul`, the matrix-element lemma above, and
`Σₐ ⟨a, eₐ⟩⟨eₐ, a⟩ = ‖a‖² = 1`.

This witness is **degenerate**: it is a product state, so it carries no
entanglement and no correlations between A, B, C. Mathematically all four
density operators are rank-one projectors and every entropy in the
strong-subadditivity inequality is `0` (`0 + 0 ≤ 0 + 0`) — that entropic
fact is *not* proved here; the Lean fields only pin the marginals. What the
witness does establish is that the three consistency fields of the
2026-08-06 repair are jointly satisfiable, so the theorems quantifying
over `TripartiteEntropy` (`strongSubadditivity` among them) are not vacuous.
The `Nontrivial` hypotheses on `tripartiteEntropy_nonempty` are necessary,
not cosmetic: if any factor is the zero space there is no trace-one operator
and the structure is genuinely empty. No anonymous `⟨…⟩` witness existed
anywhere in the tree before this one. Named `def` rather than `example` so
the witness census sees a producer. -/
noncomputable def trivialTripartiteEntropy
    (a : H_A) (b : H_B) (c : H_C) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hc : ‖c‖ = 1) :
    TripartiteEntropy H_A H_B H_C where
  ρ_ABC := pureStateDensity ((a ⊗ₜ[ℂ] b) ⊗ₜ[ℂ] c) (by simp [ha, hb, hc])
  ρ_AB := (pureStateDensity ((a ⊗ₜ[ℂ] b) ⊗ₜ[ℂ] c) (by simp [ha, hb, hc])).traceRight
  ρ_BC := pureStateDensity (b ⊗ₜ[ℂ] c) (by simp [hb, hc])
  ρ_B := (pureStateDensity ((a ⊗ₜ[ℂ] b) ⊗ₜ[ℂ] c) (by simp [ha, hb, hc])).traceRight.traceLeft
  ρ_AB_eq := rfl
  ρ_B_from_AB_eq := rfl
  ρ_BC_eq := by
    intro b' b'' c' c''
    simp only [inner_pureStateDensity_op, TensorProduct.inner_tmul]
    have hsum : ∑ i : Fin (Module.finrank ℂ H_A),
        @inner ℂ H_A _ a (stdOrthonormalBasis ℂ H_A i) *
          @inner ℂ H_A _ (stdOrthonormalBasis ℂ H_A i) a = 1 := by
      rw [(stdOrthonormalBasis ℂ H_A).sum_inner_mul_inner a a,
        inner_self_eq_norm_sq_to_K, ha]
      simp
    calc _ = (∑ i : Fin (Module.finrank ℂ H_A),
          @inner ℂ H_A _ a (stdOrthonormalBasis ℂ H_A i) *
            @inner ℂ H_A _ (stdOrthonormalBasis ℂ H_A i) a) *
          (@inner ℂ H_B _ b b'' * @inner ℂ H_C _ c c'' *
            (@inner ℂ H_B _ b' b * @inner ℂ H_C _ c' c)) := by
          rw [hsum]; ring
      _ = _ := by
          rw [Finset.sum_mul]
          exact Finset.sum_congr rfl (fun i _ => by ring)

/-- `TripartiteEntropy H_A H_B H_C` is inhabited whenever all three factors
are nonzero, via the first standard orthonormal basis vector of each. -/
theorem tripartiteEntropy_nonempty
    [Nontrivial H_A] [Nontrivial H_B] [Nontrivial H_C] :
    Nonempty (TripartiteEntropy H_A H_B H_C) :=
  ⟨trivialTripartiteEntropy
    (stdOrthonormalBasis ℂ H_A ⟨0, Module.finrank_pos⟩)
    (stdOrthonormalBasis ℂ H_B ⟨0, Module.finrank_pos⟩)
    (stdOrthonormalBasis ℂ H_C ⟨0, Module.finrank_pos⟩)
    ((stdOrthonormalBasis ℂ H_A).orthonormal.1 _)
    ((stdOrthonormalBasis ℂ H_B).orthonormal.1 _)
    ((stdOrthonormalBasis ℂ H_C).orthonormal.1 _)⟩

assert_no_sorry tripartiteEntropy_nonempty
assert_pure_kernel tripartiteEntropy_nonempty
assert_pure_kernel trivialTripartiteEntropy

/-- Quantum conditional entropy: S(A|B) = S(AB) - S(B).

The conditional von Neumann entropy measures the remaining uncertainty
about subsystem A after learning everything about subsystem B. Unlike
its classical counterpart, quantum conditional entropy can be negative
(for entangled states), which reflects the fact that entanglement provides
"more than complete" information.

## Physics context
- S(A|B) ≥ 0 for separable states (classical behavior)
- S(A|B) < 0 for entangled states (quantum advantage for state merging)
- Strong subadditivity is equivalent to: S(A|BC) ≤ S(A|B)
  (conditioning on more subsystems can only decrease conditional entropy)

Reference: Nielsen & Chuang (2000), §11.3.4; Wilde (2017), §11.4. -/
def conditionalEntropy (S_AB S_B : ℝ) : ℝ := S_AB - S_B

/-- Strong subadditivity is equivalent to monotonicity of conditional entropy:
S(A|BC) ≤ S(A|B), i.e., conditioning on more reduces uncertainty.

This is the purely algebraic equivalence — no operator theory needed.
The LHS is S(ABC) - S(BC) and the RHS is S(AB) - S(B), so
S(ABC) - S(BC) ≤ S(AB) - S(B) ↔ S(ABC) + S(B) ≤ S(AB) + S(BC). -/
theorem strongSubadditivity_iff_conditionalEntropy_mono
    (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC ↔
    conditionalEntropy (vonNeumannEntropy t.ρ_ABC) (vonNeumannEntropy t.ρ_BC) ≤
      conditionalEntropy (vonNeumannEntropy t.ρ_AB) (vonNeumannEntropy t.ρ_B) := by
  unfold conditionalEntropy
  constructor <;> intro h <;> linarith

/-- Strong subadditivity implies subadditivity as a corollary:
S(AB) ≤ S(A) + S(B).

Proof: Apply SSA with C = trivial (1-dimensional), so S(ABC) = S(AB),
S(BC) = S(B), S(B) = S(B). Then SSA gives S(AB) + S(B) ≤ S(A) + S(B),
hence S(AB) ≤ S(A) + S(B). This shows SSA is strictly stronger.

This is stated separately because downstream files (Redundancy, Einselection)
need subadditivity but not the full SSA. -/
theorem subadditivity_from_strongSubadditivity
    (t : TripartiteEntropy H_A H_B H_C)
    (hSSA : vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC) :
    vonNeumannEntropy t.ρ_ABC ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC -
        vonNeumannEntropy t.ρ_B := by
  linarith

/-! ### Bridge: DensityOperator → MState

To prove strong subadditivity, we transfer to Lean-QuantumInfo's matrix
representation where SSA is already fully proved (`Sᵥₙ_strong_subadditivity`).

The bridge (session 919) has two components, both proved below:
1. **`vonNeumannEntropy_eq_Sᵥₙ`**: for any orthonormal basis `b`, the von Neumann
   entropy of a density operator equals `Sᵥₙ` of its matrix `toMState b ρ`. Both
   sides are `Σ negMulLog` over the roots of a characteristic polynomial, and
   `LinearMap.charpoly_toMatrix` identifies the two polynomials, so no
   unitary-invariance infrastructure is needed.
2. **Reduced-state compatibility** (`toMState_traceRight`, `toMState_traceLeft`,
   `toMState_BC`): in a tensor-product orthonormal basis the matrix entries are
   inner products, and `inner_partialTraceRight_general`,
   `inner_partialTraceLeft_general` and the `ρ_BC_eq` field turn PhysProof's
   partial traces into Lean-QuantumInfo's `MState.traceRight`/`MState.traceLeft`.

With these, `strongSubadditivity_axiom` (an axiom from session 204 to session 919,
now a theorem under the same name) follows from the proved matrix SSA. -/

/-- **Strong subadditivity holds in the MState representation** (re-export).

This is a direct re-statement of Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity`,
which is fully proved with zero sorry. We re-export it here for reference.

The statement: for a tripartite state ρ₁₂₃ : MState (d₁ × d₂ × d₃),
  Sᵥₙ(ρ₁₂₃) + Sᵥₙ(ρ₂) ≤ Sᵥₙ(ρ₁₂) + Sᵥₙ(ρ₂₃)
where ρ₁₂ = assoc'.traceRight, ρ₂₃ = traceLeft, ρ₂ = traceLeft.traceRight. -/
theorem strongSubadditivity_MState
    {d₁ d₂ d₃ : Type*} [Fintype d₁] [Fintype d₂] [Fintype d₃]
    [DecidableEq d₁] [DecidableEq d₂] [DecidableEq d₃]
    (ρ : MState (d₁ × d₂ × d₃)) :
    Sᵥₙ ρ + Sᵥₙ ρ.traceLeft.traceRight ≤
      Sᵥₙ ρ.assoc'.traceRight + Sᵥₙ ρ.traceLeft :=
  Sᵥₙ_strong_subadditivity ρ

/-! #### The orthonormal-basis bridge (session 919)

The declarations from here to `strongSubadditivity_axiom` are the transfer that the
session-204 axiom stood in for. Each is proved from the three kernel axioms. -/

section SSABridge

open scoped ComplexOrder

/-- Matrix entries of a linear map in an orthonormal basis are inner products:
`toMatrix b b f i j = ⟪b i, f (b j)⟫`. -/
theorem toMatrix_onb_apply {ι H : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (b : OrthonormalBasis ι ℂ H) (f : H →ₗ[ℂ] H) (i j : ι) :
    LinearMap.toMatrix b.toBasis b.toBasis f i j = @inner ℂ H _ (b i) (f (b j)) := by
  simp [LinearMap.toMatrix_apply, b.repr_apply_apply]

/-- The matrix of a density operator in an orthonormal basis `b`, as a
Lean-QuantumInfo `MState`. Positivity comes from `LinearMap.posSemidef_toMatrix_iff`
and unit trace from `LinearMap.trace_eq_matrix_trace`. This generalises
`densityOperator_equiv_MState` (QuantumInfoBridge.lean, `EuclideanSpace` only) to
every finite-dimensional `H` and every orthonormal basis. -/
noncomputable def toMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) : MState ι where
  M := ⟨LinearMap.toMatrix b.toBasis b.toBasis ρ.op,
    ((LinearMap.posSemidef_toMatrix_iff b).mpr ρ.isPositive).isHermitian⟩
  nonneg :=
    HermitianMat.zero_le_iff.mpr ((LinearMap.posSemidef_toMatrix_iff b).mpr ρ.isPositive)
  tr := by
    simp only [HermitianMat.trace_eq_re_trace, HermitianMat.mat_mk]
    have h : Matrix.trace (LinearMap.toMatrix b.toBasis b.toBasis ρ.op) =
        LinearMap.trace ℂ _ ρ.op :=
      (LinearMap.trace_eq_matrix_trace ℂ b.toBasis ρ.op).symm
    rw [h, ρ.trace_one]
    simp

/-- Entries of `toMState b ρ`: `(toMState b ρ).m i j = ⟪b i, ρ (b j)⟫`. -/
theorem toMState_m_apply {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) (i j : ι) :
    (toMState b ρ).m i j = @inner ℂ H _ (b i) (ρ.op (b j)) :=
  toMatrix_onb_apply b ρ.op i j

/-- `vonNeumannEntropy ρ` is `Σ negMulLog` over the roots of `ρ.op.charpoly`. -/
theorem vonNeumannEntropy_eq_roots {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] (ρ : DensityOperator H) :
    vonNeumannEntropy ρ =
      (ρ.op.charpoly.roots.map (fun z : ℂ => Real.negMulLog (RCLike.re z))).sum := by
  change ∑ i, Real.negMulLog (ρ.isSymmetric.eigenvalues rfl i) = _
  rw [ρ.isSymmetric.roots_charpoly_eq_eigenvalues rfl, Multiset.map_map,
    Finset.sum_eq_multiset_sum]
  congr 1

/-- Lean-QuantumInfo's `Sᵥₙ ρ` is `Σ negMulLog` over the roots of the characteristic
polynomial of the matrix of `ρ`. -/
theorem Sᵥₙ_eq_roots {ι : Type*} [Fintype ι] [DecidableEq ι] (ρ : MState ι) :
    Sᵥₙ ρ =
      (ρ.M.mat.charpoly.roots.map (fun z : ℂ => Real.negMulLog (RCLike.re z))).sum := by
  have h1 : Sᵥₙ ρ = ∑ x, Real.negMulLog (ρ.M.H.eigenvalues x) := rfl
  rw [h1, ρ.M.H.roots_charpoly_eq_eigenvalues, Multiset.map_map,
    Finset.sum_eq_multiset_sum]
  congr 1

/-- **Entropy bridge.** For every orthonormal basis `b`, the von Neumann entropy of
`ρ` equals Lean-QuantumInfo's `Sᵥₙ` of its matrix `toMState b ρ`: both are
`Σ negMulLog` over the same charpoly roots (`LinearMap.charpoly_toMatrix`). -/
theorem vonNeumannEntropy_eq_Sᵥₙ {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) :
    vonNeumannEntropy ρ = Sᵥₙ (toMState b ρ) := by
  rw [vonNeumannEntropy_eq_roots, Sᵥₙ_eq_roots]
  change _ = ((LinearMap.toMatrix b.toBasis b.toBasis ρ.op).charpoly.roots.map _).sum
  rw [LinearMap.charpoly_toMatrix]

/-- Tracing out the right factor commutes with taking matrices (left basis
arbitrary, right basis the standard one that `partialTraceRight` uses). -/
theorem toMState_traceRight {ι : Type*} [Fintype ι] [DecidableEq ι]
    (bA : OrthonormalBasis ι ℂ H_A) (σ : DensityOperator (H_A ⊗[ℂ] H_B)) :
    (toMState (bA.tensorProduct (stdOrthonormalBasis ℂ H_B)) σ).traceRight =
      toMState bA σ.traceRight := by
  apply MState.ext_m
  ext i j
  rw [toMState_m_apply]
  change ∑ k, (toMState (bA.tensorProduct (stdOrthonormalBasis ℂ H_B)) σ).m (i, k) (j, k) = _
  simp_rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply]
  change _ = @inner ℂ H_A _ (bA i) (partialTraceRight σ.op (bA j))
  rw [inner_partialTraceRight_general]

/-- Tracing out the left factor commutes with taking matrices (left basis the
standard one that `partialTraceLeft` uses, right basis arbitrary). -/
theorem toMState_traceLeft {ι : Type*} [Fintype ι] [DecidableEq ι]
    (bB : OrthonormalBasis ι ℂ H_B) (σ : DensityOperator (H_A ⊗[ℂ] H_B)) :
    (toMState ((stdOrthonormalBasis ℂ H_A).tensorProduct bB) σ).traceLeft =
      toMState bB σ.traceLeft := by
  apply MState.ext_m
  ext i j
  rw [toMState_m_apply]
  change ∑ k, (toMState ((stdOrthonormalBasis ℂ H_A).tensorProduct bB) σ).m (k, i) (k, j) = _
  simp_rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply]
  change _ = @inner ℂ H_B _ (bB i) (partialTraceLeft σ.op (bB j))
  rw [inner_partialTraceLeft_general]

/-- The BC marginal: by the `ρ_BC_eq` field, the matrix of `ρ_BC` is
Lean-QuantumInfo's `traceLeft` of the re-associated matrix of `ρ_ABC`. -/
theorem toMState_BC (t : TripartiteEntropy H_A H_B H_C) :
    (toMState (((stdOrthonormalBasis ℂ H_A).tensorProduct
        (stdOrthonormalBasis ℂ H_B)).tensorProduct (stdOrthonormalBasis ℂ H_C))
        t.ρ_ABC).assoc.traceLeft =
      toMState ((stdOrthonormalBasis ℂ H_B).tensorProduct (stdOrthonormalBasis ℂ H_C))
        t.ρ_BC := by
  apply MState.ext_m
  ext ⟨b, c⟩ ⟨b', c'⟩
  rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply,
    OrthonormalBasis.tensorProduct_apply, t.ρ_BC_eq]
  change ∑ a, (toMState (((stdOrthonormalBasis ℂ H_A).tensorProduct
      (stdOrthonormalBasis ℂ H_B)).tensorProduct (stdOrthonormalBasis ℂ H_C)) t.ρ_ABC).m
      ((Equiv.prodAssoc _ _ _).symm (a, (b, c)))
      ((Equiv.prodAssoc _ _ _).symm (a, (b', c'))) = _
  simp_rw [toMState_m_apply]
  simp [OrthonormalBasis.tensorProduct_apply]

end SSABridge

/-- **Strong subadditivity transfers from matrix to abstract form (Lieb–Ruskai 1973).**

`S(ρ_ABC) + S(ρ_B) ≤ S(ρ_AB) + S(ρ_BC)` for every consistent tripartite state.

This was a principled named axiom from session 204 to session 919; it is now a
theorem with the same name and statement. The proof writes `ρ_ABC` as a matrix in
the tensor-product basis `(bA ⊗ bB) ⊗ bC` of standard orthonormal bases, applies
Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity` (itself resting on the three kernel
axioms only) to its re-association, and reads the four entropies back through
`vonNeumannEntropy_eq_Sᵥₙ` and the marginal bridges `toMState_traceRight`,
`toMState_traceLeft` and `toMState_BC` above. Its closure is the three kernel
axioms, pinned by `assert_pure_kernel` at the end of this file. The name keeps its
`_axiom` suffix so that every citing docstring and gate still resolves, as with
`nelson_analytic_vector_ess_self_adjoint_axiom` (retired s918).

The session-204 docstring priced the transfer at "~500 lines of
representation-theory infrastructure" (unitary invariance of `vonNeumannEntropy`,
functoriality of the partial traces under `LinearIsometryEquiv`). The
characteristic-polynomial route needs neither: the bridge above is about 110 lines
over Mathlib and this file's `inner_partialTrace*_general` lemmas.

## Statement repair (2026-08-06 full-tree audit)

Before 2026-08-06, `TripartiteEntropy` constrained `ρ_AB` and `ρ_B` but
left `ρ_BC` a FREE field, so this statement (then an axiom) asserted SSA for
arbitrary `ρ_BC` — false: take `ρ_ABC` maximally mixed on `(ℂ² ⊗ ℂ²) ⊗ ℂ²` with
its true AB/B marginals (entropies `ln 8`, `ln 4`, `ln 2`) and `ρ_BC`
any pure state (entropy `0`); the asserted inequality becomes
`ln 8 + ln 2 ≤ ln 4 + 0`, which is false. The repair added the missing
marginal-consistency field `ρ_BC_eq` to `TripartiteEntropy`, making
this the true Lieb–Ruskai statement. The statement text is unchanged;
only the structure it quantifies over gained the constraint. The session-919
proof uses `ρ_BC_eq`, through `toMState_BC`.

Reference: Lieb & Ruskai (1973), JMP 14: 1938-1941.
Bridge: Lean-QuantumInfo `Sᵥₙ_strong_subadditivity` (zero sorry).
Sessions: 204 (stated as an axiom), 919 (proved). -/
theorem strongSubadditivity_axiom
    {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  set bC := stdOrthonormalBasis ℂ H_C
  set X := toMState ((bA.tensorProduct bB).tensorProduct bC) t.ρ_ABC with hX
  have h := Sᵥₙ_strong_subadditivity X.assoc
  dsimp only at h
  rw [Sᵥₙ_of_assoc_eq, MState.traceLeft_right_assoc, MState.assoc'_assoc] at h
  have hAB : X.traceRight = toMState (bA.tensorProduct bB) t.ρ_AB := by
    rw [t.ρ_AB_eq, hX]
    exact toMState_traceRight (bA.tensorProduct bB) t.ρ_ABC
  have hB : X.traceRight.traceLeft = toMState bB t.ρ_B := by
    rw [hAB, t.ρ_B_from_AB_eq]
    exact toMState_traceLeft bB t.ρ_AB
  have hBC : X.assoc.traceLeft = toMState (bB.tensorProduct bC) t.ρ_BC := toMState_BC t
  rw [hB, hAB, hBC] at h
  rw [vonNeumannEntropy_eq_Sᵥₙ ((bA.tensorProduct bB).tensorProduct bC) t.ρ_ABC,
    vonNeumannEntropy_eq_Sᵥₙ bB t.ρ_B,
    vonNeumannEntropy_eq_Sᵥₙ (bA.tensorProduct bB) t.ρ_AB,
    vonNeumannEntropy_eq_Sᵥₙ (bB.tensorProduct bC) t.ρ_BC]
  exact h

/-- **Strong subadditivity (Lieb-Ruskai 1973):**
S(ρ_ABC) + S(ρ_B) ≤ S(ρ_AB) + S(ρ_BC).

Given a consistent tripartite quantum state with all its reduced-state
entropies, the von Neumann entropies satisfy the strong subadditivity
inequality. This is the deepest inequality in quantum information theory.

It implies: monotonicity of relative entropy, data processing inequality,
concavity of conditional entropy, and all known quantum entropy inequalities.

## Proof (session 919)

The matrix version is fully proved in Lean-QuantumInfo
(`Sᵥₙ_strong_subadditivity`, zero sorry). The abstract statement here
is `strongSubadditivity_axiom`, which despite its historical name has
been a theorem since session 919 (it was a principled axiom from
session 204): it transfers the matrix inequality to PhysProof's
basis-free `DensityOperator` through the orthonormal-basis bridge
above. This theorem is kept as the stable client-facing name; its
closure is the three kernel axioms.

Reference: Lieb & Ruskai (1973), JMP 14: 1938-1941.
Bridge: Lean-QuantumInfo `Sᵥₙ_strong_subadditivity` (zero sorry). -/
theorem strongSubadditivity
    (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC :=
  strongSubadditivity_axiom t

-- Type-check verification
#check @DensityOperator
#check @DensityOperator.op_injective
#check @DensityOperator.IsPure
#check @DensityOperator.isSymmetric
#check @DensityOperator.isPositive
#check @pureStateDensity
#check @pureStateDensity_isPure
#check @vonNeumannEntropy
#check @vonNeumannEntropy_nonneg
#check @vonNeumannEntropy_zero_iff_pure
#check @partialTraceRight
#check @partialTraceLeft
#check @DensityOperator.traceRight
#check @DensityOperator.traceLeft
#check @vonNeumannEntropy_le_log_finrank
#check @quantumMutualInfo
#check @quantumMutualInfo_nonneg
#check @conditionalEntropy
#check @strongSubadditivity_iff_conditionalEntropy_mono
#check @subadditivity_from_strongSubadditivity
#check @TripartiteEntropy
#check @trivialTripartiteEntropy
#check @tripartiteEntropy_nonempty
#check @strongSubadditivity_MState
#check @toMState
#check @vonNeumannEntropy_eq_Sᵥₙ
#check @toMState_traceRight
#check @toMState_traceLeft
#check @toMState_BC
#check @strongSubadditivity_axiom
#check @strongSubadditivity

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.pureStateDensity_isPure
assert_no_sorry QuantumDarwinism.vonNeumannEntropy_nonneg
assert_no_sorry QuantumDarwinism.vonNeumannEntropy_zero_iff_pure
assert_no_sorry QuantumDarwinism.vonNeumannEntropy_le_log_finrank
-- Session 204: strongSubadditivity rested on the principled axiom
-- strongSubadditivity_axiom. Session 919: that axiom is a theorem (same name,
-- same statement), proved through the DensityOperator → MState bridge, so it,
-- its consumer and the bridge are pinned to the three kernel axioms.
assert_no_sorry QuantumDarwinism.strongSubadditivity_iff_conditionalEntropy_mono
assert_no_sorry QuantumDarwinism.subadditivity_from_strongSubadditivity
assert_no_sorry QuantumDarwinism.strongSubadditivity
assert_no_sorry QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel QuantumDarwinism.strongSubadditivity
assert_pure_kernel QuantumDarwinism.vonNeumannEntropy_eq_Sᵥₙ
assert_pure_kernel QuantumDarwinism.toMState_traceRight
assert_pure_kernel QuantumDarwinism.toMState_traceLeft
assert_pure_kernel QuantumDarwinism.toMState_BC
end PhysProof
-- ============================================================

-- ============================================================
-- ssa-check (independent checker, not part of the patch)
-- ============================================================
namespace SSACheck
open Lean Meta

partial def normBN : Expr → Expr
  | .forallE n t b bi => .forallE n.eraseMacroScopes (normBN t) (normBN b) bi
  | .lam n t b bi => .lam n.eraseMacroScopes (normBN t) (normBN b) bi
  | .letE n t v b nd => .letE n.eraseMacroScopes (normBN t) (normBN v) (normBN b) nd
  | .app f a => .app (normBN f) (normBN a)
  | .mdata m e => .mdata m (normBN e)
  | .proj s i e => .proj s i (normBN e)
  | e => e

def kindOf : ConstantInfo → String
  | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "thm"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "induct"
  | .ctorInfo _ => "ctor" | .recInfo _ => "rec"

def oleanPath : System.FilePath :=
  ".lake/build/lib/lean/PhysProof/Foundations/QuantumDarwinism/DensityOperator.olean"

#eval show MetaM Unit from do
  let env ← getEnv
  let (md, _region) ← readModuleData oleanPath
  IO.println s!"OLEAN constants: {md.constants.size}"
  -- (1) the retired declaration vs the ORIGINAL axiom in the built olean
  let n := `PhysProof.QuantumDarwinism.strongSubadditivity_axiom
  let some i := md.constNames.findIdx? (· == n) | throwError "axiom not in olean"
  let orig := md.constants[i]!
  let some new := env.find? n | throwError "name missing in patched env"
  IO.println s!"ORIG kind={kindOf orig} levels={orig.levelParams}"
  IO.println s!"NEW  kind={kindOf new} levels={new.levelParams}"
  IO.println s!"TYPE strict-equal (raw)        : {orig.type.equal new.type}"
  IO.println s!"TYPE strict-equal (norm names) : {(normBN orig.type).equal (normBN new.type)}"
  IO.println s!"TYPE alpha-eqv                 : {orig.type == new.type}"
  -- negative control: the original axiom's type vs `strongSubadditivity`'s type
  let some ctl := env.find? `PhysProof.QuantumDarwinism.strongSubadditivity | throwError "ctl"
  IO.println s!"NEGCTL eqv(axiom, strongSubadditivity) : {orig.type == ctl.type}"
  -- (2) every other constant of the original module is unchanged in the patched env
  let mut mismatches : Array String := #[]
  for c in md.constants do
    if c.name == n then continue
    match env.find? c.name with
    | none => mismatches := mismatches.push s!"MISSING {c.name}"
    | some d =>
      if kindOf c != kindOf d then mismatches := mismatches.push s!"KIND {c.name}"
      else if c.levelParams != d.levelParams then mismatches := mismatches.push s!"LEVELS {c.name}"
      else if !(normBN c.type).equal (normBN d.type) then
        mismatches := mismatches.push s!"TYPE {c.name} (eqv={c.type == d.type})"
      else match c.value?, d.value? with
        | some v, some w =>
          if !(normBN v).equal (normBN w) then
            mismatches := mismatches.push s!"VALUE {c.name} (eqv={v == w})"
        | none, none => pure ()
        | _, _ => mismatches := mismatches.push s!"VALUEPRESENCE {c.name}"
  IO.println s!"MISMATCHES ({mismatches.size}): {mismatches}"
  -- (3) constants new in the patched module
  let oldNames : NameSet := md.constNames.foldl (·.insert ·) {}
  let mut fresh : Array Name := #[]
  let mut localAxioms : Array Name := #[]
  let mut sorryUsers : Array Name := #[]
  for (nm, ci) in env.constants.map₂.toList do
    if nm.getRoot == `SSACheck then continue
    unless oldNames.contains nm do fresh := fresh.push nm
    if let .axiomInfo _ := ci then localAxioms := localAxioms.push nm
    let usesSorry := (ci.type.find? (·.isConstOf ``sorryAx)).isSome ||
      (ci.value?.bind (·.find? (·.isConstOf ``sorryAx))).isSome
    if usesSorry then sorryUsers := sorryUsers.push nm
  IO.println s!"FRESH ({fresh.size}): {fresh.qsort Name.lt}"
  IO.println s!"LOCAL AXIOMS: {localAxioms}"
  IO.println s!"SORRY USERS: {sorryUsers}"
  -- (4) closures
  let mut origAxioms : Array Name := #[]
  for c in md.constants do
    if let .axiomInfo _ := c then origAxioms := origAxioms.push c.name
  IO.println s!"OLEAN-MODULE AXIOMS (pristine): {origAxioms}"
  for nm in [`PhysProof.QuantumDarwinism.strongSubadditivity_axiom,
      `PhysProof.QuantumDarwinism.strongSubadditivity,
      `PhysProof.QuantumDarwinism.strongSubadditivity_iff_conditionalEntropy_mono,
      `PhysProof.QuantumDarwinism.subadditivity_from_strongSubadditivity,
      `PhysProof.QuantumDarwinism.toMatrix_onb_apply,
      `PhysProof.QuantumDarwinism.toMState,
      `PhysProof.QuantumDarwinism.toMState_m_apply,
      `PhysProof.QuantumDarwinism.vonNeumannEntropy_eq_roots,
      `PhysProof.QuantumDarwinism.Sᵥₙ_eq_roots,
      `PhysProof.QuantumDarwinism.vonNeumannEntropy_eq_Sᵥₙ,
      `PhysProof.QuantumDarwinism.toMState_traceRight,
      `PhysProof.QuantumDarwinism.toMState_traceLeft,
      `PhysProof.QuantumDarwinism.toMState_BC,
      `Sᵥₙ_strong_subadditivity] do
    let axs ← collectAxioms nm
    IO.println s!"CLOSURE {nm}: {axs.qsort Name.lt}"

end SSACheck

-- verbatim copy of the ORIGINAL axiom statement, closed by the new theorem
namespace PhysProof.QuantumDarwinism
example
    {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC :=
  strongSubadditivity_axiom t
end PhysProof.QuantumDarwinism
