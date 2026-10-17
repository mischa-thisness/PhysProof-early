# Diagnostic attempt 04: observed cause and limits

Author: Codex finite clock POVM worker, 2026-10-17.

Attempt build-04 is a frozen-source wrapper failure, deliberately interrupted at
its verified owned Lean child to expose buffered profiler messages. Its exit is
not evidence of a false mathematical statement. Source hashes, raw log, wrapper
exit sidecar, source snapshots and termination identity are retained.

The checkpoint commands were parsed incorrectly because their continuation
arguments had insufficient indentation. Lean reported an application type mismatch
for `Command.liftIO IO.FS.withFile` and then an unexpected token. The function APIs
were valid; the source layout was not. Missing checkpoint files therefore did not
establish an import bottleneck. The corrected diagnostic uses explicit do blocks.

The profiler had already elaborated basis completeness, joint completeness,
rank-one Born expansion, phase moments, the effect witness, density mixture and
singlet joint-outcome relations. It reported about 65 seconds on joint_complete
and about 8 seconds on rankOne_born in this loaded-host run. The latest completed
proof was singlet_joint_swap; the following system-vector quarter-turn identity
was replaced with the exact Mathlib cos_sub_pi_div_two and sin_sub_pi_div_two
rewrites. Two completeness proof branches also reported `No goals to be solved`
after ring_nf; goal-safe sequencing corrects this without statement changes.

No evidence established repeated strict-guard traversal as a bottleneck, so all
32 theory and 6 bridge guards remain. Instrumentation is diagnostic-only and must
be absent from the final target and full-build source snapshots. Wall/CPU timing
on a concurrently loaded host is not a portable benchmark.
