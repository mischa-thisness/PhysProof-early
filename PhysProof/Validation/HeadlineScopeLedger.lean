/- @dashboard
id: headline_scope_ledger
label: Headline scope ledger (26 pillar headlines)
phase: 0
difficulty: easy
blocks:
blockedBy: headline_scope_command
desc: One ledger line for each of the 26 headline theorems listed in docs/pillar-criteria.json. Each line names the source result the theorem's name points at, gives a reviewed grade for how much of that result the Lean statement states, and pins the exact set of non-standard axioms the proof rests on. The build checks the axiom sets; the grades are a two-pass agent review dated 2026-11-12 and no human has reviewed them.
relevance: A kernel check proves the Lean statement and never checks that the statement is what its name says. PhysProof's two-pass review of Axiom Math's Stacks formalization (Validation/StacksLabelFidelityTest.lean) measured that gap in another AI-written library. This file applies the same reading to PhysProof's own headline theorems and writes the result where the build can hold it: 17 of the 26 rest only on Lean's three standard axioms, 9 rest on project axioms, and no headline is graded as stating the whole of its named source result.
diffRationale: Pure tracking. 26 headline_scope lines, three negative controls that must fail, one count pin. No declarations, no axioms, no sorry.
ref: docs/pillar-criteria.json (headline_theorems); PhysProof/Util/HeadlineScope.lean; META/claude-headline-scope-2026-11-12 (both review passes, footprint probe, checker report); META/claude-project/stacks-axiommath-review-2026-11-07.md (option A2)
links:
  - Review evidence for every grade | META/claude-headline-scope-2026-11-12/README.md | doc
  - Stacks review that proposed graded source relations | META/claude-project/stacks-axiommath-review-2026-11-07.md | doc
  - AxiomMath/Stacks (source of the graded-reference idea) | https://github.com/AxiomMath/Stacks | code
---
# Headline scope ledger

For each pillar headline theorem: the source result its name points at, how much of that
result the Lean statement states, and exactly which project axioms its proof rests on.
-/

/- NARRATIVE
PhysProof names 26 declarations as pillar headline theorems. Their names are the names of
well-known results: the Yang-Mills existence and mass gap problem, the Osterwalder-Schrader
reconstruction theorem, Stone's theorem, the CPT theorem, the Berry-Keating conjecture, It
from Bit. A name is a label, and the Lean kernel does not read labels. The project already
records, in many separate places, that several of these statements say less than their
names: the degenerate-statement register, the conditional-form and inhabitation-only proof
kinds, the stub witness level of the AWARENESS capstone, the README's remark that the first
Yang-Mills target assumes what the Clay problem asks for and hands it back. What it did not
have is one file, checked by the build, that says it for every headline at once. This is
that file. Each line was graded by one reviewing pass that read the statement and unfolded
its definitions, then challenged by an independent second pass told to refute the grade.
Where the two disagreed, the grade that claims less was kept. The result is plain: five
headlines state named clauses of their source, one is conditional on an axiom that carries
its content, twenty are statements about a stand-in object, and none states the whole of
the result it is named for. The axiom lists are not a reviewer's reading. They are compared
with the kernel's own closure every time this file is built.
-/

/- PLAIN
Think of the **wall labels** in a museum. Next to each exhibit a small card says what the
object is: an original, a cast, a scale model, a reconstruction of one part. Visitors read
the big title on the wall; the card is where the museum tells the truth about what is in the
case. This file is the set of cards for the 26 exhibits PhysProof puts at the front of its
five halls. Twenty cards say "scale model", five say "these named parts of the original",
one says "depends on a loan we have not received", and none says "the original, complete".
A second column on each card lists the borrowed materials, and that column is measured by
a machine each time the building opens.
confidence: 78
breaks: A scale model in a museum is still a faithful small copy; several of these statements are weaker than that, true for trivial reasons or restating their own hypothesis, and the single grade toy_model covers both cases, with only the detail string telling them apart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="10" width="38" height="34" rx="2" stroke="var(--text2)"/>
  <path d="M16 36 l8 -12 l7 8 l5 -5 l6 9" stroke="var(--text2)"/>
  <rect x="50" y="26" width="24" height="18" rx="2" stroke="var(--amber)"/>
  <line x1="54" y1="32" x2="70" y2="32" stroke="var(--amber)"/>
  <line x1="54" y1="38" x2="66" y2="38" stroke="var(--amber)"/>
  <rect x="8" y="52" width="66" height="18" rx="2" stroke="var(--green)"/>
  <line x1="14" y1="58" x2="44" y2="58" stroke="var(--green)"/>
  <line x1="14" y1="64" x2="36" y2="64" stroke="var(--green)"/>
  <polyline points="58,61 62,65 69,56" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Jaffe & Witten, "Quantum Yang-Mills Theory", Clay Mathematics Institute problem statement (2000)
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  "The source the three Yang-Mills target headlines are named for"

