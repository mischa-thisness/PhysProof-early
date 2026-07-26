/- @dashboard
id: interactive_explore
label: Interactive Explorer
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency
desc: Interactive guided exploration of PhysProof -- type-directed physics queries, computable demonstrations, and validation examples
relevance: The primary entry point for anyone wanting to interact with PhysProof. Demonstrates
  what the library can compute (BF interpreter, gap detection, conservation laws), what it can
  validate (experimental data against theoretical bounds), and what it can prove (type signatures
  as scientific claims). This file IS the interactive physics REPL.
ref: PhysProof documentation
integrity: 100
findings: 0
contagion: 0
---
# Interactive Physics Explorer

This file serves as the guided entry point for exploring PhysProof interactively.
Open it in VS Code with Lean 4 and hover over any `#check`, `#eval`, or `example`
to see results. Modify parameters to explore different physical systems.

## Organization

1. **What can we compute?** -- `#eval` demonstrations of computable physics
2. **What can we validate?** -- Experimental data vs theoretical bounds
3. **What have we proved?** -- Key theorem signatures as scientific claims
4. **What's still open?** -- The sorry frontier and what it means
5. **Try it yourself** -- Templates for adding new experiments
-/

/- NARRATIVE
This file is PhysProof's interactive entry point -- a guided physics REPL built
inside the Lean 4 elaborator. Unlike static proof files, it uses #check,
#eval, and example to expose PhysProof's three modes of operation in one
place: (i) computation -- the Brainfuck interpreter, cellular automata step
functions, and spectral gap detector all reduce to concrete numeric outputs via
#eval, demonstrating that the library is not purely classical but produces
actual physical predictions; (ii) validation -- Bell tests, fundamental constants,
and particle masses are cross-checked against experimental intervals imported
from PDG 2024 and CODATA 2022; (iii) proof -- theorem signatures like
yang_mills_existence_and_mass_gap and bell_chsh_inequality are exhibited as
scientific claims readable by anyone who can read a type. The file deliberately
has zero new theorems of its own; it is a curated tour over the existing library
aimed at physicists, philosophers, and teachers who want to verify what
PhysProof delivers without first learning tactic mode. The design follows the
"executable specification" philosophy pioneered by CompCert and seL4, where the
type system itself is the primary documentation surface.
-/

/- PLAIN
Think of this file as the **guided-tour desk** of a science museum: it builds no new exhibit of its own, it just walks you past the ones already in the building -- pressing a button so the gap detector blurts out "true" or "false," reading the placard on the measured Z-boson mass, and pointing at the framed statement of Noether's theorem on the wall. Each stop is a real, machine-checked Lean type, not just a sign someone wrote. The route ends at two blank fill-in cards (the example templates) so a visitor can pin up their own measurement and have it checked on the spot.
confidence: 82
breaks: The museum image still undersells that pressing the button is verified computation and every placard is a kernel-checked type, not a demo that merely looks right.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="5" y="22" width="8" height="12" stroke="var(--text2)"/>
  <circle cx="9" cy="18" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="12,16 30,16 48,16 66,16" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="18" cy="16" r="1.8" stroke="var(--text2)"/>
  <circle cx="44" cy="16" r="1.8" stroke="var(--text2)"/>
  <circle cx="65" cy="16" r="1.8" stroke="var(--text2)"/>
  <circle cx="18" cy="44" r="6" stroke="var(--text2)"/>
  <circle cx="18" cy="44" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <rect x="37" y="38" width="14" height="11" stroke="var(--text2)"/>
  <line x1="40" y1="46" x2="48" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="58" y="37" width="14" height="13" stroke="var(--text2)"/>
  <polyline points="61,44 64,47 70,40" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="28" y="60" width="12" height="12" stroke="var(--amber)"/>
  <rect x="46" y="60" width="12" height="12" stroke="var(--amber)"/>
  <line x1="31" y1="66" x2="37" y2="66" stroke="var(--amber)"/>
  <line x1="34" y1="63" x2="34" y2="69" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, Springer CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "#check, #eval, and elaboration as user-facing introspection"

TEXTBOOK: Avigad, Theorem Proving in Lean 4 (online textbook, 2024)
  url: https://leanprover.github.io/theorem_proving_in_lean4/
  "Interactive mode and the example idiom for pedagogy"

PAPER: Leroy et al., "CompCert -- A Formally Verified Optimizing C Compiler", Commun. ACM 52(7):107 (2009)
  url: https://doi.org/10.1145/1538788.1538814
  doi: 10.1145/1538788.1538814
  "Executable specification philosophy: the type is the primary documentation"

PAPER: Klein et al., "seL4: Formal verification of an OS kernel", SOSP (2009)
  url: https://doi.org/10.1145/1629575.1629596
  doi: 10.1145/1629575.1629596
  "Functional correctness via refinement; spec readable independently of proof"

PAPER: S. Navas et al. (PDG), "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://doi.org/10.1103/PhysRevD.110.030001
  doi: 10.1103/PhysRevD.110.030001
  "Experimental anchor for validation-mode demonstrations"
