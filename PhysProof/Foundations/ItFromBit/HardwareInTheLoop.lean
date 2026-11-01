/- @dashboard
id: hardware_in_the_loop
label: Hardware-in-the-Loop Verification
phase: 6
difficulty: very_hard
blocks: digital_physics
blockedBy: bf_interpreter, bf_turing_complete
desc: Bridge between abstract BF computation and physical hardware execution.
relevance: Closes the loop in Wheeler's "It from Bit" — if the abstract BF gap detector
  computes hasGap correctly (proved in GapCorrectness.lean), and if the physical hardware
  faithfully executes BF programs (the hypothesis HardwareSpec, stated in this file; no
  concrete hardware is proved to satisfy it), then the physical silicon IS computing the
  gap verdict hasGap. (Motivation, not content: the Lean kernel checking this proof itself
  runs on silicon, which is not proved to satisfy HardwareSpec.)
ref: Wheeler 1990, Information, Physics, Quantum: The Search for Links; Landauer 1991, Information is Physical (Physics Today 44(5) 23)
---
# Verified Hardware-in-the-Loop for Digital Physics

This module connects Wheeler's abstract "It from Bit" thesis to physical computation.
It provides the scaffolding: if hardware meets `HardwareSpec`, every output the
abstract Lean semantics produces is also the hardware's output. This runs one way
only; nothing is said about runs that do not halt in the abstract semantics.

## Main definitions

- `HardwareSpec` : specification that hardware faithfully executes BF programs
- `hardware_preserves_gap_detection` : if hardware is faithful and abstract BF detects
  a gap, then the hardware also detects it

## Physics context

The key claim of digital physics is that physical computation IS physics — not
just a metaphor. If a BF program running on silicon computes `hasGap = true`,
and we prove that the BF program correctly decides `hasGap` (GapCorrectness.lean),
and the hardware faithfully runs the BF program (`HardwareSpec`, a hypothesis in
this file: no concrete hardware is proved to satisfy it), then the physical device
IS a proof witness of the gap verdict `hasGap`.

## Connection to the bootstrap

