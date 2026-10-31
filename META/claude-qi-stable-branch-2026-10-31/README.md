# Stable Lean-QuantumInfo branch for the Lean 4.36.0-rc2 pin (2026-10-31)

Mischa approved adding a stable fork branch for the pinned QuantumInfo revision ("2 yea", 22:01Z; "Do what you
think is best and proceed", 22:10Z). Mischa ran the push at about 23:00Z, because this Claude thread's
permission guard refused to create a public ref:

    git -C ~/projects/PhysProof/.lake/packages/quantumInfo push git@git.sr.ht:~thisness-us/Lean-QuantumInfo \
      9eed7dc0387f29f24f6f746163d4d9613de0c680:refs/heads/physproof-lean-4.36
    * [new branch]      9eed7dc0387f29f24f6f746163d4d9613de0c680 -> physproof-lean-4.36

Anonymous readback (`GIT_CONFIG_GLOBAL=/dev/null git ls-remote https://git.sr.ht/~thisness-us/Lean-QuantumInfo`,
2026-10-31T23:01:56Z):

    9eed7dc0387f29f24f6f746163d4d9613de0c680	refs/heads/codex/lean436-rc2-2026-10-29
    c5b75059d51f59d1e4ff6107ee1e6a35f0b17773	refs/heads/physproof-lean-4.30
    9eed7dc0387f29f24f6f746163d4d9613de0c680	refs/heads/physproof-lean-4.36

The pin itself is unchanged. `lakefile.toml` and `lake-manifest.json` name the exact SHA, never a branch, and
docs/REPRODUCIBILITY.md requires an exact revision. The new branch only keeps 9eed7dc0 reachable if the temporary
`codex/lean436-rc2-2026-10-29` branch is ever removed. The LAN Forgejo fork has neither branch and was left alone.
This commit updates the two sentences that described where the revision lives.
