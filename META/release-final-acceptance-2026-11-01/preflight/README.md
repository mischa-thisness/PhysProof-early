# Final acceptance wrapper preparation

The final-acceptance worker targets public `main` at the exact reviewed source
`a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`, using task
`release-final-acceptance-2026-11-01`. This directory prepares the wrapper only;
the parent owns any actual attempt and its host resource guard.

`prepare-public-attempt.worker-only.py` preserves the previous reviewed wrapper
byte for byte (SHA-256
`ba0ba6fb6d2ac2c60840998badd017b6da2dd3620f48e92343c375bb561604c2`).
`prepare-public-attempt.py` accepts literal `main` in addition to the existing
`codex/` prefix, sets the agent to `Codex final acceptance worker`, and updates
the corresponding help and error descriptions. `wrapper-adaptation.diff` is
the exact old-to-new diff.

The scheduler receipt gate, required-capture failure gate, credential isolation,
exact public-ref SHA check, detached checkout and raw producer exit-3 boundary
are preserved. Reading `main` grants no mutation or publication authority.
The wrapper still stops for review: prepared is not admitted.

The two copied historical test inputs retain their bytes. The existing 70
direct predicate/capture controls run against the new wrapper; a separate
AST-level check verifies its actual identity and ten branch/SHA cases.
`validate-adaptation.py` also records syntax, whitespace and `--help` results,
command arguments, full test output and hashes in `adaptation-receipt.json`.
These are bounded fixture controls, not an actual cleanup, build or public
retrieval guarantee. No producer, clone or host scheduler was started here.

Validation command from the claimed worktree:

```sh
python3 -B META/release-final-acceptance-2026-11-01/preflight/validate-adaptation.py
```

The earlier public bootstrap, evidence review and resource limitations remain
documented in `META/release-consumer-followup-2026-11-01/preflight/PLAN.md`.
Its earlier execution deferral is historical; this wrapper adaptation applies
only to the new reviewed target above. A changed public tip must fail the
exact-SHA check until separately reviewed.
