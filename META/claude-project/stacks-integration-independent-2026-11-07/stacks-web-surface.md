# Stacks: public surface and data formats

Evidence collected 2026-11-07 ~04:40Z with curl, WebFetch and text reads of R. No Stacks or PhysProof code was run. Downloads and helper scripts are in
`/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-funny-kare-2b278c/d856f912-9557-4209-852d-a903d2a8a813/scratchpad/websurface/`
(`dl/api`, `dl/ent`, `dl/entS`, `dl/col`, `dl/fy`, `dl/gh`, `dl/blog`; scripts in `bin/quotes.py`, `bin/overlap.py`, `bin/drift.py`). Below, S stands for that directory. I did not come across any other agent's Stacks analysis. Of E I opened only `tag-inventory-summary.json`, which the parent cited.

## Headline answers

1. **A machine-readable tag → declaration → module → URL map exists.** It is undocumented static JSON behind the site. It is pinned to Stacks commit `f8e70c5dd` (two commits behind GitHub tip `5ed82d14`, toolchain v4.34.0-rc2) and to Mathlib `16edf57de`. The data carries no licence, has no schema documentation and has no stable "latest" URL.
2. **stacks.math.columbia.edu has no Lean, Mathlib or Axiom links** on any of the 17 pages fetched.
3. **The repo has no CI workflows, no releases and no olean cache.** It has one annotated tag, and that tag's name does not match its toolchain.
4. **Some Stacks docstrings reproduce Stacks Project text (GFDL 1.2) word for word.** The site's `exercises.json` also redistributes 506 Stacks statements.
5. **formalization.yaml v0.4 can carry declared axioms, but it has no field for permanent by-design sorrys.** I found no public index of projects that publish the file.

## (a) stacks.axiommath.ai

**Hosting.** The site is served by GitHub Pages (`server: GitHub.com`) as a single-page app. `/`, `/graph`, `/library` and `/contributing` return the same 29,509-byte body (md5 `2eb538ef…`). `/` returns 200; the other three return **HTTP 404** through a `404.html` fallback (`/404.html` is 200 with the same 29,509 bytes). The deep link `/library?tag=00DS` also returns 404 with the app shell, and its body does not contain `subset_union_prime` (0 hits). WebFetch refuses it as "HTTP 404". Upstream issue AxiomMath/Stacks#3 reports exactly this.

**JS and data path.** The page loads 12 bundles (`app.js` 29,060 B, `graph.js` 42,156, `graph-city.js` 27,301, `tasks.js` 14,551, `exercises.js` 6,045, `graph-layouts.js` 5,657, `static-api.js` 4,248, `select.js` 3,070, `graph-sheet.js` 2,166, `math-config.js` 1,585, `task-model.js` 1,133, `theme.js` 222).

`static-api.js` wraps `window.fetch` so that a request for `/api/X` loads `<data-base>api/X.json`. The HTML sets `data-base="https://d23b0nulxkxrgx.cloudfront.net/stacks-site-20261104-160102/"`. That host is S3 behind CloudFront (`cache-control: public, max-age=31536000, immutable`, last-modified 2026-11-04 16:26:41 GMT). Directory listings return 403, so the snapshot path can be found only from the HTML.

**Endpoints** (bytes transferred / decoded):