PAPER: Magnen, Rivasseau & Sénéor, "Construction of YM_4 with an infrared cutoff", Commun. Math. Phys. 155 (1993) 325-383
  doi: 10.1007/BF02097397
  "The paper Targets/YangMillsMassGap.lean cites for a three-dimensional mass gap; Crossref resolves the DOI to this four-dimensional construction (checked 2026-11-12)"

BOOK: Reed & Simon, "Methods of Modern Mathematical Physics I: Functional Analysis", Academic Press (1980)
  "Theorems VIII.7 and VIII.8, the source for the Stone's theorem headline"

CODE: Axiom Math, "Stacks Project in Lean" (2026)
  url: https://github.com/AxiomMath/Stacks
  "Graded references to a source text; the idea adapted here. No code is copied."
-/

import PhysProof.Util.HeadlineScope
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Foundations.ItFromBit.GapCorrectness
import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Physics.QFT.Constructive.ContinuumLimit
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Physics.QFT.Axioms.CPTTheorem
import PhysProof.Physics.GUT.AnomalyCancellation
import PhysProof.Targets.GrandUnification
import PhysProof.Targets.RiemannHypothesis
import PhysProof.Physics.Cosmology.CyclicUniverse.Periodicity
import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannEntropy
import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannBrainBound

/-!
# PhysProof.Validation.HeadlineScopeLedger

One-line answer: of the 26 pillar headline theorems, none is graded as stating the whole of
the result it is named for; 17 rest only on Lean's standard axioms and 9 on project axioms.

One `headline_scope` line for each of the 26 declarations listed under `headline_theorems`
in `docs/pillar-criteria.json`.

## How to read a line

* `source` names the result the declaration's name and docstring point at.
* `grade` says how much of that result the **Lean statement** states. The vocabulary is
  closed and is defined in `PhysProof/Util/HeadlineScope.lean`. The string after the grade
  names the clause, restriction, hypothesis, axiom or stand-in object.
* `axioms` lists the non-standard axioms in the kernel closure of the proof. An empty list
  means the proof rests only on `propext`, `Classical.choice` and `Quot.sound`.

## Main definitions

None. The file holds 26 `headline_scope` lines, three negative controls and one count pin.

## Main results

| grade | lines |
|---|---|
| `whole`, `more_general` | 0 |
| `clauses` | 5 |
| `conditional_on` | 1 |
| `toy_model` | 20 |
| `special_case`, `statement_only`, `refutes` | 0 |

Seventeen lines have an empty axiom list (12 graded `toy_model`, 5 `clauses`). Nine rest on
project axioms (8 graded `toy_model`, 1 `conditional_on`), six distinct axioms in all.
(Until 2026-11-13 the split was sixteen and ten: `OS_reconstruction_unconditional` rested
on `freeScalarField_locality_axiom`, which is now a theorem. Its grade is unchanged. On
2026-11-14 `grand_unified_proof_spin10_unconditional` lost three axioms in the D2
restatement; it still rests on two, so the split did not move, but the distinct count fell
from nine to six.)

What the build checks on every build:

* Each declaration exists under the name written.
* Each `axioms` list equals the kernel's own closure exactly, so a headline cannot gain or
  lose an axiom without its line changing.
* No line is graded `whole` or `more_general` unless its list is empty.
* The three lines under `#guard_msgs` at the end fail with the messages shown, which keeps
  the checks themselves from rotting. The count is pinned at 26.

