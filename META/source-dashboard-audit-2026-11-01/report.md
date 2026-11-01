# Source and dashboard audit — 2026-11-01

Author: Codex source-dashboard auditor, with Codex Lean, Atlas, and Live/UX workers.
Investigation: `source-dashboard-audit-2026-11-01`; no session number reserved.

## Assessment

The published Lean source agrees exactly with the audited revision. Several dashboard views nevertheless overstate what that source establishes. The most consequential defects are scientific prose that exceeds its cited theorem, Atlas prerequisite readiness inferred from declaration kind instead of transitive trust, and the curated graph presenting historical/local status as a proof certificate. The Live Pulse also combines unrelated investigations and turns historical closure counts into a percentage of the physics completed.

Repairs are prepared in three isolated worker branches, with targeted regressions. They preserve all Lean statements, axioms, permanent admissions, and the existing work-accounting taxonomy. They are submissions for the named integrator, not a claim that production has been repaired. See `handoff.json` for exact final commits and tests.

This is a comprehensive **source-to-presentation audit**: source inventory and reachability, lexical declarations, tracked claims, trust closure metadata, published bytes, header data, Atlas binaries and prerequisite logic, graph coverage and navigation, scientific narratives, Live attribution, and UI behavior. It is not a new proof of the correctness or physical interpretation of every theorem. No independent full Lean build or selected-kernel replay was performed by this audit. The already-running release acceptance task remains separate.

## Fixed source and evidence

* Source commit: `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`.
* Git tree: `6fe396e1d6f4697a4e88696025889737a698510d`.
* Published application: <https://physproof.thisness.us/>.
* Public API capture: 2026-11-01 22:41:52–22:41:53 UTC; all 11 captured endpoints returned HTTP 200. `public-capture.json` records each URL, size, and SHA-256. Raw responses remain locally under `public/`, excluded from the committed report to avoid copying approximately 15 MB of public stores.
* Full source readback: 22:44:58–22:45:48 UTC. **1,117 of 1,117 files matched byte for byte**, including `PhysProof.lean`. Every path and both hashes are in `source-public-readback.json`.
* Reproduction run: 23:05:02–23:05:59 UTC, again **1,117 of 1,117 matching**; retained in `source-public-readback-rerun.json`. Closing publication metadata at 23:04:43 UTC still identifies the same fixed source; `closing-observation.json` preserves that separate observation.
* Atlas snapshot: `645686e6d597`, generated 19:30:38 UTC; 33,317 declaration entries, 1,116 modules, 13 regions. Binary CRCs and structural dimensions were checked by the Atlas worker.
* Public state and publication metadata identify the same full source commit. The public Progress payload separately reports source dirtiness outside Lean, an unbound successful build exit, no replay receipt, and an old publication receipt. Those are distinct kinds of evidence and must not be collapsed into one green badge.

The audit worktree starts at the fixed fetched source, has its own `.lake`, and does not borrow main's active build artifacts. Main's unrelated dirty records, disabled autosync, other seats' claims, and ongoing acceptance build were preserved. No global startup, closeout, canonical regeneration, merge to main, or deployment was performed.

## Source census and what the numbers mean

| Population | Observed value | Interpretation |
|---|---:|---|
| Project source modules | 1,116 | All reachable from the root import file; root excluded from module count |
| Lean files including root | 1,117 | The complete public-source comparison population |
| Source lines / bytes including root | 642,509 / 33,821,361 | Source inventory, including comments and whitespace |
| Explicit named axioms | 101 | Local declarations; transitive dependency closure is a different quantity |
| Explicit sorry tokens | 40 in 19 files | 8 active gaps and 32 permanent admissions |
| Tracked registry records | 866 | 825 historical done, 32 permanent, 8 open, 1 orphaned |
| Curated graph records | 627 | Selected records; three client synthetic nodes can make a rendered view show 630 |
| Public named lexical declaration index | 32,756 | Contains identifier/scope extraction defects repaired by the scanner branch |
| Corrected named lexical declaration index | 32,771 | 15 previously missed declarations restored; still a lexical index, not the elaborated environment |
| Atlas declaration entries | 33,317 | A different population including local/unnamed entries; does not need to equal the named public index |
| Compiled closure census | 65,745 | Includes generated/private declarations; not a theorem count |
| Header raw tracked closures | 650 | 567 raw source-form genuine + 21 specified + 62 axiom-discharged |
| Confirmed closure totals | Unknown | Five unresolved catalogue identities prevent complete mapping; independent source-to-artifact correspondence is also unestablished |

