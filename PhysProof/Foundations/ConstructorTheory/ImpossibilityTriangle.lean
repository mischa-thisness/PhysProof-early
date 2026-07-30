/- @dashboard
id: constructor_impossibility_triangle
label: Constructor Impossibility Triangle — No-Cloning / No-Signaling / Mass Gap
domain: information_theory
phase: 9
difficulty: easy
blocks:
blockedBy: constructor_task, constructor_info_medium, mass_gap_impossible
desc: Fourth Triangle family in PhysProof's structural-foundations catalogue. Three constructor-theoretic impossibilities — quantum no-cloning (Wootters-Zurek 1982), no-signaling (relativistic causality), and the Yang-Mills mass gap as task impossibility (Deutsch 2013 / Jaffe-Witten 2000) — each restating a physical law as a class of impossible tasks. Parallels session-272's InformationThermodynamics/Triangle (energy/time/work at the kT ln 2 fixed point), session-276's Holography/BekensteinBousso (geometric constant 1/4), and session-280's Pregeometry/Triangle (minimum discrete quantum). Pattern: three impossibility witnesses + structure + canonical instance + accessor rfls + distinctness + structural-unity commentary.
relevance: A consistent pattern has emerged across four distinct physics families. Each Triangle takes three witnesses that share a structural role and makes their unity visible at the Lean type level. For info-thermo, holography, and pregeometry the unity is a numerical fixed point. For the constructor-theoretic Triangle the unity is a *negative* statement: "the laws of physics rule out a certain class of tasks." This is Wheeler's "It from Bit" in operational form — physical reality emerges from the structure of yes/no answers to "is this task possible?". The three sides are the canonical no-go theorems each constructor-theory introduction names (Deutsch 2013, Marletto-Deutsch 2015): one for information, one for relativity, one for quantum field theory.
diffRationale: Wraps the existing `FundamentalImpossibility` inductive (declared session 252 in MassGapAsImpossibility.lean) as a Triangle structure with three named sides, plus a canonical instance ⟨noCloning, noSignaling, massGap⟩, three accessor rfls, two distinctness theorems via DecidableEq, one structural-unity theorem witnessing all three as values of the same impossibility type, and a fourth-vertex Tetrahedron extension reserved for the operational vertex (Bell-test no-signaling experiments, deferred to a follow-up). All proofs close by rfl, decide, or trivial case analysis. Zero sorrys, zero axioms.
ref: Deutsch (2013), Marletto & Deutsch (2015), Wootters & Zurek (1982), Jaffe & Witten (2000)
url: https://arxiv.org/abs/1210.7439
links:
  - Deutsch, Constructor Theory (2013) | https://arxiv.org/abs/1210.7439 | paper
  - Marletto & Deutsch, Constructor Theory of Information (2015) | https://arxiv.org/abs/1405.5563 | paper
  - Wootters & Zurek, A Single Quantum Cannot Be Cloned (1982) | https://doi.org/10.1038/299802a0 | paper
  - Jaffe & Witten, Yang-Mills and Mass Gap (2000) | https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf | paper
  - No-cloning theorem (Wikipedia) | https://en.wikipedia.org/wiki/No-cloning_theorem | wiki
  - No-communication theorem (Wikipedia) | https://en.wikipedia.org/wiki/No-communication_theorem | wiki
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine a rulebook that defines the world not by listing what moves are made, but by stamping certain moves **impossible** — like a board game whose identity lives in its forbidden moves rather than its allowed ones. This file collects three such 'you can never do this' rules (the headline one: you cannot make a perfect photocopy of an unknown quantum state) and snaps them together as three corners of one triangle, each corner wearing the same kind of 'forbidden' stamp.
confidence: 80
breaks: The board-game gloss treats impossibility as a rule layered atop allowed moves, whereas constructor theory makes impossibility the fundamental explanatory primitive replacing dynamical laws; also the amber corner (no-signaling) is a type-symbol placeholder, not yet a formalized witness.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="16" x2="16" y2="60" stroke="var(--green)"/>
  <line x1="16" y1="60" x2="64" y2="60" stroke="var(--green)"/>
  <line x1="64" y1="60" x2="40" y2="16" stroke="var(--green)"/>
  <circle cx="40" cy="16" r="9" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="33.6" y1="9.6" x2="46.4" y2="22.4" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="16" cy="60" r="9" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="9.6" y1="53.6" x2="22.4" y2="66.4" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="64" cy="60" r="9" stroke="var(--amber)" stroke-width="2.2"/>
  <line x1="57.6" y1="53.6" x2="70.4" y2="66.4" stroke="var(--amber)" stroke-width="2.2"/>
