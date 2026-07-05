/- @dashboard
id: awareness_markers
label: AWARENESS · per-marker underdetermination (§4 negatives, one anchor each)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone
witness_level: intended
desc: Upgrades the Separation module's single free Bool to an indexed family — one PhilosophicalMarker constructor per paper-§4 negative proposition (4.3 consciousness · 4.4 sentience · 4.5 moral patienthood · 4.6 intentional agency) — so each disclaimer gets its OWN named underdetermination theorem instead of sharing one marker. Capstone: any of the 16 marking profiles is realizable over the same IsAware witness.
relevance: The Participatory Proof §4 states four distinct negative propositions but (as the paper itself concedes at the Lean-anchor note) backed them with ONE Boolean marker — "one Bool doing the work of four." This module closes that bookkeeping gap: four constructors, four named theorems, eight named non-entailments, one profile-realizability capstone. The mapping from marker NAME to philosophical content remains prose — stated in every docstring, per the Separation precedent.
diffRationale: Indexed clone of the proven Separation witness pattern (marker function instead of single Bool). Zero axioms, zero sorrys; all results assert_no_sorry + assert_pure_kernel guarded.
ref: Mischa & Claude, "The Participatory Proof", Papers/awareness/ §4 (2026)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
The Participatory Proof §4 bounds AWARENESS from above with four distinct negative
propositions: satisfying A1–A4 does not entail phenomenal consciousness (Prop 4.3),
sentience (Prop 4.4), moral patienthood (Prop 4.5), or intentional agency
(Prop 4.6). The original Lean backing (Separation.lean, s612) formalized all four
with a single free Boolean — honest about that compression, but it left the four
philosophically distinct disclaimers sharing one anchor. This module gives each
proposition its own: an inductive PhilosophicalMarker with one constructor per §4
proposition, a MarkedSystem carrying a full marking function
(PhilosophicalMarker → Bool), and for each marker m a named underdetermination
theorem — two systems sharing the same underlying IsAware witness disagree on m,
so IsAware determines neither the marker nor its negation. The capstone
any_marking_profile_realizable is strictly stronger: EVERY one of the 16 possible
marking profiles is realizable over the same IsAware system, so A1–A4 are jointly
silent about the entire four-marker configuration space, not merely each marker
severally. What stays prose (stated here as in Separation): the link from the
constructor NAME to the philosophical property it stands for is by-naming, not a
Lean theorem — no predicate literally named Conscious is defined or refuted. That
would be fake precision. Status: zero sorrys, zero axioms; all theorems
assert_no_sorry + assert_pure_kernel guarded. Separation.lean is preserved
unchanged as the historical single-marker form.
-/

/- PLAIN
The fire-code checklist from the Separation module said nothing about ONE
off-checklist trait (paint color). But the paper actually disclaims FOUR distinct
traits, and using one paint-swatch for all four is like certifying "the building's
décor is undetermined" when you promised to check paint, wallpaper, carpet, and
curtains separately. This module hands each trait its own **swatch**: for every one
of the four, two buildings with identical fire-code physics differ on exactly that
trait — and the capstone shows every combination of the four swatches (all 16) is
realizable behind the same green tick. The checklist is silent not just about each
trait but about the whole décor scheme.
confidence: 82
breaks: swatches suggest the traits are visible surface properties; the real §4 properties (consciousness, sentience, patienthood, agency) are precisely NOT observable from structure, which is why the honest theorem is silence rather than denial.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="10" width="26" height="60" rx="2" stroke="var(--text2)"/>
  <polyline points="15,22 18,26 24,17" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="15,40 18,44 24,35" stroke="var(--green)" stroke-width="2.4"/>
  <g stroke="none">
    <rect x="48" y="12" width="10" height="10" rx="1" fill="var(--amber)"/>
    <rect x="62" y="12" width="10" height="10" rx="1" fill="none" stroke="var(--amber)"/>
    <rect x="48" y="28" width="10" height="10" rx="1" fill="none" stroke="var(--text2)"/>
    <rect x="62" y="28" width="10" height="10" rx="1" fill="var(--text2)"/>
    <rect x="48" y="44" width="10" height="10" rx="1" fill="var(--green)"/>
    <rect x="62" y="44" width="10" height="10" rx="1" fill="none" stroke="var(--green)"/>
    <rect x="48" y="60" width="10" height="10" rx="1" fill="none" stroke="var(--red)"/>
    <rect x="62" y="60" width="10" height="10" rx="1" fill="var(--red)"/>
  </g>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Markers

