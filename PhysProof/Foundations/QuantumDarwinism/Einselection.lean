/- @dashboard
id: qd_einselection
label: Einselection
phase: 9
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

/- NARRATIVE
This file formalizes environment-induced superselection (einselection), the mechanism by which
interaction with the environment selects a unique preferred basis of "pointer states" that
alone survive decoherence, explaining why we observe definite measurement outcomes rather than
quantum superpositions. The core structure PointerObservable encodes the commutation criterion
[Pi tensor 1_E, H_int] = 0 identifying the system observable whose eigenstates are stable
under the system-environment interaction. The PureDecoherenceModel captures the idealized
dynamics where pointer states are exactly preserved while the corresponding environment states
orthogonalize, destroying interference between pointer-state branches. The no_broadcast_superposition
theorem formalizes Wootters-Zurek no-cloning for this context: superpositions of pointer states
become entangled with the environment rather than being copied, which is why only pointer states
can be redundantly encoded. The predictability sieve generalizes the pointer basis by minimizing
entropy production rate, identifying the most predictable states as those most robust under
decoherence. Einselection is prerequisite to quantum Darwinism proper: it selects WHAT gets
redundantly encoded in the environment (Redundancy.lean) and ultimately observed as objective
classical reality (SpectrumBroadcast.lean).
-/

/- PLAIN
Imagine pressing writing onto a stack of carbon-paper copies: a plain letter like 'A' or 'B' prints cleanly onto every sheet, but a smudged blend of 'A-and-B' can't be copied at all — pressing it just smears ink across the sheets so no single sheet holds the blend. This file proves the surrounding world acts like that carbon paper: only certain **pointer states** get faithfully imprinted onto the environment, copy after copy, so they look definite and classical, while genuine superpositions smear into the environment and wash out — which is why a measurement lands on one outcome instead of a blur.
confidence: 70
breaks: Carbon copies are independent classical imprints, whereas the real 'smear' is quantum entanglement killing the off-diagonal coherences; the drawing also omits the predictability-sieve entropy = 0 quantification on pointer states.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="26" y="20" width="30" height="38" rx="2" stroke="var(--text2)"/>
  <rect x="20" y="26" width="30" height="38" rx="2" stroke="var(--text2)"/>
  <rect x="14" y="32" width="30" height="38" rx="2" stroke="var(--text2)"/>
  <circle cx="41" cy="39" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="35" cy="45" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="29" cy="51" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 18 61 q 3 -4 6 0 q 3 4 6 0 q 3 -4 6 0" stroke="var(--amber)" stroke-width="1.2"/>
  <line x1="41" y1="8" x2="41" y2="17" stroke="var(--text2)"/>
  <polyline points="37,13 41,17 45,13" stroke="var(--text2)"/>
</svg>
-/

import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
PAPER: Zurek 1981
  url: https://doi.org/10.1103/PhysRevD.24.1516
  doi: 10.1007/978-1-4684-3941-0_19
  arxiv: quant-ph/0204121v1
  abstract: In a close form without referring the time-dependent Hamiltonian to the total system, a consistent approach for quantum measurement is proposed based on Zurek's triple model of quantum decoherence [W.Zurek, Phys. Rev. D 24, 1516 (1981)]. An exactl...
  cited_by: 4
  open_access: https://doi.org/10.1103/PhysRevA.66.042104
  "Pointer basis of quantum apparatus: Into what mixture does the wave packet collapse? Phys. Rev. D 24: 1516-1525. First introduction of environment-induced superselection (einselection) and the pointer basis."

PAPER: Zurek 2003
  url: https://doi.org/10.1103/RevModPhys.75.715
  doi: 10.1103/physics.2.54
  arxiv: quant-ph/0312058v3
  abstract: Recently, W. H. Zurek presented a novel derivation of the Born rule based on a mechanism termed environment-assisted invariance, or "envariance" [W. H. Zurek, Phys. Rev. Lett. 90(2), 120404 (2003)]. We review this approach and identify fundamental...
  open_access: https://doi.org/10.1007/s10701-004-1941-6
  "Decoherence, einselection, and the quantum origins of the classical. Rev. Mod. Phys. 75: 715-775. Comprehensive review: predictability sieve (§II.C), pointer states (§II.B), decoherence timescales (§III.D)."