The source-form closure headline already excludes 158 stale entries, 7 sorry-transitive entries, 7 inhabitation-only entries, and 3 vacuous entries. Of the 567 raw genuine entries, the current compiled mapping reports 500 standard-axiom closures, 62 with nonstandard dependencies, and 5 unresolved identities. “Raw genuine” is a classification residual, not independent kernel certification or scientific validation. The live API correctly leaves the confirmed totals null and labels evidence partially unverified; retain that behavior.

Committed historical reports are not necessarily the live refresh. For example, the base axiom-stratification snapshot has 103 axioms and 616 nodes, while the audited source and live refreshed payload have 101 and 627. Likewise, the older committed module-graph snapshot has 1,045 modules and 2,219 edges; the live import inventory has 1,116 and 2,322. These discrepancies are snapshot lineage debt, not evidence that those live counts are wrong.

Read-only source detectors found no orphan module or actionable extracted-dependency issue in the inspected 3,287 label references; no vacuous `True` declaration/structure or sorry-bearing instance finding; 24 conditional-form and 4 tautological candidates; 30 degenerate-witness mode-B candidates with no critical finding; 5 mode-A candidates; no registry violations; and 37 `native_decide` sites with 29 disclosure findings and no critical finding. These are heuristic results with explicit populations, not a theorem-by-theorem semantic audit.

The signature comparison extracted 32,105 signatures against a 29,350-entry October 25 baseline. It reported seven medium removed-declaration candidates and zero signature-weakening-pattern hits. Five current headers were incomplete and 1,938 current extracted signatures were truncated; the older baseline has 1,890 truncated signatures. It cannot establish blanket preservation of every historical statement. The audit itself edits no Lean source.

## Confirmed presentation defects and repairs

Severity: **P1** can materially mislead a reader about a result, provenance, or proof dependency; repair before the next dashboard release. **P2** damages navigation, attribution, or audit reliability. **P3** is presentation/performance refinement. This is a priority order, not a security classification.

