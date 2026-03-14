# Codebase Concerns

**Analysis Date:** 2026-03-14

## Tech Debt

**Duplicate Scripts at Root vs `scripts/`:**
- Issue: 6 scripts exist both at project root AND under `scripts/`, with diverging contents. Root-level `sorry-scan.sh`, `start-session.sh`, `next-target.py`, `update-sorry.py`, `lean-oracle.sh`, `update-claude-context.sh` are older copies. Root `end-session.sh` is a thin wrapper that delegates to `scripts/end-session.sh`, but the others are stale duplicates.
- Files: `/sorry-scan.sh`, `/start-session.sh`, `/next-target.py`, `/update-sorry.py`, `/lean-oracle.sh`, `/update-claude-context.sh` (root copies); corresponding canonical versions in `scripts/`
- Impact: Confusion about which script to run; `Makefile` correctly references `scripts/` but root copies may be invoked directly by mistake, producing stale/wrong output.
- Fix approach: Delete root-level duplicates except `end-session.sh` (which is a legitimate thin wrapper). Or consolidate `end-session.sh` into `scripts/` too.
- Severity: **Minor**

**`import Mathlib` Used as Blanket Import in 28 of 35 Lean Files:**
- Issue: 28 out of 35 `.lean` files use `import Mathlib` (the entire Mathlib library) instead of narrowing to specific modules. Only the 7 files in `Analysis/UnboundedOperator/` use targeted imports like `import Mathlib.Analysis.InnerProductSpace.Basic`. The blanket import works but is ~60s slower per file and masks actual dependencies.
- Files: All files under `PhysProof/Foundations/`, `PhysProof/Geometry/`, `PhysProof/Algebra/`, `PhysProof/Physics/`, `PhysProof/Targets/`
- Impact: Slower `lake build` iteration on individual files (~60s overhead per file). Makes dependency tracking impossible. When these files eventually need standalone compilation or Mathlib PR extraction, the real imports must be discovered.
- Fix approach: Replace `import Mathlib` with targeted imports. Use `lake env lean` to identify which Mathlib modules are actually needed. The `Analysis/UnboundedOperator/` files already demonstrate the correct pattern.
- Severity: **Moderate** (impacts developer velocity significantly during proof sessions)

**Placeholder `True` Types in Skeleton Files:**
- Issue: 13 definitions and theorem statements use `True` as a stand-in for proper types. For example, `WightmanAxioms.lean` has `covariance : True` and `locality : True` for critical axioms W6 and W7. `Connection.lean` has `equivariant : True`, `is_horizontal : True`, and `smooth : True`. These are not typed `sorry`s (which preserve the correct type signature) -- they are type-incorrect placeholders that will require signature changes when filled in.
- Files: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (lines 126, 128), `PhysProof/Geometry/FiberBundle/Connection.lean` (lines 77, 98, 167), `PhysProof/Geometry/FiberBundle/Curvature.lean` (lines 56, 58, 60), `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` (lines 117, 126), `PhysProof/Algebra/LieGroup/CompactSimple.lean` (line 65), `PhysProof/Algebra/LieGroup/Representations.lean` (line 39), `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (line 118)
- Impact: These placeholders silently make theorems trivially true. Any downstream code depending on these axioms (e.g., `covariance`, `locality`) is vacuously correct. When the real types are filled in, downstream proofs will break. This is different from `sorry` in a correctly-typed definition, which at least validates the type signature.
- Fix approach: Replace `True` with the correct type signature (even if the proof/construction is `sorry`). The CLAUDE.md principle "Typed `sorry` is a feature" should apply here -- the correct Prop statement matters even if unproved.
- Severity: **Critical** (violates the project's core principle that type signatures are the scientific contribution)

**Placeholder `sorry` Return Types:**
- Issue: Several definitions use `sorry` as the return TYPE (not just the implementation). For example, `localFieldStrength` returns `sorry` (line 146 of Curvature.lean), `covariantExteriorDerivative` returns `sorry` (line 180 of Curvature.lean), `PoincareCover` is defined as `sorry` (line 83 of WightmanAxioms.lean). These make the type system unable to catch errors in downstream consumers.
- Files: `PhysProof/Geometry/FiberBundle/Curvature.lean` (lines 146, 180), `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (line 83)
- Impact: Downstream code that uses these types will compile via `sorry` cascades but provides no type-level guarantees. The CLAUDE.md warns about this: "A `sorry` in a type can cause downstream cascade failures."
- Fix approach: Define the return types explicitly (e.g., `LieAlgValued2Form G M`, `LieAlgValued3Form G P`, a proper semidirect product type for `PoincareCover`). The implementation can remain `sorry`.
- Severity: **Critical**

