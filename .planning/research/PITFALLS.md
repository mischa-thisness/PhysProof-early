# Domain Pitfalls: Lean4 Proof Integrity Auditing Tooling

**Domain:** Building and deploying proof auditing tools for a Lean4 + Mathlib library
**Researched:** 2026-03-17

## Critical Pitfalls

Mistakes that cause the audit tools themselves to miss real issues or produce false results.

### Pitfall 1: `#print axioms` Does Not Catch Sorry'd Types

**What goes wrong:** `#print axioms my_theorem` shows `sorryAx` only when sorry appears in the proof term. A theorem quantifying over elements of a sorry'd type (`def BoseFockSpace : Type := sorry`) will NOT show `sorryAx` -- even though the type is phantom and the theorem is vacuously true (no inhabitant exists).

**Why it happens:** `#print axioms` traces axioms used in the *proof value*. A sorry'd type has `sorryAx` in its *definition*, but a theorem `theorem foo (x : BoseFockSpace h) : P x` does not use `sorryAx` in its own proof. It just has a hypothesis of an uninhabited type, making it vacuously true.

**Consequences:** Any audit relying solely on `#print axioms` or `Lean.collectAxioms` will miss the most dangerous form of sorry contamination -- phantom types where everything about them is vacuously true.

**Prevention:**
1. Never rely solely on `#print axioms` for audit completeness
2. Build a separate scan for sorry'd type definitions: every `def` or `abbrev` returning `Type`/`Sort`/`Prop` that has sorry in its value
3. For each sorry'd type, trace all declarations that mention it -- these are all potentially vacuous
4. Use `#print opaques` (Batteries) as a supplement -- it catches computationally-relevant opaque definitions

**Detection:** `Expr.hasSorry` applied to `ConstantInfo.value?` for `defnInfo` with `isProp`-negative return types.

### Pitfall 2: Custom `@[env_linter]` Runs Only on Current Module

**What goes wrong:** `@[env_linter]` linters run on declarations in the current file/module only when that module is elaborated. If you define a linter in `PhysProof/Lint/VacuousProof.lean` and import it in `PhysProof/Analysis/SpectralTheorem.lean`, the linter runs on SpectralTheorem's declarations. But it does NOT retroactively run on files that were already elaborated.

**Why it happens:** Lean's linter framework is designed for real-time feedback during development. It runs on declarations as they are added to the environment during elaboration. Declarations imported from already-compiled modules are not re-linted.

**Consequences:** A custom linter will only catch issues in files that explicitly import it. To audit the entire codebase, you need either:
- Every file imports the linter module (invasive)
- A separate `#lint in PhysProof` invocation that re-checks everything
- A dedicated audit file that imports everything

**Prevention:**
1. For comprehensive auditing, create a dedicated `PhysProof/Lint/RunAll.lean` that imports all PhysProof modules and runs `#lint`
2. For ongoing prevention, add `import PhysProof.Lint.VacuousProof` to the root `PhysProof.lean` import file so all files pick it up
3. Accept that `#lint in PhysProof` is slow (imports everything) and run it as a CI/nightly job, not on every build

### Pitfall 3: `synTaut` Linter Is Not the Same as Vacuous Theorem Detection

**What goes wrong:** Batteries has a built-in `synTaut` linter that detects "syntactic tautologies" -- theorems of the form `forall a b, e1 = e2` where `e1` and `e2` are identical expressions. This sounds like vacuous theorem detection but is NOT the same thing.

**Why it happens:** `synTaut` checks for literal syntactic equality of LHS and RHS in an equation. PhysProof's vacuous theorems have a different pattern: `ExistsUnique E, True` (the predicate is trivially satisfiable), `Exists Phi, True` (the existential is trivially true), or `0 < Delta /\ True` (the conjunction has a trivial component). None of these are syntactic tautologies.

**Consequences:** Running `#lint` and seeing "No declarations are syntactic tautologies" gives false confidence that there are no vacuous theorems. The real vacuous theorems slip through.

**Prevention:**
1. Do not confuse `synTaut` with vacuous theorem detection -- they detect entirely different problems
2. Build a dedicated `@[env_linter]` for vacuous predicates that checks for `True`, `PUnit`, `fun _ => True`, and similar trivial predicates in existential/unique quantifiers
3. Also check for conjunction with `True` (`P /\ True` simplifies to `P` but the `True` component hides missing content)

### Pitfall 4: Lean.collectAxioms Bug Fixed in 4.23.0

**What goes wrong:** Before Lean 4.23.0 (September 2025), `collectAxioms` did not collect axioms referenced by *other axioms*. This means that if a theorem depends on an axiom `A`, and `A` in turn depends on `Classical.choice`, the `Classical.choice` dependency might not be reported. This was fixed in PR #8842.

**Why it happens:** Bug in the axiom traversal algorithm -- it stopped at axiom declarations rather than recursing into them.

**Consequences:** On older Lean versions, `#print axioms` and `Lean.collectAxioms` may under-report axiom dependencies. For PhysProof this is less critical (using Lean 4 via Mathlib v4.29.0-rc6, which should include the fix), but worth verifying.

**Prevention:**
1. Verify that the Lean toolchain version includes the fix (Lean >= 4.23.0)
2. For any critical audit finding, manually verify with `#print axioms` in the editor, not just programmatic `collectAxioms`

**Detection:** `lean --version` to check toolchain version. Cross-reference with Lean 4.23.0 release notes.

## Moderate Pitfalls

### Pitfall 5: `#lint` Is Slow on Large Codebases

