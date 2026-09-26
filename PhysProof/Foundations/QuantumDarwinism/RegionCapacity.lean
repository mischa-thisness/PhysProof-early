/- @dashboard
id: qd_region_capacity
label: Region Capacity (Confinement Premise Derived)
phase: 9
difficulty: medium
blocks:
blockedBy: qd_objectivity_bound, qd_diagonal_entropy, qd_diagonal_energy, dirichlet_box, bekenstein_bound, cross_entropy_kl
domain: quantum_darwinism
witness_level: intended
desc: The first use of the objectivity theorem with its confinement premise hBek (N·L ≤ bekensteinBound R E) DERIVED from a physical model instead of assumed or satisfied by a chosen E. Each environment fragment is carried by its own resonator, a segment of length ℓ ≤ 2R inside a region of circumscribing radius R, holding a massless field with ideal Dirichlet walls. The frequency floor |k| ≥ π/ℓ ≥ π/(2R) is the Wronskian theorem of DirichletBox.lean, and E is the COMPUTED vacuum-subtracted excitation energy Σ Re Tr(ρ_k H_k). Two standard photonic encodings of the same resonators give opposite outcomes, kernel-checked. Dual-rail (one quantum in mode a or b): hBek holds for EVERY record distribution and EVERY state of the one-quantum code space, so the objectivity bound fires with no hypothesis beyond the model data. Single-rail (0/1 occupation of one mode): hBek holds exactly in the regime H(p) ≤ π²·p₁ (the geometry-free form of hBek itself, singleRail_hBek_all_iff_regime, so this half is a regime restatement, not a derivation), and a dilute record makes the objectivity CONCLUSION false inside the model; a Gibbs-corrected form holds for every p.
relevance: Answers the s911 priority "develop a concrete physical witness for the objectivity theorem's region-capacity premise". Before this module objectivity_geometrically_bounded had zero instantiations, and the only concrete Bekenstein comparison in the quantum-Darwinism stack chose R = E = 1 (the vacuous-escape shape). Scope, stated as theorems where possible: the witness is at oracle level (fragments identified with resonators by the shared index Fin N); the geometry is a 1-D reduction (ℓ ≤ 2R is a necessary condition of containment); on this instance the geometric bound is NOT binding (dualRail_geometry_not_binding, singleRail_uniform_geometry_not_binding); and it is a regime theorem, not a derivation of the Bekenstein bound.
diffRationale: Medium. A port of green probes (s911 plan_skeleton + a4 Gibbs): the arithmetic is π² ≥ log 2 with R cancelling, the setup side is casBroadcastSetupH's computed oracles, and the counter-model needs H(p) ≥ 40·e^{-40} > 4π²·e^{-40}. Zero axioms, zero sorry.
ref: Bekenstein (1981) PRD 23, 287; Casini (2008) CQG 25, 205021; Chuang & Yamamoto (1995) PRA 52, 3489; Knill, Laflamme & Milburn (2001) Nature 409, 46; Zurek (2009) Nat. Phys. 5, 181
url: https://en.wikipedia.org/wiki/Bekenstein_bound
links:
  - Bekenstein, Universal upper bound (1981) | https://doi.org/10.1103/PhysRevD.23.287 | paper
  - Casini, Relative entropy and the Bekenstein bound (2008) | https://doi.org/10.1088/0264-9381/25/20/205021 | paper
  - Chuang & Yamamoto, Simple quantum computer (1995) | https://doi.org/10.1103/PhysRevA.52.3489 | paper
  - Knill, Laflamme & Milburn, Efficient linear-optics QC (2001) | https://doi.org/10.1038/35051009 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
