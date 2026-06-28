/- @dashboard
id: wheeler_discreteness
label: Wheeler — Lattice / Cellular Automata / Finitism (14–15, 28, 30, 46)
phase: 10
difficulty: medium
blocks: wheeler_catalogue
blockedBy: wheeler_basic, cellular_automata
desc: Wheeler metaphors 14–15, 28, 30, 46 — digital vs analogue, cellular automata, lattice, "totally finitistic". Flagship kernels — finitism_eventual_periodicity (any map on a finite state space has an eventually-periodic orbit, by pigeonhole; the real content of metaphor 46), finitism_periodic_of_bijective (a reversible finite universe recurs — discrete Poincaré recurrence), digital_approximates_analogue (rationals dense ⇒ ε-approximation of any analogue value). Reuses CellularAutomata's reversible_CA_information_conservation and replaces the vacuous CA_deterministic with the genuine evolution-structure lemma ca_evolve_globalRule_comm.
relevance: Metaphor 46 ("totally finitistic — finite everywhere and in every way") has a precise kernel: a deterministic map on a finite state space cannot avoid revisiting a state — its orbit is eventually periodic — and if the dynamics is reversible the orbit is purely periodic (the discrete analogue of Poincaré recurrence). Metaphor 28/30 (cellular automaton / lattice) reuse the existing CA module; metaphor 15 (analogue self-similarity) is met by digital approximation density.
ref: Wheeler metaphors 14–15, 28, 30, 46; Zuse "Rechnender Raum"; Poincaré recurrence
links:
  - Cellular automaton (Wikipedia) | https://en.wikipedia.org/wiki/Cellular_automaton | wiki
  - Poincaré recurrence theorem (Wikipedia) | https://en.wikipedia.org/wiki/Poincar%C3%A9_recurrence_theorem | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This module gives mathematical teeth to John Wheeler's speculation that the universe might be "totally finitistic — finite everywhere and in every way," a digital computer, a cellular automaton, or a lattice. The load-bearing result, finitism_eventual_periodicity, proves that any deterministic step map g on a finite state space has an eventually-periodic orbit from every start: by Mathlib's pigeonhole (Finite.exists_ne_map_eq_of_infinite over the iterate sequence), the system must revisit a state and then cycle forever. Its companion finitism_periodic_of_bijective strengthens this for reversible (injective) dynamics to purely periodic orbits with no transient tail — the discrete shadow of the Poincaré recurrence theorem, proved by cancelling the injective iterate. The module also proves digital_approximates_analogue (every real sits within any epsilon of a rational, via exists_rat_near, the honest core of metaphor 15), re-exports the CellularAutomata module's reversible_CA_information_conservation as ca_reversible_conserves_information, and adds ca_evolve_globalRule_comm by induction — deliberately replacing that module's vacuous synTaut-flagged CA_deterministic with a lemma that actually says one evolution step equals one global-rule application. The empirical connection is honestly bounded: the docstrings flag that finiteness of physical state space is metaphor 46 itself (assumed, not settled), that approximability is not identity, and that the abstract lattice carries no Lorentz-invariant-spacetime commitment. Verified status: zero real sorrys (the only "sorry" token sits in a comment), zero axioms, all five theorems genuinely proved, with four assert_pure_kernel guards confirming classical-logic-only kernels.
-/

/- PLAIN
Imagine a board game with a fixed, finite number of possible positions, where each turn's rule deterministically picks the next position. Starting anywhere, you wander for a while, but sooner or later you must land on a position you have already seen, and from then on the game loops forever around that cycle. If the rule is reversible, the loop even returns to the exact starting position, leaving no lead-in tail. That clockwork inevitability is the heart of **finitism_eventual_periodicity** and its reversible Poincaré-recurrence companion: a finite, deterministic universe cannot keep inventing genuinely new states forever.
confidence: 82
breaks: The loop picture assumes the finite state count the module only assumes (not proves) for the physical universe; real quantum dynamics is infinite-dimensional, where recurrence is at best approximate and astronomically slow.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="14" r="3" stroke="var(--text2)"/>
  <line x1="18.5" y1="15.5" x2="47" y2="22" stroke="var(--text2)"/>
  <circle cx="50" cy="24" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="44" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="50" cy="64" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="34" cy="44" r="3.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="52.5" y1="27" x2="63.5" y2="41" stroke="var(--green)" stroke-width="2"/>
  <line x1="63.5" y1="47" x2="52.5" y2="61" stroke="var(--green)" stroke-width="2"/>
  <line x1="47.5" y1="61" x2="36.5" y2="47" stroke="var(--green)" stroke-width="2"/>
  <line x1="36.5" y1="41" x2="47.5" y2="27" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="47,31.7 47.5,27 43.1,28.6" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import PhysProof.Foundations.CellularAutomata
import Mathlib.Logic.Function.Iterate
import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Real.Archimedean
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler cluster C — discreteness: lattice, cellular automata, finitism (14–15, 28, 30, 46)

