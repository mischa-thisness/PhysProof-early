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
  sorry
  -- SORRY STATUS: einselection theorem
  -- DIFFICULTY: Medium
  -- STRATEGY: The product c_i · c̄_j · ⟨E_j(t)|E_i(t)⟩ → c_i · c̄_j · 0 = 0
  --   since the inner product → 0 (decoherence) and the amplitudes are constant.
  --   Use Filter.Tendsto.const_mul.
  -- REFERENCE: Zurek (2003), §III.A, Eq. (3.5)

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
  sorry
  -- SORRY STATUS: no-broadcasting of superpositions
  -- DIFFICULTY: Medium
  -- STRATEGY: By linearity of U:
  --   U((α|s₀⟩ + β|s₁⟩) ⊗ |E₀⟩) = αU(|s₀⟩⊗|E₀⟩) + βU(|s₁⟩⊗|E₀⟩)
  --     = α|s₀⟩|E₀'⟩ + β|s₁⟩|E₁'⟩
  --   If this equals (α|s₀⟩ + β|s₁⟩) ⊗ |f⟩, then taking inner product with
  --   |s₀⟩: α|E₀'⟩ = α|f⟩ ⟹ |f⟩ = |E₀'⟩
  --   |s₁⟩: β|E₁'⟩ = β|f⟩ ⟹ |f⟩ = |E₁'⟩
  --   So |E₀'⟩ = |E₁'⟩, contradicting ⟨E₀'|E₁'⟩ = 0.
  -- REFERENCE: Wootters & Zurek (1982); Zurek (2009), §2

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