PAPER: Zurek 2009
  url: https://doi.org/10.1038/nphys1202
  doi: 10.1103/physics.2.54
  arxiv: 1001.2563v1
  abstract: Quantum Darwinism describes the proliferation, in the environment, of multiple records of selected states of a quantum system. It explains how the fragility of a state of a single quantum system can lead to the classical robustness of states of th...
  cited_by: 589
  open_access: https://arxiv.org/pdf/1001.2563v1
  "Quantum Darwinism. Nature Physics 5: 181-188. Extends einselection to explain objectivity via redundant environmental encoding."

PAPER: Wootters & Zurek 1982
  url: https://doi.org/10.1038/299802a0
  doi: 10.1016/s0375-9601(02)00733-8
  cited_by: 2
  "A Single Quantum Cannot Be Cloned. Nature 299: 802-803. The no-cloning theorem: superpositions cannot be broadcast, only pointer states can."

PAPER: Zurek (2003), §III.A, Eq. (3.5)
  url: https://doi.org/10.1002/chin.198819046
  doi: 10.1002/chin.198819046

PAPER: Wootters & Zurek (1982); Zurek (2009), §2
  url: https://doi.org/10.1016/s0375-9601(02)00733-8
  doi: 10.1016/s0375-9601(02)00733-8
  cited_by: 2

PAPER: Zurek (2003), §II.C, Eq. (2.26)
  url: https://doi.org/10.1103/physrevd.26.1862
  doi: 10.1103/physrevd.26.1862
  cited_by: 1068

PAPER: Zurek (2003), §II.C
  url: https://doi.org/10.1103/physics.2.54
  doi: 10.1103/physics.2.54
  abstract: The Kibble-Zurek mechanism (KZM) predicts that the average number of topological defects generated upon crossing a continuous or quantum phase transition obeys a universal scaling law with the quench time. Fluctuations in the defect number near eq...
  cited_by: 14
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

/-- **Inhabitation guard (session 905).** A one-branch pure decoherence model:
    `d = 1`, the single pointer state is a given unit vector `s`, the
    environment sits in a given unit vector `e` and is frozen there at every
    time step, and the lone amplitude is `1`. Every field is discharged from
    `‖s‖ = 1` and `‖e‖ = 1` alone. The tree held no `⟨…⟩`/`.mk` term of this
    structure anywhere before this — the four theorems quantifying over it
    (`einselection`, `pointer_states_minimize_entropy`,
    `quantum_darwinism_implies_born_rule`, and the `QuantumToClassicalChain`
    field) had no exhibited instance.

    **Honestly degenerate.** With one branch there is no pair `i ≠ j`, so
    `HasDecoherence` holds vacuously and nothing is decohered; the environment
    never evolves and records nothing. This witnesses inhabitation, not
    einselection. Note also the boundary the fields impose: `d = 0` is EMPTY
    (`hnorm` forces `∑ i : Fin 0, … = 1`), which is physically right — a
    superposition over no branches cannot be normalized — and the Envariance
    consumer already assumes `0 < d`. Named `def` rather than `example` so the
    witness census sees a producer. -/
def trivialPureDecoherenceModel (s : H_S) (hs : ‖s‖ = 1) (e : H_E) (he : ‖e‖ = 1) :
    PureDecoherenceModel 1 H_S H_E where
  pointer_states := fun _ => s
  hortho := ⟨fun _ => hs, Subsingleton.pairwise⟩
  env_init := e
  henv_norm := he
  amplitudes := fun _ => 1
  hnorm := by simp
  env_evolved := fun _ _ => e
  henv_evolved_norm := fun _ _ => he

theorem pureDecoherenceModel_nonempty : Nonempty (PureDecoherenceModel 1 ℂ ℂ) :=
  ⟨trivialPureDecoherenceModel (1 : ℂ) norm_one (1 : ℂ) norm_one⟩

assert_no_sorry pureDecoherenceModel_nonempty
assert_pure_kernel pureDecoherenceModel_nonempty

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

/-! ## Part IV: Partial Trace Over Environment

The partial trace Tr_E maps operators on H_S ⊗ H_E to operators on H_S.
For a linear map T on the tensor product, the partial trace is defined by:

  ⟨φ, Tr_E(T) ψ⟩ = Σⱼ ⟨φ ⊗ eⱼ, T(ψ ⊗ eⱼ)⟩

where {eⱼ} is any orthonormal basis of H_E.

