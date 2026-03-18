# Technology Stack: Lean4 Proof Integrity Auditing

**Project:** PhysProof Proof Integrity Audit
**Researched:** 2026-03-17
**Overall confidence:** HIGH (all tools verified against source code in `.lake/packages/`)

## Recommended Stack

The auditing stack is organized into three tiers: (1) built-in Lean4/Mathlib commands that already exist and can be used immediately, (2) external verification tools that provide independent assurance, and (3) custom scripts/linters that must be written for PhysProof-specific integrity checks (vacuous theorems, sorry chain analysis, axiom auditing).

### Tier 1: Built-in Lean4 + Batteries + Mathlib Commands

These are already available in the project via existing dependencies. No installation needed.

| Technology | Source | Purpose | Why |
|------------|--------|---------|-----|
| `#print axioms <decl>` | Lean4 core | Show axiom dependencies of any declaration | Built-in, shows `sorryAx` if sorry is transitively used. Already used in `YangMillsMassGap.lean`. |
| `#print sorries <decl>` | `Mathlib.Util.PrintSorries` | Trace which sorry a declaration depends on, with types and locations | Shows the *specific* sorry expressions and their types, not just "sorryAx". Supports "go to definition". Added 2025 by Boving/Dillies/Miller. |
| `#print sorries in <cmd>` | `Mathlib.Util.PrintSorries` | Print all sorries in declarations defined by a command | Useful for batch-checking a section of code. |
| `assert_no_sorry <decl>` | `Mathlib.Util.AssertNoSorry` | Hard error if a declaration uses sorry | Use as a CI/build-time guard on theorems that should be sorry-free. Import `Mathlib.Util.AssertNoSorry`. |
| `#print opaques <decl>` | `Batteries.Tactic.PrintOpaques` | Show opaque/partial/axiom dependencies (computationally relevant only) | Detects partial defs, custom axioms, platform-dependent code. Ignores proof terms (Prop). |
| `#print dependents <axiom>` | `Batteries.Tactic.PrintDependents` | Show all declarations in the file that transitively depend on a given axiom | The inverse of `#print axioms`: specify what to avoid, see who's affected. Crucial for tracing sorry contamination chains. |
| `#show_unused <decl>` | `Batteries.Tactic.ShowUnused` | Highlight declarations not transitively used by target declarations | Finds dead code -- definitions that don't contribute to the main theorems. |
| `#lint` | `Batteries.Tactic.Lint.Frontend` | Run all registered `@[env_linter]` linters on the current file | The main linting command. Run `#lint` at end of file, or `#lint in PhysProof` for the whole project. |
| `#list_linters` | `Batteries.Tactic.Lint.Frontend` | Print all available linters and their status | Discover what linters are available. |

**Confidence:** HIGH -- verified by reading source code in `.lake/packages/`.

### Tier 1b: Built-in Linters (via `#lint`)

These run automatically via `#lint` or `lake build` (some enabled by default, some opt-in).

| Linter | Source | What It Catches | Default? |
|--------|--------|-----------------|----------|
| `simpNF` | Batteries | Simp lemmas whose LHS is not in simp-normal form (never fire) | Yes |
| `simpComm` | Batteries | Commutativity lemmas incorrectly marked `@[simp]` (cause loops) | Yes |
| `unusedArguments` | Batteries | Declaration arguments that are never used in the body | Yes |
| `dupNamespace` | Batteries + Mathlib | Duplicated namespace components in names | Yes |
| `docBlame` | Batteries | Public definitions missing documentation strings | Yes |
| `defLemma` | Batteries | `def` used for Prop-valued things (should be `theorem`) or vice versa | Yes |
| `checkType` | Batteries | Declarations whose types don't type-check at default reducibility | Yes |
| `checkUnivs` | Batteries | Bad `max u v` universe levels | Yes |
| `synTaut` | Batteries | Syntactic tautologies (`LHS = RHS` where LHS and RHS are identical) | Yes |
| `unusedHavesSuffices` | Batteries | `have h := foo, bar` where `bar` doesn't use `h` | Yes |
| `impossibleInstance` | Batteries | Instance arguments that can never be inferred | Yes |
| `nonClassInstance` | Batteries | Instances of non-class types | Yes |
| `structureInType` | Mathlib | Structures with all propositional fields that should be in `Prop` | Yes |
| `unusedTactic` | Mathlib | Tactics that don't change the goal state | Yes (Mathlib) |
| `flexible` | Mathlib | Rigid tactic (like `rw`) following a flexible tactic (like `simp`) | Yes (Mathlib) |
| `minImports` | Mathlib | Files with more imports than needed | No (opt-in) |
| `docBlameThm` | Batteries | Theorems missing documentation | No (opt-in) |

