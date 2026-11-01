# Bounded local hook rollout

This helper replaces only the installed mailbox runtime and the four previously
identified mailbox hook commands. It preserves every other JSON value, checks
the reviewed source hash, and compares input bytes again before each atomic
replacement. This is cooperative drift protection, not a transaction spanning
all configuration files or a fence against arbitrary same-user writers.

The shell wrapper buffers stdout until the process succeeds. Missing runtime,
argument failure, or timeout produces one empty JSON object with exit 0.
`timeout --kill-after=0.2s 3.5s` bounds a SIGTERM-ignoring process inside the
host's existing five-second hook limit. The mailbox implementation separately
limits notification content and handles hook-mode errors. A successful file
installation does not establish host reload, delivery, reading or acknowledgment.

Run the isolated controls with:

```sh
python3 META/agent-mailbox-2026-10-30/maintenance-2026-10-31/install/test-install-runtime.py
```

The controls exercise preservation of unrelated settings, idempotence, missing
runtime, exit 2 with and without partial stdout, a SIGTERM-ignoring timeout with
partial stdout, concurrent input drift, and a failure after the first of three
file replacements. The latter must retain the entire plan, completed steps,
failure phase and private backup locations. No test calls a live recipient hook.

For the reviewed runtime, run `install-runtime.py` with `--source`, its exact
`--expected-source-sha`, and an evidence `--receipt` path. Without `--apply` it
only plans the changes. Review the plan before the separate `--apply` call.
Full configuration backups stay in the private Git-common mailbox state,
outside tracked evidence. The receipt contains hashes and paths only.

## Rollback and retirement

Inspect the receipt first; a failed rollout may have replaced only some files.
For an applied file whose current bytes still match the receipt's after hash,
the private before file may be restored atomically, preserving its original
mode. Verify the before hash first. If settings have changed since installation,
invert only the identified mailbox command entry in the current JSON and
preserve subsequent foreign settings; do not restore an entire old JSON file.

Before retirement, inspect the owning sessions for mailbox-related periodic
or native in-conversation schedules and disarm the verified owned schedules.
Record owner confirmation; removing hooks or runtime alone does not stop them.
The old Codex upgrade heartbeat was already deleted, so do not recreate it or
assume it remains present. Preserve unrelated schedules.

Retirement removes only these mailbox hook entries before removing the runtime.
Preserve the SQLite message/acknowledgment history and routing audit. Returning
to an older runtime after use of the new routing/wake schema requires a reviewed
compatibility decision: an old binary is not an automatic rollback for new
state. Keep the safe shell wrapper if a compatible runtime is retained.

No main checkout, proof source, toolchain pin, registry integration disposition,
standing harness instruction, or periodic automation is changed by this helper.
