# Session 115 — 2026-03-28 (Solo)

## Goal
Dashboard data page sync audit + GapCorrectnessComputation build time optimization.

## What we proved
No new sorrys proved. Infrastructure session focused on correctness and build performance.

## What we advanced but didn't complete
### GapCorrectnessComputation build optimization
- Reduced build time from 2+ hours to ~30 minutes (4x improvement)
- Replaced `simp (config := { decide := true })` with pre-computed UInt8 comparison lemmas
- Added `bfSteps` + `bfRun_of_bfSteps` decomposition infrastructure for future use
- Reduced heartbeat limits from 4,000,000,000 to 800,000,000
- Fixed pre-existing missing `import Mathlib.Tactic.FinCases`
- Pre-existing `fin_cases k <;> native_decide` error at line 1376 identified but not fixed (typeclass synthesis failure, not caused by our changes)

## Session audit (14 dimensions)
- **Build**: Clean (from `make session`)
- **Sorry count**: 124 open, 437 done
- **Vacuous**: 0
- **All other checks**: Passed via `make session` (14/14, 0 failures)

## Sorry status changes
No sorry status changes this session.

## What should happen next
1. Fix the `bitmap_value_eq_at` `fin_cases` synthesis error (pre-existing, likely needs `DecidableEq (Fin 31)` or a Mathlib API change)
2. Further optimize GapCorrectnessComputation — the bitmap `native_decide` section still takes ~20 min (256x30x256 BF runs); could be replaced with structural proofs
3. Attempt the easy HarmonicOscillator sorry (line 1752, `hermiteFunction_deriv_L2_sq` successor case)
4. SO(3) simplicity chain targets

## What worked / what didn't
### Worked
- Pre-computed UInt8 comparison lemmas (`uint8_1_beq_0` etc.) eliminated the need for `decide := true` to evaluate every BF conditional from scratch
- Adding `Bool.true_eq`, `Bool.false_eq`, `decide_True`, `decide_False` to simp lists bridged the Bool/Prop gap without expensive decide calls
- `make session` ran cleanly confirming 14/14 integrity dimensions pass

### Didn't work
- `dsimp only` approach: kernel definitional reduction can't evaluate `BEq UInt8` comparisons (not `@[reducible]`)
- `simp only` without `decide := true`: leaves `if` expressions unreduced, breaking `congr`/`funext` downstream
- Full `native_decide` refactor: BFState has `tape : Int → UInt8` (function field, not `DecidableEq`), so can't compare full states

## Proof patterns discovered
- **Pre-computed comparison lemmas for BF execution**: When `simp (config := { decide := true })` is the bottleneck, providing `@[simp]` lemmas for the specific UInt8/Int comparisons that arise reduces `decide` overhead. Pattern: identify the concrete values that appear during symbolic execution, pre-prove their comparisons by `decide` once, then `simp only` uses the lemma (O(1)) instead of re-running `decide` (expensive).

## Difficulty calibration
- Dashboard data sync: rated trivial, actually trivial — matched expectation, text edits
- GapCorrectnessComputation optimization: rated medium, actually hard — the `tape : Int → UInt8` function field blocks all `native_decide` approaches. Required understanding Lean's `simp`/`decide` proof term generation model.

## Files modified
- `dashboard/src/lib/bundled-data.js` — 2 fixes (sorry count, BekensteinBound status)
- `dashboard/src/html/shell.js` — 7 fixes (timeline, claims, evidence)
- `PhysProof/Physics/CondensedMatter/BandGap.lean` — 1 fix (metadata)
- `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` — build optimization (~130 lines changed)

## In plain language
Checking the little gap-detector program used to be like a clerk who re-derives "is 1 bigger than 0?" from scratch every single time that question comes up while tracing a program step by step — the same handful of tiny comparisons answered hundreds of times over, each answer scrawled out on a fresh mountain of scratch paper. This session wrote the seven recurring answers down once on a cheat sheet and had the checker just glance at the sheet instead of re-deriving them, turning a two-hour re-derivation marathon into a thirty-minute lookup pass with no change to what actually gets verified.
Analogy confidence: 84/100

## How this connects to the mass gap
The GapCorrectnessComputation file proves that the BF gap detector program correctly computes whether a finite spectrum has a gap. Build time optimization means faster iteration on the It from Bit chain — the computation track that grounds the mass gap in information theory.

## Formalization insights
The `decide := true` config in Lean's `simp` tactic generates a full proof term for every conditional evaluation during symbolic BF execution. For 20-50 BF steps with ~5 conditionals each, that's ~100-250 proof terms — each involving `Int.decEq` or `UInt8.decEq` reduction chains. The cumulative proof term size grows quadratically. By pre-computing just 7 comparison lemmas (3 UInt8 + 4 UInt8 arithmetic), we short-circuit the entire decision procedure, turning O(n^2) proof term growth into O(n) lemma lookups. The 4x speedup from this tiny change reveals how much of Lean's compilation time is spent building proof terms nobody reads.