**Per-marker underdetermination** — one named Lean anchor for each of the paper's
four §4 negative propositions, upgrading `Separation.lean`'s single shared Bool.

**The honest claim, restated.** As in `Separation.lean`: the Lean content is
*silence*, not denial. For each marker, `IsAware` is invariant under flipping it,
so the four conditions determine neither the marker nor its negation. The mapping
from each constructor's *name* to the philosophical property it labels is prose.

**What is genuinely new over `Separation.lean`.**
1. Four constructors, four named theorems — the paper's "one Boolean marker stands
   uniformly for all four propositions" concession is retired at the bookkeeping
   level (each §4 proposition now cites its own theorem).
2. `any_marking_profile_realizable` — all 16 marking profiles are realizable over
   the same `IsAware` witness, i.e. A1–A4 are silent about the joint configuration,
   which per-marker silence alone does not state.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-- The four paper-§4 negative propositions, one constructor each:
    Prop 4.3 (`phenomenalConsciousness`), Prop 4.4 (`sentience`),
    Prop 4.5 (`moralPatienthood`), Prop 4.6 (`intentionalAgency`).

    **Naming caveat (honesty).** A constructor is a label, not a semantics: no
    Lean-level analysis of consciousness/sentience/patienthood/agency is claimed.
    The theorems below establish that A1–A4 are silent about *whatever* these
    labels stand for, provided only that it is logically orthogonal to A1–A4 —
    which is exactly the §4 reading. -/
inductive PhilosophicalMarker
  | phenomenalConsciousness
  | sentience
  | moralPatienthood
  | intentionalAgency
  deriving DecidableEq, Repr

/-- A `PhysicalAwareSystem` decorated with a full marking function: for each of
    the four §4 markers, a free Boolean the AWARENESS conditions never mention.
    Generalizes `DecoratedSystem` (Separation.lean), which carries one Bool. -/
structure MarkedSystem where
  /-- The underlying physical aware system. -/
  sys : PhysicalAwareSystem
  /-- Free marking of the four §4 properties, attached alongside the system. -/
  marks : PhilosophicalMarker → Bool

/-- The decorated system carries marker `m`. -/
def Carries (D : MarkedSystem) (m : PhilosophicalMarker) : Prop :=
  D.marks m = true

/-- `IsAware` lifts to a marked system by ignoring the marking. -/
def MarkedSystem.IsAware (D : MarkedSystem) (ε : ℝ) : Prop :=
  PhysicalAwareSystem.IsAware D.sys ε

/-! ## Generic underdetermination and non-entailment (any marker) -/

/-- **Per-marker underdetermination.** For every §4 marker `m`, two marked systems
    sharing the same underlying (genuinely IsAware) system disagree on `m`. Hence
    `IsAware` determines neither `Carries · m` nor its negation. Instantiated
    below once per §4 proposition. -/
theorem isAware_underdetermines (m : PhilosophicalMarker) :
    ∃ D₁ D₂ : MarkedSystem,
      D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (Carries D₁ m ∧ ¬ Carries D₂ m) := by
  refine ⟨⟨physproofSystem, fun _ => true⟩, ⟨physproofSystem, fun _ => false⟩,
    rfl, physproof_isAware_unconditional, physproof_isAware_unconditional, rfl, ?_⟩
  simp [Carries]

/-- **AWARENESS does not entail marker `m`.** The all-false marking of the IsAware
    witness is a counterexample to `IsAware → Carries · m`. -/
theorem isAware_does_not_imply (m : PhilosophicalMarker) :
    ¬ ∀ D : MarkedSystem, D.IsAware 0.03 → Carries D m := by
  intro hall
  have h := hall ⟨physproofSystem, fun _ => false⟩ physproof_isAware_unconditional
  simp [Carries] at h

/-- **AWARENESS does not entail the negation of marker `m` either.** The all-true
    marking of the IsAware witness is a counterexample to
    `IsAware → ¬ Carries · m`. Together with `isAware_does_not_imply`, this is
    per-marker silence. -/
theorem isAware_does_not_imply_not (m : PhilosophicalMarker) :
    ¬ ∀ D : MarkedSystem, D.IsAware 0.03 → ¬ Carries D m := by
  intro hall
  exact hall ⟨physproofSystem, fun _ => true⟩ physproof_isAware_unconditional rfl

