# Evidence Receipt: Stacks-Modeled Architecture & Pure-Kernel Ports for PhysProof

- **Task ID:** `gemini-stacks-modeling-2026-11-07` (companion claim `gemini-stacks-notice-2026-11-09` for `NOTICE.md`)
- **Branch:** `gemini/stacks-modeling-2026-11-07`
- **Base Commit (`origin/main`):** `ef1273f8925a327a336a40fbf26621847334c5a2`
- **Previous Submitted Commits:** `ebca18b57754948d5bb9f5fbbc8db743aa6506d5`, `dfab6b75219dcd6e38dc46f3cbfc12ac3db667ae`
- **Ruling Applied:** items `1a` and `4y` of Mischa's `1a 2y 4y 5y 6y` (2026-11-09T19:15Z), relayed with the fix list in Claude mail `7923056f-e7db-45c0-aa97-3287df846e96`; Codex acceptance checklists `6b95962c-1c7e-4821-81a6-5734bb97ba02` and `a31d3a13-02c6-4847-8485-05d9b8532724`
- **Owner / Agent:** `Gemini 4 Argon (Antigravity worker)`
- **Worktree:** `/home/mischa/projects/PhysProof/.worktrees/gemini-stacks-modeling-2026-11-07`

## 1. Scope & Owned Paths

1. `NOTICE.md` — Added three separate Apache-2.0 third-party redistribution and attribution rows for `PhysProof/Util/PhysTagAttribute.lean`, `PhysProof/Topology/StacksCoreCover.lean`, and `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean`, naming the original `AxiomMath/Stacks` authors (`Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie`) and citing commits `f8e70c5dd04bfabcb423d5e325461f527c85a5d6` and `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`.
2. `PhysProof/Util/PhysTagAttribute.lean` — Elaborator-level tagging and tier infrastructure adapted from `StacksCore/Tactic/StacksAttribute.lean` and `StacksCore/Tactic/EgaSgaAttribute.lean`:
   - `@[phys_tier kernel_pure]` / `@[phys_tier frontier]` (`applicationTime := .afterCompilation`, checking `Lean.collectAxioms` at registration time when `checkKernelNow = true`), `add_to_phys_tier`, `#phys_tiers?`, `findDeclTier?` (`Option Tier`, no silent default for untagged declarations), and `verify_phys_tier_kernel_pure`.
   - `@[phys_tag "PP-xxxx" "clause"]`, `add_to_phys_tag`, and `#phys_tags?` with compile-time `PP-XXXX` format validation (7 characters: `"PP-"` plus 4 uppercase ASCII letters/digits, rejecting 4-character Stacks Project tags so the two tag spaces cannot be confused). No public `PP-xxxx` IDs are minted yet.
   - `@[lit_ref WORK "LOCATOR" "clause"]`, `add_to_lit_ref`, and `#lit_refs?` for 10 canonical mathematical physics & geometry corpora (`STACKS`, `EGA`, `SGA`, `YM`, `GJ`, `OS`, `SW`, `ITFROMBIT`, `AWARENESS`, `ELEPHANT`) with `validateStacksLocator` for 4-character Columbia Stacks Project locators (EGA/SGA volume numerals are kept as printed, e.g. `EGA IV₂`, `SGA 4, Exp. IV`).
   - Compile-time `#guard` tests for `validateTagString`, `Tier.parse`, and `renderLitLocator`, plus a negative `run_elab` test verifying that `addTier` with `"kernel_pure"` rejects `sorryAx`.
3. `PhysProof/Linter.lean` — Extended compile-time honesty linters modeled on the Tag `0780` entry that stacks.axiommath.ai lists as `wrong` (`StacksFrontier/AlgebraicGeometry/Spaces/Groupoids/QuasicoherentGenerators.lean`: a `Type (u + 1)` witness taken to be the type of all modules, and unused flatness hypotheses `_hs`, `_ht`). Both linters are `@[env_linter disabled]`: they run only when named, as in the two port modules' own `#lint only` lines.
   - `universeBumpWitness` (`hasUniverseBumpTypeWitness`): flags existential theorems (`∃ (T : Sort v), ...`) whose witness domain is a bumped universe sort (`Sort (u + k)` with `k ≥ 2`, i.e. `Type (u + 1)` or higher).
   - `unusedPhysicsHyp` (`findUnusedExplicitPropHyps`): flags completed (`sorry`-free) theorems in `PhysProof.*` with explicit `Prop` hypotheses that are not hygiene-generated anonymous binders (`!decl.userName.hasMacroScopes`), not prefixed with `_`, and do not appear in later binders, the instantiated conclusion type (`instantiateForall ty xs`), or the proof body.
   - Includes `run_elab` regression checks covering positive/negative cases, underscore-prefixed hypotheses, anonymous `(_ : P)` binders, and proof-irrelevant conclusion occurrences (`(⟨0, h₁⟩ : Fin n) = ⟨0, h₂⟩ := rfl`).