**`LieAlgebraOf` Placeholder Type:**
- Issue: `PhysProof/Geometry/FiberBundle/Connection.lean` defines `LieAlgebraOf G` as a structure with `coords : ℕ → ℝ` (line 56-58). This is a placeholder that doesn't represent the actual Lie algebra (which should be the tangent space at the identity of G, equipped with the Lie bracket). The TODO comment acknowledges this: "Replace with `TangentSpace I (1 : G)` once `SmoothManifoldWithCorners` is set up."
- Files: `PhysProof/Geometry/FiberBundle/Connection.lean` (lines 52-58), used throughout `Connection.lean` and `Curvature.lean`
- Impact: The placeholder makes the connection form and curvature definitions mathematically meaningless -- a `ℕ → ℝ` valued form is not a Lie-algebra-valued form. All downstream gauge theory (Yang-Mills action, field equations, Bianchi identity) inherits this incorrectness.
- Fix approach: Either use `Fin (n²-1) → ℝ` with explicit dimension, or define via the Lie algebra structure from Mathlib (`LieAlgebra`), or defer to Phase 2.5/2.7 prerequisites.
- Severity: **Moderate** (all geometry track is skeleton anyway)

**`TangentData` Placeholder Type:**
- Issue: `TangentData P` (line 63-67 of Connection.lean) is a placeholder with `coords : ℕ → ℝ`, not connected to any differential-geometric tangent space. All differential forms, curvature, parallel transport, and holonomy definitions depend on this type.
- Files: `PhysProof/Geometry/FiberBundle/Connection.lean` (lines 60-67), used in `Curvature.lean`
- Impact: Same as `LieAlgebraOf` -- makes the entire geometry track type-theoretically vacuous.
- Fix approach: Define using Mathlib's `TangentSpace` once manifold structure is available, or use a minimal correct abstraction.
- Severity: **Moderate**

**`Hille-Yosida` and `Lumer-Phillips` Theorem Statements Have `sorry` in Types:**
- Issue: Both theorem statements in `Semigroup.lean` (lines 154, 181) use `sorry` in the type expression `A.toFun sorry` to convert between generator domains and the operator A's domain. This is not just a proof gap -- the statement itself is not well-typed without the sorry.
- Files: `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` (lines 154, 181)
- Impact: The theorems cannot be correctly stated until the domain relationship between the generator and operator A is formalized.
- Fix approach: Express the isomorphism between generator domain and A's domain explicitly, or state the theorem differently (e.g., using graph equality rather than pointwise equality).
- Severity: **Moderate**

**`C0Semigroup.generator` Has `sorry` in Domain Definition:**
- Issue: The domain carrier of `C0Semigroup.generator` uses `S.T ⟨t, sorry⟩` (line 99 of Semigroup.lean), providing `sorry` for the proof that `t ≥ 0`. This is inside a limit expression (`nhdsWithin 0 (Set.Ioi 0)`), so the sorry is in a dependent type position within the domain definition itself.
- Files: `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` (line 99)
- Impact: The generator definition is not well-formed. The domain predicate depends on a sorry'd proof obligation.
- Fix approach: Add a hypothesis that extracts the nonneg proof from the filter, or restructure to avoid the dependent sorry.
- Severity: **Moderate**

**Dashboard Worker is a 2728-line Monolith:**
- Issue: `dashboard/src/index.js` is a single 2728-line Cloudflare Worker containing all API routes, all HTML views (dependency graph, live feed), all CSS, and all client-side JavaScript inlined as template literals. This is difficult to maintain, test, or extend.
- Files: `dashboard/src/index.js`
- Impact: Any dashboard change requires editing a 2700-line file. No test coverage. No separation of concerns.
- Fix approach: Split into modules (routes, views, styles) using Cloudflare Worker module syntax. Add a build step with esbuild or similar.
- Severity: **Minor** (dashboard is auxiliary tooling, not core product)