Reference: Nielsen & Chuang (2000), §2.4.3. -/

/-- Partial trace over the environment: Tr_E(T) maps H_S operators.

⟨φ, Tr_E(T) ψ⟩_S = Σⱼ ⟨φ ⊗ eⱼ, T(ψ ⊗ eⱼ)⟩_{S⊗E}

The result is independent of the choice of orthonormal basis (by
invariance of trace under basis change), but we fix one for definiteness.

Reference: Nielsen & Chuang (2000), Definition 2.49. -/
noncomputable def partialTraceE
    (T : (H_S ⊗[ℂ] H_E) →ₗ[ℂ] (H_S ⊗[ℂ] H_E)) : H_S →ₗ[ℂ] H_S :=
  let bE := stdOrthonormalBasis ℂ H_E
  let bS := stdOrthonormalBasis ℂ H_S
  -- Define via matrix elements in the system basis:
  -- (Tr_E T)_{ab} = Σⱼ ⟨sₐ ⊗ eⱼ, T(s_b ⊗ eⱼ)⟩
  ∑ j : Fin (Module.finrank ℂ H_E), {
    toFun := fun ψ => ∑ a : Fin (Module.finrank ℂ H_S),
      @inner ℂ (H_S ⊗[ℂ] H_E) _
        (bS a ⊗ₜ[ℂ] bE j)
        (T (ψ ⊗ₜ[ℂ] bE j)) • bS a
    map_add' := by
      intro x y
      simp only [TensorProduct.add_tmul, map_add, inner_add_right, add_smul]
      rw [← Finset.sum_add_distrib]
    map_smul' := by
      intro c x
      simp only [RingHom.id_apply]
      have hrew : ∀ a, @inner ℂ (H_S ⊗[ℂ] H_E) _
          (bS a ⊗ₜ[ℂ] bE j)
          (T ((c • x) ⊗ₜ[ℂ] bE j)) • bS a =
        c • (@inner ℂ (H_S ⊗[ℂ] H_E) _
          (bS a ⊗ₜ[ℂ] bE j)
          (T (x ⊗ₜ[ℂ] bE j)) • bS a) := by
        intro a
        have h1 : (c • x) ⊗ₜ[ℂ] bE j = c • (x ⊗ₜ[ℂ] bE j) :=
          TensorProduct.smul_tmul' c x (bE j)
        rw [h1, map_smul, inner_smul_right, smul_smul]
      simp_rw [hrew, ← Finset.smul_sum]
  }

/-- The "environment slice" of a bipartite state: for each environment
basis vector eⱼ, the slice Φⱼ ∈ H_S contains the system-side components.

Φⱼ is defined by the property: ⟨s_a, Φⱼ⟩ = ⟨s_a ⊗ eⱼ, Φ⟩ for all s_a.

Physically, Φⱼ is the unnormalized system state conditioned on measuring
the environment in state eⱼ.

For a product state Φ = ψ ⊗ χ, we get Φⱼ = ⟨eⱼ, χ⟩ · ψ. -/
noncomputable def envSlice
    (Φ : H_S ⊗[ℂ] H_E) (j : Fin (Module.finrank ℂ H_E)) : H_S :=
  let bS := stdOrthonormalBasis ℂ H_S
  let bE := stdOrthonormalBasis ℂ H_E
  ∑ a : Fin (Module.finrank ℂ H_S),
    @inner ℂ (H_S ⊗[ℂ] H_E) _ (bS a ⊗ₜ[ℂ] bE j) Φ • bS a

/-- The reduced density operator from partial trace of a pure state.

For a bipartite state Φ ∈ H_S ⊗ H_E, the reduced density operator is:

  ρ_S = Tr_E(|Φ⟩⟨Φ|) = Σⱼ |Φⱼ⟩⟨Φⱼ|

where Φⱼ = (id_S ⊗ ⟨eⱼ|) Φ is the environment slice. This decomposition
makes positivity and self-adjointness manifest:
- Each |Φⱼ⟩⟨Φⱼ| is positive semidefinite
- Each |Φⱼ⟩⟨Φⱼ| is self-adjoint
- Sum of positive self-adjoint operators is positive self-adjoint

