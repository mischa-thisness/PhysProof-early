/- @dashboard
id: awareness_alphabet_relativity
label: A1 alphabet-relativity — execution, not expression
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_core, awareness_rich_witness
witness_level: intended
domain: metamathematics
desc: A1 alphabetization-closure carries an undeclared parameter — the alphabet is a FIELD of PhysicalAwareSystem, so IsAware is alphabet-relative. This module settles which half of an alphabet does the work. Two theorems, opposite signs. (i) INVARIANCE: closure is preserved and reflected by any faithful relabelling of the symbol set (closure_iff_pushforward) — a change of notation is free. (ii) NON-DETERMINATION: closure is NOT fixed by the encoder, the target, or the substrate — two systems agreeing on P, A, enc, f, classifier and benchmark, differing ONLY in the interpreter, split on IsAware (isAware_not_determined_by_expressive_data). A1 is a claim about what the interpreter can EXECUTE, not about what the encoder can EXPRESS.
relevance: The formal half of the Kean et al. 2026 (PNAS) reading. Malik-Moraleda et al. 2025 characterise the human language network precisely by EXPRESSIVE power (conlangs — Esperanto, Klingon, Na'vi, High Valyrian, Dothraki — all recruit it), and Kean et al. show it is not engaged by logical reasoning. Together with this module: expressibility does not determine closure, so closure does not live in the expressive faculty. Also bounds GlobalWorkspace.a1_report_medium_is_thought_medium, which reads A1 as report-medium = thought-medium for token-indexed architectures — humans are the counter-case.
diffRationale: A pushforward construction along a symbol retraction, a simulation-transfer lemma, a two-directional relabelling invariance (iff), and a separating pair of PhysicalAwareSystems differing only in the interpreter, lifted to the A1Rich grade. Zero sorrys, zero axioms, no native_decide — fully pure-kernel.
ref: H. Kean, A. Fung, P. Jaggers, J. Chen, J. S. Rule, Y. Benn, J. B. Tenenbaum, S. T. Piantadosi, R. A. Varley, E. Fedorenko, "Evidence from formal logical reasoning reveals that the language of thought is not natural language", PNAS 123(28) e2520095123 (2026); S. Malik-Moraleda et al., "Constructed languages are processed by the same brain mechanisms as natural languages", PNAS 122 e2313473122 (2025)
url: https://www.pnas.org/doi/10.1073/pnas.2520095123
links:
  - The Executable Alphabet, Compiled (paper) | https://physproof.thisness.us/language-of-thought | paper
  - Kean et al., language of thought is not natural language (PNAS) | https://www.pnas.org/doi/10.1073/pnas.2520095123 | paper
  - Malik-Moraleda et al., conlangs use the language network (PNAS) | https://doi.org/10.1073/pnas.2313473122 | paper
  - The Participatory Proof (AWARENESS paper) | https://physproof.thisness.us/awareness | paper
  - Language of thought hypothesis | https://en.wikipedia.org/wiki/Language_of_thought_hypothesis | wiki
-/

/- NARRATIVE
This module answers a question the AWARENESS papers never asked: WHICH alphabet?
`PhysicalAwareSystem` bundles `A : DiscreteAlphabet` as a field, so `IsAware ε` is
always awareness relative to a chosen symbol system, and nothing in `Core.lean`
says whether A1 alphabetization-closure survives changing it. The repository has
already run this exercise once, on a different field: `A4Invariance.lean` proves
that A4 is invariant under compatible revision of the benchmark. A1 gets the
opposite answer, and the asymmetry is the content.

Two theorems with opposite signs bracket the question. First, INVARIANCE. Given a
symbol map `σ` with a retraction `ρ` (`ρ ∘ σ = id`), the pushforward alphabetizer
transports encoder, target, and interpreter through `σ`, and closure holds for the
pushforward exactly when it holds for the original — `closure_iff_pushforward`, an
iff, both directions proved. A faithful change of notation is free; it neither
creates nor destroys closure. Second, NON-DETERMINATION. `execSystem` and
`inertSystem` agree on substrate, alphabet, encoder, self-description target,
classifier and benchmark. They differ in one field: the interpreter runs its
program (`interp c x = c ++ x`) in the first and ignores it (`interp _ x = x`) in
the second. The first is `IsAware`; the second provably is not, because closure
would require `[p] = [true, p]`. Lifted to the rich grade, `execSystem` satisfies
`A1Rich` and `inertSystem` fails both of its conjuncts — closure and the
code-sensitivity half of `NonDegenerate`.

Read together: everything about an alphabet that concerns what can be SAID leaves
A1 undetermined, and the interpreter alone decides it. That is why the module is
titled execution, not expression. The empirical companion is Kean et al. 2026,
whose language network is characterised by expressive reach (Malik-Moraleda et al.
2025: invented languages recruit it, computer code does not) and is not engaged by
either inductive or deductive reasoning. The formal claim here is not evidence for
the neuroscience and the neuroscience is not evidence for the formal claim; they
are two independent halves of one argument, and the paper says which is which.

Formalization status: zero proof-term sorrys, zero axiom declarations, no
`native_decide` anywhere — every declaration is `assert_pure_kernel` guarded. What
this module does NOT establish: that Lean, or Brainfuck, or any concrete formal
notation IS the human language of thought. Kean et al. is negative evidence, the
probabilistic-language-of-thought account is a candidate rather than a finding, and
no one has imaged a proof-assistant task. See `Metatheory/LanguageOfThought.lean`
for that gap as a permanent sorry.
-/

/- PLAIN
Think of a recipe card and a kitchen. The card can name every dish on the menu perfectly — that is what "expressive" means, and you can translate the card into French or Klingon without losing anything, which is the first theorem: **faithful translation changes nothing**. But a card is not a cook. The second theorem exhibits two kitchens with the *same* menu, the *same* cards, the *same* pantry, differing in one respect: one has a cook who reads the card and follows it, the other has a cook who ignores the card and just hands back whatever came in. Only the first kitchen can produce its own dishes from its own written instructions. So the question "can this system describe itself?" is never settled by how good the writing is — only by whether something in there actually **runs** the instructions.
confidence: 88
breaks: A real kitchen's cook and cards are obviously separate things, which makes the moral look trivial; the whole difficulty in the machine case is that the encoder and the interpreter are fields of one bundled structure and the temptation is to assume that a system rich enough to express its own description can therefore execute it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="7" y="14" width="26" height="20" rx="2.5" stroke="var(--text2)"/>
  <line x1="12" y1="21" x2="28" y2="21" stroke="var(--text3)"/>
  <line x1="12" y1="26" x2="28" y2="26" stroke="var(--text3)"/>
  <rect x="47" y="14" width="26" height="20" rx="2.5" stroke="var(--text2)"/>
  <line x1="52" y1="21" x2="68" y2="21" stroke="var(--text3)"/>
  <line x1="52" y1="26" x2="68" y2="26" stroke="var(--text3)"/>
  <path d="M35 24 h10" stroke="var(--green)"/>
  <path d="M42 21 l3 3 l-3 3" stroke="var(--green)"/>
  <path d="M45 24 h-10" stroke="var(--green)" stroke-dasharray="2 2"/>
  <circle cx="20" cy="55" r="9" stroke="var(--green)"/>
  <path d="M15.5 55 l3.5 3.5 l6 -7" stroke="var(--green)" stroke-width="2"/>
  <circle cx="60" cy="55" r="9" stroke="var(--red)" stroke-dasharray="3 2"/>
  <path d="M56.5 51.5 l7 7 M63.5 51.5 l-7 7" stroke="var(--red)" stroke-width="2"/>
  <line x1="20" y1="34" x2="20" y2="46" stroke="var(--text3)"/>
  <line x1="60" y1="34" x2="60" y2="46" stroke="var(--text3)"/>
  <text x="20" y="74" font-size="7" fill="var(--text2)" stroke="none" text-anchor="middle">runs</text>
  <text x="60" y="74" font-size="7" fill="var(--text2)" stroke="none" text-anchor="middle">inert</text>
</svg>
-/

/- REFERENCES
PAPER: Kean, H., Fung, A., Jaggers, P., Chen, J., Rule, J. S., Benn, Y., Tenenbaum, J. B., Piantadosi, S. T., Varley, R. A., Fedorenko, E. — "Evidence from formal logical reasoning reveals that the language of thought is not natural language" (2026)
  url: https://www.pnas.org/doi/10.1073/pnas.2520095123
  doi: 10.1073/pnas.2520095123
  cited_by: closure_not_determined_by_expressibility, isAware_not_determined_by_expressive_data
  "The empirical motivation. The language network is not engaged by inductive or deductive reasoning, and two profoundly agrammatic aphasics reason at or above control level. In the vocabulary of this module: the faculty characterised by expressive reach is not the faculty in which closure lives."

PAPER: Malik-Moraleda, S., et al. — "Constructed languages are processed by the same brain mechanisms as natural languages" (2025)
  url: https://doi.org/10.1073/pnas.2313473122
  doi: 10.1073/pnas.2313473122
  cited_by: closure_iff_pushforward
  "The boundary reference. Esperanto, Klingon, Na'vi, High Valyrian and Dothraki all recruit the language network, whose proposed criterion is 'symbolic systems capable of expressing an open-ended range of meanings about our outer and inner worlds.' The formal analogue is closure_iff_pushforward: a faithful relabelling is free."

PAPER: Rule, J. S., et al. — "Symbolic metaprogram search improves learning efficiency and explains rule learning in humans" (2024)
  url: https://doi.org/10.1038/s41467-024-50966-x
  doi: 10.1038/s41467-024-50966-x
  cited_by: closure_transfers_along_simulation
  "Source of the inductive paradigm used by Kean et al. Every rule in the task 'can be written as a short computer program', which is why the program/interpreter reading of A1 is the apt one."

PAPER: Fodor, J. A. — "The Language of Thought" (1975)
  url: https://en.wikipedia.org/wiki/Language_of_thought_hypothesis
  cited_by: Closure
  "The original hypothesis Kean et al. test. A1's Alphabetizer — a universal interpreter plus an encoder, with the alphabetizer expressible as a program in its own alphabet — is a formal statement in the same family."
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.RichWitness
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.AlphabetRelativity

**Which alphabet?** `Core.lean`'s `PhysicalAwareSystem` bundles the alphabet `A`
as a *field*, so `IsAware ε` is awareness *relative to* a symbol system. This
module settles which half of an alphabet A1-closure actually depends on.

| Theorem | Sign | Content |
|---|---|---|
| `closure_iff_pushforward` | **invariance** | a faithful relabelling preserves *and* reflects closure |
| `closure_transfers_along_simulation` | **transfer** | closure transfers when the target interpreter *simulates* the source |
| `closure_not_determined_by_expressibility` | **non-determination** | same encoder, same target: closure still undecided |
| `isAware_not_determined_by_expressive_data` | **non-determination** | same P, A, enc, f, classifier, benchmark: `IsAware` still undecided |

**The moral.** Everything about an alphabet that concerns what can be *said*
leaves A1 open. The interpreter alone decides it. A1 is an *executability*
condition wearing an expressibility costume.

**Empirical companion.** Kean et al., PNAS 123(28) e2520095123 (2026): the human
language network is not engaged by inductive or deductive reasoning, and profound
aphasia leaves logical reasoning intact. Malik-Moraleda et al., PNAS 122
e2313473122 (2025): that network is characterised by *expressive* reach — invented
languages recruit it, computer code does not. The two halves are independent; see
`Papers/language-of-thought/` and `Validation/LanguageOfThoughtTest.lean`.

**What this does NOT show.** That any concrete formal notation *is* the human
language of thought. See `Metatheory/LanguageOfThought.lean`
(`lot_positive_format_open`, permanent sorry).
-/

namespace PhysProof.Awareness.AlphabetRelativity

open PhysicalAwareSystem

/-! ## A1-closure, unbundled

`Core.lean` states A1 on a fully bundled `PhysicalAwareSystem`. Every result here
is about the alphabetizer alone, so we restate the same condition for a bare
`Alphabetizer`. `closure_iff_alphabetizationClosure` records that the two agree. -/

/-- **A1-closure for a bare alphabetizer.** There is a program word whose run,
    on any encoded state, reproduces the alphabetizer's own output. -/
def Closure {P : PhysicalSystem} {A : DiscreteAlphabet}
    (g : Alphabetizer P A) : Prop :=
  ∃ code : List A.sym, ∀ p : P.state, g.interp code (g.enc p) = g.f p

/-- The unbundled and bundled forms of A1 are the same condition. -/
theorem closure_iff_alphabetizationClosure (S : PhysicalAwareSystem) :
    Closure S.f ↔ AlphabetizationClosure S := Iff.rfl

/-! ## Invariance — a faithful relabelling is free

This is the formal counterpart of the conlang result (Malik-Moraleda et al. 2025):
re-encoding a symbolic system into different symbols changes nothing structural. -/

/-- A retraction cancels on mapped lists: `ρ ∘ σ = id` lifts to `List`. -/
private lemma map_retract {A B : Type} (σ : A → B) (ρ : B → A)
    (hρσ : ∀ a, ρ (σ a) = a) : ∀ l : List A, (l.map σ).map ρ = l := by
  intro l
  induction l with
  | nil => rfl
  | cons a t ih => simp [hρσ a, ih]

/-- Consequently `List.map σ` is injective whenever `σ` has a retraction. -/
private lemma map_cancel {A B : Type} (σ : A → B) (ρ : B → A)
    (hρσ : ∀ a, ρ (σ a) = a) {l₁ l₂ : List A}
    (h : l₁.map σ = l₂.map σ) : l₁ = l₂ := by
  have h' := congrArg (fun l => List.map ρ l) h
  simpa [map_retract σ ρ hρσ] using h'

/-- **Pushforward of an alphabetizer along a symbol retraction.** Encoder,
    target and interpreter are all transported through `σ`; the interpreter
    pulls its arguments back through `ρ` first, so the transported system runs
    the *same* computation on relabelled symbols. -/
def pushforward {P : PhysicalSystem} {A B : DiscreteAlphabet}
    (g : Alphabetizer P A) (σ : A.sym → B.sym) (ρ : B.sym → A.sym) :
    Alphabetizer P B where
  interp := fun c x => (g.interp (c.map ρ) (x.map ρ)).map σ
  enc := fun p => (g.enc p).map σ
  f := fun p => (g.f p).map σ

/-- **A1-closure is invariant under faithful relabelling — both directions.**

    If `σ` embeds the source alphabet into the target with retraction `ρ`, then
    the pushforward system is A1-closed exactly when the original is. Notation
    is free: relabelling neither manufactures closure nor destroys it.

    This is the *positive* half of the module. The negative half
    (`isAware_not_determined_by_expressive_data`) shows what relabelling-invariance
    does **not** buy you. -/
theorem closure_iff_pushforward {P : PhysicalSystem} {A B : DiscreteAlphabet}
    (g : Alphabetizer P A) (σ : A.sym → B.sym) (ρ : B.sym → A.sym)
    (hρσ : ∀ a, ρ (σ a) = a) :
    Closure (pushforward g σ ρ) ↔ Closure g := by
  constructor
  · rintro ⟨c, hc⟩
    refine ⟨c.map ρ, fun p => ?_⟩
    have h := hc p
    simp only [pushforward, map_retract σ ρ hρσ] at h
    exact map_cancel σ ρ hρσ h
  · rintro ⟨c, hc⟩
    refine ⟨c.map σ, fun p => ?_⟩
    simp only [pushforward, map_retract σ ρ hρσ]
    exact congrArg (List.map σ) (hc p)

/-! ## Transfer — closure follows simulation, not translation

The general statement behind the relabelling corollary: what a translation must
respect is the *interpreter*, not merely the vocabulary. -/

/-- **Closure transfers along interpreter-simulation.** If a translation `τ`
    carries source words to target words compatibly with the encoders and the
    targets, and the target interpreter *simulates* the source's under `τ`, then
    A1-closure transfers.

    The hypothesis that does the work is `hsim`. A translation satisfying `henc`
    and `hf` but not `hsim` — a faithful notation with no interpreter — carries no
    closure; that is exactly the `inertAlph` witness below. -/
theorem closure_transfers_along_simulation
    {P : PhysicalSystem} {A B : DiscreteAlphabet}
    (gA : Alphabetizer P A) (gB : Alphabetizer P B)
    (τ : List A.sym → List B.sym)
    (henc : ∀ p, gB.enc p = τ (gA.enc p))
    (hsim : ∀ c x, gB.interp (τ c) (τ x) = τ (gA.interp c x))
    (hf : ∀ p, gB.f p = τ (gA.f p))
    (h : Closure gA) : Closure gB := by
  obtain ⟨code, hcode⟩ := h
  refine ⟨τ code, fun p => ?_⟩
  rw [henc p, hsim code (gA.enc p), hcode p, hf p]

/-! ## Non-determination — the separating pair

One substrate, one alphabet, one encoder, one target. Two interpreters. -/

/-- A two-state substrate at room temperature. -/
def twoState : PhysicalSystem where
  state := Bool
  evolution := not
  temperature := 295

/-- A two-symbol alphabet. -/
def boolAlphabet : DiscreteAlphabet where
  sym := Bool
  decEq := inferInstance

/-- **The executable interpreter.** Runs its program against the input. -/
def execAlph : Alphabetizer twoState boolAlphabet where
  interp := fun code input => code ++ input
  enc := fun p => [p]
  f := fun p => [true, p]

/-- **The inert interpreter.** Identical encoder and identical target as
    `execAlph`; the interpreter ignores its program and echoes the input. -/
def inertAlph : Alphabetizer twoState boolAlphabet where
  interp := fun _code input => input
  enc := fun p => [p]
  f := fun p => [true, p]

/-- The two alphabetizers share their encoder exactly. -/
theorem exec_inert_same_enc : execAlph.enc = inertAlph.enc := rfl

/-- The two alphabetizers share their self-description target exactly.

    Construction-tautology disclosure: `execAlph` and `inertAlph` are defined
    above with literally identical `f` fields, so this `rfl` (like
    `exec_inert_same_enc`) holds by construction. That is deliberate — the
    pair is a controlled experiment in which ONLY the interpreter differs —
    and this lemma pins the controlled variable; it discovers nothing. -/
theorem exec_inert_same_target : execAlph.f = inertAlph.f := rfl

/-- The shared encoder is injective — every state is distinctly expressible. -/
theorem enc_injective : Function.Injective execAlph.enc := by
  change Function.Injective (fun p : Bool => [p])
  intro a b hab
  simpa using hab

/-- The executable interpreter closes, with the one-symbol program `[true]`. -/
theorem execAlph_closure : Closure execAlph :=
  ⟨[true], fun _ => rfl⟩

/-- The inert interpreter cannot close: closure would demand `[p] = [true, p]`. -/
theorem inertAlph_not_closure : ¬ Closure inertAlph := by
  rintro ⟨code, h⟩
  have hb := h true
  change ([true] : List Bool) = [true, true] at hb
  simp at hb

/-- The inert interpreter is **code-blind** — precisely the second conjunct of
    `RichWitness.NonDegenerate`, the one that asks whether the interpreter
    distinguishes programs at all. -/
theorem inertAlph_interp_codeBlind :
    ∀ c₀ c₁ x, inertAlph.interp c₀ x = inertAlph.interp c₁ x :=
  fun _ _ _ => rfl

/-- The executable interpreter is code-sensitive. -/
theorem execAlph_interp_codeSensitive :
    ∃ c₀ c₁ x, execAlph.interp c₀ x ≠ execAlph.interp c₁ x := by
  refine ⟨[true], [], [], ?_⟩
  simp [execAlph]

/-- **Expressibility does not determine A1-closure.** One substrate, one
    alphabet, one injective encoder, one target function; two interpreters.
    Closure holds for one and provably fails for the other.

    Every quantity in this statement that concerns what can be *expressed* — the
    alphabet, the encoder, its injectivity, the target — is shared. A1 is
    therefore not a function of the expressive data. -/
theorem closure_not_determined_by_expressibility :
    ∃ (P : PhysicalSystem) (A : DiscreteAlphabet) (g h : Alphabetizer P A),
      g.enc = h.enc ∧ g.f = h.f ∧
      Function.Injective g.enc ∧
      Closure g ∧ ¬ Closure h :=
  ⟨twoState, boolAlphabet, execAlph, inertAlph,
   exec_inert_same_enc, exec_inert_same_target, enc_injective,
   execAlph_closure, inertAlph_not_closure⟩

/-! ## Lifting the separation to whole systems and to the rich grade -/

/-- A classifier over the two-symbol alphabet issuing one `.genuine` verdict. -/
def boolClassifier : HonestClassifier boolAlphabet where
  classify := fun d => match d with
    | []      => ProofKind.genuine
    | _ :: _  => ProofKind.unclassified
  decGenuine := fun _ => inferInstance

/-- A one-entry benchmark with zero deviation. -/
def sharedBenchmark : EmpiricalBenchmark where
  experiments := [{ predicted := 0, measured := 0, errorBound := 1 }]
  nonempty := by simp

/-- The system whose interpreter runs its program. -/
def execSystem : PhysicalAwareSystem where
  P := twoState
  A := boolAlphabet
  f := execAlph
  classifier := boolClassifier
  benchmark := sharedBenchmark

/-- The system whose interpreter ignores its program. Differs from `execSystem`
    in the single field `f.interp`. -/
def inertSystem : PhysicalAwareSystem where
  P := twoState
  A := boolAlphabet
  f := inertAlph
  classifier := boolClassifier
  benchmark := sharedBenchmark

theorem execSystem_isAware : PhysicalAwareSystem.IsAware execSystem 0.03 := by
  refine ⟨execAlph_closure, ?_, ⟨[], rfl⟩, ?_⟩
  · norm_num [ThermodynamicGrounding, execSystem, twoState]
  · intro e he
    simp only [execSystem, sharedBenchmark, List.mem_singleton] at he
    subst he
    norm_num

theorem inertSystem_not_isAware :
    ¬ PhysicalAwareSystem.IsAware inertSystem 0.03 := by
  rintro ⟨h1, -, -, -⟩
  exact inertAlph_not_closure h1

/-- **`IsAware` is not determined by the expressive data of a system.**

    `execSystem` and `inertSystem` agree on substrate, alphabet, encoder,
    self-description target, honest classifier and empirical benchmark. They
    differ in exactly one field — the interpreter — and they split on `IsAware`.

    This is the module's headline. It says that no amount of information about
    what a system can *say* about itself settles whether it is AWARE in the
    sense of Definition 4.2; the question is settled by what runs. -/
theorem isAware_not_determined_by_expressive_data :
    execSystem.P = inertSystem.P ∧
    execSystem.A = inertSystem.A ∧
    execSystem.f.enc = inertSystem.f.enc ∧
    execSystem.f.f = inertSystem.f.f ∧
    execSystem.classifier = inertSystem.classifier ∧
    execSystem.benchmark = inertSystem.benchmark ∧
    PhysicalAwareSystem.IsAware execSystem 0.03 ∧
    ¬ PhysicalAwareSystem.IsAware inertSystem 0.03 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, execSystem_isAware, inertSystem_not_isAware⟩

/-- `execSystem` satisfies the **rich** A1 grade: closure plus non-degeneracy on
    both legs (the target distinguishes states, the interpreter distinguishes
    programs). -/
theorem execSystem_A1Rich : A1Rich execSystem :=
  ⟨execAlph_closure,
   ⟨true, false, by
     change ([true, true] : List Bool) ≠ [true, false]
     simp⟩,
   ⟨[true], [], [], by simp [execSystem, execAlph]⟩⟩

/-- `inertSystem` fails the rich A1 grade, and fails **both** of its conjuncts:
    closure (`inertAlph_not_closure`) and the code-sensitivity leg of
    `NonDegenerate` (`inertAlph_interp_codeBlind`). -/
theorem inertSystem_not_A1Rich : ¬ A1Rich inertSystem := by
  rintro ⟨h1, -⟩
  exact inertAlph_not_closure h1

/-- **The separation at the rich grade.** Stating it here rather than at the
    bare-`A1` grade matters: `A1Rich` already excludes the constant-map stub
    (`RichWitness.stub_fails_A1Rich`), so the separating pair cannot be dismissed
    as a degenerate-witness artefact. -/
theorem a1Rich_not_determined_by_expressive_data :
    execSystem.f.enc = inertSystem.f.enc ∧
    execSystem.f.f = inertSystem.f.f ∧
    A1Rich execSystem ∧ ¬ A1Rich inertSystem :=
  ⟨rfl, rfl, execSystem_A1Rich, inertSystem_not_A1Rich⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (closure_iff_pushforward)
#check (closure_transfers_along_simulation)
#check (closure_not_determined_by_expressibility)
#check (isAware_not_determined_by_expressive_data)
#check (a1Rich_not_determined_by_expressive_data)

/-- Regression: relabelling `Bool` symbols through `Bool → Bool` with the
    identity retraction preserves the executable system's closure. -/
example : Closure (pushforward execAlph id id) :=
  (closure_iff_pushforward execAlph id id (fun _ => rfl)).mpr execAlph_closure

/-- Regression: the inert system stays closed-free under any relabelling. -/
example : ¬ Closure (pushforward inertAlph id id) := by
  intro h
  exact inertAlph_not_closure
    ((closure_iff_pushforward inertAlph id id (fun _ => rfl)).mp h)

/-- Regression: the two systems really do share every field but the
    interpreter — witnessed by `rfl` on each shared component. -/
example : execSystem.A = inertSystem.A ∧ execSystem.f.enc = inertSystem.f.enc :=
  ⟨rfl, rfl⟩

end PhysProof.Awareness.AlphabetRelativity

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards.
-- Every declaration in this module is pure-kernel: no `native_decide`
-- appears anywhere in its dependency cone.
namespace PhysProof.Awareness.AlphabetRelativity
assert_no_sorry closure_iff_alphabetizationClosure
assert_no_sorry closure_iff_pushforward
assert_no_sorry closure_transfers_along_simulation
assert_no_sorry closure_not_determined_by_expressibility
assert_no_sorry execSystem_isAware
assert_no_sorry inertSystem_not_isAware
assert_no_sorry isAware_not_determined_by_expressive_data
assert_no_sorry execSystem_A1Rich
assert_no_sorry inertSystem_not_A1Rich
assert_no_sorry a1Rich_not_determined_by_expressive_data
assert_pure_kernel closure_iff_pushforward
assert_pure_kernel closure_transfers_along_simulation
assert_pure_kernel closure_not_determined_by_expressibility
assert_pure_kernel execSystem_isAware
assert_pure_kernel inertSystem_not_isAware
assert_pure_kernel isAware_not_determined_by_expressive_data
assert_pure_kernel execSystem_A1Rich
assert_pure_kernel inertSystem_not_A1Rich
assert_pure_kernel a1Rich_not_determined_by_expressive_data
end PhysProof.Awareness.AlphabetRelativity
-- ============================================================
