# Feature Landscape: Lean4 Proof Integrity Auditing

**Domain:** Proof integrity auditing for a large Lean4 formalization project (60+ files, 119 open sorrys, 162 resolved)
**Researched:** 2026-03-17
**Confidence:** MEDIUM-HIGH (ecosystem tools verified via official docs; vacuous detection is novel with no established precedent to verify against)

## Table Stakes

Features users expect. Missing = audit is not credible.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Sorry census with grouping** | Cannot audit without knowing where all sorrys are and what declarations they inhabit | Low | Already exists (`sorry-scan.sh`). Groups by parent declaration, extracts difficulty/strategy/reference metadata, maintains `.sorry-db`. Enhancement needed: honesty classification and chain data. |
| **`#print axioms` sweep** | Standard Lean4 practice for verifying proof foundations. The official Lean4 docs explicitly describe this as the way to audit proof dependencies. | Low-Med | Run `#print axioms` on every public theorem/def. Expected: `propext`, `Quot.sound`, `Classical.choice`, `sorryAx`. Anything else = red flag (e.g., `csimp` smuggling axioms, issue #7463). YangMillsMassGap.lean already does this for 3 theorems; must be systematic across all 60+ files. |
| **Sorry chain tracing** | A "proved" theorem that transitively depends on sorry is not actually proved. This is the #1 source of false confidence in large formalizations. | Medium | Use `collectAxioms` (Lean4 core API, fixed in v4.23.0 to properly traverse axiom references) to trace which theorems depend on `sorryAx`. Build dependency chains: theorem A uses lemma B which uses sorry'd lemma C. The full chain A -> B -> C must be visible. |
| **Sorry'd type/instance detection** | A sorry'd `Type` definition or sorry'd typeclass instance is categorically more dangerous than a sorry'd proof. It can make the type system inconsistent and poison all downstream reasoning. Session 049 found `YMConfigSpace` as a sorry'd type with a sorry'd `MeasurableSpace` instance. | Medium | Scan for: (1) `def Foo : Type := sorry`, (2) `instance : SomeClass X := sorry` or `instance : SomeClass X where field := sorry`, (3) `noncomputable def Foo : Type := sorry`. Check `ConstantInfo` kind programmatically. |
| **Vacuous proof detection** | Session 049 found `exists_unique E, True` masquerading as the spectral theorem. This is the project's defining problem -- the very reason this audit exists. | Med-High | No existing tool does this. The `synTaut` linter (Batteries) catches syntactic tautologies like `e1 = e1` but NOT vacuous existentials or `True` conclusions. Must detect: `exists x, True`, `exists_unique x, True`, `forall x, True`, bare `True` conclusions, theorems proved by `trivial`/`exact trivial` whose type signature promises non-trivial content. Requires custom `@[env_linter]` or script. |
| **Severity classification** | Raw issue lists are not actionable. Every finding must be ranked so engineers fix the most dangerous problems first. | Low | Four levels: CRITICAL (vacuous theorems, sorry'd types, inconsistent instances), HIGH (silent axiom chains, placeholder axioms used in key paths), MEDIUM (weak conditions, known incomplete formalizations), LOW (documentation gaps, style). |
| **Build-time sorry guards** | Theorems that have been proved (162 resolved sorrys) must be protected from regression. If someone adds a sorry back, the build should fail. | Low | Lean4 has no built-in `assert_no_sorry`, but `#guard_msgs in #print axioms foo` can verify that `sorryAx` does NOT appear in the axiom list. Add to each resolved theorem. |

## Differentiators

Features that set this audit apart from basic sorry counting. Not expected in a typical Lean4 project but high value for PhysProof's integrity goals.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **Placeholder axiom detection** | Finds axioms masquerading as real content. E.g., `covariance : True := trivial` in WightmanAxioms.lean, `ym_euclidean_covariance : True := by trivial` in MassGapFromOS.lean. These pass typechecking and show as "proved" in sorry-db but encode zero mathematical content. | Med-High | Semi-automated: scan for structure fields or theorem conclusions that are literally `True`, `trivial`, or significantly weaker than their docstrings claim. Flag for human review (some `True` fields may be legitimate stubs). The `synTaut` linter cannot catch this since the issue is semantic, not syntactic. |
| **Sorry contagion map** | Visualize how each sorry infects downstream theorems. Not just "does theorem X use sorry" but "which N theorems become unprovable if sorry Y is not resolved." Produces a contagion score per sorry enabling priority ordering. | Medium | Build reverse dependency graph from `collectAxioms`/`getUsedConstants`. For each open sorry, compute its transitive downstream impact. High-contagion sorrys (e.g., `spectral_theorem` with 2 sorrys blocking all of Phase 1E, Phase 3, Phase 4) get highest priority. |
| **Honest sorry classification** | Distinguish between: (1) `millennium` -- genuinely open problems (yang_mills_existence_and_mass_gap), (2) `hard` -- known results not yet formalized (stones_theorem_forward), (3) `infrastructure` -- provable with focused effort (generator domain_dense), (4) `dishonest` -- masking vacuous or placeholder content (spectral_theorem with `True` predicate). | Medium | Extend `.sorry-db` schema with an `honesty` field. Currently sorry-db has difficulty ratings but not honesty ratings. The distinction matters: a `dishonest` sorry is CRITICAL regardless of difficulty. |
| **Regression prevention (CI gate)** | Prevent new vacuous proofs, sorry'd types, or `True` placeholders from being introduced in future sessions. One-time audits decay rapidly in an active codebase (51 sessions so far). | Medium | Two approaches: (1) A Lean file `PhysProof/Audit/IntegrityCheck.lean` with `#guard_msgs in #print axioms` assertions that run at build time. (2) A script hook in `make end` that checks sorry count delta, scans for new `True` conclusions, and warns. Approach 1 is more robust (fails the build); approach 2 is more flexible. |
| **Physics-math fidelity checking** | The highest-value audit dimension for this specific project. Does the Lean formalization faithfully capture the physics? E.g., W3 spectral condition claims "forward light cone" but only checks P0 >= 0. W6 covariance says "Poincare transformation" but is `True`. These are not sorry bugs -- they are fidelity bugs. | High | Requires domain knowledge. Semi-automated: for each Wightman axiom, compare the actual Lean type signature against the reference (Streater & Wightman, Ch. 3). Flag mismatches. This is where the audit is most scientifically valuable and where no generic tool can help. |
| **Axiom dependency dashboard integration** | Show axiom health per module on the existing physproof.thisness.us dashboard. Each of the 55 graph nodes gets a health indicator (green/yellow/red) based on sorry contamination and vacuous content. | Med-High | Extend the existing `.sorry-db` schema with per-node `axiomHealth` field. The dashboard already renders nodes with sorry counts; adding health colors is incremental. Data pipeline: audit script -> `.sorry-db` -> `push-dashboard.sh` -> Cloudflare Worker. |
| **Automated `#print axioms` assertions** | Embed `#guard_msgs` checks directly in `.lean` files so unexpected axiom dependencies are caught at compile time, not during manual audits. | Low-Med | Example: `#guard_msgs(drop warning) in #print axioms spectral_theorem` should produce exactly `'spectral_theorem' depends on axioms: [propext, Quot.sound, Classical.choice, sorryAx]`. If a new axiom appears (e.g., from `csimp` smuggling per issue #7463, or from importing an `axiom` declaration), build fails. |
| **Zone-based audit policies** | Different parts of the codebase have different integrity requirements. ItFromBit files MUST be computable (no `noncomputable`, no `Classical.choice`). Analysis files legitimately use `noncomputable section`. QFT axiom files have sorry'd open problems. A uniform policy would produce false positives everywhere. | Medium | Define zones: `strict` (ItFromBit -- no sorry, no noncomputable), `normal` (most files -- sorrys documented, no vacuous), `frontier` (millennium-adjacent files -- expected sorrys for open problems). LeanDepViz's LeanParanoia supports zone-based policies via YAML config, but has Mathlib compatibility constraints. Custom implementation may be simpler. |
| **LeanDepViz integration** | LeanDepViz provides professional-grade dependency graph extraction, sorry/axiom/unsafe metadata per declaration, and multi-checker verification (LeanParanoia, SafeVerify, lean4checker). | Med-High | Outputs JSON with per-declaration metadata. LeanParanoia enforces approved axiom whitelists. SafeVerify compares reference vs implementation. However, the README notes "version compatibility constraints with Mathlib" being addressed. Evaluate compatibility with Mathlib v4.29.0-rc6 before committing. Worth a spike (1-2 hours) to assess. |

## Anti-Features

Features to explicitly NOT build.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| **Auto-fix proofs** | AI-generated proofs are exactly the problem the audit solves. Auto-fixing would produce correct-looking but possibly vacuous or misleading proofs -- creating the illusion of progress while hiding gaps. | Flag issues with actionable context (severity, contagion score, fix strategy). Let humans write proofs. |
| **Auto-strengthen weak axioms** | Replacing `covariance : True` with a guess at the real Poincare covariance axiom risks introducing mathematically wrong formalizations. Getting physics axioms right requires domain expertise and literature review. | Flag the placeholder. Document what the correct axiom should be (reference Streater & Wightman). Provide the type signature it should have. Let a physicist-developer write it. |
| **Proof style linting** | Mathlib's existing linters (`simpNF`, `dupNamespace`, `lambdaSyntax`, `longFile`, `longLine`, `openClassical`, `dollarSyntax`, etc.) handle code style comprehensively. Reimplementing or extending these is outside scope and would create maintenance burden. | Use `#lint` as-is for style. Focus audit tooling exclusively on semantic integrity. |
| **Full Mathlib dependency graph** | Would be enormous (Mathlib is 1M+ lines) and unhelpful for auditing PhysProof's integrity. | Scope all tools to `PhysProof.*` namespace only. |
| **Formal verification of the auditor** | A meta-proof that the audit tool itself is correct. Theoretically pure but practically overkill for a scanning tool. | Write unit tests for audit scripts. Spot-check results manually against known issues (session 049 findings serve as ground truth). |
| **Sorry elimination campaign** | Resolving all 119 sorrys is the project's ongoing multi-session work, not the audit's job. The audit identifies which sorrys are problematic and prioritizes them. | Output a prioritized fix list with contagion scores and honesty classifications. Feed into roadmap for resolution sessions. |
| **Custom type theory extensions** | Adding new axioms to work around difficult proofs is strictly worse than sorry. An axiom introduced to make something "prove" can create inconsistency. | Document gaps honestly with sorry. The `#print axioms` sweep will catch any unauthorized axioms. |

## Feature Dependencies

```
Sorry census (exists) -------> Sorry chain tracing -------> Sorry contagion map
                           |                            |
                           +--> Honest sorry classif.   +--> Axiom dashboard integration
                           |
                           +--> Severity classification

Vacuous proof detection ----> Placeholder axiom detection ----> Physics-math fidelity checking
(new, must build)         |
                          +--> Regression prevention (CI gate)

#print axioms sweep -------> Automated #print axioms assertions (in .lean files)
                         |
                         +--> Sorry chain tracing (uses same collectAxioms API)

Sorry'd type/instance detection ----> Severity classification

Zone-based audit policies (independent, can be built anytime)
LeanDepViz integration (independent spike, evaluate feasibility)
```

Key dependency chains:
- **Vacuous detection** is foundational -- placeholder detection and regression prevention build on it
- **Sorry chain tracing** requires the census but is itself a prerequisite for contagion mapping
- **Regression prevention** depends on vacuous detection being well-defined enough to automate
- **Physics-math fidelity** is the most manual and highest-value check; it can proceed in parallel with everything else
- **LeanDepViz** is an independent evaluation -- assess compatibility before planning around it

## MVP Recommendation

Prioritize (Phase 1 -- immediate audit):

1. **Vacuous proof detection** -- the project's defining problem; session 049 found several instances but did not systematically scan all 60+ files. Start simple: grep for `True` in theorem conclusions, `exists_unique _ True`, theorems proved by `trivial`/`exact trivial`. Then build a custom linter for deeper analysis.
2. **`#print axioms` sweep** -- standard practice, low effort, high signal. Create a single file that imports all modules and runs `#print axioms` on every key theorem. Takes ~1 session to set up.
3. **Sorry'd type/instance detection** -- CRITICAL severity, small search space (~60 files). Grep for `def .* : Type := sorry` and `instance .* := sorry` patterns, then verify programmatically.
4. **Severity classification** -- makes the output actionable. Apply the 4-level scheme to all findings.
5. **Sorry chain tracing** -- reveals false confidence. Use `collectAxioms` to build the transitive dependency graph.

Defer:

- **Contagion map**: Requires chain tracing to be complete first. Build after MVP.
- **Physics-math fidelity checking**: Highest value but requires deep domain expertise per axiom. Do incrementally, one axiom at a time, across future sessions. Start with W3 and W6 (known weak).
- **LeanDepViz integration**: Worth a 1-2 hour spike to evaluate compatibility with Mathlib v4.29.0-rc6. Do not commit engineering effort until feasibility is confirmed.
- **Regression prevention CI gate**: Build after the first full audit establishes what patterns to check for. Premature automation risks false positives on legitimate sorrys.
- **Axiom dependency dashboard**: The data must exist first (from chain tracing). Build after MVP produces the data.
- **Zone-based policies**: Premature until audit findings are fully categorized and the boundary between "strict" and "frontier" zones is understood.

## Existing Ecosystem Tools

| Tool | What It Does | Relevance | Confidence |
|------|-------------|-----------|------------|
| **`#print axioms`** (Lean4 core) | Lists all axioms a declaration transitively depends on, including `sorryAx` | Core tool for axiom sweep. Documented in official Lean4 reference. | HIGH |
| **`#guard_msgs`** (Lean4 core) | Assert expected output from commands; fails if output changes | Regression prevention for `#print axioms` results | HIGH |
| **`collectAxioms`** (Lean4 `MetaM`) | Programmatically collect axioms for a declaration. Bug fixed in v4.23.0 to properly traverse axiom refs. | Building automated axiom sweep in Lean meta-code | HIGH |
| **`getUsedConstants`** (Lean4 `MetaM`) | Get constants referenced by a declaration's value/type | Building dependency graphs | HIGH |
| **`#lint` / `#list_linters`** (Batteries) | Run registered linters; extensible via `@[env_linter]` | Framework for custom PhysProof linters | HIGH |
| **`synTaut` linter** (Batteries) | Detects `forall a b z, e1 = e2` where e1 and e2 are identical expressions | Catches trivial equalities but NOT vacuous `True` conclusions or `exists_unique _ True` | MEDIUM |
| **`defLemma` linter** (Batteries) | Checks whether theorem vs def constructor was used correctly | May flag sorry'd theorems that should be defs | LOW |
| **`checkType` linter** (Batteries) | Validates declaration types are well-formed | Redundant with build | LOW |
| **`unusedArguments` linter** (Batteries) | Flags unused arguments; skips declarations containing sorry | Could catch over-generalized type signatures | LOW |
| **`checkUnivs` linter** (Batteries) | Validates universe level usage | Catches universe issues in polymorphic defs | LOW |
| **LeanDepViz** (external tool) | Dependency graph + multi-checker (LeanParanoia, SafeVerify, lean4checker). Zone-based policies via YAML. JSON output. | Professional-grade audit infrastructure | MEDIUM (Mathlib compat uncertain) |
| **lean-graph** (external tool) | Interactive theorem dependency visualization in browser | Visual exploration, limited audit features | LOW |
| **LeanBlueprint** (external tool) | Progress tracking with `\leanok` tags and dependency graphs for formalization projects | Project management, not integrity auditing | LOW |
| **LeanArchitect** (2026, research) | Automated blueprint generation, auto-derives `\leanok` from absence of `sorryAx` | Complements but doesn't replace targeted audit | MEDIUM |
| **lean4checker** (Lean4 ecosystem) | Independent kernel replay of `.olean` files | Catches corrupted compiled environments; available via `lean-action` CI | MEDIUM |
| **sorry-scan.sh** (PhysProof internal) | Groups sorrys by parent declaration, extracts metadata, maintains `.sorry-db` with 300+ entries | Census layer already exists; needs enhancement for honesty classification and chain data | HIGH |
| **AxCal methodology** (Schwarzschild paper) | Organizational approach: categorize axiom usage by "portal" (choice, classical, compactness) | Conceptual framework, not a tool. Informs how to categorize findings. | LOW |

## Concrete Issue Patterns from PhysProof

The following patterns were identified from reading the actual codebase. These inform what the audit tooling must detect.

### Pattern 1: Vacuous Existential (CRITICAL)
```lean
-- SpectralTheorem.lean:88
theorem spectral_theorem (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    exists! (E : SpectralMeasure T hsa), True := by sorry
-- The `True` conclusion means uniqueness is vacuously satisfied.
-- A proof could provide *any* E and satisfy `True` without proving uniqueness.
-- Should be: exists! E, <actual spectral measure characterization>
```

### Pattern 2: Vacuous Bijection (CRITICAL)
```lean
-- StonesTheorem.lean:428
theorem stones_theorem :
    exists (Phi : { A : ... } ≃ StronglyContUnitaryGroup H), True := by sorry
-- The `True` means the equivalence has no required properties.
-- Even if proved, the result would be mathematically empty.
-- Should state the actual correspondence: Phi A = U_A where U_A(t) = e^{itA}.
```

### Pattern 3: True Placeholder Axiom in Structure (HIGH)
```lean
-- WightmanAxioms.lean:240
covariance : True := trivial
-- A structure field encoding W6 (Poincare covariance of fields).
-- Should specify: U(a,L) phi_alpha(f) U(a,L)^-1 = S(L)_alpha^beta phi_beta(f o L^-1(. - a))
-- Currently `True` means ANY structure satisfies this "axiom".
```

### Pattern 4: Weak Condition Masquerading as Full Axiom (MEDIUM)
```lean
-- WightmanAxioms.lean:219-221
spectralCondition :
    forall (S : Set R), S ⊆ Set.Iio 0 ->
      spectralMeasureH.pvm.proj S = OrthogonalProjection.zero
-- Only checks P0 >= 0 (energy non-negative).
-- The FULL W3 spectral condition requires joint spectrum in forward light cone V+.
-- Documented as "TODO" but could be mistaken for complete by a reader.
```

### Pattern 5: Sorry'd Type Definition (CRITICAL, now resolved)
```lean
-- MassGapFromOS.lean (was previously):
-- noncomputable def YMConfigSpace (G : ...) : Type := sorry
-- Now resolved with: GaugeField (EuclideanSpace R (Fin 4))
-- Pattern to watch for: any `def Foo : Type := sorry`
```

### Pattern 6: Theorem Proved by `trivial` with Non-Trivial Name (HIGH)
```lean
-- MassGapFromOS.lean:170-172
theorem ym_euclidean_covariance ... : True := by trivial
theorem ym_reflection_positive ... : True := by trivial
theorem ym_cluster_decomposition ... : True := by trivial
-- These show as "proved" (no sorry!) but encode zero content.
-- sorry-db marks them as done. A reader sees "euclidean covariance proved."
-- In reality, nothing was proved.
```

### Pattern 7: Sorry Inside a Term Argument (MEDIUM)
```lean
-- YangMillsMassGap.lean:168
qft.hasClassicalLimit (fun _ => sorry)
-- Sorry is in the argument to `hasClassicalLimit`, not in the proof.
-- The classical action being tested is itself undefined (sorry).
-- This sorry won't appear in `#print axioms` of the conclusion type
-- but WILL appear in `#print axioms` of the full theorem.
```

### Pattern 8: Vacuous Polynomial Calculus (LOW)
```lean
-- SpectralTheorem.lean:139-141
theorem functionalCalculus_polynomial ... : True := by
  trivial
-- Named "functionalCalculus_polynomial" but states and proves `True`.
-- Less dangerous than Pattern 1 (honestly proved, just empty).
-- Should either state real content or be removed.
```

## Sources

- [Lean4 Axioms Documentation](https://lean-lang.org/doc/reference/latest/Axioms/) -- `#print axioms`, `sorryAx` semantics -- HIGH confidence
- [Lean4 Validating Proofs](https://lean-lang.org/doc/reference/latest/ValidatingProofs/) -- validation methodology -- HIGH confidence
- [Batteries.Tactic.Lint.Misc](https://leanprover-community.github.io/mathlib4_docs/Batteries/Tactic/Lint/Misc.html) -- `synTaut`, `unusedArguments`, `dupNamespace`, `defLemma`, `checkType`, `checkUnivs` linters -- HIGH confidence
- [Batteries.Tactic.Lint.Frontend](https://leanprover-community.github.io/mathlib4_docs/Batteries/Tactic/Lint/Frontend.html) -- `#lint`, `#list_linters`, `@[env_linter]` extension mechanism -- HIGH confidence
- [Mathlib.Tactic.Linter.Lint](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linter/Lint.html) -- Mathlib-specific linters (`structureInType`, `deprecatedNoSince`, `dupNamespace`) -- HIGH confidence
- [Mathlib.Tactic.Linter.Style](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linter/Style.html) -- style linters (`setOption`, `missingEnd`, `cdot`, `longFile`, `longLine`, `openClassical`) -- HIGH confidence
- [LeanDepViz](https://github.com/cameronfreer/LeanDepViz) -- dependency visualization, LeanParanoia zone-based policy enforcement, SafeVerify cross-version comparison, JSON/DOT/SVG output -- MEDIUM confidence (Mathlib compat unverified)
- [lean-graph](https://github.com/patrik-cihal/lean-graph) -- interactive theorem dependency visualization (Rust + Lean) -- HIGH confidence (simple tool)
- [LeanBlueprint](https://github.com/PatrickMassot/leanblueprint) -- `\leanok` progress tracking for formalization projects -- HIGH confidence
- [LeanArchitect](https://arxiv.org/abs/2601.22554) -- automated blueprint generation, auto-infers `\leanok` from `sorryAx` absence -- MEDIUM confidence (2026 research, not yet widely adopted)
- [Lean4 Metaprogramming Book](https://leanprover-community.github.io/lean4-metaprogramming-book/) -- guide for building custom linters -- HIGH confidence
- [Schwarzschild Curvature Formalization](https://www.researchgate.net/publication/400459124) -- AxCal axiom tracking methodology -- LOW confidence (conceptual, not tooling)
- [Growing Mathlib paper](https://arxiv.org/html/2508.21593v1) -- linting and code quality at scale in Mathlib -- MEDIUM confidence
- [Lean4 v4.23.0 release notes](https://lean-lang.org/doc/reference/latest/releases/v4.23.0/) -- `collectAxioms` bugfix (#8842) -- HIGH confidence
- [lean-action](https://github.com/leanprover/lean-action) -- GitHub Actions CI for Lean projects, includes lean4checker -- HIGH confidence
- [csimp axiom smuggling issue #7463](https://github.com/leanprover/lean4/issues/7463) -- `@[csimp]` can smuggle axioms into proofs -- HIGH confidence
- PhysProof codebase (direct analysis of SpectralTheorem.lean, StonesTheorem.lean, WightmanAxioms.lean, MassGapFromOS.lean, YangMillsMassGap.lean) -- PRIMARY SOURCE
