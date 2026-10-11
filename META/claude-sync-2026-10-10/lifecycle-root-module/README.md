# Root module in the session lifecycle (2026-10-11 UTC)

Author: Claude. Mischa chose "Fix scripts" on the coordinator's decision card
in the project chat at 02:42:52 UTC. Pushing waits on Mischa's answer in the
thread. This follows
[compassionate-decision/README.md](../compassionate-decision/README.md), whose
independent review listed six lifecycle sites that still left `PhysProof.lean`
out of a key the census and the build pill include.

## What changed

The root module's import list decides which modules are built and censused, so
every check of "is this still current?" has to see it. The review's six sites,
and the two siblings named in the same findings:

| Site | Before | After |
|---|---|---|
| `_session-lib.sh` `check_lean_changes` (used by `end-session.sh` `derive_build_status`) | own `find` over `PhysProof/`, `lakefile.*`, `lean-toolchain` | asks `_build_status.py --newer-than` |
| `start-session.sh` build cache | a second copy of that `find` | both legs call `check_lean_changes` |
| `closeout-build-guard.sh` stamp leg | the same `find` | `_build_status.py --newer-than`, lists what moved |
| `doc-freshness-guard.sh` (sibling) | `find` over `PhysProof/` only | `_build_status.py --newer-than` |
| `dashboard-autosync.sh` `trigger_reason` | compared `HEAD:PhysProof` | `_tree_identity.py behind` |
| `freshness-watchdog.py` (sibling) | compared `HEAD:PhysProof` | `_tree_identity.behind_reason` |
| `push-dashboard.sh` publish | `tree_dirty` from `git status -- PhysProof` only | `_tree_identity.publish_fields`: adds `physproof_root` and `source_dirty`; `tree_dirty` keeps its meaning |
| `build-proof-atlas.py` stage 1 | ilean gate over `PhysProof/**` | root module added to the gate and the cache key; stage 2 still parses modules only |

Two shared definitions now carry the key, so producers and consumers cannot
drift apart again:

- `scripts/_build_status.py` already defined the build inputs for the
  dashboard pill (`PhysProof/**/*.lean`, `PhysProof.lean`, `lakefile.*`,
  `lake-manifest.json`, `lean-toolchain`). The new `inputs_newer_than` and
  `--newer-than FILE` expose that set to the four shell sites. As a result,
  `lake-manifest.json` also invalidates the stamp there now, as it already did
  for the pill. The review found no lifecycle step that rewrites
  `lake-manifest.json` or `PhysProof.lean` after the stamp is written.
- `scripts/_tree_identity.py` is new. A publish records:
  - `physproof_root`, the blob `HEAD:PhysProof.lean`, beside `physproof_tree`;
  - `source_dirty`, a dirty flag over `PhysProof/` and `PhysProof.lean`.

  `tree_dirty` keeps its old scope (`PhysProof/` only). Data reaches the live
  site through `make end` and autosync without a code deploy, and the deployed
  client words `tree_dirty` as "under PhysProof/". The new client wording in
  `roadmap.js`, `client-app.js` and `honest-ledger.js` prefers `source_dirty`
  and names `PhysProof.lean` only when a publish carries it. Each client
  therefore words each publish as it was measured, in either deploy order.

  A record written before `physproof_root` existed is judged by the root
  module at its `git_hash_full`, so an existing record triggers a republish
  only when the root really moved. When neither is available (no field, and
  that commit is missing locally), the check reports that the shipped root is
  unknown, which leads to a republish rather than a "current" verdict.

  The CLI (`behind`) exits 0 when HEAD is behind the record, 3 when it is
  current, and 4 when `HEAD:PhysProof` cannot be read. Python's own exit
  codes (1 for a crash, 2 when it cannot open the helper) are never read as
  "current" or "no verdict": `trigger_reason` republishes on them.

## Evidence

- `tests/test-root-module-lifecycle.py` has 31 tests and is wired into
  `make test`. Each test runs the real code:
  - whole scripts (`closeout-build-guard.sh`, `doc-freshness-guard.sh`);
  - the marked build-cache block cut from `start-session.sh`;
  - `trigger_reason` cut from `dashboard-autosync.sh`;
  - `push-dashboard.sh`'s own publish block, its meta handoff and its record
    writer;
  - the Python modules, imported by path.

  The four build-stamp sites are checked against every kind of build input,
  and the fail-closed paths are checked too. Git runs with global and system
  config disabled, in subprocesses and in-process, and the tests do not
  inherit `STRICT`, `SKIP_*` or `GIT_*` from the caller. All 31 pass, with or
  without those variables set.
