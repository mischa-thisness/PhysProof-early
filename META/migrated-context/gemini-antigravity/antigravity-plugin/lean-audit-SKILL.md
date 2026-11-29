---
name: lean-audit
description: >-
  Run a rigorous PhysProof-grade epistemic audit on Lean 4 files or formalization diffs using
  lean-epistemic-auditor, checking #print axioms, vacuity, semantic fidelity, and protected sorrys.
---

# PhysProof Lean 4 Epistemic Audit (`/lean-audit`)

1. Delegate inspection of target `.lean` files or git diffs to `lean-epistemic-auditor` (via `invoke_subagent`, or run `run_workflow` in `parallel` across pillars: Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS).
2. Where `lake env lean` or `scripts/release-audit.py` is reachable locally or over SSH on `legion-cachy`, verify `#print axioms` and build output directly rather than trusting eyeball inspection.
3. For multi-hour theorem proving campaigns, pair `/teamwork` (**Math / Proof** mode) with `lean-epistemic-auditor` as the final milestone gate.