**Compressed Tarball in Repo:**
- Issue: `dashboard-v2.tar.gz` (a compressed archive) and `physproof-tooling.tar.gz` are committed to the repository.
- Files: `/dashboard-v2.tar.gz`, `/physproof-tooling.tar.gz`
- Impact: Bloats the repository with binary files. Git cannot diff or merge binary files. The actual dashboard source already exists in `dashboard/src/`.
- Fix approach: Remove both tarballs from the repository. Add `*.tar.gz` to `.gitignore`.
- Severity: **Minor**

## Known Bugs

**`resolventSet_isOpen` Has 2 Remaining `sorry`s in Proven Structure:**
- Symptoms: The theorem `resolventSet_isOpen` in `Spectrum.lean` is structurally complete but contains 2 `sorry` gaps: one for the degenerate case (line 558) and one for the injectivity fixed-point argument (line 630).
- Files: `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` (lines 558, 630)
- Trigger: The degenerate case (`‖R₀‖ = 0`) implies H is trivial but the sorry just assumes all points are in the resolvent set. The injectivity gap at line 630 needs to show `↑(a-b) = S(↑(a-b))` from the chain `↑(a-b) = ↑xab = R₀(shift z₀ (a-b)) = R₀((w-z₀)•↑(a-b)) = S(↑(a-b))`.
- Workaround: The key mathematical content is correct; these are Lean plumbing gaps.

**`spectrum_eq_union` Has 1 `sorry` Gap:**
- Symptoms: Line 131 of `Spectrum.lean` contains a sorry for showing that bijective + injective + dense range implies bounded inverse (closed graph theorem application).
- Files: `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` (line 131)
- Trigger: For general unbounded operators, bijectivity alone doesn't give bounded inverse. The proof needs the closed graph theorem (which requires T to be closed).
- Workaround: Adding `T.IsClosed` hypothesis would resolve this but changes the theorem's generality.

## Security Considerations

**Cloudflare Account ID and KV Namespace ID Hardcoded:**
- Risk: `deploy-dashboard.sh` (lines 16-19) hardcodes the Cloudflare account ID (`0e9177e2217d7e43ef702b28ef906314`), KV namespace ID (`3997ceb3dec04d4b87bfbaaa20262a23`), worker name, and email address. While not secret per se (they are identifiers, not auth tokens), exposing them in a public repo enables targeted API abuse if combined with leaked credentials.
- Files: `scripts/deploy-dashboard.sh` (lines 16-19)
- Current mitigation: The actual API key is fetched from 1Password at runtime (`op read`). The script correctly uses `--resolve` for DNS and redacts API keys from error output.
- Recommendations: Move identifiers to `.env` or environment variables. The deploy script already reads `.env` for other values.
- Severity: **Minor**

**`.env` File Exists (Correctly Git-Ignored):**
- Risk: `.env` exists and is correctly listed in `.gitignore`. Contains `PHYSPROOF_DASH_URL` and `PHYSPROOF_SYNC_KEY`.
- Files: `/.env`
- Current mitigation: `.gitignore` includes `.env`. Scripts check for HTTPS before sending sync keys.
- Recommendations: Current setup is adequate.
- Severity: **None** (properly handled)

**CORS Wildcard on Dashboard API:**
- Risk: `dashboard/src/index.js` (line 23) sets `Access-Control-Allow-Origin: *`. Any website can make authenticated requests to the sync API if it has the sync key.
- Files: `dashboard/src/index.js` (line 23)
- Current mitigation: Write endpoints require `X-Sync-Key` header. Read endpoints are intentionally public.
- Recommendations: Consider restricting CORS to specific origins if the sync key is ever exposed.
- Severity: **Minor**

**`emit.sh` Sources `.env` via `export $(grep -v '^#' .env | xargs)`:**
- Risk: This pattern is fragile with values containing spaces or special characters. Could also export unexpected variables if `.env` contains malformed lines.
- Files: `scripts/emit.sh` (line 25), `scripts/push-dashboard.sh` (line 17)
- Current mitigation: The `.env` file is simple and controlled.
- Recommendations: Use `source .env` with proper quoting, or use `dotenv` tooling.
- Severity: **Minor**

## Performance Bottlenecks

