---
name: root-module-key-mismatch
description: 2026-10-11 — the census key includes PhysProof.lean (87cb6529c); checker fixed 77aee43fd, lifecycle sites fixed and pushed b30403af1 + cc33cded1 (not deployed); fingerprint + generate-guards left as-is
metadata:
  node_type: memory
  type: project
  originSessionId: 04b05d15-250a-409a-806c-586d759f7208
  modified: 2026-10-11T02:32:24.721Z
---

On 2026-10-11, commit 77aee43fd fixed `scripts/check-dashboard-freshness.py` (`derive_census_contract`, `contract_rigor_inputs_current`) and the census/rigor rows of `scripts/dashboard-freshness/manifest.json` to count PhysProof.lean / PhysProof.olean. Regression test: `tests/test-census-contract-root-module.py`, which kills 3 mutants. Before that fix, any deploy whose newest source was the root module (adding an import is how a new module joins the build) failed Layer 5 with `census_current: shipped True ≠ fresh False`, even though `census_status()` was true. Both the Codex hydrogen deploy of 2026-10-10 and the Compassionate Decision deploy hit it.

**Lifecycle sites fixed and PUSHED 2026-10-11 15:22 UTC.** The fix landed on main as b30403af1 (lifecycle) and cc33cded1 (three neighbouring consumers). It was rebased onto 6ce21a400, and local main, Forgejo and SourceHut are all at cc33cded1. It is NOT deployed, so the dirty-flag wording reaches the live site only on the next `make deploy`. Before the rebase the same commits were 87d9ecb6c and 894e7c07b, local only.

The lifecycle commit (87d9ecb6c → b30403af1) changes:
- The four stamp checks call `_build_status.py --newer-than`, the pill's input set, so they also count lake-manifest.json.
- The new `scripts/_tree_identity.py` handles publish identity. It records `physproof_root` and `source_dirty`. **`tree_dirty` keeps its PhysProof/-only meaning on purpose**: data goes live without a code deploy, and the deployed client words tree_dirty as "under PhysProof/".
- CLI `behind` exits 0 for behind, 3 for current and 4 when HEAD is unreadable. Python's own exit codes 1 and 2 make autosync republish.
- The atlas adds the root to stage 1 and to its cache key.

The consumer commit (894e7c07b → cc33cded1) takes PhysProof.lean back OUT of the rigor contract and the rigor manifest row: rigor detectors never read the root, so including it caused a false Layer-5 STALE. It adds the root to the Progress row inputs and to graph-audit's atlas ilean check.

Tests: `tests/test-root-module-lifecycle.py` (31) and `tests/test-freshness-producer-keys.py` (4). A 70-agent review of the first version upheld 16 of 21 findings; all are fixed. Record: META/claude-sync-2026-10-10/lifecycle-root-module/ (README plus review-workflow.json).

**Deliberately unchanged:**
- `_input_fingerprint.py` `TREE_GLOBS`, because changing it resets every ship record's fingerprint, so it is Mischa's call.
- The `generate-guards.py` kernel-sorry cache key. The review split 1-1: both voters agree the self-test failure (a) occurs; they disagree on its severity and on scenario (b).

**Lesson:** widening a consumer's key "by analogy" is as wrong as narrowing it. The rigor contract got the root because the census has it, but its producer never reads it. Follow THIS producer's key.

**Why:** a key changed in one producer without updating every independent re-derivation of it.

**How to apply:** whenever a Layer 5 STALE on `census_current` appears, call `census_status()` before believing it. When changing any freshness key, grep for every consumer that re-derives it. Related: adding any Lean module changes the validation source fingerprint. `dashboard/src/data/unified-validation.json` then drops its "local build" label until a new receipt for a full wrapper build with clean sources is appended to `data/validation-build-receipts.json`. Don't run `build-unified-validation.py --record-build`: it overwrites the hardcoded hydrogen receipt and writes author "Codex". See [[codex-worktrees]], [[check_the_other_axis]].
