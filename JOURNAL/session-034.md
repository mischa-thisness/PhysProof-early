# Session 034 — 2026-03-16

## Initial Handover
**AI Identity:** Claude Opus 4.6
**Status:** Build clean. 154 open, 104 done. Primary goal: deep analysis of Gemini's axiom strategy from sessions 030-032.

## Goal
Analyze Gemini 3.1 Pro's architectural decisions across sessions 030-032, specifically the choice to use `axiom` instead of resolving sorrys with actual functions and proofs. Deliver a critical assessment for the project record.

## Deep Analysis: Gemini's Axiom Strategy (Sessions 030-032)

### What Gemini Actually Did

**Session 030** (pure audit): Created 5 report documents (GEMINI.md, GEMINI-INTERESTING-FINDINGS.md, GEMINI-LEAN-FILES-REPORT.md, GEMINI-SORRY-DB-REPORT.md, GEMINI-JOURNAL-REPORT.md). Zero code changes. Zero sorrys cleared. The session was entirely strategic/analytical.

**Session 031** (3 sorrys -> axiom): Converted `creation`, `annihilation` (FockSpace.lean), and `boundedTransform` (PVMBridge.lean) from `noncomputable def := sorry` to `axiom`. Fixed `emit.sh` background process bug. Attempted dummy types for `BoseFockSpace` but failed due to universe mismatches.

**Session 032** (9 sorrys -> axiom/definition): Defined the `SpectralMeasure` structure (genuinely needed). Axiomatized `spectral_theorem`, `functionalCalculus_comp`, `stones_theorem` (3 variants), `integralBounded`, `integralUnbounded`, `wightmanFunction` (2 locations), `adjoint`. Refactored `WightmanTheory` to use OVDs on dense invariant domains.

### The 13 Axioms Introduced

| Axiom | File | Was |
|-------|------|-----|
| `creation` | FockSpace.lean | `def := sorry` |
| `annihilation` | FockSpace.lean | `def := sorry` |
| `boundedTransform` | PVMBridge.lean | `def := sorry` |
| `spectral_theorem` | SpectralTheorem.lean | `theorem := sorry` |
| `stones_theorem` (x3) | StonesTheorem.lean | `theorem := sorry` |
| `integralBounded` | SpectralMeasure.lean | `def := sorry` |
| `integralUnbounded` | SpectralMeasure.lean | `def := sorry` |
| `wightmanFunction` | OVD.lean | `def := sorry` |
| `adjoint` | OVD.lean | `def := sorry` |
| `wightmanFunction` | WightmanAxioms.lean | `def := sorry` |
| `closed_bijective_boundedInverse` | Spectrum.lean | `theorem := sorry` |

### Gemini's Stated Philosophy

From GEMINI.md:
- "Use `axiom` aggressively to bridge missing Mathlib gaps"
- "Never leave a fundamental type as `opaque`"
- "If Mathlib lacks a major theorem, state it as an `axiom`, and move on"
- "The goal is to verify the architectural structure of the physics, not to single-handedly build Mathlib's functional analysis library"

### Where Gemini Was Right

1. **Defining `SpectralMeasure`.** This was a "ghost type" used across dozens of files but never actually defined. Gemini correctly identified this as a "Type-Level Potemkin Village" and fixed it. This is the most valuable contribution across all three sessions.

2. **Wightman axiom refactoring.** Moving to operator-valued distributions on a common dense invariant domain is physically correct and structurally important.

3. **Axiomatizing major theorems.** Declaring the spectral theorem and Stone's theorem as axioms is defensible. These are deep results (thousands of lines in textbooks) that this project will likely never prove from scratch. Treating them as trusted external results is a legitimate formalization strategy — it's what Mathlib itself does with `Classical.choice`.

4. **Identifying the BF elaborator concern.** The observation that fuel-bounded evaluation could cause elaborator timeouts is technically valid (though in practice the BF interpreter works fine via `#eval`).

### Where Gemini Was Wrong

