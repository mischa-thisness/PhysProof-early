# Axiom Math's Stacks, reviewed for PhysProof

*2026-11-07, Claude Code (Stacks research reviewer seat). Mischa asked in the claude.ai PhysProof
Project to "fully ingest and review" https://stacks.axiommath.ai/ and "propose how to model our
project like theirs and how to use stacks for physproof". Branch and claim details are in the
footer.*

**Status.** This is a proposal. Nothing in it has been executed. No Lean was changed or built, no
proposal was filed, and nothing was sent outside the project. §9 lists, for Mischa, every option
that would touch a public count, a statement, a toolchain pin, a licence, publication or outside
contact.

**Two other seats worked on the same subject at the same time.**
- **Codex** submitted its own review: claim `codex-stacks-review-2026-11-07`, branch
  `codex/stacks-review-2026-11-07` at `42ca0c2fa`. I finished this review without reading it, so
  the first version (`bcba34117`) is independent. I then read it and reconciled the two in §11.
- **Gemini** submitted an implementation: claim `gemini-stacks-modeling-2026-11-07`, branch
  `gemini/stacks-modeling-2026-11-07` at `ebca18b57`, 7 files, +2,241 lines. It already builds
  versions of several options below: a tag and tier attribute, two new linters, a hand-written
  `formalization.yaml`, and two ported StacksCore modules. Gemini reports that Mischa approved
  these four directions in Gemini's own conversation. No repository record of that approval exists
  and I have not seen his words, so I take it as reported only. §6 gives the content fixes I would apply before integrating it.
- **Integration review.** On Mischa's word at 04:23Z, a separate Claude thread ("Integrate and
  deploy today's seat work") is now the integrator and reviews both branches.

**How to read it.**
- *INFERENCE* marks a judgment rather than a measurement. *UNCHECKED* marks something no one in
  this review could verify.
- Autonomy levels are written *Level 0–4*, as in AUTONOMY.md.
- Effort is *Small* (about one worker session), *Medium* (2–5) or *Large* (more than 5). A worker
  session has no measured duration; read these as relative sizes.
- Every number has a command or source in the
  [evidence notes](stacks-axiommath-review-2026-11-07/evidence/). The adversarial review's 99
  findings and what I did with each are in
  [`evidence/adversarial-review.md`](stacks-axiommath-review-2026-11-07/evidence/adversarial-review.md).

---

## 1. The short version

**What Stacks is.** It is a Lean 4 formalization, on Mathlib, of the Stacks Project: de Jong's
7,500-page open reference on algebraic geometry. Axiom Math published it on 2026-11-04.
- **Size.** 62,975 Lean files, 663,090 declarations, 15.75 M lines. That is about 23 times
  PhysProof by lines.
- **Tags.** Each result is tied to the source's permanent four-character tag by
  `@[stacks TAG "part"]`.
- **Two tiers.** *StacksCore* (445 files) is human-reviewed. *StacksFrontier* (62,527 files) was
  mostly written autonomously by Axiom's AI system, AxiomProver, and has not had human review.
- **Licences.** The code is Apache-2.0. The text it formalizes is under the GFDL-1.2.
- **The site** is a static snapshot. It has a dependency graph, a page per tag that shows the
  Stacks statement beside the Lean, and a task board where people claim work through GitHub
  issues.

**What the evidence says about it.**
- **The statements in the sample read as faithful.** All 15 sampled StacksFrontier tags were graded
  faithful. The sample was stratified by kind, not random, and left out remarks, examples and
  equations. So the failure rate across the library could be well above the 18% that a simple
  random sample would bound; the lemma stratum alone allows up to 39%. An AI agent did the
  grading, not a mathematician (§10).
- **One formalized tag is true for an empty reason.** Tag 0F5X is marked formalized. Its only
  declaration holds because no nonzero category can satisfy its hypotheses, and Axiom's own
  docstring says so. A sound version exists as a private lemma in the same file; only the public,
  tagged statement is empty. Its status was never changed.
- **The published commit did not build.** The commit the site still indexes, `f8e70c5`, failed
  `lake build`. The authors' fix landed about 24 hours later. Per its message, the kernel had
  rejected a duplicated auto-generated equation lemma. At least 11 tags marked formalized sit in
  modules that could not build at that commit.
- **No CI, and the review process is untested.** There is no public CI configuration (no
  `.github/workflows`); any private CI is unknown. formalization.yaml rates the review
  "self-assessed". At 02:35Z on 2026-11-07 no outside issue or PR had a maintainer response. The
  release was three days old, and 6 of those 11 items were under 24 hours old.
- **Axiom's statuses are honest in places but not explained.** Axiom flags its own doubtful tags as
  partial, conditional or "needs correction". It publishes no reasons, and the flags do not carry to
  the results that depend on them.

**How the two compare** (INFERENCE).
- **Where Stacks is stronger:** identity, coverage and interoperability. It has permanent IDs tied
  to source items, graded coverage, a standard manifest, an outside contribution path, and a
  commit-pinned snapshot.
- **Where PhysProof is stronger:** it is more instrumented on proof form and records its own
  failures in public. It has:
  - detector-backed proof kinds and a per-constant axiom census;
  - build-gated assertions and typed admissions that count against the total;
  - hash-bound seat reviews on all 365 Validation rows;
  - full process history.
- **What they share:** neither runs hosted CI. Most of both was written by AI with no recorded human
  statement review: Stacks records review by tier, and PhysProof records it only for its
  Validation rows, by AI seats.

**Recommendation, in order.**
1. **Fix the doc drift this review found**, and **extend PhysProof's existing prose-vs-Lean edge
   audit** (`edge-provenance-diff.py`) from module imports to declaration edges. Both are internal,
   small and within existing authority.
2. **Integrate the Gemini branch only with the content fixes in §6.** Gemini's handoff says Mischa
   approved its direction; no repository record of that approval exists. In any case, its manifest fails the schema and claims human statement review that never
   happened. Its "core" tier means kernel-pure, and untagged declarations default to it. Its file
   headers bear on the licence question, which is Mischa's alone.
3. **Pilot the identity layer**: permanent PhysProof result IDs, each graded by how it relates to
   its source. Start by rolling the existing `claim-audit.json` binding out to every companion
   paper.
4. **Use Stacks as an outside test set for the honesty detectors**, report-only. The first trial
   found no confirmed blind spot. It did surface two shapes worth turning into fixtures, and one
   likely false-positive class.
5. **Do not take Stacks as a Lean dependency now.** Contact with Axiom is Mischa's call.

---

## 2. Terms used here