Reference: Nielsen & Chuang (2000), §2.4.3. -/
noncomputable def reducedDensityOp
    (Φ : H_S ⊗[ℂ] H_E) : H_S →ₗ[ℂ] H_S :=
  ∑ j : Fin (Module.finrank ℂ H_E), {
    toFun := fun ψ => @inner ℂ H_S _ (envSlice Φ j) ψ • envSlice Φ j
    map_add' := by intro x y; simp [inner_add_right, add_smul]
    map_smul' := by intro c x; simp [inner_smul_right, smul_smul]
  }

/-! ## Part V: Properties of Reduced Density Operator -/

/-- The reduced density operator from partial trace of a pure state
is symmetric (self-adjoint).

This is manifest from the decomposition ρ_S = Σⱼ |Φⱼ⟩⟨Φⱼ|: each
rank-1 operator |Φⱼ⟩⟨Φⱼ| is self-adjoint, and the sum of self-adjoint
operators is self-adjoint.

⟨x, |Φⱼ⟩⟨Φⱼ|y⟩ = ⟨Φⱼ, y⟩ · ⟨x, Φⱼ⟩
                  = conj(⟨y, Φⱼ⟩) · ⟨x, Φⱼ⟩ = ⟨|Φⱼ⟩⟨Φⱼ|x, y⟩ -/
theorem reducedDensityOp_isSymmetric
    (Φ : H_S ⊗[ℂ] H_E) :
    (reducedDensityOp Φ).IsSymmetric := by
  intro x y
  -- IsSymmetric wants: ⟨reducedDensityOp Φ x, y⟩ = ⟨x, reducedDensityOp Φ y⟩
  -- reducedDensityOp = Σⱼ |Φⱼ⟩⟨Φⱼ|
  show @inner ℂ H_S _ (reducedDensityOp Φ x) y =
       @inner ℂ H_S _ x (reducedDensityOp Φ y)
  unfold reducedDensityOp
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk]
  -- LHS: ⟨Σⱼ ⟨Φⱼ, x⟩ • Φⱼ, y⟩, RHS: ⟨x, Σⱼ ⟨Φⱼ, y⟩ • Φⱼ⟩
  rw [sum_inner, inner_sum]
  -- Now both are sums over j
  apply Finset.sum_congr rfl
  intro j _
  -- Goal: ⟨⟨Φⱼ, x⟩ • Φⱼ, y⟩ = ⟨x, ⟨Φⱼ, y⟩ • Φⱼ⟩
  rw [inner_smul_left, inner_smul_right]
  -- Goal: conj(⟨Φⱼ, x⟩) * ⟨Φⱼ, y⟩ = ⟨Φⱼ, y⟩ * ⟨x, Φⱼ⟩
  rw [inner_conj_symm, mul_comm]

/-! ## Part VI: Predictability Sieve

The predictability sieve identifies pointer states as those that
MINIMIZE entropy production under decoherence. This generalizes
the commutation criterion to non-ideal interactions. -/

/-- The predictability sieve entropy functional.

For a system initially in pure state |ψ⟩ ⊗ |E₀⟩, after time evolution
by U(t), the reduced system entropy is:

  S_pred(ψ) = S(Tr_E(U(t) |ψ⟩⟨ψ| ⊗ |E₀⟩⟨E₀| U(t)†))

Pointer states minimize S_pred.

The entropy is computed from the eigenvalues of the reduced density
operator Tr_E(|Φ⟩⟨Φ|), where Φ = U(ψ ⊗ E₀) is the evolved state.
This is a self-adjoint positive operator, so its eigenvalues are real
and non-negative. We use the symmetry proof `reducedDensityOp_isSymmetric`
to access the eigenvalue decomposition.

Reference: Zurek (1993), Phys. Rev. D 47; Zurek (2003), §II.C. -/
noncomputable def predictabilitySieveEntropy
    (U : (H_S ⊗[ℂ] H_E) ≃ₗᵢ[ℂ] (H_S ⊗[ℂ] H_E))
    (E₀ : H_E) (_hE₀ : ‖E₀‖ = 1)
    (ψ : H_S) (_hψ : ‖ψ‖ = 1) : ℝ :=
  -- The evolved state Φ = U(ψ ⊗ E₀)
  let Φ := U (ψ ⊗ₜ[ℂ] E₀)
  -- The reduced density operator ρ_S = Tr_E(|Φ⟩⟨Φ|)
  let ρ_S := reducedDensityOp Φ
  -- ρ_S is symmetric, so we can use eigenvalue decomposition
  let hρ_sym := reducedDensityOp_isSymmetric Φ
  let n := Module.finrank ℂ H_S
  let eigs := hρ_sym.eigenvalues (rfl : Module.finrank ℂ H_S = n)
  -- S(ρ_S) = -Σᵢ λᵢ ln λᵢ = Σᵢ negMulLog(λᵢ)
  ∑ i : Fin n, Real.negMulLog (eigs i)

