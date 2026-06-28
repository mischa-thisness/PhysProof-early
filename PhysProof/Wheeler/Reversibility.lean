/- @dashboard
id: wheeler_reversibility
label: Wheeler — Mechanism / Determinism / Reversibility (16, 22, 35, 36)
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy: wheeler_basic, reversible_computation
desc: Wheeler metaphors 16, 22, 35, 36 — mechanism / determinism / clock-synchrony / asynchrony / statistical indeterminism. Flagship kernel finite_reversible_trichotomy (on a finite state space injective ⟺ surjective ⟺ bijective — the discrete shadow of unitarity/Liouville: reversibility forces full invertibility). Reuses the Fredkin/Toffoli gate bijectivity from ReversibleComputation. Structural carriers for asynchronous update (35) and nondeterministic relations (36), with genuine small lemmas.
relevance: Metaphor 16 calls the universe "deterministic, reversible, …"; the formalizable kernel is that on a finite state space a reversible (injective) map is automatically bijective — no information is lost AND every state is reachable. Metaphor 22 (synchronous clock) is the parallel/global step; metaphor 35 (asynchronous) updates one node at a time; metaphor 36 (statistical/indeterministic) is the non-functional case of a transition relation.
ref: Wheeler metaphors 16, 22, 35, 36; Fredkin-Toffoli "Conservative Logic" (1982)
links:
  - Reversible computing (Wikipedia) | https://en.wikipedia.org/wiki/Reversible_computing | wiki
  - Bijection / pigeonhole on finite sets | https://en.wikipedia.org/wiki/Pigeonhole_principle | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This module formalizes four of Wheeler's "universe as computer" metaphors — mechanism/determinism/reversibility (16), the synchronous clock (22), asynchronous update (35), and statistical indeterminism (36) — turning loose physical slogans into checkable mathematics. Its load-bearing kernel is finite_reversible_trichotomy: on a finite state space a self-map f is injective iff bijective iff surjective, proved cleanly via Mathlib's Finite.injective_iff_surjective. This is the discrete shadow of quantum unitarity and classical Liouville flow — a finite deterministic dynamics that never merges states never loses any either, so reversibility-as-no-information-loss automatically equals reversibility-as-invertibility and reversibility-as-full-reachability. The file then reuses genuinely proved gates from ReversibleComputation: fredkin_reversible and toffoli_reversible re-export fredkinGate_bijective/toffoliGate_bijective, and fredkin_surjective_via_trichotomy ties the gate to the new kernel. Metaphors 22/35/36 are captured structurally — asyncStep with its lemma asyncStep_eq_of_ne (only the scheduled node changes), and the transition relation NondetStep with funRel_deterministic showing determinism is exactly functionality, following Fredkin–Toffoli's "Conservative Logic" (1982). The empirical touchpoint is honest and bounded: the trichotomy needs Finite, whereas physical reversibility (unitarity) lives on infinite-dimensional Hilbert space where injective need not imply surjective (the shift map counterexample), so this is an explicitly flagged idealization, and the 22/35/36 carriers define notions without asserting which one the universe is. Status: the file is fully proved — zero real sorrys, zero axioms — with four assert_pure_kernel guards confirming the kernels rest on classical logic alone with no project axioms.
-/

/- PLAIN
Picture a row of numbered chairs with a fixed rule that reshuffles everyone among them, all inside a box that says 'finitely many chairs'. The central fact, the **finite reversibility trichotomy**, is that within that box 'no two people ever land on the same chair' automatically forces 'every chair stays occupied' and 'you can always run the shuffle backwards' — these three are the same thing, the pigeonhole principle in disguise. The file proves this, then checks it on real reversible logic gates and adds tidy descriptions of updating one chair at a time versus all at once, and of rules that branch instead of deciding.
confidence: 80
breaks: The drawing captures only the finite-trichotomy kernel (metaphor 16); it omits the async-update and branching-relation carriers (35/36) and cannot show that erasing the finite box breaks the equivalence.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="9" width="68" height="62" rx="4" stroke="var(--text2)"/>
  <circle cx="18" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="34" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="50" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="66" cy="24" r="3.2" stroke="var(--text2)"/>
  <line x1="18" y1="27" x2="34" y2="53" stroke="var(--green)"/>
  <line x1="34" y1="27" x2="66" y2="53" stroke="var(--green)"/>
  <line x1="50" y1="27" x2="18" y2="53" stroke="var(--green)"/>
  <line x1="66" y1="27" x2="50" y2="53" stroke="var(--green)"/>
  <circle cx="18" cy="56" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="34" cy="56" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="50" cy="56" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="56" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M66 60 C60 68 24 68 18 60" stroke="var(--green)"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import PhysProof.Foundations.ReversibleComputation
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Logic.Function.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler cluster D — mechanism, determinism, reversibility (16, 22, 35, 36)