The Lean kernel checking this very proof is running on silicon whose behavior
is governed by QCD (the strong force binds the quarks in the CPU's atoms).
This self-reference is the heart of the "It from Bit" bootstrap picture. It is
motivation, not content: no theorem in this file concerns the QCD mass gap; the
theorem checked here is `hardware_preserves_gap_detection`.
-/

/- NARRATIVE
This file closes the loop in Wheeler's "It from Bit" by bridging abstract BF computation and
physical hardware execution. The HardwareSpec predicate defines what it means for a physical
device to faithfully execute a BF program: for every program, input and fuel at which the
abstract bfRunOnInput interpreter returns some output, the hardware returns that same output. The
theorem hardware_preserves_gap_detection then shows that if the abstract BF gap detector
returns "gap detected" (output [1]) and the hardware satisfies HardwareSpec, the physical
device also returns "gap detected." As motivation, not content: the Lean kernel checking
this proof runs on silicon whose atoms are bound by QCD, but nothing here computes or proves
anything about the QCD mass gap; the detector's hasGap takes a finite spectrum. The
formulation is axiom-free: HardwareSpec is a Prop that must be proved for any
concrete hardware model, avoiding kernel axioms about physical systems. The file contains no
sorry: hardware_preserves_gap_detection follows directly from HardwareSpec, which already
quantifies over every fuel, so fuel monotonicity of bfRun is not needed (it is proved
separately as bfRun_fuel_mono in GapCorrectnessComputation.lean).
-/

/- PLAIN
Imagine a recipe on paper that says "if you follow these steps, a light turns on." This file proves that any real kitchen which actually meets the recipe's requirements really will make the **light** turn on, exactly as the recipe predicts on paper. The single arrow runs one way: the gap between "what the plan says happens" and "what the real machine does" closes, so whenever the idealized calculation flags a result, the physical device flags the very same result.
confidence: 80
breaks: The arrow is one-directional (abstract detection ⇒ hardware detection) and rests on a precise fuel-bounded "meets the spec" hypothesis, not a casual notion of a kitchen loosely following a recipe.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="7" y="22" width="20" height="34" stroke="var(--text2)"/>
  <line x1="11" y1="31" x2="23" y2="31" stroke="var(--text2)"/>
  <line x1="11" y1="37" x2="23" y2="37" stroke="var(--text2)"/>
  <line x1="11" y1="43" x2="19" y2="43" stroke="var(--text2)"/>
  <circle cx="17" cy="50" r="3" fill="var(--green)" stroke="var(--green)"/>
  <line x1="30" y1="39" x2="44" y2="39" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="40,35 44,39 40,43" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="48" y="30" width="22" height="22" stroke="var(--text2)"/>
  <line x1="48" y1="36" x2="45" y2="36" stroke="var(--text2)"/>
  <line x1="48" y1="46" x2="45" y2="46" stroke="var(--text2)"/>
  <line x1="70" y1="36" x2="73" y2="36" stroke="var(--text2)"/>
  <line x1="70" y1="46" x2="73" y2="46" stroke="var(--text2)"/>
  <circle cx="59" cy="41" r="4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Wheeler, "Information, Physics, Quantum: The Search for Links" in Complexity, Entropy and the Physics of Information (1990)
  url: https://philpapers.org/rec/WHEIFB
  "The foundational 'It from Bit' essay whose hardware-in-the-loop closure this file formalizes."

PAPER: Landauer, "The physical nature of information", Physics Letters A 217 (1996) 188-193
  url: https://doi.org/10.1016/0375-9601(96)00453-7
  doi: 10.1016/0375-9601(96)00453-7
  cited_by: 1156
  "Information is physical -- computation requires a physical substrate, grounding the hardware spec."

PAPER: Deutsch, "Quantum Theory, the Church-Turing Principle and the Universal Quantum Computer", Proc. R. Soc. A 400 (1985) 97-117
  url: https://doi.org/10.1098/rspa.1985.0070
  doi: 10.1098/rspa.1985.0070
  cited_by: 5892
  "Physical Church-Turing thesis: every physically realizable computation can be simulated by a universal quantum computer."
-/

import PhysProof.Foundations.ItFromBit.Interpreter
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- Specification that a hardware implementation faithfully executes BF programs.

A hardware implementation satisfies this spec if, whenever the abstract
`bfRunOnInput` interpreter produces output at some fuel level, the hardware
produces the same output. This encodes physical faithfulness: if the program
halts with output `out` in the abstract semantics, the hardware also returns `out`.

The original formulation (∃ fuel, execute = bfRunOnInput fuel) was too weak:
it allowed hardware to agree at a fuel level where the program hadn't halted yet,
making `hardware_preserves_gap_detection` unprovable. Session 165 strengthened it.

## Why this is an axiom-free formulation
Rather than axiomatizing hardware behavior (which would add kernel axioms),
we define a *specification* that any concrete hardware model must satisfy.
The specification is a Prop — you prove it for your specific hardware model. -/
def HardwareSpec (execute : List BFInstruction → List UInt8 → Option (List UInt8)) : Prop :=
  ∀ (prog : List BFInstruction) (input : List UInt8) (fuel : Nat) (out : List UInt8),
    bfRunOnInput prog input fuel = some out →
    execute prog input = some out

/-- If hardware satisfies the spec and the abstract computation detects a gap
(returns `some [1]` at some fuel level), then the hardware also returns `some [1]`. -/
theorem hardware_preserves_gap_detection
    (execute : List BFInstruction → List UInt8 → Option (List UInt8))
    (hspec : HardwareSpec execute)
    (prog : List BFInstruction) (input : List UInt8)
    (fuel : Nat)
    (hgap : bfRunOnInput prog input fuel = some [1]) :
    execute prog input = some [1] :=
  hspec prog input fuel [1] hgap

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry hardware_preserves_gap_detection
end PhysProof
-- ============================================================