| Endpoint | Bytes | Shape and counts |
|---|---|---|
| `api/summary.json` | 668 / 1,145 | `repo_commit` f8e70c5dd…, `ilean_commit` 7b3c157e…, `generated_at` 2026-11-04T10:03:43Z. `stats`: indexed_tags 16,582; graph_entities 16,819; lean_declarations 663,090; lean_lines 15,751,904; lean_files 62,975; lean_edges 855,576; canonical_edges 43,355; formalizable_tags 16,249. Top level: formalized 14,842; in_mathlib 1,377; completed 16,219. `completion.branch` "release"; buckets include WRONG 6, PARTIAL 15, CONDITIONAL 9 |
| `api/library.json` | 12,334,945 (not compressed) | `{indexed_chapters[107], entities{16,819}}`. Each entity has `tag, kind, status, chapter, chapter_title, section, source_order, sources, declarations[{name,module}]`. There are 43,345 declaration rows with 41,144 distinct names. Module roots: StacksFrontier 39,810, Mathlib 3,040, StacksCore 493, Init 2. `sources` holds EGA/SGA references (`work, ref, comment, declarations, url`): 11,519 of them on 3,781 entities (SGA 6,222, EGA 5,297) |
| `api/graph.json` | 1,260,821 / 7,420,935 | `indexed_chapters`, `entities` (no declarations), and `proof_graph{basis:"lean-declarations", rows:35, nodes[40,433]{name,tags,row,order}}` |
| `api/graph-edges.json` | 20,402,926 | `proof_edges[1,368,207]` (index pairs), `canonical_edges[43,355]{from,to,lean}` (18,018 with `lean` true), `canonical_dependencies{13,039}` |
| `api/search/library.json` | 971,648 / 4,870,764 | 16,582 entries of the form `[tag, [[field,text]…]]` |
| `api/exercises.json` | 111,257 / 665,716 | `source{ledger:"audit/no_formalize.json", commit a0aea8b4…, ledger_entries 922}`; 506 exercises with `statement_html`, `difficulty`, `status`, `lean_sites` and other fields |
| `api/tasks.json` | 70,653 / 485,338 | `catalogue_version` "2026-10-25.1"; 32 tracks; 275 tasks (`review_status`, `implementation_ready`, `coverage_status`, `issue_url`); 497 references; 45 withdrawn tasks |
| `api/entity/TAG.json`, `api/source/TAG.json` | per tag | Checked for 00DS, 000G, 03SS, 0BUG, plus `entity` for a 517-tag sample |
| `api/file.json` | 403 | No static counterpart, so the `/source?file=` view has no data |

**Status counts** in `library.json`: lean_ok 14,849; in_mathlib 1,377; not_applicable 347; external 216 (no chapter, kind `entity`; meaning UNVERIFIED); partial 15; conditional 9; wrong 6. Restricted to indexed chapters the counts are 14,842 / 1,377 / 333 / 15 / 9 / 6, which sum to exactly 16,582.

These counts reconcile with `summary.json`:
- formalizable tags = 16,582 − 333 = 16,249;
- 16,249 − 16,219 completed = **30**, which equals partial + conditional + wrong.

So the README's claim to have formalized every formalizable tag (README:7) is not true in the site's own data for those 30 tags. The wrong tags are 03SS, 0780, 0DIR, 0F2W, 0FBC and 0G8C.

**Per-tag record.** `entity` adds `stacks_url` (the Columbia page), Lean `dependencies`/`dependents`, natural-language `canonical_dependencies`/`canonical_dependents`, and `edges` with a distance. For each declaration it gives `file`, `signature`, `range{start,end,name_start}`, `provenance` and `uses_sorry`.

The 517-tag sample was 300 random tags (seed 1) plus all 221 tags that have a StacksCore declaration. It held 1,492 declarations:
- provenance **draft 727**, all StacksFrontier;
- provenance **reviewed 493**, all StacksCore;
- provenance **mathlib 272**, all Mathlib;
- `uses_sorry` false on 1,492/1,492.

`source` gives `code`, `start`, `end`, `line_numbers` and `origin`. Its `repo_url` is pinned to a commit with a line range, e.g. `AxiomMath/Stacks/blob/f8e70c5dd…/StacksFrontier/SetTheory/ZFC/Reflection.lean#L322-L337`. Mathlib URLs are pinned to `16edf57de`, which is the mathlib rev in f8e70c5dd's `lake-manifest.json`. A `links{}` field maps tokens either to mathlib4_docs or to `/library?tag=`.

**URL scheme** (from `app.js` `viewPath` and `graph-layouts.js` `graphPath`):
- tag page: `https://stacks.axiommath.ai/library?tag=TAG`
- graph: `/graph?tag=TAG[&layout=city]`
- source: `/source?file=PATH&lines=A-B`
- there is no URL parameter that selects a single declaration.

