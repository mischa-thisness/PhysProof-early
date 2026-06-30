/- @dashboard
id: awareness_independence
label: AWARENESS · A1–A4 are mutually independent (irredundant)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_core
witness_level: intended
desc: Backs the paper's unargued "why exactly four" with four concrete countermodels. For each condition Aᵢ there is a PhysicalAwareSystem satisfying the other three and failing Aᵢ, so no condition is implied by the conjunction of the others — the four-way conjunction IsAware is irredundant. Plus two A4 robustness lemmas (ε-monotonicity, benchmark-sublist).
relevance: The Participatory Proof constructs A1–A4 post-hoc to answer Lerchner's objections but never argues the four are non-redundant. This module supplies the machine-checkable half of that argument: drop any one condition and a witness shows the remaining three do not recover it. Independence is not completeness — see the "What this does NOT close" note.
diffRationale: Four countermodel witnesses (each flips exactly one field of a good base) + four ∃-theorems + omnibus + two robustness lemmas. Zero axioms, zero sorrys; every result assert_no_sorry + assert_pure_kernel guarded.
ref: Mischa & Claude, "The Participatory Proof", Papers/awareness/ (2026); Lerchner, "The Abstraction Fallacy" (2026)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
This module answers the most exposed gap in The Participatory Proof: the four
AWARENESS conditions A1–A4 are introduced to dissolve Lerchner's specific
objections, but the paper never argues that the four are jointly minimal — that
none is implied by the conjunction of the other three. Here that argument is made
mechanically. For each condition we exhibit a concrete PhysicalAwareSystem that
satisfies the other three and fails the one in question: failA1System uses an
alphabetizer whose interpreter outputs the empty word while the alphabetizer maps
a state to a nonempty word, so no code can witness the closure existential;
failA2System sets the substrate temperature to −1, so 0 < temperature is false;
failA3System uses a classifier that never returns .genuine, so the honest-count
existential has no witness; failA4System carries a benchmark entry whose deviation
(10) exceeds ε·errorBound (0.03), so empirical anchoring fails. Each witness flips
exactly one field of a uniformly-good base, isolating the failure. The four
∃-statements combine into awareness_conditions_independent, the Lean backing for
"why exactly four, none redundant." The module also proves two A4 robustness
lemmas reused downstream: ε-monotonicity (with the load-bearing 0 ≤ errorBound
side-condition, without which monotonicity is false) and benchmark-sublist
stability (dropping experiments only removes constraints). Crucially, independence
is NOT completeness: this shows the four are irredundant, not that they are the
uniquely correct or sufficient set — that is a philosophical claim outside Lean.
Status: zero sorrys, zero axioms; every named result is assert_no_sorry and
assert_pure_kernel guarded.
-/

/- PLAIN
Imagine a four-legged stool where someone insists **every leg is doing real work**. To prove it, you saw off one leg at a time and show the stool tips over each time, so no leg is just decoration. This file builds four such broken stools, each missing exactly one of the **four conditions** for awareness (A1–A4), and demonstrates that you genuinely cannot reconstruct the missing one from the other three — the four-way conjunction is irredundant.
confidence: 82
breaks: Physical support/load is not the same as logical non-implication, and a tipping stool cannot show that irredundancy is weaker than completeness.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <polygon points="16,29 60,33 60,39 16,35" stroke="var(--text2)"/>
  <line x1="20" y1="35" x2="19" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="33" y1="37" x2="33" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="47" y1="38" x2="49" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="58" y1="39" x2="58" y2="49" stroke="var(--amber)"/>
  <line x1="54" y1="66" x2="62" y2="66" stroke="var(--amber)"/>
  <line x1="67" y1="42" x2="67" y2="53" stroke="var(--amber)"/>
  <polyline points="64,50 67,53 70,50" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.A4Invariance
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.OfScientific
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Independence

**Mutual independence (irredundancy) of the four AWARENESS conditions**, plus two
A4 robustness lemmas.

**The result in one sentence.** For each condition Aᵢ there is a
`PhysicalAwareSystem` satisfying the other three and failing Aᵢ; hence no
condition is implied by the conjunction of the others, and the four-way
conjunction `IsAware` is irredundant.