The objectivity theorem of ObjectivityBound.lean caps quantum-Darwinist
redundancy by geometry, R_δ·(1-δ)·S ≤ 2·bekensteinBound R E, but only under the
confinement premise hBek : N·L ≤ bekensteinBound R E, and until this module the
theorem had no instantiation at all. The only concrete Bekenstein comparison in
the quantum-Darwinism stack was the warm-up example in ObjectivityBound.lean that
fires the system-entropy bound at R = E = 1, chosen by hand — the vacuous-escape
shape, because any Bekenstein inequality holds once E may be picked large
enough. (Elsewhere, BekensteinTest.lean compares the Schwarzschild entropy with
bekensteinBound (2M) M, a different setting.) This module
lands the first use with hBek DERIVED. The model: each of the N environment
fragments is carried by its own resonator, a straight segment of length
ℓ ≤ 2R (a straight segment inside a ball of radius R is at most a diameter)
with ideal Dirichlet
walls, holding a massless field (c = 1). Its modes are eigen-ODE data, and the
frequency floor |k| ≥ π/ℓ ≥ π/(2R) is a theorem (DirichletBox.lean), not a
listed spectrum. E is never chosen: it is the computed excitation energy above
the cavity vacuum, Σ_k Re Tr(ρ_k H_k), with no rest mass (the field is massless;
counting wall rest mass would be the vacuous escape again) and no zero-point
½ω. The one-dimensional Casimir energy −π/(24ℓ) per resonator is absorbed by the
margin wherever a margin exists — for every dual-rail array
(hBek_dualRail_casimir) and for the uniform single-rail record
(hBek_singleRail_uniform_casimir) — but not at the single-rail regime boundary
H(p) = π²·p₁, where hBek_singleRail holds with no slack. Because the field's own
Casimir energy is negative, the module does NOT claim that its excitation
energy is at most Bekenstein's total E (that would need the walls' rest mass,
the vacuous escape). Two standard photonic
encodings of the SAME resonators then give opposite, kernel-checked outcomes.
Dual-rail — one quantum in mode a or mode b of a carrier, levels distinct — has
the quantum always present, so each carrier's energy is at least π/(2R) in EVERY
state of the one-quantum code space (loss to the vacuum is outside the model);
R cancels, 2πR·E ≥ π²N ≥ N·log 2 ≥ N·H(p), and dualRail_objectivity fires
for every record p and every code-space state with no hypothesis beyond the
model data. This is the one genuine derivation of hBek here.
Single-rail — the 0/1 occupation of one mode — can hide the record in the
vacuum: its energy in the record state is p₁·Σω, so hBek needs the regime
H(p) ≤ π²·p₁ (singleRail_objectivity). That regime is not an independent
physical hypothesis: it is EXACTLY hBek for every single-rail array in the
region, with R cancelled (singleRail_hBek_all_iff_regime), so the single-rail
headline is a regime restatement. The uniform record meets it, and the
dilute record q = e^{-40} breaks the objectivity CONCLUSION inside the model
(singleRail_dilute_breaks) while the dual-rail encoding on the same geometry and
the same p satisfies it (dualRail_dilute_holds). The load-bearing physics is
therefore the every-state 1/ℓ energy floor, not a choice of R or E. A
Gibbs-variational form (β = 2πR used as an INPUT temperature, analogous to
Bisognano–Wichmann, not Casini's modular Hamiltonian) covers every p at the
cost of an explicit additive N·log(1 + e^{-π²}); in the dilute regime that
additive term is almost all of the right-hand side (≈ 5.2·10⁻⁵ per carrier
against ≈ 8.4·10⁻¹⁷ of Bekenstein budget, 2π²q, at q = e^{-40} on a
length-R chord),
so there it is a constant entropy allowance, not geometry. Scope, stated plainly and, where
possible, as theorems: the identification of fragments with resonators is by
the shared index Fin N (QDarwinismSetup has no Hamiltonian and no marginals —
oracle-level witness depth, as for every instance in the tree); the geometry is a
1-D reduction; the geometric bound does NOT bind on this instance, since
R_δ ≤ N already implies the conclusion (dualRail_geometry_not_binding,
singleRail_uniform_geometry_not_binding), so the witness proves JOINT
SATISFIABILITY of all six premises in a physical model, not sharpness; and this
is a regime theorem about one model, not a derivation of the Bekenstein bound.
bekenstein_constrains_causet_size (Pregeometry/CausalSet.lean) is a different
claim and is untouched. Open, named: a 3-D floor via domain monotonicity of the
Dirichlet eigenvalue; a floor over all Fock states and wavepackets (Rayleigh /
Wirtinger); fragment marginals derived from a constructed global state (needs a
subset partial trace); the binding regime S(ρ_S) > 2L/(1-δ), which needs a
multi-bit system; the modular reading of β = 2πR; and the pure GHZ record.
Model escapes, documented and not formalized: the two load-bearing inputs
are the vacuum dispersion ω = |k| (c = 1) and the straight Dirichlet segment
with ℓ ≤ 2R, and each has a physical way out. Slow light: with group speed
v the floor becomes vπ/ℓ, and at ℓ = 2R the dual-rail hBek (π²v ≥ log 2) is
spent below v ≈ 0.07c, the uniform single-rail one below v ≈ 0.14c.
Neumann or periodic walls admit a zero mode (ω = 0, E = 0), so the floor
fails outright. A meandered or coiled line, or a lumped
LC element — the actual hardware of circuit-QED rails — evades ℓ ≤ 2R
entirely, since only a straight segment is bounded by the diameter. Species:
a d-fold degenerate level lets one carrier hold log d nats at one quantum's
energy, and the margin is spent once log d > π², at d ≈ 1.9·10⁴; this is the
standard species objection to the naive bound, and nothing here calls such a
carrier realizable.
-/

/- PLAIN
Imagine a warehouse of fixed size that stores messages written on guitar
strings: each message is one string, and a string can be no longer than the
warehouse is wide. A string that is sounding has to vibrate at least at its
lowest note, and a shorter string's lowest note is higher, so every sounding
string costs a minimum amount of energy set by the warehouse's size. The
objectivity theorem says a warehouse of given size and energy can hold only so
many independent copies of a fact; its fine print was "provided the copies fit".
This file checks the fine print for a real design instead of assuming it. In
one design (dual-rail) every message is a sounding string no matter what it
says, so the energy is always there and the copies always fit. In the other
(single-rail) a message can be "string silent", and a message that is almost
always silent carries information nearly for free — and there the theorem's
conclusion honestly fails.
confidence: 72
breaks: a guitar string's energy grows with amplitude, while a resonator
quantum's energy is fixed at ħω per quantum; the warehouse "width" is really a
circumscribing radius in a one-dimensional reduction; and "copies fit" hides
that the identification of fragments with strings is by a shared index, not a
derived subsystem structure.
-/

/-
# Region capacity: the confinement premise, derived

`objectivity_geometrically_bounded` (ObjectivityBound.lean) assumes
`hBek : N·L ≤ bekensteinBound R E`. This module builds a model in which `hBek`
is a THEOREM and the target fires with nothing left but model data.

* §A **Model.** `Resonator R` (segment `ℓ ≤ 2R`), with the frequency floor
  `Resonator.floor` from the Wronskian lemma (`DirichletBox.lean`);
  `SingleRail R` (one eigenmode) and `DualRail R` (two DISTINCT eigenmodes).
* §B **Energies.** `singleRailEnergy p c` (computed in the record state, which
  IS the setup's `ρ_S` by `rfl`) and `dualRailEnergy ρ c` (EVERY carrier state).
* §C **hBek derived.** `hBek_dualRail` (every state), `hBek_singleRail`
  (regime `H p ≤ π²·p₁`), `hBek_dualRail_casimir` and
  `hBek_singleRail_uniform_casimir` (Casimir absorbed).
* §D **Headlines.** `dualRail_objectivity`, `dualRail_objectivity_record`,
  `singleRail_objectivity`, `singleRail_objectivity_uniform`.
* §E **Every regime, Gibbs-corrected.** `hBek_singleRail_gibbs`,
  `singleRail_objectivity_corrected`.
* §F **Witnesses.** `chordResonator`, `chordSingle`, `chordDual`.
* §G **Can-fail controls.** `singleRail_dilute_breaks` (in-model),
  `dualRail_dilute_holds` (contrast), `dualRail_leak_breaks` and
  `singleRail_leak_breaks` (modified model: segments outside the region).
* §H **Disclosures as theorems.** `dualRail_geometry_not_binding`,
  `singleRail_uniform_geometry_not_binding`, and
  `singleRail_hBek_all_iff_regime` (the single-rail regime IS `hBek` with
  `R` cancelled, so only the dual-rail half derives it).

**Accounting.** `E` is the vacuum-subtracted excitation energy of massless
resonator fields: no rest mass, no zero-point `½ω`. The 1-D Casimir energy
`−π/(24ℓ)` per resonator is absorbed by the margin for every dual-rail array
and for the uniform single-rail record (two theorems), not at the single-rail
regime boundary; no claim is made that this `E` is at most Bekenstein's total
energy. **Witness depth.** Oracle
level: fragments are identified with resonators by the shared index `Fin N`.
**Geometry.** A 1-D reduction (`ℓ ≤ 2R` is the only geometric input).
**Status.** A regime theorem about one physical model, NOT "Bekenstein proved".
-/

import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import PhysProof.Physics.Quantum.DirichletBox
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

open InformationTheory
open scoped BigOperators

/-! ## §A The model: resonators inside the region, two encodings -/

/-- **A resonator inside a region of circumscribing radius `R`**: a segment of
    length `ℓ` holding a massless field between ideal Dirichlet walls. The only
    geometric input is `ℓ ≤ 2R`: a STRAIGHT segment contained in a ball of
    radius `R` is at most a diameter long (a necessary condition of
    containment; the model is a 1-D reduction). A meandered line or a lumped
    element is not bounded this way; see the model escapes in the NARRATIVE. -/
structure Resonator (R : ℝ) where
  /-- The segment length. -/
  ℓ : ℝ
  /-- The segment is nondegenerate. -/
  hℓ : 0 < ℓ
  /-- Containment in the region: at most a diameter. -/
  hℓR : ℓ ≤ 2 * R

/-- **The confinement floor.** Every Dirichlet eigenmode of a resonator inside
    the region has `π/(2R) ≤ |k|`: the Wronskian floor `π/ℓ ≤ |k|`
    (`DirichletEigenmode.freq_ge`, a theorem about every eigenmode) composed
    with `ℓ ≤ 2R`. -/
theorem Resonator.floor {R : ℝ} (r : Resonator R) (m : DirichletEigenmode r.ℓ) :
    Real.pi / (2 * R) ≤ |m.k| :=
  le_trans (div_le_div_of_nonneg_left Real.pi_pos.le r.hℓ r.hℓR) (m.freq_ge r.hℓ)

/-- **SINGLE-RAIL fragment**: the `{|0⟩, |1⟩}` occupation of one eigenmode of
    its own resonator (a two-level truncation — a modelling choice). -/
structure SingleRail (R : ℝ) extends Resonator R where
  /-- The occupied eigenmode. -/
  m : DirichletEigenmode ℓ

/-- The single-rail mode's angular frequency `ω = |k|` (`c = 1`). -/
noncomputable def SingleRail.ω {R : ℝ} (c : SingleRail R) : ℝ := |c.m.k|

/-- A single-rail mode inside the region has `ω ≥ π/(2R)`. -/
theorem SingleRail.ω_ge {R : ℝ} (c : SingleRail R) : Real.pi / (2 * R) ≤ c.ω :=
  c.toResonator.floor c.m

/-- The single-rail floor at the resonator's own length: `ω ≥ π/ℓ` (used for
    the Casimir accounting). -/
theorem SingleRail.ω_ge_len {R : ℝ} (c : SingleRail R) : Real.pi / c.ℓ ≤ c.ω :=
  c.m.freq_ge c.hℓ

/-- **DUAL-RAIL fragment**: one quantum in mode `a` or mode `b` of its own
    resonator (the one-quantum span `{|1_a⟩, |1_b⟩}`). The two levels are
    DISTINCT modes, `|k_a| ≠ |k_b|` — distinctness is on `|k|`, because `k` and
    `−k` are the same mode. -/
structure DualRail (R : ℝ) extends Resonator R where
  /-- First rail mode. -/
  a : DirichletEigenmode ℓ
  /-- Second rail mode. -/
  b : DirichletEigenmode ℓ
  /-- The two rails are distinct modes. -/
  hab : |a.k| ≠ |b.k|

/-- The dual-rail carrier Hamiltonian `diag(ω_a, ω_b)` on the one-quantum span
    (excitation energy above the cavity vacuum). -/
noncomputable def DualRail.ham {R : ℝ} (c : DualRail R) :
    EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagRealOp ![|c.a.k|, |c.b.k|]

/-- **The dual-rail floor holds in EVERY state**: the quantum is always
    present, so `π/(2R) ≤ ⟨H⟩_ρ` for every density operator `ρ`. -/
theorem DualRail.energy_ge {R : ℝ} (c : DualRail R)
    (ρ : DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    Real.pi / (2 * R) ≤ energyExp ρ c.ham := by
  apply energy_floor_diag
  intro i
  fin_cases i
  · exact c.toResonator.floor c.a
  · exact c.toResonator.floor c.b

/-- The dual-rail floor at the resonator's own length: `π/ℓ ≤ ⟨H⟩_ρ` in every
    state (used for the Casimir accounting). -/
theorem DualRail.energy_ge_len {R : ℝ} (c : DualRail R)
    (ρ : DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    Real.pi / c.ℓ ≤ energyExp ρ c.ham := by
  apply energy_floor_diag
  intro i
  fin_cases i
  · exact c.a.freq_ge c.hℓ
  · exact c.b.freq_ge c.hℓ

/-! ## §B Energies, computed -/

/-- The vacuum-subtracted single-rail Hamiltonian `diag(0, ω)`. -/
noncomputable def occupationHam (ω : ℝ) :
    EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagRealOp ![0, ω]

/-- **Single-rail record energy**, computed in the record state `diag p` on
    each carrier. `diag p` is the SYSTEM state `ρ_S`; that each fragment
    marginal equals it is the perfect-broadcast identity, taken at oracle level
    here (the setup has no marginals; a derived one is an open item). Not a
    chosen `E`. -/
noncomputable def singleRailEnergy {N : ℕ} {R : ℝ} (p : FinDist (Fin 2))
    (c : Fin N → SingleRail R) : ℝ :=
  ∑ k, energyExp (diagonalDensityOperator p) (occupationHam (c k).ω)

/-- The single-rail record energy is `p₁ · Σ ω_k` (trace identity). -/
theorem singleRailEnergy_eq {N : ℕ} {R : ℝ} (p : FinDist (Fin 2)) (c : Fin N → SingleRail R) :
    singleRailEnergy p c = p.prob 1 * ∑ k, (c k).ω := by
  unfold singleRailEnergy occupationHam
  simp_rw [energyExp_diagonal, Fin.sum_univ_two]
  simp [Finset.mul_sum]

/-- The record state in which `singleRailEnergy` is evaluated is the setup's
    own SYSTEM state `ρ_S` (definitional): the same `p` fixes the entropy and
    the energy. The identification of each FRAGMENT carrier's state with it is
    at oracle level. -/
theorem casBroadcastSetupH_ρ_S (N : ℕ) (p : FinDist (Fin 2)) :
    (casBroadcastSetupH N p).ρ_S = diagonalDensityOperator p :=
  rfl

/-- **Dual-rail energy** of an array of carriers in ARBITRARY states `ρ k`. -/
noncomputable def dualRailEnergy {N : ℕ} {R : ℝ}
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) (c : Fin N → DualRail R) : ℝ :=
  ∑ k, energyExp (ρ k) (c k).ham

/-! ## §C The confinement premise hBek, derived -/

/-- Summing a per-carrier floor `π/(2R)`. -/
theorem sum_floor {N : ℕ} (R : ℝ) (e : Fin N → ℝ) (h : ∀ k, Real.pi / (2 * R) ≤ e k) :
    (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, e k := by
  have := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => h k)
  simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using this

/-- A bit carries at most `log 2` nats. -/
theorem H_two_le_log_two (p : FinDist (Fin 2)) : H p ≤ Real.log 2 := by
  have := H_le_log_card p
  simpa using this

/-- The margin constant: `log 2 ≤ π²` (numerically 0.69 ≤ 9.87). -/
theorem log_two_le_pi_sq : Real.log 2 ≤ Real.pi ^ 2 := by
  have hl2 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  nlinarith

/-- **hBek for dual-rail carriers, in EVERY state.** For every array of
    dual-rail resonators inside the region and every family of carrier states,
    `N · log 2 ≤ bekensteinBound R E` with `E` the computed carrier energy.
    `R` cancels: `2πR · N·π/(2R) = π²N`. -/
theorem hBek_dualRail {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound R (dualRailEnergy ρ c) := by
  have hsum := sum_floor R _ (fun k => (c k).energy_ge (ρ k))
  have hkey : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R))) = Real.pi ^ 2 * N := by
    field_simp
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have h2 : (N : ℝ) * Real.log 2 ≤ Real.pi ^ 2 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right log_two_le_pi_sq hN
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * R)
  unfold bekensteinBound dualRailEnergy at *
  linarith

