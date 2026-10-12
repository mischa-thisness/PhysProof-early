# Validation documentation and dashboard closeout

Recorded 2026-10-11T21:12:15.466727+00:00 by Codex, session 938, investigation `hydrogen-docs-refresh`.

The current documentation, reviewed Progress annotations, receipt reader and local dashboard reports are refreshed. The full build and dashboard checks pass. **Publication remains pending with the designated integrator.** The live dashboard still serves `ca07d59f71084ad4b73c15de88a201e14e88a0ae`; this worker did not modify the canonical checkout, push main or publish.

The source and documentation changes are on `codex/hydrogen-validation-handoff`, based on `87d6d9e4a339b244b6c828cc16175f4758bd300b`. The final authored-source revision checked here is `a1941b806325f320c887aee02f0e5a5b9a052886`. The subsequent evidence commit packages the generated reports, logs and this handoff. No Lean library statement, proof body, numerical bound or dependency pin changed in this closeout.

## What changed

Nine current documents were corrected: README, ROADMAP, OPERATIONS, VALIDATION-AS-PROOF, ARCHITECTURE, QUICKSTART, AUDIT-PROTOCOL, PITCHES and DASHBOARD-GUIDE. They now name the finite-mass aggregate, distinguish a proved nonrelativistic realization from the open relativistic operator bridge, describe the ten selected source audits and heterogeneous benchmark rows, and avoid blanket physics, novelty and trust claims. Dashboard navigation and the receipt workflow match current source. All 24 documents in the numeric-freshness inventory pass; generated AUTO-STATE values needed no final changes.

All 55 authored Progress declaration references were re-reviewed against current or explicitly historical source. Both hydrogen gains now regenerate as verified. Their physical limits remain explicit. An expired proposal is retained as historical evidence without a misleading pending-decision label.

The build receipt writer now requires a fresh destination and preserves earlier receipts/logs. Progress and the catalogue share validation of full-build command scope, source/configuration fingerprint, integer success exit and retained-log hash. The freshness checker compares the whole Build evidence object and copies the same indexed evidence into its sandbox. Traversal, symlinks, credential paths and Git metadata paths are rejected. A raw success sidecar remains partial evidence. Local compilation never supplies a Git revision, independent replay or publication claim by itself.

## Regenerated state

| Inventory | Current local result |
|---|---|
| Benchmark / aggregate | 359 rows; 261 positive registered; 249 predictions, 60 bands, 88 refutations |
| Reviewed evidence | 16 derivation trails; 10 selected source audits |
| Measured witness dependencies | 397 witnesses; 265 rows with witnesses, 94 without; 0 of 133 project axioms covered |
| Source import graph | 696 modules, 1,573 internal edges; all modules root-reachable; no import cycles |
| Hydrogen linkage | 8 canonical node IDs and 21 prerequisite links verified |
| Atlas | hash `1662926093a9`; 696 modules, 17,267 declarations; 17,482 rendered nodes |
| Trust census | Current after the fresh rebuild; published honest-count components: 560 genuine, 21 specified, 70 axiom-discharged |
| Progress | Both hydrogen scope gains verified; Build available through `fresh-build.json`; replay and publication remain separate |

These counts describe the registered repository corpus. They do not establish coverage of all known physics or experimental confirmation of project axioms. The displayed finite-mass law remains a specified physical model. A controlled joint omitted-term bound for radiative, higher recoil and nuclear effects remains open; the correction certificate adds no independent measurement.

## Verification

| Check | Result / retained evidence |
|---|---|
| Clean project rebuild | 9,013 jobs; six linters, zero errors in 19,191 declarations plus generated declarations. `fresh-build.json`, `fresh-build.log` and sidecars bind the result. |
| Uncached dependency walk | Eight aggregate/hydrogen roots have no nonstandard axioms; positive and pure controls pass. `fresh-uncached-closure.json` and query/log retained. This is not a full independent kernel replay. |
| Metrics pipeline | `refresh-dashboard-metrics.sh` exit 0. `metrics-refresh-final.log`; census and witness evidence report current. |
| Omnibus | Extractor → generator → extractor and `make omnibus-check` passed; generated Lean source unchanged. `omnibus.log`. |
| Regression suites | 59 freshness, 31 Progress, 9 producer/sandbox, 23 build-receipt, 10 catalogue and 18 publication-prerequisite tests pass; 10 fingerprint self-checks also pass. |
| Dashboard | Final npm bundle, JS syntax, browser smoke and catalogue fallback/error tests pass. Browser smoke has one reported headless WebGL warning; every hard assertion passes. API/rendering regressions also pass. |
| Atlas | Build invariants and binary round-trip checks pass; `atlas-final.json` records all artifact hashes. |
| Docs | 24/24 numeric-freshness checks; no staleness finding; authored source/docs whitespace checks pass. Raw compiler/tool logs retain their original whitespace and hashes. |
| Full pre-publication live comparison | Exit 3: 21 OK, 7 INCONCLUSIVE, zero STALE/FIDELITY/REGRESSED and zero instrument failures. Uses the real canonical last-sync receipt/payload against this newer branch. `live-freshness-before-publication.json`. It is not a post-publication pass. |

The global curated graph audit still exits 1: 209 source modules lack curated cards. Drawable import coverage is 1,278/1,573 (81.2%). Three prior curated cycle components are unchanged, with no new cycle. The final Atlas manifest is 153,985 bytes and retains the existing size warning. These findings remain visible; no placeholder nodes or relaxed checks were added.

The initial metrics refresh failed because copied compiler interfaces predated checkout source timestamps, despite content-matching incremental builds. That failed receipt is retained in `metrics-refresh.log`. The clean rebuild recreated all project artifacts; the later refresh passed. Earlier successful incremental receipts, the initial renderer invocation before its bundle existed, and all historical publication/replay receipts remain unchanged.

## Integrator handoff

1. Preserve the newer coordination work observed on canonical main at `41dc624df7585a3c6bb26ef4c600046144036c07` and its uncommitted records. A merge-tree preview of the committed source/docs was clean; it performed no integration. Those main changes do not alter this branch's Lean library or dependency pins. Re-observe main before acting.
2. Land this worker branch under the current coordination contract. Merge decisions by entry and history stores by record. Take the integrator's generated-report versions and regenerate; do not hand-merge the snapshots carried here.
3. Run the main checkout's wrapper build and required integration checks, then regenerate metrics, omnibus/catalogue, docs and Atlas. If recording another local build, use a new receipt/log path with the documented checkpoint workflow; never overwrite these retained receipts.
4. Push main to both remotes and publish only from the canonical checkout under the named integrator. Run the complete post-publication freshness check and read back the exact revision, catalogue, Progress, source graph and Atlas. An exit-0 live receipt is still required to claim the public dashboard current.

Only the named integrator may push main and publish, under [AGENTS.md](../../../AGENTS.md). This worker needs an explicit integrator assignment before taking over that action. The branch, evidence and continuity followup are the handoff; there has been no external message or automatic takeover.
