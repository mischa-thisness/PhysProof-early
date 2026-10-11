# Compassionate Decision integration and the census-contract false STALE (2026-10-11 UTC)

Author: Claude, at Mischa's request ("yes" to merging, pushing and republishing).

## Integration

`082541040` adds the two Lean files that the published paper cites,
byte-identical to Codex's 2026-10-09 originals, and imports both from the root.
The targeted build ran 2188 jobs (`targeted-build.log`) and the full build ran
9002 jobs (`full-build.log.gz`). The uncached audit covers 31 roots and finds
standard axioms only.

`make deploy` passed layers 1–4. Layer 5 reported one value as STALE:
`census_current: shipped True ≠ fresh False` (`deploy.log`).

## Cause of the STALE

The census was current: `census_status()` returned true. Since 87cb6529c,
`axiom-closure-census.py` includes `PhysProof.lean` / `PhysProof.olean` in its
freshness key. The freshness checker's independent `derive_census_contract`
still globbed only `PhysProof/**`. Adding imports left the root module as the
newest source, so the checker's newest-source mtime disagreed with the census
key. The interrupted hydrogen deploy of 2026-10-10 hit the same false STALE.

## Fix

- `derive_census_contract` and `contract_rigor_inputs_current` now include the
  root module.
- In `manifest.json`, the census row and rigor row list the root as an input,
  so a root-only edit after a ship reads as INCONCLUSIVE ("the tree moved"),
  not STALE.
- `tests/test-census-contract-root-module.py` has six cases. Three mutants each
  fail at least one: root ignored (the pre-fix checker), root olean ignored, and
  root substituted for the submodules instead of combined with them by max. The
  test is wired into `make test`. The existing freshness suite still passes
  (58 tests).
- The full-tier freshness check against the live site, using the fixed checker,
  reports 0 STALE, 0 FIDELITY, 0 REGRESSED and 0 INCONCLUSIVE
  (`post-fix-full-freshness.json`).

## Independent review (`checker-review-workflow.json`)

A correctness reviewer judged the fix sound: it never accepts a census that the
old code rejected. A second reviewer tried and failed to refute the diagnosis.
A sweep, with two skeptics per finding, confirmed that the same root-module
omission exists elsewhere. These sites are not fixed here:

- `scripts/_session-lib.sh` (close-out stamp check)
- `scripts/start-session.sh` (build-cache hit)
- `scripts/closeout-build-guard.sh`
- `scripts/dashboard-autosync.sh` (tree identity)
- `scripts/push-dashboard.sh` (dirty flag)
- `scripts/build-proof-atlas.py` (stage 1 freshness gate)
- `scripts/_input_fingerprint.py` `TREE_GLOBS` (the ship-record fingerprint;
  changing it would reset every ship record's fingerprint)

The reviewer also noted pre-existing looseness that predates this fix: a 1e-3 s
lean tolerance against the census's 1e-6 s, an older olean rule, and no
`.ilean` check.

## Follow-up (2026-10-11)

The six lifecycle sites listed above, and the two siblings named in the same
findings (`doc-freshness-guard.sh`, `freshness-watchdog.py`), now include the
root module. See [../lifecycle-root-module/README.md](../lifecycle-root-module/README.md).
`_input_fingerprint.py` is still unchanged, for the reason given above.