Wheeler's discreteness metaphors: the universe may be "a digital or binary
computer" (14), "an analogue computer of ... self-similarity" (15), "consist of
cellular automata" or "be a single great ... cellular automaton" (28), "be a
lattice — or spacetime may be wholly quantized" (30), or "be totally finitistic —
finite everywhere and in every way" (46).

The load-bearing kernel of this cluster is **finitism (46)**:

* `finitism_eventual_periodicity` — *any* deterministic map `g : S → S` on a
  finite state space `S` has an eventually-periodic orbit from every start point.
  A finite, deterministic universe cannot keep producing genuinely new global
  states forever; by pigeonhole it must revisit one, and from then on it cycles.
  This is the honest mathematical content of "finite everywhere and in every way."

* `finitism_periodic_of_bijective` — if the dynamics is moreover **reversible**
  (injective), the orbit is not merely eventually periodic but *purely* periodic:
  every state recurs exactly. This is the discrete shadow of the Poincaré
  recurrence theorem, and ties finitism (46) to reversibility (16) and process
  (48).

* `digital_approximates_analogue` — the digital can approximate the analogue to
  arbitrary precision: a finite (rational) description sits within any `ε` of any
  real value, because ℚ is dense in ℝ. The honest core of metaphor 15.

For **cellular automata (28) and lattices (30)** we reuse the project's existing
`PhysProof.CellularAutomata` module:

* `ca_reversible_conserves_information` re-exports the genuinely-proved
  `reversible_CA_information_conservation` (a reversible CA's `n`-step evolution
  is injective — no information is lost);
* `ca_evolve_globalRule_comm` is a **new** structural lemma. The existing
  `CA_deterministic` in that module is, by its own `@[nolint synTaut]` flag, the
  vacuous tautology `evolve c n = evolve c n`; we do *not* cite it as content.
  Instead we prove the lemma its name was promising — that one more step of
  evolution is one application of the global rule — which actually says something.

**FORMALIZATION GAP.** `finitism_eventual_periodicity` assumes the state space is
*finite*; whether the physical universe's state space is finite is exactly
Wheeler's metaphor 46, which we do not settle — we prove the *consequence* of
finitism, not finitism itself. `digital_approximates_analogue` shows
approximability, not that the analogue *is* digital (metaphors 14 vs 15 remain a
genuine ontological fork). The CA lemmas are about an abstract `ℤ → S` lattice,
not about Lorentz-invariant spacetime — the central physical objection to literal
lattice models (Lorentz-invariance violation) is outside the formal content; see
the essay's counterarguments section.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## Finitism — the heart of metaphor 46 -/

/-- **Metaphor 46 kernel — eventual periodicity of finite dynamics.** For any
deterministic step map `g : S → S` on a **finite** state space `S` and any
starting state `x`, the orbit `x, g x, g² x, …` is eventually periodic: there are
`m` and `p > 0` with `g^[m+p] x = g^[m] x`. After at most `card S` steps the
system must revisit a state (pigeonhole), and a deterministic map sends equal
states to equal successors, so it cycles forever after.

This is the precise sense of "totally finitistic": a finite deterministic universe
cannot generate unboundedly many distinct global configurations — it is forced
into a cycle.

