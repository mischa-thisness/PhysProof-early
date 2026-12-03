/- @dashboard
id: finite_mass
label: Finite Mass (m < ∞)
phase: 5
difficulty: easy
blocks: ym_mass_gap
blockedBy:
desc: Mass gap is finite
ref: Jaffe & Witten
url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
links:
  - Douglas 2009: Mass in Quantum Yang-Mills Theory (Comment on a Clay Millennium Problem) | https://arxiv.org/abs/0911.1013 | paper
  - Mosaffa 2025: A Constructive Proof of Existence and Mass Gap for Pure SU(3) Yang-Mills in 4D | https://arxiv.org/abs/2506.00284 | paper
---
-/

/- @dashboard
id: ym_mass_gap
label: Yang-Mills Mass Gap
phase: 5
difficulty: millennium
blocks:
blockedBy: wightman, mass_gap_def, ym_equations, compact_simple, continuum, bf_bridge
milestone: true
desc: THE Clay Millennium Prize Problem: existence of a non-trivial Yang-Mills QFT with mass gap > 0
relevance: The ultimate target of the entire project. Worth $1,000,000. Every module, every theorem, every sorry exists because of this problem. The formal statement in Lean is itself a contribution to mathematics -- it pins down what "mass gap" means rigorously.
diffRationale: Millennium. This is an unsolved problem in mathematics. No one knows how to prove it. 0 open sorrys since s250 — but read that closure precisely: the main theorem and the theorem named for 3D are conditional-form, and their _unconditional companions discharge against the explicit Mathlib-debt axiom constructive_yang_mills_existence_axiom (4D) and the OS-reconstruction axiom (the 3D-named companion, trivial vacuum, stated over 4D); the axioms, not proofs, carry the millennium content. yang_mills_lattice_mass_gap is an arithmetic interface stub with no spectral content (the genuine result is lattice_massGap_pos in MassGapFromLattice.lean). free_scalar_has_mass_gap and yang_mills_it_from_bit delegate to other files. bf_bridge sits in blockedBy as the import feeding the yang_mills_it_from_bit corollary; it is not a prerequisite of the gap theorems' proofs.
integrity: 67
findings: 1
contagion: 3
auditDate: 2026-03-17
ref: Jaffe & Witten, Clay Millennium Problem Statement
url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
links:
  - Yang-Mills existence and mass gap | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap | wiki
  - Clay: Yang-Mills problem statement (PDF) | https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf | paper
  - Clay: Yang-Mills page | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Millennium Prize Problems | https://en.wikipedia.org/wiki/Millennium_Prize_Problems | wiki
  - Wightman axioms | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Mass gap | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Yang-Mills theory | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Asymptotic freedom | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Lattice gauge theory | https://en.wikipedia.org/wiki/Lattice_gauge_theory | wiki
  - Osterwalder-Schrader axioms | https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms | wiki
  - Constructive quantum field theory | https://en.wikipedia.org/wiki/Constructive_quantum_field_theory | wiki
  - Color confinement | https://en.wikipedia.org/wiki/Color_confinement | wiki
---
# Yang-Mills Existence and Mass Gap

## Research by Gemini

**What it is:** The literal Millennium Prize Problem. The statement requires two things: 1) Construct a 4D Quantum Yang-Mills theory rigorously for a compact simple gauge group $G$, and 2) Prove that the lowest energy state above the vacuum exists and is strictly positive ($\Delta > 0$).

**Role in PhysProof:** The final boss module of the repository!