| ID | Priority | Finding and concrete evidence | Repair / disposition |
|---|---|---|---|
| A01 | P1 | Atlas `computeFrontier` treated DEF/STRUCTURE/INSTANCE/OPAQUE/OTHER as pure even when prerequisite `TRST` was non-pure. 51 of 116 advertised candidates have such a direct internal prerequisite. | Require known kernel-pure closure for recorded direct internal dependencies and fail closed on missing/malformed evidence. At this snapshot, candidate count becomes 65. This does not enumerate all mathematical prerequisites or promise feasibility. |
| A02 | P1 | Graph “proven” meant only done + zero local sorry + zero local axioms. Sixteen such mapped modules have nonstandard transitive closure (9 project-axiom and 7 compiler/native categories). | Display local-source facts explicitly. Imported assumptions require separate evidence. Preserve underlying record statuses. |
| A03 | P1 | Phase bars called mapped records “complete”; THE PRIZE displayed 10/10. Live Pulse calculated 99% of the path from Brainfuck to Yang–Mills from 650 closures and a registry total of 9. | Label phase bars as mapped-record accounting. Remove scientific completion percentages from Pulse. |
| A04 | P1 | The pathfinder fabricated `[from,to]` when BFS returned no route and replaced missing endpoints with arbitrary first/last nodes. It tried reverse/undirected links while describing a formal dependency route. | Preserve missing/disconnected results. State curated conceptual edge type and traversal direction; show actual edge arrows. |
| A05 | P1 | Static Tsirelson narrative claimed the universal quantum bound `S ≤ 2√2` was proved. `BellTheorem.lean:381` proves a numerical identity and comparison, without quantifying over states/operators. | Replace with the actual arithmetic theorem scope. |
| A06 | P1 | Static Bekenstein narrative claimed the physical entropy bound was fully proved. `bekenstein_constrains_spectrum` unfolds an assumed bound; the source explicitly says physical realizability is absent from its type. | Describe conditional/model inequalities and their explicit premises. |
| A07 | P1 | Static Kolmogorov narrative reported `K(hasGap) ≤ 95 bits/characters`. `K_hasGap_bounded` counts 29 top-level AST nodes ≤95; the flat program has 102 instructions. | Use AST-node units and state that this declaration is not a Kolmogorov-complexity bound. |
| A08 | P1 | Yang–Mills phase prose gave a stronger simplified type and said the unconditional companion remained sorry. Current source packages premises in the conditional theorem and invokes an explicit construction axiom in its companion. | Explain specification versus axiom discharge; retain the unproved construction/action-identification obligations. |
| A09 | P2 | Live Pulse ignored its already-filtered arguments and read the global event ring. A two-investigation fixture produced “2 proofs this session” for a one-event selection. A session-end event could yield “Session active.” | Use filtered events, show attribution/date, and describe recorded events without inferring liveness. |
| A10 | P2 | Lighthouse selected the latest historical success and said “Proved” an opaque `BoseFockSpace`; the source record itself says it was already sorry-free and not a sorry closure. | Present historical success records as dated research history, with file identity and evidence caveat. |
| A11 | P2 | Atlas linked to graph by basename. Across 1,116 modules, 497 links had no target and five resolved to the wrong file. Examples: Wheeler/Basic → UnboundedOperator/Basic; CyclicUniverse/Spectrum → UnboundedOperator/Spectrum. | Encode the full file path. Resolver uses exact IDs/file paths; legacy short names resolve only when unique, otherwise show choice/missing state. |
| A12 | P2 | Curated graph represents 617 of 1,116 source modules (499 omitted); only 1,501 of 2,322 import edges have mapped endpoints (821 omitted). Coverage was implicit. | Add dynamic module/import coverage and an Atlas link. “Eligible for overlay” does not claim every edge is visible under every filter. |
| A13 | P2 | Named declaration scanner truncated 149 Unicode names and 4 question-mark suffixes, mishandled two universe-suffix dots, omitted 15 declarations, and misqualified scopes after `mutual`/noncomputable sections. | Pinned-grammar lexical repair. Final delta: 155 spelling corrections, 442 namespace-prefix corrections, 587 distinct changed rows, 15 additions, zero removals. Corpus diff and fixtures retained by scanner worker. |
| A14 | P2 | Static “what remains” text referenced six GUT holes, one BF hole, one information hole, and old named spectral blockers. | Remove unmaintained live-count assertions; describe scientific scope and link current declarations/evidence. |
| A15 | P2 | Prose source links seeded uniqueness from an incomplete basename map. Before the full declaration index loaded, ambiguous `PortChecks.lean`, `Model.lean`, `HydrogenDiracEnclosure.lean`, and `PhysProof.lean` could choose one of several source files. | Resolve bare names only against the complete declaration file inventory, cache by index identity, and preserve explicit-path links. Test delayed readiness, duplicate basenames, and index refresh. |

The comment-parser investigation initially suggested 29 Vericoding exports were inside a nested comment. That provisional finding was **retracted**: the pinned Lean 4.36 parser's handling of `/-/--` makes those exports real declarations. The corrected scanner mirrors that behavior. There is no ghost-declaration finding for those 29 exports.

