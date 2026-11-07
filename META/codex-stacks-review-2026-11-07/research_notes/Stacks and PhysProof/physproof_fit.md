# PhysProof fit and adoption proposal

## What does PhysProof already have and what is missing?

### Takeaway

PhysProof already has much of the hard machinery behind the Stacks presentation: declaration dependencies, source excerpts, axiom closure, source-linked explanations, reading tours, and distinct validation evidence. The strongest adaptation is a library-first public entry point, permanent result identities, and a first-class semantic-review axis. These should be views over the existing records rather than another proof database or an immediate reorganization of Lean files.

### Cited Findings

- This is a read-only source assessment of PhysProof commit `ef1273f8925a327a336a40fbf26621847334c5a2`, initially checked in the canonical checkout and then in the parent's isolated worker at the same commit. No proof build, external kernel replay, public-site readback or integration was performed in this research. The source pins Lean `leanprover/lean4:v4.36.0-rc2`, Mathlib input `v4.36.0-rc2`, Mathlib manifest SHA `9d581dfff2e41de989072ea63abf3daf69311520`, and QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680`. — [Lean pin](/home/mischa/projects/PhysProof/lean-toolchain:1), [package pins](/home/mischa/projects/PhysProof/lakefile.toml:14), [resolved revisions](/home/mischa/projects/PhysProof/lake-manifest.json:4)
- PhysProof's architectural anchors are computation, an information bridge, and physics, with explicit trust boundaries for the proposed bootstrap. Source architecture distinguishes physical models and empirical claims from formal bridges. — [architecture](/home/mischa/projects/PhysProof/docs/ARCHITECTURE.md:358)
- The existing Proof Atlas reads compiler `.ilean` declarations and reference usages, then joins declaration index, signature registry, axiom closure, sorry records, narratives, stratification, kernel-trust report, and Git history. It already has what a provenance-aware library page needs. — [Atlas producer](/home/mischa/projects/PhysProof/scripts/build-proof-atlas.py:1)
- Atlas is a standalone GPU page with source-bound generated payloads. It has full declaration names, reverse dependency edges, a Book organized by continents/modules, authored chapter introductions, guided tours, and deep links. Existing declaration links use `d:<fullName>`; numeric indices do not survive rebuilds. — [Atlas data and URLs](/home/mischa/projects/PhysProof/dashboard/src/atlas/README.md:32), [Book and tours](/home/mischa/projects/PhysProof/dashboard/src/atlas/README.md:93)
- Source files already carry module-level dashboard IDs, natural-language descriptions, references, and links; e.g. `bf_it_from_bit`. That is a useful base but not the same thing as an independently persistent identifier for each mathematical result across declaration renames or decomposition into several Lean declarations. — [example module metadata](/home/mischa/projects/PhysProof/PhysProof/Foundations/ItFromBit/ItFromBit.lean:1)
- The proof-kind taxonomy already distinguishes genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only, and sorry-transitive. The guide explicitly says `genuine` is the default when no detector fires and is not independent semantic review. — [proof-kind meanings](/home/mischa/projects/PhysProof/docs/DASHBOARD-GUIDE.md:162)
- Progress already separates source, build, kernel replay, and publication with revisions and unknown/stale states. It measures unchanged-signature cohorts, assumption changes and compiler-observed reuse, instead of treating disappearance as progress. — [progress evidence contract](/home/mischa/projects/PhysProof/docs/DASHBOARD-GUIDE.md:195), [signature comparison implementation](/home/mischa/projects/PhysProof/scripts/build-progress-observatory.py:97)
- Empirical annotations already keep source/provenance audits distinct from reviewed physical derivations and independent experimental reproduction. The sample record includes author, date, finding, check, limits, next action, source hashes, and steps. This is a useful pattern for a result-review record. — [validation review schema and example](/home/mischa/projects/PhysProof/data/validation-evidence-reviews.json:1)
- Source-backed explanatory figures are already explicitly editorial annotations that do not replace journals, heartbeats, capsules, or proof receipts. — [research explanations](/home/mischa/projects/PhysProof/dashboard/src/html/research-explainers.js:1)
- PhysProof's local claim registry coordinates exact paths in shared-Git-directory worktrees; it does not provide cross-machine ownership. Integration, submission, review and publication are separate. — [claim boundaries](/home/mischa/projects/PhysProof/docs/COORDINATION.md:122), [handoff and evidence stages](/home/mischa/projects/PhysProof/docs/COORDINATION.md:431), [cross-machine limit](/home/mischa/projects/PhysProof/docs/COORDINATION.md:510)
- Statement-repair records already have persistent project/decision IDs, reviewed acceptance gates and explicit limits. They distinguish specification approval from authorization to migrate live statements. — [repair records](/home/mischa/projects/PhysProof/docs/statement-repairs.json:1)
- Selected theorem verification already has a source-bound, fresh-rebuild, explicit dependency-closure workflow using all bundled checkers. It does not certify omitted declarations or physical assumptions, and it intentionally does not treat whole-project open statements as a clean export. — [selected closure verification](/home/mischa/projects/PhysProof/docs/REPRODUCIBILITY.md:54), [receipt scope](/home/mischa/projects/PhysProof/docs/REPRODUCIBILITY.md:138)

