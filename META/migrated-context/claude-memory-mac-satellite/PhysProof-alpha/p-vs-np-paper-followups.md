---
name: p-vs-np-paper-followups
description: "Open follow-ups after The Polynomial Haystack, Compiled (Papers/p-vs-np, session 904 — `904m` in the merged history since 2026-09-18, 2026-09-11) — the lost split-source pipeline, the build-queue items the paper names, and the gotchas the modules taught"
metadata: 
  node_type: memory
  type: project
  originSessionId: 487227fe-44c1-4e3a-bffc-731f44fcadaa
  modified: 2026-09-12T01:44:33.166Z
---

State after session 904 (2026-09-11), the fourteenth companion paper:

- **The paper's split-source pipeline is gone.** `Papers/p-vs-np/index.html` (187 KB) was assembled from `part1…part4-refs.html` + `figs.js` + `assemble.py` + `pins.json` + `data-compact.json` in the session scratch dir, which the 2026-09-11 reboot wiped. Any V1.1 edits `index.html` in place, or rebuilds the pipeline from the assembled file. A puppeteer self-check harness is 40 lines (launch headless, load the file URL, wait 4 s, read `#selfcheck-list`, count painted canvases).
- **Build-queue items the paper cites but does not deliver** (disclosed in its §13): `Foundations/Complexity/SATInNP.lean` (SAT ∈ NP at the TM2 level, ~800 LOC, TM2 CNF evaluator — the only in-house precedent for TM2 step counting is `constTrue_iter` in `PolyTime.lean`); `CookLevin.lean` (~8 k LOC, model Balbach's Isabelle AFP entry); `TimeHierarchy.lean` (~3 k LOC); closure of P under composition/complement (Mathlib's `TM2ComputableInPolyTime.comp` is `proof_wanted`).
- **The self-measurement is dated.** The paper's §10 quotes 557/657 genuine at commit 7bbb94daf; the next `make honesty` that changes the count is the falsifier and the drift should be recorded, per s902's `physproof_falsifies_free_spec` contract.
- **Lean gotchas the modules taught:** `set_option exponentiation.threshold 1000 in` before any `norm_num` on `2^398` / `(7/8)^330` (GOTCHAS item 14); identity-alphabet lemmas for a `FinTM2` must be stated at the stack element types or `rw` fails under instances transparency; all RandomSAT theorems are about the with-replacement model (model W) only — never state one for the distinct-variable literature model.

**Why:** the session was cut by a shutdown mid-gates and closed out by a recovery session; these are the threads that were live in the transcript and nowhere in the tree.

**How to apply:** pick SATInNP first if the paper's Lean side is extended; probe the TM2 step-count arithmetic in scratch before dispatching an agent. Related: [[interrupted-session-recovery]], [[mac-satellite-session-gotchas]].