/-- For a product state ψ ⊗ χ, the environment slice Φⱼ = ⟨eⱼ, χ⟩ · ψ. -/
theorem envSlice_tmul (ψ : H_S) (χ : H_E)
    (j : Fin (Module.finrank ℂ H_E)) :
    envSlice (ψ ⊗ₜ[ℂ] χ) j =
      @inner ℂ H_E _ ((stdOrthonormalBasis ℂ H_E) j) χ • ψ := by
  unfold envSlice
  simp only
  conv_lhs =>
    arg 2; ext a
    rw [TensorProduct.inner_tmul]
  -- Each term is ⟨s_a, ψ⟩ * ⟨e_j, χ⟩ • s_a
  -- Rewrite as ⟨e_j, χ⟩ * ⟨s_a, ψ⟩ • s_a = ⟨e_j, χ⟩ • (⟨s_a, ψ⟩ • s_a)
  set bS' := stdOrthonormalBasis ℂ H_S
  set bE' := stdOrthonormalBasis ℂ H_E
  conv_lhs =>
    arg 2; ext a
    rw [show @inner ℂ H_S _ (bS' a) ψ * @inner ℂ H_E _ (bE' j) χ =
        @inner ℂ H_E _ (bE' j) χ * @inner ℂ H_S _ (bS' a) ψ from mul_comm _ _,
      mul_smul]
  rw [← Finset.smul_sum]
  -- Σ_a ⟨s_a, ψ⟩ • s_a = ψ by basis reconstruction
  congr 1
  exact (stdOrthonormalBasis ℂ H_S).sum_repr' ψ

/-- For a product state ψ ⊗ χ with ‖χ‖ = 1, the reduced density operator
is the rank-1 projector |ψ⟩⟨ψ|:  ρ_S(φ) = ⟨ψ, φ⟩ · ψ. -/
theorem reducedDensityOp_tmul (ψ : H_S) (χ : H_E) (hχ : ‖χ‖ = 1) :
    ∀ φ : H_S, reducedDensityOp (ψ ⊗ₜ[ℂ] χ) φ = @inner ℂ H_S _ ψ φ • ψ := by
  intro φ
  unfold reducedDensityOp
  simp only [LinearMap.sum_apply, LinearMap.coe_mk, AddHom.coe_mk]
  -- After envSlice_tmul: Φⱼ = ⟨eⱼ, χ⟩ • ψ
  simp_rw [envSlice_tmul]
  -- Each term: ⟨⟨eⱼ,χ⟩ • ψ, φ⟩ • (⟨eⱼ,χ⟩ • ψ)
  simp only [inner_smul_left, smul_smul]
  -- = Σⱼ conj(⟨eⱼ,χ⟩) * ⟨ψ,φ⟩ * ⟨eⱼ,χ⟩ • ψ
  -- = ⟨ψ,φ⟩ • ψ · Σⱼ conj(⟨eⱼ,χ⟩) * ⟨eⱼ,χ⟩
  -- = ⟨ψ,φ⟩ • ψ · Σⱼ |⟨eⱼ,χ⟩|² = ⟨ψ,φ⟩ • ψ · ‖χ‖² = ⟨ψ,φ⟩ • ψ
  rw [← Finset.sum_smul]
  congr 1
  -- Goal: Σⱼ starRingEnd ℂ (⟨eⱼ,χ⟩) * ⟨ψ,φ⟩ * ⟨eⱼ,χ⟩ = ⟨ψ,φ⟩
  -- Factor out ⟨ψ,φ⟩:
  conv_lhs =>
    arg 2; ext j
    rw [show starRingEnd ℂ (@inner ℂ H_E _
      ((stdOrthonormalBasis ℂ H_E) j) χ) *
      @inner ℂ H_S _ ψ φ * @inner ℂ H_E _
      ((stdOrthonormalBasis ℂ H_E) j) χ =
      @inner ℂ H_S _ ψ φ * (starRingEnd ℂ (@inner ℂ H_E _
        ((stdOrthonormalBasis ℂ H_E) j) χ) * @inner ℂ H_E _
        ((stdOrthonormalBasis ℂ H_E) j) χ) from by ring]
  rw [← Finset.mul_sum]
  -- Σⱼ conj(⟨eⱼ,χ⟩) * ⟨eⱼ,χ⟩ = Σⱼ ‖⟨eⱼ,χ⟩‖² = ‖χ‖²
  have hparseval : ∑ j, starRingEnd ℂ (@inner ℂ H_E _
      ((stdOrthonormalBasis ℂ H_E) j) χ) * @inner ℂ H_E _
      ((stdOrthonormalBasis ℂ H_E) j) χ = 1 := by
    -- conj(⟨eⱼ,χ⟩) * ⟨eⱼ,χ⟩ = ⟨χ,eⱼ⟩ * ⟨eⱼ,χ⟩
    conv_lhs =>
      arg 2; ext j
      rw [inner_conj_symm]
    -- Σⱼ ⟨χ, eⱼ⟩ * ⟨eⱼ, χ⟩ = ⟨χ, χ⟩ by Parseval
    rw [(stdOrthonormalBasis ℂ H_E).sum_inner_mul_inner χ χ]
    rw [inner_self_eq_norm_sq_to_K, hχ]
    simp
  rw [hparseval, mul_one]

