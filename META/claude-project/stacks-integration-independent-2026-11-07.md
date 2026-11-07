# How PhysProof should integrate Axiom Math's Stacks: an independent plan

*2026-11-07. Claude Code worker (Opus 5.5), Claude project thread "And also run the prompt yourself, how to integrate axiom stacks". Branch `claude/funny-kare-2b278c`, base `ef1273f89` (= `origin/main` when fetched), registry task `claude-stacks-integration-independent-2026-11-07`. No session number was assigned and none is claimed.*

**Independence.** The first draft of sections 0 to 7 and 9 was committed as `83c00cfab` before I opened any of the three earlier answers (the Claude thread's review, Gemini's modelling branch, Codex's review). Section 8 compares them and was written afterwards. Four adversarial reviewers then attacked the draft. Section 10 says what they changed, and `adversarial-review.md` in the evidence directory gives my disposition of each of their 38 findings. My subagents were told not to open the earlier answers, the seat mailbox, or any branch other than this worktree's HEAD; none reported doing so.

**What was and was not checked.**
- **Sources.** Everything about Stacks comes from its own sources:
  - a fresh clone of `github.com/AxiomMath/Stacks` at `5ed82d14634e8d9576bb844c7bd4e3da66d450e7`, the tip on 2026-11-06;
  - its website and the JSON behind it, and its blog post;
  - the formalization.yaml schema;
  - the Stacks Project's own tag pages.

  Everything about PhysProof comes from this worktree at `ef1273f89` and PhysProof's Mathlib checkout `9d581dff`.
- **Nothing was compiled.** I tried to compile StacksCore module by module against PhysProof's toolchain. The session's safety classifier refused, because compiling a Lean file runs that repository's meta code. So every statement below about building, porting or axioms rests on static reading. "Stacks uses only the three standard axioms" is Axiom's claim, not a PhysProof receipt.
- **Evidence.** The evidence directory is `META/claude-project/stacks-integration-independent-2026-11-07/`; section 7 indexes it.

---

## 0. The answer

PhysProof should treat Stacks as **a reference and an external measurement, not as a dependency**. Concretely, in order of value:

1. **Use it as a third corpus for the question PhysProof's papers already ask.** `Validation/VericodingTest.lean`, the empirical anchor for *The Extractable Fraction, Compiled*, rests on the line "a kernel checks a proof against a specification and never the specification against intent". It sets two corpora side by side. Stacks is a 16-million-line, kernel-accepted library (by Axiom's account) with a reviewed tier and an unreviewed tier. A small adversarial sample here (section 3) already found that 5 of 24 tag labels in the unreviewed tier claim more than their declaration proves, and that one honestly labelled theorem is near-circular. Double-reviewed and stratified, that sample becomes a Measurement PhysProof can record without importing any Stacks code.
2. **Keep a small pinned regression set for the honesty detectors, report-only.** Stacks' unreviewed tier labels its own conditional, partial and untagged statements. It is one more external corpus, beside the 93 openai/math ports and the TheoPhysEval modules, and it reproduces several documented detector defects on foreign code. Changes to detector *logic* move public counts. They stay with the owner decisions already listed in `docs/RIGOR-DETECTORS.md` "Proposals", not with this plan.
3. **Describe PhysProof in the same community format.** Stacks publishes a `formalization.yaml` (mathlib-initiative schema v0.4). PhysProof could generate one from its live stores, with its scope labels intact. Whether to publish it is your decision.
4. **Keep a gated path to real imports, and do not take it now.**
   - **No need today.** No PhysProof proof needs Stacks: it would close none of the 8 open sorrys and retire none of the 101 project axioms.
   - **No fit today.** The toolchains differ (Lean v4.35.0 against v4.36.0-rc2), there is no olean cache, and 97% of the tagged content is the unreviewed AI-written tier.
   - **Write down the trigger conditions now,** so the decision is quick when a real need appears.

Cross-referencing PhysProof declarations to Wikidata, DLMF or the Stacks Project is worth doing, but it is not Stacks integration: PhysProof's Mathlib already has the attributes. I list it as a separate small proposal (section 4, Layer A).

**Three incidental findings need attention whatever you decide about Stacks** (section 7):
- **A stray probe file inside the main checkout's Mathlib package.** It makes that dependency dirty, which fails the kernel-receipt check.
- **A done-counted theorem with a phantom axiom.** `classical_counts_with_background_floor` is counted as axiom-discharged because of a string literal.
- **Fetch debris from one of my agents,** also in the Mathlib package.

What I would refuse is in section 5, the phased plan in section 6, and the menu for you in section 9.

---

## 1. What Stacks is, as of 2026-11-07

| Fact | Value | Evidence |
|---|---|---|
| Repository | `AxiomMath/Stacks`, created 2026-11-04, three commits on `main` | `git log` in the clone |
| Licence | Apache-2.0 for the code, with no NOTICE file. The Stacks Project text it formalizes is GFDL 1.2, and some docstrings quote it verbatim | `LICENSE`; README licence section; `stacks-web-surface.md` §(e) |
| Toolchain | `leanprover/lean4:v4.35.0`, Mathlib tag `v4.35.0` = `56a00585…` | `lean-toolchain`, `lake-manifest.json` |
| PhysProof's toolchain | v4.36.0-rc2 with Mathlib `9d581dff`, 357 commits ahead of `56a00585` and 0 behind | `github-compare-mathlib.json` |
| Drift inside Stacks | README says v4.34.0-rc2. The only git tag, `v4.34.0-rc2`, points at the v4.35.0 commit | README line 7; `stacks-web-surface.md` §(d) |
| Size | StacksCore: 445 files, 37,374 lines. StacksFrontier: 62,527 files, about 18.0 million lines (about 1.0 GB) | `stacks-repo-static.md` §(a) |
| Tiers | StacksCore is human-reviewed to Mathlib standards. StacksFrontier is AI-written and not reviewed; it "builds and is axiom-clean" by Axiom's account | `formalization.yaml` `review:` block; CONTRIBUTING |
| Tags | 16,443 distinct Stacks tags in code, by a comment-aware count: 507 in Core, 15,960 in Frontier, 24 in both. 42,372 attribute rows. 75% of Frontier rows carry a partial-coverage comment such as `"part (2)"` | `stacks-repo-static.md` §(b) |
| Their completion data | Site snapshot of commit `f8e70c5dd`: 16,249 formalizable tags, of which 16,219 are complete. The other 30 are 15 partial, 9 conditional and 6 marked wrong (03SS, 0780, 0DIR, 0F2W, 0FBC, 0G8C) | `api/summary.json`, sha256 `8393b341…`; `stacks-web-surface.md` §(a) |
| Trust scan (text, with comments and strings masked) | 0 occurrences in code of `sorry`, `admit`, `native_decide`, declared `axiom`, `implemented_by`, `extern`, `unsafe`, kernel-skip options or raw `addDecl`. 3 `decide +kernel` and 12 `maxHeartbeats 0`. Some custom tactics build terms without elaborator defeq checks; the kernel still checks the results | `stacks-repo-static.md` §(c) |
| Build evidence | No public build log, CI, release or olean cache (a cache is "planned"). The site's index was generated from `.ilean` files of commit `7b3c157e`, which is not in the public repository. The snapshot commit `f8e70c5dd` had a declaration the kernel rejected; it was fixed in `012108f6` ("Fix Germ.lean and DenseOpen.lean so that lake build succeeds") | `stacks-web-surface.md` §(d); `summary.json` `ilean_commit`; `git log -1 012108f6` |
| Machine-readable data | Undocumented, unlicensed static JSON on CloudFront behind the site, labelled with commit `f8e70c5dd`. It gives tag → declarations → module, pinned GitHub line links, dependency graphs, and a per-declaration `provenance` (draft, reviewed or mathlib) | `stacks-web-surface.md` §(a) |
| Links back | The Stacks Project site (stacks.math.columbia.edu) links to no Lean, Mathlib or Axiom declaration on the 17 tag pages fetched | `stacks-web-surface.md` §(f) |
| Module system | Every Stacks file is a Lean `module`; no PhysProof file is (0 of 1,201). A non-module PhysProof file importing any Stacks module loads that module's whole private closure, with every definition body and notation in it, because public, private and `@[expose]` markers are ignored for a non-module importer | `stacks-repo-static.md` §(f) and its correction note |

