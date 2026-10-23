/- @dashboard
id: wheeler_thermodynamics
label: Wheeler — Thermodynamic & Holographic Limits (7-refutation, 23, 47)
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy: wheeler_basic, margolus_levitin_foundations
desc: Wheeler metaphor 7's "infinite power / sophistication" refuted by physics. Genuine kernel wheeler_finite_energy_bounds_orthogonalization_time — derived from the project's Margolus-Levitin bound, a finite-energy system needs time ≥ πℏ/(2⟨E⟩) to reach an orthogonal (distinguishable) state, so its operation rate is finite. Pure kernel since 2026-10-22, when margolus_levitin_action_lower_bound_axiom became a theorem (historical name retained). Landauer's erasure cost (metaphor 23 hierarchy of cost) and the Bekenstein/holographic memory bound (metaphor 47 centralized/bounded) are reuse-cited from ThermoTriangle and BekensteinBousso.
relevance: Metaphor 7 imagines a computer of "infinite … power, … sophistication". Physics says no: the Margolus-Levitin theorem caps the rate of distinct-state transitions at 2⟨E⟩/(πℏ) for finite mean energy, Landauer caps the efficiency of erasure at kT ln 2 per bit, and the Bekenstein/holographic bound caps the memory of a bounded region by its area. The universe-as-computer has finite, calculable resources — the quantitative core of Lloyd's "computational capacity of the universe".
ref: Wheeler metaphor 7; Margolus-Levitin (1998); Landauer (1961); Bekenstein (1981); Lloyd (2000, 2002)
links:
  - Margolus-Levitin theorem (Wikipedia) | https://en.wikipedia.org/wiki/Margolus%E2%80%93Levitin_theorem | wiki
  - Limits of computation (Wikipedia) | https://en.wikipedia.org/wiki/Limits_of_computation | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This file formalizes the physical refutation of Wheeler's metaphor 7 — the picture of the universe as a computer of "infinite power and sophistication" — by showing that any finite-energy quantum system has a hard, finite ceiling on how fast it can compute. The accessible point is simple: to take a distinguishable computational "next step," a system must evolve into a state orthogonal to its starting one, and quantum mechanics charges a minimum time for that. The genuine new kernel, theorem wheeler_finite_energy_bounds_orthogonalization_time, states that for any OrthogonalizingEvolution the duration is at least piHbarHalfJouleSeconds divided by the mean energy, i.e. the Margolus–Levitin bound τ ≥ πℏ/(2⟨E⟩); a companion, wheeler_orthogonalization_time_pos, records that this minimum time is strictly positive, so the operation rate 2⟨E⟩/(πℏ) is finite. The proof is a short derivation (div_le_iff₀ plus linarith) from the project's margolus_levitin_action_lower_bound, following Margolus–Levitin (1998), Landauer (1961), Bekenstein (1981), and Lloyd's computational-capacity work. The empirical thread is real: Landauer's kT ln 2 erasure floor (confirmed by Bérut 2012, Jun 2014) and the Bekenstein/holographic memory bound are reuse-cited from ThermoTriangle and BekensteinBousso rather than re-proved here. On status, the file contains zero sorrys and zero local axiom declarations; both theorems are pure kernel since 2026-10-22, when margolus_levitin_action_lower_bound_axiom (historical name retained) became a theorem proved from a spectral probability measure, and they are guarded by assert_pure_kernel. The remaining premise is the realization step: that a physical process is an OrthogonalizingEvolution at all. The stated formalization gap is that the bound covers only orthogonalizing steps.
-/

/- PLAIN
Think of a clock whose ticks are the only moments where something genuinely new can happen — each tick a quarter-turn into a state that is perpendicular, and so perfectly distinguishable, from where it started. Every tick costs a minimum amount of time set by how much energy you have to spend. This file proves, via the **Margolus–Levitin bound**, that no matter how cleverly it is built, a machine running on finite energy can tick only so fast: there is no finite-energy clock that strikes infinitely many distinct times per second, refuting the dream of a computer of 'infinite power.'
confidence: 74
breaks: the 'tick'/quarter-turn really stands for a quantum state becoming orthogonal, so the bound limits only those distinguishing steps and not every physical process — and whether a given physical process is such an orthogonalizing evolution (the realization premise) is decided by physics, not by the kernel.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="26" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="40" y2="18" stroke="var(--text2)"/>
  <circle cx="40" cy="15" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="62" y2="40" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="64" cy="40" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <path d="M40 24 A16 16 0 0 1 56 40" stroke="var(--green)"/>
  <line x1="40" y1="66" x2="40" y2="61" stroke="var(--text2)"/>
  <line x1="14" y1="40" x2="19" y2="40" stroke="var(--text2)"/>
  <line x1="49" y1="22" x2="55" y2="28" stroke="var(--amber)"/>
  <line x1="55" y1="22" x2="49" y2="28" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin
import Mathlib.Util.AssertNoSorry

/-!
# Wheeler cluster E — thermodynamic & holographic limits (7-refutation, 23, 47)

Wheeler's metaphor 7 imagines the universe as a computer "of infinite size,
complexity, ... power, ... sophistication ...". Modern physics answers metaphor 7
with hard, *finite* ceilings — and that refutation is the honest formal content of
this cluster.

