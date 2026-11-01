# Atlas and dependency graph source audit — 2026-11-01

Author: Codex Atlas frontier truthfulness worker. Investigation: `atlas-frontier-truthfulness-2026-11-01`. No session number assigned. Audit baseline: `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`. Source correction after adversarial review: `52d9e8eac03e0920726b42bdc170c1cb548a0e27`.

The Atlas artifact is internally coherent and covers the source module inventory, but several dashboard claims confuse distinct kinds of evidence. The most direct Atlas defect is fixed on this worker branch: declaration-kind status no longer substitutes for a prerequisite's kernel axiom closure. This changes a planning filter, not Lean statements, declaration taxonomy, source counters, or verified theorem counts.

## Scope and evidence

Read the source-to-view route through `scripts/build-proof-atlas.py`, the binary contract, loader, traversal, inspector and presentation modules; the module-import graph and sorry scanner; API and client graph consumption; and selected source statements underlying suspect UI claims. Compared the parent's public GET snapshots captured at 22:41:52Z with the baseline checkout. Downloaded the content-addressed public Atlas binary and all 13 detail shards using bounded read-only requests. Source builds and independent Lean kernel checks were not performed.

Public Atlas `645686e6d597` reports source Git revision `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`, generated 2026-11-01T19:30:38Z. Its binary passed the actual client loader's CRC/shape validation: 33,317 declarations, 33,534 total nodes, 1,116 modules, 138,027 project reference edges, 200,185 bedrock edges, 192 stars and 25 plates. The public declaration index has 1,117 files, including the root import module; these are not 1,117 Atlas source modules. The public module import graph has 1,116 modules and 2,322 edges. Source trees, declaration counts, module imports, curated graph nodes and declaration-reference edges are different inventories.

The public module import graph is newer than the committed `.module-import-graph.json`: the committed snapshot has 1,045 modules and 2,219 edges. That committed drift must not be reported as current public API drift. The public Atlas was built from an earlier declaration-index generation than the current public declaration-index endpoint; separate timestamps alone do not demonstrate stale semantics. Exact source identity and compatible input generations are the appropriate check.

## Prioritized findings

### P1 — Atlas frontier admitted nonpure prerequisite closures (fixed here)

At the baseline, `dashboard/src/atlas/graph/traverse.js:72-91` checks `STAT` against `PURE_LIKE`, including `DEF`, `STRUCTURE`, `INSTANCE`, `OPAQUE` and `OTHER`, without checking `TRST`. The producer deliberately preserves declaration kind as status while separately deriving trust from the census closure (`scripts/build-proof-atlas.py:1193-1258`). Therefore a definition-like node can carry an assumption, compiler trust or `sorryAx` while passing the old frontier predicate.

The public payload produces 116 old candidates. Exactly 51 have at least one direct project prerequisite whose `TRST` is nonzero. Example: `PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional` depends on `LocCovQFT` and `LocCovQFTTheory`, both structures with extended-physics trust. A status-only predicate calls these prerequisites ready. The source correction produces 65 candidates. `audit-public.mjs` reproduces the old/new comparison directly from the baseline source function and downloaded binary; `frontier-delta.json` records every removed declaration and blocking dependency.

The corrected predicate requires eligible dependency status AND known `TRST=KERNEL_PURE`; absent sections, unknown candidate trust, malformed offsets and invalid dependency IDs fail closed. Uncensused candidates are excluded. The existing zero-edge restriction remains: open sorry and axiom-carrier candidates only. Internal project-reference edges are not a complete account of mathematical prerequisites, so the guide, legend, margin, diagnostic output and glossary now say review candidates and explicitly deny a proof-feasibility guarantee. Definitions and structures carrying nonstandard or sorry closure have dedicated negative controls; pure closures have positive controls.

### P1 — Node dependency view omits 499 modules

Public curated graph data contains 627 nodes covering 617 distinct source files; 499 of the 1,116 source modules have no curated node. The browser adds a few fallback nodes, so its displayed node count is not the raw API count. `scripts/sorry-scan.sh:244-246` creates nodes from authored `@dashboard` metadata. `dashboard/src/html/client-app.js:8724-8739` maps compiler module-import edges through these curated nodes and silently drops endpoints that are not mapped. Of 2,322 live module edges, only 1,501 have both endpoints represented (64.6%).