Wheeler's mechanism metaphors: the universe may be "mechanical … deterministic,
knowable, predictable, … reversible" (16), "clock-like or use universally or
locally synchronized parts" (22), "an asynchronous computer" (35), or "a computer
that functions statistically and indeterministically" (36).

The load-bearing kernel is the **finite reversibility trichotomy (16)**:

* `finite_reversible_trichotomy` — on a *finite* state space, a map is injective
  iff bijective iff surjective. So reversibility-as-no-information-loss
  (injectivity) is automatically reversibility-as-invertibility (bijectivity) and
  reversibility-as-every-state-reachable (surjectivity). This is the discrete
  shadow of quantum unitarity and classical Liouville flow: a finite deterministic
  dynamics that never merges states never loses any either.

We then **reuse** the project's genuinely-proved reversible gates:

* `fredkin_reversible`, `toffoli_reversible` re-export `fredkinGate_bijective` /
  `toffoliGate_bijective` from `PhysProof.ReversibleComputation`, and
  `fredkin_surjective_via_trichotomy` shows the trichotomy in action on a concrete
  gate.

Clock and (a)synchrony are captured structurally:

* metaphor 22 (synchronous clock) is carried by `parallelRun` from
  `Architecture.lean` (every cell updated at one tick); the lockstep *claim* is
  the theorem `parallelRun_iterate`, which the catalogue cites as this
  metaphor's `reuseCited` anchor (a def alone would only be `structuralOnly`);
* metaphor 35 (asynchronous) is `asyncStep`, updating exactly one node per tick,
  with the genuine lemma `asyncStep_eq_of_ne` (the other nodes are untouched);
* metaphor 36 (statistical/indeterministic) is the transition *relation*
  `NondetStep`; `funRel_deterministic` shows a deterministic step is precisely the
  functional case, so indeterminism is exactly non-functionality.

**FORMALIZATION GAP.** The trichotomy needs `Finite`; physical reversibility
(unitarity) lives on infinite-dimensional Hilbert space where injective need not
imply surjective, so the clean finite equivalence is an idealization. The
structural carriers for 22/35/36 define the notions; they do not assert the
universe is any one of synchronous / asynchronous / stochastic — that remains an
empirical question the metaphors only pose.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## The finite reversibility trichotomy (metaphor 16) -/

/-- **Metaphor 16 kernel — reversibility forces invertibility on a finite state
space.** For a self-map `f : S → S` of a finite type, the three readings of
"reversible" coincide:

* injective (`f` loses no information — distinct states stay distinct) ⟺
* bijective (`f` is invertible — the past is recoverable) ⟺
* surjective (`f` reaches every state — nothing is unreachable).

So a finite deterministic universe that never destroys information is automatically
invertible and ergodically full. This is the discrete shadow of unitarity (quantum)
and Liouville's theorem (classical).

FORMALIZATION GAP: finiteness is essential. On an infinite state space (e.g. an
infinite tape, or an infinite-dimensional Hilbert space) injective no longer
implies surjective — the shift map is the standard counterexample — so this clean
equivalence is the finite idealization of physical reversibility. -/
theorem finite_reversible_trichotomy {S : Type*} [Finite S] (f : S → S) :
    (Function.Injective f ↔ Function.Bijective f) ∧
    (Function.Surjective f ↔ Function.Bijective f) :=
  ⟨⟨fun h => ⟨h, (Finite.injective_iff_surjective).mp h⟩, fun h => h.injective⟩,
   ⟨fun h => ⟨(Finite.injective_iff_surjective).mpr h, h⟩, fun h => h.surjective⟩⟩

