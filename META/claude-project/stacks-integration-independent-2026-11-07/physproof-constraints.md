# PhysProof constraints on a Stacks integration

Independent pass, 2026-11-06, read-only. W = worktree at `ef1273f89`; R = Stacks clone at `5ed82d14`. Nothing was compiled or executed. I opened none of the excluded paths. A file-name-only `grep -rIl -i stacks` over W, with those directories excluded, turned up build logs and journals that use "stacks" in other senses, and no other agent's Stacks analysis. `.regime.json` and `.pillar-progress.json` are gitignored (`.gitignore:38`, `:95`) and absent from W, so they are UNVERIFIED.

## 1. Governance

- **Adding a dependency is L2.** `AUTONOMY.md:74` lists "Add a new dependency (Lean package, Python package)". L2 means: carry it out only if a level-1-compatible alternative exists, otherwise file a proposal (`:65`). Ambiguous cases go to the higher level (`:27`).
- **Pin changes are L3.** `AUTONOMY.md:83` covers "Change Lean version, Mathlib version, or other toolchain pins". The pins are Lean `v4.36.0-rc2` (`lean-toolchain`) and Mathlib `rev = "v4.36.0-rc2"` (`lakefile.toml:14-17`), which resolves to `9d581dff` in the manifest. R pins v4.35.0. Moving PhysProof back to v4.35.0 to match R would be an L3 pin change.
- **Licence and external contact are L4.** That covers licence, contributor terms and publication venue (`AUTONOMY.md:103`), and any external communication, including "file GitHub issues on other repos" (`:100`). Reporting a Stacks defect upstream is therefore Mischa's call.
- **Other gated changes.**
  - L2: a new `PhysProof/<SubDir>/` (`:68`) and minor honest-count fixes (`:76`).
  - L3: redefining the honest-count taxonomy (`:84`), editing `Papers/in-verse-elephant/` beyond typo fixes (`:85`), CI jobs (`:90`), and publishing beyond the dashboard (`:91`).
  - L4: merging to main without a passing build and smoke test (`:99`).
- **The blanket L2 authorization does not cover a Lean dependency.** The s837 grant (`DIRECTIVES.md:172-181`) names deploy plumbing, mirror verification, detector wiring, meta-review items and lifecycle scripts. It still gates "a Lean *statement*, a public *count*, or the honest-count taxonomy" (`:175-176`). A Lean package is not in its list.
- **Proposal queue.** `.proposals.json` holds 152 proposals: 83 approved, 51 expired, 15 withdrawn, 3 rejected, **0 open** (python count). `.governance-state.json` (generated 2026-11-07T01:14:22Z) still shows `prop-2026-10-07-001` as open, but `.proposals.json` records it auto-expired at that same timestamp. No proposal mentions Stacks.
- **Ownership.** `PhysProof.lean`, the canonical stores and the paper registries belong to the integrator; workers request changes to them in a submission (`docs/COORDINATION.md:140-142`). Only the integrator deploys (`docs/DASHBOARD-GUIDE.md:327`; `DIRECTIVES.md:476-480`).

## 2. Two precedents: link a dependency, or port the code

**Dependency route (Lean-QuantumInfo):**
- Public SourceHut fork at an exact SHA (`lakefile.toml:19-24`). The comment there reads "Public compatibility fork; pinned alongside the Lean/Mathlib migration."
- Each pinned revision is kept reachable on a stable fork branch: `physproof-lean-4.36` and `physproof-lean-4.30` (`docs/REPRODUCIBILITY.md:7-12`).
- Approval: Mischa's "do all of this" approved "a public Lean-QuantumInfo fork at the existing exact revision" and "does not change Lean/Mathlib pins" (`DIRECTIVES.md:46-55`).
- NOTICE row: "Dependencies (linked, not redistributed here)" (`NOTICE.md:15-20`).
- Release admission requires a runner to "fetch the exact QuantumInfo pin without LAN-only aliases" (`docs/PROOF-EVIDENCE.md:126-128`).
- Each toolchain hop also ports the fork. The v4.30 to v4.32 proposal recorded "11 files/119 lines in the Lean-QuantumInfo fork" for the previous hop (`prop-2026-08-02-006` rationale).

