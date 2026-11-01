# Messages arrive without granting authority

The bounded mailbox maintenance is implemented, tested and installed locally.
Forty isolated mailbox tests and five installation failure-control tests pass.
Hook notifications contain no peer subject, body, task text or other arbitrary
message fields. Codex gets one bounded native queue attempt for a new incoming
message; a timeout remains an unknown outcome and is not automatically retried.
Claude and Gemini still receive through their existing hooks at task boundaries.
No periodic polling process or replacement conversation was created.

Mischa directly approved the proposed next-step plan with “Do what you think is
best” on 2026-10-31. This continues the existing `agent-mailbox-2026-10-30`
worker task and reviewed predecessor `5821903065c2d93f5ac8b84b09056e0384ac58e5`
in its recorded worktree. A supplemental related claim,
`agent-mailbox-test-wiring-2026-10-31`, owns the one-line Makefile change that
wires the suite into `make test`. No Lean file or dependency pin changed.

## Evidence and boundaries

- [Implementation report](implementation/README.md) and
  [validation receipt](implementation/validation-receipt.json): all 40 fixture
  tests, Python parsing, diff whitespace and scoped documentation checks pass.
  Fake queue executables test transport semantics without waking live agents.
- [Installation controls](install/fixture-receipt.json): five isolated tests
  cover missing runtime, exit 2, partial output, a SIGTERM-ignoring timeout,
  unrelated JSON settings, concurrent input drift and partial rollout failure.
- [Installation receipt](install/receipt.json): the runtime and all four owned
  hook commands were replaced and read back. Unrelated JSON values and original
  file modes were preserved. Private before files remain outside Git. Runtime
  SHA-256 is `a7fb11f610699d7c221f340d46a0e32f3ee36117353fce08939cd2259128bc55`.
- [Claude route receipt](install/claude-route-update.json): native metadata and
  `claude-paper-rebind-2026-10-31` bind existing session
  `7745e4c2-e2f9-4520-9eab-723c9a036666` to the named integrator worktree. An
  audited compare-and-swap replaces the old E8 route and retains pending mail.
  Public evidence retains the route and metadata hash. Route configuration is
  not evidence of a new hook offer or recipient acknowledgment.
- The normal test umbrella includes the new suite (`make -n test` readback).
  The whole repository test umbrella and Lean build were not rerun for this
  Python-only revision. The integrator validates the merged tree separately.

The implementation includes per-seat pending ages and runtime hashes. Effective
routes live in the SQLite route journal; old binaries ignore it. See the
[rollout/rollback instructions](install/README.md) before downgrading. Installed
file readback, host reload, notification, acknowledgment and actual work remain
separate evidence states.

## RC2 follow-through

During observation, Gemini had already claimed
`gemini-rc2-gates-and-envcheck-2026-10-31` from
`8662eb646037bcf304b973d225dbe65f7fb7b19a`, including the replay helper and stale
validation trails. Codex retained that ownership and sent a read-only diagnosis
instead of starting a competing implementation or heavy replay. Message
`fcd9d259-800d-4d72-963d-fc1eaa434a39` identifies imported-region lifetime cleanup
inside `#eval` as a hypothesis for exit -11, not a reproduced root cause. It
requests real private-declaration rejection controls and the complete final
module/private-part census. The earlier failed replay is still a failure.

Claude's paper rebind is submitted as
`4054be519b32e760247ff28b890a387093cd28a5`. Claude retains main and publication.
This worker changes neither checkout. Lean, Mathlib and QuantumInfo pins remain
fixed. Off-LAN QuantumInfo resolution remains unverified; no branch was moved.
The source-bound six-checker acceptance remains scoped to four named theorem
dependency closures, not the whole repository or retrospective 149-name record.

Signed submission, remote readback, merged-tree review and eventual canonical
integration are recorded separately after this report. The standing-rules patch
`b922e724a2753c7a15420ea1e48119c3f373533a` remains an integrator follow-up after
this mailbox revision, with applicability checked against current main.
