/- @dashboard
id: wheeler_architecture
label: Wheeler — Architecture of Computation (1–7, 13)
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy: wheeler_basic
desc: Wheeler metaphors 1–7 and 13 — what KIND of computer. Serial = iterated step function; parallel array = componentwise iteration (independent sub-computers); homogeneous/heterogeneous finite arrays have exact, finite state-counts. Genuine kernels — serialRun_add, parallelRun_iterate, homogeneous_array_card, heterogeneous_array_card — plus structural NetworkMachine for the no-global-clock case.
relevance: The first cluster of Wheeler's list asks what sort of computer the universe might be — serial (Turing-tape), parallel array, network, finite or infinite, homogeneous or heterogeneous. The formalizable kernels are the composition/iteration laws of step functions and the cardinality of finite machine arrays. The "infinite power" of metaphor 7 is answered not here but in Thermodynamics (finite energy ⇒ finite operation rate).
ref: Wheeler (c.1980) metaphors 1–7, 13; von Neumann vs dataflow architectures
links:
  - Turing machine (Wikipedia) | https://en.wikipedia.org/wiki/Turing_machine | wiki
  - Parallel computing (Wikipedia) | https://en.wikipedia.org/wiki/Parallel_computing | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

import PhysProof.Wheeler.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.BigOperators
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler cluster A — the architecture of computation (metaphors 1–7, 13)

Wheeler's first seven metaphors (plus 13) ask *what kind of computer* the
universe might resemble: serial (1, a Turing machine / one-dimensional tape),
parallel arrays of sub-computers (2), a fully parallel machine whose elements are
not themselves computers (3), a hybrid (4), a network/hierarchy (5), a finite or
infinite set (6), and — 13 — a homogeneous or heterogeneous collection.

The formalizable kernels here are modest and honest:

* a **serial** computer is the iteration of a single step function `f : S → S`,
  and `serialRun_add` records the semigroup law (running `m+n` steps = running
  `n` then `m`);
* a **parallel array** of independent sub-computers updates each component on its
  own, and `parallelRun_iterate` proves the array's `n`-step evolution is exactly
  componentwise `n`-step evolution — the precise sense in which "the elements run
  independently" (metaphors 2, 3);
* a **finite** homogeneous array of `n` copies of a finite machine has exactly
  `card S ^ n` global states (`homogeneous_array_card`, metaphors 6, 13), and a
  heterogeneous one has `∏ card (Sᵢ)` (`heterogeneous_array_card`, metaphor 13);
* a **network** with no global clock is captured structurally by
  `NetworkMachine` (metaphor 5) — `parallelRun` is its special case when each
  node ignores its neighbors.

**FORMALIZATION GAP.** None of this says the *universe* is any of these machines.
It formalizes the computer-science models themselves — the iteration semigroup,
the product state space, the local-update structure — so that the metaphor
"the universe is a [serial / parallel / network] computer" has a precise referent
to be measured against. Metaphor 7's "infinite ... power" is deliberately *not*
formalized as "no bound": the honest answer is the finite-energy operation-rate
ceiling in `PhysProof/Wheeler/Thermodynamics.lean`.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## Serial computers (metaphor 1) -/

/-- A **serial computer** run for `n` steps is the `n`-fold iteration of its step
function `f : S → S`. This is the one-dimensional / Turing-machine reading of
metaphor 1: a single locus of control advancing one step at a time. -/
def serialRun {S : Type*} (f : S → S) (n : ℕ) : S → S := f^[n]

/-- **Metaphor 1 kernel — the serial semigroup law.** Running a serial computer
for `m + n` steps equals running it `n` steps and then `m` more. This is the
honest mathematical content of "serial = sequential composition": the step map
generates a one-parameter (ℕ-indexed) semigroup of total configurations.

FORMALIZATION GAP: this is the law of *any* iterated function; it does not single
out physics. It captures only that serial time is additive under composition. -/
theorem serialRun_add {S : Type*} (f : S → S) (m n : ℕ) (x : S) :
    serialRun f (m + n) x = serialRun f m (serialRun f n x) := by
  simp only [serialRun, Function.iterate_add_apply]

/-! ## Parallel arrays of sub-computers (metaphors 2, 3) -/

/-- A **parallel array** of sub-computers: an indexed family of state spaces
`S i`, each with its own step map `f i`, updated simultaneously and
independently. This is metaphor 2 (serial computers in a parallel array) and
metaphor 3 (a completely parallel machine) in their independent-element form. -/
def parallelRun {ι : Type*} {S : ι → Type*} (f : ∀ i, S i → S i) :
    (∀ i, S i) → (∀ i, S i) :=
  fun s i => f i (s i)

/-- **Metaphors 2–3 kernel — independent parallel evolution.** The `n`-step
evolution of a parallel array equals, at every site `i`, the `n`-step evolution
of that site's own step map. This is the exact sense in which the sub-computers
"operate independently": the global iteration factors through the components with
no cross-talk.