**What a tag page shows:**
- A status label. `statusLabel` maps lean_ok to "formalized", wrong to "needs correction", and not_applicable to "not applicable", among others. The page help text says Mathlib tags are green and not-applicable tags red.
- One tab per declaration, each with its Lean source and a pinned GitHub link.
- Lean and natural-language dependency lists, and EGA/SGA citations.
- The Stacks statement itself is not hosted: it is an `<iframe id="statement-frame">` of the Columbia page (`loadFrame(…, entity.stacks_url)`).
- Tier and sorry status are in the data but not shown. Across all JS, "reviewed", "StacksCore" and "uses_sorry" each occur 0 times; `provenance` only switches the button label to "Mathlib source".

**Is the map versioned to a commit?** Yes, but with these caveats:
1. f8e70c5dd ("Publication of Files") is followed by 012108f61, whose message says it fixed two files so that the build succeeds. So the snapshot commit probably did not build in full; this is an inference from the commit message.
2. The bump commit 5ed82d14 changed 6,856 files (+41,892/−24,538).
3. The `release` branch named in the data does not exist on GitHub (R has only `main` and `bump-4-35-0`).
4. The data carries no licence (0 hits for "licen" in all 7 JSON files and in the HTML), and older snapshot paths are unknown.

**Drift test** (`bin/drift.py`): all 40,303 Stacks-side `(name, module)` rows resolve to a file that exists at the tip 5ed82d14. In 16 rows the short name is missing from that file; in 698 rows the file does not contain the tag string. This is a substring test, not a declaration-level check.

**Cross-check with the parent's static parse.** The site has 15,403 tags with a Stacks-module declaration (Core 221, Frontier 15,195) and 1,513 with a Mathlib declaration. The parse found 16,431 tags (Core 507). A likely cause is that the site files `add_to_stacks` rows under the Mathlib module, while the parse files them under the Stacks file that registers them; this explanation is UNVERIFIED.

## (b) Blog post (2026-11-04, by Axiom; 89,238 B HTML)

**What it claims:**
- The whole Stacks Project (about 7,500 pages) is formalized, in some 16 million lines. That matches `lean_lines` 15,751,904.
- It calls the result the largest integrated, reusable formal library.
- It says tags "link every Lean declaration back to the canonical text". The data has 41,144 tagged declaration names out of 663,090 declarations, so this holds only for tagged declarations.
- Method: coordinated swarms of AI agents in a hierarchy with coordination protocols.
- Faithfulness checks: multi-agent auditing, semantic cross-checks against the source, a requirement that each result interface with its downstream uses, and targeted audits of foundational definitions and landmark theorems.
- It reports "dozens" of Stacks statements needing refinement, with counterexamples formalized. The site data has 30 such tags; issue #5 asks for an accessible errata list.
- It cites de Jong's 2026-10-21 request that AI-generated comments and pull requests not go upstream, and says Axiom keeps its refinements in its own repo.
- It mentions the CFSG release of 2026-10-27.

**What it does not mention** (0 occurrences in the text): AxiomProver, cache, toolchain, upgrade, roadmap, licence, GitHub, commit. "review" appears once, in passing.
- The cache-service plan appears only at README:42.
- AxiomProver appears only at formalization.yaml:13 and :40.
- No toolchain-upgrade cadence is stated anywhere I read. The one observed bump is PR #7 to v4.35.0, merged 2026-11-06, two days after the release.

## (c) formalization.yaml (mathlib-initiative, schema v0.4)

**Schema files.** `formalization.schema.json` is a dispatcher (version enum `v0.3`, `v0.4`; a file without a version is checked against v0.4). `v0.4.schema.json` is 12,694 B, JSON Schema draft-07. It is permissive: extra keys are allowed everywhere.

**Required fields:**
- `project{name, authors[≥1], license}`
- `sources[≥1]{title}`
- `automation{methods[≥1]{method}}`
- `review{status}`