Minimal correction: expose exact mapped/total module and edge coverage beside a clearly named curated graph. A stronger feature is an explicit all-modules mode using exact module identity, with curated nodes as annotations. Do not quietly reinterpret curated connections as compiler dependencies.

### P1 — “Proven” and phase completion are stronger than their data

`dashboard/src/html/client-app.js:10170-10173` labels nodes with historical done records, zero current sorry tokens and zero locally declared axioms as proven. Local axiom count is not transitive axiom closure. Sixteen public nodes pass that predicate while same-revision census evidence contains nonstandard closure: nine project-axiom examples and seven native/compiler examples. Examples include `constructor_info_medium` (`ConstructorRetainsAbility.placeholder`), `gauge_quotient` and `horizontal_lift_gap` (`LieAlgValued1FormIsSmooth.placeholder`), `causal_mixin` (LCQFT placeholders), and `digital_physics` (`Metatheory.IsDefEq`).

The Prize phase says 10/10 with a completion checkmark because `client-app.js:8111-8115,8453` aggregates record done/open counters. In source, `PhysProof/Targets/YangMillsMassGap.lean:552-583` explicitly explains that its `_unconditional` result calls `constructive_yang_mills_existence_axiom` and adds no warrant beyond that assumption. A phase checklist is useful, but it must not imply an unconditional construction or Clay-problem completion.

These client fixes are assigned to the sibling live/graph worker. A lasting design should show separate local-source, transitive-trust and project-milestone states instead of one green success bit.

### P1 — Lighthouse and geodesic narratives fabricate stronger events

`client-app.js:19226-19256` chooses a historical done record and successful session, then narrates a breakthrough. The observed card says “Session s919 Breakthrough: Proved opaque BoseFockSpace”; the actual record explicitly says it was not a sorry closure and that BoseFockSpace was already sorry-free. The recorded work retired a private axiom. Event type, current declaration kind and exact outcome must drive the wording.

The geodesic search uses curated edges (`client-app.js:5635-5644`), searches multiple directions (`:19376`) and labels the result a shortest formal dependency path (`:19272`). Worse, a failed search becomes `[fromId,toId]` (`:19408-19409`); missing endpoints become first/last nodes (`:19405-19406`). A disconnected pair is rendered as a one-hop route. The sibling worker owns fail-closed no-path behavior and qualified graph-basis/direction labels.

### P2 — Atlas-to-Graph navigation loses file identity (sender fixed here)

Baseline `dashboard/src/atlas/ui/inspect.js:305,457` sends only a file basename. The old receiver picks the first basename match (`client-app.js:17975-17978`). Comparing all 1,116 Atlas module paths against the public graph yields 497 missing targets and five wrong first matches, including `Wheeler/Basic.lean` and `Combinatorics/PlaneColoring/Basic.lean` resolving to `Analysis/UnboundedOperator/Basic.lean`; computable HydrogenDiracEnclosure resolving to its validation namesake; and Spectrum and QuantumInfoBridge collisions.

Both inspector Graph links now send `/#node:` plus `encodeURIComponent` of the complete repository-relative file path, e.g. `PhysProof/Wheeler/Basic.lean`. This preserves exact identity. The sibling receiver prefers exact node ID, full file path or module identity, accepts legacy basenames only when unique, and explicitly reports missing or ambiguous targets. The sender patch alone does not make missing curated nodes appear.

## Improvements grounded in these findings

