# Publish-area harnesses (s920 header freshness, review D7)

Preserved from the session scratchpad so they outlive it. They belong in
`tests/` and `make test`; the publish area does not own `tests/`, so the move
is left to its owner. All run offline; run them under
`bwrap --dev-bind / / --ro-bind <repo> <repo> --unshare-net` so nothing can
POST and nothing can write the real checkout. `TMPDIR` must be writable.

| file | covers | last result (2026-10-07) |
|---|---|---|
| test-p2-guard.sh | P2 ordering guard incl. own-rewrite (D1), sources the `# BEGIN/END revision-guard` block; `PUSH_SCRIPT=` points it at a mutant | 34 passed, 0 failed |
| test-autosync.py | §2.7 autosync guards incl. seat (D3), triggers, pacing, busy locks + lifecycle scripts (D2), env scrub (D6), log rotation (D10), hooks; `AUTOSYNC_SCRIPT=` for a mutant | 45 passed, 0 failed |
| test-l3.sh | end-session Phase E verdict by nonce (D8), checker URL handling; `END_SESSION=` for a mutant | 13 passed, 0 failed |
| test-watchdog.py | L5 check_dashboard_sync + autosync backstop repair (D10); `WATCHDOG_SCRIPT=` for a mutant | 19 passed, 0 failed |
| e2e-run.sh + curl-shim.sh + make-sandbox.sh + in-sandbox.sh | the real push-dashboard.sh end to end in a byte-copy sandbox with a curl shim at `<sandbox>/.sandbox-bin/curl` | see impl-publish.md, fix pass |

Paths inside the scripts are this seat's absolute paths
(`/home/mischa/projects/PhysProof`, the session scratchpad); adjust when moving
them into `tests/`.
