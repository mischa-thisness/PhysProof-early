# Evidence Receipt: Stacks-Modeled Architecture & Pure-Kernel Ports for PhysProof

- **Task ID:** `gemini-stacks-modeling-2026-11-07` (companion claim `gemini-stacks-notice-2026-11-09` for `NOTICE.md`)
- **Branch:** `gemini/stacks-modeling-2026-11-07`
- **Base Commit (`origin/main`):** `ef1273f8925a327a336a40fbf26621847334c5a2`
- **Previous Submitted Commit:** `ebca18b57754948d5bb9f5fbbc8db743aa6506d5`
- **Owner / Agent:** `Gemini 4 Argon (Antigravity worker)`
- **Worktree:** `/home/mischa/projects/PhysProof/.worktrees/gemini-stacks-modeling-2026-11-07`

## 1. Scope & Owned Paths

1. `NOTICE.md` — Added the Apache-2.0 third-party redistribution and attribution entry for `AxiomMath/Stacks` (`StacksCore/Topology/*`, `StacksCore/Algebra/Homology/*`, `StacksCore/CategoryTheory/Subobject/Limits.lean`, `StacksCore/Tactic/StacksAttribute.lean`, and `StacksCore/Tactic/EgaSgaAttribute.lean`) at commits `f8e70c5dd04bfabcb423d5e325461f527c85a5d6` and `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`.
2. `formalization.yaml` — Root formalization metadata strictly conforming to the `mathlib-initiative/formalization.yaml` `v0.4` JSON Schema (`errors: 0`), recording `review.status: "agent-reviewed"`, honest project status (`open sorry`s and project axioms), `related_formalizations` for `AxiomMath/Stacks`, and 1-to-1 `alignment.statements` matching `#phys_tags?` across Tags `09UV`, `004Q`, `0D5P`, `0068`, `005N`, `08ZZ`, `0BDS`, `005D`, `012Y`, `0G6B`, `0G6A`, `011N`, `011Q`, and `011R`.
3. `PhysProof/Util/PhysTagAttribute.lean` — Elaborator-level tagging and tier infrastructure adapted from `StacksCore/Tactic/StacksAttribute.lean` and `StacksCore/Tactic/EgaSgaAttribute.lean`:
   - `@[phys_tier core]` / `@[phys_tier frontier]` (`applicationTime := .afterCompilation`, checking `Lean.collectAxioms` at registration time when `checkKernel = true`), `add_to_phys_tier`, `#phys_tiers?`, `findDeclTier?` (`Option Tier`), and `verify_phys_tier_core`.
   - `@[phys_tag TAG "clause"]`, `add_to_phys_tag`, and `#phys_tags?` with compile-time 4-character alphanumeric validation (`0–9`, `A–Z`), `maxCommentLength := 24`, and `SimplePersistentEnvExtension`.
   - `@[lit_ref WORK "LOCATOR" "clause"]`, `add_to_lit_ref`, and `#lit_refs?` for 10 canonical mathematical physics & geometry corpora (`STACKS`, `EGA`, `SGA`, `YM`, `GJ`, `OS`, `SW`, `ITFROMBIT`, `AWARENESS`, `ELEPHANT`) with Roman-to-Arabic volume normalization (`IV` → `4`, `XVII` → `17`).
4. `PhysProof/Linter.lean` — Extended compile-time honesty linters modeled on Stacks' post-hoc review catches (`QuasicoherentGenerators.lean` Tag `0780` and `DescentPreserveProperties.lean` Tag `09Y8`):
   - `universeBumpWitness` (`hasUniverseBumpTypeWitness`): flags existential theorems (`∃ (T : Sort v), ...`) whose witness domain is a bumped universe sort (`Sort (u + k)` with `k ≥ 2`, i.e. `Type (u + 1)` or higher).
   - `unusedPhysicsHyp` (`findUnusedExplicitPropHyps`): flags completed (`sorry`-free) theorems in `PhysProof.*` with explicit `Prop` hypotheses that are not hygiene-generated anonymous binders (`!decl.userName.hasMacroScopes`), not prefixed with `_`, and do not appear in later binders, the instantiated conclusion type (`instantiateForall ty xs`), or the proof body.
   - Includes `run_elab` regression checks covering positive/negative cases, underscore-prefixed hypotheses, anonymous `(_ : P)` binders, and proof-irrelevant conclusion occurrences (`(⟨0, h₁⟩ : Fin n) = ⟨0, h₂⟩ := rfl`).
5. `PhysProof/Topology/StacksCoreCover.lean` — Pure-kernel Lean `v4.36.0-rc2` port of `AxiomMath/Stacks` (`StacksCore/Topology/*`):
   - `relatively_compact_refinement` (Stacks `09UV`): every open cover of a compact Hausdorff (`T2Space`) space admits an open refinement `V_i` over the same index type with `closure (V i) ⊆ U i`.
   - `refine_open_cover_by_basis` (Stacks `004Q`): every open cover `U = ⋃ i, 𝓤 i` can be refined by elements of any topological basis `ℬ`.
   - `isTopologicalBasis_generateFrom` (Stacks `0D5P` existence) and `TopologicalSpace.IsTopologicalBasis.eq_generateFrom` (Stacks `0D5P` uniqueness).
   - `LocallyCompactSpace` registered on Stacks `0068`, plus the companion theorem `IsOpenMap.hasBasis_nhds_isOpen_isCompact` (`@[phys_tier core]`).
   - `@[phys_tag]` / `@[lit_ref]` bindings for Stacks `005N` (`generalized_tube_lemma`), `08ZZ` (`exists_finite_nonempty_disjoint_clopen_cover`), `0BDS` (`LocallyFinite`), and `005D` (`CompactSpace.iInter_nonempty`).