### Inferences

1. **Make the public organizing object a mathematical result.** Start with a curated result catalogue for three anchor journeys, not all declarations simultaneously. Each result has a permanent ID, short title, exact plain-language claim, source/literature references, a many-to-many mapping to Lean declarations, known assumptions, proof and semantic-review states, and the next genuine obstruction. Declarations remain searchable implementation units. Keep generated numeric IDs and source line numbers as locations, not permanent identities. Renaming a file or declaration preserves the result ID with redirects; changing the scientific claim creates a version or explicitly superseding result rather than laundering an old review.
2. **Add a review axis, not a replacement taxonomy.** A result could be `source-mapped`, `machine-checked`, `semantic-review-pending`, `reviewed`, `challenged`, or `superseded` on independent fields. Human review should record reviewer, date, source/statement hash, cited mathematical formulation, hypotheses, domain, definitions, and nonvacuity/negative controls. Changed assumptions or statement bytes stale the review rather than silently inherit approval. An AI review must be identified as AI review. Existing `genuine` should retain its documented meaning and public counts should not be redefined by the UI change.
3. **Present “Reviewed”, “Frontier”, and “Open claims” as metadata views first.** Keep the scientific-role axis—mathematical theorem, specification, model-dependent result, empirical validation, interpretation—independent of axiom closure, semantic review, and lifecycle state. Classify mathematical assumptions separately from machine dependencies. A reviewed theorem under explicit physical axioms may be a valid conditional result; it does not become unconditional. Reserve a clean reusable export for declarations with the intended standard-axiom closure, reviewed statements, and current receipt. Avoid immediately splitting the directory tree into `PhysProofCore` and `PhysProofFrontier`: that would create significant import and governance work before proving the UX value.
4. **Separate the graph's questions.** Provide tabs or toggles for compiler dependencies, prose/literature citations, open proof prerequisites, empirical links, and review/repair history. The existing Atlas compiler edges should not be relabeled as all logical prerequisites. Allow a result page to show dependencies and consumers in a readable list before opening the large graph. This mirrors the site/library relationship without sacrificing PhysProof's more detailed evidence channels.
5. **Add an external contribution blueprint to existing task ownership.** A public task should state the exact intended theorem, existing Lean formulation, source, reused definitions/lemmas, proof strategy, acceptance check, expected scope and current owner. A maintainer's mathematical approval and a local atomic path claim answer different questions. Keep the local registry as the ownership system, and connect public review tasks to it rather than treating a public issue or timestamp as a machine lock.
6. **Use milestones with retained boundaries.** Example journeys: a finite circuit statement through information theory; a finite-grid cluster result; the continuum Yang–Mills construction with open prerequisites visible. Count reusable reviewed results and actual downstream consumers; measure scope gains, not raw lines of code or sorries closed in isolation.

### Gaps

- This was a bounded source pass, not a repository-wide proof or semantic audit. No absence claim is made that every other file lacks a stable identifier or review record.
- The current canonical project source and the isolated source at the stated commit were inspected. The public dashboard's deployed revision was not read back by this researcher.
- Existing metadata provides much of the necessary structure, but a repository-wide per-result semantic-review registry was not established in this pass. Proposed new record names and URLs below are design suggestions.

## What would a concrete PhysProof result page show?

### Takeaway

The coherent cluster information theorem is a strong initial example because its statement has an exact finite-model domain, an iff with a simple region criterion, and an explicit failure case. The catalogue can make this attractive without promoting it to a general area law, error-correction result, or physical experiment.

### Cited Findings

