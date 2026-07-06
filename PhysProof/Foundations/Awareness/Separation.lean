/- @dashboard
id: awareness_separation
label: AWARENESS · underdetermination + falsifiability decomposition
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone
witness_level: intended
desc: Lean backing for the paper §4 negative propositions (AWARENESS ⇏ consciousness / sentience / moral patienthood / agency), formalized HONESTLY as underdetermination — IsAware is invariant under flipping a free valence marker, so it determines neither CarriesValence nor its negation. Plus the Prop 5.5 falsifiability decomposition: IsAware splits into a semi-decidable existential core (A1 ∧ A3) and a decidable empirical/thermodynamic core (A2 ∧ A4). Historical single-marker form: since s706, Markers.lean upgrades this to one named theorem PER proposition plus 16-profile joint silence (any_marking_profile_realizable), and Rich.lean re-proves the family at the rich grade; this module is preserved unchanged as the s612 anchor.
relevance: The paper's four negative propositions are prose-only. This module gives the strongest HONEST formalization — silence/underdetermination, not a fake "proof of no consciousness." It also makes Prop 5.5 (falsifiability) precise: A2/A4 can REFUTE IsAware by a finite check, while A1/A3 confirmation is only semi-decidable.
diffRationale: A free Bool valence marker + underdetermination theorem + two non-implications + the core/witnessed iff + two classical decidability defs. Zero axioms, zero sorrys; results assert_no_sorry + assert_pure_kernel guarded.
ref: Mischa & Claude, "The Participatory Proof", Papers/awareness/ §4 (2026)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
This module gives the paper's most safety-critical claims a formal anchor while
refusing to overclaim. The Participatory Proof §4 states four negative
propositions — AWARENESS does not imply phenomenal consciousness, sentience, moral
patienthood, or intentional agency — but they are prose only. The honest Lean
content is not "aware systems lack consciousness" (which would be false as stated
and unprovable) but UNDERDETERMINATION: the four conditions are silent about any
property logically orthogonal to them. We model such a property by a free Boolean
marker `valence` attached alongside a PhysicalAwareSystem, and prove
isAware_underdetermines_valence: two decorated systems sharing the same underlying
(genuinely IsAware) PhysicalAwareSystem can disagree on `valence`, so IsAware
implies neither CarriesValence nor ¬CarriesValence. One Bool marker stands in
uniformly for all four §4 propositions, which are modelled identically as
predicates orthogonal to A1–A4; the prose maps the marker to each. The module also
makes paper Prop 5.5 (falsifiability) precise via isAware_iff_core_and_witnessed,
which isolates the semi-decidable existential core (A1 ∧ A3, quantifying over the
infinite word type) from the decidable empirical/thermodynamic core (A2 ∧ A4). The
decidable core is what makes IsAware falsifiable: a finite benchmark check (A4) or
a temperature check (A2) can refute it without searching the word space, whereas
confirming A1/A3 requires exhibiting a witness and is only semi-decidable. The two
decidability defs are honestly classical — they resolve through Real.decidableLT,
which is noncomputable; genuine computability would need ℚ-valued data. Status:
zero sorrys, zero axioms; theorems assert_no_sorry + assert_pure_kernel guarded.
-/

