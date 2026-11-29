---
name: project_audit_2026_09_05
description: "s903-905 papers+source audit — report META/audit-papers-source-2026-09-05.md; two new kernel-refuted axioms (props -09-04-001 L3, -09-05-001 L2); native_decide on bfRun is UNSOUND (implemented_by mismatch); 11 fabricated DOIs; where the raw findings live and what is still unverified"
metadata: 
  node_type: memory
  type: project
  originSessionId: acb3d66c-5778-40c3-8a24-b89d8a33e7d2
  modified: 2026-09-06T15:08:58.734Z
---

**2026-09-01 → 09-06 (s903–905, ultracode).** Mandate: audit + research all
papers and source. Read-only; deliverable is the report
`META/audit-papers-source-2026-09-05.md` + `META/audit-2026-09-03/`
(DIGEST of 397 critical/major items, `raw/findings|verdicts/*.jsonl`,
`raw/aggregate.py`, two reproducer probes).

**Soundness, reproduced by me (each a 4-second `lake env lean`):**
- `adjointFieldMap_exists_axiom` (OperatorValuedDistribution.lean:259) is FALSE
  — counter-model ℓ², unbounded functional. prop-2026-09-04-001 (L3).
- `constructSpectralPVM_domain_scalarMeasure_axiom` (SpectralTheorem.lean:844,
  private) refuted in-tree since s807, never deleted/registered, 0 external
  consumers. prop-2026-09-05-001 (L2).
- `@[implemented_by]` on `bfRun`/`bfRunOnInput` is NOT spec-equal (negative
  pointer dropped): `decide +kernel` → `some [1]`, `native_decide` → `some [0]`,
  `False` closes from the pair. Any `native_decide` on `bfRun*` is unsound.
- `hWfPC` in TuringComplete.lean:4284 unsatisfiable → Turing-completeness
  headline vacuous; `FiniteVolumeSchwingerFamily` is EMPTY (`volume_pos : ∀ L:ℕ, 0<L`).
- `schwingerDysonCondition` demands the time-ordered identity of the Wightman
  2-pt function → the Clay capstone's classical-limit conjunct is unsatisfiable
  (finder-asserted, physics-checked by me, verifier pending).

**Fabrication axis (recurring s738 class):** 11 DOIs resolving to unrelated
papers (awareness ×2, yang-mills ×3, riemann ×2, SpectralMeasure.lean, two
Validation records), a fabricated Heartbeat-78 quotation in in-verse App. C
(never in heartbeats.md; not in quotes.json so the verifier could not see it),
`wilsonAction_continuous` cited in yang-mills and never declared.

**Claims vs kernel:** common-model Landauer headroom theorem proves ×7.8 not
10⁹–10¹⁰ (extra 10⁹ in the neuron count); `K_hasGap_bounded` bounds 29 AST
nodes not the 102-char program; einselection's DKF 72±8% is a kinship
fraction, not predictive accuracy; cyclic capstone conjunct (iv) is a closed
numeral; "first Wightman formalization" is contested (xiyin137/OSreconstruction
2026-02-13 predates WightmanAxioms.lean 2026-03-12).

**Verification state at hand-off:** research 8/8 verified (82 % confirmed,
17 % partial, 1 refuted); papers finders 35/35, verifiers 3/35 (awareness
core 23/4/1, lit 18/4/0, in-verse core 26/2/0); source finders 47/74,
verifiers 0. Relaunch = `Workflow({scriptPath, resumeFromRunId, args:{done:[…]}})`
with the `.done` keys under `scratchpad/findings/`; the report's §3–§4 status
columns are the thing to update when verdicts land.

**Fleet lesson (also in [[agent_dispatch_incremental_writes]]):** 48
concurrent xhigh agents die at the usage window before any returns; the
checkpoint protocol + waves of 3 survived five kills with zero loss. Each
5-hour window yields ~25 agent-tasks at effort high.

**Hygiene left for close-out:** the git INDEX still holds stale AUTO-STATE
blobs for README/ROADMAP/QUICKSTART (285356/901 vs 288555/902) — `git restore
--staged` them before any bare commit; the sibling dashboard session said it
would and had not as of 2026-09-06 09:00.
