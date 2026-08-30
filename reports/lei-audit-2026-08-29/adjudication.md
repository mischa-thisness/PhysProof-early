# LEI audit — adjudication (session 889)

The orchestrator's independent re-verification of every finding the synthesis
cites by name, plus the anchor/ordering verdicts from `lei-audit.py --merge`.
A finding enters `META/lei-audit-2026-08-29.md` only with a CONFIRMED verdict
here; rejected findings are listed in their own section (the papers-accuracy
audit precedent: an audit that only confirms its agents is not an audit).

Verdict key: **CONFIRMED** (re-read at source, evidence command shown) ·
**PARTLY** (true with a correction) · **REJECTED** (not true as stated) ·
**UNCHECKED** (not re-verified; must not be cited as fact).

## D2 — docs (13/13 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `docs/PILLAR-COMPLETION-CRITERIA.md:76` names `weighted_stepFun_L2_convergence` "top retirement candidate (upstream PR)" although it is kernel-refuted; `docs/pillar-criteria.json:125` (the declared source of truth) says the same | **CONFIRMED** | `sed -n 76p`; `grep -n weighted_stepFun docs/pillar-criteria.json` → :125; `.refuted-axioms.json` lists it |
| `POST-PUBLICATION-PLAN` depends on a `/cite/{sha}` endpoint with no handler | **CONFIRMED** | `grep -n cite dashboard/src/index.js dashboard/src/api/routes.js` → no hits |
| `PARALLEL-SESSIONS:31` "bare `make parallel` defaults to 12" vs Makefile | **CONFIRMED** | `Makefile:316` `$(or $(AGENTS),6)` |
| CLAUDE.md says "Twelve" companion papers (l.69) and "The eleven companion papers" (l.188) | **CONFIRMED** | `grep -n` both lines |
| CLAUDE.md "the five core principles" (l.150) above six numbered principles | **CONFIRMED** | principles 1–6 at l.84–118 |
| `PROTOCOLS.md:210` "proof-kind modal with five bucket cards" (six kinds since s888) | **CONFIRMED** | `grep -n "five bucket cards" PROTOCOLS.md` |
| `ARCHITECTURE.md` directory tree omits `CategoryTheory/ Combinatorics/ Mathlib/ Util/ Wheeler/` | **CONFIRMED** | all five exist under `PhysProof/`; zero mentions in the tree |
| "184 experiments (now 261)" | **CONFIRMED (live)** | `data/experiment-benchmark.json` stats: 261 experiments / 71 files — regenerated this session by the second seat; AUTO-STATE markers still say 235/68 until `make end` |
| `PARALLEL-SESSIONS` template "try 2-3 strategies, then move on" vs PROTOCOLS ≥ 5 attempts | **CONFIRMED** | `docs/PARALLEL-SESSIONS.md:93` vs `PROTOCOLS.md:107` |