**Port route (openai/math, PNT+):**
- `openai/math` (about 121,700 Lean files) was first reviewed read-only and tiered (`META/openai-math-review-2026-10-06/README.md:3-24`). The review framed porting as "an in-house build (charter-consistent)" (`CONTEXT.md:72-74`).
- Ported files carry `SPDX-License-Identifier: Apache-2.0` and the line "not relicensed as CC0" (`PhysProof/Analysis/Measure/Kolmogorov.lean:1-9`).
- Each ported directory has a `NOTICE.md` that records the changes and states "No upstream build scripts or lakefile were executed". The originals are hash-pinned in `source-manifest.json` (`PhysProof/Analysis/ModularTheory/NOTICE.md:1-13`).
- Counts (grep): 102 PhysProof files carry SPDX Apache headers; 5 directory NOTICE files; 3 source manifests.
- **Gap:** the root `NOTICE.md` lists none of these ports. Its single grep hit for those directory names is the unrelated `SchurHadamard` row at `:12`.

## 3. Build, imports, root registration

- **Root registration.** The lean_lib has no globs (`lakefile.toml:26-27`), so only modules reachable from `PhysProof.lean` are compiled. `check-orphans.sh:2-9` fails any unreachable module. `PhysProof.lean` has 990 `import` lines, all `PhysProof.*` (grep).
- **Assertions in `PhysProof.lean`** (grep `uniq -c`): 159 `assert_pure_kernel`, 49 `assert_no_sorry`, 24 `assert_axiom_retired`, 1 `assert_axiom_carriers_confined` (`:1254-1261`), and the root `#lint only … in PhysProof` (`:1767`).
- **The layering gate does not see external imports.** Layers L0–L4 are listed at `scripts/check-architecture-layers.py:11-24, 51-59`. An "unknown top dir: not this gate's business" (`:75-76`), and `.module-import-graph.json` holds project-internal edges only (`export-module-import-graph.py:20-25`). An edge from `PhysProof.X` into Stacks is never checked, and a new top-level directory such as `PhysProof/AlgebraicGeometry` falls outside the layer model unless `LAYERS` is edited.
- **The nuclear-import ratchet only greps `^import Mathlib$`** (`scripts/check-imports.sh:27-33`). An import of R's aggregator (`StacksFrontier.lean`, 62,529 lines) would not trip it.
- **Builds.** Every build goes through `scripts/lake-build.sh` (`AUTONOMY.md:112`). Each worker has a separate writable `.lake` (`COORDINATION.md:431-434`), so a dependency's oleans are paid once per worktree.
- **Size and module system.** R has 62,975 `.lean` files, 1,010,120,783 bytes (`scratchpad/constraints/rscan.py`). R's roots use `module` / `public import` (`Stacks.lean:1-4`). No PhysProof file starts with `module` (grep: 0 of 1,201). Whether a non-module PhysProof file imports these cleanly is UNVERIFIED.

## 4. Axiom ledger and build-gated assertions

- **`assert_pure_kernel`** allows only `propext`, `Classical.choice` and `Quot.sound` over the transitive closure (`PhysProof/Util/AssertPureKernel.lean:68-76`). It crosses package boundaries, so it would catch a `sorryAx` or an axiom coming from Stacks.
- **The carrier and retirement gates read the environment of the file they sit in,** and must be placed in `PhysProof.lean` (`AxiomCarriers.lean:236-248, 582-633`).
  - The sweep folds over **every** constant, imported ones included (`:146-148, 260-270`). Importing Stacks below the root enlarges every root sweep; the build-time cost is UNVERIFIED.
  - Only names with a `PhysProof` component are "reportable" (`:150-157, 229-231`). The census counts only project-named axioms (`:285`).
  - R contains 0 files with the string `PhysProof`, so the heuristic stays sound. But an axiom Stacks declared would be invisible to `#axiom_carrier_census`.
- **Stratification has no third-party tier.** Levels are 0 Kernel, 1 Mathlib, 2 Mathlib Debt, 3–4 Physics, 5 Placeholder (`scripts/axiom-stratification.py:236-242`).
- **R text scan.** 50 lines begin with the word `axiom`, and there are 13 `sorry` word tokens. Every line shown (20 of the 50, all 13 of the `sorry` tokens) is docstring prose; the other 30 are uninspected. Whether R really declares no axioms is UNVERIFIED without a build.

## 5. Honest counts: which scanner reads what

