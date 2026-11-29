---
name: verified_probe_must_leave_tmpfs
description: "s904 + 2026-10-30 repeat — a kernel-checked 430-line refutation from s903 existed only in a tmpfs scratchpad and died with the battery; recovered by replaying the agent's recorded Bash edit chain from its transcript jsonl. Fleet prompts must `cp` a green probe into META/ the moment it passes, not into scratchpad/findings."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 710e9aae-01fb-434a-830c-2541e5a2ff92
  modified: 2026-09-18T18:01:25.193Z
---

**s904 (2026-09-17).** `prop-2026-09-09-002` said the refutation of
`freeScalarField_fieldMap_map_add_axiom` was CLOSED — "probe 10 compiles with
zero errors, closure [trio, bosonGramPerm_cons_laplace]". Landing it required
the file, and the file was gone: the s903 agent had built probes 4→10 in
`scratchpad/probes/` and then copied the green one to
`scratchpad/findings/S8-fieldmap-REFUTATION-VERIFIED.lean.txt` — also tmpfs.
Only probes 1–5 had been copied into `META/` (by the orchestrator, earlier).
The battery interruption erased the rest.

**Recovery that worked.** The agent never used Write for probes 6–10; it used
Bash heredocs and small Python transforms (`s.replace(old, new)`), and every
Bash `tool_use` input is stored verbatim in the agent's transcript
(`~/.claude/projects/<proj>/<session>/subagents/workflows/<wf>/agent-<id>.jsonl`).
Extracting the ordered commands that mentioned the probe name and replaying
the transform chain on the surviving probe 5 reproduced probe 10 exactly;
`lake env lean` re-verified it (exit 0, expected closure) in 25 s. It now
lives in `META/batch1-soundness-2026-09-08/findings/` with a header saying it
was reconstructed and how.

**Why:** [[scratchpad_is_tmpfs]] already says reports die there; this is the
sharper case — a *verified artifact* whose verification is what the proposal
cites. "Kernel-checked" was true and unreproducible at once. The agent did
what its prompt said ("write findings under scratchpad/findings"), which was
the wrong directory to say.

**How to apply:** in every fleet prompt that produces probes: "the instant a
probe compiles green, `cp` it to `META/<unit>/` (in the main repo, on disk)
before doing anything else; scratchpad is for iteration only." When a
proposal cites a probe, check the path resolves before scheduling the
landing. If a verified file is missing, look for its edit chain in the
transcript before re-deriving it — replay is minutes, re-proof is hours.

**Repeat, 2026-10-30 (E8 RC2 Phase 1).** I put a whole scratch port overlay (tools, 24 ported
sources, RC2 oleans, logs) in the session scratchpad `/tmp/claude-1000/...` while Phase 1 forbade
repo writes; a reboot at 15:38 local wiped it. Recovery: the *verifier* agents had run
`diff -u orig src`, so the latest unified diff per module sat in tool_result contents of the
transcript jsonl; extracting the newest one per module and `patch -p1` restored all 14 edited
modules in seconds (applied cleanly, line counts matched the reports). **How to apply:** when the
repo is off-limits, still keep scratch on persistent disk outside it
(`~/projects/PhysProof-scratch/<task>/`), never the /tmp scratchpad; and ask verifiers for a full
`diff -u` — it doubles as a replayable checkpoint.