**Confidence:** HIGH -- read from actual linter source files.

### Tier 2: External Verification Tools

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `lean4checker` | matches toolchain | Independent kernel replay of `.olean` files | Detects environment hacking (metaprogramming that builds inconsistent environments). Official tool from leanprover org. Run `lake exe lean4checker` to verify all modules. |
| LeanDepViz | v0.3.1+ | Multi-checker framework: LeanParanoia + lean4checker + SafeVerify | Orchestrates three independent verification systems with zone-based policies. Generates dependency graphs (DOT, JSON, SVG). Interactive HTML viewer. |
| LeanParanoia | (via LeanDepViz) | Policy enforcement: no sorry, approved axioms only, no unsafe/partial | Zone-based YAML config for different audit strictness per directory. The closest thing to a "proof integrity policy engine" in the Lean4 ecosystem. |
| lean-graph | latest | Interactive dependency visualization for theorems/definitions | Lightweight alternative to LeanDepViz for visualizing declaration-level dependencies. Rust + Lean hybrid. |

**Confidence:** MEDIUM -- verified via GitHub repos, not tested in PhysProof.

### Tier 3: Custom Scripts (Must Be Built)

These address PhysProof-specific integrity needs that no existing tool covers.

| Tool | Purpose | Why Custom |
|------|---------|------------|
| Vacuous theorem detector | Find `exists_unique x, True` and similar vacuously true statements | No existing linter checks for this. Requires inspecting proof bodies/types for trivial predicates. Must be a custom `@[env_linter]`. |
| Sorry chain analyzer | Build a dependency graph of sorry -> declaration -> declaration | `#print sorries` works per-declaration. Need a whole-project view showing which "proved" theorems secretly depend on sorry. Extend `sorry-scan.sh`. |
| Axiom sweep script | Run `#print axioms` on every key theorem programmatically | Need batch execution, not one-at-a-time in the editor. Use `Lean.collectAxioms` API in a custom command. |
| Sorry type classifier | Distinguish "legitimate sorry" (open math) from "infrastructure sorry" (should be provable) and "dishonest sorry" (vacuous/poisoning) | PhysProof-specific classification. No existing tool does this. |

**Confidence:** HIGH on need, MEDIUM on implementation approach.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Sorry chain detection | Custom `#print sorries` wrapper + `sorry-scan.sh` extension | lean-graph | lean-graph doesn't specifically track sorry contamination; it shows all dependencies |
| Kernel verification | `lean4checker` | `lean4lean` (Carneiro) | `lean4lean` is a full external checker written in Lean -- overkill for integrity auditing, designed for verifying Lean's own kernel |
| Policy enforcement | LeanParanoia (via LeanDepViz) | SafeVerify | SafeVerify is designed for comparing submitted proofs against reference specs (competition/vibe-coding use case), not ongoing project auditing |
| Linting framework | `@[env_linter]` (Batteries) | Custom shell scripts | Shell scripts can't inspect Lean's internal AST. `@[env_linter]` runs inside the elaborator with full access to types, values, and the environment |
| Dependency visualization | LeanDepViz | lean-graph | LeanDepViz integrates verification (LeanParanoia + lean4checker) alongside visualization. lean-graph is visualization-only |

## Key Technology Decisions