- Mutation checks run on copies of `scripts/` taken from git:
  - Against the pre-fix scripts at `cd03de8b0`, 22 of the 31 tests fail or
    error, including a root-module case at every site. Two edits were needed
    to run them at all: build-cache markers added around the old
    `start-session.sh` block so it can be cut, and the current
    `_tree_identity.py` copied in as a fixture. Run on the unmodified old
    scripts, those test classes error instead. The 9 that pass are controls,
    or exercise only the copied fixture.
  - Against the first version of this fix, 4 fail: the `source_dirty` flag (3)
    and the republish when Python cannot run the helper.
- Independent review of that first version (`review-workflow.json`, which
  calls it `a9e7a4b7c`, a local commit amended before publication). Six
  reviewers each took one dimension, three skeptics with different lenses
  judged each finding, and a completeness critic closed the review.
  - Findings: 16 of 21 were upheld by at least 2 of the 3 skeptics, none of
    high severity. This commit addresses 13 of them. The other three concern
    neighbouring consumers (the rigor contract, the Progress row and
    graph-audit's atlas check), and the commit that follows this one fixes
    them.
  - The two upheld medium findings: the build-stamp tests checked only the
    root edit, and the rigor contract reported a false STALE after a
    root-only commit.
  - The critic added two. Tests could inherit `STRICT` or `SKIP_*` (fixed).
    It also said the attribution above was invented, which the project record
    refutes: the decision card shows the choice by Mischa's account at
    02:42:52 UTC.
- The dashboard smoke test and the browser tests pass on this code.
- Read-only checks on the live main checkout: `--newer-than` lists nothing,
  in agreement with the pill (`clean`). The identity check against this
  seat's 2026-10-09 record reports the tree as moved, which the old check
  also reported.

## Not changed

- `scripts/_input_fingerprint.py` `TREE_GLOBS`. Adding the root would reset
  every ship record's fingerprint, so that is Mischa's call. A row sees a
  root edit through its own manifest inputs when they list `PhysProof.lean`,
  as the census and build rows do.
- `scripts/generate-guards.py`, the kernel-sorry cache key. The review split
  1–1. Both voters agreed that scenario (a) occurs: after a root-only import
  removal, `axiom-closure-census.py --self-test` fails because
  `.kernel-sorry-db` still lists the removed module's names. The dissenter
  placed it off every deploy and publish path, since it is reached only
  through the manual self-test. For scenario (b), the dissenter argued that a
  root-aware key would not change the outcome, because guards are inserted
  into orphaned modules whatever the cache holds.
- The census-contract looseness the reviewer of `77aee43fd` noted (1e-3 s
  lean tolerance, an older olean rule, no `.ilean` check). It predates both
  fixes.

## Neighbouring consumers keyed on their producers (second commit)

The review found three consumers whose key differed from the producer they
check, all in the same family as the lifecycle sites:

| Consumer | Producer | Before | After |
|---|---|---|---|
| `check-dashboard-freshness.py` `contract_rigor_inputs_current` | `rigor-summary.py` and its detectors, which walk `PhysProof/` as text and never read the root | `77aee43fd` had added `PhysProof.lean`, by analogy with the census | `PhysProof/**` only, in the contract and in the rigor row's manifest inputs |
| `manifest.json` Progress line row inputs | `build-progress-observatory.py` `source_files`, which fingerprints `PhysProof.lean` | `PhysProof/**` only | adds `PhysProof.lean` |
| `graph-audit.py` atlas freshness | `build-proof-atlas.py` stage 1, which now records `PhysProof.ilean` in `ileanMaxMtime` | newest `.ilean` under `PhysProof/` only | adds `PhysProof.ilean` |

The first was the costly one. After a root-only commit, `rigor-summary.py
--refresh-stale` correctly re-ran nothing, but the contract then called the
detector reports stale. Unless the root moved after the ship, that verdict
was STALE, not INCONCLUSIVE, and a STALE fails deploy Layer 5.

`tests/test-freshness-producer-keys.py` (4 tests, wired into `make test`)
runs each consumer against a throwaway tree. The Progress-row test checks
that the row's input globs cover every file the producer fingerprints. On the
earlier scripts, 3 of the 4 tests fail; the one that passes is the control (a
module edit still reads STALE).