/-! ## Reuse: concrete reversible gates (metaphor 16) -/

/-- **Reused — the Fredkin (controlled-SWAP) gate is reversible.** Re-export of
`PhysProof.fredkinGate_bijective`. -/
theorem fredkin_reversible : Function.Bijective fredkinGate := fredkinGate_bijective

/-- **Reused — the Toffoli (controlled-controlled-NOT) gate is reversible.** -/
theorem toffoli_reversible : Function.Bijective toffoliGate := toffoliGate_bijective

/-- **Metaphor 16 — the trichotomy applied to a concrete gate.** From the Fredkin
gate's bijectivity and `finite_reversible_trichotomy`, the gate is in particular
surjective: every output triple is reachable. A worked instance tying the reused
gate to the new kernel. -/
theorem fredkin_surjective_via_trichotomy : Function.Surjective fredkinGate :=
  (finite_reversible_trichotomy fredkinGate).2.mpr fredkin_reversible

/-! ## Synchrony, asynchrony, indeterminism (metaphors 22, 35, 36) -/

/-- **Metaphor 35 carrier — an asynchronous update.** Updates exactly the
scheduled node `i`, reading its own current state, and leaves every other node
unchanged. Contrast `parallelRun` (Architecture.lean), the *synchronous* step
(metaphor 22) that updates all nodes at one global tick. -/
def asyncStep {ι : Type*} [DecidableEq ι] {S : Type*}
    (f : ι → S → S) (i : ι) (s : ι → S) : ι → S :=
  fun j => if j = i then f i (s i) else s j

/-- **Metaphor 35 kernel — asynchrony touches only the scheduled node.** Updating
node `i` asynchronously leaves every other node `j ≠ i` exactly as it was. This is
the defining contrast with the synchronous (clock-driven, metaphor 22) global
step, where all nodes advance together. -/
theorem asyncStep_eq_of_ne {ι : Type*} [DecidableEq ι] {S : Type*}
    (f : ι → S → S) (i j : ι) (s : ι → S) (h : j ≠ i) :
    asyncStep f i s j = s j := by
  simp [asyncStep, h]

/-- **Metaphor 36 carrier — a (possibly indeterministic) transition relation.** A
nondeterministic step relates a state to its possible successors. A deterministic
machine is the special case where this relation is functional. -/
def NondetStep (S : Type*) : Type _ := S → S → Prop

/-- A relation is deterministic if each state has at most one successor. -/
def Deterministic {S : Type*} (R : NondetStep S) : Prop :=
  ∀ a b c, R a b → R a c → b = c

/-- The transition relation induced by a step *function* `f`. -/
def funRel {S : Type*} (f : S → S) : NondetStep S := fun a b => f a = b

/-- **Metaphor 36 kernel — determinism is exactly functionality.** A step *function*
induces a deterministic transition relation; conversely indeterminism (metaphor 36)
is precisely the failure of the relation to be functional. This pins the
deterministic/indeterministic distinction (16 vs 36) at the level of relations vs
functions. -/
theorem funRel_deterministic {S : Type*} (f : S → S) : Deterministic (funRel f) := by
  intro a b c hb hc
  exact hb.symm.trans hc

#check @finite_reversible_trichotomy
#check @fredkin_surjective_via_trichotomy
#check @asyncStep_eq_of_ne
#check @funRel_deterministic

-- Inline tests
example : Function.Surjective toffoliGate :=
  (finite_reversible_trichotomy toffoliGate).2.mpr toffoli_reversible
example : Deterministic (funRel (fun b : Bool => !b)) := funRel_deterministic _

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: classical logic alone, no project axiom, no sorry.
namespace PhysProof.Wheeler
assert_pure_kernel finite_reversible_trichotomy
assert_pure_kernel fredkin_surjective_via_trichotomy
assert_pure_kernel asyncStep_eq_of_ne
assert_pure_kernel funRel_deterministic
end PhysProof.Wheeler
-- ============================================================
