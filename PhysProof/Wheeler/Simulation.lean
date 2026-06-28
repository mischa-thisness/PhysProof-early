/- @dashboard
id: wheeler_simulation
label: Wheeler — Programmability / Simulation / Self-Model / Mind (10,12,17–20,26,29,38,39,43)
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy: wheeler_basic
desc: Wheeler metaphors 10,12,17,18,19,20,26,29,38,39,43 — programmability, simulation, self-models, illusion, mind. Genuine kernels — simulation_preserves_orbits (a one-step semiconjugacy commutes with all steps, so a faithful simulation reproduces the whole dynamics) and simulation_exists_injective_encoding (any countable / finitely-describable system has a faithful state encoding). The frankly philosophical entries (self-model 18, illusion 20/29, participatory/mind 26/43, total reliance 38/39) get honest structural carriers and prose — NO fabricated theorems.
relevance: Metaphor 19 says the universe "may be simulated by a computer with arbitrarily great accuracy"; the honest kernel is that a simulation which commutes with one dynamical step commutes with every step (semiconjugacy of iterates), and that countable systems admit faithful encodings. The participatory/mind metaphors (26,43) and self-model (18) have no tractable formal core; we define carriers and cross-reference the AWARENESS predicate rather than manufacture theorems.
ref: Wheeler metaphors 10,12,17,18,19,20,26,29,38,39,43; Deutsch 1985 (Church-Turing-Deutsch); Bostrom 2003
links:
  - Church-Turing-Deutsch principle (Wikipedia) | https://en.wikipedia.org/wiki/Church%E2%80%93Turing%E2%80%93Deutsch_principle | wiki
  - Simulation hypothesis (Wikipedia) | https://en.wikipedia.org/wiki/Simulation_hypothesis | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This file formalizes a cluster of John Wheeler's "universe as a computer" metaphors — programmability, simulation, self-models, and mind — and asks an honest question: of these evocative ideas, which actually have a provable mathematical kernel, and which are only philosophy? The two genuine theorems both concern simulation. simulation_preserves_orbits proves that if a map h intertwines a single step of two dynamical systems (a semiconjugacy, captured by the definition Simulates: h (f a) = g (h a)), then by induction it intertwines every number of steps, h (f^[n] a) = g^[n] (h a) — so a faithful one-step simulation reproduces the entire trajectory, the precise reading of Wheeler's metaphor 19 ("simulated with arbitrarily great accuracy"). simulation_exists_injective_encoding shows any Countable state space injects into ℕ, the existence half of the Church-Turing-Deutsch reading (following Deutsch 1985 and Bostrom 2003 per the @dashboard metadata). The empirical reach is deliberately limited: as the docstrings' explicit FORMALIZATION GAP notes state, neither theorem constructs a simulation map for physical law nor asserts physics is computable — that remains the Church-Turing-Deutsch conjecture, not a result here. The mind-involving metaphors (18, 20, 26, 29, 43) get only honest structural carriers — SelfModel, ProgrammaticProjection, Programmable — which define notions without claiming our world instantiates them, cross-referencing AWARENESS condition A1 rather than fabricating theorems. The file is fully proved with zero open sorrys and zero axioms; both theorems pass assert_pure_kernel guards, confirming they rest on classical logic alone with no project axiom.
-/

