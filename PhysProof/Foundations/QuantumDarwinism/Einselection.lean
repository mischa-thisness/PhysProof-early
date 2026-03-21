/- @dashboard
id: qd_einselection
label: Einselection
phase: 6
difficulty: hard
blocks: qd_redundancy, qd_spectrum_broadcast
blockedBy: qd_density_operator
desc: Environment-induced superselection — out of infinitely many ways to describe a quantum system, interaction with its environment selects a unique preferred basis of "pointer states" that alone survive decoherence, explaining why we observe definite outcomes rather than quantum superpositions. Confirmed in cavity QED, superconducting qubits, and trapped-ion systems.
relevance: Einselection is the mechanism giving rise to classical reality. The formalization encodes a PointerObservable (commutation criterion [Π⊗1_E, H_int] = 0), a PureDecoherenceModel where pointer states are exactly preserved while environment states orthogonalize, a no-broadcasting theorem (superpositions entangle rather than copy — Wootters-Zurek no-cloning), and a predictability sieve whose minimizers generalize the pointer basis. This is prerequisite to quantum Darwinism: einselection selects WHAT gets redundantly encoded.
diffRationale: Hard. The pure decoherence model is clean but requires unitary evolution on tensor products. The predictability sieve (minimizing entropy production) needs optimization over quantum states.
ref: Zurek (1981, 2003), Joos et al. (2003)
url: https://en.wikipedia.org/wiki/Einselection
links:
  - Einselection (Wikipedia) | https://en.wikipedia.org/wiki/Einselection | wiki
  - Quantum decoherence (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_decoherence | wiki
  - Pointer state (Wikipedia) | https://en.wikipedia.org/wiki/Pointer_state | wiki
  - Zurek, Pointer basis (1981) | https://doi.org/10.1103/PhysRevD.24.1516 | paper
  - Zurek, Decoherence and einselection (2003) | https://doi.org/10.1103/RevModPhys.75.715 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
  - Joos et al., Decoherence textbook (2003) | https://doi.org/10.1007/978-3-662-05328-7 | textbook
  - Schlosshauer, Decoherence review (2005) | https://doi.org/10.1103/RevModPhys.76.1267 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Einselection: Environment-Induced Superselection

> "The environment selects the preferred basis — the pointer states —
>  by destroying superpositions between them while preserving the states
>  themselves."
> — Wojciech Zurek (2003)

Einselection (environment-induced superselection) is the process by which
the environment selects a preferred set of quantum states — the **pointer
states** — that are robust under decoherence. These are the states that
survive interaction with the environment and become the classical basis.

## Main definitions

* `PointerObservable` — the system observable that commutes with the
  system-environment interaction: [Π ⊗ 1_E, H_int] = 0
* `PureDecoherenceModel` — the idealized model where pointer states
  are exactly preserved by the dynamics
* `einselection` — pointer states survive decoherence: the reduced
  system state converges to a mixture of pointer states
* `no_broadcast_superposition` — superpositions of pointer states
  become entangled with the environment (they cannot be broadcast)

## Connection to Quantum Darwinism

Einselection is PREREQUISITE to quantum Darwinism:
1. First, einselection selects the pointer basis (this file)
2. Then, quantum Darwinism explains why pointer states are REDUNDANTLY
   encoded in the environment (Redundancy.lean)
3. The redundant encoding creates objectivity: many observers can
   independently learn the pointer state (SpectrumBroadcast.lean)

## References

- Zurek, W.H. (1981). "Pointer basis of quantum apparatus: Into what
  mixture does the wave packet collapse?" Phys. Rev. D 24: 1516.
- Zurek, W.H. (2003). "Decoherence, einselection, and the quantum
  origins of the classical." Rev. Mod. Phys. 75: 715-775.
- Schlosshauer, M. (2005). "Decoherence, the measurement problem, and
  interpretations of quantum mechanics." Rev. Mod. Phys. 76: 1267.
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Zurek 1981
  url: https://doi.org/10.1103/PhysRevD.24.1516
  "Pointer basis of quantum apparatus: Into what mixture does the wave packet collapse? Phys. Rev. D 24: 1516-1525. First introduction of environment-induced superselection (einselection) and the pointer basis."

PAPER: Zurek 2003
  url: https://doi.org/10.1103/RevModPhys.75.715
  "Decoherence, einselection, and the quantum origins of the classical. Rev. Mod. Phys. 75: 715-775. Comprehensive review: predictability sieve (§II.C), pointer states (§II.B), decoherence timescales (§III.D)."

PAPER: Zurek 2009
  url: https://doi.org/10.1038/nphys1202
  "Quantum Darwinism. Nature Physics 5: 181-188. Extends einselection to explain objectivity via redundant environmental encoding."

PAPER: Wootters & Zurek 1982
  url: https://doi.org/10.1038/299802a0
  "A Single Quantum Cannot Be Cloned. Nature 299: 802-803. The no-cloning theorem: superpositions cannot be broadcast, only pointer states can."
-/

set_option autoImplicit false

open scoped TensorProduct

namespace PhysProof

namespace QuantumDarwinism

variable {H_S H_E : Type*}
  [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
  [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E]

/-! ## Part I: Pointer Observable -/

/-- A pointer observable on the system, defined by its commutation with
the system-environment interaction Hamiltonian.

The pointer observable Π satisfies [Π ⊗ 1_E, H_int] = 0. Its eigenstates
are the pointer states — the states that are NOT disturbed by the interaction
with the environment.

Physically: the pointer states are the states that the environment
"monitors" without disturbing. They are the candidates for classical
reality.

Reference: Zurek (1981), Eq. (2.1); Zurek (2003), §II.B. -/
structure PointerObservable (H_S H_E : Type*)
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E] where
  /-- The pointer observable on the system. -/
  obs : H_S →ₗ[ℂ] H_S
  /-- The system-environment interaction Hamiltonian. -/
  H_int : (H_S ⊗[ℂ] H_E) →ₗ[ℂ] (H_S ⊗[ℂ] H_E)
  /-- Self-adjointness of the pointer observable. -/
  obs_hermitian : ∀ (φ ψ : H_S), @inner ℂ H_S _ φ (obs ψ) = @inner ℂ H_S _ (obs φ) ψ
  /-- The pointer observable commutes with the interaction Hamiltonian:
      [Π ⊗ 1_E, H_int] = 0. -/
  commutes : (obs.rTensor H_E).comp H_int = H_int.comp (obs.rTensor H_E)

/-! ## Part II: Pure Decoherence Model -/

/-- The pure decoherence model for einselection.

Starting from |Ψ(0)⟩ = Σᵢ cᵢ|sᵢ⟩|E₀⟩, the dynamics produces:
  |Ψ(t)⟩ = Σᵢ cᵢ|sᵢ⟩|Eᵢ(t)⟩
where the pointer states |sᵢ⟩ are UNCHANGED but the environment states
|Eᵢ(t)⟩ evolve and become increasingly orthogonal.

This is the idealization where the pointer states are EXACTLY preserved.
In reality, the pointer states are the ones MINIMALLY disturbed
(predictability sieve).

Reference: Zurek (2003), §III.A. -/
structure PureDecoherenceModel (d : ℕ) (H_S H_E : Type*)
    [NormedAddCommGroup H_S] [InnerProductSpace ℂ H_S] [FiniteDimensional ℂ H_S]
    [NormedAddCommGroup H_E] [InnerProductSpace ℂ H_E] [FiniteDimensional ℂ H_E] where
  /-- The pointer states (eigenstates of the pointer observable). -/
  pointer_states : Fin d → H_S
  /-- Pointer states are orthonormal. -/
  hortho : Orthonormal ℂ pointer_states
  /-- The initial environment state. -/
  env_init : H_E
  /-- Initial environment state is normalized. -/
  henv_norm : ‖env_init‖ = 1
  /-- The amplitudes of the initial superposition. -/
  amplitudes : Fin d → ℂ
  /-- The state is normalized: Σ|cᵢ|² = 1. -/
  hnorm : ∑ i, ‖amplitudes i‖ ^ 2 = 1
  /-- The time-evolved environment states (one per pointer state). -/
  env_evolved : ℕ → Fin d → H_E
  /-- Environment states are normalized at all times. -/
  henv_evolved_norm : ∀ t i, ‖env_evolved t i‖ = 1

/-- Decoherence condition: environment states for different pointer states
become orthogonal as t → ∞.

⟨Eᵢ(t)|Eⱼ(t)⟩ → 0 for i ≠ j as t → ∞

This is the mathematical content of decoherence: the environment
"records" which pointer state the system is in by evolving into
distinguishable states. -/
def PureDecoherenceModel.HasDecoherence {d : ℕ}
    (model : PureDecoherenceModel d H_S H_E) : Prop :=
  ∀ (i j : Fin d), i ≠ j →
    Filter.Tendsto
      (fun t => @inner ℂ _ _ (model.env_evolved t i) (model.env_evolved t j))
      Filter.atTop (nhds 0)

/-- **Einselection theorem (pure decoherence model).**

In the pure decoherence model with decoherence, the reduced system state
converges to a classical mixture of pointer states:

  ρ_S(t) → Σᵢ |cᵢ|² |sᵢ⟩⟨sᵢ|

The off-diagonal terms (coherences) in the pointer basis vanish:
  ⟨sᵢ|ρ_S(t)|sⱼ⟩ = cᵢc̄ⱼ⟨Eⱼ(t)|Eᵢ(t)⟩ → 0 for i ≠ j

This is the formal statement that decoherence kills superpositions
of pointer states while preserving the pointer states themselves.

Reference: Zurek (2003), Eq. (3.3)-(3.5). -/
theorem einselection {d : ℕ} (model : PureDecoherenceModel d H_S H_E)
    (hdecohere : model.HasDecoherence) :
    -- The off-diagonal coherences vanish:
    ∀ (i j : Fin d), i ≠ j →
      Filter.Tendsto
        (fun t => model.amplitudes i * starRingEnd ℂ (model.amplitudes j) *
          @inner ℂ _ _ (model.env_evolved t j) (model.env_evolved t i))
        Filter.atTop (nhds 0) := by
  intro i j hij
  -- The constant prefactor c_i · c̄_j is fixed; the inner product → 0.
  -- So the product → c_i · c̄_j · 0 = 0.
  have h_inner_tends : Filter.Tendsto
      (fun t => @inner ℂ _ _ (model.env_evolved t j) (model.env_evolved t i))
      Filter.atTop (nhds 0) :=
    hdecohere j i (Ne.symm hij)
  -- Use: const_function tends to const, inner product tends to 0,
  -- their product tends to const * 0 = 0.
  have h_prod := Filter.Tendsto.mul
    (f := fun _ => model.amplitudes i * starRingEnd ℂ (model.amplitudes j))
    (g := fun t => @inner ℂ _ _ (model.env_evolved t j) (model.env_evolved t i))
    tendsto_const_nhds h_inner_tends
  simp [mul_zero] at h_prod
  exact h_prod

/-! ## Part III: No-Broadcasting of Superpositions

A unitary that "copies" pointer states into the environment
CANNOT copy superpositions — they become entangled instead.
This is a direct consequence of the no-cloning theorem. -/

/-- **No-broadcasting theorem for superpositions.**

If a unitary U broadcasts pointer states into the environment:
  U(|sᵢ⟩ ⊗ |E₀⟩) = |sᵢ⟩ ⊗ |Eᵢ⟩
for orthonormal {|sᵢ⟩}, then a superposition α|s₁⟩ + β|s₂⟩ (with αβ ≠ 0)
CANNOT remain unentangled after U acts:
  U((α|s₁⟩ + β|s₂⟩) ⊗ |E₀⟩) ≠ (α|s₁⟩ + β|s₂⟩) ⊗ |f⟩

for any environment state |f⟩. The superposition becomes ENTANGLED
with the environment: U produces α|s₁⟩|E₁⟩ + β|s₂⟩|E₂⟩, which is
NOT a product state when ⟨E₁|E₂⟩ ≠ 1.

This is WHY einselection occurs: the interaction with the environment
preserves pointer states but entangles (and thus decoheres) superpositions.

Reference: Wootters & Zurek (1982); Zurek (2009), §2. -/
theorem no_broadcast_superposition
    (s : Fin 2 → H_S) (hs : Orthonormal ℂ s)
    (E₀ : H_E) (hE₀ : ‖E₀‖ = 1)
    (E_copy : Fin 2 → H_E)
    (hE_ortho : @inner ℂ _ _ (E_copy 0) (E_copy 1) = 0)
    (hE_norm : ∀ i, ‖E_copy i‖ = 1)
    (U : (H_S ⊗[ℂ] H_E) ≃ₗᵢ[ℂ] (H_S ⊗[ℂ] H_E))
    (hbroadcast : ∀ i : Fin 2,
      U (s i ⊗ₜ[ℂ] E₀) = s i ⊗ₜ[ℂ] E_copy i)
    (α β : ℂ) (hα : α ≠ 0) (hβ : β ≠ 0)
    (hαβ : ‖α‖ ^ 2 + ‖β‖ ^ 2 = 1) :
    ¬ ∃ f : H_E,
      U ((α • s 0 + β • s 1) ⊗ₜ[ℂ] E₀) = (α • s 0 + β • s 1) ⊗ₜ[ℂ] f := by
  -- By linearity of the unitary U:
  --   U((α·s₀ + β·s₁) ⊗ E₀) = α·(s₀ ⊗ E₀') + β·(s₁ ⊗ E₁')
  -- If this is a product state (α·s₀ + β·s₁) ⊗ f, then taking inner products
  -- with s₀ ⊗ E₀' and s₁ ⊗ E₁' forces f = E₀' = E₁', contradicting orthogonality.
  intro ⟨f, hf⟩
  -- Useful inner product facts from orthonormality
  have hs00 : @inner ℂ H_S _ (s 0) (s 0) = 1 :=
    inner_self_eq_one_of_norm_eq_one (hs.norm_eq_one 0)
  have hs11 : @inner ℂ H_S _ (s 1) (s 1) = 1 :=
    inner_self_eq_one_of_norm_eq_one (hs.norm_eq_one 1)
  have hs01 : @inner ℂ H_S _ (s 0) (s 1) = 0 :=
    hs.inner_eq_zero (by decide : (0 : Fin 2) ≠ 1)
  have hs10 : @inner ℂ H_S _ (s 1) (s 0) = 0 :=
    hs.inner_eq_zero (by decide : (1 : Fin 2) ≠ 0)
  have hE00 : @inner ℂ H_E _ (E_copy 0) (E_copy 0) = 1 :=
    inner_self_eq_one_of_norm_eq_one (hE_norm 0)
  have hE11 : @inner ℂ H_E _ (E_copy 1) (E_copy 1) = 1 :=
    inner_self_eq_one_of_norm_eq_one (hE_norm 1)
  have hE10 : @inner ℂ H_E _ (E_copy 1) (E_copy 0) = 0 := by
    rw [← inner_conj_symm]; simp [hE_ortho]
  -- Step 1: Rewrite U's action using linearity + broadcast hypothesis
  have hU_linear : U ((α • s 0 + β • s 1) ⊗ₜ[ℂ] E₀) =
      α • (s 0 ⊗ₜ[ℂ] E_copy 0) + β • (s 1 ⊗ₜ[ℂ] E_copy 1) := by
    have h1 : (α • s 0 + β • s 1) ⊗ₜ[ℂ] E₀ =
        α • (s 0 ⊗ₜ[ℂ] E₀) + β • (s 1 ⊗ₜ[ℂ] E₀) := by
      rw [TensorProduct.add_tmul, TensorProduct.smul_tmul', TensorProduct.smul_tmul']
    rw [h1, map_add, map_smul, map_smul, hbroadcast 0, hbroadcast 1]
  -- Step 2: Equate the two expressions
  rw [hU_linear] at hf
  -- Step 3: Take inner product with (s 0 ⊗ₜ E_copy 0) on both sides
  -- Compute: ⟨s0⊗E0', α•(s0⊗E0') + β•(s1⊗E1')⟩ = α
  have hlhs0 : @inner ℂ _ _ (s 0 ⊗ₜ[ℂ] E_copy 0)
      (α • (s 0 ⊗ₜ[ℂ] E_copy 0) + β • (s 1 ⊗ₜ[ℂ] E_copy 1)) = α := by
    -- `α • (s 0 ⊗ₜ E_copy 0)` reduces to `(α • s 0) ⊗ₜ E_copy 0` via smul_tmul'.
    -- First unfold the smul, then use inner_tmul.
    simp only [TensorProduct.smul_tmul']
    rw [inner_add_right, TensorProduct.inner_tmul, TensorProduct.inner_tmul,
      inner_smul_right, inner_smul_right, hs00, hs01, hE00, hE_ortho]
    ring
  -- Compute: ⟨s0⊗E0', (α•s0+β•s1)⊗f⟩ = α * ⟨E0',f⟩
  have hrhs0 : @inner ℂ _ _ (s 0 ⊗ₜ[ℂ] E_copy 0) ((α • s 0 + β • s 1) ⊗ₜ[ℂ] f)
      = α * @inner ℂ H_E _ (E_copy 0) f := by
    rw [TensorProduct.inner_tmul, inner_add_right, inner_smul_right, inner_smul_right,
      hs00, hs01, mul_one, mul_zero, add_zero]
  have hinner0 : α = α * @inner ℂ H_E _ (E_copy 0) f := by
    have := congrArg (@inner ℂ _ _ (s 0 ⊗ₜ[ℂ] E_copy 0)) hf
    rw [hlhs0, hrhs0] at this; exact this
  -- Step 4: Similarly with (s 1 ⊗ₜ E_copy 1)
  have hlhs1 : @inner ℂ _ _ (s 1 ⊗ₜ[ℂ] E_copy 1)
      (α • (s 0 ⊗ₜ[ℂ] E_copy 0) + β • (s 1 ⊗ₜ[ℂ] E_copy 1)) = β := by
    simp only [TensorProduct.smul_tmul']
    rw [inner_add_right, TensorProduct.inner_tmul, TensorProduct.inner_tmul,
      inner_smul_right, inner_smul_right, hs10, hs11, hE10, hE11]
    ring
  have hrhs1 : @inner ℂ _ _ (s 1 ⊗ₜ[ℂ] E_copy 1) ((α • s 0 + β • s 1) ⊗ₜ[ℂ] f)
      = β * @inner ℂ H_E _ (E_copy 1) f := by
    rw [TensorProduct.inner_tmul, inner_add_right, inner_smul_right, inner_smul_right,
      hs10, hs11, mul_zero, zero_add, mul_one]
  have hinner1 : β = β * @inner ℂ H_E _ (E_copy 1) f := by
    have := congrArg (@inner ℂ _ _ (s 1 ⊗ₜ[ℂ] E_copy 1)) hf
    rw [hlhs1, hrhs1] at this; exact this
  -- Step 5: From α = α · ⟨E0',f⟩ and α ≠ 0, get ⟨E0',f⟩ = 1
  have hif0 : @inner ℂ H_E _ (E_copy 0) f = 1 := by
    -- hinner0 : α = α * inner(E_copy 0, f), so α * inner = α * 1
    have h : α * @inner ℂ H_E _ (E_copy 0) f = α * 1 := by rw [mul_one]; exact hinner0.symm
    exact mul_left_cancel₀ hα h
  have hif1 : @inner ℂ H_E _ (E_copy 1) f = 1 := by
    have h : β * @inner ℂ H_E _ (E_copy 1) f = β * 1 := by rw [mul_one]; exact hinner1.symm
    exact mul_left_cancel₀ hβ h
  -- Step 6: Get ‖f‖ = 1 via Cauchy-Schwarz + inner product = 1
  -- |⟨E0',f⟩| ≤ ‖E0'‖·‖f‖. We have ⟨E0',f⟩ = 1 and ‖E0'‖ = 1, so ‖f‖ ≥ 1.
  -- Similarly ‖f‖ ≤ ‖E0'‖⁻¹ · |⟨E0',f⟩| by a different route.
  -- Simpler: use abs_inner_le_norm to get 1 ≤ ‖E0'‖ * ‖f‖ = ‖f‖
  -- Then use norm preservation by U to get ‖f‖ = 1.
  have hfnorm : ‖f‖ = 1 := by
    -- f ≠ 0 because inner(E_copy 0, f) = 1 ≠ 0
    have hf_ne : f ≠ 0 := by
      intro hf0; rw [hf0] at hif0; simp at hif0
    -- From the equation hf, norms of both sides match
    have h_norm_eq := congrArg (‖·‖) hf
    simp only [TensorProduct.norm_tmul] at h_norm_eq
    -- h_norm_eq now relates the two norms. We know α•s0+β•s1 ≠ 0 since hα
    -- Let's just check ‖sum on LHS‖ = ‖product on RHS‖
    -- Actually, use U preserving norms more directly
    have hU_eq := U.norm_map ((α • s 0 + β • s 1) ⊗ₜ[ℂ] E₀)
    rw [hU_linear] at hU_eq
    -- hU_eq : ‖α • (s 0 ⊗ₜ E_copy 0) + β • (s 1 ⊗ₜ E_copy 1)‖ =
    --         ‖(α • s 0 + β • s 1) ⊗ₜ E₀‖
    -- From hf: LHS = ‖(α • s 0 + β • s 1) ⊗ₜ f‖ (since the terms are equal)
    rw [h_norm_eq] at hU_eq
    -- hU_eq : ‖α•s0+β•s1‖ * ‖f‖ = ‖(α•s0+β•s1) ⊗ₜ E₀‖
    rw [TensorProduct.norm_tmul, hE₀, mul_one] at hU_eq
    -- hU_eq : ‖α•s0+β•s1‖ * ‖f‖ = ‖α•s0+β•s1‖
    -- ‖α•s0+β•s1‖ ≠ 0 because α ≠ 0 and pointer states are orthonormal
    have hψ_ne : ‖α • s 0 + β • s 1‖ ≠ 0 := by
      rw [norm_ne_zero_iff]; intro h0
      -- Taking inner product of 0 = α•s0 + β•s1 with s 0:
      have : @inner ℂ H_S _ (s 0) (α • s 0 + β • s 1) = 0 := by rw [h0]; simp
      rw [inner_add_right, inner_smul_right, inner_smul_right, hs00, hs01] at this
      simp at this; exact hα this
    have : ‖f‖ * ‖α • s 0 + β • s 1‖ = 1 * ‖α • s 0 + β • s 1‖ := by
      rw [mul_comm ‖f‖, hU_eq, one_mul]
    exact mul_right_cancel₀ hψ_ne this
  -- Step 7: inner(E0',f) = 1 with ‖E0'‖ = ‖f‖ = 1 implies E0' = f
  have hE0f : E_copy 0 = f :=
    (inner_eq_one_iff_of_norm_eq_one (hE_norm 0) hfnorm).mp hif0
  have hE1f : E_copy 1 = f :=
    (inner_eq_one_iff_of_norm_eq_one (hE_norm 1) hfnorm).mp hif1
  -- Step 8: E_copy 0 = E_copy 1, contradicting ⟨E0',E1'⟩ = 0 with ‖E0'‖ = 1
  have : E_copy 0 = E_copy 1 := hE0f.trans hE1f.symm
  rw [this, inner_self_eq_one_of_norm_eq_one (hE_norm 1)] at hE_ortho
  exact one_ne_zero hE_ortho

/-! ## Part IV: Predictability Sieve

The predictability sieve identifies pointer states as those that
MINIMIZE entropy production under decoherence. This generalizes
the commutation criterion to non-ideal interactions. -/

/-- The predictability sieve entropy functional.

For a system initially in pure state |ψ⟩ ⊗ |E₀⟩, after time evolution
by U(t), the reduced system entropy is:

  S_pred(ψ) = S(Tr_E(U(t) |ψ⟩⟨ψ| ⊗ |E₀⟩⟨E₀| U(t)†))

Pointer states minimize S_pred.

Reference: Zurek (1993), Phys. Rev. D 47; Zurek (2003), §II.C. -/
noncomputable def predictabilitySieveEntropy
    (U : (H_S ⊗[ℂ] H_E) ≃ₗᵢ[ℂ] (H_S ⊗[ℂ] H_E))
    (E₀ : H_E) (hE₀ : ‖E₀‖ = 1)
    (ψ : H_S) (hψ : ‖ψ‖ = 1) : ℝ :=
  sorry
  -- SORRY STATUS: predictability sieve entropy
  -- DIFFICULTY: Hard
  -- STRATEGY: Construct ρ₀ = |ψ⟩⟨ψ| ⊗ |E₀⟩⟨E₀| as a DensityOperator on H_S ⊗ H_E,
  --   evolve to U ρ₀ U†, take partial trace, compute von Neumann entropy.
  -- REFERENCE: Zurek (2003), §II.C, Eq. (2.26)

/-- Pointer states minimize the predictability sieve entropy:
if |sᵢ⟩ is a pointer state (commutes with the interaction), then
S_pred(sᵢ) = 0 (no entropy production = no decoherence). -/
theorem pointer_states_minimize_entropy {d : ℕ}
    (model : PureDecoherenceModel d H_S H_E)
    (U : (H_S ⊗[ℂ] H_E) ≃ₗᵢ[ℂ] (H_S ⊗[ℂ] H_E))
    (hU : ∀ i : Fin d, U (model.pointer_states i ⊗ₜ[ℂ] model.env_init) =
      model.pointer_states i ⊗ₜ[ℂ] model.env_evolved 1 i)
    (i : Fin d) :
    predictabilitySieveEntropy U model.env_init model.henv_norm
      (model.pointer_states i)
      (by rw [Orthonormal.norm_eq_one model.hortho]) = 0 := by
  sorry
  -- SORRY STATUS: pointer states have zero entropy production
  -- DIFFICULTY: Medium
  -- STRATEGY: If |sᵢ⟩ is a pointer state, then U(|sᵢ⟩⊗|E₀⟩) = |sᵢ⟩⊗|Eᵢ⟩.
  --   The global state remains a product, so Tr_E(U ρ U†) = |sᵢ⟩⟨sᵢ|,
  --   which is pure, so S = 0.
  -- REFERENCE: Zurek (2003), §II.C

-- Type-check verification
#check @PointerObservable
#check @PureDecoherenceModel
#check @PureDecoherenceModel.HasDecoherence
#check @einselection
#check @no_broadcast_superposition
#check @predictabilitySieveEntropy

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.einselection
assert_no_sorry QuantumDarwinism.no_broadcast_superposition
end PhysProof
-- ============================================================