- `PhysProof.GridAreaLaw.threeBoxClusterCoherent_full_information_iff` concerns reductions of the actual coherent plus/minus vectors on a `3 × 3` grid, with a uniform binary classical label. A binary POVM obtains `Real.log 2` nats exactly if region A contains `(1,2)` or `(1,1)` or both `(0,1)` and `(0,0)`. — [exact theorem](/home/mischa/projects/PhysProof/PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:87)
- The companion theorem states that outside that region criterion, every finite-outcome POVM has zero measured classical label information. Eligible regions may still admit uninformative measurements. The file explicitly does not claim an accessible-information supremum, general recovery, or quantum error correction. — [scope](/home/mischa/projects/PhysProof/PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:4), [zero-information theorem](/home/mischa/projects/PhysProof/PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:60)
- The file ends with `assert_pure_kernel` source guards for the relevant declarations. This research inspected the guards and proof text, but did not execute a fresh build or independent replay. — [source guards](/home/mischa/projects/PhysProof/PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean:141)
- The related logical-Z support module separately classifies one fixed code action. Its scope text explicitly distinguishes that theorem from generic code distance, gate arity, circuit depth, or recovery channels. This is an example of adjacent results that deserve separate result cards even when a narrative connects them. — [logical action scope](/home/mischa/projects/PhysProof/PhysProof/Targets/GridThreeBoxClusterLogicalZSupport.lean:4)

### Inferences

A proposed card, with a provisional identifier such as `PP-QI-0001`, could read:

> **Where can one classical bit be read?** For the specified coherent cluster pair on the finite 3 × 3 qubit grid, a region supports a binary measurement recovering the whole uniformly distributed label exactly when it contains F, G, or both H and K. Outside that condition, every finite-outcome measurement yields zero label information.

Below that paragraph:

- **Model:** two explicitly defined normalized vectors, finite grid and qubits, uniform binary prior.
- **Theorem:** exact Lean signature and a link to the source at the selected revision.
- **Mathematical scope:** existence of a full-information measurement; separately show the universal zero-information result off the criterion.
- **Evidence:** source guards present; build, replay, semantic review and publication populated only by their matching receipts. Do not assign green current status merely from this review.
- **Explore:** click cells in a 3 × 3 region selector and display the theorem's criterion, explicitly a visualization of the formal finite model rather than a new simulation or experiment.
- **Use in Lean:** smallest verified import plus the actual theorem name, with toolchain/revision alongside it.
- **Next question:** the specific still-open generalization, taken from an owned task or a reviewed research proposal, not automatically inferred from the theorem's name.

The page can link to logical-Z support as a related result, but should not fuse measured classical information, phase-gate locality, and general quantum recovery into one broad “information is recoverable” badge.

### Gaps

- `PP-QI-0001`, the page design and selector are proposed and have not been allocated or implemented.
- This researcher did not examine all project-wide dependents of the theorem or authenticate historical build/publication claims. A catalogue pilot must attach exact evidence before assigning those statuses.

## How should adoption and mathematical reuse proceed?

### Takeaway

First test the organization model on a small, carefully reviewed collection. Treat adding Stacks as a mathematical dependency as a separate experiment that succeeds only if an exact theorem is both compatible and useful to a real PhysProof consumer. The best local comparison candidate is degree-zero gluing; higher cohomology and gauge geometry require explicit bridges.

### Cited Findings