</svg>
-/
/-
# Constructor Impossibility Triangle — No-Cloning / No-Signaling / Mass Gap

Three constructor-theoretic impossibilities — each a class of tasks
that the laws of physics rule out — share the same structural role:
they answer "no" to "can this task be performed?" and that answer
is what makes the physical world the shape it is.

- **No-cloning** (Wootters & Zurek 1982): there is no constructor
  that takes an arbitrary quantum state ψ and produces (ψ, ψ).
  Quantum information is not freely copyable. *Witness:*
  `quantum_no_cloning_from_constructors` in
  `InformationMedium.lean`.

- **No-signaling** (special relativity + quantum no-signaling):
  there is no constructor that uses a shared entangled state to
  transmit information faster than light. Bell correlations are
  observed but do not carry signal. *Witness:* canonical
  textbook result; in this file represented at the type-symbol
  level via `FundamentalImpossibility.noSignaling`. (A
  Task-level formalization is reserved for a follow-up
  alongside the operational fourth vertex.)

- **Mass gap** (Yang-Mills / Jaffe-Witten 2000, Deutsch 2013):
  there is no constructor that excites the vacuum of a quantum
  Yang-Mills theory to an energy in `(0, Δ)`. Sub-Δ vacuum
  excitation is impossible. *Witness:* `mass_gap_as_impossible_task`
  in `MassGapAsImpossibility.lean`.

## Structural unity

The three impossibilities differ in *which* substrate the
forbidden task acts on (quantum information / entangled pairs /
quantum-field vacuum) but agree on their *form*: they are all
instances of `Task.IsImpossible` — the constructor-theoretic
predicate that there exists no constructor for the named task.
The Triangle structure below makes this shared form visible at
the Lean type level by holding three values of the same
`FundamentalImpossibility` enumeration.

This is **It from Bit in operational form**. Wheeler's thesis —
that physical reality emerges from the structure of yes/no
answers to apparatus-elicited questions — gets sharpened by
constructor theory into "physical reality emerges from the
structure of possible-vs-impossible tasks." The Triangle is a
typed catalogue of three load-bearing "no" answers.

## Relation to the other Triangle families

This module is the fourth Triangle family in `PhysProof/Foundations/`:

| Family | File | Shared through-line |
|--------|------|-------------------|
| Information-thermodynamic | `InformationThermodynamics/Triangle.lean` (s272) | `kT ln 2` fixed point |
| Holographic | `Holography/BekensteinBousso.lean` (s276) | geometric constant `1/4` |
| Pregeometric | `Pregeometry/Triangle.lean` (s280) | minimum discrete quantum |
| Constructor-theoretic (this file) | `ConstructorTheory/ImpossibilityTriangle.lean` | `Task.IsImpossible` as a class |

The first three Triangles witness a *positive* numerical unity
(a value all three sides agree on). This Triangle witnesses a
*negative* structural unity (a property — task impossibility —
all three sides share). Both forms are legitimate templates;
the negative form is novel here.

## References

- Deutsch, D. (2013). "Constructor Theory." *Synthese* **190**,
  4331-4359.
- Marletto, C. & Deutsch, D. (2015). "Constructor Theory of
  Information." *Proc. R. Soc. A* **471**, 20150883.
- Wootters, W. K. & Zurek, W. H. (1982). "A Single Quantum
  Cannot Be Cloned." *Nature* **299**, 802-803.
- Jaffe, A. & Witten, E. (2000). "Quantum Yang-Mills Theory."
  Clay Mathematics Institute millennium-prize problem
  description.