The genuine new kernel here is the **Margolus–Levitin operation-rate ceiling**:

* `wheeler_finite_energy_bounds_orthogonalization_time` — a quantum system with
  finite mean energy `⟨E⟩` above its ground state needs *time at least*
  `πℏ / (2⟨E⟩)` to evolve to an orthogonal (perfectly distinguishable, i.e.
  computationally "next") state. So a finite-energy computer cannot perform
  infinitely many distinct operations per second: its rate is bounded by
  `2⟨E⟩/(πℏ)`. `wheeler_orthogonalization_time_pos` records that this minimum time
  is strictly positive — there is no "infinite power".

This theorem is **derived honestly** from the project's
`margolus_levitin_action_lower_bound`. Until 2026-10-22 that bound rested on the
named physical axiom `margolus_levitin_action_lower_bound_axiom` and this theorem
was axiom-discharged, guarded only by `assert_no_sorry`. The bound is now a theorem
(same name, same statement, proved in `MathLibDebt.lean` from the spectral
construction in `Analysis/MargolusLevitinBound.lean`), so `#print axioms` on this
theorem shows only Lean's three standard axioms and it is guarded with
`assert_pure_kernel` below.

**Reuse-cited (proved elsewhere, embedded in the essay from their home modules):**

* metaphor 23 (hierarchy of laws/cost) and the erasure floor — Landauer's
  `kT ln 2`, experimentally confirmed (Bérut 2012, Jun 2014), lives in
  `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean`
  (`landauer_jun_szilard_normalized_agree`);
* metaphor 47 (centralized/bounded) and the memory ceiling — the Bekenstein bound
  and its `S = A/4` saturation live in
  `PhysProof/Foundations/Holography/BekensteinBousso.lean`
  (`canonicalTriangle_saturation_equals_one`).

**FORMALIZATION GAP.** `wheeler_finite_energy_bounds_orthogonalization_time` is a
statement about an abstract `OrthogonalizingEvolution` carrier. Since 2026-10-22 the
Margolus–Levitin bound on that carrier is itself proved from the spectral construction
(`Analysis/MargolusLevitinBound.lean`); what remains a premise is the realization step,
that a physical process is such an evolution. It bounds the rate of *orthogonalizing* steps, which
is a specific notion of "operation"; it does not bound all conceivable physical
processes. It says the universe-as-computer is finite *given* quantum mechanics
and a finite energy budget — not that the universe *is* a computer. -/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

open PhysProof.Axioms InformationThermodynamics

/-- **Metaphor 7 refutation — finite energy ⇒ finite operation rate.** For any
orthogonalizing quantum evolution, the time to reach an orthogonal state is bounded
*below* by `πℏ / (2⟨E⟩)`:

    τ  ≥  piHbarHalfJouleSeconds / ⟨E⟩.

Equivalently the rate of distinct-state ("next computational state") transitions is
bounded *above* by `2⟨E⟩/(πℏ)`. A finite-energy computer therefore cannot have the
"infinite ... power" of Wheeler's metaphor 7: every distinguishing step costs a
fixed minimum of time set by the available energy.

Derived from `margolus_levitin_action_lower_bound` by dividing the action bound
`⟨E⟩·τ ≥ πℏ/2` through by the (strictly positive) mean energy.

AXIOM NOTE: until 2026-10-22 this was `axiom-discharged` against
`margolus_levitin_action_lower_bound_axiom`; that name is now a theorem, so this
theorem is pure kernel (guarded below); see the module docstring. -/
theorem wheeler_finite_energy_bounds_orthogonalization_time (e : OrthogonalizingEvolution) :
    piHbarHalfJouleSeconds / e.meanEnergyJoules ≤ e.durationSeconds := by
  have hE := e.meanEnergyJoules_pos
  have h := margolus_levitin_action_lower_bound e
  rw [div_le_iff₀ hE]
  linarith [h, mul_comm e.meanEnergyJoules e.durationSeconds]

/-- **Metaphor 7 refutation — the minimum operation time is strictly positive.**
The Margolus–Levitin lower bound on orthogonalization time, `πℏ/(2⟨E⟩)`, is
strictly positive for any finite mean energy — so the operation rate is strictly
finite. There is no infinite-speed computer at finite energy. -/
theorem wheeler_orthogonalization_time_pos (e : OrthogonalizingEvolution) :
    0 < piHbarHalfJouleSeconds / e.meanEnergyJoules :=
  div_pos piHbarHalfJouleSeconds_pos e.meanEnergyJoules_pos

#check @wheeler_finite_energy_bounds_orthogonalization_time
#check @wheeler_orthogonalization_time_pos

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guard. Until 2026-10-22 this kernel rested on the physical
-- Margolus-Levitin axiom and could only be guarded with `assert_no_sorry`. The
-- bound is now a theorem (`MathLibDebt.lean`, historical name retained), so the
-- strict kernel guard holds and is pinned as a build invariant.
namespace PhysProof.Wheeler
assert_no_sorry wheeler_finite_energy_bounds_orthogonalization_time
assert_no_sorry wheeler_orthogonalization_time_pos
assert_pure_kernel wheeler_finite_energy_bounds_orthogonalization_time
assert_pure_kernel wheeler_orthogonalization_time_pos
end PhysProof.Wheeler
-- ============================================================