`scripts/headline-scope-check.py` checks two more things, in report form with nothing gating
on it: the lines cover the headline list in `docs/pillar-criteria.json` exactly, pillar by
pillar, and no line graded `whole` has a `.sorry-db` proof kind that bars it.

## Why this matters

A kernel check proves the Lean statement. It never checks that the statement is what its
name says. PhysProof's review of another AI-written library measured that gap there
(`Validation/StacksLabelFidelityTest.lean`); this file measures it at home, on the 26
declarations the project puts first. Most of what the grades say is already recorded
somewhere in the repository, one theorem at a time. Here it is in one place, and the half
of it a machine can check is checked.

## Who graded, and how

Two agent passes on 2026-11-12, at commit `fb89bb28c`. The first pass read each statement,
unfolded the definitions it names, read the proof far enough to see where the content
comes from, and assigned a grade. The second pass was independent: it re-read the Lean
itself and was told to refute each grade, in either direction. The passes gave the same
grade on 23 of 26 lines, and the same grade and detail on 19. On three lines the second
pass lowered the grade: both Yang-Mills targets from `conditional_on` to `toy_model`, and
Stone's theorem from `whole` to `clauses`. It never raised one. Where two grades were
defensible the rule was to keep the one that claims less. **No human has reviewed these
grades.** Both passes, with file and line evidence for every line, are in
`META/claude-headline-scope-2026-11-12`.

## Where it breaks

* **Nothing checks that a grade is right.** An empty axiom list measures the proof, not
  the statement: twelve of the seventeen kernel-pure headlines here are graded `toy_model`.
* **One grade covers two different things.** `toy_model` here covers a substantive,
  kernel-pure result about a stand-in object (`it_from_bit`, a verified program on lists
  of naturals) and also a statement that is true for trivial reasons or restates its own
  hypothesis (`yang_mills_continuum_limit_unconditional`, equivalent to "a positive real
  exists"). Only the detail string tells them apart. The first pass recorded that the
  vocabulary had no exact fit on 16 of the 26 lines. Splitting the grade is a change to a
  published vocabulary and is left to the project owner.
* **The lower grade was kept on ties.** `gapDetectorUnary_correct` is complete as a
  statement that one program computes one Boolean function, and both passes said so. It
  is graded `toy_model` because the module also presents it as a spectral-gap detector,
  and its predicate is on lists of naturals.
* **The proof-kind store measures something else.** Five lines with project axioms in the
  kernel closure have the `.sorry-db` proof kind `genuine`. That kind is a verdict on
  proof form and never calls Lean (`docs/RIGOR-DETECTORS.md`, session 849). The checker
  script lists the five.
* **A grade is dated.** It describes the statement at the commit above. When a statement
  is repaired its line should be re-graded, and the footprint check will force the line
  to be touched if the repair changes the axioms.
-/

/-! ## Pillar 1: Yang-Mills Mass Gap -/

headline_scope PhysProof.yang_mills_existence_and_mass_gap
  (pillar := "yang-mills")
  (source := "Jaffe and Witten (2000), Quantum Yang-Mills Theory (Clay problem statement): a \
    nontrivial quantum Yang-Mills theory with a mass gap exists for every compact simple G. Open.")
  (grade := toy_model "hyps qft,hnt,hgap,hcl restated; arbitrary action, no YM tie")
  (axioms := ["PhysProof.compact_simple_classification"])

headline_scope PhysProof.yang_mills_existence_and_mass_gap_unconditional
  (pillar := "yang-mills")
  (source := "Jaffe and Witten (2000), Quantum Yang-Mills Theory (Clay problem statement): a \
    nontrivial quantum Yang-Mills theory with a mass gap exists for every compact simple G. Open.")
  (grade := toy_model "= constructive_yang_mills_existence_axiom; arbitrary action")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

headline_scope PhysProof.yang_mills_3d_mass_gap_unconditional
  (pillar := "yang-mills")
  (source := "Mass gap of three-dimensional Yang-Mills theory, as named. No established theorem \
    identified: the cited Magnen, Rivasseau and Seneor (1993) paper constructs YM_4 with an \
    infrared cutoff.")
  (grade := toy_model "4D WightmanTheory from trivialOSTheory via axiom; not 3D YM")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.os_reconstruction_with_mass_gap_and_nontriviality_axiom"
  ])