1. **Evidence passport on every selected node.** Show source revision, artifact generation, declaration kind, local source holes, transitive axiom closure and build/replay receipt as distinct fields. Make unknown a visible state. A click on an axiom should show the shortest recorded dependency chain explaining its effect.
2. **Graph basis and direction as persistent controls.** Offer “module imports”, “declaration references” and “curated conceptual connections”; show direction verbs such as “depends on” and “used by”. Path results should carry the chosen basis, direction, coverage and edge list.
3. **Candidate review queue.** Replace readiness promises with a ranked list of frontier candidates, their exact qualifying dependencies, excluded unknown inputs, statement-review status, prior attempts and source-linked next step. Rank by possible downstream impact separately from estimated proof difficulty.
4. **Proof-state delta view.** Compare two exact source revisions: added/removed declarations, signature changes, local sorry changes, transitive trust changes and scientific interpretation. Retiring an axiom, changing a definition and closing a theorem deserve distinct event verbs and icons.
5. **Progress as several honest ledgers.** Put record history, current source holes, kernel-pure declarations, compiler-trusted results, intentional axioms, empirical constraints and target milestone criteria in separate compact rows. Keep the optimistic visual language, but let completion mean the explicit ledger the reader selected.
6. **Compact mobile inspector.** The public-data phone screenshot repeats “definition”, “a definition” and “def” while the trust section is below the fold. Replace those with one kind badge and a persistent closure badge; tuck empty documentation fields into details. See `phone-inspector.png`.
7. **Accessible dense-graph workflow.** A searchable module outline and keyboard-operable dependency list should remain first-class alongside the canvas. Preserve exact selection in URLs, render a useful no-path state, and include a visible coverage badge so omissions do not look like mathematical isolation.

## Validation and limits

The baseline production smoke was run before edits and passed. It mocks API responses, so it is a structural baseline, not a live data audit. Local source regression suites pass 99 frontier cases and six exact-navigation identities. The fixture Atlas render passes 62/64 checks, with two soft fixture omissions; actual WebGL2 and the explicit no-WebGL fallback are exercised. The edited client also passes all 27 public-payload workspace checks, including actual declaration and module Graph links, WebGL2, mobile controls and no-WebGL fallback. The full public-payload suite passed through three zoom levels, 300 inspector selections, blueprint and book routes, then exited 1 on Puppeteer `Runtime.callFunctionOn: Promise was collected` during book/camera synchronization. That full suite is incomplete, not a pass. A dedicated local Worker on port 8793 passes the complete dashboard structural smoke; the first attempt on default 8787 correctly refused a failed ownership probe and did not test that server. Final command receipts are in `validation.json`.

The glossary change preserves all 630 unrelated entries, regenerates the shared HTML, popup index and documentation, and binds the revised entry to the inspected source commit and SHA-256 source snapshots in `atlas-frontier-review.json`. Generation/determinism and semantic-link checks pass. The full glossary coverage gate fails identically before and after: 249 hard findings and 346 advisory findings. There are no new structural errors; this narrow correction does not claim to repair inherited concept-coverage or source-review debt. Existing proof-lineage, blueprint-stage and evidence-flood reviews remain stale, with their changed-source reasons updated naturally by generation.

Normal hooks and signing are retained. The first glossary commit attempt was stopped by gitleaks heuristically treating a public commit hash under `revision_or_access_date` as a credential. The receipt was clarified to say “Git commit <hash>”, its content hash was renewed, and the normal hook was retried without disabling any checks. The dashboard build regenerates an unrelated unified-validation source fingerprint; that local build byproduct is restored and excluded from the submission.

This is a worker branch and reviewable patch, not integration, deployment, a new Lean build, or external kernel acceptance. No Lean files, canonical reports or project status taxonomy were changed. Parent and sibling findings have distinct ownership; this branch implements only the Atlas frontier/wording and exact-path sender corrections.

## Peer review and integration dependency

The source-audit sibling independently ran the 99 frontier and six identity tests and found no remaining blocker in the bounded predicate/link review. Its adversarial orphan-edge findings were repaired before submission. Shaders and the whole binary producer were outside that peer review.

The exact Graph links must land with the sibling live/graph receiver change in `dashboard/src/html/client-app.js`; the baseline receiver cannot decode these complete paths. Both sides agreed on `/#node:` plus encoded repository-relative `PhysProof/.../File.lean`. The named integrator should run the combined sender/receiver test before deployment.

## Reproduction inputs

The public manifest and SHA-256/byte ledger are committed. Raw binary/detail downloads and generated render bundles remain in this preserved worker worktree, ignored to avoid committing redundant payloads. To reconstruct the frontier comparison elsewhere, download `https://physproof.thisness.us/api/atlas/bin/645686e6d597` with `curl --fail --compressed --max-time 30` into `public-atlas/atlas-645686e6d597.bin`, verify the ledger hash, and run `node META/atlas-frontier-truthfulness-2026-11-01/audit-public.mjs`. Full rendering additionally uses the 13 content-addressed detail URLs listed in the retained manifest.
