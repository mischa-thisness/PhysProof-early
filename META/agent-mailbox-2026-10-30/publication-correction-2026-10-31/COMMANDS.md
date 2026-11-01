# Command ledger

All source writes and validation ran in the owning isolated worktree. The clean
successor is based on fetched origin/main 8662eb646037bcf304b973d225dbe65f7fb7b19a.
No main checkout, foreign proof checkout, integration or publication command was
run. Owner-token arguments are deliberately not reproduced in public evidence.

```sh
python3 scripts/seats.py --fetch --live
python3 scripts/coordination.py status
git worktree add -b codex/agent-mailbox-sanitized-2026-10-31 /home/mischa/.codex/worktrees/agent-mailbox-sanitized-2026-10-31/PhysProof origin/main
```

The owner renewed then released only its predecessor mailbox and test-wiring
claims using their privately retained owner tokens. It claimed the successor
from inside the new worktree with these exact scopes:

```sh
python3 scripts/coordination.py claim --task agent-mailbox-sanitized-2026-10-31 --owner 'Codex communication worker' --base 8662eb646037bcf304b973d225dbe65f7fb7b19a --ttl 7200 --scope scripts/agent-mailbox.py --scope tests/test-agent-mailbox.py --scope docs/AGENT-MAILBOX.md --scope META/agent-mailbox-2026-10-30 --scope Makefile
```

A private empty `.lake` was created for this Python-only worker; setup therefore
did not copy another checkout's build cache:

```sh
bash scripts/setup-worktree.sh
python3 tests/test-agent-mailbox.py
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/test-install-runtime.py
python3 scripts/check-doc-freshness.py docs/AGENT-MAILBOX.md
make -n test
git diff --cached --check -- Makefile scripts/agent-mailbox.py tests/test-agent-mailbox.py docs/AGENT-MAILBOX.md
```

The installer was run first without `--apply`; the plan was read before applying.
Each receipt retains the exact source hash, source path, changed files, modes,
private backup paths, before/after hashes and installed status exit code:

```sh
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/install-runtime.py --source scripts/agent-mailbox.py --expected-source-sha SOURCE_HASH --receipt META/agent-mailbox-2026-10-30/publication-correction-2026-10-31/install-plan.json
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/install-runtime.py --source scripts/agent-mailbox.py --expected-source-sha SOURCE_HASH --receipt META/agent-mailbox-2026-10-30/publication-correction-2026-10-31/install-receipt.json --apply
```

`SOURCE_HASH` above is the literal `source_sha256` in each corresponding receipt;
the final validation receipt lists the expanded actual argument arrays. The
first rollout and first 41-test run remain separately named `attempt-1-*`.
Public projections were generated from privately preserved original bytes,
using hashlib.sha256(body.encode('utf-8')) and explicit allowed fields. The
projection receipt records original and projected file hashes. Signature,
remote readback, final ancestry and registry submission follow the signed commit
and are retained in local review state and the mailbox handoff.