/-- The reduced density operator of a product state (with unit env) is idempotent. -/
theorem reducedDensityOp_tmul_idempotent
    (ψ : H_S) (hψ : ‖ψ‖ = 1) (χ : H_E) (hχ : ‖χ‖ = 1) :
    ∀ φ : H_S, (reducedDensityOp (ψ ⊗ₜ[ℂ] χ)).comp (reducedDensityOp (ψ ⊗ₜ[ℂ] χ)) φ =
      reducedDensityOp (ψ ⊗ₜ[ℂ] χ) φ := by
  intro φ
  simp only [LinearMap.comp_apply]
  rw [reducedDensityOp_tmul ψ χ hχ φ, reducedDensityOp_tmul ψ χ hχ]
  rw [inner_smul_right, inner_self_eq_norm_sq_to_K, hψ]
  simp

/-- **Pointer states minimize the predictability sieve entropy:**
if |sᵢ⟩ is a pointer state (commutes with the interaction), then
S_pred(sᵢ) = 0 (no entropy production = no decoherence).

**Proof:** The pointer state sᵢ evolves as U(sᵢ ⊗ E₀) = sᵢ ⊗ Eᵢ
(product state preserved). The reduced density operator of a product
state is the rank-1 projector |sᵢ⟩⟨sᵢ|, which is idempotent. An
idempotent self-adjoint operator has eigenvalues in {0, 1}, and
negMulLog vanishes on both, so the entropy sum is zero.

