---
name: stacks-integration-independent-2026-11-07
description: "Independent Stacks integration plan (on main a3368b6e9) and its 2026-11-12 follow-up: items 1-3 done, label-fidelity Measurement SUBMITTED 97a815921; count-correction question open with Mischa"
metadata:
  type: project
---

Fourth answer to the Stacks question (after [[stacks-review-2026-11-07]], Gemini's branch, Codex's review). Plan `META/claude-project/stacks-integration-independent-2026-11-07.md` is on main (merge a3368b6e9). Verdict: Stacks is a reference and an external measurement, not a dependency.

**2026-11-12 follow-up** (Mischa: "resume all threads, make best decisions", then "resume" in the thread; coordinator read it as a go for menu items 1-3). Task `claude-stacks-label-fidelity-2026-11-12`, branch `claude/funny-kare-2b278c` restarted from main 768f3ac68, SUBMITTED and pushed at 97a815921 (first submit 2224041f4):
- `PhysProof/Validation/StacksLabelFidelityTest.lean`: 8 Measurements, 12 pure-kernel theorems, 1 TestablePrediction. Targeted wrapper build exit 0 (18,193 jobs).
- Second blind review pass of the 32-item sample against the Stacks Project at its pinned commit a5811b23: unreviewed tier 5 of 24 labels overstate scope in both passes (0C65, 057U, 05PR, 00M4, 01DR), 0E2M disputed, agreement 23/24 (kappa 15/17); reviewed tier 0 of 8.
- Decision record `META/claude-project/stacks-integration-decision-2026-11-12.md`; `docs/UPSTREAM-STRATEGY.md` row on AI-drafted peer libraries.
- Integrator must add the root import, run `make omnibus` (omnibus-check drifts until then) and regenerate benchmark stores. Public validation counts rise (8 rows, 1 file, 1 node).

**Count correction DECIDED 2026-11-12T03:38Z** (Mischa: "do what you think is best"; my call: yes). Measured read-only: the current axiom-discharge scanner gives 54 findings, Gemini's rewritten one (`gemini/infra-coordination-and-detectors-2026-11-11` 454cc43f9) gives 53; the only difference is `classical_counts_with_background_floor` (phantom axiom `contagion.` from the Linter.lean:229 string). Expected 62 to 61 axiom-discharged, 567 to 568 genuine; classifier not rerun. Handed to the integrator via the coordinator; evidence `phantom-axiom-check.json`. Task resubmitted at 97a815921.

**Not done:** menu items 4 (detector regression manifest), 5 (wikidata/dlmf tags), sample strata; 9 and 10 held for Mischa.

**Why:** Mischa asked for an independent answer, then delegated the first three items.

**How to apply:** do not redo the study or the second pass. Evidence: `META/claude-stacks-label-fidelity-2026-11-12/`. Stacks clone, the pinned Stacks Project checkout, the GFDL tag text (never commit it) and the claim token are in `~/projects/PhysProof-scratch/claude-stacks-independent-2026-11-07/`. Compiling Stacks locally was refused by the safety classifier and needs Mischa's explicit OK.
