# Session 189 — 2026-04-12

## Goal
Build all computational infrastructure needed to prove `bitmap_nonzero_tail_eq_canonical` — the theorem that any nonzero 31-byte tail produces the same BF program output as the canonical tail [1, 0, ..., 0]. This is the key lemma blocking the full gap detector correctness chain.

**Outcome:** 0 new sorrys proved, but 5 `native_decide` infrastructure lemmas added + 1 algebraic lemma (`bitmapScanLoop_fullState`). `bitmap_nonzero_tail_eq_canonical` sorry remains — assembly proof needed.

## What we proved
- `bitmapScanLoop_fullState` — stronger version of session 188's `bitmapScanLoop_postState` returning full `mkBitmapScanState` equality (not just individual cell values). Same induction proof structure.
- `phases14_scanState_verified` (native_decide, 256 cases) — phases 1-4 produce scan-ready state: pointer=13, cells 8,9 in {0,1}, cell 10 in {0,1}, cells 11-12=0, cell 13=31
- `phase6_output_verified` (native_decide, 16 cases) — phase 6 output depends only on cells 8,9,10 (not cells 0-7). Clean vs dirty (255) background gives identical output.
- `endToEnd_alt_tail_verified` (native_decide, 256 cases) — full pipeline: alt tail (byte 31 = 1) matches canonical (byte 1 = 1) for all byte0 values
- `allPositions_single1_verified` (native_decide, 7936 cases) — for all 256 byte0 values and all 31 positions k, a single-1-at-k tail matches canonical output

## What we advanced but didn't complete
- `bitmap_nonzero_tail_eq_canonical`: sorry at line 689. ALL infrastructure is proved. The gap is the "assembly" — connecting the phase decomposition (`gapDetectorBitmapAST_full_decomp`), scan loop result (`bitmapScanLoop_fullState`), phase 6 independence (`phase6_output_verified`), and agreeModInput chain through ~80 lines of `bfRun_append` chaining.
- The fundamental difficulty: scan loop theorems (`scanBody_stateEq`, `bitmapScanLoop_fullState`) require `mkBitmapScanState` input form (cells 0-7 = 0), but the actual post-phases-1-4 state has nonzero cells 0-7 from divmod computation. The phase 6 independence check bridges this gap computationally but not algebraically.

## What worked / what didn't
- **Worked:** `native_decide` at 40000 fuel with byte-value-1 tails. Previous attempts at 22000 fuel with byte-value-255 crashed (8500 native declarations from [-] clear loops). Using value 1 keeps execution short.
- **Worked:** Incremental computational verification: start with 256 cases (endToEnd_alt), scale to 7936 (allPositions), each passing.
- **Didn't work:** Algebraic phase chaining — the `mkBitmapScanState` assumption in scan loop theorems doesn't match the actual post-phases-1-4 state. Requires either: (a) general scan body theorem for arbitrary backgrounds, or (b) pointer bound analysis for phase 6.
- **Didn't work:** `omega` on goals with UInt8/BitVec terms in context — max recursion from Lean 4.30's BitVec representation. Workaround: `set_option maxRecDepth 4096`.

## Proof patterns discovered
- **native_decide fuel sensitivity:** BF interpreter `native_decide` success depends heavily on byte values, not just case count. 7936 cases with value-1 bytes passes; same count with value-255 crashes. The [-] clear loop dominates execution time.
- **Computational + algebraic hybrid:** When a universal statement can't be native_decide'd (all nonzero tails), verify representative cases computationally and bridge to the general case algebraically via monotonicity.

## Difficulty calibration
- `bitmap_nonzero_tail_eq_canonical`: rated unknown, actually HARD — the assembly proof requires solving the `mkBitmapScanState` mismatch (cells 0-7 background). Infrastructure is complete but the final connection is non-trivial.

## Formalization insights
The BF program verification exposes a gap between "what cells the program accesses" and "what we can prove about cell access." Phase 6 provably only accesses cells 8-11 (by program structure), but Lean's `bfRun_agreeModInput_noInput` requires FULL tape equality, and `bfRun_tape_far` gives a fuel-based bound that's too conservative. The right abstraction — "pointer stays in [lo, hi]" — isn't formalized. The computational workaround (checking dirty vs clean backgrounds) is pragmatic but doesn't yield a formal proof for all backgrounds.

## In plain language
Picture a mechanical tape-reader, like a music box driven by a punched paper strip, where the last 31 slots hold the input pattern and a handful of front slots are a scratch pad the machine scribbles its arithmetic on. This session confirmed, by literally cranking the machine through thousands of specific strips, that wherever you punch a single hole in the tail it produces the same reading as one reference strip, and that the final read peeks only at three particular slots and ignores the scratch pad. What it could not yet establish is that same fact by pure argument rather than case-by-case cranking: the general reasoning assumes a wiped-clean scratch pad, but the machine's own division work leaves those front slots dirty, so the clean-slate proof and the machine's actual state don't line up yet.
Analogy confidence: 80/100

## How this connects to the mass gap
The bitmap gap detector is the core of the "It from Bit" pipeline: it takes a binary encoding of lattice gauge field configurations and decides whether they exhibit a spectral gap. Proving `bitmap_nonzero_any_tail` (which depends on `bitmap_nonzero_tail_eq_canonical`) establishes that the BF detector is CORRECT for all inputs, not just canonical test cases. This is the formal link between digital computation and the physical mass gap property.

## What should happen next
1. **Prove `bitmap_nonzero_tail_eq_canonical`** — assembly proof connecting proved infrastructure. Two approaches: (a) write `scanBody_general` that works for arbitrary cell 0-7 backgrounds (~50 lines, by tracing 5-instruction execution), or (b) use `allPositions_single1_verified` + algebraic argument that any nonzero tail reduces to a single-1 tail.
2. **Explore other hard sorrys** — all remaining 104 sorrys are hard/very-hard/blocked. Consider the `integralBounded` Measurable f refactor (108 call sites, unblocks ~10 transitive sorrys).
3. **Fill journals proactively** — the auto-generator only makes stubs. Write real content before cycling.

## Sorry status changes
No sorry status changes this session (infrastructure only, no new proofs closed).