| Term | Meaning |
|---|---|
| tag | A Stacks Project four-character identifier (e.g. `0F5X`). PhysProof IDs proposed in A1 use a different format so the two cannot be confused. |
| seat | One AI agent harness working on PhysProof: Claude Code, Codex or Gemini. The autonomous loop runs in one of them. |
| registry claim | A path lease in `scripts/coordination.py`. A Stacks *claim* is a GitHub issue. A *paper claim* is a numbered assertion in a `claim-audit.json`. |
| statement review | Someone checking that a Lean statement says what its source says. This is different from integration review (does it build, is the evidence bound) and from this document's adversarial review. |
| s837 rule | DIRECTIVES.md, 2026-08-13: tooling and infrastructure work runs under a blanket Level 2 authorization, but any change to a Lean statement, a public count or the honest-count taxonomy waits for Mischa. |
| proof kinds | The honest-count classes from `scripts/classify-proof-kind.py` (PROTOCOLS.md): genuine, specified (conditional form), axiom-discharged, vacuous, warrant-empty, inhabitation-only, sorry-transitive, plus stale, open and permanent. |
| Comparator / Palomar | `leanprover/comparator` checks that a solution proves exactly a separately written challenge statement. Palomar is a registry of formalizations that requires a `formalization.yaml` and a Comparator setup. |

---

## 3. What Stacks is (cited)

**Source and scope.**
- It formalizes the Stacks Project, chapters 1–109, with statements taken at Stacks commit
  `a5811b23a9bf` (2026-04-16). Exercises and obsolete chapters are out of scope.
- Upstream master is now 123 commits and 52 new tags ahead of that pin.
- The text of every tag graded in §4 is the same at the pin and at master (evidence/gap-critic.md
  §2.2).

**Tag coverage.** `api/library.json` holds 16,819 entities:

| status | count | site label and note |
|---|---|---|
| lean_ok | 14,849 | "formalized" |
| in_mathlib | 1,377 | 313 of these cite Stacks code and 229 cite only Stacks code; 20 have no declaration |
| not_applicable | 347 | shown in red; mostly remarks, examples and equations |
| external | 216 | no label. These are section- and equation-level tags that Lean code cites; all have declarations. Not undone work. |
| partial | 15 | shown and labelled |
| conditional | 9 | shown and labelled |
| wrong | 6 | shown as "needs correction" |

The summary's reconciled figures are `formalized` 14,842 (lean_ok in the 107 indexed chapters),
`completed` 16,219 and `formalizable` 16,249. Its `project_formalized` 15,279 cannot be
reproduced from the shipped data, and I do not use it.

**Tiers.**
- StacksCore has 493 tag-to-declaration links (462 distinct declarations) and no algebraic-geometry
  directory at all.
- StacksFrontier has 39,810 links (38,232 distinct declarations). 70% of its files sit under
  AlgebraicGeometry.
- So 98.8% of Axiom's own tagged declarations are in the unreviewed tier.
- Per-declaration `provenance` in the data is `draft`, `reviewed` or `mathlib`. The site never
  labels it; only the file path shows the tier.

**Attributes.**
- Mathlib's own `@[stacks TAG "comment"]` is used directly (`Mathlib/Tactic/CrossRefAttribute.lean`;
  `StacksAttribute.lean` is now a deprecated shim). Axiom adds `add_to_stacks`, which tags an
  existing Mathlib declaration, and `@[stacks_fixed]` for structures. `@[stacks]` comments are free
  prose.
- For EGA and SGA, Axiom built `@[ega "IV 7.8.3" "(ii)"]` and `@[sga ...]` with its own environment
  extension (`StacksCore/Tactic/EgaSgaAttribute.lean`, 210 lines). It validates volume and section
  numbers, caps comments at 24 characters, and documents a graded vocabulary: no comment (the whole
  item), "more general", a clause list, or a special case such as "affine case".

**Policy and practice.**
- **Axiom policy:** only the standard axioms `propext`, `Classical.choice` and `Quot.sound`; no
  `sorry`, `admit`, `native_decide` or new axiom. And: "Do not weaken a statement to make it
  provable; if a statement is wrong, say so in the claim."
- **A token audit of 180 sampled files** found none of those, and no heartbeat overrides.
  Docstrings are dense (94–96% coverage) and say candidly what is conditional, partial or
  corrected.
- **Conditional and unconditional versions sit side by side** (406 `...Unconditional` module
  paths), much like PhysProof's `_unconditional` companions.
- **Fidelity checking.** formalization.yaml says each Frontier statement "was checked against its
  Stacks tag" but "has not yet had human review". The blog describes the check as multi-agent
  auditing plus "targeted audits" by unnamed people.

**Site and data.**
- **A static app over dated JSON.** It is served from the CloudFront prefix
  `stacks-site-20261104-160102`. The summary carries `repo_commit` and `generated_at`, but the page
  shows neither. The library view drops docstrings, and the `/source` view is broken in this
  snapshot.
- **Two dependency graphs.** The data hold both the Lean graph (40,433 tagged declarations) and the
  graph of citations in the Stacks text (43,355 edges). 41.6% of citations have a matching Lean
  edge. The Lean graph treats Mathlib as leaves and contracts untagged helpers, so the two are not
  quite like for like. The site shows both graphs but never states the overlap.
- **The task board.** It lists 275 "projects", all with `review_status: proposed`, which the board
  does not show. It also lists 483 open Stacks exercises from a "no_formalize" ledger of 922 items
  with reason codes, also not shown.

**Workflow.**
- **Claiming work.** A contributor files a `claim.yml` issue with the exact statement, a proposed
  Lean statement, existing work and an outline. A maintainer labels it `blueprint-approved` and
  assigns it. The board's blueprint requirements include "A compiling signature alone is not
  statement review."
- **Activity so far.** At 02:35Z on 2026-11-07 there were 12 issues and PRs, 11 from outsiders, all
  with 0 comments and no assignee. No claim had been approved. Kim Morrison (`kim-em`) opened four
  PRs replacing bespoke Frontier proofs with existing Mathlib theorems.
- **Public history.** Main has three commits, plus one on a PR branch. Development happened "in a
  repository internal to Axiom Math". INFERENCE: `completion.measured_at`
  (2026-11-03T20:43:05Z, branch "release", which is not public) is about 8 hours earlier than
  the author-set commit timestamp of `f8e70c5`, the commit the figures are labelled with.

**Credit.**
- Four named maintainers. formalization.yaml lists three reviewers and acknowledges de Jong.
- The site lists about 45 Axiom contributors, marked mathematical, engineering or principal
  investigator. The task board credits Jesse Thorner for its references.
- Automation is listed as "AxiomProver" without naming the underlying models.

**Licence and access.**
- **Code: Apache-2.0**, with no named copyright holder, no NOTICE file and no file headers.
- **Text: GFDL-1.2.** Some Frontier docstrings quote it directly.
- **No terms of use, API terms or robots.txt** exist for the site or its CDN.