/- PLAIN
Picture two windup music boxes side by side, their cranks joined rung by rung like a ladder: if the bottom rung faithfully carries one turn of the first crank into the matching turn of the second, then cranking any number of turns keeps both songs in perfect lockstep forever — that lockstep-by-induction is exactly what the **simulation** theorem proves, that matching one step forces matching every step. A second result just says any collection you can list one item at a time can be given unique numbered tags. The file is careful to add only these two honest results and to leave the dreamier "the universe is a mind" metaphors as named placeholders, never pretending to prove them.
confidence: 72
breaks: the ladder shows only the simulation-lockstep theorem; it omits the second (countable-state to injective-ℕ-encoding) result and the file's central honesty move — that the self-model and mind metaphors get only definitional carriers, and that nothing here claims the actual universe is computable.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="17" y1="24" x2="37" y2="24" stroke="var(--text2)"/>
  <line x1="43" y1="24" x2="63" y2="24" stroke="var(--text2)"/>
  <line x1="17" y1="56" x2="37" y2="56" stroke="var(--text2)"/>
  <line x1="43" y1="56" x2="63" y2="56" stroke="var(--text2)"/>
  <circle cx="14" cy="24" r="3" stroke="var(--text2)"/>
  <circle cx="40" cy="24" r="3" stroke="var(--text2)"/>
  <circle cx="66" cy="24" r="3" stroke="var(--text2)"/>
  <circle cx="14" cy="56" r="3" stroke="var(--text2)"/>
  <circle cx="40" cy="56" r="3" stroke="var(--text2)"/>
  <circle cx="66" cy="56" r="3" stroke="var(--text2)"/>
  <line x1="14" y1="27" x2="14" y2="53" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="40" y1="27" x2="40" y2="53" stroke="var(--green)"/>
  <line x1="66" y1="27" x2="66" y2="53" stroke="var(--green)"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Logic.Function.Basic
import Mathlib.Data.Countable.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler cluster F — programmability, simulation, self-model, mind (10,12,17–20,26,29,38,39,43)

This cluster spans Wheeler's most heterogeneous metaphors: instructible /
programmable (10, 12, 17), total computational reliance (38, 39), simulation and
non-fundamental reality (19, 20, 29), the self-model (18), and the frankly
mind-involving (26, 43).

Two have a clean, honest kernel — both about **simulation**:

* `simulation_preserves_orbits` — if a map `h : A → B` intertwines one step of two
  dynamics (`h ∘ f = g ∘ h`, a semiconjugacy), then it intertwines *every* number
  of steps: `h (fⁿ a) = gⁿ (h a)`. This is the precise sense of "simulated with
  arbitrarily great accuracy" (19) and "a pattern projected on a background" (20):
  a faithful one-step simulation reproduces the entire trajectory.

* `simulation_exists_injective_encoding` — any *countable* (finitely-describable)
  system admits a faithful injective encoding into ℕ. The existence half of the
  Church–Turing–Deutsch reading (12, 19): a discretely-describable world can be
  losslessly represented in a computer's state.

The remaining metaphors are **philosophical / structural only**. We refuse to
manufacture theorems for them; instead we define honest *carriers* and point at the
relevant real formal object:

* metaphor 18 (a central/omnipresent self-model) → `SelfModel`, with the closest
  genuine formal cousin being AWARENESS condition **A1** (alphabetization closure,
  `PhysProof/Foundations/Awareness/Core.lean`): a system whose describer is a term
  of its own alphabet;
* metaphors 20, 29 (the world as a projection / programmatic illusion) →
  `ProgrammaticProjection`;
* metaphors 10, 12, 17, 38, 39 (instructible / programmable / total reliance) →
  `Programmable`;
* metaphors 26, 43 (the universe as "half-mental", responding to how it is
  "addressed") → no tractable formal core at all; addressed in prose, cross-
  referenced to AWARENESS (which is explicitly *weaker* than phenomenal mind).

**FORMALIZATION GAP.** `simulation_preserves_orbits` assumes the simulation map
already commutes with one step — it does not *construct* such a map for physics,
nor show physical law is computable (that is the Church–Turing–Deutsch *conjecture*,
metaphor 12/19, not a theorem). `simulation_exists_injective_encoding` gives a
static encoding, not a dynamics-preserving one, and assumes countability. The
structural carriers define notions; they assert nothing about the actual universe,
and in particular formalize nothing of the mind-dependence in 26/43 — that gap is
deliberate and named, per the project's honesty discipline. -/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## Simulation as semiconjugacy (metaphors 19, 20, 12) -/

/-- `h : A → B` **simulates** dynamics `f : A → A` by `g : B → B` when it
intertwines a single step: `h (f a) = g (h a)` for all `a`. (A semiconjugacy /
dynamical homomorphism.) -/
def Simulates {A B : Type*} (h : A → B) (f : A → A) (g : B → B) : Prop :=
  ∀ a, h (f a) = g (h a)

