# Project Research Summary

**Project:** PhysProof Proof Integrity Audit
**Domain:** Lean4 proof integrity auditing for a large-scale physics formalization
**Researched:** 2026-03-17
**Confidence:** HIGH

## Executive Summary

PhysProof is a 60+ file Lean4 formalization project with 119 open sorrys and 162 resolved, targeting the Yang-Mills mass gap problem. The central integrity challenge is not sorry count but sorry quality: session 049 discovered that several theorems marked "proved" are mathematically empty. Their conclusions are literally `True`, or their existentials carry no predicate content (`exists! E, True`). These are not cosmetic issues. A "spectral theorem" stating `exists! E, True` is indistinguishable from a correctly proved result in build output, yet encodes zero mathematical content. The audit must find and classify every instance of this pattern across the full codebase.

The recommended approach is a four-phase system building progressively: first deploy existing tools (built-in Lean4/Batteries/Mathlib commands already available via project dependencies), then build custom linters for the detection gaps that no existing tool covers, then trace sorry chains for priority ordering, then wire findings into the dashboard and automate regression prevention. The critical technical insight is that shell-script token scanning (the current approach in `sorry-scan.sh`) cannot detect vacuous predicates or type-level sorrys. These require AST-level inspection inside Lean's `MetaM` monad via a custom `@[env_linter]`.

The principal risk is that the vacuous theorem problem is novel enough that no existing tool in the Lean4/Batteries/Mathlib ecosystem handles it. The `synTaut` linter catches syntactic tautologies (`e1 = e1`) but not `ExistsUnique E, True` or `covariance : True := trivial`. A custom linter must be built. The secondary risk is false confidence from `#print axioms` alone: it is blind to theorems that quantify over sorry'd types. Both risks are well-understood and addressed by the recommended architecture.

## Key Findings

### Recommended Stack

