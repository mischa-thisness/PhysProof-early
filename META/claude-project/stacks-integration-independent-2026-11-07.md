# How PhysProof should integrate Axiom Math's Stacks: an independent plan

*2026-11-07. Claude Code worker (Opus 5.5), Claude project thread "And also run the prompt yourself, how to integrate axiom stacks". Branch `claude/funny-kare-2b278c`, base `ef1273f89` (= `origin/main` when fetched), registry task `claude-stacks-integration-independent-2026-11-07`. No session number was assigned and none is claimed.*

**Independence.** Sections 0 to 7 and 9 were written before I opened any of the three earlier answers (the Claude thread's review, Gemini's modelling branch, Codex's review). Section 8 was written afterwards and compares them. My subagents were told not to open those answers, the seat mailbox, or any branch other than this worktree's HEAD; none reported doing so.

**What was and was not checked.** Everything about Stacks here comes from its own sources: a fresh clone of `github.com/AxiomMath/Stacks` at `5ed82d14634e8d9576bb844c7bd4e3da66d450e7` (the tip on 2026-11-06), its website and the JSON behind it, its blog post, the formalization.yaml schema, and the Stacks Project's own tag pages. Everything about PhysProof comes from this worktree at `ef1273f89` and PhysProof's Mathlib checkout `9d581dff`. **Nothing was compiled.** I tried to compile StacksCore module by module against PhysProof's toolchain; the session's safety classifier refused, because compiling a Lean file runs that repository's meta code. So every statement below about building, porting or axioms rests on static reading, and the claim "Stacks uses only the three standard axioms" is Axiom's claim, not a PhysProof receipt. The evidence directory is `META/claude-project/stacks-integration-independent-2026-11-07/`; section 7 indexes it.

---

## 0. The answer

PhysProof should integrate Stacks as **a reference and a calibration corpus, not as a dependency**. Concretely:

1. **Cross-references without an import.** PhysProof's Mathlib already ships the attributes Stacks uses (`@[stacks]`, and also `@[wikidata]`, `@[dlmf]`, `@[oeis]`, `@[lmfdb]`, `@[kerodon]`, `@[pibase]`). Adopt them, with Stacks' own partial-coverage comment convention, on the PhysProof declarations whose statements actually are the cited item. The Stacks-specific yield is close to zero; the general pattern is the real import.
2. **A detector regression set.** Stacks' unreviewed tier contains hundreds of statements whose own docstrings say "conditional", "deliberately untagged", "not a proof of Tag X". That is the first labelled corpus of another AI prover's honesty disclosures PhysProof can test its detectors against. A pinned 40 to 60 entry manifest, fetched at test time, needs no vendoring.
3. **Describe PhysProof in the same community format.** Stacks publishes a `formalization.yaml` (mathlib-initiative schema v0.4). PhysProof could generate one from its live stores. Whether to publish it is your call.
4. **Keep a gated path to real imports, and do not take it now.** No PhysProof proof needs Stacks today: it would close 0 of the 8 open sorrys and 0 of roughly 109 axioms. The toolchains differ (Lean v4.35.0 against v4.36.0-rc2), there is no olean cache, and 97% of the tagged content is the unreviewed AI-written tier. Write down the trigger conditions now so the decision is quick when a real need appears.

What I would refuse is in section 5. The phased plan is in section 6, and the menu for you is in section 9.

---

## 1. What Stacks is, as of 2026-11-07

| Fact | Value | Evidence |
|---|---|---|
| Repository | `AxiomMath/Stacks`, created 2026-11-04, three commits on `main` | `git log` in the clone |
| Licence | Apache-2.0 for the code; no NOTICE file; the Stacks Project text it formalizes is GFDL 1.2 | `LICENSE`; README licence section; `stacks-web-surface.md` §(e) |
| Toolchain | `leanprover/lean4:v4.35.0`, Mathlib tag `v4.35.0` = `56a00585…` | `lean-toolchain`, `lake-manifest.json` |
| PhysProof's toolchain | v4.36.0-rc2, Mathlib `9d581dff`, which GitHub's compare API reports as 357 commits ahead of `56a00585` and 0 behind | compare API call, 2026-11-07 |
| Drift inside Stacks | README says v4.34.0-rc2; the only git tag, `v4.34.0-rc2`, points at the v4.35.0 commit | README line 7; `stacks-web-surface.md` §(d) |
| Size | StacksCore 445 files, 37,374 lines; StacksFrontier 62,527 files, 18,018,676 lines (about 1.0 GB) | `stacks-repo-static.md` §(a) |
| Tiers | StacksCore is human-reviewed to Mathlib standards. StacksFrontier is AI-written, "builds and is axiom-clean" by their account, and is not reviewed | `formalization.yaml` `review:` block; CONTRIBUTING |
| Tags | 16,443 distinct Stacks tags in code (comment-aware count): 507 in Core, 15,960 in Frontier, 24 in both. 42,372 attribute rows; 75% of Frontier rows carry a partial-coverage comment such as `"part (2)"` | `stacks-repo-static.md` §(b) |
| Their completion data | Site snapshot of commit `f8e70c5dd`: 16,249 formalizable tags, 16,219 complete; the other 30 are 15 partial, 9 conditional, 6 marked wrong (03SS, 0780, 0DIR, 0F2W, 0FBC, 0G8C) | `api/summary.json`, sha256 `8393b341…`; `stacks-web-surface.md` §(a) |
| Trust scan (text, comments and strings masked) | 0 `sorry`, `admit`, `native_decide`, declared `axiom`, `implemented_by`, `extern`, `unsafe`, kernel-skip options or raw `addDecl` in code. 3 `decide +kernel`, 12 `maxHeartbeats 0`, and custom tactics that build terms without elaborator defeq checks but still pass the kernel | `stacks-repo-static.md` §(c) |
| CI, releases, cache | No workflows, no releases, no olean cache ("planned"). Nothing public shows the full library has been built | `stacks-web-surface.md` §(d) |
| Machine-readable data | Undocumented, unlicensed static JSON on CloudFront behind the site, pinned to commit `f8e70c5dd` (two commits behind the tip): tag → declarations → module, pinned GitHub line links, dependency graphs, per-declaration `provenance` (draft/reviewed/mathlib) | `stacks-web-surface.md` §(a) |
| Links back | The Stacks Project site (stacks.math.columbia.edu) links to no Lean, Mathlib or Axiom declaration on the 17 tag pages fetched | `stacks-web-surface.md` §(f) |
| Module system | Every Stacks file is a Lean `module`; no PhysProof file is (0 of 1,201) | `stacks-repo-static.md` §(f) |

Three findings about Stacks matter most for PhysProof's honesty rules.

**Frontier is honest in prose and inconsistent in labels.** Frontier has a culture close to PhysProof's: it keeps conditional statements conditional, leaves them untagged, and names general versions `…_unconditional` (416 names). 2,177 files say explicitly that a declaration is not tagged. But 346 tagged rows (250 tags) carry comments saying the result is conditional on hypotheses the library does not prove, so the tag inventory includes conditional results. Disclosures also go stale: in both cases checked, a docstring said "Tag X is not proved here" while another file tagged X (`detector-transfer.md` §(c).5).

**Frontier builds parallel infrastructure.** On a hashed sample of 61 new definitions, 4 (6.6%) clearly re-define something Mathlib has. More significant: Frontier models the Stacks Project's set-theoretic sites with its own types (`BigEtaleSite`, `BigFppfSite`), mentioned in 17,222 files, against 1,983 that use Mathlib's étale site. Results stated on those sites do not transfer to Mathlib's without bridges (`stacks-repo-static.md` §(e)).

**A tag is a claim with a measurable error rate.** Section 3 measures it.

---

## 2. What PhysProof would use it for

### 2.1 Mathematical overlap is almost nil

The overlap census (`physproof-stacks-overlap.md`) counted the PhysProof files that import any Stacks-domain part of Mathlib (algebraic geometry, sites and sheaves, homological algebra, algebraic topology, ring theory, field theory, representation theory): **12 of 1,201 files (1.0%)**. No PhysProof file mentions `AlgebraicGeometry`, `Presheaf`, `HomologicalComplex`, `GrothendieckTopology`, `PrimeSpectrum` or `TopCat`. Stacks contains no file mentioning quantum, physics, Hamiltonian, Yang-Mills or gauge.

| Question | Answer |
|---|---|
| Open sorrys Stacks would close | 0 of 8 |
| Permanent by-design sorrys in a Stacks-adjacent area | 2 (the SheafOfSorries falsifiers), which must never be discharged |
| Axioms Stacks would retire | 0 of about 109 (column-0 count; the ledger's dated figure is 163) |
| PhysProof declarations whose statement is a Stacks tag | 0 found |
| Files that would get a shorter proof | 0 of 1,201 |
| Files where Stacks is useful as reference | about 6 (CechSetCohomology, SheafOfSorries, LiveImportHollow, and three bundle-cocycle files that could cite the abelian torsor classification 02FQ/03AJ as the analogue) |
| Duplication worth removing | about 4 places, all against **Mathlib**, not Stacks (`TopCat.sheafToTop`, `Alexandrov.principalOpen`, nonabelian `OneCocycle`, `FiberBundleCore`); swap-in feasibility unverified |

PhysProof's load-bearing gaps (Killing–Cartan, SU(n) connectivity, spectral theory, Gaussian measures, smooth principal bundles) are not Stacks topics, and none of the 15 Yang-Mills charter layers is algebraic geometry (`physproof-constraints.md` §7).

### 2.2 PhysProof's rules that any integration must respect

The full list with citations is in `physproof-constraints.md`. The ones that decide this plan:

- A new Lean dependency is level 2; any Lean or Mathlib pin change is level 3; licence changes and contact with other projects are level 4 (`AUTONOMY.md:74, 83, 100, 103`). The s837 blanket level-2 authorization covers tooling and detector wiring, not packages, statements or public counts.
- PhysProof's honest counts are scoped to its own source: `.sorry-db`, the proof-kind classifier, the linters and the witness census all read `PhysProof/` or `PhysProof`-rooted names. Imported Stacks theorems would never enter the done or genuine counts. Vendored files would enter every source scanner, and those scanners do not lex comments, so Stacks' prose ("axiom AB5", "no sorry") would produce false positives.
- `assert_pure_kernel` follows the transitive closure across packages, so it would catch an axiom or `sorryAx` coming from Stacks. The census, stratification and trust-extension scan would not: they rank only project-named axioms.
- `envcheck` trusts imported environments. The census binding hashes every dependency's source, which would add about 1 GB. A clean checkout fetches only Mathlib's cache, so Stacks would compile from source there.
- The quantumInfo precedent for a dependency is a public fork at an exact SHA with a stable branch per pin and an explicit approval. The openai/math precedent for a port is an SPDX Apache header, the line "not relicensed as CC0", a directory NOTICE and a hash-pinned source manifest, without running upstream build files.
- The integrator owns `PhysProof.lean`, the canonical stores and deployment.

---

## 3. What a Stacks tag is worth as a claim

Before PhysProof links to, cites or relies on any Stacks declaration, it needs to know how often the label matches the statement. I drew a deterministic sample: Frontier and Core theorem/lemma rows, ordered by `sha256("physproof-2026-11-07|" + tag + "|" + decl)`, first 24 distinct Frontier tags and first 8 Core tags (`faithfulness-sample.json`). Four adversarial reviewers each read 8 items: the Lean statement, every non-Mathlib definition it uses, and the Stacks Project's tag page. They were told to default to "undetermined", not "faithful" (`faithfulness-verdicts.json`).

| Verdict | Frontier (24) | Core (8) |
|---|---|---|
| Faithful to the tag or to the declared part | 9 | 6 |
| Partial, and the attribute comment says so accurately | 12 | 2 |
| Weaker than the label says | **3** | 0 |
| Definition risk, vacuous, mismatch, undetermined | 0 | 0 |

The three undisclosed weakenings are mild and of one kind: the restriction is stated in the docstring or module notes, but not in the `@[stacks]` string, which is what `#stacks_tags` and the website show.

- **0C65** (`Curves/Models/IntersectionPairing.lean:238`): the source allows `b ∈ ℤⁿ`; the Lean statement takes `b : ι → ℕ`.
- **05PR** (`Homology/Injectives/Sheaf/FreydMitchell.lean:99`): proved for one site (the epimorphism site), labelled with the source's general wording.
- **01DR** (`Homology/Injectives/Sheaf/InternalHomExact.lean:896`): the abelian-sheaf case carries a bare tag; the module-valued version is a separate declaration.

No sampled statement was wrong, degenerate or vacuous. With 3 of 24, the 95% Wilson interval for Frontier's label-overstatement rate is roughly 4% to 31%; for Core, 0 of 8 gives 0% to 32%. The sample is small, so read this as "a Frontier tag label is wrong about its own scope often enough that it must be read before it is repeated", not as a precise rate. Their own data adds 6 tags marked wrong and 24 partial or conditional.

**Consequence for PhysProof.** A PhysProof page or paper may link a Stacks tag, but may assert "PhysProof relies on Stacks result X" only for a declaration whose statement PhysProof has itself checked, and never on the strength of the tag string alone. The same discipline applies to PhysProof's own cross-references: the overlap study found that 3 of 19 plausible Wikidata tags on PhysProof declarations would mislead if applied by name (for example `tsirelson_bound`, whose statement is only `2√2 = √8 ∧ 2 < 2√2`; the real Tsirelson ceiling is `chsh_tsirelson_ceiling`).

---

## 4. What "integrate" should mean: five layers

Ordered by value for cost. Layers A to C need no Stacks code in PhysProof.

### Layer A. Cross-reference metadata (no import)

**A1. Tag PhysProof's own declarations with Mathlib's cross-reference attributes.** `Mathlib/Tactic/CrossRefAttribute.lean` in PhysProof's Mathlib supports seven databases and is already imported by basic Mathlib files such as `CategoryTheory/Category/Basic.lean`, so no new import is needed in most PhysProof files. Each attribute appends a link to the docstring and records the pair in an environment extension (`tagExt`) that tools can read.

The rule PhysProof should adopt is Stacks' own convention, made explicit with the four-value grammar its EGA/SGA attribute uses:

- no comment: the declaration proves the whole cited item;
- `"more general"`: it proves a more general statement;
- a clause such as `"(ii)"`: it proves those clauses;
- a restriction such as `"free-field case"`: it proves that special case.

A declaration that is only *related* to an item gets a "cf." in its docstring and no attribute. Under this rule the overlap study found no PhysProof declaration that should carry `@[stacks]`, and about 15 that could carry `@[wikidata]` or `@[dlmf]`. Examples: `chsh_inequality` (Q5011347), `chsh_tsirelson_ceiling` (Q56324150), `stonesEquivB` (Q4455030), `bernoulli_four_eq` (DLMF Table 24.2.T3), `bcs_eulerMascheroni_mem_interval` (DLMF 5.2.E3). Each ID was fetched from wikidata.org or dlmf.nist.gov. This is metadata, not a statement change (level 1). Effort: about one session for a reviewed list of 10 to 15.

**A2. Guard the tags.** A tag is a claim, so a tag should have a review record. Add a small detector: every cross-reference attribute on a `PhysProof.` declaration needs an entry in a reviewed-references file naming the reviewer, the date and the coverage comment. This is detector wiring under the s837 blanket authorization.

**A3. Show the references on the dashboard.** Copy the existing "Mathlib imports" detail section: an extractor in `push-dashboard.sh`, a KV key, a renderer and a `DETAIL_SECTIONS` entry (`physproof-constraints.md` §10). The producer should read `tagExt` from the built environment, so it shows exactly what Lean recorded, rather than grep attributes from source. Link to the canonical `https://stacks.math.columbia.edu/tag/XXXX` (or the Wikidata or DLMF page). The Axiom site's deep links (`/library?tag=XXXX`) are served as HTTP 404 with a single-page-app fallback today (their issue #3), so they are a secondary link at best. Do not depend on the CloudFront JSON for anything that has to stay correct: it is undocumented, unlicensed and lives at a snapshot path found only in the site's HTML. If PhysProof uses it, store the snapshot URL and sha256 in META and say so on the page. Effort: one to two sessions, deployed by the integrator after `validate-dashboard-js`, the smoke test and the glossary gates.

If PhysProof ever needs an interchange file for these links, the same organization publishes `mathlib-initiative/literature-links` (Apache-2.0, v1.0.2), a JSON format pairing a source passage with a Lean declaration under SKOS-style relations (`exactMatch`, `narrowMatch` and others). Only its README was read.

### Layer B. A detector regression set from another AI prover (no import, no vendoring)

This is the most valuable layer, because it serves PhysProof's central concern. PhysProof's detectors have only ever been tested on PhysProof. Stacks Frontier is a large body of kernel-clean, AI-written Lean whose authors labelled their own conditional, partial and untagged statements.

What the detector study measured (`detector-transfer.md`), running PhysProof's own text-level scripts with `--root` on Stacks files as data:

- conditional-form, unused-hypothesis, exfalso, axiom-discharge and vacuous all run unchanged on foreign source; the census-based detectors do not (they need a build and a hard-coded `PhysProof` root).
- **Recall on self-declared conditionals: 0 of 26.** conditional-form detects a proof shape (anonymous-constructor repackaging, one-line forwarding), not a statement that carries a deferral hypothesis, and these 26 are tactic proofs or multi-line forwarding. Five of them were also mis-split by the documented first-`:=` defect (`RIGOR-DETECTORS.md:601-609`), reproduced on the 05ID pair.
- **Two false-positive classes PhysProof's fixtures do not cover:** a class-typed explicit binder consumed by instance search (5 of 8 high-confidence unused-hypothesis false positives), and `∃ C (_ : A ⟶ C) …, True`, where the content is in the binders (all 3 vacuous hits).
- The string-lexing defect (`RIGOR-DETECTORS.md:635-640`) reproduced: a `--` inside an attribute string produced a phantom axiom named `of`.
- Rates per 1,000 theorems: conditional-form 0.47 on all of Frontier against 1.09 on PhysProof; high-confidence unused-hypothesis 1.84 on the Frontier sample against 0.70 on PhysProof.

The plan:

1. A manifest, `tests/external/stacks-5ed82d14.json`, of 40 to 60 entries: path, line, declaration, the file's sha256 at `5ed82d14`, the expected verdict per detector, the label and its evidence line. It holds no Stacks text, so no licence question arises. A fetch script pulls the pinned files from `raw.githubusercontent.com` into scratch, checks the hashes, and runs the detectors. Keep it separate from `tests/honesty-fraud-corpus/`: these files cannot typecheck under PhysProof's toolchain.
2. The fixes it locks in: treat class-typed explicit binders as instance-consumable; stop flagging `∃ …, True` when the binders carry the content; widen conditional-form's disclosure test beyond the literal strings "conditional form" and "CONDITIONAL"; lex strings.
3. A new report-form check for **stale disclosures**: a docstring that says "conditional on X", "not proved here" or "blocked on X" while X is proved or tagged elsewhere in the same tree. Stacks supplies 24 candidates. The same check applies to PhysProof's own docstrings, which is the class of drift the memory note "a docstring is a proposition" keeps finding.
4. For environment-level calibration, use the 256 Mathlib files that already carry `@[stacks]` and are already built locally. That needs no third-party build.

What not to do: run all of Frontier as a gate (no ground truth, mostly false positives); treat Core versus Frontier as an honesty label (it labels statement review, not proof form); build Stacks to run the axiom census on it (it would confirm Axiom's claim rather than test a detector). Effort: about one session. Level 1 for the fixture, the blanket level 2 for detector wiring.

### Layer C. Describe PhysProof in formalization.yaml

The schema (mathlib-initiative `formalization.yaml` v0.4, JSON Schema draft-07) requires `project{name, authors, license}`, `sources[]`, `automation.methods[]` and `review.status`, and has optional `status{sorry_count, sorry_in_definitions, axioms[], main_results[]}`, `fidelity.divergences`, `alignment` and others. It can carry PhysProof's open sorrys and declared axioms honestly. It has **no field for a permanent by-design sorry**. The honest representation is to count them in `sorry_count`, list each one by name under `fidelity.divergences`, and add a clearly named extension key (the schema allows extra keys, but no reader consumes them). I found no public index that collects these files.

Generate the file from the same stores that feed the dashboard header, at the same publish step, so it cannot drift (the s920 header-freshness directive). Never write its numbers by hand. Publishing it puts public counts in a new place, which is your decision. Effort: about half a session. The missing "permanent by design" field is also a real gap in the community schema; reporting it is external communication (level 4).

### Layer D. A gated path to real imports (not now)

There is no current need. These are the conditions under which I would reopen it, written so a later session can check them mechanically:

1. **A named PhysProof target** needs a specific Stacks declaration that Mathlib lacks, recorded in a proposal with the target and the declaration.
2. **StacksCore only.** A Frontier declaration qualifies only after a PhysProof faithfulness review of that statement and every definition it uses, recorded in META, and only if it does not sit on Frontier's parallel site types.
3. **Port before depend.** For up to about five files, port them under the openai/math precedent: SPDX `Apache-2.0`, "not relicensed as CC0", a directory NOTICE, a hash-pinned source manifest, a row in the root `NOTICE.md`. A Lake dependency on Stacks pulls the whole 1 GB repository into every clean checkout and every census binding, even if Lake compiles only the imported closure.
4. **If a dependency is chosen:** a public fork at an exact SHA on PhysProof's toolchain, a stable branch per pin (the quantumInfo precedent), and porting work budgeted at every toolchain hop. Stacks' single bump so far (v4.34.0-rc2 to v4.35.0) changed 6,856 files.
5. **A build receipt PhysProof made itself.** Compile the needed closure on PhysProof's toolchain in a sandbox you approve, `assert_pure_kernel` on every bridge theorem, bridges declared under `PhysProof.` so the linters and carrier gates see them, and the Stacks imports added to the layering and nuclear-import gates, which ignore external imports today.
6. **Counts stay PhysProof's.** Imported results are cited as Stacks results, never counted as PhysProof proofs.

### Layer E. Process ideas worth borrowing (no code)

- **The coverage grammar** (Layer A1) for PhysProof's paper citations and dashboard `ref:` metadata, so a reference with no qualifier means "this proves the whole cited claim".
- **Natural-language versus Lean dependency agreement.** Stacks' data records, for each tag, the dependencies the source text cites and the ones its Lean proof actually uses: 18,018 of 43,355 text dependencies also appear in Lean. A low agreement on a tag is a cheap pointer to either a different proof route or a mis-formalization. PhysProof has the ingredients for the same measurement on its companion papers (paper section dependencies against the Lean import graph the atlas already draws).
- **Blueprint before claim.** Stacks approves the exact statement, the Lean statement and the dependencies before anyone writes the proof. PhysProof's Statement Verification Protocol already asks for this after two failed sessions; asking it for every new sorry target is a cheap extension.
- A per-declaration review state (Stacks' `provenance`: draft, reviewed, mathlib) is the one idea I would *not* adopt without your ruling, because adding it to PhysProof's honest counts changes the taxonomy (level 3).

---

## 5. What I would refuse, and why

1. **A Lake dependency on Stacks now.** It closes nothing, the toolchains differ, the Mathlib pins conflict (Lake would compile Stacks against PhysProof's Mathlib, 357 commits newer than the one it was written for), there is no cache, and nothing public shows the library builds in full.
2. **Downgrading PhysProof to Lean v4.35.0 to match.** It is a level 3 pin change in the wrong direction, for no proof.
3. **Vendoring Frontier, or any bulk copy.** One gigabyte of unreviewed code would enter every PhysProof source scanner, the census binding and every clean build, under a different licence.
4. **Counting any Stacks result in PhysProof's done, genuine or proved numbers,** or presenting one as a PhysProof proof.
5. **Relying on a Frontier statement because of its tag string.** Section 3 shows the label can overstate its scope.
6. **Using Stacks to close the SheafOfSorries falsifiers** or any other permanent by-design sorry. Those sorrys are the published admission; Stacks' sheaf theory is beside the point.
7. **Relicensing.** Apache-2.0 files cannot be rededicated to CC0, and Stacks Project prose quoted in some docstrings is GFDL 1.2 material. Links redistribute nothing; quotations need a licence decision first.
8. **Contacting AxiomMath or the Stacks Project on PhysProof's behalf**, including issues and pull requests, without you. The blog reports that Johan de Jong asked on 2026-10-21 that AI-generated comments and pull requests not be sent to the Stacks Project; I read that only as quoted in Axiom's post.
9. **Building Stacks locally without your explicit approval.** The safety classifier was right to stop it: compiling runs that repository's meta code.

---

## 6. Phased plan

| Phase | What | Owner and gate | Effort | Main risk |
|---|---|---|---|---|
| 0 | This study and its evidence | done, this branch | — | Static only; no build receipt |
| 1 | Detector regression manifest, the four detector fixes, the stale-disclosure report (Layer B) | a worker branch; level 1 and the s837 blanket level 2 | 1 session | Stacks moves; the manifest pins `5ed82d14` and must not follow `main` |
| 2 | `UPSTREAM-STRATEGY.md` gets a row for AI-drafted peer libraries: reference freely, import only the reviewed tier, only on demand, after a statement review | a worker branch; level 1 doc edit | under 1 hour | none |
| 3 | Reviewed cross-reference attributes on 10 to 15 PhysProof declarations, plus "cf." lines in the three metatheory files, plus the tag-review detector (A1, A2) | a worker branch, then the integrator | 1 session | Name-only tagging; the review file is the guard |
| 4 | "External references" detail section on the dashboard (A3) | a worker for the code; the integrator deploys | 1–2 sessions | The atlas and KV size budgets; the producer must read the built environment |
| 5 | Generated `formalization.yaml` (Layer C) | your decision to publish; the integrator generates it | half a session | A public count in a new place; it must regenerate with the header |
| 6 | Real imports (Layer D) | dormant until its six conditions hold | a port is about 1 session per file; a dependency is multi-session plus upkeep at every toolchain hop | Toolchain lag, licence, statement faithfulness |

Phases 1 and 2 are independent of each other and of everything else. Phase 4 depends on 3, so it has something to show.

---

## 7. Evidence index

All in `META/claude-project/stacks-integration-independent-2026-11-07/`:

| File | Content |
|---|---|
| `stacks-web-surface.md` | Website, JSON endpoints and schemas, blog claims, formalization.yaml schema, GitHub process, licence facts |
| `stacks-repo-static.md` | Comment-aware audit of the clone: structure, tags, trust scan, custom tactics, conditional statements, parallel definitions, module system |
| `physproof-stacks-overlap.md` | Import census, overlap pairs, Wikidata/DLMF candidates |
| `physproof-constraints.md` | Every PhysProof rule that bears on an integration, with citations |
| `detector-transfer.md` | Detector inputs, runs on Stacks, hand classification, fixture design |
| `faithfulness-sample.json`, `faithfulness-verdicts.json` | The deterministic 32-item sample and the four reviewers' verdicts |
| `tag-inventory-summary.json` | My first, prose-inclusive tag count (superseded by `stacks-repo-static.md` §(b)) |
| `tools/` | Every helper script used, copied out of the RAM scratch directory. `tools/probe-not-run.py` is the compile driver the classifier refused; it was never run |

The site JSON and the clone were not committed: the JSON carries no licence, and the clone is 1.1 GB. The clone is at `~/projects/PhysProof-scratch/claude-stacks-independent-2026-11-07/Stacks`.

**Two incidents to report.**

- One of my study agents ran `git log` inside PhysProof's Mathlib checkout, which is a treeless partial clone. That fetched one 368 KB pack (`pack-f8b147fc…`) and left a 90 KB orphan `tmp_pack_qrxpHH` in `/home/mischa/projects/PhysProof/.lake/packages/mathlib/.git/objects/pack/`. They are harmless; nothing was deleted, and `git gc` would remove the orphan. Cleanup is yours or the integrator's to approve.
- Not from this thread: there is a file `Mathlib/FredenhagenNet.lean` (9,032 bytes, 2026-11-06 20:05) inside that same Mathlib checkout. It imports `FredenhagenFreeNet`, `FredenhagenBounded` and `FredenhagenControls`, so it looks like another thread's Haag–Kastler probe written into the dependency's tree. I did not touch it.

---

## 8. Comparison with the three earlier answers

*(Written after sections 0 to 7 and 9; see below.)*

---

## 9. Menu

1. **Adopt the framing**: Stacks as reference and calibration, no dependency now, with the Layer D conditions recorded.
2. **Phase 1**: the detector regression manifest and the four detector fixes, and the stale-disclosure report.
3. **Phase 2**: the `UPSTREAM-STRATEGY.md` row for AI-drafted peer libraries.
4. **Phase 3**: reviewed `@[wikidata]` / `@[dlmf]` tags on 10 to 15 PhysProof declarations, "cf." lines in the metatheory files, and the tag-review guard.
5. **Phase 4**: the dashboard "External references" section.
6. **Phase 5**: generate and publish a `formalization.yaml` for PhysProof (your decision to publish).
7. **A sandboxed build of StacksCore on PhysProof's toolchain**, which needs your explicit approval to run third-party meta code locally. It would measure port breakage and keep Layer D warm. I would not do it now.
8. **Reports to AxiomMath** (the three label overstatements, the README toolchain drift, the stale 05ID disclosures) and to mathlib-initiative (no permanent-sorry field). These are external and yours. I would hold them.
9. **Housekeeping** of the two incidents in section 7.

**Recommendation: 1, 2 and 3 now; 4 next, then 5; 6 when you want a public machine-readable record; hold 7 and 8; 9 whenever convenient.** Items 2 and 3 are independent worker tasks that can run in parallel. Item 2 is the one with real payoff: it is the first time PhysProof's honesty detectors meet another AI prover's code, and it has already found two false-positive classes and a 0 of 26 recall gap that PhysProof's own fixtures could not show.