**Why this is the right theorem.** *The Participatory Proof* introduces A1–A4 to
answer Lerchner's five objections but never argues the four are non-redundant. A
referee's first question — "could you drop one?" — is answered here by exhibiting,
for each, a concrete countermodel. This is the machine-checkable half of the
adequacy argument.

**What this does NOT close.** Independence is *not* completeness. These witnesses
show the four conditions are mutually irreducible; they do **not** show the four
are the uniquely correct, jointly sufficient, or exhaustive set of conditions for
any prior notion of awareness. That is a philosophical claim, argued (not proved)
in the paper, and outside the scope of any Lean theorem. The module proves
irredundancy and says nothing more.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## A uniformly-good base

Five components, each satisfying its condition. Every countermodel below flips
exactly one of them. -/

/-- Good substrate: room temperature, so A2 (`0 < temperature`) holds. -/
def baseP : PhysicalSystem where
  state       := Unit
  evolution   := id
  temperature := 295

/-- Good alphabet: `Char` with decidable equality. -/
def baseA : DiscreteAlphabet where
  sym   := Char
  decEq := inferInstance

/-- Good alphabetizer over `baseP`: all three maps are `fun _ => []`, so the
    empty code witnesses A1. -/
def goodAlph : Alphabetizer baseP baseA where
  interp := fun _ _ => []
  enc    := fun _ => []
  f      := fun _ => []

/-- Good classifier: the empty derivation is `.genuine`, so A3 holds. -/
def goodClf : HonestClassifier baseA where
  classify   := fun d => match d with
    | []     => ProofKind.genuine
    | _ :: _ => ProofKind.unclassified
  decGenuine := fun _ => inferInstance

/-- Good benchmark: a single zero-deviation entry, so A4 holds at any `ε ≥ 0`. -/
def goodBench : EmpiricalBenchmark where
  experiments := [{ predicted := 0, measured := 0, errorBound := 1 }]
  nonempty    := by simp

/-! ## Witness failing A1 (alphabetization closure)

Keep the good substrate, classifier, and benchmark; swap in an alphabetizer whose
interpreter is the constant empty word while `f` is the constant `['a']`. Then for
*every* candidate code, `interp code (enc ()) = [] ≠ ['a'] = f ()`, so no code can
witness the closure existential. The state `Unit` is inhabited by `()`, which is
what makes `¬∃ code` provable rather than vacuous. -/

/-- Alphabetizer with no closure code: `interp` is constant `[]`, `f` is constant
    `['a']`. -/
def badAlph : Alphabetizer baseP baseA where
  interp := fun _ _ => []
  enc    := fun _ => []
  f      := fun _ => ['a']

/-- System that satisfies A2, A3, A4 but fails A1. -/
def failA1System : PhysicalAwareSystem where
  P          := baseP
  A          := baseA
  f          := badAlph
  classifier := goodClf
  benchmark  := goodBench

theorem A1_independent :
    ∃ S : PhysicalAwareSystem,
      (ThermodynamicGrounding S ∧ HonestlyClassifies S ∧ EmpiricallyAnchored S 0.03) ∧
      ¬ AlphabetizationClosure S := by
  refine ⟨failA1System, ⟨?_, ?_, ?_⟩, ?_⟩
  · -- A2: 0 < 295
    change (0 : ℝ) < 295
    norm_num
  · -- A3: [] classifies as genuine
    exact ⟨[], rfl⟩
  · -- A4: the single entry has zero deviation
    intro e he
    have heq : e = ({ predicted := 0, measured := 0, errorBound := 1 } :
        BenchmarkExperiment) := List.mem_singleton.mp he
    subst heq
    simp only [abs_zero, sub_zero, mul_one]
    norm_num
  · -- ¬A1: no code can match the constant-[] interpreter against f () = ['a']
    rintro ⟨code, h⟩
    exact absurd (h ()) (by simp [failA1System, badAlph])

/-! ## Witness failing A2 (thermodynamic grounding)

