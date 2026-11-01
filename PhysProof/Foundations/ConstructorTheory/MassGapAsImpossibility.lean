/- @dashboard
id: mass_gap_impossible
label: Mass Gap as Impossibility
phase: 9
difficulty: medium
blocks: digital_physics
blockedBy: constructor_task, constructor_info_medium, wightman
desc: The Yang-Mills mass gap restated as a constructor-theoretic impossibility — creating a sub-Δ particle from the vacuum is an impossible task
relevance: This restatement shifts the mass gap from "construct a dynamics with property X" to "prove task Y is impossible." This connects to Wheeler ("it from bit" = measurement is a task) and to the spectral gap undecidability (undecidable WHICH tasks are impossible).
diffRationale: Medium. The type signature is clean; the content is a definitional reformulation of HasMassGap using constructor-theory Task/IsPossible primitives.
ref: Deutsch (2013), Jaffe & Witten (2000)
url: https://en.wikipedia.org/wiki/Constructor_theory
links:
  - Constructor theory (Wikipedia) | https://en.wikipedia.org/wiki/Constructor_theory | wiki
  - Yang-Mills mass gap (Clay) | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Mass gap (Wikipedia) | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Mass Gap as Constructor-Theoretic Impossibility

> "The task of creating a particle with energy in (0, Δ) from the
>  vacuum is IMPOSSIBLE."
> — Mass gap restated in constructor theory

## The Insight

The standard formulation of the mass gap asks:
  "Does there exist a Wightman theory with a spectral gap Δ > 0?"

Constructor theory reformulates this as:
  "Is the task of exciting the vacuum to energy < Δ impossible?"

This is not just a cosmetic change. It shifts the burden of proof:
- **Standard:** CONSTRUCT a theory and PROVE it has a gap
- **Constructor:** PROVE that a certain TASK is impossible

The impossibility formulation connects to:
1. **No-go theorems** in physics (no-cloning, no-signaling, no-perpetual-motion)
2. **Undecidability** (Cubitt et al.): it's undecidable WHICH tasks are impossible
3. **"It from Bit"**: the mass gap IS the answer to a yes/no question about
   task possibility

## Main definitions

* `vacuumExcitationTask` — the task: vacuum → particle with energy in (0, Δ)
* `mass_gap_as_impossible_task` — empty low-energy attribute → task is impossible
  (over the unconstrained `EnergyState`, the emptiness hypothesis is satisfiable
  only for Δ ≤ 0 — the contentful version is the physical bridge below)
* `PhysicalEnergyState` — energy state constrained by allowed energies (spectrum)
* `physicalVacuumExcitationTask` — vacuum excitation on spectrally-constrained states
* `spectralEnergies` — ad-hoc complement of the gap: {e | ¬(0 < e ∧ e < Δ)}
  (defined from Δ alone; carries the definitional instantiation only)
* `spectralSupport` — allowed energies read off the spectral measure itself
* `hasMassGap_implies_vacuumExcitation_impossible` — the bridge theorem, run over
  `spectralSupport` so the `HasMassGap` hypothesis is load-bearing

## References

- Deutsch, D. (2013). "Constructor Theory." Synthese 190(18): 4331-4359.
- Jaffe, A. & Witten, E. (2000). "Quantum Yang-Mills Theory."
  Clay Mathematics Institute Millennium Problem Description.
-/

/- PLAIN
Imagine a vending machine that physically *cannot* dispense any item priced between zero and one dollar — not because it's out of stock, but because the coin mechanism forbids those amounts entirely. Read the picture as the universe's energy line: the vacuum sits at zero (an allowed slot, green), real particles sit at the gap energy and above (allowed, green), and just above the vacuum there is a **forbidden band** with no slot at all (the crossed-out zone). This file restates a famous unsolved physics problem as exactly that kind of **impossibility** — the task of exciting the vacuum into the band is forbidden. And the proof carefully separates a machine rigged to refuse those prices *by design* from one that genuinely refuses them because of how its real internal mechanism is wired.
confidence: 76
breaks: The crossed-out band reads as one flat prohibition and cannot show the honest split between a gap forbidden by definition (spectralEnergies, a tautology) versus one forbidden as a derived theorem from the Hamiltonian's spectral measure (spectralSupport), nor the separately-assumed vacuum occupancy.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="58" x2="72" y2="58" stroke="var(--text2)"/>
  <polyline points="66,54 72,58 66,62" stroke="var(--text2)"/>
  <circle cx="13" cy="58" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M15 59 L15 63 L39 63 L39 59" stroke="var(--amber)"/>
  <circle cx="27" cy="44" r="9" stroke="var(--amber)"/>
  <line x1="20.6" y1="50.4" x2="33.4" y2="37.6" stroke="var(--amber)"/>
  <line x1="41" y1="51" x2="41" y2="65" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="50" cy="58" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="61" cy="58" r="3" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