/-- **The Casimir term is absorbed.** Subtracting the 1-D Casimir energy
    `−π/(24ℓ_k)` of every resonator's field from the dual-rail energy (i.e.
    counting the field's total energy relative to free space, which is LOWER
    than the excitation energy) still leaves `hBek`: each carrier keeps at
    least `(23/24)·π/ℓ_k ≥ (23/24)·π/(2R)`, and `(23/24)·π² ≥ log 2`. -/
theorem hBek_dualRail_casimir {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * Real.log 2 ≤
      bekensteinBound R (dualRailEnergy ρ c - ∑ k, Real.pi / (24 * (c k).ℓ)) := by
  have hk : ∀ k, (23 / 24 : ℝ) * (Real.pi / (2 * R)) ≤
      energyExp (ρ k) (c k).ham - Real.pi / (24 * (c k).ℓ) := by
    intro k
    have h1 := (c k).energy_ge_len (ρ k)
    have hℓ := (c k).hℓ
    have hℓR := (c k).hℓR
    have hle : Real.pi / (2 * R) ≤ Real.pi / (c k).ℓ :=
      div_le_div_of_nonneg_left Real.pi_pos.le hℓ hℓR
    have he : Real.pi / (24 * (c k).ℓ) = (1 / 24) * (Real.pi / (c k).ℓ) := by
      field_simp
    rw [he]
    nlinarith
  have hsum := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hk k)
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_sub_distrib] at hsum
  have hkey : 2 * Real.pi * R * ((N : ℝ) * ((23 / 24 : ℝ) * (Real.pi / (2 * R)))) =
      (23 / 24) * Real.pi ^ 2 * N := by
    field_simp
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hm : Real.log 2 ≤ (23 / 24) * Real.pi ^ 2 := by
    have hl2 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
    have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
    nlinarith
  have h2 : (N : ℝ) * Real.log 2 ≤ (23 / 24) * Real.pi ^ 2 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hm hN
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * R)
  unfold bekensteinBound dualRailEnergy
  linarith