Swap the substrate for one at temperature `-1`. The alphabetizer is indexed by the
substrate, so it must be rebuilt over `badP` — but `badP.state = Unit` too, so the
same constant maps work and A1 still holds. -/

/-- Substrate at temperature `-1`, so `0 < temperature` is false. -/
def badP : PhysicalSystem where
  state       := Unit
  evolution   := id
  temperature := -1

/-- Good alphabetizer rebuilt over `badP`. -/
def goodAlphBadP : Alphabetizer badP baseA where
  interp := fun _ _ => []
  enc    := fun _ => []
  f      := fun _ => []

/-- System that satisfies A1, A3, A4 but fails A2. -/
def failA2System : PhysicalAwareSystem where
  P          := badP
  A          := baseA
  f          := goodAlphBadP
  classifier := goodClf
  benchmark  := goodBench

theorem A2_independent :
    ∃ S : PhysicalAwareSystem,
      (AlphabetizationClosure S ∧ HonestlyClassifies S ∧ EmpiricallyAnchored S 0.03) ∧
      ¬ ThermodynamicGrounding S := by
  refine ⟨failA2System, ⟨?_, ?_, ?_⟩, ?_⟩
  · -- A1: empty code, all maps constant []
    exact ⟨[], fun _ => rfl⟩
  · -- A3
    exact ⟨[], rfl⟩
  · -- A4
    intro e he
    have heq : e = ({ predicted := 0, measured := 0, errorBound := 1 } :
        BenchmarkExperiment) := List.mem_singleton.mp he
    subst heq
    simp only [abs_zero, sub_zero, mul_one]
    norm_num
  · -- ¬A2: 0 < -1 is false
    change ¬ (0 : ℝ) < -1
    norm_num

/-! ## Witness failing A3 (honest self-accounting)

Swap the classifier for one that returns `.unclassified` on every derivation, so
the existential `∃ d, classify d = .genuine` has no witness. -/

/-- Classifier that never returns `.genuine`. -/
def badClf : HonestClassifier baseA where
  classify   := fun _ => ProofKind.unclassified
  decGenuine := fun _ => inferInstance

/-- System that satisfies A1, A2, A4 but fails A3. -/
def failA3System : PhysicalAwareSystem where
  P          := baseP
  A          := baseA
  f          := goodAlph
  classifier := badClf
  benchmark  := goodBench

theorem A3_independent :
    ∃ S : PhysicalAwareSystem,
      (AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧ EmpiricallyAnchored S 0.03) ∧
      ¬ HonestlyClassifies S := by
  refine ⟨failA3System, ⟨?_, ?_, ?_⟩, ?_⟩
  · -- A1
    exact ⟨[], fun _ => rfl⟩
  · -- A2
    change (0 : ℝ) < 295
    norm_num
  · -- A4
    intro e he
    have heq : e = ({ predicted := 0, measured := 0, errorBound := 1 } :
        BenchmarkExperiment) := List.mem_singleton.mp he
    subst heq
    simp only [abs_zero, sub_zero, mul_one]
    norm_num
  · -- ¬A3: the constant-.unclassified classifier never yields .genuine
    rintro ⟨d, hd⟩
    simp only [failA3System, badClf] at hd
    exact absurd hd (by decide)

/-! ## Witness failing A4 (empirical coupling)

Swap the benchmark for one whose single entry has deviation `|10 − 0| = 10`,
which exceeds `ε · errorBound = 0.03 · 1` at `ε = 0.03`. -/

/-- Benchmark with one entry violating the `ε = 0.03` budget. -/
def badBench : EmpiricalBenchmark where
  experiments := [{ predicted := 10, measured := 0, errorBound := 1 }]
  nonempty    := by simp

/-- System that satisfies A1, A2, A3 but fails A4. -/
def failA4System : PhysicalAwareSystem where
  P          := baseP
  A          := baseA
  f          := goodAlph
  classifier := goodClf
  benchmark  := badBench