4. `PhysProof/Topology/StacksCoreCover.lean` — Pure-kernel Lean `v4.36.0-rc2` port of `AxiomMath/Stacks` (`StacksCore/Topology/*`):
   - `relatively_compact_refinement` (Stacks `09UV`): every open cover of a compact Hausdorff (`T2Space`) space admits an open refinement `V_i` over the same index type with `closure (V i) ⊆ U i`.
   - `refine_open_cover_by_basis` (Stacks `004Q`): every open cover `U = ⋃ i, 𝓤 i` can be refined by elements of any topological basis `ℬ`.
   - `isTopologicalBasis_generateFrom` (Stacks `0D5P` existence) and `TopologicalSpace.IsTopologicalBasis.eq_generateFrom` (Stacks `0D5P` uniqueness).
   - `LocallyCompactSpace` registered on Stacks `0068` via `add_to_lit_ref STACKS "0068"`, plus the companion theorem `IsOpenMap.hasBasis_nhds_isOpen_isCompact` (`@[phys_tier kernel_pure "compact-open nhds push"]`).
   - `@[lit_ref STACKS ...]` / `add_to_lit_ref STACKS ...` bindings for Stacks `005N` (`generalized_tube_lemma`), `08ZZ` (`exists_finite_nonempty_disjoint_clopen_cover`), `0BDS` (`LocallyFinite`), and `005D` (`CompactSpace.iInter_nonempty`).
5. `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean` — Pure-kernel Lean `v4.36.0-rc2` port of `AxiomMath/Stacks` (`StacksCore/Algebra/Homology/*` and `StacksCore/CategoryTheory/Subobject/Limits.lean`):
   - `DoubleComplex C` and `DoubleComplex.equivHomologicalComplex₂` (Stacks `012Y`, `0G6B`, `0G6A`): explicit double complex with commuting squares and its bijection with Mathlib's `HomologicalComplex₂ C (up ℤ) (up ℤ)`.
   - `Ungraded C r₀` and `Ungraded.Hom` (Stacks `011N`): ungraded spectral sequences packaging Mathlib's `CategoryTheory.SpectralSequence` on `ComplexShape.refl Unit`.
   - `ExactCouple C` and `ExactCouple.Hom` (Stacks `011Q`): exact triangles `A ⟶ A ⟶ E ⟶ A` in an arbitrary abelian category `C`.
   - `ExactCouple.d_comp_d`, `kernelSubobject_d_eq_pullback_kernelSubobject`, `kernelSubobject_d_eq_pullback_imageSubobject`, `imageSubobject_d_eq_exists_imageSubobject`, `imageSubobject_d_eq_exists_kernelSubobject`, `ExactCouple.derived`, and `ExactCouple.derivedFunctor : ExactCouple C ⥤ ExactCouple C` (Stacks `011R`).

## 2. Resolution of Ruling `1a 2y 4y 5y 6y` (`7923056f`) and Hold Items (`d9edf635`, `f4b7b45f`, `6b95962c`, `a31d3a13`)

