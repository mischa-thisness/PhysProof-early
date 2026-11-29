---
name: measure_the_subject_not_the_neighbour
description: "s856 — a gate that resolves its subject by recency in a shared resource misfires in proportion to peer count; pass the subject's identity (transcript_path) explicitly"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6b95ee6d-958b-4627-afb9-8d38962198d7
  modified: 2026-08-20T15:15:40.773Z
---

**s856.** The docs-contract gate (`enforce-briefing-ingestion.js` →
`verify-docs-read.py`) blocked a fully-compliant dispatcher twice in one
hour: the verifier's fallback picked the newest-mtime `.jsonl` in the
shared project transcript dir, which in a 33-session tree samples
whichever peer wrote last (a busy autonomous loop, writing continuously).
Fails closed on compliant sessions AND can fail open for non-compliant
ones free-riding on a compliant peer's transcript. The loop peer found a
second instance the same day (`rows[:16]` slicing a proposal queue made
the LLM narrative "discover" four unfiled proposals that were filed).

**Why:** subject-existence checks ([[validate_the_instrument_first]])
are not enough in a multi-seat tree — the instrument must also verify
subject IDENTITY. Recency, newest-mtime, "the current X", and silent
`[:N]` slices all resolve to *a* subject, not *the* subject.

**How to apply:** when a gate or probe measures "this session / this run /
the current state", pass the subject's identity explicitly (the hook input
carries `transcript_path`; harness callbacks carry ids) and treat any
recency- or slice-based fallback as UNVERIFIED, never as the subject.
Fixed form: hook passes `--transcript <data.transcript_path>`; fallback
path documented as racy in `verify-docs-read.py --help`. Verified
two-sided with fixtures (zero-read must FAIL, all-read must PASS).

**Instance count: THREE as of s859** — (1) the newest-mtime transcript
resolver (this record), (2) the `rows[:16]` proposal slice (llm-narrative,
s856), (3) the worktree reaper sweeping every seat's worktrees
([[worktree_reaped_on_parent_exit]], fixed 64ae66459). Agreed across
seats: **a fourth instance promotes this from memories to a detector**
(sweep for shared-resource operations whose subject is resolved by
recency, slice, or glob with no ownership test).
Related: [[validate_the_control_negated]], [[volunteer_the_delta_across_seats]].