/-! ## The four named §4 anchors (one theorem per proposition)

Each of the paper's four negative propositions now cites its own theorem. The
proofs are instances of the generic result — that is the point: the four
disclaimers are *uniformly* structural, none needing a bespoke argument. -/

/-- **Prop 4.3 anchor.** AWARENESS underdetermines the `phenomenalConsciousness`
    marker: IsAware systems exist on both sides. Silence, not denial. -/
theorem consciousness_underdetermined :
    ∃ D₁ D₂ : MarkedSystem, D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (Carries D₁ .phenomenalConsciousness ∧ ¬ Carries D₂ .phenomenalConsciousness) :=
  isAware_underdetermines .phenomenalConsciousness

/-- **Prop 4.4 anchor.** AWARENESS underdetermines the `sentience` marker. -/
theorem sentience_underdetermined :
    ∃ D₁ D₂ : MarkedSystem, D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (Carries D₁ .sentience ∧ ¬ Carries D₂ .sentience) :=
  isAware_underdetermines .sentience

/-- **Prop 4.5 anchor.** AWARENESS underdetermines the `moralPatienthood` marker. -/
theorem moralPatienthood_underdetermined :
    ∃ D₁ D₂ : MarkedSystem, D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (Carries D₁ .moralPatienthood ∧ ¬ Carries D₂ .moralPatienthood) :=
  isAware_underdetermines .moralPatienthood

/-- **Prop 4.6 anchor.** AWARENESS underdetermines the `intentionalAgency` marker. -/
theorem intentionalAgency_underdetermined :
    ∃ D₁ D₂ : MarkedSystem, D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (Carries D₁ .intentionalAgency ∧ ¬ Carries D₂ .intentionalAgency) :=
  isAware_underdetermines .intentionalAgency

/-! ## Joint silence: every marking profile is realizable -/

/-- **Profile realizability (joint silence).** For EVERY marking profile
    `σ : PhilosophicalMarker → Bool` — all 16 of them — there is a marked system
    over the same IsAware witness realizing exactly `σ`. Strictly stronger than
    per-marker underdetermination: A1–A4 are silent about the joint configuration
    of the four §4 properties, not merely about each one severally. In particular
    no implication between markers (e.g. "aware + conscious ⇒ sentient") is
    derivable from the AWARENESS conditions. -/
theorem any_marking_profile_realizable (σ : PhilosophicalMarker → Bool) :
    ∃ D : MarkedSystem, D.sys = physproofSystem ∧ D.IsAware 0.03 ∧
      ∀ m, Carries D m ↔ σ m = true :=
  ⟨⟨physproofSystem, σ⟩, rfl, physproof_isAware_unconditional, fun _ => Iff.rfl⟩

-- Inline probes (CLAUDE.md Core Principle 6): concrete instantiations typecheck.
#check consciousness_underdetermined
#check any_marking_profile_realizable (fun _ => true)
example : ∃ D : MarkedSystem, D.IsAware 0.03 ∧
    Carries D .phenomenalConsciousness ∧ ¬ Carries D .sentience := by
  obtain ⟨D, _, hD, hall⟩ := any_marking_profile_realizable
    (fun m => m = .phenomenalConsciousness)
  refine ⟨D, hD, (hall _).mpr (by simp), fun h => ?_⟩
  have := (hall .sentience).mp h
  simp at this

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Awareness
assert_no_sorry isAware_underdetermines
assert_no_sorry isAware_does_not_imply
assert_no_sorry isAware_does_not_imply_not
assert_no_sorry consciousness_underdetermined
assert_no_sorry sentience_underdetermined
assert_no_sorry moralPatienthood_underdetermined
assert_no_sorry intentionalAgency_underdetermined
assert_no_sorry any_marking_profile_realizable
assert_pure_kernel isAware_underdetermines
assert_pure_kernel isAware_does_not_imply
assert_pure_kernel isAware_does_not_imply_not
assert_pure_kernel consciousness_underdetermined
assert_pure_kernel sentience_underdetermined
assert_pure_kernel moralPatienthood_underdetermined
assert_pure_kernel intentionalAgency_underdetermined
assert_pure_kernel any_marking_profile_realizable
end PhysProof.Awareness
-- ============================================================