**`import Mathlib` in 28 Files:**
- Problem: Each file with `import Mathlib` imports the entire Mathlib library (~60s overhead during `lake env lean` single-file checks). Files with targeted imports (the `Analysis/UnboundedOperator/` cluster) are substantially faster to iterate on.
- Files: All 28 files listed in the Tech Debt section above.
- Cause: Convenience import used during initial skeleton phase, never narrowed.
- Improvement path: Replace with targeted imports. The `Analysis/UnboundedOperator/Basic.lean` pattern (3 specific imports) is the model.
- Severity: **Moderate** (directly impacts proof session productivity)

**`lake build` Runs 8167 Jobs:**
- Problem: Full build processes 8167 jobs (mostly Mathlib). Even with cached oleans, incremental builds touching core files can take minutes.
- Cause: Mathlib dependency is inherently large.
- Improvement path: Use `lake build PhysProof.Module.Name` for targeted builds during iteration (already documented in CLAUDE.md). Consider splitting the project into sub-libraries if it grows.
- Severity: **Minor** (cached builds are fast)

## Fragile Areas

**`WightmanTheory` Structure:**
- Files: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (lines 103-128)
- Why fragile: The `WightmanTheory` structure depends on `PoincareCover` (which is `sorry`), `SchwartzSpace4`, and uses bounded operators `H →L[ℂ] H` for field operators (axiom W4) instead of unbounded operator-valued distributions. The structure will require significant refactoring when:
  1. `PoincareCover` gets a real type (Phase 2.5)
  2. Field operators become unbounded (Phase 2.7)
  3. `covariance` and `locality` get real types instead of `True`
- Safe modification: Do not add new downstream consumers of `WightmanTheory` until the structure is stabilized. Work on prerequisites (Poincare group, OVD type) first.
- Test coverage: No test files exist for any module.

**`UnboundedOperator.adjointDomain` / `adjoint` Definition Chain:**
- Files: `PhysProof/Analysis/UnboundedOperator/Adjoint.lean` (lines 68-148)
- Why fragile: The adjoint domain definition uses `Exists.choose` to extract the Riesz representative, making proofs about adjoint values depend on `Dense.eq_of_inner_left` for uniqueness. The `adjoint.domain_dense` proof contains a sorry (line 119) that blocks the full adjoint operator. Any change to the adjoint domain definition cascades through `IsSelfAdjoint`, `spectrum_real`, and all spectral theory.
- Safe modification: Do not change the `adjointDomain` carrier definition. Focus on filling the `domain_dense` sorry (requires `WithLp 2` plumbing for product Hilbert spaces).
- Test coverage: None.

**Sorry-Scan Block Comment Detection:**
- Files: `scripts/sorry-scan.sh` (lines 58-79)
- Why fragile: The Python scanner for `sorry` tokens uses a simplistic block comment tracker that toggles on `/-` and `-/` within a single line. Nested block comments (`/- ... /- ... -/ ... -/`) will cause incorrect toggling. Lean4 supports nested block comments.
- Safe modification: Implement a proper nesting counter.
- Test coverage: None.

## Scaling Limits

**KV-Based Dashboard Storage:**
- Current capacity: Cloudflare KV with 25MB value limit. Payload size warnings at 512KB, hard fail at 2MB.
- Limit: As sorry count history grows and session journals accumulate, the bulk sync payload will approach limits. Currently ~114KB for `.sorry-db`.
- Scaling path: Paginate session journal pushes. Archive old history entries. Consider D1 (Cloudflare SQL) if KV limits become an issue.

**Single-File Dashboard Worker:**
- Current capacity: 2728 lines in one file, served as a Cloudflare Worker.
- Limit: Cloudflare Workers have a 10MB bundled script limit. At 2728 lines of JS with inlined HTML/CSS, this is well within limits but maintenance is poor.
- Scaling path: Split into modules, use a build step.

## Dependencies at Risk

**Lean4 v4.29.0-rc6 (Release Candidate):**
- Risk: The project pins to a release candidate (`v4.29.0-rc6`) which may have breaking changes before the stable `v4.29.0` release. Mathlib tracks Lean4 releases closely, so a version mismatch could break the build.
- Impact: Build failure if Lean4 or Mathlib changes incompatibly.
- Migration plan: Update `lean-toolchain` and `lakefile.toml` when stable `v4.29.0` releases. Run `lake update && lake exe cache get && lake build` to verify.
- Severity: **Moderate**