/-- **hBek for single-rail carriers, in the regime `H p ≤ π²·p₁`.** With `E`
    the record's computed energy `p₁ · Σ ω`, `N · H p ≤ bekensteinBound R E`.
    The regime hypothesis depends on the record alone (not on `R`, `ℓ` or `E`),
    but it is not an independent physical hypothesis: it is EXACTLY `hBek` for
    every single-rail array in the region, with `R` cancelled
    (`singleRail_hBek_all_iff_regime`). So this theorem restates the regime; the
    one genuine derivation of `hBek` in this module is `hBek_dualRail`.
    `singleRail_dilute_breaks` shows the regime is load-bearing. -/
theorem hBek_singleRail {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R)
    (p : FinDist (Fin 2)) (hreg : H p ≤ Real.pi ^ 2 * p.prob 1) :
    (N : ℝ) * H p ≤ bekensteinBound R (singleRailEnergy p c) := by
  rw [singleRailEnergy_eq]
  have hsum := sum_floor R _ (fun k => (c k).ω_ge)
  have hq : 0 ≤ p.prob 1 := p.nonneg 1
  have hkey : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 * p.prob 1 * N := by
    field_simp
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have h3 : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) ≤
      2 * Real.pi * R * (p.prob 1 * ∑ k, (c k).ω) := by
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    exact mul_le_mul_of_nonneg_left hsum hq
  have h2 : (N : ℝ) * H p ≤ Real.pi ^ 2 * p.prob 1 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hreg hN
  unfold bekensteinBound
  linarith

/-- **The Casimir term is absorbed for the uniform single-rail record.** Each
    carrier's record energy `½·ω_k` minus its field's 1-D Casimir energy
    `π/(24ℓ_k)` is still at least `(11/24)·π/ℓ_k ≥ (11/24)·π/(2R)`, and
    `(11/24)·π² ≥ log 2`. (At the regime boundary `H p = π²·p₁` of
    `hBek_singleRail` there is no slack, so no such statement is made there.) -/
theorem hBek_singleRail_uniform_casimir {N : ℕ} (R : ℝ) (hR : 0 < R)
    (c : Fin N → SingleRail R) :
    (N : ℝ) * H uniformTwo ≤
      bekensteinBound R (singleRailEnergy uniformTwo c - ∑ k, Real.pi / (24 * (c k).ℓ)) := by
  rw [singleRailEnergy_eq, H_uniformTwo, uniformTwo_prob, Finset.mul_sum,
    ← Finset.sum_sub_distrib]
  have hk : ∀ k, (11 / 24 : ℝ) * (Real.pi / (2 * R)) ≤
      1 / 2 * (c k).ω - Real.pi / (24 * (c k).ℓ) := by
    intro k
    have h1 := (c k).ω_ge_len
    have hℓ := (c k).hℓ
    have hℓR := (c k).hℓR
    have hle : Real.pi / (2 * R) ≤ Real.pi / (c k).ℓ :=
      div_le_div_of_nonneg_left Real.pi_pos.le hℓ hℓR
    have he : Real.pi / (24 * (c k).ℓ) = (1 / 24) * (Real.pi / (c k).ℓ) := by
      field_simp
    rw [he]
    nlinarith
  have hsum := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hk k)
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hsum
  have hkey : 2 * Real.pi * R * ((N : ℝ) * ((11 / 24 : ℝ) * (Real.pi / (2 * R)))) =
      (11 / 24) * Real.pi ^ 2 * N := by
    field_simp
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hm : Real.log 2 ≤ (11 / 24) * Real.pi ^ 2 := by
    have hl2 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
    have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
    nlinarith
  have h2 : (N : ℝ) * Real.log 2 ≤ (11 / 24) * Real.pi ^ 2 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hm hN
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * R)
  unfold bekensteinBound
  linarith

/-! ## §D Headlines -/