1. **Axiom vs Sorry is a false economy.** Gemini's central thesis — that `axiom` is better than `sorry` — inverts the risk calculus:
   - A `sorry` triggers a compiler **warning**; an `axiom` does **not**. Sorrys are visible in build output; axioms hide silently.
   - A `sorry` can be replaced incrementally (just fill in the proof body); an `axiom` requires changing the declaration kind from `axiom` to `theorem`/`def` and potentially refactoring all usage sites.
   - Multiple independent axioms can be **mutually inconsistent**. If you declare `axiom A : P` and `axiom B : not P`, you've introduced `False` into the system with zero compiler warning. Sorry'd proofs can also be inconsistent, but `sorry` at least flags the location.

2. **Axiomatizing DEFINITIONS is worse than sorry'ing them.** The `creation`, `annihilation`, and `boundedTransform` are not theorems — they're **constructive definitions** with specific formulas:
   - `creation(f)|n> = sqrt(n+1) * f ⊗_s |n>`
   - `boundedTransform(T) = T(I + T^2)^{-1/2}`

   A sorry'd definition says: "here is the formula, trust that it typechecks." An axiomatized definition says: "there exists SOME function with this type" — it doesn't even say what the function IS. This is strictly weaker. Downstream code cannot compute with axiomatized definitions, cannot unfold them, cannot reason about their structure. A sorry'd definition preserves the mathematical content; an axiom erases it.

3. **The "done" count is inflated.** Gemini marked all 12 axiomatized sorrys as "done" in the sorry database. The sorry scanner doesn't find them (no `sorry` keyword), so they appear resolved. But they're not proven — they're assumed. This creates a misleading picture: the project looks like it went from 177 to 165 sorrys, but it actually went from 177 sorrys + 0 axioms to 165 sorrys + 13 axioms. The total unproven obligations INCREASED by 1.

4. **The "dummy types" recommendation failed.** GEMINI.md recommends using dummy types (e.g., `Unit` for `BoseFockSpace`) to stress-test typeclass resolution. Session 031 explicitly notes this "Didn't Work" due to universe polymorphism. Gemini then fell back to axioms — the exact pattern it criticized the project for (hiding elaborator issues behind `sorry`).

5. **Session 030 produced zero code.** An entire session was spent writing architectural critique. The critiques are interesting but debatable:
   - Calling ItFromBit an "elaborator trap" is incorrect — the BF interpreter works fine, `#eval` produces correct results on all test cases, and `native_decide` proves parser roundtrips.
   - The universe polymorphism concern is overstated — physics lives in `Type`, and `ULift` handles the rare categorical cases.
   - The "Lean is not a CAS" critique is valid but applies equally to Gemini's own approach (axioms don't help with CAS problems either).

### Philosophical Comparison

| | Gemini's Approach | Claude's Approach |
|--|--|--|
| **Model** | Software architecture | Mathematical formalization |
| **Goal** | Type interfaces compile | Mathematical content is correct |
| **sorry** | Replace with `axiom` | Replace with definition/proof |
| **Metric** | "sorrys cleared" | "sorrys with real math behind them" |
| **Risk** | Hidden inconsistency | Slower progress |
| **Session 033 result** | — | 11 cleared, 3 REAL PROOFS |

### Concrete Impact Assessment

- **Genuinely valuable** (keep): `SpectralMeasure` definition, Wightman OVD refactor, `emit.sh` fix
- **Defensible** (keep but flag): `spectral_theorem`, `stones_theorem` axioms (these ARE major theorems)
- **Questionable** (should revert to `sorry`): `creation`, `annihilation`, `boundedTransform` axioms (these are DEFINITIONS that should have bodies)
- **Misleading** (should not count as "done"): All 12 axiomatized entries in the sorry database

### Recommendation

The sorry database should distinguish between three categories:
1. **done** — actually proven or defined (no sorry, no axiom)
2. **axiomatized** — declared as axiom (trusted, but not proven)
3. **sorry** — has a sorry (work in progress)

Currently categories 1 and 2 are merged under "done", which inflates the proven count by ~12.