**What goes wrong:** Running `#lint in PhysProof` on a project with 35+ files and Mathlib imports takes significant time because it must elaborate all declarations and run all registered linters on each one. The `simpNF` linter in particular is slow because it runs `simp` on every simp lemma's LHS.

**Prevention:**
1. Use `#lint*` (with asterisk) to skip slow linters for quick checks
2. Run full `#lint` only as a CI/nightly job
3. Use `#lint only vacuousProof sorryInDef` to run only your custom linters for fast iteration
4. Accept that first-run `#lint` after a cold cache takes minutes

### Pitfall 6: `assert_no_sorry` Is Import-Order Sensitive

**What goes wrong:** `assert_no_sorry foo` checks if `foo` uses `sorryAx` *at the time the command is elaborated*. If `foo` depends on a definition `bar` in a different file, and `bar` is modified to add sorry after `foo`'s file was already compiled, the `assert_no_sorry` guard in `foo`'s compiled `.olean` won't trigger until `foo`'s file is recompiled.

**Prevention:**
1. Place `assert_no_sorry` guards in the same file as the declaration being guarded, not in a separate audit file
2. Always do a clean `lake build` (or `lake build --no-cache` for the relevant files) before trusting audit results
3. For CI, ensure the build is from clean (no stale `.olean` files)

### Pitfall 7: Custom Linter False Positives on Auto-Generated Declarations

**What goes wrong:** Lean automatically generates many internal declarations (equation lemmas, match functions, recursors, `SizeOf` instances, etc.). A custom linter that checks all declarations will produce many false positives on these auto-generated names.

**Why it happens:** Auto-generated declarations may have patterns that look suspicious to a linter but are correct by construction.

**Prevention:**
1. Always call `isAutoDecl declName` at the start of any custom linter and return `none` for auto-generated declarations. This is the pattern used by ALL existing Batteries/Mathlib linters.
2. Also skip private names (`isPrivateName`), internal names (`.isInternal`), and projection functions (`isProjectionFn`).
3. The Batteries `Lint.Basic` module provides `isAutoDecl` with comprehensive filtering.

### Pitfall 8: `sorry-scan.sh` Cannot Distinguish Sorry in Comments from Sorry in Code

**What goes wrong:** The existing `sorry-scan.sh` uses a character-level comment parser to filter out sorrys in comments. But this parser may fail on edge cases: sorry inside string literals, sorry in attribute arguments, or sorry in macro-expanded code that doesn't appear in the source.

**Prevention:**
1. For text-level scanning (sorry-scan.sh), accept that edge cases exist and treat the count as approximate
2. For precise sorry detection, use `Expr.hasSorry` in a Lean-side check (exact, no false positives)
3. Do not expect text-level and AST-level sorry counts to agree exactly
4. The existing `sorry-scan.sh` already handles the most common comment patterns well; do not over-engineer it

## Minor Pitfalls

### Pitfall 9: LeanDepViz/LeanParanoia Requires Careful Zone Configuration

**What goes wrong:** LeanParanoia uses zone-based YAML configs to apply different audit policies to different parts of the codebase. Misconfigured zones can either miss issues (too permissive) or flag legitimate patterns (too strict).

**Prevention:** Start with lean4checker (no configuration needed) and add LeanParanoia later when the audit policy is well-understood.

### Pitfall 10: `#print sorries` Is a Recent Addition

**What goes wrong:** `#print sorries` was added to Mathlib in 2025. If the Mathlib version is too old, this command won't be available.

**Prevention:** PhysProof uses Mathlib v4.29.0-rc6, which is recent enough. Verify by checking `Mathlib/Util/PrintSorries.lean` exists in `.lake/packages/mathlib/`.

### Pitfall 11: `#show_unused` Only Works Within the Current File

**What goes wrong:** `#show_unused target_decl` highlights declarations in the current file that are not transitively used by `target_decl`. It does NOT check imported files. So it can find dead code within a file but not across the project.

**Prevention:** Use `#show_unused` for per-file cleanup. For cross-file dead code detection, use the import graph tools in ImportGraph or LeanDepViz.

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Building custom linters | Pitfall 2 (scope), Pitfall 7 (false positives) | Use `isAutoDecl`, test with `#lint only myLinter` |
| Batch axiom sweep | Pitfall 1 (#print axioms blind spot), Pitfall 4 (collectAxioms bug) | Supplement with sorry'd type scan; verify Lean version |
| `assert_no_sorry` deployment | Pitfall 6 (import sensitivity) | Place guards in same file; clean build for CI |
| Running `#lint` project-wide | Pitfall 5 (slow), Pitfall 3 (synTaut confusion) | Use `#lint*` for speed; build custom vacuous detector |
| Sorry contamination tracing | Pitfall 1 (type-level sorrys invisible) | Separate scan for sorry'd `def`s returning `Type` |
| External tool integration | Pitfall 9 (LeanParanoia config) | Start with lean4checker, add complexity later |

## Sources

- `Batteries/Tactic/Lint/Misc.lean` -- `isAutoDecl`, `synTaut` implementation (verified in source)
- `Mathlib/Util/AssertNoSorry.lean` -- `assert_no_sorry` implementation (verified in source)
- `Mathlib/Util/PrintSorries.lean` -- `#print sorries` implementation (verified in source)
- [Lean 4.23.0 Release Notes](https://lean-lang.org/doc/reference/latest/releases/v4.23.0/) -- collectAxioms bug fix
- [lean4checker GitHub](https://github.com/leanprover/lean4checker) -- environment replay tool
- PhysProof `scripts/sorry-scan.sh` -- existing sorry scanner implementation