/-- **HEADLINE — DUAL-RAIL OBJECTIVITY, NO HYPOTHESIS BEYOND THE MODEL DATA.**

    For EVERY record distribution `p` (nondegenerate: `0 < H p`, the setup's
    `hsys`), every `δ ∈ [0, 1)`, every array of dual-rail resonators inside a
    region of radius `R`, and EVERY family of carrier states `ρ` on the
    one-quantum code space `span{|1_a⟩, |1_b⟩}` (loss to the vacuum is outside
    the model),
    `objectivity_geometrically_bounded` fires on `casBroadcastSetupH N p` with
    `E` the computed carrier energy:

      `R_δ · (1-δ) · S(ρ_S) ≤ 2 · bekensteinBound R (dualRailEnergy ρ c)`.

    All six premises are discharged: `hsys`/`hL` by `hH`, `hAL`/`hcap`/`hne` by
    the setup's computed oracles (DiagonalEntropy.lean), and `hBek` by
    `hBek_dualRail` — derived from the Wronskian floor and `ℓ ≤ 2R`, with `R`
    cancelling. Corollary at the record's own state:
    `dualRail_objectivity_record` (`ρ := fun _ => diagonalDensityOperator p`).

    **Scope.** `E` is the vacuum-subtracted excitation energy of massless fields
    (no rest mass, no zero-point term; Casimir absorbed, `hBek_dualRail_casimir`).
    Fragments are identified with resonators by the shared index `Fin N`
    (oracle-level witness depth). The geometry is a 1-D reduction, and the
    physics sits in the structure types: straight segments, vacuum dispersion
    `ω = |k|`, ideal Dirichlet walls (escapes listed in the NARRATIVE). The bound is
    NOT binding here (`dualRail_geometry_not_binding`): this is a regime theorem
    witnessing joint satisfiability, not "Bekenstein proved". Contrast the
    warm-up example in ObjectivityBound.lean, which chooses `R = E = 1`. -/