**Optional fields and allowed values:**
- `project.description`, `project.responsible_maintainers`.
- `repository{role ∈ {"", substantive-development, thin-wrapper}, substantive_formalization{id, revision}}`.
- `sources[]{authors, contributors[{name, role}], id, type, location, relationship ∈ {"", formalizes, adapts, independently-proves, background, other}, note, license, author_endorsement ∈ {"", participated, endorsed, no-response, not-contacted, declined, n/a, other}}`.
- `related_formalizations[]{id, relationship ∈ {"", builds-on, adapts, independent, supersedes, other}, note}`.
- `classification{arxiv[], msc2020[]}`.
- `automation.methods[]{method ∈ {manual, copilot, agent, autonomous, other}, models, framework, tool_setup, cost{wall_time, spend_usd, hardware}, prompting_notes}`, plus `automation.spend_usd` and `automation.notes`.
- `status{scope, sorry_count (int ≥0), sorry_in_definitions (int ≥0), axioms[], main_results[]{declaration, file, sorry_count, axioms, comparator_config, literature_dependencies[{statement, source}]}}`.
- `fidelity.divergences`.
- `review{status, reviewers, notes}`. `review.status` is a free string; the suggested values are unchecked, agent-reviewed, self-assessed, peer-reviewed and author-verified.
- `alignment`, which is free-form. The template's suggested statuses are proved, literature-dependency, in-progress, not-formalized and other.
- `acknowledgements`.

**Public index: none found.** Two web searches found nothing. The org's repository listing (23 repos) has no registry, and the README speaks of registries only as possible readers. This absence is UNVERIFIED.

A related standard in the same org is **mathlib-initiative/literature-links** (Apache-2.0, v1.0.2). It is a JSON format pairing a source passage with a Lean declaration, with `version`/`sha256` fields and relations `exactMatch`, `closeMatch`, `broadMatch`, `narrowMatch`, `relatedMatch`, `hasPart` and `noMatch`. It would fit PhysProof's Stacks cross-links; I read only its README.

**Could the schema describe PhysProof honestly?**
- **Non-standard axioms:** yes. `status.axioms` and `main_results[].axioms` are free string lists. 183 lines in W/PhysProof match `^\s*axiom ` (a rough grep).
- **Open sorrys:** yes, in `status.sorry_count`, `sorry_in_definitions` and per-result `sorry_count`.
- **Permanent by-design sorrys:** no dedicated field. The only exclusion the schema allows is for Comparator challenge placeholders. Honest options:
  - count them in `sorry_count`, which merges them with open sorrys;
  - list each one under `main_results[].literature_dependencies` when it admits a literature result;
  - describe them in `fidelity.divergences` or `alignment`;
  - add an extension key, which validates but which no reader is defined to consume.
- **PhysProof's own new theorems:** `sources[].type: original-proof` covers them.
- W currently has no formalization.yaml.

## (d) GitHub process

- `R/.github` holds only `ISSUE_TEMPLATE/claim.yml` (69 lines) and `config.yml`. There is **no `workflows/` directory**, and the Actions tab shows the "get started" page.
- **No releases** ("There aren't any releases here").
- **One annotated tag, `v4.34.0-rc2`** (tagger Kenny Lau, 2026-11-06 12:20:13Z). It points at 5ed82d14, whose `lean-toolchain` is v4.35.0. The site commit f8e70c5dd is the one on v4.34.0-rc2.
- **No olean cache:** README:42 says a cache service is planned. The build instructions are `lake exe cache get; lake build` (README:37-40), and the defaultTargets are all three libraries (lakefile.toml:3).
- **Nothing in the repo shows that the full library has been built.**

**Claim flow.** `claim.yml` asks for:
- the task or tag;
- a tier dropdown: StacksCore, StacksFrontier, or moving code from Frontier to Core;
- the statement, Lean statement, existing work, proof outline and references;
- two required checkboxes.

Issues get the `claim` label. Approval adds `blueprint-approved` and an assignment, and the pull request closes the issue (claim.yml:10; CONTRIBUTING:9-12). Maintainers review every PR (CONTRIBUTING:21). CONTRIBUTING:28 bans `sorry`, `admit`, `native_decide` and new axioms. The task-board config sets `claim_mode` to `maintainer_confirmed_issue` and `automation_enabled` to false.