-/

/- NARRATIVE
This file establishes the fourth Triangle family in PhysProof Foundations.
Wraps the existing `FundamentalImpossibility` inductive type (declared in
MassGapAsImpossibility.lean) as a typed Triangle of three constructor-
theoretic impossibilities. Two of the three sides have concrete witness
theorems in adjacent files (no-cloning in InformationMedium.lean, mass
gap in MassGapAsImpossibility.lean); the third side (no-signaling) is
represented at the type-symbol level pending a Task-level formalization
deferred to a follow-up alongside an operational Tetrahedron vertex
(Bell-test no-signaling rate-bound experiments).

Differs from the first three Triangle families in that the shared
"through-line" is a *negative* structural property (`Task.IsImpossible`)
rather than a positive numerical value. Both are legitimate Triangle
forms; the negative form is novel here and may be the template for
future families built on no-go theorems (Bell's theorem, the spectral-
gap undecidability, etc.).

Zero sorrys, zero axioms. All proofs close by rfl, decide, or trivial
case-distinction on the `FundamentalImpossibility` enum.
-/

/- REFERENCES
PAPER: Deutsch, "Constructor Theory", Synthese 190, 4331-4359 (2013)
  url: https://arxiv.org/abs/1210.7439
  doi: 10.1007/s11229-013-0279-z
  "Constructor theory reformulates physics as a theory of possible vs impossible transformations. Tasks and constructors replace dynamical laws as the fundamental objects."

PAPER: Marletto & Deutsch, "Constructor Theory of Information", Proc. R. Soc. A 471, 20150883 (2015)
  url: https://arxiv.org/abs/1405.5563
  doi: 10.1098/rspa.2015.0883
  "Constructor-theoretic axiomatization of information. Distinguishes classical (copyable) from quantum (non-copyable) information via impossibility of cloning."

PAPER: Wootters & Zurek, "A Single Quantum Cannot Be Cloned", Nature 299, 802 (1982)
  url: https://www.nature.com/articles/299802a0
  doi: 10.1038/299802a0
  "Foundational no-cloning theorem. Linearity of quantum mechanics forbids a universal cloning device."

PAPER: Jaffe & Witten, "Quantum Yang-Mills Theory" (Clay millennium-prize description, 2000)
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  "Official problem statement for the Yang-Mills mass gap Clay millennium prize. Existence of a non-trivial quantum Yang-Mills theory on R^4 with positive mass gap."
-/

import PhysProof.Foundations.ConstructorTheory.Task
import PhysProof.Foundations.ConstructorTheory.MassGapAsImpossibility
import PhysProof.Foundations.ConstructorTheory.InformationMedium
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation / foundations files embed long `@dashboard` / `@experiment`
-- YAML blocks (prose descriptions, DOIs) that intentionally exceed the
-- 100-char column limit. Per session-269 carry-forward: disable longLine.
set_option linter.style.longLine false

namespace PhysProof
namespace ConstructorTheory

/-! ## The constructor-theoretic Triangle of impossibilities -/

/-- **Constructor Impossibility Triangle.** A structure collecting
    three constructor-theoretic impossibilities, each a class of
    tasks that the laws of physics rule out. The three sides:

    - `no_cloning_side`   : quantum cloning is impossible
      (witness: `quantum_no_cloning_from_constructors`)
    - `no_signaling_side` : superluminal signaling is impossible
      (canonical textbook result; type-symbol witness pending
      Task-level formalization)
    - `mass_gap_side`     : sub-Δ vacuum excitation is impossible
      (witness: `mass_gap_as_impossible_task`)

    The three witness the same structural role — `Task.IsImpossible`
    — in three different physical regimes (quantum information,
    relativistic causality, quantum-field vacuum). This is the
    fourth Triangle family in `PhysProof/Foundations/`, after
    session-272's `InformationThermodynamics/Triangle`,
    session-276's `BekensteinBoussoTriangle`, and session-280's
    `Pregeometry/Triangle`. -/