theorem dualRail_objectivity (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

/-- The dual-rail headline with every carrier in the record's own state
    `diag p` (in the `{|1_a⟩, |1_b⟩}` basis). -/
theorem dualRail_objectivity_record (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (dualRailEnergy (fun _ => diagonalDensityOperator p) c) :=
  dualRail_objectivity N hN p hH δ hδ0 hδ1 R hR c _

/-- **SINGLE-RAIL OBJECTIVITY (regime theorem).** `E` is the record's computed
    excitation energy in the setup's own state (`casBroadcastSetupH_ρ_S`); the
    bound holds whenever the record is not dilute, `H p ≤ π²·p₁`. Outside that
    regime it can FAIL inside the model (`singleRail_dilute_breaks`); the
    every-regime statement carries an explicit correction
    (`singleRail_objectivity_corrected`). Same scope notes as
    `dualRail_objectivity`. -/
theorem singleRail_objectivity (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (hreg : H p ≤ Real.pi ^ 2 * p.prob 1)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy p c) :=
  objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ (hBek_singleRail R hR c p hreg)

/-- The uniform record meets the single-rail regime: `log 2 ≤ π²·½`
    (margin ≈ 7.1). -/
theorem log_two_le_pi_sq_half : Real.log 2 ≤ Real.pi ^ 2 * (1 / 2) := by
  have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  nlinarith

/-- **Single-rail objectivity for the uniform record**, with the regime
    hypothesis discharged. -/
theorem singleRail_objectivity_uniform (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    redundancy (casBroadcastSetupH N uniformTwo) δ *
        ((1 - δ) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy uniformTwo c) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  refine singleRail_objectivity N hN uniformTwo hH ?_ δ hδ0 hδ1 R hR c
  rw [H_uniformTwo, uniformTwo_prob]; exact log_two_le_pi_sq_half

/-! ## §E Every regime, single-rail: the Gibbs-corrected form

Gibbs' inequality against the thermal state of each mode at inverse
temperature `β = 2πR` gives, per two-level fragment,
`H(p) ≤ 2πR·ω·p₁ + log(1 + e^{-2πRω})`, and the confinement floor makes the
additive term at most `log(1 + e^{-π²}) < e^{-π²} ≈ 5.2·10⁻⁵`. Here `β = 2πR`
is a Gibbs-variational INPUT — analogous to the Bisognano–Wichmann modular
temperature, NOT a derivation of Casini's modular Hamiltonian. The correction
is explicit in the conclusion, never folded into `E`. -/

/-- The thermal (Gibbs) distribution of a two-level mode at `βω = x`. -/
noncomputable def gibbsTwo (x : ℝ) : FinDist (Fin 2) where
  prob := ![1 / (1 + Real.exp (-x)), Real.exp (-x) / (1 + Real.exp (-x))]
  nonneg := by
    intro i
    fin_cases i
    · change 0 ≤ 1 / (1 + Real.exp (-x)); positivity
    · change 0 ≤ Real.exp (-x) / (1 + Real.exp (-x)); positivity
  sum_one := by
    rw [Fin.sum_univ_two]
    have h : (0 : ℝ) < 1 + Real.exp (-x) := by positivity
    simp only [Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]
    field_simp

/-- Cross-entropy of any bit against the Gibbs bit: `p₁·x + log(1 + e^{-x})`. -/
theorem crossEntropy_gibbsTwo (p : FinDist (Fin 2)) (x : ℝ) :
    crossEntropy p (gibbsTwo x) = p.prob 1 * x + Real.log (1 + Real.exp (-x)) := by
  have hZ : (0 : ℝ) < 1 + Real.exp (-x) := by positivity
  have hs : p.prob 0 + p.prob 1 = 1 := by rw [← Fin.sum_univ_two]; exact p.sum_one
  unfold crossEntropy
  rw [Fin.sum_univ_two]
  change -(p.prob 0 * Real.log (1 / (1 + Real.exp (-x))) +
      p.prob 1 * Real.log (Real.exp (-x) / (1 + Real.exp (-x)))) = _
  rw [Real.log_div (by norm_num) hZ.ne', Real.log_div (Real.exp_pos _).ne' hZ.ne',
    Real.log_one, Real.log_exp]
  have : p.prob 0 = 1 - p.prob 1 := by linarith
  rw [this]; ring

/-- **Binary Gibbs bound**: `H(p) ≤ p₁·x + log(1 + e^{-x})` for every `x`. -/
theorem H_le_gibbs (p : FinDist (Fin 2)) (x : ℝ) :
    H p ≤ p.prob 1 * x + Real.log (1 + Real.exp (-x)) := by
  rw [← crossEntropy_gibbsTwo]
  apply gibbs_inequality
  intro i
  fin_cases i
  · change 0 < 1 / (1 + Real.exp (-x)); positivity
  · change 0 < Real.exp (-x) / (1 + Real.exp (-x)); positivity

/-- The correction is exponentially small: `log(1 + e^{-π²}) ≤ e^{-π²}`. -/
theorem gibbs_correction_small :
    Real.log (1 + Real.exp (-(Real.pi ^ 2))) ≤ Real.exp (-(Real.pi ^ 2)) := by
  have h := Real.log_le_sub_one_of_pos (by positivity : (0:ℝ) < 1 + Real.exp (-(Real.pi ^ 2)))
  linarith

/-- **hBek, Gibbs-corrected, for EVERY record distribution** on single-rail
    carriers: `N·H(p) ≤ bekensteinBound R E + N·log(1 + e^{-π²})`, with `E` the
    record's computed energy. -/
theorem hBek_singleRail_gibbs {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R)
    (p : FinDist (Fin 2)) :
    (N : ℝ) * H p ≤ bekensteinBound R (singleRailEnergy p c) +
      (N : ℝ) * Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
  rw [singleRailEnergy_eq]
  have hk : ∀ k, H p ≤ p.prob 1 * (2 * Real.pi * R * (c k).ω) +
      Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
    intro k
    refine (H_le_gibbs p (2 * Real.pi * R * (c k).ω)).trans ?_
    have hx : Real.pi ^ 2 ≤ 2 * Real.pi * R * (c k).ω := by
      have h := (c k).ω_ge
      have : 2 * Real.pi * R * (Real.pi / (2 * R)) = Real.pi ^ 2 := by field_simp
      rw [← this]
      exact mul_le_mul_of_nonneg_left h (by positivity)
    have hlog : Real.log (1 + Real.exp (-(2 * Real.pi * R * (c k).ω))) ≤
        Real.log (1 + Real.exp (-(Real.pi ^ 2))) := by
      apply Real.log_le_log (by positivity)
      have := Real.exp_le_exp.mpr (neg_le_neg hx)
      linarith
    linarith
  have hsum := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hk k)
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_add_distrib] at hsum
  unfold bekensteinBound
  have : ∑ k, p.prob 1 * (2 * Real.pi * R * (c k).ω) =
      2 * Real.pi * R * (p.prob 1 * ∑ k, (c k).ω) := by
    rw [← Finset.mul_sum, ← Finset.mul_sum]; ring
  rw [this] at hsum
  linarith

/-- **Single-rail objectivity in EVERY regime, Gibbs-corrected.** For every
    nondegenerate record `p` (no regime hypothesis), the objectivity bound holds
    against `2·(bekensteinBound R E + N·log(1 + e^{-π²}))`, the correction
    explicit. Proved through `redundancy_le_of_capacity` directly, because the
    corrected budget is not of the form `hBek`. -/
theorem singleRail_objectivity_corrected (N : ℕ) (hN : 1 ≤ N)
    (p : FinDist (Fin 2)) (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * (bekensteinBound R (singleRailEnergy p c) +
        (N : ℝ) * Real.log (1 + Real.exp (-(Real.pi ^ 2)))) := by
  have hcapf := redundancy_le_of_capacity (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p)
    (casBroadcastH_ne N hN p δ hδ0)
  have := hBek_singleRail_gibbs R hR c p
  linarith

/-! ## §F Witnesses (non-vacuity), distinct levels -/

/-- A resonator of length `R` inside the region of radius `R` (a chord; `N`
    such segments can be placed as disjoint parallel chords). -/
noncomputable def chordResonator (R : ℝ) (hR : 0 < R) : Resonator R :=
  ⟨R, hR, by linarith⟩

/-- A single-rail carrier on the fundamental mode of a length-`R` chord. -/
noncomputable def chordSingle (R : ℝ) (hR : 0 < R) : SingleRail R :=
  { chordResonator R hR with m := sinMode R hR 0 }

/-- A dual-rail carrier on the first two modes of a length-`R` chord; the
    distinctness field `hab` is PROVED (`π/R ≠ 2π/R`). -/
noncomputable def chordDual (R : ℝ) (hR : 0 < R) : DualRail R :=
  { chordResonator R hR with
    a := sinMode R hR 0
    b := sinMode R hR 1
    hab := by
      change |(sinMode R hR 0).k| ≠ |(sinMode R hR 1).k|
      rw [sinMode_abs_k, sinMode_abs_k]
      intro h
      have hpi := Real.pi_pos
      rw [div_left_inj' hR.ne'] at h
      push_cast at h
      nlinarith }

/-- The chord's single-rail frequency is its fundamental, `π/R`. -/
theorem chordSingle_ω (R : ℝ) (hR : 0 < R) : (chordSingle R hR).ω = Real.pi / R := by
  change |(sinMode R hR 0).k| = _
  rw [sinMode_abs_k]; push_cast; ring

/-- A resonator on a full diameter, `ℓ = 2R`: the longest straight segment the
    region holds, hence the weakest in-region carrier. -/
noncomputable def diameterResonator (R : ℝ) (hR : 0 < R) : Resonator R :=
  ⟨2 * R, by positivity, le_refl _⟩

/-- A single-rail carrier on the fundamental of a diameter, `ω = π/(2R)`: the
    smallest frequency the model admits in the region. -/
noncomputable def diameterSingle (R : ℝ) (hR : 0 < R) : SingleRail R :=
  { diameterResonator R hR with m := sinMode (2 * R) (by positivity) 0 }

/-- The diameter carrier sits exactly on the confinement floor. -/
theorem diameterSingle_ω (R : ℝ) (hR : 0 < R) :
    (diameterSingle R hR).ω = Real.pi / (2 * R) := by
  change |(sinMode (2 * R) (by positivity) 0).k| = _
  rw [sinMode_abs_k]; push_cast; ring

-- End-to-end instance: three dual-rail chords in their maximally mixed state,
-- the uniform record, δ = ½ — the target theorem fires with nothing assumed.
example : ∀ R (hR : 0 < R),
    redundancy (casBroadcastSetupH 3 uniformTwo) (1/2) *
        ((1 - 1/2) * (casBroadcastSetupH 3 uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (dualRailEnergy (fun _ => mixedQubit) (fun _ : Fin 3 => chordDual R hR)) :=
  fun R hR => dualRail_objectivity 3 (by norm_num) uniformTwo
    (by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)) (1/2) (by norm_num) (by norm_num)
    R hR _ _

-- The single-rail uniform headline fires on two chords.
example (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH 2 uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH 2 uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy uniformTwo (fun _ : Fin 2 => chordSingle R hR)) :=
  singleRail_objectivity_uniform 2 (by norm_num) 0 le_rfl (by norm_num) R hR _

/-! ## §G Can-fail controls: the witness is not true by construction -/

/-- The dilute record `(1 − e^{-t}, e^{-t})`: the excited branch is rare. -/
noncomputable def diluteDist (t : ℝ) (ht : 0 ≤ t) : FinDist (Fin 2) where
  prob := ![1 - Real.exp (-t), Real.exp (-t)]
  nonneg := by
    intro i
    fin_cases i
    · simp only [Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, sub_nonneg]
      exact Real.exp_le_one_iff.mpr (by linarith)
    · simp only [Fin.mk_one, Fin.isValue, Matrix.cons_val_one, Matrix.cons_val_fin_one]
      exact (Real.exp_pos _).le
  sum_one := by
    rw [Fin.sum_univ_two]; simp

/-- The dilute record's entropy is at least `t·e^{-t}` (the excited branch's
    surprisal term alone). -/
theorem H_diluteDist_ge (t : ℝ) (ht : 0 ≤ t) :
    t * Real.exp (-t) ≤ H (diluteDist t ht) := by
  unfold H
  rw [Fin.sum_univ_two]
  have h0 : 0 ≤ Real.negMulLog ((diluteDist t ht).prob 0) :=
    Real.negMulLog_nonneg ((diluteDist t ht).nonneg 0) ((diluteDist t ht).prob_le_one 0)
  have h1 : Real.negMulLog ((diluteDist t ht).prob 1) = t * Real.exp (-t) := by
    change Real.negMulLog (Real.exp (-t)) = _
    rw [Real.negMulLog, Real.log_exp]; ring
  linarith

/-- The dilute record is nondegenerate for `t > 0`. -/
theorem H_diluteDist_pos (t : ℝ) (ht : 0 < t) : 0 < H (diluteDist t ht.le) :=
  lt_of_lt_of_le (mul_pos ht (Real.exp_pos _)) (H_diluteDist_ge t ht.le)

/-- `π² < 3.15² = 9.9225`. -/
theorem pi_sq_lt_9_9225 : Real.pi ^ 2 < 9.9225 := by
  have h := Real.pi_lt_d2
  have h0 := Real.pi_pos
  nlinarith

/-- **The regime hypothesis fails at the dilute record** `t = 40`:
    `H(p) ≥ 40·q > π²·q`. -/
theorem diluteDist_not_regime :
    ¬ (H (diluteDist 40 (by norm_num)) ≤
      Real.pi ^ 2 * (diluteDist 40 (by norm_num)).prob 1) := by
  have hH := H_diluteDist_ge 40 (by norm_num)
  have hq : (diluteDist 40 (by norm_num)).prob 1 = Real.exp (-40) := rfl
  rw [hq]
  have hpi := pi_sq_lt_9_9225
  have he := Real.exp_pos (-40 : ℝ)
  intro h
  nlinarith

/-- **THE CONTRAST, part 1 — IN-MODEL FAILURE.** `N` single-rail chords of
    length `R` (every model field holds, placeable as disjoint parallel chords),
    the dilute record `q = e^{-40}`: the δ = 0 objectivity CONCLUSION is FALSE,
    since `2·bek = 4π²qN < 39.7qN < 40qN ≤ N·H(p)`. So the single-rail regime
    hypothesis is load-bearing, and the model can fail. -/
theorem singleRail_dilute_breaks (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N (diluteDist 40 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 40 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy (diluteDist 40 (by norm_num)) (fun _ : Fin N => chordSingle R hR))) := by
  have hHpos := H_diluteDist_pos 40 (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hHpos 0 le_rfl (by norm_num), singleRailEnergy_eq]
  simp_rw [chordSingle_ω]
  change ¬ ((N : ℝ) * ((1 - 0) * H (diluteDist 40 (by norm_num))) ≤ _)
  have hH := H_diluteDist_ge 40 (by norm_num)
  have hq : (diluteDist 40 (by norm_num)).prob 1 = Real.exp (-40) := rfl
  rw [hq]
  unfold bekensteinBound
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (Real.exp (-40) * ((N : ℝ) * (Real.pi / R)))) =
      4 * Real.pi ^ 2 * Real.exp (-40) * N := by
    field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt_9_9225
  have he := Real.exp_pos (-40 : ℝ)
  intro h
  have : (N : ℝ) * (40 * Real.exp (-40)) ≤
      (N : ℝ) * ((1 - 0) * H (diluteDist 40 (by norm_num))) := by
    apply mul_le_mul_of_nonneg_left _ hNpos.le; linarith
  nlinarith [mul_pos hNpos he]

/-- **THE CONTRAST, part 2.** SAME geometry, SAME dilute record, dual-rail
    encoding: the conclusion HOLDS (for every carrier state, in particular the
    record's own). The every-state energy floor is what the single-rail encoding
    lacks. -/
theorem dualRail_dilute_holds (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH N (diluteDist 40 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 40 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R
        (dualRailEnergy (fun _ => diagonalDensityOperator (diluteDist 40 (by norm_num)))
          (fun _ : Fin N => chordDual R hR)) :=
  dualRail_objectivity N hN _ (H_diluteDist_pos 40 (by norm_num)) 0 le_rfl (by norm_num) R hR _ _

/-- **Leakage, dual-rail (MODIFIED model: segments of length `100R`, NOT inside
    the region).** Carriers in the record's own uniform state on modes 1 and 2
    of a `100R` segment: the δ = 0 conclusion is FALSE. The threshold is
    `ℓ > 6π²R / log 2 ≈ 85R`, so what this shows is that SOME length bound is
    load-bearing; `ℓ ≤ 2R` itself carries ≈ 42× slack, consistent with
    `dualRail_geometry_not_binding`. -/
theorem dualRail_leak_breaks (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (∑ _k : Fin N,
        energyExp (diagonalDensityOperator uniformTwo)
          (diagRealOp ![|(sinMode (100 * R) (by positivity) 0).k|,
                        |(sinMode (100 * R) (by positivity) 1).k|]))) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hH 0 le_rfl (by norm_num)]
  simp_rw [energyExp_diagonal, Fin.sum_univ_two, sinMode_abs_k]
  change ¬ ((N : ℝ) * ((1 - 0) * H uniformTwo) ≤ _)
  rw [H_uniformTwo]
  simp only [uniformTwo_prob, Matrix.cons_val_zero, Matrix.cons_val_one,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  push_cast
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * ((N : ℝ) * (1 / 2 * ((0 + 1) * Real.pi / (100 * R)) +
      1 / 2 * ((1 + 1) * Real.pi / (100 * R))))) = 6 * Real.pi ^ 2 / 100 * N := by
    field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt_9_9225
  have hl := Real.log_two_gt_d9
  intro h
  nlinarith

/-- **Leakage, single-rail (MODIFIED model: chords of length `40R`, which fit a
    region of radius `40R` but NOT the region of radius `R` the bound is
    claimed for).** Uniform record: the δ = 0 conclusion is FALSE. The threshold
    is `ℓ > 2π²R / log 2 ≈ 28.5R`. -/
theorem singleRail_leak_breaks (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy uniformTwo
        (fun _ : Fin N => chordSingle (40 * R) (by positivity)))) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hH 0 le_rfl (by norm_num), singleRailEnergy_eq]
  simp_rw [chordSingle_ω]
  change ¬ ((N : ℝ) * ((1 - 0) * H uniformTwo) ≤ _)
  rw [H_uniformTwo, uniformTwo_prob]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (40 * R))))) =
      Real.pi ^ 2 / 20 * N := by
    field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt_9_9225
  have hl := Real.log_two_gt_d9
  intro h
  nlinarith