A bounded review of adjacent phase tabs also removed unsupported implications: a Landauer cost for every gate, asymptotic freedom establishing continuum existence, formal physical/computational indistinguishability, GUT history asserted as established cosmology, and a verified physical self-referential fixed point. These are interpretations or research motivations, not results supplied by the cited declarations. Peer review also prompted a phone permalink regression and a route-arrow test where an excluded simulation edge pointed opposite the eligible route.

## What is already accurate

The header's broad accounting and several newer evidence surfaces are substantially more careful than the graph's older prose. Direct regenerated comparisons agree on raw closures, active/open/attackable counts, axiom strata, six pillar verdicts, graph metrics, benchmark rows, source markers, literature references, and heartbeat totals. The header coverage contract includes all 24 defined labels.

The benchmark ledger has 365 records: 358 pass, 6 flagged, and 1 unscored. The regenerated record-list hash matches the public list. This establishes agreement with registered comparisons, not external replication of each empirical datum. The “derived” count is 2,389 source-name markers across 139 of 142 files, not an independent review count. Energy is explicitly an unmetered scenario; it is not measured energy consumption. Trust weights are accounting conventions, not probabilities.

The Progress surface correctly distinguishes the latest authored account (s1025) from scientific evidence and says review needs updating. Live telemetry can mention s1026 without creating an authored account. The continuity endpoint openly reports 1,668 omitted events and 22 warnings. Preserve these disclosures. Historical s1025 prose mentioning all 103 original axioms is a dated author statement; append an evidence-linked follow-up for today's 101 rather than silently rewriting history.

## Remaining evidence and instrument gaps

1. **Full freshness gate is not green.** `check-dashboard-freshness.py --tier full` exited 2: 21 rows OK, 5 inconclusive, 1 instrument row, and 3 instrument failures. No stale/fidelity/regression verdict was returned, but that is not a pass. This private checkout has no shipped-payload receipt, compiled `.ilean` closure, pure census sibling, or bound build receipt. Matrix generation failed and blocked fresh Roadmap generation. Checkout mtimes also trigger “tree moved” diagnostics; the independent all-file hash comparison shows the Lean bytes matched. Exact JSON and output are retained.
2. **Build status has multiple meanings.** The header says clean while Progress labels an exit-0 receipt partial/unbound. That is a scope inconsistency to resolve through a common evidence contract, not evidence of a failed compilation. Require exact source/artifact binding and separate full build, replay, selected kernels, and publication readback.
3. **Statement validation is heuristic.** `.statement-validation.json` calls all eight open records VALID through a no-pattern fallback. Source comments already document serious statement debt: the horizontal-lift existence/uniqueness pair in Connection is jointly unsatisfiable, and `self_verification_chain` in Soundness has a degenerate interpretation. A no-flag scan must not masquerade as expert statement validation. Separate `scan: no flags`, reviewed premises, concrete inhabitation, counterexample controls, and reviewer evidence. No theorem statement was weakened or silently “fixed” here.
4. **Audit scripts can mutate despite their name.** `classify-proof-kind.py --no-write` still writes `.proof-kind-summary.json`, and prerequisite refresh can mutate reports. The Lean auditor avoided invoking it as a read-only scan. Fix this interface in a separately claimed tool change; until then run only in isolated scratch state and record output scope.
5. **Pending acceptance is independent.** The named release task is rebuilding the exact source and gathering selected-kernel evidence. This audit neither reuses its unfinished output as a certificate nor launches a competing heavy replay. Final release assertions await that task's completed receipt and the integrator's final gate.
6. **Scientific prose needs a wider source ledger.** The three concrete theorem overclaims above are repaired. Remaining authored empirical interpretations in `NARRATIVE_CLAIMS` were not independently re-researched against every paper. Keep them attributed and scoped; move them to reviewed structured data rather than expanding a hand-maintained JavaScript essay.

## UX and feature proposals

The cream/green palette, restrained serif headings, source inspection, and Atlas spatial overview give PhysProof a distinctive scholarly character. Keep them. The main design problem is hierarchy: dense header chips, narrative banners, graph controls, and multiple Live panels compete before the reader knows what question each answers. Font sizes as small as 7–10 px in graph labels/details exacerbate that density. The solution is clearer reading paths and progressive disclosure, not more badges.