- PhysProof's `CechSetCohomology` is deliberately set-level machinery on principal down-sets of a directed graph. Local sections are assignments on reached vertices. Its gluing theorem assumes `[Inhabited A]` because it fills values outside the covered region with a default. Uniqueness is asserted only on the covered region. — [definitions and gluing](/home/mischa/projects/PhysProof/PhysProof/CategoryTheory/CechSetCohomology.lean:146), [gluing construction](/home/mischa/projects/PhysProof/PhysProof/CategoryTheory/CechSetCohomology.lean:205)
- The same module's one-cochains have one group element per pair of indices; overlap-varying coefficient sheaves are explicitly future work. Degree one supports arbitrary nonabelian coefficient groups. Degree two is a fixed ordered identity, explicitly warning that nonabelian H² is delicate. — [design boundary](/home/mischa/projects/PhysProof/PhysProof/CategoryTheory/CechSetCohomology.lean:88), [H1](/home/mischa/projects/PhysProof/PhysProof/CategoryTheory/CechSetCohomology.lean:250), [H2 convention](/home/mischa/projects/PhysProof/PhysProof/CategoryTheory/CechSetCohomology.lean:316)
- PhysProof's `secondChernNumber` in its bundle curvature file is explicitly the constant-zero placeholder. The comments name missing differential-form integration and Chern-Weil/de Rham/Čech work; the subsequent bound is labeled placeholder-trivial. — [Chern-number boundary](/home/mischa/projects/PhysProof/PhysProof/Geometry/FiberBundle/Curvature.lean:846)
- PhysProof retains policy-protected philosophical admissions and open physical models; its verification procedure distinguishes these from selected clean theorem closures. — [intentional open statements and selected verification](/home/mischa/projects/PhysProof/docs/REPRODUCIBILITY.md:54), [protected admissions policy](/home/mischa/projects/PhysProof/AGENTS.md:168)
- The project already has a source-signature and review-binding mechanism to avoid attributing unchanged-theorem progress to changed statements. — [comparison guard](/home/mischa/projects/PhysProof/scripts/build-progress-observatory.py:97), [exact historical review binding](/home/mischa/projects/PhysProof/scripts/build-progress-observatory.py:241)

### Inferences

**Stage 1: catalogue prototype (proposed, no dependency change).** Curate roughly 10–20 result cards across the three anchors. Include the finite cluster example, a computation theorem, one explicitly conditional physical result, one open construction target, and one negative control. Proposed implementation files could be an authored `data/result-catalog.json`, a result-catalogue producer, and a small `/library` route using existing shared chrome. Reuse `.decl-index.json`, `.signature-registry`, axiom census and progress/receipt readers. Retain Atlas, Live, research journal and original records as linked views.

Acceptance should be operational: every selected card resolves its exact declarations; external references and declaration/statement revisions are preserved; broken/stale receipts show unknown; one-to-many formalizations display correctly; original-name redirects survive a controlled rename fixture; prose source links work; a user can go from claim to assumptions, source and consumers without needing to understand the whole Atlas. Use existing JS syntax/build/browser checks for actual implementation, plus focused meaningful tests for stale-review invalidation and ID continuity.

**Stage 2: semantic review and reusable core (proposed).** Add an independent, explicit review record for those cards. Require reviewed exact types and definitions, nonvacuity where relevant, mathematical source comparison, and declared scope. Keep AI/human reviewer attribution. Build a small import facade only after each selected closure passes the existing source-bound selected-theorem workflow. Promote reviewed closures, not entire files because a module name looks trustworthy. Do not relabel all current `genuine` records as human-reviewed or change public totals as a by-product.

**Stage 3: one Stacks comparison package (proposed, separate from UI).** On the versions identified by the library researcher, compare the current local set-level gluing construction with an actual Stacks/Mathlib sheaf construction over the finite down-set topology. Cover the whole vertex space, or restrict the base space to the covered union, before claiming equivalence to ordinary unique sheaf gluing. Spell out whether coefficients are sets, groups, or abelian groups. A degree-zero bridge is a credible first deliverable; do not promise an automatic H1/H2 port. First determine whether the needed theorem already exists in PhysProof's pinned Mathlib, since a Stacks tag registration alone adds no new proof API.

The experiment succeeds if an exact bridge theorem compiles with the selected pins, has the required closure, and one named PhysProof consumer uses it with unchanged mathematical content. It may also succeed as a justified no-adoption result: if Mathlib already supplies the theorem or adapters outweigh reuse, use Stacks as a discoverable reference without making it a project dependency. Record import/build size and maintenance cost as practical outputs. Any toolchain migration must be its own coordinated project decision, not an incidental package-install side effect.

**Later possibilities.** Sheaves/descent, central simple algebras, duals and retracts can be searched for concrete future consumer needs. They are mathematically plausible adjacent infrastructure, not currently established accelerators for the Yang–Mills mass gap or AWARENESS. Algebraic-geometric Chern classes alone do not supply smooth manifold integration, analytic estimates, continuum limits or QFT reconstruction.

### Gaps

- The external library agent owns the exact Stacks toolchain, source names, license and CI findings; combine these local findings with that agent's pinned source evidence.
- No concrete central-simple-algebra or rigid-category consumer was identified in this bounded local pass. It would be premature to adopt those modules for hypothetical use.
- No compatibility build, package dependency addition, formal bridge, UI prototype, claim of peer review, external contribution or publication was made by this researcher.
