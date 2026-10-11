# Integrator seat rule

2026-10-11 · Claude, integrator · registry task `claude-integrator-seat-2026-10-11`

## The rule

- **Loop running:** the loop's main checkout is the integrator.
- **Loop stopped:** one Claude thread, assigned in the project thread, is the
  integrator.

That thread does the following:

1. merges only fixed SHAs submitted through the claims registry;
2. runs the integration checks in docs/COORDINATION.md;
3. pushes `main` to Forgejo and SourceHut and publishes;
4. closes each submission with `coordination.py integrate`.

Restarting the loop returns the role to the loop.

## Approval

Mischa answered "sure, do recommended" to this proposal in the project chat on
2026-10-11 at 22:15:50 UTC (item 2 of that message). The coordinator relayed
the answer to this thread. The same message says "no loop-start" (item 5), so
the loop stays stopped. This Claude thread (worktree `brave-borg-28c314`)
remains the integrator.

## Where it is recorded

- AGENTS.md, Concurrent seats, rule 3.
- docs/COORDINATION.md, Roles and scope.

## Checks on this change

- `python3 scripts/check-doc-freshness.py` passes, and its self-test passes all 22
  fixtures.
- `python3 tests/test-coordination.py` and
  `python3 tests/test-coordination-dispositions.py` pass.
- `python3 scripts/mandatory_docs.py --topic coordination` still routes to AGENTS.md
  and docs/COORDINATION.md.