The Atlas phone inspection gives a concrete example: one selection repeats “definition,” “a definition,” and “def” in its header, while the transitive trust section is below the fold. Replace those with one declaration-kind label and a persistent closure/evidence affordance. Move empty docstring/gloss placeholders into a compact optional details row. Keep the source and evidence controls reachable without scrolling through redundant metadata.

### Recommended direction: an Observatory with a Research desk

The interactive proposal has two complementary views. **Observatory** is the default orientation: a compact revision/evidence strip, three inventory facts, and question-led entry points. **Research desk** is the deeper working view: a selected scientific question, Claim/Evidence/Next check, and a shared inspector. Both retain PhysProof's palette and typography. The mockup uses the audited snapshot, has working local controls, and is a design proposal rather than a deployed app.

| Proposal | Reader benefit | Concrete acceptance condition | Priority |
|---|---|---|---|
| Common evidence inspector | Every count/claim has the same route to source, assumptions, receipt, and age | Clicking any headline exposes population, formula, exact revision, data timestamp, unknowns, and source link; no inferred certification | Next |
| Stable scientific identity | Atlas, graph, search, source, and history refer to the same declaration/module | Full Lean name + module path + source revision; duplicate short names never resolve silently; IDs survive label changes | Next |
| Visible map layers | Readers can tell conceptual dependency, source import, declaration reference, and axiom closure apart | Layer switch changes edges and its legend; show population/omissions and direction; no path is invented | Next |
| Axiom impact explorer | Ask “what depends on this assumption?” or “which assumptions support this claim?” | Compute the dependency slice from pinned closure data, label source vs compiled evidence, and expose unknowns; removing an assumption is a hypothetical filter, never a new proof | Next |
| Revision comparison | Understand real progress when counts go down or declarations move | Diff statements, assumptions, classifications, and build/review receipts; show deletions/renames separately from proved closures | Next |
| Review queue | Prioritize evidence gaps rather than flashy activity | List unresolved identities, changed statements, stale source reviews, flagged benchmarks, and missing replay; every row has an owner/next check/evidence link | Next |
| Focused Live journal | Follow a person/investigation without telemetry impersonating authored work | One filter drives Pulse, feed and detail; attributed/inferred/unassigned remain distinct; recent host process observation has a time and never upgrades proof status | Next |
| Progressive header | Orient a visitor without a wall of metrics | Keep source revision/evidence and core inventory visible; put graph spectra/compression/energy/tool diagnostics in an expandable diagnostics area | Next |
| Reading modes | Serve visitors and working researchers without duplicate truth | Visitor wording and researcher detail use one data contract; preferences only alter density and disclosure | Later |
| Source-linked “next check” cards | Turn curiosity into an inspectable research question | Pair a stated goal with exact premises, a nondegenerate witness/control, known attempts, and remaining gap; candidate rank never promises a proof | Later |
| Accessible graph alternative | Make the map usable by keyboard, screen readers, and small screens | Searchable/list navigation with the same IDs and evidence; ≥44 px touch targets; readable detail text; reduced-motion cascade and no color-only status | Next |

Avoid ranking progress by percent of the Clay problem or treating global count growth as scientific advancement. Useful visual progress can instead show discharged named assumptions, strengthened statements, completed evidence checks, and new reusable dependency slices, each tied to an exact revision.

### Performance changes worth measuring

The captured continuity payload is 3,132,464 uncompressed bytes. It is served with `no-store` and polled about once per minute; the client rebuilds a digest of 3,104 archived events after receiving a new object. Add a content ETag, an incremental cursor or summary-first endpoint, and event-window pagination. Then skip rendering when the semantic revision is unchanged. Measure transferred bytes, parse time, long tasks, and preserved scroll/focus on a 30-minute unchanged session.

