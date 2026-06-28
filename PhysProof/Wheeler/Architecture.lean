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
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This file formalizes the first cluster of Wheeler's "universe as a computer" metaphors (1-7 and 13), which ask what KIND of computer the cosmos might resemble: a serial Turing tape, a parallel array of sub-computers, a network with no global clock, or a finite/homogeneous/heterogeneous collection. Rather than claiming the universe IS any such machine, it gives each metaphor a precise mathematical referent. A serial computer is the n-fold iteration of a step map f, and serialRun_add records the iteration semigroup law (m+n steps factor as n then m). A parallel array updates each site independently, and parallelRun_iterate proves the global n-step evolution factors componentwise with no cross-talk. Finite arrays get exact state counts via homogeneous_array_card (card S ^ n) and heterogeneous_array_card (∏ card Sᵢ). The network case is carried by the NetworkMachine structure, whose genuine content is asyncStep_comm: under LocalUpdates, asynchronous single-node steps at distinct nodes commute (the diamond property), so a local network is schedule-independent despite having no global clock, with ofParallel_asyncStep_comm and ofParallel_localUpdates as non-vacuous witnesses. The empirical bite is deferred by design: metaphor 7's "infinite power" is honestly answered not here but by the finite-energy operation-rate ceiling in Thermodynamics.lean. Formally the file is sorry-free and axiom-free; the only "sorry" token sits in a comment asserting that absence, and seven assert_pure_kernel guards certify the kernels rest on classical logic alone.
-/

/- PLAIN
Imagine asking "what sort of machine is the universe?" and pinning each candidate down exactly. A row of n on/off switches has precisely 2^n possible settings (the finite-array count); a bank of independent cash registers, each ringing up its own line, ends the day exactly as if each had run alone (no cross-talk); and if two workers in separate rooms each flip their own switch, it makes no difference who goes first — both orders land on the very same final state. That last fact about a clockless **network machine** is the file's genuine payoff: local updates make the firing order irrelevant, so the machine is deterministic with no shared clock.
confidence: 82
breaks: The switches-and-workers picture conveys the proven models but omits the file's honest caveat that none of it asserts the universe IS such a machine, and the order-independence holds only for local updates — a node reading a neighbour's freshly-changed state breaks the commutation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="16" y="10" width="18" height="8" rx="4" stroke="var(--text2)"/>
  <circle cx="30" cy="14" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <rect x="46" y="10" width="18" height="8" rx="4" stroke="var(--text2)"/>
  <circle cx="50" cy="14" r="2.4" stroke="var(--text2)"/>
  <circle cx="40" cy="32" r="3" stroke="var(--text2)"/>
  <line x1="38" y1="34" x2="25" y2="45" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="42" y1="34" x2="55" y2="45" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="23" cy="47" r="3" stroke="var(--text2)"/>
  <circle cx="57" cy="47" r="3" stroke="var(--text2)"/>
  <line x1="24" y1="49" x2="38" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="56" y1="49" x2="42" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="40" cy="62" r="3.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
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

This structure *defines* the network notion; the genuine content — confluence
under commuting local updates — is proved in `asyncStep_comm` below (s589), which
is why metaphor 5 is classified `hasKernel`, not `structuralOnly`. -/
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

/-! ### Confluence of a network machine under local updates (metaphor 5)

The `NetworkMachine` docstring above promised "confluence under commuting local
updates" as *genuine research, not asserted here*. The following lemmas deliver
it: a local network computer is schedule-independent (deterministic) despite
having no global clock. -/

/-- One **asynchronous** single-node step: update only node `i`, leaving every
other node fixed. The no-global-clock counterpart of `globalStep`, which fires
all nodes at once. -/
def NetworkMachine.asyncStep {ι : Type*} {S : ι → Type*} [DecidableEq ι]
    (M : NetworkMachine S) (i : ι) : (∀ j, S j) → (∀ j, S j) :=
  fun s => Function.update s i (M.update i s)

/-- A network has **local updates** if each node's update reads only that node's
own state — `M.update i` depends on the configuration only through coordinate
`i`. This is the structural condition under which asynchrony introduces no
nondeterminism. -/
def NetworkMachine.LocalUpdates {ι : Type*} {S : ι → Type*}
    (M : NetworkMachine S) : Prop :=
  ∀ (i : ι) (s t : ∀ j, S j), s i = t i → M.update i s = M.update i t

