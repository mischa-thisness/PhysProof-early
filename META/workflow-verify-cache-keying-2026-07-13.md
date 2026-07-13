# Workflow verify-cache keying — investigation + fleet protocol (s722)

*Closes the s712 carry-forward "investigate workflow verify-cache keying"
(named after s711's pass-27 fleet: `wf_ba10ebcf-93d` was resumed for wave 2
and the wave-1 verify verdicts demonstrably did not cache — 94 wave-1
failures re-ran).*

## The mechanism (from the Workflow tool's own resume contract)

Resume replays the **longest unchanged prefix of `agent()` calls** — it is
NOT a per-call memo table keyed by prompt. The contract:

> "Completed agent() calls with unchanged (prompt, opts) return their
> cached results instantly; **the first edited/new call and everything
> after it runs live.** Same script + same args → 100% cache hit."

So a single early divergence — in call ORDER or in one PROMPT — invalidates
everything downstream, even calls whose own prompts are unchanged. That is
exactly the s711 symptom: wave 2 appended new work, but something *before*
the wave-1 tail diverged, so the tail re-ran.

## The three divergence causes (any one suffices)

1. **Nondeterministic item order.** Deriving the work list inside the
   script from a re-parsed file, dict/set iteration, or a re-ranked queue
   changes the sequence of `agent()` calls between runs. The prefix match
   breaks at the first reordered item.
2. **State-bearing prompts.** Embedding anything that varies across
   resumes — running counts ("94 failed so far"), prior-wave summaries,
   session numbers, dashboard tallies — into a verify prompt changes that
   call, killing the cache for it AND everything after it.
3. **Script edits above the tail.** Editing the script for wave 2 anywhere
   that adds/changes/reorders a call *before* the wave-1 calls (e.g.
   inserting a recon step at the top, changing a shared prompt template)
   invalidates the whole suffix. Edits must be strictly APPENDED.

## Fleet protocol (binding for the next fleet — the 98-unpriced tranche)

- **R1 — freeze the queue in `args`.** Pass the item list as the workflow's
  `args` (a JSON array, stably sorted by item name), identical on every
  resume. Never re-derive or re-rank it inside the script.
- **R2 — prompts are pure functions of the item.** A verify prompt may
  reference only the item's own spec fields. No counts, no timestamps
  (already banned), no "previous wave found…" context, no session ids.
  Labels likewise (`verify:<item-name>`, nothing else).
- **R3 — append-only evolution.** Wave N+1 = the SAME script with new
  calls appended after the wave-N code path (guard with
  `if (args.wave >= 2) { ... }` so wave-1 calls are textually and
  positionally identical), resumed via `{scriptPath, resumeFromRunId}`.
- **R4 — verify the cache before spending.** After resuming, the journal
  (`<transcriptDir>/journal.jsonl`) records per-call results; check the
  first wave-1 call returned instantly before letting the fleet run. A
  cold prefix on a resume is a stop-and-diagnose signal, not a shrug.
- **R5 — tranche to the window (~40 verifiers)** as before (s711 lesson);
  R1–R4 make the tranches RESUMABLE, which was the missing half.

## Status

Protocol note only — no repo code changes (the cache lives in the harness's
Workflow runtime, not in `scripts/`). The next fleet session applies R1–R5;
pexp to be logged by that session with metric = wave-1 cache-hit-rate on
first resume (baseline: 0% at s711).