6. `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean` — Pure-kernel Lean `v4.36.0-rc2` port of `AxiomMath/Stacks` (`StacksCore/Algebra/Homology/*` and `StacksCore/CategoryTheory/Subobject/Limits.lean`):
   - `DoubleComplex C` and `DoubleComplex.equivHomologicalComplex₂` (Stacks `012Y`, `0G6B`, `0G6A`): explicit double complex with commuting squares and its bijection with Mathlib's `HomologicalComplex₂ C (up ℤ) (up ℤ)`.
   - `Ungraded C r₀` and `Ungraded.Hom` (Stacks `011N`): ungraded spectral sequences packaging Mathlib's `CategoryTheory.SpectralSequence` on `ComplexShape.refl Unit`.
   - `ExactCouple C` and `ExactCouple.Hom` (Stacks `011Q`): exact triangles `A ⟶ A ⟶ E ⟶ A` in an arbitrary abelian category `C`.
   - `ExactCouple.d_comp_d`, `kernelSubobject_d_eq_pullback_kernelSubobject`, `kernelSubobject_d_eq_pullback_imageSubobject`, `imageSubobject_d_eq_exists_imageSubobject`, `imageSubobject_d_eq_exists_kernelSubobject`, `ExactCouple.derived`, and `ExactCouple.derivedFunctor : ExactCouple C ⥤ ExactCouple C` (Stacks `011R`).

## 2. Resolution of Integrator & Peer Review Hold Items (`d9edf635` & `f4b7b45f`)

1. **Removed toy erratum (`PhysProof.Tag.Examples.unbounded_correlator_positivity_erratum`):** Deleted from `PhysProof/Topology/StacksCoreCover.lean` and `formalization.yaml`.
2. **`formalization.yaml` strict `v0.4` schema compliance (`errors: 0`):** Validated against `mathlib-initiative/formalization.yaml` `v0.4` schema; uses `review.status: "agent-reviewed"`, reconciles `f8e70c5dd04bfabcb423d5e325461f527c85a5d6` and `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`, and matches `#phys_tags?` 1-to-1 (including `0G6B` and `0G6A`, and mapping `0068` solely to `LocallyCompactSpace`).
3. **Apache-2.0 attribution & `NOTICE.md`:** Added `AxiomMath/Stacks` row to `NOTICE.md` and updated headers in `PhysTagAttribute.lean`, `StacksCoreCover.lean`, and `StacksCoreSpectralSequence.lean` to CC0-1.0 with Apache-2.0 attribution referencing `NOTICE.md`.
4. **`StacksCoreSpectralSequence.lean` fixes:** Corrected Massey (1952) DOI to `10.2307/1969805` and replaced redundant wrappers `subobject_exists_mk_eq_imageSubobject` and `subobject_pullback_kernelSubobject` with Mathlib's `Subobject.exists_mk_eq_imageSubobject` and `Subobject.pullback_kernelSubobject`.
5. **`StacksCoreCover.lean` Tag `0068` alignment:** Removed `@[phys_tag "0068"]` and `@[lit_ref STACKS "0068"]` from `IsOpenMap.hasBasis_nhds_isOpen_isCompact`, keeping `@[phys_tier core "compact-open nhds push"]`.
6. **`PhysTagAttribute.lean` fixes:** Changed `import Lean` to `import Lean.Elab.Command`, removed ineffective async `addDocStringCore` calls, set `physTierAttr` to `applicationTime := .afterCompilation` with compile-time `checkPureKernelDecl`, and replaced `classifyDeclTier` with `findDeclTier? : Environment → Name → Option Tier`.
7. **`PhysProof/Linter.lean` fixes:** Updated `findUnusedExplicitPropHyps` to check `!decl.userName.hasMacroScopes` and `concl.containsFVar x.fvarId!` (via `instantiateForall ty xs`), added two-sided `run_elab` tests for anonymous `_` binders and conclusion-used proof-irrelevant hypotheses, and distinguished Stacks Tag `0780` (`QuasicoherentGenerators.lean` bumped-universe self-indexing witness) from Tag `09Y8` (`DescentPreserveProperties.lean` unused domain hypotheses).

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
  - `verify_phys_tier_core` passed in both `PhysProof.Topology.StacksCoreCover` (4 Core declarations) and `PhysProof.CategoryTheory.StacksCoreSpectralSequence` (73 Core declarations).
  - `assert_pure_kernel` passed on all top-level theorems and definitions (`propext`, `Classical.choice`, `Quot.sound` only; zero `sorryAx`, zero custom axioms).
- **Linter Suite:**
  - `#lint only vacuousDecl sorryInDef barePropField universeBumpWitness unusedPhysicsHyp` passed with 0 errors across all declarations in both new modules (`4 declarations` in `StacksCoreCover.lean`, `149 declarations` in `StacksCoreSpectralSequence.lean`).
  - Zero `longLine` or style warnings across all 4 built modules.

## 4. Integrator Handoff & Requests

- **Integrator paths requested at integration:**
  Please add the three new modules to `PhysProof.lean`:
  ```lean
  import PhysProof.Util.PhysTagAttribute
  import PhysProof.Topology.StacksCoreCover
  import PhysProof.CategoryTheory.StacksCoreSpectralSequence
  ```
- **Preserved statements:** All existing declarations, docstrings, and comments in `PhysProof/Linter.lean` are preserved verbatim.