**Context.**
- **De Jong's position.** On 2026-10-21 he asked that AI-written comments and PRs not be sent to the
  Stacks Project. Axiom keeps the "dozens" of refinements it found in its own repository, and no
  errata list exists (GitHub issue #5).
- **Community values.** Avigad, Buzzard, Commelin, Degenne, Morrison, Nash and Topaz posted "How to
  Formalize All of Mathematics" on Xena on 2026-10-16. That was 19 days before the release, and it
  does not discuss Stacks. It argues for reuse, deference to Mathlib and public review, and
  presents formalization.yaml plus Comparator as the registry route.
- **First consumer.** AxiomMath/Weil (2026-11-06) pins Stacks at `012108f`, along with the exact
  Mathlib commit and Lean v4.34.0-rc2. It says its headline proves a LeanEval statement "verbatim";
  no Comparator configuration was found, so that is its own claim.
- **Reception is thin.** About half of the 26 Hacker News comments concern the announcement's prose.
  Zulip and X could not be read.

---

## 4. What the evidence says about Stacks' trust surface

| Axiom's claim | What the evidence shows |
|---|---|
| "Lean's kernel checks every proof"; builds with no sorry | The indexed commit `f8e70c5` failed `lake build`. Per the fix `012108f`, the kernel rejected a duplicated equation lemma that `simpa` had generated. At least 11 tags marked lean_ok have declarations in modules that could not build: 0BPA, 0BQ5, 0BQF, 0BQG, 0BSA, 0B3X, 0EY3, 0F21, 0E8Q, 0BQI, 0BSC. That counts only the two directories traced. The site still serves this commit. Main (`5ed82d1`) has no public build receipt. Nothing was rebuilt here. |
| "each statement was checked against its Stacks tag" | 15 of 15 sampled tags graded faithful (stratified sample; see §1). One sampled tag, 0F5Y, also carries a vacuous declaration beside the faithful one. Outside the sample, 0F5X is lean_ok with only such a declaration: it assumes `IsGrothendieckAbelian.{max w u v}`, which only zero categories satisfy. Axiom's docstring says this; the status does not. |
| "needs correction" (wrong, 6 tags) | Six different situations, with no reason codes:<br>• 03SS: a hedged remark, resolved.<br>• 0F2W: Lean and source agree, and no reason is published.<br>• 0DIR: a speculative remark that has no statement to formalize.<br>• 0G8C: a sign discrepancy that Axiom attributes to a convention (unchecked).<br>• 0FBC: Chern classes replaced by free parameters.<br>• 0780: a Lean statement satisfied by taking "all modules" as the family, so it says nothing.<br>Axiom flagged 0780 itself. Meanwhile 0GHE, whose Stacks text Axiom's own file says is false as stated, is lean_ok, so the label is not applied consistently. 17 of the 30 weak tags have lean_ok tags depending on them in Lean, and those dependents carry no mark. |
| "the whole project is formalized" (home page) | 30 tags are partial, conditional or wrong, and the headline does not say so. Exercises are out of scope (with a reasoned exclusion ledger the site does not show). |
| Every PR is reviewed by the maintainers | Untested. No outside PR has been reviewed yet. The only merge was a maintainer's version bump. |

**INFERENCE.** For a library of this size, Stacks' fidelity is better than I expected. What gets
through is what "no sorry, standard axioms" cannot see: statements that are true only because their
hypotheses cannot be met, statements that say nothing, and conditional inputs. Axiom's own status
layer does catch the conditional ones; it labels all nine.

How PhysProof's tools would have done on these cases:
- **The trivial-statement pattern of 0780** is something Gemini's new `universeBumpWitness` linter
  is designed to catch. That claim comes from the Gemini branch's report and was not run here.
- **The 0F5X pattern** would most likely get past PhysProof's existing detectors.
  `assert_not_vacuous` checks only conclusions. `detect-orphan-premise.py` and
  `detect-unwitnessed-structure.py` check whether a hypothesis is ever supplied, but lexically, and
  `IsGrothendieckAbelian` is supplied in general: only the universe level makes it empty.
  (INFERENCE; not run on 0F5X.)

---

## 5. Side-by-side comparison

Verdicts are for PhysProof against Stacks (INFERENCE).

| Axis | Stacks | PhysProof | Verdict for PhysProof |
|---|---|---|---|
| **Identity** | A permanent tag per source item. Retired tags are kept with a reason. Graded EGA/SGA references. | Lean names, which break on rename (11 `@[deprecated]` aliases); `@dashboard` file IDs (617 of 1,201 files); Validation row IDs (365); paper claim IDs in 3 `claim-audit.json` files. `/cite/{sha}`, promised in `docs/POST-PUBLICATION-PLAN.md:24`, returns 404. | **Weaker.** No rename-proof, graded result ID outside Validation. |
| **Status meaning** | Coverage of a source item, assigned by Axiom's pipeline, labelled, no reason codes. | Proof kinds from detectors (`.proof-kind-summary.json`): genuine 567, specified 21, axiom-discharged 62, vacuous 3, inhabitation-only 7, sorry-transitive 7, stale 158, open 8, permanent 32 (`.sorry-db`). The file itself calls these "legacy raw source-form" labels and "partially-unverified", not certification. 62 of the "genuine" depend on non-standard axioms, and the census-confirmed counts are null. | **Different.** A richer disclosure taxonomy, with its own stated limits. Nothing on fidelity to a source. |
| **Axioms** | Standard three only, library-wide (Axiom's claim, consistent with the sample audit). | 101 declared project axioms (Levels L2–L5 of the axiom ledger: 23, 12, 65, 1; 3 unclassified at the default), 34 `native_decide` auxiliary axioms, `sorryAx`. 67,767 of 68,337 constants have only standard axioms. `assert_pure_kernel` is used on 17,374 lines in 940 files. | **Different.** Weaker as a blanket rule. Every exception is named and measured; selected ones are build-guarded. |
| **Admissions** | Zero `sorry`. Undone work is labelled (partial, conditional, wrong) or excluded by scope. | 40 `sorry` tokens: 8 open and 32 permanent by design. The headline "done" (650) includes 21 specified and 62 axiom-discharged results. | **Different.** PhysProof counts its admissions in the total; Stacks labels its weak tags but keeps them out of its headline. |
| **Review** | By tier and per declaration (`draft` or `reviewed`), not displayed. Core is about 1.2% of tagged declarations. "Self-assessed". | Integration review: SHA and evidence binding, build, detectors. All 365 Validation rows carry a seat review bound to file hashes, which goes stale when inputs change (`scripts/build-unified-validation.py`). No recorded human statement review. 3,836 commits carry a Claude Co-Authored-By trailer. Gemini (336) and Codex (165, plus 16 Co-Authored-By) sign with an `Agent:` trailer. Loop close-out commits carry none. | **Mixed.** PhysProof is stronger on bound, expiring reviews for Validation rows and has no human review tier; Stacks has a small human tier. |
| **History** | Three public commits; internal repository; internal ilean and ledger commits. | 8,903 commits, 1,003 journals, 461 create-only continuity records, exact-commit receipt procedure, all public on SourceHut. | **Stronger** on process transparency. |
| **CI** | No public CI configuration (no `.github/workflows`); private CI unknown. | `.build.yml` exists; SourceHut rejected job submission on 2026-10-06 (paid account required); no hosted CI success is claimed. | **Equal**: neither shows a hosted CI run. |
| **Self-description** | `formalization.yaml` v0.4. | None on main. Gemini's branch adds one that fails the schema (§6). | **Weaker.** |
| **Dependency audit** | Lean and citation graphs both in the data; the overlap is never stated (41.6% by derivation). | `edge-provenance-diff.py` (2026-08-21): 622 of 835 hand-written edges (74.5%) have an import path at module level; 206 have none; 413 imports have no written edge. | **Equal or stronger**, already measured at a coarser grain. |
| **Presentation** | Static, dated, commit-pinned (commit not displayed); per-tag page beside the source text. | Live Worker over KV; content-addressed atlas carrying `gitHead`; per-declaration axiom closure and detector marks; freshness gates. | **Different.** Richer and live, but not citable by commit. |
| **Workflow** | Public claim with a blueprint and maintainer approval (unexercised); public task board. | Private, same-host path claims with SHA-bound evidence; proposal queue (152: 83 approved, 51 expired); `make statement-audit` scaffold for hard targets; `/sorrys`; no outside claim path. | **Different.** Stronger evidence binding; weaker on statement pre-approval and outside access. |
| **Credit** | Named maintainers and reviewers, contributor roles, one AI system. | Per-commit model trailers and per-record authors; no credit roll or role list. | **Different.** Finer AI attribution, no human roles. |

**PhysProof weaknesses this comparison exposed** (each verified):
- **No rename-proof result IDs** outside the Validation rows.
- **Doc drift:**
  - `/cite/{sha}` is promised but missing.
  - The headline table in `docs/AXIOM-LEDGER.md` is the session-787 count (163). The live census
    is 101, and the ledger does not point to it.
  - README's "blueprint refresh" for `make superend` does not exist.
  - The Project instructions (`META/claude-project/PROJECT-INSTRUCTIONS.md:28`) say "47 checks";
    the Makefile has 49.
- **Licence headers.** NOTICE.md records an open, Level 4 licence-header decision for 40 files.
  About 300 tracked PhysProof Lean files carry Apache or "All rights reserved" headers. About 200
  are in-house boilerplate under the open Level 4 decision. About 100 are SPDX Apache-2.0 notices
  on code adapted from OpenAI's math release, and 34 of those are listed in no NOTICE file (the
  integrator review's count).
- **No human statement review is recorded anywhere.**

---

## 6. The Gemini branch, and what I would check before integrating it

`gemini/stacks-modeling-2026-11-07` (`ebca18b57`, submitted) adds:
- `PhysProof/Util/PhysTagAttribute.lean` (622 lines): `@[phys_tier core|frontier]`,
  `@[phys_tag TAG "clause"]` and `@[lit_ref WORK "LOCATOR" "clause"]`, with validation and
  commands to list them.
- Two linters in `PhysProof/Linter.lean`: `universeBumpWitness` (the 0780 pattern) and
  `unusedPhysicsHyp`.
- Two ported StacksCore modules (`PhysProof/Topology/StacksCoreCover.lean`, 350 lines;
  `PhysProof/CategoryTheory/StacksCoreSpectralSequence.lean`, 848 lines).
- A hand-written root `formalization.yaml`.

Its report says the four targets built (2,801 jobs) and pass `assert_pure_kernel`. I did not
rebuild them. Its evidence folder holds `report.md` and `validation.json` only, with no raw build
log or source-hash receipt. That makes it a reported targeted check, not a reproduced one, and
nothing has been integrated or replayed. Gemini reports Mischa approved the four directions (tiers
as metadata, tags and `formalization.yaml`, linters and the erratum pattern, the ports). No
repository record of that approval exists. The points below are about content, not whether to do
it.

Facts I checked that bear on integrating it:
1. **The manifest fails the v0.4 schema.** It lacks three required properties, `project`,
   `automation` and `review` (validated with `jsonschema` against `v0.4.schema.json`). Its
   `webpage: https://physproof.org/` does not resolve. It also states `human_review: "statement"`,
   which no record in the tree supports.
2. **"Core" means something different here.** `phys_tier core` is decided by kernel purity: only
   standard axioms, no `sorryAx`. Moreover, `classifyDeclTier` (`PhysTagAttribute.lean:196-201`)
   would class every *untagged* declaration whose closure has only standard axioms as `core` by
   default, if called; `classifyDeclTier` has no call sites at `ebca18b57`. If it is ever wired in,
   most of the library would read "Core" without anyone having looked at it. Stacks'
   Core means *human-reviewed*. Calling kernel-pure code "Core" invites the reading that it was
   reviewed (INFERENCE). A4 below keeps these apart. Codex's handoff note (mail `f05541c6`) reached the same finding
   independently.
3. **`@[phys_tag]` uses Stacks' exact format** (four digits or capitals), so PhysProof IDs could be
   mistaken for Stacks tags.
4. **The ported files carry a header** reading "Copyright (c) 2026 PhysProof Contributors. All
   rights reserved. Released under Apache 2.0", naming Axiom's repo in prose. NOTICE.md is not
   updated. That adds to the open Level 4 licence-header decision.
5. **The port pins `f8e70c5`, the review pins `5ed82d1`.** The port takes from `f8e70c5`, the
   commit that did not build; Codex's review and this one read the repository at `5ed82d1`. Of the
   12 Stacks source files the ports name, 10 are byte-identical at both commits.
   - The other two differ only by changes from the Lean v4.35 bump:
     `StacksCore/Algebra/Homology/ExactCouple.lean` (`α` becomes `α.asHom`) and
     `StacksCore/CategoryTheory/Subobject/Limits.lean` (4 lines added, 101 removed).
   - The ports' headers already cite `f8e70c5`; they should add that it failed to build.
   - The "144 files / 646 tags" figures that Codex's handoff note (mail `f05541c6`) mentions appear in neither the branch report, its
     manifest nor `validation.json`, so I could not trace them.
6. **The two ported modules have no stated PhysProof consumer** (INFERENCE from the branch report).
   Gemini reports that Mischa approved porting them; no repository record of that approval exists.
   For later ports, B1 below argues for waiting until
   there is a consumer.

**Criteria I would apply**, all for Mischa and the integrator:
- The manifest validates against the schema, is generated from live stores rather than hand-written
  (A3), and claims no human review that is not recorded.
- The tier labels say "kernel-pure", not "core", and untagged declarations are not classed by
  default.
- The evidence includes a raw build log and a source-hash receipt, so the integrator can tell a
  reproduced check from a reported one.
- The ID format is distinct from Stacks tags.
- The ported files carry an accurate attribution header, with a NOTICE.md row each.
- Nothing is ported without a consumer.
- The linters land with fixtures and a positive control: a fixture is a control only once proved to
  be the thing it claims.

---

## 7. Part A: modelling PhysProof on Stacks

**How the options map onto PhysProof's existing pieces.**

| PhysProof piece | Stacks analogue | Options that touch it | What would change |
|---|---|---|---|
| Pillars (`docs/pillar-criteria.json`, scoped by path prefix) | chapter → section hierarchy | A1, A2 | Pillar exit theorems get IDs and graded relations to their sources. Pillars stay scoped by path. |
| `.sorry-db` (866 curated items, proof kinds) | per-tag status | A1, A2 | Seed the pilot from its 15 `capstone` tags and 15 milestones. Grades read `proof_kind` where a row exists and the axiom census where it does not. |
| Axiom ledger and census | Axiom's three-axiom policy | A3, A6 | The manifest and snapshots report the census with its scope. The ledger gets a dated pointer to it. |
| Validation trails (`unified-validation.json`, 365 rows) | review state per declaration | A1, A4 | Reuse the existing row IDs. Generalise its hash-bound `reviewed_bound`/`stale_review` mechanism. |
| Dashboard and atlas | static, commit-pinned site | A6, A7, A8 | A commit-addressed snapshot, `/cite`, an errata page in the Honest Ledger group, the edge audit at declaration level. |
| Papers (`claim-audit.json` ×3, `paper-manifests`, 19 papers) | tag ↔ declaration binding | A1 phase 0, A10 | Roll the claim binding out to every companion paper. |

### A1. Permanent PhysProof result IDs. *Adopt.*
- **Phase 0.** Roll `claim-audit.json` (schema version 1) out to every companion paper. It already
  binds a paper's claim IDs and kinds to a declaration, path, line and content hash at a pinned
  commit, so it is the closest existing analogue to a Stacks tag. It needs no Lean change.
  `paper-manifests.py` already has each paper's closure.
- **Phase 1.** A tracked registry (`ids.tsv`: ID, current declaration, kind, date introduced),
  checked by the existing `lint-name-existence.py`, plus a marker attribute read by a scanner (the
  33-line pattern in `Weil/Attr.lean`).
  - **Seeds:** the 15 `.sorry-db` capstones, the 15 milestones, pillar exit theorems, and the
    existing Validation row IDs (reused, not reminted).
  - **Rules from Stacks:** never reuse an ID or point it at a different statement. A retired ID stays
    in the registry with its reason.
- **Phase 2**, optional. An environment extension with validation and root-placed gates (the
  `EgaSgaAttribute.lean` pattern; about 300–450 lines of Lean and 100–200 of Python). Gemini's
  `PhysTagAttribute.lean` may serve if it meets §6.
- **ID format.** Not four characters, so it cannot be mistaken for a Stacks tag; for example
  `PP-` followed by four characters.
- **Surviving renames** also needs A6's `/cite` route and dashboard lookup through the registry.
- **Effort.** Phase 0 Small per paper, Medium overall; phase 1 Small; phase 2 Medium.
- **Level.** Phase 1 tooling is Level 2 under the s837 rule; a root-imported attribute module is
  also Level 2. Declaring IDs permanent is a public commitment, so it is Mischa's. Keep pilot IDs on
  a branch that is not mirrored until he decides.
- **Risks.** Permanence has to be maintained. IDs can multiply; give them only to results a paper or
  the dashboard cites.

### A2. A graded relation to the source. *Adopt, extended.*
- **The vocabulary.** Axiom's EGA/SGA grades (`whole`, `more-general`, `clauses (i)(iii)`,
  `special-case: <restriction>`), plus PhysProof's own: `conditional-on: <hypothesis or axiom>`,
  `statement-only` (a `sorry` body), `toy-model` (a positive control, not the physical object),
  and `refutes` (a kernel refutation of a source's claim). Require the part to be named; Stacks
  lets a bare "partial" through.
- **A gate.** An ID graded `whole` must pass `assert_pure_kernel` and must not carry the proof kind
  specified, vacuous or inhabitation-only.
  - This is the "zero sorry, standard axioms" rule applied where it belongs: to results that claim to
    be the whole source statement, not to the whole library.
  - On the phase 1 pilot it is a Python check, reading `proof_kind` from `.sorry-db` and the axiom
    census for declarations without a row. Checking during elaboration waits for A1 phase 2.
- **Effort.** Small on top of A1.
- **Level.** Tooling is Level 2. Publishing grades on headline results, and any `refutes` grade (a
  claim about someone else's error), is Mischa's; it may count as an extension of the honest-count
  taxonomy (Level 3).
- **Risk.** A grade is still an author's claim. It narrows what can be overstated; it does not
  review fidelity.

### A3. A generated `formalization.yaml`. *Adopt, generated rather than hand-written.*
- **What.** A v0.4 manifest built from live stores at publish time, following the s920
  dashboard-freshness rule by analogy, and checked against the schema in CI or at closeout. The
  draft values are in evidence/pp-interop.md §4b:
  - `sorry_count`: 40, with a note that 32 are permanent by design (the schema has no category
    for that);
  - `axioms`: the standard three, `sorryAx`, 101 named project axioms and 34 `native_decide`
    auxiliaries, each count with its scope string (101 at `ef1273f89`; 96 after the five G₂/E₈
    retirements of 2026-11-07, which the generator reads live);
  - Clay Yang-Mills as `relationship: other`, because a nontrivial Wightman theory with a
    positive mass gap and the classical limit is assumed whole by the axiom
    `constructive_yang_mills_existence_axiom` (corrected 2026-11-09: an earlier version said
    only its existence was an axiom);
  - three seats plus the loop under `automation`;
  - `review.status`: "agent-reviewed" or "self-assessed";
  - `main_results` with measured axiom closures (Stacks omits this field).
- **Effort.** Small: a generator of about 150 lines and a Make target (Level 2).
- **Level.** Committing it to the mirrored repository publishes counts in a new place, so it is
  Mischa's (s837 rule).
- **Risks.** The schema is young. A manifest invites a "40 versus 0" comparison, so its notes must
  say why counted admissions are the honest choice.

### A4. A recorded statement-review state per ID. *Adopt as metadata, not a directory split.*
- **What.** Extend the Validation catalogue's mechanism, a review bound to the hashes of its inputs
  that turns `stale_review` when they change, to every ID. The values are `unreviewed`,
  `seat-reviewed` (a different seat, with a continuity record linked) and `human-reviewed`
  (Mischa or a named mathematician). Keep this separate from kernel purity, which the axiom census
  already records.
- **What a review binds to.** The statement text, the definitions it uses and the identity of its
  dependency closure. A statement whose printed text is unchanged can still change meaning when a
  definition under it changes. Codex makes this point too.
- **Effort.** Small for the field. The reviewing itself is the real and ongoing cost.
- **Level.** Level 2 as a field. Any published count is Mischa's, and so is who counts as a human
  reviewer.
- **Risk.** A seat review is one AI judging another, the same weakness noted in Stacks and in this
  review. Never merge it into `human-reviewed`.

### A5. Statement sign-off before proving. *Adopt, on the existing scaffold.*
- **What.** `make statement-audit` (s887) already scaffolds checked statement obligations before
  attempts on hard targets. Add two things:
  - an optional registry link from `coordination.py claim` to that audit;
  - a sign-off by a second seat before proof work starts on a new or restated statement.
  Borrow Stacks' line: "A compiling signature alone is not statement review."
- **What it is for.** The 12% false or circular rate is from sessions 148–153 and has not been
  re-measured.
- **Effort.** Small to Medium.
- **Level.** It changes the Statement Verification Protocol for every seat, so it is Mischa's
  (close to Level 3). Make it opt-in.

### A6. Commit-pinned public snapshots and a working `/cite`. *Adopt later.*
- **What.** An immutable `summary.json` per deploy (commit, generation time, counts, a link to the
  receipt) at a commit-addressed path, a `/cite/{sha}` route, and the commit shown on the page.
- **Limits to respect:** the atlas's 768 KiB gate, the 24 MiB `/api/sync` cap and the KV budget.
- **Effort.** Medium.
- **Level.** The route and store are Level 2. The published counts and the citation promise are
  Mischa's. Any paid-tier increase is Level 4. The doc fix (mark `/cite` as unbuilt) is Level 1.

### A7. Extend the existing edge audit to declaration edges. *Adopt.*
- **What.** `edge-provenance-diff.py` already measures the overlap between the hand-written graph and
  the import graph at module level (74.5% on 2026-08-21). Re-run it, then add a pass that projects
  the atlas's 149,122 declaration edges onto `@dashboard` nodes.
- **Effort.** Small.
- **Level.** Level 2. It stays a report, with no gate, until it has had three clean runs.

### A8. A public errata and statement-repair page. *Adopt, small.*
- **What.** One page in the Honest Ledger group. It joins `docs/statement-repairs.json` (2
  projects; one of them notes its refutation is not pure-kernel), `.refuted-axioms.json`
  `retired[]` (9) and the literature errors PhysProof's Lean has found. That is about 11 items:
  the list Stacks issue #5 asks Axiom for.
- **Effort.** Small.
- **Level.** Level 1 for the data. Wording that names others' errors is Mischa's.

### A9. Credits and roles. *Adopt, small.*
A page and manifest field naming Mischa's role, the seats, the external foundations (Mathlib and the
Lean-QuantumInfo fork) and paper co-authorship. Small effort. The wording is Mischa's.

### A10. Reference locators with stated non-assertions. *Adopt, small.*
- **What.** Borrow Stacks' `reference_policy` and per-reference `inspection_locus`: every literature
  citation records an exact locator and says what it does *not* assert.
- **Why.** The 2026-09-05 audit found fabricated DOIs, and `citation-lint` cannot currently fail.
- **Effort.** Small.
- **Level.** Level 1 or 2.

### A11. A task board for outside contributors. *Defer.*
Whether PhysProof takes outside contributions is a collaboration decision, at Level 4. The visible
surfaces for open work already exist: `/sorrys`, Good-First-Sorrys, the `/progress` frontier.

### What not to copy, and why
- **A library-wide zero-sorry rule.**
  - It would force PhysProof's 32 permanent admissions out of the count. AUTONOMY invariant 2 and
    Principle 4 of AGENTS.md treat those as content.
  - Stacks' own pattern shows what replaces them: scope exclusions and labelled weak tags kept out
    of the headline.
  - A2's gate applies the rule where it fits: to results claiming to be the whole statement.
- **Development in private with a squashed publication commit.** It hides failures. PhysProof's
  public record of its own failures is worth more than a clean snapshot. Examples: the jointly
  inconsistent `horizontalLift` axioms deleted in session 840, the unsound `native_decide` repaired
  in session 904, and fabricated references.
- **A Core/Frontier directory split.** It would be a Level 3 restructure that churns imports. A4 gets
  the same benefit as metadata.
- **What only Stacks does wrong:**
  - status labels without reasons;
  - weak statuses that do not reach dependents;
  - a site pinned to a commit that does not build, with the commit not shown;
  - an inconsistent "wrong" (0GHE);
  - a headline that leaves the labelled weak tags out.
- **What both projects share:** code written mostly by AI without recorded human statement review,
  and no CI. PhysProof also departs from the Xena values on purpose: it builds in-house rather than
  deferring to Mathlib (AGENTS.md Principle 2; the session 397 charter). This review does not
  count those against Stacks alone.

---

## 8. Part B: using Stacks itself

### B1. As a Lean dependency. *Not now.*
- **No overlap.** PhysProof has 0 `Mathlib.AlgebraicGeometry` imports. Its centre of mass is
  functional analysis, operator algebras, measure theory and matrices, and Stacks has none of these.
  The nearest topic, Čech cohomology, does not match: PhysProof's `CechSetCohomology.lean` is
  set-level, over principal down-sets of an arbitrary directed graph (intended reading: module
  imports).
- **Toolchain skew.** Stacks main is on Lean v4.35.0 and Mathlib v4.35.0; PhysProof is on
  v4.36.0-rc2 with Mathlib `9d581dff`. The one real consumer (Weil) pins all three exactly. No
  Stacks revision for 4.36 exists.
- **Cost.** There is no binary cache, and the library is 23 times PhysProof's lines. I give no hour
  figure, because the only baseline was a cold-build time PhysProof itself withdrew. Targeted import
  closures measured 1–12 modules.
- **Governance.** A new dependency is Level 2. Moving the toolchain to match would be Level 3, and
  would undo the 4.36 port and the QuantumInfo fork.
- **Trust.** It would put unreviewed AI proofs into PhysProof's dependency cone.
- **The free path.** Anything Stacks upstreams reaches PhysProof through Mathlib, though each Mathlib
  bump is itself a Level 3 pin change and a port.
- **Vendoring.** Only with a consumer, a NOTICE.md row and an accurate header, after the licence
  header decision. Gemini's ports (§6) have no consumer yet.

### B2. As an outside test set for the honesty detectors. *Yes, report-only.*
- **The trial.** It was read-only: Python detectors only, using `--root`, which writes no report. It
  ran over 81 fetched Frontier files.
  - **Positive control:** through the same `--root` path, `detect-conditional-form.py` flagged all
    4 planted cases in its own fixture and neither of the 2 clean ones, so the instrument works.
  - **Result:** 0 hits among 739 Stacks theorems in 4 groups (conditional, wrong, partial, random
    control).
  - **What that means:** PhysProof's conditional form means repackaging the conclusion as a
    hypothesis (P→P). Stacks' "conditional" means proved under extra hypotheses, a different idea.
    So this is not a blind spot. It is evidence that the sample has no P→P repackaging.
- **Worth turning into fixtures.**
  1. **03W0's shape:** a hypothesis carries the literature result, and the body applies one lemma to
     it. One tag shows it. It is a reduction lemma, which PhysProof keeps legitimately, so the case
     is a fixture to measure against, not a known miscount.
  2. **The 0F5X universe-level vacuity** (§4).
  3. **A likely false-positive class in `detect-unused-hypothesis.py`.** Its two high-confidence hits
     are explicit binders whose type is a class abbreviation, which act as instances (INFERENCE;
     not checked in Lean).
- **Proposal.** PhysProof-authored minimal reproductions, not copies of Stacks code. Each lands with
  the detector that catches it, because `honesty-self-test` is part of `make integrity`. Coordinate
  with Gemini's `universeBumpWitness` linter rather than duplicating it.
- **Effort.** Small to Medium.
- **Level.** Level 2 for report-only work. Anything that changes a classification or a public count
  is Mischa's.
- **Risk.** Stacks' labels are self-assessed, not ground truth.

### B3. As a target or benchmark. *Low priority.*
- **What.** PhysProof's seats could practise on Stacks' 30 weak tags or 275 tasks locally, as the
  TheoPhysEval runs did.
- **Against.** It needs a separate Lean v4.35 environment, it would be graded only by the seats
  themselves, and the subject matter is far from PhysProof's.
- **Level.** Level 2 locally. Publishing results is Mischa's; claiming tasks is Level 4.
- **Recommendation.** Not now.

### B4. As a source of formats and conventions. *Yes, cheap.*
- `formalization.yaml` (A3), the two attribute templates (A1), the graded vocabulary (A2), the
  blueprint and reference-policy wording (A5, A10).
- **Usable today, with no new code:** Mathlib's `@[wikidata QID]` (about 170 uses in PhysProof's Mathlib;
  168 to 178 depending on the count's regex)
  and `@[dlmf REF]` (22 uses), on named physics results and special-function lemmas. Level 1.

### B5. As a publishing surface. *No.*
Stacks is a single-source library of algebraic geometry. The routes that could fit PhysProof are a
registry (formalization.yaml with Comparator; Palomar) or an outside challenge statement. Submitting
to either is Level 4.

### B6. As a collaboration channel. *Mischa only, Level 4.*
- **What could be reported.** 0F5X's empty public statement, and the site indexing a commit that
  does not build. 0780 is already flagged by Axiom; at most one could ask what "needs correction"
  means there.
- **Context.** The channel has had no maintainer response so far, though it is three days old. De
  Jong has asked for no AI-written contributions to the Stacks Project itself. Anything sent should
  be written or reviewed by Mischa and say how it was produced.

### B7. Anchoring a headline to an outside statement. *Later, research first.*
- **The pattern.** A solution proves exactly a separately written challenge statement, checked by
  Comparator.
- **PhysProof has already studied this.** Its own audit (`META/audit-2026-09-03`, finding
  `mathlib-lean-17`, confirmed) read Palomar's rules first-hand:
  - a challenge file that imports only Mathlib;
  - `comparator.json`;
  - `formalization.yaml`;
  - a supported Lean release (an RC toolchain may not qualify).
- **Precedents it found.** OSforGFF is registered. Douglas's `lgt` (a strong-coupling mass gap for
  lattice Yang-Mills, U(n), 0 sorries) is verified by the Lean FRO's Comparator.
- **Why it is Large.** Restating any PhysProof capstone in Mathlib vocabulary alone is not trivial.
- **Level.** Submission is Level 4.

### B8. Read-only lookups against the site's data. *No.*
There are no terms of use, the URL prefix is unversioned, and the value is low. Use the repository at
a pinned commit instead.

---

## 9. Decisions for Mischa

Each question takes yes or no unless it offers options. My recommendation is in italics.

1. **Fix the plain doc drift now?** Mark `/cite/{sha}` as unbuilt in POST-PUBLICATION-PLAN.md,
   and correct README's "blueprint refresh". *Yes. Level 1.*
2. **The axiom ledger:** add a dated note under the session-787 table pointing to the live census
   (101, with scope), leaving the 163 as the historical record? *Yes.*
3. **Project instructions:** change "47 checks" to 49 in the claude.ai Project instructions and
   their repo copy? *Yes. They are your text.*
4. **Extend `edge-provenance-diff.py` to declaration edges (A7)**, report-only? *Yes. Within the
   s837 rule; listed so you can see it.*
5. **The Gemini branch.** Gemini reports an approval of its direction; no repository record
   exists, so this is still your decision. Integrate it as is (a),
   integrate it with §6's content fixes (b), or hold it until A1–A3 are designed (c)? *b.* The
   integrator thread reviews it; this is my recommendation to that review.
6. **The licence-header question:** about 300 files have Apache or "All rights reserved" headers
   under a CC0 repo. About 200 are in-house boilerplate; about 100 are SPDX notices on adapted
   OpenAI math code, 34 of them missing from NOTICE files. Do you want a proposal with options? *Yes. Level 4, so yours alone.*
7. **Start the ID pilot (A1 phases 0–1 with A2 grades)**, on a branch that is not mirrored? *Yes.*
8. **Make IDs permanent and public** once you have seen the pilot? *Decide after the pilot.*
9. **A generated, schema-checked `formalization.yaml` (A3)**, with `review.status` set to
   "agent-reviewed" (a) or "self-assessed" (b)? *Generate it now; you pick a or b; publish only
   on your approval.*
10. **A statement-review field per ID (A4)**, with human reviewers being you only (a), you plus
    named outside mathematicians (b), or no human tier for now (c)? *b, recorded only when it
    happens.*
11. **Second-seat sign-off before proving new statements (A5)**, opt-in? *Yes, as a pilot.*
12. **The Stacks detector test set (B2)**, report-only? *Yes.*
13. **Commit-pinned snapshots and `/cite` (A6), the errata page (A8), and credits (A9)?** *Yes to A8
    and A9 when convenient. A6 after the pilot.*
14. **Stacks as a Lean dependency (B1), or as a place to publish (B5)?** *No to both. Revisit B1
    if PhysProof starts homological or sheaf-theoretic work.*
15. **Contact Axiom about 0F5X and the indexed commit (B6)?** *Your call. If yes, a short note
    written or reviewed by you.*
16. **Defer the outside contributor board (A11), the benchmark (B3) and external-statement
    anchoring (B7)?** *Yes, defer all three.*
17. **Codex's library of 10–20 result pages** (§11), starting with its interactive 3×3 "Where can
    one classical bit be read?" page? *Yes, as the presentation half of the A1 pilot, built on the
    same IDs.*
18. **Codex's finite-gluing bridge pilot** (§11): compare PhysProof's down-set gluing with sheaf
    matching families, searching Mathlib first and adding no Stacks dependency? *Yes, but low
    priority. It also tests a real limit in PhysProof's own gluing: uniqueness holds only on the
    covered vertices.*

---

## 10. Limits of this review

- **No Lean was built.** Stacks' build and axiom claims beyond the token audit are Axiom's own,
  with no public receipt.
- **The fidelity grades are one AI agent's judgment** on algebraic geometry: a stratified sample of
  15, plus the 6 "wrong" tags. That is the same kind of model-judge evidence this review discounts
  in Stacks. Several definitions local to Stacks were not audited.
- **Zulip and X were not readable.** No independent expert audit of Stacks was found. Stacks'
  compute, cost and duration are not published.
- **The GitHub observations cover three days after release.**
- **The Gemini branch was read, not rebuilt.** Its Lean was not reviewed line by line.
- **Some Stacks summary numbers** (`project_formalized`, `project_tags`, `lean_edges`) do not
  reconcile, and are not used.

---

## 11. Reconciliation with Codex's review (added after reading it)

Codex's report is `META/codex-stacks-review-2026-11-07/reports/Stacks and PhysProof.md` at
`42ca0c2fa`. It came with a handoff naming three points to reconcile. I read both after this review's
first version was committed.

**Where the two agree.**
- **Identity.** Make PhysProof a library of permanent, citable results whose IDs survive renames,
  with versions or successors when a claim changes. Codex proposes the form `PP-QI-0001`, which
  also avoids the Stacks-tag collision (A1).
- **Graded mapping.** Label each declaration's relation to its result: full formalization, clause,
  restricted case or generalization (A2).
- **Separate review.** Keep a statement-review field apart from the proof kinds, because "genuine"
  is only what remains when no detector fires (A4).
- **Tiers as metadata,** not directories.
- **A corrections ledger** that keeps the original wording (A8).
- **Blueprints tied to the claim registry**, with AI and human review attributed separately (A5).
- **No broad Stacks dependency.** Mathlib first.
- **Licences.** Apache-2.0 for the code, GFDL for the text.
- **The three reconcile points**: §6 points 2 and 5 and its receipt paragraph answer them.

**What Codex adds that this review now adopts.**
- **A first library of 10–20 result pages.** One proposed page is an interactive "Where can one
  classical bit be read?" over the existing 3×3 coherent-cluster theorem
  (`PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean`). It is shown as a finite
  model, with its quantifiers visible and no claim of general recovery. This is the presentation
  half of the identity pilot, which this review had left implicit (§9 item 17).
- **Six dimensions on each result page,** kept separate: scientific role, mathematical scope,
  machine evidence, semantic review, empirical evidence, and workflow or release state.
- **Review bound to definitions and dependencies**, not only to statement text (added to A4).
- **AXLE's limits.** Axiom's hosted Lean service has neither a Stacks nor a PhysProof 4.36
  environment. Its `verify_proof` replaces the candidate's imports, so a hosted success would not
  show that a PhysProof module compiles. That is a reason to keep integration local.
- **A warning about PhysProof's own code.** `secondChernNumber`
  (`PhysProof/Geometry/FiberBundle/Curvature.lean`) is documented as a constant-zero placeholder.
  Algebraic Chern classes from Stacks must not quietly stand in for the missing smooth invariant.

**Where they differ.**
- **The Čech and gluing bridge.** This review graded PhysProof's `CechSetCohomology.lean` a poor
  match for Stacks (set-level, over an import graph). Codex proposes a small pilot comparing its
  down-set gluing with sheaf matching families.
  - The pilot also tests a real limit. Reading `GluesTo`, a gluing constrains the global assignment
    only on the down-sets of the cover. So uniqueness holds only on covered vertices, as Codex says,
    and an ordinary sheaf-gluing claim would need the ambient space restricted to the covered union.
  - I agree it is worth doing as a Mathlib-first pilot that adds no dependency. I still rate its
    relevance to the three anchors low (§9 item 18).
- **Coverage.** Codex's report covers the site, the contribution process and seven sampled modules,
  and says it is not a semantic audit.
  - **This review adds**, all absent from Codex's report:
    - the failed build at the indexed commit;
    - the empty 0F5X statement and the trivial 0780 one;
    - the fidelity sample;
    - the observed maintainer response;
    - the Weil consumer's exact pins;
    - the Xena context (Codex also cites de Jong's notice);
    - the Gemini manifest's schema failure.
  - **Codex adds** product and design detail: page structure, navigation (Library · Atlas ·
    Frontiers · Research journal · Contribute), the routing 404s on direct requests (Stacks issue
    #3), and AXLE.

**Not disputed.** Neither review contradicts a measured fact in the other.

---

*Footer.* Worktree `.claude/worktrees/wonderful-pascal-435ef0`, branch
`claude/wonderful-pascal-435ef0`, base `ef1273f89`. Registry claims
`claude-stacks-review-2026-11-07` (this file) and `claude-stacks-review-evidence-2026-11-07` (the
evidence folder). Submitted for integration at the commit that adds this sentence (a fixup on `e0ca629a5`); the
worker did not push. Stacks
data snapshot `repo_commit f8e70c5`, generated 2026-11-04T10:03Z. Stacks repository read at main
`5ed82d1`. PhysProof state read between 2026-11-07T01:46Z and 03:25Z. Method: seven research agents
and a gap critic built the evidence notes. Five adversarial reviewers (facts, PhysProof grounding,
honesty and governance, completeness, reader) checked the first draft, and `bcba34117` applies
their accepted findings. A second revision, after 04:30Z, adds §11 and the Gemini receipt, tier
default and pin facts in §6.