| Instrument | Reads | Imported Stacks theorems |
|---|---|---|
| `sorry-scan.sh` → `.sorry-db` | source under `PhysProof/` (`:12,35`) | never counted |
| `classify-proof-kind.py` (done/genuine buckets) | `.sorry-db` entries only (`:3`) | never counted |
| compiled census | constants "declared by a module rooted at `PhysProof`", including other-namespace extensions (`axiom-closure-census.py:17-24, 50-54`) | not rows; they do enter PhysProof closures |
| census binding | hashes every dependency `.lean` file and its compiled artifacts; requires `type == "git"` and `rev == pin` (`_honesty_binding.py:68-77, 181-201`) | about 1 GB of R source added to every binding |
| linters | `declName.getRoot == PhysProof` (`Linter.lean:157,215,287`) | skipped |
| witness census | structures "declared under PhysProof/" (`detect-unwitnessed-structure.py:13`) | blind spot |
| trust-extension scan | `PhysProof/` only; "`native_decide` reached through a Mathlib or Std lemma is invisible" (`detect-kernel-trust-extension.py:171-172`) | blind spot |
| envcheck | "Imported environments are trusted" (`envcheck.sh:10`); the Mathlib environment alone needed 48 GB RSS (`:16-18`) | not replayed |

Imported theorems therefore do not inflate the headline counts.

Two caveats apply:
- **Vendored code** under `PhysProof/` enters every source scanner. Those scanners do not lex comments (`docs/RIGOR-DETECTORS.md:635-642`), so the R prose lines above are a false-positive risk.
- **Namespace.** A bridge declared in a non-`PhysProof` namespace still enters the module-scoped census. It escapes the linters and the carrier gates. 28,899 `namespace AlgebraicGeometry` lines in R make this the likely mistake.

Any new public number, such as "N tags formalized", falls under the header-freshness rule (`DIRECTIVES.md:406-418`) and the s837 count gate.

## 6. Reproducibility and CI

- **Clean-checkout verification.** No private alias, credentials or existing `.lake` (`REPRODUCIBILITY.md:20-27`). Bootstrap fetches only the Mathlib cache (`verify-checkout.py:114`), so Stacks modules would compile from source. A dependency matches its pin only as a clean git checkout (`:43-59`).
- **Selected-kernel receipts.**
  - Six checkers must accept, inside a sandbox with no network and no caches (`REPRODUCIBILITY.md:63-67, 100-117`).
  - Dependencies must be "in-checkout pinned Git" packages (`verify-kernels.py:97-98`).
  - The whole selected import closure is rebuilt, with a default 7,200 s timeout (`REPRODUCIBILITY.md:129-131, 147-151`).
  - A whole-project `lake check --paranoid` export "also includes imported declarations" (`:56-61`).
- **CI.** `.build.yml:20-32` runs the proof-evidence job with `ENVCHECK_TIMEOUT 3600`. SourceHut rejected hosted jobs ("A paid account is required"); enabling that is an "owner account decision" (`REPRODUCIBILITY.md:193-197`). Release admission stays with the integrator (`:232-240`).

## 7. The s397 in-house directive read against a peer library

- The directive is about Yang-Mills: "Build all mathematics for Yang-Mills in-house". It bans "waiting for Mathlib" (`DIRECTIVES.md:99-113`). It is aimed at waiting on an upstream, not at importing.
- The charter itself allows importing a peer library ("they exist in PhysLean; we either import or rebuild", `docs/YANG-MILLS-CONSTRUCTION.md:454-455`). `UPSTREAM-STRATEGY.md:115` puts non-Mathlib upstreams under "rely on; no in-house equivalents planned".
- None of the 15 charter layers is algebraic geometry (`YANG-MILLS-CONSTRUCTION.md:50-64`), and neither are the ten historical Mathlib gaps (`MATHLIB-BLOCKERS-REPORT.md:146-532`). Stacks is therefore not load-bearing for the charter.
- New non-Yang-Mills work needs "propose charter addition before in-house work begins" (`UPSTREAM-STRATEGY.md:114, 118-122`).
- The single in-tree sheaf surface, the set-level Čech brick, "deliberately avoids Mathlib's abelian-category Čech theory because ProofKind is not a group" (`PhysProof/CategoryTheory/CechSetCohomology.lean:26`).
- Stacks is absent from the ecosystem table (`docs/FRONTIER-RESEARCH.md:298-305`). Hodge is rated "very low" (`ARCHITECTURE.md:526-527`).

## 8. Validation-as-proof and witness depth

