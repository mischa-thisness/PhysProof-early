# review-producers: adversarial review of the producers area (s920)

Reviewer: producers review agent, 2026-10-06. Read-only on every owned file.
Inputs: DESIGN.md §1.3, §1.4, §2.2 R1-R7; impl-producers.md; `git diff` of
the 12 modified owned files plus the untracked `scripts/_input_fingerprint.py`.
Every run used either the real tree bound read-only (`bwrap --ro-bind`, lake
and lean shimmed to exit 97: scratchpad `ro.sh`) or a byte-copy sandbox under
the scratchpad (`sandbox-review-producers-1`, `-2`). /tmp is tmpfs, so a
`--reflink=always` copy is impossible there; rsync/cp byte copies were used,
with no hardlinks.

## Verdict

There is 1 major defect and 4 minor ones, plus 1 conditional blocker (a
commit hand-off). Everything else in the area matches the design and
re-validated green.

## Defects

### D1 (MAJOR): the honesty step's tolerated exit 1 also admits a Python crash

- **Where:** `scripts/refresh-dashboard-metrics.sh:78-80` (step 17).
- **What is wrong.** A Python script that dies of an uncaught exception
  exits 1. That is the same code `test-honesty-detectors.py` uses for "report
  written, verdict red" (`return 0 if all_pass else 1`, :449). So `[ "$hst" -le 1 ]`
  lets a crash through. The old `.honesty-self-test.json` is then shipped as
  if it were current.
- **The comment is false.** The comment at :75-77 says "Exit 2 (corpus
  missing) or a crash stops the refresh". It does not, and the design's §1.4
  wording has the same hole.
- **Mutation evidence** (sandbox-review-producers-1). I planted
  `raise RuntimeError(...)` as the first line of `main()`. Result: rc=1, the
  step-17 test continues, and `sha256sum -c` shows `.honesty-self-test.json`
  is unchanged.
- **Why no test catches it.** `tests/push-dashboard-prerequisites.py` only
  shadows return codes, so it cannot tell a crash from a red verdict.
- **The checker shares the hole.** `scripts/dashboard-freshness/manifest.json:55`
  has `ok_rc [0, 1]` for the fresh derivation (checker area). The fresh
  column would read the same stale store and compare it equal.
- **Fix (any one of these):**
  - before the call, take a marker (`m=$(mktemp)`); on rc 1, require
    `[ .honesty-self-test.json -nt "$m" ]`. This uses the bash builtin, so the
    pinned python3/bash probe list is unchanged;
  - or wrap `main()` in test-honesty-detectors.py so an unexpected exception
    exits 3.

  Then add a probe case: rc 1 with the report untouched must stop the helper.

### D2 (minor): a detector that exits 0 without rewriting its report is accepted as current

- **Where:** `scripts/rigor-summary.py:318` (`refresh_stale`).
- **What is wrong.** After a re-run, the code checks only that the report
  parses. It does not check that the report was rewritten.
- **Mutation evidence** (sandbox-review-producers-2). I planted `return 0` at
  the top of `detect-measurement-hygiene.py:main` and touched one .lean file.
  Result:
  - rigor-summary rc=0, "re-ran 9 of 9", and the report sha256 is unchanged;
  - the unchanged report's sha256 is recorded as current, so the next run
    says "re-ran 0 of 9 (inputs unchanged)" and never retries.