-/


import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.ParticleZooTest  -- z_boson_mass, neutron_heavier_than_proton, lepton_mass_hierarchy, …
import PhysProof.Validation.ParticlePhysics.BellTest
import PhysProof.Foundations.ItFromBit.Interpreter
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.CellularAutomata
import PhysProof.Physics.Classical.Noether
import PhysProof.Foundations.ConstructorTheory.Task
import PhysProof.Foundations.ReversibleComputation
import PhysProof.Targets.YangMillsMassGap

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof.Interactive

/-! # Part 1: What Can We Compute?

These demonstrations use `#eval` to produce concrete results.
PhysProof is not just abstract proofs -- it computes real numbers. -/

/-! ## 1.1 Brainfuck Interpreter

A universal Turing machine formalized as a Lean function.
The BF parser and interpreter are fully computable. -/

-- Parse a BF program and check its length
#eval (bfParse "+++[.-]").map (fun p => p.length)
-- Expected: some 6 (3 increments + loop containing 2 ops)

-- The gap detector BF program is exactly 95 instructions
-- This is a concrete Kolmogorov complexity bound: K(hasGap) <= 95
#eval gapDetectorUnaryAST.length
-- Expected: 95

/-! ## 1.2 Mass Gap Detection

The gap detector is a concrete BF program that checks whether a finite
energy spectrum has a mass gap (nonzero distance between ground state
and first excited state). This bridges Yang-Mills to computation. -/

-- Spectrum with a gap: {0, 5, 6} has gap of size 5
#eval hasGap [0, 5, 6]
-- Expected: true

-- Spectrum without a gap: {0, 1, 2} has no gap
#eval hasGap [0, 1, 2]
-- Expected: false

-- Single-point spectrum: {0} has no gap (need at least two levels)
#eval hasGap [0]
-- Expected: false

-- Large gap: {0, 100} has a gap of size 100
#eval hasGap [0, 100]
-- Expected: true

-- The BF gap detector program is exactly 95 instructions
#eval gapDetectorUnaryAST.length
-- Expected: 95

-- This is a concrete upper bound on Kolmogorov complexity: K(hasGap) <= 95

/-! ## 1.3 Cellular Automata

A 1D cellular automaton is a local transition rule applied simultaneously
to all cells. PhysProof proves that reversible CAs conserve information. -/

-- Define a simple XOR rule (Rule 90 analog)
private def xorRule : Bool -> Bool -> Bool -> Bool
  | _, true, _ => false
  | _, false, true => true
  | true, false, false => true
  | false, false, false => false

-- The automaton structure
private def xorCA : CellularAutomaton Bool where
  rule := xorRule

-- Evolve for 1 step starting from a single live cell at position 0
private def singleCell : ℤ -> Bool
  | 0 => true
  | _ => false

-- Check cell values after 1 step of evolution
#eval (xorCA.globalRule singleCell) 0   -- center cell
#eval (xorCA.globalRule singleCell) 1   -- right neighbor
#eval (xorCA.globalRule singleCell) (-1) -- left neighbor

/-! # Part 2: What Can We Validate?

PhysProof encodes real experimental data and formally proves it is
consistent with theoretical predictions. Every number is traceable
to a published paper via DOI. -/

/-! ## 2.1 The Particle Zoo

Every particle mass is a `Measurement` with value, uncertainty, and citation.
Hover over any definition to see its full metadata. -/

-- The Z boson mass is 91.1880 +- 0.0020 GeV
#check z_boson_mass
-- Lean tells you: z_boson_mass : Measurement

-- It is formally proved consistent with electroweak predictions
#check z_boson_mass_consistent
-- Type: z_boson_mass.consistentWith (Set.Icc 88 95)

-- The neutron is heavier than the proton (enables beta decay)
#check neutron_heavier_than_proton
-- Type: proton_mass_mev.value + ... < neutron_mass_mev.value - ...

-- The lepton mass hierarchy is formally proved from PDG data
#check lepton_mass_hierarchy
-- m_e < m_mu < m_tau

/-! ## 2.2 Fundamental Constants

CODATA 2022 values with uncertainty. The fine structure constant shifted
3.1 sigma between 2018 and 2022 -- and we can prove it. -/

-- The fine structure constant (most precisely measured constant)
#check alpha_inverse_codata2022
-- alpha^{-1} = 137.035999177 +- 0.000000021

-- The 3.1-sigma shift is formally proved: the intervals don't overlap
#check alpha_codata_shift_detected
-- Type: alpha_inverse_codata2018.disjointFrom alpha_inverse_codata2022

-- The strong coupling constant
#check alpha_s_mz
-- alpha_s(M_Z) = 0.1180 +- 0.0009

/-! ## 2.3 Bell Tests: Quantum vs Classical

Four experiments spanning 33 years, all proving quantum mechanics
violates local hidden variable models. -/

-- Hensen 2015: first loophole-free Bell test
#check hensen2015
-- S = 2.42 +- 0.20

-- Formally proved: violates CHSH bound (S > 2)
#check hensen_violates_lhv

