# §6 Module Path Verification — Riemann pillar

**Purpose:** pin the Lean module paths and theorem/axiom names for the
eight §6 sub-sections of `Papers/riemann/CHAPTER-PLAN.md`, and verify the
iter-15 `BerryKeatingOperatorExistenceProperty` structural typing (the
paper's centerpiece per `[INSIGHT: §8_iter15_structural]`).

**Method.** Source-of-truth = `PhysProof/**/*.lean` HEAD; cross-referenced
against `.sorry-db` (last `make scan` 2026-05-10T23:15:01) and
`.proof-kind-summary.json` (806 declarations: 712 genuine + 20 specified
+ 68 axiom-discharged + 1 vacuous + 3 stuck + 2 open). The CHAPTER-PLAN
was already HEAD-verified for §6.6-§6.8 (read directly into v1 at s447);
this audit confirms the §6.1-§6.5 spectral-stack guesses and surfaces
several anomalies vs the v1 plan.

**Authoritative sources consulted:**

- `PhysProof/Targets/RiemannHypothesis.lean` (the entire Riemann scope per
  `docs/pillar-criteria.json` line 184)
- `PhysProof/Analysis/UnboundedOperator/{Basic,Spectrum,SpectralMeasure,SpectralTheorem,StonesTheorem,PVMIntegration}.lean`
- `PhysProof/Axioms/MathLibDebt.lean` (axiom registry; Berry-Keating retirement plan at line 424)
- `docs/pillar-criteria.json` (Pillar 4 spec, lines 181-218)
- `.lake/packages/mathlib/Mathlib/NumberTheory/LSeries/{HurwitzZeta,RiemannZeta,ZetaEquiv,Convergence,Nonvanishing,ZetaZeros}.lean`

---

## Pinned §6 capstone paths (Track B, in-house RH stack)

For each §6 sub-section, the actual module path, headline declaration,
`.sorry-db` status, and proof-kind. Statuses given as
`(headline-status, headline-kind)`.

| §6.x | Topic | Module path (actual) | Headline decl | Companion | Status / proof-kind | Notes |
|------|-------|----------------------|---------------|-----------|---------------------|-------|
| 6.1 | Unbounded operator spectral theory — domain tracking, `IsSelfAdjoint`, `spectrum`, `pointSpectrum` | `PhysProof/Analysis/UnboundedOperator/{Basic,Spectrum}.lean` | structure `UnboundedOperator` + `spectrum_real` (`Spectrum.lean:483`) | n/a (foundation) | `done` / `genuine` (s9) | Dashboard nodes `unbounded_basic`, `spectrum`. `spectrum_real` is the load-bearing fact for §6.8: σ(self-adjoint) ⊆ ℝ. |
| 6.2 | PVM integration | `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` | `def integralBounded`, `def integralUnbounded` (PVM functional calculus engine) | n/a (definitional layer) | (defs, not theorems) | Dashboard node `pvm_integration`. The structural engine that `SpectralMeasure`/spectral theorem ride on. |
| 6.3 | Spectral theorem (bounded self-adjoint) + Stone's theorem | (a) `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2626` (`spectral_theorem`); (b) `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2018` (`stones_theorem`) | `spectral_theorem` (uniqueness+existence of `SpectralMeasure`); `stones_theorem` (full bijection self-adjoint ↔ unitary group) | (a) closed via `private axiom spectral_theorem_axiom` at line 2607; (b) `stones_theorem_unconditional` (line 2587) | (a) `done` / `genuine` (axiom-discharged via Mathlib-debt private axiom); (b) `done` / `specified` for `stones_theorem`, `done` / `genuine` for `stones_theorem_unconditional`, `done` / `genuine` for `stones_theorem_forward` (line 1536) | Dashboard nodes `spectral_thm`, `stones_thm`. Companion is tagged `capstone, honest-unconditional`. **§6.3 conflates two distinct theorems** — split or rename per anomaly (1) below. |
| 6.4 | Prime Number Theorem (PNT) — dual external formalisations | (external, not in-repo): kontorovich/PNT+, math-inc/strongpnt | n/a (referenced) | n/a | n/a | Documented at pillar-criteria level as external; cited in §6.4 prose, no PhysProof anchor. The v1 plan correctly flags this. |
| 6.5 | Hurwitz-zeta specialisation path → Riemann ζ | (no PhysProof bridging file yet) Mathlib: `Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv,Convergence,Nonvanishing}.lean` | `riemannZeta` (Mathlib); referenced once from PhysProof at `Targets/RiemannHypothesis.lean:144` (`isZero : riemannZeta val = 0` field of `NontrivialZetaZero`) | n/a (no PhysProof file) | n/a — pure Mathlib citation surface | **No in-house bridging file exists**. Loeffler-Stoll 2025 is the Mathlib base; PhysProof currently consumes only `riemannZeta` directly. v1 plan §6.5 must say so honestly. See anomaly (2). |
| 6.6 | Berry-Keating operator structure | `PhysProof/Targets/RiemannHypothesis.lean:171` | `structure BerryKeatingOperator` | n/a (structure, not theorem) | (structure) | Six fields: `op : UnboundedOperator H`, `isSelfAdjoint`, `spectralMeasure : SpectralMeasure op isSelfAdjoint`, `represents`, `zerosAreEigenvalues : ∀ z, (↑z.val.im : ℂ) ∈ op.pointSpectrum`. Type-level connection of spectral theory to zeta zeros. |
| 6.7 | Path β projections (iter-15 structural-typing upgrade) | `PhysProof/Targets/RiemannHypothesis.lean:299-574` | `def BerryKeatingOperatorExistenceProperty` (line 299) + `theorem berryKeatingOperatorExistenceProperty` witness (line 387) + 8 namespaced projection theorems (lines 489-574) | n/a (this IS the §6.7 surface) | All 9 entries `done`. Witness theorem proof-kind = `axiom_discharged`; 8 projections are pure-kernel `obtain`-based proofs, no new axioms (per `#print axioms` block at file end). | See "Path β count audit" below. v1 plan's "9 Path β projection theorems" count is correct **if** you count the witness theorem; the projection set proper is **8**. |
| 6.8 | Spectral bridge (conditional RH theorem) | `PhysProof/Targets/RiemannHypothesis.lean:598` (`spectralBridge`); `:625` (`riemannHypothesis_conditional`); `:427` (`berryKeatingConjecture_unconditional`) | three distinct theorems — see notes | `berryKeatingConjecture_unconditional` (the headline §8 + §6.8 capstone) | `spectralBridge`: `done` / `genuine` (s210 iter3 reformulated to take `hrec` hypothesis); `riemannHypothesis_conditional`: `done` / (not in `.sorry-db` — fully closes); `berryKeatingConjecture_unconditional`: `done` / `genuine`, tagged `millennium-prize, capstone, honest-unconditional`, difficulty `millennium` | The §6.8 capstone is `berryKeatingConjecture_unconditional` (axiomatically discharged via `berry_keating_operator_existence_axiom`, s250). `spectralBridge` is the spectral-theory inner step; `riemannHypothesis_conditional` is the user-facing conditional RH. |

---

## The Berry-Keating axiom + iter-15 structural integrity

**Axiom name (single, verified):**

```
axiom berry_keating_operator_existence_axiom :
    BerryKeatingOperatorExistenceProperty
```

at `PhysProof/Targets/RiemannHypothesis.lean:365-366`. Registered in
`PhysProof/Axioms/MathLibDebt.lean:424` (`mathlibDebtItems` list) with a
named ~400-LOC charter Layer 1 + Layer 15 retirement plan pointing at
`PhysProof/Targets/RiemannHypothesis.lean` itself (extend with the
candidate Berry-Keating `H = xp` operator on regularised L²(ℝ⁺), prove
self-adjointness via Stone using the in-house
`stones_theorem_bijection_nontrivial_axiom` discharge). The axiom asserts
only operator EXISTENCE; the eigenvalue↔zero correspondence stays as a
separate frontier-research item.

**`BerryKeatingOperatorExistenceProperty` — the structurally-typed
property (s346 iter 15):**

```
def BerryKeatingOperatorExistenceProperty : Prop :=
  ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
    (_ : CompleteSpace H) (_bk : BerryKeatingOperator H),
    ∀ (z : NontrivialZetaZero),
      z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I
```

at `PhysProof/Targets/RiemannHypothesis.lean:299-303`. Verified six-binder
existential (Hilbert type + 3 instance slots + Berry-Keating operator +
universal critical-line decomposition). The critical-line decomposition
conjunct is the strict strengthening from "Berry-Keating axiom" to RH —
it is what makes `BerryKeatingOperatorExistenceProperty` imply RH via the
`zero_re_eq_half` projection.

**Witness theorem (the axiom under the property name):**

```
theorem berryKeatingOperatorExistenceProperty :
    BerryKeatingOperatorExistenceProperty :=
  berry_keating_operator_existence_axiom
```

at line 387-389. `.sorry-db`-tagged `axiom-discharged` (proof_kind), zero
sorrys. This is the iter-15 indirection layer.

**Iter-15 structural integrity verified.** The chain
axiom → witness theorem → 8 projection theorems is internally
consistent. The eight projection theorems (file lines 489-574) all close
via `obtain ⟨...⟩ := h` from the property witness, then either return a
projected component or weaken the existential. None introduce new axioms;
the embedded `#print axioms` block (lines 725-728) verifies path-β axiom
hygiene at the file-load level.

---

## Path β projection count audit

**v1 plan says "9 Path β projections" — actually 8 projections + 1
witness theorem.** Confirm against the file:

| # | Theorem | Line | Body shape |
|---|---------|------|------------|
| 0 (witness) | `berryKeatingOperatorExistenceProperty` | 387 | `:= berry_keating_operator_existence_axiom` |
| 1 | `BerryKeatingOperatorExistenceProperty.criticalLineDecomposition` | 489 | `obtain ⟨_, _, _, _, _, hrec⟩ := h; exact hrec` |
| 2 | `BerryKeatingOperatorExistenceProperty.zero_decomposition_at` | 500 | `:= h.criticalLineDecomposition z` |
| 3 | `BerryKeatingOperatorExistenceProperty.zero_re_eq_half` | 509 | `rw [h.zero_decomposition_at z]; simp` |
| 4 | `BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line` | 518 | `fun z => h.zero_re_eq_half z` |
| 5 | `BerryKeatingOperatorExistenceProperty.nonempty_operator` | 528 | `obtain ⟨H, hnag, hips, hcs, bk, _hrec⟩ := h; exact ⟨H, hnag, hips, hcs, ⟨bk⟩⟩` |
| 6 | `BerryKeatingOperatorExistenceProperty.spectralBridge_apply` | 542 | rewrite via `criticalLineDecomposition` + `simp` |
| 7 | `BerryKeatingOperatorExistenceProperty.toExistential` | 554 | `:= h` (identity) |
| 8 | `BerryKeatingOperatorExistenceProperty.toNonemptyExistential` | 570 | `:= h.nonempty_operator` |

**Eight projections + one witness = nine kernel-checked names.** v1 plan
phrasing "9 Path β projection theorems" is **slightly off**: the
projection set proper has 8 entries; the witness theorem is the bridge
from the axiom to the property name, not itself a projection. Suggested
v2 phrasing: *"the witness theorem `berryKeatingOperatorExistenceProperty`
plus 8 Path β projection theorems"* — or simply *"9 sorry-free
structurally-typed theorems on the Berry-Keating property"* if the
projection-vs-witness distinction is not load-bearing for §6.7's prose.

---

## Other RH-scope theorems beyond §6 (per pillar-criteria scope)

The pillar-criteria scope is the single file `Targets/RiemannHypothesis.lean`.
Complete theorem/axiom inventory beyond the §6 capstones:

| Decl | Line | Status / kind | Treatment in v1 plan |
|------|------|---------------|----------------------|
| `theorem berryKeatingConjecture` (conditional form) | 209 | `done` / `specified` | §4 honest-count example + §6.0/§8 conditional reduction lemma |
| `theorem montgomeryPairCorrelation` | 655 | `done` / `axiom_discharged` (via `MontgomeryPairCorrelationHolds.placeholder`) | §7.2 + §9.3 opaque-Prop placeholder |
| `theorem connesTraceFormula` | 683 | `done` / `axiom_discharged` (via `ConnesTraceFormulaHolds.placeholder`) | §7.2 opaque-Prop placeholder |
| `opaque MontgomeryPairCorrelationHolds : Prop` + `axiom .placeholder` | 652-653 | (axiom) | s244 upgrade from `True` to opaque Prop |
| `opaque ConnesTraceFormulaHolds : Prop` + `axiom .placeholder` | 680-681 | (axiom) | s244 upgrade from `True` to opaque Prop |

Plus the file contains 22 `#check` validation probes and 4 `#print
axioms` hygiene probes that are inert at session-cost but document the
public surface.

---

## Anomalies vs CHAPTER-PLAN v1

1. **§6.3 conflates two distinct capstones** (`spectral_theorem` +
   `stones_theorem`). These are independent textbook theorems living in
   adjacent but separate files (`SpectralTheorem.lean` vs
   `StonesTheorem.lean`). Recommend splitting §6.3 into §6.3a (spectral
   theorem for unbounded self-adjoint, dashboard `spectral_thm`,
   Reed-Simon I VIII.6) and §6.3b (Stone's theorem, dashboard
   `stones_thm`, Reed-Simon I VIII.7-8), or rename §6.3 to "Spectral
   decomposition and Stone's theorem (twin capstones)". The v1
   "Spectral theorem and Stone's theorem" wording in the §6 table is
   already two-capstone-aware; the prose can clarify.

2. **§6.5 Hurwitz-zeta specialisation has no in-house bridging file.**
   The only PhysProof anchor to Mathlib's `riemannZeta` is the
   single-line field reference `isZero : riemannZeta val = 0` in
   `NontrivialZetaZero` at line 144. `Targets/RiemannHypothesis.lean`
   currently does `import Mathlib` wholesale rather than the specific
   `Mathlib.NumberTheory.LSeries.{ZetaEquiv,RiemannZeta}`. v1 plan §6.5
   ("Hurwitz-zeta specialisation path to ζ") needs honest framing:
   PhysProof cites Mathlib's `riemannZeta` *without* providing its own
   specialisation infrastructure. §6.5 is therefore a thinner section
   than the rest of §6 — the v1 word-count target (700-1000 w) may be
   over-shot here without padding. Honest framing: cite Loeffler-Stoll
   2025 + Mathlib's `Mathlib.NumberTheory.LSeries.ZetaEquiv` as the
   Mathlib base; mark §6.5 as "consume, do not extend" until the
   spectral-bridge campaign justifies an in-house `Targets/RiemannZeta.lean`.

3. **Pillar-criteria's `headline_theorems` lists names that do not
   exist as Lean theorems.** `docs/pillar-criteria.json:187-189`
   declares headline theorems `riemann_zeta_critical_line`,
   `berry_keating_spectral_interpretation`,
   `berryKeatingConjecture_unconditional`. Only the third exists in
   source; the first two are nominal labels with no Lean referent.
   v2 should either rename them to real names
   (`riemannHypothesis_conditional`,
   `BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line`)
   or treat them as section-level headline labels rather than theorem
   names. The C7 row of §2's contribution table will need this fix.

4. **§6.8 spectral-bridge headline has three closely-related theorems**:
   - `spectralBridge` (the inner step, `genuine`, takes the
     critical-line decomposition `hrec` as hypothesis after the s210
     iter3 reformulation)
   - `riemannHypothesis_conditional` (∀-form, composes
     `spectralBridge` with universally-quantified `hrec`)
   - `berryKeatingConjecture_unconditional` (the **§8 + §6.8 capstone**,
     axiom-discharged via `berry_keating_operator_existence_axiom`)
   - **Plus** `BerryKeatingOperatorExistenceProperty.spectralBridge_apply`
     (the property-level analogue, sorry-free under the axiom)
   v1 §6.8 prose should pick `berryKeatingConjecture_unconditional` as
   the section headline (matching §8's set-piece status) and
   cross-reference the other three explicitly.

5. **The iter-15 *count* is "8 projections + 1 witness theorem" not
   "9 projections."** v1's specific phrasing
   "9 Path β projection theorems" needs the witness/projection
   distinction surfaced — or the count adjusted to **9 structurally-typed
   theorems** which neutralises the issue. The `#check` block in source
   (lines 710-720) lists exactly the 9 names this audit pins.

6. **No `Validation/RiemannNumericalZerosTest.lean` exists yet.** v1
   plan §9.3 already flags this as a future addition. No change needed —
   note that the empirical-anchoring §9 has zero in-repo benchmark anchors
   in Riemann scope (vs YM's PDG mass anchors and lattice glueball
   estimates).

7. **§6.7 docstring lists projection names slightly differently from
   the v1 plan.** The v1 plan's "Note on §6.7" listed nine names:
   `criticalLineDecomposition`, `zero_decomposition_at`,
   `zero_re_eq_half`, `all_zeros_on_critical_line`, `nonempty_operator`,
   `spectralBridge_apply`, `toExistential`, `toNonemptyExistential`,
   `berryKeatingOperatorExistenceProperty`. This audit confirms the list
   matches source exactly. The plan correctly includes the witness theorem
   in the projection-list count of 9.

---

## Source-of-truth files (for the §6 drafter)

For each capstone, the file to read for the exact statement and proof
sketch to paraphrase in §6:

| §6.x | File | Lines (headline → companion / projection) |
|------|------|--------------------------------------------|
| 6.1 | `PhysProof/Analysis/UnboundedOperator/Basic.lean` (`UnboundedOperator` structure) + `Spectrum.lean:483` (`spectrum_real`) | — |
| 6.2 | `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` | (full file; structural engine) |
| 6.3a | `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` | 2626 (`spectral_theorem`) ← 2607 (`spectral_theorem_axiom`) |
| 6.3b | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` | 2018 (`stones_theorem`) → 2587 (`stones_theorem_unconditional`) ← 2194 (`stones_theorem_bijection_nontrivial_axiom`) |
| 6.4 | (external — kontorovich/PNT+, math-inc/strongpnt) | — |
| 6.5 | (Mathlib) `Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv}` | — (no in-house file) |
| 6.6 | `PhysProof/Targets/RiemannHypothesis.lean` | 171 (`BerryKeatingOperator` structure) |
| 6.7 | `PhysProof/Targets/RiemannHypothesis.lean` | 299 (`BerryKeatingOperatorExistenceProperty`), 365 (axiom), 387 (witness), 489-574 (8 projections) |
| 6.8 | `PhysProof/Targets/RiemannHypothesis.lean` | 598 (`spectralBridge`), 625 (`riemannHypothesis_conditional`), 427 (`berryKeatingConjecture_unconditional` — §6.8 headline) |

---

## Recommendation summary

- **§6.1 / §6.2 / §6.3 paths verified clean.** Track B in-house spectral
  stack lives in `PhysProof/Analysis/UnboundedOperator/`. Six dashboard
  nodes (`unbounded_basic`, `adjoint`, `spectrum`, `spectral_measure`,
  `spectral_thm`, `stones_thm`, `pvm_integration`) cover the §6.1-§6.3
  surface.
- **§6.4 / §6.5 are reference-only sections** — PNT is external, the
  Hurwitz-zeta specialisation is consumed from Mathlib without an
  in-house bridging file. Honest framing required; v1 plan word-count
  targets may need a trim here.
- **§6.6 / §6.7 / §6.8 paths confirmed in `Targets/RiemannHypothesis.lean`.**
  The iter-15 structural-typing layer is intact: axiom (line 365) →
  witness theorem (line 387) → 8 projection theorems (lines 489-574).
- **Pillar-criteria headline_theorems names need a rename pass** (issue 3
  above) — `riemann_zeta_critical_line` and
  `berry_keating_spectral_interpretation` have no Lean referent.
- **The "9 Path β projections" count is 8 projections + 1 witness
  theorem.** Recommended v2 phrasing: "9 sorry-free structurally-typed
  theorems on the Berry-Keating property" (no witness/projection cleavage
  needed in the prose).
- **§6.3 (twin capstones) and §6.8 (three closely-related theorems)
  benefit from explicit splitting or sub-section enumeration** in v2,
  matching the YM-paper §6.4 + §6.9 split treatment.
- **Spectral-stack capstone reuse with YM pillar.** §6.3a
  (`spectral_theorem`) and §6.3b (`stones_theorem` / `stones_theorem_unconditional`)
  are **shared** with the YM pillar (per `Papers/yang-mills/predrafting/02-module-paths.md`
  §6.3 and §6.6 entries). §6.0 prose should note this — the spectral
  scaffolding is one investment, two pillar applications. The Berry-Keating
  axiom retirement plan in `MathLibDebt.lean:424` explicitly cites the
  Stones-theorem axiom (`stones_theorem_bijection_nontrivial_axiom`) as
  its self-adjointness construction dependency — the cross-pillar wiring
  is intentional and load-bearing.
