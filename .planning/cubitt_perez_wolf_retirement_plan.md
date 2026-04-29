# Cubitt-Perez-Garcia-Wolf encoding axiom triple — retirement plan

**Status:** Iter-14 (session 346, Stream D) — **Tier 3 structural typing complete**.

## What landed in iter-14

Applied the iter-13 `BorchersWightmanHKNetProperty` template to the
Cubitt-Perez-Garcia-Wolf (CPW) encoding axiom triple in
`PhysProof/Targets/SpectralGapUndecidability.lean`. The three axioms
remain in place (no retirement); a structural property layer was added
on top.

### New definitions and theorems

1. **`CubittPerezWolfEncodingProperty : Prop`** (line 846) — a `def`
   unfolding to the existential
   `∃ encode, Computable encode ∧ ∀ c, halting ↔ ¬ gap`. Single
   property design (Design A from iter-14 prompt), as opposed to
   three separate properties (Design B). Single property is cleaner
   from the consumer side and matches the existing 3-axiom split
   one-to-one with the existential's binders.

2. **`cubittPerezWolfEncodingProperty : CubittPerezWolfEncodingProperty`**
   (line 884) — composes the 3 axioms into a property witness via
   anonymous-constructor pairing.

3. **`spectral_gap_halting_reduction_unconditional`** (line 927) —
   restated to use `obtain` from the property witness instead of naked
   anonymous-constructor dispatch on the axiom triple. Conclusion type
   unchanged.

4. **Path β projection theorems** (lines 963–1077, 10 theorems) —
   pure-kernel projections from any property witness to:
   - `.encode` — extract the encoding function
   - `.computable` — extract its computability
   - `.halting` — extract the halting↔gaplessness universal
   - `.halting_at` — specialise to a single code
   - `.halts_implies_gapless` — forward direction at single code
   - `.gapless_implies_halts` — reverse direction at single code
   - `.gapped_implies_loops` — contrapositive (gap → non-halting)
   - `.spectral_gap_undecidable` — undecidability from any witness
   - `.gap_detector_correct_but_not_universal` — full headline at any witness
   - `.toExistential` — round-trip back to the bare existential form

### Build status

- `bash scripts/lake-build.sh PhysProof.Targets.SpectralGapUndecidability`
  PASSES (warnings are pre-existing line-length on lines 10–157 +
  line 1158, all in narrative/regression-guard sections, NOT in the new
  iter-14 code).
- Full project build PASSES (8528/8528).
- 9 new `assert_no_sorry` regression guards all pass:
  `cubittPerezWolfEncodingProperty`, `.encode`, `.computable`,
  `.halting`, `.halting_at`, `.halts_implies_gapless`,
  `.gapless_implies_halts`, `.gapped_implies_loops`, `.toExistential`.

### Axiom dependency profile (`#print axioms`)

| Theorem | Axiom dependencies |
|---------|-------------------|
| `cubittPerezWolfEncodingProperty` | propext, Classical.choice, Quot.sound, **3 CPW axioms** |
| `spectral_gap_halting_reduction_unconditional` | propext, Classical.choice, Quot.sound, **3 CPW axioms** |
| `CubittPerezWolfEncodingProperty.encode` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.computable` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.halting` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.halts_implies_gapless` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.gapped_implies_loops` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.spectral_gap_undecidable` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.gap_detector_correct_but_not_universal` | propext, Classical.choice, Quot.sound (NO CPW axioms) |
| `CubittPerezWolfEncodingProperty.toExistential` | propext, Classical.choice, Quot.sound (NO CPW axioms) |

This is the iter-13 pattern's signature: the property `def` + projection
theorems form a **pure-kernel surface** that works for ANY witness of
the property, NOT just the witness produced by the axiom triple.
Future retirement of any of the three CPW axioms (when Mathlib lands
the missing infrastructure — see below) preserves the entire Path β
surface unchanged.

## Status of the 3 CPW axioms

**State after iter-14: PARTIAL (Tier 3 structural typing) — UNCHANGED axiom count.**

All three axioms remain:

- `cubitt_perez_wolf_encoding : Nat.Partrec.Code → LatticeHamiltonianDesc` (line 709, DATA)
- `cubitt_perez_wolf_encoding_computable : Computable cubitt_perez_wolf_encoding` (line 732, COMPUTABILITY)
- `cubitt_perez_wolf_encoding_halting : ∀ c, (eval c 0).Dom ↔ ¬ (encoding c).hasSpectralGap` (line 772, HALTING)

Why no retirement?

Iter-14 was scoped (per the dispatch prompt) for **Tier 3 structural
typing only**. Tier 1 retirement of any of the three axioms requires
ALL the missing Mathlib infrastructure listed below — not present in
v4.30, and not realistically present in any near-future Mathlib.

## Mathlib gaps for full retirement

Quoted from the existing axiom docstrings + the original CPW paper
(arXiv:1502.04573, 146 pages):

1. **Aperiodic Wang tiling machinery.** Robinson-Ammann or Kari-Culik
   aperiodic tile sets. Mathlib has none. Estimated 2,000–5,000 lines
   of Lean for the basic theorem (Robinson 1971: there exists a finite
   set of Wang tiles that admit only aperiodic tilings).
2. **Quantum phase estimation circuits.** Mathlib has no formal
   quantum-circuit calculus, no QPE algorithm. Estimated 3,000–5,000
   lines for the QPE algorithm alone.
3. **Frustration-free Hamiltonian construction.** Local commuting
   terms with verified ground-state structure. Estimated 2,000–5,000
   lines (Bravyi-Vyalyi, modern frustration-free machinery).
4. **Spectral gap analysis in the thermodynamic limit.**
   Hastings-Koma, Nachtergaele-Sims uniform exponential bounds.
   Estimated 3,000–5,000 lines.
5. **`Computable` infrastructure for the `LatticeHamiltonianDesc`
   construction itself.** The current encoding's `Computable` proof
   would require formalising the chain (1)→(2)→(3)→(4) above as
   primitive recursive on `Nat.Partrec.Code`.

**Total estimated retirement cost: ~15,000–30,000 lines of Lean,
spread across 10–20 files.** This is Clay-Millennium-class formalisation
in its own right (independent of the Yang-Mills mass gap) — not
attemptable as a single Stream-D iteration.

## Named retirement referents

When the retirement happens, it will replace each axiom as follows:

- **`cubitt_perez_wolf_encoding`** ← a definition that runs the
  Robinson tile set generator + QPE encoder + frustration-free
  combiner on the partial-recursive code, returning a
  `LatticeHamiltonianDesc`.
- **`cubitt_perez_wolf_encoding_computable`** ← a `Computable`
  instance derived from the chain of `Primrec`/`Computable` facts
  on tile sets, circuits, and matrix assembly.
- **`cubitt_perez_wolf_encoding_halting`** ← the heart of the CPW
  theorem. A multi-thousand-line proof in Lean that the QPE
  output value at the ground state of `H_M` corresponds exactly to
  whether `M` halts on input 0, via the spectral gap analysis of (4).

After such retirement, the `CubittPerezWolfEncodingProperty` def +
all 10 Path β projection theorems remain valid **without any change**
— this is the structural-typing benefit.

## Potential next iterations (not in scope for iter-14)

- **Iter-15 (Path β extension)**: more projection theorems —
  e.g., a "uniform" version that runs over a list of codes; a "complement"
  version that gives gap → loop directly. Cost: ~50 LOC each.
- **Iter-16 (consumer-side refactor)**: migrate any other downstream
  callers of `spectral_gap_halting_reduction_unconditional` to use
  `cubittPerezWolfEncodingProperty` directly. Currently no such callers
  exist (the only consumer is `gap_detector_correct_but_not_universal`,
  which already takes the 3 hypotheses as inputs).
- **Iter-17 (data/property split)**: introduce a finer-grained property
  decomposition where the 3 axioms produce 3 separate sub-properties
  that compose to the main property. This is Design B from the
  iter-14 prompt; deferred because Design A's single property is
  consumer-cleaner.