/-! ## §H Disclosures, as theorems

The witness proves JOINT SATISFIABILITY of all six premises of the objectivity
theorem in a physical model. It does NOT show that geometry ever binds: on this
instance the trivial ceiling `R_δ ≤ N` already implies the conclusion. -/

/-- **REGIME DISCLOSURE (dual-rail).** The geometric bound never binds here:
    `N·(1-δ)·H(p) < 2·bek` for every `p`, every state and every `δ ≥ 0`, so
    `R_δ ≤ N` alone implies the conclusion of `dualRail_objectivity`. -/
theorem dualRail_geometry_not_binding (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (δ : ℝ) (hδ0 : 0 ≤ δ) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * ((1 - δ) * H p) < 2 * bekensteinBound R (dualRailEnergy ρ c) := by
  have h1 := hBek_dualRail R hR c ρ
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hHle := H_two_le_log_two p
  have hH0 := H_nonneg p
  have : (1 - δ) * H p ≤ Real.log 2 := by nlinarith
  nlinarith

/-- **REGIME DISCLOSURE (single-rail, uniform record).** With the record's own
    energy `½·Σω ≥ N·π/(4R)`, `2·bek ≥ π²N ≈ 9.9N > N·log 2 ≥ N·(1-δ)·H`, so
    again `R_δ ≤ N` alone implies the conclusion of
    `singleRail_objectivity_uniform`. -/
theorem singleRail_uniform_geometry_not_binding (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    (N : ℝ) * ((1 - δ) * H uniformTwo) <
      2 * bekensteinBound R (singleRailEnergy uniformTwo c) := by
  rw [singleRailEnergy_eq, H_uniformTwo, uniformTwo_prob]
  have hsum := sum_floor R _ (fun k => (c k).ω_ge)
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hkey : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (2 * R))))) =
      Real.pi ^ 2 * N := by
    field_simp
  have hmono : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / (2 * R))))) ≤
      2 * (2 * Real.pi * R * (1 / 2 * ∑ k, (c k).ω)) := by
    have : 0 ≤ 2 * Real.pi * R := by positivity
    nlinarith
  have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have h1 : (N : ℝ) * ((1 - δ) * Real.log 2) < Real.pi ^ 2 * N := by
    have : (1 - δ) * Real.log 2 < Real.pi ^ 2 := by nlinarith
    nlinarith
  unfold bekensteinBound
  linarith