The stack divides into three tiers. Tier 1 is already available through existing Mathlib and Batteries dependencies -- no installation required. Key tools: `#print sorries` (Mathlib.Util.PrintSorries, added 2025; shows exact sorry expressions with types and editor go-to-definition), `assert_no_sorry` (Mathlib.Util.AssertNoSorry; fails `lake build` if sorry reappears in a guarded theorem), `Lean.collectAxioms` (MetaM API; bug-fixed in Lean 4.23.0 PR #8842 to correctly traverse axiom references), and the `@[env_linter]` extension point (Batteries; full `MetaM` access to `Expr`, types, and values, enabling vacuous predicate detection). Tier 2 adds `lean4checker` (official leanprover tool; independent kernel replay of `.olean` files, catching metaprogramming-induced inconsistencies). Tier 3 requires custom tools to be built for PhysProof-specific checks (vacuous proof linter, sorry chain analyzer, axiom sweep script, sorry type classifier).

**Core technologies:**
- `@[env_linter]` (Batteries.Tactic.Lint): custom linters with full `MetaM` access -- the only way to reliably detect vacuous predicates and sorry'd definitions returning `Type`
- `assert_no_sorry` (Mathlib.Util.AssertNoSorry): build-time guard; place in the same file as the guarded theorem to avoid import-order sensitivity
- `Lean.collectAxioms` (Lean4 MetaM API): programmatic axiom tracing for whole-project sorry chain analysis; requires Lean >= 4.23.0
- `#print sorries` (Mathlib.Util.PrintSorries): shows which specific sorry a theorem depends on, with types; far more useful than raw `#print axioms` output
- `lean4checker` (leanprover/lean4checker): independent kernel replay; add to CI pipeline, not every local build
- Extended `.sorry-db`: add `audit_severity`, `is_vacuous`, `axiom_deps`, `sorry_chain_depth`, `downstream_dependents` fields to the existing database; extend rather than replace

**Version requirement:** Lean toolchain must be >= 4.23.0 for `collectAxioms` correctness. PhysProof uses Mathlib v4.29.0-rc6, which satisfies this.

### Expected Features

**Must have (table stakes):**
- Vacuous proof detection -- the project's defining problem; no existing tool covers `ExistsUnique E, True`, `covariance : True := trivial`, or theorems proved by `trivial` whose names imply real content; requires custom `@[env_linter]`
- `#print axioms` sweep -- standard Lean4 practice; currently done for 3 theorems in YangMillsMassGap.lean; must be systematized across all 60+ files
- Sorry chain tracing -- "proved" theorems that transitively depend on sorry'd lemmas are not actually proved; `collectAxioms` builds these dependency chains
- Sorry'd type/instance detection -- `def Foo : Type := sorry` and `instance : SomeClass X := sorry` are categorically more dangerous than sorry'd proofs; `#print axioms` does NOT catch theorems about sorry'd types (see Pitfall 1)
- Severity classification -- four levels: CRITICAL (vacuous theorems, sorry'd types, poisoned instances), HIGH (sorry chains, `True` placeholder axioms), MEDIUM (weak conditions like W3 checking only P0 >= 0), LOW (documentation gaps)
- Build-time sorry guards (`assert_no_sorry`) on all 162 resolved theorems to prevent regression

**Should have (differentiators):**
- Sorry contagion map: for each open sorry, how many downstream theorems become unprovable if it is not resolved; enables priority ordering by impact
- Honest sorry classification: extend `.sorry-db` schema with `honesty` field distinguishing `millennium` (open problems), `hard` (known but unformalized), `infrastructure` (provable with effort), `dishonest` (vacuous or placeholder)
- Regression prevention CI gate: `assert_no_sorry` guards in source files plus a `make end` check warning on new `True` conclusions
- Per-module health indicators (green/yellow/red) on the existing physproof.thisness.us dashboard, driven by the extended `.sorry-db`

**Defer (v2+):**
- LeanDepViz/LeanParanoia integration -- powerful zone-based policies but Mathlib v4.29.0-rc6 compatibility is unverified; do a 1-2 hour spike before committing engineering effort
- Physics-math fidelity checking -- highest scientific value (W3 checks only P0 >= 0 instead of forward light cone; W6 covariance is `True`) but requires per-axiom domain expertise; do incrementally across future proof sessions, not as a bounded audit phase
- Zone-based audit policies (strict/normal/frontier) -- premature until first full audit categorizes the boundary

**Anti-features (explicitly excluded):**
- Auto-fix proofs: the audit should flag and prioritize; humans write the proofs
- Auto-strengthen weak axioms: getting physics axioms right requires domain expertise and literature review
- Full Mathlib dependency graph: scope all tools to the `PhysProof.*` namespace only

### Architecture Approach

The audit system has three layers that extend existing infrastructure rather than replacing it. Layer 1 (Lean-side, runs during `lake build`): custom `@[env_linter]` linters in `PhysProof/Lint/` plus `assert_no_sorry` guards in individual source files. Layer 2 (external scripts, runs as CI/make targets): extended `sorry-scan.sh`, new `axiom-sweep.sh`, new `audit-report.py`, and optionally `lean4checker`. Layer 3 (dashboard): the existing `.sorry-db` JSON schema gains audit fields; `push-dashboard.sh` syncs them to the Cloudflare Worker. The key architectural constraint is that `@[env_linter]` linters only run on the current module during elaboration -- for project-wide auditing, a dedicated `PhysProof/Lint/RunAll.lean` must import all modules and invoke `#lint in PhysProof`.

**Major components:**
1. `PhysProof/Lint/VacuousProof.lean` -- `@[env_linter]` detecting `ExistsUnique E, True`, `Exists Phi, True`, structure fields typed `True`, theorems proved by `trivial` with non-trivial names; uses WHNF reduction to check whether predicates reduce to `True`
2. `PhysProof/Lint/SorryDef.lean` -- `@[env_linter]` detecting `def Foo : Type := sorry` and sorry'd typeclass instances; checks `Expr.hasSorry` on `defnInfo.value` for definitions returning `Type/Sort`
3. `PhysProof/Lint/AxiomSweep.lean` -- custom `elab "#axiom_sweep"` command iterating over `PhysProof.*` using `Lean.collectAxioms`; outputs unexpected axiom dependencies (anything beyond `propext`, `Quot.sound`, `Classical.choice`, `sorryAx`)
4. `PhysProof/Lint/AuditGuards.lean` -- collects all `assert_no_sorry` guards for theorems with `.sorry-db` status "done"
5. Extended `.sorry-db` -- adds `audit_severity`, `is_vacuous`, `axiom_deps`, `sorry_chain_depth`, `downstream_dependents` fields; backward-compatible extension
6. `scripts/audit-report.py` -- aggregates `.sorry-db` audit fields into a structured prioritized report fed into `make end` output

### Critical Pitfalls

1. **`#print axioms` is blind to sorry'd types** -- a theorem `theorem foo (x : BoseFockSpace h) : P x` is vacuously true if `BoseFockSpace : Type := sorry`, because the type is uninhabited, but `#print axioms foo` will NOT show `sorryAx`. Build a separate scan using `Expr.hasSorry` on `defnInfo.value` for definitions with non-`Prop` return types.

2. **`@[env_linter]` only covers the current module** -- linters do not retroactively check already-compiled files. For project-wide auditing, create `PhysProof/Lint/RunAll.lean` that imports all modules and runs `#lint in PhysProof`; this is slow and suited for CI/nightly, not every build.

3. **`synTaut` does not detect vacuous theorems** -- `synTaut` catches `e1 = e2` where `e1` and `e2` are identical expressions. It does not catch `ExistsUnique E, True`, `Exists Phi, True`, or `covariance : True := trivial`. Do not mistake a clean `synTaut` result for absence of vacuous theorems.

4. **`assert_no_sorry` is import-order sensitive** -- place guards in the same file as the guarded declaration, not in a separate audit file. For CI, always build from a clean state to avoid stale `.olean` files masking sorry reappearance.

5. **Custom linters produce false positives on auto-generated declarations** -- Lean auto-generates equation lemmas, recursors, `SizeOf` instances, and match functions. Every custom linter must call `isAutoDecl declName` at the start and return `none` for auto-generated names. All Batteries/Mathlib linters follow this pattern.

## Implications for Roadmap

Based on combined research, the audit work divides into four sequential phases. Tools before findings; classification before chain analysis; chain analysis before prevention. Each phase has clear prerequisites and deliverables.

### Phase 1: Deploy Existing Tools

**Rationale:** Use what already exists before building anything new. Deploying `assert_no_sorry` on all 162 resolved theorems and running `#print axioms` systematically requires no new code and reveals the baseline state. This phase may surface issues that change the design of custom linters built in Phase 2.
**Delivers:** `assert_no_sorry` guards on all 162 resolved theorems; `#guard_msgs in #print axioms` assertions on all milestone theorems; `#lint` run project-wide with warnings inventoried; `lean4checker` added to build pipeline; `PhysProof/Lint/RunAll.lean` file for project-wide linting.
**Addresses:** Basic audit visibility, regression prevention foundation, sorry'd type detection (partial -- `#print opaques` supplements `#print axioms`).
**Avoids:** Pitfall 6 (`assert_no_sorry` import sensitivity -- place in source files); Pitfall 4 (`collectAxioms` bug -- verify Lean >= 4.23.0 before relying on programmatic axiom tracing).

### Phase 2: Build Custom Linters

**Rationale:** Two detection gaps cannot be filled by existing tools: vacuous predicate detection and sorry'd type detection. These are the most dangerous integrity problems in the codebase. Building them requires the `@[env_linter]` framework, which is well-documented and has 15+ existing linters as implementation patterns.
**Delivers:** `VacuousProof.lean` linter detecting all 8 identified patterns (vacuous existentials, `True` predicates, `trivial` proofs with non-trivial names); `SorryDef.lean` linter detecting sorry'd definitions returning `Type/Sort`; `AxiomSweep.lean` batch command; complete catalog of all instances in the codebase with severity classifications.
**Uses:** `@[env_linter]` (Batteries), `Expr.hasSorry`, `whnf` for WHNF reduction of predicates, `isAutoDecl` for false positive suppression.
**Avoids:** Pitfall 3 (synTaut confusion -- the vacuous linter handles different patterns entirely); Pitfall 7 (false positives -- use `isAutoDecl`).

### Phase 3: Sorry Chain Analysis

**Rationale:** Once individual issues are classified, the question becomes priority ordering. A sorry that blocks 20 downstream theorems is more urgent than one that blocks 2. `Lean.collectAxioms` provides the raw data; building the reverse dependency graph and computing contagion scores enables informed prioritization.
**Delivers:** Transitive sorry dependency graph; per-sorry contagion score (count of downstream dependents); sorry chain depth per theorem; extended `.sorry-db` with `sorry_chain_depth` and `downstream_dependents` fields; `audit-report.py` generating a prioritized fix list; honest sorry classification (`millennium` / `hard` / `infrastructure` / `dishonest`) across all 119 open sorrys.
**Uses:** `Lean.collectAxioms`, `getUsedConstants`, extended `.sorry-db` schema.
**Avoids:** Pitfall 1 (type-level sorry blind spot -- Phase 2's SorryDef linter provides the sorry'd type catalog that Phase 3 must include in contagion analysis).

### Phase 4: Dashboard Integration and Ongoing Prevention

**Rationale:** A one-time audit decays in an active codebase (51 sessions completed, more ongoing). Findings must surface in the existing dashboard and prevention must be automated into the build pipeline before the audit's value erodes.
**Delivers:** Per-module health indicators (green/yellow/red) on physproof.thisness.us; `make end` warning on new `True` conclusions or sorry'd types introduced in the session; `lean4checker` running in CI on every push; LeanDepViz compatibility spike (1-2 hours) to assess zone-based policy feasibility.
**Uses:** Extended `.sorry-db`, `push-dashboard.sh`, `lean4checker`, existing Cloudflare Worker dashboard.
**Avoids:** Pitfall 9 (LeanParanoia zone configuration complexity -- start with lean4checker alone, evaluate LeanDepViz as a future addition only if the spike confirms compatibility).

### Phase Ordering Rationale

- Phase 1 before Phase 2: deploying existing tools may reveal issues that change the linter design; avoid building linters that duplicate what `#lint` already catches
- Phase 2 before Phase 3: sorry chain analysis requires knowing which sorrys are problematic (vacuous, type-level) to compute meaningful contagion scores
- Phase 3 before Phase 4: dashboard health indicators require the chain depth and contagion data from Phase 3; regression prevention requires knowing which patterns to check for
- Physics-math fidelity checking (W3 light cone, W6 covariance) is intentionally deferred as ongoing work within future proof sessions, not a bounded audit phase -- it requires per-axiom domain expertise

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 2 (vacuous linter Expr patterns):** The skeleton implementation exists (see STACK.md), but the exact WHNF reduction patterns for detecting `True` predicates in arbitrary positions (nested under `ExistsUnique`, inside conjunction, as structure fields typed `True`) need implementation-time experimentation. Allocate extra iteration budget.
- **Phase 4 (LeanDepViz spike):** Mathlib v4.29.0-rc6 compatibility is explicitly noted as uncertain in the LeanDepViz README. Confirm feasibility before committing to zone-based policies.

Phases with standard patterns (skip research-phase):
- **Phase 1:** All tools are documented and verified in source; deploying `assert_no_sorry` and `#guard_msgs` is mechanical work with no open questions.
- **Phase 3:** `Lean.collectAxioms` API is well-documented; the batch command pattern has a complete skeleton in STACK.md. Straightforward implementation once Phase 2 delivers the sorry catalog.
- **Phase 4 (lean4checker CI):** Single binary, no configuration. Installation steps are documented.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All Tier 1 tools verified against source code in `.lake/packages/`. lean4checker verified via GitHub. LeanDepViz compatibility is the only uncertainty. |
| Features | HIGH | Feature analysis grounded in direct codebase inspection of SpectralTheorem.lean, StonesTheorem.lean, WightmanAxioms.lean, MassGapFromOS.lean -- real bugs, not hypothetical. |
| Architecture | HIGH | Three-layer design follows Batteries/Mathlib linter implementation patterns. Extends existing PhysProof infrastructure (sorry-scan.sh, .sorry-db, push-dashboard.sh). |
| Pitfalls | HIGH | Each pitfall verified against Lean4 source code or confirmed from session 049 audit findings. No speculative pitfalls. |

**Overall confidence:** HIGH

### Gaps to Address

- **Vacuous linter Expr patterns:** The exact WHNF patterns for detecting `True` predicates after normalization (especially inside `ExistsUnique`, conjunction, and structure fields) need experimentation during Phase 2 implementation. Budget for 2-3 iteration cycles.
- **LeanDepViz Mathlib compatibility:** README notes ongoing work but does not confirm v4.29.0-rc6 support. Treat as a Phase 4 spike, not a planning assumption.
- **`.sorry-db` schema migration backward compatibility:** The extended schema (new audit fields) must be validated against the existing Cloudflare Worker dashboard parsing before Phase 4 deployment. Test with a small pilot extension first.
- **`#print sorries` behavior on sorry'd type chains:** It is unclear whether `#print sorries` surfaces sorry'd type definitions the same way as sorry'd proof terms. Test against a known case (the former `BoseFockSpace : Type := sorry` pattern) during Phase 1.
- **`#lint` project-wide performance:** Running `#lint in PhysProof` on 60+ files with Mathlib imports may take many minutes. Measure before designing the CI cadence (every build vs. nightly).

## Sources

### Primary (HIGH confidence)
- PhysProof codebase (direct analysis): SpectralTheorem.lean, StonesTheorem.lean, WightmanAxioms.lean, MassGapFromOS.lean, YangMillsMassGap.lean, scripts/sorry-scan.sh, .sorry-db
- `Mathlib.Util.AssertNoSorry` -- verified at `.lake/packages/mathlib/Mathlib/Util/AssertNoSorry.lean`
- `Mathlib.Util.PrintSorries` -- verified at `.lake/packages/mathlib/Mathlib/Util/PrintSorries.lean`
- `Batteries.Tactic.PrintOpaques` -- verified at `.lake/packages/batteries/Batteries/Tactic/PrintOpaques.lean`
- `Batteries.Tactic.PrintDependents` -- verified at `.lake/packages/batteries/Batteries/Tactic/PrintDependents.lean`
- `Batteries.Tactic.Lint.*` -- verified at `.lake/packages/batteries/Batteries/Tactic/Lint/`
- `Mathlib.Tactic.Linter.*` -- verified at `.lake/packages/mathlib/Mathlib/Tactic/Linter/`
- [Lean4 Axioms Documentation](https://lean-lang.org/doc/reference/latest/Axioms/)
- [Lean4 Validating Proofs](https://lean-lang.org/doc/reference/latest/ValidatingProofs/)
- [Batteries.Tactic.Lint.Frontend docs](https://leanprover-community.github.io/mathlib4_docs/Batteries/Tactic/Lint/Frontend.html)
- [Lean 4.23.0 Release Notes](https://lean-lang.org/doc/reference/latest/releases/v4.23.0/) -- collectAxioms bug fix PR #8842

### Secondary (MEDIUM confidence)
- [lean4checker](https://github.com/leanprover/lean4checker) -- official kernel replay tool; verified via GitHub, not yet installed in PhysProof
- [LeanDepViz](https://github.com/cameronfreer/LeanDepViz) -- multi-checker framework with LeanParanoia; Mathlib v4.29.0-rc6 compatibility unverified
- [LeanArchitect (arxiv:2601.22554)](https://arxiv.org/abs/2601.22554) -- automated blueprint generation; 2026 research, not yet widely adopted
- [Growing Mathlib paper (arxiv:2508.21593)](https://arxiv.org/html/2508.21593v1) -- linting and code quality at scale in Mathlib
- [lean-action](https://github.com/leanprover/lean-action) -- GitHub Actions CI for Lean, includes lean4checker integration
- [csimp axiom smuggling issue #7463](https://github.com/leanprover/lean4/issues/7463) -- `@[csimp]` can smuggle unexpected axioms into proofs

### Tertiary (LOW confidence)
- [lean-graph](https://github.com/patrik-cihal/lean-graph) -- visualization only, limited audit features
- AxCal methodology (Schwarzschild Curvature Formalization paper) -- conceptual axiom categorization framework, not a tool
- [LeanBlueprint](https://github.com/PatrickMassot/leanblueprint) -- project management via `\leanok` tags; complements but does not overlap with integrity auditing

---
*Research completed: 2026-03-17*
*Ready for roadmap: yes*