FORMALIZATION GAP: independence is *assumed* in `parallelRun` (each `f i` sees
only `s i`). The theorem proves the consequence, not that nature's parallelism is
of this non-interacting kind — interacting arrays are the `NetworkMachine` case
below, where this factorization provably fails. -/
theorem parallelRun_iterate {ι : Type*} {S : ι → Type*} (f : ∀ i, S i → S i)
    (n : ℕ) (s : ∀ i, S i) (i : ι) :
    (parallelRun f)^[n] s i = (f i)^[n] (s i) := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
      rw [Function.iterate_succ_apply, Function.iterate_succ_apply, ih]
      rfl

/-! ## Finite vs infinite, homogeneous vs heterogeneous (metaphors 6, 13) -/

/-- **Metaphor 6/13 kernel — a finite homogeneous array is a finite computer with
exactly `card S ^ n` states.** `n` copies of a machine with finite state set `S`
form a combined machine whose global state space `Fin n → S` is finite, with a
state count that is the exact product. So "a finite set of homogeneous computers"
(metaphors 6, 13) is itself a finite computer, and we can name its size.

FORMALIZATION GAP: this is finite combinatorics; it bounds the *configuration
count* of a finite array, not the universe's. It is the precise refutation, at
the level of state-counting, of treating a finite homogeneous array as if it had
unbounded capacity. -/
theorem homogeneous_array_card {S : Type*} [Fintype S] (n : ℕ) :
    Fintype.card (Fin n → S) = Fintype.card S ^ n := by
  simp [Fintype.card_fun]

/-- **Metaphor 13 kernel — a heterogeneous finite array has product capacity.**
A finite collection of *distinct* finite machines `S i` (heterogeneous, metaphor
13) forms a combined machine with `∏ᵢ card (Sᵢ)` global states. -/
theorem heterogeneous_array_card {n : ℕ} (S : Fin n → Type*) [∀ i, Fintype (S i)] :
    Fintype.card (∀ i, S i) = ∏ i, Fintype.card (S i) :=
  Fintype.card_pi

/-! ## Networks with no global clock (metaphor 5) -/

/-- A **network machine** (metaphor 5): nodes `ι`, an adjacency relation, and a
local update at each node that may read the whole configuration (in practice,
its neighbors). This is the structural carrier for the hierarchy/network reading;
unlike `parallelRun`, a node's update can depend on other nodes — the place where
the independence of `parallelRun_iterate` provably breaks, and the structural
home of the "no global clock" / asynchronous picture (cf. metaphor 35, treated in
`Reversibility.lean`).

This is `structuralOnly`: it *defines* the network notion. The nonvacuous
theorems about it (e.g. confluence under commuting local updates) are genuine
research, not asserted here. -/
structure NetworkMachine {ι : Type*} (S : ι → Type*) where
  /-- The adjacency relation between nodes. -/
  adj : ι → ι → Prop
  /-- The local update at node `i`, reading the global configuration. -/
  update : ∀ i, (∀ j, S j) → S i

/-- One synchronous global step of a network machine. -/
def NetworkMachine.globalStep {ι : Type*} {S : ι → Type*}
    (M : NetworkMachine S) : (∀ i, S i) → (∀ i, S i) :=
  fun s i => M.update i s

/-- A parallel array is exactly the network whose nodes ignore their neighbors —
the local update at `i` reads only `s i`. This ties metaphor 2/3 (independent
parallel) to metaphor 5 (network) as a definitional special case. -/
def NetworkMachine.ofParallel {ι : Type*} {S : ι → Type*}
    (f : ∀ i, S i → S i) : NetworkMachine S :=
  { adj := fun _ _ => False, update := fun i s => f i (s i) }

/-- The independent-parallel network's global step IS `parallelRun f` — definitional. -/
theorem ofParallel_globalStep {ι : Type*} {S : ι → Type*} (f : ∀ i, S i → S i) :
    (NetworkMachine.ofParallel f).globalStep = parallelRun f := rfl

#check @serialRun_add
#check @parallelRun_iterate
#check @homogeneous_array_card
#check @heterogeneous_array_card
#check @NetworkMachine.globalStep

-- Concrete instantiations (inline tests)
example : serialRun (fun n : ℕ => n + 1) 3 0 = 3 := by decide
example (n : ℕ) : Fintype.card (Fin n → Bool) = 2 ^ n := by
  simpa using homogeneous_array_card (S := Bool) n

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: these kernels rest on classical logic alone
-- (no project axiom, no sorry) — the contagion firewall for the subtree.
namespace PhysProof.Wheeler
assert_pure_kernel serialRun_add
assert_pure_kernel parallelRun_iterate
assert_pure_kernel homogeneous_array_card
assert_pure_kernel heterogeneous_array_card
end PhysProof.Wheeler
-- ============================================================