- **Mitigation already present.** The new `_input_freshness` test lists the
  detector under `stale_detectors` ("generated before the newest PhysProof
  .lean edit"), so the defect is disclosed rather than silent.
- **Why it is minor today.** All nine detectors write their report
  unconditionally when not in corpus mode (checked at each
  `open(REPORT_PATH, "w")`).
- **Fix:** take the report's sha256 or mtime before Popen and treat
  "exit 0, report unchanged" as a failure.

### D3 (minor): a failed kernel replay is relabelled as having "verified" the artifacts

- **Where:** `scripts/build-progress-observatory.py:408-410` (`replay_evidence`).
- **What is wrong.** The downgrade to `stale` happens whatever the receipt's
  verdict says.
- **Probe** (pure function call). A receipt with line 3 "Environment replay:
  3 ERRORS detected" and a different current fingerprint gives:
  - status `stale`;
  - detail "...3 ERRORS detected; replay verified artifacts since rebuilt".

  With the same fingerprint it stays `unavailable`.
- **Scope:** /progress page only.
- **Fix:** downgrade to `stale` only when the receipt's own status is
  `partial` (CLEAN); otherwise keep `unavailable`.

### D4 (minor): no regression test reaches the new producer branches

There is no test for these, either in `make test` or anywhere in `tests/`
(grep evidence):

- the R4 `--refresh-stale` paths (fingerprint skip, re-run on input change,
  fail-closed, byte-identical skip, the `_input_freshness` generated-vs-.lean
  test);
- the R5 matrix `--if-stale`;
- the R3 pillar refusals;
- the R2 `census_current` in classify-proof-kind and compute-trust-weighted;
- the R7 (ii) stale/unavailable replay branches. `tests/test-progress-observatory.py:177-179`
  calls only the old two-argument form.

`_input_fingerprint.py --self-test` is not wired into the Makefile.

The implementer's mutants and sandbox runs show the code works today. But a
regression in any of these would go green. For example, `_census_disclosure`
returning True unconditionally fails no test.

### D5 (minor): the census pair is written non-atomically, and there is now one more concurrent writer

- **Where:** `scripts/axiom-closure-census.py:605-610`. Pure is written first,
  then the census, each with a plain `open("w")`.
- **New risk.** The helper is a new writer on the publish path, and autosync
  is default-on. It does not skip while `make end` is in Phase A. So an
  autosync census query can overlap end-session.sh:457's census.
- **Effect on readers.** A reader in between sees a torn or mismatched pair:
  - `load_cache()` returns None, `census_status()` gives current=false, and
    the header says "(census stale)", so the failure is disclosed;
  - but classify's `_sorry_transitive_names` reads `{}`, so for that one
    publish the sorry_transitive bucket is empty.
- **Fix:** write each file to a temp file and `os.replace` it; write the
  census last.

### H1 (BLOCKER if omitted at commit time): untracked shared modules

- **What.** `scripts/_input_fingerprint.py` is untracked (`??`). The modified
  rigor-summary.py and axiom-dependency-matrix.py import it at module top, as
  do push-dashboard.sh and check-dashboard-freshness.py.
- **What breaks if a commit leaves it out:**
  - on the other seat or a fresh checkout, helper step 16 crashes and every
    push fails;
  - end-session.sh:410 and :428 degrade silently to "(... unavailable)".
- **Same for `scripts/_build_status.py`.** It is publish area, but
  `tests/push-dashboard-prerequisites.py` copies it.

## Checked and found correct (evidence)

- **§1.4 helper order and fail-closed behaviour.**
  - All 26 steps are in the design's order.
  - Census rc 4 and honesty rc 1 are the only tolerated codes.
  - `--no-backfill` is a correct deviation: without it, `auto_backfill_gaps()`
    (emission-analytics.py:414-415) runs `backfill-compliance.py --apply`,
    which is the gated backfill.
  - Every new flag exists in its producer (emission-analytics :407,
    extract-literature :80, test-honesty-detectors :393, update-doc-state
    :528).
- **R1 census.**
  - Real-tree read-only probe: `ilean_freshness()` gives 0 stale and 0
    missing, and `census_status()` gives current=True.
  - `--publish-mode` rc 0 (cached); `--self-test` PASS (h1-h14).
  - The lock probe uses the same `.lake-build.lock` as lake-build.sh's
    `flock 9`.
  - Default-mode callers (start-session :647, end-session :457) already
    tolerate a non-zero exit.
  - build-proof-atlas stage 1 goes through the stricter `cache_pair_usable`.
    Its default-mode census refresh refuses or fails closed, which is
    consistent.
- **R2.** The label comes from the census script's own `census_status()`.
  push-dashboard.sh:1045-1046 forwards both fields.
- **R3.** `.sorry-db` `sorrys` is the key that release-audit
  `_sorry_by_name` reads. Lifecycle callers (end-session :412,
  superend :592) tolerate a non-zero exit, and nothing imports the module.
- **R4 inputs.** The nine detectors read only PhysProof/**/*.lean. Their
  only project imports are `_lean_decl_re` and `_lean_comments` (no
  importlib). orphan-premise reads `.sorry-db` `sorrys[].{decl_name|name,
  status}` with first-wins `setdefault`, and the projection keeps file order.
- **R4 sandbox runs:**
  - run 1 re-ran 1 of 9;
  - run 2 re-ran 0 of 9, and `.rigor-suite.json` plus all nine reports are
    byte-identical;
  - swapping two `.sorry-db` rows re-ran orphan-premise only.
- **R5 projection.** It covers every field the matrix reads: node
  id/file/blocks/blockedBy (:587-599, :967-968, :996) and chain
  name/direct_user_names (:626-627). Validation experiments come from
  PhysProof/Validation/*.lean, which the glob covers. The real `.sorry-db`
  has no duplicate node ids, and all edges are strings, so sorting cannot
  raise.
- **R6.**
  - UTC `computed_at`: node parses `...123456+00:00` correctly.
  - The only consumers are the client relTime calls (client-app.js:3504,
    :4108).
  - The worker stores universe metrics verbatim.
- **R7.**
  - envcheck `--fingerprint` exits before any install, replay or write
    (envcheck.sh:178-181): 0.48 s, 64-hex output.
  - `review_lag_commits` handles a revision this clone does not know.
  - The receipt reader's reference `.publication-receipt.json` is filtered by
    `poRepoFile`, so the page shows no dead repository link.
  - The progress summary line does not render replay status, so the
    checker's sandbox (no .lake) cannot produce a false STALE from R7 (ii).

## Validation re-run by this reviewer

| Command | Result |
|---|---|
| `python3 -m py_compile` on the 11 owned .py files (PYTHONPYCACHEPREFIX in scratchpad) | all OK |
| `bash -n scripts/refresh-dashboard-metrics.sh`, `bash -n scripts/envcheck.sh` | OK |
| `tests/test-axiom-census-cache.py` (ro) | Ran 27, OK |
| `tests/push-dashboard-prerequisites.py` (ro) | Ran 8, OK |
| `tests/test-progress-observatory.py` (ro) | Ran 26, OK |
| `tests/header-producers-regression.py` (ro) | Ran 3, OK |
| `_input_fingerprint.py --self-test` (ro) | PASS (10) |
| `axiom-closure-census.py --self-test` (ro) | PASS h1-h14 |
| `axiom-dependency-matrix.py --self-test` (ro) | PASSED (9) |
| `axiom-closure-census.py --publish-mode` (ro) | rc 0, cached |
| `envcheck.sh --fingerprint` (real tree; writes nothing by code) | rc 0, 0.48 s |
| D1 mutant (honesty crash) | rc 1 tolerated, store unchanged: defect confirmed |
| D2 mutant (detector exits 0 without writing) | rc 0, 9/9 "re-ran", next run 0/9: defect confirmed |
| D3 probe (`replay_evidence`, ERRORS receipt) | `stale` + "verified" wording: defect confirmed |

Observation, not attributed to this area: the real tree's
`.axiom-closure-census.json` already carries `olean_max_mtime` (generated
2026-10-07T02:15:17Z). Its `.rigor-suite.json` carries `refresh` with
actionable 40 (02:15:45Z). So the new census and rigor code already ran
once in the real tree, outside the implementer's read-only sandbox.