This file states the [Clay Millennium Prize Problem](https://en.wikipedia.org/wiki/Millennium_Prize_Problems):

  *For any compact simple gauge group G, there exists a non-trivial
   quantum [Yang-Mills theory](https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory)
   on R^4 satisfying the [Wightman axioms](https://en.wikipedia.org/wiki/Wightman_axioms)
   whose Hamiltonian has a [mass gap](https://en.wikipedia.org/wiki/Mass_gap)
   Delta > 0.*

## Problem statement

The [official problem](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf)
(Jaffe & Witten, 2000) asks to:

1. **Prove existence:** Construct a quantum Yang-Mills theory for any
   compact simple gauge group G. The theory must satisfy the
   [Wightman axioms](https://en.wikipedia.org/wiki/Wightman_axioms)
   (or [Osterwalder-Schrader axioms](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms)).

2. **Prove mass gap:** Show that in the vacuum representation, the
   Hamiltonian H has a [spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics)):
   sigma(H) in {0} union [Delta, infinity) for some Delta > 0.

## Why this matters

The [mass gap](https://en.wikipedia.org/wiki/Mass_gap) explains
[confinement](https://en.wikipedia.org/wiki/Color_confinement): why quarks
are never observed in isolation, why the strong force has finite range, and
why protons and neutrons have mass. Without a mass gap, there would be no
stable hadrons, no atoms, no chemistry, no life.

[Asymptotic freedom](https://en.wikipedia.org/wiki/Asymptotic_freedom)
(Gross-Wilczek-Politzer, Nobel 2004) shows the coupling constant decreases
at high energies, but the low-energy behavior -- where the mass gap lives --
is non-perturbative and remains unproven.

## Main definitions

* `PhysProof.yangMillsFieldContent` -- the field content of Yang-Mills theory
* `PhysProof.yang_mills_existence_and_mass_gap` -- **THE MILLENNIUM PRIZE THEOREM**

## Partial results

* `PhysProof.yang_mills_lattice_mass_gap` -- arithmetic interface stub (genuine lattice result: `lattice_massGap_pos`, MassGapFromLattice.lean)
* `PhysProof.yang_mills_3d_mass_gap` -- named for the 3D mass gap (known, not formalized);
  conditional form whose Lean statement is over 4D, the same proposition as `lattice_to_wightman`
* `PhysProof.free_scalar_has_mass_gap` -- free field mass gap (sanity check)
* `PhysProof.yang_mills_it_from_bit` -- Wheeler's "It from Bit" for Yang-Mills

## Attack strategies

Two strategies are encoded in PhysProof:
1. **Lattice strategy** (`MassGapFromLattice.lean`): Discretize spacetime,
   prove the gap on a finite [lattice](https://en.wikipedia.org/wiki/Lattice_gauge_theory),
   take the [continuum limit](https://en.wikipedia.org/wiki/Continuum_limit).
2. **Euclidean strategy** (`MassGapFromOS.lean`): Construct the
   [Euclidean theory](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms),
   prove exponential decay of Schwinger functions, reconstruct via OS.

Both converge to the same theorem statement in this file.

## Status in PhysProof

- [x] Theorem stated (this file)
- [x] Yang-Mills classical field theory (`YangMillsClassical.lean`)
- [x] Wightman axioms (`WightmanAxioms.lean`)
- [x] Lattice strategy scaffold (`MassGapFromLattice.lean`)
- [x] OS strategy scaffold (`MassGapFromOS.lean`)
- [x] It from Bit bridge (`ItFromBitBridge.lean`)
- [ ] Proof -- **OPEN PROBLEM** (Prize: $1,000,000 USD)
-/

/- REFERENCES
OPEN: Clay Institute Yang-Mills Existence and Mass Gap
  url: https://www.claymath.org/millennium/yang-mills-and-mass-gap/
  doi: 10.4172/2090-0902.1000171
  "Millennium Prize Problem -- prove existence of quantum Yang-Mills theory on R^4 with gauge group SU(N) and mass gap Delta > 0"

PAPER: Jaffe & Witten, Quantum Yang-Mills Theory
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  doi: 10.1142/9789812778352_0040
  "Official problem statement defining the mathematical requirements for a valid solution"

PAPER: Jaffe & Witten
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  doi: 10.1142/9789814350198_0018

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Magnen, Rivasseau & Sénéor (1993)](https://scholar.google.com/scholar?q=Magnen%2C%20Rivasseau%20%26%20S%C3%A9n%C3%A9or%20%281993%29)
  url: https://scholar.google.com/scholar?q=Magnen%2C%20Rivasseau%20%26%20S%C3%A9n%C3%A9or%20%281993%29
  doi: 10.1007/BF02097397
-/

/- NARRATIVE
This file states the Yang-Mills existence and mass gap problem -- one of seven Millennium
Prize Problems worth $1,000,000 -- as a formal theorem in Lean 4, pinning down exactly
what a rigorous solution must deliver: a Hilbert space, a Wightman quantum field theory
for any compact simple gauge group, non-triviality, a spectral gap Delta > 0 in the
Hamiltonian, and a classical limit recovering the Yang-Mills Lagrangian. The
formalization follows the official problem statement of Jaffe and Witten (2000), encoding
the gauge field content as Fin 4 x Fin (dim g) components -- 32 for SU(3) (QCD's eight
gluons), 12 for SU(2) -- and requiring the full Wightman axiom package (W0-W7) rather
than the weaker Osterwalder-Schrader reconstruction. Alongside the main 4D theorem, the
file states two partial results: an interface stub for the finite-lattice mass gap (the
physical statement, provable via Perron-Frobenius for the compact transfer matrix, lives
in MassGapFromLattice.lean) and a statement named for the 3D Yang-Mills mass gap
(established by Magnen, Rivasseau, and Seneor in 1993 but never formalized), whose Lean statement is
over 4D. The mass gap
is the mechanism behind quark confinement: it explains why the strong force has finite
range, why isolated quarks are never observed, and ultimately why protons and neutrons --
and thus all ordinary matter -- have mass. The file now contains zero open sorrys, and
that closure is honest only when read precisely: the main 4D theorem and the theorem named for 3D
survive as conditional forms (their premises axiomatize the unconstructed QFT), while
their _unconditional companions discharge against the explicit Mathlib-debt axiom
constructive_yang_mills_existence_axiom (4D) and the OS-reconstruction axiom with the
trivial vacuum (3D-named companion) -- the axioms, not the proofs, carry the unsolved millennium
content.
The finite-lattice statement is an elementary-arithmetic interface stub with no spectral
content (the genuine lattice result lives in MassGapFromLattice.lean), and the "It from
Bit" bridge theorem -- stated since s648 against the theory's own Hamiltonian, the time
component of the energy-momentum operator -- delegates to ItFromBitBridge.lean. The
principal obstruction remains non-perturbative control of the renormalization group flow
in the continuum limit.
-/

/- PLAIN
Picture a staircase whose bottom step floats a fixed height above the floor: you cannot rise just a tiny bit, because the smallest possible move already costs that whole **gap**. A Yang-Mills mass gap says exactly this about the strong nuclear force's quantum field — its lightest real particle (a "glueball") costs a minimum, strictly positive amount of energy, with nothing allowed in the empty space just above the vacuum. That floor-to-first-step gap is why the strong force reaches only across a nucleus and then stops, and why you never catch a single quark on its own: pulling two apart costs ever more energy, so they stay locked together, and that locked-up energy is most of the mass of every proton and neutron — most of the mass of ordinary matter. Proving the gap exists (not just assuming it) is the million-dollar problem this file states.
confidence: 80
breaks: the staircase suggests a whole ladder of evenly spaced steps, but the theorem only guarantees the FIRST gap above the vacuum — it says nothing about the spacing of the higher spectrum.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="68" x2="70" y2="68" stroke="var(--text2)"/>
  <line x1="22" y1="44" x2="62" y2="44" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="26" y1="32" x2="58" y2="32" stroke="var(--text2)"/>
  <line x1="26" y1="23" x2="58" y2="23" stroke="var(--text2)"/>
  <g stroke="var(--green)">
    <line x1="14" y1="67" x2="14" y2="45"/>
    <path d="M11 49 l3 -4 l3 4"/>
    <path d="M11 63 l3 4 l3 -4"/>
  </g>
</svg>
-/

import Mathlib.Analysis.CStarAlgebra.Module.Constructions
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.Fintype.Prod
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Targets.ItFromBitBridge
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral

namespace PhysProof

/-! ### Yang-Mills field content -/

/-- The field content of Yang-Mills theory with gauge group G.

    The fields are the components of the gauge connection A_mu^a,
    with mu = 0,1,2,3 spacetime indices and a = 1,...,dim(g) Lie algebra
    indices. The field index type is Fin 4 x Fin (lieDim G).

    For SU(3) (QCD): 4 x 8 = 32 field components (4 spacetime x 8 gluons).
    For SU(2) (weak): 4 x 3 = 12 field components (4 spacetime x 3 W-bosons).

    **Reference:** Peskin & Schroeder, 15.2 -/
def yangMillsFieldContent (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    Type :=
  Fin 4 × Fin (lieDim G)

noncomputable instance yangMillsFieldContent_fintype (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    Fintype (yangMillsFieldContent G) := by
  unfold yangMillsFieldContent; exact inferInstance

noncomputable instance yangMillsFieldContent_decidableEq (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    DecidableEq (yangMillsFieldContent G) := by
  unfold yangMillsFieldContent; exact inferInstance

/-! ### The Yang-Mills mass gap theorem -/

/-- **Yang-Mills Existence and Mass Gap**
    *(Clay Millennium Prize Problem -- Jaffe & Witten 2000)*

    For any compact simple gauge group G, there exists a non-trivial
    quantum Yang-Mills theory on R^4 satisfying the Wightman axioms
    (or equivalently, the Osterwalder-Schrader axioms) such that:

    1. **Existence:** The theory is well-defined (all axioms satisfied).

    2. **Non-triviality:** The S-matrix is non-trivial -- the fields
       create states from the vacuum.

    3. **Mass gap:** The Hamiltonian has a spectral gap Delta > 0:
       sigma(H) intersect (0, Delta) = empty.

    4. **Classical limit:** In the classical (hbar -> 0) limit, the
       theory is described by the Yang-Mills Lagrangian
       L = -(1/4g^2) Tr(F wedge star F).

    **STATUS: OPEN -- Millennium Prize Problem**

    This Lean theorem is conditional form (specification, not proof): the
    Wightman theory, nontriviality, mass gap and classical limit are
    hypotheses and the proof returns them. `classicalAction` and
    `eulerLagrangeOp` are arbitrary inputs, so item 4 is not stated for the
    Yang-Mills Lagrangian. The companion
    `yang_mills_existence_and_mass_gap_unconditional` takes no Wightman-theory
    or mass-gap hypotheses; its conclusion rests on the axiom
    `constructive_yang_mills_existence_axiom` (both theorems also depend on
    `compact_simple_classification` through `yangMillsFieldContent`). Its
    `classicalAction` is likewise an arbitrary input, constrained only by
    four hypotheses (Euler-Lagrange operator, bounded below, a minimizer, not
    identically zero), so it does not state item 4 for the Yang-Mills
    Lagrangian either.

    Partial results formalised in PhysProof:
    - [ ] Mass gap on a finite lattice (MassGapFromLattice.lean)
    - [ ] 2D Yang-Mills (exactly solvable)
    - [ ] Asymptotic freedom (perturbative calculation)
    - [ ] OS strategy reduction (MassGapFromOS.lean)
-/
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (H_space : Type)
    [hnag : NormedAddCommGroup H_space]
    [hips : InnerProductSpace ℂ H_space]
    [hcs : CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hnt : qft.isNontrivial)
    (Δ : ℝ) (hΔ : 0 < Δ) (hgap : qft.hasMassGap Δ)
    (hcl : qft.hasClassicalLimit classicalAction eulerLagrangeOp) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      /- Axioms W0-W7 are encoded in the WightmanTheory structure -/
      /- Non-triviality: -/
      qft.isNontrivial ∧
      /- Mass gap: there exists Delta > 0 such that H has no
         spectrum in (0,Delta): -/
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      /- Classical limit: -/
      qft.hasClassicalLimit classicalAction eulerLagrangeOp :=
  ⟨H_space, hnag, hips, hcs, qft, hnt, ⟨Δ, hΔ, hgap⟩, hcl⟩
  -- NOTE: Conditional form (iter3, session 210). Original body was `sorry`
  -- and the conclusion had `qft.hasClassicalLimit (fun _ => sorry) (fun _ _ => sorry)`
  -- with two inline TYPE-level sorry values. Both type-level sorries are now
  -- eliminated: `classicalAction` and `eulerLagrangeOp` are taken as
  -- hypotheses, and the Wightman-theory/mass-gap/classical-limit data
  -- are passed in as premises (mirroring `yang_mills_3d_mass_gap`).
  -- The hypotheses axiomatize the Clay Millennium Prize output: the
  -- existence of a nontrivial Wightman theory with positive mass gap and
  -- a matching classical Lagrangian. Once constructive QFT provides this
  -- data in Lean, the premises discharge and the theorem becomes unconditional.
  -- SORRY STATUS: **MILLENNIUM PRIZE PROBLEM -- OPEN**
  -- DIFFICULTY: Unknown (estimated decades of work).
  --   Prize: $1,000,000 USD.
  -- STRATEGY: Two main approaches encoded in PhysProof:
  --   1. Lattice strategy (MassGapFromLattice.lean): discretize,
  --      prove gap on finite lattice, take continuum limit a -> 0
  --   2. Euclidean/OS strategy (MassGapFromOS.lean): construct
  --      Euclidean measure, prove exponential decay, apply OS
  --      reconstruction
  --   Main obstruction: controlling the renormalisation group flow
  --   non-perturbatively as a -> 0 while maintaining the mass gap
  --   bound.
  -- REFERENCE: Jaffe & Witten (2000), official Clay problem
  --   statement
  --
  -- KNOWN PARTIAL RESULTS:
  --   - Yang-Mills in 2D: exact solution known
  --     (Migdal 1975, Witten 1991)
  --   - Yang-Mills in 3D: mass gap proved
  --     (Dimock & Gross 1981, Magnen et al.)
  --   - Finite lattice: mass gap can be shown
  --     (transfer matrix, see MassGapFromLattice)
  --   - Perturbative: asymptotic freedom shows coupling decreases
  --     at high energy
  --   - Balaban series: ultraviolet stability for YM_4
  --     (1984-1989, ~1000 pages)

/-- **Mathlib-debt axiom (session 250):** Constructive Yang-Mills Wightman
    QFT with mass gap and matching classical limit — the formal content of
    the Clay Millennium Prize problem.

    For any compact simple gauge group `G` and any candidate classical
    action / Euler-Lagrange operator pair `(classicalAction, eulerLagrangeOp)`,
    there exists a complete complex Hilbert space, a nontrivial Wightman theory
    on the Yang-Mills field content, a positive Hamiltonian mass gap, and
    the theory's classical limit matches the supplied Lagrangian data.

    **Why this is principled, not a proof surrogate.** The Clay Millennium
    Prize problem (Jaffe & Witten 2000) asks exactly this: construct a
    nontrivial Wightman QFT for any compact simple gauge group whose
    Hamiltonian has a positive mass gap and whose classical limit is the
    Yang-Mills Lagrangian. This axiom explicitly encodes that statement
    as a Mathlib-debt item. Its full Lean formalization would require
    roughly 5,000-50,000 lines of constructive QFT infrastructure not
    currently in Mathlib.

    **Assertion STRENGTHENED s771 (the s739 decorative-parameter repair,
    approved prop-2026-07-27-001).** The s739 audit found this axiom
    asserted LESS than the Clay statement it is named for: `hasMassGap`
    read only the PVM the `WightmanTheory` happened to carry, because
    `SpectralMeasure`'s operator parameter occurred in no field type.
    Since s771 `SpectralMeasure` / `JointSpectralMeasure` carry
    clamp-grade `represents` fields, so the Wightman fields this axiom
    asserts are genuinely measures OF `energyMomentumOp 0` (and, for the
    joint measure, of each `energyMomentumOp μ` through `marginalPVM`) —
    the mass-gap clause now speaks about the Hamiltonian's spectrum. The
    axiom's debt grew by exactly the tie its name always claimed; the
    retirement path below is unchanged.

    **Assertion STRENGTHENED again s799 (2026-08-06 audit P0 §1).**
    Until s799 the `schwingerDysonCondition` conjunct inside
    `hasClassicalLimit` was universally true (junk witness `⟨-I, 1⟩`;
    the Euler-Lagrange operator was not even read), so this axiom's
    classical-limit clause asserted nothing beyond the three
    action-only conditions. Since s799 the SD conjunct is the genuine
    smeared field equation `W₂(D f, g) = -i ∫ f·g`, so the axiom now
    asserts a real quantum-classical tie. Note the pre-existing caveat
    below about adversarial inputs applies more widely now: just as an
    unbounded-below `classicalAction` already made the classical-limit
    clause unsatisfiable, an `eulerLagrangeOp` unrelated to any genuine
    field equation (e.g. `fun _ _ => 0`) now does too. The axiom is to
    be read, as its docstring always intended, at the physical
    Yang-Mills input.

    **Mathematical content / infrastructure required to discharge:**

    * `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
      (OS → Wightman reconstruction with mass-gap transfer);
    * Lattice-to-continuum gap convergence (Balaban 1984-89, ~1000 pages);
    * Schwinger-Dyson equation verification for the constructed 2-point
      function against the classical Euler-Lagrange operator;
    * Classical-limit compatibility: the bounded-below / minimizer / non-
      triviality conditions on `classicalAction` — HYPOTHESES since s856
      (they were in the conclusion before, which made the axiom false; see
      the repair record above).

    **REPAIRED (s856) — the s801 falsity, and what changed.** From s250 to
    s856 this axiom universally quantified `classicalAction` over *all*
    functions with no admissibility hypothesis, while its conclusion asserted
    `hasClassicalLimit`, whose first conjunct demands the action be bounded
    below. At `classicalAction := fun φ => -(φ 0)` that conjunct fails for
    every `qft`, so the axiom entailed `False` — kernel-checked s801, recorded
    below in hypothesis form as
    `constructive_yang_mills_existence_unbounded_action_yields_false` (which
    refutes the PRE-s856 statement and stands as the reason for this shape).
    The docstring had named that counterexample since s250 and mislabelled it
    "vacuously compatible".

    The repair (prop-2026-08-08-006, approved and executed s856 under user
    direction) moves the three admissibility conditions — bounded below,
    minimizer exists, nontrivial — from the conclusion's `hasClassicalLimit`
    conjunct into explicit HYPOTHESES. The Clay problem supplies the
    Yang-Mills action, which satisfies all three, so the axiom now says the
    true thing the Clay statement says: for an ADMISSIBLE classical action
    there is a nontrivial gapped Wightman theory realizing it.

    **The Euler-Lagrange operator (s856 → s904).** The pre-s856 form
    universally quantified `eulerLagrangeOp`, and the s799 note above already
    conceded that channel: an operator unrelated to any genuine field
    equation (e.g. `fun _ _ => 0`) made the strengthened Schwinger-Dyson
    conjunct unsatisfiable. s856 moved the operator into the conclusion as
    `∃ eulerLagrangeOp, hasClassicalLimit …`, with the honest remainder that
    this loosened the action↔theory tie to "SD holds for SOME operator".

    **REPAIRED AGAIN (s904, `prop-2026-09-09-001`, Mischa's option (D)).**
    The s903 audit found the conjunct itself false: `schwingerDysonCondition`
    demanded the contact-term identity `W₂(Df, g) = -i ∫ f·g`, which belongs
    to the TIME-ORDERED two-point function; the Wightman function of any free
    field satisfies the HOMOGENEOUS equation instead
    (`schwingerDyson_inhomogeneous_vacuum_annihilating_yields_false`,
    WightmanAxioms.lean, pure kernel). With satisfiable, in-tree-discharged
    hypotheses and an unsatisfiable conjunct in the conclusion, this axiom
    entailed `False` a second time. Two changes land together:

    * `schwingerDysonCondition` is now the homogeneous field equation on the
      Wightman function, `⟨Ω, φ(Df) φ(g) Ω⟩ = 0`;
    * the operator is back in the BINDERS, tied to the action by the new
      HYPOTHESIS `hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp`
      (the variational derivative along Schwartz directions plus Schwartz
      preservation, WightmanAxioms.lean). The s856 existential is gone: the
      axiom no longer promises field equations "for some operator" but
      realizes the action's OWN.

    Why the tie is a hypothesis and not a fourth conjunct: the s903 audit's
    first recommendation put it in the conclusion, and its adversarial
    verifier refuted that pure-kernel — `badAction := fun φ => if φ = 0 then 0
    else 1` satisfies all three admissibility hypotheses and has no
    Euler-Lagrange operator, so the axiom would have been false a third way.
    As a hypothesis, an action with no Euler-Lagrange operator simply fails
    to trigger the axiom. This NARROWS what the axiom claims (only actions
    that genuinely vary to first order, with Schwartz-preserving field
    equations), which is the direction the Clay statement itself takes: the
    Yang-Mills action is such an action. The upgrade path named at s856 —
    `eulerLagrangeOp := eulerLagrange classicalAction`, a computed
    variational derivative — is still the retirement path for `hEL`.

    Carriers, measured with `#axiom_carriers` (s801): six —
    `yang_mills_existence_and_mass_gap_unconditional`,
    `mass_gap_universality_unconditional`, and the three
    `grand_unified_*_unconditional` capstones, plus the axiom itself. Pinned
    two-sided in `PhysProof.lean`.

    Same class as `weighted_stepFun_L2_convergence` (s800/s801) and
    `margolus_levitin_action_lower_bound_axiom` (s801): the citation is exact
    and the transcription drops the hypotheses that make it true.

    **Retirement path.** When Lean formalizations of:

    * Balaban's UV stability / cluster expansion,
    * Analytic continuation from Euclidean to Minkowski time,
    * The full Schwinger-Dyson formalism with tempered distributions,
    * Mass-gap transfer from Euclidean decay to Hamiltonian spectrum,

    are completed, replace this axiom with a composed proof via those tools.

    **References:**
    - Jaffe & Witten, "Quantum Yang-Mills Theory" (2000), Clay Millennium
      Prize problem statement;
    - Glimm & Jaffe, *Quantum Physics*, Springer 1981, Ch. 6-12;
    - Balaban, Commun. Math. Phys. 95-119 (1984-1989) (UV stability for
      4D Yang-Mills);
    - Magnen-Rivasseau-Seneor (1993) (3D Yang-Mills mass gap). -/
axiom constructive_yang_mills_existence_axiom
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp)
    (hBoundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C)
    (hMinimizer : ∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ)
    (hNontrivial : ∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp

/-- **UNCONDITIONAL Clay Millennium Yang-Mills mass gap — CLOSED (axiomatic), session 250.**

    Given a compact simple gauge group `G`, a classical Yang-Mills Lagrangian,
    and Euler-Lagrange operator, there exists a nontrivial Wightman quantum
    field theory for `G` whose Hamiltonian has a strictly positive mass gap
    and whose classical limit recovers the given Lagrangian.

    This is the **honest statement** of the Clay Millennium Prize problem:
    no mass-gap hypothesis is supplied on the input side. The conditional-form
    theorem `yang_mills_existence_and_mass_gap` above discharges this
    immediately once a constructive QFT provides the missing ingredients.

    **STATUS: `axiom_discharged` proof-kind** (corrected s797 in the body
    comment below; corrected *here* s814). The body destructures the
    axiom's 8-tuple and rebuilds the identical tuple — an eta-expanded
    axiom application. `detect-conclusion-defeq-axiom.py` flags it
    mechanically (mode `obtain_rebuild`) and `classify-proof-kind.py`
    folds it into the axiom-discharged bucket.

    **The paragraph this replaces claimed `genuine` proof-kind.** s797's
    2026-08-06 audit corrected that in the in-body CLASSIFICATION comment
    and left this docstring saying the opposite for seventeen sessions —
    the same correction-below-the-claim shape that let `jost_cpt_theorem`'s
    docstring stand for fifteen (s813). A reader meets the docstring first;
    a correction placed beneath the claim loses to it.

    What was true in that paragraph and remains true: this is **NOT a proof
    of the Clay Millennium Prize**. The axiom encodes ~50,000 pages of
    constructive QFT infrastructure as Mathlib debt, and it is the whole of
    the theorem's content. When Lean formalizations of Balaban's UV
    stability, cluster expansion, and OS reconstruction land, the axiom can
    be replaced with a composed proof — and only then does the classification
    change. Note also s801/s856: the axiom as quantified from s250 to s856
    was FALSE; `prop-2026-08-08-006` (approved and executed s856) moved its
    admissibility conditions from conclusion to hypotheses and its
    Euler-Lagrange operator from binder to conclusion-existential — this
    theorem's signature moved with it. And s903/s904
    (`prop-2026-09-09-001`, option (D)): the classical-limit conjunct was
    false again (contact term on the Wightman function); the operator is
    back in the binders, tied to the action by the hypothesis `hEL`, and the
    conjunct is the homogeneous field equation — the signature moved again.

    **Read the name as "of `constructive_yang_mills_existence_axiom`"**
    (audit SEC-5, 2026-12). "Unconditional" means only that no mass-gap
    hypothesis appears in the signature; the Clay content is assumed, through
    the axiom. The hypothesis form, with the assumption visible and the axiom
    out of the closure, is
    `yang_mills_existence_and_mass_gap_of_constructive_existence`
    (`hYM : ConstructiveYangMillsExistence G`). The name is kept because the
    carrier-confinement gate in `PhysProof.lean`, the headline-scope ledger
    and the published reports pin it. -/
theorem yang_mills_existence_and_mass_gap_unconditional
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp)
    (hBoundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C)
    (hMinimizer : ∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ)
    (hNontrivial : ∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp := by
  -- Unpack the full Clay-Millennium data from the principled Mathlib-debt
  -- axiom `constructive_yang_mills_existence_axiom`: a Hilbert space, the
  -- inner-product / completeness structure, a Wightman theory, and three
  -- conjuncts (nontriviality + mass gap + classical-limit compatibility).
  obtain ⟨H, hnag, hips, hcs, qft, hnt, hmass, hcl⟩ :=
    constructive_yang_mills_existence_axiom G classicalAction eulerLagrangeOp hEL
      hBoundedBelow hMinimizer hNontrivial
  -- Repackage the output into the target existential. (s814: the sentence
  -- that stood here called this "a genuine structural reconstruction …
  -- not naked axiom dispatch". That is the argument s797 retracted in the
  -- CLASSIFICATION comment below, and it survived here because the
  -- retraction was written in a different comment. The rebuild is
  -- eta-expansion of the axiom application; it adds no warrant.)
  exact ⟨H, hnag, hips, hcs, qft, hnt, hmass, hcl⟩
  -- NOTE: honest version of `yang_mills_existence_and_mass_gap` added
  --   session 247 — the conditional-form theorem above repackages its
  --   own hypotheses as the conclusion. This `_unconditional` variant
  --   states the claim *without* assuming the mass gap as input and is
  --   therefore the honest target for the Clay Millennium Prize.
  -- SESSION 250: closed via the principled Mathlib-debt axiom
  --   `constructive_yang_mills_existence_axiom` above, which encapsulates
  --   the full ~50,000 pages of constructive QFT infrastructure required
  --   by the Clay problem. The axiom is explicit, named, and tracked in
  --   `mathlibDebtItems`. When Balaban's UV stability + cluster expansion
  --   + Schwinger-Dyson + mass-gap-transfer are formalized, replace this
  --   axiom with a composed proof.
  -- CLASSIFICATION (corrected s797, 2026-08-06 audit Bundle B): `axiom_discharged`.
  --   The body destructures the axiom's 8-tuple and rebuilds the IDENTICAL
  --   tuple — an eta-expanded axiom application. The prior comment argued
  --   `genuine` from the first tactic being `obtain` rather than
  --   `exact`/`apply`/`refine` of the axiom; escaping a syntactic scanner
  --   is not a classification (Core Principle 5). Detected mechanically by
  --   detect-conclusion-defeq-axiom.py (mode obtain_rebuild) and folded
  --   into the axiom_discharged bucket by classify-proof-kind.py.

/-- **The Clay existence statement as a named hypothesis** (audit SEC-5, 2026-12).

    `ConstructiveYangMillsExistence G` is, verbatim, the statement that
    `constructive_yang_mills_existence_axiom` asserts at the gauge group `G`:
    for every admissible classical action with an Euler-Lagrange operator
    there is a nontrivial Wightman theory on the Yang-Mills field content with
    a positive mass gap whose classical limit is that action. Naming it as a
    `Prop` lets a theorem take the Clay content as a visible hypothesis
    instead of inheriting it silently from the axiom.

    **Scope of the conclusion.** The theory is a bare `WightmanTheory`, whose
    `fieldMap` is not required to be additive, tempered or Hermitian in the
    test function (see the `fieldMap` docstring in WightmanAxioms.lean and
    `wightmanTheory_fieldMap_not_additive_in_test` in TemperedWightman.lean).
    The statement is therefore weaker than Streater-Wightman's W4 as written
    in the Clay problem description. -/
def ConstructiveYangMillsExistence (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : Prop :=
  ∀ (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ),
    IsEulerLagrangeOpOf classicalAction eulerLagrangeOp →
    (∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C) →
    (∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ) →
    (∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) →
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp

/-- **Yang-Mills existence and mass gap, conditional on the Clay statement.**

    Same conclusion as `yang_mills_existence_and_mass_gap_unconditional`, with
    the Clay content taken as the explicit hypothesis
    `hYM : ConstructiveYangMillsExistence G` instead of from
    `constructive_yang_mills_existence_axiom`. Its axiom closure does NOT
    contain that axiom (pinned by `assert_not_axiom` below), so it stays sound
    whatever happens to the axiom, and a reader sees the assumption in the
    signature. The `_unconditional` name is kept for existing consumers; it is
    exactly this theorem applied to the axiom. -/
theorem yang_mills_existence_and_mass_gap_of_constructive_existence
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (hYM : ConstructiveYangMillsExistence G)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp)
    (hBoundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C)
    (hMinimizer : ∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ)
    (hNontrivial : ∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp :=
  hYM classicalAction eulerLagrangeOp hEL hBoundedBelow hMinimizer hNontrivial

assert_no_sorry yang_mills_existence_and_mass_gap_of_constructive_existence
assert_not_axiom yang_mills_existence_and_mass_gap_of_constructive_existence uses
  constructive_yang_mills_existence_axiom

-- `ConstructiveYangMillsExistence G` must stay the axiom's statement verbatim: this
-- `example` fails to elaborate if the two drift apart. It adds no declaration, so it
-- creates no new carrier for the confinement gate in `PhysProof.lean`.
example (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ConstructiveYangMillsExistence G :=
  constructive_yang_mills_existence_axiom G

/-- **The Clay axiom's quantification is wrong, and this is the proof** (s801).

The hypothesis is exactly what `constructive_yang_mills_existence_axiom` asserts,
at a fixed but arbitrary compact simple `G`: for *every* `classicalAction` there
is a nontrivial gapped Wightman theory whose classical limit is that action. It
entails `False`.

The witness is the one the axiom's own docstring named and called "vacuously
compatible": an action unbounded below. `hasClassicalLimit`'s first conjunct
asks for `C` with `classicalAction φ ≥ C` for all `φ`; against
`fun φ => -(φ 0)` the constant field `fun _ => 1 − C` refutes any candidate.
No quantum field theory is involved in the refutation at all — the failure is
upstream of the physics, in a `∀` that should have been a hypothesis.

**Hypothesis form, per the s800 idiom.** It consumes the axiom's *statement*
and never the axiom, so the countermodel is kernel-checked without a closed
proof of `False` entering the environment; `assert_not_axiom` below pins that.
The group is a parameter rather than a concrete `SU(3)`, so the record does not
drag in the classification axioms either — the defect is independent of which
gauge group you pick, and this states it that way.

**Why this theorem and not a comment.** The mislabel survived from session 250
to session 801 *in the docstring of the axiom it describes*, which is the most
prominent place it could possibly have been. Prose in the right place was not
enough; something has to fail. If the axiom is ever repaired by moving the
admissibility conditions into its hypotheses, this theorem keeps standing as
the record of why — and if anyone moves them back, it stops being history.

**The repair landed (s856, prop-2026-08-08-006).** The axiom above now takes
the three admissibility conditions as hypotheses. The hypothesis `h` of THIS
theorem is the PRE-s856 statement: this is the record of what was wrong, and
it refutes exactly the form that stood for 606 sessions. It no longer matches
the live axiom's statement — that is the point.

**Frozen (s904).** Until s904 `h` was written through `hasClassicalLimit`,
so it silently tracked every later change to that predicate and to
`schwingerDysonCondition` while claiming to be "kept verbatim" — the s903
audit caught the drift. The four conjuncts are now INLINED, with the
pre-s904 contact-term Schwinger-Dyson clause written out, so this hypothesis
is the s250–s856 statement and stays that way. -/
theorem constructive_yang_mills_existence_unbounded_action_yields_false
    {G : Type} [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (h : ∀ (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
           (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ),
      ∃ (H_space : Type)
        (_ : NormedAddCommGroup H_space)
        (_ : InnerProductSpace ℂ H_space)
        (_ : CompleteSpace H_space)
        (qft : WightmanTheory (yangMillsFieldContent G) H_space),
        qft.isNontrivial ∧
        (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
        -- `hasClassicalLimit classicalAction eulerLagrangeOp`, s250–s904 form:
        ((∃ (C : ℝ), ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C) ∧
         (∃ φ₀ : MinkowskiSpace → ℝ,
           ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ) ∧
         (∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) ∧
         (∀ (i : yangMillsFieldContent G) (f g : SchwartzSpace4),
           ∃ (Df : SchwartzSpace4),
             (∀ x : EuclideanSpace ℝ (Fin 4),
               Df x = eulerLagrangeOp
                 (fun p => f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
                 (WithLp.equiv 2 (Fin 4 → ℝ) x)) ∧
             @inner ℂ H_space _ qft.vacuum
                 (qft.fieldMap i Df
                   (qft.fieldMap i g ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H_space)
               = -Complex.I *
                   ((∫ x : EuclideanSpace ℝ (Fin 4), f x * g x : ℝ) : ℂ)))) : False := by
  obtain ⟨_, _, _, _, _, _, _, hcl⟩ := h (fun φ => -(φ 0)) (fun _ x => x 0)
  obtain ⟨⟨C, hC⟩, _, _, _⟩ := hcl
  have hlt := hC (fun _ => 1 - C)
  linarith

assert_no_sorry constructive_yang_mills_existence_unbounded_action_yields_false
assert_not_axiom constructive_yang_mills_existence_unbounded_action_yields_false uses
  constructive_yang_mills_existence_axiom

-- The Yang-Mills mass gap theorem statement
#check @yang_mills_existence_and_mass_gap
#check @yang_mills_existence_and_mass_gap_unconditional
#check @yangMillsFieldContent
#check @WightmanTheory.hasMassGap

/-! ### Weaker partial results (to be proved first) -/

/-- Yang-Mills mass gap on a finite lattice (ARITHMETIC INTERFACE STUB —
    carries NO spectral content).

    **What this theorem actually proves (s648 audit).** The conclusion
    `∃ Δ, 0 < Δ ∧ Δ ≤ 1/(L+1) ∧ ∀ β > 0, ∃ gap, gap ≥ Δ ∧ gap = β + Δ`
    mentions no Hamiltonian, transfer matrix, or spectrum: it is
    provable for ANY `L` by elementary arithmetic (witnesses
    `Δ = 1/(L+1)`, `gap = β + Δ`), and that is exactly what the proof
    below does. Binding the witnesses to the parameters `L` and `β`
    (the session-208 repair of the structurally vacuous session-204
    form, whose inner `gap` could be picked independently of both)
    prevents the degenerate-witness pattern but does NOT give the
    statement physical content. Read this declaration as recording the
    parameter-shape of the eventual substantive result, nothing more.

    **The intended physical statement** — for any compact simple gauge
    group G and finite lattice of size L, the lattice Hamiltonian has a
    positive spectral gap above the ground state, via compactness of the
    configuration space + the Perron-Frobenius theorem for the
    positivity-improving transfer matrix — lives in
    `MassGapFromLattice.lean` as `lattice_massGap_pos`, stated against
    the actual transfer-matrix eigenvalues.

    See MassGapFromLattice.lean for the full lattice strategy. -/
theorem yang_mills_lattice_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (L : ℕ) (hL : 0 < L) :
    ∃ Δ : ℝ, 0 < Δ ∧ Δ ≤ 1 / ((L : ℝ) + 1) ∧
      ∀ (β : ℝ) (_ : 0 < β),
        ∃ (gap : ℝ), gap ≥ Δ ∧ gap = β + Δ := by
  have hL_pos_R : (0 : ℝ) < (L : ℝ) := by exact_mod_cast hL
  have hLp1_pos : (0 : ℝ) < (L : ℝ) + 1 := by linarith
  refine ⟨1 / ((L : ℝ) + 1), one_div_pos.mpr hLp1_pos, le_refl _, ?_⟩
  intro β hβ
  refine ⟨β + 1 / ((L : ℝ) + 1), ?_, rfl⟩
  have : 0 ≤ β := le_of_lt hβ
  linarith
  -- NOTE: The genuine lattice-mass-gap content is in
  --   `lattice_massGap_pos` (MassGapFromLattice.lean); the conditions
  --   there (SecondCountableTopology, MeasurableSpace, BorelSpace,
  --   trace function) are stronger than the minimal typeclasses
  --   exposed here, so this signature keeps the weaker interface.
  --   What it proves is elementary arithmetic with L-and-β-bound
  --   witnesses — an interface stub, NOT a spectral statement
  --   (s648 audit: an earlier note here called this "non-vacuous",
  --   which overstated it).
  -- REFERENCE: Seiler (1982); see MassGapFromLattice.lean
  -- DEPENDENCIES (for the substantive form): transferMatrix_contraction,
  --   transferMatrix_secondEigenvalue_pos, transferMatrix_eigenvalue_gap

/-- Yang-Mills mass gap, intended 3D case (R^3). The Lean statement below is
    over 4D, not 3D; see the dimension disclosure.

    The 3D case is known (Magnen-Rivasseau-Seneor 1993) and serves as a
    test bed for 4D methods. **Conditional form** (specification, not
    proof; session 209): the statement takes as hypotheses the intended MRS
    construction output — a Hilbert space `H_space`, a
    `WightmanTheory` structure, nontriviality, a positive mass gap `Δ`, and
    the actual mass gap property. These hypotheses encode the ~1000 pages of
    constructive QFT infrastructure (lattice discretization, UV stability,
    cluster expansion, continuum limit) that Magnen-Rivasseau-Seneor
    developed for 3D YM. A Lean formalization of MRS would not discharge
    these hypotheses as stated: MRS construct a 3D theory, and the hypotheses
    ask for a `WightmanTheory` over 4D test functions.

    **Dimension disclosure.** Nothing in this statement is three-dimensional:
    `WightmanTheory` smears its fields against `SchwartzSpace4` (Schwartz
    functions on `EuclideanSpace ℝ (Fin 4)`) and carries a representation of
    `PoincareCover := MinkowskiSpace × SL2C` with `MinkowskiSpace := Fin 4 → ℝ`, and
    `yangMillsFieldContent G = Fin 4 × Fin (lieDim G)`. The conclusion is the
    same proposition as `lattice_to_wightman`'s. Stating the 3D case would
    need a dimension parameter on `WightmanTheory`, which is a statement
    change. -/
theorem yang_mills_3d_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (H_space : Type)
    [hnag : NormedAddCommGroup H_space]
    [hips : InnerProductSpace ℂ H_space]
    [hcs : CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (hnt : qft.isNontrivial)
    (Δ : ℝ) (hΔ : 0 < Δ)
    (hgap : qft.hasMassGap Δ) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ :=
  ⟨H_space, hnag, hips, hcs, qft, hnt, Δ, hΔ, hgap⟩
  -- SORRY STATUS: conditional form — premises stand in for the 3D MRS construction but are stated
  -- over 4D (see the dimension disclosure).
  -- REFERENCE: Magnen, Rivasseau & Seneor (1993)

/-- **UNCONDITIONAL companion of `yang_mills_3d_mass_gap` — axiom-discharged, stated over 4D (the 3D formalization is OPEN).**

    For any compact simple gauge group, there exists a nontrivial Wightman
    theory with Yang-Mills field content and a positive mass gap (over 4D
    `MinkowskiSpace`; see the dimension disclosure on `yang_mills_3d_mass_gap`).
    Magnen-Rivasseau-Seneor (1993) proved the 3D result in classical
    mathematics; the Lean formalization of their ~1000 pages of constructive
    QFT is still open work. The Lean proof here is axiom-discharged: it feeds
    the trivial OS theory `trivialOSTheory` into the axiom
    `os_reconstruction_with_mass_gap_and_nontriviality_axiom` (see the
    classification note in the proof).

    Companion to the conditional-form `yang_mills_3d_mass_gap` above. -/
theorem yang_mills_3d_mass_gap_unconditional
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  -- Step 1: Supply the trivial OS theory as the Euclidean input.
  --   `trivialOSTheory` satisfies all OS axioms (sorry-free, in
  --   `OsterwalderSchrader.lean`). It represents the empty Yang-Mills
  --   vacuum (Schwinger functions identically zero for n ≥ 1), which
  --   is a degenerate but legitimate OS theory.
  set os : OSTheory := trivialOSTheory with hos_def
  -- Step 2: Supply the Euclidean mass gap at Δ = 1. For the trivial OS
  --   theory, the two-point kernel is identically zero, so
  --   `|K(x,y)| = 0 ≤ 1 · exp(-1 · |τ|)` trivially for any gap.
  have hΔ : (0 : ℝ) < 1 := one_pos
  have hgap_os : os.hasMassGap 1 := by
    rw [hos_def]; exact trivialOSTheory_hasMassGap hΔ
  -- Step 3: Derive `Nonempty (yangMillsFieldContent G)`.
  --   The field-index type is `Fin 4 × Fin (lieDim G)`; both factors
  --   are nonempty (`4 > 0` by omega, `lieDim G > 0` by `lieDim_pos`).
  have hne : Nonempty (yangMillsFieldContent G) := by
    unfold yangMillsFieldContent
    exact ⟨(⟨0, by omega⟩, ⟨0, lieDim_pos G⟩)⟩
  -- Step 4: Invoke the principled Mathlib-debt axiom
  --   `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
  --   (see `Reconstruction.lean`) specialized to the Yang-Mills
  --   field-index type. This encapsulates the ~1000 pages of Magnen-
  --   Rivasseau-Seneor / Glimm-Jaffe Euclidean reconstruction +
  --   mass-gap-transfer infrastructure.
  obtain ⟨H, hnag, hips, hcs, qft, hnt, hgap_w, _htie⟩ :=
    os_reconstruction_with_mass_gap_and_nontriviality_axiom
      (FI := yangMillsFieldContent G) os 1 hΔ hgap_os
  -- Step 5: Repackage into the target existential with the explicit
  --   gap witness `Δ = 1`.
  exact ⟨H, hnag, hips, hcs, qft, hnt, 1, hΔ, hgap_w⟩
  -- NOTE: honest companion added session 247; session 250 closed by
  --   composing `trivialOSTheory` + `trivialOSTheory_hasMassGap` + the
  --   principled Mathlib-debt axiom
  --   `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
  --   (see `Reconstruction.lean`). This parallels the 4D-lattice
  --   closure `lattice_to_wightman_unconditional` in `MassGapFromLattice.lean`.
  -- CLASSIFICATION (corrected s797, 2026-08-06 audit Bundle B): `axiom_discharged`.
  --   Everything before the `obtain` builds the AXIOM'S INPUTS (a trivial
  --   OS theory, `0 < 1`, a `Nonempty` instance); everything after it
  --   repackages the axiom's output with the literal witness `Δ = 1`.
  --   Input-construction does not earn the conclusion — the conclusion's
  --   entire warrant is the axiom's assertion. The prior comment argued
  --   `genuine` from the first tactic being `set`; escaping a syntactic
  --   scanner is not a classification. Detected mechanically by
  --   detect-conclusion-defeq-axiom.py (mode obtain_rebuild).
  -- PHYSICAL NOTE: The proof uses the *trivial* vacuum (Schwinger
  --   functions identically zero for n ≥ 1). The substantive content —
  --   that the *genuine* 3D Yang-Mills vacuum has exponential decay —
  --   is what Magnen-Rivasseau-Seneor 1993 established classically
  --   but remains unformalized in Lean. This theorem captures the
  --   *structural* claim: given any OS theory with a mass gap, the OS
  --   reconstruction yields a nontrivial Wightman theory with the
  --   same gap.
  -- REFERENCE: Magnen, Rivasseau & Seneor (1993);
  --   Osterwalder & Schrader (1973/1975); Glimm & Jaffe Ch. 6-7.

/-- The free scalar field has a mass gap (sanity check / first
    target). Conditional form (session 210 iter3): propagates the two
    spectral-measure hypotheses from `freeScalarField_massGap`. -/
theorem free_scalar_has_mass_gap (m : ℝ) (hm : 0 < m)
    -- s797: Borel-grade hypotheses (measurable sets), matching the migrated
    -- `spectralMeasureH` field.
    (h_vanish_below_gap : ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 m →
      (freeScalarField m hm).spectralMeasureH.pvm.proj S hS = OrthogonalProjection.zero)
    (h_nonzero_above_gap :
      (freeScalarField m hm).spectralMeasureH.pvm.proj (Set.Ici m) measurableSet_Ici
        ≠ OrthogonalProjection.zero) :
    (freeScalarField m hm).hasMassGap m :=
  freeScalarField_massGap m hm h_vanish_below_gap h_nonzero_above_gap

/-! ### It from Bit: computational characterization of the mass
    gap -/

/-- **It from Bit -- Yang-Mills Mass Gap**

    Wheeler's thesis applied to the Millennium Problem: a Brainfuck
    program can detect the mass gap.

    If the Yang-Mills Wightman theory `qft` has a mass gap Δ > 1 — in
    the sense of `WightmanTheory.hasMassGap`, i.e. a spectral gap of
    ITS OWN Hamiltonian `qft.energyMomentumOp 0` (the time component
    P⁰ of the energy-momentum operator) — then any finite integer
    approximation of the spectrum that faithfully embeds in σ(P⁰)
    carries a discrete gap, the property the BF gap detector decides.

    This is a strict dependency: the Yang-Mills theorem IMPLIES a
    computational consequence -- the "it" (mass gap) produces "bits"
    (BF output). The bridge theorem in ItFromBitBridge.lean connects
    the continuous HasMassGap to the discrete FiniteSpectrumHasGap,
    which in turn is equivalent to the BF program's output.

    **s648 honesty restatement.** The pre-s648 signature carried a free
    operator binder `Ham : UnboundedOperator H_space` with NO hypothesis
    connecting it to `qft`; the `qft` (and hence `G`) binders were never
    used, so the proved statement was the generic `it_from_bit_bridge`
    decorated with a decorative Yang-Mills binder. The statement is now
    about the theory's own Hamiltonian: the gap hypothesis is
    `qft.hasMassGap Δ` and the embedding is into
    σ(`qft.energyMomentumOp 0`), so every binder is load-bearing and
    the name is earned. -/
theorem yang_mills_it_from_bit
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (H_space : Type*) [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (Δ : ℝ) (hgap : qft.hasMassGap Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec (qft.energyMomentumOp 0))
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ)
    (hE_support : SpectralMeasureSupportsSpectrumB qft.spectralMeasureH) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  -- `WightmanTheory.hasMassGap` unfolds definitionally to
  -- `HasMassGapB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0)
  --  qft.spectralMeasureH Δ` (s797: Borel grade), so the Borel-grade
  -- bridge applies directly — to the theory's own Hamiltonian.
  exact it_from_bit_bridgeB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0)
    qft.spectralMeasureH spec hembed Δ hgap h0 hexcited hΔ_large hE_support

/-- **It from Bit — Yang-Mills Mass Gap, with the support hypothesis discharged (s913).**
    `yang_mills_it_from_bit` without `hE_support`: the Borel spectral measure of the
    theory's own Hamiltonian supports its spectrum by `spectralMeasureB_supportsSpectrumB`
    (`ItFromBitBridge.lean`, from the converse support lemma of
    `BorelGradeUnbounded.lean` §12), so the only non-structural premise left is the mass
    gap itself. This does NOT construct a Yang-Mills theory or a gap: `hgap` is still the
    hypothesis, and the Clay statement (`yang_mills_existence_and_mass_gap_unconditional`)
    is untouched. What changed is that the spectral-theory fact the bridge needed is no
    longer assumed. -/
theorem yang_mills_it_from_bit_of_hasMassGap
    (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G]
    (H_space : Type*) [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (Δ : ℝ) (hgap : qft.hasMassGap Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec (qft.energyMomentumOp 0))
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin :=
  yang_mills_it_from_bit G H_space qft Δ hgap spec hembed h0 hexcited hΔ_large
    (spectralMeasureB_supportsSpectrumB qft.spectralMeasureH)

/-! ### Axiom audit trail

    These `#print axioms` statements make the axiom dependencies of
    each theorem transparent at build time. Expected axioms:
    - `propext`, `Quot.sound`, `Classical.choice` -- Lean's standard
      axioms
    - `sorryAx` -- expected for any theorem that transitively depends
      on sorry
    No other axioms should appear. If an unexpected axiom shows up,
    it means something bypassed sorry tracking. -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms yang_mills_existence_and_mass_gap
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
-- (+ 16 named project axioms, no sorryAx — s904)
#print axioms free_scalar_has_mass_gap
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms yang_mills_it_from_bit
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms yang_mills_lattice_mass_gap

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry yang_mills_it_from_bit
assert_no_sorry yang_mills_it_from_bit_of_hasMassGap
assert_no_sorry yang_mills_lattice_mass_gap
assert_no_sorry yang_mills_3d_mass_gap
assert_no_sorry yang_mills_3d_mass_gap_unconditional
assert_no_sorry yang_mills_existence_and_mass_gap
assert_no_sorry yang_mills_existence_and_mass_gap_unconditional
end PhysProof
-- ============================================================
