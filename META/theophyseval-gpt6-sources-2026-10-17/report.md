# TheoPhysEval: source and methodological audit

**Auditor:** GPT-6-Astra (Codex), reasoning effort ultra. **Date:** 2026-10-17. **Target:** [TheoPhysEval, arXiv:2610.16733v1](https://arxiv.org/abs/2610.16733v1), dated 2026-10-09. **PhysProof base:** `5dd1fec875bca46e4a78c1936f4999d69168072e`.

The paper gives credible evidence of strong agent performance on its published problem suite. Its public score table is arithmetically consistent. A bibliographic audit finds real, identifiable sources throughout, with several version and locator issues rather than evidence of fabricated references. The wider conclusions require more care: final-answer agreement is not a proof of the derivation, a single curated suite is not a representative sample of all theoretical research, and a network-disabled run cannot establish whether knowledge was memorized or generalized.

This report audits sources and methodology. It does not rerun the official benchmark, grade hidden answers, replay external Lean projects, verify every equation in every reference, or certify the physical truth of their models. Local calculations and PhysProof proofs are separate artifacts owned by the parent investigation.

## Coverage and evidence grades

The exact public HTML bibliography contains **61 numbered references**. Appendix A adds **nine explicit sources**: seven electronic-structure papers and two NIST atomic-reference pages. All **70** have individual entries in [the complete source ledger](source-ledger.md) and [machine-readable ledger](source-audit-ledger.json). “All sources” here means these explicit sources, not an unbounded recursion through their bibliographies.

| Review actually performed | Count | Qualification |
|---|---:|---|
| Scoped primary-text review with locally hashed retrievals | 57 | Includes research papers, relevant book sections, model cards, declarations and official project pages; not 57 independently replicated scientific results. |
| Primary text reviewed through the web reader | 2 | References 14 and 42; direct retrieval failed. No raw full-text content hash is claimed for the web-reader rendition. |
| Metadata and abstract/accessible record only | 8 | Reference 12 and appendix sources E01–E07. Full-text derivations unavailable to this audit. |
| Metadata only | 2 | Reference 16, the Princeton book; reference 60, Mermin's article. |
| Public dataset landing only | 1 | Reference 38; no hidden dataset solutions or graders inspected by this worker. |
| **Total** | **70** | **59 have accessible primary text and scoped review; 10 lack the needed full text; 1 is intentionally landing-only.** |

For the 59 text-accessible sources, “review” means reading the passages relevant to the citing claim—typically abstract, methods/setting, provenance, conclusions and important limitations. It does not mean reading every line or checking every proof. Reference 37 includes the author-hosted second-edition title pages and the Chapter 17 shooting-method discussion; the entire book was not read. Reference 14's short publisher article and the short declarations/reference pages were read in full.

The retrieval receipts preserve requested/resolved URL, date, HTTP outcome, byte count, SHA-256 and extraction status. Successful HTTP retrieval alone is not treated as source validation. A wrongly guessed PMC identifier for reference 15 returned an unrelated article; it is explicitly rejected, and DOI resolution supplied the correct [PMC6357727 article](https://pmc.ncbi.nlm.nih.gov/articles/PMC6357727/). Error pages, subscription barriers and failed URLs remain in the receipts without being counted as reviewed text.

Public arXiv HTML, PDF and TeX source for the exact target version were retrieved. The source archive SHA-256 is `77c8450ed1440abecc0ec1032085a2c9f6b1f544f944633a4e77caf5ceb42bda`. Its member list is recorded in `evidence/paper-source-members.json`. These are the paper's public sources, not the separately gated evaluation payload. Raw source bodies remain in a private Git-directory cache; the committed audit contains facts, authored analysis, identifiers and hashes rather than a redistributed collection of full papers.

## What the score table establishes

Parsing and summing all 50 public Table 4 rows reproduces every model/track total. This is an independent arithmetic check of published binary grades, **not independent regrading**. The extraction and calculations are reproducible with `check_table4.py`; [the receipt](table4-arithmetic.json) binds them to the public HTML hash. [Public Table 4](https://arxiv.org/html/2610.16733v1#A3.T4)

| Agent label in paper | Realistic | Isolated | R-only / I-only passes |
|---|---:|---:|---:|
| Astra | 49/50 | 46/50 | 3 / 0 |
| Opus | 46/50 | 46/50 | 2 / 2 |
| Gemini | 34/50 | 31/50 | 5 / 2 |
| DeepSeek | 27/50 | 25/50 | 6 / 4 |
| GLM | 21/50 | 26/50 | 6 / 11 |

Equal totals can conceal different successes, as Opus illustrates. Exploratory two-sided exact paired-discordance calculations give p-values 0.25, 1.0, 0.453125, 0.75390625 and 0.332305908203125 respectively. These are descriptive checks, not evidence of equivalence: correlated tasks, a purposive sample and lack of repeated runs prevent a simple inference to general model populations. No threshold test can identify memorization from these outcomes alone.

## Methodological findings

**Sampling and human comparison.** The suite is a valuable collection from expert contributors, but an expert network is not a random sampling frame for theoretical physics. A contributor's expected completion time is not a timed, blinded, matched human trial. A claim of general superiority over research physicists would require an explicit target population, comparable tool/time conditions, assessed human work and an uncertainty model. Distinguish performance on concrete tasks from selecting questions, recognizing important physics, designing experiments or producing breakthroughs. [Paper, construction and discussion](https://arxiv.org/html/2610.16733v1)

**Knowledge exposure.** Withholding a new question can reduce direct answer reuse while leaving methods, near-neighbour problems, source papers and later solutions public. Disabling network access removes one retrieval channel; it does not measure training-set membership or separate factual memory from learned algorithms. Some electronic-structure background is provided even in the isolated condition. AI assistance in preparing some questions adds a further route requiring disclosure, not a presumption that leakage occurred. The later [holographic-interface paper, reference 61](https://arxiv.org/abs/2609.38318v1) creates a concrete present-day exposure route. A local rerun after reading the public paper is not an unseen benchmark trial.

**Measurement target.** Final numerical agreement checks an output under a tolerance. It does not uniquely determine the symbolic expression, derivation, boundary conditions, model assumptions or physical interpretation. A wrong formula can agree at a checked point; a valid derivation can fail a restrictive formatting or convention rule. Retain output validity, derivation validity, mathematical proof and empirical adequacy as separate labels.

**Grader repair.** The authors disclose convention adjustments and reference-solution corrections after observing final runs. Such repairs can improve scientific validity; they also make immutable pre/post grader versions, a complete change log and independent review valuable. There is no basis here for accusing the authors of misconduct. The adjacent [expert regrading study, reference 50](https://arxiv.org/abs/2609.13009v1) demonstrates why graders deserve scrutiny, but its selected rejected attempts and repaired subsets do not establish the defect rate of all benchmarks or validate TheoPhysEval automatically.

**The inverse-problem exception.** Public Appendix B describes a qualitative inverse task whose acceptable model class and visual-fit criterion are less precise than a unique numerical target. Treat this as a construct-validity concern. Preserve the published denominator of 50; any 49-item sensitivity calculation must be labelled post hoc and must not replace the registered score. The public discussion exposes potential ambiguity, not a hidden answer-key justification for awarding a local pass. [Paper, Appendix B](https://arxiv.org/html/2610.16733v1#A2)

**Task dependence and replication.** Related electronic-structure questions can share an implementation and propagate one sign or convention error. Fifty outcomes therefore need not represent fifty independent skills. One run per model/track does not estimate stochastic stability. A comparison of different model/harness pairs also cannot attribute all differences to the base models. A replication should pin the model-serving identifier, agent version, environment image, prompts, resource limits, retry policy, tolerance rules and grading archive.

**Resource and cost comparability.** Token-accounted costs, subscription costs, unrecorded failed-run usage and local wall time are different quantities. The paper's infrastructure and timeout conditions are materially more specific than the user's unlimited-tool local investigation. Do not label a long, collaboratively audited PhysProof run as a reproduction of the original off-the-shelf trial, and do not invent a dollar cost for an app session lacking billing receipts. [Paper, setup and usage appendices](https://arxiv.org/html/2610.16733v1)

## Source-supported claims and their limits

The prior-art citations support a real record of AI-assisted mathematical and computational work. Their evidential grades vary. The [percolation guide, reference 6](https://github.com/anthropics/formal-math/blob/795efb86f191735c5481675763537cfb4ff37e55/percolation/summary.pdf) expressly reports that independent refereeing has not occurred and distinguishes formalization from correspondence to the intended theorem. The [lattice chiral-fermion paper, reference 10](https://arxiv.org/abs/2610.09093v1) separates typed implications from physical assumptions and leaves reflection positivity compatible with admissibility for future work. Neither citation independently certifies PhysProof's physics targets.

The [OpenAI Navier–Stokes announcement](https://openai.com/index/navier-stokes-solution/) currently makes a strong resolution claim; this audit does not downgrade its wording to merely a proposal. The [linked preprint](https://cdn.openai.com/pdf/32d9f210-8b73-45e0-91bc-82a30aef8a9a/navier-stokes.pdf) has a forced-equation setting that must remain attached to that claim. This audit did not replay its external formal proof or establish independent acceptance. A large research-agent campaign is also a different resource setting from the benchmark's single agent.

Research-level predecessors are substantive comparators. [FrontierScience](https://arxiv.org/abs/2601.21165v1), [QMBench](https://arxiv.org/abs/2512.19753v1), [PRL-Bench](https://arxiv.org/abs/2604.15411v1), [CritPt](https://arxiv.org/abs/2509.26574v4) and [SciCode](https://www.proceedings.com/content/079/079017-0963open.pdf) each include research-oriented tasks, with different specialties and assessment targets. A qualitative diagram of difficulty does not place these on a calibrated common scale. Older-model scores, different pass/mean metrics, altered subsets and different tool budgets must not be mixed into a single capability ranking.

The seven appendix electronic-structure papers establish methodological lineage, while the two [NIST atomic-reference pages](https://www.nist.gov/pml/atomic-reference-data-electronic-structure-calculations/atomic-reference-data-electronic-7-10) give computational reference data. Agreement with a specified atomic model checks implementation consistency. It is not automatically agreement with an independent physical experiment, and it does not remove exchange-correlation, pseudopotential, discretization or convergence assumptions.

## Bibliographic discrepancies and unresolved items

No nonexistent source was identified in the 70-entry map. This narrower finding does not certify every bibliographic detail or every underlying result.

- **14:** the full locator is *Acta Physica Polonica B Proceedings Supplement* 17, **7-A5**; the bibliography gives 17, 7.
- **16:** the cited 1991 book's linked DOI resolves to a 2015 electronic edition. Title and authors match; the original edition was not independently inspected.
- **32:** the official First Proof comments PDF has an internal 2025/2026 release-date inconsistency. Its introduction supports 2026. The source also distinguishes first-batch informal discussion from second-batch formal refereeing.
- **56:** the bibliography matches arXiv v1's title, *Towards an AI co-scientist*. The unversioned URL now reaches v2 with a different title and author order. Both versions were retrieved, avoiding a false mismatch allegation.
- **57:** Nature and arXiv use different leading author orders. The bibliography matches the Nature publication. This is a version-specific attribution issue, not a fabricated reference.
- **11, 27, E03:** current editorial-title wording or deposited title markup differs, while the identified source is consistent.
- **4, 30, 41–49, 54–55:** live announcements, model cards and repositories are mutable. Retrieval hashes preserve this audit's snapshot but cannot retroactively recover the authors' original snapshots.
- **12, 16, 60 and E01–E07:** full-text access remains incomplete. In particular, the slogan attribution attached to Mermin's article was not verified from its body. Authentication/subscription failures were not bypassed.

## Method actually executed and reproducibility

The source worker read PhysProof's coordination and scientific-audit guidance, used an isolated claimed branch, extracted the bibliography from the exact arXiv HTML, resolved public identifiers, retrieved accessible primary material, compared titles/authorship/version metadata, read claim-relevant passages, and wrote explicit support/limitation assessments. ArXiv, DOI/Crossref, publisher records, official repositories, NIST and provider pages were used as primary sources. Crossref deposits are bibliographic evidence, not proof of the cited scientific result.

The science-audit self-tests passed (six scholarly-search suites and 20 enrichment tests). A live scholarly-search CLI invocation failed under Python 3.14 because an unescaped `%PDF` in an argparse help string raises `ValueError`; direct public-source retrieval was used. The existing untitled-reference audit reported 56 ambiguous pre-existing records; it did not establish 56 incorrect references in this paper. No shared script was changed.

**The full 16-step hyperresearch pipeline was not executed.** The CLI was initialized in this worker's private task scope, and query decomposition/coverage planning was recorded. The mandated full parallel fetcher/draft/critic sequence, reconciliation, patcher and final readability audit were not run. This artifact is a source-and-methodology audit using the actual process above, not a completed hyperresearch report. See [workflow status](pipeline-status.json).

To inspect the portable evidence, run `python3 META/theophyseval-gpt6-sources-2026-10-17/verify_audit.py`. On this worker, add `--verify-cache` to check every stored raw-body hash and successful text-extraction hash. `check_table4.py --html /path/to/saved-v1.html` recomputes the public arithmetic. `build_audit.py` regenerates the joined ledger from notes and cached primary metadata; it requires the recorded cache. Future retrievals should use the versioned URLs in the receipts and report changed hashes rather than silently replacing the audited snapshots.

The parent investigation should report its official access state, solver isolation, actual attempted denominator, local mathematical statements, Lean axiom closures and build receipts separately. None of the 70 source entries grants a local benchmark pass or a new physical discovery by citation alone.