Little or nothing here.
- Validation files "encode external observations" (`VALIDATION-AS-PROOF.md:13-15`); pure mathematics has no slot.
- Witness depth concerns PhysProof structures (`WITNESS-DEPTH.md:13-38`).

## 9. Licensing

- The root dedication is CC0; "CC0 can only waive the project's own rights" (`NOTICE.md:3-6`).
- `LICENSES/` holds Apache-2.0 and two OFL texts and no GFDL text (`ls`). Quoting Stacks Project statements on the dashboard or in papers would need a new NOTICE category. Plain links, like glossary tag `01FT`, redistribute nothing.
- A uniform per-file header policy is "user-only" (`NOTICE.md:56-66`).
- Boilerplate "Released under Apache 2.0" appears in 186 files (grep), many of them PhysProof originals. Ported Stacks files therefore need the SPDX-plus-"not relicensed" form to stay distinguishable.

## 10. Dashboard

- **Build.** The Worker in `dashboard/src` is bundled by esbuild. `npm run build` regenerates the glossary. Deploy goes through the Cloudflare API, integrator only (`DASHBOARD-GUIDE.md:325-327, 443-460`).
- **Data.** `/api/sync` delivers to KV, capped at 24 MiB (`routes.js:812`). Lean files and the declaration index are deploy-only (`DASHBOARD-GUIDE.md:338-346`). The atlas gzip budget is 1 MiB (`build-proof-atlas.py:110`).
- **External links.** The existing Stacks link is hand-authored glossary HTML with `target="_blank" rel="noopener"`, in the `sheaf-cohomology` entry: 1 of 631 entries contains `stacks.math.columbia.edu` (python scan).
  - `source_references` accept any https URL (`check-glossary-coverage.py:165-168`), which "remain dated reviews, not live verification" (`:189-192`).
  - Reviewed entries need a v2 receipt (`DASHBOARD-GUIDE.md:860-870`).
  - A new `PhysProof/` source domain fails `make glossary-coverage` until it is mapped (`:874-885`). `PhysProof/CategoryTheory` is mapped to `category-functor` and `sheaf-cohomology`.
- **Adding a cross-reference column.** The model to copy is the "Mathlib imports" section:
  1. An extractor in `push-dashboard.sh:740-774`, which reads only `import Mathlib` lines.
  2. A KV key in `routes.js:901`.
  3. A renderer at `client-app.js:11122-11147` that builds the doc URLs.
  4. A `DETAIL_SECTIONS` entry at `client-app.js:11861`.

  The declaration index parses neither attributes nor non-PhysProof imports (`build-decl-index.py:229`), so a tag column needs a producer change.
  - Standalone pages register in `lib/site-registry.js:1-37` and `index.js`. The `/openai-math` audit page is the closest precedent.
  - Rule: "Nothing is linkified unless the index confirms it exists" (`DASHBOARD-GUIDE.md:382-383`).
- **Required checks.**
  - Run `node scripts/validate-dashboard-js.js` after every edit.
  - Run `node tests/dashboard-smoke.js` before and after (`DASHBOARD-GUIDE.md:398`).
  - Follow the cooked-template, backtick and apostrophe rules (`:682-690`).
  - Run `make glossary-test` (`:943`).
  - `AGENTS.md:38` requires syntax checks and the smoke test.

## 11. Papers

- Only `in-verse-elephant` cites Stacks: `\cite{stacks2020}` for "This topology is a site" (`main.tex:311`; `refs.bib:67-72`; `index.html:397`).
- The other "scheme" hits are coding or renormalization schemes (grep of `compression-intelligence` and `gup`).
- Papers cite declarations as `\Lean{}` typewriter text (`main.tex:95`) at a pinned commit (`:120`). Public claims must reference landed, verified declarations (`COORDINATION.md:503-505`).
- `paper-manifests.py:4-20` measures honest debt over the internal import graph only, so a Stacks dependency would not show in a paper's debt.

## Constraints