headline_scope PhysProof.Constructive.yang_mills_continuum_limit_unconditional
  (pillar := "yang-mills")
  (source := "Continuum limit of four-dimensional lattice Yang-Mills theory with a mass gap \
    surviving the limit. Open; Balaban's papers give ultraviolet stability only.")
  (grade := toy_model "equivalent to exists D, 0 < D; no YM object; _G unused")
  (axioms := [])

headline_scope PhysProof.OS_reconstruction_unconditional
  (pillar := "yang-mills")
  (source := "Osterwalder and Schrader, Commun. Math. Phys. 42 (1975): Schwinger functions \
    satisfying the OS axioms are those of a Wightman theory reconstructed from them.")
  (grade := toy_model "free scalar field witness; _os unused, no Schwinger link")
  (axioms := [])

headline_scope PhysProof.stones_theorem_unconditional
  (pillar := "yang-mills")
  (source := "Stone (1932); Reed and Simon vol. I, Theorems VIII.7 and VIII.8: the strongly \
    continuous unitary groups are exactly U(t) = e^{itA} with A self-adjoint.")
  (grade := clauses "generator bijection; U(t)=e^{itA} formula not stated")
  (axioms := [])

headline_scope PhysProof.Constructive.transferMatrix_positive_unconditional
  (pillar := "yang-mills")
  (source := "Positivity of the lattice gauge theory transfer matrix on L2 of the spatial link \
    variables (Osterwalder and Seiler 1978; the module cites Kogut and Susskind 1975).")
  (grade := toy_model "bare-function A with T=A∘A; no L2, adjoint or positivity")
  (axioms := ["PhysProof.Constructive.transferMatrix_spectral_square_root_exists"])

headline_scope PhysProof.cpt_theorem_unconditional
  (pillar := "yang-mills")
  (source := "Jost (1957); Streater and Wightman, PCT, Spin and Statistics, and All That, Theorem \
    4-3: the CPT theorem for Wightman fields.")
  (grade := conditional_on "wightman_reconstruction_antiunitary_axiom; no field law")
  (axioms := [
    "PhysProof.wightman_forward_tube_analyticity_axiom",
    "PhysProof.wightman_reconstruction_antiunitary_axiom"
  ])

/-! ## Pillar 2: Grand Unified Proof -/

headline_scope PhysProof.anomaly_cancels_su5
  (pillar := "gup")
  (source := "Georgi and Glashow (1974): the cubic gauge anomaly of the SU(5) fermion content 5bar \
    + 10 vanishes, A(5bar) + A(10) = 0.")
  (grade := toy_model "sum of recorded integers -1 and 5-4; no representation")
  (axioms := [])

headline_scope PhysProof.gravitational_anomaly_cancels
  (pillar := "gup")
  (source := "Mixed gauge-gravitational anomaly cancellation for one Standard Model generation: \
    the hypercharge trace Tr(Y) over the chiral fermions vanishes.")
  (grade := toy_model "bare rational numerals; no hypercharge def, no anomaly")
  (axioms := [])

headline_scope PhysProof.grand_unified_proof_su5_unconditional
  (pillar := "gup")
  (source := "Georgi and Glashow (1974) SU(5) unification (SM/Z6 embedding, anomaly freedom, \
    adjoint-VEV stabilizer) together with the Jaffe-Witten mass gap at G = SU(5).")
  (grade := toy_model "mass gap stand-in via YM axiom; clause 4 = hypothesis f")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

headline_scope PhysProof.grand_unified_proof_spin10_unconditional
  (pillar := "gup")
  (source := "Baez and Huerta (2010) Spin(10) unification square and one generation as the \
    anomaly-free 16, together with the Jaffe-Witten mass gap at G = Spin(10).")
  (grade := toy_model "mass gap via YM axiom; BH square on concrete embeddings")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