Four findings about Stacks matter most for PhysProof's honesty rules.

**Frontier is honest in prose and inconsistent in labels.** Its culture is close to PhysProof's:
- It keeps conditional statements conditional and leaves them untagged. 2,177 files say explicitly that a declaration is not tagged.
- It names the general versions `…_unconditional` (416 names).

But labels and prose do not always agree:
- 346 tagged rows (250 tags) carry comments describing the result as conditional, or as granted extra hypotheses. So the tag inventory includes conditional results.
- Disclosures go stale. In both cases checked, a docstring said "Tag X is not proved here" while another file tagged X (`detector-transfer.md` §(c).5).

**Frontier works on its own size-bounded sites.**
- **Definitions.** On a hashed sample of 61 new definitions, 4 (6.6%) clearly re-define something Mathlib has.
- **Sites.** Frontier states results on size-bounded "big" sites (`BigEtaleSite`, `BigFppfSite`). It builds them from Mathlib's own `Scheme.etalePrecoverage` and `Scheme.fppfPrecoverage`, pulled back along `schemeBelowInclusion` (`Topologies/Etale.lean:74`, `Topologies/Fppf.lean:24, 98`). These names are mentioned in 17,222 files; `Scheme.Etale` or `smallEtaleTopology` are mentioned in 1,949.
- **Consequence.** A Frontier result on those sites reaches Mathlib's sites only through a bridge from schemes below a cardinal κ to all schemes (`stacks-repo-static.md` §(e)).

**Some "complete" tags are not complete.** One sampled tag the site lists as formalized, 00M4, has declarations for only two of its four clauses. A second sampled tag, 0E2M, is labelled honestly, but its theorem is near-circular and proves none of the tag's assertion. The Claude thread's review found a tagged theorem, 0F5X, that it reports holds only because no nonzero category satisfies its hypotheses (section 8).

**A tag label is a claim with a measurable error rate.** Section 3 measures it.

---

## 2. What PhysProof would use it for

### 2.1 Mathematical overlap is almost nil

The overlap census (`physproof-stacks-overlap.md`) counted the PhysProof files whose header directly imports a Stacks-domain part of Mathlib: algebraic geometry, sites and sheaves, homological algebra, algebraic topology, ring theory, field theory or representation theory. The answer is **12 of 1,201 files (1.0%)**.
- 50 more files import all of Mathlib, so they get these areas only transitively.
- No PhysProof file mentions `AlgebraicGeometry`, `Presheaf`, `HomologicalComplex`, `GrothendieckTopology`, `PrimeSpectrum` or `TopCat`.
- No Stacks file mentions quantum, physics, Hamiltonian or Yang–Mills. "Gauge" occurs once, for a gauge action in deformation theory.
- Stacks has no `SimplyConnectedSpace`, `LieGroup` or unitary-group material, so it cannot help `su_n_simply_connected_axiom`.