**Activity seen on 2026-11-07:**
- Issues #1, #3, #4, #5 and #8. Three are titled `[claim]`, but the `label:claim` search returns only #8.
- Open PRs #2 and #9–#12. #9–#12 are by Kim Morrison and replace local proofs with existing Mathlib theorems.
- Closed PRs: #7 (merged) and #6.

## (e) Licence

**Repo licence facts:**
- `R/LICENSE` is the 201-line Apache-2.0 text. Its appendix placeholder ("Copyright [yyyy] [name of copyright owner]") is left unfilled.
- There is **no NOTICE file**.
- 151 of 62,972 `.lean` files carry a header, all in StacksFrontier: "Stacks Project Lean contributors" 82, "Stacks Project contributors" 27, "AxiomMath" 24, and two other wordings (10 and 8), each followed by the Apache line. The other files have no header.
- 0 `.lean` files mention GFDL.
- README:59 licenses the code under Apache 2.0 and says the Stacks Project itself is under the GFDL. The Stacks Project's COPYING file is **GFDL Version 1.2** (Nov 2002).

**Docstrings compared with the Columbia pages.** Method (`bin/overlap.py`): strip LaTeX, take lowercase words, then measure the share of words that fall in shared 5-grams and the longest common run of words.

| Tag | Location | Words | In shared 5-grams | Longest run | Reading |
|---|---|---|---|---|---|
| 000G | `StacksFrontier/SetTheory/ZFC/Reflection.lean:322-326` | 48 | 0% | 3 | paraphrase |
| 0753 | `StacksCore/Algebra/Split/CentralSimple.lean:97-104` | 44 | 59% | 18 | clause (2) near-verbatim (only "centre" and hyphenation differ) |
| 09NZ | `StacksFrontier/AlgebraicGeometry/AmpleNoetherianDimensionOne/Basic.lean:15-16` | 13 | 13/13 | 13 | word-for-word statement in a `>` blockquote, attributed to the tag |

**Wider sample** (`bin/quotes.py`): 1,210 lines start with `> ` in 393 `.lean` files. 120 of those blockquotes sit within 3 lines of a "Tag XXXX" mention, covering 62 tags. In a random 10 (seed 0):
- 2 are verbatim: 09NZ, and 0D2M at 24/24 words (a proof sentence);
- 2 are partial: 01QK 67%, 01VJ 36%;
- 6 score 0%, but they are mostly formulas, where Unicode-versus-LaTeX hides any copying. So 0% does not show the text is original.

**Site data:** the 506 `statement_html` fields in `exercises.json` total 24,556 words. For 003U, all 41 words match the Columbia page in one run. The JSON contains no licence note.

**Facts that bear on copying Stacks files into CC0-1.0 W (not legal advice):**
- Apache-2.0 §4 (LICENSE:89-110) attaches conditions to redistribution: include a copy of the licence, mark modified files prominently, keep existing notices, and pass on any NOTICE file.
- The Apache grant contains no term that lets a recipient re-dedicate the files to CC0. Copied files would stay Apache-2.0 inside a CC0 repo, so they would need their own licence marking.
- Docstring passages taken from Stacks text are GFDL 1.2 material. README:59 does not claim to license them under Apache.
- Two alternatives involve no copying: a Lake dependency, which needs toolchain alignment and was not built here, or tag URLs only.

## (f) stacks.math.columbia.edu

On all 17 Columbia pages fetched (00DS, 00DS/statistics, 000G, 003U, 01QK, 01VJ, 0753, 09F9, 09I8, 09NZ, 0A55, 0A57, 0BUG, 0D2M, 0D2P, 0EX3, 0EX5), "lean", "mathlib" and "axiommath" each occur **0 times**. This holds even for 00DS, which Mathlib tags with `@[stacks 00DS]` (`Ideal.subset_union_prime`). The links go only to Stacks pages, the PDF, COPYING and comment links, and the footer states the GFDL. Linking is one-way: Mathlib and Axiom link to Columbia, and Columbia does not link back.
