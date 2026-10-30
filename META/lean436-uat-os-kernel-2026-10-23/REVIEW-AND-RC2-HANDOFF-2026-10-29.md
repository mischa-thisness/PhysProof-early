# Preserve two compatibility repairs before the RC2 upgrade

Mischa relayed the 2026-10-29 coordination decision: Gemini Argon owns main and
the pending proof-submission integration; Codex prepares RC2 on the isolated
pre-mainline-upgrade source. The requested destination branch is
codex/lean436-rc2-prep-2026-10-29.

The retained base is 65c68f3c20120a69c312dffe8f71fbf4e0810b7d. This commit
preserves the two existing uncommitted repairs in their owner checkout before
creating the requested successor branch. The old claim will be released only
after this preservation commit; the successor obtains its own exact claims.

An independent Codex reviewer compared the base and current files. Three
proof-body substitutions reproduce the current files byte for byte: exposing
the existing one-input, one-hidden-unit, one-output ReLU network before simp in
ItFromBitUAT, and removing two no-progress dsimp steps before split_ifs in the
Wilson kernel. All other source bytes, including declaration headers,
computational definitions, guards, options, imports and physical witnesses,
are unchanged. No admissions, axioms, native evaluation shortcuts or
transparency options were added.

The surviving October 24 wrapper receipt records exit 0, unchanged inputs and
18,261 completed jobs. All 79 recorded input hashes and the wrapper hash were
rechecked against the current files on October 29. This is a targeted RC1 build
with private reused dependency artifacts. The review did not rerun compilation
or independently re-audit installed dependency binaries. It does not establish
RC2 compatibility, a full-project build, fresh replay or strict certification.

The RC2 successor will upgrade Lean, Mathlib and the QuantumInfo fork, validate
all three dependency libraries, refresh the exact lockfile and any applicable
ProofWidgets sidecar policy, and run the full project wrapper build. Mainline
integration remains with Argon; the successor will await that integration
before merging main's newer scientific source.