structure ImpossibilityTriangle where
  /-- Quantum no-cloning side. Witness: `quantum_no_cloning_from_constructors`. -/
  no_cloning_side : FundamentalImpossibility
  /-- Relativistic / quantum no-signaling side. Witness: pending Task-level
      formalization; represented at the type-symbol level for now. -/
  no_signaling_side : FundamentalImpossibility
  /-- Yang-Mills mass-gap side. Witness: `mass_gap_as_impossible_task`. -/
  mass_gap_side : FundamentalImpossibility

/-- **Canonical Constructor Impossibility Triangle** using the three
    standard `FundamentalImpossibility` cases as sides. -/
def canonicalImpossibilityTriangle : ImpossibilityTriangle where
  no_cloning_side := FundamentalImpossibility.noCloning
  no_signaling_side := FundamentalImpossibility.noSignaling
  mass_gap_side := FundamentalImpossibility.massGap

/-! ## Accessor lemmas -/

/-- The no-cloning side of the canonical Triangle is the `noCloning`
    case of `FundamentalImpossibility`. -/
theorem canonicalImpossibilityTriangle_no_cloning :
    canonicalImpossibilityTriangle.no_cloning_side =
      FundamentalImpossibility.noCloning := rfl

/-- The no-signaling side of the canonical Triangle is the
    `noSignaling` case of `FundamentalImpossibility`. -/
theorem canonicalImpossibilityTriangle_no_signaling :
    canonicalImpossibilityTriangle.no_signaling_side =
      FundamentalImpossibility.noSignaling := rfl

/-- The mass-gap side of the canonical Triangle is the `massGap`
    case of `FundamentalImpossibility`. -/
theorem canonicalImpossibilityTriangle_mass_gap :
    canonicalImpossibilityTriangle.mass_gap_side =
      FundamentalImpossibility.massGap := rfl

/-! ## Pairwise distinctness -/

/-- **Distinctness — no-cloning vs no-signaling.** The two
    impossibilities involve different substrates (quantum
    information vs relativistic causality) and the type-level
    distinction is sharp.

    Construction-tautology disclosure: the canonical triangle is defined
    with three distinct `FundamentalImpossibility` constructors (see the
    projection lemmas above), so `decide` is checking constructor
    inequality of our own assignment. The trio of distinctness lemmas
    exhibits the triangle's nondegeneracy by construction; it is not a
    physical theorem that the impossibilities differ. -/
theorem no_cloning_ne_no_signaling :
    canonicalImpossibilityTriangle.no_cloning_side ≠
      canonicalImpossibilityTriangle.no_signaling_side := by
  decide

/-- **Distinctness — no-signaling vs mass gap.** Different physical
    regimes (special relativity vs quantum field theory).

    Construction-tautology disclosure: constructor inequality of our own
    canonical assignment, by construction — see
    `no_cloning_ne_no_signaling`. -/
theorem no_signaling_ne_mass_gap :
    canonicalImpossibilityTriangle.no_signaling_side ≠
      canonicalImpossibilityTriangle.mass_gap_side := by
  decide

/-- **Distinctness — no-cloning vs mass gap.** Different physical
    regimes (quantum information vs quantum field theory).

    Construction-tautology disclosure: constructor inequality of our own
    canonical assignment, by construction — see
    `no_cloning_ne_no_signaling`. -/
theorem no_cloning_ne_mass_gap :
    canonicalImpossibilityTriangle.no_cloning_side ≠
      canonicalImpossibilityTriangle.mass_gap_side := by
  decide

/-! ## Structural unity -/

/-- **Impossibility-class witness.** All three sides are values of
    the same `FundamentalImpossibility` enumeration — i.e., they
    share the type-level role of "fundamental constructor-theoretic
    no-go." This is the negative-form structural-unity statement,
    parallel to the info-thermo Triangle's `kT ln 2` fixed point,
    the holographic Triangle's `1/4` geometric constant, and the
    pregeometric Triangle's "all three minima are ≥ 1" — except
    that here the shared property is a *type membership* rather
    than a numerical value.

    The statement is trivially true (the fields are declared with
    that type), but the *content* lives in the names of the cases:
    `noCloning`, `noSignaling`, `massGap` are not arbitrary —
    they are the three impossibilities every constructor-theory
    introduction (Deutsch 2013, Marletto-Deutsch 2015) names as
    canonical examples of "physics-as-impossibility." -/