FORMALIZATION GAP: the theorem *assumes* `Finite S`. Whether physical state space
is finite is Wheeler's metaphor 46 itself, which this does not decide. We prove
what finitism would *entail* (recurrence), not that the world is finite. -/
theorem finitism_eventual_periodicity {S : Type*} [Finite S] (g : S → S) (x : S) :
    ∃ m p : ℕ, 0 < p ∧ g^[m + p] x = g^[m] x := by
  obtain ⟨a, b, hab, hfx⟩ :=
    Finite.exists_ne_map_eq_of_infinite (fun n : ℕ => g^[n] x)
  rcases lt_or_gt_of_ne hab with h | h
  · exact ⟨a, b - a, Nat.sub_pos_of_lt h, by
      rw [Nat.add_sub_cancel' h.le]; exact hfx.symm⟩
  · exact ⟨b, a - b, Nat.sub_pos_of_lt h, by
      rw [Nat.add_sub_cancel' h.le]; exact hfx⟩

/-- **Metaphor 46/48 kernel — a reversible finite universe recurs (discrete
Poincaré recurrence).** If the dynamics `g` is moreover **injective** (reversible,
no two states merge), then on a finite state space every state is *periodic*:
there is `p > 0` with `g^[p] x = x`. The eventually-periodic orbit has no
"transient" tail, because an injective map can be cancelled — so the cycle
includes the start point itself.

This is the discrete analogue of the Poincaré recurrence theorem and the bridge
from finitism (46) to reversibility (16) and "uninterrupted process of change"
(48): a reversible finite cosmos returns, exactly, to where it began.

FORMALIZATION GAP: same finiteness caveat as above; additionally, physical
"reversibility" (unitarity) lives on an infinite-dimensional Hilbert space where
recurrence is only approximate and astronomically slow — the clean exact-return
statement here is the finite idealization. -/
theorem finitism_periodic_of_bijective {S : Type*} [Finite S] (g : S → S)
    (hg : Function.Injective g) (x : S) : ∃ p : ℕ, 0 < p ∧ g^[p] x = x := by
  obtain ⟨m, p, hp, hmp⟩ := finitism_eventual_periodicity g x
  refine ⟨p, hp, ?_⟩
  have hinj : Function.Injective (g^[m]) := hg.iterate m
  apply hinj
  rw [← Function.iterate_add_apply]
  exact hmp

/-! ## Digital approximates analogue (metaphors 14–15) -/

/-- **Metaphor 15 kernel — digital approximation of the analogue.** Every analogue
value (a real number `x`) is approximated to within any tolerance `ε > 0` by a
finite, digital description (a rational `q`): `|x - q| < ε`. This is `ℚ`'s density
in `ℝ`. So an analogue quantity can always be *simulated digitally* to arbitrary
accuracy (cf. metaphor 19, "simulated by a computer with arbitrarily great
accuracy").

FORMALIZATION GAP: this is *approximability*, not *identity*. It does not show the
analogue world IS digital (metaphor 14 vs 15 is a real ontological fork), nor that
a single finite machine approximates *all* values uniformly — `q` depends on `x`
and `ε`. -/
theorem digital_approximates_analogue (x : ℝ) (ε : ℝ) (hε : 0 < ε) :
    ∃ q : ℚ, |x - (q : ℝ)| < ε :=
  exists_rat_near x hε

/-! ## Cellular automata and lattices — reuse of `PhysProof.CellularAutomata` (28, 30) -/

/-- **Metaphor 28/30 — reversible CA conserve information (reused).** A re-export,
in Wheeler framing, of the project's genuinely-proved
`reversible_CA_information_conservation`: if a cellular automaton's global rule is
injective, its `n`-step evolution is injective — distinct lattice configurations
never collapse to the same one, so no information is destroyed. This is the
discrete-lattice (30) shadow of unitarity.

This is a `reuseCited` kernel: the mathematical work lives in
`PhysProof/Foundations/CellularAutomata.lean`; we cite it rather than duplicate. -/
theorem ca_reversible_conserves_information {S : Type*} [Fintype S] [DecidableEq S]
    (ca : CellularAutomaton S) (hrev : ca.IsReversible) (n : ℕ) :
    Function.Injective (ca.evolve · n) :=
  reversible_CA_information_conservation ca hrev n

/-- **Metaphor 28 kernel — the genuine evolution-structure lemma.** One more step
of cellular-automaton evolution is exactly one application of the global rule:
`evolve config (n+1) = globalRule (evolve config n)`. Proved by induction on `n`.

This is the lemma the name `CA_deterministic` *promised* but did not deliver: that
existing theorem is flagged `@[nolint synTaut]` precisely because it states only
the vacuous `evolve c n = evolve c n`. We refuse to cite a tautology as content
and prove the real structural fact instead — that the CA's discrete time advances
by one global update per tick.

FORMALIZATION GAP: this is a fact about the abstract update map on `ℤ → S`; it
carries no commitment that physical spacetime is such a lattice. -/
theorem ca_evolve_globalRule_comm {S : Type*} [Fintype S] [DecidableEq S]
    (ca : CellularAutomaton S) (config : Configuration S) (n : ℕ) :
    ca.evolve config (n + 1) = ca.globalRule (ca.evolve config n) := by
  induction n generalizing config with
  | zero => rfl
  | succ n ih =>
      show ca.evolve (ca.globalRule config) (n + 1)
          = ca.globalRule (ca.evolve config (n + 1))
      rw [ih (ca.globalRule config)]
      rfl

#check @finitism_eventual_periodicity
#check @finitism_periodic_of_bijective
#check @digital_approximates_analogue
#check @ca_reversible_conserves_information
#check @ca_evolve_globalRule_comm

-- Inline tests
example : ∃ m p : ℕ, 0 < p ∧ (fun b : Bool => !b)^[m + p] true = (fun b : Bool => !b)^[m] true :=
  finitism_eventual_periodicity (fun b => !b) true
example : ∃ p : ℕ, 0 < p ∧ (fun b : Bool => !b)^[p] true = true :=
  finitism_periodic_of_bijective (fun b => !b) (by decide) true

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: classical logic alone, no project axiom, no sorry.
namespace PhysProof.Wheeler
assert_pure_kernel finitism_eventual_periodicity
assert_pure_kernel finitism_periodic_of_bijective
assert_pure_kernel digital_approximates_analogue
assert_pure_kernel ca_evolve_globalRule_comm
end PhysProof.Wheeler
-- ============================================================
