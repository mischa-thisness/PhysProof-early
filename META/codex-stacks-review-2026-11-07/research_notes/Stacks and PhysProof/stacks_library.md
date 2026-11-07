# Stacks library and PhysProof integration

## What is the actual library and what has been verified?

### Takeaway

Stacks is a reusable Lean library with an especially useful source-to-formalization index. Its current code is ahead of its README version description, but behind PhysProof's compiler pin. This review inspected package metadata, the import roots, selected source declarations and live AXLE environment metadata; it did not build Stacks, replay its proofs, or audit all statements.

### Cited Findings

- GitHub's live `git/ref/heads/main` endpoint returned `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`. That commit is titled “chore: bump version to v4.35.0 (#7)”. All source conclusions below should be bound to this revision, not a mutable `main`. [Commit](https://github.com/AxiomMath/Stacks/commit/5ed82d14634e8d9576bb844c7bd4e3da66d450e7)
- The actual `lean-toolchain` is `leanprover/lean4:v4.35.0`; `lakefile.toml` requires Mathlib `v4.35.0`, and the manifest resolves Mathlib to `56a005855ea17e0b0958f73ec801ae140b0a1679`. The README still says `v4.34.0-rc2`, so follow the pinned configuration files. [Toolchain](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/lean-toolchain), [Lake configuration](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/lakefile.toml), [Manifest](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/lake-manifest.json)
- `Stacks.lean` publicly imports both `StacksCore` and `StacksFrontier`. These are separate Lake libraries and all three are default build targets. Counting `public import` lines in the two root files at the exact revision gave 445 Core imports and 62,527 Frontier imports. These are import-list counts, not declaration totals or an independently validated module census. [Aggregate root](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/Stacks.lean), [Core root](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore.lean), [Frontier root](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksFrontier.lean)
- The README describes roughly 63,000 modules, substantial full-build memory/time, and a compiled Stacks cache as planned. Its documented cache command obtains Mathlib's artifacts. It claims no `sorry` or `native_decide` and only `propext`, `Classical.choice`, and `Quot.sound`; this investigation did not independently reproduce that claim. The Lean library is Apache-2.0; the original Stacks text has a distinct GNU FDL license. [README](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/README.md), [License](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/LICENSE)
- `formalization.yaml` records original-text commit `a5811b23a9bfc23256ca49035d7e121533dd6f29`, chapters 1–109, and excludes exercises and obsolete chapters. It declares review status `self-assessed`: Core has human review; Frontier is described as building, axiom-clean, and statement-checked but not yet human-reviewed. It says development occurred in an internal Axiom repository. These fields provide unusually useful scope and provenance, without constituting an independent certificate. [Formalization metadata](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/formalization.yaml#L15)
- Public `.github` contents at inspection consisted of `ISSUE_TEMPLATE`; `.github/workflows` returned 404. This establishes that no GitHub workflow configuration was found at that path, not that no private or external CI exists. No full-build or axiom-audit receipt was inspected. [Public directory](https://github.com/AxiomMath/Stacks/tree/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/.github)
- The contribution contract requires faithful source statements, reuse of existing definitions, Mathlib conventions, and no new axioms/admissions/native decision axioms. New formalizations and reviews require a blueprint approved by maintainers; small fixes may go directly to PR. [Contributor guide](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/CONTRIBUTING.md)

### Inferences

- Adopt the distinction between proof checking and source fidelity immediately at the information-design level. A kernel check certifies the Lean proposition; an independent mathematical review checks whether that proposition expresses the intended claim.
- Prefer individual modules over `import Stacks` for a pilot. The aggregate deliberately brings both review tiers and a very large dependency surface into scope.
- A PhysProof integration needs a deliberate compatibility port or selected lemma transfer. Merely adding the dependency cannot be called compatible: PhysProof is on `v4.36.0-rc2`, Stacks on `v4.35.0`.
- Preserve provenance and licensing when adapting code; link original mathematical statements instead of indiscriminately reproducing the original textbook's prose.

### Gaps

- No full source scan, compile, independent-kernel replay, transitive axiom census, performance measurement, or closure-wide semantic review was run. Source inspection cannot certify the advertised coverage or coherence of all ~63,000 modules.
- No automatic “Core imports only Core” enforcement was tested. A trust-oriented PhysProof import should inspect actual transitive dependencies, not rely only on the first module's folder name.
- The AxiomProver agent orchestration implementation is not established as available to install by this library's public package files.

## Which mathematical components could PhysProof actually use?

### Takeaway

The strongest concrete pilot is a degree-zero comparison between PhysProof's finite down-set gluing and Stacks/Mathlib's sheaf and Čech machinery. Algebraic and categorical modules are a useful source of future lemmas, but no inspected module directly supplies constructive Yang–Mills analysis, a mass gap, or an empirical physics result.

### Cited Findings

- PhysProof at `ef1273f8925a327a336a40fbf26621847334c5a2` uses Lean/Mathlib `v4.36.0-rc2`; its Mathlib manifest revision is `9d581dfff2e41de989072ea63abf3daf69311520`; QuantumInfo is `9eed7dc0387f29f24f6f746163d4d9613de0c680`. [PhysProof toolchain](/home/mischa/projects/PhysProof-worktrees/codex-stacks-review-2026-11-07/lean-toolchain), [Lake configuration](/home/mischa/projects/PhysProof-worktrees/codex-stacks-review-2026-11-07/lakefile.toml), [Manifest](/home/mischa/projects/PhysProof-worktrees/codex-stacks-review-2026-11-07/lake-manifest.json)
- PhysProof's `CechSetCohomology.lean` has `LocalFamily`, `IsCompatible`, `GluesTo`, and `GluingProperty` at lines 146–211. `gluingProperty_holds` (217) uses `[Inhabited A]` to extend outside the covered region; `gluesTo_unique_on_cover` (233) proves uniqueness only on covered vertices. Its H1 uses arbitrary groups, and H2 uses a documented fixed multiplication-order convention; these are not automatically the abelian categorical cohomology objects in Stacks. [PhysProof source](/home/mischa/projects/PhysProof-worktrees/codex-stacks-review-2026-11-07/PhysProof/CategoryTheory/CechSetCohomology.lean:146)
- `StacksFrontier.CategoryTheory.Sites.CechComplex` augments Mathlib's existing `cechComplexFunctor` with explicit intersections, projections, and differential formulas, including `d_zero_comp_π`. Its products are intersections when specialized to a lattice; its augmentation is relative to the terminal object. The file explicitly leaves the sheaf-to-kernel implication to another module. [Čech complex source](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksFrontier/CategoryTheory/Sites/CechComplex.lean)
- `Stacks.CategoryTheory.CechComplex.isLimitAugmentationFork` and `homologyZeroIsoOfIsSheaf` in `CechSheaf.lean` discharge that implication for a sheaf and a family whose arrows cover the terminal object. The isomorphism additionally assumes degree-zero homology exists. `existsUnique_isIso_homologyZero_of_isSheaf` assumes an abelian value category. These are useful exact targets for a comparison, not a license to equate arbitrary set/group cochains with them. [Degree-zero source, declarations at lines 146–179](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksFrontier/CategoryTheory/Sites/CechSheaf.lean#L146)
- Core's `CategoryTheory/Sites/Descent/DescentData.lean` adds no new declarations: it maps source tags to existing Mathlib pseudofunctor descent definitions. Its comments explicitly refuse to tag a superficially similar theorem whose hypotheses are incomparable to the original. This is an excellent model for PhysProof source mapping and a useful mathematical reference that may avoid adding Stacks at all. [Descent correspondence](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore/CategoryTheory/Sites/Descent/DescentData.lean)
- Core's snake-lemma module registers Mathlib's existing snake lemma, and adds `CategoryTheory.ShortComplex.Exact.exact_kernelShortComplex` and its cokernel dual for commutative ladders in an abelian category. These extend real common Mathlib structures rather than introducing a parallel snake lemma. [Snake lemma source](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore/Algebra/Homology/ShortComplex/SnakeLemma.lean#L36)
- Core's `CategoryTheory.hasRightDualOfRetract` proves dualizability passes to a retract in an idempotent-complete monoidal category; its docstring explains Mathlib's left/right naming versus the source. This is relevant if PhysProof later formalizes categorical quantum subsystems or retracts, but neither reviewer found an existing consumer in the bounded search. [Duals of retracts](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore/CategoryTheory/Monoidal/Rigid/Retract.lean#L71)
- Core's `Algebra.IsSplit.finite_central_simple` and `matrix_size_eq_degree` provide finite central-simple algebra facts, carefully using cardinal rank where finite rank would hide infinite-dimensional cases. They are candidates for future finite-dimensional observable-algebra classification. This is algebraic infrastructure, not analytic von Neumann algebra or QFT construction; no current consumer was established. [Central-simple source](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore/Algebra/Split/CentralSimple.lean#L43)
- Frontier has `MonoidAlgebra.extOneEquivGroupCohomologyOne` linking representation extensions and first group cohomology. Its source develops the cocycle computation through free presentations; it should be considered only when a specific representation-extension problem arises, not inferred to solve general gauge-bundle topology. [Representation cohomology source](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksFrontier/RepresentationTheory/GroupAlgebraExtOneCohomology.lean)

### Inferences

Recommended bounded pilot, ordered by increasing cost:

1. **Source search and specification:** choose the existing degree-zero gluing theorem as the PhysProof consumer. Search current Mathlib first, using Core's source mappings; a successful pilot may need no Stacks dependency.
2. **Concrete finite site:** turn principal down-sets into opens of the relevant finite preorder/topology. Either restrict the ambient space to the union of the chosen cover or require that the cover reaches every vertex. This addresses the difference between PhysProof's default-valued extension and unique sheaf gluing.
3. **Two explicit bridges:** first relate `LocalFamily`/`IsCompatible`/`GluesTo` to a genuine sheaf-of-functions matching-family condition; separately specialize values to an abelian group/module and relate degree-zero cocycles to the categorical Čech kernel. Prove the correspondence maps, not merely similarly worded theorems.
4. **One reusable consequence:** identify degree-zero cohomology with global sections for the chosen finite site, instantiate a nontrivial overlapping cover, and retain the existing incompatible-family example as a negative control. Preserve all existing H1/H2 statements and witnesses.
5. **Compatibility and evidence:** in a newly authorized claimed worktree, port only the needed dependency closure to the current PhysProof toolchain or use a reviewed, attributed adaptation. Record upstream SHA, exact imported declarations and source tags; run targeted wrapper builds and exact-input axiom checks. Submit to the named integrator; no wholesale root import or toolchain downgrade is needed as a starting assumption.

For a later Chern-class or gauge-bundle programme, Stacks' sheaves, descent, torsors and homological algebra could help organize definitions and discrete obstructions. Smooth differential geometry, analytic integration, positivity, constructive measures and spectral estimates still need their own proven bridges. Algebraic Chern/cohomology machinery cannot silently replace a placeholder smooth invariant.

### Gaps

- The finite-site adapter and theorem comparison above are proposals, not implemented proofs. Mathematical compatibility is plausible but not established by compilation or semantic equivalence.
- No existing consumer was identified for the central-simple, dual-retract or Ext examples. Keep them in the searchable inventory rather than importing speculative infrastructure.
- No claim is made that Stacks lacks all analytic results; the present assessment is a bounded source inspection, not a semantic absence proof over the whole repository.

## How does AXLE fit, and what should the pilot require?

### Takeaway

AXLE is a separate Lean utility service, not Stacks and not the released AxiomProver orchestration system. It could assist proof extraction, checking and signature-preservation experiments, but the live service currently lacks both a Stacks environment and PhysProof's pinned compiler environment.

### Cited Findings

- AXLE's official documentation lists checking, verification against a fixed statement, declaration extraction, proof-state extraction, transformations, simplification, repair and disproof tools. It offers web, Python, CLI and HTTP interfaces. [AXLE documentation](https://axle.axiommath.ai/v1/docs/)
- Live connected `list_environments` readback during this investigation listed Mathlib environments through Lean 4.35.0, plus `cslib` (4.35.0), `physlib` (4.34.1), and `primegapslib` (4.33.0-rc1). It returned neither `Stacks` nor `PhysProof`, nor 4.36.0-rc2. `physlib` is a distinct project and is not PhysProof. The environment list is discoverable via the documented API. [Environment discovery](https://axle.axiommath.ai/v1/docs/setup/configuration/), [Live environment endpoint](https://axle.axiommath.ai/v1/environments)
- `verify_proof` defaults to replacing candidate imports with the environment's default header. It can compare fixed definitions/signatures, reject unpermitted axioms and admissions, and report both Lean and tool errors. Its own documentation says it trusts the Lean environment and is unsuitable as the sole adversarial checker; it points to independent verifiers. [Verification semantics](https://axle.axiommath.ai/v1/docs/tools/verify_proof/)
- Stacks' source attributes build on Mathlib's `CrossRefAttribute`, extending tag handling and providing `add_to_stacks`. PhysProof could adopt the source-linked declaration pattern while retaining its own claim IDs, without importing the mathematical Stacks aggregate. [Tag implementation](https://github.com/AxiomMath/Stacks/blob/5ed82d14634e8d9576bb844c7bd4e3da66d450e7/StacksCore/Tactic/StacksAttribute.lean)

### Inferences

- Use AXLE first for standalone experiments that actually fit a supported Mathlib environment. Every result needs the exact environment and processed source recorded; a success after imports were replaced is not evidence that PhysProof compiled.
- To validate a real Stacks-to-PhysProof bridge, prefer the local pinned wrapper build and existing axiom/replay gates. An exact custom hosted environment might later help, but its availability and cost have not been established.
- A useful adoption order is: source index now, one mathematical bridge next, broader dependency only after measured reuse justifies maintenance and compilation cost.
- Copy the careful correspondence commentary in the reviewed modules: name differences in hypotheses, universe levels, conventions, scope and missing clauses. This practice is as valuable to PhysProof as importing another theorem.

### Gaps

- No remote Lean proof was sent, no service purchase or account change occurred, and no repository dependency/toolchain was changed.
- AXLE environment inventory is time-sensitive; re-query at implementation. No guarantee of private/custom environments was inferred from the public service.
- The default import-substitution semantics make a naive hosted compatibility check misleading; the current environment mismatch remains unresolved.