headline_scope PhysProof.mass_gap_universality_unconditional
  (pillar := "gup")
  (source := "Jaffe and Witten (2000) existence and mass gap, read as holding at once for SU(3), \
    SU(5) and Spin(10).")
  (grade := toy_model "any gapped Wightman QFT, G-independent index; YM axiom")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

headline_scope PhysProof.grand_unified_bootstrap_unconditional
  (pillar := "gup")
  (source := "PhysProof's own Grand Unified Bootstrap synthesis, not a literature theorem: QCD \
    mass gap, GUT anomaly freedom, a gap-detecting program and a Bekenstein bound, closing a loop.")
  (grade := toy_model "conj 4 floor witness; conj 1 YM-axiom stand-in; toy gap")
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

/-! ## Pillar 3: Digital Physics Bootstrap -/

headline_scope PhysProof.it_from_bit
  (pillar := "bootstrap")
  (source := "Wheeler (1990), Information, Physics, Quantum: The Search for Links: the It from Bit \
    thesis. A thesis, not a theorem.")
  (grade := toy_model "List Nat stand-in spectrum; gap = 0 in, 1 out, some e >= 2")
  (axioms := [])

headline_scope PhysProof.kernel_simulable_by_bf
  (pillar := "bootstrap")
  (source := "Brainfuck simulability of Lean 4 kernel type-checking (Turing completeness applied \
    to the kernel of Carneiro, Lean4Lean, arXiv:2403.14064).")
  (grade := toy_model "free decision bit; List-of-tags kernel; constant BF witness")
  (axioms := [])

headline_scope PhysProof.gapDetectorUnary_correct
  (pillar := "bootstrap")
  (source := "PhysProof-internal: the unary Brainfuck gap detector is correct; the module presents \
    it as a spectral-gap detector.")
  (grade := toy_model "BF program meets Bool spec hasGap on List Nat; no operator")
  (axioms := [])

/-! ## Pillar 4: Riemann Hypothesis -/

headline_scope PhysProof.RiemannHypothesis.berryKeatingConjecture
  (pillar := "riemann")
  (source := "Berry and Keating (1999), H = xp and the Riemann zeros: a self-adjoint quantization \
    of xp whose eigenvalues are exactly the ordinates of the zeta zeros. Open conjecture.")
  (grade := toy_model "restates hypothesis bk; forward-inclusion-only structure")
  (axioms := [])

headline_scope PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
  (pillar := "riemann")
  (source := "Berry and Keating (1999), H = xp and the Riemann zeros: a self-adjoint quantization \
    of xp whose eigenvalues are exactly the ordinates of the zeta zeros. Open conjecture.")
  (grade := toy_model "diagonal model; zeros in eigenvalues, no converse, no H=xp")
  (axioms := [])

/-! ## Pillar 5: AWARENESS -/

headline_scope PhysProof.Awareness.physproof_isAware
  (pillar := "awareness")
  (source := "The Participatory Proof (PhysProof awareness paper), Theorem 5.6: the PhysProof \
    repository is a Physical Aware System (A1 to A4).")
  (grade := toy_model "stub physproofSystem: Unit state, const [] maps, 0-vs-0 row")
  (axioms := [])

headline_scope PhysProof.Awareness.physproof_isAware_unconditional
  (pillar := "awareness")
  (source := "The Participatory Proof (PhysProof awareness paper), Theorem 5.6': the same claim \
    with no axiom dependency.")
  (grade := toy_model "stub physproofSystem; same Prop as physproof_isAware")
  (axioms := [])

/-! ## Companion: Quantum Cyclic Universe -/

headline_scope PhysProof.CyclicUniverse.psi_periodic
  (pillar := "quantum-cyclic-universe")
  (source := "Carroll, Diachenko and Dulani, arXiv:2605.30405, section II: on a commensurable \
    spectrum the state is exactly periodic with fundamental period T* = 2 pi / omega*.")
  (grade := clauses "2pi/omega is a period; least (fundamental) period unstated")
  (axioms := [])

headline_scope PhysProof.CyclicUniverse.no_period_of_irrational
  (pillar := "quantum-cyclic-universe")
  (source := "Carroll, Diachenko and Dulani, arXiv:2605.30405, section II (a remark, not proved \
    there): with irrational energy ratios the state never exactly returns and is dense on the \
    phase torus.")
  (grade := clauses "no exact vector return; recurrence, genericity unstated")
  (axioms := [])