1. A new Lean dependency is L2; ambiguity rounds up to a proposal. (`AUTONOMY.md:27,65,74`)
2. Any Lean or Mathlib pin change, including a move to v4.35.0, is L3. (`AUTONOMY.md:83`)
3. The s837 blanket L2 does not cover packages, statements or public counts. (`DIRECTIVES.md:172-181`)
4. Licence choices, external issues and PRs to AxiomMath, and publication venue are L4. (`AUTONOMY.md:100,103`; `NOTICE.md:56-66`)
5. The integrator owns `PhysProof.lean`, the stores and deployment. (`COORDINATION.md:140-142`; `DASHBOARD-GUIDE.md:327`)
6. Precedent: a dependency is an exact-SHA public fork with a per-pin stable branch and explicit approval. (`lakefile.toml:19-24`; `REPRODUCIBILITY.md:7-12`; `DIRECTIVES.md:46-55`)
7. A dependency must be a clean in-checkout git package whose rev equals the pin; anything else fails census, kernel and checkout tooling. (`_honesty_binding.py:185-190`; `verify-kernels.py:97-103`; `verify-checkout.py:58`)
8. Budget the fork port at every toolchain hop. (`prop-2026-08-02-006`)
9. Port precedent: SPDX Apache header, "not relicensed as CC0", a directory NOTICE and a hash-pinned source manifest, without executing upstream build files. (`Kolmogorov.lean:1-9`; `ModularTheory/NOTICE.md:1-13`)
10. The root `NOTICE.md` must gain a row for Stacks, linked or ported; it already omits the existing ports. (`NOTICE.md:8-20`)
11. Stacks Project prose is outside `LICENSES/`; quote it only after a licence decision; links are fine. (`NOTICE.md:3-6`)
12. Every module must be reachable from the root, which makes root assertions sweep Stacks constants. (`check-orphans.sh:2-9`; `AxiomCarriers.lean:146-148`)
13. Retirement and confinement assertions stay in `PhysProof.lean`. (`AxiomCarriers.lean:630-633`)
14. Guard bridge theorems with `assert_pure_kernel`; it is the one transitive check across packages. (`AssertPureKernel.lean:68-76`)
15. Declare bridge code under `PhysProof.`, or the linters and carrier gates skip it. (`Linter.lean:157`; `AxiomCarriers.lean:156-157`)
16. External imports bypass the layering and nuclear-import gates; add explicit rules for Stacks imports. (`check-architecture-layers.py:75-76`; `check-imports.sh:31`)
17. A new `PhysProof/` directory is L2 and needs a glossary coverage mapping. (`AUTONOMY.md:68`; `DASHBOARD-GUIDE.md:880-884`)
18. Imported theorems never enter the done/genuine counts; do not present them as PhysProof proofs. (`classify-proof-kind.py:3`; `sorry-scan.sh:12`)
19. Vendored code enters every source scanner, which does not lex comments. (`RIGOR-DETECTORS.md:635-642`)
20. Stacks axioms and native trust would be invisible to the census ranking, the stratification and the trust scan. (`AxiomCarriers.lean:285`; `axiom-stratification.py:236-242`; `detect-kernel-trust-extension.py:171-172`)
21. Envcheck trusts imported environments; it does not certify Stacks. (`envcheck.sh:10`)
22. The census binding hashes all dependency sources, about 1 GB more for R. (`_honesty_binding.py:68-77`; rscan.py)
23. A clean checkout compiles Stacks from source because only the Mathlib cache is fetched. (`verify-checkout.py:114`)
24. Selected-kernel receipts rebuild the full import closure offline under a timeout. (`REPRODUCIBILITY.md:129-131,149`)
25. Hosted CI needs a paid SourceHut account, which is the owner's decision. (`REPRODUCIBILITY.md:193-197`)
26. New public numbers must be re-derived at publish time. (`DIRECTIVES.md:406-418`)
27. s397 bans waiting, not importing; Stacks is outside every charter layer; new non-YM work needs a charter proposal first. (`DIRECTIVES.md:99-113`; `YANG-MILLS-CONSTRUCTION.md:454-455`; `UPSTREAM-STRATEGY.md:114-115`)
28. Validation-as-proof gives pure mathematics no role. (`VALIDATION-AS-PROOF.md:13-15`)
29. Dashboard edits need `validate-dashboard-js`, smoke before and after, glossary gates and integrator deploy. (`DASHBOARD-GUIDE.md:398,682-690,943`)
30. Link a Stacks tag only after verifying it exists. (`DASHBOARD-GUIDE.md:382-383`)
31. Revising `in-verse-elephant` is L3; public paper claims cite landed declarations. (`AUTONOMY.md:85`; `COORDINATION.md:503-505`)
32. UNVERIFIED: whether Stacks compiles on v4.36.0-rc2 with Mathlib `9d581dff`, whether it builds as non-module imports, and its olean size and memory cost. Nothing was built.
