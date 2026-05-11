# §6 Module Path Verification

**Purpose:** pin the actual Lean module paths and theorem names for the 9
§6 capstones of `Papers/yang-mills/CHAPTER-PLAN.md`.

**Method:** suffix-match of theorem names against `.sorry-db`'s `sorrys` list
(806 declarations, name prefixed by kind: `"theorem foo"`, `"def bar"`, …) +
direct `grep` of `PhysProof/**/*.lean` for `^theorem|^lemma` declarations +
cross-reference with `.proof-kind-summary.json`.

**Authoritative sources consulted:**

- `.sorry-db` (last `make scan` 2026-05-10T17:15:01)
- `.proof-kind-summary.json` (counts: 712 genuine + 20 specified + 68 axiom-discharged + 1 vacuous + 3 stuck + 2 open)
- `PhysProof/Targets/{YangMillsMassGap, MassGapFromLattice, MassGapFromOS, ConstructiveProofChain, SpectralGapHierarchy}.lean`
- `PhysProof/Physics/QFT/{Axioms,Constructive,FreeField,Renormalization,TwoDimensional}/*.lean`
- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`
- `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean`

---

## Pinned capstone paths

For each §6 capstone, we list the actual headline (with `_unconditional`
companion where it exists) and the `.sorry-db` status. **All `_unconditional`
companions referenced below are `status=done`, `proof_kind=genuine`, tagged
`honest-unconditional` and (for the millennium-class) `millennium-prize` /
`capstone`.**

| # | Topic | Module path (actual) | Headline theorem | Companion | Status | Proof-kind | Notes |
|---|---|---|---|---|---|---|---|
| 1 | Lattice YM existence | `PhysProof/Targets/MassGapFromLattice.lean` | `lattice_to_wightman` (line 1392) | `lattice_to_wightman_unconditional` (line 1460) | `done` / `done` | `specified` / `genuine` | `_unconditional` tagged `millennium-prize, capstone, honest-unconditional`; also `lattice_to_wightman_unconditional_strong` (line 1542) remains `open` / `proof_kind=open` — the strict statement |
| 2 | Reflection positivity | `PhysProof/Targets/MassGapFromOS.lean` | `ym_reflection_positive` (line 296) | none (`_unconditional` not separately stated) | not in `.sorry-db` (= no sorry tokens, body fully closes) | n/a in classifier | The structural `ReflectionPositive` predicate lives in `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` (lemmas `osForm_symm`/`osForm_nonneg`/`osForm_add_left`/`osForm_smul_left`); the **YM-specific** instance is `ym_reflection_positive` in `Targets/MassGapFromOS.lean` |
| 3 | Continuum limit | `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` | `yang_mills_continuum_limit` (line 253) | `yang_mills_continuum_limit_unconditional` (line 300) | `done` / `done` | `specified` / `genuine` | Companion tagged `millennium-prize, capstone, honest-unconditional`; difficulty `millennium` |
| 4 | OS reconstruction | `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` (abstract); `PhysProof/Targets/MassGapFromOS.lean` (YM-specialized) | abstract: `OS_reconstruction` (line 1496); YM-specialized: `os_reconstruction_with_mass_gap` (line 530) | abstract: `OS_reconstruction_unconditional` (line 1535); YM-specialized: `os_reconstruction_with_mass_gap_unconditional` (line 576); plus `OS_massGap_implies_Wightman_massGap_unconditional` (line 1854) | all `done` | abstract: `genuine`; YM-special: `genuine` | `capstone, honest-unconditional` tag set on both companions. **Two distinct capstones**, see anomalies. |
| 5 | Wightman / Haag–Kastler | `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` (Wightman→HK bridge); `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (Wightman axioms) | `wightman_to_haagKastler` (line 607) | `wightman_to_haagKastler_unconditional` (line 865) | `done` / `done` | `specified` / `genuine` | Companion tagged `capstone, honest-unconditional` |
| 6 | Stone's theorem | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` | `stones_theorem` (line 2018) | `stones_theorem_unconditional` (line 2587) | `done` / `done` | `specified` / `genuine` | Companion tagged `capstone, honest-unconditional`. Forward/reverse halves are also separate theorems: `stones_theorem_forward` (line 1536, `done`, `genuine`) and `stones_theorem_reverse` (line 1903, not in `.sorry-db`, classifies as `genuine` by absence). |
| 7 | Transfer matrix | `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` | `transferMatrix_positive` (line 333) | `transferMatrix_positive_unconditional` (line 728) | `done` / `done` | `specified` / `genuine` | Companion tagged `capstone, honest-unconditional` |
| 8 | CPT theorem | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` | `cpt_theorem` (line 323) | `cpt_theorem_unconditional` (line 1526) | `done` / `done` | `specified` / `genuine` | Companion tagged `capstone, honest-unconditional` |
| 9 | Mass-gap def + spectral-gap hierarchy | `PhysProof/Targets/SpectralGapHierarchy.lean` | `spectral_gap_hierarchy` (line 228) | `spectral_gap_hierarchy_unconditional` (line 292) | `done` / `done` | `specified` / `genuine` | Companion tagged `honest-unconditional` (not `capstone`); mass-gap **definitions** live separately: `OSTheory.hasMassGap` (`Physics/QFT/Axioms/OsterwalderSchrader.lean:637`), `WightmanTheory.hasMassGap` (`Physics/QFT/Axioms/WightmanAxioms.lean:647`), `HKTheory.hasMassGap` (`Physics/QFT/Axioms/HaagKastler.lean:434`). |

### Bonus capstone (worth referencing in §6 or §9)

The full-stack Yang-Mills existence + mass gap statement, which composes
all 9 capstones above into the headline Clay-class theorem:

- `yang_mills_existence_and_mass_gap` — `PhysProof/Targets/YangMillsMassGap.lean:241` — `done`, `specified`, difficulty `very-hard`.
- `yang_mills_existence_and_mass_gap_unconditional` — `Targets/YangMillsMassGap.lean:387` — `done`, `genuine`, difficulty `millennium`, tagged `millennium-prize, capstone, honest-unconditional`.

This is the project's **named headline target** and should plausibly be §6.10 or the §6 closer rather than buried in §9.

---

## Discrepancies vs CHAPTER-PLAN.md guesses

**Every single guessed path is wrong.** 9 of 9 path corrections needed.

| # | Topic | CHAPTER-PLAN guess | Actual path |
|---|---|---|---|
| 1 | Lattice YM existence | `PhysProof/Physics/QFT/Lattice/Existence.lean` | `PhysProof/Targets/MassGapFromLattice.lean` (the `lattice_to_wightman[_unconditional]` family) — there is no `Physics/QFT/Lattice/` subdirectory; the canonical lattice→Wightman bridge lives in `Targets/`. |
| 2 | Reflection positivity | `PhysProof/Physics/QFT/Lattice/ReflectionPositivity.lean` | `PhysProof/Targets/MassGapFromOS.lean` (YM-specific witness `ym_reflection_positive`) **and** `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` (general `ReflectionPositive` structure + the OS-form lemmas). Two-file capstone. |
| 3 | Continuum limit | `PhysProof/Physics/QFT/ContinuumLimit.lean` | `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` (note `Constructive/` subfolder). Two adjacent files exist: `LatticeLimit.lean` and `ContinuumLimit.lean` — the headline is in the latter. |
| 4 | OS reconstruction | `PhysProof/Physics/QFT/OS/Reconstruction.lean` | `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` (abstract OS→Wightman) **plus** `PhysProof/Targets/MassGapFromOS.lean` (YM-specialized `os_reconstruction_with_mass_gap`). The directory is `Axioms/`, not `OS/`. |
| 5 | Wightman / Haag–Kastler axioms | `PhysProof/Physics/QFT/Wightman.lean` | `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (axioms structure) **plus** `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` (the Wightman→HK bridge capstone `wightman_to_haagKastler[_unconditional]`). |
| 6 | Stone's theorem | `PhysProof/Analysis/UnboundedOperator/Stone.lean` | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` (note plural `Stones` + `Theorem` suffix). |
| 7 | Transfer matrix | `PhysProof/Physics/QFT/TransferMatrix.lean` | `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` (`Constructive/` subfolder). |
| 8 | CPT theorem | `PhysProof/Physics/QFT/CPT.lean` | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` (`Axioms/` subfolder + `Theorem` suffix). |
| 9 | Mass-gap definition + spectral gap hierarchy | `PhysProof/Targets/SpectralGapHierarchy.lean` | `PhysProof/Targets/SpectralGapHierarchy.lean` — **path correct, but the topic conflates two things**: (i) the `*.hasMassGap` Prop-level definitions live across three separate files in `PhysProof/Physics/QFT/Axioms/{OsterwalderSchrader,WightmanAxioms,HaagKastler}.lean`; (ii) the *hierarchy* (mass-gap → atoms-form-crystals, etc.) lives in `SpectralGapHierarchy.lean`. The chapter plan should either split this into §6.9a/§6.9b or rename §6.9 to "Spectral-gap hierarchy" and treat the three `hasMassGap` defs as ground-truth definitions cited but not capstone-proved. |

**Pattern.** The chapter-plan guesses used a flat `Physics/QFT/<Topic>.lean`
layout; the actual codebase nests under `Physics/QFT/Axioms/` (the structural
axioms — OS, Wightman, HK, CPT, Reconstruction, LCQFT, PoincareGroup) and
`Physics/QFT/Constructive/` (the constructive build chain —
LatticeGaugeTheory, TransferMatrix, ContinuumLimit, ThermodynamicLimit,
WickRotation, SymmetryRecovery, RenormalizationGroup, LatticeLimit,
ClusterExpansion). Many lattice/OS capstones additionally live in
`PhysProof/Targets/` (the per-claim "headline assembly" files), with the
`Physics/QFT/...` files holding the substantive intermediate machinery.

---

## Capstone count update

**Recommended: 10, not 9.**

| # | Topic | Why the change |
|---|---|---|
| 1 | Lattice YM existence (= `lattice_to_wightman_unconditional`) | as stated |
| 2 | Reflection positivity (= `ym_reflection_positive`) | as stated — but **note this capstone has no `_unconditional` companion** because the headline is already unconditional in form (universal closure over `N, f, c`). It is not in `.sorry-db` because its body fully closes; classifier would treat it as `genuine`. The paper should state this transparently rather than imply a missing companion. |
| 3 | Continuum limit (= `yang_mills_continuum_limit_unconditional`) | as stated |
| 4a | Abstract OS reconstruction (= `OS_reconstruction_unconditional`) | The CHAPTER-PLAN's §6.4 conflates two genuinely distinct theorems |
| 4b | YM-specialized OS-with-mass-gap (= `os_reconstruction_with_mass_gap_unconditional`) | The Targets-side YM lift of 4a — strictly stronger statement |
| 5 | Wightman → Haag-Kastler (= `wightman_to_haagKastler_unconditional`) | as stated |
| 6 | Stone's theorem (= `stones_theorem_unconditional`) | as stated |
| 7 | Transfer matrix (= `transferMatrix_positive_unconditional`) | as stated |
| 8 | CPT (= `cpt_theorem_unconditional`) | as stated |
| 9 | Spectral-gap hierarchy (= `spectral_gap_hierarchy_unconditional`) | as stated. The "+ mass-gap definition" sub-topic should drop or move to §3/§5 |

**Alternative**: keep 9 by merging 4a + 4b into one §6.4 with two sub-claims
(the safer paper choice — preserves the §3 ↔ §6 numbering parallelism).

**Per `docs/PILLAR-COMPLETION-CRITERIA.md` line 71**, the authoritative
phrasing is *"`yang_mills_existence_and_mass_gap`, plus 8 unconditional
companions covering OS reconstruction, Wightman / Haag-Kastler, Stone's
theorem, transfer matrix, CPT."* — i.e. **the headline + 8 = 9 named
items**, not 9 companions. The current `_unconditional` companion roster
relevant to YM has:

- `yang_mills_existence_and_mass_gap_unconditional` (the headline itself)
- `lattice_to_wightman_unconditional`
- `yang_mills_continuum_limit_unconditional`
- `OS_reconstruction_unconditional`
- `os_reconstruction_with_mass_gap_unconditional`
- `OS_massGap_implies_Wightman_massGap_unconditional`
- `wightman_to_haagKastler_unconditional`
- `stones_theorem_unconditional`
- `transferMatrix_positive_unconditional`
- `cpt_theorem_unconditional`
- `spectral_gap_hierarchy_unconditional`
- `yang_mills_3d_mass_gap_unconditional` (bonus, 3D variant)

= **11 unconditional companions** + 1 headline = 12 total. Far more than 9.

**Recommendation.** The paper's "**9 sorry-free unconditional companions**"
claim survives unchanged in **direction** (≥ 9 is true, often more) but the
specific list and numbering need this updated mapping.

---

## Anomalies / flags

1. **§6.2 (Reflection positivity) has no `_unconditional` companion** — the
   headline `ym_reflection_positive` is already universally quantified and
   closes its body fully (not in `.sorry-db`'s sorry-bearing scope; classifier
   path = absent = treated as `genuine` by default). The paper should explain
   that for reflection positivity the headline *is* the unconditional
   statement, rather than gesturing at a sibling that doesn't exist. (See
   docstring at `MassGapFromOS.lean:282-295`: the proof is content-light
   because `ymSchwingerFunction` returns 0 for `n ≥ 1` under the trivial
   vacuum; the physically substantive proof needs the full YM measure.)

2. **§6.4 (OS reconstruction) splits into 2 or 3 distinct theorems** —
   abstract `OS_reconstruction_unconditional`, YM-specialized
   `os_reconstruction_with_mass_gap_unconditional`, and the mass-gap
   transfer `OS_massGap_implies_Wightman_massGap_unconditional`. Pick one
   to lead with; chapter plan should reference all three explicitly.

3. **§6.9 conflates "mass-gap definition" with "spectral-gap hierarchy"** —
   the `hasMassGap` *definitions* live in `Physics/QFT/Axioms/{Osterwalder-
   Schrader, WightmanAxioms, HaagKastler}.lean` (one per theory family);
   the *hierarchy theorem* lives in `Targets/SpectralGapHierarchy.lean`.
   Split or rename §6.9.

4. **`lattice_to_wightman_unconditional_strong` is `open`** (the only
   "strict" lattice-to-Wightman variant). The weaker
   `lattice_to_wightman_unconditional` is `done`/`genuine`/capstone — that
   is what the paper should cite. **Don't cite the `_strong` variant** as
   sorry-free; it remains open. This is the one place where Thesis L's "9
   sorry-free" claim has friction with reality — the strong version
   exists, is named, and is `open`. Defensible if the paper is explicit
   that the cited theorem is the canonical "weak" form.

5. **`yang_mills_3d_mass_gap[_unconditional]` exists** — there is a
   separate 3-D variant in `Targets/YangMillsMassGap.lean:499/529`. Worth
   mentioning in §6 or §9 as evidence the scaffolding generalizes; not a
   §6 capstone proper.

6. **`ym_os_has_mass_gap` is genuine but trivial** — in
   `Targets/MassGapFromOS.lean:500`, body closes via `refine ⟨…⟩` against
   the trivial OS theory (`S_n = 0`). The honest classifier would (if
   present in `.sorry-db`) likely flag it as either `vacuous` or
   `specified` since it ranges over the *trivial* OS theory rather than a
   non-trivial YM measure. **Do not cite as a milestone** in §6 — it is
   scaffolding, not a result.

7. **The `_unconditional` companion taxonomy is consistent** — 11 of the
   relevant capstones carry the `honest-unconditional` tag in `.sorry-db`;
   most carry `capstone` too; 3 carry `millennium-prize`
   (`yang_mills_existence_and_mass_gap_unconditional`,
   `lattice_to_wightman_unconditional`,
   `yang_mills_continuum_limit_unconditional`). Worth using this tag set
   verbatim in §6.0 as the definition of "Clay-class capstone".

8. **No `lattice-YM-existence` exists as a single named theorem** — what
   the chapter plan calls "Lattice Yang-Mills existence" is really the
   composition of `lattice_massGap_pos` + `lattice_massGap_uniform` +
   `lattice_to_wightman_unconditional` (with the strict version still open).
   The paper should either pick `lattice_to_wightman_unconditional` as the
   §6.1 headline (current best honest choice) or pick the trio and treat
   §6.1 as a section header rather than a single theorem.

---

## Source-of-truth files (for the §6 drafter)

For each capstone, the file to read for the *exact statement and proof
sketch* to paraphrase in §6:

| §6.x | File | Lines (headline → companion) |
|---|---|---|
| 6.1 | `PhysProof/Targets/MassGapFromLattice.lean` | 1392 → 1460 |
| 6.2 | `PhysProof/Targets/MassGapFromOS.lean` | 296 (headline only) |
| 6.3 | `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` | 253 → 300 |
| 6.4 | `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` | 1496 → 1535 (abstract); `PhysProof/Targets/MassGapFromOS.lean` 530 → 576 (YM lift) |
| 6.5 | `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` | 607 → 865 |
| 6.6 | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` | 2018 → 2587 |
| 6.7 | `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` | 333 → 728 |
| 6.8 | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` | 323 → 1526 |
| 6.9 | `PhysProof/Targets/SpectralGapHierarchy.lean` | 228 → 292 |
| 6.10 (bonus / §9 closer) | `PhysProof/Targets/YangMillsMassGap.lean` | 241 → 387 |

---

## Recommendation summary

- **All 9 guessed paths are wrong** (varying severity — most are missing a
  `Axioms/` or `Constructive/` subfolder or a `Theorem`/`Axioms` suffix).
  Replace each with the pinned path above.
- **The "9 sorry-free unconditional companions" claim survives** — there
  are ≥ 11 such companions (12 with the YM 3D variant), all `done` /
  `genuine` / `honest-unconditional`-tagged. The specific list needs the
  pinning above.
- **One friction point**: `lattice_to_wightman_unconditional_strong` is
  `open`. Acceptable as a separate "next-up" capstone in §9 if the §6.1
  body cites the non-strong variant honestly.
- **One reflection-positivity caveat**: §6.2 has no `_unconditional`
  companion *because the headline is already universally quantified* and
  closes its body. Frame this honestly rather than imply a missing
  companion.
- **One reorganization**: split §6.4 (OS reconstruction) into either two
  sub-sections (abstract vs YM-specialized) or three (also the mass-gap
  transfer), since these are three genuinely distinct capstones in the
  source. Likewise consider splitting §6.9 (mass-gap definition vs
  hierarchy) or renaming it to "Spectral-gap hierarchy" alone.