/-- `hBek` on `N ≥ 1` diameter carriers forces the single-rail regime: the
    worst-case array already contains the whole condition. -/
theorem singleRail_regime_of_hBek_diameter (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R)
    (p : FinDist (Fin 2))
    (h : (N : ℝ) * H p ≤ bekensteinBound R
      (singleRailEnergy p (fun _ : Fin N => diameterSingle R hR))) :
    H p ≤ Real.pi ^ 2 * p.prob 1 := by
  rw [singleRailEnergy_eq] at h
  simp_rw [diameterSingle_ω] at h
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at h
  unfold bekensteinBound at h
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) =
      (Real.pi ^ 2 * p.prob 1) * N := by field_simp
  rw [hrhs, mul_comm] at h
  exact le_of_mul_le_mul_right h hNpos

/-- **REGIME DISCLOSURE (single-rail): the regime IS `hBek`, geometry-free.**
    For `N ≥ 1` carriers, `hBek` holds for EVERY array of single-rail resonators
    in the region iff `H p ≤ π²·p₁`. So `hBek_singleRail` and
    `singleRail_objectivity` restate the premise in a form with `R` cancelled;
    they do not derive it from independent physics. The derivation proper is
    the dual-rail one, whose every-state floor holds with no condition on `p`. -/
theorem singleRail_hBek_all_iff_regime (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R)
    (p : FinDist (Fin 2)) :
    (∀ c : Fin N → SingleRail R, (N : ℝ) * H p ≤ bekensteinBound R (singleRailEnergy p c)) ↔
      H p ≤ Real.pi ^ 2 * p.prob 1 :=
  ⟨fun h => singleRail_regime_of_hBek_diameter N hN R hR p (h _),
   fun hreg c => hBek_singleRail R hR c p hreg⟩

#check @Resonator.floor
#check @DualRail.energy_ge
#check @singleRailEnergy_eq
#check @hBek_dualRail
#check @hBek_dualRail_casimir
#check @hBek_singleRail_uniform_casimir
#check @hBek_singleRail
#check @dualRail_objectivity
#check @singleRail_objectivity
#check @singleRail_objectivity_uniform
#check @hBek_singleRail_gibbs
#check @singleRail_objectivity_corrected
#check @chordDual
#check @singleRail_dilute_breaks
#check @dualRail_dilute_holds
#check @dualRail_leak_breaks
#check @singleRail_leak_breaks
#check @dualRail_geometry_not_binding
#check @singleRail_uniform_geometry_not_binding
#check @singleRail_hBek_all_iff_regime

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.Resonator.floor
assert_no_sorry QuantumDarwinism.DualRail.energy_ge
assert_no_sorry QuantumDarwinism.singleRailEnergy_eq
assert_no_sorry QuantumDarwinism.hBek_dualRail
assert_no_sorry QuantumDarwinism.hBek_dualRail_casimir
assert_no_sorry QuantumDarwinism.hBek_singleRail_uniform_casimir
assert_no_sorry QuantumDarwinism.hBek_singleRail
assert_no_sorry QuantumDarwinism.dualRail_objectivity
assert_no_sorry QuantumDarwinism.dualRail_objectivity_record
assert_no_sorry QuantumDarwinism.singleRail_objectivity
assert_no_sorry QuantumDarwinism.singleRail_objectivity_uniform
assert_no_sorry QuantumDarwinism.hBek_singleRail_gibbs
assert_no_sorry QuantumDarwinism.singleRail_objectivity_corrected
assert_no_sorry QuantumDarwinism.chordDual
assert_no_sorry QuantumDarwinism.singleRail_dilute_breaks
assert_no_sorry QuantumDarwinism.dualRail_dilute_holds
assert_no_sorry QuantumDarwinism.dualRail_leak_breaks
assert_no_sorry QuantumDarwinism.singleRail_leak_breaks
assert_no_sorry QuantumDarwinism.dualRail_geometry_not_binding
assert_no_sorry QuantumDarwinism.singleRail_uniform_geometry_not_binding
assert_no_sorry QuantumDarwinism.singleRail_hBek_all_iff_regime
assert_no_sorry QuantumDarwinism.diluteDist_not_regime
assert_no_sorry QuantumDarwinism.gibbs_correction_small
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the witness routes around every project axiom.
-- (The ROOT PhysProof.lean re-asserts the headline set: a guard only reads
-- its own file's import closure.)
namespace PhysProof.QuantumDarwinism
assert_pure_kernel Resonator.floor
assert_pure_kernel hBek_dualRail
assert_pure_kernel hBek_dualRail_casimir
assert_pure_kernel hBek_singleRail_uniform_casimir
assert_pure_kernel hBek_singleRail
assert_pure_kernel dualRail_objectivity
assert_pure_kernel singleRail_objectivity
assert_pure_kernel singleRail_objectivity_uniform
assert_pure_kernel singleRail_objectivity_corrected
assert_pure_kernel singleRail_dilute_breaks
assert_pure_kernel dualRail_dilute_holds
assert_pure_kernel dualRail_leak_breaks
assert_pure_kernel singleRail_leak_breaks
assert_pure_kernel dualRail_geometry_not_binding
assert_pure_kernel singleRail_uniform_geometry_not_binding
assert_pure_kernel singleRail_hBek_all_iff_regime
assert_pure_kernel diluteDist_not_regime
assert_pure_kernel gibbs_correction_small
end PhysProof.QuantumDarwinism
-- ============================================================