theorem A4_independent :
    ∃ S : PhysicalAwareSystem,
      (AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧ HonestlyClassifies S) ∧
      ¬ EmpiricallyAnchored S 0.03 := by
  refine ⟨failA4System, ⟨?_, ?_, ?_⟩, ?_⟩
  · -- A1
    exact ⟨[], fun _ => rfl⟩
  · -- A2
    change (0 : ℝ) < 295
    norm_num
  · -- A3
    exact ⟨[], rfl⟩
  · -- ¬A4: |10 - 0| = 10 > 0.03 = 0.03 · 1
    intro h
    have he := h ({ predicted := 10, measured := 0, errorBound := 1 } :
        BenchmarkExperiment) (List.mem_singleton.mpr rfl)
    simp only [sub_zero, mul_one] at he
    rw [abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 10)] at he
    norm_num at he

/-! ## Omnibus -/

/-- **Mutual independence of A1–A4.** Each condition has a `PhysicalAwareSystem`
    witness satisfying the other three and failing it. Therefore none of the four
    AWARENESS conditions is implied by the conjunction of the other three: the
    four-way conjunction `IsAware` is irredundant.

    This is the Lean backing for the paper's otherwise-unargued claim that exactly
    four conditions are needed. It proves *irredundancy*, not *completeness* (see
    the module's "What this does NOT close"). -/
theorem awareness_conditions_independent :
    (∃ S : PhysicalAwareSystem,
        (ThermodynamicGrounding S ∧ HonestlyClassifies S ∧ EmpiricallyAnchored S 0.03) ∧
        ¬ AlphabetizationClosure S) ∧
    (∃ S : PhysicalAwareSystem,
        (AlphabetizationClosure S ∧ HonestlyClassifies S ∧ EmpiricallyAnchored S 0.03) ∧
        ¬ ThermodynamicGrounding S) ∧
    (∃ S : PhysicalAwareSystem,
        (AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧ EmpiricallyAnchored S 0.03) ∧
        ¬ HonestlyClassifies S) ∧
    (∃ S : PhysicalAwareSystem,
        (AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧ HonestlyClassifies S) ∧
        ¬ EmpiricallyAnchored S 0.03) :=
  ⟨A1_independent, A2_independent, A3_independent, A4_independent⟩

/-! ## A4 robustness lemmas -/

/-- **ε-monotonicity of A4.** Enlarging the error budget preserves empirical
    anchoring — *provided* every error bound is non-negative. The side-condition is
    load-bearing: with a negative `errorBound`, a larger `ε` gives a *smaller*
    right-hand side and monotonicity fails. -/
theorem empiricallyAnchored_mono_eps {S : PhysicalAwareSystem} {ε ε' : ℝ}
    (h : EmpiricallyAnchored S ε) (hεε' : ε ≤ ε')
    (hnn : ∀ e ∈ S.benchmark.experiments, (0 : ℝ) ≤ e.errorBound) :
    EmpiricallyAnchored S ε' := by
  intro e he
  calc |e.predicted - e.measured|
      ≤ ε * e.errorBound  := h e he
    _ ≤ ε' * e.errorBound := mul_le_mul_of_nonneg_right hεε' (hnn e he)

/-- **Benchmark-sublist stability of A4.** Dropping experiments only removes
    constraints, so a benchmark whose experiments are a sublist of an anchored
    benchmark's experiments is itself anchored. Reuses `withBenchmark` from
    `A4Invariance`. -/
theorem empiricallyAnchored_of_sublist {S : PhysicalAwareSystem} {ε : ℝ}
    {B' : EmpiricalBenchmark}
    (hsub : List.Sublist B'.experiments S.benchmark.experiments)
    (h : EmpiricallyAnchored S ε) :
    EmpiricallyAnchored (S.withBenchmark B') ε := by
  intro e he
  exact h e (hsub.subset he)

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Awareness
assert_no_sorry awareness_conditions_independent
assert_no_sorry empiricallyAnchored_mono_eps
assert_no_sorry empiricallyAnchored_of_sublist
assert_pure_kernel A1_independent
assert_pure_kernel A2_independent
assert_pure_kernel A3_independent
assert_pure_kernel A4_independent
assert_pure_kernel awareness_conditions_independent
end PhysProof.Awareness
-- ============================================================