/-- The independent-parallel network has local updates — so the `LocalUpdates`
hypothesis of `asyncStep_comm` is genuinely inhabited, not vacuous. -/
theorem NetworkMachine.ofParallel_localUpdates {ι : Type*} {S : ι → Type*}
    (f : ∀ i, S i → S i) : (NetworkMachine.ofParallel f).LocalUpdates := by
  intro i s t hst
  change f i (s i) = f i (t i)
  rw [hst]

/-- **Local confluence of a network machine (metaphor 5) — the diamond property.**
When the updates are local (`LocalUpdates`), the asynchronous single-node steps
at any two *distinct* nodes **commute**:

    asyncStep i ∘ asyncStep j  =  asyncStep j ∘ asyncStep i      (i ≠ j).

The result of an asynchronous local network is therefore independent of the order
in which non-coincident nodes fire — the precise, non-vacuous sense in which a
*local* network computer is deterministic despite having "no global clock." This
is the genuine theorem the `NetworkMachine` docstring promised. Locality is
essential: a node reading a neighbour could otherwise see whether that neighbour
had already fired, and the order would matter. -/
theorem NetworkMachine.asyncStep_comm {ι : Type*} {S : ι → Type*} [DecidableEq ι]
    (M : NetworkMachine S) (hM : M.LocalUpdates) {i j : ι} (hij : i ≠ j)
    (s : ∀ k, S k) :
    M.asyncStep i (M.asyncStep j s) = M.asyncStep j (M.asyncStep i s) := by
  simp only [NetworkMachine.asyncStep]
  -- i's update is blind to j's freshly-written value (locality + i ≠ j), and vice versa
  have hi : M.update i (Function.update s j (M.update j s)) = M.update i s :=
    hM i _ s (Function.update_of_ne hij (M.update j s) s)
  have hj : M.update j (Function.update s i (M.update i s)) = M.update j s :=
    hM j _ s (Function.update_of_ne hij.symm (M.update i s) s)
  rw [hi, hj]
  exact (Function.update_comm hij (M.update i s) (M.update j s) s).symm

/-- **Corollary — independent-parallel networks are unconditionally confluent.**
For `ofParallel f`, every pair of distinct nodes' async steps commute with no
side condition (independence is automatic). The hypothesis-free witness that
`asyncStep_comm` is non-vacuous. -/
theorem NetworkMachine.ofParallel_asyncStep_comm {ι : Type*} {S : ι → Type*}
    [DecidableEq ι] (f : ∀ i, S i → S i) {i j : ι} (hij : i ≠ j) (s : ∀ k, S k) :
    (NetworkMachine.ofParallel f).asyncStep i ((NetworkMachine.ofParallel f).asyncStep j s)
      = (NetworkMachine.ofParallel f).asyncStep j ((NetworkMachine.ofParallel f).asyncStep i s) :=
  NetworkMachine.asyncStep_comm _ (NetworkMachine.ofParallel_localUpdates f) hij s

#check @serialRun_add
#check @parallelRun_iterate
#check @homogeneous_array_card
#check @heterogeneous_array_card
#check @NetworkMachine.globalStep

-- Concrete instantiations (inline tests)
example : serialRun (fun n : ℕ => n + 1) 3 0 = 3 := by decide
example (n : ℕ) : Fintype.card (Fin n → Bool) = 2 ^ n := by
  simpa using homogeneous_array_card (S := Bool) n

-- A concrete independent 2-node toggle network is confluent: the two nodes'
-- asynchronous flips commute for every starting configuration.
example (s : Fin 2 → Bool) :
    (NetworkMachine.ofParallel (fun _ : Fin 2 => (! ·))).asyncStep 0
        ((NetworkMachine.ofParallel (fun _ : Fin 2 => (! ·))).asyncStep 1 s)
      = (NetworkMachine.ofParallel (fun _ : Fin 2 => (! ·))).asyncStep 1
        ((NetworkMachine.ofParallel (fun _ : Fin 2 => (! ·))).asyncStep 0 s) :=
  NetworkMachine.ofParallel_asyncStep_comm _ (by decide) s

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: these kernels rest on classical logic alone
-- (no project axiom, no sorry) — the contagion firewall for the subtree.
namespace PhysProof.Wheeler
assert_pure_kernel serialRun_add
assert_pure_kernel parallelRun_iterate
assert_pure_kernel homogeneous_array_card
assert_pure_kernel heterogeneous_array_card
assert_pure_kernel NetworkMachine.ofParallel_localUpdates
assert_pure_kernel NetworkMachine.asyncStep_comm
assert_pure_kernel NetworkMachine.ofParallel_asyncStep_comm
end PhysProof.Wheeler
-- ============================================================
