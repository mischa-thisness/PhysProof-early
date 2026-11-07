# Stacks public design and contribution model

## What does Stacks actually provide, and what did this review cover?

### Takeaway

The strongest lesson is an integrated reading-and-reuse experience: a permanent mathematical item connects source text, Lean statements, implementation, dependencies, consumers, and a contribution path. The release is ambitious and useful, but the site's broad completion language should be read with its documented review tiers and outstanding tasks. This review inspected public product surfaces and policies; it did not audit 663,090 declarations or rebuild the library.

### Cited Findings

- On November 6, 2026, America/Denver date, the rendered homepage displayed 62,975 Lean files, 663,090 declarations, and 15.8M lines of Lean. Its main navigation is Home, Graph, Library, Contributing, Blog, GitHub. These are observed site counters, not independently recounted source totals. The visual uses a restrained dark layout, serif heading, short explanatory prose, a dependency city, and two main actions. — [Homepage](https://stacks.axiommath.ai/)
- The November 4 launch article describes coordinated hierarchical agents, Mathlib reuse, common interfaces, multi-agent semantic audits, downstream integration checks, and targeted review of foundational definitions. It also reports counterexamples and mathematical repairs. These are Axiom's descriptions of its process, not results this review independently certified. — [Axiom launch article](https://axiommath.ai/research/the-stacks-project-formalized/)
- The README says every tag with formalizable content has been formalized, while examples, exercises, and remarks still remain contributor tasks. It describes two importable tiers, claims standard axioms only, and warns that a full build covers about 63,000 modules and needs considerable time and memory; a Stacks binary cache is planned. — [Repository README](https://github.com/AxiomMath/Stacks)
- The original Stacks Project describes itself as an evolving reference for graduate students and researchers, with commutative algebra, schemes, varieties, and algebraic spaces supporting the theory of algebraic stacks. It is designed for online navigation and maintained through human contributions. Axiom's Lean project is a separate project. — [Original Stacks overview](https://stacks.math.columbia.edu/about)

Coverage ledger:

| Surface | Method and coverage | Limit |
|---|---|---|
| Home | Browser screenshot and accessibility tree; textual fetch | Counters are site data |
| Graph | Opened graph, inspected controls, searched 00DS, inspected neighborhood details | One concrete tag; no exhaustive graph validation |
| Library | Opened 00DS from graph, inspected Lean proof, source link and dependency counts | Sample is an existing Mathlib theorem |
| Contributing | Read task board, categories, selected example, and generated blueprint modal | No task claimed or external draft submitted |
| Blog | Read complete launch article | Process claims not independently audited |
| README and contributor guide | Read official repository documents | No build run |
| Original Stacks | Read about, tag system, API policy, and maintainer's AI-submission notice | Did not ingest the full textbook |
| Public issues | Read current list and issues 3, 4, 5, and visible portions of 8 | Issue allegations distinguished from reproduced behavior |
| HTTP routing | Bounded direct GETs to home, library, contributing | Three routes only |

### Inferences

- Stacks' organizing achievement is a coherent public mathematical library. A beautiful graph reinforces that coherence, but the reusable declarations and explicit mappings do the intellectual work.
- “Fully ingest” should mean comprehensive product/repository/documentation review with explicit source sampling. It would be inaccurate to claim semantic inspection of the whole mathematical corpus in this research pass.
- PhysProof should borrow the coherence and reader journey. It need not use Stacks' total line count or declaration count as a progress target.

### Gaps

- No independent verification of Axiom's complete-corpus soundness, semantic fidelity, full tag coverage, or audit pipeline was performed here.
- No authenticated evidence tying the live site data to a complete reproducible release build was established by this product review.
- No review-throughput measurements or counts of human-reviewed versus Frontier declarations were established here.

## Which public design and governance ideas transfer to PhysProof?

### Takeaway

Adopt stable mathematical identifiers, source-to-formalization mappings, separate proof and review status, and an actionable contribution queue. Keep PhysProof's scientific distinctions: a valid theorem, a faithful model, an empirically supported interpretation, and a public release receipt are separate facts.

### Cited Findings

- Original Stacks tags identify mathematical items independently of file names and numbering. A tag survives movement, renaming, and even removal of a mistaken result; removal leaves an explanation. The tag system can cover definitions, propositions, exercises, equations, sections, and other items. — [Tags explained](https://stacks.math.columbia.edu/tags)
- The graph offers Treemap and City layouts, source hierarchy navigation, tag search, and separate toggles for Lean references and natural-language citations. Its nodes represent tagged declarations; its level is dependency distance among tagged declarations. In the sampled tag 00DS, the inspector said no other tagged Lean declaration was used, while showing 16 Lean consumers. This is not a claim that the theorem has no Lean dependencies at all. — [Graph, sample 00DS](https://stacks.axiommath.ai/graph?tag=00DS)
- The rendered library reported 16,582 tags, formalized or not, across 107 chapters and 2,815 sections. Tag 00DS mapped to `Ideal.subset_union_prime`, displayed an “In Mathlib” label, and linked to Mathlib source at revision `16edf57de7933555826307a3d81b4391a3657a09`. It separately displayed Lean references/consumers and natural-language citations/cited-by. Its linked SGA reference was labelled more general. — [Library, sample 00DS](https://stacks.axiommath.ai/library?tag=00DS)
- `StacksCore` requires checking against the source plus Mathlib naming, generality, and style; `StacksFrontier` includes other formalizations and is the source of code to review and promote. Both tiers receive maintainer PR review. The guide prohibits weakening the requested statement, parallel replacement definitions, `sorry`, `admit`, `native_decide`, and new axioms. New work requires a blueprint with the intended statement, existing abstractions, and proof outline; maintainer approval and assignment establish the claim. — [Contributor guide](https://raw.githubusercontent.com/AxiomMath/Stacks/main/CONTRIBUTING.md)
- The original Stacks API exposes structure and rendered statement/full-content routes. Its documentation explicitly says the interface is unstable and asks prospective users to contact the project before using it. This is relevant if PhysProof proposes a production integration with original-text retrieval; it does not authorize us to contact anyone. — [Original Stacks API](https://stacks.math.columbia.edu/api)

### Inferences

Recommended PhysProof model:

1. Assign each scientific claim a durable identifier independent of Lean name or source path. Start with a small curated collection and aliases for existing identifiers. Keep retired/refuted identifiers resolvable with dated explanations. Map one scientific item to several Lean declarations when needed, recording full result, clause, generalization, or restricted case.
2. Give each item a readable page: exact claim; intuition and significance; assumptions; source references; current formal statement; proof and axiom evidence; semantic/model review; empirical evidence where applicable; upstream dependencies and downstream uses; known gaps and dated corrections. A revisioned statement hash prevents a later change from silently inheriting an earlier review.
3. Represent status as independent axes rather than a single green badge. Suggested axes: proof completion and transitive axiom closure; statement fidelity review; model/physical scope; empirical calibration; release and replay identity. A dependency being proved should not automatically certify the physics interpretation.
4. Use logical labels analogous to Core and Frontier first, without immediately moving files or changing public module names. PhysProof also needs an explicit Open/Specification category because typed open claims and permanent admissions are part of its purpose. “Frontier” must not ambiguously combine checked-but-unreviewed code with `sorry`-dependent results.
5. Put a library/search surface at the center of public navigation. Organize it around the three project anchors, with topic browsing and a declaration index underneath. Treat activity logs and machine telemetry as a research-history view rather than the first thing a mathematical reader must decode.
6. Render distinct graph edge types: kernel dependency, literature citation, conceptual/model bridge, and empirical support. Label the graph's scope precisely. Default to focused neighborhoods and a readable list fallback; let a city view serve exploration and discovery.
7. Attach actionable tasks to each mathematical item: statement review, proof, counterexample, example, interface bridge, empirical source audit, or pedagogical explanation. Prepopulate a blueprint with the intended statement, dependencies, acceptance evidence, and concrete consumer. Connect this to the existing PhysProof claim/integrator system instead of making a second independent owner registry.
8. Add a human-readable corrections ledger. Preserve the original claim and date, the counterexample or failed scope, the repaired version if any, and which downstream consumers were rechecked. This turns scientific self-correction into an inspectable strength.

The Core/Frontier idea should not be reduced to human-authored versus AI-authored. The relevant question is what review occurred and what evidence supports it. Reviewer identity, review date, statement version, model instances, and counterexamples matter more than an authorship badge.

### Gaps

- This subreview does not establish which of these features PhysProof already implements; the local-repository review should map recommendations to current producers and schemas.
- No guarantee of screen-reader usability or full keyboard accessibility was established. The browser tree exposed labelled controls, skip links, a tag index, and resize handles, but the large graph is a canvas and was not accessibility-audited.
- The original-source embed stayed at a loading message while the sampled library view was inspected. That is a transient observation, not a proven universal failure; an ordinary source link was available.

## How should PhysProof use Stacks, and what limitations should shape the plan?

### Takeaway

Use Stacks immediately as a searchable source and review/contribution model. Evaluate mathematical reuse through one narrow, consumer-driven integration at a pinned revision. Avoid presenting algebraic-geometry coverage or future tasks as a demonstrated solution to PhysProof's analytic physics obstacles.

### Cited Findings

- The public task board displayed 483 open exercises/examples/remarks from Stacks and 275 proposed projects based on other works, totaling 758. Categories include torsors/gerbes, principal bundles, cohomology, deformation theory, derived categories, and intersection theory. These entries are proposed work, not evidence that all named results already exist. The generated blueprint for 0G2W included the source statement, Lean-statement prompt, proof outline, and fidelity checklist; it offered copy/download/GitHub actions. No submission was made during inspection. — [Contribution task board](https://stacks.axiommath.ai/contributing)
- Public claim 02D6 proposes registering Mathlib's existing generic-point uniqueness theorem rather than inventing a new definition or duplicate proof. It records stronger generality, exact source and toolchain revisions, targeted validation, axiom output, and a clear full-build limitation. These are the contributor's claims, not validation rerun by this review. — [Example claim 02D6](https://github.com/AxiomMath/Stacks/issues/4)
- A community issue requests an accessible, searchable errata list for the corrections discussed in the launch article. This is direct evidence of a reader need, not proof that every correction is absent. — [Errata discoverability issue](https://github.com/AxiomMath/Stacks/issues/5)
- Issue 3 reports that direct library/contribution requests return HTTP 404 despite returning the app shell. This review independently reproduced the route behavior with bounded GETs: home 200; `/library` 404; `/contributing` 404, all HTML. In-app navigation rendered those views successfully. PhysProof should make durable claim URLs work on direct GET, reload, previews, and fetch clients. — [Routing issue and reproduction](https://github.com/AxiomMath/Stacks/issues/3)
- Johan de Jong's October 21 notice asks that AI-generated comments and pull requests not be submitted to the original Stacks project for now. The Axiom launch article explicitly distinguishes its independent repository and says refinements stay there. Prospective AI-assisted contributions should follow AxiomMath/Stacks' process and respect the original project's boundary. — [Original maintainer notice](https://www.math.columbia.edu/~dejong/wordpress/?p=5033), [Axiom's statement](https://axiommath.ai/research/the-stacks-project-formalized/)

### Inferences

- A first reuse pilot should identify a concrete PhysProof theorem that needs one precise algebraic/categorical lemma, compare existing Mathlib coverage, inspect the Stacks statement and definitions, and require a nontrivial downstream example. This will expose interface mismatch and proof-scope differences early.
- If the result is already in Mathlib, use the existing theorem and add provenance rather than acquiring a giant dependency. The 02D6 claim is a useful example of that restraint.
- If Stacks supplies a new result, pin the exact commit/toolchain/dependencies, import only the required module closure where possible, and record transitive axiom evidence, semantic review, and local build status separately. The parent technical review should decide feasibility against PhysProof's actual pins.
- Algebraic geometry may support future moduli, bundle, cohomological, and symmetry work. This product review found no basis to claim it discharges constructive four-dimensional Yang–Mills, OS reconstruction, continuum limits, or a mass-gap theorem. Term overlap is not an API or theorem match.
- Public contribution is a separate action from this research proposal. A useful first contribution could be a tightly scoped review or bridge required by the pilot, after the exact target and existing claims are checked and the user authorizes an external submission.
- Prioritize permanent claim pages and evidence clarity before a whole-project 3D visualization. The site demonstrates the appeal of a city, but its actionable value comes from clicking through to an exact statement, source, consumers, and next task.

### Gaps

- No Stacks dependency was installed, no Lean proof was run, and no local or external project state was changed beyond this assigned research-note file.
- There is no estimate of integration time from this product review. Toolchain mismatch, closure size, existing Mathlib overlap, and statement compatibility must determine that estimate.
- Direct GitHub API retrieval of the issue list failed with HTTP 504; issue findings above come from the public web pages. The API failure does not imply a repository defect.