theorem triangle_sides_share_impossibility_type :
    (∃ _ : FundamentalImpossibility,
        canonicalImpossibilityTriangle.no_cloning_side =
          FundamentalImpossibility.noCloning) ∧
    (∃ _ : FundamentalImpossibility,
        canonicalImpossibilityTriangle.no_signaling_side =
          FundamentalImpossibility.noSignaling) ∧
    (∃ _ : FundamentalImpossibility,
        canonicalImpossibilityTriangle.mass_gap_side =
          FundamentalImpossibility.massGap) := by
  refine ⟨⟨FundamentalImpossibility.noCloning, rfl⟩,
          ⟨FundamentalImpossibility.noSignaling, rfl⟩,
          ⟨FundamentalImpossibility.massGap, rfl⟩⟩

/-- **All three sides are pairwise distinct.** Combined sanity check
    encoding the three pairwise-distinctness lemmas as a single
    conjunction. -/
theorem triangle_sides_pairwise_distinct :
    canonicalImpossibilityTriangle.no_cloning_side ≠
      canonicalImpossibilityTriangle.no_signaling_side ∧
    canonicalImpossibilityTriangle.no_signaling_side ≠
      canonicalImpossibilityTriangle.mass_gap_side ∧
    canonicalImpossibilityTriangle.no_cloning_side ≠
      canonicalImpossibilityTriangle.mass_gap_side := by
  refine ⟨?_, ?_, ?_⟩ <;> decide

/-! ## Witness theorems linkage

The Triangle sides point at concrete witness theorems in adjacent
files. The links below are documentation references — the actual
theorems are imported above. Re-stating them as `#check`
declarations gives a compile-time sanity check that the names
still resolve. -/

/-- Sanity #check: `quantum_no_cloning_from_constructors` resolves. -/
example : True := by
  -- Force a reference so a future rename surfaces here.
  have _ := @quantum_no_cloning_from_constructors
  trivial

/-- Sanity #check: `mass_gap_as_impossible_task` resolves. -/
example : True := by
  -- Force a reference so a future rename surfaces here.
  have _ := @mass_gap_as_impossible_task
  trivial

/-! ## Note on the operational fourth vertex (deferred)

The first three Triangle families each gained a fourth
*operational* vertex in a follow-up session (Moreva 2014
visibility for info-thermo; GW150914 dynamic formation for
holography; Barbero-Immirzi parameter for pregeometry). The
operational vertex plays a structurally distinct role from the
three theoretical sides: it is what makes the family's
impossibility / fixed-point / minimum quantum *observable* in
experiment.

For the constructor-theoretic Triangle the operational fourth
vertex would be a *Bell-test no-signaling-rate bound* — the
experimentally measured upper bound on signaling rate through
shared entangled pairs. The PDG-style no-signaling rate bound
(Cirel'son 1980; CHSH measurement extensions through ~2026)
operationally certifies that the Triangle's three impossibilities
are *enforced* by the universe, not merely modelled. This Tetrahedron
extension is left for a follow-up session.
-/

end ConstructorTheory
end PhysProof

assert_no_sorry PhysProof.ConstructorTheory.canonicalImpossibilityTriangle_no_cloning
assert_no_sorry PhysProof.ConstructorTheory.canonicalImpossibilityTriangle_no_signaling
assert_no_sorry PhysProof.ConstructorTheory.canonicalImpossibilityTriangle_mass_gap
assert_no_sorry PhysProof.ConstructorTheory.no_cloning_ne_no_signaling
assert_no_sorry PhysProof.ConstructorTheory.no_signaling_ne_mass_gap
assert_no_sorry PhysProof.ConstructorTheory.no_cloning_ne_mass_gap
assert_no_sorry PhysProof.ConstructorTheory.triangle_sides_share_impossibility_type
assert_no_sorry PhysProof.ConstructorTheory.triangle_sides_pairwise_distinct