-- Formally proved: consistent with Tsirelson bound (S <= 2*sqrt(2))
#check hensen_consistent_with_qm

-- Generic falsification: LHV theories are ruled out
#check lhv_falsified_by_hensen

/-! # Part 3: What Have We Proved?

Key theorem TYPE SIGNATURES as scientific claims. Each signature
is a precise formal statement of a physics result. The proof
(or lack thereof -- sorry) indicates our confidence. -/

/-! ## 3.1 Noether's Theorem (FULLY PROVED)

Symmetry implies conservation. The central theorem of classical physics. -/

#check @PhysProof.noether_conservation
-- If the Lagrangian is invariant under a continuous symmetry,
-- the associated Noether current is conserved along trajectories.

#check @PhysProof.translation_symmetry_implies_momentum_conservation
-- Translation invariance => momentum conservation

#check @PhysProof.time_translation_implies_energy_conservation
-- Time translation invariance => energy conservation

#check @PhysProof.rotation_symmetry_implies_angular_momentum_conservation
-- Rotation invariance => angular momentum conservation

/-! ## 3.2 Constructor Theory (CORE PROVED)

What transformations are possible and impossible.
Formalizes Deutsch-Marletto's framework. -/

#check @PhysProof.ConstructorTheory.Task
-- A transformation from input to output attributes

#check @PhysProof.ConstructorTheory.Task.IsPossible
-- A task is possible iff a constructor exists that performs it

#check @PhysProof.ConstructorTheory.Task.compose
-- Tasks compose: sequential application of transformations

/-! ## 3.3 Reversible Computation (CORE PROVED)

Bijective gates that conserve information. -/

#check @PhysProof.fredkinGate_bijective
-- The Fredkin gate is bijective (information-conserving)

#check @PhysProof.toffoliGate_bijective
-- The Toffoli gate is bijective

#check @reversible_CA_information_conservation
-- Injective CA rules preserve information through evolution

/-! ## 3.4 Yang-Mills Mass Gap (CONDITIONAL FORM)

The Millennium Prize problem. Our type signature captures the
precise mathematical statement. The proof is conditional on
deferred Mathlib infrastructure. -/

#check @PhysProof.yang_mills_existence_and_mass_gap
-- The central claim: Yang-Mills theory exists with a mass gap

/-! # Part 4: What's Still Open?

The sorry frontier -- 24 open sorry tokens as of session 738 (682
provenance-verified closed), most of them permanent-by-design paper
admissions. Live numbers: `.sorry-db` / `make sorry-stats`; the
dashboard at physproof.thisness.us tracks the frontier in real time. -/

-- The frontier splits into two very different halves:
-- 1. 8 permanent admissions (status: stuck, tagged permanent-by-design):
--    the In-Verse Elephant §8 gaps (HonestGaps.lean), the Chiang-reply
--    open tensions (ChiangTest.lean), and the compression-intelligence
--    dispositions (CompressionIntelligence.lean). For these the sorry
--    IS the content of the admission — they are not backlog and are
--    never to be discharged without a paper revision.
-- 2. 8 attackable `_unconditional` companions: five SheafOfSorries
--    cohomology statements plus haagKastler_is_lcqft_on_minkowski,
--    horizontalLift_exists, and latticeGapSurvivesContinuumLimit.
--    Each is a precise mathematical claim waiting on in-house
--    infrastructure per the Yang-Mills construction charter
--    (docs/YANG-MILLS-CONSTRUCTION.md): these are build-queue items,
--    not "Mathlib blockers".
--
-- Historical note: this section once read "34 open sorries as of
-- session 214" and called the Fock-space instances "Mathlib-blocked".
-- Both aged out — the Fock-space blocker was closed IN-HOUSE in
-- s328-329 via Hilbert completion, and the s397 charter retired the
-- Mathlib-blocked framing project-wide.

/-! # Part 5: Try It Yourself

Templates for adding your own experimental data. -/

/-- Template: encode a new experimental measurement.
    Replace the values below with real data from a published paper. -/
private def myExperiment : Measurement where
  experimentName := "My measurement (Author Year)"
  source := "Author et al., Journal Volume, Page (Year)"
  doi := "10.xxxx/xxxxx"
  year := 2024
  value := 42 / 10           -- central value as rational
  uncertainty := 1 / 10      -- uncertainty as rational
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Template: prove your measurement is consistent with a theoretical bound. -/
example : myExperiment.consistentWith (Set.Icc 3 6) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [myExperiment]; norm_num)  -- lower bound: 3 <= 4.2 - 0.1
    (by simp [myExperiment]; norm_num)  -- upper bound: 4.2 + 0.1 <= 6

/-- Template: prove two measurements are inconsistent (disjoint intervals). -/
private def highMeasurement : Measurement where
  experimentName := "High measurement"
  source := "test"
  doi := ""
  year := 2024
  value := 100
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

example : myExperiment.disjointFrom highMeasurement :=
  Measurement.disjointFrom_of_upper_lt_lower _ _
    (by simp [myExperiment, highMeasurement]; norm_num)

end PhysProof.Interactive