The heartbeat payload is 3,353,031 uncompressed bytes, but it **already has ETag revalidation**; do not claim it necessarily retransfers that body on every poll. The remaining opportunity is to avoid reparsing cached bodies and rerendering unchanged history. Defer full heartbeat/art markup until the reader opens it, and retain only lightweight summaries in the initial Live view.

Expose exhausted mixed-state retries as a quiet visible stale-data notice rather than console output alone; add bounded fetch timeouts and cancellation on navigation. A unified revision manifest across state, intelligence, progress, continuity, and Atlas would allow atomic reader updates and prevent reassuring but incompatible snapshots.

Before broad refactoring, measure a production-like payload. The current client template is approximately 19,000 lines and mixes scientific copy, graph math, rendering, navigation, and polling. Extract the evidence model, identity resolver, graph operations, and Live selectors as pure modules with adversarial tests; keep source semantics outside presentation code. The new targeted tests demonstrate why a green generic smoke suite alone did not catch these meaning errors.

## Validation and reproduction

Baseline `make test-dashboard` passed; log retained as `dashboard-tests-baseline.log`. That verifies the preexisting contracts, not absence of semantic defects. Workers add fixtures for the actual failure modes and run their affected syntax, unit, render/build and smoke checks. Exact final results live in their evidence directories and `handoff.json`.

The Atlas worker's complete public-payload render did **not** finish: after exercising zoom levels, 300 selections, blueprint, and book routes, Puppeteer reported “Promise was collected” during book/camera synchronization. The narrower public-payload workspace suite passed all 27 checks, including changed navigation controls, WebGL2, mobile controls and explicit fallback. Its fixture render passed 62 checks with two documented soft omissions. The full glossary coverage gate also remains non-green: 249 hard and 346 advisory findings, identical before and after the single-entry correction. Generation/determinism and semantic-link checks pass. These limits remain open; neither a narrower passing test nor inherited failure establishes a fully green release.

To reproduce the byte comparison from the pinned checkout:

```sh
python3 META/source-dashboard-audit-2026-11-01/readback-source.py \
  --url https://physproof.thisness.us \
  --output META/source-dashboard-audit-2026-11-01/source-public-readback-rerun.json
```

The retained original receipt was produced with equivalent bounded concurrent HTTP reads. The reusable script's path population was checked against that receipt, then the complete script was run successfully: all 1,117 files matched again. It uses the original curl transport because the server rejected Python's default urllib client with HTTP 403. A later rerun compares current public bytes with that checkout and may differ if publication has advanced.

The original full freshness invocation was:

```sh
PHYSPROOF_AGENT='Codex source-dashboard auditor' \
PHYSPROOF_INVESTIGATION_ID=source-dashboard-audit-2026-11-01 \
PHYSPROOF_COORDINATION_ROLE=worker LAKE_NO_EMIT=1 \
python3 scripts/check-dashboard-freshness.py --tier full \
  --url https://physproof.thisness.us \
  --json META/source-dashboard-audit-2026-11-01/freshness.json \
  --jobs 2 --producer-timeout 180 --lock-wait 1
```

Captured screenshots show Graph, Live, and Atlas at the audited public state. The proposal was rendered at desktop and 360-pixel content widths; its evidence inspector, variant switch, question selection, and evidence tabs were exercised, with no browser error/warning logs observed. These are browser observations, not an accessibility certification or a cross-device performance benchmark.

## Integration boundary

Land only reviewed fixed worker SHAs through the existing registry. Regenerate the named declaration index with the scanner repair. Run the combined dashboard contracts and browser smoke against the assembled client and regenerated payloads, including Atlas-to-Graph navigation. Retain the exact-source Lean acceptance receipt independently; no Lean change is introduced by these repairs. Deploy code and publish data through the named integrator, then reread public source/manifest/index, exercise corrected states, and run the final freshness gate from the publishing checkout with its complete evidence. Only that last readback can establish that users receive the corrections.