### Use `@[env_linter]` for Custom Linters, Not Shell Scripts

**Rationale:** The vacuous theorem problem (`exists_unique E, True`) requires inspecting Lean's internal `Expr` representation. Shell scripts like `sorry-scan.sh` can count `sorry` tokens but cannot detect:
- Predicates that are trivially true (`True`, `fun _ => True`)
- Sorry'd definitions used as types for other definitions
- Instances with sorry'd fields that poison typeclass resolution

A custom `@[env_linter]` runs inside `MetaM` with full access to `Expr.hasSorry`, `Lean.collectAxioms`, `inferType`, and `isProp`. The Batteries linter framework provides registration (`@[env_linter]`), exemption (`@[nolint]`), and batch running (`#lint`).

**Example skeleton for vacuous theorem linter:**
```lean
import Batteries.Tactic.Lint.Basic

@[env_linter] def vacuousProof : Linter where
  noErrorsFound := "No vacuous theorem bodies found."
  errorsFound := "VACUOUS THEOREM BODIES DETECTED."
  test declName := do
    if ← isAutoDecl declName then return none
    let info ← getConstInfo declName
    -- Check if any quantified predicate is trivially True
    forallTelescope info.type fun _ body => do
      if let some (_, _, pred) := body.app3? ``ExistsUnique then
        -- Check if pred reduces to True
        let reduced ← whnf pred
        if reduced.isConstOf ``True then
          return m!"ExistsUnique with trivially True predicate"
      return none
```

### Use `#print sorries` Over Raw `#print axioms` Where Possible

**Rationale:** `#print axioms` only tells you `sorryAx` is present. `#print sorries` (added to Mathlib in 2025) tells you *which* sorry, *where* it is, and *what type* it has. It also supports "go to definition" in the editor. For the batch axiom sweep, use `Lean.collectAxioms` programmatically rather than parsing `#print axioms` output.

### Keep `sorry-scan.sh` for Dashboard Integration, Add Lean-Side Checks for Deeper Analysis

**Rationale:** PhysProof's existing `sorry-scan.sh` feeds `.sorry-db` which drives the dashboard at physproof.thisness.us. This external-facing tooling should stay. But add Lean-side checks (via `@[env_linter]` and `assert_no_sorry`) for the deeper integrity analysis that requires AST inspection.

### Use lean4checker as CI Check, Not LeanDepViz (Yet)

**Rationale:** LeanDepViz is the most comprehensive tool but requires setup (zone configs, multi-tool orchestration). `lean4checker` is a single binary that can be added to the build pipeline immediately. Start with `lean4checker`, add LeanDepViz when the audit is mature enough to benefit from zone-based policies.

## Installation

### Already Available (via `lakefile.toml` dependencies)

```lean
-- In any .lean file:
import Mathlib.Util.AssertNoSorry      -- assert_no_sorry
import Mathlib.Util.PrintSorries       -- #print sorries
import Batteries.Tactic.PrintOpaques   -- #print opaques
import Batteries.Tactic.PrintDependents -- #print dependents
import Batteries.Tactic.ShowUnused     -- #show_unused
import Batteries.Tactic.Lint           -- #lint, #list_linters
```

### lean4checker (Add to lakefile.toml)

```bash
# Clone alongside the project or add as Lake dependency
git clone https://github.com/leanprover/lean4checker
cd lean4checker && lake build

# Run on PhysProof
cd /home/mischa/projects/PhysProof
lake env /path/to/lean4checker/.lake/build/bin/lean4checker PhysProof
```

Or add to `lakefile.toml`:
```toml
[[require]]
name = "lean4checker"
git = "https://github.com/leanprover/lean4checker"
rev = "main"
```

Then: `lake exe lean4checker`

### LeanDepViz (Future, when audit matures)

```bash
git clone https://github.com/cameronfreer/LeanDepViz
cd LeanDepViz && lake build
# Configure zones in .lean-paranoia.yaml
lake exe lean-dep-viz --project /home/mischa/projects/PhysProof
```

