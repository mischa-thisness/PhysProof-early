# Glossary coverage guard and editorial-screen evidence

Session 936, 2026-10-10. This receipt describes the coverage guard and the coverage agent's editorial screen. The final machine inventory is recorded separately after integration.

## Original baseline

`coverage-baseline.json` preserves the old checker's result against the original 540-entry glossary: no hard findings. That check tested existing dashboard anchor IDs and a paper-name allowlist; its clean result did not establish topic completeness or accurate definitions.

`coverage-expanded-baseline.json` applies the expanded structural and authored-concept checks to the original glossary bytes from the recorded Git revision. Missing `match_terms` were normalized to empty arrays solely for that baseline, so a newly required metadata field was not counted as an old scientific defect. The expanded baseline exposes six malformed definition paragraphs (twelve diagnostics), forty missing required concept IDs, and 534 entries without a source-review record. The subsequently added generic Yang–Mills concept is an additional mapping requirement, separate from those original forty gaps.

## Repeatable guard

- `python3 scripts/check-glossary-coverage.py --self-test`: 24 regression tests, covering malformed markup and metadata, duplicate IDs, broken references, ambiguous precise terms, source path escape, source/editorial review separation, new corpus discovery and required concept IDs.
- `python3 scripts/check-glossary-semantic.py --self-test`: 8 synthetic fixtures, retaining the original wrong-target regression and checking complete-label matching rather than partial hyphenated words.
- `python3 scripts/check-glossary-coverage.py --corpus --gate --output META/glossary-audit-2026-10-10/coverage-final.json`: structural and mapping gate with a hashed lexical corpus receipt.
- `python3 scripts/check-glossary-semantic.py`: semantic target check for labels that precisely resolve through IDs, titles or explicit `match_terms`.
- `python3 scripts/build-glossary.py --check`: generated-content freshness; the structural check's ID comparison alone does not certify generated wording freshness.

The mapping names required reader concepts for every inventoried paper or essay, Lean directory and current top-level manual. A newly discovered paper or source domain is a hard finding. New Lean modules inside known domains and new manuals enter an advisory queue. Adding a map row requires an explicit concept list and scope, not just an allowed filename.

Null or malformed source-review metadata remains pending source verification. Optional `editorial_review` records dated wording work independently. Optional `source_references` provide existing implementation locators without being counted as completed scientific review. Existence of a cited path or the syntax of an HTTPS citation is checked; a citation is not fetched or replayed by this guard.

## Editorial screen

The coverage agent read the complete extracted prose of original rows 0–173 and 400–539 (314 entries), including follow-on explanations, analogies, examples and old status claims. SVG, script and style content was excluded from this extraction. The coordinator separately screened textual SVG labels; that work is not claimed here as a complete visual assessment of every illustration.

Findings were sent to the glossary content editor. They included missing hypotheses in mathematical analogies; claims that symmetry or positivity alone guarantees a mass gap; unrestricted Landauer wording; self-reference confused with semantic grounding; A2/A3 predicates inflated into physical or classifier certification; historical proof-kind counts; noncomputable confused with proven algorithmic impossibility; uninhabited existentials confused with vacuous universals; and source grep or successful builds described as complete proof verification. Corrections belong in the entry source JSON. This screen by itself did not certify every scientific source or replay every Lean declaration.

## Limits

Authored concept requirements and lexical mentions provide a repeatable gap queue. They cannot prove that every relevant idea in an evolving research project has been recognized. Corpus mentions include historical journals and papers, which are kept immutable; they do not imply those old claims are current. Unknown descriptive link labels are not certified by the semantic linter. Actual reader tooltip behavior is validated by the dashboard runtime tests, separately from this corpus inventory.

## Integrated final findings

The final source contains **604 entries**, up from 540: 41 additions from the initial content/domain audit, two entries preserved from the concurrently published compassionate-intelligence paper, 16 further concepts needed by that paper and five workflow concepts. The precise vocabulary map contains **1,425 forms**. It mirrors the integrated entry source; the accompanying notes record deliberately suppressed generic forms and canonical owners for duplicate concepts.

The authored mapping covers **47 paper/essay sources, 75 Lean source directories, 679 Lean modules and 45 current top-level manuals**. Its required lists refer to **300 distinct glossary concepts**. These are explicit reader-concept requirements, not a semantic census of every declaration. Generated Python caches and hidden tooling directories do not count as new papers; a new source-paper directory still fails the gate until mapped.

The integrated gate reports **zero hard findings and one advisory category**: **504 entries remain pending source verification**. All **604** have dated editorial review records; **100** have source-review records. These metadata counts must not be read as 604 independently source-verified scientific definitions.

The final lexical receipt reads **1351 files** across the selected paper, essay, manual, journal, heartbeat and Nature corpus. It records mentions of **550 concepts** and no lexical mention for **54 concepts** using the configured precise forms, with **84981 total occurrences**. A missing mention can reflect a dashboard-only concept, different wording or the chosen corpus boundary; it is a review queue rather than proof of missing glossary coverage. Code fences and script/style/SVG content are excluded. The prefix-trie matcher preserves longest complete matches and was cross-checked against the earlier flat matcher with identical counts and per-file inventories on the same corpus.

Validation completed: **24 coverage regression tests**, **8 semantic-link fixtures**, strict semantic-link check, and the structural/concept gate all pass. Python syntax and the edited session-script shell syntax pass. The repository's `glossary-test` target runs both guards, generation parity/freshness and browser reader tests; `verify-checkout.py` invokes it after the dashboard build. `make glossary-semantic` now propagates findings instead of suppressing them. Browser and publication evidence remain in the coordinator's separate integration receipts.

`coverage-final.json` includes exact hashes for the entry source, authored mapping, generated glossary and every scanned corpus file. These hashes identify its observed inputs even before the final source commit is named. Later source or corpus edits require a new receipt; neither this note nor a Git timestamp renews an old receipt.