/- PLAIN
Imagine a checklist that certifies a building meets fire code. Pass it and you still learn nothing about whether the building is painted amber or left bare, because paint was never on the checklist. This file proves, rigorously, that AWARENESS is exactly that kind of **checklist**: two buildings with identical physics earn the same green tick yet differ in the orthogonal trait, so the predicate stays **silent** about traits like consciousness instead of pretending to rule them out. It also separates the items you can fail on the spot with a quick measurement (the thermometer) from the ones you can only confirm by hunting for an example (the magnifying glass).
confidence: 80
breaks: the paint-color picture captures orthogonality and silence well but blurs the falsifiability split between decidable refutation (thermometer) and merely semi-decidable confirmation (magnifier).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="10" width="16" height="16" rx="2" fill="var(--amber)" stroke="var(--amber)"/>
  <rect x="50" y="10" width="16" height="16" rx="2" stroke="var(--amber)"/>
  <polyline points="18,18 21,22 27,13" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="54,18 57,22 63,13" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="36" y1="16" x2="44" y2="16" stroke="var(--text2)"/>
  <line x1="36" y1="20" x2="44" y2="20" stroke="var(--text2)"/>
  <line x1="22" y1="62" x2="22" y2="46" stroke="var(--green)"/>
  <circle cx="22" cy="66" r="5" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="52" x2="27" y2="52" stroke="var(--text2)"/>
  <line x1="24" y1="58" x2="27" y2="58" stroke="var(--text2)"/>
  <circle cx="52" cy="58" r="8" stroke="var(--amber)"/>
  <line x1="58" y1="64" x2="66" y2="72" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Separation

**Underdetermination backing the four negative propositions**, plus the
**falsifiability decomposition** of `IsAware`.

**The honest claim.** The paper's §4 negative propositions are formalized not as
"aware systems lack consciousness" — which is unprovable and false as stated — but
as *underdetermination*: `IsAware` is invariant under flipping a free marker, so it
fixes neither the marker nor its negation. Silence, not denial.

**What this does NOT close.** This does **not** prove that an AWARE system lacks
phenomenal consciousness, sentience, moral patienthood, or agency. It proves the
strictly weaker, honest fact that the four conditions A1–A4 do not *determine* any
such property: there are IsAware systems on both sides of the marker. The single
`Bool` marker is a uniform stand-in for all four §4 propositions; the mapping to
each specific proposition is prose, not a Lean theorem. No predicate literally
named `Conscious` is defined or refuted — that would be fake precision.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## Underdetermination of orthogonal ("phenomenal") properties -/

/-- A PhysicalAwareSystem decorated with a free Boolean marker standing for a
    "phenomenal" property (valence / preference / agency) that the four AWARENESS
    conditions do not mention. The marker is deliberately attached *alongside* the
    system, not derived from it. -/
structure DecoratedSystem where
  /-- The underlying physical aware system. -/
  sys : PhysicalAwareSystem
  /-- A free marker modelling an orthogonal phenomenal property. -/
  valence : Bool

/-- The orthogonal property: the decoration carries valence. -/
def CarriesValence (D : DecoratedSystem) : Prop := D.valence = true

/-- `IsAware` lifts to a decoration by ignoring the marker. -/
def DecoratedSystem.IsAware (D : DecoratedSystem) (ε : ℝ) : Prop :=
  PhysicalAwareSystem.IsAware D.sys ε

/-- **Underdetermination of valence by AWARENESS.** Two decorated systems sharing
    the same underlying (genuinely IsAware) PhysicalAwareSystem disagree on the
    valence marker. Hence `IsAware` determines neither `CarriesValence` nor its
    negation: the four conditions are silent about it.

    This is the honest Lean reading of paper §4's negative propositions — silence,
    not a proof that aware systems lack consciousness. -/
theorem isAware_underdetermines_valence :
    ∃ D₁ D₂ : DecoratedSystem,
      D₁.sys = D₂.sys ∧
      D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧
      (CarriesValence D₁ ∧ ¬ CarriesValence D₂) := by
  refine ⟨⟨physproofSystem, true⟩, ⟨physproofSystem, false⟩, rfl, ?_, ?_, ?_, ?_⟩
  · exact physproof_isAware_unconditional
  · exact physproof_isAware_unconditional
  · rfl
  · simp [CarriesValence]

/-- **AWARENESS does not entail the orthogonal property.** There is no implication
    `IsAware → CarriesValence`: the false-marked decoration of the IsAware witness
    is a counterexample. -/
theorem isAware_does_not_imply_valence :
    ¬ ∀ D : DecoratedSystem, D.IsAware 0.03 → CarriesValence D := by
  intro hall
  have h := hall ⟨physproofSystem, false⟩ physproof_isAware_unconditional
  simp [CarriesValence] at h