import PhysProof.Foundations.ConstructorTheory.Task
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral

/- REFERENCES
PAPER: Deutsch 2013
  url: https://doi.org/10.1007/s11229-013-0279-z
  "Constructor Theory. Synthese 190(18): 4331-4359. Section 4: possible vs impossible tasks as the fundamental dichotomy of physical law."

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.1142/9789814350198_0018
  "Quantum Yang-Mills Theory. Clay Mathematics Institute Millennium Problem description. The mass gap restated here as an impossible task: creating a sub-Delta particle from the vacuum is forbidden by the laws of physics."

PAPER: Cubitt, Perez-Garcia & Wolf 2015
  url: https://doi.org/10.1038/nature16059
  doi: 10.1038/nature16059
  cited_by: 191
  "Undecidability of the Spectral Gap. Nature 528: 207-211. Proves it is undecidable WHICH vacuum excitation tasks are impossible for general lattice Hamiltonians."
-/

/- NARRATIVE
This file reformulates the Yang-Mills mass gap -- one of the seven Millennium Prize
Problems -- not as a property to be constructed, but as a physical impossibility to be
proved: the task of exciting the vacuum to any energy below the gap is forbidden by the
laws of physics. Following Deutsch's constructor theory (2013), which recasts physical
laws as statements about which transformations are possible and which are impossible, the
formalization defines a vacuum excitation task whose input attribute is the set of
zero-energy states and whose output attribute is the interval (0, Delta). Over the
unconstrained EnergyState type that abstract task is a warm-up only: any real number
counts as an energy there, so the low-energy attribute is nonempty for every Delta > 0
and the emptiness hypothesis of mass_gap_as_impossible_task is satisfiable only for
Delta <= 0. The physical content lives in PhysicalEnergyState, a structure carrying a
proof that its energy belongs to a set of allowed energies, and in spectralSupport, the
set of energies every neighbourhood of which carries nonzero spectral projection -- a
set read off the spectral measure itself, not defined from Delta. The bridge theorem
hasMassGap_implies_vacuumExcitation_impossible connects the spectral-measure formulation
of HasMassGap (from the project's PVM integration pipeline) to the constructor-theoretic
framework with the gap hypothesis load-bearing: HasMassGap forces the spectral support
to exclude (0, Delta) (spectralSupport_no_gap), and -- given that the vacuum energy 0
lies in the support, an occupancy hypothesis HasMassGap itself does not supply -- any
constructor attempting to excite the vacuum produces a state whose own h_allowed
certificate contradicts the gap. This reformulation also contextualizes the remarkable
result of Cubitt, Perez-Garcia, and Wolf (2015), who showed that determining whether
such excitation tasks are impossible is undecidable for general lattice Hamiltonians --
a fundamental limit on what formal methods can certify. All theorems in the file are
proved with zero open sorries; the abstract Theorem 9 is the definitional direction only
(no equivalence is claimed), and the bridge is protected by an assert_no_sorry
regression guard.
-/

set_option autoImplicit false

namespace PhysProof

namespace ConstructorTheory

/-! ## Part I: The Vacuum Excitation Task

In QFT, the vacuum |Ω⟩ is the lowest-energy state. A mass gap Δ > 0
means there are no states with energy between 0 and Δ. Equivalently:
the task of "exciting the vacuum to an intermediate energy" is impossible. -/

/-- The state space for the mass gap task.

We model the relevant states abstractly: each state has an energy level.
The vacuum has energy 0; particles have energy > 0. -/
structure EnergyState where
  energy : ℝ

/-- The vacuum attribute: the set of states with energy = 0. -/
def vacuumAttribute : Attribute EnergyState :=
  { s : EnergyState | s.energy = 0 }

/-- The "low-energy excited" attribute: states with energy in (0, Δ).

These are the states that SHOULD NOT EXIST if there is a mass gap Δ. -/
def lowEnergyAttribute (Δ : ℝ) : Attribute EnergyState :=
  { s : EnergyState | 0 < s.energy ∧ s.energy < Δ }

/-- The vacuum excitation task: transform the vacuum into a state
with energy in (0, Δ).

If the mass gap is Δ, this task is IMPOSSIBLE: there are no states
in the output attribute. -/
def vacuumExcitationTask (Δ : ℝ) : Task EnergyState where
  input := vacuumAttribute
  output := lowEnergyAttribute Δ

/-- **Theorem 9: Empty low-energy attribute makes vacuum excitation impossible.**

If the low-energy attribute `lowEnergyAttribute Δ` is empty, the task of
exciting the vacuum to energy in (0, Δ) is impossible: no constructor can map
the vacuum (which IS in the input attribute) into an empty output attribute.
This is the definitional direction only — no equivalence is claimed by the type.

**Honesty note (audit s646).** Over the unconstrained `EnergyState` — where any
real number counts as an energy — `lowEnergyAttribute Δ` is nonempty for every
Δ > 0 (witness: the state `⟨Δ/2⟩`). So the emptiness hypothesis is satisfiable
only for Δ ≤ 0, and this abstract theorem carries no mass-gap physics by itself.
A previous version also took an unused hypothesis `0 < Δ`, which made the
hypothesis pair jointly uninstantiable (vacuous); that binder is now dropped.
The physically contentful statement lives below: the `PhysicalEnergyState`
bridge (`physicalExcitation_impossible`,
`hasMassGap_implies_vacuumExcitation_impossible`), where allowed energies are
constrained by the spectrum and the emptiness of the gap region is derived from
`HasMassGap` rather than assumed over an unconstrained state space.

**Physics significance** (of the reformulation; carried by the physical bridge):

1. **Constructor theory**: The mass gap is a fundamental impossibility
   of the same kind as no-cloning or no-perpetual-motion. It's not
   just that we haven't found a way — the laws of physics FORBID it.

2. **"It from Bit"**: The BF gap detector answers the yes/no question
   "is the excitation task possible?" This is Wheeler's "apparatus-elicited
   answer to a yes-or-no question" in its purest form.

3. **Undecidability**: Cubitt-Perez-Garcia-Wolf showed that determining
   whether this task is impossible (for general lattice Hamiltonians) is
   undecidable. So the question "which tasks are impossible?" is itself
   not always answerable — the deepest limit of "It from Bit."

Reference: Deutsch (2013), Section 4; Jaffe & Witten (2000). -/
theorem mass_gap_as_impossible_task (Δ : ℝ) :
    -- If the low-energy attribute is empty (mass gap exists)...
    (lowEnergyAttribute Δ = ∅) →
    -- ...then the vacuum excitation task is impossible
    (vacuumExcitationTask Δ).IsImpossible := by
  intro hempty
  -- If the output attribute is empty, no constructor can map into it
  intro ⟨⟨_transform, maps_correctly, _⟩, _⟩
  -- The vacuum state (energy = 0) is in the input
  have hvac : (⟨0⟩ : EnergyState) ∈ vacuumAttribute := by
    simp [vacuumAttribute, Set.mem_setOf_eq]
  -- The constructor must map it to the output, but the output is empty
  have hout := maps_correctly ⟨0⟩ hvac
  simp [vacuumExcitationTask, hempty] at hout

/-- If the low-energy attribute `lowEnergyAttribute Δ` is empty, every state of
nonnegative energy has energy `0` or energy `≥ Δ`.

This is not a converse of `mass_gap_as_impossible_task`: its hypothesis is the
emptiness of the attribute, not the impossibility of the task, and no
`IsImpossible` appears in its type (META/audit-2026-09-03, U26__audit-14).

**Honesty note.** Over the unconstrained `EnergyState` the hypothesis
`lowEnergyAttribute Δ = ∅` holds exactly when `Δ ≤ 0` (for `Δ > 0` the state
`⟨Δ/2⟩` lies in the attribute), and for `Δ ≤ 0` the conclusion holds for every
state of nonnegative energy without the hypothesis. The theorem therefore
carries no mass-gap content. The statement in which the emptiness of the gap
region is derived from `HasMassGap` (via `spectralSupport_no_gap`) is
`hasMassGap_implies_vacuumExcitation_impossible` below. -/
theorem impossible_task_means_empty_output (Δ : ℝ) :
    (lowEnergyAttribute Δ = ∅) →
    ∀ (s : EnergyState), s.energy ≥ 0 → (s.energy = 0 ∨ s.energy ≥ Δ) := by
  intro hempty s hge
  by_contra h
  push_neg at h
  obtain ⟨hne, hlt⟩ := h
  have hpos : 0 < s.energy := lt_of_le_of_ne hge (Ne.symm hne)
  have : s ∈ lowEnergyAttribute Δ := by
    simp [lowEnergyAttribute, Set.mem_setOf_eq]
    exact ⟨hpos, hlt⟩
  simp [hempty] at this

/-! ## Part II: The Three Impossibilities

The mass gap joins two other fundamental impossibilities that define
the structure of physics through what CANNOT be done: -/

/-- The three fundamental impossibilities of quantum physics,
stated in constructor-theoretic language.

1. No-cloning: copying an arbitrary quantum state is impossible
2. No-signaling: superluminal communication is impossible
3. Mass gap: creating sub-Δ excitations from the vacuum is impossible

All three are "It from Bit" in action: each is an answer to a yes/no
question about task possibility, and each shapes the physical world
by constraining what computations (tasks) the universe can perform.

This is a type-level documentation structure, not a theorem. -/
inductive FundamentalImpossibility where
  | noCloning : FundamentalImpossibility
  | noSignaling : FundamentalImpossibility
  | massGap : FundamentalImpossibility
  deriving Repr, DecidableEq

/-! ## Part III: Physical Energy States and the Bridge to Real Physics

The abstract `EnergyState` type allows any real-valued energy. In a physical
system, the allowed energies are constrained by the Hamiltonian's spectrum.
To connect constructor theory to real physics, we introduce `PhysicalEnergyState`:
energy states parameterized by a set of allowed energies.

When a Hamiltonian has a mass gap Δ > 0, the spectral measure vanishes on (0, Δ),
meaning no physical state has energy in that interval. Two allowed-energy sets
appear below:

* `spectralEnergies Δ = {e | ¬(0 < e ∧ e < Δ)}` — an ad-hoc set defined from Δ
  alone. It excludes the gap BY DEFINITION, so the excitation task over it is
  impossible for every Δ with no spectral input
  (`spectralEnergies_excitation_impossible`). This is a definitional
  instantiation, not a bridge from `HasMassGap`.
* `spectralSupport T hsa E` — the energies every neighbourhood of which carries
  nonzero spectral projection, read off the spectral measure itself. Here the
  exclusion of (0, Δ) is a THEOREM from `HasMassGap`
  (`spectralSupport_no_gap`), and the bridge theorem
  `hasMassGap_implies_vacuumExcitation_impossible` runs over this set, so the
  gap hypothesis is genuinely load-bearing. -/

/-- An energy state in a physical system where only certain energies are allowed.

In quantum mechanics, the allowed energies are determined by the spectrum of the
Hamiltonian. The `allowedEnergies` parameter constrains which energy values
can appear as states of the system. This is the key modeling improvement over
the unconstrained `EnergyState`: it connects the abstract constructor-theory
framework to the spectral-measure physics. -/
structure PhysicalEnergyState (allowedEnergies : Set ℝ) where
  /-- The energy of this state. -/
  energy : ℝ
  /-- Proof that this energy is physically allowed. -/
  h_allowed : energy ∈ allowedEnergies

/-- The vacuum attribute for a physical system: states with energy = 0. -/
def physicalVacuumAttribute (allowed : Set ℝ) :
    Attribute (PhysicalEnergyState allowed) :=
  { s | s.energy = 0 }

/-- Low-energy attribute for a physical system: states with energy in (0, Δ).
When the allowed energies exclude (0, Δ) (mass gap), this attribute is empty. -/
def physicalLowEnergyAttribute (Δ : ℝ) (allowed : Set ℝ) :
    Attribute (PhysicalEnergyState allowed) :=
  { s | 0 < s.energy ∧ s.energy < Δ }

/-- The physical vacuum excitation task on a constrained state space.
Unlike `vacuumExcitationTask`, this operates on `PhysicalEnergyState` where
the allowed energies are restricted by the spectrum. -/
def physicalVacuumExcitationTask (Δ : ℝ) (allowed : Set ℝ) :
    Task (PhysicalEnergyState allowed) where
  input := physicalVacuumAttribute allowed
  output := physicalLowEnergyAttribute Δ allowed

/-- If no allowed energy lies in (0, Δ) and the vacuum state exists
(0 is an allowed energy), the physical vacuum excitation task is impossible.

The proof: any constructor must map the vacuum state (energy = 0) to a state
in the output. But the output requires energy in (0, Δ), and no allowed
energy lies there. The constructor's output state has `h_allowed` certifying
its energy is allowed, giving a direct contradiction.

This is the physical content: the mass gap forbids the excitation. -/
theorem physicalExcitation_impossible (Δ : ℝ) (allowed : Set ℝ)
    (h_vac : (0 : ℝ) ∈ allowed)
    (h_no_gap : ∀ e ∈ allowed, ¬(0 < e ∧ e < Δ)) :
    (physicalVacuumExcitationTask Δ allowed).IsImpossible := by
  -- Suppose a constructor exists
  intro ⟨⟨transform, maps_correctly, _⟩, _⟩
  -- The vacuum state (energy = 0) is in the input attribute
  have hvac : (⟨0, h_vac⟩ : PhysicalEnergyState allowed) ∈
      physicalVacuumAttribute allowed := by
    simp [physicalVacuumAttribute]
  -- Apply the constructor: it must map vacuum to a low-energy state
  have hout := maps_correctly ⟨0, h_vac⟩ hvac
  simp only [physicalVacuumExcitationTask, physicalLowEnergyAttribute,
    Set.mem_setOf_eq] at hout
  -- But the output state's energy is allowed (by h_allowed) and in (0, Δ) (by hout)
  -- This contradicts h_no_gap
  exact h_no_gap (transform ⟨0, h_vac⟩).energy (transform ⟨0, h_vac⟩).h_allowed hout

/-- The complement of the gap interval, as a set of energies defined from Δ alone:
energies that are NOT in the open interval (0, Δ), i.e. {0} ∪ (-∞, 0) ∪ [Δ, ∞).

**Honesty note (audit s646).** This set is NOT derived from any spectral measure —
it excludes the gap by definition. A theorem instantiating the excitation task on
this set (`spectralEnergies_excitation_impossible`) therefore holds for every Δ
with no operator and no gap hypothesis; it is a definitional instantiation, not a
bridge. The genuine bridge from `HasMassGap` uses `spectralSupport` instead,
where the gap-exclusion is a theorem (`spectralSupport_no_gap`). -/
def spectralEnergies (Δ : ℝ) : Set ℝ :=
  { e : ℝ | ¬(0 < e ∧ e < Δ) }

/-- Zero is always a spectral energy: the vacuum state exists.
(0 ∉ Ioo 0 Δ because 0 < 0 is false.) -/
theorem zero_mem_spectralEnergies (Δ : ℝ) : (0 : ℝ) ∈ spectralEnergies Δ :=
  fun ⟨h, _⟩ => absurd h (lt_irrefl 0)

/-- No spectral energy lies in (0, Δ): this is the definition of the gap. -/
theorem spectralEnergies_no_gap (Δ : ℝ) :
    ∀ e ∈ spectralEnergies Δ, ¬(0 < e ∧ e < Δ) :=
  fun _ he => he

/-- **Definitional instantiation (no spectral input).** On the ad-hoc allowed set
`spectralEnergies Δ` — which excludes the gap BY DEFINITION — the physical vacuum
excitation task is impossible for every `Δ`, with no operator, no spectral
measure, and no gap hypothesis. This records honestly what the pre-s646 "bridge
theorem" actually proved: a tautology of `spectralEnergies`' definition. The
genuine bridge from `HasMassGap` is
`hasMassGap_implies_vacuumExcitation_impossible` below, which runs over the
spectral support of the measure instead. -/
theorem spectralEnergies_excitation_impossible (Δ : ℝ) :
    (physicalVacuumExcitationTask Δ (spectralEnergies Δ)).IsImpossible :=
  physicalExcitation_impossible Δ (spectralEnergies Δ)
    (zero_mem_spectralEnergies Δ) (spectralEnergies_no_gap Δ)

/-- The **spectral support** of a spectral measure: the set of energies `e` such
that every open interval around `e` carries a nonzero spectral projection.

Unlike `spectralEnergies` (defined from Δ alone), this set is read off the
spectral measure itself, so statements about it can genuinely depend on the
`HasMassGap` hypothesis. The bridge theorem
`hasMassGap_implies_vacuumExcitation_impossible` runs the constructor-theory
argument over THIS set. -/
def spectralSupport {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) : Set ℝ :=
  { e : ℝ | ∀ ε > 0,
      E.pvm.proj (Set.Ioo (e - ε) (e + ε)) ≠ OrthogonalProjection.zero }

/-- A mass gap empties the spectral support of the interval (0, Δ): if the
spectral measure vanishes on every subset of (0, Δ), then no point of (0, Δ)
lies in the support, because each such point `e` has a small interval
`(e - ε, e + ε) ⊆ (0, Δ)` around it (take `ε = min e (Δ - e)`) on which the
projection vanishes.

This is where the `HasMassGap` hypothesis does its work in the bridge theorem. -/
theorem spectralSupport_no_gap {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ) :
    ∀ e ∈ spectralSupport T hsa E, ¬(0 < e ∧ e < Δ) := by
  rintro e he ⟨h0, hΔ⟩
  simp only [spectralSupport, Set.mem_setOf_eq] at he
  have hproj := hgap.2.1
  have hε : 0 < min e (Δ - e) := lt_min h0 (sub_pos.mpr hΔ)
  refine he (min e (Δ - e)) hε (hproj _ ?_)
  intro x hx
  simp only [Set.mem_Ioo] at hx ⊢
  have h1 : min e (Δ - e) ≤ e := min_le_left _ _
  have h2 : min e (Δ - e) ≤ Δ - e := min_le_right _ _
  exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

/-- **Bridge Theorem: HasMassGap implies the physical vacuum excitation task is
impossible — on the spectral support, with the gap hypothesis load-bearing.**

If a self-adjoint Hamiltonian has a mass gap Δ in the spectral-measure sense
(the PVM vanishes on every subset of (0, Δ)), and the vacuum energy 0 lies in
the spectral support, then the constructor-theoretic task of exciting the
vacuum to energy in (0, Δ) — on physical energy states constrained to the
spectral support — is impossible.

How the hypotheses work:

* `hgap` is load-bearing: `spectralSupport_no_gap` uses the vanishing of the
  PVM on subsets of (0, Δ) to prove the support excludes the gap. (The pre-s646
  version of this theorem ran over `spectralEnergies Δ`, a set defined from Δ
  alone, so the gap hypothesis was decorative — audit finding. That tautology
  is preserved honestly as `spectralEnergies_excitation_impossible`.)
* `h_vac` (vacuum occupancy: `0 ∈ spectralSupport`) is a genuine extra
  hypothesis: `HasMassGap` asserts spectral mass at or above Δ but says nothing
  about mass AT 0, so the existence of the vacuum state must be supplied
  separately. It is jointly satisfiable with `hgap` (e.g. a PVM concentrated on
  {0} ∪ [Δ, ∞) with an atom at 0).

**Why `physicalVacuumExcitationTask` instead of `vacuumExcitationTask`:**
The abstract `EnergyState` type allows ANY real energy, so
`lowEnergyAttribute Δ` is always nonempty for Δ > 0. In a physical system,
the Hamiltonian's spectrum constrains which energies are realizable. The
`PhysicalEnergyState` type carries this constraint via `h_allowed`.

**Physics significance:** This reformulation connects:
1. **Spectral measure** (HasMassGap: E vanishes on (0, Δ))
2. **Constructor theory** (the excitation task is impossible)
3. **"It from Bit"** (the mass gap is a yes/no answer about task possibility)

Reference: SpectralMeasure.lean, HasMassGap definition;
Deutsch (2013), Section 4; Jaffe & Witten (2000). -/
theorem hasMassGap_implies_vacuumExcitation_impossible
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (h_vac : (0 : ℝ) ∈ spectralSupport T hsa E) :
    (physicalVacuumExcitationTask Δ (spectralSupport T hsa E)).IsImpossible :=
  physicalExcitation_impossible Δ (spectralSupport T hsa E) h_vac
    (spectralSupport_no_gap T hsa E Δ hgap)

-- Type-check verification
#check @vacuumExcitationTask
#check @mass_gap_as_impossible_task
#check @impossible_task_means_empty_output
#check @FundamentalImpossibility
#check @PhysicalEnergyState
#check @physicalVacuumExcitationTask
#check @physicalExcitation_impossible
#check @spectralEnergies
#check @spectralEnergies_excitation_impossible
#check @spectralSupport
#check @spectralSupport_no_gap
#check @hasMassGap_implies_vacuumExcitation_impossible

end ConstructorTheory

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ConstructorTheory.hasMassGap_implies_vacuumExcitation_impossible
end PhysProof
-- ============================================================