Anchors (from the rater's summary; the merge computes the official deltas):
`QUANTUM-GRAVITY-ROADMAP` 88/84/80 vs target 80/85/85 → held (+8/−1/−5);
`PILLAR-COMPLETION-CRITERIA` 60/58/40 vs target 40/35/25 → **missed by
generosity** (+20/+23/+15). Orchestrator's reading after re-reading the doc
with the rater's notes: the rater is closer than the target on educational
value (the pillar criteria do teach the "named visibility" rule) and the
target was set on staleness alone; legibility 60 is defensible for the
verification-commands section. Verdict: the anchor *target* was too low on E,
the rater's L is generous; one miss, rater retained.

Rubric misfires the rater reported (kept for the report's "what this does not
measure"): `would_reread` conflates must-read with would-choose-to;
`insider_density` scores CLAUDE.md and PILLAR identically at 0 though jargon is
the point of one and a symptom in the other; `stale_findings` cannot see a
true-looking sentence contradicted elsewhere in the repo — the failure mode
that matters most for the agent reader.

## D1 — docs (13/13 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `docs/QUICKSTART.md` carries hand-written counts outside AUTO-STATE (l.13 "176 benchmark theorems", "20 focused reference docs"; l.102 "306 session journals", "Two paper sources") | **CONFIRMED** | `grep -c AUTO-STATE docs/QUICKSTART.md` → 0; live: 235 experiments / 44 docs / 889 journals / 12 papers |
| `make axiom-stratification` (`PILLAR-COMPLETION-CRITERIA.md:200`) is not a Makefile target | **CONFIRMED** | `grep -n '^axiom-stratification:' Makefile` → none |
| `AXIOM-DISCHARGE-PROTOCOL.md` Step 1 / Tier 1 point at sections that moved | **CONFIRMED** | pointers name PROTOCOLS sections that now live under different headings (checked by heading grep) |
| `DASHBOARD-GLOSSARY.md` bootstrap entry contradicts itself inside one entry | **CONFIRMED** | same-entry "95-character" vs "102-instruction" (`grep -n '95-char\|102-inst' docs/DASHBOARD-GLOSSARY.md`) |
| `FRONTIER-RESEARCH.md` still calls `stepApprox_convergence` an "ARCHITECTURAL BLOCKER" | **CONFIRMED** | `private theorem stepApprox_convergence` proved at `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:3096` |
| `docs/pillar-criteria.json` has six pillars (incl. `quantum-cyclic-universe`) while the markdown mirror has five | **CONFIRMED** | `python3 -c "import json;print(list(json.load(open('docs/pillar-criteria.json'))['pillars']))"` → awareness, bootstrap, yang-mills, gup, riemann, quantum-cyclic-universe |

Anchors: `QUANTUM-GRAVITY-ROADMAP` 90/88/76 (held on L/E, −9 on I);
`PILLAR-COMPLETION-CRITERIA` 58/77/46 vs 40/35/25 — same-direction miss as D2/D3/D4 (see the consensus rule below).

## D3 — docs (12/12 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `CONTRIBUTING.md:140` `make progress` and `:143` `make join-discord` are not Makefile targets | **CONFIRMED** | `grep -nE '^(progress\|join-discord):' Makefile` → none |
| `CONTRIBUTING.md:134` "read sections as needed, not cover-to-cover" contradicts CLAUDE.md's MANDATORY read-all contract (l.156) | **CONFIRMED** | both lines quoted verbatim |
| `CONTRIBUTING.md:63` "≥ 200k tokens" floor vs `EFFORT-PROTOCOL.md:55` per-tier quotas (s713 fix) | **CONFIRMED** | l.55 reads "≥ the difficulty tier's expected spend … (s713 fix …)" |
| README l.7 "four honest-count kinds" vs the six-kind AUTO-STATE cell at l.177 | **CONFIRMED** | `sed -n 7p README.md` |
| README l.154 "Six papers are published" vs twelve | **CONFIRMED** | `grep -n 'Six papers' README.md` → 154 |
| README l.374 ASCII tree "14 test files" vs 68 `Validation/` files | **CONFIRMED** | `sed -n 374p README.md` |
| README l.544 hand-written "28.7 %" coverage vs the AUTO-STATE 40.0 % at l.179 | **CONFIRMED** | `grep -no '[0-9.]*%' README.md` at 179 / 544 |
| `AUDIT-PROTOCOL.md:8` "five detectors" vs `.honesty-self-test.json` `detectors_total` 10; l.100 "runs all four" under an eight-row table | **CONFIRMED** | `grep -no 'five detectors\|runs all four' docs/AUDIT-PROTOCOL.md` → 8, 100 |
| `PILLAR-COMPLETION-CRITERIA.md:148` "69 axioms at level L5" (live 1), l.155 "currently 2.35", l.172 "184 experiments across 5 physics domains" (live 235 / 7) | **CONFIRMED** (text); the live 2.11 trust figure the rater quoted is **UNCHECKED** | `sed -n '148p;155p;172p'`; README AUTO-STATE `L5 1` |
| `PROOF-PATTERNS.md:54` and `TRIANGLE-PATTERN.md:37,51,215` cite `InformationThermodynamics/Triangle.lean`, renamed `ThermoTriangle.lean` | **CONFIRMED** | `ls PhysProof/Foundations/InformationThermodynamics/ \| grep -i triangle` → `ThermoTriangle.lean` only |
| `TRIANGLE-PATTERN.md:194` "the four Wightman axioms" vs the project's seven-field structure | **PARTLY** | the sentence is a textbook idiom (W0–W3), not a count of the Lean structure; a trust cost, not an error |
| `RIGOR-DETECTORS.md` says "nine" in the title and l.41 but "runs all eleven" at l.320 | **PARTLY** | "nine" at l.1/41/275/294 confirmed; no "all eleven" at l.320 (`grep -n eleven` → l.210 "eleven theorems" only). The nine-vs-eleven detector count discrepancy is real elsewhere (the s853 additions) but the cited line is not |
| `@[implemented_by bfRunImplFast]` with no agreement theorem (`Interpreter.lean:459-460`) | **CONFIRMED** | `attribute [implemented_by bfRunImplFast] bfRun` at :459 |
| `WORKFLOW-MAP.md` line pointers wrong (`start-session.sh:47–65` at l.102/250, `:103` at l.251); l.266 "Stop signals = budget, regime=LAND" re-lists a retired stop signal | **CONFIRMED** | phantom-session guard is at `scripts/start-session.sh:87-96`; l.266 quoted |
| `BRIEFING-SYSTEM.md:204` "60 `##` section" vs l.292 "58 `##` section" | **CONFIRMED** | `grep -no '\b\(58\|60\)\b[^.]\{0,30\}section' docs/BRIEFING-SYSTEM.md` |
| `QUANTUM-GRAVITY-ROADMAP.md:33` SpinNetwork sorry count stale | **PARTLY** | `SpinNetwork.lean` has zero sorry tokens outside `assert_no_sorry` guards and zero open `.sorry-db` entries, so any nonzero count on l.33 is stale; the rater's "6 → 2" figures could not be located verbatim on that line |

Anchors: `QUANTUM-GRAVITY-ROADMAP` 90/90/72 (I −13); `PILLAR-COMPLETION-CRITERIA` 80/76/50 — the most generous of the four docs raters on PILLAR (+40/+41/+25).

## D4 — docs (12/12 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `DIRECTIVES.md:19` "Last updated … s837" while an s840 entry exists (l.107); the s837 `horizontalLift_ode_*` retirement entry is overridden by s840's deletion with no SUPERSEDED tag | **CONFIRMED** | `sed -n 19p DIRECTIVES.md`; `grep -n s840 DIRECTIVES.md` → 107, 119; SUPERSEDED tags exist only on pre-s310 entries (193, 212, 254, 279) |
| `ROADMAP.md:3` points at `.planning/` (absent); l.68 calls `SheafOfSorries.lean` a "five-axiom skeleton" (2 `axiom`s today); l.115 "five honest-count detectors" | **CONFIRMED** | `ls -d .planning` → absent; `grep -c '^axiom' …/SheafOfSorries.lean` → 2 |
| `AUTONOMOUS-GOVERNANCE.md:251` "still one Claude session at a time" — false today (two seats live this session) | **CONFIRMED** | l.251 quoted; `ListAgents` shows the peer seat |
| `EFFORT-PROTOCOL.md:95-97` "Exhausted means escalate, never exclude" vs l.273-275 "auto-excluded from the plan" | **CONFIRMED** | both quoted verbatim |
| `MATHLIB-BLOCKERS-REPORT.md:16` s273 banner "0 open, 2 stuck" vs 7 open / 0 stuck | **CONFIRMED** | l.16 quoted; `.sorry-db` open 7 |
| `PITCHES.md:27-29` five buckets (six since s888); l.112 "seven published papers"; l.125 the `counts:stuck` marker sits in a sentence about permanent-by-design admissions | **CONFIRMED** | all three lines quoted |
| `SESSION-PROTOCOL.md:50, 229, 231` "auto-stops on regime=LAND", l.254 "5h usage >= 85 %" vs `DIRECTIVES.md:44-51` "Regime=LAND is informational … never a true LAND signal" | **CONFIRMED** | both files quoted |
| `UPSTREAM-STRATEGY.md:52-57` names `horizontalLift_ode_existence` as the Layer-7 retirement route; the pair was deleted in s840 | **CONFIRMED** | the name survives only in comments (`Connection.lean:610, 972` "The historical pair …") |
| `YANG-MILLS-CONSTRUCTION.md:100` lists `weighted_stepFun_L2_convergence` as a lemma to prove; it is kernel-refuted (s800) | **CONFIRMED** | `.refuted-axioms.json` entry `weighted_stepFun_L2_convergence_refuted (s800 …)` |
| `PILLAR-COMPLETION-CRITERIA.md:122` "Track A — Mathlib upstream campaign" uses the vocabulary the charter retired | **CONFIRMED** | l.122 quoted |

Anchors: `QUANTUM-GRAVITY-ROADMAP` 90/92/78 (held); `PILLAR-COMPLETION-CRITERIA` 60/75/45 (+20/+40/+20).

**Docs anchor verdict across D1–D4.** All four raters scored `PILLAR-COMPLETION-CRITERIA` above target on every axis (L +18…+40, E +23…+42, I +15…+25). Under the plain s438 rule every docs rater would carry one miss; under the consensus rule added to `merge()` this session (all raters, same axis, same direction ⇒ the *target* is the outlier) the PILLAR target is revised to the rater consensus and no docs rater is charged. The orchestrator's own re-read agrees: the target was set on staleness alone, and staleness is a navigability defect, not a legibility or educational one — the doc's "named visibility" criterion (l.13–18) is a genuinely transferable rule.

## L1 — lean (21/21 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `PVMIntegration.lean` header (NARRATIVE l.45-47: "The remaining sorry … irreducible analytical bottleneck", `auditDate: 2026-04-04`) describes a state the body overturns — `weighted_stepFun_L2_convergence_refuted` at l.2252 | **CONFIRMED** | `sed -n 37,48p`, `grep -n auditDate`, `grep -n _refuted` |
| `PVMIntegration.lean` PLAIN (l.51) "staircase settles onto the true smooth curve" glosses precisely the convergence the file refutes for bounded measurable f | **CONFIRMED** (judgment upheld on re-read) | l.51 quoted; the refutation docstring l.2413-2436 |
| `Sun.lean` PLAIN (l.49) and SVG caption (l.66 "sunlight ≪ needed") say sunlight falls short, while the headline theorem (l.207-208) proves `biosphereNeuronalRate < sunLandauerRate ∧ biosphereInfo < sunBekensteinCapacity` and l.90 says the Sun "dwarfs the biosphere by 19–44 orders of magnitude" | **CONFIRMED** — the PLAIN block glosses a different file's ledger (`SolarComputeSubstrate.lean`) | `sed -n '49p;66p;90p;207,208p'` |
| `PredictionEquivalence.lean` billed as "THE main theorem", with its s204 vacuity history in comments (l.170) and a `breaks:` line (l.76) conceding eigenvalue convergence is deferred | **CONFIRMED** (l.408 pointer not re-located — PARTLY on that line) | l.76, l.170 quoted |
| `Soundness.lean:105-112` REFERENCES carry the auto-enricher's LiDAR-segmentation abstract attached to Carneiro 2024 | **CONFIRMED** | l.106 "UNRELATED papers … (a LiDAR semantic-segmentation …" |
| `FockSpace.lean` body is "50+ sections titled by session and rung" | **PARTLY** | 25 of 45 section headers carry Rung/session ids (`grep -cE '^(/-! ?)?#+ .*(Rung\|session)'`) — the pattern holds, the count is overstated |
| `MatrixMeasurableSpace.lean` is a 56-line shim with an explicit retirement condition | **CONFIRMED** | l.21-29 |

Instrument finding surfaced by L1 (recorded in `META/lei-audit-2026-08-29.md` § detector bugs): the mechanical `exposition_line` credits the `---` body line of the `@dashboard` block (l.23 in both `PVMIntegration.lean` and `FundamentalConstantsTest.lean`) as the first exposition, although in Validation files the `@experiment` YAML runs to l.116 before any prose. The proxy is optimistic for every file with `@experiment` blocks.

Anchors: `Core.lean` 91/74/66 vs 80/85/80 (I −14); `HonestGaps.lean` 90/90/66 vs 75/80/85 (+15/+10/−19); `PVMIntegration.lean` 47/56/92 vs 45/50/35 (I **+57** — the rater's argument: a false axiom with dozens of carriers is the most interesting thing in the shard; the target scored the header's dullness, not the body's reversal). See the consensus verdict under L4.

## L2 — lean (21/21 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `SOConnectivity.lean` header (l.85-102) describes a Cayley-transform route while `so_connected` is proved by Givens via `so_joined_all` (l.473, used l.672/685); `private axiom psu_simple_axiom` (l.2776); l.3338 explains `assert_no_sorry` passes because it "rejects only sorryAx" | **CONFIRMED** | all four lines quoted |
| `PVMIntegrationAxiomAudit.lean` mechanical `docstring_coverage = 0` is a false negative (the file has no real declarations) | **CONFIRMED** — instrument bug | `.lei-audit.json` raw 0.0 over ≤ 1 declaration; coverage over fewer than 3 declarations should be null (the `exposition-channel.py` `MIN_DECLS = 3` rule) |
| `GapCorrectnessStructureNative.lean` header says "~47 native_decide proofs" (l.17, l.100) while TRUST BASE says "All 12 sites" (l.68) | **CONFIRMED** | three lines quoted |
| `BenincasaDowkerAction.lean:314-315` `bdAction_continuum_limit := BDActionContinuumLimitHolds.placeholder` — an axiom under a theorem's name | **CONFIRMED** | quoted |
| `BenincasaDowkerAction.lean:10` diffRationale "still says 'True placeholder'" | **REJECTED** | l.10 reads "Medium. Definitions use existing CausalSet infrastructure …"; `grep -n 'True placeholder'` → none |
| `DensityOperator.lean:107-108` REFERENCES attach a 2018 review abstract (arXiv 1805.10311) to von Neumann 1932 | **CONFIRMED** | quoted |
| `theorem strongSubadditivity := strongSubadditivity_axiom t` axiom-discharge shape | **PARTLY** | `axiom strongSubadditivity_axiom` at l.1090 and "follows via `strongSubadditivity_axiom`" at l.1113 confirmed; the named theorems are `strongSubadditivity_iff_conditionalEntropy_mono` (l.974) and `strongSubadditivity_MState` (l.1022) — the discharge is real, the quoted one-liner is a paraphrase |
| `SymMapDescent.lean:62` PLAIN "two genuinely different rows never collapse to the same bag" describes the wrong map (the theorem, l.368-371, is `symMap a = 0 → mk a = 0`: the *descent* is injective; rows that differ by a permutation do collapse — that is what a bag is) | **CONFIRMED** | l.62 verbatim; theorem statement quoted |
| `ContinuumLimit.lean` NARRATIVE (l.147-149) "the single remaining sorry: the theorem `yang_mills_continuum_limit` itself" — that theorem carries no sorry | **CONFIRMED** | `.sorry-db` status `done` for `theorem yang_mills_continuum_limit`; no `sorry` in l.276-300; the open sorry is `yang_mills_continuum_limit_unconditional` (l.328) |
| `YangMills2D.lean` spectrum, Casimir and mass gap are *definitions* (l.174, 242, 321); `massGap_2D_SU2_pos` (l.336) is positivity of `g²·N/2` | **CONFIRMED** | quoted |
| `SpectralGapUndecidability.lean` dashboard "4 open sorrys" (l.11) vs NARRATIVE "three open sorrys" (l.217) vs `integrity: 0 / findings: 2 / contagion: 2`; `finite_lattice_gap_decidable := finite_lattice_gap_decidable_axiom` (l.1212-1215) | **CONFIRMED** | all quoted |
| `QuantumAlgorithmBenchmarksTest.lean:455-456` prose "quantum search is Θ(√N), and no quantum algorithm can do unstructured search in o(√N) queries" over a rational-interval theorem | **PARTLY** | the prose is verbatim; the theorem it decorates (`grover_sub_optimal_iterations_falsified`, l.457) was not re-derived |

Anchors: `Core.lean` 92/87/60 vs 80/85/80 (L +12, I −20); `HonestGaps.lean` 78/88/63 (I −22).

## L3 — lean (22/22 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `ItFromBit.lean` comment at l.341-344 contradicts the kernel-checked lock at l.357-363 | **CONFIRMED** | both ranges read; the comment describes the pre-lock state |
| `UltimateLaptop.lean` `lloyd_coefficient_in_tetrahedron`: name and docstring promise a coefficient identity, the statement is a disjunction over publication years | **CONFIRMED** | statement read at source |
| `JacobsonDerivation.lean` cites DOI `10.1103/physrevlett.103.209903` (an erratum record) for the 1995 paper | **CONFIRMED** | `grep -n 209903` |
| `LatticeGaugeTheory.lean` REFERENCES carry an MNRAS open-access DOI on a lattice-gauge citation (auto-enricher) | **CONFIRMED** | `grep -n mnras` |
| `LatticeGaugeTheory.lean` gauge-invariance proof is built on a lattice-site type that is not a lattice site | **PARTLY** | the rater's structural reading; not re-derived by the orchestrator |
| `LanguageOfThoughtTest.lean` `uncertainty: 0` on a self-measurement | **UNCHECKED** | not re-verified; must not be cited as fact |
| `Noether.lean` header carries a "Research by Gemini" block and a vestigial gauge section | **CONFIRMED** | `grep -n 'Research by Gemini'` |
| `DimensionalEmergence.lean` / `SymmetryBreaking.lean` name famous results via opaque-Prop / placeholder-axiom / theorem triples (Elitzur, FMS) | **CONFIRMED** (pattern) | `grep -n placeholder` in both files |

Anchors: `Core.lean` 92/90/52 (I −28); `ItFromBit.lean` 86/88/66 vs 70/75/85 (L +16, E +13, I −19).

## L4 — lean (22/22 rated, 0 UNCHECKABLE)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `SpectralTheorem.lean` header: "## Research by Gemini … in your PVMBridge.lean" (l.34-36); Main results list "`spectral_theorem` — DELETED s797" (l.47); yet PLAIN (l.83-86, confidence 71) says "This file proves a quantum observable works the same way … T = ∫ λ dE(λ)" | **CONFIRMED** — the PLAIN block glosses a theorem the same header says was deleted | three ranges quoted |
| `NeuralApproximation.lean` Main definitions (l.28-33) advertise `universal_approximation_certified` and `neural_extends_bf_gap_detector` as results (conditional-form / placeholder-approximating); l.35 "from 95 characters" vs l.37 "a 102-character program" | **CONFIRMED** | quoted |
| `FaithfulEmbedding.lean` header clause "2. Volume-preserving" (l.79) is not a field of `structure FaithfulEmbedding` (l.136-142: `map`, `injective`, `order_preserving` only) | **CONFIRMED** | quoted |
| `HodgeStar.lean` `hodgeStar` takes a `_vol` it never uses (l.298-300) | **CONFIRMED** | parameter named `_vol` |
| `BandGap.lean:32-35` "a semiconductor band gap is mathematically identical to a Yang-Mills mass gap"; `abbrev HasBandGap` (l.1057); silicon docstring is a retraction under a stable name (l.1144-1145) | **CONFIRMED** | quoted |
| `LCQFT.lean` `GlobHypSpacetime` (l.151-162): both hyperbolicity fields auto-discharged by `.placeholder` axioms, so any type is a globally hyperbolic spacetime | **CONFIRMED** | `isGloballyHyperbolic := IsGloballyHyperbolicP.placeholder …`, `hasCauchySurface := HasCauchySurfaceP.placeholder …` |
| `TransferMatrix.lean` @dashboard self-reports `integrity: 0 · findings: 1 · contagion: 2` | **CONFIRMED** | l.11-13 |
| `ConstructiveProofChain.lean` NARRATIVE l.131 "steps 0-2 … are fully proved" vs l.524 "Two steps of the main chain are fully proved" | **CONFIRMED** (stale narrative sentence) | quoted |
| `QuarkMassTest.lean:532` / `AwarenessTest.lean:617` "Chain depth: N named cross-refs → bundle" framing | **CONFIRMED** | quoted |
| `TrianglePattern.lean` header dense with "ST-B5 of the OTS H1 horizon (session 498)" | **CONFIRMED** | l.14 desc |

Anchors: `Core.lean` 92/92/42 (I **−38**); `HonestGaps.lean` 87/91/45 (I −40); `WilsonGibbsMeasure.lean` 84/51/55 vs 60/60/65 (L +24, E −9, I −10).

**Lean anchor verdict across L1–L4.** `Core.lean` was rated by all four Lean raters: L 91/92/92/92 (target 80 — same direction, +11…+12), E 74/87/90/92 (target 85 — mixed), I 66/60/52/42 (target 80 — same direction, −14…−38). `HonestGaps.lean` (L1, L2, L4): I 66/63/45 vs 85 — same direction. The orchestrator's targets scored *honesty-as-content* as interesting (a permanent sorry that IS the admission; a definitions-only predicate that names what it does not claim); every peer-persona rater scored interestingness as *mathematical surprise* and found none in a definitions file. That is a rubric misfire, not four rater errors: `stakes`/`surprise` have no home for "the interesting thing is what the file refuses to claim". Under the consensus rule the I targets for `Core.lean` and `HonestGaps.lean` and the L target for `Core.lean` are revised to the rater consensus; single-rater anchors (`PVMIntegration` L1, `ItFromBit` L3, `WilsonGibbs` L4) keep their targets and their misses stand as recorded. No Lean rater is excluded: after revision each carries at most one miss.

## W1 — web routes (31/31 rated, 0 UNCHECKABLE; `/story/wheeler` is a 302 alias rated with copied scores)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `/` welcome card names "three problems: the Yang-Mills mass gap …" (`client-app.js` ≈ 7240); `sorry` is never glossed on the first screen | **CONFIRMED** | `sed -n 7238,7244p` |
| The header subtitle on every SPA page ("computational type theory ··· constructive 'it from bit'") is the least persona-legible sentence in the app | **CONFIRMED** (text at `client-app.js:7489`; the judgment is the rater's) | `grep -n 'computational type theory'` |
| `/sorrys` lede "Every sorry is open work — explicitly admitted, not hidden" (≈ 17300) | **CONFIRMED** | `client-app.js:17289` `open work \\u2014 explicitly admitted, not hidden` (the em dash is a `\\u2014` escape, which a naive grep misses) |
| `/lessons` groups rows as "s888 — 12 insights" (17832-17836) | **CONFIRMED** | the `insight` + plural code at that range |
| `/axiom-simulator` "obituaries" and `gribov_no_global_gauge_axiom` "Lived 548 sessions" (≈ 18172) | **CONFIRMED** | quoted |
| `/glossary` subtitle "Written for a physics or CS sophomore" (`glossary.js:102`) | **CONFIRMED** | quoted |
| `/chsh` hook "Alice and Bob each pick one of two measurement angles …" (`chsh.js:257-266`); `/darwinism` "In plain words" card stating 85/100 (`darwinism.js:260-268`) | **CONFIRMED** | both quoted |
| `/story/wheeler` is a 302 alias of `/wheeler-universe` (`index.js:772-774`) and nothing in `PP_ESSAYS` links the alias | **CONFIRMED** | redirect quoted; `PP_ESSAYS` entry at `client-app.js:6130` uses `/wheeler-universe` |
| `tests/mobile-audit/*.png` are mostly dated July 4 and pre-date the s873 copy rewrites | **CONFIRMED** (dates) / **UNCHECKED** (empty-shell content) | `ls -l --time-style=+%F` → 82 × 2026-07-04, 6 × 07-27, 42 × 08-18, 11 × 08-26 |
| Empty states are developer-facing ("use emit.sh") | **PARTLY** | `emit.sh` appears in reader-facing strings at `client-app.js:5138, 15136`; whether they are the `/live` empty state specifically was not re-verified |
| The mechanical `min_font_px` pre-score was null for all 31 routes | **CONFIRMED** — instrument gap | `.lei-audit.json` web items: no `tests/mobile-audit/*.json` row is keyed by route |

Anchors (all five in this shard): `/glossary` 80/85/70 vs 75/80/60 (I +10); `/falsifiers` 80/81/73 vs 70/75/85 (L +10, I −12); `/` 60/57/60 vs 35/50/70 (L **+25**, I −10); `/live` 45/63/63 vs 30/40/65 (L +15, E +23); `/lessons` 58/53/41 vs 20/30/25 (**+38/+23/+16**). The rater missed tolerance on all five anchors. Ordering constraints: `/glossary` L ≥ `/` L + 30 → 80 vs 60 = +20 **fails**; `/falsifiers` I > `/lessons` I → 73 > 41 **holds**. The rater is the only web-route rater, so no consensus rule applies; under the s438 rule (≥ 2 anchors missed ⇒ excluded, never rescaled) **W1 is excluded from the calibrated aggregate** and its 31 ratings are carried as *informational* (flagged `excluded: true` in `.lei-audit.json`). The orchestrator re-read `/`, `/live` and `/lessons` with the rater's notes: the rater consistently credits the *welcome card* (shown on first visit) and the per-event plain-language cards on `/live`, which the targets — set from the survey's "no lede" reading — did not credit; that is a defensible reading and the direction of W1's offset is systematic (+15 to +25 on legibility wherever a welcome/plain card exists), so W1's *ordering* of routes is trusted and its absolute scores are read as an upper bound. The rater's L on `/lessons` (58, "legible as text, opaque in content") stretches the axis. Consequence stated plainly: **the web-route surface has no calibrated judged layer this run**; the fix is a second route rater (filed in the package as a next-run item), not a rescale. This is the case the report's "what this does not measure" names — a single rater per surface cannot separate rater offset from target error.

## Findings rejected on re-verification (so far)

| Rater | Claim | Why rejected |
|---|---|---|
| L2 | `BenincasaDowkerAction.lean:10` diffRationale "still says 'True placeholder'" | l.10 reads "Medium. Definitions use existing CausalSet infrastructure …"; the phrase appears nowhere in the file |
| D3 | `RIGOR-DETECTORS.md:320` "runs all eleven" | no such line; "eleven" occurs once (l.210, "eleven theorems", a different count) |
| L1 | `FockSpace.lean` "50+ sections titled by session and rung" | 25 of 45 section headers (pattern true, count overstated) |

Instrument defects surfaced during adjudication (added to the synthesis' detector-bug list, bringing the first-run classes from 9 to 12): `exposition_line` credits the `@dashboard` `---` body before `@experiment` YAML (L1); `docstring_coverage` reports 0 on a ≤ 1-declaration file instead of null (L2); `min_font_px` is null for every route because `tests/mobile-audit/*.json` is not keyed by route (W1).

## P2 — papers (4/4 rated, 0 UNCHECKABLE; no anchors in the papers surface)

| Finding (rater's claim) | Verdict | Evidence |
|---|---|---|
| `quantum-cyclic-universe` headline ("the fine-tuning is an artifact of exact equality, not a physical fine-tuning" — abstract l.119, §4.1 heading l.238) is not supported by its own theorem: `commensurable_dense` (`CommensurabilityOrigin.lean`) sets ω = ε with per-mode error ≤ ε/2; the approximant's period is 2π/ε, so the worst mode's phase drift reaches (ε/2)(2π/ε) = π **within one period**; the Figure-5 caption "over many periods they decorrelate" (l.247) and the "over many periods — finite-horizon" sentence (l.243) contradict that arithmetic, while §3 l.213 says "the fine-tuning is real, and we measured it" | **CONFIRMED** — arithmetic re-derived by the orchestrator from the proof term (`refine ⟨fun k => round (E k / ε) * ε, ε, …⟩`, `abs_sub_round`) | `sed -n` on the theorem and its docstring; `grep -no 'artifact of exact equality\|not a physical fine-tuning\|fine-tuning is real\|over many periods' Papers/quantum-cyclic-universe/index.html` → 119, 213, 238, 243, 247 |
| The Lean docstring's **Interpretation** paragraph carries the same overclaim ("is not a physical fine-tuning … a measure-zero, empirically unfalsifiable idealisation") and so do the `desc:`/`relevance:` dashboard lines (l.9-10) and the NARRATIVE (l.22) | **CONFIRMED** | quoted at source |
| `Core.lean:66-67` "deliberately weaker than phenomenal experience" and `Sun.lean:101` "weaker than phenomenal consciousness (Core.lean, paper §4)" keep the ordering language paper V4.0 retired | **CONFIRMED** | both lines quoted; CLAUDE.md records the V4.0 retirement ("only non-entailment was ever proved") |
| `LanguageOfThought.lean:186, 519` say the permanent sorrys "land in the `stuck` bucket" — they are permanent-by-design, not stuck (stuck = 0 today) | **CONFIRMED** | both lines quoted; sorry stats: permanent 26, stuck 0 |
| The awareness paper's §9 does not relay `HonestGaps.lean`'s CANDOR (that each literal Prop closes with a degenerate witness), so a paper-only reader believes the three gaps are formally open | **PARTLY** | `HonestGaps.lean:77-92` CANDOR confirmed; the paper's §9 wording was not re-read by the orchestrator |
| awareness §4 plain box mis-describes A3 ("instead of rubber-stamping everything" — but `HonestlyClassifies` is `∃ d, classify d = .genuine`, which a rubber-stamp-everything classifier satisfies) | **CONFIRMED** | `Core.lean:209-210`; the same inversion was flagged independently by L1 on `Core.lean:24` |
| Mechanical `plain_terms_boxes` counts the string "In plain terms", not box elements (awareness raw 2, one of them Appendix E *describing* the box) | **CONFIRMED** — instrument bug (anticipated in the plan as the "3 vs 7" discrepancy; now located) | see the run-4 note in the synthesis |
| Zero stated confidences on any paper plain box in the shard (2 boxes / 4 papers) | **CONFIRMED** | `grep -c 'confidence' Papers/awareness/index.html` within the box markup → none |

Rubric misfires the rater reported (kept): `plain_box_honest` is N/A, not a verdict, for papers without a box (the rater capped at 55 by a stated convention — the aggregator reads those two as N/A); `section_orientation` is one number for an 18-section paper (the per-section tables carry the signal); `tension_resolved` sometimes needs a physics judgement, which the rater showed as arithmetic so it could be checked (it was).