## Usage Examples

### Immediate: Run built-in linters on PhysProof

```lean
-- At the end of any .lean file:
#lint
```

```bash
-- Or from command line, add a file PhysProof/Lint.lean:
-- import Mathlib
-- #lint in PhysProof
lake build PhysProof.Lint
```

### Immediate: Sorry chain analysis for a key theorem

```lean
import Mathlib.Util.PrintSorries
import PhysProof.Targets.YangMillsMassGap

-- Shows exactly which sorries yang_mills_existence_and_mass_gap depends on
#print sorries yang_mills_existence_and_mass_gap

-- Shows which declarations depend on sorryAx
#print dependents sorryAx
```

### Immediate: Guard sorry-free theorems

```lean
import Mathlib.Util.AssertNoSorry
import PhysProof.Foundations.ItFromBit.ItFromBit

-- This will ERROR if hasGap_iff_gapDetect has any sorry dependency
assert_no_sorry hasGap_iff_gapDetect
```

### Near-term: Custom vacuous theorem linter

Create `PhysProof/Lint/VacuousProof.lean` with a custom `@[env_linter]` (see skeleton above). Register it, then `#lint` catches vacuous theorems automatically.

### Near-term: Batch axiom sweep script

Create `PhysProof/Lint/AxiomSweep.lean`:
```lean
import Lean.Util.CollectAxioms

-- Custom command that checks all declarations in PhysProof namespace
elab "#axiom_sweep" : command => do
  let env := <- getEnv
  for (name, _) in env.constants.map2 do
    if name.getPrefix == `PhysProof then
      let axioms <- Lean.collectAxioms name
      let unexpected := axioms.filter fun a =>
        a != ``propext && a != ``Quot.sound &&
        a != ``Classical.choice && a != ``sorryAx
      unless unexpected.isEmpty do
        logWarning m!"{name}: unexpected axioms {unexpected.toList}"
```

## Sources

### Verified Against Source Code (HIGH confidence)
- `Mathlib.Util.AssertNoSorry` -- `.lake/packages/mathlib/Mathlib/Util/AssertNoSorry.lean`
- `Mathlib.Util.PrintSorries` -- `.lake/packages/mathlib/Mathlib/Util/PrintSorries.lean`
- `Batteries.Tactic.PrintOpaques` -- `.lake/packages/batteries/Batteries/Tactic/PrintOpaques.lean`
- `Batteries.Tactic.PrintDependents` -- `.lake/packages/batteries/Batteries/Tactic/PrintDependents.lean`
- `Batteries.Tactic.ShowUnused` -- `.lake/packages/batteries/Batteries/Tactic/ShowUnused.lean`
- `Batteries.Tactic.Lint.*` -- `.lake/packages/batteries/Batteries/Tactic/Lint/`
- `Mathlib.Tactic.Linter.*` -- `.lake/packages/mathlib/Mathlib/Tactic/Linter/`

### Verified via GitHub (MEDIUM confidence)
- [lean4checker](https://github.com/leanprover/lean4checker) -- Official Lean kernel replay tool
- [LeanDepViz](https://github.com/cameronfreer/LeanDepViz) -- Multi-checker framework with LeanParanoia
- [lean-graph](https://github.com/patrik-cihal/lean-graph) -- Dependency visualization
- [SafeVerify](https://github.com/GasStationManager/SafeVerify) -- Proof verification for competitions
- [lean4lean](https://github.com/digama0/lean4lean) -- External type checker written in Lean

### Official Documentation (HIGH confidence)
- [Lean4 Axioms and Computation](https://lean-lang.org/theorem_proving_in_lean4/axioms_and_computation.html)
- [Lean4 Metaprogramming Book](https://leanprover-community.github.io/lean4-metaprogramming-book/)
- [Batteries.Tactic.Lint.Frontend docs](https://leanprover-community.github.io/mathlib4_docs/Batteries/Tactic/Lint/Frontend.html)
- [Mathlib.Tactic.Linter.Lint docs](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linter/Lint.html)