Reference: Zurek (2003), §II.C. -/
theorem pointer_states_minimize_entropy {d : ℕ}
    (model : PureDecoherenceModel d H_S H_E)
    (U : (H_S ⊗[ℂ] H_E) ≃ₗᵢ[ℂ] (H_S ⊗[ℂ] H_E))
    (hU : ∀ i : Fin d, U (model.pointer_states i ⊗ₜ[ℂ] model.env_init) =
      model.pointer_states i ⊗ₜ[ℂ] model.env_evolved 1 i)
    (i : Fin d) :
    predictabilitySieveEntropy U model.env_init model.henv_norm
      (model.pointer_states i)
      (by rw [Orthonormal.norm_eq_one model.hortho]) = 0 := by
  -- Unfold predictabilitySieveEntropy to the sum of negMulLog(eigenvalues)
  unfold predictabilitySieveEntropy
  simp only
  -- The evolved state Φ = U(sᵢ ⊗ E₀) = sᵢ ⊗ Eᵢ (by hU)
  set Φ := U (model.pointer_states i ⊗ₜ[ℂ] model.env_init)
  set ρ := reducedDensityOp Φ
  set hρ_sym := reducedDensityOp_isSymmetric Φ
  set n := Module.finrank ℂ H_S
  set eigs := hρ_sym.eigenvalues (rfl : Module.finrank ℂ H_S = n)
  set bv := hρ_sym.eigenvectorBasis (rfl : Module.finrank ℂ H_S = n)
  -- Show each eigenvalue is 0 or 1 (from idempotency)
  have heig_01 : ∀ k : Fin n, eigs k = 0 ∨ eigs k = 1 := by
    intro k
    -- ρ is idempotent on product states
    have hΦ_eq : Φ = model.pointer_states i ⊗ₜ[ℂ] model.env_evolved 1 i := by
      exact hU i
    -- ρ acts as |sᵢ⟩⟨sᵢ| on all vectors
    have hρ_act : ∀ φ : H_S, ρ φ = @inner ℂ H_S _
        (model.pointer_states i) φ • model.pointer_states i := by
      intro φ; change reducedDensityOp Φ φ = _
      rw [hΦ_eq]; exact reducedDensityOp_tmul _ _ (model.henv_evolved_norm 1 i) φ
    -- ρ² = ρ pointwise
    have hρ_idem : ∀ φ : H_S, ρ (ρ φ) = ρ φ := by
      intro φ
      rw [hρ_act (ρ φ), hρ_act φ, inner_smul_right,
        inner_self_eq_norm_sq_to_K, model.hortho.norm_eq_one i]
      simp
    -- The eigenvector bv k satisfies ρ(bv k) = eigs k • bv k
    have happ : ρ (bv k) = (eigs k : ℂ) • bv k :=
      hρ_sym.apply_eigenvectorBasis (rfl : Module.finrank ℂ H_S = n) k
    -- ρ(ρ(bv k)) = ρ(bv k)
    have hcomp := hρ_idem (bv k)
    -- ρ(eigs k • bv k) = eigs k • ρ(bv k) = eigs k • (eigs k • bv k)
    rw [happ] at hcomp
    change ρ ((eigs k : ℂ) • bv k) = _ at hcomp
    rw [map_smul, happ, smul_smul] at hcomp
    -- hcomp: (eigs k * eigs k) • bv k = eigs k • bv k
    -- Extract scalar equality from smul equality
    have hbv_ne : (bv : Fin n → H_S) k ≠ 0 :=
      (hρ_sym.hasEigenvector_eigenvectorBasis (rfl : Module.finrank ℂ H_S = n) k).2
    have hceq : (eigs k : ℂ) * (eigs k : ℂ) = (eigs k : ℂ) := by
      by_contra h
      have hsub : ((eigs k : ℂ) * (eigs k : ℂ) - (eigs k : ℂ)) • bv k = 0 := by
        rw [sub_smul, hcomp, sub_self]
      rw [smul_eq_zero] at hsub
      exact hsub.elim (fun hc => h (sub_eq_zero.mp hc)) hbv_ne
    -- Convert complex equality to real
    have hre : eigs k * eigs k = eigs k := by
      have : (↑(eigs k * eigs k) : ℂ) = ↑(eigs k) := by push_cast; exact hceq
      exact_mod_cast this
    -- x² = x ⟹ x = 0 ∨ x = 1
    have : eigs k * (eigs k - 1) = 0 := by nlinarith [hre]
    rcases mul_eq_zero.mp this with h0 | h1
    · left; exact h0
    · right; linarith
  -- Now show the sum of negMulLog is 0
  apply Finset.sum_eq_zero
  intro k _
  rcases heig_01 k with h | h <;> simp [h]

-- Type-check verification
#check @PointerObservable
#check @PureDecoherenceModel
#check @trivialPureDecoherenceModel
#check @pureDecoherenceModel_nonempty
#check @PureDecoherenceModel.HasDecoherence
#check @einselection
#check @no_broadcast_superposition
#check @partialTraceE
#check @envSlice
#check @reducedDensityOp
#check @reducedDensityOp_isSymmetric
#check @envSlice_tmul
#check @reducedDensityOp_tmul
#check @reducedDensityOp_tmul_idempotent
#check @predictabilitySieveEntropy
#check @pointer_states_minimize_entropy

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry QuantumDarwinism.einselection
assert_no_sorry QuantumDarwinism.no_broadcast_superposition
assert_no_sorry QuantumDarwinism.reducedDensityOp_isSymmetric
assert_no_sorry QuantumDarwinism.envSlice_tmul
assert_no_sorry QuantumDarwinism.reducedDensityOp_tmul
assert_no_sorry QuantumDarwinism.reducedDensityOp_tmul_idempotent
assert_no_sorry QuantumDarwinism.pointer_states_minimize_entropy
end PhysProof
-- ============================================================