1. **Removed `formalization.yaml` from the branch (`4y`):** Under `4y`, the manifest is generated by Claude's `scripts/generate-formalization-yaml.py` (a separate task) and its output stays local until Mischa says publish; `formalization.yaml` is removed from `gemini/stacks-modeling-2026-11-07`.
2. **Renamed `phys_tier` `"core"` to `kernel_pure` (`1a`, fix 2 of mail `7923056f`):** Replaced `Tier.core` with `Tier.kernelPure` (`"kernel_pure"` / `"kernel-pure"`), `verify_phys_tier_core` with `verify_phys_tier_kernel_pure`, and `classifyDeclTier` with `findDeclTier? : Environment → Name → Option Tier`. Added a compile-time `run_elab` negative test verifying that `addTier` with `"kernel_pure"` rejects `sorryAx`.
3. **Separated `@[phys_tag]` (`PP-xxxx`) from Columbia Stacks Project tags and minted no public `PP-xxxx` IDs yet:** `validateTagString` enforces `PP-XXXX` (7 chars) and rejects 4-character Stacks tags (`#guard (validateTagString "09UV").isOk == false`). Removed `@[phys_tag]` and `add_to_phys_tag` calls from `StacksCoreCover.lean` and `StacksCoreSpectralSequence.lean`, keeping `@[lit_ref STACKS ...]` / `@[lit_ref SGA ...]` and `add_to_lit_ref STACKS ...`.
4. **Upstream author attribution & per-file `NOTICE.md` rows:** Named the original authors (`Kenny Lau, Brian Nugent, Ashvin A. Swaminathan, Yunzhou Xie`), dropped `"All rights reserved"`, and recorded three separate `NOTICE.md` rows for `PhysProof/Util/PhysTagAttribute.lean`, `PhysProof/Topology/StacksCoreCover.lean`, and `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean`.
5. **All 7 prior hold repairs preserved:** Toy erratum removed; Massey (1952) DOI `10.2307/1969805`; redundant subobject wrappers replaced with Mathlib's `Subobject.exists_mk_eq_imageSubobject` and `Subobject.pullback_kernelSubobject`; `IsOpenMap.hasBasis_nhds_isOpen_isCompact` untagged from `0068`; `import Lean.Elab.Command` and no async `addDocStringCore` in `PhysTagAttribute.lean`; and `Linter.lean` fixes (`!decl.userName.hasMacroScopes`, `concl.containsFVar`, and the Tag `0780` attribution; the earlier `DescentPreserveProperties.lean` / Tag `09Y8` citation does not exist upstream and is removed).

## 3. Validation Evidence

All four Lean targets were freshly built (`Built ...`) and verified with `LAKE_NO_EMIT=1 bash scripts/lake-build.sh`:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh \
  PhysProof.Util.PhysTagAttribute \
  PhysProof.Linter \
  PhysProof.Topology.StacksCoreCover \
  PhysProof.CategoryTheory.StacksCoreSpectralSequence
```

- **Raw Build Log:** `META/gemini-stacks-modeling-2026-11-07/build.log`
- **Source Hashes Receipt:** `META/gemini-stacks-modeling-2026-11-07/source-hashes.json`
- **Exit Code:** `0` (`Build completed successfully (2801 jobs)`)
- **Axiom & Kernel Purity:**
  - `verify_phys_tier_kernel_pure` passed in both `PhysProof.Topology.StacksCoreCover` (4 `kernel_pure` declarations) and `PhysProof.CategoryTheory.StacksCoreSpectralSequence` (73 `kernel_pure` declarations).
  - Negative `run_elab` test in `PhysProof/Util/PhysTagAttribute.lean` confirmed that `addTier` with `kernel_pure` rejects `sorryAx`.
  - `assert_pure_kernel` passed on the 4 declarations at `StacksCoreCover.lean:243-246` and the 11 at `StacksCoreSpectralSequence.lean:800-810`. A `Lean.collectAxioms` inventory of every constant in the four modules (240 + 32 + 8 + 260) finds only `propext`, `Classical.choice` and `Quot.sound`, and no declared axioms.
- **Linter Suite:**
  - `#lint only vacuousDecl sorryInDef barePropField universeBumpWitness unusedPhysicsHyp` passed with 0 errors across all declarations in both new modules (`4 declarations` in `StacksCoreCover.lean`, `149 declarations` in `StacksCoreSpectralSequence.lean`).
  - Zero `longLine` or style warnings across all 4 built modules.
- **Linter coverage:** the root gate (`#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof`) does not run the two new linters, and with `@[env_linter disabled]` neither does `scripts/run-lint.sh` (default set stays at 19). Run by name over main 2111aff66's tree they report 59 findings, all `unusedPhysicsHyp`; at least 3 are false positives from statements wrapped in a `def` (e.g. `PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`). Enabling them by default is Mischa's call.

## 4. Integrator Handoff & Requests

- **Integrator paths requested at integration:**
  Please add the three new modules to `PhysProof.lean`:
  ```lean
  import PhysProof.Util.PhysTagAttribute
  import PhysProof.Topology.StacksCoreCover
  import PhysProof.CategoryTheory.StacksCoreSpectralSequence
  ```
- **Preserved statements:** All existing declarations, docstrings, and comments in `PhysProof/Linter.lean` are preserved verbatim.
