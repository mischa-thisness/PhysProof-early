/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: a2_constraint_adl
label: The A2 constraint, in CogArch-ADL's own syntax
phase: 10
difficulty: medium
blocks:
blockedBy: cmc_awareness_bridge
desc: The constructive answer to the s763 census finding that A2 (thermodynamic grounding) arrives ZERO times across the eleven-paper CMCB corpus. Romero's CogArch-ADL constraint construct — `constraint C is { assert P when Q }` — modeled as a two-field structure with Holds semantics, then instantiated twice: the Landauer clause (erasure rate under the 20 W / 310 K ceiling), proved ENTAILED by thermodynamics rather than stipulated; and the finitude clause (compact state space at positive precision has finite bit content), discharged by finitePrecision_finite_net.
relevance: Converts the A2 gap from observed to constructive: the census said nobody has written a thermodynamic constraint in the field's own notation, and this file writes it, with both proof obligations discharged by theorems the repository already holds. Larue's reward-from-a-self-measured-resource-cost is the substitution site (the guard reads the agent's own meter); Stewart-Eliasmith's finite-precision resolution supplies the state-space clause. Scope: the Landauer instance is stated at the CMC brain anchor (20 W, 310 K) with ln 2 handled by the same rational bracket as landauer_brain_ceiling_bracket; the census itself remains a census.
diffRationale: The structure is 10 lines; the content is the two discharge theorems. a2Landauer_entailed_by_physics is the bracket arithmetic (nlinarith over rationals with ln 2 as a hypothesis interval, the Validation anchor's own discipline, keeping Foundations free of Validation imports); a2Finitude_holds is finitePrecision_finite_net re-packaged through the constraint semantics. Zero sorrys, zero axioms.
ref: PhysProof/Foundations/Cognition/AwarenessBridge.lean, PhysProof/Validation/CognitiveArchitectureTest.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Romero, An Architecture Description Language for Cognitive Architectures (CogArch-ADL), Proc. BICA (2020) | https://doi.org/10.1016/j.procs.2020.02.216 | paper
  - Larue et al., Emotion in the Common Model of Cognition, Proc. ICCM (2018) | https://doi.org/10.1016/j.procs.2018.11.109 | paper
  - Stewart & Eliasmith, Continuous and discrete representation in the Common Model, in A Standard Model of the Mind, AAAI FS-17-05 (2017) | https://aaai.org/ocs/index.php/FSS/FSS17/paper/view/16011 | paper
  - Landauer, Irreversibility and heat generation in the computing process, IBM J. Res. Dev. 5 (1961) | https://doi.org/10.1147/rd.53.0183 | paper
---
# The A2 constraint, written in the field's own notation

Session 763's census: across eleven CMCB papers, A2 (thermodynamic grounding)
arrives zero times — and the gap is constructive, because Romero's CogArch-ADL
has a `constraint` construct that is exactly the needed mechanism, unused. This
file writes that constraint and discharges its obligations.
-/

/- PLAIN
A building code for minds: the field's own architecture-description language
has a clause form for rules ("assert THIS when THAT"), but no one had ever
written the **energy** rule in it. This file writes it twice over: any agent
reading its own power meter at brain-like settings cannot erase bits faster
than a hard ceiling — and that ceiling is not our invention but a consequence
of thermodynamics, proved; and any agent whose knob-space is bounded, read at
any finite precision, holds only finitely many bits, also proved.
confidence: 82
breaks: a building code is enforced by inspectors after the fact, while these
clauses are entailed by physics before any inspector — violating them is not
illegal but impossible; and "knob-space" hides the compactness hypothesis,
which is a real mathematical condition, not just boundedness.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="12" width="60" height="26" rx="4" stroke="var(--text2)"/>
  <text x="16" y="23" font-size="6.5" fill="var(--text2)" stroke="none">assert  rate &lt; ceiling</text>
  <text x="16" y="33" font-size="6.5" fill="var(--text3)" stroke="none">when   meter reads 20W</text>
  <path d="M40 42 L40 52" stroke="var(--green)" stroke-width="2"/>
  <path d="M36 48 L40 53 L44 48" stroke="var(--green)" stroke-width="2"/>
  <text x="14" y="64" font-size="7" fill="var(--green)" stroke="none">entailed by kT ln2</text>
  <text x="14" y="74" font-size="7" fill="var(--green)" stroke="none">not stipulated - proved</text>
</svg>
-/

import PhysProof.Foundations.Cognition.AwarenessBridge

namespace PhysProof

namespace Cognition

/-! ### Romero's construct, as a structure

CogArch-ADL (Romero 2020) writes architectural obligations as
`constraint C is { assert P when Q }`. The two clauses are predicates over the
architecture's state; the constraint holds when every state passing the guard
satisfies the assertion. -/

/-- A CogArch-ADL constraint: Romero's `constraint … is { assert … when … }`
as a two-field structure. `guard` is the `when` clause, `assert_` the
`assert` clause. -/
structure ADLConstraint (State : Type*) where
  /-- The `when` clause — the activation condition. -/
  guard : State → Prop
  /-- The `assert` clause — the obligation at every guarded state. -/
  assert_ : State → Prop

/-- Constraint satisfaction: every state that fires the guard meets the
assertion. This is the semantics Romero's checker enforces. -/
def ADLConstraint.Holds {State : Type*} (c : ADLConstraint State) : Prop :=
  ∀ s : State, c.guard s → c.assert_ s

/-! ### The state the guard reads

Larue et al.'s substitution site: the architecture's reward channel reads a
SELF-MEASURED resource cost. The state therefore carries the agent's own meter
readings — power, temperature — and the rate at which it erases bits. -/

/-- A self-metering agent snapshot: the quantities Larue's mechanism reads
from the inside. Units: watts, kelvin, erasures per second. -/
structure MeteredAgentState where
  /-- Self-measured power draw, in watts. -/
  power_W : ℝ
  /-- Operating temperature, in kelvin. -/
  temp_K : ℝ
  /-- Bit-erasure rate, in erasures per second. -/
  eraseRate : ℝ

/-! ### Instance 1 — the Landauer clause at the CMC brain anchor -/

/-- **The A2 Landauer constraint, in ADL form**: when the agent's own meter
reads the CMC brain operating point (20 W at 310 K), assert that its erasure
rate sits under `6.8 × 10²¹` per second — the upper end of the certified
ceiling bracket.

Scope, honestly: the constraint is *stated* at the brain anchor the census
speaks to; nothing here claims it for other operating points (the general
form is `power / (kB · T · ln 2)`, and the anchor instance is what the
eleven-paper corpus needed and lacked). -/
def a2LandauerConstraint : ADLConstraint MeteredAgentState where
  guard s := s.power_W = 20 ∧ s.temp_K = 310
  assert_ s := s.eraseRate < 68 / 10 * 10 ^ 21

/-- **The assertion is entailed by thermodynamics, not stipulated.** Any
guarded state whose erasure rate respects Landauer's law — each erasure costs
at least `kB · T · ln 2` joules, so `rate · kB · T · ln 2 ≤ power` — satisfies
the ADL assertion. The irrational `ln 2` enters only through the rational
bracket `0.6931 < ln 2 < 0.6932`, the same discipline as
`landauer_brain_ceiling_bracket` (Validation), keeping this file free of both
Validation imports and decimal expansions of irrationals.

This is the sentence the s763 census could not yet say: the A2 clause is not
a designer preference an architecture may adopt — at the stated operating
point it is a theorem about any agent physics permits. -/
theorem a2Landauer_entailed_by_physics
    (l : ℝ) (hlo : (6931 : ℝ) / 10000 < l) (hhi : l < 6932 / 10000)
    (s : MeteredAgentState)
    (hguard : a2LandauerConstraint.guard s)
    (hrate : 0 ≤ s.eraseRate)
    (hlandauer : s.eraseRate * ((1380649 : ℝ) / 10 ^ 29 * s.temp_K * l)
      ≤ s.power_W) :
    a2LandauerConstraint.assert_ s := by
  obtain ⟨hp, hT⟩ := hguard
  show s.eraseRate < 68 / 10 * 10 ^ 21
  rw [hT] at hlandauer
  rw [hp] at hlandauer
  nlinarith [hlandauer, hrate, hlo, hhi]

/-! ### Instance 2 — the finitude clause (Stewart–Eliasmith, resolved) -/

/-- **The A2 finitude constraint over a compact state space**: when read at
any positive precision, assert the state space is coverable by finitely many
distinguishable cells — the premise every Bekenstein/Landauer accounting
needs. Generic in the space; the guard is the precision being positive. -/
def a2FinitudeConstraint (X : Type*) [PseudoMetricSpace X]
    (S : Set X) (hK : IsCompact S) : ADLConstraint ℝ where
  guard ε := 0 < ε
  assert_ ε := ∃ net ⊆ S, net.Finite ∧ S ⊆ ⋃ x ∈ net, Metric.ball x ε

/-- **The finitude constraint HOLDS**, unconditionally on its guard —
discharged by `finitePrecision_finite_net`, i.e. by the theorem that resolved
Stewart–Eliasmith's three apparently-inconsistent claims. This one is not
merely entailed under an extra physical law: compactness alone pays it. -/
theorem a2Finitude_holds (X : Type*) [PseudoMetricSpace X]
    (S : Set X) (hK : IsCompact S) :
    (a2FinitudeConstraint X S hK).Holds := fun _ε hε =>
  finitePrecision_finite_net S hK hε

/-! ### The general operating point, and the monotone exchange rate (s768)

The anchor instance answers the census; the general form makes the clause an
architecture-family statement: every operating point `(P, T)` carries its own
ceiling, and the finitude clause's precision parameter trades monotonically
against state count — the exchange rate a thermodynamic condition needs in
order to bite (AwarenessBridge's own phrasing, now in ADL form). -/

/-- The Landauer ceiling at an arbitrary operating point: `P / (kB · T · l)`
erasures per second, with `l` the caller's rational bracket for `ln 2` (the
same hypothesis-bracket discipline as the anchor instance). -/
noncomputable def landauerCeiling (P T l : ℝ) : ℝ :=
  P / ((1380649 : ℝ) / 10 ^ 29 * T * l)

/-- **The A2 Landauer constraint at a general operating point**: when the
agent's meter reads `(P, T)`, assert the erasure rate sits under that point's
own ceiling. -/
def a2LandauerConstraintAt (P T l : ℝ) : ADLConstraint MeteredAgentState where
  guard s := s.power_W = P ∧ s.temp_K = T
  assert_ s := s.eraseRate ≤ landauerCeiling P T l

/-- **Entailment at every operating point.** Under positive temperature and
bracket value, Landauer's law (`rate · kB·T·l ≤ power`) delivers the assert
clause — the general form of `a2Landauer_entailed_by_physics`, one
`le_div_iff₀` instead of the anchor's `nlinarith`. -/
theorem a2LandauerAt_entailed_by_physics (P T l : ℝ) (hT : 0 < T) (hl : 0 < l)
    (s : MeteredAgentState)
    (hguard : (a2LandauerConstraintAt P T l).guard s)
    (hlandauer : s.eraseRate * ((1380649 : ℝ) / 10 ^ 29 * s.temp_K * l)
      ≤ s.power_W) :
    (a2LandauerConstraintAt P T l).assert_ s := by
  obtain ⟨hp, hTeq⟩ := hguard
  show s.eraseRate ≤ landauerCeiling P T l
  rw [hTeq, hp] at hlandauer
  have hden : (0 : ℝ) < (1380649 : ℝ) / 10 ^ 29 * T * l := by positivity
  rw [landauerCeiling, le_div_iff₀ hden]
  exact hlandauer

/-- The anchor sits inside the general form: at `(20 W, 310 K)` the general
ceiling is under the anchor's `6.8 × 10²¹` bound — the upper half of the
Validation bracket, re-proved here from the same rational arithmetic so the
two instances visibly agree. -/
theorem landauerCeiling_anchor_lt (l : ℝ)
    (hlo : (6931 : ℝ) / 10000 < l) :
    landauerCeiling 20 310 l < 68 / 10 * 10 ^ 21 := by
  have hlpos : (0 : ℝ) < l := by linarith
  have hden : (0 : ℝ) < (1380649 : ℝ) / 10 ^ 29 * 310 * l := by positivity
  rw [landauerCeiling, div_lt_iff₀ hden]
  nlinarith [hlo, hlpos]

/-- **Coarser precision never violates the finitude clause** — the ADL form
of `coarser_precision_reuses_net`: any net witnessing the assert at `ε`
witnesses it at every `ε' ≥ ε`. The resolution/state-count exchange rate is
monotone, which is exactly what lets a budget statement bite. -/
theorem a2Finitude_assert_mono (X : Type*) [PseudoMetricSpace X]
    (S : Set X) (hK : IsCompact S) {ε ε' : ℝ} (hεε' : ε ≤ ε')
    (h : (a2FinitudeConstraint X S hK).assert_ ε) :
    (a2FinitudeConstraint X S hK).assert_ ε' := by
  obtain ⟨net, hsub, hfin, hcover⟩ := h
  exact ⟨net, hsub, hfin, coarser_precision_reuses_net S net hεε' hcover⟩

/-! ### Inline probes (CLAUDE.md core principle 6) -/

section Probes

-- The brain-anchor state, at a rate under the ceiling: the guard fires and
-- physics discharges the assertion through the entailment theorem's shape.
example :
    a2LandauerConstraint.guard ⟨20, 310, 10 ^ 15⟩ := by
  constructor <;> rfl

-- The Landauer entailment at the anchor, applied: a concrete rate obeying
-- the physical law lands under the ADL ceiling.
example (l : ℝ) (hlo : (6931 : ℝ) / 10000 < l) (hhi : l < 6932 / 10000)
    (s : MeteredAgentState) (hg : a2LandauerConstraint.guard s)
    (hr : 0 ≤ s.eraseRate)
    (hl : s.eraseRate * ((1380649 : ℝ) / 10 ^ 29 * s.temp_K * l) ≤ s.power_W) :
    s.eraseRate < 68 / 10 * 10 ^ 21 :=
  a2Landauer_entailed_by_physics l hlo hhi s hg hr hl

-- The finitude constraint holds for every compact state space.
example : ((a2FinitudeConstraint ℝ (Set.Icc 0 1) isCompact_Icc).Holds) :=
  a2Finitude_holds ℝ (Set.Icc 0 1) isCompact_Icc

end Probes

end Cognition

end PhysProof

/-! ## Certificates -/

assert_no_sorry PhysProof.Cognition.ADLConstraint.Holds
assert_no_sorry PhysProof.Cognition.a2LandauerConstraint
assert_no_sorry PhysProof.Cognition.a2Landauer_entailed_by_physics
assert_no_sorry PhysProof.Cognition.a2FinitudeConstraint
assert_no_sorry PhysProof.Cognition.a2Finitude_holds

-- §2' — the general operating point + the monotone exchange rate (s768).
assert_no_sorry PhysProof.Cognition.landauerCeiling
assert_no_sorry PhysProof.Cognition.a2LandauerConstraintAt
assert_no_sorry PhysProof.Cognition.a2LandauerAt_entailed_by_physics
assert_no_sorry PhysProof.Cognition.landauerCeiling_anchor_lt
assert_no_sorry PhysProof.Cognition.a2Finitude_assert_mono