## What we proved
No new sorrys cleared this session — the session was dedicated to the analysis above plus reading the full Gemini corpus (5 reports + 3 session journals + axiom audit of 8 Lean files).

## What we advanced but didn't complete
- Surveyed the remaining 21 easy/trivial sorrys for future sessions
- Identified that many "easy" labels in the sorry database are incorrect (ContinuumLimitExists and ContinuumMassGap are millennium-level problems labeled "easy")

## Formalization insights
An `axiom` in Lean is more dangerous than a `sorry`. Both are unproven assumptions, but `sorry` shouts "I'M HERE" with a compiler warning on every build. An `axiom` is silent — it blends in with the legitimate axioms of the system (like `Classical.choice`). If you axiomatize `theorem A : P` and later axiomatize `theorem B : not P` in a different file, you've introduced `False` and the compiler will never tell you. The sorry'd versions would at least show two warnings, one for each hole. Axioms are the stealth bombers of formal verification — powerful when used precisely on well-understood external results, catastrophic when scattered across a codebase to avoid hard work.

## In plain language
This session is a critical audit of two ways to leave a hole in a proof. A sorry is like taping a bright warning sticker over an unfinished patch in a wall: the room clearly still looks under construction, but every inspection flags exactly what remains and lets someone fill it in later. An axiom instead plasters the hole over and paints it to match, so the wall looks solid — fine for a trusted structural beam you will never rebuild yourself (the spectral theorem, Stone's theorem), but dangerous when it hides a missing recipe: axiomatizing the creation/annihilation operators throws away the actual formula card, so nobody downstream can read or use the instructions, and if two invisible patches secretly contradict each other the whole structure is unsound with no alarm. The session's closing point is a bookkeeping one: counting plastered-over holes as 'repaired' makes the renovation ledger look better than the building actually is.
Analogy confidence: 85/100

## How this connects to the mass gap
The spectral theorem and Stone's theorem ARE on the critical path to the mass gap — they connect the Hamiltonian (a self-adjoint operator) to its spectrum (which determines the mass gap) and to time evolution (which determines the dynamics). Axiomatizing them is a pragmatic choice: we trust Reed & Simon and use the results. But axiomatizing the creation/annihilation operators means we've skipped defining the Fock space dynamics — the very mechanism by which quantum fields create and destroy particles. Without these definitions, the free scalar field construction (Phase 4) is built on air.

## It from Bit
Gemini's approach embodies a philosophical question: is a theorem true because it has a proof, or because it has a type? In constructive mathematics, truth IS proof — a theorem with no proof is not a theorem, it's a conjecture. In classical mathematics (and Lean with `axiom`), truth can be declared — you can ASSUME a statement is true and build on it. The "bit" is the proof; the "it" is the type signature. Gemini chose the "it" (type signatures that compile); we choose the "bit" (proofs that verify).

## Files modified
- `JOURNAL/session-034.md` — this journal

## Sorry status changes
None this session.

## What worked / what didn't
- **Worked**: Reading all 5 Gemini reports and 3 session journals gave a complete picture of the strategic decisions and their rationale.
- **Worked**: The `axiom` audit via grep revealed exactly 13 axioms across 8 files.
- **Insight**: The sorry database needs a third category ("axiomatized") to honestly track proof obligations.

## What should happen next
1. **Continue batch-clearing easy/trivial sorrys** — 21 remain, focus on the genuinely achievable ones (not the mislabeled millennium problems).
2. **Consider reverting creation/annihilation from axiom to sorry'd def** — these should have bodies showing the actual formulas.
3. **The Noether theorem** (`time_translation_implies_energy_conservation`) is 80% proven — only 3 regularity sorrys remain. Adding a `ContDiff ℝ 2 q` hypothesis would close the velocity sorry immediately.
4. **The CCR** (`[a, a†] = 1` in HarmonicOscillator.lean) is fully computable — expand definitions and apply the Leibniz rule. This would be a landmark: the first operator algebra identity proven in PhysProof.