**Mathlib v4.29.0-rc6:**
- Risk: Mathlib is a fast-moving target. API renames, deprecations, and restructurings happen frequently. The project already documents several API changes in CLAUDE.md accumulated lessons (e.g., `SmoothManifoldWithCorners` -> `IsManifold`, `TopologicalGroup` -> `IsTopologicalGroup`).
- Impact: Future Mathlib updates may break existing proofs. The 28 files using `import Mathlib` are especially vulnerable since they could import removed or renamed modules.
- Migration plan: Pin to specific Mathlib version (already done). Update incrementally with `lake update`. Keep accumulated lessons in CLAUDE.md up to date.
- Severity: **Moderate**

## Missing Critical Features

**No Test Files:**
- Problem: CLAUDE.md specifies a testing pattern ("For every file `Foo.lean`, create `Test/FooTest.lean`") but no test files exist anywhere in the project. Zero `#check` test files, zero `example` verification files.
- Blocks: Cannot verify that type signatures are correct without building the full project. Cannot regression-test proven theorems when Mathlib updates.
- Severity: **Moderate**

**No CI Integration for Lean Builds:**
- Problem: GitHub Actions workflows exist (`lean_action_ci.yml`, `update.yml`, `create-release.yml`) but the project is hosted on a self-hosted Forgejo instance (per user's global CLAUDE.md), not GitHub. The CI files may be stale or unused.
- Blocks: No automated verification that the project builds on each commit.
- Severity: **Minor**

**No `LICENSE` File:**
- Problem: The copyright headers reference "Apache 2.0 license as described in the file LICENSE" but no `LICENSE` file exists in the repository root.
- Files: All `.lean` files reference it in their copyright headers.
- Blocks: License terms are ambiguous.
- Severity: **Minor**

## Test Coverage Gaps

**Zero Test Coverage:**
- What's not tested: The entire codebase has zero test files. No `#check` verification files, no `example` sanity checks in separate test files, no CI-driven test suite.
- Files: All 35 `.lean` files under `PhysProof/`
- Risk: Regressions when updating Mathlib or refactoring definitions. Type signature correctness is only verified by `lake build` succeeding (which accepts `sorry`).
- Priority: **High** -- At minimum, create test files for the proven theorems (`spectrum_real`, `resolvent_identity`, `IsSelfAdjoint.isSymmetric`, etc.) to guard against regressions.

**Proved Theorems Not Guarded Against Regression:**
- What's not tested: 4 sorry entries are marked "done" in `.sorry-db`, and ~20 sorry tokens have been eliminated across 13 sessions. These proven results have no regression tests.
- Files: `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` (proven: `spectrum_real`, `resolvent_identity`, `spectrum_eq_union`, `residualSpectrum_empty_of_isSelfAdjoint`, and supporting lemmas), `PhysProof/Analysis/UnboundedOperator/Adjoint.lean` (proven: `IsSelfAdjoint.isClosable`), `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` (proven: 9 sorrys including group instances)
- Risk: A Mathlib update could silently break proven theorems. `lake build` would still succeed if someone accidentally reintroduces a `sorry`.
- Priority: **High**

## Incomplete Features

**Phase 1.5 (PVM Bridge) Not Started:**
- Issue: The bounded spectral theorem / PVM bridge (Phase 1.5) is a critical dependency for Phase 1D (spectral theorem for unbounded operators). It requires building projection-valued measures from Mathlib's CFC. The phase is described in CLAUDE.md but no code exists.
- Impact: Blocks the spectral theorem, which blocks Stone's theorem, which blocks the Wightman axiom verification (Phase 3-4).
- Files: Would go in `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (which exists but only has the PVM/spectral-measure structures, not the CFC bridge).

**Phase 2.5 (Poincare Group) Not Started:**
- Issue: The Poincare group is defined as a simple structure with `translation` and `lorentz` fields but no group instance, no semidirect product structure, and no unitary representations. The TODO at line 77 of `WightmanAxioms.lean` acknowledges this.
- Impact: Blocks Wightman axiom W2 (Poincare covariance) from having a real implementation.

**Phase 2.7 (Operator-Valued Distributions) Not Started:**
- Issue: Wightman axiom W4 currently uses bounded operators `H →L[ℂ] H` for field operators, but physical field operators are unbounded. No operator-valued distribution type exists.
- Impact: The `WightmanTheory` structure is physically incorrect for interacting theories.

---

*Concerns audit: 2026-03-14*