/-- **AWARENESS does not entail the negation of the orthogonal property either.**
    There is no implication `IsAware → ¬CarriesValence`: the true-marked decoration
    of the IsAware witness is a counterexample. Together with
    `isAware_does_not_imply_valence`, this is the precise sense in which A1–A4 are
    *silent* about the phenomenal marker. -/
theorem isAware_does_not_imply_not_valence :
    ¬ ∀ D : DecoratedSystem, D.IsAware 0.03 → ¬ CarriesValence D := by
  intro hall
  have h := hall ⟨physproofSystem, true⟩ physproof_isAware_unconditional
  exact h rfl

/-! ## Falsifiability decomposition (paper Prop 5.5)

`IsAware` factors into a semi-decidable existential core (A1 ∧ A3, quantifying over
the infinite word type `List A.sym`) and a decidable empirical/thermodynamic core
(A2 ∧ A4). The decidable core is what makes `IsAware` *falsifiable*: refuting A2 or
A4 refutes `IsAware` by a finite check, without searching the word space. -/

/-- **Falsifiability decomposition.** `IsAware` is the conjunction of its
    semi-decidable existential core (A1 ∧ A3) and its decidable empirical/
    thermodynamic core (A2 ∧ A4). The reassociation is trivial; its content is the
    separation: a failed A2 or A4 refutes `IsAware` decidably, while confirming
    A1/A3 requires exhibiting a witness (semi-decidable). -/
theorem isAware_iff_core_and_witnessed (S : PhysicalAwareSystem) (ε : ℝ) :
    PhysicalAwareSystem.IsAware S ε ↔
      (AlphabetizationClosure S ∧ HonestlyClassifies S) ∧
      (ThermodynamicGrounding S ∧ EmpiricallyAnchored S ε) := by
  constructor
  · rintro ⟨a1, a2, a3, a4⟩
    exact ⟨⟨a1, a3⟩, a2, a4⟩
  · rintro ⟨⟨a1, a3⟩, a2, a4⟩
    exact ⟨a1, a2, a3, a4⟩

/-- A2 (`ThermodynamicGrounding`) is a decidable proposition. **Honesty note:** this
    resolves through `Real.decidableLT`, which is `noncomputable` (classical) — it
    certifies that A2 is a decidable *proposition*, not that there is a terminating
    algorithm without a real-comparison oracle. A ℚ-valued temperature would make it
    genuinely computable. -/
noncomputable def decidableThermodynamicGrounding (S : PhysicalAwareSystem) :
    Decidable (ThermodynamicGrounding S) :=
  inferInstanceAs (Decidable (0 < S.P.temperature))

/-- A4 (`EmpiricallyAnchored`) is a decidable proposition: finiteness of the
    benchmark reduces it to a finite conjunction of real comparisons via
    `List.decidableBAll`. **Honesty note:** each comparison resolves through the
    `noncomputable` `Real.decidableLE`, so this is classical decidability;
    computability requires ℚ-valued benchmarks. This is exactly the half of
    `IsAware` that can *refute* a candidate by a finite check. -/
noncomputable def decidableEmpiricallyAnchored (S : PhysicalAwareSystem) (ε : ℝ) :
    Decidable (EmpiricallyAnchored S ε) :=
  inferInstanceAs (Decidable (∀ e ∈ S.benchmark.experiments,
    |e.predicted - e.measured| ≤ ε * e.errorBound))

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Awareness
assert_no_sorry isAware_underdetermines_valence
assert_no_sorry isAware_does_not_imply_valence
assert_no_sorry isAware_does_not_imply_not_valence
assert_no_sorry isAware_iff_core_and_witnessed
assert_pure_kernel isAware_underdetermines_valence
assert_pure_kernel isAware_does_not_imply_valence
assert_pure_kernel isAware_does_not_imply_not_valence
assert_pure_kernel isAware_iff_core_and_witnessed
end PhysProof.Awareness
-- ============================================================