| Question | Answer |
|---|---|
| Open sorrys Stacks would close | 0 of 8 |
| Permanent by-design sorrys in a Stacks-adjacent area | 2, the SheafOfSorries falsifiers, which must never be discharged |
| Axioms Stacks would retire | 0 of 101 (`.axiom-stratification.json`, generated 2026-11-07T01:10Z; a comment-aware count also gives 101; the ledger's dated s787 figure is 163) |
| PhysProof declarations whose statement is a Stacks tag | 0 found |
| Files that would get a shorter proof | 0 of 1,201 |
| Files where Stacks is useful as a reference | About 6: CechSetCohomology, SheafOfSorries and LiveImportHollow, plus three bundle-cocycle files that could cite the abelian torsor classification (02FQ, 03AJ) as the analogue |
| Duplication worth removing | About 4 places, all against **Mathlib**, not Stacks: `TopCat.sheafToTop`, `Alexandrov.principalOpen`, nonabelian `OneCocycle` and `FiberBundleCore`. Whether they can be swapped in is unverified |

PhysProof's load-bearing gaps are Killing–Cartan, SU(n) connectivity, spectral theory, Gaussian measures and smooth principal bundles. None of them is a Stacks topic, and none of the 15 Yang–Mills charter layers is algebraic geometry (`physproof-constraints.md` §7).

### 2.2 PhysProof's rules that any integration must respect

The full list with citations is in `physproof-constraints.md`. These are the ones that decide this plan:

- **Autonomy levels.**
  - A new Lean dependency is level 2 (`AUTONOMY.md:74`). The only dependency precedent, quantumInfo, predates the contract: it entered the lakefile in session 120. Mischa's s920 approval covered a public fork of it "at the existing exact revision". So a new dependency needs a fresh proposal and your decision.
  - Any Lean or Mathlib pin change is level 3 (`:83`).
  - Licence questions and contact with other projects are level 4 (`:100, 103`).
  - The s837 blanket level-2 authorization covers tooling and detector wiring. It does not cover packages, statements, public counts or the honest-count taxonomy (`DIRECTIVES.md:172-181`).
- **Counts stay PhysProof's.** `.sorry-db`, the proof-kind classifier, the linters and the witness census read only `PhysProof/` source or `PhysProof`-rooted names. Imported Stacks theorems would never enter the done or genuine counts.
- **Who would see a Stacks axiom.**
  - `assert_pure_kernel` and the compiled closure census (`axiom-closure-census.py`) would both flag a PhysProof declaration that inherits a Stacks axiom, `sorryAx` or `ofReduceBool`.
  - The in-Lean `#axiom_carrier_census` ranking, the stratification and the trust-extension scan would not, because they rank or scan only project-named axioms or `PhysProof/` source.
  - On this toolchain, `collectAxioms` reads each imported module's axiom summary from its `.olean`; it does not re-walk the imported bodies (`Lean/Util/CollectAxioms.lean:114-118`). `envcheck` trusts imported environments. So both checks are only as good as the Stacks `.olean` files they read.
- **Size.**
  - The census binding hashes every dependency's `.lean` source, which would add about 1 GB.
  - A clean checkout fetches only Mathlib's cache, so Stacks would compile from source there.
  - Lake builds only the imported closure, but it checks out the whole repository.
- **Source scanners and vendored text.** If Stacks files were vendored into `PhysProof/`, every source scanner would read them. The count-producing scanners strip comments. The documented exposures are string literals in `detect-axiom-discharge.py` (a `--` inside a string) and docstring prose read as declarations by conditional-form and exfalso (`RIGOR-DETECTORS.md:635-643`).
- **Import gates.** The layering gate and the nuclear-import ratchet ignore external imports, and bridge code outside the `PhysProof.` namespace escapes the linters.
- **Port precedent.** The openai/math precedent for a port has these parts:
  - an SPDX `Apache-2.0` header and the line "not relicensed as CC0";
  - a directory NOTICE and a hash-pinned source manifest;
  - `assert_pure_kernel` on the headline results and no `native_decide`;
  - no upstream build files run.

  The mixed CC0/Apache licence scheme is still recorded as your call (`META/openai-math-review-2026-10-06/HANDOFF-ASTRA.md:198-200`).
- **Integrator ownership.** The integrator owns `PhysProof.lean`, the canonical stores and deployment.

---

## 3. What a Stacks tag label is worth as a claim

**The sample.** Before PhysProof links to, cites or relies on any Stacks declaration, it needs to know how often the label matches the statement. I drew a deterministic sample from the tagged theorem and lemma rows of my first, prose-inclusive tag parse (`tools/tags.py`; every sampled line was confirmed to be a real attribute line):
- **Ordering:** `sha256("physproof-2026-11-07|" + tag + "|" + decl)`.
- **Draw:** the first 24 distinct Frontier tags and the first 8 Core tags (`tools/sample.py`, `faithfulness-sample.json`).
- **Review:** four adversarial reviewers each read 8 items. For each item they read the Lean statement, the non-Mathlib definitions it uses as far as they could trace them (some deep layers were not opened), and the Stacks Project's tag page. They were told to answer "undetermined" rather than "faithful" when unsure (`prompts/study-workflow.js`).
- **Reconciliation:** after the adversarial review I applied one rule to all 32 items. A row is "weaker than its label" when its `@[stacks]` string, or the absence of one, claims more of the tag than the declaration proves, whatever the docstring says. That is Stacks' own rule ("If it covers only part of the tag, say which part in the attribute's comment", CONTRIBUTING). The first-pass reviewers had applied it unevenly (`faithfulness-reconciled.json`).

| Verdict | Frontier (24) | Core (8) |
|---|---|---|
| Faithful to the tag, or to the part the label declares | 9 | 6 |
| Partial, and the label says so accurately | 10 | 2 |
| Weaker than the label says | **5** | 0 |
| Definition risk, vacuous, mismatch, undetermined | 0 | 0 |

**The five overstatements are all label-level.** In each, the restriction appears in the docstring or module notes but not in the attribute string. The attribute string is what `#stacks_tags`, the website and any PhysProof cross-reference would carry.
- **0C65** (`Curves/Models/IntersectionPairing.lean:238`): the source allows `b ∈ ℤⁿ`, but the statement takes `b : ι → ℕ`.
- **05PR** (`Homology/Injectives/Sheaf/FreydMitchell.lean:99`): proved for one site, the epimorphism site, but labelled with the source's general wording.
- **01DR** (`Homology/Injectives/Sheaf/InternalHomExact.lean:896`): a bare tag on the abelian-sheaf case. The module-valued version is a separate declaration.
- **00M4** (`LinearAlgebra/TensorProduct/Swap.lean:482`): a bare tag on the characteristic-2 clause only. The Tor clause and the sign clause are covered by no declaration, although the site lists the tag as formalized.
- **057U** (`Flatness/Devissage/FlatnessTransfer.lean:285`): the label says "equivalence of (a), (b) and (c)", but this declaration proves (b)⇔(c). A sibling with the same label proves (a)⇔(b).

**Content is a separate question from labels.** No sampled statement was false. Three, though, carry almost no mathematics:
- **0E2M** (`Duality/RightAdjointLemmas/ExactSupportFlatBaseChange.lean:240`): the label "only the reduction to invertibility after Ri'_*" is honest and narrow. But the theorem is near-circular: its hypothesis `hpush` is equivalent to the conclusion, and its own docstring says the tag's assertion "is **not** proved here".
- **08QN**: a bookkeeping fragment, true by construction.
- **0C65**: proved by `rfl` against a definition (the source's first equality is a definition too).

**How much this sample can say.**
- **Interval.** With 5 of 24, the 95% Wilson interval for Frontier's label-overstatement rate is about 9% to 40%. For Core, 0 of 8 gives 0% to 32%.
- **Scope.** The rate applies to tagged theorem and lemma rows only. Excluded: 33% of Frontier rows (tagged defs, abbrevs, structures and instances), 73% of Core rows, and every `add_to_stacks` registration that labels a *Mathlib* declaration as a Stacks tag. Those registrations are the labels PhysProof meets most: its tree uses 24 registered Mathlib names in 123 files.
- **Reviewing.** Each item had one reviewer, from the same model family as me, with no agreement check. 18 of the 32 verdicts are medium or low confidence (Frontier 15 medium and 1 low, Core 2 medium). The reviewers read the live Columbia pages, not the pinned Stacks commit `a5811b23`.

Read the result as "a Frontier label is wrong about its own scope often enough that it must be read before it is repeated", not as a precise rate. Their own data adds 6 tags marked wrong and 24 marked partial or conditional.

**What follows for PhysProof.** A PhysProof page or paper may link a Stacks tag. It may assert "PhysProof relies on Stacks result X" only for a declaration whose statement PhysProof has itself checked, and never on the strength of the label. The same discipline applies to PhysProof's own cross-references. Of 19 sampled Wikidata and DLMF candidates on PhysProof declarations, one name-alike would clearly mislead: `tsirelson_bound`, whose statement is only `2√2 = √8 ∧ 2 < 2√2`. The real Tsirelson ceiling is `chsh_tsirelson_ceiling`. A second candidate (no-cloning) fits only as "cf.", and a third (Clebsch–Gordan) is unverified.

---

## 4. What "integrate" should mean: six layers

Ordered by value for cost. None of them needs Stacks code in PhysProof except Layer D, which is dormant.

### Layer F (first in value). An external measurement for the companion papers

This is the strongest hook PhysProof has, and my first draft missed it; the strategy reviewer found it.

**What the papers already measure.** `Validation/VericodingTest.lean`, the empirical anchor for *The Extractable Fraction, Compiled*, measures the "extractable fraction". That is the share of kernel-accepted closures whose specification says what was meant. It measures this on PhysProof itself, and it sets beside it the vericoding paper's audit, which found 9% weak specifications and 15% poor translations. Its own wording: "Two independent corpora put spec-level failure above one in seven."

**Which register rows need it.**
- TaoMath2 row 24, "verification certifies the statement, not intent", is `empiricallyAnchored` on that file.
- TaoMath2 row 17, "large formal libraries", and TaoICM rows 12 and 13 are `selfApplied` on PhysProof alone.

**What Stacks adds.** A third corpus, at a scale and of a kind PhysProof cannot produce itself:
- 37,374 reviewed Core lines against about 18 million unreviewed Frontier lines;
- its own completion labels;
- a measurable label-error rate.

**The plan.**
1. Strengthen the sample before recording anything:
   - a second, independent reviewer on every item, with agreement reported;
   - strata for tagged definitions and for `add_to_stacks` registrations on Mathlib names PhysProof uses;
   - the tag pages read at the pinned Stacks commit `a5811b23`;
   - medium- and low-confidence verdicts reported separately.
2. Define the quantity in VericodingTest's terms. Label overstatement is not the same thing as spec failure; 0E2M is the closer analogue. Then record it as a Measurement with its denominator, interval, pinned commit and stated scope.
3. Offer it as a candidate anchor for those register rows. Changing any paper or register verdict stays your decision.

**Level and effort.** A Measurement in an existing Validation file is level 1. The work is about two sessions, mostly the second review pass.

### Layer B. A pinned regression set for the honesty detectors (report-only)

**What it is and is not.** It is an external regression set, not a new finding about the detectors. PhysProof's detectors already scan other AI provers' code: 93 files adapted from openai/math, and the GPT-6 and Gemini TheoPhysEval modules. The 2026-10-26 mutant study already measured conditional-form catching 4 of 37 planted shapes, because its constructor test requires the proof to start with `⟨` (`RIGOR-DETECTORS.md:591, 620`). What Stacks adds is a set of *self-labelled* conditional, partial and untagged statements in another prover's idiom.

**What running PhysProof's text detectors on Stacks showed** (`detector-transfer.md`):
- **Self-declared conditionals: 0 of 26 flagged.** Most of these are honest reductions, proved under an extra hypothesis that is not the conclusion. PhysProof's taxonomy does not count those as "specified", so they are not misses. The 05ID pair is different: its deferral hypothesis is "strictly stronger than the conclusion" in the file's own words. Its proof is `obtain ⟨…⟩ := hdev hflat; refine ⟨V, U, h, hVel, hUel, hover, hpt, hUaff, hVaff, ?_⟩`, so 9 of the 10 slots are projections of the hypothesis (`ProjectiveSections05ID.lean:236-237`). That is PhysProof's repackaging pattern in tactic form, missed for the documented reason. The documented first-`:=` defect also mis-split 5 of the 26: a `letI … :=` inside the statement ends the parse early. Stacks itself handles 05ID honestly, with the conditional file untagged and an unconditional sibling carrying the tag.
- **Two false-positive classes, neither seen on PhysProof:**
  - a class-typed explicit binder consumed by instance search: 5 of 8 high-confidence unused-hypothesis false positives on Stacks, and 0 of PhysProof's 18 high-confidence findings;
  - `∃ C (_ : A ⟶ C) …, True`: all 3 vacuous hits on Stacks, and `vacuous` finds 0 on PhysProof.

  PhysProof's own high-confidence false-positive class is equalities consumed by `subst` (4 of its 18). The implicit-tactic list has `subst_vars` but not `subst` (`detect-unused-hypothesis.py:285`).
- **A phantom axiom named `of`** from a `--` inside an attribute string: the documented string-lexing defect. The same defect is live in PhysProof (section 7).

**The plan.**
1. **Level 1, now.** A manifest `tests/external/stacks-5ed82d14.json` of 40 to 60 entries. Each entry gives path, line, declaration, the file's sha256 at `5ed82d14`, the expected verdict per detector, the label and its evidence line.
   - Licence: it holds no Stacks text.
   - Running it: an opt-in target, outside `make test`, `honesty-self-test`, INTEGRITY_CHECKS and `verify-checkout`. It fetches the pinned files into scratch and checks their hashes. On a fetch or hash failure it exits with an explicit "not run", never a pass.
   - Archiving: the files can be stored as a tarball in META only after a licence ruling, because that would redistribute Apache-2.0 text.
   - Why separate: these files import Stacks modules that are absent from PhysProof's build, so they cannot be compiled as fixtures. Whether they would compile on v4.36.0-rc2 at all is untested.
2. **Not this plan's to decide.** Changes to detector logic are owner decisions: lexing strings, accepting more disclosure phrasings, exempting `∃ …, True`, and treating class-typed binders as instance-consumed. They change the inputs of the honest-count classifier and of gated integrity checks. `RIGOR-DETECTORS.md:698-745` already lists prototypes for the first two, with measured deltas, under "Proposals (not implemented; owner decisions)". The Stacks set is a regression check for them. Two cautions:
   - The disclosure test should be tightened to reject negations, not widened.
   - The `∃ …, True` exemption buys nothing on PhysProof and would open a false-negative path in a detector that feeds the vacuous bucket.
3. **A stale-disclosure report**, report-only: "conditional on Tag X" while X is attributed elsewhere. It is cheap on Stacks because X is a greppable tag. Its precision on PhysProof, where deferred items are named in prose, must be measured before anyone claims it transfers.

**Effort.** The manifest is about one session. A new detector starts report-only, is mutation-proved before its first number is recorded, and joins INTEGRITY_CHECKS only after three clean runs (`Makefile:453-457`).

### Layer C. Describe PhysProof in formalization.yaml

**What the schema asks for.** The mathlib-initiative `formalization.yaml` v0.4 schema (JSON Schema draft-07) requires:
- `project{name, authors, license}`;
- `sources[]`;
- `automation.methods[]`;
- `review.status`.

Optional fields include `status{sorry_count, sorry_in_definitions, axioms[], main_results[]}`, `fidelity.divergences` and `alignment`.

**Mapping PhysProof onto it honestly.**
- **Permanent sorrys.** The schema has no field for a permanent by-design sorry. Count them in `sorry_count`, list each one by name under `fidelity.divergences`, and add a clearly named extension key.
- **`review.status`.** Openai/math's own file says `unchecked`; for PhysProof, `agent-reviewed` or `unchecked` is the honest choice.
- **`automation.methods`.** List all three seats and the loop.
- **Scope labels.** Carry the header stores' qualifiers verbatim: `evidence_status: partially-unverified`, `counts_complete: false`, `confirmed_headline_done: null` and the `headline_done_scope` text.
- **Generation.** Generate the file at the same publish step as the dashboard header, from the same stores, so it cannot drift (the s920 header-freshness directive). Never write its numbers by hand.

I found no public index that collects these files.

**Level and effort.** Publishing it puts public counts in a new place, so it is your decision. Effort is about half a session.

### Layer D. A gated path to real imports (dormant)

There is no current need. These are the conditions under which I would reopen it, written so a later session can check them mechanically:

1. **A named PhysProof target** needs a specific Stacks declaration that Mathlib lacks. Record the target and the declaration in a proposal. A new dependency is a fresh level-2 proposal plus your decision on a public fork; the s920 approval does not cover it.
2. **StacksCore only.** A Frontier declaration qualifies only if both of these hold:
   - PhysProof has reviewed the faithfulness of that statement and of every definition it uses, and recorded the review in META;
   - it does not depend on Frontier's size-bounded sites, or a bridge to Mathlib's sites is part of the work.
3. **Port before depend,** for up to about five files, under the openai/math precedent:
   - SPDX `Apache-2.0`, "not relicensed as CC0";
   - a directory NOTICE and a hash-pinned source manifest;
   - `assert_pure_kernel` on the ported headline results.

   Two additions:
   - Any port reopens the licence decision, which is yours (level 4).
   - Adding a row to the root `NOTICE.md` would be a new requirement. It would also fix an existing gap, since the openai/math ports have no row.

   A Lake dependency on Stacks pulls the whole 1 GB repository into every clean checkout and every census binding, even though Lake compiles only the imported closure. A non-module importer also loads that closure's whole private contents.
4. **If a dependency is chosen,** use a public fork at an exact SHA on PhysProof's toolchain, with a stable branch per pin. Budget porting work at every toolchain hop: Stacks' single bump so far changed 6,856 files. AxiomMath/Weil, Stacks' first consumer, pins Stacks, Mathlib and Lean exactly.
5. **PhysProof's own build and replay.**
   - Build the Stacks oleans with PhysProof's toolchain from the pinned source, in a sandbox you approve. Never fetch them from a third-party cache.
   - Replay the Stacks import closure with leanchecker or envcheck before any bridge theorem counts as pure.
   - Put `assert_pure_kernel` on every bridge theorem, and declare bridges under `PhysProof.`.
   - Add the Stacks imports to the layering and nuclear-import gates.
6. **Counts stay PhysProof's.** Imported results are cited as Stacks results, never counted as PhysProof proofs.

### Layer A (a separate small proposal). Cross-references, which are not Stacks integration

PhysProof's Mathlib already has `Mathlib/Tactic/CrossRefAttribute.lean`. It supports seven databases (`stacks`, `wikidata`, `dlmf`, `oeis`, `lmfdb`, `kerodon`, `pibase`), and 1,186 of PhysProof's 1,201 files already have it in their import closure. Each attribute appends a link to the docstring and records the pair in `tagExt`.

The Stacks-specific yield is zero: no PhysProof declaration is a Stacks statement. What carries over is a convention, a four-value coverage grammar like Stacks' EGA/SGA one:
- no comment: the declaration proves the whole cited item;
- `"more general"`: it proves a more general statement;
- a clause such as `"(ii)"`: it proves those clauses;
- a restriction such as `"free-field case"`: it proves that special case.

Add one more value, `"definition"`, for Wikidata concept items placed on a definition. A declaration that is only *related* to an item gets a "cf." in its docstring and no attribute.

About 10 PhysProof declarations qualify today (for example `chsh_inequality` Q5011347, `chsh_tsirelson_ceiling` Q56324150, `stonesEquivB` Q4455030, `bernoulli_four_eq` DLMF Table 24.2.T3). Three practical points:
- **Placement.** Attributes must be written in the file that declares the target, because `addDocStringCore` rejects imported declarations.
- **A guard.** Key it on module provenance, not on the name root: 13 PhysProof files have no `PhysProof` namespace, `BellTheorem.lean` among them. Ship it report-form with a planted mutant, and require a reviewer distinct from the tagger.
- **Display.** Glossary `source_references`, which already accept any https URL, are cheaper than a new dashboard producer. Link only the canonical `stacks.math.columbia.edu`, Wikidata or DLMF pages. Publish nothing derived from Axiom's CloudFront JSON without a licence ruling and a NOTICE row.

Effort: about one session, at level 1 for the attributes.

### Layer E. Process ideas worth borrowing (no code)

- **The coverage grammar above**, for PhysProof's paper citations and dashboard `ref:` metadata.
- **Agreement between the text's dependencies and the proof's.** Stacks' data records, for each tag, the dependencies the source text cites and those its Lean proof uses. 18,018 of its 43,355 text dependencies also appear in Lean. PhysProof's `edge-provenance-diff.py` already measures the same overlap between its hand-written edges and its module imports. The Claude thread's review proposes extending it to declaration edges, and I agree.
- **Blueprint before claim.** Stacks approves the exact statement, the Lean statement and the dependencies before anyone proves anything. PhysProof's Statement Verification Protocol and `make statement-audit` already go most of the way.
- **Not without your ruling:** a per-declaration review state, as in Stacks' draft/reviewed/mathlib `provenance`. Adding it to PhysProof's honest counts changes the taxonomy (level 3).

---

## 5. What I would refuse, and why

1. **A Lake dependency on Stacks now.** It closes nothing. The toolchains differ. Lake would silently compile Stacks against PhysProof's Mathlib, 357 commits newer than the one it was written for, because the root's manifest wins. There is no cache, and there is no public build receipt.
2. **Downgrading PhysProof to Lean v4.35.0 to match.** It is a level-3 pin change in the wrong direction, for no proof.
3. **Vendoring Frontier, or any bulk copy.** A gigabyte of unreviewed code under a different licence would enter every PhysProof source scanner, the census binding and every clean build.
4. **Counting any Stacks result in PhysProof's done, genuine or proved numbers,** or presenting one as a PhysProof proof.
5. **Relying on a Frontier statement because of its label.** Section 3 shows labels overstate scope at a measurable rate.
6. **Using Stacks to close the SheafOfSorries falsifiers** or any other permanent by-design sorry. Those sorrys are the published admission.
7. **Relicensing, or quoting Stacks text, without a licence ruling.** Apache-2.0 files cannot be rededicated to CC0. Stacks Project prose, some of it quoted in docstrings, is GFDL 1.2 material. Plain links redistribute nothing.
8. **Contacting AxiomMath or the Stacks Project on PhysProof's behalf without you,** including issues and pull requests. Johan de Jong's post "No AI for now" (Stacks Project blog, 2026-10-21) asks that no AI-written comments or pull requests be sent to the Stacks Project. AxiomMath's repository is a separate venue, but writing there is still external communication (level 4).
9. **Building Stacks locally without your explicit approval.** The safety classifier was right to stop it, because compiling runs that repository's meta code.

---

## 6. Phased plan

| Phase | What | Owner and gate | Effort | Main risk |
|---|---|---|---|---|
| 0 | This study and its evidence | done, this branch | — | Static only; no build receipt |
| now | Tell the integrator about the stray Mathlib file and the phantom axiom (section 7) | this thread, by message | minutes | The file is another thread's work; its owner removes it |
| 1 | Layer F: second review pass, strata, then a Measurement | a worker branch; level 1 for the Measurement; any paper or register change is yours | about 2 sessions | Same-family reviewers; the quantity must be defined in VericodingTest's terms |
| 2 | Layer B item 1: the pinned manifest and an opt-in, report-only run | a worker branch; level 1 | about 1 session | Stacks moves; the manifest pins `5ed82d14` and never follows `main` |
| 3 | Layer A: reviewed cross-reference attributes and "cf." lines, with the report-form guard | a separate small proposal; level 1 for the attributes | about 1 session | Name-only tagging; the reviewer must differ from the tagger |
| 4 | Layer C: generated `formalization.yaml` | your decision to publish; the integrator generates it | about half a session | A public count in a new place; it must regenerate with the header |
| 5 | Record your answer to menu item 1 as a directive, then add the `UPSTREAM-STRATEGY.md` row | after your ruling; then a level-1 transcription | under an hour | Pre-deciding future dependency proposals; it waits for your ruling |
| — | Layer B item 2: detector-logic changes | owner decisions, already listed in `RIGOR-DETECTORS.md` | several sessions | Public counts move; needs before/after classifier and trust-factor diffs |
| — | Layer D: real imports | dormant until its six conditions hold | a port is about 1 session per file; a dependency is several sessions plus upkeep at every hop | Toolchain lag, licence, faithfulness |

Phases 1, 2 and 3 are independent of each other. Phase 5 waits for your ruling on the framing.

The `UPSTREAM-STRATEGY.md` row, once you rule, should be worded around **PhysProof's own per-declaration statement review and the port discipline** (SPDX, NOTICE, manifest), not around the upstream's tier. Openai/math has no reviewed tier, its catalogue is marked `unchecked`, and its 93 ports comply with PhysProof's discipline. So a rule of "import only the reviewed tier" would contradict the precedent PhysProof already follows.

---

## 7. Evidence index and incidental findings

All in `META/claude-project/stacks-integration-independent-2026-11-07/`:

| File | Content |
|---|---|
| `stacks-web-surface.md` | Website, JSON endpoints and schemas, blog claims, formalization.yaml schema, GitHub process, licence facts |
| `stacks-repo-static.md` | Comment-aware audit of the clone: structure, tags, trust scan, custom tactics, conditional statements, parallel definitions, module system (with a correction note on module-system semantics) |
| `physproof-stacks-overlap.md` | Import census, overlap pairs, Wikidata and DLMF candidates |
| `physproof-constraints.md` | Every PhysProof rule that bears on an integration, with citations |
| `detector-transfer.md` | Detector inputs, runs on Stacks, hand classification, fixture design |
| `faithfulness-sample.json`, `faithfulness-verdicts.json`, `faithfulness-reconciled.json` | The deterministic 32-item sample, the four reviewers' first-pass verdicts, and the one-rule reconciliation with Wilson intervals |
| `github-compare-mathlib.json` | The compare-API receipt: 357 ahead, 0 behind |
| `adversarial-review.md` | The four reviewers' 38 findings and my disposition of each |
| `prompts/` | The exact workflow scripts, including every subagent prompt |
| `tag-inventory-summary.json` | My first, prose-inclusive tag count. Superseded for counting by `stacks-repo-static.md` §(b), but it is the row set the sample was drawn from |
| `tools/` | Every helper script, copied out of the RAM scratch directory. `tools/sample.py` reproduces the sample. `tools/probe-not-run.py` is the compile driver the classifier refused; it was never run |

The site JSON and the clone were not committed: the JSON carries no licence, and the clone is 1.1 GB. The clone is at `~/projects/PhysProof-scratch/claude-stacks-independent-2026-11-07/Stacks`.

### Incidental findings

1. **A stray probe file in the main checkout's Mathlib package.** `Mathlib/FredenhagenNet.lean` (9,032 bytes, dated 2026-11-06 20:05) sits inside `/home/mischa/projects/PhysProof/.lake/packages/mathlib/`. It imports `FredenhagenFreeNet`, `FredenhagenBounded` and `FredenhagenControls`, so it looks like another thread's Haag–Kastler probe. It is not cosmetic:
   - It makes the Mathlib dependency dirty, so `verify-kernels.py` fails closed with "Dirty or mismatched dependency: mathlib" for any selected-kernel receipt from that checkout (`scripts/verify-kernels.py:101-102`).
   - The census binding hashes untracked Lean text in every dependency, so the next census in main would inventory it.

   The integrator should hear about it before the next census or kernel receipt. Removal belongs to the file's owner. I did not touch it.
2. **A phantom axiom in a published count.** `classical_counts_with_background_floor` (`Validation/QuantumInfo/AntibunchingBackgroundBridge.lean:47`) is a one-line application of a theorem. `.sorry-db` records it as done with `proof_kind: axiom_discharged`, because `.axiom-discharge-report.json` attributes it to an "axiom" named `contagion.`, read from the string literal at `PhysProof/Linter.lean:229`. That is the documented string-lexing defect, and it means the published "62 axiom-discharged" includes at least one misclassification. Correcting the count is a public-count change, so it is yours. The fix is RIGOR-DETECTORS' pending axiom-discharge prototype.
3. **Fetch debris from one of my study agents.** It ran `git log` inside the same Mathlib checkout, which is a treeless partial clone. That most likely fetched one 368 KB pack (`pack-f8b147fc…`, 21:42) and left a 90 KB orphan, `tmp_pack_qrxpHH` (21:44), in `.git/objects/pack/`. Both are harmless and nothing was deleted; `git gc` would remove the orphan. Cleanup is yours or the integrator's to approve.

---

## 8. Comparison with the three earlier answers

*Written after the first draft was committed (`83c00cfab`). I read:*
- *the Claude thread's review: `META/claude-project/stacks-axiommath-review-2026-11-07.md` at `bcba34117`;*
- *Gemini's submission, `gemini/stacks-modeling-2026-11-07` at `ebca18b57`: `report.md`, `validation.json`, `formalization.yaml`, the `PhysTagAttribute.lean` header, the `Linter.lean` diff, and the two ported modules' headers;*
- *Codex's report and its `physproof_fit.md` note, `codex/stacks-review-2026-11-07` at `42ca0c2fa`, plus Codex's handoff text to Claude.*

The three answered somewhat different questions:
- The Claude review was asked how to *model PhysProof on Stacks*, and how to *use* Stacks.
- Codex framed its answer as a redesign of PhysProof's public surface around permanent, citable results.
- Gemini implemented a set of decisions it reports Mischa approved in its own conversation.

My question was the narrower "how to integrate". So I do not judge the larger modelling programmes in the other two reviews, except where they touch integration.

### Where all four agree

- **No Lake dependency on Stacks now.** The Claude review (§8 B1) and Codex ("a broad dependency addition should follow demonstrated reuse") say so; Gemini added none.
- **The toolchain facts:** Stacks on Lean v4.35.0 with Mathlib `56a00585`, PhysProof on v4.36.0-rc2 with `9d581dff`, README drift, no cache, no CI.
- **Kernel purity is not statement review.** All three keep "machine-checked" separate from "someone checked the statement says what the source says". Gemini's tier attribute is the exception in naming (below), not in principle.
- **Contact with Axiom or the Stacks Project is Mischa's,** with de Jong's request in view. Codex cites the primary source, which I have now read.

### Where I side with one answer against another

- **formalization.yaml should be generated, not hand-written.** The Claude review's A3 and my Layer C agree. Gemini's root `formalization.yaml` is hand-written. I confirm the Claude review's finding that it does not follow v0.4:
  - it has top-level `title`, `prover`, `mathlib`, `webpage`, `ai` and `schema_version` keys, and no `project`, `automation` or `review` block, all three of which v0.4 requires;
  - its `webpage: https://physproof.org/` does not resolve (curl: "Could not resolve host", 2026-11-07); PhysProof's site is `physproof.thisness.us`;
  - it says `human_review: "statement"`, which no record in the tree supports, and each alignment row says `faithful: true` with no review behind it.
- **Stacks as a detector test set.** The Claude review's B2 and my Layer B agree on doing it report-only. We read its trial differently (next subsection).
- **Use Mathlib's existing cross-reference attributes.** The Claude review's B4 and my Layer A agree. Gemini built new `@[phys_tag]` and `@[lit_ref]` attributes instead, and Codex's handoff asks to "build on Gemini's submitted tagging infrastructure".

### Where I disagree, with evidence

1. **The Claude review's B2 reading of its own trial.**
   - *Its trial:* 81 fetched files, 739 theorems, 0 hits, with a positive control from PhysProof's own fixture. It concluded that Stacks' "conditional" is a different idea from PhysProof's repackaging, so "this is not a blind spot".
   - *Where I agree:* for most of Stacks' conditionals that is right.
   - *The exception:* the 05ID pair is PhysProof's pattern in tactic form. Nine of the ten conclusion slots are projections of a hypothesis the file itself calls strictly stronger than the conclusion. conditional-form cannot see it, for the reason `RIGOR-DETECTORS.md:620` already documents: its constructor test needs the proof to start with `⟨`.
   - *The control:* a term-mode positive control cannot reveal that, because it never reaches the tactic branch.

   So the blind spot is real but already documented. Stacks adds a natural instance of it, not a new defect.
2. **The Claude review's faithfulness headline.** Its 15 stratified Frontier tags were all graded faithful, with equations and remarks excluded. My 24-item hash-ordered sample includes equation tags, and it finds 5 labels that overstate their scope and one near-circular theorem (section 3). The two results are compatible, since both find the statements sound mathematics. But a statement-only grade hides the error rate of the label channel, which is what `#stacks_tags`, the site and any cross-reference carry.
3. **Gemini's ports, and Codex's "build on Gemini's tags".**
   - **No consumer.** The two ported modules have no PhysProof consumer, and they are thin: `relatively_compact_refinement` is a short wrapper around Mathlib's `exists_iUnion_eq_closure_subset` (`StacksCoreCover.lean:141-166` on Gemini's branch).
   - **The header.** It reads "Copyright (c) 2026 PhysProof Contributors. All rights reserved. Released under Apache 2.0 license as described in the file LICENSE". PhysProof's `LICENSE` is CC0-1.0, and the code's authors are Axiom's contributors, so the header misstates both. The openai/math precedent writes `SPDX-License-Identifier: Apache-2.0` and "not relicensed as CC0".
   - **The source commit.** They were taken from `f8e70c5dd`, the commit whose kernel rejection `012108f6` fixed. The Claude review notes the ported topology files were not affected.
   - **Two naming problems.** Both are the Claude review's points, and I agree with both:
     - `@[phys_tier core]` means "kernel-pure" in Gemini's code but "human-reviewed" in Stacks;
     - `@[phys_tag]` uses Stacks' exact four-character format, so PhysProof IDs could be read as Stacks tags.
   - **Codex's handoff.** It makes the same tier point ("Core is not semantic review"), but still asks to build on these tags. Its own proposed ID, `PP-QI-0001`, does not fit their format, so the tags need redesign before anything is built on them.
4. **Codex's "one mathematical bridge" is a Mathlib bridge, not a Stacks one.** Codex proposes connecting down-set gluing to sheaf matching families. My overlap study puts that pair "against Mathlib", for two reasons:
   - Mathlib already has `TopCat.Presheaf.IsSheafUniqueGluing` and an Alexandrov-topology sheaf construction.
   - The Stacks side of the pair is only `add_to_stacks 006T/006V` registrations of those Mathlib declarations.

   Codex says much the same ("a Stacks tag registration alone adds no new proof API"), so the difference is emphasis. I would not schedule the bridge as a Stacks step. Codex's observation about the gluing itself stands on its own, and I missed it. `CechSetCohomology` fills uncovered vertices with an `Inhabited` default and proves uniqueness only on the covered region, so its gluing is ordinary sheaf gluing only for a total cover. That is worth a docstring check, independent of Stacks.

### What they found that I missed

- **0F5X** (the Claude review). The tagged public theorem assumes `[IsGrothendieckAbelian.{max w u v} A]` for `A : Type u` with `Category.{v} A` (`BrownRepresentability.lean:453-456`). The review reports that only zero categories satisfy this. I confirmed the hypothesis as written, not the emptiness argument. My sample did not draw this tag, and nothing in my plan would have caught it.
- **The indexed commit did not build** (the Claude review, which traced 11 `lean_ok` tags into the affected modules). My study recorded the same inference; my first draft did not state it.
- **Gemini's two linters.** `unusedPhysicsHyp` is the expression-level unused-binder check that PhysProof's text detector approximates. It works on elaborated terms, so the instance-consumed false positives seen on Stacks should not arise. `universeBumpWitness` targets the universe-bumped existential behind 0780, which no PhysProof detector covers. My caveat on both: their only recorded run is on Gemini's two new modules. On PhysProof's 1,201 files they would be first runs, and a new detector's first run measures the detector. Run them report-only across the tree, mutation-proved, before any build gate.
- **Comparator and Palomar** as a route to anchoring a PhysProof headline to an outside challenge statement (the Claude review's B7). Also: AxiomMath/Weil, Stacks' first consumer, pins Stacks, Mathlib and Lean exactly, which supports Layer D condition 4.
- **AXLE's limits** (Codex). Its hosted environments include neither Stacks nor PhysProof's toolchain, so a hosted check cannot stand in for a local build.

### What I found that they did not

- **The size of the overlap, in numbers.** 12 of 1,201 PhysProof files directly import a Stacks-domain part of Mathlib, and Stacks closes none of the open sorrys or axioms (section 2.1).
- **Integration costs inside PhysProof's own machinery** (section 2.2):
  - about 1 GB more in every census binding and clean checkout;
  - import gates that are blind to external imports;
  - axiom checks that trust imported `.olean` summaries;
  - a non-module importer that loads the whole private closure.
- **Frontier's site construction.** Its results live on size-bounded big sites built from Mathlib's precoverages, so they need a bridge before they apply to Mathlib's sites.
- **Label-level faithfulness** (section 3). Its strongest use is as a third corpus for VericodingTest (Layer F). The adversarial reviewer found that use, not my first draft.
- **Two live PhysProof defects found on the way:** the phantom axiom in a published count and the stray Mathlib file (section 7).

---

## 9. Menu

1. **Adopt the framing:** Stacks as reference and external measurement, no dependency now, with the Layer D conditions recorded.
2. **Tell the integrator now** about the stray `Mathlib/FredenhagenNet.lean` and the phantom-axiom misclassification (section 7). Correcting the count is your decision.
3. **Layer F:** a second review pass over the faithfulness sample with strata, then record it as a Measurement beside VericodingTest's two corpora. Any paper or register change stays yours.
4. **Layer B item 1:** the pinned, opt-in, report-only regression manifest.
5. **Layer A, as a separate small proposal:** reviewed `@[wikidata]` and `@[dlmf]` tags on about 10 PhysProof declarations, "cf." lines in the metatheory files, and a report-form guard.
6. **Layer C:** generate a `formalization.yaml` for PhysProof, then publish it on your decision.
7. **The Gemini branch:**
   - Take the two linters, after a report-only, mutation-proved first run over the whole tree.
   - Drop the two ports, which have no consumer and a wrong header.
   - Replace the hand-written manifest with item 6.
   - Redesign the tags with an ID format distinct from Stacks'.

   The integrator applies it.
8. **The `UPSTREAM-STRATEGY.md` row,** worded around per-declaration review and port discipline, after your ruling on item 1.
9. **A sandboxed build of StacksCore on PhysProof's toolchain.** It needs your explicit approval to run third-party meta code locally. I would not do it now.
10. **Reports to AxiomMath and to mathlib-initiative.** Candidates are the five label overstatements, the README toolchain drift, the stale 05ID disclosures, and the schema's missing permanent-sorry field. These are external, so they are yours. I would hold them.

**Recommendation: 1 and 2 now; 3 next (the highest-value use of Stacks for PhysProof); 4 and 5 as small parallel worker tasks; 6 when you want a public machine-readable record; 7 at the integrator's next pass over Gemini's submission; 8 after you rule on 1; hold 9 and 10.**

---

## 10. What the adversarial review changed

Four reviewers attacked the first draft, each through one lens: facts, PhysProof's rules, strategy, and Lean/Lake. They raised 38 findings: 9 major and 29 minor. I accepted all of them, in full or in part; dispositions are in `adversarial-review.md`. The main changes:

- **Faithfulness count, 3 of 24 → 5 of 24 (section 3).** Recounting under one rule moved 00M4 and 057U into "weaker than the label", and the interval rose from about 4–31% to about 9–40%. The scope was narrowed to tagged theorem and lemma rows. The near-circular 0E2M row is now named.
- **Novelty claims.** "The first labelled corpus" and "only ever tested on PhysProof" were false: PhysProof's detectors already scan openai/math ports and TheoPhysEval modules, and the conditional-form gap was already measured at 4 of 37. Layer B is now a regression set.
- **Phase 1 split.** The detector-logic fixes would move public counts, so they are no longer worker tasks; they go back to the existing owner decisions. One live example of that count risk turned up: the phantom axiom.
- **Layer F, the companion-paper hook (VericodingTest),** was added at the strategy reviewer's suggestion and is now the first item in value.
- **Rules corrections.**
  - The compiled census does see foreign axioms, but `collectAxioms` trusts `.olean` summaries.
  - Neither precedent was quite as the first draft said: the quantumInfo approval did not cover a new dependency, and the openai/math licence scheme is still open.
  - The `UPSTREAM-STRATEGY.md` row now waits for your ruling.
  - New instruments start report-only.
  - The stray Mathlib file is now flagged as urgent.
- **Lean and Lake corrections.** For a non-module importer the private closure is visible. Tags must sit in the declaring file. The guard is keyed on module provenance.
- **Smaller fixes.** The axiom count is now 101, and the sampler, compare-API receipt and prompts are now committed.
- **What the reviewers confirmed.** The direction survived all four lenses: no dependency, the refusals, and the Layer D conditions. The strategy reviewer's attempt to argue that "no dependency" was too timid found no PhysProof target Stacks would serve.