/-- **Metaphor 19/20 kernel — a faithful one-step simulation reproduces the whole
trajectory.** If `h` simulates `f` by `g` (commutes with one step), then it
commutes with every number of steps: `h (fⁿ a) = gⁿ (h a)`. So "simulated with
arbitrarily great accuracy" needs only fidelity at the level of a single update —
the entire history then follows by induction.

FORMALIZATION GAP: this presumes a commuting simulation map exists. It neither
builds one for physical law nor asserts physics is simulable (the Church–Turing–
Deutsch conjecture). It is the honest consequence of *being* a simulation, not a
proof that the world *is* one. -/
theorem simulation_preserves_orbits {A B : Type*} (h : A → B) (f : A → A) (g : B → B)
    (hsim : Simulates h f g) (n : ℕ) (a : A) :
    h (f^[n] a) = g^[n] (h a) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply', hsim, ih]

/-- **Metaphor 12/19 kernel — a countable world admits a faithful encoding.** Any
countable (finitely-describable) state space `A` has an injective encoding into ℕ:
distinct states get distinct natural-number "addresses". The existence half of the
Church–Turing–Deutsch reading — a discretely-describable universe can be losslessly
represented as computer data.

FORMALIZATION GAP: this is a *static* injection, not a dynamics-preserving
simulation (for that, combine with `Simulates`), and it assumes countability —
exactly the discreteness that metaphors 14/28/30/46 only *posit*. -/
theorem simulation_exists_injective_encoding {A : Type*} [Countable A] :
    ∃ enc : A → ℕ, Function.Injective enc := by
  obtain ⟨f, hf⟩ := Countable.exists_injective_nat A
  exact ⟨f, hf⟩

/-! ## Structural carriers for the philosophical metaphors (10,12,17,18,20,26,29,38,39,43) -/

/-- **Metaphor 18 carrier — a self-model.** A system that carries an internal map
of itself (Wheeler's "central or omnipresent model of itself"). This is
`structuralOnly`: it defines the notion. Its genuine formal cousin is AWARENESS
condition **A1** (alphabetization closure) in
`PhysProof/Foundations/Awareness/Core.lean` — a system whose own describer is a
term of the alphabet it describes. We do not assert any fixed-point/self-reference
theorem here; that content lives in the Awareness module. -/
structure SelfModel (S : Type*) where
  /-- The system's internal model of its own state. -/
  model : S → S

/-- **Metaphors 20, 29 carrier — the world as a programmatic projection.** A "real"
substrate projecting onto an "apparent" world (Wheeler's "superficial pattern
projected on a background" / "computational illusion"). `structuralOnly`: it
defines the projection; it does not claim our world *is* one. -/
structure ProgrammaticProjection (Real Apparent : Type*) where
  /-- The projection from the real substrate to the apparent phenomena. -/
  project : Real → Apparent

/-- **Metaphors 10, 12, 17, 38, 39 carrier — a programmable system.** A state space
with an interpreter taking an instruction/program and transforming the state
(Wheeler's "instructible and programmable ... re-programmable, controllable").
`structuralOnly`. -/
structure Programmable (S I : Type*) where
  /-- Run instruction `i` on state `s`. -/
  interpret : I → S → S

/-- The trivial self-model (the identity map) — every state models itself as
itself. A harmless witness that `SelfModel` is inhabited; it carries no
self-reference content (that is the point of marking 18 structural, not proved). -/
def SelfModel.trivial (S : Type*) : SelfModel S := ⟨id⟩

#check @simulation_preserves_orbits
#check @simulation_exists_injective_encoding
#check @SelfModel
#check @ProgrammaticProjection
#check @Programmable

-- Inline tests
example : Simulates (id : ℕ → ℕ) (· + 1) (· + 1) := fun _ => rfl
example (n : ℕ) (a : ℕ) : (id : ℕ → ℕ) ((· + 1)^[n] a) = (· + 1)^[n] (id a) :=
  simulation_preserves_orbits id (· + 1) (· + 1) (fun _ => rfl) n a
example : ∃ enc : Bool → ℕ, Function.Injective enc := simulation_exists_injective_encoding

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: classical logic alone, no project axiom, no sorry.
namespace PhysProof.Wheeler
assert_pure_kernel simulation_preserves_orbits
assert_pure_kernel simulation_exists_injective_encoding
end PhysProof.Wheeler
-- ============================================================
