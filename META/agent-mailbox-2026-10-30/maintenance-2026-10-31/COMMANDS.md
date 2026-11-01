# Commands and scope

All repository commands used the existing owned worktree:
`/home/mischa/.codex/worktrees/agent-mailbox-2026-10-30/PhysProof`.
The initial live seat/registry observation ran from the earlier candidate
worktree, read-only. No main-checkout writes or global lifecycle calls occurred.

```sh
python3 scripts/seats.py --fetch --live
python3 scripts/coordination.py status
python3 scripts/mandatory_docs.py --topic coordination --path scripts/agent-mailbox.py
claude agents --json --all
/usr/lib/chatgpt/resources/codex queue --help
python3 tests/test-agent-mailbox.py
python3 scripts/check-doc-freshness.py docs/AGENT-MAILBOX.md
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/test-install-runtime.py
make -n test
git diff --check
git ls-remote origin refs/heads/main
```

The old owner token was unavailable in this context. The owner used the
documented `coordination.py reissue --task agent-mailbox-2026-10-30` from its
recorded worktree/branch, then `renew` with the replacement token. Sensitive
owner-command outputs stay mode 0600 in Git-common local state, never receipts.
The supplemental Makefile claim names the exact predecessor SHA above and
depends on the existing mailbox task. Neither operation recovered foreign
claims or altered integration dispositions.

The exact installation commands, run sequentially with the dry-run inspected
before applying:

```sh
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/install-runtime.py --source scripts/agent-mailbox.py --expected-source-sha a7fb11f610699d7c221f340d46a0e32f3ee36117353fce08939cd2259128bc55 --receipt META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/plan.json
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/install-runtime.py --source scripts/agent-mailbox.py --expected-source-sha a7fb11f610699d7c221f340d46a0e32f3ee36117353fce08939cd2259128bc55 --receipt META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/receipt.json --apply
```

`install/claude-route-update.json` is the public projection of the route change: route
sequence, recipient, expected and replacement UUIDs, actor, timestamps, exit code,
acknowledgment and a hash of the native session metadata. The full command, reason,
stable key, metadata and registry binding stay in private local evidence (integrator
correction 2026-10-31; see `../publication-correction-2026-10-31/README.md`). `implementation/validation-receipt.json` retains the implementation commands.
`install/test-install-runtime.py` retains the complete reproducible rollout
fixture source; its preliminary inline probe is labeled separately.

Mailbox sends used the installed CLI, real task IDs, exact fixed SHAs, body
files under Git-common mailbox state and stable idempotency keys. No peer body
was executed. Read-only diagnosis message IDs and final submission delivery
are retained in the mailbox database rather than manufactured ACK receipts.