headline_scope PhysProof.CyclicUniverse.SQB_periodic
  (pillar := "quantum-cyclic-universe")
  (source := "Carroll, Diachenko and Dulani, arXiv:2605.30405, section III: the quantum Boltzmann \
    entropy repeats every period, with one low-entropy excursion per cycle.")
  (grade := clauses "S_QB(t+T*)=S_QB(t) only; no excursion or minimum asserted")
  (axioms := [])

headline_scope PhysProof.CyclicUniverse.quantum_cyclic_universe_periodic_and_BB_safe
  (pillar := "quantum-cyclic-universe")
  (source := "Carroll, Diachenko and Dulani, arXiv:2605.30405, section IV: the cyclic universe is \
    exactly periodic and avoids Boltzmann-brain domination when T* lies in the admissible window.")
  (grade := clauses "psi, S_QB T*-periodic; 0<T*; BB-safety not stated")
  (axioms := [])

headline_scope PhysProof.CyclicUniverse.bb_window_nonempty
  (pillar := "quantum-cyclic-universe")
  (source := "Carroll, Diachenko and Dulani, arXiv:2605.30405, section IV: the admissible period \
    window 10^10 yr <= T* <= e^(10^66), derived from the Boltzmann-brain count.")
  (grade := toy_model "bare numerals 10^10 < e^(10^66); no period, rate or units")
  (axioms := [])
/-! ## Negative controls

Each line below must fail. `#guard_msgs` turns the failure into a build check: if the
footprint comparison or the `whole` gate stops working, this file stops compiling.
-/

/--
error: headline_scope failed: the axiom footprint of 'PhysProof.cpt_theorem_unconditional' is
not the one written.
  kernel closure (non-standard axioms): ["PhysProof.wightman_forward_tube_analyticity_axiom",
    "PhysProof.wightman_reconstruction_antiunitary_axiom"]
  written in the ledger line:           []
  in the closure but not written:       ["PhysProof.wightman_forward_tube_analyticity_axiom",
    "PhysProof.wightman_reconstruction_antiunitary_axiom"]
  written but not in the closure:       []
Update the line, and re-read its grade: a changed footprint can change what the theorem is
conditional on.
-/
#guard_msgs (whitespace := lax) in
headline_scope PhysProof.cpt_theorem_unconditional
  (pillar := "yang-mills") (source := "Control: a headline that rests on axioms, written as pure.")
  (grade := conditional_on "control") (axioms := [])

/--
error: headline_scope failed: the axiom footprint of 'PhysProof.stones_theorem_unconditional'
is not the one written.
  kernel closure (non-standard axioms): []
  written in the ledger line:           ["PhysProof.compact_simple_classification"]
  in the closure but not written:       []
  written but not in the closure:       ["PhysProof.compact_simple_classification"]
Update the line, and re-read its grade: a changed footprint can change what the theorem is
conditional on.
-/
#guard_msgs (whitespace := lax) in
headline_scope PhysProof.stones_theorem_unconditional
  (pillar := "yang-mills") (source := "Control: a pure headline, written with an axiom.")
  (grade := clauses "control") (axioms := ["PhysProof.compact_simple_classification"])

/--
error: headline_scope failed: 'PhysProof.yang_mills_existence_and_mass_gap_unconditional' is
graded 'whole', which claims the full source result, but its proof rests on
["PhysProof.compact_simple_classification",
"PhysProof.constructive_yang_mills_existence_axiom"]. Grade it 'conditional_on' and name what
it is conditional on.
-/
#guard_msgs (whitespace := lax) in
headline_scope PhysProof.yang_mills_existence_and_mass_gap_unconditional
  (pillar := "yang-mills")
  (source := "Control: the whole grade on a headline that rests on axioms.")
  (grade := whole)
  (axioms := [
    "PhysProof.compact_simple_classification",
    "PhysProof.constructive_yang_mills_existence_axiom"
  ])

assert_headline_scope_count 26
