# PhysProof optimization audit (verified)

Read-only audit of `/Users/m/projects/PhysProof-alpha` at `f965fdf84`, 2026-10-12/13. Nine dimension investigators produced 101 findings; seven skeptical verifiers re-checked every one (55 confirmed, 45 corrected, 1 refuted); an effort-allocation investigator and a completeness critic added 13 more, whose key claims were spot-checked by the orchestrator where marked. Nothing in the repository was modified.

Governance levels follow AUTONOMY.md (L0/L1 auto, L2 proposal or s837 blanket for tooling, L3 propose-and-wait, L4 owner-only). Impact 1-5 is the verifier-adjusted score.

## Caveats

- Satellite vantage point: timings, worktree sizes and the promisor pack are this Mac; legion-side behaviour was inferred from tracked logs and the public dashboard.
- During the audit another actor cleaned the working tree (~08:36 2026-10-13) and a Codex process plus build processes were active; git-status-based claims should be rechecked on legion.
- One audit side effect: a read-only grep mentioning `lake build` tripped the project's PostToolUse auto-emit hook, publishing a spurious "PASS · full" build event (id 8572b455, 2026-10-13T04:03Z) to the public feed; its local archive record was later deleted by the tree clean. The real build at that commit passed (05:01Z).
- Units: MiB for git/tree measurements unless stated (588.7 MiB = 617.3 MB).

## 1. Stop the evidence-bundle growth (the dominant repo-size problem)

### FOOTPRINT-02 — October evidence-bundle regime tripled the tree in a week; adopt digest-not-dump receipts with sha256 manifests

**Verdict:** confirmed · **impact** 5 (orig 5) · **level** L3 (orig L3) · effort M · action change

**Verified:** Confirmed: META grew from 2.4 MiB (09-01) to 588.7 MiB (72% of an 815 MiB tree) via Codex-integrator evidence commits; adopt hashed digest receipts (L2 tool) and amend COORDINATION.md's evidence clause (L3).

**Corrections:** Timeline reproduces: META 2.4 MiB/125 files (09-01) → 54.2 MiB (10-05 00:00; equals the investigator's '10-01' point because no first-parent commits landed 09-29..10-05 10:04) → 255.3 MiB (10-10 00:00) → 588.7 MiB = 617.3 MB / 12,116 files at HEAD; tree 188.1 → 814.8 MiB (854.3 MB) / 18,798 files. The '10-05: 8,267 files / 274.5 MiB' point is end-of-day 10-05. COORDINATION.md requires evidence to be a regular file in the tree with matching SHA-256 but does not require full logs, so a small receipt satisfies it. No in-repo script produces the bundles (git grep empty). The bulk was committed by Codex-integrator commits (868324ce8, f0cc2bc0b, 6b18f822d, tarball commits 10-07..10-10), with tarballs force-added past .gitignore — so the policy must bind that seat and its hook path. Weekly packed-bytes figures (W41 138 MiB) were not independently recomputed; the tree-level growth (+540 MiB raw in 7 days) supports the magnitude.

**Assessment:** Sound and the highest-value structural fix; it shares a root cause with FOOTPRINT-03/04 and RECORDS-01/03/04/05/07/08 and should be merged with them into one receipt+guard+store design. L3 is right because it changes the COORDINATION.md evidence clause; the tool itself is L2 under s837. Existing bundles stay (L4 to remove).

<details><summary>Investigator detail</summary>

**Description:** Between 2026-10-05 and 2026-10-12 the tracked tree grew from 8,267 files / 274.5 MiB to 18,798 files / 814.8 MiB; META went 72.9 → 588.7 MiB (2.4 MiB on 2026-09-01) and is now 72% of the checkout. ISO week 41 added 138 MiB packed versus 3.1 MiB/week for weeks 31-40; week 42's first 2.5 days added 43 MiB. The bytes are evidence bundles under META/<topic>-2026-10-DD/ and META/s9xx-*/: 1,856 .gz files (136.8 MiB), 292 Lean build logs (136.5 MiB; four near-identical 5.77 MiB *-full-build.log in META/hydrogen-recoil-936 alone), 272 PNG screenshots (49.4 MiB; one PNG committed 16 times), 46 fingerprint manifests (56.6 MiB, 15 distinct). No script in scripts/ produces aux-N.before/after.gz, tracked-before.json.gz or reader-screenshots/ — they are hand-rolled per session — and docs/COORDINATION.md:205-226 requires `--evidence` paths to be regular files in the tree, which pulls whole bundles into git. Proposal: (a) L2 shared tool scripts/evidence-receipt.py writing one small in-tree receipt per check (commands, exit codes, tool versions, first/last lines + every error/warning line + summary counts of each log, sha256 and byte size of every artifact) and parking full logs/screenshots/gz in an untracked content-addressed store (.state/evidence/<sha256>, mirrored to legion or a bucket) — the same pattern docs/REPRODUCIBILITY.md:50-57 already mandates for CI receipts; (b) L3: COORDINATION.md accepts that receipt (already hashed) as the evidence file; (c) the guard in FOOTPRINT-03. Existing bundles stay as records.

**Impact:** Stops a trajectory of ~130 MiB packed and ~1,300 files per day (6-month extrapolation +3.4 GiB packed / +200k files, versus +80 MiB at the pre-October rate); keeps clean-checkout CI and satellite clones in the hundreds of MB, keeps git status/census/greps fast, and preserves verifiability through hashes.

**Risk:** Off-git evidence must be durably mirrored (sr.ht cannot host it, CI artifacts expire): the receipt's sha256 detects loss but cannot recover it. The policy must be agreed with the Codex integrator seat that produces most bundles. Already-committed bundles are records and must not be deleted (L4).

**Governance:** The receipt tool and store layout are infrastructure (L2 under the s837 blanket). Changing the evidence clause of docs/COORDINATION.md and setting an always-on evidence policy is a lifecycle/contract redesign (L3). Deleting existing bundles would be L4 and is not proposed.

**Prior art:** .state/README.md ('New cache and audit tools should use .state/cache/ and .state/audits/'; receipts snapshot bytes); docs/REPRODUCIBILITY.md:50-57 (receipts and SHA-256 live outside the source commit; archive evidence externally before expiry); docs/audit-archive/AUDIT-2026-07-28.md:349-356 (.work/ 'scratch that got committed … main driver of the 545 MB pack' — the same pattern now recurring under META); .gitignore:157-160 (regenerable test PNGs). No .proposals.json entry or DIRECTIVE addresses evidence-bundle size.

**Evidence:** meta-growth.txt (git ls-tree -r -l at first-parent commits before each date): 09-01 3,980 files/188.1 MiB (META 126/2.4); 10-01 6,059/251.8 (2,086/54.2); 10-05 8,267/274.5 (4,119/72.9); 10-09 13,203/466.9 (7,491/251.1); HEAD 18,798/814.8 (12,116/588.7). tree-results.txt weekly new packed MiB: W31-W40 = 9.6, 2.3, 2.2, 2.2, 1.4, 4.4, 3.3, 2.9, 1.9, 0.9; W41 = 138.1 (gz 71.3, META 26.4, png 22.2, root 5.6; +8,773 files); W42 = 43.2 (+3,979). meta-results.txt: 104 META dirs named *2026-10-DD* = 332.8 MiB/6,022 files; 49 s9xx-* dirs = 135.6 MiB; top dirs hydrogen-recoil-936 74.2 MiB, glossary-stable-living-proof-2026-10-12 56.0 MiB/822 files (697 .gz), wilson-sign-integration-2026-10-12 35.4. `git grep -lnE 'aux-[0-9]|tracked-before|reader-screenshots|full-build\.log' -- scripts Makefile tests` → only test harness files, no producer. `git log -3 -- META/glossary-stable-living-proof-2026-10-12/checks` → 'evidence: ...' commits on 2026-10-12. docs/COORDINATION.md:205-226 (evidence must be regular files in the caller's worktree, hashed).

**Verifier checks:** git ls-tree -r -l at first-parent commits before 2026-09-01, 09-21, 10-05, 10-10 and at HEAD; git log per-day commit counts Oct 1-12; read docs/COORDINATION.md 198-232, docs/REPRODUCIBILITY.md 15-60, scripts/verify-checkout.py run_step; git grep for producers of aux-N/tracked-before/reader-screenshots in scripts/Makefile/tests/.githooks; git log --diff-filter=A on sample bundles and tarballs.

**Prior art found by verifier:** .state/README.md (receipts not committed into the source they verify); docs/REPRODUCIBILITY.md; docs/audit-archive/AUDIT-2026-07-28.md:349-356 (.work/ precedent); DIRECTIVES s920 approves clean-checkout CI. No proposal in .proposals.json (151) covers evidence-bundle size.
</details>

### RECORDS-01 — Adopt digest-not-dump for build/console logs and guard META auto-staging

**Verdict:** confirmed · **impact** 5 (orig 5) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed: closeout auto-stages META/ with no guard and Codex-integrator commits force-add raw logs/tarballs (165 MB of raw logs in six weeks); adopt digest receipts plus a pre-commit size/kind guard (L2), implemented once with FOOTPRINT-02/03.

**Corrections:** Mechanism confirmed: `tracked_dirs=(PhysProof/ JOURNAL/ scripts/ dashboard/ dashboard-v2/ docs/ tests/ Papers/ META/ .claude/sessions/ .devlog/)` → `git add "$PROJECT_DIR/$d"` with no size/kind guard; pre-commit has gitleaks, bound-widening and journal checks only (it is 96 lines, not 30). HEAD .log blobs: 801 blobs, 204.9 MiB raw → 9.0 MiB packed; the 6.05 MB hydrogen logs pack to ~63 KB each. Correction on the bypass mechanism: `git add META/` honours .gitignore, so the 16 tarballs and the largest bundles arrived via explicit/force adds in Codex-integrator commits (10-07..10-12), not via the closeout auto-stage — the guard therefore belongs in .githooks/pre-commit (shared through core.hooksPath), with _session-lib.sh as a second line.

**Assessment:** Right structural fix; digest shape already exists in verify-checkout.py run_step. Implement once together with FOOTPRINT-02/03 and RECORDS-03/04 (same root cause). L2 under the s837 blanket is defensible for hook+helper+convention; the COORDINATION.md clause change in FOOTPRINT-02 is the L3 part. Keep gzipped raw logs for failing builds; continuity-pinned .log paths (26) must keep resolving.

<details><summary>Investigator detail</summary>

**Description:** Stop committing raw Lean build/console logs (and other probe output) under META/ by default. Convention: a closeout evidence entry is a digest file (sha256 of the raw log, exit code, job count, per-file warning/error counts, last 20 lines, producing command, commit sha) plus the raw log gzipped only when the session explicitly asks for it (or externalized per RECORDS-07). Enforce with a staged-file guard in .githooks/pre-commit (or in scripts/_session-lib.sh before `git add META/`) that refuses raw kinds (*.log, *.out, *.console.log, *.txt build captures) over a cap (e.g. 256 KB) unless an override token is present in the commit message. scripts/verify-checkout.py already emits exactly this digest shape (exit_code + log name + log_sha256 per step), so the helper can reuse its run_step format.

**Impact:** Removes the single largest growth driver (~165 MB/6 weeks of raw logs; ~28 MB/day average since 09-21) while keeping verifiability (sha256 + exit + warnings). Cuts per-clone/worktree checkout size and `git grep`/`git status` time; keeps journals and continuity records untouched.

**Risk:** Sessions that later need the full log for forensics would only have the digest unless the gz copy is kept; mitigated by keeping gzipped raw for failing builds (exit != 0) and by RECORDS-07 externalization. Continuity records already pointing at 26 .log paths must keep resolving (forward-only rule).

**Governance:** Tooling/lifecycle change under the s837 blanket L2 (new hook/guard + helper script + convention doc); touches no Lean statement, public count or taxonomy. Changing scripts/_session-lib.sh closeout staging is lifecycle-script territory, so file as a proposal with the guard default-on and an explicit override.

**Prior art:** .state/README.md: 'Receipt directories are create-only and not committed into the source they verify'; scripts/verify-checkout.py receipt schema (exit_code + log_sha256); .gitignore:216-230 (s820/s891) already declares per-session build logs 'scratch: the verdict that matters is recorded in the journal'; emit.sh:197 (s883) 'telemetry has negative information value'. No proposal among the 151 in .proposals.json covers META retention or log digests.

**Evidence:** META raw logs: raw:build-log 158 files 84.6 MB + raw:other-log 2,087 files 63.5 MB + console-log 6 files 9.5 MB (meta-compose.out); unique log/out blobs 130.2 MB. Largest: 4 x 6.05 MB META/hydrogen-recoil-936/*-full-build.log (differ in 18,352 of 46,323 lines; same tree), 5.82 MB wilson-glossary-integration-2026-10-12/private-full-build.log, 4 x 4.77 MB s911-borel-mult/probes/build_full{,2}.{log,out}. Sample digest: 6,050,343 B log → gzip 433,351 B (14:1) → digest ≈33.7 KB (5,285 warning lines over 448 files collapse to per-file counts + tail). Since 2026-09-01: 165.9 MB raw log/out added (27.2% of 609.7 MB). Mechanism: scripts/_session-lib.sh:104-112 `tracked_dirs=(... META/ ...)` → `git add META/`; .githooks/pre-commit:1-30 has only gitleaks + bound-widening checks. scripts/verify-checkout.py:62-74 run_step records exit_code, log, log_sha256.

**Verifier checks:** Quoted scripts/_session-lib.sh:108-112; read .githooks/pre-commit fully (96 lines) and grepped for size/type checks; scripts/verify-checkout.py:62-73; cat-file objectsize vs objectsize:disk for HEAD .log blobs and the hydrogen full-build logs; git log --diff-filter=A on tarballs and sample bundles; .gitignore:55/230.

**Prior art found by verifier:** .state/README.md receipts clause; scripts/verify-checkout.py receipt schema; .gitignore:211-230 (s820/s891); emit.sh:197 (s883). No proposal among 151 in .proposals.json covers META retention or log digests.
</details>

### FOOTPRINT-03 — Stop committing pre-gzipped/tarred evidence and add a pre-commit size/type guard

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort S · action add

**Verified:** Confirmed: gz/png/tarball evidence packs at 96-100% versus 4% for plain logs and 16 ignored tarballs were force-added; add a staged-file size/type guard to .githooks/pre-commit (L2), shared with RECORDS-01/03.

**Corrections:** HEAD .gz blobs excluding tarballs: 702 blobs 80.3 MiB raw → 76.9 MiB packed (96%); 16 .tar.gz 17.1 MiB → 17.1 (99.9%); .png 174 blobs 96.7%; .log 801 blobs 204.9 MiB → 9.0 MiB (4.4%); .json 15.2%. integration-full-build.log 6,050,343 B packs to 63,041 B. `*.tar.gz` ignored since c6680543e (2026-03-14); the 16 tarballs were explicitly/force-added in six Codex-integrator commits on 10-07/08/10. pre-commit has gitleaks, bound-widening and journal checks only — no size/type guard (hook is 96 lines, not 30).

**Assessment:** Correct. Because `git add META/` honours .gitignore, the closeout auto-stage is not how the tarballs got in; the pre-commit hook (shared via core.hooksPath=.githooks) is the right chokepoint and also covers integrator commits. Same guard as RECORDS-01/03 — implement once. L2 under s837 is right; provide an env override.

<details><summary>Investigator detail</summary>

**Description:** Gzipped blobs defeat git's delta+zlib compression. The 702 distinct .gz blobs in history occupy 76.9 MiB packed for 80.3 MiB of content (96%), while plain-text build logs pack at 1-8% (a 5.77 MiB full-build.log packs to 0.06 MiB; the 22.4 MiB activity-2026-05.log to 0.03 MiB). .gz and .tar.gz are 13.1% of all history bytes and supplied 71 of the 138 MiB added in week 41. `*.tar.gz` is already ignored (.gitignore:55) yet 16 tarballs (17.1 MiB) were force-added. Recommendation: evidence tools write plain text (or only a digest, FOOTPRINT-02), and .githooks/pre-commit refuses staged *.gz, *.tar.gz, *.zip, PNGs over 200 KB and any file over 2 MiB under META/ or the repo root unless an explicit override env var is set; the hook currently has no size or type check.

**Impact:** Estimated 50-60 MiB less pack growth per wave like week 41 (measured sample compresses 3x better as plain text; near-duplicate manifests far more), proportionally smaller clone/CI transfers, and an invisible cost becomes an explicit decision at commit time.

**Risk:** A guard can block a legitimate large artifact mid-session — provide an env override and a clear message. Plain logs enlarge the checkout (not the pack) unless FOOTPRINT-02 digests them.

**Governance:** Hook/detector wiring is infrastructure covered by the s837 blanket L2 authorization; no Lean statement, public count or taxonomy changes.

**Prior art:** .gitignore:55 (*.tar.gz) and :157-160; docs/REPRODUCIBILITY.md:50 (receipt bundles outside the source commit). No existing proposal or hook.

**Evidence:** agg-results.txt extension table: .gz 702 blobs, size 80.3 MiB, disk 76.9 MiB; .tar.gz 18/17.1/17.1; .log 2,617 blobs 5,245.7 MiB raw → 41.1 MiB disk. tree-results.txt: META/hydrogen-recoil-936/integration-full-build.log 5.77 MiB packed 0.06; META/s927-horizontal-lift-gluing/attempt-1/evidence.tar.gz 4.61 packed 4.61. gz-penalty.txt: tracked-before.json.gz 839,690 B gz vs 2,462,881 B plain sha256-manifest text whose successive versions differ in a few lines. meta-results.txt: 36 tracked-before.json.gz = 28.3 MiB; 64 full-build.log.gz = 25.4 MiB; 638 aux-N.{before,after}.gz = 26.4 MiB. tracked-but-ignored.txt lists the 16 META *.tar.gz. `grep -nEi 'size|MB|\.gz|\.png|tar\.gz|large|binary' .githooks/pre-commit` → no match.

**Verifier checks:** git cat-file --batch-check objectsize vs objectsize:disk for all HEAD .gz/.tar.gz/.log/.png/.json blobs; hydrogen full-build logs individually; .gitignore:55 and its origin (git log -S); git log --diff-filter=A on the 16 tarballs; read .githooks/pre-commit (96 lines) and grepped for size/type checks.

**Prior art found by verifier:** .gitignore:55 and :157-160; docs/REPRODUCIBILITY.md receipts outside the source commit; no existing hook or proposal.
</details>

### RECORDS-03 — Reference, do not copy: ban tarballs, .olean/.ilean, git-index dumps and Lean/HTML tree snapshots in META

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: 16 force-added tarballs (17.9 MB), 8 compiled .olean/.ilean, 4 git-index dumps and 1,219 .lean/21 .html snapshots sit in META as second copies of what git holds; ban these kinds via the shared guard and cite commit+sha instead (L2).

**Corrections:** 16 tracked tarballs = 17.1 MiB (17.9 MB), all META, added in six Codex-integrator commits on 10-07/08/10 despite .gitignore:55 (rule since c6680543e, 2026-03-14); 7 .olean + 1 .ilean ≈ 8.0 MiB (e.g. s920-cache-defect-reach/.../B.olean 2.4 MB); 4 index-before.bin files of 1.86-1.89 MB are `git ls-files -s` text dumps (content begins '100644 030eacb2… 0\t.active-pillar'); META holds 1,219 .lean and 21 .html files. The impact estimate (~110 MB of six weeks' growth) is plausible from these inventories but is a slice of the RECORDS-01/FOOTPRINT-02 total, so its standalone impact is moderate.

**Assessment:** Correct and cheap: reference commit+path or sha256+size instead of copying; enforce with the same staged-file guard. The reachability caveat (cite only commits that are ancestors of main or pushed; keep .patch files otherwise) is right. L2 under s837; existing files stay (RECORDS-08).

<details><summary>Investigator detail</summary>

**Description:** Add to the META convention (RECORDS-05) that evidence must cite what git already holds instead of copying it: record `git rev-parse HEAD` + path (or a `git diff` patch) instead of copying .lean/.html trees; record sha256 + size instead of committing .tar.gz bundles, compiled .olean/.ilean files, or `git ls-files -s` dumps (index-before.bin); store a tracked-files manifest once per investigation rather than per check. Enforce via the same staged-file guard as RECORDS-01 (kinds: .tar.gz/.tgz/.zip/.olean/.ilean/.bin). Existing files stay (owner option in RECORDS-08).

**Impact:** ~110 MB of the last six weeks' growth (tarballs 15.8 + olean/bin 15.8 + snapshots 80.5 MB) would have been a few KB of shas; stops the repo carrying second copies of its own trees and incompressible binaries that git cannot delta.

**Risk:** A sha reference assumes the referenced commit stays reachable; worktree/branch commits that are never merged would dangle. Mitigation: require the cited commit to be an ancestor of main or to be pushed to the sr.ht mirror, and keep the patch (142 .patch files already exist, 1.8 MB) when the tree is not merged.

**Governance:** Convention + guard are tooling (s837 blanket L2). Removing the existing 16 tarballs/12 binaries from the tree is a separate owner decision (see RECORDS-08).

**Prior art:** .gitignore:55 `*.tar.gz` (2026-03-14 deep audit) and .gitignore:132 ('raw state copies; analysis lives in META/'); docs/REPRODUCIBILITY.md exact-commit receipts; .state/README.md 'Archive a verified release's bundle and SHA-256 under a durable release/evidence destination'.

**Evidence:** 16 tracked *.tar.gz = 17.9 MB (e.g. META/s927-horizontal-lift-gluing/attempt-1/evidence.tar.gz 4.83 MB; hydrogen-recoil-936/verification-{fresh,first,final}/logs-and-reports.tar.gz 7.4 MB; 9 command-logs.tar.gz under repo-maintenance-2026-10-06) added 2026-10-07/08/10 despite .gitignore:55 `*.tar.gz` (rule since c6680543e 2026-03-14; `git check-ignore --no-index -v` confirms the match). 7 .olean + 1 .ilean = 8.3 MB (s920-cache-defect-reach/*/olean/*.olean 4.4 MB, s919-scope/repair/**/*.olean 3.8 MB). 4 index-before.bin files 7.5 MB are `git ls-files -s` text dumps (content starts '100644 <sha> 0\t.active-pillar'). 10 x 2.97 MB {source,clone}-fingerprints*.json in coordination-c6-hydrogen-2026-10-11/verification (6 byte-identical) = 30 MB for one handoff. META holds 1,219 .lean files (36.75 MB: s919-scope 345, schmidhuber-scope 127, s913-* 309, s920-wall-reverify 82) and 21 .html (12.0 MB); since 09-01 lean/html snapshots = 47.5 MB (7.8%) and snapshot-json = 33.0 MB (5.4%) of the 609.7 MB added.

**Verifier checks:** git ls-files for *.tar.gz, META .olean/.ilean/.bin with cat-file sizes; git cat-file -p of an index-before.bin head; counted META .lean/.html; git log -S on .gitignore for the *.tar.gz rule; git log --diff-filter=A on the tarballs.

**Prior art found by verifier:** .gitignore:55 and :132; docs/REPRODUCIBILITY.md exact-commit receipts; .state/README.md durable evidence destination.
</details>

### RECORDS-07 — Stand up a content-addressed external evidence store with a committed sha256 manifest

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L2 (orig L2) · effort L · action add

**Verified:** Confirmed as design: .state/README.md requires a durable hashed evidence destination that does not exist; build one content-addressed store with committed manifests (L2 scripts, owner picks the destination), merged with FOOTPRINT-02's proposal.

**Corrections:** Supporting facts hold: .state/README.md demands archiving verified bundles 'and SHA-256 under a durable release/evidence destination before expiry' without naming one, receipts are 'create-only and not committed into the source they verify', and no store exists. The 609.7 MB / kind-split numbers were not independently recomputed, but the tree-level growth (META +540 MiB raw since 10-05) and kind inventories support the magnitude; the pack-impact estimate remains an estimate.

**Assessment:** This is the same content-addressed store that FOOTPRINT-02(a) sketches as an untracked .state/evidence/<sha256>; the two should be merged into one design (local store mirrored to legion/a bucket, committed manifests, additive continuity-schema extension). Scripts are L2 under s837; destination choice is the owner's and any spend is L4; the SESSION-CONTINUITY.md schema change should go as a proposal.

<details><summary>Investigator detail</summary>

**Description:** Create a durable evidence destination outside the source tree (legion-cachy is the canonical host; sr.ht artifacts expire) laid out as blobs/<sha256> with a committed manifest per investigation (META/<dir>/evidence.manifest.json: sha256, bytes, original name, producer command, commit, exit code). New raw artifacts above the RECORDS-01 cap go there (gzipped) via a `scripts/evidence-put.sh` helper that writes the manifest entry; `scripts/evidence-get.sh` fetches by hash. Continuity records may cite manifest entries by hash in addition to in-tree paths (schema extension, additive).

**Impact:** Caps in-tree growth to authored reports plus small manifests (estimated <5% of today's rate) while keeping every byte verifiable by hash; makes the Mac satellite and Codex worktrees (6 today) cheap to check out again.

**Risk:** An external store is a new single point of loss; mitigate with two copies (legion-cachy + the sr.ht mirror repo or an object bucket) and a periodic `evidence-verify` that re-hashes. Needs SSH reachability from the Mac (forgejo/legion tunnel, see memory). Do not move existing pinned paths (394 continuity-cited files).

**Governance:** New lifecycle scripts and deploy-adjacent plumbing are L2 under the s837 blanket, but the destination choice and any spend (storage) are owner decisions (L4 if money); extending the continuity record schema should be filed as a proposal because docs/SESSION-CONTINUITY.md is a contract doc.

**Prior art:** .state/README.md paragraphs on CI bundles and 'durable release/evidence destination'; docs/REPRODUCIBILITY.md exact-commit receipts; scripts/backup-offsite.sh (stages docs + META/claude-project only); DIRECTIVES s920 clean-checkout CI decision.

**Evidence:** Without such a store, six weeks of closeouts added 609.7 MB to META/JOURNAL of which raw + snapshot kinds are 76.7% (467 MB): raw log/out 165.9 MB, .gz dumps 144.4 MB, images 44.9 MB, snapshot JSON 33.0 MB, lean/html 47.5 MB, olean/bin 15.8 MB, tarballs 15.8 MB. Daily additions reached 59-88 MB on 10-08..10-11 and 177.1 MB on 10-12. The .state/README.md already requires archiving verified bundles 'and SHA-256 under a durable release/evidence destination before expiry' but names no destination; verify-checkout.py receipts are explicitly not committed into the tree. Pack impact estimate (not measured; footprint investigator owns .git): at measured gzip ratios (logs 14:1, JSON ~3:1, gz/png/tar 1:1) META's 472 MB of unique blobs ≈150-200 MB of pack.

**Verifier checks:** Read .state/README.md CI/receipt paragraphs; scripts/backup-offsite.sh header (light path copies docs + META/claude-project only); verify-checkout.py receipt handling; searched .proposals.json/DIRECTIVES for an existing evidence destination; checked the sr.ht capability advertisement (no filter/LFS).

**Prior art found by verifier:** .state/README.md durable-destination clause; docs/REPRODUCIBILITY.md; scripts/backup-offsite.sh; DIRECTIVES s920 CI decision.
</details>

### RECORDS-05 — Write a META retention convention and require a README/report per META directory

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort S · action add

**Verified:** Confirmed: no META convention exists, 34 of 176 META dirs (103 MB) are cited by nothing and 51 have no .md; add a short topic-routed META convention doc and a closeout warning (L2).

**Corrections:** No META convention exists in the contract docs (only example paths). 176 META dirs (+114 top-level files); 34 dirs are unreferenced from all narrative surfaces = 103.1 MB (coordination-c6-hydrogen 30.3, s911-borel-mult 24.3, glossary-audit-2026-10-10 16.0, m2-strong-coupling-decay 7.8 …); 51 of 176 dirs have no .md; continuity records pin 394 paths in 82 dirs, all present. The dashboard cites 634 distinct META paths (not 674), 612 of them under glossary-source-verification-2026-10-11.

**Assessment:** Reasonable and cheap: a short topic-routed docs/META-CONVENTION.md plus a closeout warning when a new META dir lacks a .md. New doc on an existing topic is L1; the session-record.py/repo_state.py warning is L2 tooling; keep it off the always-load list (L3).

<details><summary>Investigator detail</summary>

**Description:** Add a short docs/META-CONVENTION.md (routed via scripts/mandatory_docs.py topic routing, not the mandatory core) that defines META as 'authored report + minimal receipts': every META/<dir> has a README.md or report.md naming the question, the commit(s), and an evidence manifest; raw probe output follows RECORDS-01/03/04; evidence paths cited by continuity records are immutable at their path; everything else is retention-eligible. Add a lightweight check to `python3 scripts/session-record.py check` (or repo_state.py) that warns when a session's new META dir lacks a .md.

**Impact:** Makes the 72% of the repo that is META navigable (every dir has an entry point), gives the guards in RECORDS-01/03 a documented basis, and prevents a repeat of 100 MB of orphaned evidence that nothing cites.

**Risk:** Doc drift if the convention is not wired into the closeout check; keep it under 200 lines and route it by topic so it does not grow the mandatory doc core (s920 decision).

**Governance:** A new doc on an existing topic under 500 lines is L1; adding a closeout warning to session-record.py/repo_state.py is lifecycle tooling (L2 blanket). Do not add it to the always-load list (that would be L3).

**Prior art:** s920 DIRECTIVES decision on a small mandatory doc core + topic routing in scripts/mandatory_docs.py; .state/README.md classification table; AGENTS.md 'Durable records' section (lines 139-150).

**Evidence:** No convention exists: `git grep 'META/'` over AGENTS.md, DIRECTIVES.md, AUTONOMY.md, docs/SESSION-PROTOCOL.md, docs/SESSION-CONTINUITY.md, docs/REPRODUCIBILITY.md finds only example paths (docs/COORDINATION.md:106,205) and the .gitignore:132 comment. 51 of 176 META top dirs (29%) contain no .md (e.g. s927-horizontal-lift-gluing 12.6 MB, s920-finite-path-lifts 4.0 MB, repo-maintenance-2026-10-06 14.2 MB). 34 dirs (102.9 MB) are unreferenced from JOURNAL/docs/dashboard/scripts/.proposals.json/Papers/reports/.state, and 27 of them have zero authored references even inside META (coordination-c6-hydrogen 30.3 MB, s911-borel-mult 24.3 MB, glossary-audit-2026-10-10 16.0 MB, the m2-*/wilson-block-* 2026-10-12 dirs). By contrast 241 of 265 continuity records pin 394 META paths in 82 dirs. META's authored content is 1,244 .md files = 13.2 MB (2.1% of META).

**Verifier checks:** git grep 'META/' in AGENTS.md, DIRECTIVES.md, AUTONOMY.md and the docs contract files; rebuilt the referenced-name set with git grep -o over JOURNAL/docs/dashboard-src/scripts/Makefile/.proposals.json/Papers/reports/.state and diffed it against 176 META dirs; sized the unreferenced dirs; counted dirs without .md; pins.py over continuity records; grep of dashboard glossary-entries.json; ls of scripts/mandatory_docs.py and session-record.py.

**Prior art found by verifier:** DIRECTIVES s920 mandatory-doc core + scripts/mandatory_docs.py routing; .state/README.md table; AGENTS.md 'Durable records'.
</details>

### RECORDS-04 — Content-address snapshot-per-check evidence to end 145 MB of in-tree duplication

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed exactly: 767 duplicate blobs at 2,671 META paths waste 145.4 MB (23.6% of META) with zero pack cost; store each artifact once with a manifest for new investigations (L2), keeping all 394 continuity-pinned paths.

**Corrections:** Exact: 767 duplicate blobs across 2,671 redundant META paths = 145.4 MB (23.6% of META's 617.3 MB; unique-blob bytes 471.9 MB); worst groups as stated (aux-7.after.gz ×76, fingerprint JSON ×6, tracked-before.json.gz ×10/×8, build_full.log==.out and *-console.log==*.log pairs). 241 of 265 continuity records pin 394 distinct META paths in 82 dirs, all present on disk.

**Assessment:** Sound: content-address snapshot-per-check artifacts via a manifest helper, new investigations only, keep original filenames for pinned paths. Same root cause as FOOTPRINT-04 (which has the wrong path count); the helper should be part of the RECORDS-01/FOOTPRINT-02 receipt tool rather than a separate script. L2.

<details><summary>Investigator detail</summary>

**Description:** For investigations that snapshot the same artifacts across many check phases (before/after per check dir), store each distinct artifact once under META/<investigation>/blobs/<sha256> (or cite the artifact's sha256 in the per-check receipt) and keep per-check directories as small JSON manifests. Add a `scripts/evidence-manifest.py` helper (write manifest, verify manifest) that sessions call instead of `cp`. Optionally extend `scripts/repo_state.py --check` to flag any new META commit whose duplicate-blob ratio exceeds a threshold.

**Impact:** Cuts working-tree bytes per checkout by ~145 MB and the META file count by ~2,600 (22%) for the same evidential content; git pack is unaffected (already deduplicated) so this is a checkout, index and tooling-speed win across 6 worktrees.

**Risk:** Existing continuity records cite 394 exact META paths (evidence_valid check in scripts/_session_continuity.py:101); the new layout must apply to new investigations only, and manifests must record the original filename so receipts stay readable.

**Governance:** New helper script + convention (tooling, s837 blanket L2). No record is modified.

**Prior art:** scripts/_input_fingerprint.py and scripts/dashboard-freshness/manifest.json already compute input identities by hash; scripts/verify-checkout.py receipts; docs/SESSION-CONTINUITY.md evidence {label,path} schema (lines 104-110).

**Evidence:** git ls-files -s META grouped by sha: 767 duplicate blobs, 2,671 redundant paths, 145.42 MB redundant (23.5% of META's 617.3 MB; unique-blob bytes 471.9 MB). META/glossary-stable-living-proof-2026-10-12/checks/ has 29 check dirs x 22 aux-N.{before,after}.gz + tracked-before.json.gz: aux-7.after.gz blob repeated 76x (0.26 MB), aux-8 58x, aux-1 72x, tracked-before.json.gz 0.82-0.84 MB repeated 10x/8x/4x/3x (822 files, 58.8 MB, 53.7 MB raw). glossary-audit-2026-10-10 + glossary-resume-2026-10-11 screenshots repeated 16x/15x/12x/11x (0.23-0.29 MB PNGs). s911-borel-mult build_full.log == build_full.out (2 pairs, 4.77 MB each); hydrogen-recoil-936/finish-2026-10-11 *-console.log == *.log (3 pairs, 3.01 MB); 2 x compiled-responses.json 3.16 MB. 74% of META files (8,929) are <10 KB, so file count (12,116) rather than bytes drives `git status`/index cost.

**Verifier checks:** Re-ran the duplicate-blob grouping over the current HEAD index (dups.py); pins.py walk of all 265 JOURNAL/continuity/*.json for META paths with existence checks; read scripts/_session_continuity.py evidence validation.

**Prior art found by verifier:** scripts/_input_fingerprint.py and dashboard-freshness/manifest.json hash inputs; verify-checkout.py receipts; docs/SESSION-CONTINUITY.md evidence schema.
</details>

### FOOTPRINT-04 — 141 MiB (17%) of the checkout is byte-identical duplicate files, all under META

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Direction holds but the count is wrong: 842 blob groups at 2,767 redundant paths (not 2,359) waste 140.8 MiB of the checkout, 138.7 MiB under META; dedupe forward via the receipt tool (L2), never delete existing copies (L4).

**Corrections:** HEAD has 842 duplicate blob groups at 2,767 redundant paths (not 2,359) wasting 147.6 MB = 140.8 MiB (17.3% of the checkout); 767 groups / 2,671 paths / 138.7 MiB (145.4 MB) are under META (98.5%, not 'all'). Top groups confirmed (aux-7.after.gz ×76 = 18.6 MiB, one fingerprint JSON ×6 = 14.2 MiB, tracked-before.json.gz ×10/×8, build_full.log == .out pairs 4.55 MiB).

**Assessment:** Forward rule (write once, record identical_to in the receipt) is sound and belongs inside the FOOTPRINT-02/RECORDS-01 tool; identical to RECORDS-04 whose numbers are the exact ones. Pack impact is nil; deleting existing copies is L4 and correctly not proposed.

<details><summary>Investigator detail</summary>

**Description:** 841 blob groups appear at 2,359 redundant paths: 140.8 MiB of the 814.8 MiB checkout is exact copies, 138.1 MiB inside META. Patterns: before/after pairs that are identical (aux-7.before.gz == aux-7.after.gz; 76 copies of one 254 KiB file = 18.6 MiB), one fingerprint JSON saved under six names (14.2 MiB), `.log`+`.out` and `.log`+`.console.log` twins of the same build stream (4.55 MiB x2 twice in META/s911-borel-mult/probes; 2.87 MiB x3 pairs in META/hydrogen-recoil-936/finish-2026-10-11), 16 copies of one screenshot (4.1 MiB). Git stores each blob once, so the pack cost is near zero; the cost is checkout size, clone/checkout time, file count and reviewer confusion. Forward fix inside the FOOTPRINT-02 tool: write one copy and record `identical_to: <path> sha256=...` in the receipt; never tee one stream to two files. Deleting the existing copies would be an L4 mass deletion of records — listed only as an owner option, not recommended.

**Impact:** About −141 MiB and −2,359 files per checkout/CI clone for waves like October's; small pack effect.

**Risk:** None for the forward-looking rule; removing existing duplicates alters records (L4).

**Governance:** Tool behaviour change (L2). Any deletion of existing duplicate copies is user-only (L4).

**Prior art:** .state/README.md ('New unknown files default to retained research state, never automatic deletion'). No proposal covers duplicate evidence copies.

**Evidence:** tree-results.txt 'HEAD duplicate blobs': groups=841, redundant_files=2359, redundant_bytes=147,637,599; worst groups with paths; redundant bytes by top-dir set: META 138.11 MiB. gz-penalty.txt: aux-7.before.gz vs aux-7.after.gz both 259,746 B, plain 1,277,367 B, `diff | wc -l` = 0.

**Verifier checks:** Verified lsfiles.txt is the current HEAD index (18,798 lines = git ls-files) and re-ran dups.py grouping by blob sha with cat-file sizes; inspected top duplicate groups.

**Prior art found by verifier:** .state/README.md (no automatic deletion); none on duplicate evidence copies.
</details>

### DASHBOARD-11 — Publication-verification runs write hundreds of MB of .gz/.log/.png evidence per week into tracked META; stop future growth non-destructively

**Verdict:** corrected · **impact** 4 (orig 4) · **level** L3 (orig L2) · effort M · action change

**Verified:** Confirmed as the dominant growth driver: META evidence added ~153 MB on disk in 7 days (86% of all repo growth), mostly incompressible .gz dumps and screenshots; externalize bulky artifacts behind in-tree sha256 manifests, but receipts must stay in git per COORDINATION.md, so this is an L3 convention change.

**Corrections:** Direction holds and is the only size-relevant finding in this batch: META evidence is ~150-230 MB of on-disk growth per week and 86% of all repository growth over the last 7 days, dominated by already-compressed .gz dumps and screenshots (.log files compress 30x and are cheap). Heuristic attribution to publication checks is ~113 MB on disk / 3,415 files, not 228.9 MB / 4,104. Governance must be L3, not L2: docs/COORDINATION.md's integrate step requires evidence receipts to be blobs in the git tree, so a gitignored evidence directory cannot hold receipts; only bulky dumps can be externalized behind in-tree sha256 manifests, which changes the project's evidence convention.

**Assessment:** Propose and wait: keep receipts and small logs in-tree (COORDINATION.md requires it), externalize or stop writing the .gz aux dumps and full-page screenshots with an in-tree sha256 + regeneration-command manifest, and de-duplicate screenshots by hash. Nothing existing is deleted (any removal stays L4). Verify per script which artifacts are needed by downstream readers before changing writers.

<details><summary>Investigator detail</summary>

**Description:** The glossary/validation/wilson publication checks persist per-run artifacts (before/after .gz aux dumps, logs, readback JSON, full-page screenshots) directly into tracked META/<run>/ directories: 228.9 MB in 4,104 files across such dirs in the last seven days, out of 520.5 MB / 7,844 META files touched; repo-wide META now holds 1,872 .gz (161.4 MB), 954 .log (126.6 MB) and 281 raster screenshots (53.6 MB working tree, 100 of them byte-identical copies). These are immutable records under the project's honesty culture, so the proposal is forward-looking only: have the verification scripts write bulky artifacts to a gitignored evidence directory (or an external store), commit a small manifest with sha256 + size per artifact, and keep screenshots at one copy per distinct hash. Any removal of existing records is a separate L4 owner decision; a non-destructive alternative for existing data is compress-at-rest/externalize with a sha256 manifest.

**Impact:** Caps the fastest-growing part of the repository (~0.2-0.5 GB/week of mostly binary/compressed evidence) without touching any existing record; clones, fetches and the 1.3 GB .git stop growing at this rate.

**Risk:** Medium: the verification scripts and the sessions that read their outputs must agree on the new location; a manifest-only commit must still let a verifier reproduce the claim (sha256 + regeneration command). Attribution to dashboard checks uses a directory-name heuristic -- verify per script before changing it.

**Governance:** Changing where future tooling writes its artifacts is infrastructure (s837 blanket L2). Deleting or rewriting any existing META record is L4 (user-only) and is explicitly not proposed here.

**Prior art:** Repo numbers in the task brief (.git 1.3 GB, META 12,116 tracked files); .state/README.md classification of state; no proposal in .proposals.json addresses verification-artifact volume.

**Evidence:** git log --since='7 days ago' --format='' --name-only -- META | sort -u -> 7,844 files / 520,537,603 B (by ext: .gz 158,895,513 / 1,863; .log 113,778,406 / 848; .json 108,815,708 / 2,202; .png 43,380,321 / 217); dirs matching glossary|dashboard|publication|validation|screenshot|readback|header|atlas|wilson|deploy|live: 228,899,868 B / 4,104 files; largest: META/glossary-stable-living-proof-2026-10-12 58,759,942 B / 822 files (697 .gz such as checks/actual953-build/aux-1.after.gz 70,679 B), META/wilson-sign-integration-2026-10-12 37,131,227 / 149, META/wilson-glossary-integration-2026-10-12 22,486,915 / 213 (tasks/b4ah64gl4.output). git ls-files -z 'META/*.gz' | xargs -0 ls -l -> 1,872 files 161,369,472 B; 'META/*.log' -> 954 / 126,606,924 B. Images: git ls-files -s | grep png: 283 files, 183 distinct blobs, 53,637,045 B tree / 33,906,294 B distinct; e.g. compassionate-plain-language-desktop.png 285,498 B appears 12 times.

**Verifier checks:** Joined the prior attempt's 7-day META path list (7,841 blobs) with git cat-file sizes: raw 520.5 MB, on disk 230.2 MB; by extension on disk .gz 153.8 MB (1,863 files, ratio 0.92 — incompressible), .png 42.3 MB (217), .json 16.6 MB, .log 3.7 MB (113.8 MB raw), .lean 3.4 MB. Dirs matching the glossary|dashboard|publication|validation|... heuristic: 3,415 files, 195 MB raw / 113 MB on disk (investigator 228.9 MB / 4,104 files — different path matching). Independent 7-day scan of all 688 commits: 12,023 new blobs, 177.3 MB on disk, META 152.7 MB (86%), dashboard/ 5.4 MB. Repo-wide: META/*.gz 1,872 files 161.4 MB, META/*.log 954 / 126.6 MB, META/*.png 272 / 51.8 MB (172 distinct blobs; 100 redundant byte-identical copies); 283 raster files / 183 distinct blobs repo-wide. .git 1.3 GB, size-pack 1.24 GiB, 12,116 tracked META files. docs/COORDINATION.md:198-212: `integrate` verifies that 'every submitted evidence receipt names a regular file blob in that tree with matching SHA-256'; AGENTS.md:40 'An mtime stamp is local evidence only; external verification uses the exact-commit procedure'. .proposals.json: no proposal on evidence volume.

**Prior art found by verifier:** docs/COORDINATION.md integrate/submit --evidence contract (in-tree receipts); AGENTS.md:40; .state/README.md classification; no proposal in .proposals.json addresses verification-artifact volume.
</details>

### RECORDS-02 — Keep gauge telemetry (vitals/limits/context) out of the committed activity log

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: 72% of the 86.6 MB committed activity archive (91% of recent months) is daemon gauge telemetry that emit.sh already excludes from JOURNAL/events; route the metrics channel to a gitignored local file after migrating budget-guard/session-loop readers (L2, owner confirms classification).

**Corrections:** Telemetry (vitals/limits/context/sysmetrics/inverter) is 62.0 MB of the 86.6 MB archive (71.6%) and 1,016,855 of 1,246,471 lines; 2026-10: 90.7% of bytes / 92.8% of lines (9,254 context + 9,196 vitals + 8,067 limits header lines); 2026-09 89.8%, 2026-08 87.3%, live log 80.1% (2026-04 is 70%, not 59% — immaterial). emit.sh:616 routes these to CHANNEL=metrics, :745-757 (s913) excludes them from JOURNAL/events, yet the local append to JOURNAL/activity.log runs for every channel. Consumers to migrate include budget-guard.py:109-118 (reverse-scan for `limits`), session-loop.sh (docs/SESSION-PROTOCOL.md:285 documents the loop reading `limits` from activity.log), and ~29 scripts/dashboard files mention the gauge types.

**Assessment:** Sound and high-leverage (stops ~5-6 MB/month entering a tracked record); archives untouched. L2 as detector/emission wiring under s837, but .state/README.md lists 'historical logs' as research state, so the owner must confirm gauge telemetry is operational before the change — the finding's own caveat is right; update SESSION-PROTOCOL.md and a shim in activity_log.py for readers that want both streams.

<details><summary>Investigator detail</summary>

**Description:** Route the `metrics` channel (context|limits|sysmetrics|vitals|inverter) to a separate, gitignored local file (e.g. .activity-metrics.log, rotated locally) instead of the tracked JOURNAL/activity.log, and/or filter metrics lines out of the head that scripts/rotate-activity-log.sh appends to JOURNAL/activity-archive/activity-YYYY-MM.log. Update the few live-telemetry readers (budget-guard.py, budget-capsule.py, governance-state.py, signal-health.py, emission-analytics/compliance which already subtract telemetry) to read the metrics file. Existing archives stay byte-identical (immutable).

**Impact:** Committed journal logs shrink ~10x going forward (≈5-6 MB/month of telemetry stops entering git), the cognitive stream becomes greppable without filtering, and the per-session commit of JOURNAL/activity.log stops rewriting a 0.5 MB file that is 80% gauges. Historical archives untouched.

**Risk:** 12 scripts read `vitals`/`limits`/`context` from the live log (budget-guard.py:110 reverse-scans it); a missed consumer would report 'budget UNKNOWN'. Mitigate with a shim in scripts/activity_log.py that merges both files for readers that want everything. If the owner classifies gauge telemetry as a 'historical log' (research state), this becomes L3.

**Governance:** Detector/emission wiring and lifecycle scripts fall under the s837 blanket L2; it does not change counts or statements. Confirm with the owner that gauge telemetry is operational, not research state (.state/README.md lists 'historical logs' as research state; emit.sh s913 treats metrics as non-authored).

**Prior art:** emit.sh s913 merge note (metrics excluded from JOURNAL/events); scripts/_session_active.py (s310 telemetry/cognitive split); META/journal-system-deep-audit-2026-05-27.md F2.1 (rotation alignment); emit.sh s574 fix collapsing multi-line vitals; .state/README.md 'Local: ignore; recreate locally' class.

**Evidence:** activity_hist.py: telemetry = 60.8 MB of 86.5 MB archive (70%), ~1.01M of 1.24M lines; 2026-10: vitals 9,196 lines 4.05 MB + limits 8,067 0.54 MB + context 9,254 0.35 MB = 90.7% of bytes / 92.8% of lines; 2026-09 89.8%; 2026-08 87.3%; live JOURNAL/activity.log 80.3% (3,037 lines). Authored events (insight/discovery/strategy/stuck/proved) in 2026-10 total <0.2 MB. emit.sh:616 `context|limits|sysmetrics|vitals|inverter) CHANNEL="metrics"`; emit.sh:745-757: 'Gauge telemetry is NOT archived (s913) ... pumped by daemons and hooks, not authored' but the local append to ACTIVITY_LOG (emit.sh:74, 'Always log locally first') still runs for every channel; scripts/_session_active.py:4-7 and scripts/emission-analytics.py already treat telemetry as a separate stream. Churn since 09-01: JOURNAL/activity.log 67 commits +35,963/-44,917 lines; activity-archive 12 commits +63,074 lines. gzip of archives 10.9:1.

**Verifier checks:** Wrote telemetry.py attributing continuation lines to their header event and ran it over all 8 archives plus the live log; counted header types in the 2026-10 archive; read scripts/emit.sh:66-80, 610-622, 740-760, scripts/budget-guard.py:100-120, scripts/_session_active.py:1-12, docs/SESSION-PROTOCOL.md:285; git grep for gauge-type consumers.

**Prior art found by verifier:** emit.sh s913 merge note; scripts/_session_active.py (s310 telemetry/cognitive split); META/journal-system-deep-audit-2026-05-27.md; .state/README.md 'Local' class.
</details>

### PROCESS-06 — Daemon telemetry makes the tracked activity log 83-91% noise; route metrics to an untracked channel

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed: 2500/3001 HEAD lines (83%) and 87-91% of Aug-Oct archive bytes (83 MB tracked) are daemon telemetry; s913 already stopped archiving it to events. Route metrics-channel lines to a gitignored file, update budget-capsule/guard readers (L2).

**Corrections:** The union of streams is a documented s310 design (emit.sh header, _session_active.py), not an accident; s913 already stopped archiving metrics to JOURNAL/events, so the proposal extends an existing direction. Readers to update include budget-guard.py (limits) in addition to budget-capsule.py, driverless-watchdog.sh and session-vitals.py. Growth from this Mac is ~53 lines/hour (~1.3k/day).

**Assessment:** Routing metrics-channel lines to a gitignored file is consistent with the s913 decision and s310's own 'subtract telemetry' intent; it is L2 plumbing provided existing archives are left untouched (any rewrite/deletion is L4) and the telemetry readers (budget-capsule.py, budget-guard.py, _session_active.py, dashboard freshness) are pointed at the new file. Combine with PROCESS-02's opt-in so satellites stop writing either file.

<details><summary>Investigator detail</summary>

**Description:** emit.sh appends every `context`, `vitals`, `sysmetrics`, `limits` and `inverter` event to JOURNAL/activity.log, which is tracked and committed at every close-out (1320 commits). At HEAD 2500 of 3001 lines are telemetry; the monthly archives for Aug-Oct 2026 are 87-91% telemetry by bytes and the archive directory is 83 MB tracked. Cognitive events (the thing the emission audit wants visible) are 1 line in 6. Satellites with a sync key keep the file permanently modified (+55 lines/hour here). Recommended: write channel=metrics events to a gitignored .telemetry.log (emit.sh already tags them channel 'metrics'/depth 3) and keep activity.log for cognition/pipeline events; have rotate-activity-log.sh archive only the cognitive stream going forward. Existing archives stay untouched (immutable record); compressing or externalising them is a separate owner decision.

**Impact:** Cognition becomes legible in the log and feed tooling (budget-capsule.py, emission-analytics.py read the live log); close-out commits stop rewriting a 557 KB file of metrics; satellites stop dirtying a tracked file; future archive growth drops by ~90%.

**Risk:** Several readers parse activity.log for vitals/context (budget-capsule.py, driverless-watchdog.sh, session-vitals.py, dashboard freshness); each must be pointed at the new file. Do not rewrite or delete existing archives (that would be L4).

**Governance:** Emission/lifecycle plumbing (s837 L2). Any deletion or rewriting of historical archive months is an owner-only L4 decision; the non-destructive alternative (stop future growth) is what is proposed here.

**Prior art:** META/journal-system-deep-audit-2026-05-27.md F2.1 (event-aligned rotation); META/emission-audit-2026-06-04.md ('the feed today is overwhelmingly tooling, not creative intelligence'); meta-review emission_compliance notes 'log rotates at 5000 lines; 20 requested'. No proposal separates telemetry from the cognitive log.

**Evidence:** git show HEAD:JOURNAL/activity.log | grep -cE '^\[[0-9:]+\] (context|vitals|sysmetrics|limits|inverter) \|' -> 2500 of 3001 lines; git log --oneline -- JOURNAL/activity.log | wc -l -> 1320; awk byte share: activity-2026-08.log 13.2/15.1 MB (87%), 2026-09 5.5/6.1 MB (90%), 2026-10 4.7/5.2 MB (91%); du -sh JOURNAL/activity-archive -> 83M; blob footprint 724 MB logical / 15 MB packed (delta compression works, so this is a readability/dirty-tree cost, not a repo-size emergency); emit-sysmetrics.py:510-516 channel 'metrics'; rotate-activity-log.sh:28,47-51 (10k cap, 70% to monthly archive).

**Verifier checks:** `git show HEAD:JOURNAL/activity.log | wc -l` 3001, telemetry regex count 2500 (83%), 556931 bytes; `git log --oneline -- JOURNAL/activity.log | wc -l` 1320; awk byte share: 2026-08 13.9/15.9 MB (87%), 2026-09 5.8/6.4 MB (90%), 2026-10 4.9/5.5 MB (91%); `du -sh JOURNAL/activity-archive` 83M, 8 archive files tracked, activity.log tracked. emit.sh:694 log_activity appends every event first; :616 channel routing; :745-760 s913 note that metrics are not archived to JOURNAL/events but still logged; rotate-activity-log.sh:28 cap 10000, :47 keep 30%. emit.sh:7-17 (s310) documents the log as a designed union of cognitive + telemetry streams. Readers parsing telemetry lines: budget-capsule.py:26/29, budget-guard.py:128, _session_active.py, emission-compliance/analytics (subtract telemetry); 43 scripts reference activity.log. Live measurement: Mac daemon appended 8 telemetry lines in 9 min after the 08:36 restore.

**Prior art found by verifier:** emit.sh s310 architecture note and s913 'gauge telemetry is NOT archived' change; META/journal-system-deep-audit-2026-05-27.md F2.1; META/emission-audit-2026-06-04.md:11 'The feed today is overwhelmingly tooling'; no proposal separates telemetry from the cognitive log.
</details>

### FOOTPRINT-06 — Per-session report stores are rewritten when only a timestamp changed

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed: six report stores (incl. the 3.3 MiB .sorry-db, rewritten 320 times in 12 weeks) change only a timestamp per rewrite; add an idempotent-write helper for report writers (L2), same fix as RECORDS-10(b).

**Corrections:** Six stores (.sorry-db, .conditional-form-report.json, .exfalso-vacuous-report.json, .honesty-self-test.json, .axiom-stratification.json, .triage-report.json) change exactly one line per rewrite (e.g. .sorry-db 'generated' 20:28:33 → 20:49:58); .signature-registry and .heartbeat-signals.json carry real content. Since 2026-07-20 (1,452 first-parent commits): .sorry-db 320, .heartbeat-signals.json 301, .proof-kind-summary.json 258 rewrites. REPORTS set = 76 names. The '25 modified report files' was true at the opening snapshot; only 2 are modified now after the deploy commit.

**Assessment:** Idempotent-write helper (skip write when content is unchanged after masking generated/ts fields, or move stamps to a sidecar) is the right L2 fix and the same as RECORDS-10 option (b); moving stores out of git stays L3 per .state/README.md ('legacy report paths are APIs'). Keep dashboard-freshness stamp semantics intact.

<details><summary>Investigator detail</summary>

**Description:** 166 distinct root dotfiles were rewritten in the last 12 weeks; an average first-parent commit touches 7.1 of them (store-regeneration commits 23.2) and .sorry-db was rewritten 320 times. Comparing the last five rewrites of ten stores: for six — .sorry-db (3.3 MiB), .axiom-stratification.json (150 KiB), .conditional-form-report.json, .exfalso-vacuous-report.json, .honesty-self-test.json, .triage-report.json — every rewrite changed exactly one line, a timestamp/session field. The 33,548 root-dotfile blob versions (41% of all blobs) cost only 31.8 MiB packed, so the issue is churn, not bytes: a new blob and root tree every session, 25 report files modified in git status right now, and cross-seat merge conflicts (65 commit messages mention conflicts). Recommend an idempotent-write helper in scripts/ used by the report writers (skip the write when content is unchanged after masking generated/ts/session fields), or move those fields into a single .state/stamps.json. Moving the stores out of git is the s920 path but first needs the 75-path REPORTS API and the 29 freshness-manifest stores migrated.

**Impact:** Fewer objects and root-tree rewrites per session (estimate 5-20 blobs per commit), cleaner diffs, fewer integration conflicts and spurious dashboard-freshness invalidations; no public count changes.

**Risk:** Consumers that use a store's timestamp as a freshness signal (dashboard-freshness manifest inputs) need the stamp kept somewhere — hence the sidecar. Writers that emit public counts stay gated (s837).

**Governance:** Emission-plumbing change under the s837 blanket; .state/README.md warns that moving all REPORTS at once breaks consumers, so the idempotent-write helper is the level-2 alternative that needs no consumer migration.

**Prior art:** DIRECTIVES s920 state classification and .state/README.md; scripts/repo_state.py REPORTS; .gitignore:177-181 (.decl-index.json untracked for '400 KB of churn per session' — same reasoning).

**Evidence:** churn-per-commit.txt (1,452 first-parent commits since 2026-07-20; avg root dotfiles/commit 7.1, max 66; 'Record the stores regenerated' commits 23.2; .sorry-db 320, .heartbeat-signals.json 301, .proof-kind-summary.json 258 rewrites). report-churn.txt (pairs=5; changed_lines=10 all timestamp-like for the six files; .signature-registry 601 lines, .heartbeat-signals.json 6,239, .emission-compliance.json 218 = genuine content). agg-results.txt (root dotfiles: 197 paths, 33,548 blobs, 31.8 MiB disk). gitStatus snapshot (25 .*-report.json modified). scripts/repo_state.py:22-57 REPORTS (75 paths); scripts/dashboard-freshness/manifest.json references 29 root stores; `git grep -l .emission-compliance.json -- scripts dashboard/src tests` = 15 files, .triage-report.json 12.

**Verifier checks:** Ran the prior attempt's rewrites.sh (git log/diff --numstat between the last 6 first-parent rewrites of 8 stores); counted first-parent rewrites since 2026-07-20 for .sorry-db/.heartbeat-signals.json/.proof-kind-summary.json and total first-parent commits; counted REPORTS names in scripts/repo_state.py; checked current git status.

**Prior art found by verifier:** .gitignore:185-186 (.decl-index.json untracked for 400 KB churn/session); .state/README.md; scripts/repo_state.py REPORTS; DIRECTIVES s920 state classification.
</details>

### RECORDS-10 — Reduce per-session regeneration churn of the 75 root REPORTS dotfiles

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L3) · effort M · action change

**Verified:** Churn confirmed (dozens of 100 KB-5 MB report rewrites per closeout, many timestamp-only); recommend the idempotent-write option (L2, same as FOOTPRINT-06) and keep path moves as a separate L3 proposal.

**Corrections:** Churn facts hold in substance (.proof-kind-summary.json 71 commits since 09-01 vs 80 claimed; six stores rewrite on a timestamp alone; 25 REPORTS-class files were modified at audit start). Governance: option (a) moving report paths to .state/audits/ is L3 because .state/README.md calls the legacy paths APIs; option (b) idempotent writes is per-script tooling (L2) and is the same recommendation as FOOTPRINT-06 — the finding should recommend (b) and label it L2.

**Assessment:** Recommend option (b) now (L2); defer (a) to a per-producer/consumer L3 proposal. Merge with FOOTPRINT-06.

<details><summary>Investigator detail</summary>

**Description:** Regenerated REPORTS (repo_state.py REPORTS set) are rewritten and committed 30-80 times each over six weeks and sit modified in the working tree between closeouts (27 modified at the start of this audit), which buries the `git status` list that the s820 note says must surface orphaned work. Options: (a) regenerate-and-stage only inside the closeout commit and have detectors write to .state/audits/ by default, keeping the legacy root path as a symlink or a committed pointer; (b) make detectors skip the write when the JSON is semantically unchanged (sorted keys, no timestamp-only diffs) so unchanged reports do not churn.

**Impact:** Fewer blobs per closeout commit (dozens of 100 KB-5 MB JSON rewrites per session), a readable `git status`, and a path toward the .state/audits layout the owner already approved; small in bytes, real in operator attention.

**Risk:** Legacy root report paths are read by dashboard/lifecycle consumers (.state/README.md calls them APIs); moving them is L3 and must be done per producer/consumer pair. Option (b) is safe and incremental.

**Governance:** Changing report paths touches public dashboard inputs and the s920 state classification (L3: propose and wait). Option (b) (idempotent writes) is per-script tooling and could go L2.

**Prior art:** .state/README.md (s920) 'Reports: retain legacy paths'; scripts/repo_state.py REPORTS set; .gitignore:211-215 s820 rationale about `git status` as the orphan-work list.

**Evidence:** gitlog-since-0901 numstat: 44 of 74 touched root dotfiles changed in >=30 of 640 commits; .proof-kind-summary.json 80 commits, .exfalso-vacuous-report.json 77, .conditional-form-report.json 77, .axiom-discharge-report.json 77, .heartbeat-signals.json 71 (+43,214/-40,514 lines), .session-continuity.json 50 (+48,086/-11,266), .construction-tautology-report.json 40 (+22,833/-11,723). REPORTS set = 76 names / 75 tracked = 14.4 MB of the 55.5 MB root dotfiles. Git status snapshot at audit start: 27 modified files, 25 of them REPORTS-class *-report.json/audit files. .state/README.md: 'New cache and audit tools should use .state/cache/ and .state/audits/'; only .state/stamps/.gitkeep exists today (git ls-files .state).

**Verifier checks:** rewrites.sh over 8 stores; git log counts since 2026-09-01 for .proof-kind-summary.json (71 commits); REPORTS/LOCAL set sizes in scripts/repo_state.py (76/12); opening git status snapshot (27 modified, 25 REPORTS-class) vs now (2); .state/README.md 'legacy report paths are APIs'.

**Prior art found by verifier:** .state/README.md (s920) 'Reports: retain legacy paths'; scripts/repo_state.py REPORTS; .gitignore:211-215 s820 rationale.
</details>

### RECORDS-08 — Owner decision: retro-externalize or gzip the existing raw META payload (one-time, L4)

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L4 (orig L4) · effort M · action remove

**Verified:** Confirmed as an L4 owner decision: 291 MB of META is 136 files >=1 MB and 394 continuity-pinned paths must stay; default to forward-only policy (Option B), never a history rewrite — and note the real object store is ~770 MiB, not 1.24 GiB.

**Corrections:** Numbers hold (136 files >=1 MB = 291.2 MB; 394 continuity-pinned paths all present; dashboard pins 634, not 674, META paths). One premise correction: 'pack 1.24 GiB' counts the 534 MiB redundant promisor pack — the real object store is ~770 MiB, and removing tree copies indeed does not shrink it without a rewrite.

**Assessment:** Correctly presented as L4 owner options; Option B (forward policy only) is consistent with .state/README.md and the honesty culture, Option C (rewrite) is rightly discouraged. Option A's exclusion list (continuity pins, test fixtures, dashboard citations) is mandatory as stated.

<details><summary>Investigator detail</summary>

**Description:** Option A (owner-only): move the existing raw payload that no record pins (candidates: 136 files >=1 MB = 291 MB, or all raw kinds minus the 394 continuity-pinned paths) to the RECORDS-07 store, commit the sha256 manifest, and `git rm` the tree copies — history retained, no rewrite, tree shrinks ~290-370 MB. Option B (non-destructive): keep everything in tree, apply the forward policies only, and accept the 617 MB working tree. Option C (not recommended): history rewrite to recover pack space — L4, breaks every clone/mirror and the exact-commit receipt chain.

**Impact:** Option A: ~300 MB smaller checkout for every clone/worktree and faster status/grep/index immediately; evidential value preserved via hashes. Options B/C as stated.

**Risk:** Any path cited by a continuity record, test fixture (tests pin META/custom/*, META/run/*, META/s920-header-freshness/DESIGN.md, META/openai-math-review-2026-10-06/integration.json) or dashboard data must stay; a path-exclusion list derived from those citations is mandatory. Rewriting history (Option C) would invalidate receipts and mirrors.

**Governance:** Mass removal of files by pattern and anything touching history are user-only (AUTONOMY.md L4). Present as an explicit owner decision next to the non-destructive Option B; forward policies (RECORDS-01..05, 07) do not depend on it.

**Prior art:** .state/README.md: 'Classification does not grant permission to delete history'; AGENTS.md 'Durable records' immutability; s920 LOCAL untracking as the only precedent for tree removal.

**Evidence:** META path-bytes 617.3 MB, unique 471.9 MB; raw kinds 378.6 MB (61.3%); 136 files >=1 MB = 291.2 MB (47%); 205 >=500 KB = 346.4 MB (56%). Pinned by continuity records: 394 paths (26 .log, 6 .out, 3 .gz) all present on disk, validated by scripts/_session_continuity.py:101 (missing evidence → warning/closeout failure per docs/SESSION-CONTINUITY.md:80). Dashboard data pins 674 META .json paths (dashboard/src/data/glossary-entries.json). Codex worktrees at 09-21/09-28 commits carry 20-51 MB META vs 617 MB on main, so new worktrees from main pay the full cost. Removing tree copies does not shrink .git (pack 1.24 GiB per the shared context) without a rewrite.

**Verifier checks:** Counted META files >=1 MB from the HEAD index (136 = 291.2 MB, 47%); pins.py (394 pinned paths, 0 missing); dashboard META citation count; FOOTPRINT-01 pack analysis for the .git premise.

**Prior art found by verifier:** .state/README.md ('Classification does not grant permission to delete history'); AGENTS.md durable records; s920 LOCAL untracking precedent.
</details>

### FOOTPRINT-11 — Owner decision (L4): 54% of history is deleted screenshots and node_modules — rewrite or live with it

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L4 (orig L4) · effort XL · action remove

**Verified:** Confirmed: ~390 MiB (54%) of reachable history is deleted screenshots/node_modules reclaimable only by an L4 history rewrite the repo has deliberately declined; recommendation to not rewrite stands.

**Corrections:** Numbers hold: .work 195.4 MiB (795 blobs), tests 161.6 (mobile-audit* 154.9), dashboard-v2 35.4, node_modules anywhere 69.7, PNG 379.3 MiB = 52.6% of reachable blob bytes; META is 165.3 MiB of history. .gitignore:200-202 records 'Rewriting history to reclaim the pack is deliberately NOT done'. With FOOTPRINT-07 corrected, the 'satellites/CI get shallow clones' mitigation applies to satellites and manual verification clones only, not sr.ht CI.

**Assessment:** Correctly framed as an L4 owner decision with a recommendation against: a filter-repo rewrite would invalidate every commit-bound receipt, journal citation, mirror and worktree, which the honesty/reproducibility culture depends on. Stopping the bleed (FOOTPRINT-02/03) is the right answer.

<details><summary>Investigator detail</summary>

**Description:** Of 720 MiB reachable history blobs, about 392 MiB are paths that no longer exist in HEAD: .work/desktop-audit/shots/*_FULL.png and siblings (195.4 MiB; 10 files/0.14 MiB remain), tests/mobile-audit{,-before}/*.png (≈160 MiB; 1 file remains), dashboard-v2/ incl. node_modules (35.4 MiB) and dashboard/node_modules/.bin/workerd (27.9 MiB). Only a history rewrite (git filter-repo --invert-paths over those paths) reclaims them: every clone would shrink from ≈770 to ≈380 MiB (estimate), but all 7,251 commit ids change, every commit-bound receipt, journal citation, META reference, the sr.ht mirror and the legion canonical need re-pointing, every clone and worktree must be re-cloned, and .gitignore:198-200 records a deliberate decision not to do this. Recommendation: do not rewrite; the bleed is stopped (.work/ 2026-07-29, tests PNGs 2026-06-10, META via FOOTPRINT-02/03) and satellites/CI get shallow clones (FOOTPRINT-07). Presented so the owner decides with numbers.

**Impact:** About −390 MiB per clone permanently, at the price of invalidating every historical hash the project's honesty and reproducibility culture relies on.

**Risk:** Breaks commit-bound receipts and citations, every clone/mirror/worktree, and the immutable-records value; filter-repo mistakes are unrecoverable without the pre-rewrite mirror.

**Governance:** Rewriting git history is user-only under AUTONOMY.md. The non-destructive alternatives (stop future growth, shallow clones, digest policy) are L1-L3 and are the recommendation.

**Prior art:** .gitignore:198-200 ('Rewriting history to reclaim the pack is deliberately NOT done'); .gitignore:158 (audit 2026-06-10: 'superseded versions are 53% of the git pack'); docs/audit-archive/AUDIT-2026-07-28.md:355-356.

**Evidence:** agg-results.txt top-level table (.work 195.4 MiB, tests 161.6, dashboard-v2 35.4; '*.png' 379.3 MiB = 52.6% of history disk; 'node_modules anywhere' 69.7 MiB; dashboard/node_modules/.bin/workerd 27.9 MiB single version). tree-results.txt last line (.work 10 files, node_modules 0, dashboard-v2 0, tests/mobile-audit* 1 in HEAD). .gitignore:157-160, 187-203. docs/audit-archive/AUDIT-2026-07-28.md:355-356.

**Verifier checks:** Re-aggregated the prior attempt's object dump (122,715 reachable objects, 720.5 MiB blob disk) by top-level dir, by .png and by node_modules with awk; read .gitignore:185-204; checked that the dump's HEAD line is f965fdf84.

**Prior art found by verifier:** .gitignore:158 (audit 2026-06-10) and :200-202; docs/audit-archive/AUDIT-2026-07-28.md:349-356.
</details>

### FOOTPRINT-05 — 53 tracked files (33.8 MiB) contradict .gitignore; 21 root build/loop transcripts are tracked

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L3 (orig L2) · effort S · action remove

**Verified:** 53 tracked files (33.8 MiB) contradict .gitignore and 21 root transcripts are tracked, confirmed; fix ignore rules and the case collision now (L1/L2) but untracking the logs/.narratives-db conflicts with .state/README.md's 'historical logs are research state' and needs owner approval (L3).

**Corrections:** Counts and rules confirmed (25 .claude/ via :61, 16 META tarballs via :55, 1 .pyc, 8 .s839/.s840 logs + .deploy-run.log via :230, .narratives-db via :18 and force-added by backfill-narratives-loop.sh:50 `git add -f`, report.html :136, scripts/.envcheck-cache-test.sh :231; 21 root logs 16.0 MiB; .session-loop-stops.log read by directive-audit.py:43, meta-review.py:52, session-loop.sh:117-137; PLAN.md/plan.md collision present in main and both Codex worktrees). Governance correction: .state/README.md classifies 'historical logs' as research state to 'track and preserve', states the s920 migration 'does not remove research logs or a database merely because a script also writes it' and 'New unknown files default to retained research state, never automatic deletion' — this conflicts with .gitignore:211-230 (s820/s891) calling the transcripts scratch, so untracking the 21 transcripts and .narratives-db is an owner decision (L3), as RECORDS-06 says.

**Assessment:** Ignore-rule fixes (`/.claude/*` plus negations), the `git mv` for the case collision, and untracking the .pyc, report.html and .envcheck-cache-test.sh are fine at L1/L2. The `git rm --cached` of the transcripts and the .narratives-db decision must be proposed and wait (L3); untracking keeps files on disk and in history so it is not L4.

<details><summary>Investigator detail</summary>

**Description:** `git ls-files -ci --exclude-standard` returns 53 files: 25 under .claude/ (the directory is ignored at .gitignore:61, so new hooks/skills are silently skipped by `git add` while 11 stale .claude/sessions/2026-03-*.md stay tracked); 10 root transcripts (.deploy-run.log, .s839-{build,end,session}.log, .s840-build{,2,3}.log, .s840-session.log, ~16 MiB) that .gitignore:218-233 (s820/s891) calls scratch; .narratives-db (ignored at :18 but force-added by scripts/archive/backfill-narratives-loop.sh:50); 16 META *.tar.gz; one META/s911-process-metrics/probes/baseline-2303457d0/__pycache__/*.pyc; report.html (:136); scripts/.envcheck-cache-test.sh (:231). Twelve more root logs (.loop-cycle-765..770.log, .end-764.log, .push-heal-767/771.log, .loop-start-765.log, .loop-end.log, .session-run.log) are the same class but predate the rule. Keep .session-loop-stops.log (read by scripts/directive-audit.py:43, scripts/meta-review.py:52, scripts/session-loop.sh:117-137). Recommend `git rm --cached` for the ~22 transcripts, the .pyc, report.html and .envcheck-cache-test.sh (files stay on disk, history intact); decide .narratives-db (ignore rule and force-add script disagree); replace `.claude/` with `/.claude/*` plus negations for hooks/, skills/, settings.json, package.json; and resolve the known META/s912-unbounded-scope/PLAN.md vs plan.md case collision with one `git mv`, which keeps this macOS checkout permanently dirty.

**Impact:** About −17 MiB checkout, truthful ignore rules, less git status noise (the list that surfaces orphaned work, per .gitignore:222-224), and no more silently-untracked hooks.

**Risk:** A reader of an old root transcript would break (none found by git grep); untracking is reversible from history; the .claude negation must be tested against the live directory.

**Governance:** Untracking ~25 scratch files is small and bug-justified (they violate the repo's own ignore rules) but is still a tree deletion, so not L0/L1; not L4 (no journal, code module or pattern-wide deletion). Ignore-rule edits alone are L1.

**Prior art:** .gitignore:218-233 (s820, s891 comments); .state/README.md and scripts/repo_state.py LOCAL (s920 untracked 12 local files — confirmed complete); AUDIT-2026-07-28 untracking of .work/; known PLAN.md/plan.md collision in the task context.

**Evidence:** tracked-but-ignored.txt (53 paths; `git cat-file --batch-check` sum 35,477,154 B, hygiene-3.txt). root-logs.txt (22 matches incl. one JSON false positive → 21 logs; tree-results.txt 'root *.log' 21 files 16.04 MiB). .gitignore lines 18, 55, 61, 136, 157-160, 218-233. `git ls-tree -r --name-only HEAD | tr A-Z a-z | sort | uniq -d` → meta/s912-unbounded-scope/plan.md. hygiene-context.txt: `git grep` finds no consumer of the .s839/.s840/.loop-cycle logs. scripts/repo_state.py LOCAL set: none of its 12 files is still tracked.

**Verifier checks:** git ls-files -ci --exclude-standard with per-file sizes (53 files, 35,477,154 B); tracked root *.log listing (21 files, 16,815,943 B); .gitignore lines 18/55/57/61/136/211-231; scripts/archive/backfill-narratives-loop.sh:50; readers of .session-loop-stops.log; git ls-files/status on META/s912-unbounded-scope; read .state/README.md classification table.

**Prior art found by verifier:** .gitignore:211-230 (s820/s891); .state/README.md and scripts/repo_state.py LOCAL (s920); AUDIT-2026-07-28 .work untracking; known PLAN.md collision in task context.
</details>

### RECORDS-06 — Untrack the four root build logs that the repo's own ignore rule already classifies as scratch

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L3 (orig L3) · effort S · action remove

**Verified:** Confirmed: the four .s839/.s840 build logs (16.6 MB, added with s840) match the repo's own scratch ignore rule yet .state/README.md protects historical logs, so untracking them is an L3 owner decision with history retained.

**Corrections:** All facts hold: four logs = 16.57 MB (30% of root-dotfile bytes), added with the s840 axiom-deletion commit, matched by .gitignore:230 `.s[0-9][0-9][0-9]*-*.log` whose s820 rationale (:211-215) calls such transcripts scratch, and referenced only by fingerprint/index dumps that list every tracked path. .state/README.md ('historical logs' are research state; 'never automatic deletion'; s920 untracked only 12 named LOCAL files) makes this an owner decision.

**Assessment:** Correctly scoped at L3 (propose and wait); history is retained so it is not L4. This supersedes FOOTPRINT-05's L2 for the same files. If declined, record the decision so audits stop re-raising it. Leaving a 1 KB digest under META/s840-… is a good touch.

<details><summary>Investigator detail</summary>

**Description:** `git rm --cached .s839-build.log .s840-build.log .s840-build2.log .s840-build3.log` (history retained, working files kept), optionally leaving a 1 KB digest (sha256 + exit + job count) under META/s840-horizontal-lift-decision/ so the s840 decision record keeps a verifiable pointer. Non-destructive alternative: leave tracked and only gzip at rest is not possible without a path change, so the real alternative is 'do nothing'.

**Impact:** 16.6 MB off every checkout and off `git grep`/index operations at zero evidential cost (the s840 journal and decision record carry the verdict); aligns the tree with the project's own stated rule.

**Risk:** The .state/README.md classifies 'historical logs' as research state and says the s920 migration untracked only the 12 named LOCAL files, so this needs an explicit owner yes; if declined, record the decision so future audits stop re-raising it.

**Governance:** Untracking tracked research-state files is outside the L2 blanket (.state/README.md: 'New unknown files default to retained research state, never automatic deletion'). Propose and wait; history is not rewritten, so it is not L4.

**Prior art:** .gitignore:211-230 (s820 rationale, s891 generalisation); scripts/repo_state.py LOCAL set and .state/README.md s920 untracking precedent (`git rm --cached` retains working files and history).

**Evidence:** Four files, 16.57 MB, 135,759 lines, added in c93ef0444 (2026-08-14, 's840: DELETE the jointly-inconsistent horizontalLift ODE axiom pair'). `git check-ignore --no-index -v .s839-build.log` → .gitignore:230 `.s[0-9][0-9][0-9]*-*.log`; the s820 comment at .gitignore:211-215 says these per-session build transcripts 'are scratch: the verdict that matters is recorded in the journal and in .last-build-output' and that they bury the one list that surfaces orphaned work. No journal, doc, script or dashboard file references them; the only hits are fingerprint JSONs and index dumps that list every tracked path. They are 30% of all root-dotfile bytes (55.5 MB) and larger than the entire REPORTS set (14.4 MB).

**Verifier checks:** cat-file sizes of the four logs (16,571,433 B); git log --diff-filter=A (c93ef0444, 2026-08-14, s840); .gitignore:211-230 text; git grep for references outside META/JSON/bin dumps; root dotfile count/bytes (145 files, 55.5 MB); read .state/README.md.

**Prior art found by verifier:** .gitignore:211-230 (s820/s891); .state/README.md and scripts/repo_state.py LOCAL (s920 `git rm --cached` precedent).
</details>

### TOOLING-03 — 24 tracked root files (16.7 MB) have no producer or consumer anywhere in code; four are raw lake build logs re-committed a week after s797 untracked the same class

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L3 (orig L4) · effort S · action remove

**Verified:** Corrected: 24 tracked root files (16.7 MB) have no code reader, but 8 are already ignore-matched, .wheeler-research.json is a journal-cited research record and .session-run.log is deliberately visible; propose an enumerated untrack of the remaining logs at L3.

**Corrections:** 8 of the 24 are already matched by .gitignore: the four build logs plus .s839-end/.s839-session/.s840-session via .gitignore:230 `.s[0-9][0-9][0-9]*-*.log` (added s891, after the logs were committed) and .deploy-run.log via :106 `.deploy-*.log`, so the proposed `/.s*-build*.log` and `/.*-build.log` patterns are redundant. `.session-run.log` is deliberately kept visible (.gitignore:226-229, s891), so a `/.*-run.log` pattern would contradict that note. `.wheeler-research.json` is a research record cited in JOURNAL/session-587.md:108,183 ('28 verified citations + provenance verdict'), not an orphan log, and must be excluded. The loop-cycle/loop-start/end-764/push-heal class (10 files, 2026-08-01) has not recurred, so the growth-prevention value is small. Governance: AUTONOMY L4 is 'mass-delete files matched by a pattern'; `git rm --cached` of an enumerated list keeps the files on disk and every blob in history, and the repo's own .gitignore notes (s820/s891) classify these transcripts as scratch — L3 propose-and-wait (RECORDS-06's level) fits better than L4.

**Assessment:** Keep: add ignore patterns only for the uncovered loop-cycle/loop-start-NNN/end-NNN/push-heal-NNN names (L1) and propose an enumerated `git rm --cached` list (L3) that excludes .wheeler-research.json and .session-run.log. Saving is 16.7 MB off each checkout, not off the pack (blobs stay in history). RECORDS-06 already proposes untracking the four build logs.

<details><summary>Investigator detail</summary>

**Description:** Root dotfiles with zero mentions in Makefile, scripts, hooks, tests, dashboard or docs: .s840-build3.log 4.26 MB, .s839-build.log 4.26 MB, .s840-build2.log 4.25 MB, .s840-build.log 3.80 MB (all committed 2026-08-14), 14 loop/session logs (.loop-cycle-765..770.log, .loop-end.log, .loop-start-765.log, .end-764.log, .s839-end.log, .s839-session.log, .s840-session.log, .session-run.log, .deploy-run.log, .push-heal-767/771.log), .wheeler-research.json (46 KB, 2026-06-02), .campaign-12h-start(-human), and the empty .claude-update-errors. Commit 14633527b (s797, 2026-08-07) already untracked '90MB of tracked build logs', so the class keeps returning. Non-destructive first step (L1): add ignore patterns `/.s*-build*.log`, `/.*-build.log`, `/.loop-cycle-*.log`, `/.loop-start-*.log`, `/.end-*.log`, `/.push-heal-*.log`, `/.*-run.log` so they cannot be re-added. Owner decision: `git rm --cached` the 24 files (history retained, 16.7 MB off every checkout), or move the four build logs under META/<session>/ if they are evidence for a journal entry.

**Impact:** 16.7 MB (29% of all tracked root-dotfile bytes) removed from every clone and from repo_state.py's inventory surface; prevents the next session from committing the next 4 MB build log. Measured sizes; growth prevention is an estimate.

**Risk:** If any of the logs is cited as evidence by a journal or META record, untracking loses nothing (history keeps the blob) but a link could dangle; grep shows the names only in META inventory listings, not in prose.

**Governance:** Adding .gitignore patterns is L1. Removing 24 tracked files by pattern is explicitly L4 ('mass-delete files by pattern'); the honesty culture lists historical logs as records, so this is presented as an owner decision with the non-destructive alternatives (ignore-only; or relocate the four build logs under META/ with a sha256 manifest).

**Prior art:** Commit 14633527b (s797 Bundle C) untracked 90 MB of build logs; .state/README.md ('historical logs' are research state to preserve, but 'Local' state is 'Ignore; recreate locally'); scripts/repo_state.py --check guards only the 12 named LOCAL files; .gitignore:239 already ignores /.auto-emit-state.json.

**Evidence:** reports2.out 'orphan:no-code-mention: 24 files, 16740898 bytes'; git log -1 --format=%cs per file (2026-08-14 for the four build logs, 2026-08-01 for loop-cycle logs); git log -- scripts/archive/_cognitive_silence.py shows 14633527b 's797 ... 90MB of tracked build logs untracked'; git grep -l for each name returns only META/ inventory snapshots (26-31 hits each, i.e. full-tree listings).

**Verifier checks:** Listed all 24 files with `git ls-files --error-unmatch`, stat sizes and `git log -1` (sum 16,740,898 bytes, all tracked); `git log --diff-filter=A` on the four build logs -> c93ef0444 (s840, 2026-08-14); `git show --stat 14633527b` -> 8 logs untracked on 2026-08-07; git grep of 9 names outside META; `git check-ignore -v --no-index` on all 24; read .gitignore:99-232; grep JOURNAL/session-587.md for .wheeler-research.json; checked for untracked new instances of the loop-cycle/push-heal class; read AUTONOMY.md L2-L4 text.

**Prior art found by verifier:** RECORDS-06 (untrack the four build logs, L3); commit 14633527b (s797) and .gitignore:103-106, 213-230 (s820/s891 scratch-log policy); .gitignore:226-229 explicitly protecting .session-run.log; JOURNAL/session-587.md citing .wheeler-research.json.
</details>

### FOOTPRINT-09 — Add a .gitattributes (none exists) to cut diff/merge cost on logs, archives and generated stores

**Verdict:** corrected · **impact** 1 (orig 2) · **level** L1 (orig L2) · effort S · action add

**Verified:** No .gitattributes exists and -diff/binary marks for logs, archives and generated stores are safe (L1), but merge=union must be dropped: activity.log is head-truncated on rotation and .session-loop-stops.log is edited in place.

**Corrections:** No .gitattributes exists (tracked or .git/info). `-diff`/`binary` attributes are safe for in-tree tooling: the only script diffing these stores is sorry-db-guard.sh (`git diff --cached --name-only`, unaffected). But `merge=union` is unsafe for both proposed ledgers: JOURNAL/activity.log is head-truncated by end-session.sh (keeps the last 3,000 lines when >5,000) and rotate-activity-log.sh (keeps 30%), so a union merge would resurrect rotated lines and duplicate the archive; .session-loop-stops.log is rewritten in place by `sed -i` (xrepeat suffix on the last line, session-loop.sh:130-132), so it is not append-only either.

**Assessment:** Keep the -diff/binary part (L1, formatting-class) for logs, archives, gz/png and the big generated stores (reviewers use --text). Drop the merge=union drivers; the conflict-reduction benefit therefore disappears and the impact is small.

<details><summary>Investigator detail</summary>

**Description:** There is no .gitattributes, so every git diff, log -p, show and merge treats the 8.8 MiB .signature-registry, 5.3 MiB .lei-audit.json, 22 MiB activity archives, 46k-line build logs and gz/png blobs as reviewable text. Recommend `*.gz *.tar.gz *.png *.jpg binary`; `JOURNAL/activity-archive/*.log -diff`; `META/**/*.log -diff`; `.signature-registry .lei-audit.json .sorry-db -diff linguist-generated` (diff on demand with --text); and `merge=union` only for strictly append-only timestamped ledgers (JOURNAL/activity.log, .session-loop-stops.log) so concurrent seats stop conflicting on them. Not for heartbeats.md or journals, which are edited rather than appended.

**Impact:** Lighter diffs in review and in hooks that diff staged files; fewer manual conflict resolutions in multi-seat integration; no byte savings.

**Risk:** merge=union interleaves both sides' lines — safe only for timestamped append-only lines; -diff hides content in review unless --text is passed.

**Governance:** -diff/binary attributes are formatting-class config (L1); merge drivers change integration semantics and should go through an L2 proposal.

**Prior art:** None found: no .gitattributes has been tracked, and no proposal or directive mentions one.

**Evidence:** `git ls-files | grep -i gitattributes` → none. Sizes from tree-results.txt. `git log --all -i --grep=conflict --oneline | wc -l` = 65, several on activity/heartbeat/sorry-db merges (hygiene-2.txt). scripts/end-session.sh:1166-1181 and scripts/rotate-activity-log.sh show activity.log is append-then-rotate.

**Verifier checks:** git ls-files for .gitattributes and ls of .git/info/attributes; git grep for scripts/hooks/Makefile/tests that `git diff|show|log` the stores; read scripts/end-session.sh:1166-1181, scripts/rotate-activity-log.sh:40-75 and scripts/session-loop.sh:117-137.

**Prior art found by verifier:** None (no .gitattributes ever tracked; no proposal).
</details>

### FOOTPRINT-10 — gzip closed activity archives at rest after teaching the three readers .gz (checkout −75 MiB, pack ±0)

**Verdict:** confirmed · **impact** 1 (orig 1) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: gzipping the 7 closed activity archives saves ~75 MiB of checkout and nothing in .git; only worth doing behind activity_log.py/lei-audit.py .gz support, keeping the current month plain (L2, impact 1; duplicate of RECORDS-09).

**Corrections:** Readers confirmed: scripts/activity_log.py:44 glob('activity-*.log') (shared by emission-analytics, backfill-compliance, cross-session-digest, retrospective), scripts/lei-audit.py:471 glob('*.log'), scripts/dashboard-freshness/manifest.json:195 ('JOURNAL/activity-archive/**', would also fingerprint .gz); writers end-session.sh:1172 and rotate-activity-log.sh:50 append to the current month; proof-delta.sh only mentions the archive in a comment. Two journals cite archive paths literally (JOURNAL/session-498.md ×2, JOURNAL/sessions-499-572-empty-stubs.md) and would point at renamed files. gzip ratio 9.2-9.6% as stated; pack saving zero (archives already 0.03-1.55 MiB packed).

**Assessment:** Low-value but accurate; only closed months, behind the shared reader, with a line-count test. Renaming tracked record files is a path change to research-state logs — content byte-identical — so L2 is defensible but the owner should be told about the two journal citations. Same finding as RECORDS-09; impact should match (1).

<details><summary>Investigator detail</summary>

**Description:** JOURNAL/activity-archive holds 8 month files, 82.5 MiB plain; gzip -9 yields 7.9 MiB (9.6%). Git already stores them at 0.03-1.55 MiB each, so the pack saves nothing and gz blobs would lose delta compression for months still being appended; only closed months (2026-03..09) qualify. Readers glob *.log — scripts/activity_log.py:44, scripts/lei-audit.py:471, scripts/dashboard-freshness/manifest.json:195 — and each needs a gzip.open fallback; the rotation in scripts/end-session.sh:1166-1181 and scripts/rotate-activity-log.sh:50 appends to activity-$(date +%Y-%m).log and must keep the current month plain. Payoff is working-tree size and grep speed only; records are byte-identical after gunzip. Low priority, included because the July audit left it half-decided.

**Impact:** −75 MiB checkout (−9% of tree), zero pack change, small reader change.

**Risk:** A missed reader makes months of history invisible (the failure the July rebuttal warned about) — add a test comparing archive line counts before and after.

**Governance:** Touches lifecycle scripts (end-session.sh rotation) and record readers; the records themselves are untouched.

**Prior art:** docs/audit-archive/AUDIT-2026-07-28.md P3 ('gzip the activity archives') and its recorded rebuttal (:711-720: readers glob *.log; zero .git saving).

**Evidence:** gzip-ratios.txt (per-file ratios; TOTAL 82.5 → 7.93 MiB). tree-results.txt (activity-2026-05.log 22.36 MiB packed 0.03; -08 15.14 packed 1.55). archive-consumers.txt (reader lines). docs/audit-archive/AUDIT-2026-07-28.md:357-359 and :711-720.

**Verifier checks:** Summed JOURNAL/activity-archive sizes (8 files, 86,553,019 B = 82.5 MiB); gzip -9 of activity-2026-05.log to a pipe (23,446,145 → 2,148,747 B); git grep for every activity-archive reader/writer; read scripts/activity_log.py:33-46 and docs/audit-archive/AUDIT-2026-07-28.md:711-720; git grep for literal archive-path citations.

**Prior art found by verifier:** docs/audit-archive/AUDIT-2026-07-28.md:357-359 proposal and :711-720 rebuttal (readers glob *.log; zero .git saving).
</details>

### RECORDS-09 — gzip closed monthly activity archives at rest behind the shared reader

**Verdict:** confirmed · **impact** 1 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed (duplicate of FOOTPRINT-10): gzip-at-rest for closed activity archives saves ~78 MB of checkout and nothing in .git, needs .gz support in activity_log.py and lei-audit.py and leaves two journal path citations stale (L2, impact 1).

**Corrections:** Archive 86.55 MB; gzip 10.9:1 confirmed (23,446,145 → 2,148,747 B). Reader list refined: direct readers are scripts/activity_log.py (shared), scripts/lei-audit.py:471 and the dashboard-freshness manifest glob; end-session.sh:1172 and rotate-activity-log.sh:50 are writers that must keep the current month plain; proof-delta.sh only mentions the archive in a comment. Two journal entries (JOURNAL/session-498.md, sessions-499-572-empty-stubs.md) cite archive paths literally and would go stale on rename.

**Assessment:** Same finding as FOOTPRINT-10; keep one entry. Fine behind the shared reader with a sha256 of the uncompressed bytes and a line-count test, closed months only; L2. Impact aligned with FOOTPRINT-10 at 1 (checkout-only payoff, zgrep inconvenience).

<details><summary>Investigator detail</summary>

**Description:** Compress closed months (JOURNAL/activity-archive/activity-YYYY-MM.log → .log.gz) once the month is over, teach scripts/activity_log.py (the shared reader) to open .gz transparently, commit a sha256 of the uncompressed bytes next to each archive, and update the three direct readers (lei-audit.py, proof-delta.sh, end-session.sh) and the dashboard-freshness fingerprint input glob. Bytes are unchanged after decompression, so immutability holds.

**Impact:** ~78 MB less working tree per checkout and faster full-corpus scans; no information loss. Secondary to RECORDS-02 (which stops the growth); the two combine to make archives both small and signal-dense.

**Risk:** `git grep` does not use textconv, so ad-hoc grepping of archives needs `zgrep`; the monthly rotation must never compress the current month (rotate-activity-log.sh appends to it).

**Governance:** Renaming tracked record files (.log → .log.gz) is a cross-module tooling change (L2); the content is byte-preserved and a sha256 is committed, so it is not a record deletion.

**Prior art:** scripts/activity_log.py shared-reader abstraction (already joins multi-line payloads); rotate-activity-log.sh F2.1 event-aligned cut; META/journal-system-deep-audit-2026-05-27.md.

**Evidence:** 8 archives = 86.55 MB (activity-2026-05.log 23.45 MB, 2026-08 15.87 MB); gzip -9: 23,446,145 → 2,148,747 B (10.9:1), 15,874,409 → 1,428,661 B (11.1:1) → ~8 MB total. Readers: scripts/activity_log.py:33-34 (CURRENT_LOG/ARCHIVE_DIR) used by emission-analytics.py, backfill-compliance.py, cross-session-digest.py, retrospective.py; direct mentions in lei-audit.py, proof-delta.sh, end-session.sh (2); scripts/dashboard-freshness/manifest.json:195 lists 'JOURNAL/activity-archive/**' as fingerprint sources. No .gitattributes exists (git ls-files .gitattributes empty), so no textconv is in play today. git already zlib-compresses blobs, so the saving is working-tree and grep time, not pack size.

**Verifier checks:** Same as FOOTPRINT-10: archive sizes, gzip -9 to a pipe, git grep of all archive readers/writers, scripts/activity_log.py:33-46, docs/audit-archive/AUDIT-2026-07-28.md:711-720, literal path citations.

**Prior art found by verifier:** scripts/activity_log.py shared reader; rotate-activity-log.sh F2.1; AUDIT-2026-07-28 rebuttal.
</details>

### FOOTPRINT-07 — CI and satellites clone the full ~770 MiB history; use shallow clones

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort S · action change

**Verified:** CI and recipes do clone full history, but builds.sr.ht has no shallow_clone option and its worker always full-clones; limit the recommendation to `git clone --depth 1` in the README/REPRODUCIBILITY recipe and for satellites (L2, impact 2).

**Corrections:** `shallow_clone` is not a builds.sr.ht manifest option: the parser accepts only arch, artifacts, environment, image, oauth, packages, repositories, secrets, shell, sources, submitter, tasks, triggers, and the worker always runs `git clone <url> <name>` then `git -C <name> checkout -q <ref>` (full clone). A manual `--depth 1` clone inside a task would lose the git.sr.ht integration that injects the pushed revision through sources#ref. The server supports shallow/deepen-* but advertises no `filter` capability, so partial clone is unavailable too. What remains true: README/REPRODUCIBILITY verification recipes and new satellites can use `git clone --depth 1` (verify-checkout.py only uses rev-parse and records shallow_repository=true), and `git maintenance start` is fine for long-lived clones.

**Assessment:** Drop the `.build.yml shallow_clone` step (impossible). Keep: `--depth 1` in the verification-clone recipe (docs, L1/L2) and for satellites; integrators keep full clones for ancestry checks. CI transfer savings are not achievable via the manifest, so impact falls.

<details><summary>Investigator detail</summary>

**Description:** .build.yml lists `sources:` without `shallow_clone: true`, and README.md:504/514 and docs/REPRODUCIBILITY.md:21 give plain `git clone`. A full clone transfers about 770 MiB of objects and checks out 815 MiB; a --depth=1 clone needs only the HEAD snapshot — 274.7 MiB as packed inside the current pack (a standalone shallow pack is estimated at 300-350 MiB), roughly 2.5x less — and the exact-commit receipt only needs the commit. sr.ht offers no partial-clone blob filters or LFS, so depth is the available lever; integrator seats (legion) keep full clones. Add `shallow_clone: true` to .build.yml, mention `--depth 1` in the verification clone recipe, and on long-lived satellites enable `git maintenance start` with fetch.writeCommitGraph (a multi-pack-index already exists here).

**Impact:** Each clean-checkout CI run and new satellite downloads roughly 450 MiB less (estimate) and checks out faster; no history change.

**Risk:** Shallow clones cannot compute history-based values (`git describe`, journal-derived stats); verify scripts/verify-checkout.py uses only HEAD. The sr.ht CI reportedly needs a paid account (s920 notes).

**Governance:** Editing an existing CI manifest and clone recipes is deploy/infra plumbing under the s837 blanket; creating a new CI job would be L3.

**Prior art:** DIRECTIVES s920 (clean-checkout CI with commit-bound receipts, .build.yml); docs/REPRODUCIBILITY.md; scripts/envcheck.sh:104 already uses `fetch --depth 1` for the checker.

**Evidence:** ci-clone-hooks.txt (.build.yml lines 16-17, no shallow key; README/REPRODUCIBILITY clone lines). tree-results.txt (HEAD blobs packed 274.7 MiB of 814.8 raw). objects.by-type.txt (reachable objects ≈769 MiB). .git/objects/pack/multi-pack-index present. Verify the builds.sr.ht manifest `shallow_clone` option in its reference before relying on it.

**Verifier checks:** Read .build.yml, README.md:504/514, docs/REPRODUCIBILITY.md:21, scripts/envcheck.sh:104, scripts/verify-checkout.py (rev-parse only; records shallow_repository at :114); fetched builds.sr.ht manifest reference source, buildsrht/manifest.py parser and worker/tasks.go CloneGitRepo via GET; read-only `git ls-remote` capability advertisement from git.sr.ht.

**Prior art found by verifier:** DIRECTIVES s920 clean-checkout CI decision; docs/REPRODUCIBILITY.md; scripts/envcheck.sh:104 already fetches --depth 1.
</details>

### FOOTPRINT-12 — .state/MIGRATION-SURFACE.md is documented as historical but regenerated every session

**Verdict:** confirmed · **impact** 1 (orig 1) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed: .state/MIGRATION-SURFACE.md is documented as a historical audit yet rewritten by Makefile:627 and superend-session.sh:609; freeze or reclassify it (L1).

**Corrections:** Makefile:627 and superend-session.sh:609 regenerate .state/MIGRATION-SURFACE.md via scripts/audit-state-paths.py while .state/README.md calls it 'a historical migration audit, not a current count'; 4 commits touch it (last 30106c0b8, 2026-05-28). It showed as modified in the conversation's opening git status but is clean now, i.e. the regeneration produces churn that is discarded or committed intermittently.

**Assessment:** Freeze it (drop the superend write; make the Makefile target explicit-only) or reclassify it as a report in repo_state.py. Tiny, L1 (L2 if the Makefile recipe is removed).

<details><summary>Investigator detail</summary>

**Description:** .state/README.md calls .state/MIGRATION-SURFACE.md 'a historical migration audit, not a current count', yet the Makefile and scripts/superend-session.sh rewrite it and it shows as modified in this checkout (4 commits so far). Either freeze it (stop regenerating) or reclassify it as a report in scripts/repo_state.py. Tiny, but it is the kind of drift that blurs 'what is a record'.

**Impact:** Removes one spurious per-session diff and a documentation/behaviour contradiction.

**Risk:** None.

**Governance:** One-file doc/config fix; removing the Makefile recipe that writes it would be a small L2 tooling change.

**Prior art:** .state/README.md; DIRECTIVES s920 state classification.

**Evidence:** `git grep -ln MIGRATION-SURFACE -- scripts Makefile` → Makefile, scripts/superend-session.sh (and scripts/archive/STALE.md); `git log --format=%h -- .state/MIGRATION-SURFACE.md | wc -l` = 4; gitStatus snapshot lists ' M .state/MIGRATION-SURFACE.md' (hygiene-2.txt).

**Verifier checks:** git grep MIGRATION-SURFACE in scripts/Makefile/.state/docs; read Makefile:625-629 and scripts/superend-session.sh:609; git log on the file; GIT_OPTIONAL_LOCKS=0 git status/diff on it; read .state/README.md.

**Prior art found by verifier:** .state/README.md; DIRECTIVES s920 state classification.
</details>

### TOOLING-11 — Session-close pipeline re-commits ~19 root state files per cycle (~815 MB bytes-x-commits in 400 commits) and records no phase timings

**Verdict:** refuted · **impact** 1 (orig 4) · **level** L1 (orig L3) · effort L · action change

**Verified:** Refuted: the '815 MB' is raw bytes x commits — all root-state churn in the last 782 commits packs to ~12 MB and the five registries' full history to ~13 MB (~1% of the 1.24 GiB pack); keep only the L1 per-phase timing emits and drop the L3 commit-cadence redesign.

**Corrections:** 'Bytes x commits' is uncompressed and unrelated to what git stores: the entire root-dotfile churn of the last 782 commits occupies ~12 MB of pack, and the five registries' whole history ~13 MB, about 1% of the 1.24 GiB pack — they are not 'the tooling-side driver' of repository growth (FOOTPRINT-02 attributes it to evidence bundles). 'Skip the commit when a file is byte-identical' is already git's behaviour (one blob per distinct content, unchanged files never enter a commit); key-sorted JSON would shrink raw diffs, not the pack. Timing: ELAPSED is already emitted in the `complete` pipeline event (e.g. 616 s for s953) and phase_a/phase_d events are timestamped, so coarse phase timing is derivable; only phases B/C/E lack markers. The whitelist holds 16 root dotfile names (not 19) and db_files 12 (not 16), and the whitelist does not decide what is committed (git_add_tracked does).

**Assessment:** Drop the growth claim and the L3 'derivable vs research state' decision — nothing in the size data justifies changing what the lifecycle commits, and such a change would touch honest-count-bearing files. The only part worth keeping is the L1 per-phase timing emits for phases B/C/E; FOOTPRINT-06 (timestamp-only rewrites) is the real, small churn item.

<details><summary>Investigator detail</summary>

**Description:** `make end` runs end-session.sh (2,014 lines, 76 scripts, phases A scan+integrity, B docs+artifacts, C cleanup, D commit+push, E sync+recap) and additionally `make test`, `make honesty`, `make graph-audit`, `make doc-stale`, `make dashboard-freshness` and `make deploy` (deploy-dashboard.sh 1,088 lines -> push-dashboard.sh 2,063 lines / 15 scripts). Each close commits the keep-list of root state (end-session.sh:1564-1580: .sorry-db, .audit-db, .contagion-db, .signature-registry, .proof-metrics-db, .strategy-index.json, .emission-*.json, .retrospective.json, .heartbeat-signals.json, .session-continuity.json, .plg-confidence.json ...). Over the last 400 commits the re-committed bytes sum to ~815 MB uncompressed: .signature-registry 9.2 MB x 38 commits (350 MB), .sorry-db 3.4 MB x 40 (137 MB), .references-db 2.6 MB x 37 (98 MB), .session-continuity.json 1.8 MB x 32 (58 MB), .strategy-index.json 1.7 MB x 21 (37 MB) — the tooling-side driver of the 1.24 GiB pack. end-session.sh computes ELAPSED (line 1946-1947) but only last_end_time reaches .session-loop-state.json; no per-phase duration is logged anywhere, so the cost of each phase is unknown. Recommend: (1) L1 now: log per-phase elapsed seconds to the session recap/activity.log; (2) L2: emit stable, key-sorted JSON (and newline-per-record for the registries) so git deltas stay small, and skip the commit when a file is byte-identical; (3) L3 proposal: decide per file whether it is research state (track) or derivable (regenerate; e.g. .signature-registry and .references-db appear derivable from the Lean tree and papers) and shard append-only histories by session instead of rewriting monoliths.

**Impact:** Potentially the largest lever on repository growth and session-close wall time, but the magnitude of time saved is unmeasured (no timings exist) and the history saving depends on git delta compression (uncompressed figure given). Classified impact 4 for the growth lever; confidence medium pending the git dimension's pack analysis.

**Risk:** The keep-list and these files are load-bearing for the honest-count headline, briefing and dashboard; changing what is committed per session is a lifecycle redesign and must not alter counts. Stable-ordering changes to .sorry-db must go through _sorry_stats/_atomic_json writers only.

**Governance:** Per-phase timing is L1 (small script change). Key-sorted/stable JSON output is L2 (tooling). Deciding which registries are derivable vs research state and changing the commit cadence is a lifecycle/state-taxonomy redesign -> L3 propose-and-wait; nothing here deletes history.

**Prior art:** .state/README.md (research state vs reports vs local; 'Fresh checkouts must earn their own build stamp'); end-session.sh keep-list comments (s575 foreign-entry guard, s890 additions); scripts/_atomic_json.py; prop-2026-09-12-002 (approved; end-session NEW_PROOFS metric fix) shows end-session.sh is under active repair; repo numbers in the brief (.git 1.3 GB, size-pack 1.24 GiB).

**Evidence:** reports2.out churn table and bytes x commits sum (815,339,404); end-session.sh phase markers at lines 176, 875, 1162, 1382, 1655; keep-list lines 1564-1580 (19 root entries) and _session-lib.sh:48-141 git_add_tracked (16); end-session.sh:1946-1947 ELAPSED; .session-loop-state.json contents (last_end_time only); grep -oE 'scripts/...' end-session.sh | sort -u | wc -l -> 76; make targets invoked from end-session.sh (test, honesty, graph-audit, doc-stale, dashboard-freshness, deploy); JOURNAL/activity.log session_end stamps s945-s952 (~37 min per autonomous cycle, whole cycle).

**Verifier checks:** Ran a read-only blob analysis over HEAD~400..HEAD (782 commits): for all 83 touched root dotfiles, summed unique blob `%(objectsize)` vs `%(objectsize:disk)` via `git cat-file --batch-check` (raw 1,198,675,722 B vs 12,039,477 B packed; bytes x commits 1.33 GB); repeated over ALL history for the five named registries (.signature-registry 264 blobs: 1,094 MB raw -> 4.7 MB packed; .sorry-db 1,219: 2,694 MB -> 3.2 MB; .references-db 645: 880 MB -> 3.0 MB; .strategy-index.json 932: 853 MB -> 1.3 MB; .session-continuity.json 49: 49.5 MB -> 0.8 MB); `git count-objects -vH` (size-pack 1.24 GiB, 201,847 objects); read end-session.sh:1947,1961,1974 (ELAPSED) and the phase_a (560) / phase_d (1645) emit_pipeline calls; checked JOURNAL/events/953 for the `complete` event ('616s'); checked the keep-list name counts (16 root dotfiles in the whitelist lines; 12 db_files in _session-lib.sh).

**Prior art found by verifier:** FOOTPRINT-02 (evidence-bundle regime drives growth), FOOTPRINT-06 (stores rewritten when only a timestamp changed), FOOTPRINT-09 (.gitattributes); end-session.sh `complete`/phase_a/phase_d emits; .state/README.md research-vs-report taxonomy; prop-2026-09-12-002.
</details>

## 2. Give the autonomous loop its time (and quota) back

### PROCESS-01 — Autonomous loop spends ~70% of each cycle in lifecycle machinery; publish steps run twice per iteration

**Verdict:** corrected · **impact** 4 (orig 5) · **level** L3 (orig L2) · effort M · action change

**Verified:** s941-952: end-session ~9.5 min + silent publish ~8.8 min (2nd data sync, 2nd backup) + start ~5 min ≈ 68% of a cycle; work window 5-17 min, not 6-9. Drop duplicates, add timers (L2); deploy gating hits s615 (L3).

**Corrections:** (1) Work window: s941-950 was 287-1045 s = 4.8-17.4 min (21-43% of cycle), not 6-9 min (20-28%); only s941-944 fit the 6-9 min claim. Machinery share averages 68% over s942-950 (per-cycle 57-79%), so '~70%' holds only as a mean. (2) '34 iterations all +0' = 34 complete events over 33 sessions in the October logs (s938 twice, s911-919 close-outs included); only 25 are loop iterations. (3) '+0 proofs' is the sorry-DB done delta; the same Codex loop sessions landed ~3.9k lines of new Lean in 14 proof commits on 10-12 (02:25-08:41), so the loop was not idle. (4) Per-phase events already exist for phase_a/phase_d/complete but carry no durations; only the total is timed. (5) DIRECTIVES.md:272 s615 says the loop ALWAYS commits+pushes+deploys after every iteration (partly superseded at :413 by the integrator model): gating the deploy on content change touches a directive's letter.

**Assessment:** (b) dropping the duplicate backup-offsite --light and the duplicate data sync, and (c) emitting per-phase durations, are sound L2 tooling changes with no honesty impact (same rclone destination; Phase E's data sync + ordering guard remain). (a) gating deploy-dashboard.sh on change recovers most of the 8.8 min but conflicts with s615's 'always deploys' wording and needs the owner to amend or reinterpret the directive (keep a max-age fallback). (d) a warm-end fast path for Phase B is plausible but Phase B rewrites public counts/docs, so skip only on an unchanged proof-tree hash. Report the yield honestly as sorry-closure delta, not 'no output'.

<details><summary>Investigator detail</summary>

**Description:** For sessions 941-952 (2026-10-12) each 31-44 min loop cycle contained: end-session.sh 560-587 s (72 scripts; Phase E alone 309-324 s, which already runs push-dashboard.sh and backup-offsite.sh --light), then a silent 518-555 s loop_publish block in session-loop.sh (git push + full deploy-dashboard.sh: bundle-*.js, npm run build, Worker upload, push-dashboard ordering check + sync, then backup-offsite.sh --light AGAIN), then start-session.sh + briefing ingest ~310 s median. The agent's work window was 6-9 min (20-28%) and all 34 iterations recorded '+0 proofs'. Nothing inside the publish block emits progress events, so the 9 minutes are invisible on the feed. Recommended changes: (a) gate deploy-dashboard.sh in loop_publish on a content change (dashboard/src, served data or journals changed since the last deploy; the ordering guard already reads /api/history), otherwise skip with a pipeline_step event; (b) drop the duplicate backup-offsite.sh --light and push-dashboard.sh from one of the two places (Phase E already does both); (c) add per-phase timers (A-E, publish, start) emitted as pipeline_step events so the budget is measurable; (d) consider a warm-end fast path that skips report regeneration when the proof tree hash is unchanged (SKIP_REDUNDANT currently only skips Phase A read-only checks).

**Impact:** Recovers roughly 10-14 min per loop iteration (~30-40% of cycle wall-clock) for proof work, reduces Cloudflare uploads and rclone traffic by ~half per iteration, and makes the loop's overhead visible so the +0-proof pattern can be diagnosed.

**Risk:** Skipping deploys when nothing changed must not hide a stale dashboard: keep a max-age fallback (e.g. deploy at least every N iterations) and keep the s920 ordering guard. Removing one of the duplicate backups is safe (same rclone destination).

**Governance:** Lifecycle/deploy plumbing change covered by the s837 blanket L2 authorization for infrastructure; no Lean statement, public count or taxonomy changes. Becomes L3 only if the loop is redesigned (e.g. removing the per-iteration deploy entirely from the s615 'always commit+push+deploy' directive).

**Prior art:** DIRECTIVES s615 (always commit + push + deploy after an iteration, cited at session-loop.sh:35-37); prop-2026-08-02-003 (approved L2, loop-lock fd around loop_publish); s920 header-freshness design §2.7 (dashboard-autosync debounce/min-interval, a change-gated model already in the repo); META/comprehensive-audit-2026-06-10 finding 'session-loop.sh discards exit codes of end-session.sh'. No proposal or directive gates deploy on change.

**Evidence:** activity-2026-10 log: 'pipeline_step | complete | session 943 complete: +0 proofs, 651 done, 568s' at 02:48:36; next event 02:57:41 (loop_iter_6), session_start 944 at 02:57:44 -> 548 s with no events. session_end 943 02:43:25 -> complete 02:48:36 = 311 s Phase E. ingested 02:32:36 -> end-session start (02:48:36-568 s = 02:39:08) = 6.5 min work in a 30.9-min cycle. session-loop.sh:229 git push, :276 deploy-dashboard.sh, :286 backup-offsite.sh --light; end-session.sh Phase E (1666+): line +24 push-dashboard.sh, +268 backup-offsite.sh --light (timeout 180); deploy-dashboard.sh:64 and :117 call push-dashboard.sh and npm run build; end-session.sh:68/1946 only START_TIME/END_TIME. grep over 2026-10 logs: 34 x '+0 proofs'.

**Verifier checks:** Recomputed every s939-952 cycle from JOURNAL/activity.log with the prior attempt's cycles2.py (the s941-952 events live in the LIVE log, not the 2026-10 archive): end-session ELAPSED 560-587 s, Phase E (session_end->complete) 309-324 s, silent gap complete->next session_start 518-555 s, start->'briefing ingested' median 319 s (outlier 1246 s for s941). Listed non-telemetry events inside the 943->944 and 947->948 gaps (only calibration loop_iter, regime, session_start). Quoted session-loop.sh:229 `git push origin HEAD`, :276 `bash scripts/deploy-dashboard.sh`, :286 `bash scripts/backup-offsite.sh --light`; end-session.sh:1689 `SKIP_BUILD=1 SKIP_BRIDGE=1 push-dashboard.sh`, :1933 `timeout 180 backup-offsite.sh --light` (outside the COMMIT_OK gate); deploy-dashboard.sh:64/:475 ordering checks via push-dashboard.sh, :117 `npm run build`, :181 wrangler dev smoke, :905 second full data sync. START_TIME:68/END_TIME:1946; emit_pipeline phase_a:560, phase_d:1645, complete:1961. SKIP_REDUNDANT (165-172) used only in Phase A (183-349). Counted complete events in Oct logs (14 archive + 20 live = 34, 33 distinct sessions, all +0; 25 loop_iter events). Listed Lean-touching commits on 2026-10-12 (14 proof commits, ~3.9k lines). Read DIRECTIVES.md:272 (s615) and :413 (superseded in part). Grepped .proposals.json for deploy gating (none).

**Prior art found by verifier:** DIRECTIVES.md:272 s615 (always push+deploy; :413 superseded in part for concurrent work); prop-2026-08-02-003 approved L2 (loop-lock fd around loop_publish); prop-2026-08-30-004 approved L2 (deploy notice when make end rewrites dashboard source); no proposal or directive gates the per-iteration deploy on change.
</details>

### FOCUS-03 — Lifecycle time per iteration tripled in six weeks (end-session 3.3 min -> ~9.5 min) while median agent work fell to 12.6 min; put a wall-clock budget on the close-out and defer non-gating detectors

**Status:** single-source (not adversarially verified) · **impact** 4 · **level** L2 · effort M · action change · confidence high

**Description:** The completion events carry end-session ELAPSED: 198-217 s for the Aug 31 iterations (s896-s901), 276-889 s for Sep 25-Oct 6, 453-955 s (median ~570 s) for Oct 9-12. In the Oct 12 block (s940-s952, 13 iterations in 498 min) agent work was 195 min (39%), end-session 116 min (23%), start-to-briefing-ingested 90 min (18%) and complete-to-next-start publish gaps 98 min (20%); the s941-s950 core had work at 30%. SKIP_REDUNDANT fires only on WARM_END (end-session.sh:61-171) and loop_cycle_is_meaningful skips only fully empty cycles (session-loop.sh:589-600), so a normal iteration always pays the whole 72-script close-out. Recommend: (a) a per-phase timer and a hard budget (e.g. 240 s) for end-session with the non-gating detector family (rigor suite, glossary coverage, doc freshness, directive audit - 46 of 51 directives report 'unaudited' every run) moved to a batched integrator pass that runs once per day or per N iterations; (b) emit the per-phase timings as pipeline_step events so the trend is visible (today only total ELAPSED is recorded); (c) alert when ELAPSED exceeds 2x its 30-day median. Keep the truth-critical gates (sorry-db consistency, pure-kernel guards, FALSE-DONE) in every close-out.

**Impact:** Each minute cut from the close-out is a minute returned to proof work in every iteration: a 240 s budget would recover roughly 5-6 min per iteration (about 25-30% more agent time at the current 12.6-min median) and cut the per-iteration META/report churn that FOOTPRINT-02 and RECORDS-01 measure.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** `grep -hoE 'session [0-9]+ complete: .*[0-9]+s' ...` -> s896 198s, s901 217s; s928 558s, s935 955s, s941-s950 560-585s. focus/session_times.json block sums (Oct 12: work 195/498 min; Oct 9 s929-935: work 131/300 min, end-session 72). scripts/end-session.sh:61-63,165-171 (WARM_END/SKIP_REDUNDANT), :634 glossary_coverage_gap stuck emission (13 in October), :1961 complete event; scripts/session-loop.sh:580-600 empty-cycle gate. PROCESS-01 measured the same cycles at 6-9 min work windows and 72 scripts in end-session; .directive-audit.json: 46 of 51 unaudited (PROCESS key metric).

**Risk:** Deferring detectors must not let a defect reach publication: keep them on the deploy gate (publisher pass, FOCUS-04) and keep the close-out's truth-critical tier intact. A budget that kills a phase mid-write must fail closed (the loop already has 'Fail closed when the close-out commit is refused').

**Governance:** Lifecycle tooling change under the s837 blanket L2; becomes L3 if the loop is redesigned (detector cadence written into AUTONOMY.md or a cron job).

**Prior art:** PROCESS-01 (70% lifecycle, duplicate publish steps), TOOLING-11 (19 state files re-committed per cycle, no phase timings), LEANBUILD-06 (no per-module build timings), META/comprehensive-audit-2026-06-10 (end-session exit codes), prop-2026-08-24-002 (emit flush ceiling, approved s905), session-loop.sh F1.2 empty-cycle gating.
</details>

### CRITIC-05 — Measured close-out split: Phase A's 57-script detector wave is 220 s of a 569 s median close, re-run on an unchanged tree for 16 consecutive +0-proof sessions (extends TOOLING-11 / PROCESS-01)

**Status:** single-source (not adversarially verified) · **impact** 3 · **level** L1 · effort S · action change · confidence high

**Description:** TOOLING-11 states that no per-phase durations are logged and PROCESS-01 measured only Phase E; the activity log nevertheless carries enough anchors to split every close-out: `pipeline_step | complete | session N complete: +P proofs, D done, Ts` gives the total, `session_end` marks the end of Phase D, `phase_a | end` and `phase_d | end` bracket B-D, and `honesty | counts` lands at the end of the scan. Over the 16 close-outs s938-s952 (2026-10-12) the median total was 569 s: Phase A (scan + integrity + honesty detectors) 220 s = 38%, Phases B-D (docs, cleanup, commit, push) 35 s, Phase E (sync, deploy, recap, off-site backup) 312 s = 55%. Phase A is remarkably constant (217-234 s in 13 of 16 runs; 61 s in the two SKIP_REDUNDANT-style short closes) and consists of 57 distinct scripts plus four make targets between end-session.sh:176 and :875 (detect-*, axiom-*, trust-factor, signature-registry, strategy-index, scan-references, calibrate-difficulty, export-module-import-graph, ...). Every one of the 16 closes reported '+0 proofs', i.e. the detector wave recomputed the same 25 root `.*-report.json` stores (the modified dotfiles in git status) from an unchanged proof tree. The log has no events between +0 s and +216 s, so individual script costs cannot be attributed without timers. Recommended: (1) L1 — wrap each Phase A invocation in a timer that appends `script, seconds` to the session recap and emits one `pipeline_step | phase_a_timing` event, so the next audit can name the dominant detectors; (2) L2 — a tree-hash fast path: when `git diff --quiet HEAD -- PhysProof` holds and .sorry-db's stats block is byte-identical to the previous close, skip the detector wave and reuse the previous reports (recording 'reused from sNNN' in each store's `generated` field rather than rewriting it, which also removes the timestamp-only churn FOOTPRINT-06/RECORDS-10 describe). SKIP_REDUNDANT today gates only five blocks (lines 183, 234, 257, 270, 288).

**Impact:** Names where the second-largest block of the autonomous loop's lifecycle time goes (220 s per iteration, ~1.2 h/day at 34 iterations) and gives a concrete, honesty-neutral skip condition; combined with PROCESS-01's Phase E fixes it roughly halves the ~9.5-minute close. Timers make the remaining cost attributable instead of inferred.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** scratch phase_split.py over JOURNAL/activity-archive/activity-2026-10.log + JOURNAL/activity.log; raw anchors e.g. '[12:45:17] pipeline_step | honesty | counts: 560g / 21s / 70a / 3v', '[12:45:21] pipeline_step | phase_a | end: scan complete — 9 open, 651 done honest (+0), 665 raw, 8 ready', '[12:46:08] pipeline_step | phase_d | end: pushed 1fb0d2a82 to Forgejo', '[12:46:08] session_end | 938 | ...', '[12:48:26] pipeline_step | complete | session 938 complete: +0 proofs, 651 done, 405s'; table: s941 560 s = A 217 / B-D 34 / E 309; s942 574 = 218/38/318; s949 585 = 224/37/324; s952 587 = 234/14/339; median A 220, B-D 35, E 312, total 569 over 16; `sed -n '176,875p' scripts/end-session.sh | grep -o -E 'scripts/[^ ]+\.(py|sh)' | sort -u | wc -l` -> 57 (+ 4 make targets); `grep -n SKIP_REDUNDANT scripts/end-session.sh` -> gates at 183, 234, 257, 270, 288; end-session.sh phase markers at 176/875/1162/1382/1655 (TOOLING-11); `git status` shows 25 modified `.*-report.json` stores after the latest close.

**Risk:** A fast path that skips detectors on a false 'unchanged' signal would publish stale honesty counts — the gate must hash the proof tree, .sorry-db and the detector scripts themselves, and the reused stores must say so. Timers are risk-free.

**Governance:** Per-script timers and recap lines are L1 (regenerate reports / small tooling). The skip-when-unchanged path alters the close-out lifecycle (L2 under s837, proposal) and must not change any honest count or taxonomy; store `generated` fields that say 'reused from sNNN' keep the record truthful.

**Prior art:** Extends TOOLING-11 (no phase timings; recommends per-phase timers) and PROCESS-01 (Phase E 309-324 s; suggests a warm-end fast path) with the first measured A/B-D/E split and the content of Phase A; FOOTPRINT-06 and RECORDS-10 cover the timestamp-only rewrite churn of the same stores.
</details>

### CRITIC-01 — Every briefing compose fires a fresh $1.9 `claude -p --effort high` narrative call: $456 billed over 418 calls, 100% cache miss by construction, drawing on the same quota the interactive seats need

**Status:** spot-checked: compose-briefing.py:1088-1100 + llm-narrative-synthesis.py:725-750 (claude -p, --effort, --max-budget-usd, --dangerously-skip-permissions; default model claude-fable-5) confirmed; $ figures not re-derived · **impact** 5 · **level** L2 · effort M · action change · confidence high

**Description:** compose-briefing.py:1088-1100 runs scripts/llm-narrative-synthesis.py on every briefing compose (every `make session` and every `make loop` iteration). The script calls `claude -p --model claude-fable-5 --fallback-model opus --effort high --max-budget-usd 10.00 --dangerously-skip-permissions` with up to 400,000 B of digest on stdin (defaults at :60-90). Its cache key is SHA1 of a digest that includes the commit log since the newest journal, the sorry-db snapshot, the 40-session cross-session digest, the ranking, the execution plan and the previous narrative (build_digest :515-590), so any close-out — which always writes a journal (s941-952 all have one) and at least one commit (three 'Record the stores regenerated by ... deploy' commits on 2026-10-12 alone) — invalidates it. The code comment at :111-114 asserts the cache is 'self-throttling'; the data says otherwise: legion's footer reports 418 attempts / $456.27 lifetime, the Mac shows 9 composes -> 9 distinct cache files -> $19.24, and the two briefing copies tracked under META both say 'llm-narrative: fresh' (zero 'cached'). The loop composed 12 briefings on 2026-10-12 (1:34-1:59 each) for iterations that all recorded +0 proofs, i.e. roughly $22 of API-equivalent spend per idle loop day, $84 in Oct 1-13. Because `claude -p` runs on the OAuth subscription, this is the same 5h/7d allowance the interactive sessions use — the public /api/state showed d7 at 99% at 14:39Z today, and the first attempt at this very task was cut off by the usage limit. Secondary drift: compose-briefing.py:1094 still documents a '$3.00 spend cap' while the script defaults to $10.00 (BRIEFING-SYSTEM.md:386 knows), and run_helper's 360 s timeout (compose-briefing.py:1099) is shorter than the script's own 480 s TIMEOUT_SECS, so a slow call can be killed by the composer after `claude` has already billed. Recommended: (a) key the cache on substantive inputs only (journal bodies, heartbeats, sorry-db stats, ranking), excluding SHAs and auto-generated close-out commits, so an iteration that changed nothing substantive is a true cache hit — this keeps the s576 'fresh every session when content changed' intent; (b) in `make loop`, when the previous iteration reported +0 proofs and no new human journal, serve the previous narrative with an explicit 'unchanged since sNNN (k idle iterations)' banner instead of re-synthesising; (c) make effort/digest size tier-dependent (medium effort, --journals 5 for loop iterations; high for human-driven sessions); (d) emit cost_usd and served model as a pipeline_step event so spend is visible on the feed and in the activity log; (e) align the documented cap and the two timeouts. Do not change the model default (DIRECTIVES s711) and keep the footer's fresh/cached provenance honest.

**Impact:** Removes most of the lifecycle's own LLM consumption: at the measured $1.86/call and 12-34 loop iterations per day, idle loop days stop burning $22-60 of API-equivalent quota on narratives nobody reads before the next identical iteration, freeing the 5h/7d allowance for actual proof work and for interactive seats (the gauge sat at 99% today). Also shortens every compose by the 60-110 s LLM wait and makes spend auditable on the feed.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** briefing.txt:190 (== public GET /api/briefing): `<!-- llm-narrative: fresh key=54ef4ad6 model=claude-fable-5 effort=high input=144997B sess=953 stats=success_rate=396/418 cost=$1.8561 total_cost=$456.27 -->`; `git grep -h -o -E 'llm-narrative: (fresh|cached)' -- META` -> 2 fresh, 0 cached; `git grep -h -o 'total_cost=\$[0-9.]+' -- META` -> $451.36, $452.92; .llm-narrative.stats.json -> {total_attempts: 9, total_successes: 9, total_cost_usd: 19.2402, last_cost_usd: 2.0046, last_effort: high}; `ls .llm-narrative-cache` -> 9 files Sep 3-Oct 4; scripts/llm-narrative-synthesis.py:60-90 (MAX_INPUT_BYTES 400000, TIMEOUT_SECS 480, MAX_BUDGET_USD '10.00', EFFORT 'high'), :111-114 (self-throttling claim), :515-590 build_digest, :738-751 argv incl. --dangerously-skip-permissions; scripts/compose-briefing.py:1088-1100 (run_helper timeout=360, docstring '$3.00 spend cap'); `grep -c 'compose complete'` -> Aug 140, Sep 15, Oct archive 30 + live 15; compose start/complete pairs s942-953 1:34-1:59; `git log --since=2026-10-12 --until=2026-10-13 --format=%s | sort | uniq -c` -> 3x 'Record the stores regenerated by the <sha> deploy'; JOURNAL/session-94[1-9].md..952 all exist; public /api/state usageLimits {h5: 2%, d7: 99%, updated_at 2026-10-13T14:39:13Z}; usage-stats.sh:157 polls api.anthropic.com/api/oauth/usage.

**Risk:** A too-coarse cache key could serve a stale narrative after a real change (honesty risk: the briefing must not misdescribe the state). Mitigation: keep journal bodies, heartbeat text and sorry-db stats in the key; label every cached serve with its source session; keep the existing 'stale-fallback' banner path. Changing the model default would collide with DIRECTIVES s711 — not proposed.

**Governance:** Tooling change under the s837 blanket L2 for infrastructure, but it touches the briefing contract (DIRECTIVES s576 'fresh every session incl. make loop' as quoted in the script) and BRIEFING-SYSTEM.md, so file it as a proposal naming the s576 intent and the measured miss rate; no Lean statement, count or taxonomy is affected. Model choice stays as directed (s711).

**Prior art:** PROCESS-01 (loop spends ~70% of each cycle in lifecycle machinery) and DOCS-01 (briefing size) cover time and bytes, not LLM spend; TOOLING-02/11 do not mention narrative cost. docs/BRIEFING-SYSTEM.md:111,386 records the cap escalation $3 -> $5 -> $10 and the s576 removal of the nested-skip.
</details>

### FOCUS-04 — Publication and its verification now gate proof writing ('Further proof writing remains paused until the existing publication queue catches up'); give publication its own cadence and role instead of running it inside every proof iteration

**Status:** single-source (not adversarially verified) · **impact** 4 · **level** L3 · effort L · action change · confidence high

**Description:** The active RP road (road-2026-10-13-001) assigns Stage A to Codex 'only after the integrator confirms the session 952 and 953 publication checks', citing the 2026-10-12 direction audit's pause on proof writing until the publication queue clears. The coupling is visible across the window: 10 of 53 sessions s900-953 were publication/dashboard/glossary sessions with no Lean, 15.6% of first-parent commits are dashboard-only, Codex proof journals s923-s936 each received 1-3 appended 'Publication followup' sections, 133 META directories (6,299 files) appeared since Oct 8 with 11 named glossary/publication/ledger, and the three newest open continuity decisions (s951, s952, s953) are all publication decisions. Recommend separating the two queues: proof iterations end at 'verified on a branch, submitted to the integrator' (docs/COORDINATION.md already defines the integrator role); a publisher pass runs on its own cadence (once per day or every N iterations, or on a content change) and owns deploy, live readback, glossary review and the evidence receipts; the per-iteration publication is reduced to the s615 minimum (commit + push). Proof writing then never waits on a readback.

**Impact:** Removes the one hard dependency that currently stops proof work (the RP road cannot start until two publication checks pass), returns the per-iteration publish gap (~7.5 min of a ~38-min cycle) and the readback/glossary sessions to proof time, and shrinks META evidence growth to one receipt set per publisher pass instead of one per iteration.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** .roads.json road-2026-10-13-001.authority: 'Stage A (U0, A1-A4) is assigned to Codex, not before its limit resets on 2026-10-18 04:07 UTC, and only after the integrator confirms the session 952 and 953 publication checks (the 2026-10-12 direction audit paused further proof writing until the publication queue catches up)'. META/claude-project/m1-route-options-2026-10-12.md:77 and META/claude-project/codex-prompt-2026-10-17.md:119-121 quote the pause. focus/journal_digest.txt: s915, 916, 922-928, 951 publication/dashboard; publication-followup headings per journal s923-936 = 2,3,1,2,1,1,1,1,1,1,2,1,2,2. `git log --first-parent --since=2026-10-08 --diff-filter=A --name-only -- META | cut -d/ -f2 | sort -u | wc -l` = 133; files 6,299. Continuity: s951-codex-glossary-publication-decision, s952-codex-wilson-sign-publication-decision, s953-codex-wilson-spatial-publication-decision all open. Oct 12 block: complete-to-next-start gaps 98 of 498 min.

**Risk:** The dashboard may lag the tree between publisher passes; the s920 freshness design already labels shipped-at commit, so show staleness rather than hide it. Touches two standing directives (s615 always commit+push+deploy; s920 header freshness), so it needs the owner's yes, not a tooling edit.

**Governance:** Loop/briefing/lifecycle redesign and a change to publishing cadence are L3 in AUTONOMY.md; the owner's s615 and s920 directives are the governing text. The integrator role itself exists (docs/COORDINATION.md), so the organisational change is small; the directive change is the gated part.

**Prior art:** PROCESS-01 recommendation (a)-(b) (gate deploy on content change, drop duplicate backup/push); DASHBOARD-06/08/11 (incremental journal push, store rewrites, publication-verification evidence volume); docs/COORDINATION.md integrator role; s920 header-freshness DESIGN.md 2.7 (debounce/min-interval model); prop-2026-08-02-003 loop lock around loop_publish; DIRECTIVES s615, s920.
</details>

### FOCUS-05 — The per-session emission quota (15 manual + 3 thinking + 1 SVG) is sized for multi-hour sessions and grades 12-minute loop iterations LOW/POOR; scale it to agent work time or to the day

**Status:** single-source (not adversarially verified) · **impact** 3 · **level** L2 · effort S · action change · confidence high

**Description:** scripts/emission-compliance.py:166-168 fixes MIN_ACTIVITY_EVENTS=15, MIN_THINKING_EVENTS=3, MIN_SVG_EVENTS=1 per session regardless of length. Of 48 compliance records since s904, 25 are FAIR/LOW/POOR; for the loop iterations s929-s953 (median agent work 12.6-15 min) 17 of 24 score below GOOD, median manual_activity is 6, and s953 scored 0. The same instrument flags over-emission (meta-review 2026-09-26: 'manual=30.7/15', drafted as prop-2026-09-26-001 'moderate drift'), so the quota generates governance noise in both directions and a 'journal_quality'/'glossary_coverage_gap' stuck stream (3 and 13 events in October). Options for the owner: (a) express the quota per hour of agent work (15/h gives ~3 per 12-min iteration) or as a per-day aggregate in loop mode; (b) keep the SVG and heartbeat obligations per day rather than per iteration (244 SVGs were added in 60 days; 1,145 tracked, 10.5 MB); (c) stop drafting drift proposals from the quota alone. This keeps the public feed the owner asked for ('frequent meaningful updates', s910) while removing an unmeetable per-iteration target.

**Impact:** Removes a per-iteration obligation that competes with proof work inside a 12-minute window and the noise it feeds into meta-review and stuck streams; makes the compliance grade comparable across session lengths so it can actually detect silence.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** scripts/emission-compliance.py:166-170; .emission-compliance.json sessions 929-953 (grades: LOW 929,931,933,935,942,944; POOR 953; FAIR 930,932,937-941,943,949-952); focus/session_times.json median work 12.6 min (Oct 12) / 15.1 (Oct 9); .proposals.json prop-2026-09-26-001 rationale 'WARN: per-session avg ... manual=30.7/15'; activity-2026-10.log stuck reasons: glossary_coverage_gap 13, journal_quality 3; `git log --first-parent --since=2026-08-13 --diff-filter=A --name-only -- 'JOURNAL/*.svg' | sort -u | wc -l` = 244; `git ls-files 'JOURNAL/*.svg' | wc -l` = 1,145.

**Risk:** Fewer feed events per iteration is a visible change on the public dashboard the owner follows; present as an option and keep the aggregate per-day volume. If the quota text lives in a directive (s916 instruction, per DOCS-07), changing the text is L3 even though re-scaling the grader is L2.

**Governance:** Re-scaling the grader is tooling (s837 blanket L2). Rewriting the emission instruction itself in DIRECTIVES/AUTONOMY would be L3; this finding asks for the grader change and offers the instruction change as an owner option.

**Prior art:** DOCS-07 (five conflicting emission quotas live at once), PROCESS-06 (telemetry noise in the activity log), scripts/emission-compliance.py header (cognitive_ratio target), prop-2026-09-26-001 (auto-drafted drift proposal), JOURNAL/session-910.md (owner request for frequent feed updates).
</details>

### PROCESS-08 — Proposal queue attrition: 31% of proposals expire unanswered, mostly L2 items that no longer need a proposal

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L3 (orig L3) · effort M · action change

**Verified:** Confirmed: 47/151 proposals (31%) auto-expired (39 L2), median latency 7 d, p90 36 d > 30-day expiry; close-out emits only an expiry count and the briefing never warns. Encode s837 in proposal-queue.py (L2); expiry semantics are L3.

**Corrections:** Recommendation (d) partly exists: end-session.sh:848-850 already emits a single `insight | proposals_expired | expired N proposal(s)` line at close-out; what is missing is per-item identification (ids/titles). Everything else reproduces exactly.

**Assessment:** (a) redirecting s837-covered L2 infra items to journal decisions and (d) per-item expiry lines are L2 tooling; (c) surfacing items expiring within 7 days in the briefing capsule is L2 (compose-briefing.py). (b) changing expiry from 'implicit rejection' to 'stale: re-verify' alters AUTONOMY.md's contract and is L3 (propose and wait). Keep count/taxonomy/Lean-statement items gated regardless.

<details><summary>Investigator detail</summary>

**Description:** Of 151 proposals, 47 expired (39 L2, 4 L3, 4 L1) against 82 approved; median decision latency is 7 days but p90 is 36 days (beyond the 30-day expiry), and 67 proposals were filed in August 2026 alone. prop-2026-09-19-001 had to re-approve '11 L2 proposals that auto-expired at the s904 close-out'. Since s837 blanket-authorizes infrastructure/tooling L2 work, most of that volume should be journal decisions, not queue entries. Recommended: (a) encode s837 in proposal-queue.py `new`: refuse/redirect L2 infra items to a journal decision line unless --force; (b) change expiry for L2 from 'implicit rejection' to 'stale: re-verify against HEAD before executing' so work is not silently lost; (c) surface items expiring within 7 days at the top of the briefing governance capsule; (d) have `proposal-queue.py expire` (run in end-session) emit one summary line per expiry so attrition is visible on the feed.

**Impact:** Cuts owner review load (fewer L2 items in the queue), stops approved-in-spirit tooling work from evaporating at the 30-day mark, and makes the remaining L3 decisions easier to see and answer within their window.

**Risk:** Changing expiry semantics touches AUTONOMY.md's contract (L3). Redirecting L2 items must not become a way to skip proposals for items that do change counts/taxonomy (keep those gated).

**Governance:** (a) and (d) are L2 tooling; (b) and any AUTONOMY.md lifecycle wording change are L3 (propose and wait). The capsule change (c) is L2 (compose-briefing.py).

**Prior art:** AUTONOMY.md 'The proposal queue' section and revision log; DIRECTIVES s837; prop-2026-04-24-001 (governance capsule in compose-briefing.py); prop-2026-09-19-001 (batch re-approval of expired L2s); 48 pending continuity decisions listed by scripts/extract-carryforward.py (a parallel decision registry).

**Evidence:** proposals_stats.py: status approved 82 / expired 47 / withdrawn 15 / rejected 3 / open 4; status x level expired/L2 39, expired/L3 4, expired/L1 4; latency n=147 med 7 d p90 36 d max 55 d; created by month 2026-08: 67. proposal-queue.py:37 EXPIRY_DAYS=30; AUTONOMY.md:80,154-157 'Silence for 30 days = rejection'; DIRECTIVES.md:113 s837 blanket L2 authorization; prop-2026-09-19-001 [approved/L2]. end-session.sh runs `proposal-queue.py expire` at every close-out.

**Verifier checks:** Re-ran the investigator's proposals_stats.py (read-only) on .proposals.json: 151 proposals; approved 82 / expired 47 / withdrawn 15 / open 4 / rejected 3; expired by level L2 39, L3 4, L1 4; latency n=147 median 7 d, p90 36 d, max 55 d; 67 created in 2026-08. All 47 expired carry the note 'auto-expired after 30 days of silence (= rejection per AUTONOMY.md)'. proposal-queue.py:37 EXPIRY_DAYS=30, :199-214 cmd_expire prints only 'expired N proposal(s)'. AUTONOMY.md:80,154 'Silence for 30 days = rejection'. DIRECTIVES.md:113 s837 blanket L2. end-session.sh:846 runs `proposal-queue.py expire` and :848-850 emits one `insight proposals_expired` event when N>=1. compose-briefing.py has no expiry surfacing (only TimeoutExpired). prop-2026-09-19-001 approved L2 'Execute the 11 L2 proposals that auto-expired at the s904 close-out'.

**Prior art found by verifier:** AUTONOMY.md proposal-queue section; DIRECTIVES.md:113 s837; prop-2026-04-24-001 approved L2 (governance capsule); prop-2026-09-19-001 approved L2 (batch re-approval of expired L2s); end-session.sh audit 2026-06-18 wiring of cmd_expire.
</details>

### FOCUS-06 — Proof-direction decisions sit open without an owner-facing digest: prop-2026-09-20-001 auto-expires on 2026-10-20, 63 of 69 continuity decisions are open with no owner field, and the approved toolchain bump is 72 days unexecuted

**Status:** single-source (not adversarially verified) · **impact** 3 · **level** L2 · effort S · action add · confidence high

**Description:** The decisions that shape what the loop can prove are scattered across three stores with no single owner-facing view. .proposals.json has four open L2 items; prop-2026-09-20-001 (build-queue #1 'Layer 1 closure' is priced at 500-1500 lines for a construction that already exists) was filed 2026-09-20 and will expire unanswered on 2026-10-20 under the 30-day rule, joining the 47 already expired. JOURNAL/continuity has 69 'decision' records of which 63 are open, none carries an owner or due date, and the s920 question on how to present the seven statement findings has waited since 2026-10-06. prop-2026-08-02-006 (toolchain v4.30.0-rc1 -> v4.32.2) was approved on 2026-08-02 'to execute in s785' and lean-toolchain is unchanged. Recommend a close-out step that renders one 'decisions gating proof work' digest (at most 5-6 items, each with the question, the default if silent, and the date it blocks something) from .proposals.json and JOURNAL/continuity, and replaces auto-expiry with escalation for items tagged proof-gating. The M1 route-options document shows the format works: the owner answered 'reflect' within hours of a single prepared page (2026-10-13T01:20Z).

**Impact:** Clears the pricing question that keeps build-queue #1 misleading, stops a proof-relevant proposal from expiring by default, and gives the owner a bounded weekly decision load instead of 63 open records; the toolchain decision alone unblocks LEANBUILD-08/QA-4 and LEANCONTENT-04.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** .proposals.json: prop-2026-09-20-001 created_at 2026-09-20T14:55:36Z, expires_at 2026-10-20T14:55:36Z, status open; prop-2026-08-02-006 approved, resolution_note 'execute in s785'; `cat lean-toolchain` = leanprover/lean4:v4.30.0-rc1; status counts approved 82 / expired 47 / open 4. JOURNAL/continuity: kind=decision 69 (open 63, answered 5, resolved 1), fields carry no owner/due key; s920-statement-finding-walls-open-count open since 2026-10-06. .session-briefing.md (s916 copy):211,274 already asks 'Decide prop-2026-09-20-001 (Mischa)'. META/claude-project/m1-route-options-2026-10-12.md -> prop-2026-10-13-001 approved 2026-10-13T01:20:48Z.

**Risk:** A digest that nags will be ignored like the proposal queue was; keep it to proof-gating items with explicit defaults, and never auto-resolve an L3 item on silence (the decisions stay the owner's).

**Governance:** Adding a close-out rendering step is tooling (s837 blanket L2). Changing the expiry rule for proposals touches the governance contract (AUTONOMY.md / proposal queue), which is L3 - offered as the owner's option.

**Prior art:** PROCESS-08 (31% of proposals expire unanswered, median latency 7 d, p90 36 d); scripts/extract-carryforward.py (journal carry-forward ranking, read-only); META/claude-project route-options threads; LEANBUILD-08, QA-4 (toolchain bump never executed); AUTONOMY.md proposal contract (EXPIRY_DAYS=30).
</details>

## 3. Fix instruments that misreport (honesty surface)

### FOCUS-01 — The loop's throughput instrument counts sorry closures only; 99% of 60-day proof output (5,874 new theorem declarations, 14 axioms retired) is invisible to it, producing 34 straight '+0 proofs' iterations

**Status:** spot-checked: end-session.sh:545 NEW_PROOFS = sorry-db headline delta (confirmed) · **impact** 5 · **level** L2 · effort M · action change · confidence high

**Description:** end-session.sh:545 computes NEW_PROOFS as the sorry-db headline Done delta (proof_delta_compute BEFORE/AFTER), and session-vitals.py:54-73 counts 'proved' feed events since session_start; both feed the public complete event, the vitals (session_proofs, tokens_per_proof, proof_velocity_h) and the header. In this project's current mode of work closures are rare (4 sessions of 116) while construction is the output: theorem+lemma declarations went 5,217 -> 11,091 and 350 new files landed. Recommend adding a git-derived declaration ledger to the completion path: at session start and end, count theorem/lemma (and def/instance/structure) declarations plus axiom declarations under PhysProof/ at the two commits (a `git grep -c` pair takes about a second; scripts/build-decl-index.py and _lean_decl_re.py already parse declarations), record axioms retired/added by name, and publish 'session N complete: +K declarations, A axioms retired, +P sorry closures' alongside the honest sorry counts. Feed the same numbers into the briefing's recap and the Progress view (data/progress-evidence.json, which today is hand-reviewed and was updated 5 times in 60 days). Do not replace the sorry counts; add the second axis beside them.

**Impact:** The loop, the briefing narrative and the owner all read the wrong gauge: 'primary: null' and '+0 proofs' for weeks of real construction, emission grades LOW, and a research map (ROADMAP/Progress) that cannot show M2's 14 modules landing. A declaration ledger makes per-iteration productivity measurable, lets time caps (FOCUS-03) be judged against output, and gives the honest-count culture a second honest axis.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** Completion lines: `grep -hoE 'session [0-9]+ complete: \+[0-9]+ proofs' JOURNAL/activity-archive/activity-2026-{09,10}.log JOURNAL/activity.log` -> s911..s952 all '+0' (34 events) while 'done' went 649 -> 651. Declarations: `git grep -hE '^[[:space:]]*(theorem|lemma)[[:space:]]' 6ee15d996 -- PhysProof/ | wc -l` = 5,217 vs f965fdf84 = 11,091; Oct 8-12 alone +1,728 (lean_fp_patch.txt by directory: Physics/QFT 512, Foundations/Complexity 396, Physics/Quantum 248, Geometry/FiberBundle 235). 'proved' feed events in all of October: 17. JOURNAL/session-906.md: 'the session's largest single result, a 767-line theorem the library did not have, did not move that number either'; session-901.md: 'Declarations 11520 -> 11522' (a hand count). scripts/end-session.sh:545-554; scripts/session-vitals.py:54-73,294-315.

**Risk:** A raw declaration count is gameable by trivial lemmas; mitigate by reporting pure-kernel/guarded declarations (the root guards already exist), axiom retirements and sorry closures side by side, and by never letting the new number replace Open/Done/Permanent in the header. Public-number definition change: file as a proposal per DIRECTIVES s837 before publishing.

**Governance:** Infrastructure/tooling under the s837 blanket L2, but it adds a published count, which s837 keeps behind a file-and-wait; no Lean statement, taxonomy or permanent-sorry change.

**Prior art:** prop-2026-09-12-002 (NEW_PROOFS metric fix, approved 2026-09-11); prop-2026-09-12-003 (six sibling metric mismatches, re-approved 2026-10-12); s915 Progress view and data/progress-evidence.json ('progress that the done-count cannot see'); heartbeat 678 'The count can stay still'; prop-2026-10-07-001 (header stats corrections); scripts/build-decl-index.py, scripts/_lean_decl_re.py.
</details>

### LEANBUILD-04 — Four scripts count sorry warnings with a pattern Lean 4.30 never emits (0 matches vs 59 real)

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: four scripts grep "uses 'sorry'" while Lean 4.30 emits declaration uses `sorry` (59 vs 0 in both logs), so every build event reports '0 sorry'; reuse brute-prove.py's _SORRY_WARN regex in all four (L2 tooling fix).

**Corrections:** None. Note 59 warnings exceed the 40 sorry tokens (one warning per declaration incl. auxiliaries/dependents), so the field must be labelled 'sorry warnings', not 'open sorrys'.

**Assessment:** Correct and minimal: reuse _SORRY_WARN in all four scripts and add a fixture self-test. Pure reporting fix on an honesty surface (dashboard live feed, session-start event, lean-oracle verdict); .sorry-db remains the public source of truth. L2 under the s837 blanket (count-definition bug fix); L1 would also be defensible.

<details><summary>Investigator detail</summary>

**Description:** Replace grep -c "uses 'sorry'" with a pattern accepting backticks (e.g. grep -cE "declaration uses [\`']sorry[\`']") in scripts/lake-build.sh:137, scripts/start-session.sh:1118, scripts/lean-oracle.sh:33 and the string test in scripts/extract-session-errors.py:122, reusing the regex already in scripts/brute-prove.py:218 (_SORRY_WARN). Add a one-line self-test against a fixture log line.

**Impact:** Restores a true sorry count in the dashboard live-feed build events, the session-start 'build clean (N lines, 0 sorry)' event and lean-oracle's 'COMPILES (… 0 sorry's)' verdict. It is an honesty-surface defect, not the public count (sorry-scan/.sorry-db is the source of truth).

**Risk:** Low; purely a reporting fix. Note the 59 warnings cover permanent-by-design sorrys too (40 tokens, 8 open + 32 permanent) — label the field 'sorry warnings', not 'open sorrys'.

**Governance:** AUTONOMY lists 'minor emission/count-definition bug fixes' at L2; the s837 blanket for tooling applies. Not a Lean statement or honest-count taxonomy change.

**Prior art:** scripts/brute-prove.py:207-218 (fixed locally, s9xx); lake-build.sh:131-138 comment chain about the earlier `|| echo 0` double-zero bug (s711) fixed the counting shape but not the pattern.

**Evidence:** META/wilson-glossary-integration-2026-10-12/private-full-build.log: grep -c 'uses `sorry`' -> 59; grep -c "uses 'sorry'" -> 0. JOURNAL/activity.log: all 15 recent full-build events read '… 5291 warn · 0 sorry'. scripts/brute-prove.py:207-208 states the defect ('Neither guard ever matched') and fixes only itself.

**Verifier checks:** Quoted the four patterns: scripts/lake-build.sh:137 `grep -c "uses 'sorry'"`, start-session.sh:1118 same, lean-oracle.sh:33 same, extract-session-errors.py:122 `'declaration uses \'sorry\''`. Real Lean 4.30 line from .last-build-output:11989: `warning: PhysProof/Foundations/Metatheory/Soundness.lean:574:8: declaration uses `sorry``. Counts: .last-build-output 59 backtick / 0 straight-quote; META/wilson-glossary-integration-2026-10-12/private-full-build.log 59 / 0. brute-prove.py:207-218 documents the s901 bug and defines _SORRY_WARN. JOURNAL/activity.log full-build events all read '... 5291 warn · 0 sorry'.

**Prior art found by verifier:** scripts/brute-prove.py:207-218 (fixed locally, documents 'Neither guard ever matched'); lake-build.sh:131-136 comment chain fixed the s711 double-zero shape only.
</details>

### FOCUS-02 — 'Ready: 8' is published while the project's own kernel-checked verdicts leave 0-1 attackable targets; register the four unregistered statement findings and decide their public presentation

**Status:** single-source (not adversarially verified) · **impact** 4 · **level** L3 · effort S · action change · confidence high

**Description:** All 8 open sorrys count as 'ready' because _sorry_stats.py:76 defines ready as status in {open, ready}. Session 920 re-verified the seven long-standing walls with kernel probes and two skeptics each and found all seven to be statement findings (two choice-dependent and jointly unsatisfiable, five provable only degenerately). docs/statement-repairs.json registers only three of them (horizontal-lift pair, Wightman) and next-target.py:38,274-296 already drops registered targets from the ranked list; the other four (self_verification_chain, haagKastler_is_lcqft_on_minkowski_unconditional, latticeGapSurvivesContinuumLimit_unconditional, uv_stability) stay in the queue and are filtered only by the likely-bug tag heuristic in _sorry_classify.py:206. The eighth, uniform_area_law_unconditional, is a genuine open problem that decision s937-area-law-port-route says not to attack tactically. Two steps: (1) L2: add the four walls to docs/statement-repairs.json as repair projects (no Lean change; the ranker and briefing then stop offering them, and the attempt-log stops accumulating 'verification:' bail entries); (2) L3, owner: answer continuity decision s920-statement-finding-walls-open-count - keep 'Open: 8' with a 'statement findings' qualifier, or publish a separate bucket - and decide whether each restatement proceeds (each is a gated Lean statement change). Nothing here closes a sorry or weakens a statement; it stops the scheduler from pointing at doors the kernel has shown to be painted on.

**Impact:** Removes the recurring per-iteration triage cost of declining the same seven targets (the s900/s901 journals record the 12th consecutive naming), stops attempt-log inflation, and makes the public 'Ready' number mean what a reader assumes. Also frees the briefing's proof section to carry the roads scheduler's actual next unit.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** scripts/_sorry_stats.py:76 `'ready': len([s for s in sorrys if s.get('status') in ('open','ready')])`; .sorry-db stats ready=8, blocked=0. JOURNAL/session-920.md:22-23 'all seven open, non-permanent sorrys are statement findings, not open mathematics as typed'; :94 'The attackable pool went from 2 to 0'; :204-206 'Seven sessions of wall rotation had produced no artefact'. docs/statement-repairs.json: 2 projects, 3 affected targets. scripts/next-target.py:38 `from _statement_repairs import active_repairs, repair_for`, :287-288 skip when repair_for != None. Attempt history since 2026-08-13: 87 entries, 6 successes; horizontalLift_exists_unconditional 30 entries (27 in s901). JOURNAL/session-937.md, -938.md: briefing ranked uniform_area_law_unconditional '#1 ... with no fallbacks'. Continuity decision s920-statement-finding-walls-open-count: status open since 2026-10-06.

**Risk:** Routing the four out of the queue must not read as discharging them: keep them Open in the honest count, keep every type signature, and cite the s920 VERDICTS in each repair entry. The restatements themselves remain gated proposals; registering a repair project is bookkeeping.

**Governance:** Step (1), adding repair-project entries, is L2 tooling/bookkeeping. Step (2) changes how a public honest count is presented and may lead to Lean statement changes, which AUTONOMY.md and DIRECTIVES s837 reserve for the owner (L3, propose and wait).

**Prior art:** docs/STATEMENT-REPAIRS.md and docs/statement-repairs.json (s920); META/s920-wall-reverify/VERDICTS.md; DIRECTIVES s840 (horizontalLift pair deliberately left honest); prop-2026-09-01-001 (classifier gap filed in s901); s888 D2 roads-as-scheduler; scripts/_sorry_classify.py:200-225 (STATEMENT: reasons do not exempt without a tag).
</details>

### CRITIC-04 — 236 LLM-written module papers generated 2026-05-29 are still served publicly as 'Open Problem' pages although every one of their Lean sources has changed since; no page carries a generation stamp and the modesty linter skips the directory

**Status:** spot-checked: Papers/modules/PhysProof_Mathlib_HilbertTensorProduct.html shows "Open Problem (FockSpace.lean:2113, FermionNParticleSpace.instCompleteSpace)" while .sorry-db marks it done; detect-modesty-drift.py:94 skips Papers/modules/ (confirmed) · **impact** 3 · **level** L2 · effort M · action change · confidence high

**Description:** scripts/generate-papers.py produced .papers-db (235 entries, 232 generated 2026-05-28/29 and 3 in April, model opus, 2,063,883 tokens, estimated $154.79) and scripts/export-papers-html.py rendered them to Papers/modules/*.html (236 tracked files, 5.9 MB). The dashboard's node modal fetches them live (`/api/paper?path=<lean file>` at client-app.js:12502 and :19846; routes.js:1257-1266 serves KV `paper:` keys; DASHBOARD-10 re-PUTs all 235 keys per deploy), so they are one click from every node on the public graph. The cache hash deliberately includes the source hash and each sorry's status (compute_input_hash :182-190), which means a regeneration would be honest — but nothing runs it: `make regenerate`/`make papers` (Makefile:905-907, 1258-1259) and the supersession Phase 4 (Makefile:292-294) are outside the session/loop/end paths, and the last run was May. Measured staleness: 235/235 entries have a Lean source committed after their generated_at; 721 of the tree's .lean files changed since 2026-05-29. A concrete falsity: Papers/modules/PhysProof_Mathlib_HilbertTensorProduct.html renders 'Open Problem (FockSpace.lean:2113, FermionNParticleSpace.instCompleteSpace)' while .sorry-db marks `FermionNParticleSpace.instCompleteSpace` done (the Boson twin was renamed to BosonNParticleSpaceAlg.instCompleteSpace, also done). The exported pages carry no generated-at date or source commit, and scripts/detect-modesty-drift.py:94 explicitly skips Papers/modules/ as 'generated from .papers-db', so the project's own honesty tooling never sees these claims. Recommended: (1) stamp each exported page and the modal with 'generated <date> from <commit>; the source has changed N times since' (export-papers-html.py reads .papers-db generated_at; the dashboard can compare with leanFileIndex) — L1; (2) add a freshness surface to scripts/papers-coverage-audit.py: count papers whose source changed after generation and flag any Open Problem block whose named theorem is `done` in .sorry-db (the two cases above would have been caught) — L2; (3) owner decision on regeneration: re-running at the recorded rate costs on the order of the original $155 (less with a cheaper tier or incremental runs of the most-changed modules), versus serving the existing honest fallback ('no generated paper') for entries older than the source. Papers/awareness and Papers/in-verse-elephant are untouched by this (they are hand-written and L3).

**Impact:** Stops the public dashboard from asserting four-and-a-half-month-old proof status under a 'PhD-level paper' presentation — a direct honesty-culture exposure (at least one theorem now proved is still shown as an open problem) — and gives readers and the honesty linters a dated provenance for every generated page. Also removes the silent assumption that 5.9 MB of tracked generated HTML is current.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** python over .papers-db: 235 entries, generated_at by month {'2026-04': 3, '2026-05': 232}, stats {total_tokens: 2063883, estimated_cost_usd: 154.79}, model 'opus'; per-entry `git log -1 --format=%cI -- <file>` > generated_at for 235/235 (e.g. CompactSimple.lean paper 2026-05-28 vs last commit 2026-10-06); `git log --since=2026-05-29 --name-only --pretty=format: -- PhysProof | grep '\.lean$' | sort -u | wc -l` -> 721; `git ls-files Papers/modules | wc -l` -> 236 (5,923,630 B); dashboard/src/api/routes.js:1257-1266; dashboard/src/html/client-app.js:12502, :12562 ('Honest fallback for nodes with no generated paper'), :19846; scripts/generate-papers.py:182-190 compute_input_hash, :385-390 cache check, :67-87 prompt rules ('NEVER claim a sorry'd theorem is proved ... render as Open Problem'); scripts/export-papers-html.py: no 'generated'/'date'/'commit' output (grep); scripts/detect-modesty-drift.py:94 `"Papers/modules/",  # generated from .papers-db`; Papers/modules/PhysProof_Mathlib_HilbertTensorProduct.html block text 'Open Problem (FockSpace.lean:2113, FermionNParticleSpace.instCompleteSpace)' vs .sorry-db entries `FermionNParticleSpace.instCompleteSpace -> done`, `BosonNParticleSpaceAlg.instCompleteSpace -> done`; Makefile:292-294, 905-907, 1258-1259; `git grep -n -E 'generate-papers|make (papers|regenerate)' -- scripts/end-session.sh scripts/start-session.sh scripts/session-loop.sh scripts/deploy-dashboard.sh scripts/push-dashboard.sh` -> none.

**Risk:** Regeneration spends real quota/money and produces new LLM prose that must pass the same modesty checks; stamping alone is cheap but leaves stale text visible (acceptable only with a clear banner). Retiring stale entries from the modal changes a public feature — do it via the existing honest fallback, not by deleting Papers/modules (the files are records of what was published; deletion would be an L4 mass removal).

**Governance:** Generated artifacts and tooling: L2 under s837; the two hand-written L3 papers (awareness, in-verse-elephant) are not involved. Regeneration cost is a spend decision for the owner (L4 if it means paying beyond the subscription). Any change must keep the 'never claim a sorry'd theorem is proved' rule and add, not remove, provenance.

**Prior art:** DASHBOARD-07 (bundle mtime churn), DASHBOARD-09 (committed generated outputs), DASHBOARD-10 (235 paper KV re-PUTs) treat the papers as a size/deploy problem; DOCS-04 covers the papers-index skill drift; LEANCONTENT findings cover Lean content only. No indexed finding checks the papers' truthfulness against the current tree. scripts/papers-coverage-audit.py exists but audits coverage/rendering, not freshness.
</details>

### LEANCONTENT-06 — Fix the axiom-dependency matrix's 'dead_axioms: 60' — an instrument artifact; the kernel census shows 13 zero-consumer axioms

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: the matrix's 'dead_axioms: 60' is a name-matching artifact (in-namespace `X.placeholder` consumers never match; 61/62 placeholders are consumed per the kernel census, which shows 14 dead) — switch usage to census carriers as an L2 count-definition fix.

**Corrections:** The kernel-census zero-consumer count is 14, not 13 (the investigator's own 14-item list was miscounted); otherwise the mechanism and the 60-vs-kernel-truth gap reproduce (60 vs 14 = ~4.3x overstatement).

**Assessment:** Correct fix: derive usage from census carriers (kernel truth) or match the `<Parent>.placeholder` form; it changes a published count definition (dead/reserved split, reachable_coverage_pct), so disclose before/after in the report methodology — L2 proposal as the finding says.

<details><summary>Investigator detail</summary>

**Description:** .axiom-dependency-matrix.json publishes dead_axioms 60 / axioms_with_any_usage 73 of 133. scripts/axiom-dependency-matrix.py:748-840 counts an axiom as used only if a file references its fully-qualified name or the `PhysProof.`-stripped name, and disables bare-name matching for the 62 axioms that share the short name `placeholder`. The actual consumer shape is the in-namespace reference, e.g. `KillingFormNegativeDefinite.placeholder G` at CompactSimple.lean:346 inside `namespace CompactSimpleLieGroup`, which matches neither variant, so essentially all 62 placeholders read as dead. The kernel closure census (.axiom-closure-census.json carriers) shows 61 of 62 placeholders have at least one consumer and only 13 axioms in total have none. The matrix should take usage from the census carriers (kernel truth) or match the `<Parent>.placeholder` form.

**Impact:** Corrects a published honesty metric that currently overstates dead debt by ~4.6× (60 vs 13) and feeds the dashboard/briefing 'reserved vs dead' split; prevents a future sweep from deleting 'dead' placeholders that are in fact consumed.

**Risk:** Changing the usage definition shifts the published reachable_coverage_pct (54.9%) — a count-definition change that needs disclosure in the report's methodology field.

**Governance:** Tooling fix under the s837 blanket level-2 infra authorization, but it changes a public count definition, which the same directive keeps gated → file as a level-2 proposal with before/after numbers.

**Prior art:** prop-2026-08-04-005 (approved: axiom-stratification harvested phantom axioms from prose), prop-2026-09-12-003 (approved: six metric-mismatch defects), session 269/270 'Agent H' fix documented in the script's docstring.

**Evidence:** axiom_matrix_summary.txt (stats: total_axioms 133, axioms_with_any_usage 73, dead_axioms 60, reserved_axioms 73); scripts/axiom-dependency-matrix.py:800-812 (unique_shorts restriction; comment '65 axioms share the short name placeholder'); CompactSimple.lean:280 `namespace CompactSimpleLieGroup`, :328 axiom, :346 consumer; placeholder_axioms.txt (per-placeholder kernel consumers: 61/62 ≥1); axiom_consumers.txt (13 kernel-zero axioms).

**Verifier checks:** .axiom-dependency-matrix.json (generated 2026-10-13T02:25Z) stats: total_axioms 133, axioms_with_any_usage 73, dead_axioms 60, reserved_axioms 73, reachable_coverage_pct 54.9. scripts/axiom-dependency-matrix.py:748-840 quoted: usage = fully-qualified or `PhysProof.`-stripped name match, bare short-name match only for unique shorts ('65 axioms share the short name placeholder'). CompactSimple.lean:280 `namespace CompactSimpleLieGroup`, :328 `axiom KillingFormNegativeDefinite.placeholder`, :346 consumer `KillingFormNegativeDefinite.placeholder G` — matches neither variant. Kernel census carriers (02:23Z), with the 23 private axioms resolved through their `_private.<Module>.0.<name>` keys (all resolved): 61/62 placeholders have >=1 consumer; 14 axioms have none.

**Prior art found by verifier:** Script docstring documents the session 269/270 'Agent H' heuristic; prop-2026-08-04-005 and prop-2026-09-12-003 approved (metric-mismatch fixes).
</details>

### LEANCONTENT-07 — Tag or connect the 13 zero-consumer axioms (9 of them the Lean4Lean metatheory cluster) instead of letting them sit as silent debt

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action change

**Verified:** 14 (not 13) of 133 axioms sit in no declaration's kernel closure, nine of them the Lean4Lean metatheory cluster; tag them 'registered, unconsumed' in AXIOM-LEDGER/census (L1) and treat any removal as an L2 public-count proposal.

**Corrections:** 14 (10.5%) zero-consumer axioms, not 13 (9.8%); the finding's own enumeration lists all 14. Removing the nine-axiom Lean4Lean cluster would move the public axiom count 133 -> 124, not 125.

**Assessment:** The honest option (tag 'registered, unconsumed' in AXIOM-LEDGER.md and the census) is L1 and risk-free; any removal changes a public count and must be an L2 proposal presented alongside the tagging option — consistent with the project's honesty culture. Papers/docs prose citing the Soundness axioms would need updating on removal.

<details><summary>Investigator detail</summary>

**Description:** 13 of 133 axioms are in no declaration's kernel closure: Foundations/Metatheory/Soundness.lean IsDefEq.closedN':204, IsDefEq.weakN:229, IsDefEq.isType:246, IsDefEq.uniq:280, typeCheck_sound:334 and Lean4LeanAdapter.lean uniq/closedN'/weakN/isType_through_adapter:281/298/314/330 (a nine-axiom model of Lean4Lean's metatheorems of which only `IsDefEq` itself, 8 consumers, is used); Pregeometry/CausalSet.lean order_plus_number_eq_geometry:314 and bekenstein_constrains_causet_size:350; Measure/Cylindrical.lean minlos_extension_axiom:426; QuantumDarwinism/SpectrumBroadcast.lean strong_qd_implies_approx_sbs:513; WickRotation.lean WickTwoPointCompatible.placeholder:198. Six of them (the Soundness five minus IsDefEq.uniq, plus the two CausalSet axioms) are referenced by no code at all. These are honest statement-only registrations, so the recommendation is NOT deletion: either (a) give each a consumer that makes its purpose observable (the `*_through_adapter` theorems were meant to be that and are themselves unconsumed), or (b) mark them 'registered, unconsumed' in docs/AXIOM-LEDGER.md and the census so the debt ledger distinguishes load-bearing axioms from parked statements. Collapsing the Soundness/Lean4LeanAdapter cluster to the one consumed axiom is the only removal worth a decision.

**Impact:** Makes the 133-axiom ledger legible by separating ~10% parked statements from load-bearing debt; removing the 8 unconsumed Lean4Lean axioms would lower the axiom count 133→125 (a public count) and shrink Soundness.lean's surface, but only if the owner no longer wants the metatheory model stated.

**Risk:** Any removal changes the published axiom count and could read as 'hiding debt'; the honest alternative (tagging) has no risk. The Soundness axioms are cited in docs/papers prose (raw mentions 1-3 files each), so deletion must update those.

**Governance:** Tagging/ledger notes are level 1 (small doc on an existing topic). Removing axioms changes a public count → level-2 proposal at minimum; present the tagging option alongside it, per the honesty culture.

**Prior art:** 2026-06-11 source audit established the opaque-Prop placeholder idiom (CausalSet.lean/SpectrumBroadcast.lean docstrings); s906 marked the refuted-axiom retirement programme complete; docs/AXIOM-LEDGER.md §4 is the ledger; prop-2026-09-01-002 (withdrawn) retired an orphaned axiom.

**Evidence:** axiom_consumers.txt (kernel consumers from .axiom-closure-census carriers; code refs from the stripped token index): k=0 for the 13 named; code_other=0 and own=0 for the six. Soundness.lean:170-200 and :325-345 docstrings ('We axiomatize rather than reproduce ... 3000+ line proof'; 'hypothesis ... is currently vacuous'). CausalSet.lean:300-356 ('opaque placeholder ... when Mathlib lands that infrastructure, unfold and prove').

**Verifier checks:** Re-derived the axiom inventory with an independent comment/string stripper: 175 raw `axiom` lines -> 133 declarations in 50 files, 23 private, 62 named `.placeholder`. Census-derived zero-consumer set (private names resolved) = 14: Metatheory/Soundness IsDefEq.closedN', IsDefEq.weakN, IsDefEq.isType, IsDefEq.uniq, typeCheck_sound; Lean4LeanAdapter uniq/closedN'/weakN/isType_through_adapter; Pregeometry order_plus_number_eq_geometry, bekenstein_constrains_causet_size; minlos_extension_axiom; QuantumDarwinism.strong_qd_implies_approx_sbs; WickTwoPointCompatible.placeholder. IsDefEq.uniq is referenced only in docstrings/comments (Soundness.lean:276-277, Lean4LeanAdapter.lean:263-289). docs/AXIOM-LEDGER.md exists (483 lines).

**Prior art found by verifier:** 2026-06-11 opaque-Prop placeholder idiom (CausalSet/SpectrumBroadcast docstrings); s906 refuted-axiom programme complete; docs/AXIOM-LEDGER.md; prop-2026-09-01-002 (withdrawn).
</details>

### PROCESS-11 — auto-emit-build.sh emits a public PASS build event from commands that merely mention 'lake build'

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed: a spurious 'PASS · full' build event from an audit grep is live on the public feed (event 8572b455, s953, f965fdf84) and its local archive record was deleted; the Mac hook was tightened today, the tracked .codex copy was not (L1).

**Corrections:** The recommended tightening is ALREADY applied to this Mac's gitignored hook (08:34 today: session-id gate, command-position anchor, text-tool exclusions); it is not applied to the tracked .codex/hooks/auto-emit-build.sh nor, verifiably, to legion. The spurious event remains on the public feed attributed to session 953 at f965fdf84, and its local archive record was deleted in the tree clean, so the public feed now carries an event with no local durable record. The real full build at f965fdf84 did pass (exit 0, 05:01 UTC), so the event is accidentally consistent but not a genuine build report.

**Assessment:** Keep the local fix, port it to the tracked copy (or make the tracked copy the single source), and record the incident honestly: the feed is append-only, so emit a correction/annotation referencing event 8572b455 rather than deleting it. Dropping the hook entirely in favour of the lake-build.sh wrapper's lakebuild events is also acceptable. L1 bug fix; the public correction is a minor emission (L1/L2 boundary).

<details><summary>Investigator detail</summary>

**Description:** The gitignored PostToolUse hook matches the substring 'lake build' anywhere in the Bash command text and 'Build completed successfully' anywhere in the tool output, then emits `build | <module> | PASS ...` to the activity log and dashboard. During this read-only audit it fired at 22:03:10 for a command that was not a build (the output quoted CLAUDE.md's 'Build completed successfully' line). Tighten the trigger to a command-position match (`(^|[;&|]\s*)(lake|LAKE_NO_EMIT=\S+\s+lake)\s+build\b` after stripping quotes) and require lake's own summary lines in the tail of stdout, or drop the hook entirely since the mandated scripts/lake-build.sh wrapper already emits lakebuild events. Also note this hook exists only as the s903 local reconstruction on this Mac (ignored by .gitignore:61), so its behaviour differs per machine.

**Impact:** Prevents false 'build PASS' events on the public feed (an honesty surface) and removes an unnecessary emitter given the wrapper already reports builds.

**Risk:** If removed, bare `lake build` runs (discouraged by AUTONOMY invariant #3) stop auto-reporting; the wrapper path is the sanctioned one anyway.

**Governance:** Fixing a false-positive emitter is a minor emission bug fix; because it touches what the public feed shows, record it in the journal (L1/L2 boundary per AUTONOMY 'minor emission ... bug fixes').

**Prior art:** docs/DASHBOARD-GUIDE § Live Feed ('Build events auto-emit via PostToolUse hook on lake build'); META/comprehensive-audit-2026-06-10 finding on the undocumented .claude/ tracked/untracked split; memory note mac-satellite-session-gotchas.md (s903 reconstruction, LAKE_NO_EMIT convention).

**Evidence:** JOURNAL/activity.log '[22:03:10] build | full | PASS · full · 0 error(s) · 0 warning(s) (bare lake build via PostToolUse hook)' while the only build running was `bash scripts/lake-build.sh` with LAKE_NO_EMIT=1 (ps); auto-emit-build.sh:36-40 `*"lake build"*` substring match, :59 grep 'Build completed successfully|Build succeeded' over stdout+stderr; CLAUDE.md:22 contains 'Build completed successfully'; .gitignore:61 `.claude/` (hook untracked); settings.json PostToolUse wrapper `[ -f "$h" ]` (s903).

**Verifier checks:** Public GET /api/events?type=build&limit=10 (--max-redirs 0): event {type build, target full, message 'PASS · full · 0 error(s) · 0 warning(s) (bare lake build via PostToolUse hook)', timestamp 2026-10-13T04:03:10Z (= 22:03:10 MDT), session_id 953, git_hash f965fdf84, event_id 8572b455-e9e1-45f0-8936-18adceaf9b93}. The working tree was cleaned at ~08:36 by another actor: JOURNAL/activity.log restored to the HEAD blob (the 22:03:10 line is gone) and the untracked JOURNAL/events/953/8572b455-... archive record deleted (ls finds no such file; 24 tracked files remain). .claude/hooks/auto-emit-build.sh is gitignored (.gitignore:61) and was modified at 08:34 today: :30-37 comment on this exact incident, `[ -n "${PHYSPROOF_SESSION_ID:-}" ] || exit 0`, :51 command-position regex, :52 grep/sed/awk/cat/tail/head exclusions, :71 still matches 'Build completed successfully|Build succeeded' in output. Tracked .codex/hooks/auto-emit-build.sh:36-45 still uses the loose `*"lake build"*` substring match. CLAUDE.md:22 contains 'Build completed successfully.' settings.json PostToolUse wrapper `[ -f "$h" ]` confirmed.

**Prior art found by verifier:** docs/DASHBOARD-GUIDE § Live Feed (build events via PostToolUse hook); META/comprehensive-audit-2026-06-10 (.claude/ tracked/untracked split); memory mac-satellite-session-gotchas.md (s903 reconstruction, LAKE_NO_EMIT); the 08:34 local edit of the hook citing 's953 audit'.
</details>

### FOCUS-07 — Journal-reading instruments only understand the Claude template; 29 of the last 32 journals are Codex-authored with no 'Sorry status changes' section and 6 of the last 12 have no recognized next-step heading

**Status:** single-source (not adversarially verified) · **impact** 2 · **level** L1 · effort S · action change · confidence high

**Description:** Since s922 the research output is written mostly by the Codex seat (29 of 53 journals s900-953; 51 of 60 merged branches are codex/*). Its journal template uses headings such as 'Carry-forward', 'The next question', 'What this leaves open' and 'Evidence and limits', while scripts/extract-carryforward.py SECTION_HEADERS and journal_utils.NEXT_STEP_HEADINGS recognise 'What should happen next' and a fixed list; none of the 29 has a 'Sorry status changes' section, which the closure extraction and sorry-status readers rely on. Result: the generated CLAUDE.md block says the newest journal 'has no next-step section', the 'closures extracted from historical journals' list ends at s905, and the briefing's carry-forward misses the Wilson sequence's own 'next question' lines. Recommend (L1) adding the Codex headings to both header lists and (L2) giving the Codex journal template the two machine-read sections (next steps; sorry/axiom status, which may legitimately read 'none closed; N declarations added'), so both seats feed the same instruments.

**Impact:** Restores the briefing's carry-forward and the state block for the seat producing most of the proofs; small change, but it is the channel the s916 briefing itself called 'the exact channel the koan file says nothing disciplines'.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** focus/journal_digest.txt: 'SORRY-CHANGES: (no section)' for s922-936, 939-953; next-step heading recognised (grep of the SECTION_HEADERS list) s940-953 = 940,941,943-948 yes; 942,949,950,951,952,953 no. scripts/extract-carryforward.py:22-33 SECTION_HEADERS; CLAUDE.md 'Next Priority': 'JOURNAL/session-953.md ... has no next-step section (recognised titles: NEXT_STEP_HEADINGS in scripts/journal_utils.py)'. CLAUDE.md closure list newest entry s905 (48 sessions old). `git log main --since=2026-08-13 --merges --format=%s | grep -c codex` = 51 of 60 named merges.

**Risk:** None to records (journals are not edited; only the readers and the forward template change). Avoid forcing the Claude 12-section template on Codex; two sections suffice.

**Governance:** Extending two header lists in scripts is a single-purpose script fix (L1). Changing the Codex journal template in docs/COORDINATION.md or AGENTS.md routing is a small doc change on an existing topic (L1-L2).

**Prior art:** PROCESS-09 (stale closure block in CLAUDE.md), scripts/extract-carryforward.py s308 header expansion comment ('journal header conventions drifted sessions 300-306'), scripts/journal_utils.py NEXT_STEP_HEADINGS, docs/COORDINATION.md seat contract.
</details>

### PROCESS-09 — Replace the stale 'closures extracted from historical journals' block in CLAUDE.md with an exact-commit anchor

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: the auto block lists closures from s905-s394 (48+ sessions old) with no HEAD sha or receipt path; check-doc-freshness.py reads its sessions/count lines. Replace the list with recent deltas + HEAD anchor, keep count lines (L2).

**Corrections:** None material; the token saving is small (~2.3 KB block). The AUTO-STATE markers and the sessions-completed/count lines are read by check-doc-freshness.py and must survive any reformat.

**Assessment:** Replacing the stale closure list with recent proof deltas plus an exact HEAD sha and receipt path is a context-quality gain and is L2 under s837 (generator change, no always-load list or public count change). Keep the honest-count lines and the admission that journal-derived data is not present theorem status.

<details><summary>Investigator detail</summary>

**Description:** The AUTO-GENERATED 'Current Project State' block (regenerated by end-session Phase B, start-session and doc-freshness-guard) is loaded into every session. Its 'Closures extracted from historical journals' list has a newest entry from session 905 (48 sessions ago) and oldest from s394; the build line is self-described as not a verification receipt; the sorry counts duplicate .sorry-db; 'Next Priority' reports that the newest journal has no next-step section. It carries no HEAD sha and no path to a receipt. Recommended: keep the honest-count line and the open-decision line; replace the closure list with the last 3 sessions' proof deltas (from the complete events or journals) plus `HEAD <sha>` and the receipt path per docs/REPRODUCIBILITY.md; keep the admission that journal-derived data is not present theorem status.

**Impact:** Small token saving (~300 tokens/session) but a real context-quality gain: the agent gets a verifiable anchor instead of a months-old list it is told to distrust.

**Risk:** doc-freshness-guard compares generated counts; changing the block format must keep the AUTO-STATE markers and the count lines it checks (scripts/check-doc-freshness.py).

**Governance:** Changes a lifecycle generator (update-claude-context.sh) and the content of an always-loaded doc without changing the always-load list or any public count: L2 tooling under s837.

**Prior art:** prop-2026-06-20-003 (expired L1) 'Stop labeling the full done count as genuine proofs in CLAUDE.md AUTO-STATE'; s920 approval of the small mandatory doc core and .state/ classification (DIRECTIVES.md); docs/REPRODUCIBILITY.md exact-commit receipts; update-claude-context.sh:135 comment (2026-10-12) on NEXT_STEP_HEADINGS.

**Evidence:** CLAUDE.md:17-18 AUTO-GENERATED marker + 'Last updated: 2026-10-12T18:39:33-06:00'; block lists bisectLimit_is_eigenvalue (s905) ... clebschGordanDecomp_unconditional (s394); update-claude-context.sh:96-128 RECENTLY_PROVEN from journal sorry-status sections, :129 SESSION_COUNT, :137 next_priority.py; callers end-session.sh:912, start-session.sh:357, doc-freshness-guard.sh:72. CLAUDE.md 3,369 bytes of which ~2.3 KB is the block.

**Verifier checks:** CLAUDE.md:17-18 AUTO-GENERATED marker and 'Last updated: 2026-10-12T18:39:33-06:00'; file is 3369 bytes; the block (visible in the project context) lists closures from sessions 905, 904, 649, 450, 396, 394 (newest 48 sessions old at s953) and 'Next Priority' = newest journal has no next-step section. update-claude-context.sh:96-128 RECENTLY_PROVEN parsed from journals' '## Sorry status changes' sections (12 names), :129 SESSION_COUNT, :137 next_priority.py. Callers: end-session.sh:912, start-session.sh:357, doc-freshness-guard.sh:72. check-doc-freshness.py:283 compares 'sessions completed (CLAUDE.md auto-gen vs .session-number)' and count lines. prop-2026-06-20-003 exists (expired L1).

**Prior art found by verifier:** prop-2026-06-20-003 (expired L1, CLAUDE.md AUTO-STATE labeling); docs/REPRODUCIBILITY.md exact-commit receipts; update-claude-context.sh:135 NEXT_STEP_HEADINGS comment (2026-10-12); s920 small mandatory doc core.
</details>

### TOOLING-02 — Tracked derived reports that only `make integrity`/standalone targets regenerate are never committed, so the tracked copies are months stale and the tree is always dirty

**Verdict:** corrected · **impact** 2 (orig 4) · **level** L2 (orig L2) · effort M · action change

**Verified:** Corrected: six tracked reports are stale because their detectors run in no lifecycle step, not because the close-out skips them (git_add_tracked stages every modified tracked file); decide wire-into-lifecycle vs untrack to .state/audits (L2), excluding briefing-read .lei-audit.json.

**Corrections:** (1) The mechanism is wrong: git_add_tracked step 1 stages EVERY modified tracked file (`git diff --name-only` loop); end-session.sh:1553-1580 is the whitelist for pre-staged foreign entries, not the commit set; regenerated reports are committed at the next close (e.g. .lei-audit.json last committed in the s904 close-out d5c2cb567 on 2026-09-11, .modesty-audit-report.json in s917/s918). (2) Six reports are stale because their producers (lei-audit.py, check-insider-density.py, papers-coverage-audit.py — whose --summary briefing helper does not write the JSON — detect-modesty-drift.py, detect-unrealized-clause.py, detect-warrant-empty.py) are in neither INTEGRITY_CHECKS nor any lifecycle script, so they only refresh when run by hand; the other four named (.name-existence, .degenerate-witness, .allsets via INTEGRITY_CHECKS; .plg-confidence via end-session) were committed 2026-10-11 and are not stale. (3) The '25 modified reports / permanently dirty tree' was a transient satellite state: at 08:36:29 today the ten files and .git/index were restored with HEAD unchanged, and now only .modesty-audit-report.json (+90/-150, new `generated` stamp and shifted Papers line numbers) and .measurement-hygiene-report.json (+1/-1 timestamp) differ. (4) .lei-audit.json is not producer-only: compose-briefing.py:676-691 reads it and labels it with its audit date/session (so it is not presented as current) and journal-quality.py:492 reads it. (5) Of the eight 'plumbing-only, no live producer' entries, .audit-the-audits.json is written by audit-the-audits.py:470 and .hoisted-constant/.prose-restriction have (unreferenced) producers that TOOLING-04 itself names; only .play-retro.json's producer is archived.

**Assessment:** The direction (tracked derived reports whose producers sit outside the lifecycle go stale) is real and the s920 .state/audits + LOCAL untracking mechanism is the right L2 lever, but the first decision should be whether the six out-of-lifecycle detectors belong in the lifecycle (then the tracked copies refresh automatically) or should be untracked. Do not move .lei-audit.json without repointing its briefing and journal-quality readers; the 'plumbing-only' starting set must be recomputed because at least three of the eight have producers. Impact lowered to 2: no stale evidence is presented as current and the dirty-tree symptom was local.

<details><summary>Investigator detail</summary>

**Description:** scripts/repo_state.py classifies 76 root files as derived REPORTS, but the session-close commit keep-list (end-session.sh:1564-1580, 19 root entries; _session-lib.sh git_add_tracked 16 entries) only commits a fixed subset. Reports whose producers live outside start/end-session (lei-audit.py, check-insider-density.py, papers-coverage-audit.py, detect-modesty-drift.py, detect-unrealized-clause.py, detect-warrant-empty.py, lint-name-existence.py, detect-degenerate-witness.py, detect-allsets-quantification.py, plg-confidence-metric.py) are rewritten whenever `make integrity` (49 checks; 15 of them rewrite 16 tracked root files) or their target runs, then left uncommitted: today's working tree shows them modified at 21:46-21:51 while their last commits are 2026-08-20..2026-10-05. The tracked .lei-audit.json (5.58 MB) is from 2026-09-11. Options, in order of preference: (a) move producer-only / out-of-lifecycle reports to .state/audits/ and add them to repo_state.py LOCAL (untrack with `git rm --cached`, exactly the s920 pattern for 12 files), (b) add them to the end-session keep-list so tracked bytes are honest (costs history growth: see TOOLING-11), (c) make `make integrity` write under .state/audits/ (already the documented destination for new audit tools). Start with the 8 'plumbing-only' REPORTS entries with no live producer at all (.play-retro.json 145 KB, .hoisted-constant-report.json, .prose-restriction-report.json, .session-heatmap.svg, .session-circle.svg, .contagion-report.txt, .build-deploy-report.md, .audit-the-audits.json).

**Impact:** Stops publishing stale evidence (a 5.6 MB LEI audit a month old presented as current), removes ~7 MB of permanent working-tree noise that confuses every `git status`/foreign-entry guard, and reduces the tracked root surface from 145 files. Measured: 10 reports stale by 7-53 days; 16 tracked files rewritten by every `make integrity`.

**Risk:** Legacy paths are read by compose-briefing.py, check-dashboard-freshness.py and the dashboard-freshness manifest; only move reports with no live reader (reports2.json 'producer-only' and 'plumbing-only' classes), and keep the 'multi-mention' ones in place. verify-checkout.py snapshots report bytes, so CI receipts change shape.

**Governance:** Reclassifying derived state and untracking it is the s920 LOCAL-set mechanism (L2, state classification); it does not delete history or research state. Any change to honest-count-bearing reports (.sorry-db, .proof-kind-summary.json) stays gated and is explicitly excluded here.

**Prior art:** .state/README.md (s920: 'Legacy report paths are APIs used by scripts and dashboard readers... New cache and audit tools should use .state/cache/ and .state/audits/'); scripts/repo_state.py LOCAL/REPORTS sets; .state/MIGRATION-SURFACE.md (1,719 hardcoded root-dotfile refs); DIRECTIVES.md s920 entry on generated reports and disposable local state; end-session.sh:1564-1580 keep-list comments (s575/s890).

**Evidence:** GIT_OPTIONAL_LOCKS=0 git status --porcelain -> 25 modified root reports (8.78 MB incl. JOURNAL/activity.log); stat -f %Sm: .lei-audit.json 10-12 21:51, .insider-density-report.json 21:48 ...; git log -1 --format=%cs: .lei-audit.json 2026-09-11, .insider-density-report.json 2026-08-30, .papers-coverage-audit.json 2026-09-08, .modesty-audit-report.json 2026-10-05, .unrealized-clause-report.json 2026-08-20; reports2.out: churn400=0 for these; Makefile:436-447 (lei/lei-run), 464-470 (insider-density one-liners); `git grep -lE 'make (-s )?(lei-run|insider-density|papers-coverage|...)' -- scripts docs` -> no callers; refgraph.json integrity subtargets -> 15 targets produce 16 tracked files ['.allsets-quantification-report.json','.conclusion-defeq-report.json','.conditional-form-report.json','.construction-tautology-report.json','.contagion-db','.degenerate-witness-report.json','.emission-compliance.json','.honesty-self-test.json','.journal-quality.json','.kernel-trust-report.json','.name-claim-report.json','.name-existence-report.json','.plg-confidence.json','.sorry-db','.totalised-operator-axiom-report.json','.trust-factors.json'].

**Verifier checks:** Read scripts/_session-lib.sh:48-141 git_add_tracked and scripts/end-session.sh:1389-1600 (PRE_STAGED capture, foreign-entry guard); parsed INTEGRITY_CHECKS at Makefile:386 and the producers' targets (lei-run 441, insider-density 466, modesty-audit 1197, papers-coverage 1260, warrant-empty 1363, unrealized-clause 1560); `git log -1/-3` on the ten reports; compared stat mtimes vs index hashes (`git hash-object` vs `git ls-files -s`) and `git diff --numstat` under GIT_OPTIONAL_LOCKS=0 twice (22:xx and 08:43); checked readers via git grep in compose-briefing.py, journal-quality.py, check-dashboard-freshness.py; read lint-name-existence.py:710-725 and papers-coverage-audit.py:567-625 for --summary write behaviour; repo_state.py REPORTS=76 / LOCAL=12; .state/README.md.

**Prior art found by verifier:** .state/README.md and scripts/repo_state.py LOCAL/REPORTS (s920); DIRECTIVES.md s920 entry; FOOTPRINT-06 (report stores rewritten when only a timestamp changed) covers the timestamp-churn half; TOOLING-04 names producers for two of the 'producer-less' reports.
</details>

### LEANCONTENT-09 — Restate the 19 closed theorems whose premises nothing can supply, and the undisclosed unused hypothesis

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed by the fresh reports: 19 closed theorems take premises nothing can produce (6 of them sorry-db 'done'), 39 producer-less predicates, and one undisclosed unused hypothesis (UnitaryBundleLift.lean:2297 hMnn) — fix per group as L2 statement changes.

**Corrections:** Add: 6 of the 19 unreachable closed theorems are sorry-db 'done' records (done_and_unreachable), which sharpens the honesty angle.

**Assessment:** Correct and honesty-positive (add a producer or drop a hypothesis — never a weakening), but each is a Lean statement change, so L2 proposals per theorem group with sorry-db status kept accurate; prop-2026-10-11-002 is the precedent.

<details><summary>Investigator detail</summary>

**Description:** The fresh .orphan-premise-report lists 19 closed (sorry-free) theorems that take a hypothesis of a type with zero producers anywhere in the library, so they can never be applied: e.g. Analysis/HilbertSchmidt.lean:289 hilbertSchmidt_isCompact (needs IsHilbertSchmidt, 0 producers), Physics/Classical/Hamiltonian.lean:186/347 legendreTransform_bddAbove/involutive (IsSupercoercive), QFT/Axioms/HaagKastler.lean:1201/1262 (ExponentialClustering), Physics/Quantum/CoulombDiracPolynomialWitness.lean:110-250 (five theorems over SupportedRadialDegree), Geometry/FiberBundle/GaugeTransformation.lean:769 gribov_no_global_gauge (GribovAdmissibleTopology); 39 producer-less predicates in all. Separately .unused-hypothesis-report has 14 high-confidence findings, 13 already self-annotated in source and one undisclosed: UnitaryBundleLift.lean:2297 norm_transport_sub_one_le' (hMnn). Each is either a missing constructor/instance (add the producer, which strengthens the library) or a hypothesis to drop (which strengthens the theorem) — never a weakening.

**Impact:** Turns 19 currently unusable results into applicable ones (or honestly marks them specified-form), and clears the last undisclosed unused hypothesis; small but it is exactly the class of statement hygiene the honesty detectors exist for.

**Risk:** Dropping a hypothesis or adding a producer changes Lean statements; a producer for e.g. IsHilbertSchmidt may be real mathematics (an instance for a concrete operator). Must keep the sorry-db status accurate (hilbertSchmidt_isCompact is 'done').

**Governance:** Changing a Lean statement is gated even under the s837 blanket authorization → level-2 proposal per theorem group; prop-2026-10-11-002 (approved) is the precedent for dropping an unused hypothesis.

**Prior art:** prop-2026-10-11-002 (approved: drop unused hZ in HydrogenForm), scripts/detect-orphan-premise.py and detect-unused-hypothesis.py (report-only), docs/AUDIT-PROTOCOL.md integrity suite.

**Evidence:** reports_extract.txt from .orphan-premise-report.json (generated 2026-10-13T03:49Z; stats closed_unreachable 19, orphan_symbols 39, declarations_parsed 19,123) and .unused-hypothesis-report.json (304 findings; high-confidence 14; self_annotated flags).

**Verifier checks:** .orphan-premise-report.json (generated 2026-10-13T02:24Z): findings 82, closed_unreachable 19, premise_currently_unsuppliable 63, orphan_symbols 39, done_and_unreachable 6, declarations_parsed 19,123; high findings include HilbertSchmidt.lean:289, Hamiltonian.lean:186/347, GaugeTransformation.lean:769. .unused-hypothesis-report.json: 304 findings, 14 high-confidence, 13 self-annotated, the one undisclosed = UnitaryBundleLift.lean:2297 norm_transport_sub_one_le' with `(hMnn : 0 ≤ M)` in its signature. prop-2026-10-11-002 approved. Semantic unusedness of hMnn not verifiable without Lean.

**Prior art found by verifier:** prop-2026-10-11-002 (approved: drop unused hZ); scripts/detect-orphan-premise.py and detect-unused-hypothesis.py (report-only); docs/AUDIT-PROTOCOL.md integrity suite.
</details>

## 4. Repair broken or dead machinery

### TOOLING-01 — Two live hooks have been silent no-ops since s797: they call scripts/_cognitive_silence.py, which was archived

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed: both live hooks have called the archived scripts/_cognitive_silence.py since 14633527b (2026-08-07) and silently exit 0; restore it via git mv or retarget the two lines, and add a hook-path existence test (L1).

**Corrections:** Nuance only: cognitive-nudge.sh exits before line 46 for non-.lean edits, the PHYSPROOF_COGNITIVE_NUDGE=0 flag, or no repo (lines 21-35), and mid-session-checkpoint.sh exits when no .session-briefing.md exists, so 'every Write/Edit and every Stop' means every invocation that reaches the helper call. The s797 zero-reference scan missed the hooks because it did not scan .claude/hooks, not because the hooks were untracked.

**Assessment:** Sound and L1: either `git mv scripts/archive/_cognitive_silence.py scripts/` (the archive README's own restore path) with a STALE.md note, or retarget the two hook lines, or retire both hooks (L2). The proposed regression test (every scripts/ path named in .claude/hooks/*.sh exists) directly addresses the root cause and would also catch the .codex copies. Impact lowered to 3 because the lost behaviour is an advisory feed nudge, not a gate.

<details><summary>Investigator detail</summary>

**Description:** .claude/hooks/cognitive-nudge.sh:46 runs `python3 scripts/_cognitive_silence.py --minutes 2>/dev/null` and .claude/hooks/mid-session-checkpoint.sh:22 runs `python3 scripts/_cognitive_silence.py 2>/dev/null`; both then `exit 0` when the output is empty. The module was moved to scripts/archive/_cognitive_silence.py in commit 14633527b (s797, 2026-08-07, '26 dead scripts archived'), so for 66 days every Write/Edit (PostToolUse) and every Stop has spawned bash+python3 only to fail silently, and the live-feed cognition nudge/checkpoint that DIRECTIVES still mandates never fires. The .codex/hooks copies are byte-identical and equally dead. Fix: either `git mv scripts/archive/_cognitive_silence.py scripts/` (STALE.md's prescribed restore path) and add a STALE.md note, or retarget the two hook lines to the archive path, or delete both hooks if the nudge is retired; add a test (tests/test-prune-worktrees-safety.py already checks hook paths and is the natural home) that every `scripts/...` path named in .claude/hooks/*.sh exists.

**Impact:** Restores an intended behaviour (live-feed cognition nudges) that has been off for two months, and removes two wasted interpreter spawns per Write/Edit and per Stop. Measured: 100% of nudge/checkpoint invocations since 2026-08-07 exited at the parse-fail guard.

**Risk:** Low. If the nudge is no longer wanted, deleting the hooks is the right fix; restoring it re-enables feed messages during editing, which some sessions may find noisy (rate limit PHYSPROOF_NUDGE_SILENCE_MIN=12 exists).

**Governance:** Fixing a broken path in a hook is a build-break-class fix (L0/L1); un-archiving a script is a `git mv` the archive README explicitly prescribes. Retiring the hooks instead would be an L2 lifecycle change under the s837 tooling blanket.

**Prior art:** scripts/archive/STALE.md header ('Restore with git mv scripts/archive/<file> <original-path>'); commit 14633527b (s797 Bundle C); DIRECTIVES.md s613 heartbeat/emission directives; META/comprehensive-audit-2026-06-10-findings.json (undocumented .claude tracked/untracked split, cited in .codex/hooks/auto-emit-build.sh header). No proposal covers this breakage.

**Evidence:** ls scripts/_cognitive_silence.py -> No such file or directory; git ls-files scripts/_cognitive_silence.py -> 0 lines; git log --format='%cs %h %s' -- scripts/archive/_cognitive_silence.py | tail -1 -> 2026-08-07 14633527b; .claude/hooks/cognitive-nudge.sh:46-47 `sil=$(python3 scripts/_cognitive_silence.py --minutes 2>/dev/null)` / `case "$sil" in (''|*[!0-9-]*) exit 0 ;; esac`; .claude/hooks/mid-session-checkpoint.sh:22-23 same pattern; cmp .claude/hooks vs .codex/hooks identical; refgraph.json hook_edges list scripts/archive/_cognitive_silence.py as referenced from both hooks.

**Verifier checks:** Quoted .claude/hooks/cognitive-nudge.sh:46-47 and mid-session-checkpoint.sh:22-23 (both `python3 scripts/_cognitive_silence.py ... 2>/dev/null` then `case ... exit 0` on empty output); `ls scripts/_cognitive_silence.py` -> missing; `git show -M 14633527b` -> `scripts/{ => archive}/_cognitive_silence.py` dated 2026-08-07 (s797 Bundle C); `git ls-tree 14633527b .claude/hooks` shows both hooks were already tracked then; .claude/settings.json wires cognitive-nudge.sh to PostToolUse Write|Edit and mid-session-checkpoint.sh to Stop; cmp of .codex/hooks copies identical; STALE.md has 5 entries, none for it; JOURNAL/session-797.md:77 says it was archived because its liveness claim in axle.py was false; .proposals.json has no proposal mentioning it.

**Prior art found by verifier:** PROCESS-04 (same root cause, impact 3, L1); scripts/archive/STALE.md restore instruction; commit 14633527b; tests/test-prune-worktrees-safety.py as the natural home for a hook-path test. No proposal or directive covers the breakage.
</details>

### PROCESS-04 — Two hooks are dead since s797 (helper archived) yet still run on every .lean edit and every Stop

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed: cognitive-nudge.sh and mid-session-checkpoint.sh call scripts/_cognitive_silence.py, archived in s797 (14633527b); both exit silently on every .lean edit/Stop (~40-55 ms). Restore the path or drop both entries (L1).

**Corrections:** Timings on this run were 45 ms / 39 ms (bash noop 6 ms, python noop 21 ms); same order as claimed. Both tracked copies (.claude/hooks and .codex/hooks) are dead, so a fix must touch both or the duplicate must go (see PROCESS-07).

**Assessment:** Either restoring the helper path (point both hooks at scripts/archive/_cognitive_silence.py or move it back) or deleting the two hook entries is an L1 build-break-class fix; the choice to retire the live-feed nudge concept deserves one journal line since meta-review still flags emission compliance. Restoring re-enables an additionalContext injection at most once per 10 min (PHYSPROOF_COGNITIVE_NUDGE=0 opt-out exists).

<details><summary>Investigator detail</summary>

**Description:** cognitive-nudge.sh (PostToolUse Write|Edit) and mid-session-checkpoint.sh (Stop) both call `python3 scripts/_cognitive_silence.py`, which s797 moved to scripts/archive/_cognitive_silence.py as one of '26 dead scripts'. python3 fails, `sil` is empty, both exit 0 silently. The nudge was the only in-context lever for live-feed cognition (s614 design) and the latest meta-review still flags emission_compliance WARN (manual 7.2/15), so the purpose is live while the mechanism is dead. Either restore the helper to scripts/ (or point both hooks at scripts/archive/) and re-enable, or delete the two hook entries and the scripts. Cost today: 55 ms + 3 processes per .lean Write/Edit, 33 ms + 3 processes per Stop, for nothing.

**Impact:** Removes two no-op hook executions per edit/turn (small latency, ~6 processes) and, more importantly, either restores the one mechanism that targets the measured emission shortfall or stops pretending it exists.

**Risk:** Restoring the nudge re-introduces an additionalContext injection (~90 tokens) at most once per 10 min on .lean edits; keep PHYSPROOF_COGNITIVE_NUDGE=0 opt-out. Deleting instead is a one-line settings change but leaves emission compliance without a live lever.

**Governance:** Fixing a broken path or removing a dead hook entry is a build-break-class fix (L0/L1). Deciding to retire the live-feed nudge concept is a product decision worth one line in the journal.

**Prior art:** META/emission-audit-2026-06-04.md (root cause: nothing prompts a cognitive emit during work; motivated s614 hooks); JOURNAL/session-797.md (archive bundle); .process-experiments.jsonl pexp-787-01 mentions the helper; meta-review emission_compliance target 15/3/1 (prop-2026-05-08-001, expired).

**Evidence:** cognitive-nudge.sh:46 `sil=$(python3 scripts/_cognitive_silence.py --minutes ...)`; mid-session-checkpoint.sh:22 same; `wc scripts/_cognitive_silence.py` -> No such file; git ls-files -> scripts/archive/_cognitive_silence.py; git log -- scripts/_cognitive_silence.py -> 14633527b 's797: Bundle C — 26 dead scripts archived'. Timings 55.5 ms / 32.7 ms. META/review-2026-10-12.md: '⚠ emission_compliance — warn ... manual=7.2/15'.

**Verifier checks:** Quoted cognitive-nudge.sh:46 `sil=$(python3 scripts/_cognitive_silence.py --minutes ...)` and mid-session-checkpoint.sh:22 `read -r sil last_type < <(python3 scripts/_cognitive_silence.py ...)`; `git ls-files | grep cognitive_silence` -> only scripts/archive/_cognitive_silence.py; `ls scripts/_cognitive_silence.py` -> No such file; `git log -1 14633527b` -> 2026-08-07 's797: Bundle C — 26 dead scripts archived'. .codex/hooks copies carry the same call. META/review-2026-10-12.md:24 '⚠ emission_compliance — warn'. .session-briefing.md present (135 KB, Oct 4) so the Stop hook runs. Timed with synthetic stdin (read-only paths; no marker written): cognitive-nudge 44.9 ms (.lean path), mid-session-checkpoint 39.2 ms (investigator: 55.5/32.7).

**Prior art found by verifier:** META/emission-audit-2026-06-04.md (s614 nudge design); JOURNAL/session-797 archive bundle commit 14633527b; .process-experiments.jsonl pexp-787-01 and scripts/axle.py:98 mention the helper; prop-2026-05-08-001 (expired L2, meta-review compliance targets).
</details>

### PROCESS-03 — macOS portability bugs break three hooks and the daemon watchdog; the fix is sitting uncommitted in stash@{0}

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed live: BSD stat/no /proc make sorry-db-guard block every closure ('build 29865040m ago') and defeat the Stop-hook throttle; stash@{0}'s hook/daemon hunks apply cleanly to HEAD—commit them and anchor the glob (L2).

**Corrections:** The 407+/106- figure is the tooling subset; the whole stash is 72 files/30066+/11138- (mostly activity logs and state files) and must be cherry-picked, not popped. HEAD's prune-worktrees.sh no longer needs the fix (rewritten 2026-10-11, no stat call) and that hunk does not apply; end-session.sh/start-session.sh/session-vitals.py/_session-lib.sh drifted 423/37/43/23 lines since the stash base and were not checked. The stash's sorry-db-guard hunk only adds a grep -oE fallback; it does NOT anchor the glob, so the anchoring fix is new work. Daemon churn is real but not only 'doomed spawns': the long-lived daemon was itself replaced (4093 -> 93528) between 08:34 and 08:42.

**Assessment:** Sound and strictly tooling (s837 L2): apply the five cleanly-applying hook/daemon hunks plus the emit-sysmetrics/usage-stats hunks as a reviewed commit, prefer the portable _mtime() idiom from dashboard-autosync.sh:128-130, and anchor the sorry-db-guard match to a command position. Confirm authorship with the owner (stash says 'not Claude's') before committing. No Lean statement, count or admission is touched; the fix strengthens the honesty gate by making it usable instead of a blanket block.

<details><summary>Investigator detail</summary>

**Description:** On this satellite GNU-only idioms fail: `stat -c%Y` (BSD stat has no -c), `/proc/<pid>/cmdline` and `/proc/<pid>/stat` (absent), `grep -oP` (not guaranteed in BSD grep). Consequences: sorry-db-guard.sh computes build_age = now - 0 and always blocks 'update-sorry --status done' with 'last successful build was Nm ago'; ensure-daemons.sh's 2-minute throttle never holds, so every Stop spawns daemon-watchdog.sh, whose own `stat -c` makes .emit-stats-done look infinitely stale, so it execs start-daemons.sh, whose live_pids() returns nothing (no /proc) and starts a new emit-sysmetrics.py that waits up to 10 s on the singleton flock and dies, after .sysmetrics.pid has been overwritten with the dead pid; cognitive-nudge.sh's rate-limit marker age is likewise wrong. Separately, sorry-db-guard's shell glob `*update-sorry*--status*done*` matches those tokens anywhere in the command text and blocked a read-only grep during this audit. stash@{0} ('09-24 daemon/tooling edits ... portability', parked 2026-10-03) contains exactly the `stat -c ... || stat -f%m` fallbacks, a ps-based pid check and an ERE replacement for grep -P. Recommended: absorb the hook/daemon hunks of stash@{0} as a tooling commit (after a diff review), adopt the portable _mtime() helper already used by dashboard-autosync.sh, and anchor the sorry-db-guard match to a command position (e.g. ERE `(^|[;&|]\s*)(python3\s+)?(scripts/)?update-sorry(\.py)?\s`).

**Impact:** Makes the honesty gate (sorry-db-guard) usable on satellites instead of a blanket block, stops a doomed daemon spawn plus ~10 processes on every Stop, fixes the stale pid bookkeeping, and removes a class of false-positive blocks on ordinary commands.

**Risk:** Absorbing a 3-week-old stash can conflict with later edits to the same scripts (end-session.sh, start-session.sh were touched since); take only the hook/daemon hunks and re-run plg-emit-guard --self-test and tests/session-vitals-regression.py. The stash is labelled 'not Claude's' - confirm authorship with the owner before committing it under a Claude attribution.

**Governance:** Portability fixes to hooks and daemon scripts are tooling (s837 L2); none change a Lean statement or public count. The stash itself is owner-authored uncommitted work, so applying it should be an explicit owner-acknowledged integration rather than silent absorption.

**Prior art:** stash@{0} (2026-09-24 edits, parked 2026-10-03) and stash@{1} (s905 residue); memory notes mac-satellite-session-gotchas.md ('start-daemons.sh line 98 reads /proc', 'stat -c fails so every leftover .emit-queue.flushing* is reclaimed immediately') and physproof-sync-architecture.md ('stash@{0} still unabsorbed'); docs/GOTCHAS.md PhysProof-6 (BSD mktemp) shows the project already tracks BSD/GNU divergences.

**Evidence:** stat -c%Y .claude/settings.json -> 'stat: illegal option -- c'. .claude/hooks/sorry-db-guard.sh:39 `stat -c%Y ... || echo 0`, :52 grep -oP; ensure-daemons.sh:21 `stat -c %Y`; daemon-watchdog.sh:29,44; start-daemons.sh:98 `/proc/$pid/cmdline`, :157 `/proc/$pid/stat`. Observed: .sysmetrics.pid=91659 (written 21:56) while ps shows pid 4093 alive and `ps -p 91659` -> not running; .daemon-watchdog-stamp touched 21:56. My command containing the words update-sorry/--status/done in a grep string was blocked: 'PreToolUse:Bash hook error: Cannot mark sorry as done: no verified build found'. git stash list -> stash@{0} 'UNCOMMITTED WORK FOUND 2026-10-03 ... portability'; patch hunks show `stat -c%Y X 2>/dev/null || stat -f%m X 2>/dev/null || echo 0` in 4 hooks + daemon-watchdog.sh and `ps -o ppid= -p` in start-daemons.sh (copy at the other session's scratch stash0-tooling.patch, 407+/106- lines). dashboard-autosync.sh:128-130 _mtime() already portable. Memory mac-satellite-session-gotchas.md records the /proc noise since s903.

**Verifier checks:** /usr/bin/stat is BSD (`stat -c` -> 'illegal option -- c'; gstat only at /opt/homebrew/bin). Quoted sorry-db-guard.sh:20 glob `*update-sorry*--status*done*`, :39 `stat -c%Y ... || echo 0`, :52 `grep -oP`; ensure-daemons.sh:21; daemon-watchdog.sh:29,44; start-daemons.sh:98 (/proc cmdline), :157 (/proc stat); cognitive-nudge.sh:41. Live reproduction: one of my own read-only Bash commands, whose text merely contained the three tokens in an echo string and a JSON literal, was blocked by the real PreToolUse hook with 'last successful build was 29865040m ago (>10m)' (= (now-0)/60) although .last-build-output.exit contains 0 (mtime 23:01, ~34k s old by gstat) — so the gate always blocks on macOS and matches tokens anywhere; ordinary commands pass because all three tokens are needed in order. Observed .sysmetrics.pid=50080 (dead) written 08:32 while pid 4093 ran (registry pid 4093), stamp files touched 08:32; by 08:41 the daemon was pid 93528. `git stash list`: stash@{0} 'UNCOMMITTED WORK FOUND 2026-10-03, not Claude's: 09-24 daemon/tooling edits ... portability', base 8d5490baf (2026-09-22); `git stash show --stat` 72 files, 30066+/11138-. Read the hook/daemon hunks via `git diff stash@{0}^1 stash@{0}` (stat -f%m fallbacks in cognitive-nudge, ensure-daemons, prune-worktrees, sorry-db-guard, daemon-watchdog, usage-stats; start-daemons proc_cmdline() with ps fallback, lowercase argv0 for macOS Python, `ps -o ppid=`; grep -oE fallback). `git apply --check` (never applied): sorry-db-guard+ensure-daemons+cognitive-nudge+daemon-watchdog+start-daemons hunks (102 added lines) apply cleanly to HEAD; emit-sysmetrics.py+usage-stats.sh hunks apply cleanly; prune-worktrees.sh hunk fails (HEAD rewrote the file 2026-10-11 and no longer calls stat).

**Prior art found by verifier:** stash@{0} (2026-09-24 edits parked 2026-10-03) and stash@{1} (s905 residue); scripts/dashboard-autosync.sh:128 _mtime() portable idiom; docs/GOTCHAS.md PhysProof-6 BSD/GNU family (also cited at end-session.sh:1988); memory notes mac-satellite-session-gotchas.md and physproof-sync-architecture.md ('stash@{0} still unabsorbed').
</details>

### TOOLING-08 — GNU-only and bash-4 constructs break or silently degrade the Mac satellite: declare -A in superend, unguarded stat -c/find -printf/date -d/sed -i, /home/mischa in 5 scripts

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed with corrections: `make superend` dies on bash 3.2 at the first mark_phase (set -u) after `declare -A` fails, and 10 live shell files (incl. 3 hooks and emit.sh) use stat -c without a Darwin fallback; fix locally or via _portable.sh after checking stash@{0} (L1).

**Corrections:** superend-session.sh runs `set -uo pipefail` without -e, so `declare -A` (105-106) prints an error and continues; the hard failure occurs at the first `mark_phase` call (lines 201/216) when the array subscript trips set -u — same outcome, different line. `stat -c` is 34 lines in 20 files, and the live shell files without a Darwin fallback number 10, not 6: the six listed plus emit.sh:217 and three hooks (cognitive-nudge.sh:41, ensure-daemons.sh, sorry-db-guard.sh), whose `|| echo 0` fallback yields huge ages (the nudge rate limit never applies on macOS). flock appears in 14 shell files plus Makefile (not 19) and is guarded in 3 files (dashboard-autosync, envcheck, push-dashboard). All other quoted sites (find -printf status.sh:44,50 / end-session.sh:1194, date -d session-loop.sh:122, sed -i :130,132, head -n - backup-offsite.sh:157, /home/mischa in 4 render-figure1 scripts + .envcheck-cache-test.sh:15, 50/14 shebangs) reproduce.

**Assessment:** Local fixes are L0/L1 and a sourced _portable.sh is L2; the stat -f %m vs stat -c %Y parity note is right. Check stash@{0} ('09-24 daemon/tooling edits ... portability', not Claude's; touches superend, watch-build, temporal-check, usage-stats) before re-fixing so parked work is not duplicated. Impact 2 stands: satellite-only, legion unaffected.

<details><summary>Investigator detail</summary>

**Description:** superend-session.sh:105-106 uses `declare -A CHECKLIST_STATUS/DETAIL` under `#!/bin/bash` (macOS /bin/bash 3.2.57 has no -A: `make superend` aborts there). stat -c appears in 37 lines / 23 files; of the 12 shell users, watch-build.sh, usage-stats.sh, driverless-watchdog.sh, daemon-watchdog.sh, analytics-audit.sh and temporal-check.sh have no Darwin fallback (start-session.sh, proof-delta.sh, status.sh, push-dashboard.sh, dashboard-autosync.sh, mark-briefing-ingested.sh do). find -printf in status.sh:44,50 and end-session.sh:1194 (OLDEST_AGE silently empty on BSD find); `date -d` in session-loop.sh:122 falls back to epoch 0; `sed -i` without suffix in session-loop.sh:130,132 (`|| true` masks the BSD failure); `head -n -N` in backup-offsite.sh:157 (Linux-only by policy). flock(1) is used in 19 shell files + Makefile:597 and timeout(1) in 8, guarded by `command -v` in only 2 each — they work here solely because Homebrew provides /opt/homebrew/bin/flock and timeout. /home/mischa is hardcoded in render-figure1-{bootstrap,gup,riemann,yang-mills}.py (`REPO = Path('/home/mischa/projects/PhysProof')`) and .envcheck-cache-test.sh:15. 16 of 80 shell files have no `set -e/-u` at all; shebangs split 50 `#!/bin/bash` vs 14 `#!/usr/bin/env bash`. All 80 shell files pass `bash -n` and all 312 Python files parse, so the issues are runtime-only. Fix: a `scripts/_portable.sh` (mtime(), have flock/timeout fallbacks, find_mtimes()) sourced via _session-lib.sh; convert the two associative arrays to parallel indexed arrays or case tables; Path(__file__).resolve().parents[1] in the 4 render scripts; document Homebrew coreutils/flock as a satellite prerequisite in docs (or detect and warn in start-session.sh).

**Impact:** Prevents a hard failure of `make superend` and several silently-wrong ages/timestamps on the satellite, and removes the dependency on undocumented Homebrew tools. Affects only macOS use; legion is unaffected. Counts measured; satellite usage frequency unknown.

**Risk:** Low; each fix is local. Behavioural parity must be checked for mtime arithmetic (stat -f %m vs stat -c %Y).

**Governance:** Portability fixes within single files are L0/L1 (fix a build break / refactor within one file); a shared _portable.sh helper is a new module (L2, s837 blanket).

**Prior art:** s902 fixed four macOS tooling bugs case-by-case (memory: mac-satellite-integrity); scripts/dashboard-yaml-lint.sh:84 comment ('BSD head has no head -n -1 — s902'); scripts/emit.sh:243 comment on BSD date; scripts/mark-briefing-ingested.sh:58 `date -r` fallback pattern; docs/COORDINATION.md satellite roles.

**Evidence:** git grep -nE 'declare -A' -- scripts -> superend-session.sh:105,106 (+archive); head -1 scripts/superend-session.sh -> #!/bin/bash; /bin/bash --version -> 3.2.57; stat -c tally (37 lines/23 files) and Darwin-guard file list (`git grep -lE 'uname|Darwin|stat -f'`); find -printf sites status.sh:44,50, end-session.sh:1194, .envcheck-cache-test.sh:26; date -d session-loop.sh:122 (`|| echo 0`), mark-briefing-ingested.sh:58 guarded; sed -i session-loop.sh:130,132; head -n - backup-offsite.sh:157; flock guard only in dashboard-autosync.sh:377, push-dashboard.sh:109; timeout guard only in envcheck.sh:396, push-dashboard.sh:134; command -v on this Mac: flock/timeout/gtimeout/gstat/gdate present via Homebrew, gsed/gfind missing; /home/mischa hits render-figure1-*.py:14/28/37/44, .envcheck-cache-test.sh:15; set-audit: 32 full / 16 none; shebang tally 50/14.

**Verifier checks:** git grep for `declare -A`, `stat -c`, `find -printf`, `date -d`, `sed -i`, `head -n -`, `/home/mischa`, flock/timeout guards and shebangs; `/bin/bash --version` (3.2.57) and ran a scratch associative-array probe under /bin/bash (declare -A: invalid option, rc=2, then unbound variable); read superend-session.sh:67 (`set -uo pipefail`) and the first mark_phase calls (201/216); checked Darwin/stat -f fallbacks per shell file; `command -v` for Homebrew tools; `git stash list` and `git stash show --stat stash@{0}`.

**Prior art found by verifier:** stash@{0} (uncommitted 2026-09-24 portability/daemon edits); PROCESS-03 (hook portability on macOS); prop-2026-09-12-001 (numpy on the Mac satellite); s902 memory notes; scripts/dashboard-yaml-lint.sh:84 and mark-briefing-ingested.sh:58 fallback patterns.
</details>

### QA-1 — `make test` is red in a clean clone and fail-fast hides the other 58 entries

**Verdict:** corrected · **impact** 4 (orig 4) · **level** L1 (orig L1) · effort S · action change

**Verified:** make test exits 2 after 1.25 s in a clean clone (gitignored heartbeats.json and .emit-stats-done) and header-stats C3 fails everywhere (test omits refreshLiveActivity); fix all three, make the 65-entry umbrella keep-going.

**Corrections:** Entry arithmetic: at HEAD the umbrella is 63 commands (Makefile:513-575) + 2 prerequisites = 65 entries, so stopping at entry 5 hides 60, not 58 (the 58 counted the two @echo lines as entries); the legion baseline at 1fff5cb456 had 56 entries, 9 were added since. Item (c) is harness drift rather than a product regression: production added refreshLiveActivity on 2026-10-09 and the test's vm-context name list was never updated, so the one-line fix belongs in tests/header-stats-regression.mjs (add the name to names[] at line 77-80). Everything else (exit 2 / 1.254 s, the two gitignored inputs, the three red entries) reproduces exactly.

**Assessment:** Sound and cheap: (a) and (b) should synthesise their inputs under mktemp (docs-gate-selftest already uses a temp HOME but still reads the live .emit-stats-done from the repo root), (c) is a one-name test fix, and a keep-going umbrella with a non-zero final exit is strictly more informative than fail-fast. Does not touch Lean statements, counts or history. Should land before QA-2 wires the umbrella anywhere.

<details><summary>Investigator detail</summary>

**Description:** Two umbrella self-tests depend on gitignored runtime artefacts and one entry is a genuine regression, so the 63-line fail-fast `make test` (Makefile:512-575) stops at entry 5 in any fresh checkout. (a) `scripts/check-doc-freshness.py --self-test` fixture 'heartbeats-stale' (line 532) reads heartbeats.json (line 118), which is gitignored (.gitignore:152) and produced only by scripts/extract-heartbeats.py from the post-commit hook. (b) `make docs-gate-selftest` (Makefile:1612, umbrella line 523) drives .claude/hooks/enforce-briefing-ingestion.js, which blocks when `.emit-stats-done` is absent (hook lines 105-113); that flag is gitignored (.gitignore:242) and created by emit.sh --stats. (c) `node tests/header-stats-regression.mjs` fails C3 with 'refreshLiveActivity is not defined' (the function exists in dashboard/src/html/client-app.js but is not in the vm context list at test line 77). Fix: make (a) and (b) synthesise their inputs in a temp dir (or skip with an explicit 'input missing' verdict), fix (c) in one file, and switch the umbrella to keep-going (`make -k`-style loop with a summary) so one red entry no longer hides the rest.

**Impact:** Restores a trustworthy, deterministic umbrella: today a verifier (Codex, CI, a new seat) cannot get a green `make test` from the public repo, and the fail-fast shape means the clean-clone pass rate of 58 entries is unknown on every run.

**Risk:** Low: fixture-generation changes are confined to two self-tests and one regression file; the keep-going change alters only how the umbrella aggregates exits. Risk of masking: keep the final exit non-zero if any entry fails.

**Governance:** Fixing a self-test fixture and a one-file regression is L0/L1 ('fix a build break, refactor within one file'). Changing the umbrella's fail-fast shape in the Makefile is a tooling edit covered by the s837 blanket L2 for infrastructure; no Lean statement or public count changes.

**Prior art:** Makefile:508-511 comment ('audit 2026-06-10 found 12/15 tests/ files orphaned... Stops at the first red test'); META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/baseline-report.md line 9 records both inherited failures and explicitly did not repair them; no proposal in .proposals.json covers the clean-clone determinism of self-tests.

**Evidence:** META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/make-test.json: exit_code 2, duration_seconds 1.254 (legion, isolated clone, commit 1fff5cb456, 2026-10-11). make-test.stdout.txt ends: 'SELF-TEST FAILURES: - heartbeats-stale: assertion failed. findings=0'. make-test-with-produced-heartbeats.json: exit 2 at docs-gate-selftest ('gate returned block on met contract'). umbrella-remaining-55.json: header-stats-regression.mjs exit 1. Local reproduction today (test verified to write only under mktemp): `node tests/header-stats-regression.mjs` -> exit 1, 'FAIL C3: ... refreshLiveActivity is not defined' (scratchpad/qa/header-stats-run.txt); `git log --since=2026-10-11 -- tests/header-stats-regression.mjs dashboard/src/html/client-app.js scripts/dashboard-freshness/render_header.mjs` -> no commits. Baseline README: '53 passed and 3 failed' when the 56 entries were run individually.

**Verifier checks:** Read META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/{make-test.json (exit_code 2, duration 1.254 s, isolated clone on legion, 2026-10-11T22:26), make-test.stdout.txt tail ('SELF-TEST FAILURES: - heartbeats-stale ... findings=0'), make-test-with-produced-heartbeats.json (exit 2, stats_flag_exists false), umbrella-remaining-55.json (header-stats exit 1), baseline-report.md}. Quoted scripts/check-doc-freshness.py:117-118 (reads heartbeats.json), .gitignore:152 and :242, .claude/hooks/enforce-briefing-ingestion.js:105-113 (blocks without .emit-stats-done), Makefile:1612 docs-gate-selftest, Makefile test target lines 512-577. Confirmed tests/header-stats-regression.mjs names[] (lines 77-80) omits refreshLiveActivity while dashboard/src/html/client-app.js:15656 calls it inside updateRelativeTimes and :15678 defines it (added 2026-10-09; test last touched 2026-10-10 without the name). Re-ran `node tests/header-stats-regression.mjs` at HEAD after confirming it writes only under os.tmpdir() (lines 442-505): exit 1, FAIL C3 (+Mac-only FAIL L2), worktree unchanged (git status 0 lines before/after). Verified the clone is not shallow. Counted umbrella entries at 1fff5cb456 (54 commands + 2 prereqs = 56) and HEAD (63 commands + 2 echo lines + 2 prereqs = 65).

**Prior art found by verifier:** Makefile:508-511 comment (2026-06-10 audit created the fail-fast umbrella); baseline-report.md records both inherited failures and deliberately left them unrepaired; prop-2026-08-12-001 (approved) wired docs-gate-selftest + verify-docs-read --self-test into make test as positive controls, so the project already treats make test as the home of those controls; no proposal covers clean-clone determinism of self-tests.
</details>

### QA-2 — Nothing runs `make test`: wire the umbrella into verify-checkout.py and the close-out path

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort M · action add

**Verified:** Nothing but Makefile help text names `make test`; 41 of its 51 tests/ harnesses run nowhere else. Add it as a verify-checkout.py step (integrator/CI receipts) and an advisory non-browser subset at close-out, not a hard gate.

**Corrections:** Docs do mention `make test` (AUDIT-PROTOCOL.md describes it as 'the fail-fast umbrella outside the suite'; DASHBOARD-GUIDE.md, EFFORT-PROTOCOL.md) but none mandates running it in any lifecycle, so 'invoked by nothing' holds for scripts/hooks/manifests and is slightly overstated for docs. The enforcement gap is 41 of 51 tests/ harnesses (plus the self-test lines), not '~60'.

**Assessment:** Agree with the shape and the gating: add a `tooling-umbrella` step to scripts/verify-checkout.py (the integrator/CI receipt path, which already runs 4 of these harnesses) after QA-1 makes it deterministic, and run only an advisory non-browser subset at close-out. Do not wire the full umbrella as a hard close-out gate: it adds ~4 min serial (~1-2 min after QA-9) to every loop close-out and three entries need wrangler/puppeteer (flaky, Node>=22). Per docs/COORDINATION.md only the integrator runs lifecycle, so an integrator-only gate is consistent with policy.

<details><summary>Investigator detail</summary>

**Description:** The 63-entry umbrella is the project's only fail-able entry point for the tooling corpus, yet no lifecycle script, hook, CI manifest or mandatory doc invokes it. end-session.sh runs only scripts/test-honesty-detectors.py (line 472) and its own comment (line 477) says 'the autonomous loop closes via this script, not `make test`'. verify-checkout.py's planned_steps (lines 78-96) run `make integrity`, tests/test-repository-maintenance.py, tests/envcheck-wrapper-regression.sh, `make glossary-test` and tests/dashboard-smoke.js — four hand-picked harnesses out of ~60. Recommendation: add a `tooling-umbrella` step to verify-checkout.py (after QA-1 makes it deterministic), and run the non-browser subset of `make test` as an advisory block in end-session.sh/superend (recorded, not blocking, until it is green for N sessions). Browser entries (dashboard-browser-selection.js, session-continuity-browser.js, import-overlay-regression.js) can stay CI-only.

**Impact:** Turns ~60 regression harnesses (coordination registry, session workflow, seats, deploy ordering, atlas freshness, header stats, roadmap/progress APIs) from documentation into enforcement; the red state found in QA-1 would have been caught at the next close-out instead of surfacing only in a one-off Codex verification bundle.

**Risk:** Medium: adds 2-4 minutes to verify-checkout (measured 229 s for all entries individually) and could block close-outs if run as a hard gate before the umbrella is stable; mitigate by starting advisory and excluding browser/wrangler entries from the session path.

**Governance:** New step in a lifecycle/verification script = infrastructure tooling under the s837 blanket L2; still a proposal because it changes what a close-out and a public receipt attest to. Not L3: no redesign of the loop, no toolchain change.

**Prior art:** META/comprehensive-audit-2026-06-10.md line 237 ('Triage the 12 orphaned test files... Add a make test umbrella') — the umbrella was created but never wired; prop-2026-08-19-004 (approved) is the analogous 'checks that cannot fail' finding for INTEGRITY_CHECKS; DIRECTIVES.md:25-27 (s920) approved clean-checkout CI with commit-bound receipts, which this extends.

**Evidence:** `git grep -nE '\bmake test\b|\$\(MAKE\) test\b|make -s test\b' -- scripts Makefile .githooks .build.yml docs AGENTS.md DIRECTIVES.md AUTONOMY.md` -> 0 non-help hits. `grep -c 'make test' AGENTS.md DIRECTIVES.md docs/SESSION-CONTINUITY.md docs/COORDINATION.md` -> 0 each. scripts/end-session.sh:472 (`test-honesty-detectors.py --quiet`), :477 comment. scripts/verify-checkout.py:78-96 planned_steps list. Makefile 'tests invoked' map: 63 recipe lines under `test:`, 3 under glossary-test, singletons under atlas-check/atlas-render/papers-render-check/node-inspect-test.

**Verifier checks:** `git grep -n -F 'make test'` over all tracked files excluding JOURNAL/META/reports: hits only in Makefile:75 (help text), scripts/end-session.sh:477 (comment 'the autonomous loop closes via this script, not `make test`'), docs/AUDIT-PROTOCOL.md, docs/DASHBOARD-GUIDE.md:496, docs/EFFORT-PROTOCOL.md:335 (descriptive mentions), .proposals.json, and two test fixtures; zero `$(MAKE) test`. Read end-session.sh:460-485 (only test-honesty-detectors.py --quiet at :472) and verify-checkout.py planned_steps 78-96 (make integrity, test-repository-maintenance.py, envcheck-wrapper-regression.sh, verify-docs-read --self-test, repo_state --check, npm build, validate-dashboard-js, make glossary-test, dashboard-smoke.js). Measured with a script: of the 51 tests/ harnesses in the umbrella, 41 are name-referenced by no script, hook or settings file (10 are, several only in comments). Recomputed cost from the legion bundle: 64 runs = 228.9 s, top three 166.4 s. Read docs/COORDINATION.md:28-36 (workers never run lifecycle; integrator runs integration checks and publishes).

**Prior art found by verifier:** META/comprehensive-audit-2026-06-10.md:237 ('Add a make test umbrella' — created, never wired); prop-2026-08-12-001 (approved) placed positive controls in make test; prop-2026-08-19-004 (approved, executed s856) is the analogous unfailable-checks finding for INTEGRITY_CHECKS; DIRECTIVES.md:24-29 (s920) approved clean-checkout CI with commit-bound receipts; .session-continuity.json suggests generate-validation-omnibus --self-test 'could join make test'.
</details>

### QA-9 — Umbrella runtime is dominated by three entries (73%); reorder, parallelise and trim fixture sleeps

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort S · action change

**Verified:** Legion bundle: 64 runs total 228.9 s, top three 166 s (73%); reorder/parallelise is sound, but test-seats.py's sleep-30 stand-ins are killed in tearDown (only 5.6 s of real sleeping), so profile its 34.7 s before trimming fixtures.

**Corrections:** The 'removes 25 s of pure sleeping' claim is unsupported: the `sleep 30` stand-ins are killed in tearDown and add no wall time, so shortening them saves ~0 s; real sleeping is 1.4 s x 4 tests = 5.6 s. The remaining ~29 s of test-seats.py's 34.7 s is unprofiled (three worktree creations and seats.py's process-table/git walks inside the bwrap sandbox). The 228.9 s / 166 s / 73% figures and the ordering observation reproduce.

**Assessment:** Reordering (fast checks first), a parallel group for independent Python entries, and a --quick tier for dashboard-freshness-check.py are sound and make QA-2 affordable; item (3) should be replaced by 'profile test-seats.py first' (a timing print per phase) since the fixture sleep is not where the time goes. Keep entries that share output files (.honesty-self-test.json, .dashboard-freshness.json) serial. Single-file edits are L1; a parallel make group is still within the s837 blanket.

<details><summary>Investigator detail</summary>

**Description:** When the 56 umbrella entries were run individually on legion (2026-10-11) they summed to 228.9 s; tests/dashboard-freshness-check.py alone took 103.95 s (spawns a node shim server and sandbox copies), tests/test-seats.py 34.69 s (setUp sleeps 1.4 s and spawns four `sleep 30` stand-in processes per test, 4 tests), tests/session-continuity-browser.js 27.80 s (wrangler dev + puppeteer). Everything else is under 3.3 s. Recommendation: (1) order the umbrella so sub-second Python/Node checks run first and the three slow entries last; (2) run the independent Python entries under `make -j4` style parallelism (they are already standalone processes), as INTEGRITY_CHECKS does with -j8; (3) replace the 30 s sleeper stand-ins in test-seats.py with shorter-lived processes (e.g. `sleep 5`) — the test kills them in tearDown anyway; (4) give dashboard-freshness-check.py a `--quick` tier for the session path and keep the full tier for CI. Expected (estimate) umbrella wall time: ~1 min on legion vs ~4 min serial.

**Impact:** Makes QA-2 (wiring the umbrella into close-out/CI) affordable: cuts a serial ~4 min to roughly 1-2 min and removes 25 s of pure sleeping; also lowers the temptation to skip the suite on the 18 GB Mac.

**Risk:** Low: parallel entries that share scratch paths (.honesty-self-test.json, .dashboard-freshness.json) must stay serial or use distinct outputs; the seats fixture must still outlive the probe (seconds, not 30 s).

**Governance:** Reordering recipe lines and shortening a fixture sleep are single-file tooling edits (L0/L1); introducing a parallel make group is still within the s837 blanket L2 if preferred to be reviewed.

**Prior art:** Makefile:386-391 (INTEGRITY_CHECKS -j8 precedent); memory note 'integrity_needs_a_quiet_window' referenced at Makefile:935; no proposal addresses test runtime.

**Evidence:** META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/*.json duration_seconds (64 runs, total 228.9 s): umbrella-remaining-30 (dashboard-freshness-check.py) 103.95 s; umbrella-remaining-36 (test-seats.py) 34.69 s; umbrella-remaining-54 (session-continuity-browser.js) 27.80 s; npm-build 21.16 s; dashboard-smoke 13.71 s; next largest 3.28 s. tests/test-seats.py:77-87 (`sleep 30` scripts, Popen x4), :87-90 (`time.sleep(1.1)`, `time.sleep(0.3)`), 4 `def test_`; tearDown kills procs; --live never passed so scripts/seats.py:156 urlopen is not reached. tests/dashboard-freshness-check.py:270 spawns `node ... worker_shim.mjs serve`, :195 sandbox dirs. Makefile:388 shows INTEGRITY_CHECKS already run with `-j8`. Makefile:1261 papers-render-check '~12-17 min' and :1251 '~10 min on 6 cores' are outside the umbrella.

**Verifier checks:** Recomputed from META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/*.json: 64 runs with duration_seconds summing to 228.9 s; umbrella-remaining-30 (dashboard-freshness-check.py) 103.948 s, -36 (test-seats.py) 34.685 s, -54 (session-continuity-browser.js) 27.797 s (together 166.4 s = 72.7%), npm-build 21.164 s, dashboard-smoke 13.711 s, next largest 3.278 s. Read tests/test-seats.py in full: setUp sleeps 1.1 s + 0.3 s (lines 88-91) and spawns four `sleep 30` stand-ins (77-86); tearDown kills and waits on them (94-97); 4 test methods; no test waits on the sleepers; --live never passed. Makefile:388 runs INTEGRITY_CHECKS with -j8.

**Prior art found by verifier:** Makefile:386-391 (INTEGRITY_CHECKS -j8 precedent); Makefile:937-938 memory note 'integrity_needs_a_quiet_window'; no proposal addresses test runtime.
</details>

### QA-3 — .build.yml cannot pass on its own image: Node 20 vs wrangler's Node>=22 floor, and python3-psutil missing

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort S · action change

**Verified:** .build.yml installs trixie nodejs 20.19 but wrangler 4.94 exits below Node 22 (used by dashboard-smoke and glossary-test) and python3-psutil is absent; add a Node>=22 install task and psutil, and document the Node floor.

**Corrections:** None material. Minor: trixie proper ships nodejs 20.19.2+dfsg-1+deb13u2 (deb13u3 is trixie-proposed-updates); both are Node 20, so the conclusion stands. The receipt would already record `node --version` (verify-checkout.py:135-138), so a failed run would at least be diagnosable.

**Assessment:** Correct and a prerequisite for QA-11: as committed the manifest cannot produce a green receipt on its own image regardless of payment. Preferred fix order: add a Node>=22 install task (official tarball; nodesource is also fine) before `verify`, add python3-psutil, and state the Node floor in docs/REPRODUCIBILITY.md; passing `--skip-server` to dashboard-smoke would weaken the receipt and should not be the default. Manifest-only change, L2 under the s837 blanket.

<details><summary>Investigator detail</summary>

**Description:** The SourceHut manifest installs Debian trixie's `nodejs` (20.19.2) but the dashboard lock pins wrangler 4.94.0, whose CLI exits immediately below Node 22.0.0. verify-checkout.py runs `node tests/dashboard-smoke.js` without --skip-server (it spawns `wrangler dev`) and `make glossary-test` (tests/glossary-tooltips-pages.mjs:28 spawns dashboard/node_modules/wrangler/bin/wrangler.js dev), so the 'verify' task would fail at those steps even on a paid account. `npm ci` would not warn hard (no engine-strict .npmrc in dashboard/ or tests/). Separately, `packages:` lacks python3-psutil although scripts/build-status.py (called by lake-build.sh:92,95 with `|| true`) imports psutil, so build telemetry is silently dropped in CI. Fix: add a manifest task that installs Node >=22 (official tarball or nodesource) before the verify task — or pass PUPPETEER/wrangler-free smoke flags in CI — and add python3-psutil; document the Node floor in docs/REPRODUCIBILITY.md (currently 'Node.js/npm' with no version).

**Impact:** Without this the paid-account decision in QA-11 buys a red job: the manifest as committed is not a working CI definition, and the REPRODUCIBILITY.md claim that '.build.yml runs this same command' would fail at step 'dashboard-smoke' or 'glossary-readers'. Fixing it is a prerequisite for any hosted receipt.

**Risk:** Low: manifest-only change plus a doc line; the Node install task adds ~1 minute per job. Residual: SourceHut VM RAM/time limits are undocumented, so even a correct manifest may hit resource limits during the Lean build/replay.

**Governance:** Editing the CI manifest and REPRODUCIBILITY.md is infrastructure tooling (s837 blanket L2). Actually enabling/paying for the job remains L3/L4 (see QA-11).

**Prior art:** DIRECTIVES.md:25-27 (s920 approval of clean-checkout CI); docs/REPRODUCIBILITY.md 'Hosting status at introduction' (2026-10-06, paid-account rejection); META/coordination-c6-hydrogen-2026-10-11/verification/README.md confirms the smoke passed locally only with Node where wrangler 4.85/4.94 runs. No proposal covers the Node-version mismatch.

**Evidence:** .build.yml packages list (nodejs, npm, python3-yaml, no psutil). packages.debian.org/trixie/nodejs -> 20.19.2+dfsg-1+deb13u3. dashboard/node_modules/wrangler/bin/wrangler.js:5 `const MIN_NODE_VERSION = "22.0.0"`, :12-16 exits with 'Wrangler requires at least Node.js v22.0.0'. dashboard/node_modules/wrangler/package.json engines {node: '>=22.0.0'}. tests/dashboard-smoke.js:44 (`--skip-server` flag), :115-122 starts wrangler dev by default; scripts/verify-checkout.py:96 passes no flags. tests/glossary-tooltips-pages.mjs:28. `git ls-files .npmrc dashboard/.npmrc tests/.npmrc` -> none. scripts/lake-build.sh:92,95; scripts/build-status.py:4 `import psutil`. docs/REPRODUCIBILITY.md:0 mentions of psutil. (elan 3.1.1-6 does exist in trixie — that package line is fine.)

**Verifier checks:** Read .build.yml in full (image debian/trixie; packages elan git make gcc g++ curl zstd ripgrep python3 python3-yaml nodejs npm chromium; no python3-psutil; single `verify` task running scripts/verify-checkout.py; ENVCHECK_WORKERS=1, ENVCHECK_TIMEOUT=3600, PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium). packages.debian.org JSON (prior fetch): trixie nodejs 20.19.2+dfsg-1+deb13u2 (deb13u3 in proposed-updates). dashboard/node_modules/wrangler/package.json: version 4.94.0, engines node >=22.0.0; bin/wrangler.js:5 MIN_NODE_VERSION='22.0.0', :12-21 prints 'Wrangler requires at least Node.js v22.0.0' and sets exitCode 1. tests/dashboard-smoke.js:44 (--skip-server), :124 needLocalServer = !skipServer && urlFlagIdx === -1; verify-checkout.py:96 passes no flags. Makefile:810-817 glossary-test runs tests/glossary-tooltips-pages.mjs, whose line 28 spawns dashboard/node_modules/wrangler/bin/wrangler.js dev. `git ls-files .npmrc dashboard/.npmrc tests/.npmrc` empty. scripts/lake-build.sh:92,95 call build-status.py with `|| true`; scripts/build-status.py:4 `import psutil`. docs/REPRODUCIBILITY.md:13-14 says 'Node.js/npm' with no version, 0 psutil mentions; :60-66 hosting status.

**Prior art found by verifier:** DIRECTIVES.md:24-29 (s920 approval of clean-checkout CI); docs/REPRODUCIBILITY.md 'Hosting status at introduction' (2026-10-06 paid-account rejection); META/coordination-c6-hydrogen-2026-10-11/verification/baseline-report.md records the smoke passing locally with Wrangler 4.85/4.94 under a Node that satisfies the floor; no proposal in .proposals.json mentions the Node version mismatch or psutil.
</details>

### QA-8 — Core lifecycle tooling with zero tests: sorry-db-guard.sh, _sorry_classify.py and two uncovered detectors

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action add

**Verified:** sorry-db-guard.sh and _sorry_classify.py have zero tests and no --self-test; detect-prose-restriction.py and detect-witness-depth.py lack corpus/self-test (witness-depth runs from end-session.sh, not INTEGRITY_CHECKS); add the fixture tests.

**Corrections:** detect-witness-depth.py is NOT in INTEGRITY_CHECKS; it is a standalone Makefile target (:1340) and is run by end-session.sh:488, so the sentence '(the latter is in INTEGRITY_CHECKS as witness-depth)' is wrong. The sorry-db-guard defects were fixed after the two approved proposals (guard header :13-19 records the repair; prop-2026-08-05-003 says it had reproduced four times), so the proposed test pins an already-fixed behaviour rather than an open bug. Coverage counts (0/0/0/1/1, 61 self-tests, 28 detectors, two uncovered) all reproduce.

**Assessment:** Worthwhile and additive: a fixture-repo regression for sorry-db-guard.sh asserting proof_kind preservation across the scan+classify sequence and the exact advice text, a golden-file test for _sorry_classify.py over tests/honesty-fraud-corpus (review the golden once against the documented taxonomy so current behaviour is not blessed blindly), and corpus fixtures or --self-test for the two detectors. Wire into make test (and the guard test into INTEGRITY_CHECKS only after the three-clean-runs rule). Must not change any count definition (L3).

<details><summary>Investigator detail</summary>

**Description:** The honest-count detectors are well covered (10 detector scripts against a 22-fixture planted-fraud corpus; 61 scripts carry --self-test), but the tooling that writes or protects the count has no regression tests: scripts/sorry-db-guard.sh (pre-commit guard) has 0 references in tests/ even though two approved proposals record that its advised fix erased all 26 permanent-by-design proof_kind tags; scripts/_sorry_classify.py (imported by 11 scripts, the classifier behind 'genuine/axiom-discharged/specified') has 0 direct tests; scripts/repo_state.py and scripts/journal_utils.py are exercised only indirectly (1 reference each); scripts/check-bound-widening.py is covered only via scripts/test-bound-widening.sh (good). Two detectors have neither a --self-test nor a corpus entry: detect-prose-restriction.py and detect-witness-depth.py (the latter is in INTEGRITY_CHECKS as witness-depth). Recommendation: a fixture-repo regression for sorry-db-guard.sh asserting proof_kind preservation and the exact advice text; a golden-file test for _sorry_classify.py over tests/honesty-fraud-corpus; add CORPUS fixtures or --self-test for the two detectors; wire all into `make test`.

**Impact:** Protects the public honest-count taxonomy at its weakest link: a guard that already destroyed permanent-admission tags twice and a classifier with no golden tests. Also closes the only two detector gaps in an otherwise well-tested honesty suite.

**Risk:** Low: additive tests; the main risk is encoding current (possibly wrong) classifier behaviour as golden — review the golden file against the documented taxonomy once.

**Governance:** Adding tests is L1 ('add a lemma/small doc' analogue) but the proposal touches the honest-count machinery and adds Makefile wiring, so file as L2; it must not change any count definition (that would be L3).

**Prior art:** prop-2026-08-02-005, prop-2026-08-03-001 (approved; the defects these tests would pin); tests/honesty-fraud-corpus/README.md ('Adding a new fraud class' procedure); scripts/test-honesty-detectors.py docstring ('This is the gate that protects every other honesty claim').

**Evidence:** `git grep -l -F <name> -- tests | wc -l`: sorry-db-guard 0, _sorry_classify 0, check-bound-widening 0 (direct), repo_state 1, journal_utils 1, coordination.py 2, mandatory_docs 2. `grep -c -- --self-test` over scripts/*.py scripts/*.sh -> 61 files. scripts/test-honesty-detectors.py CORPUS manifest 'script' entries: detect-axiom-discharge, detect-conditional-form, detect-degenerate-witness, detect-exfalso-vacuous, detect-totalised-operator-axiom, detect-unused-hypothesis, detect-vacuous, lint-name-claim, tautology-audit, trust-factor. `git ls-files 'scripts/detect-*.py'` -> 28; without self-test or corpus: detect-prose-restriction.py (0 Makefile refs), detect-witness-depth.py (1 Makefile ref). .proposals.json prop-2026-08-02-005 and prop-2026-08-03-001 (both approved): 'advised fix silently erases all 26 permanent-by-design tags'. _sorry_classify import count: 11 (import scan in notes.md).

**Verifier checks:** `git grep -l -F` in tests/: sorry-db-guard 0, _sorry_classify 0, check-bound-widening 0, repo_state 1, journal_utils 1. grep for --self-test in scripts/sorry-db-guard.sh and scripts/_sorry_classify.py: none. `git grep -l -F -- --self-test -- 'scripts/*.py' 'scripts/*.sh'` = 61. `git ls-files 'scripts/detect-*.py'` = 28; 9 lack --self-test, 7 of which are in scripts/test-honesty-detectors.py's corpus list, leaving detect-prose-restriction.py and detect-witness-depth.py. Makefile:386 INTEGRITY_CHECKS (49 targets) does not contain witness-depth; Makefile:1340 defines a standalone witness-depth target; scripts/end-session.sh:488 runs detect-witness-depth.py --summary. prop-2026-08-02-005 and prop-2026-08-03-001 both approved 2026-08-07 ('Bundle A'); scripts/sorry-db-guard.sh:13-19 now documents both defects (the fix landed). _sorry_classify imported by 11 scripts.

**Prior art found by verifier:** prop-2026-08-02-005 and prop-2026-08-03-001 (approved 2026-08-07, executed — guard header documents the fix); prop-2026-08-05-003 notes the guard defect reproduced four times; tests/honesty-fraud-corpus/README.md 'Adding a new fraud class'; scripts/test-honesty-detectors.py docstring; AUTONOMY.md invariant 2 (permanent admissions) is what these tests protect.
</details>

### PROCESS-05 — Remove the inert .hyperresearch PreToolUse hook (138 ms per Glob/Grep/WebSearch/WebFetch, zero effect)

**Verdict:** confirmed · **impact** 2 (orig 3) · **level** L1 (orig L1) · effort S · action remove

**Verified:** Confirmed: .hyperresearch/hook.js runs node (80-140 ms) on every Glob/Grep/WebSearch/WebFetch, writes 654 B to stderr and exits 0, which Claude never sees; binary and vault absent here. Remove the matcher from both configs (L1).

**Corrections:** Per-call cost on this run was ~80 ms, not 138 ms (machine load differs); the ordering (slowest hook in the stack) holds. Whether legion still uses the hyperresearch vault is unverifiable from this Mac.

**Assessment:** Removing the matcher block from both hook configs is a provably no-op-removing L1 hygiene change; if legion still has a vault, the conditional additionalContext variant preserves intent. Leave .hyperresearch/config.toml and the Makefile research targets to the owner.

<details><summary>Investigator detail</summary>

**Description:** .hyperresearch/hook.js runs node on every Glob, Grep, WebSearch and WebFetch call, finds the .hyperresearch directory, and prints a multi-line instruction block to stderr telling the agent to use /home/mischa/projects/PhysProof/.venv/bin/hyperresearch. It exits 0, and Claude Code shows stderr to the model only on exit 2, so the text never reaches the agent. On this machine the binary, the research/ vault and the SQLite index are all absent; the hook's last change was 2026-05-13. Remove the matcher block from .claude/settings.json and .codex/hooks.json. If hyperresearch is still used on legion, replace the hook with one that returns `{"hookSpecificOutput":{"additionalContext":...}}` only when the vault actually has notes, so the advice is both delivered and conditional.

**Impact:** Removes one node spawn per search/fetch call (the slowest hook in the stack) and a misleading Linux-path reference from the satellite configuration.

**Risk:** If legion relies on the vault, removing the hook drops a (currently invisible) reminder; the conditional additionalContext variant preserves intent.

**Governance:** Removing a hook that provably does nothing is an L0/L1 hygiene fix; keep .hyperresearch/config.toml and the Makefile `research` target decision to the owner (open question).

**Prior art:** Makefile:30 comment notes a root research/ directory once made `make research` a silent no-op (hyperresearch tooling); 55 META files mention hyperresearch (sub-orchestrator era). No proposal or directive covers the hook.

**Evidence:** .hyperresearch/hook.js:9 HPR='/home/mischa/...'; :38 process.stderr.write; no exit code set (0). Timing 137.6 ms/call vs node noop 60.9 ms. command -v hyperresearch -> MISSING; ls research -> No such file; .hyperresearch/ has config.toml, hook.js, templates/ only (no hyperresearch.db). git log -1 -- .hyperresearch/hook.js -> f358db768 2026-05-13. Sample session: 8 WebSearch + 5 WebFetch (Grep/Glob 0 because Bash is used instead) -> ~1.8 s wasted; a grep-heavy session with 100 Grep/Glob calls wastes ~14 s.

**Verifier checks:** Read .hyperresearch/hook.js: :9 HPR='/home/mischa/projects/PhysProof/.venv/bin/hyperresearch', :38 process.stderr.write, no exit code set. Ran it with synthetic stdin: rc=0, stdout 0 bytes, stderr 654 bytes. Claude Code hooks reference (code.claude.com/docs/en/hooks, fetched): 'Claude never sees stderr from a hook that exits 0'; PreToolUse stdout goes to the debug log only; additionalContext via hookSpecificOutput is supported on PreToolUse. Both .claude/settings.json and .codex/hooks.json carry the Glob|Grep|WebSearch|WebFetch matcher. `command -v hyperresearch` missing, .venv/bin/hyperresearch absent, no research/ dir, .hyperresearch holds config.toml/hook.js/templates only (no hyperresearch.db); `git log -1 -- .hyperresearch/hook.js` -> f358db768 2026-05-13. .gitignore:5-12 and Makefile:30 document the s449 tooling; 56 META/JOURNAL files mention it. Timing here: 80 ms per call (node noop 100 ms on this run; investigator 138/61).

**Prior art found by verifier:** Makefile:28-33 (.PHONY note on the research/ directory); .gitignore:5-12 (hyperresearch installed s449); no proposal or directive covers the hook.
</details>

### PROCESS-07 — Delete the unreferenced .codex/hooks/ duplicate and give Codex the same PLG gate

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action remove

**Verified:** Corrected: .codex/hooks.json points at .claude/hooks/*, but .codex/hooks/auto-emit-build.sh is now the ONLY tracked copy of that hook (the .claude copy is gitignored and was edited today); fix its home before deleting the duplicates (L2).

**Corrections:** The trees are no longer byte-identical: the gitignored .claude/hooks/auto-emit-build.sh was edited locally at 08:34 today while the tracked .codex/hooks/auto-emit-build.sh keeps the old loose matcher. More importantly, .codex/hooks/auto-emit-build.sh is the ONLY tracked copy of that hook anywhere in the repo, so deleting .codex/hooks/ would remove the one version-controlled source of a hook that .claude/settings.json invokes on every Bash call.

**Assessment:** Delete the six true duplicates only after deciding the tracked home of auto-emit-build.sh (e.g. un-ignore .claude/hooks/auto-emit-build.sh or keep .codex/hooks/auto-emit-build.sh as the source and point settings.json at it). Adding plg-emit-guard.sh to Codex's PreToolUse list is reasonable and intended behaviour. L2 cross-tool tooling change; record in the journal/COORDINATION doc.

<details><summary>Investigator detail</summary>

**Description:** .codex/hooks.json points all seven commands at .claude/hooks/*, never at .codex/hooks/, yet .codex/hooks/ holds seven tracked byte-identical copies (minus plg-emit-guard.sh). The copies are a drift hazard with no function (they were created when the Codex CLI appeared on 2026-09-19 and have since been kept in sync by hand across three commits). Remove the directory; optionally add plg-emit-guard.sh to Codex's PreToolUse Bash list so Codex emits are held to the same Plain-Language-Gloss rule.

**Impact:** Removes 7 files (~20 KB) and a manual-sync obligation; closes the gap where Codex sessions can emit glossless events that the Claude side blocks.

**Risk:** If a Codex build ever resolved hooks relative to .codex/, the json would need updating - today it does not. Adding the PLG guard to Codex changes Codex's behaviour on emit commands (intended).

**Governance:** Deleting tracked files and editing a Codex hook config are tooling changes (s837 L2); trivial but cross-tool, so note it in the journal and the COORDINATION doc if Codex seats are active.

**Prior art:** docs/COORDINATION.md (Codex works via worktrees here); memory mac-satellite-session-gotchas.md 2026-09-19 note; commit a90278ccb (2026-09-25) added plg-emit-guard only to .claude/settings.json.

**Evidence:** diff -rq .claude/hooks .codex/hooks -> 'Only in .claude/hooks: plg-emit-guard.sh'; grep -c '\.codex/hooks/' .codex/hooks.json -> 0, grep -c '\.claude/hooks/' -> 7; git ls-files .codex -> hooks.json + 7 hook files; git log -- .codex/hooks shows 5 sync commits (2026-09-22 .. 2026-10-11). Memory note (s906) records the directory appearing untracked on 2026-09-19 with the Codex CLI.

**Verifier checks:** `cat .codex/hooks.json`: every command points at .claude/hooks/* or .hyperresearch/hook.js (zero references to .codex/hooks/). `git ls-files .codex` -> hooks.json + 7 scripts; `git log -- .codex/hooks` -> 5 commits 2026-09-22..2026-10-11. `diff -rq .claude/hooks .codex/hooks` now reports: auto-emit-build.sh DIFFERS, and plg-emit-guard.sh only in .claude/hooks. `git check-ignore -v .claude/hooks/auto-emit-build.sh` -> .gitignore:61 `.claude/`; `git ls-files .claude/hooks` lists 7 tracked hooks but NOT auto-emit-build.sh. .claude/hooks/auto-emit-build.sh mtime 08:34 today (tightened matcher); .codex/hooks/auto-emit-build.sh:36-45 keeps the loose `*"lake build"*` substring match.

**Prior art found by verifier:** commit a90278ccb (plg-emit-guard added to .claude/settings.json only); memory mac-satellite-session-gotchas.md (2026-09-19 .codex appearance); META/coordination-c6-hydrogen-2026-10-11 clone fingerprints list the .codex/hooks files; docs/COORDINATION.md.
</details>

### TOOLING-07 — Hook plumbing hygiene: 7 dead .codex/hooks copies, a blanket .gitignore on .claude/ that hides tracked hooks, no set -u in any hook, and 3-5 processes per tool call

**Verdict:** confirmed · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: 7 .codex/hooks copies are unreferenced duplicates, .gitignore:61 hides .claude/ so auto-emit-build.sh is tracked only under .codex, and no hook sets -u; fix .gitignore and track the .claude copy before removing the duplicates (L2).

**Corrections:** All central facts hold. Additions: .codex/hooks already differs in membership (it lacks plg-emit-guard.sh); .codex/hooks/auto-emit-build.sh is currently the ONLY tracked copy of that hook, so the .gitignore fix and `git add .claude/hooks/auto-emit-build.sh` must land before the .codex copies are deleted; tests/test-prune-worktrees-safety.py:192 asserts the two prune-worktrees.sh copies are byte-identical, so that test must be rewritten rather than 'kept as the sync guard'; the 100-250 ms per-call latency is an unmeasured estimate (hooks were not executed).

**Assessment:** Correct direction at L2 (s837 infra blanket): narrow .gitignore:61 to `.claude/*` with negations, track the .claude auto-emit-build.sh, then delete or symlink the .codex copies and update the byte-equality test; add `set -u` carefully (hooks read optional env vars). Merging the two PreToolUse Bash guards is optional polish. Impact lowered to 2: hygiene and drift risk, no current functional loss beyond the fresh-clone no-op already documented.

<details><summary>Investigator detail</summary>

**Description:** .codex/hooks.json points every hook at .claude/hooks/*, so the 7 tracked files in .codex/hooks/ (6 byte-identical to .claude/hooks + auto-emit-build.sh) are referenced by nothing but tests/test-prune-worktrees-safety.py:19 and have drifted in commit history (5 commits vs 21). .gitignore:61 ignores `.claude/` wholesale while 25 .claude files are tracked (force-added), so new hooks are silently untracked — .claude/hooks/auto-emit-build.sh is named by both hook configs yet untracked (git check-ignore -> .gitignore:61), which is why s903 reconstructed it under .codex/hooks. All 12 hook scripts lack `set -u`/pipefail; scripts/sorry-db-guard.sh (168 lines, pre-commit staleness check) and .claude/hooks/sorry-db-guard.sh (78 lines, PreToolUse 'done without build' guard) share a name but not a purpose. Every Bash tool call runs three hook scripts, each resolving the repo with `git rev-parse ... | xargs dirname` when CLAUDE_PROJECT_DIR is unset, plus jq (2-3 calls) and python3 (plg-emit-guard.sh); every Glob/Grep/WebFetch spawns node for .hyperresearch/hook.js. Fixes: delete .codex/hooks/* (or make them symlinks) and keep the test as the sync guard; replace `.claude/` with `.claude/*` + `!.claude/hooks/ !.claude/settings.json !.claude/skills/ !.claude/package.json !.claude/sessions/`; `git add .claude/hooks/auto-emit-build.sh`; merge the two PreToolUse Bash guards into one script that greps the command string before spawning jq/python3; rename one sorry-db-guard.

**Impact:** Removes 7 files of silent drift risk, makes fresh clones get the same hooks as legion, and trims per-tool-call latency (estimate 100-250 ms per Bash call across 3 hooks; not measured because hooks were not executed). Also closes the trap that made s903 reconstruct a hook by hand.

**Risk:** Changing .gitignore scope can surface other untracked .claude files (sessions/, gsd-file-manifest.json is already individually ignored); review `git status` after the change. Merging guards must preserve each guard's exit-2 blocking semantics.

**Governance:** Hook/config changes are infrastructure covered by the s837 blanket L2; deleting the .codex copies is a 7-file removal with a clear duplication justification. The .gitignore edit is configuration (L1).

**Prior art:** .codex/hooks/auto-emit-build.sh header (s903 satellite reconstruction; cites META/comprehensive-audit-2026-06-10-findings.json finding on the .claude tracked/untracked split); tests/test-prune-worktrees-safety.py HOOK_PATHS; memory note mac-satellite-session-gotchas (gitignored auto-emit-build hook fixed s903).

**Evidence:** .codex/hooks.json lines 9,20,31,42,53,65,77,83 all reference .claude/hooks/...; `cmp` of 6 pairs identical; `git grep -l '.codex/hooks/'` -> only META (37) + tests/test-prune-worktrees-safety.py; git log counts 5 vs 21; .gitignore:61 `.claude/`; `git check-ignore -v .claude/hooks/auto-emit-build.sh` -> .gitignore:61; git ls-files .claude | wc -l -> 25; .codex/hooks/auto-emit-build.sh:6-11 header text; set -euo audit: 16 shell files with no `set -e/-u`, all 12 hook scripts among them; .claude/settings.json hook matrix; per-hook spawn counts (sorry-db-guard.sh jq 2 git 1; plg-emit-guard.sh python3 1 jq 1; auto-emit-build.sh jq 3 git 1; cognitive-nudge.sh python3 1 git 2 jq 2).

**Verifier checks:** Parsed .claude/settings.json hook matrix and .codex/hooks.json (all 8 commands point at .claude/hooks/ or .hyperresearch); cmp of the 7 .codex/hooks files (identical); `git ls-files .claude` (25: 2 root, 7 hooks, 14 sessions, 2 skills); `git check-ignore -v .claude/hooks/auto-emit-build.sh` -> .gitignore:61 `.claude/`; grep for `set -e/-u` in all 13 hook scripts (0); `git log` counts 5 vs 21; references to .codex/hooks outside META (tests/test-prune-worktrees-safety.py:19,192; tests/test-gitleaks-config.py); wc of the two sorry-db-guard.sh (168 vs 78); static jq/python3/git spawn counts per hook.

**Prior art found by verifier:** .codex/hooks/auto-emit-build.sh header (s903 satellite reconstruction citing the 2026-06-10 audit finding on the .claude tracked/untracked split); tests/test-prune-worktrees-safety.py HOOK_PATHS; PROCESS-03 (hook portability) and TOOLING-01/-08 touch the same files — one hooks PR could cover all.
</details>

### PROCESS-12 — Consolidate the two PreToolUse Bash hooks into one dispatcher that reads stdin once

**Verdict:** confirmed · **impact** 1 (orig 1) · **level** L1 (orig L1) · effort S · action change

**Verified:** Confirmed: two PreToolUse Bash hooks each spawn bash+jq per call (measured 13 + 12 ms here); a single dispatcher saves ~10-20 ms and two processes per call. Low value; fold into the hook-hygiene commit (L1).

**Corrections:** Measured per-call cost here is ~25 ms for both hooks combined (investigator ~37 ms); the merge would save roughly 10-20 ms and two process spawns per Bash call, i.e. a few seconds per session.

**Assessment:** Harmless L0/L1 refactor with no behaviour change if block messages, fail-open semantics and the --self-test are preserved; value is housekeeping (one place for the portable stat helper). Fold into the same hook-hygiene commit as PROCESS-04/05 rather than doing it alone.

<details><summary>Investigator detail</summary>

**Description:** Every Bash tool call runs two separate PreToolUse hook processes (sorry-db-guard.sh, plg-emit-guard.sh), each spawning bash + jq to parse the same JSON, plus the PostToolUse auto-emit hook: ~57 ms and 6 hook processes (9 with the settings.json wrapper shells) per call, ~1,000 processes in a 143-Bash-call session. A single `bash-guards.sh` that parses stdin once and dispatches to the two checks (and, when restored, the auto-emit logic) halves the spawn count and keeps the block messages identical. Latency gain is small (~20 ms/call); the value is fewer moving parts and one place to add the portable stat helper and self-tests.

**Impact:** Cosmetic latency (~3 s per session) but removes ~400 process spawns per session and gives the hooks one tested entry point.

**Risk:** A single dispatcher is a single point of failure for both gates; keep fail-open semantics (exit 0 on parse error) and the existing --self-test.

**Governance:** Refactor within the hooks directory, no behaviour change: L0/L1.

**Prior art:** plg-emit-guard.sh --self-test pattern (a90278ccb); settings.json s903 `[ -f "$h" ]` wrapper fix (a7187cf49).

**Evidence:** Timings: sorry-db-guard 21.1 ms, plg-emit-guard 16.1 ms, auto-emit-build 19.5 ms; bash noop 9.0 ms, jq noop 16.7 ms; .claude/settings.json PreToolUse Bash has two command entries; sample transcript 143 Bash calls.

**Verifier checks:** .claude/settings.json PreToolUse Bash has two command entries (sorry-db-guard.sh, plg-emit-guard.sh), each `bash ... | jq`. Read plg-emit-guard.sh (python runs only when the command mentions emit.sh). Timed with synthetic stdin (5 runs): sorry-db-guard 13.0 ms, plg-emit-guard 11.8 ms, bash noop 5.9 ms, jq noop 6.9 ms (investigator 21.1/16.1/9.0/16.7).

**Prior art found by verifier:** plg-emit-guard.sh --self-test pattern (a90278ccb); settings.json s903 `[ -f "$h" ]` wrapper fix (a7187cf49).
</details>

### PROCESS-10 — Move the sorry-db consistency rebuild from every worker commit to the integrator/close-out gate

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: pre-commit runs scripts/sorry-db-guard.sh on every commit; with staged .lean and no staged .sorry-db it rewrites/restores .sorry-db via a 719-file scan and only WARNs. Move it to the close-out/integrator gate (L2).

**Corrections:** Scan scope is PhysProof/ (719 tracked .lean files), matching '~730'. The guard rewrites the working-tree .sorry-db in place and restores it from a snapshot (an interrupted commit can leave the restore pending), which supports moving it off every worker commit.

**Assessment:** Moving the diagnosis-only rebuild to the close-out/integrator gate (or an mtime/staged-path pre-check) removes repeated full scans from worker commits without weakening any blocking gate (the guard only warns today; end-session Phase A rebuilds authoritatively). L2 git-hook tooling; keep gitleaks and bound-widening on every commit.

<details><summary>Investigator detail</summary>

**Description:** Pre-commit runs six gates; gitleaks (129 ms empty index) and bound-widening (early exit without Validation changes) are cheap and belong on every commit. scripts/sorry-db-guard.sh, however, rebuilds .sorry-db via sorry-scan.sh on a snapshot whenever a .lean file is staged without .sorry-db (full-tree scan of ~730 files) and only WARNs by default (STRICT=1 to block) - a diagnosis that end-session Phase A already performs authoritatively before the close-out commit, and that the integrator contract (docs/COORDINATION.md) can own. With ~30 commits/day and workers committing in worktrees, the per-commit rebuild is repeated work with no enforcement. The dashboard `npm run build` gate is also a candidate for integrator-only, but it is cheap and prevents blank-page deploys, so keep it. Recommended: make sorry-db-guard a close-out/integrator check (run when JOURNAL/session-NNN.md is staged, like the other two close-out guards) or gate it on a cheap mtime comparison (.sorry-db newer than every staged .lean) instead of a rebuild.

**Impact:** Removes a full-tree scan from most worker commits (seconds each, dozens of times a day across seats) without weakening the gate that actually blocks (end-session/integrator).

**Risk:** A worker can commit a .lean change with a stale .sorry-db and not be warned until close-out; that is already the effective state (WARN-only) and the integrator rebuild catches it.

**Governance:** Git-hook/tooling change (s837 L2); does not alter any count, only where the consistency check runs. Keep gitleaks and bound-widening on every commit per AUTONOMY.md invariant 4 (run hooks on every commit).

**Prior art:** QW-11 (s469) introduced the guard; prop-2026-08-02-005 + prop-2026-08-03-001 (approved) made it diagnosis-only; .githooks/README.md documents the six gates; docs/COORDINATION.md names the integrator as the verification point; META/comprehensive-audit-2026-06-10 #20 (hooks tracked in .githooks).

**Evidence:** .githooks/pre-commit:55-62 (guard runs on every commit with staged .lean); scripts/sorry-db-guard.sh:25-31 behaviour table (rebuild on snapshot, WARN default), :154 'bash scripts/sorry-scan.sh && python3 scripts/classify-proof-kind.py'; end-session.sh Phase A '1. Sorry scan ... ALWAYS run (update DBs)'; git rev-list --count --since=30.days HEAD -> 902; gitleaks timing 129 ms; check-bound-widening.py:405 only Validation/*.lean paths differing between base and target.

**Verifier checks:** .githooks/pre-commit:54-61 runs scripts/sorry-db-guard.sh on every commit (core.hooksPath=.githooks). scripts/sorry-db-guard.sh:25-31 behaviour table (no-op without staged .lean; WARN unless STRICT=1), :100-107 snapshots .sorry-db and restores via trap, :110 runs sorry-scan.sh (python glob over PhysProof/**/*.lean; 719 tracked PhysProof .lean files), :145-160 warning text. `git rev-list --count --since=30.days HEAD` = 902. Prior proposals prop-2026-08-02-005 and prop-2026-08-03-001 approved L2.

**Prior art found by verifier:** QW-11 (s469) guard; prop-2026-08-02-005 and prop-2026-08-03-001 (approved L2, diagnosis-only rewrite); .githooks/README.md; docs/COORDINATION.md integrator verification; META/comprehensive-audit-2026-06-10 #20.
</details>

### DOCS-04 — The papers-index skill Claude Code actually loads (.claude/skills) has drifted from the canonical .agents copy; make one source and test parity

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L1 (orig L1) · effort S · action change

**Verified:** .claude/skills/papers-index has 16 of the .agents copy's 19 papers and stale validation-as-proof text (gap noted in PROJECT-CONTEXT.md:75-77). Claude Code docs confirm symlinked project skills load: symlink to .agents + add a parity test (L1).

**Corrections:** Entry counts are 19 vs 16 (investigator: 18 vs 15). The drift is already documented, not silent: docs/PROJECT-CONTEXT.md:75-77 says the three October papers are 'so far only in its .agents/skills/ copy'. Claude Code's documentation confirms project skill directories may be symlinks, so the symlink option is viable (the finding left it unverified); the docs list .claude/skills locations only and never .agents/skills, so the .claude entry must remain (as a symlink or synced copy).

**Assessment:** Correct and cheap: symlink .claude/skills/papers-index → ../../.agents/skills/papers-index (or a generator) plus a parity test modelled on tests/test-prune-worktrees-safety.py:19; preserve the newer .agents content. Also repoint COWORK-PROJECT-INSTRUCTIONS.md:23 and paper-manifests.py:45 to the canonical path. L1 is right.

<details><summary>Investigator detail</summary>

**Description:** scripts/mandatory_docs.py:38 routes `.agents/skills/papers-index/SKILL.md` (57,175 B) as the canonical papers manual, and AGENTS.md:147 says to invoke the skill before Papers/ work — but Claude Code loads `.claude/skills/papers-index/SKILL.md` (54,074 B), which is missing the compassionate-intelligence, heritable-whole and materials-technology entries, carries the pre-audit validation-as-proof description ('figures refreshed June 2026, session 613' vs the s926 rewrite), and says 'Moved verbatim out of the root CLAUDE.md' instead of AGENTS.md. This session's own skill listing shows the stale text (no 'heritable-whole'). Fix: keep `.agents/skills/` canonical and make `.claude/skills/papers-index` a symlink (if Claude Code follows symlinked skill dirs) or add a parity test that fails when the copies differ, as tests/test-prune-worktrees-safety.py:19 already does for the two hook paths. The proof-session-end skill copies are currently identical; the same test protects them.

**Impact:** Claude sessions working under Papers/ are briefed on 15 of 18 papers and a superseded description of a published paper — a correctness risk for paper citations and headline claims, not a token saving.

**Risk:** Whether Claude Code resolves a symlinked skill directory is unverified here; if not, use a generator (`scripts/sync-skills.py`) plus the parity test. Any fix must preserve the .agents copy's newer content, not the .claude one.

**Governance:** Fixing a stale duplicate of an existing doc and adding a test is L1 (fix within existing surfaces, no lifecycle wiring). A new sync script called from lifecycle would be L2.

**Prior art:** tests/test-prune-worktrees-safety.py:19 (HOOK_PATHS parity for .claude/.codex hooks); AGENTS.md:147 (invoke papers-index before Papers/ work); .agents/skills/papers-index/SKILL.md:16 ('Moved verbatim out of the root AGENTS.md'). No proposal in .proposals.json covers skill-copy parity.

**Evidence:** `cmp .agents/skills/papers-index/SKILL.md .claude/skills/papers-index/SKILL.md` → differ at byte 377, line 8; `diff` shows the .claude copy lacks lines 60-63 (compassionate-intelligence, heritable-whole) and 93-94 (materials-technology) and has the older validation-as-proof and objectivity-geometry (V1.1 vs V1.2) paragraphs; `git log -4` on each: both last touched by 2bb83f7fc (2026-10-11), the .agents copy additionally by codex merges f4adf914f/008f5e599 (2026-10-10). scripts/mandatory_docs.py:38 `"papers": [".agents/skills/papers-index/SKILL.md", ...]`; docs/COWORK-PROJECT-INSTRUCTIONS.md:23 points Cowork at the .claude copy.

**Verifier checks:** diff .agents/skills/papers-index/SKILL.md .claude/skills/papers-index/SKILL.md: .claude copy lacks compassionate-intelligence and heritable-whole (L60-63) and materials-technology (L93-94), has the older validation-as-proof paragraph ('figures refreshed June 2026, session 613' vs the s926 audited rewrite) and objectivity-geometry V1.1 (vs V1.2), frontmatter L8 lacks heritable-whole, L16 says 'root CLAUDE.md' vs 'root AGENTS.md'. Counted `- **[Papers/` entries: .agents 19, .claude 16. Sizes 57,175 vs 54,074 B. git log: both last touched 2bb83f7fc (2026-10-11); .agents also f4adf914f/008f5e599 (2026-10-10 codex merges). This session's own skill listing matches the .claude text (no heritable-whole). mandatory_docs.py:38 routes the .agents copy; docs/COWORK-PROJECT-INSTRUCTIONS.md:23 and scripts/paper-manifests.py:45 name the .claude copy; AGENTS.md:147 'Invoke the papers-index skill before working under Papers/'. proof-session-end copies cmp identical. No sync script in scripts/. WebFetch code.claude.com/docs/en/skills: 'a <skill-name> entry in the enterprise, personal, or project location can be a symlink to a directory elsewhere on disk ... loads the skill once'.

**Prior art found by verifier:** docs/PROJECT-CONTEXT.md:75-77 (records the .agents-only papers); tests/test-prune-worktrees-safety.py:19 HOOK_PATHS parity pattern; mandatory_docs.py:38 canonical path; .agents/skills/papers-index/SKILL.md:16 'Moved verbatim out of the root AGENTS.md'. No proposal in .proposals.json covers skill-copy parity.
</details>

### DOCS-05 — README.md tells newcomers to push to Forgejo, run the uninstalled OTS autopilot, and build with an adjacent Lean-QuantumInfo clone and raw `lake build`

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L1 (orig L1) · effort S · action change

**Verified:** README.md:453/459/511-519 still say push to Forgejo, run make ots-start (uninstalled 2026-05-29) and raw lake build with an adjacent Timeroot clone (lakefile pins the sr.ht fork). Fix prose outside AUTO-STATE markers (L1).

**Corrections:** '## Building' starts at byte 59,652 of 67,897 (87.9%), not 56.8 KB / 84% of a 63.9 KB body. The '~8557 jobs' literal is also stale (current full build 9,036 jobs). The '58 sections' claim compares against 64 total / 45 rendered inline today. The Forgejo wording recurs in scripts/end-session.sh:30,1644-1648, superend-session.sh:804-807, session-loop.sh:241 and backup-offsite.sh:5 (log labels), outside this finding's scope but same root cause.

**Assessment:** Correct and low-risk: replace the Building block with the QUICKSTART recipe (or a pointer), fix L9/L451/L453/L459, keep AUTO-STATE spans untouched and land via the integrator (make end rewrites stamps). No count or statement changes; L1 is right.

<details><summary>Investigator detail</summary>

**Description:** README.md is 67,897 B / 551 lines and its 'Building' section (L511-527) begins 56.8 KB in (84% of the file). That section contradicts the current build contract: it says 'Lean-QuantumInfo must be adjacent (local path dependency)' and clones github.com/Timeroot/Lean-QuantumInfo, while lakefile.toml:21-24 requires quantumInfo by git URL from the sr.ht fork at rev c5b75059d (the s920 decision); it runs raw `lake build (~8557 jobs)` while AGENTS.md:36, CONTRIBUTING.md:29 and docs/QUICKSTART.md:60 all mandate `bash scripts/lake-build.sh`. L453 says `make end` 'commits and pushes to Forgejo' (both remotes are git.sr.ht). L459 describes the OTS autopilot and `make ots-start` as current and links 'the OTS section in CLAUDE.md' — OTS was uninstalled 2026-05-29 (commit 5f10157ad), the Makefile has no such target, CLAUDE.md has no such section; the same line says conventions live in CLAUDE.md (now AGENTS.md). L451 hardcodes '58 ## sections' (the briefing renders 45) and L9's header bar links CLAUDE.md as the primary doc. docs/QUICKSTART.md (9,237 B, updated 2026-10-12, correct recipe) is linked only from CONTRIBUTING.md:129. Proposal: replace the Building block with the QUICKSTART recipe (or a one-line pointer) and move it, plus a 'Build and check one theorem' example (`bash scripts/lake-build.sh PhysProof.Foundations.Awareness.Core` + `#check`), into the first 5 KB next to 'Start with a question'; correct L9/L451/L453/L459; keep the AUTO-STATE table as is.

**Impact:** The public entry point stops contradicting the build contract and the s920 reproducibility decision; a newcomer reaches 'build and check one theorem' in the first screen instead of at 84% of a 68 KB page with a recipe that no longer works as written.

**Risk:** README is regenerated in part by update-doc-state.py (AUTO-STATE markers) — edit only hand-written prose outside the markers; `make end` rewrites CLAUDE.md/README stamps, so land via the integrator.

**Governance:** Documentation accuracy fix with no count or statement change (L1). Public counts stay inside AUTO-STATE markers and are untouched.

**Prior art:** DIRECTIVES.md:19 s789 'documentation-accuracy audit' precedent; docs/REPRODUCIBILITY.md (credential-free checkout); DIRECTIVES.md:23-35 s920 public quantumInfo fork; docs/QUICKSTART.md 'Build it' (L56-67); OPERATIONS.md:214 and :295 rule against hand-written live counts in always-loaded docs.

**Evidence:** README section byte offsets: 'Building' 975 B starting at 56.8 KB of 63.9 KB body; lakefile.toml:21-24 `git = "https://git.sr.ht/~thisness-us/Lean-QuantumInfo"`; `git remote -v` → origin/sourcehut both git@git.sr.ht:~thisness-us/PhysProof-alpha; `grep -i ots Makefile` → 0 targets; `git log -1 -S'ots-start' -- Makefile` → 5f10157ad 2026-05-29 'Uninstall OTS … de-wire all references'; `grep -ci 'OTS\|Tranquil' CLAUDE.md` → 0; README.md:9, :451, :453, :459, :511-519 as quoted; `grep -n QUICKSTART README.md` → none; CONTRIBUTING.md:129 links it. README's 41 session-number references vs AGENTS.md's 5.

**Verifier checks:** Quoted README.md:9 (header bar links CLAUDE.md), :451 ('58 `##` sections', 'shipped session 267', '10 synthesis helpers'), :453 ('commits and pushes to Forgejo'), :459 ('Since session 468 the Operation Tranquil Stallman (OTS) autopilot ... `make ots-start` ... see the OTS section in CLAUDE.md ... Development conventions are in CLAUDE.md'), :511-519 (adjacent clone of github.com/Timeroot/Lean-QuantumInfo, `lake build (~8557 jobs)`). git remote -v: origin and sourcehut both git@git.sr.ht:~thisness-us/PhysProof-alpha. Makefile: no ots target; git log -S'ots-start' → 5f10157ad 2026-05-29 'Uninstall OTS ... de-wire all references'; CLAUDE.md 0 OTS/Tranquil hits. lakefile.toml:21-24 `git = "https://git.sr.ht/~thisness-us/Lean-QuantumInfo"` rev c5b75059d. AGENTS.md:36-37, CONTRIBUTING.md:29, docs/QUICKSTART.md:59-61 mandate `bash scripts/lake-build.sh`. grep QUICKSTART README.md → none; CONTRIBUTING.md:129 links it. .briefing-section-manifest.json: 64 sections / 45 in main file. .last-build-output: 'Build completed successfully (9036 jobs)'. update-doc-state.py:486 lists README.md (AUTO-STATE renderers).

**Prior art found by verifier:** DIRECTIVES.md:19 s789 documentation-accuracy audit; DIRECTIVES.md:23-35 s920 public quantumInfo fork; docs/QUICKSTART.md 'Build it' (L56-61, updated 001cdfbf2 2026-10-12); OPERATIONS.md:214/295 rule against hand-written live counts in always-loaded docs; docs/REPRODUCIBILITY.md.
</details>

### DOCS-10 — Add a docs-reference lint (relative links, `make <target>`, `scripts/<file>`) so the handful of dangling references stop accumulating

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort S · action add

**Verified:** Reproduced: 350 relative links in 93 docs, 1 broken (ROADMAP.md:3 → .planning/); make progress/join-discord/ots-start absent; some 'missing' paths are intentional (AUDIT-PROTOCOL:321, BFF.lean). Add the lint with an allow-list (L1; wiring L2).

**Corrections:** Counts agree within method (350 vs 344 links; 1 broken either way). Some of the 'missing backticked paths' are intentional references (the RPI.lean fabrication example at AUDIT-PROTOCOL.md:321, proposed BFF.lean/BFFBounds.lean, charter Layer files), so the lint needs an allow-list or a warn-only mode for docs/ — as the finding already notes.

**Assessment:** Correct and cheap; tests/test-doc-references.py at L1, wiring into `make integrity`/doc-freshness wave at L2. Fix ROADMAP.md:3, CONTRIBUTING.md:140/143, README.md:459 and the moved FOCKSPACE/Triangle paths in the same change.

<details><summary>Investigator detail</summary>

**Description:** A 60-line check (prototype in scratch analyze_docs.py) over the instruction docs finds today: 1 broken relative link in 344 (ROADMAP.md:3 → `.planning/`), 3 referenced Makefile targets that do not exist (`make ots-start` README.md:459; `make progress` CONTRIBUTING.md:140; `make join-discord` CONTRIBUTING.md:143), and moved/missing backticked paths (`docs/FOCKSPACE-BLUEPRINT.md` → docs/archive/ at docs/ARC-289-299-RETROSPECTIVE.md:30,204; `PhysProof/Foundations/InformationThermodynamics/Triangle.lean` at docs/PROOF-PATTERNS.md:54 and docs/TRIANGLE-PATTERN.md:37,215; `Pregeometry/RPI.lean` at docs/AUDIT-PROTOCOL.md:321; `ItFromBit/BFF.lean`, `BFFBounds.lean` at docs/LIFE-COMPUTATION-SYMBIOGENESIS.md:47,49). Proposal: add tests/test-doc-references.py (allow-listing template paths like `JOURNAL/session-NNN.md`, the YANG-MILLS charter's planned Layer files, and explicitly 'future' docs such as docs/PUBLICATION-LEDGER.md) and run it from the existing `make integrity`/doc-freshness wave; fix the current hits in the same change.

**Impact:** Prevents the drift class that produced the README/CONTRIBUTING stale commands; cheap to run; today's fix list is small.

**Risk:** False positives on intentionally planned paths (YANG-MILLS-CONSTRUCTION.md names 12 Layer files that do not exist yet by design) — needs an allow-list; the test should warn, not block, on `docs/` planned files.

**Governance:** Adding a test file and fixing doc references is L1; wiring it as a new Makefile target or into the integrity wave is L2 (new target / lifecycle-called script), covered by the s837 blanket.

**Prior art:** OPERATIONS.md:253-296 'Doc-freshness enforcement (session 646)' (doc-freshness-guard.sh checks AUTO-STATE staleness, not references); scripts/lint-name-existence.py (docs/AUDIT-PROTOCOL.md:312, name-existence lint for Lean names); docs/SVG-PROTOCOL.md:544 and OPERATIONS.md:59 correctly document the archived generate-session-svg.py.

**Evidence:** scratch analyze_docs.py output (analyze_docs.out): 344 relative links / 1 broken after root-relative fallback; 263 Makefile targets parsed; missing targets and the 26 non-existent backticked paths listed in notes.md §4; `grep -n -E '^(progress|join-discord|ots-start)' Makefile` → none; `ls docs/archive/FOCKSPACE-BLUEPRINT.md` exists.

**Verifier checks:** Wrote and ran my own checker (scratch v-docs/linkcheck.py, python3 -I, read-only) over 93 tracked .md files (root, docs/**, both skill dirs): 350 relative markdown links, 6 site-absolute routes skipped, 1 broken — ROADMAP.md:3 → `.planning/` (directory absent). Makefile: no `progress:`, `join-discord:`, `ots-start:` targets (CONTRIBUTING.md:140/143, README.md:459 reference them). Path checks: docs/FOCKSPACE-BLUEPRINT.md missing (docs/archive/FOCKSPACE-BLUEPRINT.md exists; cited at ARC-289-299-RETROSPECTIVE.md:30,204); PhysProof/Foundations/InformationThermodynamics/Triangle.lean missing (ThermoTriangle.lean and Pregeometry/Triangle.lean exist; cited PROOF-PATTERNS.md:54, TRIANGLE-PATTERN.md:37,51,215); Pregeometry/RPI.lean missing — AUDIT-PROTOCOL.md:321 cites it deliberately as 'a file that has never existed'; ItFromBit/BFF.lean — LIFE-COMPUTATION-SYMBIOGENESIS.md:47 proposes it as 'New'. No existing relative-link lint in scripts/ or tests/ (grep hits unrelated).

**Prior art found by verifier:** OPERATIONS.md:253-296 doc-freshness enforcement (AUTO-STATE staleness only); scripts/lint-name-existence.py (Lean name fabrication lint, AUDIT-PROTOCOL.md:312-321); check-doc-staleness / check-pillar-links check numbers and dashboard prefixes, not relative links.
</details>

### TOOLING-09 — No dependency manifest or static lint gate for 373 scripts; psutil import is unguarded in the build wrapper's telemetry and CI never runs `make test`

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort S · action add

**Verified:** Confirmed inventory (no requirements/lint config, psutil unguarded in build-status.py, CI skips make test) but the psutil loss is telemetry-only and a lint gate would not catch the T01/T08 bug classes; fold into QA-2/QA-3/QA-10 and add lint-scripts (L2).

**Corrections:** All inventory facts hold, but the psutil consequence is narrower than stated: on a host without psutil only .build-status.json/.verified-build-status.json are lost, and their sole reader is emit-sysmetrics.py, which itself hard-requires psutil; verify-checkout.py's CI receipt does not read them, and psutil is installed on this Mac, so the gap is CI/fresh-host only. The impact claim that a compileall/bash -n/shellcheck gate would catch 'the class of bug in TOOLING-01 and TOOLING-08' is wrong: none of those tools flags a missing script path or `stat -c`/`declare -A` under a bash shebang; a hook-path existence test would.

**Assessment:** A scripts/requirements.txt (psutil, pyyaml; numpy optional) and a `make lint-scripts` starting at shellcheck -S error are cheap L2 additions that start green; wiring `make test` into verify-checkout.py is already proposed by QA-2 and the python3-psutil CI package by QA-3, so this finding should be folded into those. Impact lowered to 2.

<details><summary>Investigator detail</summary>

**Description:** There is no requirements.txt/pyproject/lockfile for scripts/ (only two Papers/ requirements files). Third-party imports are few — psutil (scripts/build-status.py:4 unguarded; lake-build.sh:92,95 invokes it with `|| true`, so on a host without psutil every build silently loses its start/finish telemetry; emit-sysmetrics.py guards it), pyyaml (axiom-dependency-matrix.py:29, extract-experiment-benchmark.py:24 unguarded; .build.yml installs python3-yaml so CI knows the dependency implicitly), numpy (build-proof-atlas.py guarded). No ruff/mypy/pyflakes/shellcheck/eslint configuration exists; `shellcheck` appears only as three `# shellcheck source=` directives, and the 2026-03-26 Gemini audit's `make lint-scripts` recommendation was never implemented. CI (.build.yml -> verify-checkout.py) runs `make integrity`, `make glossary-test` and four named tests but not the `make test` umbrella. Add: scripts/requirements.txt (psutil, pyyaml; numpy optional) referenced from start-session.sh's env check and .build.yml; a `make lint-scripts` target running `python3 -m compileall -q scripts tests`, `bash -n` over tracked .sh, and shellcheck/ruff when installed (both passed 0 errors today, so this starts green); add `make test` and `make lint-scripts` to verify-checkout.py's step list.

**Impact:** Catches syntax errors, undefined variables and GNU-only idioms before they reach a session (the class of bug in TOOLING-01 and TOOLING-08), makes the Python dependency set explicit for fresh clones/CI, and closes the gap where CI can be green while `make test` is red. Cost: one Makefile target and a 3-line requirements file.

**Risk:** shellcheck on 64 scripts will report many style warnings; start with `-S error` severity and grow. Adding `make test` to CI lengthens the SourceHut job (17 test files + self-tests; several need puppeteer/chromium already installed by .build.yml).

**Governance:** New Makefile target and a dependency manifest are L2 (new lifecycle/tooling surface) under the s837 blanket; a CI step change touches .build.yml (configuration, L2). No Lean statement or count is affected.

**Prior art:** docs/audit-archive/GEMINI-SCRIPTS-AUDIT.md §3 ('Add make lint-scripts ... shellcheck', 2026-03-26); .build.yml packages list (python3-yaml, nodejs, chromium); scripts/verify-checkout.py step table (s920 CI with commit-bound receipts); Makefile `test` umbrella (audit 2026-06-10 wiring comment at Makefile:27).

**Evidence:** `git ls-files | grep -E 'requirements|pyproject|ruff|mypy|flake8|shellcheckrc|pre-commit'` -> only Papers/*/requirements.txt and package.json files; import scan over 312 .py: psutil 2 files, yaml 2, numpy 4 (2 archived); build-status.py:3-4; lake-build.sh:92,95 `|| true`; emit-sysmetrics.py:23-27 guarded; build-proof-atlas.py:71-74 guarded; `git grep -lw shellcheck` -> end-session.sh:135, superend-session.sh:146, tests/end-session-proof-delta.sh:55 (directives only) + docs/audit-archive/GEMINI-SCRIPTS-AUDIT.md §3.2; verify-checkout.py:89,96 make calls (integrity, glossary-test), grep -c '"test"' -> 0; ast.parse 312 files 0 errors; /bin/bash -n 80 files clean; shellcheck/ruff/mypy not installed on this Mac.

**Verifier checks:** Read scripts/build-status.py:1-30 (unguarded `import psutil`, used only for psutil.Process(pid).create_time(); writes .build-status.json/.verified-build-status.json), lake-build.sh:85-100 (`|| true` at 92 and 95), emit-sysmetrics.py:23-27 (guarded); git grep for readers of .build-status*/.verified-build-status (emit-sysmetrics.py, session-vitals.py reads a different `.build-status` file; verify-checkout.py reads none); `python3 -c 'import psutil'` here (7.2.2); yaml imports (2 unguarded); `git ls-files` for requirements/pyproject/lint configs (only Papers/*/requirements.txt); shellcheck mentions (3 source= directives); .build.yml packages (python3-yaml present, psutil absent); verify-checkout.py:83-97 planned steps (make integrity, make glossary-test, no make test).

**Prior art found by verifier:** QA-2 (nothing runs make test; wire into verify-checkout.py), QA-3 (.build.yml missing python3-psutil), QA-10 (declare third-party dependencies); docs/audit-archive/GEMINI-SCRIPTS-AUDIT.md section 3 (make lint-scripts, 2026-03-26, never built); scripts/verify-checkout.py step table (s920).
</details>

### QA-10 — Declare and refresh third-party dependencies: psutil/yaml for Python, puppeteer 23->25 and wrangler/esbuild drift, stale studio planning tree

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** No repo-level requirements file for psutil/PyYAML; puppeteer lock 23.11.1 (touched 2026-03-27) vs 25.13.0, wrangler 4.94.0 vs 4.150.0, esbuild 0.25.12 vs 0.28.2; add a tooling requirements file and refresh Node deps once CI has Node 22.

**Corrections:** The puppeteer lock (tests/package-lock.json) was last changed 2026-03-27, not 2026-06-10 — the 2026-06-10 supply-chain commit touched dashboard/package-lock.json. wrangler latest is 4.150.0 today (4.149.0 yesterday); drift direction unchanged. psutil is imported unguarded only in build-status.py (emit-sysmetrics.py guards it with a message). Other facts hold.

**Assessment:** Low-risk and useful: a scripts/requirements-tooling.txt (psutil, PyYAML) cited from docs/REPRODUCIBILITY.md and .build.yml (as python3-psutil/python3-yaml) closes a real fresh-clone gap. Node refreshes should wait for a Node>=22 CI (QA-3) and need the smoke suite green before deploy; wrangler bumps change workerd behaviour. Relocating dashboard/.planning under META is history-preserving L2; outright deletion is an owner option (L4).

<details><summary>Investigator detail</summary>

**Description:** Python tooling imports two third-party modules with no repository-level requirements file or pyproject: `yaml` (scripts/axiom-dependency-matrix.py, scripts/extract-experiment-benchmark.py — the latter on the `make omnibus`/`omnibus-check` path) and `psutil` (scripts/build-status.py under lake-build.sh, scripts/emit-sysmetrics.py); docs/REPRODUCIBILITY.md lists PyYAML but not psutil; only Papers/*/requirements.txt exist (numpy/matplotlib/markdown_it for figure builds; matplotlib is absent on this Mac). Node: tests/package.json pins puppeteer ^23.0.0 (lock 23.11.1 from 2026-06-10; latest 25.13.0 requires Node >=22.12 — the same floor as QA-3), dashboard pins esbuild 0.25.12 (latest 0.28.2) and wrangler 4.94.0 (latest 4.149.0; wrangler ships weekly and carries the workerd compatibility runtime). dashboard/.planning/physproof-studio/ (132 tracked files, 1.7 MB, last touched 2026-05-29) is an unbuilt planning tree holding three package.json and two lockfiles (@anthropic-ai/claude-agent-sdk 0.2.101, vite ^6, esbuild 0.24.2, puppeteer-core ^24.40) that nothing references — dependency manifests that will be flagged by any scanner yet are never installed. Recommendation: add scripts/requirements-tooling.txt (psutil, PyYAML) and cite it in REPRODUCIBILITY.md and .build.yml; schedule a quarterly Node refresh (puppeteer 25 + wrangler current) once CI has Node >=22; move the studio tree under META with a note, or delete it with owner sign-off.

**Impact:** Lets a fresh clone (or CI image) know what to install before `make omnibus-check` or the build telemetry silently degrade; keeps the browser/deploy toolchain within supported Node/Chrome windows; removes 1.7 MB of dead dependency manifests from supply-chain review scope.

**Risk:** Low for the requirements file and doc line. Medium for bumping puppeteer/wrangler: Chrome-for-Testing download changes (~550 MB cache) and wrangler/workerd behaviour changes need the smoke suite green before deploy. Moving the planning tree is history-preserving.

**Governance:** Adding a requirements file and bumping pinned versions are 'new dependency'/'minor tooling' items (L2 under s837). Relocating dashboard/.planning is an L2 move; deleting it outright would be L4 ('delete substantial code without bug justification') and is offered only as an owner option.

**Prior art:** docs/REPRODUCIBILITY.md ('Python (with PyYAML), Node.js/npm and Chromium'); .build.yml packages (python3-yaml present, psutil absent); META/coordination-c6-hydrogen-2026-10-11/verification/README.md records the exact Node dependency set used for the last verified smoke (esbuild 0.25.12, Wrangler 4.94.0, Puppeteer 23.11.1); META/comprehensive-audit-2026-06-10 'supply-chain fixes' commit 9c4604373 produced the current locks.

**Evidence:** Import scan of 320 .py files against sys.stdlib_module_names (notes.md): yaml x2, psutil x2, numpy/matplotlib (Papers + 2 guarded optional), markdown_it x1. `git ls-files | grep -iE 'requirements|pyproject'` -> Papers/compassionate-intelligence/figures/requirements.txt, Papers/heritable-whole/requirements.txt only. `grep -c psutil docs/REPRODUCIBILITY.md .build.yml` -> 0, 0. Local: `python3 -I -c 'import matplotlib'` -> ModuleNotFoundError. tests/package.json puppeteer ^23.0.0; tests/package-lock.json puppeteer 23.11.1 (`git log -1 -- tests/package-lock.json` 2026-06-10); registry.npmjs.org/puppeteer/latest 25.13.0 engines >=22.12.0; wrangler/latest 4.149.0; esbuild/latest 0.28.2; dashboard/package.json esbuild 0.25.12, wrangler 4.94.0. `git ls-files dashboard/.planning | wc -l` -> 132; du 1.7 MB; `git log -1 -- dashboard/.planning` 2026-05-29; `git grep -l -F .planning/physproof-studio -- ':!dashboard/.planning'` -> META audit files only.

**Verifier checks:** `git ls-files | grep -iE 'requirements|pyproject'` -> only Papers/compassionate-intelligence/figures/requirements.txt and Papers/heritable-whole/requirements.txt. Third-party importers: scripts/build-status.py:4 (psutil, unguarded), scripts/emit-sysmetrics.py:22-26 (psutil, guarded), scripts/axiom-dependency-matrix.py and scripts/extract-experiment-benchmark.py (yaml). docs/REPRODUCIBILITY.md:13-14 names PyYAML only. tests/package.json puppeteer ^23.0.0; tests/package-lock.json puppeteer 23.11.1; `git log -1 -- tests/package-lock.json` = 20d45de65 2026-03-27 (dashboard/package-lock.json last changed 9c4604373 2026-06-10). Registry GETs today: puppeteer latest 25.13.0 (engines >=22.12.0, published 2026-10-08), wrangler 4.150.0 (>=22.0.0), esbuild 0.28.2 (>=18). dashboard/package.json pins esbuild 0.25.12, wrangler 4.94.0. `git ls-files dashboard/.planning | wc -l` = 132, last commit 2d86159fa 2026-05-29, 3 package.json + 2 lockfiles; referenced only by META audit files and .state/MIGRATION-SURFACE.md:41 (string-literal hit).

**Prior art found by verifier:** docs/REPRODUCIBILITY.md:13-14; .build.yml packages (python3-yaml present, psutil absent); META/coordination-c6-hydrogen-2026-10-11/verification/baseline-report.md records the last verified Node set (esbuild 0.25.12, Wrangler 4.94.0, Puppeteer 23.11.1); META/comprehensive-audit-2026-06-10 supply-chain commit 9c4604373; prop-2026-09-12-001 (approved) is the analogous 'install numpy on the Mac' dependency decision.
</details>

## 5. Faster, leaner Lean builds

### LEANBUILD-01 — Narrow the wholesale `import Mathlib` in the six hub modules that expose a third of the tree to all 7,887 Mathlib oleans

**Verdict:** corrected · **impact** 4 (orig 5) · **level** L2 (orig L2) · effort L · action change

**Verified:** 50 bare `import Mathlib` files expose 247/719 modules (152 after narrowing Units/PhysicalConstants/Convention); the Mac penalty is real but contention-driven (median 67 s vs 7 s, not a 122 s floor) — propose the L2 narrowing, build on legion.

**Corrections:** Exposure counts hold (247/174/152/96). Timing magnitude is overstated: on the full log exposed median 67 s (mean 77, range 4.4-308) vs not-exposed 7.1 s (mean 12.8); <=400-line modules 63 vs 6.8 s; non-Validation only 61.5 vs 7.1 s. The '113-122 s floor' is the first 138 Built rows (jobs 699-8528, median 122.5 s); late-phase exposed modules took 28 s median and 21 exposed modules built in <10 s at the DAG tail (MassGapFromLattice 1,935 lines 5.0 s, WheelerDeWitt 4.4 s), so the cost is contention/memory-pressure dependent, not a fixed per-module import floor. Validation = 47% of Built-seconds (10,272/21,942), not 67%. Total Built-seconds for the 545 modules = 21,942 s (~6.1 CPU-h), so the '38,600 CPU-s / 2.7 h' Mac estimate is ~1.8x high; de-exposing 151 modules saves ~151x(77-13) ~ 9,700 CPU-s (~40 min at 4-way) on the Mac and ~6 min on legion. Units.lean uses simp (91 lines)/ring/decide, not norm_num/linarith; Convention uses Matrix (11 refs) — feasibility of narrow imports is plausible but unverified without a build.

**Assessment:** Sound and policy-compliant: statements untouched, .imports-baseline explicitly anticipates being lowered when imports are narrowed, and prop-2026-08-19-004 already frames the 50 as registered debt. Must be done on legion with build verification and coordinated with Codex worktrees. Benefit is mostly Mac/satellite memory contention plus maintainability (wholesale import = fragility to any Mathlib change); the legion gain is minutes per full build. Pair with LEANBUILD-03 and first measure 2/3/4-thread caps on the Mac, since contention rather than the import itself drives the Mac cost.

<details><summary>Investigator detail</summary>

**Description:** Replace `import Mathlib` with targeted imports in PhysProof/Foundations/Units.lean, PhysicalConstants.lean and Convention.lean (phase 1), then Geometry/FiberBundle/PrincipalBundle.lean, Connection.lean and Physics/Quantum/HilbertSpaceQM.lean (phase 2). Units (523 lines) defines Dimension/Quantity over ℚ/ℝ and uses norm_num/simp/linarith; its real needs are on the order of Data.Real.Basic + Tactic.NormNum/Linarith/Ring (closures 436-1,118 modules), not 7,887. Do it on legion: change the hub, build, and add targeted imports to downstream modules that lose a lemma or simp-set member (Mathlib's `#min_imports` helps); never alter a statement. Phase 1 de-exposes 95 modules (247->152), phase 2 another 56 (->96). Lower .imports-baseline nuclear_files as the gate instructs.

**Impact:** Measured: ~110 s per de-exposed module on the 18 GB Mac satellite; estimate for a full Mac rebuild 38,600 -> 22,900 CPU-s (~2.7 h -> ~1.6 h at 4-way), and the 90 Validation tests drop from ~120-300 s each to ~10-180 s. Estimate for legion: ~2.5 s x 151 modules = ~6 min per full build, plus ~5 GB less mapped memory per lean process. Also shrinks incremental rebuild cost whenever Units/Measurement change.

**Risk:** Medium: downstream proofs that silently relied on Mathlib lemmas or simp lemmas reachable only via the wholesale import will fail to elaborate until their own imports are added; fix is always an added import, never a weakened statement. Must run on legion (a Mac full build is the thing being optimized). Merge-conflict risk with Codex worktrees touching import headers.

**Governance:** Refactor across modules with no Lean statement, public count or taxonomy change; the s837 blanket does not cover Lean-source refactors, so file as an L2 proposal (or cite prop-2026-08-19-004's registered-debt intent, which already frames these 50 imports as debt to pay down).

**Prior art:** prop-2026-08-19-004 (approved; s856 nuclear-import ratchet): scripts/check-imports.sh --gate + .imports-baseline nuclear_files=50 forbid growth but nothing drives the count down. docs/AUDIT-PROTOCOL.md mentions import hygiene. No proposal targets Units/PhysicalConstants/Convention specifically.

**Evidence:** git grep -lE '^import Mathlib\s*$' -- 'PhysProof/**/*.lean' | wc -l -> 50 (= .imports-baseline nuclear_files 50). mathlib-closure.py: 247/719 modules load all 7,887 Mathlib modules, the rest median 2,066; drop Units -> 174 exposed, +PhysicalConstants+Convention -> 152, +PrincipalBundle+Connection+HilbertSpaceQM -> 96. Mac timings (.last-build-output, n=138): exposed median 122 s vs not-exposed 10 s; <=400-line modules 113 s vs 11 s; e.g. TestablePrediction.lean (205 lines) 114 s, Falsifiability (184) 114 s, Measurement (354) 136 s vs VExpr (382) 8.3 s, Spectrum (999) 10 s. Validation.* = 7,952 of 11,945 compile-seconds (67%) because every test reaches Units via TestablePrediction -> Consistency -> Measurement -> Units. Legion: Validation.Unified 2.3 s, Hydrogen2026Test 3.3 s (META/hydrogen-recoil-936/full-build.log).

**Verifier checks:** Re-read the prior attempt's independent import-graph reconstruction (graph_check.py/json): 720 modules, 50 bare `import Mathlib` files (= .imports-baseline nuclear_files 50), exposed 247 excl. root, 174 without Units, 152 without Units+PhysicalConstants+Convention, 96 after the three phase-2 hubs — all match. Verified the TestablePrediction:102 -> Consistency:88 -> Measurement:116 -> Units import chain. Recomputed timings from the now-complete .last-build-output (545 Built PhysProof modules, not the investigator's 138 mid-build rows) joined to the exposure table, split by size bin, Validation/non-Validation and build phase. Read Units/PhysicalConstants/Convention imports and tactic usage; sysctl (12 threads, 18 GB, 8.0 GB swap in use now); legion timings in META/hydrogen-recoil-936/full-build.log (Validation.Unified 2.3 s, Hydrogen2026Test 3.3 s, root 28 s).

**Prior art found by verifier:** prop-2026-08-19-004 (approved, s856): scripts/check-imports.sh --gate + .imports-baseline nuclear_files=50 ('Lower it by hand when imports are narrowed'). No proposal targets Units/PhysicalConstants/Convention. docs/AUDIT-PROTOCOL.md mention not re-read.
</details>

### LEANBUILD-02 — Make `import PhysProof.Linter` root-only: 46 of 56 importers never use it, yet it sits upstream of 306 modules

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort S · action remove

**Verified:** Confirmed: Linter.lean only registers `#lint` env_linters; 46 of 56 importers never use it and dropping those imports cuts its transitive dependents 306->74 with no Mathlib-closure change — do it as one L2 batch, legion-verified.

**Corrections:** All numbers hold. Nuance: 31 of the 46 modules still reach Linter through another non-user importer, so the 46 import lines must be removed together to reach 74. Linter edits are rare (1 in the last 90 d), so the saving recurs per edit, not per session.

**Assessment:** Sound and mechanical: env_linters only act under `#lint`, no module loses a Mathlib import, and a stray nolint of a PhysProof linter would fail loudly at build. Keep the root and the 10 nolint users. Verify with a legion build. L2 (46-file import edit) is right; the L1 'subset rebuilt anyway' alternative is acceptable.

<details><summary>Investigator detail</summary>

**Description:** Delete the `import PhysProof.Linter` line from the 46 modules that reference none of its declarations (vacuousDecl, sorryInDef, barePropField); keep it in PhysProof.lean (where `#lint` runs the env_linters over all 19,718 declarations) and in the 10 files that carry `@[nolint vacuousDecl|sorryInDef]`. Linter.lean only imports Mathlib.Tactic.Linter.Lint, which every importer already reaches, so no Mathlib surface changes. Consider the same audit for Util.AssertPureKernel (495 transitive dependents, 76 lines) — it is load-bearing (`assert_pure_kernel` x4,053 uses) and low-churn (3 commits/180 d), so leave it but treat edits to it as whole-tree rebuilds.

**Impact:** Each edit to Linter.lean currently invalidates 43% of the tree (306 modules; ~3 h at Mac speeds, ~tens of minutes on legion); after the change it invalidates ~10% (74). Zero elaboration-behaviour change for the 46 files.

**Risk:** Low: removing an import that provides no referenced declaration cannot change a proof; verify with a full build on legion. Only risk is a hidden `#lint` or nolint attribute added later — check-orphans/architecture gates are unaffected.

**Governance:** Cross-module import edit (46 files) with no statement change; mechanical enough to pair with an L1 alternative: drop the import only from the subset rebuilt anyway in the next session.

**Prior art:** PhysProof.lean:4-5 comment ('Linter must come before other imports so env_linter is registered early') documents the root-level import as the intended mechanism; no proposal or directive mandates per-module Linter imports (git grep in docs/scripts/Makefile -> 0 hits); scripts/lift-module-header.py does not insert it.

**Evidence:** git grep -lE '^import PhysProof\.Linter$' -> 56 importers; strict grep for names defined in Linter.lean (vacuousDecl|sorryInDef|barePropField|PhysProof.Linter.|#lint) -> 10 users; `nolint (vacuousDecl|sorryInDef|barePropField)` -> 10 files. Recomputed graph without the 46 non-load-bearing edges: direct importers 56 -> 10, transitive dependents 306 -> 74. Churn: 7 commits in 180 d, last 5ea14c899 2026-10-08. The live Mac run compiled Linter (655 ms) and AxiomCarriers (671 ms) at jobs 699/700 and then ~353 downstream modules (78 Built + 275 missing oleans at 22:00), consistent with a hub invalidation costing ~3 h on this host.

**Verifier checks:** Read PhysProof/Linter.lean (334 lines): imports only Mathlib.Tactic.Linter.Lint and defines three `@[env_linter]`s (vacuousDecl:199, sorryInDef:245, barePropField:328), which run only under `#lint` (PhysProof.lean tail: `#lint only vacuousDecl sorryInDef barePropField ... in PhysProof`; log: 19,769 declarations linted). Reused importer/user lists: 56 importers (+root), 10 files with `@[nolint vacuousDecl|sorryInDef|barePropField]`; graph recomputation 306 -> 74 transitive dependents (excl. root) when the 46 non-user edges are dropped. Wrote linter_closure.py over PhysProof + .lake package import headers: dropping the edge shrinks a module's closure by exactly {PhysProof.Linter} in 15 modules and by nothing in 31; Mathlib.Tactic.Linter.Lint never leaves any closure. Churn: 7 commits/180 d, 1/90 d (5ea14c899 2026-10-08); the Mac run rebuilt Linter at job 699 and then its dependents.

**Prior art found by verifier:** PhysProof.lean:4-5 comment documents the root-level import as the mechanism; the tail comment says only 'Files using @[nolint sorryInDef/barePropField] must import PhysProof.Linter'. No proposal or directive mandates per-module imports.
</details>

### LEANBUILD-03 — Encode the memory-aware thread cap in scripts/lake-build.sh instead of private memory

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort S · action add

**Verified:** Confirmed Lake 5.0 has no -j and lake-build.sh never sets LEAN_NUM_THREADS (the 4-thread cap lives only in private memory); add a guarded RAM-aware default, but check legion's RAM/thread ratio so the formula does not cap the canonical builder.

**Corrections:** The 13-hour figure is the owner's own memory record (2026-09-20 build), not something measurable here. That LEAN_NUM_THREADS bounds Lake's job fan-out is supported by the runtime env var and the observed 4 lean processes, not by Lake documentation. The proposed default min(ncpu, RAM_GB/4) only leaves legion 'unchanged' if legion has >=4 GB RAM per hardware thread — unverified; otherwise the formula would cap the canonical builder.

**Assessment:** Sound and cheap: guard with [[ -z ${LEAN_NUM_THREADS:-} ]], print the value and record it in the build event. Restrict the auto-default to Darwin or to hosts with <4 GB/thread (or verify legion's ratio) so it cannot slow the canonical builder. Document next to the `lake exe cache get` recipe. s837 blanket L2 applies.

<details><summary>Investigator detail</summary>

**Description:** Lake 5.0.0 has no -j flag; concurrency equals LEAN_NUM_THREADS (default = hardware threads, 12 on this M3 Pro). Add to scripts/lake-build.sh: if LEAN_NUM_THREADS is unset, default it to min(ncpu, floor(RAM_GB/4)) (-> 4 on 18 GB, unchanged on legion's larger box), export it, print it, and append it to the dashboard build event so every recorded build carries its concurrency. Optionally honour a LAKE_THREADS override and document it in docs/SESSION-PROTOCOL.md next to `lake exe cache get`.

**Impact:** Prevents the 13-hour swap-thrash failure mode on satellites by default and makes build events comparable across hosts; no effect on legion.

**Risk:** Low; a too-low default only slows a build. Guard with `[[ -z ${LEAN_NUM_THREADS:-} ]]` so explicit settings win.

**Governance:** Build-plumbing change; covered by the DIRECTIVES s837 blanket L2 authorization for infrastructure/tooling (no Lean statement, count or taxonomy touched).

**Prior art:** scripts/envcheck.sh:76-90 already does host-aware worker defaults (Linux 2 / other 1) for lean4checker with a measured receipt (META/s932-normed-base-integration/whole-replay-result.json) — same pattern. No proposal covers lake-build.sh concurrency.

**Evidence:** ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/bin/lake --help: no job/thread option (grep -i 'job|thread|parallel' -> none). `git grep -nE 'LEAN_NUM_THREADS' -- scripts Makefile docs/*.md .build.yml` -> only scripts/envcheck.sh:76 (a separate checker pool); scripts/lake-build.sh never sets it. The cap that works (LEAN_NUM_THREADS=4) exists only in the owner's auto-memory. Live run: 4 lean processes at 0.87-1.30 GB RSS each; the task brief records an uncapped attempt at 9-10 processes that ran 13 h without finishing. sysctl: hw.ncpu=12, hw.memsize=18 GB.

**Verifier checks:** WebFetch of src/lake/Lake/CLI/Help.lean at tag v4.30.0-rc1 and `strings` of libLake_shared.dylib: no -j/--jobs/--threads option (only --old/--no-cache/--try-cache etc.); the lean binary has `-j, --threads=num` and libleanshared contains LEAN_NUM_THREADS. git grep: LEAN_NUM_THREADS appears only in scripts/envcheck.sh:76 (comment) and verify-checkout.py:119; scripts/lake-build.sh never sets it. envcheck.sh:76-90 host-aware ENVCHECK_WORKERS default confirmed. Owner auto-memory (physproof-sync-architecture.md:59-61) records the uncapped 13-h run (9-10 lean processes, swap full) and the LEAN_NUM_THREADS=4 recipe. sysctl: hw.ncpu 12, 18 GB; vm.swapusage 8.0 GB of 9 GB used right now.

**Prior art found by verifier:** scripts/envcheck.sh:76-90 host-aware worker default with s932 receipt; owner memory physproof-sync-architecture.md:59-61 holds the recipe; no proposal covers lake-build.sh concurrency.
</details>

### CRITIC-02 — The pinned Lake already ships a local + S3-compatible remote artifact cache; the repo clones 9 GB of .lake per worktree and rebuilds PhysProof's 2.4 GB of oleans on every satellite instead

**Status:** single-source (not adversarially verified) · **impact** 4 · **level** L2 · effort M · action add · confidence high

**Description:** The toolchain in lean-toolchain (leanprover/lean4:v4.30.0-rc1) contains Lake's artifact cache: PackageConfig's `enableArtifactCache` ('local, offline artifact cache ... build products of packages will be shared across local copies ... stored in a cache tied to the Lean toolchain ... reduce initial build times and disk usage'; default: read-only use unless the root package or `LAKE_ARTIFACT_CACHE` enables writes), `LAKE_CACHE_DIR` (default ~/.cache/lake or the toolchain dir), and the remote commands `lake cache get` / `lake cache put` (uploads 'using the AWS Signature Version 4 authentication protocol via curl', key in `LAKE_CACHE_KEY`, endpoints in `LAKE_CACHE_ARTIFACT_ENDPOINT` / `LAKE_CACHE_REVISION_ENDPOINT`, Reservoir by default). Nothing in the repo uses any of it: lakefile.toml has no cache option, no script sets LAKE_ARTIFACT_CACHE or runs `lake cache`, and the only cache mention is Mathlib's `lake exe cache get` in docs. Instead scripts/setup-worktree.sh:35-44 copies the whole .lake into each worktree with `cp -c -a` (APFS clonefile) or `cp --reflink=auto`, which is cheap at copy time but diverges as soon as a worktree rebuilds, and the five Codex worktrees now show 8.7-9.5 GB each (FOOTPRINT-08). Across machines there is no transfer path at all: the Mac satellite, the sr.ht verifier and any new seat rebuild PhysProof's 2.4 GB `.lake/build` (9,036 jobs) and the 47-module quantumInfo fork (LEANBUILD-11) from source. Recommended, in two steps: (1) local — set `enableArtifactCache = true` (plus `restoreAllArtifacts = true`, because Lake otherwise stops writing cached targets to their usual build-dir paths and 18 repo files read `.lake/build/...`: prune-stale-oleans.py, envcheck.sh, graph-audit.py, closure-check.py, axiom-closure-census.py, build-proof-atlas.py, status.sh, emit-sysmetrics.py, ...) so main and every worktree on legion share one toolchain-tied cache; retire the .lake copy in setup-worktree.sh; (2) remote — publish legion's artifacts with `lake build -o mappings && lake cache put` to an S3-compatible bucket (Cloudflare R2 is SigV4-compatible and the project already runs on Cloudflare; wrangler.toml has only KV today) and have satellites/agents run `lake cache get` before building. Keep the exact-commit receipt path (verify-checkout.py:85 -> lake-build.sh) cache-free (`--no-cache`, `LAKE_ARTIFACT_CACHE=0`): a receipt's value is independent compilation, and a cache hit would silently remove that independence. Trial on one worktree first; the artifact cache is new in this toolchain generation and interacts with Mathlib's own `lake exe cache get` (untested here).

**Impact:** On legion: one shared artifact store instead of five divergent 9 GB .lake copies (FOOTPRINT-08's ~18 GB), and worktree builds that start from legion's finished artifacts rather than re-elaborating unchanged modules. Across seats: the Mac satellite and agent seats fetch 2.4 GB of PhysProof + 220 MB quantumInfo artifacts instead of multi-hour rebuilds under LEAN_NUM_THREADS=4 on 18 GB RAM; makes a CI receipt that uses `--try-cache` for dependencies but compiles PhysProof itself feasible on sr.ht's small builders (QA-3/QA-11).

<details><summary>Evidence, risk, governance</summary>

**Evidence:** `strings ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/lib/lean/libLake.a | grep -E 'LAKE_|cache (get|put|add)|enableArtifactCache'` -> enableArtifactCache, LAKE_ARTIFACT_CACHE, LAKE_CACHE_DIR, LAKE_CACHE_KEY, LAKE_CACHE_ARTIFACT_ENDPOINT, LAKE_CACHE_REVISION_ENDPOINT, 'lake cache add/get/put/put-staged', 'authentication key is set via the LAKE_CACHE_KEY environment variable'; src/lake/Lake/Config/PackageConfig.lean@v4.30.0-rc1 doc for enableArtifactCache?/restoreAllArtifacts? (fetched); src/lake/Lake/Config/Env.lean@v4.30.0-rc1 (LAKE_CACHE_DIR default userHome/.cache/lake or elan toolchain dir); src/lake/Lake/CLI/Help.lean@v4.30.0-rc1 ('Files are uploaded using the AWS Signature Version 4 authentication protocol via curl'); lakefile.toml (no cache key); `git grep -n -i -E 'artifactcache|LAKE_CACHE|lake cache' -- lakefile.toml scripts Makefile .build.yml` -> 0; scripts/setup-worktree.sh:35-44; `git worktree list` -> 5 Codex worktrees; `du -sh .lake .lake/build .lake/packages/mathlib .lake/packages/quantumInfo` -> 9.6G / 2.4G / 6.5G / 220M; .last-build-output tail 'Build completed successfully (9036 jobs)'; `git grep -l '\.lake/build' -- scripts Makefile tests .build.yml | grep -v archive | wc -l` -> 18; scripts/verify-checkout.py:85 ('build', ['bash','scripts/lake-build.sh']); scripts/lake-build.sh has no --no-cache/--try-cache handling; dashboard/wrangler.toml:12 kv_namespaces only; ~/.lake/config.toml and ~/.cache/lake absent; ~/.cache/mathlib 807M (Mathlib's own ltar cache).

**Risk:** Cached targets leave the conventional build-dir layout unless restoreAllArtifacts is set — the 18 path-dependent scripts (and kernel replay, QA-5) would break silently. A remote cache must never feed the verification receipt or the receipt stops proving independent compilation. New toolchain feature: trial in one worktree before enabling repo-wide; coordinate with the pending toolchain bump (LEANBUILD-08/QA-4) so the option is set once on the target version.

**Governance:** Editing lakefile.toml (a build-contract file used by every seat) and adding a bucket/credential is infrastructure under the s837 blanket L2 but changes how every build locates artifacts, so propose it; it does not alter the toolchain/Mathlib pins (which would be L3) and does not touch any Lean statement. Spending money on R2 storage beyond the free tier would be L4 — note the quota before enabling uploads.

**Prior art:** FOOTPRINT-08 quantifies the duplicated .lake per worktree (remove-worktrees remedy); LEANBUILD-11 covers quantumInfo compiling from source; LEANBUILD-06 notes no from-scratch timing exists; QA-3/QA-11 cover CI feasibility. None mentions Lake's artifact cache or a shared olean store. Memory note 'LEAN_NUM_THREADS=4 for full builds on 18 GB' records the satellite's rebuild constraint.
</details>

### LEANBUILD-06 — Record per-module build durations: no from-scratch timing exists anywhere in the repo

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L1) · effort S · action add

**Verified:** Confirmed no tracked per-module build timings exist (archived 'full build' logs are replays); the untracked .last-build-output now holds 545 Mac durations — add the Built-line parser (s837 L2 tooling) and run one clean timed build on legion.

**Corrections:** A near-complete per-module table for this Mac (545 modules at 4-way, contention-affected) now exists in the untracked .last-build-output and can be parsed immediately. Governance: a new script wired into lake-build.sh is a 'new lifecycle script' (AUTONOMY L2, executable under the s837 blanket), not L1.

**Assessment:** Sound: parse Built lines into an append-only TSV with host/threads/commit, keep it off honest-count surfaces, then one clean timed build on legion plus `lean --profile` for the slow modules. Enables verifying LEANBUILD-01/02/05 instead of estimating.

<details><summary>Investigator detail</summary>

**Description:** Add scripts/build-timings.py that parses `Built <module> (<duration>)` lines from .last-build-output (and any log passed in) into an append-only TSV (.build-timings.tsv or META/build-timings/<host>-<date>.tsv) with host, LEAN_NUM_THREADS and commit; call it from lake-build.sh after each build. Then run one clean full build on legion (fresh .lake/build for PhysProof only, Mathlib cache intact) so the complete 719-module cost table exists, and schedule `lean --profile` (`lake env lean --profile <file>`) for the top-25 to find the slow declarations.

**Impact:** Turns build-performance work from inference into measurement; enables tracking regressions (e.g. the ~15 min accepted in prop-2026-09-09-003) and verifying LEANBUILD-01/02/05.

**Risk:** Low; read-only parsing of an existing log. Keep the TSV out of the honest-count surfaces.

**Governance:** Regenerating/adding a report from existing build output; wiring into lake-build.sh is tooling (s837 blanket). A clean full build on legion is an ordinary verified build.

**Prior art:** scripts/build-status.py and scripts/_build_status.py track build freshness, not durations; scripts/watch-build.sh parses the log live. No duration tracking found (git grep 'Built .*\(' -- scripts -> none).

**Evidence:** Archived 'full build' logs are replays: grep -cE '\] Built ' -> wilson 2026-10-12: 0 (9,019 Replayed); hydrogen-recoil-936: 4; s911: 1. JOURNAL/activity.log full-build events: median 32 s (replays). Lake prints durations only for compiled modules (ℹ [8291/8412] Built PhysProof.Foundations.Metatheory.VExpr (8.3s)). lean --help lists --profile. The Mac sample in this audit (n=138) is the first per-module cost table and is contention-inflated.

**Verifier checks:** Archived logs: META/wilson-glossary-integration-2026-10-12/private-full-build.log 0 Built / 9,019 Replayed; META/hydrogen-recoil-936/full-build.log 4 Built / 664 Replayed (durations only on Built lines). .last-build-output is gitignored (.gitignore:15) and untracked; it now holds 551 `Built ... (Ns)` lines (545 PhysProof modules + root 40 s) from the finished Mac run. scripts/lake-build.sh records only ELAPSED totals to activity.log ('PASS Ns'). lean binary exposes `-j, --threads=num`; --profile is a standard lean flag (not string-verified).

**Prior art found by verifier:** scripts/build-status.py/_build_status.py track freshness only; scripts/watch-build.sh parses the log live; no duration tracking in scripts.
</details>

### LEANCONTENT-01 — Split the four high-churn, high-fan-in spectral files along their existing section headers

**Verdict:** confirmed · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort L · action change

**Verified:** Confirmed: PVMIntegration/SpectralMeasure/StonesTheorem/BorelGradeCalculus are both the most-edited (35/23/17/12 commits in 90 d) and most-depended-on (59/98/29/36 dependents) files; measure on legion, then split along headers as L2, one file per proposal.

**Corrections:** None material; all figures reproduce. Same root cause and remedy as LEANBUILD-05 (duplicate).

**Assessment:** Sound shape (stable core modules imported by dependents, active proofs in separate files, namespaces kept, tree-green commits per file) and L2 per AUTONOMY 'split one file'; the time saving is still an estimate — take one timed build of the four modules on legion so each proposal carries a number.

<details><summary>Investigator detail</summary>

**Description:** PVMIntegration.lean (5,244 lines), SpectralMeasure.lean (4,842), StonesTheorem.lean (4,949) and BorelGradeCalculus.lean (2,471) are simultaneously the most-edited and the most-depended-on files in the library, so each edit re-elaborates a 2.5k-5k-line module and invalidates 29-98 downstream modules. Each already has 10-25 `/-! #` section headers and 4-12 namespaces that mark natural seams (e.g. PVMIntegration's §covering, §stepApprox, §indicatorBdd; SpectralMeasure's OrthogonalProjection/ProjectionValuedMeasure/truncation blocks). Proposed shape: move the stable, upstream-facing definitions (structures, instances, basic lemmas that other modules import) into small `*/Basic.lean`-style modules and leave the actively edited proof developments in their own files, so that the ~60-98 dependents import only the stable core. FockSpace.lean (8,047 lines, 2 importers) and AnalyticVector.lean (7,790, 43 dependents) are second-tier: large for review but low churn (3 commits in 90 days).

**Impact:** Estimated: an edit to PVMIntegration currently forces re-elaboration of 5,244 lines plus up to 61k dependent lines; a split into a stable core (imported by the 59 dependents) and an active development file would cut the typical incremental rebuild to the edited file's few hundred lines plus only the modules that import that part. Also shrinks review surface for the proof-session integrator.

**Risk:** Name-resolution and `open`/namespace churn across 59-98 importers; must land as tree-green commits per file. Lean does not allow cyclic imports, so the seam must follow the dependency order inside the file (the §covering block, for example, is already self-contained). No statement changes.

**Governance:** AUTONOMY.md level 2 'Merge two files or split one file'; no Lean statement or public count changes. prop-2026-04-25-003 (FockSpace refactor) expired, so a fresh proposal per file is needed; recommend measuring first with a one-off timed build of the four modules (on legion-cachy, not this Mac) so the proposal carries a number.

**Prior art:** prop-2026-04-25-003 (FockSpace refactor, expired 2026-05); META/spectral-general-case-program-2026-07-23.md (names PVMIntegration/SpectralMeasure as the live road); no directive or proposal addresses module size for build time.

**Evidence:** wc_all.txt; fanin.txt: SpectralMeasure 11 direct importers / 98 transitive dependents / 97,310 dependent lines; PVMIntegration 13/59/61,622; StonesTheorem 5/29/24,685; BorelGradeCalculus 1/36/35,620. bigfiles_churn.txt (`git log --since=2026-07-14 --format=%h -- FILE | wc -l`): PVMIntegration 35 commits/90d (8 in 30d), SpectralMeasure 23, StonesTheorem 17 (12 in 30d), BorelGradeCalculus 12 (12 in 30d). Section counts: `grep -c '^/-! ?#'` = PVMIntegration 10, SpectralMeasure 21, StonesTheorem 25 (+12 namespaces), RMKSpectralConstruction 31 (+27 sections). No per-module timing exists in the repo (META/openai-math-review-2026-10-06/build-logs/*.txt carry job indices only), so the time saving is an estimate from line counts, not a measurement.

**Verifier checks:** wc: PVMIntegration 5,244, SpectralMeasure 4,842, StonesTheorem 4,949, BorelGradeCalculus 2,471 lines. Graph (excl. root): transitive dependents 59/98/29/36 with 61,622/97,310/24,685/35,620 dependent lines — matches. git log 90 d: 35/23/17/12 commits (30 d: 8/4/12/12); FockSpace 7/90 d, AnalyticVector 3/90 d. SpectralMeasure built in 54 s on the Mac. No other per-module timing exists.

**Prior art found by verifier:** prop-2026-04-25-003 (FockSpace refactor, expired); META/spectral-general-case-program-2026-07-23.md names PVMIntegration/SpectralMeasure as the live road.
</details>

### LEANBUILD-05 — Split stable API from in-progress proofs in the three high-churn mega-hubs (AnalyticVector, PVMIntegration, SpectralMeasure)

**Verdict:** corrected · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort L · action change

**Verified:** Hub churn is real for PVMIntegration/SpectralMeasure/StonesTheorem/BorelGradeCalculus, but AnalyticVector's 149 commits are historical (3 in 90 d); merge with LEANCONTENT-01 and time the four modules on legion before any L2 split.

**Corrections:** AnalyticVector's churn is historical (149 commits May-July, 3 in the last 90 d), so the '~150 edits per 180 days' impact and its 6,556 'expected rebuilds' are stale; the live hot hubs are PVMIntegration (35/90 d), StonesTheorem (17/90 d, 12/30 d), BorelGradeCalculus (12/30 d) and SpectralMeasure (23/90 d). SpectralMeasure 40 commits/180 d, not 41. Same root cause and remedy as LEANCONTENT-01.

**Assessment:** Direction sound (thin Defs/Basic modules, namespaces preserved, no statement change) but unmeasured; merge with LEANCONTENT-01, time the four hot modules on legion first, and land one hub per proposal with check-orphans/architecture gates. L2 ('merge/split files', same directories) is right.

<details><summary>Investigator detail</summary>

**Description:** Move the definitions and theorem statements that downstream modules actually import into thin `…Defs`/`…Basic` modules and keep the heavy, frequently edited proofs in the existing files (which then import the Defs module). Candidates and why: Analysis/UnboundedOperator/AnalyticVector.lean (7,790 lines, 149 commits in 180 d, 44 dependents), PVMIntegration.lean (5,244 lines, 61 commits, 60 dependents, 6.0 MB olean), SpectralMeasure.lean (4,842 lines, 41 commits, 99 dependents, 54 s compile even on the Mac). Keep namespaces so no public declaration name changes.

**Impact:** On legion (the host where incremental iteration happens) each proof edit in these files stops invalidating 44-99 modules; at ~10-60 s per module that is roughly 10-60 min of rebuild per edit avoided, ~150 edits per 180 days on AnalyticVector alone (estimate from churn).

**Risk:** Medium: moving declarations between modules touches import lines in up to 99 dependents and the dashboard's lean-refs/source viewer paths; concurrent Codex worktrees editing the same files conflict. Mitigate by doing one hub per session and running check-orphans + architecture-layers gates.

**Governance:** 'Merge/split files' and 'rename public decl/module' are L2 in AUTONOMY.md; no statement changes. Not L3 because the PhysProof/ tree layout is unchanged (new sibling modules in the same directories).

**Prior art:** No proposal in .proposals.json addresses API/proof splitting; docs/ARCHITECTURE.md describes layering only. Curvature.lean:2330-2337 records an in-file split (gmmBracketSlice) for heartbeat reasons — same spirit, different axis.

**Evidence:** churn-180d.tsv x module-table.tsv: expected module-rebuilds = AnalyticVector 6,556 + SpectralMeasure 4,059 + PVMIntegration 3,660 = 14,275 of 65,460 (22%); top-10 hubs = 37%. SpectralMeasure built in 54 s on the Mac with 4,842 lines and 99 transitive dependents; .lake/build/lib/lean/…/PVMIntegration.olean 6.0 MB. git log --since='180 days ago' -- PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean -> 40 commits (23 in 90 d).

**Verifier checks:** git log counts: AnalyticVector 149 commits/180 d but 3/90 d and 2/30 d (file born 2026-05-07); PVMIntegration 61/180 d, 35/90 d, 8/30 d; SpectralMeasure 40/180 d (not 41), 23/90 d; StonesTheorem 27/17/12; BorelGradeCalculus 12/12/12; FockSpace 69/7/2. Graph: transitive dependents excl. root AnalyticVector 43, PVMIntegration 59, SpectralMeasure 98. SpectralMeasure built in 54 s on the Mac (not exposed, 4,842 lines). No per-module timing exists beyond that Mac log.

**Prior art found by verifier:** No proposal addresses API/proof splitting; prop-2026-04-25-003 (FockSpace refactor) expired; Curvature.lean:2330-2337 in-file slice precedent (per investigator, not re-read).
</details>

### LEANBUILD-07 — Heartbeat and recursion budgets: 2.5x global, nine 800,000,000 overrides, 30 uncommented — run a census and refactor the extreme sites

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L1 (orig L1) · effort M · action change

**Verified:** Confirmed 58 maxHeartbeats overrides in 16 files incl. nine 800,000,000 sites (all uncommented) plus an unlisted `maxHeartbeats 0` run_cmd audit; add the 30 missing comments and refactor the 800M simp traces in-file (L1), statements unchanged.

**Corrections:** 58 sites hold, but the notes' 'No maxHeartbeats 0' is wrong: CompassionateDecisionAudit.lean:68 runs a run_cmd audit with an unbounded budget. All ten GapCorrectnessComputation overrides (incl. the nine 800M) lack the mandated comment.

**Assessment:** Sound: the census step is read-only on legion, comments are L0, in-file proof refactors with identical statements are L1. Any rewrite of the bfRun/GapCorrectness traces must stay kernel-checked (decide +kernel), given prop-2026-09-09-003's native_decide soundness history; do not lower lakefile maxHeartbeats without the census (L2).

<details><summary>Investigator detail</summary>

**Description:** (a) Census on legion: build with `-DmaxHeartbeats=200000` per file via `lake env lean` (read-only to the repo) or `lean --profile` to list every declaration that only passes because of the global 500,000 budget, and record it. (b) Add the mandated justification comment to the 30 overrides flagged by linter.style.maxHeartbeats. (c) Refactor the nine 800,000,000 (4,000x default) sites in Foundations/ItFromBit/GapCorrectnessComputation.lean:404-788 — `simp [bfRun, bfExecOne, …]` symbolic step-throughs with `funext i; by_cases … <;> simp_all` — toward evaluation lemmas (`decide`/`rfl` on concrete states or a one-step `bfRun_succ` lemma applied n times) or slice them as Curvature.lean:2330-2400 did for gmmBracketSlice. Statements stay identical.

**Impact:** Identifies the declarations most likely to break on any Mathlib/Lean hop (heartbeat-marginal proofs are the first casualties) and the ones worth rewriting; the 800M sites are the only proofs in the tree with effectively unbounded budgets.

**Risk:** Low-medium: proof refactors within one file; any failure is loud (heartbeat error). Do not touch the native_decide/implemented_by decision already made in prop-2026-09-09-003.

**Governance:** Per-file proof refactors and comments are L0/L1; changing lakefile maxHeartbeats back to 200000 would be an L2 build-option change and is NOT recommended until the census shows what it masks.

**Prior art:** prop-2026-09-09-003 (approved 2026-09-17): owner accepted ~15 min added build in four wideTapeCheck-class theorems; Curvature.lean:2330-2337 documents the slice pattern; linter.style.maxHeartbeats is already enabled via weak.linter.mathlibStandardSet.

**Evidence:** git grep -hoE 'set_option maxHeartbeats( in)? [0-9]+' -- 'PhysProof/**/*.lean': 58 occurrences in 16 files; values 400000x3, 800000x16, 1.2M, 1.5M, 1.6Mx7, 2Mx2, 3Mx8, 3.2Mx5, 6.4Mx5, 800000000x9. Files: SOConnectivity 13, GapCorrectnessComputation 10, BandGap 9, Curvature 8, SpecialOrthogonalGroup 4. maxRecDepth: 20 sites in 10 ItFromBit files (up to 200000). Latest log: 30 'Please, add a comment explaining the need for modifying the maxHeartbeats' warnings. Correlation with cost: SpecialOrthogonalGroup 308 s (slowest measured; 47 nlinarith, 29 fin_cases, 11.5 MB olean), SOConnectivity 187 s (61 nlinarith), Curvature 145 s (21 MB olean, the largest in the tree).

**Verifier checks:** git grep census: 58 `set_option maxHeartbeats N` sites in 16 files with values 400000x3, 800000x16, 1.2Mx1, 1.5Mx1, 1.6Mx7, 2Mx2, 3Mx8, 3.2Mx5, 6.4Mx5, 800000000x9 (GapCorrectnessComputation.lean:404,411,420,564,577,590,603,773,788) — matches. Also found `set_option maxHeartbeats 0 in` at Foundations/InformationTheory/CompassionateDecisionAudit.lean:68 (run_cmd axiom-walk audit) and `synthInstance.maxHeartbeats 320000` at SchrodingerEquation.lean:155. linter.style.maxHeartbeats warnings in the full log: 30 distinct sites (SOConnectivity 11, GapCorrectnessComputation 10 = all of its overrides incl. the nine 800M, SpecialOrthogonalGroup 4, CompassionateDecisionAudit/QMAToffoli/CechSetCohomology/StonesTheorem/MatrixLieGroup 1 each). lakefile.toml maxHeartbeats = 500000; prop-2026-09-09-003 approved.

**Prior art found by verifier:** prop-2026-09-09-003 (approved 2026-09-17); linter.style.maxHeartbeats already active via weak.linter.mathlibStandardSet; Curvature.lean slice pattern (per investigator).
</details>

### LEANCONTENT-10 — Profile and tame the 800,000,000-heartbeat simp traces in GapCorrectnessComputation.lean

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort S · action change

**Verified:** GapCorrectnessComputation.lean carries nine (not four) 800,000,000-heartbeat simp traces among 58 overrides library-wide and sits above 71 modules; cost is still unmeasured (module was replayed, not built) — time it on legion, then refactor in-file (L1), kernel-checked.

**Corrections:** 58 sites / nine 800M sites library-wide (the finding's 40 / four undercounted); duplicate of LEANBUILD-07(c). Cost remains unmeasured.

**Assessment:** Sound: measure one `lake env lean` of the file on legion, then refactor in-file (smaller simp sets, decide +kernel, slicing) without changing statements; avoid widening the compiler-trusted surface given prop-2026-09-09-003. L1 as stated.

<details><summary>Investigator detail</summary>

**Description:** The library-wide maxHeartbeats is 500,000 (lakefile.toml). 40 sites in 16 files override it; four sites in Foundations/ItFromBit/GapCorrectnessComputation.lean (:404, :411, :420, :564) set 800,000,000 — 1,600× the default — for `simp [bfRun, bfExecOne, ...]` unrolling of Brainfuck execution traces, and five sites use 6,400,000 (SOConnectivity.lean:1392/1847, SpecialOrthogonalGroup.lean:1810, StonesTheorem.lean:1860, YangMillsClassical.lean:694). The module sits on the ItFromBit hub path (GapCorrectnessComputation has 71 transitive dependents) so its elaboration time is paid by every downstream rebuild. Candidate fixes within the file: `decide`/`native_decide` on the concrete UInt8 trace (the module already uses native_decide elsewhere and the kernel-trust report marks it), splitting the traces into smaller lemmas, or `simp only` with a curated lemma set. Measure first (one timed `lake env lean` of the file on legion-cachy).

**Impact:** Potentially minutes per full build and per ItFromBit-path rebuild if the traces are near their budget; unknown until measured. Also removes a large undisclosed kernel-time sink from a module the kernel-trust report already flags for native_decide.

**Risk:** Switching to native_decide widens the compiler-trusted surface (kernel-trust report, prop-2026-09-09-003 found an @[implemented_by] unsoundness in the same bfRun chain), so prefer decide/smaller simp sets. Low risk if proofs stay kernel-checked.

**Governance:** Refactoring proofs within one file without changing statements is level 1; if the fix needs a new module or changes a statement it becomes level 2.

**Prior art:** prop-2026-09-09-003 (approved: @[implemented_by] on bfRun not spec-equal); .kernel-trust-report.json (37 native_decide sites, 8 with explicit disclosure); no proposal addresses heartbeat budgets.

**Evidence:** scan_summary.txt (16 files with overrides, max 800000000); `git grep -n 'set_option maxHeartbeats'` listing (40 sites); GapCorrectnessComputation.lean:404-423, 564 (context printed in notes); fanin.txt hubs: GapCorrectnessComputation 71 transitive dependents. No timing data in the repo, so the cost is inferred from the heartbeat budget, not measured.

**Verifier checks:** git grep census: 58 `set_option maxHeartbeats N` sites in 16 files (not 40), nine 800,000,000 sites at GapCorrectnessComputation.lean:404,411,420,564,577,590,603,773,788 (not four), 6.4M x5 confirmed; plus `maxHeartbeats 0` at CompassionateDecisionAudit.lean:68 and synthInstance.maxHeartbeats 320000 at SchrodingerEquation.lean:155. Graph: GapCorrectnessComputation 71 transitive dependents excl. root — matches. The module was replayed, not built, in the Mac run (only TuringComplete 9.0 s appears), so no timing exists. prop-2026-09-09-003 approved.

**Prior art found by verifier:** prop-2026-09-09-003 (approved); .kernel-trust-report.json native_decide sites; no proposal addresses heartbeat budgets.
</details>

### LEANBUILD-10 — Clear the 165 deprecation warnings now and decide the fate of the 2,534 longLine warnings that are half of every build log

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L1 (orig L1) · effort M · action change

**Verified:** Confirmed 5,291 warnings per build, 2,534 longLine (48%) and 165 deprecations (120 push_neg in 54 files); fix deprecations now (L1) and decide longLine policy (lakefile switch = L2) to make real warnings visible.

**Corrections:** 198 (not 202) PhysProof files disable linter.style.longLine locally; the rest holds.

**Assessment:** Deprecation renames are same-semantics L0/L1 fixes and are prerequisite debt for LEANBUILD-08; the longLine decision (reformat vs one-line lakefile switch) is a style-policy L2 call with merge-conflict risk if reformatting 200 files under concurrent worktrees. Honest surfaces unaffected.

<details><summary>Investigator detail</summary>

**Description:** Mechanically fix the deprecations before any toolchain hop: `push_neg` -> `push Not` (120 warnings; 113 source lines in 54 files), `Matrix.isHermitian_iff_isSymmetric` -> `isSymmetric_toEuclideanLin_iff.symm` (15), `EuclideanSpace.single_apply` -> `PiLp.single_apply` (11), `unitary.mem_iff` -> `Unitary.mem_iff` (5), the deprecated import in PhysProof/Physics/Quantum/CoulombAction.lean:1, and the rest (14 identifiers total). Separately, pick one of: reformat long lines (202 files already opt out locally), or set `weak.linter.style.longLine = false` in lakefile.toml (one line) — either removes ~7,600 of ~47,000 log lines per build and makes real warnings visible.

**Impact:** Deprecation fixes are prerequisite upgrade debt (become hard errors after Mathlib's removal window) — small now, larger after LEANBUILD-08. Log-noise reduction is mostly ergonomics/tokens: every agent that reads .last-build-output pays for ~7.6k irrelevant lines.

**Risk:** Low for deprecations (same-semantics renames; `push Not` is the documented replacement). Reformatting long lines across 200+ files risks merge conflicts with concurrent worktrees; prefer the lakefile switch if the style gate is not valued.

**Governance:** Deprecation renames are L0/L1 formatting-class fixes (no statement change). Disabling a linter in lakefile.toml is a build-option/style decision -> L2.

**Prior art:** prop-2026-08-02-006 rationale item (4) already lists the deprecated-module import debt; scripts/run-lint.sh:12 explains mathlibStandardSet handles syntax linters at build time. No directive sets a longLine policy (git grep -i longLine -- DIRECTIVES.md AGENTS.md docs -> 0).

**Evidence:** META/wilson-glossary-integration-2026-10-12/private-full-build.log: 5,291 warnings — longLine 2,534 (48%), style.show 524, unusedSimpArgs 517, flexible 413, whitespace 256, unusedSectionVars 193, unusedTactic 154, unusedVariables 132, deprecated 165 (breakdown above); 5,097 'Note: This linter can be disabled' lines; log 47,482 lines / 5.8 MB; parsed by scripts/lake-build.sh, lean-oracle.sh, watch-build.sh, brute-prove.py, next_priority.py, check-doc-staleness.py, extract-carryforward.py, graph-audit.py. git grep -lE 'linter.style.longLine' -- 'PhysProof/**/*.lean' -> 202 files already disable it locally. Per-file: SOConnectivity 171, FockSpace 169, TuringComplete 166, Curvature 155, SpecialOrthogonalGroup 138.

**Verifier checks:** Full .last-build-output: 5,291 warnings; per-linter notes longLine 2,534, style.show 524, unusedSimpArgs 517, flexible 413, whitespace 256, unusedSectionVars 193, unusedTactic 154, unusedVariables 132, unreachableTactic 71, unnecessarySeqFocus 61, emptyLine 42, nativeDecide 34, maxHeartbeats 30, unusedFintypeInType 27; 165 'has been deprecated' identifier warnings (push_neg 120, Matrix.isHermitian_iff_isSymmetric 15, EuclideanSpace.single_apply 11, unitary.mem_iff 5, IsSelfAdjoint.spectrum_nonempty 3, ...) plus 4 deprecated-module import lines; push_neg in source: 113 lines / 54 files. Files opting out of longLine locally under PhysProof/: 198.

**Prior art found by verifier:** prop-2026-08-02-006 rationale item (4) lists the deprecated-module import debt; scripts/run-lint.sh:12 (per investigator); no directive sets a longLine policy.
</details>

### LEANBUILD-09 — Validation partition: add a `build-core` target rather than a second lean_lib; first untangle the 10 core modules that import *Test files

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action add

**Verified:** Validation (104 modules, 54k lines) is 47% of Mac compile-seconds (not 67%); 8 core modules import *Test modules so a lean_lib split is unclean — a `make build-core` target (L2) is the safe form; keep certification on the full build.

**Corrections:** 8 (not 10) core modules import *Test modules; 9 import any Validation module directly; 18 transitively. Validation accounts for 47% (not 67%) of Mac compile-seconds, and that share is dominated by the wholesale-import contention cost (LEANBUILD-01).

**Assessment:** Reasonable: a `make build-core` target changes nothing certified and is L2 under the s837 blanket; a lean_lib split would alter the always-built surface and touch four single-root tools, so L3 if ever pursued. Benefit is satellite-only and shrinks once LEANBUILD-01 lands.

<details><summary>Investigator detail</summary>

**Description:** Add a Makefile target (e.g. `make build-core`) that runs scripts/lake-build.sh with the non-Validation root modules as explicit targets, so satellites can iterate without compiling the 90 test modules; keep `lake build` (default target, all 719 modules incl. tests) as the only thing CI and close-out certify. A real second `lean_lib PhysProofValidation` is possible but currently unclean: 10 non-Validation modules import *Test modules (ThermoTriangle -> 4 tests; Holography.AreaTheorem/BekensteinBousso/AreaTheoremGW250114 -> 3; Pregeometry.Triangle -> 3; Awareness.Empirical -> 3; Interactive.Explore -> 3; Metatheory.CommonModelCompiled -> 1; Computable.HydrogenDiracEnclosure -> 1) and the layer gate documents that as design. If the owner later wants the lib split, those edges must move to data modules (Measurements) first, and check-orphans.sh, _build_status.py `_REQUIRED`, _session-lib.sh and the root `#lint` need a second root.

**Impact:** Satellite iteration skips ~54k lines / 90 modules (~7,900 compile-seconds on the Mac today, ~1,000 after LEANBUILD-01); no benefit for the certified full build. Secondary benefit: makes the core -> test import edges explicit as a policy decision.

**Risk:** Low for the Makefile target (nothing certified changes). Medium for a lean_lib split: changes what 'build green' means unless CI keeps both targets; honesty surfaces (validation-as-proof paper, Validation.Unified/Omnibus aggregators) must stay in the certified build.

**Governance:** New Makefile target = L2 (s837 blanket applies). Splitting the lean_lib / moving modules between PhysProof/ subtrees would be L3 (restructure PhysProof/ tree, changes the always-built surface).

**Prior art:** scripts/check-architecture-layers.py (s879) and docs/ARCHITECTURE.md define Validation as an exempt crosscut; prop-2026-05-29-001 (expired) shows the project treats default-build membership as count-affecting and owner-gated.

**Evidence:** graph.py: Validation 104 modules / 54,127 lines (90 *Test + 14 framework); non_validation_depending_on_validation = 18 (17 reach only the framework, 10 import *Test modules — list in graph-results.json cross_dep_direct_validation_imports). scripts/check-architecture-layers.py:16-21: 'EXEMPT: Validation … Foundations imports its Measurements back for the Triangle families'. Single-root couplings: scripts/check-orphans.sh:2,48-54; scripts/_build_status.py:50 `_REQUIRED = ('PhysProof.lean', …)`; scripts/_session-lib.sh:131,156; PhysProof.lean ends with `#lint` over 19,718 declarations; 64 tracked files mention PhysProof.lean. Mac sample: Validation = 67% of compile seconds, but that is mostly the wholesale-import floor (LEANBUILD-01), not test proofs.

**Verifier checks:** Graph: Validation 104 modules / 54,127 lines / 90 *Test modules. Non-Validation modules importing *Test modules directly = 8 (Awareness.Empirical, Holography.AreaTheorem, AreaTheoremGW250114, BekensteinBousso, ThermoTriangle, Metatheory.CommonModelCompiled, Pregeometry.Triangle, Interactive.Explore); importing any Validation module directly = 9 (+Computable.HydrogenDiracEnclosure -> a non-Test Validation module); transitively touching Validation = 18. scripts/check-architecture-layers.py:16-21 EXEMPT text confirmed. Single-root couplings confirmed: check-orphans.sh:2,48; _build_status.py:50 _REQUIRED; _session-lib.sh:131,156; root `#lint` over 19,769 declarations in the log. Full-log Validation share of Built-seconds = 47%. Lake has no -j.

**Prior art found by verifier:** scripts/check-architecture-layers.py (Validation EXEMPT by design); docs/ARCHITECTURE.md and prop-2026-05-29-001 (expired) per investigator.
</details>

### LEANBUILD-11 — quantumInfo: 47 fork modules (~20k lines) compile from source on every fresh checkout for 7 imported modules

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action add

**Verified:** Confirmed 47 fork modules build from source for 7 imported modules and Lake 5.0 does offer `lake cache put`/--try-cache; impact is unmeasured (tens of minutes per clean checkout at most) — time it on legion before adding cache infrastructure (L2).

**Corrections:** None; the compile-time impact remains an estimate with no measurement anywhere.

**Assessment:** Reasonable to measure first on legion; an artifact cache is new infrastructure needing a commit-bound trust story consistent with docs/REPRODUCIBILITY.md; module-structure changes belong to the fork's own repo. L2 under the s837 blanket; low confidence stands.

<details><summary>Investigator detail</summary>

**Description:** Reduce the from-source cost of the Lean-QuantumInfo fork for fresh checkouts/CI: either (a) publish built artifacts for the pinned rev via Lake's package cache (`lake cache put` / `--try-cache`, present in this Lake 5.0.0) from legion to a self-hosted bucket, or (b) check whether the 5 PhysProof importers can be served by fewer fork modules (they import Finite.Entropy.VonNeumann x3, MState x2, Entropy.SSA x2, Qubit.Basic, Entanglement, CPTPMap.CPTP, CPTPMap.Bundled — the closure still pulls Entropy.Relative 2,275 lines, ForMathlib.Matrix 1,598, HermitianMat.CFC 1,423, SSA 1,295, Majorization 1,010). Measure the fork's compile time on legion before choosing.

**Impact:** Estimate only (no fork timing recorded): tens of minutes per clean-checkout CI run or new satellite; zero effect on incremental builds where the fork's oleans persist.

**Risk:** Low-medium: a remote artifact cache is new infrastructure with its own trust story (artifacts must be commit-bound, matching docs/REPRODUCIBILITY.md's credential-free verification promise).

**Governance:** New dependency/infrastructure (artifact cache) is L2 under the s837 tooling blanket; touching the fork's module structure is a change in a separate public repo and should be proposed there.

**Prior art:** lakefile.toml comment and docs/REPRODUCIBILITY.md (public fork, exact pin, credential-free checkout); s920 DIRECTIVES approval of the public quantumInfo fork and clean-checkout CI; 2efa26b3b 2026-07-29 pinned the fork.

**Evidence:** Wilson log job breakdown: QuantumInfo 47 modules (plus ClassicalInfo lib built under .lake/packages/quantumInfo/.lake/build/lib/lean/); lines per module from .lake/packages/quantumInfo/**.lean (sorted list in notes.md Q8). git grep -lE '^import QuantumInfo' -- 'PhysProof/**/*.lean' -> 5 files, 7 distinct modules. No cache exists for the fork (lake exe cache covers Mathlib only; verify-checkout.py:81,85 runs cache get then lake-build.sh). .lake/packages/quantumInfo/.lake/build = 176 MB.

**Verifier checks:** git grep: 5 PhysProof files import 7 distinct QuantumInfo modules (Entropy.VonNeumann x3, MState x2, Entropy.SSA x2, Qubit.Basic, Entanglement, CPTPMap.CPTP, CPTPMap.Bundled). .last-build-output: 47 QuantumInfo + 4 ClassicalInfo modules built/replayed. Lake v4.30.0-rc1 help (WebFetch) and libLake_shared strings: `lake cache get|put|add|clean|services|stage...`, --try-cache/--no-cache, LAKE_CACHE_* env vars exist. Fork lakefile requires mathlib @ v4.30.0-rc1. No fork compile timing exists (fork modules were replayed in the Mac run).

**Prior art found by verifier:** lakefile.toml comment + docs/REPRODUCIBILITY.md (public fork, exact pin); s920 directive on the public fork (per investigator).
</details>

### LEANBUILD-08 — Toolchain: the owner-approved hop off the v4.30.0-rc1 release candidate was never executed and its target is now three stable releases stale

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L3 (orig L3) · effort L · action change

**Verified:** Confirmed: pin v4.30.0-rc1 since 2026-04-10, approved L3 hop (prop-2026-08-02-006 -> v4.32.2) never executed (0 JOURNAL hits), Lean stable now v4.35.0 (12 Oct) while Mathlib's newest tag is v4.35.0-rc4 — re-decide the target (v4.34.1 or v4.35.0) and stage it on legion.

**Corrections:** Mathlib has no v4.35.0 tag yet (only v4.35.0-rc4), so the executable stable target today is v4.34.1 unless the team waits for the v4.35.0 tag. The approved proposal itself states the hop is maintenance with no spectral-theory gain, and the owner's record (memory) notes 199 native_decide sites at approval time vs 175 tactic lines now.

**Assessment:** Correct: the approval exists but for a superseded target, so a fresh L3 owner decision on the version is required; staging (4.31 defeq, 4.32 do-elaborator in Util/Assert*, 4.33 respectTransparency flip) and the lockstep fork hop are as the proposal describes; clear deprecations first (LEANBUILD-10); guard with kernel-trust and unchanged sorry/proof-kind counts. Needs legion.

<details><summary>Investigator detail</summary>

**Description:** Re-approve a target and execute: Lean stable is v4.35.0 (2026-10-12); Mathlib's newest version tag is v4.35.0-rc4 (2026-10-06) with the v4.35.0 tag expected within days — stage per the approved plan (4.31 defeq/transparency breaks, 4.32 do-elaborator breaks in Util/Assert*.lean, 4.33 flips backward.isDefEq.respectTransparency.types) and bump the Lean-QuantumInfo fork in lockstep. Clear the 165 deprecations first (LEANBUILD-10) since they become errors after Mathlib's deprecation window. Keep the guard the proposal names: `make kernel-trust` + unchanged sorry/proof-kind counts, because 175 native_decide tactic sites are compiler-trusted.

**Impact:** Stops the compounding migration bill (~1,200 Mathlib commits/month; the 4.30 hop cost 12 files/171 lines + 11/119 in the fork at 1,189 commits) and removes the reproducibility exposure of a 6-month-old rc pin whose Mathlib cache the CI receipt (.build.yml -> verify-checkout.py:81 `lake exe cache get`) depends on. Low direct build-time gain (the proposal measured no relevant Mathlib additions).

**Risk:** Medium-high: name churn across ~50-100 files in two repos; silent native_decide/implemented_by semantic drift (compiler-trusted); must be staged and bisectable. Needs legion.

**Governance:** Toolchain/Mathlib pin changes are L3 ('propose and wait'); an approval exists but for a superseded target, so a fresh owner decision on the target version is required.

**Prior art:** prop-2026-08-02-006 (approved, unexecuted); META/audit-2026-09-03/DIGEST-critical-major.md; docs/REPRODUCIBILITY.md (cache-based verification).

**Evidence:** git log -- lean-toolchain: last change 29ebd774e 2026-04-10 (v4.29.0-rc6 -> v4.30.0-rc1). .proposals.json prop-2026-08-02-006: level 3, status approved (Mischa 2026-08-02, s785), target v4.32.2 via v4.31.0; `git grep -E 'v4\.32\.2|v4\.31\.0' -- JOURNAL` -> 0 hits (only META/audit-2026-09-03/DIGEST-critical-major.md mentions it). WebFetch github.com/leanprover/lean4/releases: v4.35.0 (Latest, 12 Oct), v4.34.1 (24 Sep), v4.34.0 (14 Sep), v4.33.1 (21 Aug). quantumInfo lakefile.lean: require mathlib @ v4.30.0-rc1; lake-manifest pins the fork at c5b75059d. Latest log deprecations: 165 (push_neg 120, Matrix.isHermitian_iff_isSymmetric 15, EuclideanSpace.single_apply 11, 4 deprecated-module imports of which 1 remains in source: PhysProof/Physics/Quantum/CoulombAction.lean:1). 30 `backward.isDefEq.respectTransparency` overrides in 10 files already pre-empt the 4.33 default flip.

**Verifier checks:** lean-toolchain = leanprover/lean4:v4.30.0-rc1, last changed 29ebd774e 2026-04-10. .proposals.json prop-2026-08-02-006: level 3, approved 2026-08-02 (s785), target v4.32.2 via v4.31.0, rationale quotes the 4.31/4.32/4.33 break profile and 'buys nothing strategically', resolution 'execute in s785'; `git grep -E 'v4\.32\.2|v4\.31\.0' -- JOURNAL` = 0; DIRECTIVES.md has no toolchain text. WebFetch github.com/leanprover/lean4/releases: v4.35.0 Latest 12 Oct, v4.34.1 24 Sep, v4.34.0 14 Sep, v4.33.1 21 Aug. WebFetch mathlib4/tags: no v4.35.0 tag, newest v4.35.0-rc4 (06 Oct). .lake/packages/quantumInfo/lakefile.lean:6 requires mathlib @ v4.30.0-rc1. Full log: 165 identifier deprecations (push_neg 120 = 113 source lines/54 files, Matrix.isHermitian_iff_isSymmetric 15, EuclideanSpace.single_apply 11, unitary.mem_iff 5) + 4 deprecated-module import lines. Pinned Mathlib commit 0c154d67 dated 2026-04-04.

**Prior art found by verifier:** prop-2026-08-02-006 (approved 2026-08-02, unexecuted); META/audit-2026-09-03/DIGEST-critical-major.md (per investigator); docs/REPRODUCIBILITY.md cache-based verification; owner memory records the fork-hop cost.
</details>

### QA-4 — Execute (and re-target) the approved toolchain bump: v4.30.0-rc1 is six months old; upstream QuantumInfo now lives in Physlib

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L3 (orig L3) · effort L · action change

**Verified:** Pins are v4.30.0-rc1/Mathlib 2026-04-04 while stable is v4.35.0 (2026-10-12), 4853 Mathlib commits behind; approved L3 prop-2026-08-02-006 never executed; refresh it toward v4.34.1/v4.35.0 and evaluate Physlib's QuantumInfo.

**Corrections:** All central facts hold. One sentence is speculation and should be dropped or marked as such: 'Mathlib cache for old RCs is the first thing upstream stops serving' was not verified (cache availability for v4.30.0-rc1 was not tested). The 4853-commit gap is measured against Mathlib tag v4.35.0-rc4 (no v4.35.0 Mathlib tag existed in the fetched list), and the 50-90 files / 700-1200 lines figure is an unmeasured linear extrapolation, as the finding itself says. Note Lean-QuantumInfo upstream is not archived (pushed 2026-09-10 on some ref) though its default branch stopped 2026-05-05.

**Assessment:** Right call: refresh the approved-but-stale L3 proposal to a current stable (v4.34.1 matches Physlib today; v4.35.0 is 1 day old) rather than silently executing the v4.32.2 target, and evaluate replacing the 475-commit private fork with Physlib's QuantumInfo lib (requires a module-level declaration diff first). Lockstep items are real: tests/coordination/lean/lean-toolchain, envcheck's checker toolchain rewrite, and the fork's branch named in docs/REPRODUCIBILITY.md:7-9. Staged tag-by-tag with build receipts, as the original proposal prescribed. Also note the QA-5 interaction: a newer toolchain does not yet fix leanchecker's missing worker cap.

<details><summary>Investigator detail</summary>

**Description:** PhysProof pins a release candidate (leanprover/lean4:v4.30.0-rc1, Mathlib 0c154d67 from 2026-04-04). Stable v4.30.0 shipped 2026-05-26 and was never taken; today's stable is v4.35.0 (released 2026-10-12), with v4.34.1 (2026-09-24) the previous stable. prop-2026-08-02-006 was APPROVED by Mischa on 2026-08-02 (L3) to move to v4.32.2 via v4.31.0 but was never executed — the pin is unchanged and its own target is now three versions stale. The same proposal measured the last hop (1189 Mathlib commits) at 12 files/171 lines in PhysProof plus 11 files/119 lines in the Lean-QuantumInfo fork; the current gap is 4853 Mathlib commits (~4.1x), so a rough estimate (not measured) is 50-90 files / 700-1200 lines across both repos, staged over 2-3 intermediate tags. Two linked facts change the plan: (1) the fork's upstream (Timeroot/Lean-QuantumInfo) merged into leanprover-community/physlib in March 2026 and says 'work on this repository is essentially done'; Physlib (pushed 2026-10-12) builds a `QuantumInfo` lean_lib on Lean v4.34.1 / Mathlib v4.34.1 — a candidate replacement for the privately maintained fork at the next hop. (2) tests/coordination/lean/lean-toolchain and the envcheck replay helper must move in lockstep (envcheck.sh:108 rewrites the checker toolchain). Recommendation: refresh the approved proposal to target v4.34.1 (matching Physlib) or v4.35.0, evaluate `require Physlib` (or its QuantumInfo subtree) versus re-porting the fork, and record the migration as a dated receipt.

**Impact:** Removes the growing porting debt (each skipped stable adds name-churn fixes), gets off an RC that upstream never supports, and — if Physlib absorbs the quantumInfo dependency — retires a 475-commit private fork that must be re-ported on every bump. Also unblocks puppeteer/wrangler currency indirectly (Mathlib cache for old RCs is the first thing upstream stops serving).

**Risk:** High for a one-shot jump (hundreds of lines of name churn across ~730 files; build on the Mac takes ~44 min per iteration, ~25 min on legion); medium when staged tag-by-tag with the fork or Physlib bumped first. Physlib's QuantumInfo may have renamed or dropped declarations the project uses — needs a module-level diff before committing to it.

**Governance:** Toolchain/Mathlib pin changes are explicitly L3 ('propose and wait'); the 2026-08-02 approval exists but its target is stale and the Physlib option is new, so a refreshed proposal is required rather than silent execution. Swapping the quantumInfo dependency for Physlib is also a 'new dependency' (L2) inside the L3 toolchain change.

**Prior art:** prop-2026-08-02-006 (approved 2026-08-02, unexecuted); META/audit-2026-09-03/raw/verdicts/toolchain-and-deps__audit.jsonl (TC-001..TC-010, bodies not readable as plain text here); docs/REPRODUCIBILITY.md names the fork's physproof-lean-4.30 branch; reservoir.lean-lang.org/@Timeroot/quantumInfo carries the 'now part of Physlib' notice.

**Evidence:** lean-toolchain = leanprover/lean4:v4.30.0-rc1; lakefile.toml mathlib rev v4.30.0-rc1; lake-manifest.json mathlib rev 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7 (`git -C .lake/packages/mathlib log -1` -> 2026-04-04). api.github.com/repos/leanprover/lean4/releases: v4.35.0 2026-10-12 (prerelease false), v4.34.1 2026-09-24. api.github.com/repos/leanprover-community/mathlib4/compare/v4.30.0-rc1...v4.35.0-rc4: total_commits 4853. .proposals.json prop-2026-08-02-006 status approved, rationale quotes 'v4.30.0 stable shipped 2026-05-26 and was never taken... 12 files/171 lines + 11 files/119 lines'. Fork: `git -C .lake/packages/quantumInfo log` 475 commits, 472 by upstream authors, fork point 2026-03-24; upstream commits since: 19, last 2026-05-05 'README: Point to Physlib'; README: 'merged with PhysLean... formed Physlib... work on this repository is essentially done'. raw.githubusercontent.com/leanprover-community/physlib/master/lean-toolchain = leanprover/lean4:v4.34.1; lakefile.toml lean_libs Physlib, PhyslibAlpha, QuantumInfo; mathlib rev v4.34.1. tests/coordination/lean/lean-toolchain = v4.30.0-rc1.

**Verifier checks:** lean-toolchain and tests/coordination/lean/lean-toolchain both leanprover/lean4:v4.30.0-rc1; lakefile.toml mathlib rev v4.30.0-rc1 and quantumInfo c5b75059d5 (public sr.ht URL); lake-manifest.json mathlib 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7 (compare base_commit dated 2026-04-04). GitHub releases JSON: v4.35.0 2026-10-12 (prerelease false), v4.34.1 2026-09-24, v4.34.0 2026-09-14, v4.30.0 2026-05-26, v4.30.0-rc1 2026-04-01. Mathlib compare v4.30.0-rc1...v4.35.0-rc4: total_commits 4853. .proposals.json prop-2026-08-02-006: level 3, status approved (plan approval 2026-08-02), target v4.32.2 via v4.31.0, quotes '12 files/171 lines + 11 files/119 lines' for the last hop; pin unchanged so unexecuted. Fork (read-only git in .lake/packages/quantumInfo): 475 commits, 3 by mischa (2026-03-31, 2026-04-10 x2), last upstream commit 9b74fd9 2026-03-24. Upstream commits since fork: 19, last 2026-05-05 'README: Point to Physlib'; README says merged into Physlib March 2026, 'work on this repository is essentially done' (repo not archived, pushed_at 2026-09-10). GET raw.githubusercontent.com physlib master lean-toolchain = leanprover/lean4:v4.34.1; lakefile.toml mathlib v4.34.1 with lean_libs Physlib/PhyslibAlpha/QuantumInfo. envcheck.sh:108 rewrites the checker toolchain.

**Prior art found by verifier:** prop-2026-08-02-006 (approved 2026-08-02, unexecuted; records 'v4.30.0 stable shipped 2026-05-26 and was never taken'); META/audit-2026-09-03/raw/verdicts/toolchain-and-deps__audit.jsonl (TC-001..TC-010, bodies not readable as plain text); docs/REPRODUCIBILITY.md:7-11 names the fork's physproof-lean-4.30 branch and the Timeroot upstream; a JOURNAL/continuity record documents a v4.30.0-rc1 exported-axiom-cache bug (CollectAxioms), an independent reason to leave the RC.
</details>

### QA-5 — Kernel replay builds an archived external lean4checker although `leanchecker` ships in the toolchain

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Upstream lean4checker is archived, but built-in leanchecker (v4.30.0-rc1..v4.35.0) has no worker cap (one task per module) and would revive the 48 GB s803 replay; keep the pinned checker, mirror it, revisit the swap later.

**Corrections:** Upstream lean4checker is already archived (GitHub archived: true), not merely 'will be archived'. The parity caveat the finding asked to verify is now resolved negatively: the built-in leanchecker has no --num-workers on any toolchain through v4.35.0 and spawns one replay task per module, bounded only by the runtime thread pool (hardware threads), i.e. exactly the s803 configuration that cost 48 GB RSS + 10 GB swap on 12 threads; ENVCHECK_WORKERS=1/2 cannot be expressed. The pinned external checker, though archived, is the only one with the sliding-window cap. The '14 tracked files' count was for a narrow path set; 35 tracked files mention lean4checker repo-wide (most are docs/records).

**Assessment:** Do not migrate yet. The simplification is real but the memory regression would be severe on both legion (62 GB) and the Mac (18 GB), and the replay is a trust anchor cited in receipts. Better actions: (1) record in docs/REPRODUCIBILITY.md that the replay helper depends on an archived upstream at a frozen revision; (2) mirror the pinned revision to the project's sr.ht account (or vendor it) so envcheck's install step does not depend on GitHub retaining an archived repository; (3) re-evaluate when leanchecker gains a worker cap (or file the upstream request). If a comparison run is still wanted, it must be done with a thread-pool throttle and a recorded side-by-side receipt. L2 proposal is the right level.

<details><summary>Investigator detail</summary>

**Description:** scripts/envcheck.sh (the project's deepest honesty check) clones github.com/leanprover/lean4checker at the pin in scripts/lean4checker-revision, rewrites its lean-toolchain and `lake build`s it from source (lines 96-117), then runs `lake env .lake/lean4checker/.lake/build/bin/lean4checker --num-workers=N PhysProof` (lines 397/399). verify-checkout.py:141-147 fails the receipt if that checkout is missing or at another revision. The pinned commit's own message is 'doc: deprecation notice — leanchecker is now built into Lean'; the upstream README says the repository is deprecated and will be archived, and that `leanchecker` ships with every toolchain from v4.28.0 (`lake env leanchecker [--fresh] <module>`). The binary is present in the installed v4.30.0-rc1 toolchain. Migrating removes a network clone, a from-source Lake build, a pin file, one receipt error path and the s804 toolchain-rewrite hack. Caveat to verify first: `strings` on the built-in binary shows only --fresh/--verbose, not --num-workers, so worker parallelism and memory (15 GiB high-water with 2 workers / 575 s on legion in s932) must be re-measured before the swap; keep the fingerprint cache and TIMEOUT semantics unchanged.

**Impact:** Simplifies the reproducibility chain for every fresh clone and CI job (one fewer repository, no second Lake build), removes dependence on an archived upstream, and shrinks verify-checkout's receipt logic; neutral on proof trust (same kernel re-check, now maintained inside Lean itself).

**Risk:** Medium: the replay is a trust anchor cited in receipts and journals; flag/perf parity (--num-workers, wall time, RSS) is unverified. Mitigate by running both checkers on the same tree once and recording the comparison in a receipt before switching.

**Governance:** Detector/replay wiring is infrastructure tooling under the s837 blanket L2, but because it changes how the project's kernel-replay evidence is produced it should be filed as a proposal with a side-by-side receipt rather than executed silently; no Lean statement or public count changes.

**Prior art:** scripts/envcheck.sh header (s803/s804/s920 guards); docs/REPRODUCIBILITY.md ('The replay helper is pinned in scripts/lean4checker-revision'); tests/envcheck-wrapper-regression.sh covers the wrapper; no proposal in .proposals.json mentions leanchecker.

**Evidence:** scripts/lean4checker-revision = 91a7f0e8e9dffe927089f5a6edcfeeb8a0e07709; `git -C .lake/lean4checker log -1` -> '91a7f0e 2026-03-25 doc: deprecation notice — leanchecker is now built into Lean'. github.com/leanprover/lean4checker README (fetched 2026-10-12): deprecated, replaced by built-in `leanchecker` since v4.28.0. `ls ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/bin/` includes leanchecker. `strings .../bin/leanchecker | grep -E '^--'` -> --fresh, --verbose only. scripts/envcheck.sh:102-111 (git init/fetch/checkout + lake build), :108 (toolchain rewrite), :397,399 (--num-workers), header comment: 'two workers replayed 634 modules in 575 seconds with a recorded 15 GiB resident high-water mark'. scripts/verify-checkout.py:141-147. 14 tracked files reference lean4checker (`git grep -l -F lean4checker -- scripts Makefile docs tests .build.yml AGENTS.md DIRECTIVES.md`).

**Verifier checks:** scripts/lean4checker-revision = 91a7f0e8e9dffe927089f5a6edcfeeb8a0e07709; `git -C .lake/lean4checker log -1` = 91a7f0e 2026-03-25 'doc: deprecation notice — leanchecker is now built into Lean'. GitHub API (prior fetch web/l4c.json): archived: true, pushed_at 2026-03-25; README confirms built-in leanchecker since v4.28.0. Quoted scripts/envcheck.sh:94-117 (git init/fetch/checkout, toolchain rewrite at :108, lake build), :397/:399 (`--num-workers=$ENVCHECK_WORKERS`), :78-79 (s932: 2 workers, 634 modules, 575 s, 15 GiB), scripts/verify-checkout.py:141-147 (receipt error on missing/mismatched checker). ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/bin/leanchecker exists (77,984 B); `strings` shows only --fresh/--verbose. Read .lake/lean4checker/Main.lean:60-66 (parseNumWorkers, default 8, sliding-window pool). Fetched src/LeanChecker.lean from leanprover/lean4 at v4.30.0-rc1, v4.34.1 and v4.35.0: all three push `IO.asTask (replayFromImports m)` for every matched module with no worker cap (lines 106-109 / 108 / 124); v4.35.0 adds only --from-export and --silent. Counted 35 tracked files referencing lean4checker repo-wide.

**Prior art found by verifier:** scripts/envcheck.sh header (s803/s804/s920/s932 guards and measurements); docs/REPRODUCIBILITY.md ('The replay helper is pinned in scripts/lean4checker-revision'); tests/envcheck-wrapper-regression.sh covers the wrapper; no proposal in .proposals.json mentions leanchecker.
</details>

## 6. Cut per-session agent context

### DOCS-01 — Move the three deep-dive briefing sections (54% of .session-briefing.md) to the existing lazy-loaded REFERENCE sidecar and stop pointing agents at the top of heartbeats.md

**Verdict:** corrected · **impact** 4 (orig 4) · **level** L3 (orig L2) · effort S · action change

**Verified:** Verified: 3 INVESTIGATIVE sections = 73,448 B (54.3%) of the 135 KB s916 briefing and a REFERENCE sidecar exists; file the tier move as L3 (reverses approved surfacing), keep top-N dead-ends inline; fix heartbeats pointer (L1).

**Corrections:** Byte figures are from a stale, untracked s916 artifact built by the pre-s920 composer (HEAD adds 'Connected session records', 'Recorded decisions', 'Statement repairs' sections), so 54% is approximate at HEAD; tier assignment at HEAD is confirmed by the tracked manifest. compose-briefing.py:2498-2499/2705 cites are off by a few lines (L2495-2500, L2704-2707). Governance: the tier move reverses an approved surfacing decision (prop-2026-04-24-004) and relocates >50% of the default briefing; the cited precedent (prop-2026-09-11-001) was itself FILED as a proposal, not executed under the s837 blanket, whose text covers deploy plumbing, mirror verification, detector wiring, meta-review items and lifecycle scripts. Under AUTONOMY.md:27/86 this is L3 (propose and wait); the heartbeats pointer wording is L1.

**Assessment:** Sound and information-preserving (sidecar already exists; nothing deleted). Keep a top-N dead-ends excerpt in the main file and update the loop protocol pointer. Replacing the 'start at the top' heartbeats instruction with the newest 1-3 heartbeat bodies or an explicit `sed -n 1,120p heartbeats.md` is correct — a whole-file Read of a 2.86 MB file cannot satisfy the Read cap. File as an L3 proposal; the pointer fix can land at L1.

<details><summary>Investigator detail</summary>

**Description:** scripts/compose-briefing.py already writes a BRIEF/AWARENESS/INVESTIGATIVE main file plus a lazy-loaded `.session-briefing.reference.md` sidecar (compose-briefing.py:2498-2499, 2705). Three INVESTIGATIVE blocks — Statement triage (L2646), Dead-ends index (L2650) and Cross-session digest (last 80 sessions) (L2659) — are 73,448 of 135,233 bytes (54%) and sit 65-128 KB into the file, after the load-bearing BRIEF layer ends (~39 KB). Appending them to the reference sidecar (and leaving a 5-line pointer plus the top-3 dead-ends in the main file) makes the main briefing ~62 KB (~15k tokens) with no information lost. Second, `s_heartbeat_digest` (compose-briefing.py:2585) tells the reader to open `heartbeats.md` 'at the source … start at the top'; the file is 2.86 MB (first 2000 lines = 259,901 B), so a compliant whole-file Read returns ~25k tokens of truncated page. Replace the instruction with the newest 1-3 heartbeat bodies inlined (the latest is 4,115 B) or a `sed -n` range command, and keep the pointer to Claude.Nature.md. Estimated saving: ~18k tokens/session from the tier move, plus up to ~25k whenever an agent obeys the heartbeats instruction.

**Impact:** ~18k tokens saved on every session start (and every loop iteration that re-reads the briefing); ~25k more whenever the heartbeats instruction is followed; the BRIEF layer's ranked targets stay above the fold instead of being followed by 73 KB of history.

**Risk:** The dead-ends index was deliberately surfaced in s311 (prop-2026-04-24-004) so autonomous iterations skip targets with 2+ failed attempts; keep a top-N excerpt in the main file and the session-loop protocol's step 2 pointer ('Skip targets with 2+ failed attempts') must be updated to name the sidecar. Reference-tier content is read only on demand, so anything load-bearing must stay in the main file.

**Governance:** Moving sections between existing tiers is a minor composer change under the s837 blanket L2 for infrastructure/tooling (DIRECTIVES.md:112-121), with precedent prop-2026-09-11-001 (approved L2: demote the R4 gate out of BRIEF tier). If the owner reads it as a 'redesign of the briefing composer' it is L3 (AUTONOMY.md:86). Wording change to the heartbeats pointer is L1.

**Prior art:** prop-2026-04-24-004 (approved L1, dead-ends index surfaced to briefing); prop-2026-09-11-001 (approved L2, demote R4 gate out of BRIEF tier); docs/BRIEFING-SYSTEM.md § Section ordering (attention economics) 'first ~10KB load-bearing' (L235); META/heartbeat-rsi-audit-2026-06-18.md; reports/lei-audit-2026-08-29/shard-D2.md notes DASHBOARD-GUIDE as the heaviest attention cost.

**Evidence:** Section sizes: `python3` split of .session-briefing.md on '## ' → Cross-session digest 31,978 B; Dead-ends index 29,151 B; Statement triage 12,319 B; LLM narrative 10,092 B; cumulative offsets: BRIEF layer ends 38.9 KB, Dead-ends starts at 64.7 KB, Cross-session digest at 96.8 KB. compose-briefing.py:2646 `investigative_blocks.append(("Statement triage", ...))`, :2650 Dead-ends, :2659 Cross-session digest; :2585 'Your prior voice — read at source'. heartbeats.md: 2,858,035 B; `head -2000 heartbeats.md | wc -c` = 259,901; `grep -c '^### ' heartbeats.md` = 763; newest entry (L87-110) = 4,115 B. Read-tool cap documented at scripts/verify-docs-read.py:33-39.

**Verifier checks:** Recomputed section sizes of .session-briefing.md (untracked, header 'Session 916 Briefing — 2026-10-04', pre-s920 composer: still says 'all 41'): 45 ## sections; Cross-session digest 31,978 B @99,823, Dead-ends index 29,151 B @67,028, Statement triage 12,319 B @54,709 → 73,448 B = 54.3% of 135,233. .session-briefing.reference.md exists (74,980 B). Read compose-briefing.py: docstring L2495-2500 (REFERENCE/SELF-AUDIT sidecars under BRIEFING_LAZY), investigative_blocks L2646/L2650/L2659, brief_blocks L2585 heartbeat pointer, L1036-1037 'newest first ... start at the top', sidecar writes L2704-2707. Tracked .briefing-section-manifest.json (64 sections; 22 BRIEF/9 AWARENESS/14 INVESTIGATIVE = 45 main) confirms the three are INVESTIGATIVE at HEAD. heartbeats.md 2,858,035 B, 763 entries newest-first, newest (#739, L87-110) 4,115 B; head -2000 = 259,901 B; verify-docs-read.py:33-39 documents the ~25k-token Read cap. session-loop.sh:473 step 2 names the 'Target knowledge' dead ends (that section stays). Read AUTONOMY.md L27 (ambiguity → higher), L86 (briefing composer redesign = L3), DIRECTIVES.md:112-121 (s837 blanket scope), and proposals prop-2026-04-24-004 (approved L1) and prop-2026-09-11-001 (approved L2, 'Minor composer change (level 2); redesign of the tiering itself would be level 3').

**Prior art found by verifier:** prop-2026-04-24-004 (approved L1: dead-ends surfaced to INVESTIGATIVE); prop-2026-09-11-001 (approved L2 via filed proposal: R4 gate BRIEF→REFERENCE); docs/BRIEFING-SYSTEM.md:235 'Layer 1 — BRIEF (positions 1-20, first ~10KB, load-bearing)'; compose-briefing.py comments on s576 WS-4 demotions to REFERENCE.
</details>

### DOCS-02 — Route docs/AUDIT-PROTOCOL.md out of the proof topic (39 KB ≈ 9.8k tokens per session and per proof agent)

**Verdict:** corrected · **impact** 3 (orig 4) · **level** L3 (orig L3) · effort S · action change

**Verified:** AUDIT-PROTOCOL.md (39,135 B, ≥24.8 KB tooling inventory) sits in the proof topic, but proof manuals bind a session only if PHYSPROOF_DOC_TOPICS selects proof. L3 proposal: keep Honest-Count Checks in proof, route the rest to an audit topic.

**Corrections:** 'Every proof session ... must fully read it' holds as policy (AGENTS.md:15 'Read additional manuals before specialist work') but not as enforcement: no lifecycle script exports PHYSPROOF_DOC_TOPICS, so the dispatch hook verifies only the 4-file core unless the operator sets the variable; the agent-tier mandate is prompt text (DOCUMENTATION-CONTRACT: the hook 'does not claim that an as-yet-unstarted agent has read its manuals'). The realized per-session saving therefore applies only to sessions that select the proof topic; the agent-prompt saving (~9.8k tokens listed per agent) is as stated. AUDIT-PROTOCOL also carries the descriptions of the detectors that judge proof honesty, which is why the orchestrator lists it — removing it is a judgment call, not pure dead weight.

**Assessment:** Direction reasonable and governance correct (L3: changing a topic list is the s920 successor of the always-load list, AUTONOMY.md:87). A simpler, honesty-preserving variant: split AUDIT-PROTOCOL into a short proof-facing 'Honest-Count Checks' doc (~5 KB) kept in the proof topic and route the tooling inventory (plus docs/RIGOR-DETECTORS.md, 30,114 B, unrouted) to a new audit topic. Separately worth fixing: the unexported PHYSPROOF_DOC_TOPICS gap between policy and enforcement.

<details><summary>Investigator detail</summary>

**Description:** scripts/mandatory_docs.py:23-24 puts docs/AUDIT-PROTOCOL.md (39,135 B, the largest proof-topic manual) into the `proof` topic, so every proof session and every dispatched proof agent (meta-orchestrator.py:618-619 uses agent_tier) must fully read it. By section it is an integrity-tooling inventory: 'Detailed Script Descriptions' 9,826 B, 'Automated Integrity System (22 dimensions)' 8,144 B, 'Known Audit Findings' incl. 'Resolved Issues (historical)' 3,358 B, Briefing self-audit 1,762 B, Database layer 1,689 B — ≥24.8 KB of the file — while the proof-relevant 'Honest-Count Checks' is 5,093 B and already duplicated in substance by AGENTS.md § Core Principles #5 and PROTOCOLS.md § Honest-Count Framework. Proposal: create an `audit`/`integrity` topic holding AUDIT-PROTOCOL.md (+ docs/RIGOR-DETECTORS.md, currently unrouted) and route it from paths under scripts/ matching detector/audit names and from `make integrity` work; keep the proof topic at PROTOCOLS + EFFORT-PROTOCOL + GOTCHAS + WITNESS-DEPTH + COORDINATION, optionally adding docs/PROOF-PATTERNS.md (19,433 B, unrouted, proof-relevant). Net: proof topic 203,663 → 164,528 B (or 183,961 B with PROOF-PATTERNS added).

**Impact:** 9.8k tokens saved per proof session and per dispatched proof agent (an orchestrated session with 4 agents saves ~49k), while the honest-count rules remain in two mandated files.

**Risk:** A proof agent that needs to run `make conditional-form`/`make axiom-discharge` still finds the commands in AGENTS.md:113-119; detector internals move to the audit topic. Verify no transcript check or test fixes the proof-topic file list (scripts/verify-docs-read.py self-test uses mandated[0] generically).

**Governance:** Changing which manuals a topic mandates is the s920 successor of the 'always-load list' (AUTONOMY.md:87 → L3 propose-and-wait). Adding a new topic without removing anything could be argued L2, but the removal from `proof` is the saving, so file it as L3.

**Prior art:** DIRECTIVES.md:23-35 s920 'small mandatory documentation core plus task routing'; docs/DOCUMENTATION-CONTRACT.md:17-22 ('New docs are reference material until explicitly routed'); prop-2026-08-12-001 (approved L3, 'keep full mandate, enforce via transcript verifier' — superseded by s920); prop-2026-08-30-001 (expired L3, LEI 'docs-contract curation').

**Evidence:** scripts/mandatory_docs.py:23-24 `"proof": ["PROTOCOLS.md", "docs/EFFORT-PROTOCOL.md", "docs/GOTCHAS.md", "docs/AUDIT-PROTOCOL.md", "docs/WITNESS-DEPTH.md", "docs/COORDINATION.md"]`; `python3 scripts/mandatory_docs.py --topic proof --json` → total_bytes 203,663, AUDIT-PROTOCOL 39,135; `--tier agent --path PhysProof/...` → 15 files, 327,633 B; section spans measured with an inline python split of docs/AUDIT-PROTOCOL.md (headings at L6, L81, L197, L365, L387, L420 'Resolved Issues (historical)'); scripts/meta-orchestrator.py:618-619 `rels = mandatory_docs.agent_tier(paths=paths)`.

**Verifier checks:** Read scripts/mandatory_docs.py in full: CORE L21, TOPICS L22-40 ('proof' L23-24 includes docs/AUDIT-PROTOCOL.md), agent tier always adds proof+parallel (L88), topics otherwise from PHYSPROOF_DOC_TOPICS (L74). wc -c: AUDIT-PROTOCOL 39,135; core+proof 203,663; without AUDIT 164,528; +PROOF-PATTERNS 183,961; agent tier for an Axioms path 15 files 327,633. Recomputed ## section spans: Automated Integrity 8,145; Detailed Script Descriptions 9,827; Known Audit Findings 3,358; Briefing self-audit 1,763; Database 1,690; Honest-Count Checks 5,094. meta-orchestrator.py:618-619 uses agent_tier; _AGENT_DOC_PURPOSES L603-611 lists AUDIT-PROTOCOL as 'truth audit, honest-count detectors'. git grep PHYSPROOF_DOC_TOPICS over Makefile/scripts/.claude: set nowhere (only advised at compose-briefing.py:2097, AGENTS.md:21, DOCUMENTATION-CONTRACT.md); the hook spawns verify-docs-read.py with --json [--transcript] only → verify() → mandatory_docs.tier('session', None, ()) → env var → core only by default. No test pins the proof list (tests grep hits unrelated); Makefile:1618 docs-gate-selftest uses the default session tier. AGENTS.md:99 and PROTOCOLS.md honest-count text present.

**Prior art found by verifier:** DIRECTIVES.md:23-35 (s920 small core + routing, approved by Mischa); docs/DOCUMENTATION-CONTRACT.md ('New docs are reference material until explicitly routed'; 'Topic choice itself is an authored scope decision'); prop-2026-08-12-001 (approved L3, full mandate + transcript verifier, superseded s920); prop-2026-08-30-001 (expired L3, LEI docs-contract curation).
</details>

### DOCS-03 — Split DIRECTIVES.md into Active + DIRECTIVES-HISTORY.md: 8.2 KB of superseded/executed text leaves the per-session core without deleting a word

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L3 (orig L2) · effort S · action change

**Verified:** Superseded text in Active = 5,716 B (17.3%) + 1,411 B log; newest directive sits after ## Superseded. Split is L3 (AUTONOMY.md:167-170); stubs must keep 'superseded' inside the [..] prefix (directive-audit.py:71).

**Corrections:** Numbers hold within newline accounting (5,716 vs 5,710 B; 624/500 vs 623/499). 113 `sNNN` tokens (128 if 'session NNN' is counted). Governance: moving Mischa's directive text out of DIRECTIVES.md into a second file is not one of the three edits AUTONOMY.md:167-170 permits Claude, and the s837 blanket (DIRECTIVES.md:112-121) covers infrastructure/tooling, not the owner's directives file → the split (a)+(b) is L3 (propose and wait); (c) moving the 2026-10-11 revision above ## Superseded and (d) tagging L324/L370 superseded are L1. Consumer constraint: directive-audit.py would re-audit a stub whose 'SUPERSEDED' marker sits outside the leading bracket (e.g. the L230 emission entry would again fire audit_emission_count, the s713 noise), so stubs must read `- [date sNNN · SUPERSEDED sNNN] title — see DIRECTIVES-HISTORY.md#anchor` on one line. The ## Superseded paragraph itself is stale and should be re-worded in the same pass.

**Assessment:** Record-preserving (verbatim move, tracked history file) and compatible with the honesty culture if filed for the owner's decision; (c) and (d) can land now at L1. Alternative with no file split: leave text in place and only fix (c), (d) and the stale ## Superseded paragraph — saves nothing in bytes but removes the active/retired confusion.

<details><summary>Investigator detail</summary>

**Description:** DIRECTIVES.md (33,092 B, the largest core file, read by every session and every agent) keeps six superseded directives verbatim inside the **Active** section (5,710 B, 17.3%): the s837 'road not the list' entry (L77-93, 1,228 B), the whole s826 refuted-axiom block (L147-187, 2,990 B; block L145-196 = 3,669 B), and the pre-s310 emission/Opus/loop-budget/xdg-open entries (L230, L249-251, L291-292, L344-345). Two further s837 entries are executed or overtaken but still Active: 'hLift pair is the next target' (L94-103, 623 B; overtaken by the s840 decision at L123-144) and 'Correct the published done count now' (L104-111, 499 B; L141 itself cites 'the s837 684→682 correction'). The 'Last updated' line (L19) is a 1,411 B one-paragraph revision log. The newest active directive ('Coordination revision — active 2026-10-11', L398-438) is filed after `## Superseded` (L390). Proposal: (a) move superseded/executed entries verbatim into DIRECTIVES-HISTORY.md (not mandated), leaving one-line stubs `- [date sNNN] <title> — SUPERSEDED sNNN, see DIRECTIVES-HISTORY.md#anchor`; (b) move the L19 log to the history file, keeping a one-line 'Last updated: … see history'; (c) move the 2026-10-11 revision above `## Superseded`; (d) mark L324 (read DASHBOARD-GUIDE every session) and L370 (start daemons by hand) superseded with the rationale in DOCS-05's evidence. Active file ≈ 24-25 KB, saving ≈ 8.2 KB ≈ 2k tokens per session and per agent.

**Impact:** ~2k tokens per session and per dispatched agent from the mandated core; Active reads as current policy; history still preserved byte-for-byte in a tracked file.

**Risk:** scripts/directive-audit.py and meta-review.py parse DIRECTIVES.md for drift detection — check they tolerate stubs and do not need the superseded text in place (prop-2026-04-24-002). The file's own contract is Mischa's: Claude may mark entries superseded (AUTONOMY.md:167-170) but the owner should confirm the split location.

**Governance:** Marking entries superseded with rationale is explicitly permitted to Claude (AUTONOMY.md:167-170, L1). Creating a second file and moving text is a 'split one file' action (AUTONOMY.md:75 → L2). No directive text changes.

**Prior art:** DIRECTIVES.md:19 records prior hygiene passes (s579, s789, s906, s911) that marked entries superseded in place; AUTONOMY.md v1.4 (L197) 'audit & hygiene pass (no rule changed)'; docs/AUTONOMOUS-GOVERNANCE.md:134-155 describes the Active/Superseded layout; prop-2026-04-24-002 (approved, directives-drift auditor).

**Evidence:** `python3` byte spans of DIRECTIVES.md: L1-20 header+log 2,226 (L19 alone 1,411); superseded entries 1,228 + 2,990 + 631 + 181 + 400 + 280 = 5,710 B of 33,092; L94-103 623 B; L104-111 499 B; L390 `## Superseded`, L392-395 text says this section 'collects directives fully retired … none yet' while L398 starts an active entry. Format rule at L11-13: 'Preserve all entries; mark as superseded when no longer active rather than deleting.' 128 session-number references in the file (most of any core doc).

**Verifier checks:** Recomputed byte spans of DIRECTIVES.md (437 lines, 33,092 B): L77-93 1,229; L147-187 2,991; L230 632; L249-251 182; L291-292 401; L344-345 281 → 5,716 B = 17.3%; L19 'Last updated' 1,411; L1-20 2,227; L94-103 624; L104-111 500; L398-438 2,706. Quoted L390 '## Superseded', L392-395 ('currently: the emission-target, autonomous-loop, and xdg-open entries ... none yet' — stale: s826/s837/Opus entries are also tagged inline), L398 'Coordination revision — active 2026-10-11' filed after it. L11-13 preserve-don't-delete contract. Read scripts/directive-audit.py:47-77 (parses only ## Active bullets; skips an entry only when 'superseded' appears inside the first [...] on the bullet's first line) and RULES L315-329 ('15-25 manual activity', 'emit 15-25', 'Emit SVG art', 'sonnet for sub-agents', ...); meta-review.py does not parse DIRECTIVES.md. Read AUTONOMY.md:27 (ambiguous → higher), :75 (split one file = L2), :167-170 (Claude edits DIRECTIVES.md only to add verbal entries / mark superseded / preserve).

**Prior art found by verifier:** DIRECTIVES.md:19 hygiene passes s579/s789/s906/s911 (all marked superseded in place, no text moved); AUTONOMY.md v1.4 (L197) hygiene precedent; docs/AUTONOMOUS-GOVERNANCE.md:134-155 Active/Superseded layout; prop-2026-04-24-002 (approved L2, directives-drift auditor = directive-audit.py). No proposal covers a DIRECTIVES split.
</details>

### DOCS-06 — AUTONOMY.md v1.7 pointer-hygiene pass: five pointers still aim at the pre-s920 CLAUDE.md / always-load model, and the revision log is 24% of a core file

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L3 (orig L3) · effort S · action change

**Verified:** Confirmed: AUTONOMY.md:49/87/110/163/165 still point at CLAUDE.md / the always-load list / Opus; revision log 3,726 B (23.9%). File a v1.7 hygiene proposal (L3, meta-gated) for the five pointers; keep the log in place (L187 requires it there).

**Corrections:** All five pointer lines verified as described. One tension the finding under-weights: AUTONOMY.md:187 requires the revision log 'at the bottom of this file' and the v1.4 precedent explicitly left old entries verbatim, so moving v1.0-v1.5 entries to AUTONOMY-HISTORY.md departs from the file's own stated practice; the saving is only ~3 KB (~0.8k tokens).

**Assessment:** The pointer repoints (CLAUDE.md → AGENTS.md / scripts/mandatory_docs.py; Opus example → Fable 5) are correct and should be filed as a v1.7 hygiene proposal (L3, meta-gated). Recommend keeping the revision log in place rather than splitting it — the byte gain is small and L187/v1.4 precedent argue for leaving it. The DIRECTIVES.md header wording is Mischa's and should be proposed, not edited.

<details><summary>Investigator detail</summary>

**Description:** AUTONOMY.md (15,592 B, mandated core) still says: L49 'Write a new docs/*.md … on a topic already in CLAUDE.md'; L87 'Add or remove a docs/*.md entry from the "always-load" list' (the list is now scripts/mandatory_docs.py CORE/TOPICS); L110 'See CLAUDE.md § Core Principles #5' (the section lives at AGENTS.md:99-123); L163 gives 'always use Opus for sub-agents' as an example directive (superseded s711); L165 'take precedence over CLAUDE.md defaults' (AGENTS.md:11 states the real precedence). DIRECTIVES.md:5-9 has the same header drift ('CLAUDE.md — architectural spec (what PhysProof is)') although CLAUDE.md is now a 60-line generated snapshot pointing at AGENTS.md. The Revision log (L191-218) is 3,726 B (23.9% of the file). Proposal: a v1.7 'audit & hygiene pass (no rule, level or mechanism changed)' — exactly the v1.4 precedent — repointing the five lines to AGENTS.md / scripts/mandatory_docs.py, and moving v1.0-v1.5 log entries to AUTONOMY-HISTORY.md with the last two kept inline (saves ~3 KB ≈ 0.8k tokens per session and agent).

**Impact:** Removes contradictory routing for every agent reading the contract (the meta-gated file is the one most likely to be trusted literally); ~0.8k tokens per session from the log move.

**Risk:** AUTONOMY.md is meta-gated; even a pointer fix requires a proposal and the version bump rule (L187). Keep the log entries verbatim in the history file.

**Governance:** Any change to AUTONOMY.md is L3 (AUTONOMY.md:89 'meta-gated'); the v1.6 landing (prop-2026-10-11-001) is the current precedent for recording the approval as an approved L3 proposal. DIRECTIVES.md header lines are Mischa's text — propose the wording, do not edit unilaterally.

**Prior art:** AUTONOMY.md v1.4 (L197, s579 hygiene pass precedent); prop-2026-10-11-001 (approved L3, v1.5/v1.6 landing); docs/DOCUMENTATION-CONTRACT.md:36 ('AGENTS.md contains the core rules; CLAUDE.md points there'); CLAUDE.md:1-5.

**Evidence:** `grep -n -E 'CLAUDE\.md|always-load' AUTONOMY.md` → L49, L87, L110, L163, L165, L195-197; CLAUDE.md:1-5 ('Read AGENTS.md in full… Do not maintain a second copy here'); AGENTS.md:11; AGENTS.md:99 '5. Honesty is non-negotiable'; AUTONOMY.md section bytes: Revision log 3,726 of 15,592; DIRECTIVES.md:3-9 header blockquote.

**Verifier checks:** Quoted AUTONOMY.md:49 ('on a topic already in CLAUDE.md'), :87 ('from the "always-load" list'), :89 ('Change AUTONOMY.md (this file) — meta-gated'), :110 ('See CLAUDE.md § Core Principles #5'), :163 (example 'always use Opus for sub-agents'), :165 ('take precedence over CLAUDE.md defaults'), :187 ('recorded in a ## Revision log section at the bottom of this file'); Revision log L191-217 = 3,726 B of 15,592 (23.9%); v1.4 entry says earlier entries 'are left verbatim as dated records'. AGENTS.md:11 'DIRECTIVES takes precedence over defaults here'; AGENTS.md:99 '5. Honesty is non-negotiable'. CLAUDE.md:1-5 'Read AGENTS.md in full ... Do not maintain a second copy here'. DIRECTIVES.md:3-9 header still names CLAUDE.md as 'architectural spec'. prop-2026-10-11-001 approved L3 (v1.5/v1.6 landing).

**Prior art found by verifier:** AUTONOMY.md v1.4 (s579) hygiene pass precedent; prop-2026-10-11-001 (approved L3, v1.5/v1.6 recorded as approved proposal); docs/DOCUMENTATION-CONTRACT.md:36 'AGENTS.md contains the core rules; CLAUDE.md points there'; CLAUDE.md:1-5.
</details>

### DOCS-07 — Five different emission quotas are live at once (15-25, 25-40, 15+3+1, 40-50, and 'not a quota'); reconcile to the s916 instruction in one place

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: Makefile:256 (15-25), session-loop.sh:460 (25-40), OPERATIONS.md:70 (15+3+1) and :166 (40-50) vs SESSION-CONTINUITY.md:13 'not a quota'; plus directive-audit.py:131. Scripts already score 15/3/1. Point loop text at OPERATIONS (L2).

**Corrections:** All five quotes verified. Refinements: (1) meta-review.py and emission-compliance.py are already aligned at 15/3/1 — prop-2026-05-08-001 'expired' but its content was done 2026-05-20, so the 'check thresholds' step is moot; (2) a sixth site exists: directive-audit.py:131-133 still prints 'target 15-25'; (3) OPERATIONS.md:166 is descriptive ('emits 40-50'), not a target, and the s916 text forbids padding to clear quotas rather than forbidding targets, so 'contradiction' is slightly overstated — the real defect is four inconsistent numbers reaching the loop prompt.

**Assessment:** Sound: make OPERATIONS.md § Emission Protocol canonical (frequency guidance per s916), point the Makefile echo and the session-loop.sh heredoc at it, and fix the directive-audit.py strings. Do not alter the 15/3/1 scoring thresholds without a separate decision (emission protocol changes beyond bug fixes are L3 per AUTONOMY.md:76). L2 under the s837 blanket is right for the script text; OPERATIONS.md wording is a doc edit.

<details><summary>Investigator detail</summary>

**Description:** Makefile:256 prints 'emit events throughout (15-25 per iteration)' at `make loop-start`; scripts/session-loop.sh:460 writes '**Target: 25-40 events per iteration.**' into .session-loop-protocol.md; OPERATIONS.md:70 sets 'Compliance target: 15 manual activity + 3 thinking + 1 SVG per session'; OPERATIONS.md:166 says the loop 'emits 40-50 dashboard events per iteration'; docs/SESSION-CONTINUITY.md:13 (the s916 user instruction, mandated core) says 'Frequency is not an event quota', and DIRECTIVES.md:295-305 (s916) says 'Do not manufacture success, predictions or prose to clear numerical quotas'. An agent reading all mandated text receives four numeric targets that contradict the directive it must obey. Proposal: make OPERATIONS.md § Emission Protocol the single canonical statement (frequency guidance, no quota, per s916), and change the Makefile echo and the session-loop.sh heredoc to point at it instead of carrying numbers; check scripts/meta-review.py and emission-compliance.py thresholds at the same time (prop-2026-05-08-001 flagged that drift once before and expired).

**Impact:** Removes a direct instruction conflict in the mandated set and in the loop prompt that the s916 directive explicitly forbids resolving by padding; small token effect, real behavioral effect on the autonomous loop.

**Risk:** scripts/emission-compliance.py and meta-review.py may still score against 15/3/1; changing those numbers is 'emission protocol … bug fixes only' at L2 (AUTONOMY.md:76). Do not change what historical journals say.

**Governance:** Lifecycle script text and emission-protocol wording fall under the s837 blanket L2 for infrastructure/tooling (DIRECTIVES.md:112-121); redesigning the emission protocol would be L3.

**Prior art:** prop-2026-05-08-001 (expired L2, 'Align meta-review.py COMPLIANCE_TARGETS with s310 spec 15/3/1'); DIRECTIVES.md:230 s422 note that meta-review.py 'historically hardcoded 15/10/3'; docs/SESSION-CONTINUITY.md:9-14 (s916).

**Evidence:** Makefile:256; scripts/session-loop.sh:460; OPERATIONS.md:70 and :166; docs/SESSION-CONTINUITY.md:13; DIRECTIVES.md:230 (superseded 15-25/10/3 → 15/3/1) and :295-305 (s916 'no numerical quotas'); `grep -n -E '15-25|25-40|15 manual|events per iteration' Makefile scripts/session-loop.sh OPERATIONS.md docs/SESSION-CONTINUITY.md`.

**Verifier checks:** Quoted every site: Makefile:256 (loop-start recipe) 'emit events throughout (15-25 per iteration)'; scripts/session-loop.sh:460 (heredoc → .session-loop-protocol.md) '**Target: 25-40 events per iteration.**'; OPERATIONS.md:70 'Compliance target: **15 manual activity + 3 thinking + 1 SVG per session**'; OPERATIONS.md:166 'emits 40-50 dashboard events per iteration'; docs/SESSION-CONTINUITY.md:13 'Frequency is not an event quota'; DIRECTIVES.md:303-304 'Do not manufacture success, predictions or prose to clear numerical quotas'; DIRECTIVES.md:230 superseded 15-25/10/3 → 15/3/1. scripts/meta-review.py:66-75 COMPLIANCE_TARGETS = 15/3/1 with comment 'corrected 2026-05-20'; scripts/emission-compliance.py:166-168 MIN 15/3/1; scripts/directive-audit.py:131-133 strings 'target 15-25' / 'below 15 target' (fail <5, warn <10). prop-2026-05-08-001 status expired.

**Prior art found by verifier:** prop-2026-05-08-001 (expired L2, content already applied in meta-review.py per its L68-70 comment); DIRECTIVES.md:230 (s422 note); directive-audit.py:49-58 docstring on the s713 emission-target noise; docs/SESSION-CONTINUITY.md:9-14 (s916).
</details>

### DOCS-09 — Three lifecycle manuals narrate `make session`/`make end` (OPERATIONS, SESSION-PROTOCOL, WORKFLOW-MAP); the lifecycle topic loads 178 KB

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed: lifecycle topic = 10 files/178,024 B; OPERATIONS.md:222, SESSION-PROTOCOL.md:129/246 and unrouted WORKFLOW-MAP.md (2026-07-12, :89 stale daemons; SESSION-PROTOCOL:76 stale LAND stop) narrate one Makefile. Consolidate (L2); topic edits L3.

**Corrections:** Facts as stated. Additional stale marker in the same topic: docs/PLAIN-LANGUAGE-PROTOCOL.md:3 says 'Status: always-load (session contract)' although it is now routed (lifecycle, dashboard) only.

**Assessment:** Editorial consolidation is sensible (L2, merge/split docs per AUTONOMY.md:75); generating WORKFLOW-MAP from the Makefile needs a small script (L2). Any change to what the lifecycle topic routes is L3. Keep archived sections verbatim; remember OPERATIONS.md also serves the dashboard topic.

<details><summary>Investigator detail</summary>

**Description:** `--topic lifecycle` mandates 178,024 B (~44.5k tokens): OPERATIONS.md (28,189 B) § Lifecycle Wiring L222-296, docs/SESSION-PROTOCOL.md (34,696 B) § Session Lifecycle L129-245 and § Autonomous Proof Loop L246-345, docs/LAND-CRITERIA.md, docs/NEXT-LOOP-INSTRUCTIONS.md, docs/PLAIN-LANGUAGE-PROTOCOL.md and docs/COORDINATION.md; docs/WORKFLOW-MAP.md (12,059 B, last commit 2026-07-12, unrouted) narrates the same three commands a third time ('`make session` — what it actually runs'). Verbatim overlap is low (≤0.4% shared 8-word shingles between SESSION-PROTOCOL and OPERATIONS), so this is three hand-maintained descriptions of one Makefile that drift independently (WORKFLOW-MAP.md:89 still says 'Start daemons: emit-sysmetrics.py · push-inverter.sh'; SESSION-PROTOCOL.md:76 still says resume 'auto-stops on regime=LAND', superseded s397). Proposal: pick SESSION-PROTOCOL as the narrative manual, reduce OPERATIONS § Lifecycle Wiring to the gate list + pointer, and either generate WORKFLOW-MAP from the Makefile recipe (so it cannot drift) or archive it; move SESSION-PROTOCOL's historical sections (s311 upgrade, Session 308 regime notes, 26 session-number references) to docs/archive/.

**Impact:** One lifecycle description instead of three that drift; roughly 15-25 KB (4-6k tokens) less in the lifecycle topic once consolidated; fewer superseded loop instructions reaching integrators.

**Risk:** Editorial consolidation needs the integrator's knowledge of which description is current; OPERATIONS.md is also in the dashboard topic, so trimming it has two audiences. Generating WORKFLOW-MAP needs a small script (L2).

**Governance:** Merging/splitting docs is L2 (AUTONOMY.md:75); changing what the lifecycle topic routes is L3 (see DOCS-02). Keep archived sections verbatim.

**Prior art:** OPERATIONS.md:1-9 (s498 EW-13 split of CLAUDE.md into PROTOCOLS/OPERATIONS); docs/BRIEFING-SYSTEM.md 'Reading scope (s920)'; prop-2026-08-30-001 (expired L3, LEI consolidated legibility package).

**Evidence:** `python3 scripts/mandatory_docs.py --topic lifecycle --json` → 10 files, 178,024 B; heading outlines: OPERATIONS.md L222 'Lifecycle Wiring (Session 311)', docs/SESSION-PROTOCOL.md L129 'Session Lifecycle', L246 'Autonomous Proof Loop', docs/WORKFLOW-MAP.md L46/L110/L167 'what it actually runs'; shingle overlap from analyze_docs.out (SESSION-PROTOCOL↔OPERATIONS 15 shared, 0.4%); docs/WORKFLOW-MAP.md:89; docs/SESSION-PROTOCOL.md:76; git log dates: WORKFLOW-MAP 2026-07-12, SESSION-PROTOCOL/OPERATIONS 2026-10-11.

**Verifier checks:** Spot-check (impact 2): recomputed lifecycle topic from mandatory_docs.py L30-32 = core + OPERATIONS 28,189 + SESSION-PROTOCOL 34,696 + LAND-CRITERIA 7,571 + NEXT-LOOP-INSTRUCTIONS 8,474 + PLAIN-LANGUAGE-PROTOCOL 5,381 + COORDINATION 23,650 → 10 files, 178,024 B. Headings: OPERATIONS.md:222 '## Lifecycle Wiring (Session 311)'; docs/SESSION-PROTOCOL.md:129 '## Session Lifecycle', :246 '## Autonomous Proof Loop (`make loop-start`)', :76 'auto-stops on regime=LAND' (superseded s397 per DIRECTIVES.md:291); docs/WORKFLOW-MAP.md:46/110/167 '— what it actually runs', :89 'Start daemons: emit-sysmetrics.py · push-inverter.sh'; WORKFLOW-MAP.md is unrouted (not in TOPICS). git log -1: WORKFLOW-MAP 2026-07-12, SESSION-PROTOCOL and OPERATIONS 2026-10-11. OPERATIONS.md is in both lifecycle and dashboard topics (L30, L34). Shingle-overlap figure not reproduced (accepted as plausible; immaterial to the verdict).

**Prior art found by verifier:** OPERATIONS.md:1-9 (s498 EW-13 split of CLAUDE.md into PROTOCOLS/OPERATIONS); docs/BRIEFING-SYSTEM.md 'Reading scope (s920)'; prop-2026-08-30-001 (expired L3, LEI legibility package); mandatory_docs.py TOPICS.
</details>

### DOCS-11 — Mark the two pre-s310 directives that the s920 routing and the Stop-hook automation have overtaken, and update the one-generation-old `claude-fable-5` default

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** DIRECTIVES.md:370 (start daemons) is automated by start-session.sh:255 + Stop hook ensure-daemons.sh — tag superseded (L1); :324 matches routing (cosmetic). claude-fable-5 is still served, one generation old: default to CLI alias 'fable' (L2).

**Corrections:** (1) `claude-fable-5` is still a served model, so the default is one generation behind but not broken (the finding left this unverified). (2) DIRECTIVES.md:242-243 literally names `claude-fable-5` as the default — changing the script default follows the directive's intent ('track the best available model') but departs from its literal pin, so record a dated note rather than editing Mischa's text. (3) The scripts use the CLI (`claude -p --model`), not the API, so Fable 5.1's API-level breaking changes do not apply. (4) L324 is conditional ('for dashboard/emit/sync work') and already matches the dashboard routing; tagging it superseded is cosmetic — only 'every session' is stale. L370 is genuinely superseded by automation.

**Assessment:** Tag L370 (and optionally L324) superseded with rationale — permitted to Claude at L1 (AUTONOMY.md:167-170). For the model, the simpler fix is the CLI alias `fable` as the PHYSPROOF_LLM_MODEL default (auto-tracks generations; the script already uses the `opus` alias for fallback), tooling L2 under the s837 blanket; add a dated note under the s711 entry rather than rewriting it.

<details><summary>Investigator detail</summary>

**Description:** DIRECTIVES.md:324 '[pre-s310] DASHBOARD-GUIDE.md is essential. Read it every session for dashboard/emit/sync work' is now expressed by routing (mandatory_docs.py:34 dashboard topic) and the file is 100,562 B — above the Read tool cap, so it can only be satisfied by tiled reads (verify-docs-read.py:33-39); the dashboard topic totals 258,262 B (~64.6k tokens). DIRECTIVES.md:370 '[pre-s310] Start push-inverter.sh + emit-sysmetrics.py at session start — daemons die between sessions' (also docs/WORKFLOW-MAP.md:89) is automated: start-session.sh → freshness-watchdog.py --repair and the Stop hook .claude/hooks/ensure-daemons.sh → scripts/daemon-watchdog.sh. DIRECTIVES.md:237-248 and three live scripts default `PHYSPROOF_LLM_MODEL` to `claude-fable-5` (generate-narratives.py:35, generate-papers.py:34, llm-narrative-synthesis.py:86) while this session runs `claude-fable-5-1`; the directive's own rule is to track the best available model via the env default. Proposal: tag L324 and L370 SUPERSEDED with the rationale (permitted to Claude per AUTONOMY.md:167-170), and bump the script default to `claude-fable-5-1` after a one-call CLI check, leaving the directive text and adding a dated note.

**Impact:** Removes two standing instructions agents cannot or need not follow literally (one of them impossible to satisfy with a single Read), and keeps LLM plumbing on the intended 'best available' model.

**Risk:** Whether `claude-fable-5` still resolves in the CLI is unverified offline; test before changing the default. DASHBOARD-GUIDE is still the right manual for dashboard work — the change is 'every session' → 'when routed'.

**Governance:** Marking directives superseded with rationale is L1 for Claude (AUTONOMY.md:167-170); changing a script default is tooling (L2 blanket, DIRECTIVES.md:112-121). The directive wording itself stays Mischa's.

**Prior art:** DIRECTIVES.md:19 (s579/s789 passes marked pre-s310 entries superseded); DIRECTIVES.md:237-248 s711 ('Functional pins should read PHYSPROOF_LLM_MODEL … rather than hardcoding'); reports/lei-audit-2026-08-29/shard-D2.md (DASHBOARD-GUIDE flagged as the heaviest always-load cost at ~18k tokens, now ~25k).

**Evidence:** DIRECTIVES.md:324, :370, :237-248; scripts/mandatory_docs.py:34-35; `wc -c docs/DASHBOARD-GUIDE.md` → 100,562; `python3 scripts/mandatory_docs.py --topic dashboard --json` → 258,262 B; .claude/hooks/ensure-daemons.sh:3-15 (header: 'otherwise only restarted at session start (start-session.sh → freshness-watchdog.py --repair)') and :31 `nohup bash scripts/daemon-watchdog.sh`; `git grep -n -E 'claude-fable-5|PHYSPROOF_LLM_MODEL' -- scripts` → the three defaults; this session's model id is claude-fable-5-1.

**Verifier checks:** Quoted DIRECTIVES.md:324 '[pre-s310] DASHBOARD-GUIDE.md is essential. Read it every session for dashboard/emit/sync work.' and :370 '[pre-s310] Start push-inverter.sh + emit-sysmetrics.py at session start — daemons die between sessions.'; :237-248 s711 entry pins default `claude-fable-5` (:242-243). mandatory_docs.py:34-35 dashboard topic; DASHBOARD-GUIDE 100,562 B; dashboard topic 258,262 B; verify-docs-read.py:33-39 Read-cap/tiling note. Automation chain: start-session.sh:255 `freshness-watchdog.py --repair` → freshness-watchdog.py:417 `start-daemons.sh`; Stop hook .claude/hooks/ensure-daemons.sh:3-15 header and :31 `nohup bash scripts/daemon-watchdog.sh`. Model defaults: generate-narratives.py:35, generate-papers.py:34, llm-narrative-synthesis.py:86 (all pass `--model` to `claude -p`; llm-narrative-synthesis.py:87 FALLBACK_MODEL = 'opus' alias, :741 --fallback-model). claude-api skill model table (cached 2026-10-06): Claude Fable 5 `claude-fable-5` 'still served', Fable 5.1 `claude-fable-5-1`. `claude --help` (2.1.296): --model accepts 'an alias for the latest model (e.g. fable, opus, or sonnet)'.

**Prior art found by verifier:** DIRECTIVES.md:19 (s579/s789 marked pre-s310 entries superseded); DIRECTIVES.md:237-248 s711 'Functional pins should read PHYSPROOF_LLM_MODEL'; prop-2026-04-25-001 (expired L3, reframe s322 desktop-app directive — sibling stale pre-automation entry); reports/lei-audit-2026-08-29/shard-D2.md (DASHBOARD-GUIDE attention cost).
</details>

## 7. Dashboard bandwidth and publish pipeline

### DASHBOARD-01 — Conditional GETs never return 304: JSON routes compare the strong ETag with === while the edge sends browsers a weak W/ ETag

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L2 (orig L1) · effort S · action change

**Verified:** Verified live: /api/state and /api/heartbeats return 200 (781 KB / 982 KB) to the weak W/ ETag browsers echo and 304 only to the strong form; reuse index.js etagMatches in routes.js/atlas.js and drop cache:'no-store' (L2, s837 blanket).

**Corrections:** All central facts hold. Nuances: (1) savings accrue on revalidations (after the 10 s max-age / within the 60 s swr window), not on every 5 s tick, and only while the ETag inputs (last-sync, last-activity) are unchanged; (2) etagMatches lives in index.js and is not exported, so the fix needs an export or a shared lib module; (3) the change touches routes.js, atlas.js, index.js and client-app.js, i.e. more than one module, which is L2 by AUTONOMY.md wording (auto-executable under the s837 blanket), not L1.

**Assessment:** Sound and cheap: compare with weak semantics (reuse etagMatches or emit W/ tags) in routes.js/atlas.js and drop cache:'no-store' on the heartbeats fetch (use default or 'no-cache'). No honesty or statement implications; ETag inputs unchanged so no stale-304 risk. Verify after deploy with the same curl pair (weak INM must now return 304); consider adding that pair to the Layer 4 probes (deploy-dashboard.sh:948-950).

<details><summary>Investigator detail</summary>

**Description:** Cloudflare re-tags compressed Worker responses as weak (W/"..."). Browsers echo that weak form in If-None-Match, but routes.js:332 (/api/state, the 5-30 s poll loop), routes.js:670 (/api/heartbeats), routes.js:692 (/api/lessons) and api/atlas.js:67 (/api/atlas/manifest) test `ifNoneMatch === etag` against the strong form, so every revalidation downloads the full body. index.js:159-167 already contains etagMatches() that strips W/ and splits lists; reuse it in routes.js/atlas.js (or emit weak ETags and compare both forms). Also change client-app.js:15196 `fetch('/api/heartbeats', {cache:'no-store'})` to the default/'no-cache' mode so the browser can revalidate at all. Expected effect: /api/state polls that have not changed drop from ~735 KB (full) or the lite body to 0 B, heartbeats re-fetches from 970 KB to 0 B.

**Impact:** Removes ~735 KB (br) per unchanged /api/state full poll and ~970 KB per heartbeats re-fetch for every open dashboard tab; makes the audit-2026-06-10 ETag design (routes.js:313-333 comments) actually work in production.

**Risk:** Low. ETag inputs (last-sync, last-activity) are unchanged, so a 304 can never hide a new sync. Verify with the existing tests/header-stats-regression.mjs and a live curl pair after deploy.

**Governance:** Bug fix inside two files of dashboard/src/api; no Lean statement, public count or taxonomy touched.

**Prior art:** routes.js:313-333 and :1003-1006 record the audit-2026-06-10 ETag work; the weak-ETag mismatch is not covered by any proposal in .proposals.json (checked 151 entries for dashboard/ETag/cache terms).

**Evidence:** curl -sS -o /dev/null -D - -H 'Accept-Encoding: br' https://physproof.thisness.us/api/state -> etag: W/"s50-5b1c8b0c"; curl -H 'If-None-Match: W/"s50-5b1c8b0c"' -> code=200 wire=735316B; curl -H 'If-None-Match: "s50-5b1c8b0c"' -> code=304 wire=0B. Same for /api/heartbeats (W/"hb2978507-5176cc78": 200/970182 B vs 304/0 B) and /api/atlas/manifest (200/51632 B vs 304/0 B). Code: dashboard/src/api/routes.js:332 `if (ifNoneMatch && ifNoneMatch === etag)`, :670, :692; dashboard/src/api/atlas.js:67; working helper at dashboard/src/index.js:159-167. Client: dashboard/src/html/client-app.js:15196. Raw output: scratchpad/dashboard/live/conditional-get.txt.

**Verifier checks:** Re-probed live at 2026-10-13 14:35 UTC with read-only curls (--max-redirs 0): /api/state served etag W/"s50-7889023c", cache-control public,max-age=10,stale-while-revalidate=60, no cf-cache-status; If-None-Match with the weak form as served -> 200 / 781,195 B gzip, strong form -> 304 / 0 B, list containing the weak form -> 200. /api/heartbeats W/"hb2978507-6db59394": weak -> 200 / 981,856 B, strong -> 304. Quoted dashboard/src/api/routes.js:331-332 `if (ifNoneMatch && ifNoneMatch === etag)`, :670 (heartbeats), :692 (lessons), dashboard/src/api/atlas.js:67; etagMatches() at dashboard/src/index.js:159-167 (strips W/, splits lists) is used only at :225, :356, :1043, :1074 and is not exported. Client: client-app.js:15196 fetch('/api/heartbeats',{cache:'no-store'}); state poll at :20094/:20115 is `fetch(stateUrl)` in default cache mode (no cache-buster), shell.js:55 head preload also default; cadence 5 s live / 30 s elsewhere / >=60 s metered (:21149-21160), so browsers do revalidate with the weak ETag after max-age. Cloudflare ETag doc confirms strong->weak conversion when the edge compresses. .proposals.json (151 entries): no proposal covers it.

**Prior art found by verifier:** routes.js:313-333 comments record the audit-2026-06-10 ETag design; index.js:157-167 already implements RFC 9110 weak comparison for HTML routes; no proposal in .proposals.json and no DIRECTIVES entry covers the weak/strong mismatch.
</details>

### DASHBOARD-03 — The 1.2 MB glossary search index is inlined into every SPA page but used only by the Cmd-K palette; lazy-load it as a hashed asset

**Verdict:** corrected · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort M · action change

**Verified:** The 734 KB glossary index is inlined in every SPA page with one consumer (Cmd-K palette) as claimed, but lazy-loading it saves ~130-155 KB compressed (16%), not ~295 KB (33%); still worth doing as a hashed asset (L2).

**Corrections:** Compressed saving is ~130-155 KB per page (15-17% of the ~890 KB brotli page), not '~295 KB brotli (about one third)'; raw saving ~0.72 MB of 3.0 MB (24%) is correct. Everything else (single consumer, three copies, generated source) holds.

**Assessment:** Still worthwhile: serve the index as a hashed immutable JSON fetched on first palette open (pattern exists in esbuild.config.mjs stage 1 and atlas/serve.js). Risks as stated (palette must tolerate loading; tests/glossary-* and check-glossary-coverage.py must see the same entries). Note the atlas serves stale hashes as 404 (index.js:363-366), so keep the fetch failure-tolerant.

<details><summary>Investigator detail</summary>

**Description:** client-app.js:55 embeds `var glossarySearchIndex = ${JSON.stringify(GLOSSARY_INDEX)}` (a 734,160-byte literal from the generated lib/glossary-index.js) into the HTML shell served for every SPA route; its only consumer is the command-palette builder at client-app.js:12332. The same glossary text ships again as GLOSSARY_POPUPS (471,474 B) inside /glossary-tooltips.js and a third time as GLOSSARY_HTML (1.85 MB) for /glossary. Serve the index as /glossary-index.<sha>.json with `Cache-Control: immutable` (the atlas already does this for atlas.<hash>.js) and fetch it on first palette open. Estimated main-page saving ~295 KB brotli of 890 KB (about one third) and ~1.2 MB of raw HTML parse per visit, and the file then caches across deploys whenever the glossary did not change.

**Impact:** ~-30% main-page bytes for every visitor and route; a cross-deploy cacheable glossary index; one less 0.7 MB literal in the template string that the s163/s151/s152 incident history shows is fragile.

**Risk:** Low-medium: palette must handle the index still loading (show route items first); the glossary coverage contract tests (tests/glossary-tooltips*.mjs, scripts/check-glossary-coverage.py) must keep seeing the same entries.

**Governance:** Refactor across dashboard modules (client-app.js, index.js, esbuild.config.mjs); tooling under the s837 blanket L2.

**Prior art:** prop-2026-08-30-004 [approved] (glossary.js regenerated by make end but not deployed) and docs/DASHBOARD-GUIDE.md:752 'Glossary coverage contract (s936)' define the glossary pipeline; the atlas hashed-bundle pattern is in esbuild.config.mjs stage 1 and dashboard/src/atlas/serve.js.

**Evidence:** awk length of the GLOSSARY_INDEX export line: 734,160 B (dashboard/src/lib/glossary-index.js); gzip -6 of glossary-index.js 294,763 B; grep -n glossarySearchIndex dashboard/src/html/client-app.js -> lines 55 and 12332 only; live / = 3,004,107 B identity / 890,501 B br (scratchpad/dashboard/live/sizes-*.txt). Three copies in the bundle: index.js:6 GLOSSARY_HTML, index.js:10 'glossary:client' (built from src/glossary/main.js:1 GLOSSARY_POPUPS), client-app.js:37 GLOSSARY_INDEX.

**Verifier checks:** grep: glossarySearchIndex appears only at client-app.js:55 (`var glossarySearchIndex = ${JSON.stringify(GLOSSARY_INDEX)}`) and :12332 (palette); GLOSSARY_INDEX export line is 734,161 B (lib/glossary-index.js line 2; file 1,205,678 B). Three copies in the Worker confirmed: index.js:6 GLOSSARY_HTML, index.js:10 'glossary:client' built from src/glossary/main.js:1 GLOSSARY_POPUPS, client-app.js:37 GLOSSARY_INDEX. Live / identity body (fetched today, 3,004,107 B) contains the inlined index: 722,636 B = 24.1% raw. Measured compression myself: the index line alone gzip-6 155,132 B / brotli-9 134,043 B; brotli-9 of the live page 795,778 B vs 665,884 B with the index removed = 129,894 B saving (16.3%). Investigator's 294,763 figure is the gzip of the whole glossary-index.js (index + popups).

**Prior art found by verifier:** prop-2026-08-30-004 [approved] (make end rewrites glossary.js but never deploys it); docs/DASHBOARD-GUIDE.md glossary coverage contract (s936); hashed-asset pattern in esbuild.config.mjs stage 1 and dashboard/src/atlas/serve.js. No proposal covers lazy-loading the index.
</details>

### DASHBOARD-04 — Build client-app.js as a hashed, minified, immutable script instead of a 1.63 MB unminified template literal inlined in the HTML

**Verdict:** corrected · **impact** 3 (orig 4) · **level** L2 (orig L2) · effort L · action change

**Verified:** client-app.js (21,350 lines, 1.63 MB, ~524 KB brotli) is indeed shipped unminified inside every HTML page; building it as a hashed immutable asset mainly helps repeat visits and maintainability (first-visit saving ~80-120 KB, not 250-400 KB) and does not by itself fix C14 (L2).

**Corrections:** (1) First-visit saving is overstated: comment/whitespace removal yields ~67 KB brotli; a full minifier plausibly 80-120 KB compressed (15-20%), not 250-400 KB. The real win is repeat visits (the ~524 KB brotli app body becomes a cached immutable asset) plus maintainability. (2) The claim that hashing 'fixes C14' is wrong: code freshness after a deploy is still bounded by the HTML shell's Cache-Control; a browser holding a stale shell would request the old hash, which the existing hashed-asset pattern answers with 404 — hashing without shortening the shell TTL (C14's actual fix) or keeping a grace window for old hashes would turn the 65-min staleness into a broken page for stale shells.

**Assessment:** Direction is good (hashed, minified, immutable app script; shell shrinks to a few KB) and sequencing after DASHBOARD-03 is right, but the plan must (a) decide how the 8 server-side data literals reach the client (small inline data script or separate JSON), (b) pair the change with a shorter shell TTL / old-hash grace period, and (c) keep tests/dashboard-smoke.js and the browser tests as the gate. Effort L and medium risk as stated.

<details><summary>Investigator detail</summary>

**Description:** dashboard/src/html/client-app.js is one backtick string (21,350 lines, 1,634,096 B) spliced into shell.js:487 and shipped unminified inside every HTML response: esbuild minifies the Worker, not the contents of its string constants. Measured removable overhead alone is 164,403 B of // comments + 80,022 B of indentation + 1,025 blank lines (15% of the file); a real minify pass typically removes 30-45% raw (estimate). The atlas, validation and glossary clients already use a stage-1 esbuild build to a hashed /…/<name>.<sha>.js served immutable; doing the same for the SPA app (a) shrinks the HTML to a small shell so the edge-stripped HTML ETag (see DASHBOARD-05) stops mattering, (b) lets the app cache for a year across visits and only re-download on real changes, (c) fixes the s920 design's C14 (old shell code surviving up to ~65 min after a deploy, because the hash changes the URL), and (d) ends the template-literal bug class (five recorded incidents, client-app.js header).

**Impact:** Estimated 250-400 KB less brotli per first visit and ~0 B for repeat visits of the app code; faster parse; immediate code freshness after deploy; removes the highest-risk maintainability item named in the 2026-07-28 audit.

**Risk:** Medium: the client relies on being inline (globals, `${...}` interpolation of server-side constants such as GLOSSARY_INDEX and bundled data); the CSP already allows 'self' scripts. Needs the existing Puppeteer smoke + browser regression tests (tests/dashboard-smoke.js, tests/*-browser.js) as the gate; do after DASHBOARD-03.

**Governance:** Cross-module refactor within dashboard/ (shell.js, client-app.js, index.js, esbuild.config.mjs) -- L2 under the s837 blanket; it does not change what the header shows.

**Prior art:** client-app.js header (extraction from shell.js on 2026-07-29 after the 2026-07-28 audit); esbuild.config.mjs 'Stage 1 — Proof Atlas client' comment; deploy-dashboard.sh:135-152 Layer-1 JS validation exists because inline code cannot be syntax-checked by the bundler.

**Evidence:** wc -l / wc -c dashboard/src/html/client-app.js -> 21,350 lines / 1,634,096 B; python3 -I count: line-comment-bytes 164,403 (10.1%), leading-whitespace 80,022 (4.9%), block comments 3,740, blank lines 1,025; export at client-app.js:43 `export const CLIENT_APP_JS = \``; embedding at dashboard/src/html/shell.js:486-487; gzip -6 of client-app.js 585,302 B vs live page 890,501 B br. Existing stage-1 pattern: dashboard/esbuild.config.mjs (atlas/validation/glossary builds, `write:false`, virtual modules). C14: META/s920-header-freshness/DESIGN.md:347,567.

**Verifier checks:** wc: client-app.js 21,350 lines / 1,634,096 B; gzip-6 585,302; brotli-9 524,101 (about two thirds of the page's compressed bytes). Own count: line-comment bytes 156,206 (investigator 164,403), leading whitespace 80,022, blank lines 1,025. 23 `${...}` interpolations (10 sub-module JS strings such as PROGRESS_JS/ROADMAP_JS, 8 JSON.stringify data literals incl. GLOSSARY_INDEX and BUNDLED_DATA, LOGO_SVG) confirm the coupling; embedding at shell.js:486-487 confirmed; header documents the 2026-07-29 extraction and five template-literal bug classes. Measured a minification proxy: stripping comments/indentation/blank lines cuts raw 14.7% but only 80,230 B gzip / 66,877 B brotli (13%). C14 text confirmed at META/s920-header-freshness/DESIGN.md:347 and :567 — it is about the SPA shell's own cache TTL (max-age=300, swr=3600). index.js:363-366: a stale HTML page requesting an old hashed atlas bundle gets 404 ('never serve a different hash under a hashed name').

**Prior art found by verifier:** client-app.js header (2026-07-29 extraction after the 2026-07-28 audit; five template-literal incidents); esbuild.config.mjs stage-1 hashed builds for atlas/validation/glossary; META/s920-header-freshness/DESIGN.md C14 (:347, :567); deploy-dashboard.sh:135-152 Layer-1 JS validation exists because inline code bypasses the bundler.
</details>

### DASHBOARD-06 — Every make end / make deploy re-uploads all 898 journals + 1,141 SVGs (~20 MB, 60 serial POSTs, ~1,000 KV writes); make the journal push incremental

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed: every make end/deploy re-POSTs all 898 journals plus 1,107 SVGs (~20.2 MB, 60 serial chunks, ~1,020 KV writes) with no change marker; add a sha256 manifest like the Lean sync's .last-lean-sync (L2).

**Corrections:** Per push: ~20.2 MB (9.94 MB markdown + 10.26 MB of the 1,107 SVGs actually attached; the 1,141 / 10.49 MB figure counted JOURNAL svgs that are never pushed), 60 serial POSTs, ~1,020 KV writes. Otherwise exact.

**Assessment:** Sound: a gitignored sha256 manifest per session (content hash, not mtime, given DASHBOARD-07's lesson), send only changed/new sessions, FORCE_FULL escape hatch, and let the Worker rewrite the capped blob once per request. Also update DIRECTIVES.md:276 wording ('full journal push'). Low risk; keep the /api/session/<latest> Layer 4 probe as the check.

<details><summary>Investigator detail</summary>

**Description:** push-dashboard.sh:1824 globs every JOURNAL/session-*.md, attaches session-NNN.svg and .mobile.svg, and POSTs them in 15-session chunks to /api/session with PARALLEL_WORKERS forced to 1 (routes.js does a read-modify-write of the shared 'sessions' blob per chunk). The Lean sync already solved the same problem with a change marker (.last-lean-sync, deploy-dashboard.sh:584-655). Do the same here: keep a gitignored manifest of sha256(md+svg) per session, send only changed/new sessions (normally 1-3), and let the Worker rewrite the capped 'sessions' blob once per request batch instead of once per chunk. Keep an explicit FORCE_FULL_JOURNAL_SYNC=1 escape hatch and the existing /api/session/<latest> verification.

**Impact:** Saves ~20 MB upload and roughly 20-60 s of serial POSTs per close-out and per deploy (7 deploys in the last two days), and ~1,000 KV writes per publish (Cloudflare throttles >1 write/s per key).

**Risk:** Low: a stale manifest only causes a resend; the Worker's dedupe/sort logic is unchanged. The 100-entry 'sessions' cap and /api/sessions metadata index are unaffected.

**Governance:** Lifecycle-script change (push-dashboard.sh + one Worker handler) -- s837 blanket L2 for tooling; no public count or statement involved.

**Prior art:** deploy-dashboard.sh:584-655 (incremental Lean sync, 'heartbeat 397'); push-dashboard.sh:1933-1971 (QW-4 s469 parallelisation reverted at s576); routes.js:981-991 (s577 per-session keys, audit 2026-06-10 limiting re-puts).

**Evidence:** git ls-files -z 'JOURNAL/session-*.md' | xargs -0 ls -l -> 898 files 9,937,807 B; '*.svg' -> 1,141 files 10,490,327 B. push-dashboard.sh:1824 `files = sorted(glob.glob('JOURNAL/session-*.md'))`, :1960 CHUNK_SIZE = 15, :1971 PARALLEL_WORKERS = 1 ('MUST stay 1 — single shared-key write'); routes.js:931 `sessions = await env.PHYSPROOF.get('sessions','json')`, :980 put 'sessions', :992-1002 per-id puts, :1006 last-activity put. Callers without SKIP_JOURNALS: scripts/end-session.sh:1689 and scripts/deploy-dashboard.sh:905; scripts/dashboard-autosync.sh:435 sets SKIP_JOURNALS=1. Design doc timing of a whole push 85-90 s (META/s920-header-freshness/DESIGN.md:46); the old comment at push-dashboard.sh:1970 budgeted ~34 chunks, now 60.

**Verifier checks:** git ls-files: 898 JOURNAL/session-*.md = 9,937,807 B. push-dashboard.sh:1824 `files = sorted(glob.glob('JOURNAL/session-*.md'))`, :1812 only SKIP_JOURNALS escape (no marker, no since-filter), SVG attach reads base+'.svg' and base+'.mobile.svg' only (:1836-1930 region), CHUNK_SIZE=15 (:1960), PARALLEL_WORKERS=1 with the s576 rationale (:1971). Files actually attached: 836 session-N.svg (8,896,812 B) + 271 session-N.mobile.svg (1,361,578 B) = 1,107 files / 10,258,390 B. routes.js /api/session POST (:919-1008): get 'sessions', put 'sessions' (slice(-100)), one put per entry ('session:<id>'), put 'last-activity' => 17 writes per chunk x 60 chunks = 1,020. Callers without SKIP_JOURNALS: end-session.sh:1689 and deploy-dashboard.sh:905; start-session.sh:1102/1104 and dashboard-autosync.sh:435 set SKIP_JOURNALS=1. KV limits page: 'Writes to same key: 1 per second'. Lean incremental marker precedent at deploy-dashboard.sh:584-655. DIRECTIVES.md:276 documents make deploy as 'code + data + full journal push'.

**Prior art found by verifier:** deploy-dashboard.sh:584-655 incremental Lean sync (heartbeat 397); push-dashboard.sh:1933-1971 (QW-4 s469 parallelisation reverted at s576); routes.js s577 per-session keys; no proposal on incremental journal push.
</details>

### DASHBOARD-10 — Deploy re-PUTs all 235 paper KV keys sequentially on every deploy (no change marker) and never uses the KV bulk endpoint

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: every deploy re-PUTs all 235 paper keys (4.4 MB) one curl at a time with no change marker and never uses the 10,000-pair KV bulk endpoint; add a hash marker and bulk writes, and delete the orphan wrangler.papers.jsonc (L2).

**Corrections:** All structural facts hold. The 1-3 min saving is an unmeasured estimate (deploy logs have no timings). Note the bulk endpoint is REST/wrangler-only, which matches the existing curl-based deploy.

**Assessment:** Sound: per-entry content-hash marker (mirroring .last-lean-sync) plus the REST bulk endpoint for full re-syncs, with per-key fallback. Deleting wrangler.papers.jsonc is safe from the repo's perspective (nothing consumes it; both references are warnings) and is duplicated in DASHBOARD-12.

<details><summary>Investigator detail</summary>

**Description:** deploy-dashboard.sh:718-752 extracts every paper from .papers-db and issues one curl PUT per key (235 keys, 4.4 MB) on every deploy, while the Lean sync next to it (:584-655) is incremental via .last-lean-sync and the comment records that a full 731-file Lean re-sync costs ~15 min of round-trips. Add the same change marker for papers (hash of each entry) and, for the full-sync cases (FORCE_FULL_LEAN_SYNC, first deploy on a seat, atlas shards), switch to the KV bulk write API (PUT …/storage/kv/namespaces/<id>/bulk, up to 10,000 pairs / 100 MB per request), which turns hundreds of HTTPS round-trips into a handful. Also drop the orphan root wrangler.papers.jsonc (worker 'hys-roof', compat date 2025-09-27) that the deploy must route around with --config.

**Impact:** Estimated 1-3 min less per deploy (235 sequential PUTs at ~0.3-0.6 s each) and ~10x faster full re-syncs; one fewer config footgun.

**Risk:** Low: the marker mirrors a proven pattern; bulk writes need the same KV scope the token already has. Keep per-key fallback when the bulk call fails (same warn-and-count semantics as kv_put).

**Governance:** Deploy plumbing (s837 blanket L2). Deleting wrangler.papers.jsonc is a one-file config removal already recommended by the 2026-06-10 audit.

**Prior art:** META/comprehensive-audit-2026-06-10-findings.json:803 and :1416 (config split-brain; orphan wrangler.papers.jsonc 'delete it or move it'); deploy-dashboard.sh heartbeat-397 incremental Lean sync.

**Evidence:** deploy-dashboard.sh:718-752 paper loop (`kv_put "paper:${paper_path}"` per entry, no marker); :584-590 comment 'Re-uploading all ~310 .lean files every deploy is ~15 min of KV round-trips'; :177-180 the wrangler.papers.jsonc hazard. .papers-db 4,583,656 B with 235 entries carrying html (python3 -I json count). Worker reads them lazily at routes.js:1263 (`paper:` + filePath). Deploys: 7 in the last two days (git log 'Record the stores regenerated by the <sha> deploy').

**Verifier checks:** Quoted deploy-dashboard.sh:718-752: one `kv_put "paper:${paper_path}"` per entry inside a while-read loop fed by sorted .papers-db keys, no marker, no bulk call; kv_put_file (:547-561) is a single-key REST PUT via curl. .papers-db: 4,583,656 B, 235 entries, all 235 with paper html (4,408,792 B). Lean marker precedent and the '~15 min of KV round-trips' comment at :584-590 confirmed. Cloudflare KV write doc: bulk API 'can accept up to 10,000 KV pairs at once', 'entire request size must be less than 100 megabytes', 'Bulk writes are not supported using the KV binding' (REST/wrangler only — the deploy already uses REST). wrangler.papers.jsonc: tracked, single commit 46eb80250 (2026-04-24), name 'hys-roof', assets=Papers, compat 2025-09-27; referenced only as a hazard (deploy-dashboard.sh:178 comment, tests/dashboard-mobile-audit.js:780 comment); hazard text at deploy-dashboard.sh:177-180 confirmed. META deploy logs ('235 papers synced') carry no step timings, so the 1-3 min estimate could not be measured. 7 deploys in two days confirmed from the record commits.

**Prior art found by verifier:** META/comprehensive-audit-2026-06-10-findings.json:803 and :1416 (config split-brain; orphan wrangler.papers.jsonc 'delete it or move it'); deploy-dashboard.sh:584-655 incremental Lean sync (heartbeat 397).
</details>

### DASHBOARD-05 — Cloudflare Bot Fight Mode JS-detection injection rewrites every HTML response and strips the Worker's ETag and Content-Length

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed live and by Cloudflare docs: JavaScript Detections injects a script into every HTML page and strips the Worker's ETag/Content-Length; it cannot be disabled under Bot Fight Mode, so the owner must choose zone-wide BFM off, a plan with optional JSD, or an origin `no-transform` (which also disables edge compression) (owner + L2).

**Corrections:** Observation and mechanism are confirmed by Cloudflare's own documentation. The recommendation needs correcting: JSD cannot be switched off while Bot Fight Mode is on, and there is no per-hostname toggle — the owner's choices are (a) turn Bot Fight Mode off for the whole thisness.us zone, (b) move to Super Bot Fight Mode/Bot Management where JSD is optional, or (c) a repo-side `Cache-Control: no-transform` on HTML responses, which stops the injection but also stops Cloudflare compressing the HTML (the Worker would then have to gzip it itself). Option (d) — make the HTML small (DASHBOARD-03/04) — stands.

**Assessment:** Present the four options above to the owner; the dead HTML ETag code should be documented rather than removed if any option other than keeping JSD is still possible. Impact 2 is right: ~890 KB per repeat page load is at stake but only for repeat visitors between shell TTL expiries, and HTML routes are a minority of bytes versus /api/state polls.

<details><summary>Investigator detail</summary>

**Description:** Every HTML response from physproof.thisness.us contains an injected `cdn-cgi/challenge-platform/scripts/jsd/main.js` loader before </body> that is not in dashboard/src (the Worker's own beacon is the only analytics tag in shell.js). Because the edge rewrites the body, the ETag set at index.js:1069-1077 (SPA shell) and :350-358 (/atlas) is dropped in br, gzip and identity encodings, so the 304 path for the ~890 KB page never fires and Content-Length is absent. Decide at zone level: disable JavaScript Detections / Bot Fight Mode for this hostname (a read-mostly public dashboard behind a Worker gains little from it), or accept it and make the HTML small (DASHBOARD-03/04) so the loss is irrelevant. Either way, remove the dead HTML ETag code or document why it stays.

**Impact:** Restores revalidation for ~890 KB per repeat page load (if disabled) or clarifies that HTML caching cannot be relied on; also removes a third-party script execution on every page view.

**Risk:** Low-medium: the toggle lives in the Cloudflare zone dashboard, not the repo; disabling bot JS detections may slightly raise bot traffic to the Worker (no login or paid surface is exposed, and /api/sync is key-protected).

**Governance:** Zone configuration outside the repository; the owner holds the Cloudflare account, so in practice this is an owner toggle with an L2 follow-up (remove or document the dead ETag code).

**Prior art:** META/s920-header-freshness/DESIGN.md:347 C14 discusses the SPA shell cache but assumes the ETag reaches clients; no proposal or audit mentions Bot Fight Mode / JSD injection.

**Evidence:** curl -sS -o /dev/null -D - -H 'Accept-Encoding: <br|gzip|identity>' https://physproof.thisness.us/{,atlas,glossary}: etag NONE in all nine combinations, Content-Length absent for identity HTML while /api/intelligence identity has content-length 1558866 (scratchpad/dashboard/live/etag-matrix.txt). curl identity / saved to live/root-identity.html: 3,004,107 B; grep -o 'cdn-cgi[^" ]*' -> cdn-cgi/challenge-platform/scripts/jsd/main.js (1); tail shows the injected iframe-injector script before </body>; grep -c beacon.min.js dashboard/src/html/shell.js -> 1 (the only intended tag). Code setting the stripped ETag: dashboard/src/index.js:1066-1077.

**Verifier checks:** Fetched /, /atlas and /glossary today with Accept-Encoding br and identity: no ETag and no Content-Length in all six responses; each identity body contains exactly one injected `/cdn-cgi/challenge-platform/scripts/jsd/main.js` iframe-injector before </body> (none in dashboard/src; shell.js has only the beacon). /api/intelligence identity carries content-length 1,559,031, JSON routes keep (weak) ETags. Code setting the stripped ETags confirmed at index.js:1066-1077 (SPA shell) and :350-358 (/atlas). Cloudflare JavaScript Detections doc: 'Enabling JavaScript Detections (JSD) will strip ETags from HTML responses where JSD is injected'; under Bot Fight Mode 'JavaScript Detections is automatically enabled and cannot be disabled' (optional only with Super Bot Fight Mode / Bot Management); with `Cache-Control: no-transform` on the origin response 'Cloudflare does not inject the JavaScript Detections script'; no per-hostname toggle is documented. Cloudflare compression doc: no-transform also disables edge compression.

**Prior art found by verifier:** META/s920-header-freshness/DESIGN.md:347 (C14) assumes the shell ETag reaches clients; no proposal, directive or audit mentions Bot Fight Mode / JavaScript Detections or no-transform.
</details>

### DASHBOARD-02 — Three base64-embedded download files are ~36% of the compressed Worker script; serve them from KV/R2/static assets instead

**Verdict:** corrected · **impact** 2 (orig 4) · **level** L2 (orig L2) · effort M · action change

**Verified:** The three base64 downloads are 36% of the gzip bundle as claimed, but Cloudflare's limit is now 64 MiB uncompressed (dist 15.55 MB = ~23%), so this is a low-priority hygiene move to KV/Static Assets, not a cap fix (L2).

**Corrections:** The '54% of the 10 MB compressed Paid cap' framing is obsolete: Cloudflare now enforces a single 64 MiB UNCOMPRESSED limit on all plans with no compressed limit, so dist/index.js at 15.55 MB is ~23% of the cap and removing the three downloads (3.0 MB of base64) takes it to ~19% — there is no growth cliff. The embedded image is a 255 KB JPEG, not the OG PNG. Remaining real benefits: ~3 MB less base64 decoded per isolate start, a smaller 15.5 MB upload per deploy, and platform ETag/compression for the downloads. A download-route test exists (tests/compassionate-intelligence.mjs) but is not a deploy gate.

**Assessment:** Still a reasonable hygiene change (KV or Static Assets for the three files, Content-Disposition preserved) but no longer urgent; drop the cap-headroom rationale. The 'switch to wrangler deploy' sub-item is a larger plumbing change that the README deliberately avoids because of the OAuth account mismatch — treat it separately and only with the scoped token. Wire tests/compassionate-intelligence.mjs (or a Layer 4 probe) before moving the routes.

<details><summary>Investigator detail</summary>

**Description:** index.js:48,54,56 import Papers/heritable-whole/paper.pdf, compassionate-intelligence.pdf and compassionate-intelligence-review-bundle.zip with esbuild's 'binary' loader, which base64-encodes them into the script (decoded into Uint8Arrays at isolate start). Together they are 2,255,591 B raw -> 3,007,460 base64 chars in dist and ~1.96 MB of the 5.45 MB gzip bundle; the OG PNG (255 KB) and six fonts (190 KB) follow the same pattern. Move the downloads to KV (deploy-dashboard.sh already has kv_put and content-hashed TTL blobs for the atlas), to R2, or to Workers Static Assets (free, compressed and ETagged by the platform, not counted in the script size). That drops the script to ~3.5 MB gzip (~35% of the cap) and removes the per-isolate base64 decode. Implementation option: `wrangler deploy` honours CLOUDFLARE_API_TOKEN/CLOUDFLARE_ACCOUNT_ID non-interactively, which would also let the [assets] directory and wrangler.toml drive production and retire the hand-rolled multipart PUT (the OAuth-account mismatch in dashboard/README.md is the only reason it exists).

**Impact:** -1.96 MB compressed / -3.0 MB raw script (cap headroom 54% -> ~35%); faster cold starts; removes the growth cliff for the next PDF/zip a paper adds.

**Risk:** Medium-low. Download URLs must keep working (same paths, Content-Disposition preserved); KV reads add a few ms per download request. The pre-deploy smoke and Layer 4 probes do not cover these download routes -- add a probe. Switching to wrangler deploy changes deploy plumbing and needs the scoped token to carry the extra permission for assets.

**Governance:** Deploy/serving plumbing -- covered by the s837 blanket L2 for infrastructure/tooling (DIRECTIVES.md:112); no statement, count or taxonomy change.

**Prior art:** META/comprehensive-audit-2026-06-10-findings.json:803 (config split-brain: production PUT bypasses wrangler.toml) and :1416 (orphan hys-roof asset worker). Deploy-dashboard.sh:489 ('a 7 MB multipart PUT', s902) documents the size at the time; it is now 15.5 MB.

**Evidence:** base64 < file | tr -d '\n' | wc -c and gzip -6: zip 1,266,460 raw -> 1,688,616 b64 -> 1,271,618 gz(b64); paper.pdf 763,235 -> 1,017,648 -> 468,458; CI pdf 225,896 -> 301,196 -> 224,489; fonts 190,472 -> 253,972 -> 192,363 (scratchpad/dashboard/binary-inflation.txt). python3 scan of dist/index.js: base64 runs [1688616,1017648,301196,255292,64268] sum 3,327,020 of 15,554,582 B. Imports: dashboard/src/index.js:45-59; loader map esbuild.config.mjs `loader: { '.woff2': 'binary', ... '.pdf': 'binary', '.zip': 'binary' }`. Serving code: index.js:729-736, 776-790. Cap: Cloudflare Workers 10 MB compressed (Paid); current 5,451,129 B gzip.

**Verifier checks:** ls -la dashboard/dist: index.js 15,554,582 B (built 2026-10-12 21:48); gzip -6 5,466,710, gzip -9 5,451,129, brotli -q9 4,364,258. Re-ran the base64 scan: runs of 1,688,616 (zip), 1,017,648 (pdf), 301,196 (pdf), 255,292 (a data:image/jpeg 'hyper-flag', not a PNG), 64,268 (woff2); gzip of the three download runs = 1,964,565 B (36% of the gzip bundle). Quoted index.js:48,54,56 binary imports, esbuild.config.mjs:114 loader map ('.pdf':'binary','.zip':'binary'), serving code index.js:729-736 and 776-790 (Content-Disposition preserved). Raw file sizes confirmed (1,266,460 / 763,235 / 225,896 B). Fetched developers.cloudflare.com/workers/platform/limits (Last updated Oct 12, 2026): 'Worker size (uncompressed) | 64 MiB | 64 MiB', 'There is no compressed size limit. Only the uncompressed bundle size counts.'; corroborated by a 2026-10-11 third-party write-up citing the 2026-09-04 changelog (old 3 MB/10 MB compressed caps removed). dashboard/README.md:31 confirms why the multipart PUT exists (wrangler OAuth token targets a different account). tests/compassionate-intelligence.mjs:36,39 does exercise paper.pdf and review-bundle.zip but is referenced only from Papers/compassionate-intelligence/WEB-README.md, not wired into Makefile or deploy gates.

**Prior art found by verifier:** META/comprehensive-audit-2026-06-10-findings.json:803 (config split-brain) and :1416 (orphan hys-roof worker); deploy-dashboard.sh:489 '7 MB multipart PUT' (s902); dashboard/README.md:31 documents the no-wrangler-deploy rule.
</details>

### DASHBOARD-07 — The 25 paper bundlers stamp a source mtime into each committed bundle, so one-line, 300 KB-blob commits recur on every rebuild

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort S · action change

**Verified:** All 25 bundlers stamp a per-clone source mtime, but since the s789 fix only 3 stamp-only bundle commits occurred and each costs ~0.7 KB on disk; make the stamp deterministic to remove cross-seat noise, not to save space (L2).

**Corrections:** The mechanism (source-mtime stamp varies per clone/checkout) is real, but the evidence overstates frequency and cost: five of the six cited commits predate the s789 fix and the sixth carried real content; since the fix there have been only 3 stamp-only bundle commits across all 25 bundles in two months. Repository cost is negligible (~0.7 KB per spurious blob on disk, 94 KB for riemann's entire 141-blob history), so the benefit is git-status noise and spurious cross-seat diffs, not bytes.

**Assessment:** Still correct and cheap: replace the mtime with a deterministic provenance line (source git blob id or sha256) and skip the write when the output is byte-identical; mechanical across 25 scripts (L1 per file, L2 as a sweep under the s837 blanket). Nothing parses the stamp.

<details><summary>Investigator detail</summary>

**Description:** scripts/bundle-*.js (25 files) write `// Bundled from source mtime: <ISO>` into dashboard/src/assets/*-paper.js / *-essay.js (bundle-riemann-paper.js:30,72,112). The mtime differs per clone and per checkout, so a deploy from any seat rewrites every bundle header even when the paper did not change, and those rewrites get committed: the last six commits touching riemann-paper.js each changed exactly one line while storing a new ~330 KB blob. Replace the stamp with something deterministic (the source file's git blob id, or no stamp -- the deploy receipt already names the commit), and have each bundler skip the write when the body is byte-identical. This is independent of the owner question in DASHBOARD-09 (whether to track the bundles at all).

**Impact:** Stops ~0.3-0.36 MB of new blob per paper per spurious rebuild (25 bundles, 143 historical blobs for one paper); removes cross-seat 'modified' noise in git status after every deploy.

**Risk:** Very low: the stamp is a comment; nothing parses it (git grep shows no consumer). Keep a stable provenance line (git blob id) so reviewers can still see which source produced the bundle.

**Governance:** Mechanical change repeated across 25 generator scripts (same one-line pattern); tooling under the s837 blanket L2. Within a single bundler it is L1.

**Prior art:** bundle-riemann-paper.js:24 's789: derive the stamp from the SOURCE mtime, not the clock' (the previous fix, which stopped clock churn but not cross-clone mtime churn); fda369a56 'commit the paper bundles the s905 deploy rebuilt'.

**Evidence:** for c in $(git log --format=%h -6 -- dashboard/src/assets/riemann-paper.js); do git show --stat --format='' $c -- …; done -> 68ca5410d 2+/2-, b38e77a2a 1+/1-, 7da52006a 1+/1-, 9f9462ee6 1+/1-, dd339fe24 1+/1-, 479384c01 1+/1-. grep -l 'Bundled from source mtime' scripts/bundle-*.js | wc -l -> 25. Blob history: riemann-paper.js 141 distinct blobs / 46,045,768 B; yang-mills 143 / 49,874,090; gup 140 / 44,051,960; awareness 149 / 34,664,899 (scratchpad/dashboard/blob-history.txt). Header sample: dashboard/src/assets/yang-mills-paper.js line 4 'Bundled from source mtime: 2026-10-06T03:26:23.494Z'.

**Verifier checks:** grep -l 'Bundled from source mtime' scripts/bundle-*.js: 25 of 25. bundle-riemann-paper.js:24-33 bundledStamp() uses fs.statSync(SRC_HTML).mtime (checkout time differs per clone), emitted at :72 and :112. Replayed the six cited riemann commits: 479384c01, dd339fe24, 9f9462ee6, 7da52006a (2026-08-02/05) changed the OLD clock stamp `// Bundled: <now>` (pre-s789); b38e77a2a is the s789 fix itself; 68ca5410d (2026-10-05) changed 2 lines including real content (s918 corrections). Scanned all 25 bundles for commits since 2026-08-06 whose bundle diff touched only the stamp: 30 bundle-file commits, 3 stamp-only (fda369a56 x2 on 2026-09-18, 1fb0d2a82 on 2026-10-11). git cat-file objectsize:disk over all 141 historical riemann-paper.js blobs: 94,005 B total on disk vs 46,045,768 B raw (~0.7 KB per blob after delta). No consumer parses the stamp (only META audit prose mentions it).

**Prior art found by verifier:** bundle-riemann-paper.js:24 s789 fix (clock -> source mtime); fda369a56 (2026-09-18) committed bundles the s905 deploy rebuilt; deploy-dashboard.sh:97-114 reruns all bundlers each deploy ('idempotent').
</details>

### DASHBOARD-08 — Store producers rewrite files when only the `generated` stamp changed, inflating the per-deploy 'Record the stores regenerated' commits

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Confirmed that f965fdf84 rewrote 15 stores for a timestamp only, but the 8 record commits cost 3.2 MB on disk and 6 of them carried real changes; make producers content-idempotent except where check-dashboard-freshness.py uses the stamp as run evidence, and keep the per-deploy commit cadence (L2).

**Corrections:** (1) Real repository cost is small: the 8 record commits added 3.18 MB on disk (154.9 MB raw), not '36 paths / 22 MB' (that is working-tree size) nor 'dozens of MB per week'. (2) Only 2 of the 8 commits were stamp-only; the rest recorded real store changes. (3) Consumer hazard not named in the finding: write-if-unchanged would break the freshness checker's stamp contracts for .axiom-closure-census.json and the rigor detector reports after any Lean edit that leaves their content unchanged — those producers must keep a run stamp (or the checker must read it from elsewhere). (4) The 'commit once per close-out' half conflicts with the git==live receipt convention (fda369a56, prop-2026-09-18-001) that the integrator policy exists to uphold.

**Assessment:** Keep fix (1) — content-idempotent producers — but exempt or redesign the stores whose `generated` stamp is a freshness contract (census, rigor suite); skip fix (2) or file it as a proposal to the integrator, since deferring store commits reintroduces live/git divergence. Expect fewer and smaller commits, mostly as noise reduction rather than size savings.

<details><summary>Investigator detail</summary>

**Description:** refresh-dashboard-metrics.sh runs 26 producers before every publish; most rewrite their store unconditionally, so a deploy with no Lean change still dirties ~19-36 tracked stores and the integrator then commits them. In f965fdf84 (deploy 25c70f8d3) 15 of 19 changed files differ by exactly one line -- the timestamp. Two fixes, both in tooling: (1) make each producer compare the new content minus its stamp against the existing file and skip the write when equal (update-doc-state.py already does this; step 26 'writes only when a value changed'); (2) record stores once per session close-out instead of after every deploy (the integrator policy that produced 8 such commits in two days). Keep a separate, explicit `measured_at` only where the freshness checker needs it; the design already warns that a fresh stamp on unchanged inputs implies currency it does not have (push-dashboard.sh:1079-1086).

**Impact:** Fewer and smaller commits per deploy (dozens of MB of blob churn per week at the current 3-4 deploys/day), a quieter git status for every seat, and store diffs that mean something.

**Risk:** Medium: tests/push-dashboard-prerequisites.py pins the producer order and fail-closed stops, and scripts/check-dashboard-freshness.py compares live vs shipped vs re-derived values -- producers must still exit non-zero on failure and must not skip when inputs changed. Do not touch the honest-count taxonomy or any count definition; only the write-if-changed behaviour and the commit cadence.

**Governance:** Producer idempotence is tooling (s837 blanket L2). Changing the commit cadence is an integrator/owner policy under docs/COORDINATION.md and the s920 directive (DIRECTIVES.md:346-358), so treat the cadence half as a proposal to the integrator (L2/L3), not an auto-execute.

**Prior art:** DIRECTIVES.md:346-358 (s920: every publish regenerates the header stores + post-publish check); META/s920-header-freshness/DESIGN.md §1.3-1.4 (helper runs twice per deploy, second ~5 s); scripts/repo_state.py REPORTS set classifies these stores; refresh-dashboard-metrics.sh step 26 comment ('It writes only when a value changed').

**Evidence:** git show --stat f965fdf84: 19 files, 30 insertions / 30 deletions; .axiom-discharge-report.json, .axiom-stratification.json, .conclusion-defeq-report.json, .conditional-form-report.json, .effort-summary.json, .exfalso-vacuous-report.json, .honesty-self-test.json, .module-import-graph.json, .proof-kind-history.jsonl, .proof-kind-summary.json, .references-db, .signature-registry, .sorry-db, .trust-weighted.json, data/experiment-benchmark.json each '2 +-'. Union of the 8 record commits: 36 paths / 22,137,597 B (scratchpad/dashboard/store-set.txt), led by .signature-registry 9,211,201 B (64 commits/30 d), .sorry-db 3,413,825 (75), .references-db 2,641,958 (69), .session-continuity.json 1,804,239 (49). Producer list: scripts/refresh-dashboard-metrics.sh steps 1-26; only step 26 (update-doc-state.py) is documented as write-on-change. git grep 'Record the stores regenerated' -- scripts Makefile docs -> no script writes the message.

**Verifier checks:** git show --stat f965fdf84: 19 files, 30 insertions/30 deletions; diffs of .sorry-db, .signature-registry, .references-db show only the `generated` line changed. git log --grep 'Record the stores regenerated': 8 commits 2026-10-11 15:27 .. 2026-10-12 20:55 (7 deploys + 1 close-out). Per-commit stats: f965fdf84 30/30 and c69bc04e4 31/31 are ~stamp-only; 64a89fd8d 386/386, b6bd625ff 831/493, 5f93a5bf5 545/30, 29d3ed073 410/61, 963bdabae 620/359, 26f499125 1090/72 carried real changes. New blobs across the 8 commits: 205, raw 154,868,060 B, on disk 3,182,437 B. refresh-dashboard-metrics.sh: 26 numbered fail-closed steps confirmed; only step 26 is write-on-change. check-dashboard-freshness.py:877-903 (census contract: `generated` must be >= newest .olean) and :1262-1280 (rigor: `oldest_generated` must be >= newest PhysProof/**/*.lean) use stamps as run evidence. DIRECTIVES.md:346-358 (s920) requires every publish to regenerate header stores; fda369a56 and prop-2026-09-18-001 record the git==live receipt convention.

**Prior art found by verifier:** DIRECTIVES.md:346-358 (s920 freshness directive); META/s920-header-freshness/DESIGN.md §1.2-1.4 (helper runs twice per deploy); refresh-dashboard-metrics.sh step 26 write-on-change precedent; check-dashboard-freshness.py census/rigor stamp contracts; push-dashboard.sh:1079-1086 stamp caveat.
</details>

### DASHBOARD-09 — Generated build outputs (glossary.js, glossary-index.js, dashboard-glossary.md, unified-validation.json, openai-math.json, 25 paper bundles) are committed on every rebuild: ~546 MB of raw blob history for ten files -- owner decision on tracking them

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L3) · effort M · action remove

**Verified:** Generated dashboard files are committed 18-49 times a month as claimed, but their whole history is ~7.5 MB on disk (0.6% of the pack) and client-app.js is source, not generated; keep tracking them and fix determinism (option B) rather than untracking (L2).

**Corrections:** The '~546 MB of raw blob history ... dominate the dashboard's history growth' framing is misleading: after delta compression the ten files occupy ~7.5 MB on disk, and all of dashboard/ added 5.4 MB of the repository's 177 MB on-disk growth in the last 7 days (META added 152.7 MB). client-app.js must be removed from the 'generated outputs' sum (546 -> ~388 MB raw). The real costs are commit noise and cross-seat merge conflicts on generated files, not storage.

**Assessment:** Option A (untrack generated outputs) is not worth its risk: it would break clean checkouts and tests that import glossary.js, undercut the s920 commit-bound receipts, and was deliberately rejected at s905/s918 (fda369a56) and prop-2026-08-30-004 — and it saves almost nothing on disk. Recommend option B only: make the generators deterministic (DASHBOARD-07/08) so commits happen only on real content change; that is tooling under the s837 blanket (L2). Untracking would be an L3 convention change; no history rewrite is involved either way.

<details><summary>Investigator detail</summary>

**Description:** esbuild.config.mjs regenerates glossary.js, glossary-index.js, unified-validation.json, openai-math.json and the gloss excerpts before every build, and deploy-dashboard.sh:103-113 re-runs all 25 paper bundlers before every deploy, so the tracked copies are never the input to a deploy -- yet they are committed 18-49 times per month and dominate the dashboard's history growth. Options: (A) stop tracking the generated outputs (add to .gitignore, keep sources data/glossary-entries.json, Papers/, the generators) and let the deploy receipt (commit + sha256 of dist/index.js) carry provenance; (B) keep tracking but regenerate only at close-out and after DASHBOARD-07/08 make them deterministic, so a commit happens only when content changed. The s905/s918 decision ('they are what the live site serves', fda369a56) and prop-2026-08-30-004 chose tracking deliberately, so this is presented as a choice, not a recommendation to delete history.

**Impact:** Option A removes ~3-5 MB of generated content from every rebuild commit and most of the dashboard's history growth going forward; option B keeps the 'live == git' receipt while cutting churn to real changes. Neither deletes existing history.

**Risk:** Option A changes what a clone contains: any script or test that reads the generated files without first running the generator would break (scripts/check-glossary-publication.py, tests/glossary-*.mjs, tests/dashboard-surfaces.mjs import ../dashboard/src/html/glossary.js). It also moves the 'what is live' evidence from git to the deploy receipt, which the project has been strengthening (s920 clean-checkout CI).

**Governance:** Changes the publication-evidence convention chosen at s905/s918 and prop-2026-08-30-004 (which outputs are canonical in git) -- propose and wait. No history rewrite is proposed (that would be L4).

**Prior art:** fda369a56 'dashboard: commit the paper bundles the s905 deploy rebuilt (they are what the live site serves)'; prop-2026-08-30-004 [approved]; prop-2026-09-18-001 [approved] (live dashboard re-diverged from git); DIRECTIVES.md:25 s920 clean-checkout CI with commit-bound receipts.

**Evidence:** blob history (git log --format=%H -- f | git rev-parse c:f | sort -u | git cat-file -s): glossary.js 86 blobs 102,188,492 B; client-app.js 92 / 157,736,941; glossary-index.js 18 / 16,695,742; glossary-entries.json 20 / 29,481,298; unified-validation.json 42 / 37,921,088; openai-math.json 29 / 27,270,951; yang-mills/riemann/gup/awareness bundles 143/141/140/149 blobs, 174.6 MB (scratchpad/dashboard/blob-history.txt). 30-day commit counts: glossary.js 39, glossary-index.js 18, unified-validation.json 42, openai-math.json 29, docs/generated/dashboard-glossary.md 24. Generation points: dashboard/esbuild.config.mjs lines 9-28 (python3/node generators run on every build); scripts/deploy-dashboard.sh:97-113 (bundlers 'regenerating on every deploy is free'). Headers: dashboard/src/html/glossary.js:1 'GENERATED by scripts/build-glossary.py'; dashboard/src/assets/yang-mills-paper.js:1-4 'AUTO-GENERATED … Do not edit directly'.

**Verifier checks:** Re-derived blob histories with git cat-file --batch-check '%(objectsize) %(objectsize:disk)': glossary.js 86 blobs 102,188,492 B raw / 2,617,268 B on disk; riemann-paper.js 141 blobs 46,045,768 / 94,005; prior-attempt table for all ten files sums to ~546 MB raw but only ~7.5 MB on disk (0.6% of the 1.24 GiB pack; git count-objects: 201,847 objects, 3 packs, .git 1.3 GB). 7-day growth scan (688 commits, 12,023 new blobs): all new blobs 177.3 MB on disk, of which dashboard/ is 5.4 MB (221 MB raw) and META 152.7 MB. client-app.js (92 blobs / 157.7 MB raw) is hand-written source (header: extracted from shell.js 2026-07-29), not a generated output. 30-day commit counts confirmed (glossary.js 39, glossary-index.js 18, unified-validation.json 42, openai-math.json 29, dashboard-glossary.md 24). Generators at esbuild.config.mjs:9-30 and deploy-dashboard.sh:97-114 confirmed. Consumers of the tracked glossary.js: dashboard/src/index.js import, scripts/atlas-gloss-gen.mjs, scripts/check-dashboard-build.sh, scripts/check-doc-freshness.py, tests.

**Prior art found by verifier:** fda369a56 'commit the paper bundles the s905 deploy rebuilt (they are what the live site serves)'; prop-2026-08-30-004 [approved]; prop-2026-09-18-001 [approved] (live re-diverged from git); DIRECTIVES.md:25 s920 clean-checkout CI with commit-bound receipts.
</details>

## 8. Privacy and security

### PROCESS-02 — Stop hook auto-starts a network-posting telemetry daemon on any machine; make it opt-in per seat

**Verdict:** confirmed · **impact** 4 (orig 4) · **level** L2 (orig L2) · effort S · action change

**Verified:** Confirmed: every Stop on any seat with a sync key auto-starts emit-sysmetrics.py; this Mac posts context+vitals (no limits: no creds file) onto the public gauges and dirties the tracked log. Add the per-seat opt-in (L2).

**Corrections:** On THIS Mac the daemon posts only `context` and `vitals`: no account-usage percentages (no ~/.claude/.credentials.json and no CLAUDE_SESSION_KEY_* in .env, so usage-stats.sh falls to 'estimate' and emit.sh skips --limits) and no sysmetrics (collect_metrics raises on macOS). The 5h/7d percentages and process counts visible publicly come from legion and are a designed header feature. Telemetry rate from this Mac is ~1.3k lines/day (measured 8 lines per 9 min), not ~1,700. Additional defect missed by the finding: the worker writes context-usage/session-vitals last-writer-wins with no seat check (routes.js:469/533) and the Mac's key is accepted (its spurious build event reached the feed, no .emit-queue), so the Mac's gauges interleave with legion's on the public header; a GET 23 s after a Mac post still showed legion's values, consistent with KV eventual consistency, so the overwrite was not directly observed. The .env comment itself says the sync key 'lives in legion's .env; fill in if data-push from the Mac is ever needed', yet it is filled in.

**Assessment:** Mirroring dashboard-autosync.sh guards_ok() (env flag, marker file, DEFAULT_SEATS incl. legion-cachy) for start-daemons.sh/ensure-daemons.sh, plus an emit.sh refusal of metrics-channel posts from non-enabled seats, is the right fix and is L2 under s837; keep DIRECTIVES.md:370 untouched for the canonical seat (any directive text change is owner-level). Also consider stamping a seat/host field on gauge events so the worker can ignore non-canonical gauges. Do not remove the key from .env outright: push-dashboard.sh needs it for the policy-permitted Mac deploy path.

<details><summary>Investigator detail</summary>

**Description:** ensure-daemons.sh (Stop) -> daemon-watchdog.sh -> start-daemons.sh -> emit-sysmetrics.py runs on every machine where a Claude/Codex session opens this repo. If .env carries PHYSPROOF_DASH_URL/PHYSPROOF_SYNC_KEY (it does on this Mac, non-empty), the daemon posts to the public dashboard: emit.sh --stats every 60 s (usage-stats.sh reads the OAuth token in ~/.claude/.credentials.json and queries api.anthropic.com/api/oauth/usage, or claude.ai cookie API keys from .env; posts 5h/7d usage %), --context, --vitals (session-vitals.py), and on Linux the sysmetrics payload with per-process data (lean/lake pids+modules, count of claude processes run with --dangerously-skip-permissions and their RSS, worktree agent ids, OS/kernel/uptime). It also appends ~1,700 telemetry lines/day to the tracked JOURNAL/activity.log from the satellite. The s905 'two manual checks' before any Mac publish are uncodified. Recommended: mirror scripts/dashboard-autosync.sh guards_ok(): daemons start only when PHYSPROOF_DAEMONS=1, or a .daemons.enabled marker exists, or SEAT (uname -n) is in a DEFAULT_SEATS list (legion); the Stop hook and make session print the skip reason; emit.sh refuses network posts from non-enabled seats unless PHYSPROOF_EMIT_FORCE=1. Keep DIRECTIVES.md:370's intent (daemons at session start) for the canonical seat.

**Impact:** Removes an unintended telemetry/usage-data channel from every satellite and worker machine, stops satellite daemons from dirtying a tracked file, and removes a moving part (watchdog -> start-daemons chain) from every Stop on non-canonical seats.

**Risk:** If legion's hostname is not in DEFAULT_SEATS the live header goes stale there; ship the list with legion's seat and a loud skip message. Satellites that intentionally publish (s905 procedure) opt in with the marker.

**Governance:** Session-lifecycle/daemon plumbing (s837 L2 authorization). Touches DIRECTIVES.md:370 semantics only for non-canonical seats; if the owner wants the directive text amended, that line edit is L3. Any decision to stop publishing usage limits at all is the owner's (telemetry is a public-dashboard feature).

**Prior art:** DIRECTIVES.md:370 [pre-s310] 'Start push-inverter.sh + emit-sysmetrics.py at session start'; .claude/hooks/ensure-daemons.sh (commit 10d2fa526, 2026-06-17); prop-2026-08-02-002 (approved L2, driverless watchdog hosted in daemon-watchdog.sh); scripts/dashboard-autosync.sh per-seat opt-in (s920 design) as the model; memory note mac-satellite-deploy.md 'Mac deploy policy-permitted only behind two uncodified checks (journal 905)'. No proposal covers daemon opt-in.

**Evidence:** ps: 'Python .../scripts/emit-sysmetrics.py --interval 30' pid 4093 ppid 1 etime 18:12 (started 21:36 while no make session ran; .session-briefing.md is from Oct 4). .env key names: PHYSPROOF_DASH_URL, PHYSPROOF_SYNC_KEY (grep -cE '^PHYSPROOF_SYNC_KEY=.+' .env -> 1). emit-sysmetrics.py:493-536 emit() curl POST $dash_url/api/event with X-Sync-Key; :596-606 runs emit.sh --stats every 60 s; emit.sh:420-497 --stats -> usage-stats.sh (CREDS_FILE=$HOME/.claude/.credentials.json, api.anthropic.com/api/oauth/usage), --vitals; .emit-stats-done advanced 21:59:32 (dashboard reachable). JOURNAL/activity.log today: 865 'context |' + 851 'vitals |' lines; git diff --stat -> +55 lines/hour. dashboard-autosync.sh:125-150 already implements the per-seat opt-in; .dashboard-autosync.enabled absent here so autosync is correctly OFF while the daemon is ON.

**Verifier checks:** Quoted .claude/settings.json Stop entries (mid-session-checkpoint.sh, ensure-daemons.sh); ensure-daemons.sh:21 `stat -c %Y` throttle, :29 `nohup bash scripts/daemon-watchdog.sh`; daemon-watchdog.sh:29 stat -c, :94 `exec start-daemons.sh`; start-daemons.sh:98 /proc cmdline, :212 `nohup python3 emit-sysmetrics.py --interval 30`. emit-sysmetrics.py:493-536 emit() curl POST $PHYSPROOF_DASH_URL/api/event with X-Sync-Key from env/.env, payload fields :369 (--dangerously-skip-permissions count), :475-489 lean_procs/lake_procs/claude_agents/worktree_agents/claude_rss_gb/os/kernel/uptime; :596-606 emit.sh --stats every 60 s. emit.sh:420-499 --stats -> --context (reads newest ~/.claude/projects/<slug>/*.jsonl usage), usage-stats.sh --json, --limits only when pct>=0, --vitals, probes /api/events. usage-stats.sh:36 CREDS_FILE=$HOME/.claude/.credentials.json, :138-157 OAuth GET api.anthropic.com/api/oauth/usage, :102-115 claude.ai cookie API with CLAUDE_SESSION_KEY_*; no Keychain path. Redacted .env key names: OP_CF_ITEM, PHYSPROOF_DASH_URL, PHYSPROOF_SYNC_KEY (non-empty, count 1), CF_UPLOAD_CURL_EXTRA. ~/.claude/.credentials.json absent on this Mac. python3 platform.freedesktop_os_release() raises FileNotFoundError here. ps: daemon pid 4093 (etime 10:53 at 08:33) replaced by pid 93528 at ~08:41; .sysmetrics.pid=50080 dead; .daemon-watchdog-stamp/.start-daemons.lock 08:32. Live log grew 3001->3009 lines in 9 min (context+vitals only, no new limits lines). Public GETs (--max-redirs 0): /api/sysmetrics 200 (60 samples with claude_agents, worktree_agents, claude_rss_gb, lean_procs, lake_procs, os 'CachyOS Linux', kernel, uptime); /api/state 200 with usageLimits {h5 2%, d7 99%, resets_at}, contextUsage, sessionVitals; /api/events?type=limits|context|vitals|sysmetrics -> [] (routes.js:39 METRIC_EVENT_TYPES). routes.js:429-535: /api/event checkAuth then unconditional KV puts of context-usage (:469) and session-vitals (:533), no seat identity. dashboard-autosync.sh:118-150 guards_ok() with DEFAULT_SEATS=legion-cachy. DIRECTIVES.md:370 confirmed. Memory mac-satellite-deploy.md confirms the two s905 checks are uncodified.

**Prior art found by verifier:** DIRECTIVES.md:370 [pre-s310] start daemons at session start; .claude/hooks/ensure-daemons.sh (2026-06-17); prop-2026-08-02-002 approved L2 (driverless watchdog hosted in daemon-watchdog.sh); scripts/dashboard-autosync.sh per-seat opt-in with DEFAULT_SEATS=legion-cachy; memory mac-satellite-deploy.md (s905 two uncodified checks). No proposal covers daemon opt-in.
</details>

### CRITIC-03 — Dashboard read surface and key operations have never been re-audited: every /api/* GET is public (account usage gauges, context usage, host telemetry, briefing with home paths), one static SYNC_KEY on two seats with no rotation runbook, and a six-month ruleless gitleaks window

**Status:** single-source (not adversarially verified) · **impact** 3 · **level** L2 · effort M · action change · confidence high

**Description:** Static review plus live GETs: all 13 probed `/api/*` endpoints answer 200 with no authentication — /api/state (3.55 MB raw) carries `usageLimits` (the owner's Anthropic 5h/7d utilisation: d7 99% at 14:39Z today), `contextUsage` (44%), `sessionVitals`, the home solar/battery `inverter` feed, `leanFileIndex` (710 files) and `mathlibImports`; /api/sysmetrics publishes OS, kernel, uptime, package watts, CPU temperature, per-core load and the module names of running lean/lake processes (including temp lint probes such as `.tmp.physproof-lint-1GH6w7.probe`); /api/briefing publishes the full 168 KB internal briefing including three `/home/mischa/...` paths and the 5h-window countdown; /api/heartbeats (3.0 MB raw, 970 KB wire) and /api/session-continuity (1.5 MB) are full dumps. Several of these are deliberate 'living dashboard' features (the SPA renders the d7 gauge at client-app.js:14842 and the inverter bars at :15428), so the question for the owner is data minimisation, not a bug: the account-quota gauges, process module names and absolute paths are the items with no reader-facing value. Write side: the model is one static SYNC_KEY (wrangler secret, timing-safe compare at cors.js:14-34, CORS origin pinned, 11 auth-gated routes) shared by every writer — it is present in this Mac's .env despite the file's own comment that it 'lives in legion's .env' — with no key id, so writes cannot be attributed to a seat and a leak forces a global rotation for which no runbook exists (git grep for rotation/`wrangler secret put SYNC_KEY` in docs -> nothing beyond the Worker's error string). The unauthenticated `POST /api/data/:dataset/refresh` (data.js:78-110) triggers upstream PDG/NIST fetch bursts, rate-limited to 1/min/dataset via KV. SECURITY-AUDIT.md is dated 2026-04-12 and predates the growth to 11 write routes, the telemetry daemons and the gitleaks regression that .gitleaks.toml itself documents: until 2026-10-11 the file had only an allowlist, so the pre-commit scan 'ran with no rules at all and passed everything, including the plaintext API key in an untracked .codex/config.toml'. A bounded HEAD scan (credential shapes, excluding META and activity archives) is clean, but history during that window was never re-scanned. Recommended: (1) scrub absolute paths and the usage countdown from the published briefing in compose or push (L1); (2) owner decision on dropping usageLimits/contextUsage/process module names/os+kernel from the public payloads (keep the gauges only if wanted as a feature); (3) add `X-Sync-Key-Id` + a KV allowlist of per-seat keys and a documented rotation procedure (wrangler secret put + per-seat .env update + verification), and note which seats hold a key; (4) run a one-off `gitleaks detect` over full history for the April-October window and refresh SECURITY-AUDIT.md with a dated re-audit of the current route table.

**Impact:** Closes the gap between a transparent research dashboard and operational over-sharing: removes the owner's account-quota gauges, host fingerprint and filesystem layout from a public API if the owner so decides, makes dashboard writes attributable per seat and rotatable in minutes, and replaces a 6-month-old audit with one that reflects the 11 write routes and the telemetry daemons. Low cost, removes an unbounded-downside class of risk.

<details><summary>Evidence, risk, governance</summary>

**Evidence:** `for ep in sysmetrics briefing briefing-meta state session-continuity events?limit=5 analytics claude-md sessions heartbeats history telescope statement-audit; do curl -sS --max-redirs 0 -o f -w '%{http_code} %{size_download}' https://physproof.thisness.us/api/$ep; done` -> all 200; sizes 64477, 168550, 79, 3550608, 1516931, 6226, 3100, 3369, 119660, 2996087, 58620, 18057, 7416; state.json keys usageLimits {h5 {pct 2}, d7 {pct 99}, updated_at 2026-10-13T14:39:13Z}, contextUsage {pct 44}, inverter {...}, leanFileIndex 710 entries; sysmetrics.json latest sample os 'CachyOS Linux', kernel '7.2.9-1-cachyos', uptime, pkg_watts 30, cpu_temp 180, lean_procs [{module: 'PhysProof.PhysProof.Physics.QFT.Constructive.WilsonRectangleAudit', rss_mb 2213.6}], another sample module '.tmp.physproof-lint-1GH6w7.probe'; scripts/emit-sysmetrics.py:486-488 (uptime/os/kernel), :369 (--dangerously-skip-permissions process count); briefing.txt lines 221, 669, 761 (/home/mischa/...), line 81 'Reset countdown: 104m until refresh (7% of 5h window elapsed)'; dashboard/src/html/client-app.js:14842 (d7 gauge), :15428-15432 (inverter bars), :15196 fetch('/api/heartbeats', {cache:'no-store'}); dashboard/src/api/cors.js:1-34; routes.js checkAuth call sites :412,:430,:632,:699,:769,:920,:1073,:1110,:1358,:1424,:1468; routes.js:253 in-memory checkRateLimit; data.js:78-110 unauth refresh + :203-225 KV rate limit; .env key names OP_CF_ITEM, PHYSPROOF_DASH_URL, PHYSPROOF_SYNC_KEY (values not read; PROCESS-02 confirms non-empty) with comment 'lives in legion's .env'; `git grep -n -i -E 'rotat|wrangler secret put SYNC_KEY' -- docs OPERATIONS.md SECURITY-AUDIT.md README.md` -> no SYNC_KEY rotation text; `git grep -n PHYSPROOF_SYNC_KEY -- docs OPERATIONS.md README.md .env.example` -> .env.example:5 only; SECURITY-AUDIT.md:3 'Date: 2026-04-12'; .gitleaks.toml:3-6 comment on the ruleless period; bounded scan `git grep -I -n -E '(sk-ant-api..-|AKIA[0-9A-Z]{16}|ghp_|xox[baprs]-|BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY|PHYSPROOF_SYNC_KEY=[A-Za-z0-9]{16,})' HEAD -- . ':!META' ':!JOURNAL/activity-archive'` -> 0 hits.

**Risk:** Removing fields breaks the SPA views that render them (gauges, inverter bars, live page) unless done together; per-seat keys require updating every writer's .env and the Worker secret in one step (a partial rollout locks out a seat's sync, which the publication-verification pipeline treats as a failure). A full-history gitleaks run is read-only but slow on a 1.2 GB pack.

**Governance:** Dashboard/tooling changes fall under the s837 blanket L2; the choice of which public telemetry to keep is an owner product decision and should be framed as options in the proposal rather than executed. Nothing here touches Lean statements, counts or journals; a history scan must remain read-only (no rewrite).

**Prior art:** PROCESS-02 covers the posting side (daemon auto-start, usage-stats reading ~/.claude/.credentials.json, payload contents) and recommends per-seat opt-in; PROCESS-06 covers telemetry noise in the activity log; DASHBOARD-01 covers ETags on /api/state and /api/heartbeats. None examines the public read surface, the key model/rotation, or the audit's age. SECURITY-AUDIT.md (2026-04-12) is the last audit; DOCS-08 only notes it is unreferenced.
</details>

### CRITIC-06 — 91 full Claude session transcripts sit in the public sr.ht history, and three close-out scripts still list the live .devlog/ transcript sink for auto-staging — one .gitignore line away from re-committing 22,377 messages

**Status:** spot-checked: .devlog/ listed in _session-lib.sh:109, end-session.sh:1564, superend-session.sh:783; only .gitignore:60 blocks; 91 files under .devlog at 572799f1f (confirmed) · **impact** 2 · **level** L4 · effort S · action remove · confidence high

**Description:** The owner's global hook (`~/.claude/settings.json` Stop and PreCompact auto/manual -> `~/.claude/hooks/devlog-hook.sh`) writes every Claude Code session transcript as JSON into `<project>/.devlog/`: today it holds 138 files, 10.2 MB, 22,377 messages from machine 'book', including this session's own conversation written at 14:32Z. Nothing in the repo reads these files. `.devlog/` was tracked for two days in March (commits 803d3518c..5a8daafcc, 2026-03-15..17; 14 commits touch it) and the tree at 572799f1f contains 91 transcript files (4,979,938 B) with full user/assistant conversations, `project_dir`, `machine_id` and git remote — all of which are in the public mirror (https://git.sr.ht/~thisness-us/PhysProof-alpha answers 200) and therefore part of the 1.2 GB pack every clone fetches. A credential-shape scan of those 91 blobs is clean (0 keys/tokens/private keys; 26 `@git.sr.ht` mentions; 1 home path), so this is a privacy/record exposure, not a secret leak. Separately, the close-out tooling still treats `.devlog/` as repository content: `_session-lib.sh:109` adds it to the directories swept by `git add`, `end-session.sh:1564` whitelists `.devlog/*` in the keep-list, and `superend-session.sh:783` adds it explicitly; only `.gitignore:60` (added 2026-03-17) blocks the staging. Recommended: (1) L1 — drop `.devlog/` from the three staging lists and add it to scripts/audit-state-paths.py as 'external, never staged'; (2) L1 — point the hook's output outside the checkout (the hook is user-global, outside this repo) or at least confirm the project wants a second transcript copy next to ~/.claude/projects; (3) L4 — add the 91 historical transcript blobs (and their 4.98 MB) to the FOOTPRINT-11 history-rewrite decision; without a rewrite they remain publicly fetchable forever, with a rewrite every clone and the sr.ht mirror must be re-based. Not recommended: deleting JOURNAL or any record; the transcripts are not journals, but a rewrite still removes history and is owner-only.

**Impact:** Removes a standing path by which private session transcripts could re-enter the public repository (a single .gitignore edit or `git add -f` would commit 10 MB of conversations), and surfaces to the owner that 91 transcripts are already public so the L4 history decision in FOOTPRINT-11 is made with that fact. Minor size effect (5 MB in history, 10 MB in the checkout).

<details><summary>Evidence, risk, governance</summary>

**Evidence:** ~/.claude/settings.json hooks: PreCompact(auto), PreCompact(manual), Stop -> `bash $HOME/.claude/hooks/devlog-hook.sh`; devlog-hook.sh header ('pipes to devlog ingest'); `.devlog/2026-10-13-143214-89f58068.json` keys schema_version, session_id '89f58068-...jsonl', machine_id 'book', project_dir, git{remote,branch,commit}, conversation[]; python scan: 138 files, 10,240,300 B, 22,377 messages, 0 credential-shaped strings; `git check-ignore -v .devlog` -> .gitignore:60; `git log --format='%h %ad %s' --date=short -- .devlog | sed -n '1p;$p'` -> 5a8daafcc 2026-03-17 'housekeeping: untrack .devlog/ and .omc/', 803d3518c 2026-03-15; `git log --format=%h -- .devlog | wc -l` -> 14; `git ls-tree -r -l 572799f1f -- .devlog` -> 91 files, 4,979,938 B (largest 189,334 B); `git show 572799f1f:.devlog/2026-03-15-210258-4537e6d2.json | head` shows a full conversation; scan of concatenated blobs (hist-devlog.txt): sk-ant/AKIA/ghp_/xox/private-key/credential-assignment patterns 0, 64-hex 0, emails 26 (@git.sr.ht only), home paths 1; `curl -sS --max-redirs 0 -o /dev/null -w '%{http_code}' https://git.sr.ht/~thisness-us/PhysProof-alpha` -> 200; scripts/_session-lib.sh:109, scripts/end-session.sh:1564, scripts/superend-session.sh:783.

**Risk:** Any history rewrite is destructive and L4 (every clone, worktree and the mirror must be reset; receipts anchored to old SHAs break) — list it as an option only. Removing `.devlog/` from staging lists has no downside; redirecting the hook is a change to the owner's global Claude config, not the repo.

**Governance:** Steps (1) and (2) are L1 single-file tooling edits; step (3) is a user-only history rewrite (L4) and must be bundled with FOOTPRINT-11 rather than executed. No JOURNAL entry, heartbeat or continuity record is involved; the transcripts are hook output, not project records, but deleting them from history still erases history and needs the owner's explicit decision.

**Prior art:** FOOTPRINT-11 frames the L4 history-rewrite decision around deleted screenshots and node_modules (54% of history) without mentioning transcripts; FOOTPRINT-05/TOOLING-03 cover tracked files that contradict .gitignore but not this ignored-yet-auto-staged directory; PROCESS-02/06 cover telemetry, not transcripts.
</details>

## 9. Remove dead weight (enumerated, never by pattern)

### TOOLING-04 — 13 live scripts (2,134 LOC) have no code reference, and scripts/archive quarantines 27 unreferenced scripts with only 5 documented in STALE.md

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort S · action remove

**Verified:** Confirmed with one fix: 13 live scripts (~2.1k LOC) have no code caller and STALE.md documents 5 of 31 archived files, but audit-scripts.py already runs every superend; archive the 13 with STALE.md entries (L2).

**Corrections:** The 13 live scripts indeed have only ledger/comment/substring hits (.process-experiments.jsonl, .proposals.json, docs/RIGOR-DETECTORS.md; closure-check.py's Makefile hits are genuine-closure-check.py; budget-guard.py is mirrored, not imported). But `make audit-scripts` is NOT 'wired to no lifecycle stage': superend-session.sh:605 runs scripts/audit-scripts.py on every superend (writing .state/audits/current/script-inventory.md). The archive holds 31 files (not 30) with 5 STALE.md entries. None of the 13 is in audit-scripts.py's CLI_ALLOWLIST, so the repo's own classifier agrees they are unwired.

**Assessment:** Archive-with-STALE.md-entries at L2 is proportionate (s797 precedent); deleting the self-described one-shot harness (.envcheck-cache-test.sh) is fine. Keep detect-prose-restriction/detect-hoisted-constant together with their REPORTS entries decision (TOOLING-02). Impact lowered to 2: ~2.1k LOC of unwired tools with no runtime cost.

<details><summary>Investigator detail</summary>

**Description:** Dead candidates outside the archive (last commit): detect-prose-restriction.py 221 LOC (2026-08-09; writes REPORTS entry .prose-restriction-report.json), detect-hoisted-constant.py 208 (2026-08-11; .hoisted-constant-report.json), axiom-impact.py 190 (2026-04-22; .axiom-impact.json), closure-check.py 188 (2026-08-21), zero-consumer-scan.py 171 (2026-09-01), sample-selfcertifying.py 165 (2026-08-09, one-shot experiment pexp-803-01), replay-agent-transcript.py 126 (2026-08-07), .envcheck-cache-test.sh 56 (2026-08-11; header says 'Deleted after use — this is a test harness'; hardcodes /home/mischa), agent-status.py 13 (2026-10-08), budget-guard.py 281 (its logic was copied into governance-state.py:67-117 instead of imported), edge-provenance-diff.py 239 (CLI; writes producer-only .edge-provenance-diff.json 149 KB), fix-paper-mobile-math.js 83 (only referenced by archived fix-paper-mobile-math2.js), audit-selftest-coverage.py 193 (docs-only, docs/RIGOR-DETECTORS.md; writes .selftest-coverage.json). research-target.py (276) is an intentional CLI (audit-scripts.py CLI_ALLOWLIST) and is excluded. Recommended: run the existing `make audit-scripts` classifier each retro (it is wired to no lifecycle stage), archive the 13 with STALE.md entries in the s797 style, delete the explicitly one-shot harnesses with a journal citation, and either wire detect-prose-restriction/detect-hoisted-constant into the rigor suite or drop them together with their REPORTS entries. Complete STALE.md for the 25 undocumented archived files.

**Impact:** Removes ~2.1k LOC of unmaintained surface plus 4 orphan report files, and makes the archive's documentation honest; keeps `make audit-scripts` from rotting unused. Measured LOC; no runtime saving.

**Risk:** Zero-reference by static analysis can miss manual CLI use or Codex-side invocation; META mentions (26-36 per file) are inventory snapshots, not calls. Archive rather than delete for anything with a reporting function; one-shot harnesses are safe to delete.

**Governance:** Archiving/deleting scripts without a bug justification is 'delete substantial code' territory only in aggregate; individually these are <300-line unwired tools, so an L2 proposal citing this audit (as s797 did) is the fitting level; completing STALE.md is L1 documentation.

**Prior art:** scripts/audit-scripts.py + `make audit-scripts` (docs/audit-archive/STRUCTURAL-AUDIT-2026-04.md item 9; deletions explicitly deferred: 'Script deletions based on the 14 possibly-orphan list ... follow-up PR'); commit 14633527b (s797, 26 dead scripts archived); scripts/archive/STALE.md; docs/RIGOR-DETECTORS.md (lists audit-selftest-coverage.py).

**Evidence:** refgraph.out 'live non-code-referenced: 14 LOC: 2410' with per-file class; direct cross-check `grep -c <basename> Makefile` + `git grep -l` over scripts/hooks/tests/dashboard/docs -> 0 for all 13 (closure-check.py Makefile hits are genuine-closure-check.py); governance-state.py:67 '# mirror budget-guard.py', :71 'mirrors budget-guard.py', :110 'identical to budget-guard.py'; scripts/.envcheck-cache-test.sh:6 'Deleted after use'; git log -1 --format=%cs per file; scripts/archive: 31 files, 6,562 LOC, refgraph classes zero-ref 25 / docs-only 2 / code-referenced 4 (STALE.md, _cognitive_silence.py via dead hooks, generate-session-svg.py in comments, koan-drift.py via archive-stale.sh); grep -c '^## ' scripts/archive/STALE.md -> 5 of 30.

**Verifier checks:** git grep -l -F of all 13 basenames outside META/JOURNAL and their own file; word-bounded grep for closure-check.py; quoted governance-state.py:67-117 and emit.sh:401 mentions of budget-guard.py; `grep -c '^## ' scripts/archive/STALE.md` -> 5 vs `git ls-files scripts/archive | wc -l` -> 31; read scripts/.envcheck-cache-test.sh:1-8; read scripts/audit-scripts.py CLI_ALLOWLIST and superend-session.sh:600-608; Makefile:618 audit-scripts target.

**Prior art found by verifier:** scripts/audit-scripts.py + Makefile:618 + superend-session.sh:605 (already runs each superend); docs/audit-archive/STRUCTURAL-AUDIT-2026-04.md item 9 (deletions deferred); commit 14633527b (s797, 26 scripts archived); QA-6 also names scripts/.envcheck-cache-test.sh.
</details>

### QA-6 — Remove 12 committed probe/scratch artefacts from tests/ (plus scripts/.envcheck-cache-test.sh) and guard against re-entry

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action remove

**Verified:** 12 probe/scratch files (127 KB, some hitting production) plus scripts/.envcheck-cache-test.sh ('Deleted after use', /home/mischa path) are tracked and unreferenced; archive under META or delete per-file, then lint tests/ for re-entry.

**Corrections:** None. (The investigator's 0-reference claim is corroborated by the orphans-crossref and my own git grep for the sample.)

**Assessment:** Reasonable hygiene; prefer the archive-with-sha256-manifest variant under META so history and any hand-run probe stay recoverable, and list every file explicitly in the proposal (a pattern-based mass delete would be L4). The re-entry lint (refuse tests/.*, tests/_tmp_*, *.tmp.js) is the durable part and pairs with QA-7's orphan guard. Removing scripts/.envcheck-cache-test.sh leaves two harmless .gitignore lines. No honesty or history concern as long as nothing under JOURNAL/META is touched.

<details><summary>Investigator detail</summary>

**Description:** tests/ carries one-off probes that were swept in by blanket staging: four dotfile harnesses (.abc.mjs, .abv.mjs, .abz.mjs, .prod.mjs) committed inside the s852 mega-commit, tests/_tmp_probe2.js, five `*.tmp.js` files (blank-verify, gup-probe, papers-width-probe, widest-probe, dashboard-mobile-audit-papers), a 72 KB generated report (tests/mobile-audit-papers/report.json), and tests/test-paper.html (2026-03-25, used only by the orphaned paper-render-test.js). Several hard-code the production URL and launch headless Chrome against it. scripts/.envcheck-cache-test.sh describes itself as 'Deleted after use' and hard-codes `cd /home/mischa/projects/PhysProof`. Non-destructive alternative to deletion: move them under META/<audit>/probes with a sha256 manifest. Either way add a pre-commit/integrity lint refusing new tests/.* , tests/_tmp_* and *.tmp.js files.

**Impact:** Small bytes (127 KB) but real hygiene: removes production-hitting scripts from the test tree, stops `tests/` reading as a scratch directory to new seats and verifiers, and closes the ingress path (blanket staging) that created them.

**Risk:** Low: none are invoked anywhere; history retains them. Only risk is losing a probe someone still runs by hand — mitigated by the META move alternative.

**Governance:** Deleting a dozen self-described temporary files has a bug justification (scratch committed by mistake), so it does not reach L4 'delete substantial code without justification', but it is a cross-directory cleanup plus a new hook rule, hence L2 proposal; the owner may prefer the archive-with-manifest variant.

**Prior art:** prop-2026-08-05-003 (approved) documents end-session.sh blanket-staging the working tree — the mechanism that committed these; META/comprehensive-audit-2026-06-10.md:226 (untrack tests/mobile-audit* PNGs) was executed for PNGs but left report.json and the probes; scripts/audit-scripts.py inventories scripts/ but not tests/.

**Evidence:** `git log --diff-filter=A --format='%h %ad' -- <file>`: .abc/.abv/.abz/.prod.mjs e180fc560 2026-08-18; _tmp_probe2.js 507ce0f6d 2026-08-21; blank-verify.tmp.js, gup-probe.tmp.js, papers-width-probe.tmp.js, widest-probe.tmp.js, dashboard-mobile-audit-papers.tmp.js, mobile-audit-papers/report.json f9ecbaa36 2026-06-12; test-paper.html fc37b61ea 2026-03-25. Sizes: 127,415 bytes across 12 files (scratchpad/qa/tests-inventory.txt). Reference search: 0 hits outside JOURNAL/META for all 12 (test-refs.txt). Heads: `tests/gup-probe.tmp.js` opens https://physproof.thisness.us/gup; `tests/.abc.mjs` writes an apicache under argv[2]. Overlap: dashboard-mobile-audit-papers.tmp.js shares 337 of its 367 unique lines with dashboard-mobile-audit.js. scripts/.envcheck-cache-test.sh:6 'Deleted after use — this is a test harness, not a project script', :15 absolute path; 0 references.

**Verifier checks:** Verified the clone is not shallow, then `git log --diff-filter=A` for a sample: tests/.abc.mjs e180fc560 2026-08-18; tests/_tmp_probe2.js 507ce0f6d 2026-08-21; tests/gup-probe.tmp.js, tests/mobile-audit-papers/report.json, tests/dashboard-mobile-audit-papers.tmp.js f9ecbaa36 2026-06-12; tests/test-paper.html fc37b61ea 2026-03-25. `wc -c` over the 12 listed files = 127,415 bytes. tests/gup-probe.tmp.js:6 opens https://physproof.thisness.us/gup in headless Chrome; tests/.abc.mjs writes an apicache under argv[2] while loading the production site. scripts/.envcheck-cache-test.sh:6 'Deleted after use — this is a test harness, not a project script', :15 `cd /home/mischa/projects/PhysProof || exit 1`; referenced only by .gitignore (its own log/done outputs) and META fingerprint records.

**Prior art found by verifier:** prop-2026-08-05-003 (approved) documents end-session.sh blanket-staging as the ingress mechanism; META/comprehensive-audit-2026-06-10.md:226 untracked the mobile-audit PNGs but left report.json and the probes; .gitignore:144 already treats presence-flag files as disposable local state.
</details>

### TOOLING-10 — 49 of 120 test files are invoked by no runner; 10 are committed scratch probes (.tmp.js, .abc.mjs, _tmp_probe2.js)

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action remove

**Verified:** Confirmed: 49-50 of 120 test files are wired to no runner and 10 are committed scratch probes (.tmp.js/.ab*.mjs/_tmp_*); delete the probes with an ignore rule and index or wire the rest (L2), reconciling counts with QA-6/QA-7 first.

**Corrections:** Counts reproduce (50 vs 49 unreferenced by the same method). Clarification: every test file is mentioned at least once in META/JOURNAL, so 'unreferenced' means no runner wires it, not that its purpose is unknown. QA-7 counts 36 of 121 and QA-6 counts 12 scratch artefacts (including scripts/.envcheck-cache-test.sh) because they use a different reference corpus; the lists should be reconciled before deletion.

**Assessment:** Deleting the 10 evident scratch probes with a tests/*.tmp.*, tests/.*.mjs, tests/_tmp_* ignore is a proportionate L2 proposal; moving hand-run browser probes to tests/manual/ with an index and wiring the deterministic Python tests into `make test` adds real coverage. Confirm with the Codex integrator which probes are run manually during glossary/dashboard validation.

<details><summary>Investigator detail</summary>

**Description:** Tracked test code files: 120. `make test` and its sub-targets invoke 17 test files plus 9 script self-tests; verify-checkout.py (CI) invokes 4 others. 49 files / 3,935 LOC are referenced by no Makefile recipe, script, hook, .build.yml or other test. Ten are evidently scratch probes committed by accident (864 LOC): tests/.abc.mjs, .abv.mjs, .abz.mjs, .prod.mjs (2026-08-18), _tmp_probe2.js (2026-08-21), blank-verify.tmp.js, dashboard-mobile-audit-papers.tmp.js, gup-probe.tmp.js, papers-width-probe.tmp.js, widest-probe.tmp.js (2026-06-12). The other 39 are mostly browser probes from Oct 2026 (atlas-*.mjs, dashboard-surfaces*.js, heartbeats-summary.mjs, node-graph-performance.cjs, progress-browser.js, physics-metrics*.py, test_glossary_publication.py ...) that META records mention 9-44 times each, i.e. run by hand during audits. Recommend: delete the 10 scratch files; add a `tests/*.tmp.*`, `tests/.*.mjs`, `tests/_tmp_*` ignore; move manual browser probes to tests/manual/ with a README index, or wire the deterministic ones (test-heartbeat-labels.py, test-emission-header-currency.py, validation-axiom-evidence.py, test_glossary_publication.py) into `make test`.

**Impact:** Removes ~0.9k LOC of noise from tests/ and makes 'is this test run anywhere' answerable; wiring the deterministic probes adds real coverage for recently changed dashboard surfaces. Measured file counts; coverage gain not quantified.

**Risk:** Some unreferenced probes may be run manually by the Codex integrator during glossary/dashboard validation (META records show this); move rather than delete those, and confirm with the integrator.

**Governance:** Deleting scratch files is file deletion without a bug justification, so it is proposed (L2) with the names listed; adding tests to `make test` is L1/L2 (existing target). Not L4: these are not journals, records or Lean code.

**Prior art:** Makefile:27-28 (audit 2026-06-10 test umbrella wiring); tests/package.json ('smoke': dashboard-smoke.js); META/wilson-glossary-* validation records mentioning the manual probes; .gitignore:68-69 already ignores tests/*-screenshot.png and tests/node_modules/.

**Evidence:** git ls-files tests | grep -E '\.(py|sh|js|mjs|cjs)$' | wc -l -> 120; per-file basename grep over Makefile/scripts/.githooks/.claude/.codex/.build.yml/tests -> 49 UNREFERENCED with LOC and last-commit date (notes.md); LOC sums 3,935 / 864; META mention counts (heartbeats-summary.mjs 31, node-graph-performance.cjs 24, progress-browser.js 44, test_glossary_publication.py 9, physics-metrics.py 20; JOURNAL 0); grep -cE '^\t@(python3|bash|node) tests/' Makefile -> 55; verify-checkout.py:83-97.

**Verifier checks:** `git ls-files tests | grep -E '\.(py|sh|js|mjs|cjs)$' | wc -l` -> 120; basename grep of every test file over Makefile, scripts, .githooks, .claude, .codex, .build.yml, tests, dashboard/package.json, tests/package.json and docs -> 50 unreferenced (investigator 49); confirmed the 10 scratch probes are tracked with the stated last-commit dates (2026-06-12 x5, 2026-08-18 x4, 2026-08-21 x1) and LOC; `grep -cE '^\t@(python3|bash|node) tests/' Makefile` -> 55; checked that 0 of the 120 have zero mentions when META/JOURNAL are included; read verify-checkout.py:83-97; compared against QA-6/QA-7 in verify/qa.json.

**Prior art found by verifier:** QA-6 (remove 12 probe/scratch artefacts), QA-7 (36 of 121 harnesses unreferenced; orphan-test guard), QA-2 (make test not run by CI); Makefile:27-28 test umbrella; .gitignore:68-69 tests ignores; META/wilson-glossary-* validation records naming manual probes.
</details>

### QA-7 — 36 of 121 harnesses are referenced by nothing: triage wire-or-archive and add an orphan-test guard

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Spot-check 8/8: the 36 orphan harnesses have no executable or doc reference and Makefile:939-944 dashboard-freshness-selftest always exits 2 (drill file never committed); triage wire/manual/archive and extend the inventory to tests/.

**Corrections:** None material; the 36/121 figure is corroborated by the 8/8 sample and the absence of any glob-based runner (the usual refutation path).

**Assessment:** Agree: one triage pass (wire into make test / mark manual-only in a tests/README / archive), delete or complete the dead dashboard-freshness-selftest target, and extend scripts/audit-scripts.py or check-orphans to tests/ so the ratio cannot regrow silently. Wiring orphans will surface red ones (several hit production URLs or old DOM) — mark those manual-only rather than deleting. Per-file listing keeps this at L2; a pattern delete would be L4.

<details><summary>Investigator detail</summary>

**Description:** Beyond the probes in QA-6, 24 real-looking regression harnesses have no Makefile target, lifecycle script, hook, doc or sibling-test reference: validation-axiom-evidence.py ('controls for the coverage join and the newly promoted omnibus gate'), frozen-capstones-controls.py, test-emission-header-currency.py, test-heartbeat-labels.py, test_glossary_publication.py, heartbeat-loading.mjs, heartbeats-summary.mjs (s920 W2 header pill), unified-validation-render.mjs, validation-report-test.mjs, dashboard-surfaces{.mjs,-browser.js,-public.js}, svg-style-isolation.js, data-pipeline-smoke.sh, progress-browser.js, verify-lean-refs-live.mjs, beacon-verify.js, font-*.js (3), flipbook-smoke.js, horizon-smoke.js, paper-render-test.js, test-validated-modal.js, openai-math-{dashboard,workshop}.js. This is the same defect the 2026-06-10 audit found (12/15 orphaned) recurring at larger scale after the umbrella was created. Also: Makefile target dashboard-freshness-selftest (lines 939-943) references tests/dashboard-freshness-drill.py, which was never committed, so the target always exits 2. Recommendation: one triage pass (wire into `make test`, mark as manual-only in a tests/README, or archive), delete the dead target or commit the drill, and extend scripts/audit-scripts.py (or check-orphans.py) to tests/ so `make integrity` reports new orphans.

**Impact:** Recovers ~24 regression suites' worth of intent (several written for shipped s920 features) or retires them honestly; prevents the orphan ratio (now 30%) from silently growing again; removes a Makefile target that can only fail.

**Risk:** Low-medium: wiring an orphan may reveal it is red (likely for ones that hit production URLs or old DOM); mark those manual-only rather than deleting. The orphan guard must whitelist fixtures and corpus directories.

**Governance:** Wiring tests into Makefile targets and adding a new integrity check are tooling changes under the s837 blanket L2; archiving/deleting orphan suites should be listed per file in the proposal so the owner can veto individual deletions (deletion of many files by pattern would be L4).

**Prior art:** META/comprehensive-audit-2026-06-10.md #22 and line 237 ('12 of 15 test files in tests/ are referenced by nothing... Triage... wire / fix-then-wire / delete'); Makefile:508-511 comment; scripts/audit-scripts.py + .state/audits/current/script-inventory.md (scripts-only inventory).

**Evidence:** scratchpad/qa/test-refs.txt and orphans-crossref.txt: 37 harnesses with 0 refs outside JOURNAL/META/*.json; re-check against other tests/ files leaves 36 (only test-paper.html gains a reference, from an orphan). Byte total 192,101 of 1,509,354 tracked test bytes. Docstring heads captured in notes.md (e.g. tests/heartbeats-summary.mjs cites META/s920-header-freshness/DESIGN.md §2.5). `git ls-files tests/dashboard-freshness-drill.py` -> 0; Makefile:940-943 prints 'is not installed (design §4.2)' and exits 2; `git grep -n dashboard-freshness-selftest -- ':!Makefile'` -> only JOURNAL/META. .state/audits/current/script-inventory.json (2026-10-12) classifies 301 scripts (16 POSSIBLY_ORPHAN, 2 ORPHAN) but covers scripts/ only.

**Verifier checks:** Spot-checked 8 of the 36 orphans (heartbeats-summary.mjs, validation-axiom-evidence.py, frozen-capstones-controls.py, test_glossary_publication.py, progress-browser.js, data-pipeline-smoke.sh, unified-validation-render.mjs, dashboard-surfaces.mjs) with `git grep -l -F <basename>` excluding tests/, JOURNAL/, META/, *.json, reports/: 0 hits each, and 0 hits from other tests/ files. Searched Makefile, scripts/, .githooks, .claude, .build.yml for glob-based runners over tests/ (`tests/*`, `for ... in tests/`, `find tests`): none (only a case pattern at end-session.sh:1564). Makefile:939-944 dashboard-freshness-selftest exits 2 unless tests/dashboard-freshness-drill.py exists; `git ls-files` and `ls` both show it absent. .state/audits/current/script-inventory.json: 301 items, 0 under tests/. No tests/README exists. META/comprehensive-audit-2026-06-10.md:237 and #25 confirm the earlier 12/15 orphan finding.

**Prior art found by verifier:** META/comprehensive-audit-2026-06-10.md #22/#25 and line 237 ('12 of 15 test files ... Triage... wire / fix-then-wire / delete'); Makefile:508-511 comment; scripts/audit-scripts.py + .state/audits/current/script-inventory.json (scripts-only, 301 items); AUDIT-PROTOCOL.md's s850 orphan-check covers Lean modules, not tests.
</details>

### LEANCONTENT-02 — Delete ~170 zero-use helper declarations (88 private), file by file, build-verified

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort M · action remove

**Verified:** Zero-use helper list verified on 15/15 sampled names; exclude the sorry-db 'done' def TensorNetwork.totalBondDim, the two Validation Measurement records and the native_decide `*_verified` fixtures, then delete per file as L2 batches with legion builds.

**Corrections:** 'None of the candidates is a sorry-db node' is false for one: TensorNetwork.totalBondDim is a 'done' sorry-db record, and deleting it would turn a done entry into a 'vanished' one in the provenance recount. The two Validation `Measurement` records are published experimental data, not scaffolding — a Measurement with no theorem is a missing consistency theorem, so exclude them. Converting the `*_verified` native_decide theorems to `example`s removes them from the kernel-trust census (a published count) and must be disclosed. Deleting ~58 theorems/23 lemmas also shifts the dashboard's declaration counts (not the sorry taxonomy).

**Assessment:** Sound in method (hypothesis per entry, per-file batches, legion build as arbiter, never the 775 terminal results), with the exclusions above; keep public-def removals (IsPositivityImproving, leviCivita4, HO_Hilbert) in a named L2 proposal and never touch sorry-db nodes. L2 per batch is consistent with prop-2026-08-13-001 precedent; the per-declaration evidence keeps it out of L4 'mass-delete by pattern'.

<details><summary>Investigator detail</summary>

**Description:** A comment/string-stripped reference scan finds 1,006 declarations with no code reference anywhere in the library. 775 are public theorems/lemmas and are NOT candidates (terminal results are supposed to have no consumers). The removal hypothesis is the remaining helper set: 179 defs/abbrevs/structures/private lemmas mentioned nowhere except generated catalogues, of which 7 in Util/ are false positives (string-interpolation uses and the `_anv_*` macro fixtures) → ~172 real candidates, 88 of them `private` (a private declaration with zero uses in its own file is dead by construction). Clusters: SpectralTheorem.lean 16 (the remainder of the legacy measurable-grade chain that prop-2026-08-13-001 partially deleted: invBoundedTransformFun_preimage_* :615-652, resolventFun_mul_tfc_* :1189-1237, integral_bochnerStepFun_* :1574/1781, prodInd_* :1818-1834), PVMIntegration.lean 13 (dist_stepFun :640, norm_stepFun_le :645, stepFun_stable :652, exists_stepApprox_indicatorBdd_eq_one :4636, ...), FockSpace.lean 13 (bosonSectorInner_sum_left/right :3514/3526, creationComponent_tprod_* :3912/3962, creation_component_eq :7788 shadowed by the public one at :4751), GapCorrectnessStructureNative.lean 9 + GapCorrectnessComputation.lean 8 (uint8_* :555-562 and *_verified :985/1002 — these are native_decide test fixtures and should become `example`s rather than be deleted), HarmonicOscillator.lean 5, SOConnectivity/SpecialOrthogonalGroup 8. Unused public data defs include IsPositivityImproving (PerronFrobenius.lean:126, mentioned only in prose), leviCivita4 (Convention.lean:219), HO_Hilbert (HarmonicOscillator.lean:221).

**Impact:** Removes roughly 170 declarations (est. 1,500-2,500 lines) of scaffolding from the most-rebuilt files, reduces elaboration work and reader load, and shrinks the signature registry; the honest counts are unaffected because none of the candidates is a sorry-db node or a published result.

**Risk:** The s902 lesson: three of four ad-hoc scanners over-reported deletability in the flattering direction. Treat every entry as a hypothesis; delete per file and let `lake build` of that module be the arbiter (on legion-cachy). Never touch the 775 terminal theorems, published results (138 appear in Papers/dashboard/docs prose), or sorry-db nodes. Private names that recur across files (e.g. creation_component_eq) need the line number, not the name.

**Governance:** Deleting unused private lemmas inside one file is a level-1 'refactor within one file'; the batch across ~25 files and any public def removal (IsPositivityImproving, leviCivita4, HO_Hilbert) needs a level-2 proposal. AUTONOMY level 4 'delete substantial code without bug justification' does not apply when the justification is the per-declaration zero-use evidence, but the proposal should say so explicitly.

**Prior art:** prop-2026-09-01-003/004 (zero-consumer census; withdrawn/overtaken — method finding stands), scripts/zero-consumer-scan.py (nine-case self-test; does not strip strings), prop-2026-08-13-001/002 and prop-2026-08-12-007 (approved deletions of zero-consumer private chains in SpectralTheorem.lean and the diagonal calculus), META/zero-consumer-carrier-census-s902.md.

**Evidence:** refscan2_summary.txt: 17,440 declarations considered; 1,006 zero-code-ref; removal-candidate helpers 179 (88 private); private zero-use 97 (private_dead.txt lists every file:line). Independent hand-check of 15 random candidates with `git grep -n -w -F NAME -- PhysProof Papers dashboard/src scripts docs tests data ':!dashboard/src/data' ':!Papers/modules'` (dead_sample2_check.txt): 14/15 have zero code uses; the 1 false positive (AxiomCooccurrence.renderOffenders) is used inside `s!"...{renderOffenders x}"` interpolation that the stripper blanks. Lists: dead_helpers2.txt (172+7), dead_results2.txt (644 terminal results, kept).

**Verifier checks:** Sampled 15 candidates (the prior attempt's 10 plus IsPositivityImproving, leviCivita4, HO_Hilbert, dist_stepFun, norm_stepFun_le) with whole-word `git grep -n -w -F` over PhysProof/Papers/dashboard/src/scripts/docs/tests/data (excluding generated dirs): 15/15 have no code use beyond their declaration (only docstring/prose mentions). Candidate composition from dead_helpers2.txt: 179 = 84 def, 58 theorem, 23 lemma, 7 abbrev, 6 structure, 1 class; 86 private by source line. Intersected candidate names with .sorry-db: 1 hit, TensorNetwork.totalBondDim (TensorNetwork.lean:135) is a sorry-db 'done' record (definition filled s98). Five candidates are in Validation, including `def sat3_sat_count_n60_a30/a60 : Measurement` (SATHardnessTest.lean:372/408) — data records no theorem consumes. .axiom-closure-census.json lists `phases14_*_verified._native.native_decide.ax_1_1` keys, i.e. the GapCorrectness `*_verified` fixtures are kernel-trust carriers. Proposal statuses (prop-2026-08-13-001/002 approved, prop-2026-09-01-003/004 withdrawn) confirmed.

**Prior art found by verifier:** prop-2026-08-13-001/002 and prop-2026-08-12-007 (approved zero-consumer private-chain deletions); prop-2026-09-01-003/004 (withdrawn; 'zero consumers is expected for terminal results'); scripts/zero-consumer-scan.py; META/zero-consumer-carrier-census-s902.md.
</details>

### LEANCONTENT-03 — Deduplicate 7 copy-paste clusters (24 identical declarations), starting with the 8-lemma covering-family block and the Validation re-declaration of library defs

**Verdict:** confirmed · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action change

**Verified:** Spot-checked two of the seven clusters (covering-family block, Bakry-Emery constants re-declared in a Validation test): genuine copies; dedup via a small shared module is a sound L2, no statement changes.

**Corrections:** None for the two clusters checked; the block proofs are identical modulo comments/wrapping as claimed.

**Assessment:** Sound: a tiny shared module (or common ancestor) per cluster, an import plus un-privating for the foldl_min case; no statement changes; avoids making ConstructiveQFTTest heavy. L2 cross-module refactor; cluster (5) alone is L1.

<details><summary>Investigator detail</summary>

**Description:** The signature registry hashes show 40 groups of byte-identical statements across files; after removing namespaced per-machine boilerplate (CookLevin Cfg/State/Alphabet/machine abbrevs etc.) seven genuine copies remain: (1) coveringFamily, coveringLeftR, unit_Ico_disjoint, coveringFamily_eq, coveringLeftR_injective, coveringFamily_disjoint, coveringFamily_iUnion_eq, coveringFamily_partial_union — SpectralTheory/BoundedBorelIntegration.lean:136-260 vs UnboundedOperator/PVMIntegration.lean:286-419 (BBI's copy is annotated 'liberated from PVMIntegration.lean §covering (s778)', i.e. copied and the original kept); (2) bakryEmeryCurvature_SUN, killingFormCoefficient_SUN, bakryEmeryCurvature_SU2, bakryEmeryCurvature_SU3 — Algebra/LieGroup/SpecialOrthogonalGroup.lean:2237-2242 re-declared in Validation/ParticlePhysics/ConstructiveQFTTest.lean:372-376 (the test validates a copy, not the library definition); (3) SerializedTableau ↔ TimedTableau (bits, formula_satisfiable_iff, decode_bits); (4) InformationThermodynamics/ThermoTriangle ↔ Pregeometry/Triangle (canonicalTriangle, canonicalTetrahedron, canonicalTetrahedron_toTriangle); (5) ItFromBit/GapCorrectness ↔ ItFromBit/ItFromBit (3 private foldl_min lemmas; ItFromBit already imports GapCorrectness transitively, so un-privating one copy suffices); (6) GUT/GeorgiGlashow ↔ GUT/PatiSalam (circle_star_mul_self, scaled_unitary_ct_mul); (7) projExt in DiagonalFunctionalCalculus ↔ DiagonalPVMOnHilbertBasis. Fix shape: a small shared module (or placement in a common ancestor) for (1)-(4),(6),(7); an import for (5); for (2) either import SpecialOrthogonalGroup or keep the test light by moving the two defs to a tiny `Algebra/LieGroup/Constants.lean` both can import.

**Impact:** Removes ~24 declarations / est. 300 lines of duplicated proofs and, more importantly, the latent two-names-one-object hazard the s756 sweep flagged (a theorem about one copy says nothing about the other); the Validation case means the published benchmark checks a re-typed constant rather than the library's.

**Risk:** Introducing a shared module adds an import edge; for (2) importing SpecialOrthogonalGroup (2,267 lines, 43 dependents) into a Validation test would make that test heavy, so prefer a tiny constants module. No statement changes.

**Governance:** Cross-module refactor / new small module → level 2. Each cluster is independently landable; (5) alone is level 1 (one-file visibility change plus a deletion).

**Prior art:** prop-2026-07-29-004 (approved: bridge or unify the three two-names-one-object pairs from the s756 sweep; scripts/detect-two-name-objects.py exists but compares definitions, not identical lemma copies).

**Evidence:** sigreg_dups.txt / sig_dups_all.txt (40 groups, 102 decls; hash = identical signature text). `diff <(sed -n 130,270p BoundedBorelIntegration.lean) <(sed -n 280,420p PVMIntegration.lean)` = 56 changed lines out of 140, all comments/docstrings. Import-graph closures: neither BBI nor PVMIntegration imports the other (BorelPVM is in BBI's closure, not PVMIntegration's); ConstructiveQFTTest's closure is 8 modules and excludes SpecialOrthogonalGroup; ItFromBit's closure contains GapCorrectness.

**Verifier checks:** Covering block: 7 private names shared between SpectralTheory/BoundedBorelIntegration.lean:130-270 and UnboundedOperator/PVMIntegration.lean:280-420 (unit_Ico_disjoint, coveringLeftR, coveringFamily_eq, coveringLeftR_injective, coveringFamily_disjoint, coveringFamily_iUnion_eq, coveringFamily_partial_union; BBI also has coveringFamily_measurable); comment-stripped diff = 39 lines, all comments, line-wrapping or def-body placement. Bakry-Emery: SpecialOrthogonalGroup.lean:2203/2237-2248 vs ConstructiveQFTTest.lean:369-400 re-declare bakryEmeryCurvature_SUN (`N / 4` vs `(N : ℝ) / 4`), killingFormCoefficient_SUN and the SU2/SU3 theorems; the test's imports (YangMills2D, RenormalizationGroup, ClusterExpansion + 4 Mathlib) exclude SpecialOrthogonalGroup. prop-2026-07-29-004 approved. The other five clusters were not re-checked (impact 2).

**Prior art found by verifier:** prop-2026-07-29-004 (approved: two-names-one-object pairs); scripts/detect-two-name-objects.py compares definitions, not identical lemma copies (per investigator).
</details>

### LEANCONTENT-04 — Retire PhysProof/Mathlib/SchurHadamard.lean (211 lines) at the next Mathlib bump — its upstream PR merged five days after the current pin

**Verdict:** corrected · **impact** 1 (orig 2) · **level** L2 (orig L3) · effort S · action remove

**Verified:** SchurHadamard.lean (211 lines) is a verbatim backport of Mathlib PR #37297 (merged 2026-04-09, five days after the 2026-04-04 pin) with zero importers besides the root — retire it as an L2 module removal now or wire it into PermanentPosSemidef; no bump needed.

**Corrections:** The backport has zero consumers today: PermanentPosSemidef.lean does not import it (the finding's risk note is wrong), so retiring it does not depend on the Mathlib bump and the L3 gating is unnecessary — it is an L2 module removal (drop the dashboard node) or a decision to wire it into its intended consumer. No present-day name clash exists at the pin (the Hadamard theorems are absent there); the clash would only appear after a bump. PR author per GitHub is mrdouglasny, not TJHeeringa.

**Assessment:** Either remove now as an L2 (zero importers, 211 lines, one node) or decide to connect it to PermanentPosSemidef/FockSpace as the header intended; attaching it to the bump is unnecessary. The larger signal (6-month-old pin) belongs to LEANBUILD-08.

<details><summary>Investigator detail</summary>

**Description:** SchurHadamard.lean self-describes as a verbatim backport of Mathlib PR #37297 (Schur product theorem: IsHermitian.hadamard, PosSemidef.hadamard, PosDef.hadamard, dotProduct_hadamard_mulVec_eq_kronecker, star_dotProduct_hadamard_mulVec_eq_kronecker, subtype_mem_eq_attach) 'to be deleted when PhysProof upgrades past PR #37297'. The PR was merged by Bors on 2026-04-09; the pinned Mathlib commit 0c154d67 is dated 2026-04-04. So the shim is already upstream in every Mathlib newer than the pin, and the pin is six months old. MatrixMeasurableSpace.lean (56 lines) is likewise a self-declared 'upstream-candidate shim'. The other five PhysProof/Mathlib files (2,515 lines: IteratedTensor, SymMapDescent, PermanentPosSemidef, HilbertTensorProduct, ULiftInnerProduct) fill documented gaps and should be re-checked against Mathlib at bump time, not deleted now.

**Impact:** Removes 211 lines and one module from the build, and eliminates a future name clash (`Matrix.PosSemidef.hadamard` will exist in both namespaces after a bump). The bump itself (not in this dimension) is the enabling step; the pin being 6 months old is the larger signal.

**Risk:** Deletion is only valid after the Mathlib pin moves past 2026-04-09; the backported namespace/argument order may differ slightly from the merged version (PermanentPosSemidef.lean consumes it), so the bump PR must re-check PermanentPosSemidef.lean.

**Governance:** The deletion is level 2 (remove a module), but it is conditional on a toolchain/Mathlib pin change, which AUTONOMY.md lists as level 3 (propose and wait). Record it as a to-do attached to the next bump proposal.

**Prior art:** SchurHadamard.lean's own header (s-unknown) states the deletion plan; no proposal tracks the Mathlib bump; docs/MATHLIB-BLOCKERS-REPORT.md tracks gaps, not shims.

**Evidence:** PhysProof/Mathlib/SchurHadamard.lean:14-16, 29, 93 (backport notes); WebFetch of https://github.com/leanprover-community/mathlib4/pull/37297 → '[Merged by Bors]', merged 2026-04-09; lake-manifest.json mathlib rev 0c154d67103f74be3a0f2c509f72ccbf5be9f2a7; `git log -1` in .lake/packages/mathlib → 2026-04-04 'chore: bump toolchain to v4.30.0-rc1 (#37564)'. Name-collision scan: 6 PhysProof/Mathlib declarations already share names with Mathlib declarations (IsHermitian.hadamard, PosSemidef.hadamard, PosDef.hadamard in Mathlib/LinearAlgebra/Matrix/Hadamard.lean at the pin are the older, weaker forms).

**Verifier checks:** PhysProof/Mathlib/SchurHadamard.lean header lines 4/14-16/29/93: verbatim backport of Mathlib PR #37297, 'will be deleted when PhysProof upgrades past PR #37297'. WebFetch of the PR: '[Merged by Bors]', merged into master 2026-04-09, author mrdouglasny, adds Mathlib/Analysis/Matrix/SchurProduct.lean. In the package checkout, merge commit fa7db6bce0 (2026-04-09) is NOT an ancestor of pin 0c154d67 (2026-04-04 23:52 UTC); the pinned Mathlib contains no PosSemidef.hadamard/IsHermitian.hadamard/SchurProduct anywhere. Importers: `import PhysProof.Mathlib.SchurHadamard` appears only in PhysProof.lean:599; PermanentPosSemidef.lean imports Mathlib only and no PhysProof module references any Schur declaration; the dashboard node schur_hadamard appears only in generated Papers/modules/index.html and dashboard/src/data/glossary-coverage.json.

**Prior art found by verifier:** SchurHadamard.lean's own header states the deletion plan; no proposal tracks it; docs/MATHLIB-BLOCKERS-REPORT.md tracks gaps not shims (per investigator).
</details>

### LEANCONTENT-11 — Retire the FockSpaceContinuityHarness.lean compatibility stub

**Verdict:** corrected · **impact** 1 (orig 1) · **level** L2 (orig L2) · effort S · action remove

**Verified:** FockSpaceContinuityHarness.lean (143 lines, root-only, aliases since s329) is dead by import but its header records it as a deliberate stable citation target — retire only as an explicit L2 decision, dropping the dashboard node and lowering .imports-baseline.

**Corrections:** Removal contradicts a recorded design intent (stable citation URL), so it is an owner policy decision rather than cleanup; if removed, the dashboard node must be dropped and .imports-baseline nuclear_files lowered by one.

**Assessment:** Low value either way; present as an explicit L2 choice (keep as citation target vs retire) rather than a cleanup item.

<details><summary>Investigator detail</summary>

**Description:** Physics/QFT/FreeField/FockSpaceContinuityHarness.lean (143 lines, root-only, 0 dependents, last touched 2026-07-30) states in its header that its content moved into FockSpace.lean in session 329 (commit 2 of prop-2026-04-25-003) and that the file 'is retained for backward compatibility'. Nothing imports it except PhysProof.lean, so the compatibility it preserves is only its own module name. It is the one root-only module whose header flags supersession; the other 123 leaf modules (53,832 lines) are legitimate leaves (Validation/Targets/audits/paper anchors/leaf libraries such as HilleYosida.lean), so no broader orphan cleanup is warranted.

**Impact:** Removes one module and 143 lines from every full build; cosmetic otherwise.

**Risk:** If the dashboard node id (@dashboard header) is referenced by the dashboard data, the deploy pipeline must drop the node; check dashboard/src/data before removal.

**Governance:** Removing a module (even a stub) is level 2; the import-line removal in PhysProof.lean rides along.

**Prior art:** prop-2026-04-25-003 (FockSpace refactor; commit 2 landed s329), META/orphaned-modules-audit-2026-05-29.md (listed the harness as 'possibly intentional').

**Evidence:** orphan_classify.txt (124 root-only modules with kind/last-touched/mentions); header grep of the 14 stalest modules (notes §Q1) — only this file matches 'retained for backward compatibility'; .module-import-graph.json: 0 inbound edges besides root.

**Verifier checks:** Header of Physics/QFT/FreeField/FockSpaceContinuityHarness.lean: 'retained for backward compatibility; its contents are now thin aliases' and diffRationale 'This file is preserved as a stable URL/citation target'; 143 lines; last commit 07c669491 2026-07-30; graph: 0 dependents besides root; node id fockspace_continuity_harness appears in generated Papers/modules/index.html and dashboard/src/data/glossary-coverage.json; the file is also one of the 50 bare-`import Mathlib` files.

**Prior art found by verifier:** prop-2026-04-25-003 (FockSpace refactor; commit 2 landed s329); META/orphaned-modules-audit-2026-05-29.md listed it as 'possibly intentional' (per investigator).
</details>

### DASHBOARD-12 — Dead dashboard files: six committed temp probe tests, the orphan wrangler.papers.jsonc, and the dormant physproof-studio prototype under dashboard/.planning

**Verdict:** confirmed · **impact** 1 (orig 1) · **level** L2 (orig L2) · effort S · action remove

**Verified:** Confirmed: six committed .tmp probe tests (31 KB, unreferenced by code), the orphan wrangler.papers.jsonc and the 132-file physproof-studio prototype (untouched since 2026-05-29) are dead; delete the first two (L2) and leave the prototype's archival to the owner (L4).

**Corrections:** Exact except that physproof-studio has 34 META references plus one in docs/audit-archive (not 35 all META); it is already described as dormant in the 2026-07-28 audit archive.

**Assessment:** Deleting the six probe files and wrangler.papers.jsonc is low-risk L2 (nothing consumes them; both config references are warnings about it). Archiving dashboard/.planning/physproof-studio is correctly left to the owner (L4) with tag-and-move as the non-destructive path so the audit references still resolve. Overlaps DASHBOARD-10 on the jsonc.

<details><summary>Investigator detail</summary>

**Description:** tests/_tmp_probe2.js, blank-verify.tmp.js, gup-probe.tmp.js, dashboard-mobile-audit-papers.tmp.js, papers-width-probe.tmp.js and widest-probe.tmp.js (31,083 B, last touched 2026-06-12 and 2026-08-21) are one-off Puppeteer probes referenced only by META/JOURNAL records, never by the Makefile, deploy gates or other code; delete them (L2). wrangler.papers.jsonc at the repo root defines an undeployed asset worker and is a documented wrangler config-discovery footgun (L2). dashboard/.planning/physproof-studio is a second application (Rust/Leptos + Docker + two npm lockfiles, 132 tracked files / 1.48 MB) untouched since 2026-05-29 and flagged twice by the 2026-06-10 audit; archiving it (tag + move out of dashboard/, or delete) is substantial-code removal and therefore an owner decision (L4), with 'move to an archive tag/branch' as the non-destructive alternative.

**Impact:** Small direct saving (~1.5 MB tracked, 139 files) but removes a second unaudited app from the deployable tree, a config footgun, and six misleading test files from the test corpus.

**Risk:** Very low for the probes and the jsonc (no consumers). For physproof-studio, keep it reachable via a tag so the 2026-06-10 audit references still resolve.

**Governance:** Probe tests and the orphan config are small, bug-justified removals (L2). dashboard/.planning/physproof-studio is 'substantial code without a bug justification' -- L4 owner decision; offer archive-by-tag as the non-destructive path.

**Prior art:** META/comprehensive-audit-2026-06-10.md:233,304,355 and findings.json:695,1525 (physproof-studio); findings.json:803,1416 (wrangler.papers.jsonc); Makefile:510-514 comment 'audit 2026-06-10 found 12/15 tests/ files orphaned'.

**Evidence:** wc -c + git log -1 -- tests/*.tmp.js tests/_tmp_probe2.js: 1,757 / 1,864 / 1,318 / 20,337 / 3,529 / 2,278 B; last commits f9ecbaa36 2026-06-12 and 681eaad2d 2026-08-21. git grep -l '<name>' -- . ':!tests' | cut -d/ -f1 | uniq -c -> 30 META, 1 JOURNAL, 0 code. Makefile test umbrella (Makefile:512-578) and deploy-dashboard.sh:857 reference none of them. git ls-files dashboard/.planning | wc -l -> 132; bytes 1,482,755; git log -1 -- dashboard/.planning -> 2d86159fa 2026-05-29; references outside the dir: 35, all META audit records. META/comprehensive-audit-2026-06-10-findings.json:695 and :1525 (physproof-studio), :803/:1416 (wrangler.papers.jsonc).

**Verifier checks:** git ls-files + wc + git log -1: tests/_tmp_probe2.js 1,757 B (681eaad2d 2026-08-21); blank-verify.tmp.js 1,864; gup-probe.tmp.js 1,318; dashboard-mobile-audit-papers.tmp.js 20,337; papers-width-probe.tmp.js 3,529; widest-probe.tmp.js 2,278 (all f9ecbaa36 2026-06-12). git grep outside tests/: 30-31 META hits each plus 1 JOURNAL for _tmp_probe2; no Makefile/scripts/deploy reference; no glob in Makefile/scripts/tests runs tests/*.js wholesale (only end-session.sh path classification matches tests/*). wrangler.papers.jsonc tracked (hys-roof, compat 2025-09-27, assets Papers), one commit 2026-04-24, referenced only by hazard comments (deploy-dashboard.sh:178, tests/dashboard-mobile-audit.js:780). dashboard/.planning: 132 tracked files, 1,482,755 B, last commit 2d86159fa 2026-05-29; 'physproof-studio' referenced outside the dir in 34 META files and docs/audit-archive/AUDIT-2026-07-28.md:334-343 (calls it dormant). Makefile:510-511 comment ('audit 2026-06-10 found 12/15 tests/ files orphaned') confirmed.

**Prior art found by verifier:** META/comprehensive-audit-2026-06-10.md:233,304,355 and findings.json:695,1525 (physproof-studio), :803,1416 (wrangler.papers.jsonc); docs/audit-archive/AUDIT-2026-07-28.md:334-343 (physproof-studio dormant); Makefile:510-514 orphan-tests comment.
</details>

### DOCS-08 — Root/agent-config hygiene: report.html is tracked yet gitignored, SECURITY-AUDIT.md is an unreferenced 2026-06 audit, and .codex/hooks/ is seven dead byte-identical copies

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort S · action remove

**Verified:** report.html is tracked yet ignored by unanchored .gitignore:136 (META/report.html would be ignored too); SECURITY-AUDIT.md has 0 inbound refs; Codex reads .codex/hooks.json but never .codex/hooks/, so the 7 copies are dead (L2).

**Corrections:** Two refinements: (1) the .gitignore pattern `report.html` is unanchored, so 'move it under META/' would leave META/report.html ignored and silently untracked — anchor the pattern (`/report.html`) or rename the file; (2) Codex really does read `<repo>/.codex/hooks.json` (keep that file), but Codex has no `.codex/hooks/` discovery path and every command in hooks.json targets .claude/hooks/, so the seven copies are dead as claimed. Essays and GPT-6-Astra.Nature.md are live bundler inputs as stated.

**Assessment:** Reasonable hygiene at L2: untrack report.html (move with an anchored ignore pattern or rename; content kept), archive SECURITY-AUDIT.md under docs/audit-archive/ with a resolved/unresolved header, delete or symlink .codex/hooks/* and point tests/test-prune-worktrees-safety.py:19 at one path. Not L4: duplicates and a generated report, no code or history deleted. Do not touch .codex/hooks.json.

<details><summary>Investigator detail</summary>

**Description:** report.html (68,437 B) is a one-off 'Claude Code Insights' HTML (commits c64452190, 08e9561a3, sessions 4/3-5/7), listed in .gitignore:136 yet still tracked, referenced only by SECURITY-AUDIT.md:95 (H9, which recommends `git rm --cached`) — no dashboard or bundle script reads it. SECURITY-AUDIT.md (9,099 B, root, last commit 2026-06-12) has zero inbound references in a 1,026-file corpus and its H8 ('tests/node_modules tracked, 3,593 files') is resolved (0 tracked); it belongs in docs/audit-archive/ with a resolved/unresolved header. .codex/hooks/*.sh|js (7 files, ~20 KB) are byte-identical to .claude/hooks/ and unreferenced: .codex/hooks.json:9-83 points every command at `.claude/hooks/...`; only tests/test-prune-worktrees-safety.py:19 names the .codex copy. Proposal: `git rm --cached report.html` and move it under META/ (history preserved); move SECURITY-AUDIT.md to docs/audit-archive/; replace .codex/hooks/ with symlinks or delete it and point the test at the one path. The four root HTML essays and GPT-6-Astra.Nature.md are NOT clutter (served via scripts/bundle-*-essay.js and scripts/build-astra-nature.mjs); relocating them to an `essays/` directory is optional and would need those five scripts updated.

**Impact:** Removes a gitignore/tracking contradiction and ~90 KB of dead or orphaned root content; one hook source instead of two that can silently diverge (the papers-index skill shows that drift happens).

**Risk:** Deleting tracked files is the owner's call when they are not duplicates; report.html contains session-usage data the owner may want kept (move, do not delete). Confirm Codex does not read .codex/hooks/ directly on another host before removing the copies.

**Governance:** Moving/untracking generated or duplicate files is tooling hygiene under the s837 blanket L2; it does not meet L4 ('substantial code or whole modules', 'mass-delete by pattern'). Present report.html as move-to-META rather than delete.

**Prior art:** SECURITY-AUDIT.md H8/H9 (2026-06); .state/README.md and scripts/repo_state.py state classification (s920); tests/test-prune-worktrees-safety.py:19 (dual hook paths); docs/DISASTER-RECOVERY.md (already records the homelab decommission).

**Evidence:** `git ls-files report.html` → tracked; .gitignore:136 `report.html`; `head -c 600 report.html` → '<title>Claude Code Insights</title>'; `git grep -l report.html -- . ':!JOURNAL' ':!META' ':!*.json'` → .gitignore, SECURITY-AUDIT.md only; SECURITY-AUDIT.md:93-96 (H9); `git ls-files tests/node_modules | wc -l` → 0; orphan scan (analyze_docs.out): SECURITY-AUDIT.md has 0 references; `cmp` of each .claude/hooks vs .codex/hooks file → identical for all 7; `git grep -n -F '.codex/hooks'` → tests/test-gitleaks-config.py:71, tests/test-prune-worktrees-safety.py:19 only; essays: dashboard/src/assets/{cardreader,field,workspace,wheeler}-essay.js + scripts/bundle-*-essay.js; GPT-6-Astra.Nature.md → scripts/build-astra-nature.mjs, dashboard/src/html/astra-nature-text.js.

**Verifier checks:** git ls-files: report.html tracked (commits c64452190 2026-03-25, 2e1dbd93d 2026-04-12, 08e9561a3 2026-05-07; title 'Claude Code Insights'); .gitignore:136 `report.html`; `git check-ignore -v report.html META/report.html` → both match .gitignore:136 (pattern unanchored). git grep report.html outside JOURNAL/META/reports/*.json → only .gitignore and SECURITY-AUDIT.md:95 (H9); no dashboard/bundle/push script references it. SECURITY-AUDIT.md: last commit df4022966 2026-06-12; zero inbound references outside JOURNAL/META/Papers/reports; H8 resolved (`git ls-files tests/node_modules | wc -l` = 0); docs/audit-archive/ exists (10 files). cmp of all 7 .codex/hooks/* vs .claude/hooks/* → identical; .codex/hooks.json L9/20/31/42/53/65/77/83 all invoke .claude/hooks/ (or .hyperresearch); refs to .codex/hooks only tests/test-gitleaks-config.py:71 (hooks.json) and tests/test-prune-worktrees-safety.py:19; copies updated by hand in the same commits (d67cb91e1, a0871e972, 6449a3b99, 619435b08, 6369a3114). WebFetch learn.chatgpt.com/docs/hooks: Codex discovers `<repo>/.codex/hooks.json` ('Project-local hooks load only when the project .codex/ layer is trusted'), events incl. PreToolUse/PostToolUse/SessionStart/Stop; no documented `.codex/hooks/` discovery path. Essays: scripts/bundle-{cardreader,field,wheeler,workspace}-essay.js reference the four root HTML files; scripts/build-astra-nature.mjs exists.

**Prior art found by verifier:** SECURITY-AUDIT.md H8/H9 (2026-06, H9 recommends `git rm --cached` for report.html); tests/test-prune-worktrees-safety.py:19 dual-path parity; docs/audit-archive/ (existing home for retired audits); s920 .state/README.md state classification does not mention report.html or SECURITY-AUDIT.md.
</details>

### TOOLING-05 — Makefile public surface: 262 targets, 79 in help, 47 referenced by nothing, 29 violating its own .PHONY rule, 4 targets per detector

**Verdict:** corrected · **impact** 2 (orig 3) · **level** L2 (orig L2) · effort M · action change

**Verified:** Mostly confirmed: 262 targets, 29 recipe targets outside .PHONY and help naming 83 (32%), but the 47-target 'unreferenced' list has false positives (archive, diagrams, narratives); add the 29 to .PHONY now (L1) and prune from a re-verified list (L2).

**Corrections:** Help coverage is 83 of 262 targets named as `make <t>` (105 by loose word match), i.e. 32-40%, not 79/30%. The .PHONY shortfall of 29 and the counts 262/233/1,677 lines reproduce. The 47 'referenced by nothing' list carries a few false positives: `archive` has a usage block (Makefile:1208-1210), `diagrams` appears in the `make push` usage comment (1141), `narratives` appears in help prose (120); 9 of 12 spot-checked (push, sorry-list, sorry-ready, register-axiom-discharge, witness-depth, orphans, crash-log-rotate, atlas-force, papers-audit) are genuinely unreferenced; an independent parser gives 42. No current root-name collision exists for the 29 non-.PHONY targets (latent only).

**Assessment:** Adding the 29 to .PHONY is a correct L1 fix. Pruning or demoting unreferenced one-liners should use a re-verified list (drop archive/diagrams/narratives-type false positives) and keep aliases. The manifest-driven dispatcher is a reasonable L2 proposal but must preserve -gate exit codes used by INTEGRITY_CHECKS; discoverability for agents is the trade-off the owner should weigh. Impact lowered to 2: the .PHONY bug is latent and the surface cost is cognitive, not functional.

<details><summary>Investigator detail</summary>

**Description:** The Makefile grew from 107 targets (STRUCTURAL-AUDIT-2026-04, pruning 'out-of-scope') to 262. 47 targets are referenced by no help line, doc, script, hook, other target, or any `make <t>` mention in JOURNAL/META (e.g. analytics-audit, archive, atlas-force, atlas-render, crash-log-rotate, daemons-list/restart/stop, diagrams, narratives, orphans, push, register-axiom-discharge, sync-nature, sorry-list, sorry-ready, witness-depth and ~30 detector -full/-gate/-selftest variants) — all one-line recipes. 29 recipe-only targets are missing from .PHONY although Makefile:29-32 records the `research/` collision bug and the rule 'Every new recipe-only target must join a .PHONY line' (admission-tags, architecture-layers, audit-the-audits(-selftest), axiom-gate, brute, conclusion-defeq(-gate), contagion-gate/-selftest, csimp-gate/-selftest, docs-gate-selftest, docstring-kind-lint, imports-selftest, name-exists-lint(-full)/-selftest, node-inspect-test, omnibus(-check), pillar-links, plg-coverage, plg-gate, proof-metrics-gate-selftest, rigor-gate-advisory, rot, sorry-docs-selftest, worktree-reaper-selftest). Each detector spawns a family (21 -selftest, 15 -gate, 14 -full, 11 -lint, 6 -check). Suggested smaller surface: (a) L1 now: add the 29 to .PHONY, delete the 47 unreferenced one-liners or move them under a `make help-all` section; (b) L2: replace per-detector families with one dispatcher driven by scripts/dashboard-freshness/manifest.json (which already maps detector cmd -> outputs) — `make detector NAME=x MODE=summary|full|gate|selftest` — shrinking ~60 targets to 1 and letting INTEGRITY_CHECKS reference the manifest; (c) keep a 20-30 target public surface: session/end/superend/quick/loop-*, build/check/scan/status, integrity/test/lint, deploy/regenerate, governance.

**Impact:** Smaller cognitive surface for every new session (the help text is read by agents at session start), fewer latent 'up to date' no-ops, and one place to add a detector instead of four targets plus a .PHONY line. Measured counts; token saving per session is an estimate (help is ~100 lines).

**Risk:** Removing targets that agents invoke from memory breaks muscle memory; mitigate by keeping aliases for one release or printing a redirect. The dispatcher must preserve exit-code semantics of -gate targets used by INTEGRITY_CHECKS.

**Governance:** .PHONY additions and deleting unreferenced one-liners are L1 (single-file fix); a dispatcher/new Makefile target is L2 under the s837 tooling blanket; INTEGRITY_CHECKS membership changes touch gate semantics and should be listed in the proposal.

**Prior art:** docs/audit-archive/STRUCTURAL-AUDIT-2026-04.md ('Makefile target pruning. 107 targets is large ... out-of-scope'); Makefile:29-32 (audit 2026-06 .PHONY rule); Makefile:14-43 .PHONY block comments (s247/s248/s308/s310 layers); scripts/dashboard-freshness/manifest.json (detector cmd->outputs map, s920).

**Evidence:** refgraph.out: n_targets 262, n_phony 233, 'not in .PHONY (recipe targets) == 29', 'targets with no external/internal/help reference == 47' (each with 1 recipe line), help covers 79 (awk over the help recipe); JOURNAL/META `git grep -l 'make <t>'` -> 0 for all 47; grep_targets.txt (regex count) == parser set; suffix tally over grep_targets.txt: selftest 21, gate 15, full 14, lint 11, check 6; grep -c '@echo' Makefile -> 239; wc -l Makefile -> 1677; INTEGRITY_CHECKS word count 49; Makefile:29-32 comment.

**Verifier checks:** Re-ran a continuation-aware Makefile parser (mk2.py: 262 targets, 233 .PHONY names, 28 recipe targets outside .PHONY + `brute` whose recipe sits under `ifndef TARGET` = 29) and a simpler one (mk.py: 262/42 unreferenced); counted help block lines (128-130) and targets named in help as `make <t>` (83) vs any word (105); wc/grep Makefile (1,677 lines, 91,761 bytes, 239 @echo); quoted Makefile:29-32 .PHONY rule; checked docs/audit-archive/STRUCTURAL-AUDIT-2026-04.md:45 ('107 targets'); spot-checked 12 of the 47 'unreferenced' targets with git grep across the whole tree and in-Makefile mentions; checked the repo root for name collisions with the 29.

**Prior art found by verifier:** docs/audit-archive/STRUCTURAL-AUDIT-2026-04.md:45 (107 targets, pruning out-of-scope); Makefile:29-32 .PHONY rule (audit 2026-06); scripts/dashboard-freshness/manifest.json; prop-2026-07-24-001 / prop-2026-08-12-008 (detector wiring precedent).
</details>

### TOOLING-06 — Core helpers are re-implemented per script: repo root (10 spellings), session number (15 functions), .sorry-db loading (28 inline), journal numbering (21 inline regexes), locking (13 lock files, 32 implementations)

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L2 (orig L2) · effort L · action change

**Verified:** Confirmed: 229 repo-root constant definitions in 10 spellings, >=15 session-number resolvers, ~24 inline .sorry-db loaders (plus 3 private load_sorry_db copies) and 13 lock files with no shared helper; build scripts/_repo.py + _portable.sh incrementally (L2).

**Corrections:** Counts reproduce within noise (229 vs 231 root-constant definitions; 24-28 inline .sorry-db loads; 13 lock names exact). One addition: three live scripts carry their own private load_sorry_db()/load_db() rather than none, which strengthens the 'no shared loader' point. Note that macOS git grep -E does not honour `\s`, so quick grep-based recounts undercount; the AST figures are authoritative.

**Assessment:** A scripts/_repo.py (root(), session_number() with explicitly named semantics, load/save .sorry-db under .sorry-db.lock with _sorry_stats.recount_stats as the only stats writer) plus a sourced _portable.sh is the right shape and L2 under the s837 tooling blanket; migrate one family per PR with `make test`/honesty self-test as the net. The risk note about divergent session-number semantics is correct and should drive the helper's API.

<details><summary>Investigator detail</summary>

**Description:** Repo root: 231 top-level constant definitions spelled ROOT 95, PROJECT_DIR 73, PROJECT_ROOT 30, REPO 9, SCRIPT_DIR 7, REPO_ROOT 6, SCRIPTS 5, HERE 3, SCRIPTS_DIR 2, BASE 1; 156 .py files compute Path(__file__).resolve().parent.parent, 24 shell out to `git rev-parse --show-toplevel`; 4 render-figure1-*.py hardcode /home/mischa. Session number: 15 distinct functions (_persistence_score.current_session, _session_active.current_session_number, attempt-log._resolve_session, backfill-sorry-from-journals.extract_session_number, check-doc-freshness.live_session_number, check-glossary-coverage.current_session, compose-briefing._resolve_session_id, compute-universe-metrics._read_session_count, effort-session-audit.current_session_num, meta-review._current_session, next_priority.session_number, session-vitals.find_current_session, ...); 19 py + 6 sh read .session-number, 22 py glob JOURNAL, 21 py carry an inline `session-(\d+)` regex although journal_utils.journal_sort_key/_JOURNAL_NUM_RE exist and only 6 scripts import journal_utils. .sorry-db: 112 scripts mention it, 28 open/json.load it inline (12 as `json.load(open('.sorry-db'))`), while _sorry_stats.py's own docstring warns that inline recounts corrupted the honest headline (s647) — there is still no shared load/save pair with the .sorry-db.lock. Locks: 13 lock-file names (.lake-build.lock 14 refs, .dashboard-publish.lock 13, .session-loop.lock 12, .activity-log.lock 9, .daemon-registry.lock 8, .sorry-db.lock 5, ...), shell flock in 19 files, Python fcntl.flock in 13, only 2 shell users guard `command -v flock`. Copy-instead-of-import: governance-state.py:67-117 mirrors budget-guard.py. Proposal: scripts/_repo.py (root(), session_number(), load_sorry_db()/save_sorry_db() with lock, journal helpers re-exported from journal_utils, locked()) and a `scripts/_portable.sh` sourced by _session-lib.sh (repo_root, mtime, with_lock with flock fallback); migrate mechanically, one family per PR, starting with the lifecycle scripts.

**Impact:** One place to fix path, session-number, lock and portability bugs (the s902 macOS fixes had to be applied file-by-file; the s647 honest-count corruption came from an inline recount). Reduces ~1-2k lines of boilerplate and removes the class of 'which session am I' disagreements between briefing, journal and emission. Counts measured; LOC saving estimated.

**Risk:** Wide mechanical diff touching 150+ scripts; must be done incrementally with the existing self-tests (`make test`, honesty self-test) as the net. Session-number semantics differ subtly between callers (current vs latest journal vs .session-number) and must be named explicitly in the helper, not silently unified.

**Governance:** Refactor across modules = L2; s837 blanket covers tooling consolidation as long as no public count or honest-count taxonomy changes. The .sorry-db loader must keep _sorry_stats.recount_stats as the only stats writer.

**Prior art:** scripts/journal_utils.py and scripts/_session-lib.sh (existing partial consolidations); scripts/_sorry_stats.py (s647 audit, 'the ONE canonical recount'); scripts/_atomic_json.py; .state/MIGRATION-SURFACE.md (673 hardcoded .sorry-db references); docs/audit-archive/GEMINI-SCRIPTS-AUDIT.md §2 'Bash-Python IPC brittleness'.

**Evidence:** ast/regex tally over 312 .py files (notes.md 'repo-root constant names'); `git grep -lE 'Path\(__file__\)...parent\.parent' -- scripts/*.py | wc -l` -> 156; rev-parse -> 24; `git grep -nE '^\s*def [a-z_]*session[a-z_]*\(' -- scripts` (15 listed in notes.md); .session-number readers 19 py / 6 sh; inline `session-(\d+)` in 21 py files (examples backfill-sorry-from-journals.py:35, bridge-journals.py:21, briefing-self-audit.py:136-153, budget-capsule.py:87-89); sorry-db inline-load scan: 28 inline / 22 helper / 62 mention-only, 12 one-liners (calibrate-difficulty.py:297,324); scripts/_sorry_stats.py:1-30 docstring; `git grep -ohE '\.[a-z0-9-]+\.lock'` -> 13 names; flock -w counts per file; governance-state.py:67,71,110,117.

**Verifier checks:** AST scan of 266 scripts/*.py for module-level assignments to the ten root-constant names (191 definitions in 177 files: PROJECT_DIR 73, ROOT 60, PROJECT_ROOT 30, SCRIPT_DIR 7, REPO 7, REPO_ROOT 6, HERE 3, SCRIPTS_DIR 2, SCRIPTS 2, BASE 1) plus 38 shell definitions = 229; counted files using Path(__file__)...parent.parent (92), parents[1] (16), dirname(dirname()) (64), rev-parse --show-toplevel (5 py + 20 sh); listed `def *session*` functions and identified >=15 distinct session-number resolvers; counted inline session-(\d+) regex files (23) vs journal_utils importers (4); ran sdb.py (.sorry-db: 119 py mention, 24 inline json.load, 37 some helper); grep for shared loaders (private load_sorry_db()/load_db() copies in auto-emit-thinking.py:60, axiom-stratification.py:546, attempt-log.py:73; _sorry_stats.py exposes only recount_stats); tallied 13 distinct .lock names.

**Prior art found by verifier:** scripts/journal_utils.py, scripts/_session-lib.sh, scripts/_sorry_stats.py (s647 'ONE canonical recount'), scripts/_atomic_json.py; .state/MIGRATION-SURFACE.md (673 hardcoded .sorry-db refs); docs/audit-archive/GEMINI-SCRIPTS-AUDIT.md; TOOLING-08's _portable.sh overlaps.
</details>

### LEANCONTENT-08 — Give the Validation layer a single SI/CODATA constants module instead of re-declared literals

**Verdict:** corrected · **impact** 2 (orig 2) · **level** L2 (orig L2) · effort M · action add

**Verified:** CODATA literals are re-typed across Validation (h and c in 8 files each, k_B 3, hbar 2, G 2; no file imports PhysicalConstants) — a shared SI constants module is a sound L2 add, provided every test rebuilds green with identical values.

**Corrections:** Validation counts differ slightly from the finding: c in 8 Validation files (not 6), hbar 2 (not 3), k_B 3 (not 6), G 2 (not 3); h in 8 holds. Direction (duplicated literals, zero PhysicalConstants imports) holds.

**Assessment:** Reasonable L2 add (new module + cross-file edits) framed as s676 campaign infrastructure; each test must rebuild green with identical values (norm_num may need unfold) and the bound-widening checker must stay green. Keep the per-file Measurement/@experiment structure untouched.

<details><summary>Investigator detail</summary>

**Description:** Validation files are self-contained by design (dashboard header + Measurement defs + consistency theorems; median import closure 8 modules), which is cheap to build and should stay. The one structural leak is physical constants: CODATA h (6.62607015e-34) is written as a literal in 8 Validation files (11 library-wide), c = 299792458 in 6 (11), ħ in 3 (5), k_B 1.380649e-23 in 6, G 6.6743e-11 in 3, and 0 Validation files import Foundations/PhysicalConstants.lean (which is natural-units `Quantity` data, not SI numbers). A small `PhysProof/Validation/Constants.lean` (or Foundations/SIConstants.lean) holding the CODATA 2018 rational literals with their uncertainties, imported by those files, gives one place to update on a CODATA revision and makes the derivation campaign (s676) reuse the same numbers the tests check against. Keep the per-file Measurement/@experiment structure, the Omnibus generator, and the 1,772 `#check`s untouched.

**Impact:** Removes ~30 duplicated numeric literals across 11+ files and the drift risk between them; negligible build cost (one tiny module). Does not change any theorem statement if the literals are kept identical.

**Risk:** Rewriting a test's literal to a shared def changes the proof term shape (`norm_num` may need `unfold`), so each file must rebuild green; must not widen any bound (test-bound-widening checker exists).

**Governance:** New module under PhysProof/Validation and cross-module edits → level 2; no statement weakening; DIRECTIVES s676 keeps the validation program a standing campaign, so frame it as campaign infrastructure, not a deletion.

**Prior art:** DIRECTIVES.md s676 (validation-physics derivation campaign); META/derive-all-validation-physics-roadmap-2026-06-18.md; scripts/generate-validation-omnibus.py (s921); docs/VALIDATION-AS-PROOF.md; no proposal covers constants duplication.

**Evidence:** `git grep -l -E '6\.?62607015' -- 'PhysProof/**/*.lean'` → 11 files (8 under Validation); `git grep -l 299792458` → 11 (6 Validation); `1\.?054571817` → 5; `1\.?380649` → 6; `6\.?6743` → 3; `git grep -l 'import PhysProof.Foundations.PhysicalConstants' -- 'PhysProof/Validation/**'` → 0 (3 importers overall). PhysicalConstants.lean:152-196 defines hbar/c/G/kB as `Quantity.ofReal _ 1`. validation_imports.txt: median closure 8, Omnibus 190. comment_fraction.txt: Validation 35% code lines, 25% of bytes in @dashboard/@experiment/PLAIN/NARRATIVE blocks (by design; not proposed for change).

**Verifier checks:** git grep with pathspecs PhysProof/ and PhysProof/Validation/: h (6.62607015) 11 files / 8 Validation; c (299792458) 11 / 8; hbar (1.054571817) 5 / 2; k_B (1.380649) 6 / 3; G (6.6743) 3 / 2. Validation files importing PhysProof.Foundations.PhysicalConstants: 0 (3 importers overall). PhysicalConstants.lean is natural-units Quantity data (per investigator; imports Mathlib + Units).

**Prior art found by verifier:** DIRECTIVES s676 validation campaign, META/derive-all-validation-physics-roadmap-2026-06-18.md, scripts/generate-validation-omnibus.py (per investigator); no proposal covers constants duplication.
</details>

## 10. Local Mac satellite housekeeping

### FOOTPRINT-01 — Satellite .git carries a 100%-redundant 560 MB promisor-marked pack; one repack recovers 43%

**Verdict:** corrected · **impact** 4 (orig 4) · **level** L1 (orig L1) · effort S · action remove

**Verified:** The 560 MB promisor-marked pack is 100% duplicated in the main pack and already unreferenced by the MIDX; remove it with `git multi-pack-index expire` (or delete the stale .promisor marker, then gc) — a plain gc re-creates it.

**Corrections:** Pack facts hold (pack-bd2d 559,700,183 B = 534 MiB / 560 MB, 78,908 objects all present in pack-6557, 0-byte .promisor, no partial-clone config). But the recommended `git gc` / `git repack -a -d` would NOT remove the duplicate: with -a, repack.c:507 calls repack_promisor_objects() unconditionally, rewriting every object in a .promisor-marked pack into a fresh promisor pack with a new empty marker, and --exclude-promisor-objects is only passed when a promisor remote exists (repack.c:495), so the main pack keeps its copy too. All three packs and the MIDX share mtime Oct 12 21:22, consistent with such a repack having already run and preserved the duplication. The MIDX maps 122,725 objects to pack-6557, 214 to the cruft pack and 0 to pack-bd2d, so `git multi-pack-index expire` (skips only .keep/cruft packs; unlink_pack_path removes .idx/.pack/.rev/.promisor) deletes it with no 770 MB rewrite; alternatively delete the stale .promisor marker first and then gc.

**Assessment:** Right target, wrong order of operations. Primary step must be `git multi-pack-index expire` or removing the .promisor marker before any gc; a bare gc is a no-op for the duplication. L1 local maintenance is right; run only when no other process writes objects. Check legion-cachy for the same marker (open question stands).

<details><summary>Investigator detail</summary>

**Description:** On this Mac clone, .git/objects/pack/pack-bd2d3ebc...pack (559,700,183 bytes, 78,908 objects) has a 0-byte .promisor marker although the repository is not a partial clone (no extensions.partialClone / remote.*.promisor / partialclonefilter in .git/config). Every one of its 78,908 objects is also in the 769 MB main pack pack-6557efbe..., which itself contains only 10 objects unreachable from --all. Running `git gc` (or `git repack -a -d`) once, when no other process is committing, should drop the duplicate pack and take .git from 1.3 GB to about 0.78 GB with zero change to history, refs, tracked files, remotes or mirrors; if git preserves the pack because of the stale .promisor marker, delete that marker file first (it is inert without partial-clone config). Check legion-cachy and any clone made with the same depth-stepped/refetch recipe for the same artifact (`ls .git/objects/pack/*.promisor`). Corollary for every other dimension: the canonical repository is about 770 MiB of objects, not 1.3 GB.

**Impact:** Frees ~540 MB on the 18 GB satellite immediately and removes one pack from every object lookup; corrects the '1.3 GB repo' premise other optimisation work is based on (true object store ≈770 MiB).

**Risk:** Do not run while another process writes objects (a Lean build does not touch .git, but the concurrent session may commit). Prefer `git gc` over `repack -a -d` so the 214 cruft-pack objects keep their 2-week grace period. No effect on remotes.

**Governance:** Local repository maintenance on a satellite clone: no tracked file, commit, statement or count changes. Someone with write access to .git must run it; this audit was read-only.

**Prior art:** Auto-memory 'refresh recipes (depth-stepped fetch...)' explains how the extra pack arose. No proposal, directive or doc covers clone maintenance. Consistent with the other session's mac-satellite-readiness/fsck.out (67 dangling objects, no errors).

**Evidence:** GIT_OPTIONAL_LOCKS=0 git count-objects -v → in-pack 201847, size-pack 1307741 KiB, packs 3, loose 50. ls -la .git/objects/pack → 769,068,657 (pack-6557..., 122,725 objects per show-index), 559,700,183 (pack-bd2d3ebc..., 78,908 objects, 0-byte .promisor), 4,703,418 (pack-9beb..., 214 objects, .mtimes cruft). `cat pack-*.objs | sort -u | wc -l` = 122,939; `comm -12` promisor∩main = 78,908; cruft∩main = 0; main-pack objects not in `git rev-list --objects --all` = 10. `git config --list --local` shows no partialclone/promisor keys (git-config-local.txt). Reachable blobs total 755,506,773 B on disk (objects.by-type.txt). Other session's fsck.out lists only 67 dangling objects. Scratch: pack-pack-*.objs, objects.txt, notes.md §1.

**Verifier checks:** ls -la .git/objects/pack; .git/config read; re-derived per-pack object ids with git show-index and comm (78,908 ∩ 78,908, 0 promisor-only, union 122,939); count-objects -v; parsed the multi-pack-index OOFF chunk (midx.py); read git v2.56.0 repack.c, repack-promisor.c, midx-write.c expire_midx_packs and packfile.c unlink_pack_path.

**Prior art found by verifier:** None in .proposals.json/DIRECTIVES/docs; auto-memory refresh recipe is the only related note. Cause of the marker (fetch --refetch/--filter set from_promisor in fetch.c:1616-1622) not determinable offline.
</details>

### FOOTPRINT-08 — Merged Codex worktrees hold ~18 GB of duplicated .lake; three local branches are patch-equivalent to main

**Verdict:** corrected · **impact** 3 (orig 3) · **level** L1 (orig L1) · effort S · action remove

**Verified:** Two merged Codex worktrees (~19.5 GB, both branches 0 ahead) and three patch-equivalent branches can go (L1) once their untracked build logs are reviewed, but keep the `sourcehut` remote — Makefile, seats.py, push-dashboard.sh and sync-sourcehut.sh use it.

**Corrections:** Five Codex worktrees total 30.8 GB (28.7 GiB; session-replay 9.98 GB/.lake 9.31, build-vitals-evidence 9.48/9.18, borel-sharp-bound 9.33/9.10, borel-symbol-linearity 1.81/1.58, assumption-visibility 0.23), 29.2 GB of it .lake; main .lake is now 10.1 GB. Both Codex branches are 0 ahead (743/749 behind) and ancestors of main; the three local branches are fully patch-equivalent (`git cherry` all '-'). Two corrections: (1) the merged worktrees are not clean — session-replay holds 3 untracked META/session-912-continuation/strong-convergence-build.log{,.exit,.target} files plus the PLAN.md case-collision modification, build-vitals-evidence the PLAN.md modification — so `git worktree remove` needs review of those files (or --force) first; removal frees ~19.5 GB. (2) The `sourcehut` remote is not a harmless duplicate: Makefile:331 (`git push sourcehut main`), scripts/seats.py:218-282 (origin/main vs sourcehut/main, the standing `seats.py --live` check), scripts/push-dashboard.sh:156 and scripts/sync-sourcehut.sh depend on it, so removing it breaks `make sync-srht` and the seat check.

**Assessment:** Remove the two merged worktrees (after the Codex seat confirms and the untracked logs are preserved or declared scratch) and delete the three patch-equivalent branches — L1 local hygiene. Do not remove the `sourcehut` remote (or first migrate its four consumers, an L2 tooling change). Stash disposition stays owner-only.

<details><summary>Investigator detail</summary>

**Description:** Five Codex worktrees under ~/.codex/worktrees total 29.3 GB, about 28 GB of it per-worktree .lake (Mathlib artifacts duplicated four times beside the main checkout's 8.7 GB). Two sit on branches with zero commits ahead of main — session-replay (codex/session-replay-strong-convergence, upstream gone; 9.5 GB) and build-vitals-evidence (codex/spectral-gap-explainer; 9.0 GB) — so removing those two worktrees frees about 18.5 GB on the 18 GB-RAM Mac whose full Lean builds are disk/memory constrained. In the main repo, preserve-offdiag-299cd7a2, worktree-wf_794232dc-9d3-1 and worktree-wf_794232dc-9d3-2 are fully patch-equivalent to main (`git cherry` shows only '-'), and remote `sourcehut` duplicates `origin` (same URL), doubling remote-tracking refs and fetch traffic. stash@{0} (72 files) and stash@{1} (6 files) are owner decisions.

**Impact:** About 18.5 GB disk now, up to ~28 GB if Codex shares one .lake per machine (e.g., one build worktree at a time; a shared Lake packagesDir is untested); tidier refs and faster fetch --all.

**Risk:** Codex may still be using those worktrees — remove only after the Codex seat confirms (its own .claude/hooks/prune-worktrees.sh exists). `git branch -d` of patch-equivalent branches is safe (reflog retains 90 days). Stash disposition is owner-only.

**Governance:** Local worktree/branch hygiene on a satellite; coordinate with the Codex seat per docs/COORDINATION.md before touching its worktrees; stash decisions belong to the owner.

**Prior art:** Auto-memory ('3 patch-equivalent local branches', 'stash@{0} still unabsorbed'); .claude/hooks/prune-worktrees.sh; docs/COORDINATION.md (workers in worktrees).

**Evidence:** disk-footprint.txt (`du -sh`: session-replay 9.5G/.lake 8.9G; build-vitals-evidence 9.0G/8.8G; borel-sharp-bound 8.9G/8.7G; borel-symbol-linearity 1.7G/1.5G; assumption-visibility 223M; main .lake 8.7G). worktrees.txt; cherry.txt (`git rev-list --left-right --count main...X` = 963/1, 964/2, 964/3 with all cherry '-'; codex branches 743/0 and 749/0 ahead). git-config-local.txt (origin and sourcehut both git@git.sr.ht:~thisness-us/PhysProof-alpha). stash.txt.

**Verifier checks:** git worktree list; du -sk per Codex worktree and .lake (background); git rev-list --left-right --count and git cherry for all five branches; merge-base --is-ancestor; GIT_OPTIONAL_LOCKS=0 git status --porcelain in the two merged worktrees; git remote -v; git stash list; git grep for consumers of the `sourcehut` remote name.

**Prior art found by verifier:** Auto-memory ('3 patch-equivalent local branches', 'stash@{0} still unabsorbed', `make sync-srht` + `seats.py --live` standing check); .claude/hooks/prune-worktrees.sh; docs/COORDINATION.md.
</details>

## 11. Research-structure decisions

### LEANCONTENT-05 — Decide the fate of the all-sets spectral-measure stack (17 files, 16,144 lines) that parallels the Borel-grade stack

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L3 (orig L3) · effort XL · action change

**Verified:** Confirmed 17 files/16,144 lines bind only to the all-sets PVM grade the project declared CH-unsatisfiable; coexistence is already policy (additive mandate, allsets-lint), so the owner decision needed is freeze-vs-migrate for consumers (L3), noting one untriaged NEW detector hit.

**Corrections:** The coexistence is a recorded decision, not an undecided duplication: the META program's additive-only mandate and the wired allsets-lint detector already implement option (c). What is genuinely open is whether new physics consumers (BandGap, CorrelationDecay, QuantumInfoBridge) may keep building on the condemned grade and whether the 16k consumer lines migrate; prop-2026-08-02-004's approved deletion of the all-sets flagship axioms appears not fully executed (prop-2026-09-20-001 still finds spectralPVM_exists_axiom with carriers); the detector currently reports one untriaged NEW hit — the Borel-grade JointSpectralMeasureB still wraps the all-sets SpectralMeasure.

**Assessment:** Framing should be 'freeze-vs-migrate for consumers' rather than 'decide the fate'. Migration changes theorem statements over Clay-road modules and strengthens honesty (all-sets hypotheses can be vacuous at continuous spectrum), so L3 propose-and-wait is right; a header/doc freeze note is L1 once decided. Triage the NEW JointSpectralMeasureB finding and close out prop-2026-08-02-004 first.

<details><summary>Investigator detail</summary>

**Description:** Two scaffolds for the same concept coexist: the all-sets `ProjectionValuedMeasure` / `SpectralMeasure` / `JointSpectralMeasure` / `ProjectionValuedMeasure4` (SpectralMeasure.lean:200, ClampedIntegral.lean:780/841, PVMIntegration.lean:5082) and the Borel-grade `BorelPVM` / `SpectralMeasureB` / `BorelPVM4` / `JointSpectralMeasureB` (BorelPVM.lean:120, BorelSpectralMeasure.lean:127/214/295). The project's own s797 repair states that the all-sets grade 'cannot exist under CH' at continuous-spectrum operators and moved the Clay flagship to the Borel grade, yet 17 files (16,144 lines) still reference only the all-sets structures — including consumers outside the spectral core (SpectralGap/CorrelationDecay.lean 1,560 lines, CondensedMatter/BandGap.lean 1,231, Bridge/QuantumInfoBridge.lean 289) — and the open prop-2026-09-20-001 shows the all-sets `spectralPVM_exists_axiom` (PVMBridge.lean:565) still has 4 kernel consumers. Options for the owner: (a) declare the all-sets API frozen for new work and route new consumers to BorelPVM; (b) a migration road moving the 17 files' consumers to the Borel grade and retiring all-sets-only helpers; (c) keep both deliberately (the META program calls the Borel structure 'ADDITIVE') and say so in module headers. This is the single largest duplication-of-concept in the library and the largest lever on PVMIntegration's 5,244 lines.

**Impact:** A decision either stops the parallel stack from growing (zero cost) or unlocks retiring a large share of the 16k all-sets-only lines and of the PVMIntegration/SpectralTheorem dead clusters in LEANCONTENT-02; either way it removes ambiguity about which grade new physics modules (BandGap, CorrelationDecay) should build on.

**Risk:** Migration changes Lean statements of consumers (grade of the PVM in hypotheses) and touches Clay-road modules; must preserve honest scope (no weakening) and the s906-completed refuted-axiom discipline. Keeping both is safe but perpetuates two 'spectral theorem' vocabularies.

**Governance:** Restructuring the PhysProof/Analysis tree and changing statements of many theorems is level 3 (propose and wait). The frozen-API option is a documentation change (level 1) once decided.

**Prior art:** prop-2026-09-20-001 (open): all-sets spectralPVM_exists_axiom; META/spectral-general-case-program-2026-07-23.md; BorelSpectralMeasure.lean s797 repair; 2026-08-06 audit P0; docs/YANG-MILLS-CONSTRUCTION.md:110-114, 692.

**Evidence:** allsets_only.txt (`comm -23 <(git grep -l -w ProjectionValuedMeasure) <(git grep -l -w BorelPVM)` → 17 files, `xargs wc -l` = 16,144); both-grades files 14; Borel-only 8. BorelSpectralMeasure.lean header lines 9-13 ('The all-sets SpectralMeasure demanded a PVM that, at continuous-spectrum operators, cannot exist under CH (s733, Banach-Kuratowski 1929)'). META/spectral-general-case-program-2026-07-23.md:46 ('ADDITIVE parallel structure. The old all-sets structure and ...'), :110/:539-541. prop-2026-09-20-001 (open, s907). spectral_structures.txt lists the 11 competing structure declarations.

**Verifier checks:** `comm` of files referencing ProjectionValuedMeasure vs BorelPVM: 17 all-sets-only files = 16,144 lines, 14 both, 8 Borel-only — matches. BorelSpectralMeasure.lean header: 'The all-sets SpectralMeasure demanded a PVM that, at continuous-spectrum operators, cannot exist under CH (s733, Banach-Kuratowski 1929)'. META/spectral-general-case-program-2026-07-23.md:45-49: BorelPVM 'as an ADDITIVE parallel structure. The old all-sets structure and its diagonal instances stay untouched (additive-only mandate)'. docs/YANG-MILLS-CONSTRUCTION.md:110-116 shows both grades deliberately coexisting. prop-2026-09-20-001 open (expires 2026-10-20). Also found: prop-2026-07-24-001 approved and wired (`make allsets-lint` advisory detector), prop-2026-08-02-004 approved (delete the all-sets flagship axiom pair incl. spectralPVM_exists_axiom), and .allsets-quantification-report.json (2026-10-11) summary known 4 / triaged 10 / NEW 1: JointSpectralMeasureB (BorelSpectralMeasure.lean) 'wraps flagged structure SpectralMeasure'.

**Prior art found by verifier:** prop-2026-09-20-001 (open); prop-2026-08-02-004 (approved, apparently unexecuted); prop-2026-07-24-001 (approved, wired allsets-lint); META/spectral-general-case-program-2026-07-23.md additive mandate; BorelSpectralMeasure.lean s797 header; docs/YANG-MILLS-CONSTRUCTION.md:110-116; .allsets-quantification-report.json (1 NEW).
</details>

### QA-11 — Decide where commit-bound receipts actually run: SourceHut paid, GitHub Actions mirror, or a self-hosted runner on legion

**Verdict:** confirmed · **impact** 3 (orig 3) · **level** L3 (orig L3) · effort M · action add

**Verified:** builds.sr.ht needs a paid tier ($4-12/mo; VM limits undocumented, artifacts 90 days, no shallow clone); GitHub Actions is free for public repos (4 CPU/16 GB/14 GB SSD, 6 h, 10 GB cache); put the three venue options to the owner (L3, spend L4).

**Corrections:** .lake/build measures 2.4 GB after today's full build (finding said 1.6 GB), so the GitHub 14 GB SSD fit is toolchain 2.5 + Mathlib oleans 5.9 + build 2.4 + shallow clone ~1 GB ≈ 12 GB — plausible but tight, and depends on a shallow clone and on excluding the kernel replay or running it with one worker. All pricing, retention, runner and limit facts reproduce from live pages today.

**Assessment:** Correctly framed as a costed decision request, not an action; L3 for CI/publication, L4 for paying SourceHut. Option (A) remains blind on VM limits; (B) adds a public GitHub mirror (publication surface, mirror-verification pitfalls in prop-2026-08-12-004/005); (C) a self-hosted runner on legion is the only one that can run the full replay. Whatever venue is chosen, QA-3 must land first or the first job is red, and the receipt must be archived outside the provider's retention window as REPRODUCIBILITY.md already requires.

<details><summary>Investigator detail</summary>

**Description:** Zero hosted CI runs exist: SourceHut lists builds.sr.ht among the services requiring payment (tiers $4/$8/$12 per month, identical features), its VM RAM/CPU/time limits are undocumented, artifacts last 90 days (1 GiB per file) and the manifest format has no shallow-clone option (so each job clones the 1.3 GB .git). GitHub Actions is free and unlimited for public repositories: standard Linux runner 4 vCPU / 16 GB RAM / 14 GB SSD, 6 h per job, 10 GB cache per repo. Fit against measured sizes: toolchain 2.5 GB + Mathlib oleans 5.9 GB (via `lake exe cache get`) + PhysProof .lake/build 1.6 GB + a shallow clone fits the 14 GB documented floor; a cold build took ~25 min on legion (s423) and ~44 min on this Mac (s913), well inside 6 h; the Lean build fits 16 GB (the Mac build runs ~9 GB with 4 threads) but the kernel replay needs ENVCHECK_WORKERS=1 (2 workers = 15 GiB high-water) or must be excluded from the hosted job. A self-hosted runner on legion-cachy (62 GB) can run the full verify-checkout.py including replay and could be driven by either host. Options to put to the owner: (A) pay SourceHut and fix the manifest (QA-3) — simplest, limits unknown; (B) mirror to GitHub (public) and add a workflow running scripts/verify-checkout.py with actions/cache for .lake/build — free, documented limits, but a new publication surface; (C) self-hosted runner on legion registered to either host — full replay, no cost, depends on legion uptime. In all cases the receipt artefact (receipt.json + sha256) should be archived outside the provider's retention window, as docs/REPRODUCIBILITY.md already requires.

**Impact:** Converts the s920-approved 'clean-checkout CI with commit-bound receipts' from a manifest that has never executed into a running gate; every published proof/dashboard claim would gain an independent, exact-commit receipt instead of relying on the integrator's local runs.

**Risk:** Medium: (A) unknown VM limits may make the ~25-45 min Lean build time out; (B) creates a public GitHub mirror (publication surface, sync discipline — see prop-2026-08-12-004/005 on mirror verification pitfalls); (C) ties verification to a single home machine. None affects Lean statements.

**Governance:** Creating CI/cron jobs and publishing beyond the dashboard are L3 ('propose and wait'); choosing the SourceHut paid tier is spending money (L4, user-only). This finding is a decision request with costed options, not an action.

**Prior art:** DIRECTIVES.md:25-27 (s920 approval of clean-checkout CI with commit-bound receipts); docs/REPRODUCIBILITY.md 'Hosting status at introduction' (2026-10-06 paid-account rejection); JOURNAL/continuity/{095f64cc,513fd225,7608b91f}.json and JOURNAL/session-920.md:742 (repeated 'SourceHut hosted CI requires a paid account and did not run'); prop-2026-08-12-004 and -005 (expired) on mirror verification; memory note 'physproof-sync-architecture' (sr.ht as mirror hub).

**Evidence:** sourcehut.org/pricing (fetched 2026-10-12): '$4 / $8 / $12 per month... builds.sr.ht' in the exceptions table. man.sr.ht/builds.sr.ht/manifest.md: 'Artifacts are only uploaded for successful jobs and are pruned after 90 days', 1 GiB per file, no clone-depth option, no documented timeout/RAM. docs.github.com runners reference: public Linux 4 vCPU / 16 GB / 14 GB SSD, 'free and unlimited on public repositories'; limits page: 6 h per job, 10 GB cache (Free plan), 20 concurrent jobs. Local sizes: `du -sh .lake/build` 1.6G, `.lake/packages/mathlib/.lake/build` 5.9G, `.lake/packages` 7.0G, `~/.elan/toolchains/...v4.30.0-rc1` 2.5G, .git 1.3 GB (context). JOURNAL/session-423.md:253 '25 minutes from cold start to clean build'; JOURNAL/session-913.md:77 'full rebuild took about 44 minutes on this Mac'. scripts/envcheck.sh header: 15 GiB with 2 workers (s932), 48 GB RSS with 12 threads (s803); .build.yml already sets ENVCHECK_WORKERS=1, ENVCHECK_TIMEOUT=3600. docs/REPRODUCIBILITY.md: 'Enabling the paid service is an owner account decision'.

**Verifier checks:** GET sourcehut.org/pricing: builds.sr.ht listed under 'Payment requirement: Required'; tiers $4/$8/$12 per month with 'no difference between the subscriptions besides price'. GET man.sr.ht/builds.sr.ht/manifest.md: artifacts max 1 GiB, uploaded only for successful jobs, pruned after 90 days; `sources` supports only a `#commit-object` suffix (no depth/shallow option); no VM RAM/CPU/timeout documented. GET docs.github.com article bodies: 'Use of the standard GitHub-hosted runners is free and unlimited on public repositories'; public-repo Linux ubuntu-latest 4 CPU / 16 GB / 14 GB SSD; job execution time 6 hours; cache storage 10 GB per repository. Local du: .lake/build 2.4 GB, .lake/packages/mathlib/.lake/build 5.9 GB, .lake/packages 7.1 GB, toolchain 2.5 GB, .git 1.3 GB (size-pack 1.24 GiB). JOURNAL/session-423.md:253 '25 minutes from cold start to clean build'; JOURNAL/session-913.md:77 'about 44 minutes on this Mac'. .build.yml ENVCHECK_WORKERS=1 / ENVCHECK_TIMEOUT=3600; scripts/envcheck.sh:78-79 (15 GiB with 2 workers); DIRECTIVES.md:24-29 (s920 approval); docs/REPRODUCIBILITY.md:60-66.

**Prior art found by verifier:** DIRECTIVES.md:24-29 (s920 approval of clean-checkout CI with commit-bound receipts); docs/REPRODUCIBILITY.md 'Hosting status at introduction' and 'Enabling the paid service is an owner account decision'; JOURNAL/continuity records and session-920.md repeating the paid-account rejection; prop-2026-08-12-004/-005 (expired) on mirror verification; memory note physproof-sync-architecture (sr.ht as mirror hub).
</details>

## Appendix A — verifier cross-cutting notes

### v-footprint-records

- Units: FOOTPRINT reports MiB and RECORDS reports MB for the same measurements (META 588.7 MiB = 617.3 MB; tree 814.8 MiB = 854.3 MB; HEAD duplicates 140.8 MiB = 147.6 MB; archives 82.5 MiB = 86.5 MB; tarballs 17.1 MiB = 17.9 MB). The final report should pick one unit; the apparent disagreements are unit differences, except FOOTPRINT-04's redundant-path count (2,359) which is wrong — the all-tree figure is 2,767 (META 2,671).
- One root cause, nine findings: FOOTPRINT-02/03/04 and RECORDS-01/03/04/05/07/08 all describe the October evidence-bundle regime (Codex-integrator 'evidence:'/'Record …' commits plus the closeout `git add META/`). They should be merged into one package: (1) digest receipt tool + content-addressed evidence store (FOOTPRINT-02a = RECORDS-07; L2), (2) pre-commit size/kind guard (FOOTPRINT-03 = RECORDS-01/03; L2 — the hook, not _session-lib.sh, is the chokepoint because `git add META/` honours .gitignore and the tarballs/largest bundles were force-added by integrator commits), (3) META convention doc (RECORDS-05), (4) COORDINATION.md evidence-clause amendment (FOOTPRINT-02b; L3), (5) one L4 owner question on the existing payload (RECORDS-08). No proposal in .proposals.json (151) covers any of it.
- Duplicate pairs with one wording to keep: FOOTPRINT-06 = RECORDS-10 (idempotent report writes, L2; path moves L3); FOOTPRINT-10 = RECORDS-09 (gzip closed archives, impact 1, L2, three readers: activity_log.py, lei-audit.py, dashboard-freshness manifest; two journals cite archive paths literally); FOOTPRINT-05 vs RECORDS-06 on untracking root logs — RECORDS-06's L3 is right for all 21 transcripts and .narratives-db because .state/README.md ('historical logs' are research state; 'never automatic deletion') conflicts with .gitignore:211-230; ignore-rule edits, the PLAN.md/plan.md `git mv` and the .pyc/report.html/.envcheck test file can proceed at L1/L2.
- Missed by the investigators: (a) `git gc`/`repack -a -d` re-creates the promisor pack (git 2.56 repack.c:507 unconditional repack_promisor_objects; --exclude-promisor-objects only with a promisor remote) — the MIDX already maps 0 objects to pack-bd2d, so `git multi-pack-index expire` or deleting the .promisor marker first is the actual fix; (b) `shallow_clone` is not a builds.sr.ht manifest key and the worker always full-clones, so FOOTPRINT-07's CI lever does not exist (and FOOTPRINT-11's 'CI gets shallow clones' mitigation is only half available); (c) the `sourcehut` remote FOOTPRINT-08 calls a duplicate is used by Makefile:331, scripts/seats.py, scripts/push-dashboard.sh and scripts/sync-sourcehut.sh; (d) `merge=union` (FOOTPRINT-09) is unsafe because activity.log is head-truncated on rotation and .session-loop-stops.log is edited in place by sed; (e) both 'merged' Codex worktrees contain untracked files (session-replay: 3 META/session-912-continuation build-log files) and the PLAN.md collision modification, so removal needs review/--force; (f) docs/SESSION-PROTOCOL.md:285 documents the loop reading `limits` from activity.log — RECORDS-02 must update that doc and session-loop.sh.
- Premise correction for every dimension: the Mac satellite's .git is 1.25 GiB only because of the 534 MiB redundant promisor pack; the real object store is ~770 MiB (RECORDS-08's '1.24 GiB pack' and any clone-size estimates should use ~770 MiB). None of the 22 findings touches a Lean statement, a permanent sorry or deletes journal/heartbeat/continuity records; the two L4 items (FOOTPRINT-11 history rewrite, RECORDS-08 Option A/C) are correctly presented as owner-only and recommended against or as options, and gzip-at-rest is the only proposal that renames tracked record files (content byte-identical, two journal citations go stale).
- Timeline labelling: FOOTPRINT's '10-01' tree/META values equal the pre-10-05-10:04 state because no first-parent commits landed between 09-29 and 10-05 morning; its '10-05' point is end-of-day 10-05 (26 commits that day). RECORDS' dated META points (09-21 18.7 MB, 10-10 365 MB, 10-12 617 MB) reproduce; both growth curves are consistent.

### v-lean

- Duplicates: LEANBUILD-05 and LEANCONTENT-01 are the same finding (split high-churn, high-fan-in spectral hubs); merge, and note AnalyticVector's 149 commits are historical (3 in 90 d) while PVMIntegration/StonesTheorem/BorelGradeCalculus/SpectralMeasure are the live hubs. LEANBUILD-07(c) and LEANCONTENT-10 are the same 800M-heartbeat item with conflicting counts; the verified census is 58 maxHeartbeats sites in 16 files, nine at 800,000,000 (all uncommented), plus one `maxHeartbeats 0` run_cmd audit (CompassionateDecisionAudit.lean:68) and one synthInstance override. LEANCONTENT-06 and LEANCONTENT-07 share the census data; the zero-consumer axiom count is 14, not 13.
- Timing calibration affects LEANBUILD-01, -02, -05, -09 and LEANCONTENT-01: the investigator's n=138 sample was the slow early phase of the Mac build (median 122 s); the complete log (545 modules, 21,942 Built-seconds) gives exposed median 67 s vs 7 s, late-phase 28 s vs 5.7 s, and 21 wholesale-import modules built in <10 s at the DAG tail. The Mac penalty is memory contention (8 GB swap in use) under 4-way concurrency, not a fixed import floor; Validation is 47% not 67% of compile-seconds. Legion costs ~2-3 s per such module, so import surgery saves minutes there — its durable value is maintainability and satellite memory, and LEANBUILD-03's thread cap (try 2/3 threads too) should be measured first/alongside.
- LEANCONTENT-02 exclusions that protect honest counts: TensorNetwork.totalBondDim (TensorNetwork.lean:135) is a sorry-db 'done' record (deletion would create a 'vanished' entry); the Validation `Measurement` records sat3_sat_count_n60_a30/a60 are published data lacking a theorem, not scaffolding; the GapCorrectness `*_verified` native_decide fixtures are kernel-trust census carriers, so converting them to `example`s changes a published count and must be disclosed. Deleting ~80 theorems/lemmas also moves the dashboard's declaration totals.
- LEANCONTENT-04 vs LEANBUILD-08: SchurHadamard.lean has zero consumers today (only PhysProof.lean imports it; PermanentPosSemidef.lean does not), so its retirement is independent of the Mathlib bump (L2, not L3); the finding's 'PermanentPosSemidef consumes it' is wrong. Mathlib currently has no v4.35.0 tag (newest v4.35.0-rc4, 2026-10-06) while Lean v4.35.0 stable shipped 2026-10-12, so the bump target today is v4.34.1 or a short wait.
- LEANCONTENT-05 missed prior art: prop-2026-07-24-001 (approved, wired `make allsets-lint`, advisory), prop-2026-08-02-004 (approved deletion of the all-sets flagship axiom pair incl. spectralPVM_exists_axiom, apparently not fully executed per prop-2026-09-20-001), and the live .allsets-quantification-report (2026-10-11) with one untriaged NEW structure: JointSpectralMeasureB in BorelSpectralMeasure.lean 'wraps flagged structure SpectralMeasure' — the Borel-grade joint structure still carries the all-sets grade. The additive-only mandate means coexistence is already policy; the open decision is freeze-vs-migrate for the 16k consumer lines.
- LEANBUILD-04 is an honesty-surface bug worth prioritising despite impact 3: every recorded 'lakebuild full PASS ... 0 sorry' event and lean-oracle's 'COMPILES (0 sorry's)' verdict are wrong by construction (59 real warnings), and brute-prove.py already carries the correct regex.
- Governance adjustments: LEANBUILD-06's new script wired into lake-build.sh is a 'new lifecycle script' (L2 under the s837 blanket, not L1); LEANCONTENT-04 drops from L3 to L2 (no bump dependency); LEANBUILD-03's RAM/4 default must not silently cap legion — verify legion's RAM-per-thread or gate the default by host. No recommendation in this batch weakens a Lean statement or closes a permanent sorry; the statement-changing ones (LEANCONTENT-05 migration, LEANCONTENT-09) are correctly gated L3/L2.
- Investigator numbers that did not reproduce exactly (minor): SpectralMeasure 40 commits/180 d (not 41); 198 (not 202) files opt out of longLine; 8 (not 10) core modules import *Test modules; Validation constant literal counts (c in 8 files, k_B 3, hbar 2, G 2); the PR #37297 author on GitHub is mrdouglasny (file header says TJHeeringa).

### v-tooling

- Duplicates across dimensions: TOOLING-01 = PROCESS-04 (dead hooks, same root cause, both L1); TOOLING-08 overlaps PROCESS-03 (macOS hook portability; stash@{0} holds parked, non-Claude portability edits); TOOLING-09 = QA-2 + QA-3 + QA-10 (make test not in CI, python3-psutil missing in .build.yml, dependency manifest); TOOLING-10 = QA-6 + QA-7 with different counts (49-50 vs 36 unreferenced; 10 vs 12 scratch files) that must be reconciled before any deletion; TOOLING-03's four build logs = RECORDS-06 (which already rates it L3); TOOLING-11's churn claim is superseded by FOOTPRINT-06 (timestamp-only rewrites) and FOOTPRINT-02 (evidence bundles are the real growth driver).
- TOOLING-01, TOOLING-07 and TOOLING-08 all touch .claude/hooks: a single hooks PR could retarget the _cognitive_silence path, add Darwin stat fallbacks (cognitive-nudge.sh:41, ensure-daemons.sh, sorry-db-guard.sh), add `set -u`, narrow .gitignore:61 and track auto-emit-build.sh before removing the .codex duplicates (ordering matters: the .codex copy is currently the only tracked auto-emit-build.sh, and tests/test-prune-worktrees-safety.py:192 asserts byte-equality of the two prune-worktrees.sh copies).
- Internal inconsistency: TOOLING-02 lists .hoisted-constant-report.json and .prose-restriction-report.json as 'plumbing-only with no live producer' while TOOLING-04 names their producers (detect-hoisted-constant.py, detect-prose-restriction.py — unreferenced scripts); .audit-the-audits.json is written by audit-the-audits.py:470. The 'producer-less' starting set for untracking must be recomputed.
- The investigators' most important miss in this area: scripts/_session-lib.sh git_add_tracked stages EVERY modified tracked file (`git diff --name-only` loop), so any detector run by hand on legion is committed at the next close. That is the actual churn mechanism (ties to FOOTPRINT-06) and it refutes TOOLING-02's 'keep-list never commits them' story; the end-session.sh:1553-1580 list is only a whitelist for pre-staged foreign entries.
- Satellite-state caveat: the '25 modified root reports' snapshot was transient on this Mac. At 08:36:29 on 2026-10-13 the ten reports and .git/index were restored with HEAD unchanged (a `codex exec` process and two `bash lake-build.sh` processes were active during verification), and only two reports now differ. Any git-status-based claim about the canonical repository needs a legion-side check.
- TOOLING-11's metric problem generalises: raw blob size or bytes-x-commits must not be used as a proxy for repository growth anywhere in the audit; `git cat-file --batch-check='%(objectsize:disk)'` on unique blobs is the measure that matters, and for these JSON/registry files delta compression yields ~100:1.
- Governance calibration: untracking enumerated, journal-irrelevant scratch logs with `git rm --cached` (files stay on disk, blobs stay in history) is the s797/s920 precedent and fits L3 propose-and-wait rather than the L4 'mass-delete by pattern' bucket; conversely TOOLING-11's L3 commit-cadence redesign should not be proposed at all because its premise is false and it would touch honest-count-bearing files.
- Safety review: none of the eleven recommendations weakens a Lean statement, closes a permanent sorry, deletes JOURNAL entries or rewrites history; the only history-adjacent item (TOOLING-03) keeps every blob. .wheeler-research.json (JOURNAL/session-587.md) and .session-run.log (.gitignore:226-229) must be excluded from any untracking list.
- Counting methodology note: macOS git grep -E does not honour `\s`, so grep-based recounts of constants undercount badly; AST-based counts (229 root-constant definitions) matched the investigator's 231 and should be preferred for TOOLING-06-type claims.

### v-qa

- QA-1, QA-2 and QA-9 share one root cause (the umbrella is red, unenforced and slow); the only sensible order is QA-1 (make it green and keep-going) -> QA-9 (make it fast, after profiling test-seats.py) -> QA-2 (wire it into verify-checkout.py as an integrator/CI step, advisory subset at close-out). Wiring before QA-1 would hard-fail every receipt.
- QA-3, QA-10 and QA-11 all hinge on the same Node>=22 floor (wrangler 4.94 today, puppeteer 25 tomorrow): Debian trixie ships Node 20.19, so every CI venue option in QA-11 needs an explicit Node install step; fixing .build.yml (QA-3) is a prerequisite for any paid or hosted run and for the Node refresh in QA-10.
- QA-4 and QA-5 interact but not in the way QA-5 assumed: bumping the toolchain (QA-4) does not unlock the leanchecker swap, because src/LeanChecker.lean at v4.34.1 and v4.35.0 still spawns one replay task per module with no worker cap. The archived external lean4checker is currently the only checker that can honour ENVCHECK_WORKERS; the QA-5 recommendation should become 'mirror the pinned revision and document the archived dependency', and the toolchain proposal should note that the envcheck helper must keep building against the new toolchain (envcheck.sh:108).
- QA-6 and QA-7 are the same ingress defect seen from two angles (blanket staging committed probes; no tests/ orphan inventory). QA-7's tests/ orphan guard plus a filename lint prevents QA-6 from recurring; both should be one proposal with a per-file list so no deletion happens by pattern (L4).
- Governance consistency: none of the 11 recommendations touches a Lean statement, a permanent sorry, a public count definition, or JOURNAL/META history. The two findings that propose deletions (QA-6, QA-7) must enumerate files explicitly; archiving under META with a sha256 manifest is the history-preserving default. QA-11's SourceHut option is spending money (L4) and must be put to the owner verbatim.
- Investigator miss worth recording: the one genuinely wrong statement in the batch is QA-8's claim that witness-depth is in INTEGRITY_CHECKS (it is a standalone target run by end-session.sh:488), and QA-9's 25 s sleep arithmetic (the sleep-30 stand-ins are killed in tearDown). Both findings survive with those sentences removed.
- Counting convention: the umbrella grew from 56 entries at 1fff5cb456 (the legion baseline) to 65 at HEAD (63 commands + 2 prerequisites; 2 @echo lines are not entries). Reports should quote 65/60-hidden at HEAD and 56 for the legion bundle, not mix the two.
- Positive controls already live in make test by approved design (prop-2026-08-12-001 wired docs-gate-selftest and verify-docs-read --self-test there), so the unenforced umbrella also means those approved controls have not been exercised by any wired path since 2026-08-12 — a fact the final report should state explicitly.

### v-docs

- Enforcement gap the investigators missed: PHYSPROOF_DOC_TOPICS is exported by no Makefile target or lifecycle script (only advised at compose-briefing.py:2097 / AGENTS.md:21 / DOCUMENTATION-CONTRACT.md), and the dispatch hook runs verify-docs-read.py without --topic, so the verified contract defaults to the 4-file core (70 KB). The summary's '~353 KB (~88k tokens) before opening a Lean file' is the policy load; the enforced load is core + whatever topic the agent chooses, and the agent-tier 328 KB is prompt text that nothing verifies. DOCS-02's per-session savings only materialize for sessions that select the proof topic.
- Same root cause, two findings: DOCS-04 (.claude vs .agents skill copies) and DOCS-08 (.claude vs .codex hook copies) are both hand-synced duplicates that drift. One parity test (generalize tests/test-prune-worktrees-safety.py HOOK_PATHS) covers both; Claude Code docs confirm symlinked project skill dirs load, and Codex reads .codex/hooks.json (keep it) but has no .codex/hooks/ path (copies dead).
- Overlaps: DOCS-03 part (d) duplicates DOCS-11 (tag DIRECTIVES.md:324/:370 superseded); DOCS-03 and DOCS-07 both touch the superseded L230 emission entry, and the directive-audit.py stub constraint (keep 'superseded' inside the leading bracket, L71-74) applies to any restub of it. DOCS-05 and DOCS-10 overlap: the README/CONTRIBUTING stale commands are exactly what the proposed reference lint catches; land them together.
- Conflicts with the files' own rules: DOCS-06's revision-log move vs AUTONOMY.md:187 ('recorded in a ## Revision log section at the bottom of this file') and the v1.4 precedent that left old entries verbatim; DOCS-03's split vs AUTONOMY.md:167-170 (Claude's three permitted DIRECTIVES.md edits) and the L11-13 preserve-in-place contract. Both are owner-gated (L3); the record-preserving intent is genuine but the owner must choose the location.
- Governance pattern across the batch: several notes invoke the s837 blanket L2 (DIRECTIVES.md:112-121). Its text covers deploy plumbing, mirror verification, detector wiring, meta-review drift items and session-lifecycle scripts — not Mischa's DIRECTIVES.md, not AUTONOMY.md, and the briefing-composer precedent (prop-2026-09-11-001) was still FILED as an L2 proposal rather than executed. Adjusted: DOCS-01 tier move L3, DOCS-03 split L3; others as assigned.
- Evidence caveat: every briefing byte figure (DOCS-01) comes from an untracked s916 artifact (2026-10-04) produced by the pre-s920 composer; the tracked .briefing-section-manifest.json confirms tiers at HEAD but not sizes. .session-loop-protocol.md does not exist on this satellite — the number is the session-loop.sh heredoc (L426-578 = 11,492 B, not 11,022).
- Honesty/immutability check: no recommendation in this batch weakens a Lean statement, closes a permanent sorry or deletes journal/heartbeat/continuity records. The two 'remove' shapes are a duplicate hook directory and untracking a generated report (content kept); DOCS-08 must anchor .gitignore (`/report.html`) or rename, else the moved META/report.html is silently ignored.
- Forgejo wording also survives in lifecycle scripts (scripts/end-session.sh:30,1644-1648; superend-session.sh:804-807; session-loop.sh:241; backup-offsite.sh:5) — outside the docs batch but the same stale-remote root cause as README.md:453; worth one combined fix.
- Stale meta-orchestrator strings not listed by the investigators: _AGENT_DOC_PURPOSES keys 'CLAUDE.md' (meta-orchestrator.py:603) and the fallback text L622-625 tells agents to read CLAUDE.md; PLAIN-LANGUAGE-PROTOCOL.md:3 still says 'Status: always-load'. Cheap L1 companions to DOCS-06.

### v-process

- Shared root cause: PROCESS-02, PROCESS-03 and PROCESS-06 are one chain on this Mac — BSD stat + no /proc defeat the Stop-hook throttle and daemon identity checks (03), so every Stop spawns/replaces emit-sysmetrics.py, which posts context+vitals publicly (02) and re-dirties the tracked JOURNAL/activity.log within minutes of a restore (06). Fix order: absorb the cleanly-applying stash@{0} hunks, then per-seat daemon opt-in, then the telemetry split.
- Conflict: PROCESS-07 (delete .codex/hooks/) vs PROCESS-11 (fix auto-emit-build.sh) — .codex/hooks/auto-emit-build.sh is the only tracked copy of the hook that PROCESS-11 wants tightened; the .claude copy is gitignored (.gitignore:61) and was edited locally at 08:34 today. Decide the tracked home first.
- Duplicates: PROCESS-04, PROCESS-05 and PROCESS-12 are all .claude/settings.json (+ .codex/hooks.json) hygiene and can ship as one L1 commit.
- Environment change the investigators could not see: between the 22:00 investigation and this verification another actor cleaned the working tree (~08:36): all .*-report.json modifications gone, JOURNAL/activity.log restored to the HEAD blob, and the untracked JOURNAL/events/953/8572b455-... archive file of the spurious build event deleted — while the public feed still carries that event. The immutable-archive-is-the-durable-record invariant is violated for one event; flag to the owner.
- Missed by the investigators (PROCESS-02): the worker's /api/event handler writes context-usage and session-vitals KV last-writer-wins with no seat/session identity (dashboard/src/api/routes.js:469/533), and the Mac's sync key is accepted (its spurious build event reached the feed; no .emit-queue exists), so any key-holding satellite can overwrite the public live header gauges; a seat/host stamp on gauge events plus the opt-in would close this. The Mac .env's own comment says the key should live only in legion's .env.
- Calibration: PROCESS-01's '+0 proofs x34' is literally true (34 complete events, 33 sessions, 25 loop iterations) but measures sorry-DB closures only; the same loop sessions committed ~3.9k lines of new Wilson-lattice Lean on 2026-10-12. The public usageLimits also shows the posting account at 99% of its 7-day budget, which is live context for any loop-budget decision.
- Governance: PROCESS-01's deploy-gating item (a) contradicts the letter of DIRECTIVES.md:272 s615 ('always commits + pushes + deploys after every iteration'), so it needs the owner even though the duplicate-removal and timer items are plain L2; PROCESS-02 must not edit DIRECTIVES.md:370 without the owner.
- Measurement: hook latencies re-measured 40-60% lower than the investigators' numbers (sorry-db-guard 13 ms, plg 12 ms, nudge 45 ms, checkpoint 39 ms, hyperresearch 80 ms, node noop 100 ms); the ordering holds but per-session totals should be quoted as ranges.

### v-dashboard

- Cap framing is obsolete across the batch: Cloudflare's Workers limits page (updated 2026-10-12) now states a single 64 MiB UNCOMPRESSED script limit with 'no compressed size limit' (change dated 2026-09-04), so DASHBOARD-02's '54% of the 10 MB Paid cap' and the summary's growth-cliff language should be removed; dist/index.js 15.55 MB is ~23% of the cap. Byte-per-visit items (DASHBOARD-01, -03, -04) matter more than script size.
- DASHBOARD-07, -08 and -09 share one root cause (non-deterministic generated/derived outputs committed after every rebuild) and all three overstate the storage cost: git delta compression makes their on-disk footprint tiny (ten generated files ~7.5 MB for 546 MB raw; 8 store-record commits 3.2 MB; dashboard/ 5.4 MB of the repository's 177 MB on-disk growth in the last 7 days). Their real cost is commit noise and cross-seat conflicts. DASHBOARD-11 (META evidence, 152.7 MB = 86% of 7-day on-disk growth, mostly incompressible .gz and .png) is the only size-relevant finding and deserves the priority the summary gave to bundle size.
- Duplicate recommendation: DASHBOARD-10 and DASHBOARD-12 both propose deleting wrangler.papers.jsonc; file it once.
- Conflict/consumer hazard in DASHBOARD-08: write-if-unchanged producers would trip check-dashboard-freshness.py's stamp contracts (census `generated` >= newest .olean at :877-903; rigor `oldest_generated` >= newest .lean at :1262-1280) after Lean edits that leave content unchanged, and the 'commit once per close-out' half conflicts with the git==live receipt convention (fda369a56, prop-2026-09-18-001) that DASHBOARD-09 relies on. Land idempotence with explicit exemptions; do not change the commit cadence without the integrator.
- DASHBOARD-04's claim that hashing the SPA script fixes C14 is wrong and interacts with DASHBOARD-05: code freshness after a deploy is bounded by the HTML shell's Cache-Control (max-age=300, swr=3600), and the existing hashed-asset pattern answers stale hashes with 404 (index.js:363-366), so a hashed app script must be paired with a shorter shell TTL or an old-hash grace window or stale shells break. Since Bot Fight Mode's JSD strips the shell ETag and cannot be disabled on that plan, a small shell with a short TTL is the practical route.
- Missed by the investigators: (a) Cloudflare documents an origin-side exemption — `Cache-Control: no-transform` prevents JSD injection (but also disables edge compression), a repo-side option for DASHBOARD-05; (b) etagMatches() in index.js is not exported, so DASHBOARD-01 needs an export/shared module; (c) /api/state polls are served from the browser cache for 10 s (max-age) and revalidated under stale-while-revalidate, so the 304 saving applies per revalidation, not per 5 s tick; (d) tests/compassionate-intelligence.mjs already exercises the paper.pdf/review-bundle.zip routes but is wired into nothing — wiring it would cover DASHBOARD-02's stated gap; (e) the embedded 255 KB image is a JPEG ('hyper-flag'), not the OG PNG.
- Governance calibration: DASHBOARD-01 spans four modules (L2 by AUTONOMY wording, auto-executable under the s837 blanket, not L1); DASHBOARD-11 is L3, not L2, because docs/COORDINATION.md's integrate step requires evidence receipts to be in-tree blobs with matching SHA-256 — only bulky dumps can leave git, and that changes the evidence convention; DASHBOARD-09 drops to L2 once option A (untracking) is set aside. No finding in this batch weakens a Lean statement, closes a permanent sorry or deletes history; DASHBOARD-11 and -12 correctly leave any deletion of existing META/JOURNAL records or substantial code to the owner (L4).
- Live numbers drift between probes (/api/state 735 KB on 2026-10-12 vs 781 KB today; heartbeats 970 KB vs 982 KB) because the stores change with each publish; the qualitative behaviour (weak INM -> 200, strong -> 304; HTML without ETag and with JSD injection) was identical across the investigator's run, the prior verifier attempt and today's re-probe.

## Appendix B — dimension summaries and key metrics

### footprint

The 1.3 GB .git on this Mac satellite is 43% duplicate: a 559.7 MB pack carrying a stale `.promisor` marker whose 78,908 objects are all also in the 769 MB main pack (the repo is not configured as a partial clone), so one `git repack -a -d` / `git gc` recovers ~540 MB with no history change. The real repository is ~770 MiB of objects, of which 52.6% is PNG screenshots and ~54% is blobs already deleted from HEAD (.work/ audit shots, tests/mobile-audit PNGs, dashboard-v2 and node_modules binaries) — recoverable only by an L4 history rewrite that the repo has deliberately declined. Lean sources are 2.2% of history and JOURNAL records 6.3%; per-session root-dotfile churn is 41% of all blobs but only 4.4% of bytes. The live problem is October's evidence-bundle regime: the tracked tree went from 188 MiB / 3,980 files (2026-09-01) and 274 MiB / 8,267 files (2026-10-05) to 815 MiB / 18,798 files (2026-10-12), META from 2.4 MiB to 588.7 MiB (72% of the checkout); week 41 added 138 MiB packed versus a 3.1 MiB/week average for weeks 31-40, dominated by 1,856 pre-gzipped files (which cannot delta-compress, packing at 96%), 292 full Lean build logs, 272 screenshots and 141 MiB of byte-identical duplicate copies. Findings rank a digest-not-dump evidence receipt policy with sha256 manifests (L2 tool + L3 contract) and a no-gz/size pre-commit guard as the structural fixes, the local repack, merged-worktree removal (~18 GB of duplicated .lake) and ignore-rule hygiene (53 tracked-but-ignored files, 21 root transcripts) as quick wins, idempotent report writers for timestamp-only rewrites, shallow clones for CI/satellites, a .gitattributes, and gzip-at-rest for closed activity archives (checkout-only payoff). The history rewrite is presented as an explicit owner decision with numbers and a recommendation against it.

- **.git size on this satellite / size-pack / packs / in-pack objects:** 1.3 GB / 1,307,741 KiB / 3 / 201,847 _(source: du -sh .git; GIT_OPTIONAL_LOCKS=0 git count-objects -v)_
- **Redundant promisor-marked pack:** 559,700,183 B, 78,908 objects, 100% also in main pack (comm -12 = 78,908); no extensions.partialClone in .git/config _(source: ls -la .git/objects/pack; git show-index < *.idx per pack; git config --list --local (scratch pack-*.objs, git-config-local.txt))_
- **Reachable objects (--all):** 122,715 objects; blobs 81,625 = 755.5 MB packed / 18,558 MB raw; trees 33,803 (5.2 MB); commits 7,251 (8.3 MB) _(source: git rev-list --objects --all | git cat-file --batch-check (objects.txt, objects.by-type.txt))_
- **History bytes by kind:** .png 379.3 MiB (52.6%); .gz+.tar.gz 94.0 (13.1%); node_modules 69.7 (9.7%); .log 41.1 (5.7%); .lean 15.9 (2.2%); deleted-from-HEAD paths ≈392 MiB (54%) _(source: agg.py over objects.txt (agg-results.txt))_
- **HEAD tree:** 18,798 files; 814.8 MiB raw; 274.7 MiB packed; META 588.7 MiB (72.3%, 12,116 files); JOURNAL 104.2; PhysProof 20.3 _(source: tree.py joining git ls-files -s with objects.txt (tree-results.txt))_
- **Tree growth (first-parent main):** 09-01: 3,980 files/188.1 MiB (META 2.4) → 10-05: 8,267/274.5 (META 72.9) → 10-09: 13,203/466.9 (META 251.1) → 10-12: 18,798/814.8 (META 588.7) _(source: git ls-tree -r -l $(git rev-list -1 --first-parent --before=DATE main) (meta-growth.txt))_
- **New packed bytes per ISO week:** W31-W40 avg 3.1 MiB/wk; W41 138.1 MiB (+8,773 files; gz 71.3, META 26.4, png 22.2); W42 first 2.5 days 43.2 MiB (+3,979 files) _(source: git log --first-parent --raw --no-abbrev since 2026-07-20 joined with blob sizes (tree-results.txt))_
- **Duplicate files in HEAD:** 841 blob groups; 2,359 redundant paths; 140.8 MiB (17.3% of checkout), 138.1 MiB under META _(source: tree.py (tree-results.txt))_
- **Pre-compressed evidence in HEAD:** 1,856 .gz (136.8 MiB) + 16 .tar.gz (17.1 MiB); 702 distinct gz blobs pack at 96% vs plain build logs at 1-8% _(source: meta.py (meta-results.txt); agg-results.txt extension table; gz-penalty.txt)_
- **Tracked-but-ignored / root transcripts:** 53 files, 33.8 MiB (25 .claude/, 10 root logs, 16 tar.gz, .narratives-db, 1 .pyc, report.html, .envcheck-cache-test.sh); 21 root *.log = 16.0 MiB _(source: git ls-files -ci --exclude-standard; git cat-file --batch-check (tracked-but-ignored.txt, hygiene-3.txt, root-logs.txt))_
- **Root dotfile churn:** 33,548 blob versions (41% of blobs) = 31.8 MiB packed (4.4%); 166 files rewritten in 12 weeks; 7.1 root files per first-parent commit; 6 of 10 sampled stores change only a timestamp per rewrite _(source: agg-results.txt; churn-per-commit.txt; report-churn.txt)_
- **activity-archive gzip potential:** 8 files, 82.5 MiB → 7.9 MiB at gzip -9 (9.6%); already 0.03-1.55 MiB each in the pack _(source: git show HEAD:file | gzip -9 | wc -c (gzip-ratios.txt); tree-results.txt)_
- **Codex worktrees on this Mac:** 5 worktrees, 29.3 GB, ~28 GB duplicated .lake; two on branches 0 commits ahead of main (9.5 GB + 9.0 GB) _(source: du -sh ~/.codex/worktrees/*/PhysProof-alpha; git worktree list; git rev-list --left-right --count (disk-footprint.txt, cherry.txt))_
- **Index performance today:** git status 0.26 s; git ls-files 0.025 s at 18,798 files _(source: time GIT_OPTIONAL_LOCKS=0 git status --porcelain (hygiene-2.txt))_

Checked and fine:

- Lean sources are a negligible share: PhysProof/**/*.lean 20.3 MiB in HEAD; all 8,928 historical .lean versions pack to 15.9 MiB (2.2% of history).
- JOURNAL records are cheap and untouched: session-*.md 2,052 files/19.5 MiB, events 1,699/1.0 MiB, continuity 265 files; all JOURNAL history 45.1 MiB packed (6.3%); activity.log capped at 3,000 lines by end-session.sh.
- s920 LOCAL set (scripts/repo_state.py, 12 files): none is still tracked — the migration is complete.
- No node_modules, dashboard/dist, .lake, .DS_Store, .orig/.rej/.swp or (except one) .pyc files tracked in HEAD; dashboard/node_modules (193 MB) and dist are ignored.
- Loose objects 50, cruft pack 4.7 MB (214 objects), 71 refs, 36 tags, reflogs 156 KB, .git/worktrees 2.8 MB, no prunable worktrees — no ref/reflog bloat; a multi-pack-index already exists.
- No tracked file exceeds 23 MiB; the largest (activity-2026-05.log, 22.4 MiB) packs to 0.03 MiB; the four 5.77 MiB build logs pack to 0.06 MiB each.
- git status 0.26 s and git ls-files 0.025 s at 18,798 files — index performance is fine today.
- Earlier leaks were stopped: .work/ (gitignore:187-203), tests PNGs (:157-160), root transcripts (:218-233), .decl-index.json (:177-181); only the ignore/track inconsistencies in FOOTPRINT-05 remain.
- Tree objects: 33,803 trees, 5.2 MiB packed — per-session root-tree rewrites are cheap in bytes.
- No git-lfs objects (only an lfs.repositoryformatversion=0 config remnant); no partial-clone config.
- .proposals.json (0.37 MiB, 155 versions), heartbeats.md (2.73 MiB, 488 versions), .references-db, .strategy-index.json: large version counts but delta-compress well (≤3.2 MiB packed each across all history).
- dashboard/src/data in history is only 1.7 MiB packed; current dashboard tree 15.2 MiB — not a footprint driver.

Open questions:

- Does the canonical legion-cachy clone also carry a redundant promisor-marked pack (ls .git/objects/pack/*.promisor; compare `git count-objects -v` size-pack against ~770 MB)?
- What does the Codex integrator contract (docs/COORDINATION.md `--evidence`) truly require in-tree — would a hashed receipt (commands, exit codes, sha256 of artifacts, error/summary lines) satisfy verification, or must full logs and screenshots be tracked blobs?
- Where should off-git evidence live durably (legion disk, an object-storage bucket; sr.ht cannot host large artifacts and has no LFS), and who owns its retention?
- Are the identical before/after .gz pairs and the .log/.out and .log/.console.log twins two intended independent captures, or an artifact of tee/cp that the tool can drop?
- Should .narratives-db be tracked (scripts/archive/backfill-narratives-loop.sh force-adds it) or ignored (.gitignore:18)?
- May the two fully-merged Codex worktrees (session-replay, build-vitals-evidence; ~18.5 GB) be removed, and should stash@{0} (72 files, 2026-10-03) be absorbed or dropped?
- Should the duplicate `sourcehut` remote be removed in favour of `origin` (same URL)?
- Does builds.sr.ht honour `shallow_clone: true` for the s920 clean-checkout CI, and is that CI active (paid account)?

### records — research-records growth (META/, JOURNAL/, heartbeats, activity logs, root research DBs)

Research records are 782 MB of the repo's 854 MB tracked bytes (91.5%); the Lean source is 21 MB (2.5%). META alone is 617 MB / 12,116 files, and 61% of its bytes (379 MB) are raw tool output (build/console logs, .gz dumps, PNG screenshots, tarballs, .olean and git-index dumps), while authored .md reports are 13 MB (2.1%). The growth is recent and accelerating: META was 18.7 MB on 2026-09-21, 50 MB on 09-28, 110 MB on 10-06, 365 MB on 10-10 and 617 MB on 10-12 (177 MB added on 10-12 alone); of the 610 MB added since 2026-09-01, 69% is raw output and 8% more is .lean/.html snapshots of trees git already holds. The mechanism is `_session-lib.sh` auto-staging `git add META/` at closeout with no size or kind guard, and the repo's own `*.tar.gz` and `.sNNN*-*.log` ignore rules are being bypassed (16 tracked tarballs, 4 root build logs = 34 MB). Working-tree duplication is also large: 767 duplicate blobs across 2,671 paths waste 145 MB (23%) via snapshot-per-check copying. On the JOURNAL side, 70% of the 86.5 MB activity archive (90-93% of recent months) is daemon gauge telemetry (vitals/limits/context) that emit.sh already classifies as non-authored and excludes from JOURNAL/events, yet still appends to the committed activity.log. heartbeats.json, .session-continuity.json, JOURNAL/events and the continuity records are correctly derived/derived-from and small. All findings preserve immutability: forward-only conventions (digest-not-dump, reference-not-copy, telemetry out of the committed log, gzip-at-rest with a sha256 manifest, a META README/retention convention, a content-addressed external evidence store) plus clearly separated L4 owner options for the existing 291-379 MB raw payload.

- **Records share of tracked bytes:** 782.1 MB of 854.3 MB (91.5%); META 617.3 MB (72.3%), JOURNAL 109.3 MB (12.8%), root dotfiles 55.5 MB (6.5%); PhysProof Lean 21.3 MB (2.5%) _(source: git ls-files -s | git cat-file --batch-check='%(objectsize)' summed per top-level dir (all-lsfiles.txt/all-blobsizes.txt))_
- **Raw tool output in META:** 4,409 files, 378.6 MB = 61.3% of META path-bytes; unique blobs: logs 130.2 MB, .gz 84.2 MB, PNG 33.7 MB, tarballs 17.9 MB, olean/bin 15.8 MB; authored .md 13.2 MB (2.1%) _(source: meta_compose.py over git ls-files -s META + cat-file sizes (meta-compose.out))_
- **META growth curve:** 18.7 MB (2026-09-21) → 50.2 (09-28) → 109.6 (10-06) → 190.7 (10-08) → 365.4 (10-10) → 617.3 MB (10-12); 609.7 MB / 13,222 files added since 09-01 (68.9% raw, 7.8% lean/html snapshots); 177.1 MB on 10-12 alone; avg 9.7 MB and 210 files per session over 63 sessions _(source: git ls-tree -r -l <commit> -- META; git log --since=2026-09-01 --diff-filter=A --name-only joined to current blob sizes)_
- **Working-tree duplication in META:** 767 duplicate blobs, 2,671 redundant paths, 145.4 MB (23.5% of META); e.g. aux-7.after.gz x76, 2.97 MB fingerprint JSON x6, build_full.log==.out x2 pairs (4.77 MB), console/non-console log pairs x3 (3.01 MB) _(source: git ls-files -s META grouped by blob sha)_
- **Telemetry share of committed activity logs:** 60.8 MB of 86.5 MB archive (70%), ~1.01M of 1.24M lines; 2026-10: 90.7% bytes / 92.8% lines; live activity.log 80%; archives gzip 10.9:1 _(source: activity_hist.py over JOURNAL/activity-archive/*.log and JOURNAL/activity.log (activity-hist.out))_
- **Ignore-rule bypasses tracked:** 4 root build logs .s839/.s840*-build*.log 16.57 MB (match .gitignore:230) + 16 META tarballs 17.9 MB (match .gitignore:55) _(source: git check-ignore --no-index -v; git log --diff-filter=A)_
- **Build-log compressibility / digest ratio:** 6.05 MB full-build.log → 433 KB gzip (14:1) → ~34 KB digest (sha256+exit+per-file warning counts+tail-20); fingerprint JSON 2.9:1; compiled-responses.json 3.6:1 _(source: git cat-file blob | gzip -9 | wc -c; grep/sed counts on sample-build.log)_
- **META reference coverage:** 176 top dirs: 142 referenced from JOURNAL/docs/dashboard/scripts/proposals; 34 not (102.9 MB), 27 of them with zero authored references anywhere; 51 dirs (29%) have no .md; continuity records pin 394 META paths in 82 dirs (all present) _(source: git grep -o 'META/<name>' across narrative surfaces; JSON walk of JOURNAL/continuity/*.json)_

Checked and fine:

- heartbeats.json is NOT tracked (.gitignore:152) and is regenerated from heartbeats.md (single source of truth since s575) by scripts/extract-heartbeats.py; consumers are compose-briefing.py:1045, check-doc-freshness.py:118, build-proof-atlas.py:81, check-dashboard-freshness.py:945 and the dashboard KV sync (routes.js:1313) — no duplicate record in git.
- heartbeats.md (2.86 MB, 103 commits since 09-01, append-only: +36,116/-1 lines) is an immutable authored record; its 209 inline SVGs are 19.4% of the file per docs/SVG-PROTOCOL.md convention — left alone.
- .session-continuity.json (1.8 MB) is a derived REPORTS file (scripts/repo_state.py:47) built by scripts/build-session-continuity.py from JOURNAL/continuity/*.json (265 records) + JOURNAL/events/*/*.json (1,699 files, 1.07 MB) with a 4,000-event / 2 MiB cap; small and correctly classified.
- JOURNAL/events excludes the metrics channel since s913 (emit.sh:745-757) and is only 1.07 MB; JOURNAL session journals (938 .md, 10.1 MB) and session art (1,145 .svg, 10.5 MB) are authored records and were not evaluated for removal.
- emit.sh's s574 fix holds: multi-line vitals/SVG continuation lines exist only in the 2026-03..05 archives (420,769 continuation lines in 2026-05); 2026-06 onward have one line per event.
- scripts/rotate-activity-log.sh is lock-protected and event-aligned (F2.1), and aborts rather than truncating mid-record — rotation itself is sound; the problem is content (telemetry), not mechanism.
- All 394 META evidence paths cited by JOURNAL/continuity records exist on disk (evidence_valid would be true); the dashboard's 674 META citations in glossary-entries.json are all .json receipts under glossary-source-verification-2026-10-11 and related dirs — any policy must keep these paths.
- No proposal in .proposals.json (151 total: 82 approved, 47 expired, 15 withdrawn, 4 open, 3 rejected) already covers META retention, build-log digests, telemetry filtering, gzip-at-rest or an evidence store, so the findings above are not duplicates of pending work.
- Codex worktrees under ~/.codex/worktrees carry META at 20-51 MB because they sit on 09-21/09-28 commits; no cleanup needed there today.
- META .patch files (142, 1.8 MB) and authored .md (1,244, 13.2 MB) are the right shape for evidence and were not flagged.

Open questions:

- Does the owner classify daemon gauge telemetry (vitals/limits/context) as a 'historical log' (research state per .state/README.md) or as operational telemetry (emit.sh s913 view)? This decides whether RECORDS-02 is L2 tooling or an L3 change to what the journal archive is.
- Is there an already-chosen durable evidence destination (legion-cachy path, sr.ht repo, object storage) behind .state/README.md's 'durable release/evidence destination', and may it cost money? RECORDS-07 depends on it.
- Should the Oct 5-12 evidence surge (Codex loop integrator commits such as 868324ce8, 6b18f822d, c40ef2b62) be retro-digested under RECORDS-08 Option A, or frozen as-is with forward-only policy (Option B)?
- Are the four root build logs .s839/.s840*-build.log (16.6 MB, added with the s840 axiom-deletion decision) considered part of that decision's evidence, or scratch as .gitignore:211-230 states? (RECORDS-06)
- What raw-artifact size cap should the pre-commit/closeout guard use (256 KB proposed), and should failing builds (exit != 0) keep the full gzipped log in tree by default?
- Should the continuity-record evidence schema (docs/SESSION-CONTINUITY.md {label,path}) be extended additively with {sha256,bytes,store} so externalized artifacts can be cited without breaking the immutable-path validator?

### leanbuild — Lean build performance & library build structure

The build graph is healthy in shape (719 modules, 1,615 edges, no cycles, nothing orphaned, depth 25 along a single ModularTheory chain) but it carries three structural cost multipliers. (1) Fifty files `import Mathlib` wholesale and, because three of them are the Foundations hubs (Units/PhysicalConstants/Convention), 247 modules (34%) load all 7,887 Mathlib oleans instead of the median 2,066 — on this 18 GB Mac that is a measured floor of ~113-122 s per module versus ~10 s for targeted-import modules of the same size, and it makes the 90 Validation tests (13% of lines) 67% of compile seconds; narrowing six files would de-expose 151 modules. (2) Two tiny modules are needless mega-hubs: `PhysProof.Linter` is imported by 56 files but only 10 use it (for `@[nolint …]`), yet it sits upstream of 306 modules (43% of the tree) and changed 6-7 times in 180 days; `Util.AssertPureKernel` is upstream of 495. (3) Three high-churn 5-8k-line files (AnalyticVector 149 commits/180d, PVMIntegration 61, SpectralMeasure 41) carry 44-99 dependents each and account for 22% of expected downstream rebuilds. Tooling gaps: no per-module timing record exists anywhere (all archived "full build" logs are replays), the Mac thread cap that prevents swap thrash lives only in private memory, and four scripts count sorry warnings with a pattern Lean 4.30 never emits (0 vs 59 matches). The toolchain is a 6-month-old release candidate whose owner-approved upgrade (prop-2026-08-02-006, L3, approved 2026-08-02) was never executed and is itself three stable releases stale (Lean v4.35.0 shipped today). Heartbeat hygiene is mixed: global 2.5x budget, 58 overrides including nine at 800,000,000 (4,000x), 30 without the mandated comment.

- **Lean modules / lines (PhysProof/ + root):** 719 modules, 404,016 lines, 21.3 MB _(source: git ls-files 'PhysProof/**/*.lean' 'PhysProof/*.lean' | xargs wc -l; graph.py)_
- **Internal import edges / max depth / cycles / orphans:** 1,615 edges; depth 25 (26-module Analysis.ModularTheory chain); 0 cycles; 0 unreachable from root _(source: graph.py (matches .module-import-graph.json: 719 nodes, 1615 edges, generated 2026-10-13T02:50Z))_
- **Wholesale `import Mathlib` files / modules exposed:** 50 files (= .imports-baseline nuclear_files); 247 of 719 modules (34.4%) load all 7,887 Mathlib modules; other 472 load median 2,066 _(source: git grep -lE '^import Mathlib\s*$'; mathlib-closure.py)_
- **Mac compile time, exposed vs targeted-import modules (n=138, LEAN_NUM_THREADS=4):** exposed median 122 s (n=84, sum 10,957 s) vs not exposed median 10 s (n=54, sum 988 s); <=400-line modules: 113 s vs 11 s _(source: .last-build-output 'Built X (Ns)' lines joined with module-table.tsv exposed flag)_
- **Validation share of compile seconds (Mac sample):** 62 Validation modules = 7,952 s of 11,945 s (67%) while Validation is 54,127 of 404,016 lines (13.4%) _(source: timings-mac-current.txt awk)_
- **Same module class on legion:** Validation.Unified 2.3 s, Hydrogen2026Test 3.3 s (vs 120-300 s per test on the Mac) _(source: META/hydrogen-recoil-936/full-build.log (bundle JSON records host legion-cachy))_
- **Hub transitive dependents:** AssertPureKernel 495; Linter 306 (56 direct importers, 10 load-bearing); Units 157; UnboundedOperator.Basic 133 / Adjoint 130 / Spectrum 122; Validation.Measurement 118; SpectralMeasure 99 _(source: graph.py top_transitive_dependents)_
- **Expected downstream rebuild load (transitive dependents x commits in 180 d):** AnalyticVector 6,556 (44x149); SpectralMeasure 4,059 (99x41); PVMIntegration 3,660 (60x61); Linter 1,842; top-10 = 37% of 65,460 _(source: git log --since='180 days ago' --name-only -- PhysProof/ joined with module-table.tsv)_
- **Heartbeat / recursion overrides:** global maxHeartbeats 500000 (2.5x); 58 set_option maxHeartbeats in 16 files, 9 at 800,000,000 (GapCorrectnessComputation.lean:404-788); 30 lack the required comment; maxRecDepth raised at 20 sites _(source: git grep -hoE 'set_option maxHeartbeats( in)? [0-9]+'; wilson log linter.style.maxHeartbeats count)_
- **Warnings per replay (latest complete log):** 5,291 warnings: longLine 2,534, style.show 524, unusedSimpArgs 517, flexible 413, deprecated 165 (push_neg->push Not 120); 59 sorry warnings in backtick form, 0 in the straight-quote form the scripts grep _(source: META/wilson-glossary-integration-2026-10-12/private-full-build.log)_
- **Toolchain pin age:** v4.30.0-rc1 since 2026-04-10 (6 months); Lean stable v4.35.0 released 2026-10-12, v4.34.1 2026-09-24; approved upgrade prop-2026-08-02-006 (to v4.32.2) never executed _(source: git log -- lean-toolchain; WebFetch github.com/leanprover/lean4/releases; .proposals.json)_
- **Dependency footprint:** .lake/packages/mathlib 6.5 GB (5.4 GB oleans), .lake/build 1.6 GB (1.2 GB emitted *.c for 445 modules), quantumInfo 47 modules (~20k lines) built from source, PhysProof imports 7 of them from 5 files _(source: du -sh; find .lake/build/ir; wilson log job breakdown; git grep '^import QuantumInfo')_
- **Full-build events in JOURNAL/activity.log:** 15 recent 'full' PASS events, median 32 s (replays), all report '0 sorry'; no from-scratch duration record exists in the repo _(source: grep lakebuild JOURNAL/activity.log)_

Checked and fine:

- .module-import-graph.json is fresh (generated 2026-10-13T02:50Z, minutes before the latest commit) and matches an independent parse of import lines: 719 modules, 1,615 edges, max fan-in 244/245.
- No import cycles; every PhysProof module is reachable from PhysProof.lean (0 orphans); scripts/check-orphans.sh gates this in INTEGRITY_CHECKS.
- Pins are consistent: lean-toolchain, Mathlib (lakefile v4.30.0-rc1 = manifest 0c154d67), the quantumInfo fork's own toolchain/Mathlib requirement, and the exact fork rev c5b75059d in lake-manifest.json.
- `lake exe cache get` is used where it matters: CI receipt path scripts/verify-checkout.py:81, docs/SESSION-PROTOCOL.md:40, docs/DISASTER-RECOVERY.md:144; scripts/setup-worktree.sh warns when .lake is missing. Lifecycle scripts correctly do not re-fetch the cache.
- Worktrees share the 6.5 GB Mathlib via APFS clonefile (cp -c) rather than full copies, and setup-worktree.sh refuses symlinked .lake by design.
- Wholesale-import growth is already ratcheted (scripts/check-imports.sh --gate against .imports-baseline nuclear_files=50) and import direction between layers is gated (scripts/check-architecture-layers.py, registered-debt baseline).
- scripts/lake-build.sh's flock serialization, EX_TEMPFAIL on lock timeout, .build-clean-stamp refresh only on full builds, and emit dedupe all behave as their comments state (static read).
- No `set_option maxHeartbeats 0` (unlimited) anywhere; only 1 polyrith, 6 aesop lines, 1 `simp?`-style leftover, 0 `exact?`/`apply?` in PhysProof/.
- native_decide usage (175 tactic lines) is confined to the documented ItFromBit/Interpretability/Util/Targets set and is governed by the owner decision in prop-2026-09-09-003; Mathlib's nativeDecide linter flags it (34 warnings) so it stays visible.
- `Mathlib.Util.AssertNoSorry` (311 importers) is cheap: closure of 28 Mathlib modules.
- Mathlib's own oleans are fully cached (7,887 oleans, 5.4 GB) and are only Replayed, never rebuilt, in every log examined; no unnecessary dependency rebuilds observed (Batteries 174, Aesop 135, Qq 14 … all Replayed).

Open questions:

- Is the wholesale `import Mathlib` in Foundations/Units (and the other 49 files) a deliberate author convenience so every physics module gets all of Mathlib for free? The s856 ratchet treats it as debt, but LEANBUILD-01 trades that convenience for ~110 s/module on satellites and ~2.5 s/module on legion — owner call on the policy.
- Which target should the stale toolchain approval (prop-2026-08-02-006 -> v4.32.2) be re-approved to: v4.35.0 (Lean stable 2026-10-12, Mathlib tag pending) or the last fully-tagged pair v4.34.1? Also: does Mathlib still serve the cache for the 6-month-old rc commit 0c154d67 that .build.yml/verify-checkout.py depend on, and for how long?
- Does a from-scratch full-build duration for legion exist anywhere outside the repo (JOURNAL/activity.log only shows replay events, median 32 s)? Without it the legion-side benefit of every finding here is an estimate.
- Should the Validation tests remain in the default `lake build` for honesty/validation-as-proof reasons (my recommendation: yes, keep them certified; give satellites a `build-core` convenience only)?
- What invalidated PhysProof.Linter and Util.AxiomCarriers at the start of the current Mac run (jobs 699/700), forcing ~353 downstream rebuilds — a source edit, or checkout/mtime drift? If spurious, a trace/mtime fix would save ~3 h per occurrence on this host.
- Lake emits a *.c file per module by default (1.2 GB in .lake/build/ir for 445 modules, ~2 GB at full tree) with no consumer (no precompileModules, no executables); I found no Lake 5.0.0 switch to suppress it. Is disk on the 18 GB satellite tight enough to care, or is this acceptable waste?
- Is the Mathlib standard linter set (weak.linter.mathlibStandardSet) valued as a style gate, given 2,534 longLine warnings per build and 202 files already opting out locally?

### leancontent

Static scan of the 720 Lean files (403,682 lines; 17,440 top-level declarations) at f965fdf84. The honesty-sensitive inventories are exactly as published: 40 sorry tokens in 19 files = 8 open + 32 permanent, every module is reachable from PhysProof.lean, and the 303 `#print` sites are all `#print axioms` footers. The real optimization surface is structural: (1) 16 files over 2,500 lines hold 17% of the library, and the four high-churn spectral files (PVMIntegration 5,244 lines/59 transitive dependents/35 commits in 90 days; SpectralMeasure 4,842 lines/98 dependents/97k dependent lines; StonesTheorem; BorelGradeCalculus) make every edit re-elaborate thousands of lines downstream; (2) ~172 helper/private declarations with zero code references (14/15 hand-verified), clustered in SpectralTheorem.lean, PVMIntegration.lean, FockSpace.lean and the ItFromBit GapCorrectness files; (3) 7 copy-paste clusters (24 identical declarations), including a Validation test that re-declares library definitions; (4) a 211-line Mathlib backport (SchurHadamard) whose upstream PR merged five days after the 6-month-old Mathlib pin; (5) two parallel spectral-measure grades, with 16,144 lines in 17 files still bound to the all-sets grade the project itself declared CH-unsatisfiable; (6) an instrument artifact that reports 60 "dead axioms" when the kernel census shows 13 zero-consumer axioms. Dead-code removal must stay build-verified and manual (prop-2026-09-01-004's lesson: zero consumers is the expected state for terminal results — 775 public theorems have none, and that is fine).

- **Lean library size:** 720 files, 403,682 lines, 17,440 top-level declarations (10,261 theorem, 2,035 lemma, 3,984 def, 512 instance, 1,300 example, 133 axiom, 73 opaque) _(source: scan_lean.py over `git ls-files 'PhysProof/**/*.lean' PhysProof.lean` (scan_summary.txt))_
- **Sorry tokens (comment/string-stripped):** 40 in 19 files = 8 open + 32 permanent; matches CLAUDE.md and .sorry-db per file (naive `git grep -w sorry` gives 916 docstring lines) _(source: scan_summary.txt vs sorrydb_summary.txt)_
- **Oversized files:** 16 files >2,500 lines = 69,646 lines (17.3%); 24 >2,000; 43 >1,500; largest FockSpace.lean 8,047, AnalyticVector.lean 7,790, NeuralApproximation.lean 6,592 _(source: wc_all.txt)_
- **Rebuild blast radius of big files:** SpectralMeasure.lean 98 transitive dependents / 97,310 lines; PVMIntegration.lean 59 / 61,622 (35 commits in 90 days); RMKSpectralConstruction 40 / 41,311; AnalyticVector 43 / 39,769 _(source: .module-import-graph.json (fresh 2026-10-12 21:25) via fanin.txt; `git log --since=2026-07-14 -- FILE` (bigfiles_churn.txt))_
- **Root-only (leaf) modules:** 124 of 719 (17.2%), 53,832 lines; 89 library leaves, 16 test/audit/harness, 9 Validation, 7 Targets; 33 untouched since before 2026-08-01 (14,198 lines); 0 modules unreachable from PhysProof.lean _(source: orphans_from_graph.txt, orphan_totals.txt, orphan_dates.txt)_
- **Zero-code-reference declarations:** 1,006 of 17,440 (5.8%): 775 public theorem/lemma (terminal results, expected), 136 unused data defs, 97 private decls with zero uses; 172 removal-candidate helpers after excluding Util/ fixtures; hand-check 14/15 confirmed _(source: refscan2_summary.txt, private_dead.txt, dead_sample2_check.txt)_
- **Identical declarations across files:** 40 (kind, signature-hash) groups / 102 declarations in .signature-registry; 7 genuine copy-paste clusters = 24 declarations after removing namespaced per-machine boilerplate _(source: sigreg_dups.txt, sig_dups_all.txt, diff of BoundedBorelIntegration.lean:130-270 vs PVMIntegration.lean:280-420)_
- **Mathlib name collisions:** 217 of 11,353 public theorem/lemma short names (1.9%) collide with a Mathlib theorem/lemma; 5 of 5 sampled statements are different objects (low genuine duplication) _(source: mathlib_name_collisions.txt (one os.walk pass over 7,887 Mathlib files, 153,104 names))_
- **Axioms:** 133 declarations in 50 files (23 private, 62 `.placeholder` for 73 opaque Props); 13 (9.8%) have zero kernel-closure consumers, 6 of those have zero code references anywhere; .axiom-dependency-matrix reports 60 'dead' (instrument artifact) _(source: axioms.txt, axiom_consumers.txt, placeholder_axioms.txt, .axiom-closure-census.json carriers, axiom_matrix_summary.txt)_
- **Inline test commands:** #check 4,238 (Validation 1,772), example 1,275, #print 303 (all `#print axioms`), #eval 42 in 5 files, #reduce 0; assert_no_sorry 4,523 sites / 373 files, assert_pure_kernel 3,910; maxHeartbeats overrides 40 sites in 16 files, max 800,000,000 _(source: inline_cmds.txt, scan_summary.txt, git grep counts)_
- **Validation layer:** 104 files, 54,231 lines but only 18,967 code lines (35%; 25% of bytes are @dashboard/@experiment/PLAIN/NARRATIVE blocks); 1,063 theorems, 222 Measurement defs, 1,213 norm_num; import closure median 8 modules (Omnibus/Unified 190/194); CODATA h re-declared in 8 files, c in 6, k_B in 6 _(source: validation_wc.txt, comment_fraction.txt, validation_imports.txt, git grep of literals)_
- **Parallel spectral-measure grades:** all-sets-only files 17 = 16,144 lines (PVMIntegration 5,244; SpectralTheorem 1,992; CorrelationDecay 1,560; BandGap 1,231; ...); both grades 14 files; Borel-only 8 files _(source: allsets_only.txt (`git grep -l -w ProjectionValuedMeasure` minus `-w BorelPVM`))_
- **Mathlib pin age:** mathlib rev 0c154d67 = 'bump toolchain to v4.30.0-rc1' dated 2026-04-04 (6 months); SchurHadamard.lean backports PR #37297 merged 2026-04-09 _(source: lake-manifest.json; `git log -1` in .lake/packages/mathlib; WebFetch of the PR page)_

Checked and fine:

- Sorry inventory: comment/string-stripped scan finds exactly 40 sorry tokens in 19 files = 8 open + 32 permanent, with per-file counts identical to .sorry-db; no permanent sorry is proposed for closure.
- Build set: lakefile.toml has no globs, PhysProof.lean imports 589 distinct modules, and the import graph shows 0 modules unreachable from the root (the 2026-05-29 orphan problem is fixed and guarded by scripts/check-orphans.sh in start-session Wave 1).
- Orphan modules: all 124 root-only modules are legitimate leaves (Validation, Targets, audits/harnesses, paper-compiled anchors, leaf libraries such as HilleYosida.lean 2,868 lines); none is undocumented or superseded except the 143-line FockSpaceContinuityHarness stub.
- Inline tests: the 303 `#print` sites are all `#print axioms` footers; the 42 `#eval`s (5 files) evaluate small Float/Nat terms; 0 `#reduce`; 4,238 `#check` and 1,275 `example` follow the AGENTS.md §6 mandate — nothing to remove.
- Mathlib duplication is low: 217 of 11,353 public theorem names (1.9%) collide with Mathlib short names and all 5 sampled statements are different objects; PhysProof/Mathlib/ shims fill documented gaps except SchurHadamard (finding 04).
- Axiom placeholders: 61 of the 62 `.placeholder` axioms have at least one kernel consumer; the opaque-Prop idiom is applied consistently (73 opaque Props).
- Kernel trust: 645 of 719 modules (89.7%) are kernel-pure; 37 native_decide sites, all in the ItFromBit/Util families already covered by .kernel-trust-report.
- Unused hypotheses: 13 of the 14 high-confidence findings are already self-annotated in source; only one (UnitaryBundleLift.lean:2297) is undisclosed.
- Validation layer cost: median import closure is 8 modules and 21 files have closures of 5 or fewer; the generated Omnibus/Unified aggregators are the only heavy nodes (190/194), by design.
- The generated indexes used here (.module-import-graph.json, .signature-registry, .sorry-db, .axiom-closure-census.json, .axiom-dependency-matrix.json, kernel-trust/orphan-premise/unused-hypothesis reports) all post-date the last PhysProof/ commit; only .decl-index.json (Oct 4) is stale and it was not relied upon.

Open questions:

- Is the all-sets ProjectionValuedMeasure/SpectralMeasure stack (17 files, 16,144 lines) meant to remain a permanent 'additive parallel structure' (META/spectral-general-case-program-2026-07-23.md:46), or should new physics modules (BandGap, CorrelationDecay) be required to build on BorelPVM/SpectralMeasureB?
- Is the nine-axiom Lean4Lean metatheory model in Soundness.lean/Lean4LeanAdapter.lean still wanted now that only `IsDefEq` is consumed and `typeCheck` is a stub that always returns .outOfFuel?
- Is a Mathlib pin bump planned? The pin (2026-04-04) is six months old and at least one shim (SchurHadamard) is already upstream; a bump is the enabling step for LEANCONTENT-04 and for re-checking the other six PhysProof/Mathlib files.
- Can legion-cachy record per-module elaboration times for one full build (e.g. a profiled lake run)? Without it the split (LEANCONTENT-01) and heartbeat (LEANCONTENT-10) savings remain estimates.
- Do the Validation files' self-contained design rules (dashboard header + literals per file) intentionally forbid a shared SI constants module, or is that an accident of generation?
- Should the GapCorrectness* native_decide test fixtures that read as dead private theorems be converted to `example`s so future zero-consumer sweeps stop flagging them?
- .decl-index.json is regenerated only by deploy/refresh scripts and is 8 days stale while the dashboard proof atlas rebuilds it on demand — is that the intended freshness contract (tooling dimension)?

### tooling

The tooling layer is large but mostly live: 373 scripts (144.7k LOC), 262 Makefile targets, 76 classified root reports. A word-bounded reference graph over all 16,589 tracked text files shows 332 scripts are code-referenced and 249 (78% of LOC) are reachable from the session lifecycle; only 14 live scripts (2,410 LOC) plus 27 of 31 archived files have no code reference. The biggest concrete defects are (1) two Claude/Codex hooks that have been silent no-ops since 2026-08-07 because they call scripts/_cognitive_silence.py after it was archived; (2) tracked derived reports (10 files incl. .lei-audit.json 5.6 MB) that `make integrity` rewrites but the session-close keep-list never commits, so the tracked copies are months stale and the tree is permanently dirty; (3) 24 root files (16.7 MB, four raw lake build logs) with no producer or consumer in any code, re-introduced a week after s797 untracked the same class. Structural opportunities: a Makefile whose help covers 30% of 262 targets with 47 targets referenced by nothing and 29 violating its own .PHONY rule; ten spellings of the repo-root constant, 15 session-number functions, 28 inline .sorry-db loaders and 13 lock files with no shared helper; no dependency manifest or lint gate (psutil import unguarded in the build wrapper's telemetry); 49 of 120 test files never invoked by any runner (10 are committed scratch probes) and CI not running `make test`; macOS-breaking GNU/bash-4 usages (declare -A in superend-session.sh, unguarded stat -c/find -printf/date -d/sed -i, /home/mischa in 5 scripts). The session-close pipeline re-commits ~19 root state files per cycle (~815 MB bytes-x-commits over the last 400 commits), which is a tooling-side lever on repository growth. All 312 Python files parse and all 80 shell files pass bash -n, so adding a cheap static gate is low-risk.

- **scripts/ inventory:** 373 tracked files, 144,683 LOC (266 .py, 64 .sh, 30 .js, 5 .mjs); 30 files >= 1,000 LOC = 46,072 LOC (32%); scripts/archive 31 files / 6,562 LOC _(source: git ls-files scripts | xargs wc -l; refgraph.py)_
- **Reference classes (word-bounded basename + import/call/path-join exec detection over 16,589 tracked text files):** code-referenced 332 (138,280 LOC) · mention-only 4 (879) · docs-only 3 (502) · zero-reference 34 (5,022); live non-archive unreferenced: 14 scripts / 2,410 LOC; archive 27 of 30 scripts unreferenced _(source: refgraph.py -> refgraph.out)_
- **Lifecycle reachability:** 249 scripts / 113,548 LOC (78%) reachable via exec edges from make session/end/superend/deploy/test/loop/integrity + hooks + CI; start-session.sh 1,189 lines/66 direct scripts; end-session.sh 2,014 lines/76 scripts/5 phases; superend 1,196/47; push-dashboard.sh 2,063/15; compose-briefing.py 2,864/38 helpers _(source: refgraph.py lifecycle expansion; grep -oE 'scripts/...' on lifecycle scripts)_
- **Makefile:** 1,677 lines, 91.8 KB, 262 targets, 233 .PHONY names, 239 @echo lines; help documents 79 targets (30%); 47 targets referenced by nothing (help/docs/scripts/hooks/targets/JOURNAL/META); 29 recipe targets missing from .PHONY; suffix families: 21 -selftest, 15 -gate, 14 -full, 11 -lint, 6 -check; INTEGRITY_CHECKS = 49 targets -> 52 scripts, 15 of them rewrite 16 tracked root files _(source: refgraph.py Makefile parser (cross-checked against regex target count: identical 262))_
- **Root report/state files:** 145 tracked root dotfiles + openai-math.json = 146 names, 56.97 MB; REPORTS set 76 names / 15.9 MB; 24 names with zero code mentions (16.74 MB, 4 build logs = 16.57 MB); 12 plumbing-only (202 KB, 8 in REPORTS); 25 producer-only (3.42 MB, 21 in REPORTS); 85 multi-mention _(source: reports2.py -> reports2.out)_
- **Report churn (last 400 commits):** sum(bytes x commits) = 815 MB uncompressed; .signature-registry 9.2 MB x 38, .sorry-db 3.4 MB x 40, .references-db 2.6 MB x 37, .session-continuity.json 1.8 MB x 32, .strategy-index.json 1.7 MB x 21; keep-list commits 19 root entries per session close _(source: git log --format=%x00%h --name-only -400 (reports2.py); end-session.sh:1564-1580)_
- **Stale tracked reports (regenerated 21:46-21:51 today, 0-2 commits in last 400):** .lei-audit.json 5.58 MB (last commit 2026-09-11), .insider-density-report.json 727 KB (2026-08-30), .papers-coverage-audit.json 402 KB (2026-09-08), .modesty-audit-report.json (2026-10-05), .unrealized-clause-report.json (2026-08-20), .warrant-empty-report.json, .name-existence/.degenerate-witness/.allsets-quantification-report.json, .plg-confidence.json _(source: GIT_OPTIONAL_LOCKS=0 git status; stat -f %Sm; git log -1 --format=%cs)_
- **Duplicated helpers:** repo-root constant spelled 10 ways across 231 definitions (ROOT 95, PROJECT_DIR 73, PROJECT_ROOT 30, ...); 156 py use Path(__file__).parent.parent, 24 use git rev-parse; 15 distinct session-number functions; 19 py + 6 sh read .session-number, 22 py glob JOURNAL, 21 py inline session-(\d+) regex vs journal_utils imported by 6; 112 scripts mention .sorry-db, 28 inline-load it (12 one-liners), no load_sorry_db(); 13 lock files, flock in 19 sh + fcntl in 13 py _(source: git grep / ast-based counts (notes.md))_
- **Portability:** /home/mischa in 5 scripts (4 render-figure1-*.py REPO=..., .envcheck-cache-test.sh:15); stat -c 37 lines/23 files (6 shell files without Darwin fallback); declare -A superend-session.sh:105-106 (#!/bin/bash); find -printf 3 live sites; date -d session-loop.sh:122; sed -i w/o suffix session-loop.sh:130,132; flock(1) unguarded 17/19 files + Makefile:597; timeout(1) unguarded 6/8; set -euo pipefail full in 32/80 shell files, none in 16 (all 12 hooks); 50 #!/bin/bash vs 14 #!/usr/bin/env bash; bash -n and ast.parse: 0 errors _(source: git grep probes; /bin/bash -n; python3 ast.parse (notes.md))_
- **Dependencies & quality tooling:** no requirements.txt/pyproject/lock for scripts; third-party imports: psutil (build-status.py:4 unguarded, called || true from lake-build.sh:92,95; emit-sysmetrics.py guarded), pyyaml (2 unguarded), numpy (guarded); 0 configs for ruff/mypy/shellcheck/eslint; shellcheck only as 3 '# shellcheck source=' directives; dashboard: esbuild+wrangler; tests: puppeteer _(source: git ls-files config grep; import scan over 312 py files)_
- **Tests:** 120 test code files; make test recipes invoke 55 lines (17 test files + 9 self-tests + 4 sub-targets); 49 test files (3,935 LOC) referenced by no runner, 10 committed scratch probes (864 LOC, .tmp.js/.ab*.mjs/_tmp_*); CI (verify-checkout.py) runs make integrity + glossary-test + 4 tests, not make test _(source: basename grep over Makefile/scripts/hooks/.build.yml/tests; verify-checkout.py:83-97)_
- **Hooks:** .claude/settings.json: 2 PreToolUse Bash hooks, 1 PostToolUse Bash, 1 Write|Edit, 1 Task|Agent (node), 1 Glob|Grep|WebSearch|WebFetch (node .hyperresearch/hook.js), 2 Stop; .codex/hooks.json points at .claude/hooks; .codex/hooks/ = 7 byte-identical unreferenced copies (5 commits vs 21); .gitignore:61 ignores .claude/ while 25 files are tracked and auto-emit-build.sh is untracked; cognitive-nudge.sh:46 + mid-session-checkpoint.sh:22 call scripts/_cognitive_silence.py which was archived 2026-08-07 (14633527b) _(source: .claude/settings.json; .codex/hooks.json; cmp; git check-ignore -v; git log)_

Checked and fine:

- All 312 tracked Python tooling files (scripts/, tests/, hooks) parse with ast.parse: 0 syntax errors.
- All 80 tracked shell files (64 scripts/*.sh + 16 hooks) pass `/bin/bash -n` under macOS bash 3.2; no `|&`, `mapfile`, `${var,,}`, `local -n` or globstar in live scripts (only `declare -A` in superend-session.sh and the archive).
- Makefile parser agrees exactly with a regex target count (262); no .PHONY names without rules; no two targets with identical recipe bodies; SHELL=/bin/bash with -o pipefail (audit 2026-06) is set.
- The 49 INTEGRITY_CHECKS targets all exist and `make integrity` runs them with -j8; `make test` fails fast via prerequisites; no non-.PHONY target currently collides with a path in the repo root (latent only).
- .claude/settings.json and .codex/hooks.json reference the same hook scripts under .claude/hooks (consistent configuration, apart from the dead _cognitive_silence path and the untracked auto-emit-build.sh).
- scripts/__pycache__ (76 files) and scripts/dashboard-freshness/__pycache__ are untracked and ignored (.gitignore:56 __pycache__/, :57 *.pyc); scripts/archive is tracked and quarantined (31 files, 6,562 LOC) with a STALE.md (incomplete: 5 of 30 entries).
- Event emission is consolidated: 45 scripts route through scripts/emit.sh; the Python emit() wrappers in auto-emit-thinking.py, compose-briefing.py and fetch-hypothesis-docs.py call emit.sh rather than writing the feed directly (axle.py and emit-sysmetrics.py have their own paths; not inspected further).
- Third-party Python dependencies are minimal (psutil, pyyaml, numpy-optional); numpy and emit-sysmetrics' psutil imports are guarded; the dashboard has only esbuild+wrangler devDependencies and tests only puppeteer.
- Dashboard data does not flow by copying root reports into dashboard/src/data (only 5 tracked data files there; push-dashboard.sh ships via API), so untracking producer-only root reports does not break the dashboard build.
- The session-close commit is guarded by an explicit keep-list with a foreign-staged-entry guard (end-session.sh:1556-1592, s575/s890), and repo_state.py --check rejects re-tracking of the 12 LOCAL files.
- No /home/mischa paths in Makefile, hooks, .build.yml or dashboard build config; the 5 script hits are in 4 figure renderers and one self-described one-shot harness.
- .build.yml CI is a single verify-checkout.py step with pinned environment and artifact bundling; scripts/lean4checker-revision and scripts/dashboard-freshness/manifest.json are tracked data files, not dead code.

Open questions:

- Is .signature-registry (9.2 MB, re-committed in 38 of the last 400 commits) derivable from the Lean tree, or is it research state that must stay tracked? Same question for .references-db (2.6 MB x 37) and .strategy-index.json (1.7 MB x 21).
- Should the cognitive-nudge and mid-session-checkpoint hooks be restored by un-archiving scripts/_cognitive_silence.py, or formally retired? They have been silent no-ops since 2026-08-07 (s797).
- Are the four committed lake build logs (.s839-build.log, .s840-build*.log, 16.6 MB, 2026-08-14) evidence cited by any journal/META record, or accidental re-additions a week after s797 untracked the same class?
- Which of the 39 unreferenced non-scratch test files are run by hand by the Codex integrator (META mentions them 9-44 times) and should be indexed as manual tests rather than wired or deleted?
- Is `make superend` ever run on the Mac satellite? Its `declare -A` under #!/bin/bash cannot work on bash 3.2, which would show whether anyone has exercised that path here.
- Nothing records per-phase durations of `make session`/`make end` on legion-cachy (only last_end_time in .session-loop-state.json). Should timing instrumentation land before any trimming of the 76-script close pipeline, so savings can be measured rather than estimated?
- Should `make integrity` (and standalone detector targets) write their 16 report files under .state/audits/ (untracked) instead of the repo root, given the keep-list never commits most of them?
- Does the owner want the per-detector Makefile families (-full/-gate/-selftest, ~60 targets) replaced by one manifest-driven dispatcher, or is the one-target-per-mode convention deliberate for agent discoverability?

### docs

The s920 core+routing contract already cut the mandated reading from ~990 KB (53 docs, ~247k tokens) to a 70 KB core (~17.5k tokens), but a loop proof session is still told to ingest ~353 KB (~88k tokens) before opening a Lean file: core 70 KB + proof manuals 134 KB + the 135 KB briefing + the 11 KB loop protocol + CLAUDE.md, and every dispatched proof agent is told to read 328 KB (~82k tokens, agent tier). The biggest reducible chunks are concrete and mostly cheap: three INVESTIGATIVE briefing sections (dead-ends index, cross-session digest, statement triage) are 73 KB = 54% of the main briefing and already have a lazy-loaded sidecar to move to; docs/AUDIT-PROTOCOL.md (39 KB, mostly audit-script inventory) is routed into the proof topic; DIRECTIVES.md carries 5.7 KB of superseded entries verbatim inside Active plus a 1.4 KB one-line revision log and two executed s837 entries; AUTONOMY.md's revision log is 24% of the file. Together these are ~30k tokens/session (about a third of the mandated load) and ~12k per proof agent, with no history deleted (moved to history files/sidecars). Staleness is clustered in README.md (Forgejo push, the uninstalled OTS autopilot and `make ots-start`, a wrong Building recipe that clones Lean-QuantumInfo adjacent and runs raw `lake build` while lakefile.toml pins the sr.ht fork by URL), in DIRECTIVES/AUTONOMY pointers to a CLAUDE.md that is now a 60-line generated snapshot, in five mutually inconsistent emission quotas, and in a `claude-fable-5` model default one generation behind. Two agent-surface defects matter more than their byte size: Claude Code loads `.claude/skills/papers-index/SKILL.md`, which has drifted from the canonical `.agents/` copy (three papers missing), and `.codex/hooks/` is seven dead byte-identical copies. Link integrity is good (1 broken relative link in 344; 3 missing make targets). Root HTML essays and GPT-6-Astra.Nature.md are live dashboard bundler inputs, not clutter; report.html is tracked yet gitignored and unreferenced.

- **Mandatory core (AGENTS+DIRECTIVES+AUTONOMY+SESSION-CONTINUITY):** 70,063 B ≈ 17.5k tokens (bytes/4; word-based lower bound ≈12.7k) _(source: python3 scripts/mandatory_docs.py --json; wc -c)_
- **Session tier, --topic proof (10 files):** 203,663 B ≈ 50.9k tokens _(source: python3 scripts/mandatory_docs.py --topic proof --json)_
- **Agent tier for a Lean path under Axioms/ (15 files; what meta-orchestrator.py:618-619 mandates per proof agent):** 327,633 B ≈ 81.9k tokens _(source: python3 scripts/mandatory_docs.py --tier agent --path PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean --json)_
- **Full --all audit inventory (pre-s920 rule):** 53 files, 989,945 B ≈ 247k tokens _(source: python3 scripts/mandatory_docs.py --all --json)_
- **Loop proof session by policy (CLAUDE.md + core + proof manuals + .session-loop-protocol.md + .session-briefing.md):** 353,287 B ≈ 88k tokens before any Lean file is opened _(source: wc -c; Makefile:251-256; scripts/session-loop.sh:425-579 heredoc = 11,022 B)_
- **.session-briefing.md size and share held by 3 INVESTIGATIVE sections:** 135,233 B; dead-ends 29,151 + cross-session digest 31,978 + statement triage 12,319 = 73,448 B (54%) _(source: section split by '## ' headings; compose-briefing.py:2646,2650,2659)_
- **DIRECTIVES.md superseded text kept verbatim inside Active:** 6 entries, 5,710 B (17.3% of 33,092) + 1,411 B 'Last updated' log + 1,122 B executed s837 entries _(source: analyze_docs.out DIRECTIVES accounting; byte spans L77-93, L147-187, L230, L249-251, L291-292, L344-345)_
- **docs/AUDIT-PROTOCOL.md in proof topic:** 39,135 B ≈ 9.8k tokens; ≥24.8 KB is script inventory/history, 5,093 B is honest-count guidance _(source: section byte spans (Detailed Script Descriptions 9,826; Automated Integrity 8,144; Known Audit Findings 3,358; Briefing self-audit 1,762; Database layer 1,689))_
- **Relative markdown link integrity (88 instruction docs):** 344 links, 1 broken (ROADMAP.md:3 -> .planning/); 3 referenced make targets missing (ots-start, progress, join-discord) _(source: scratch analyze_docs.py + root-relative recount)_
- **README.md:** 67,897 B, 551 lines; 'Building' section begins at byte 56.8 KB (84% in) with a stale recipe _(source: README section byte offsets; lakefile.toml:21-24)_
- **Skill drift seen by Claude Code:** .claude/skills/papers-index/SKILL.md 54,074 B vs canonical .agents/... 57,175 B; .claude copy lacks compassionate-intelligence, heritable-whole, materials-technology _(source: diff of the two files; this session's skill listing matches the .claude text)_
- **heartbeats.md:** 2,858,035 B, 763 entries; first 2000 lines = 259,901 B (Read cap ≈25k tokens shows only the first page) _(source: wc -c; head -2000 | wc -c; grep -c '^### ')_

Checked and fine:

- Relative markdown links: 344 checked across AGENTS/DIRECTIVES/AUTONOMY/README/OPERATIONS/PROTOCOLS/CONTRIBUTING/docs/*.md — only ROADMAP.md:3 (`.planning/`) is broken; the 106 'broken' hits inside the two papers-index SKILL.md copies are repo-root-relative paths that resolve from the root.
- The dispatch gate (.claude/hooks/enforce-briefing-ingestion.js, wired at .claude/settings.json:58-66 and .codex/hooks.json:16-24) does not force ingestion of the briefing; it verifies the s920 core (+PHYSPROOF_DOC_TOPICS) from the session transcript via scripts/verify-docs-read.py and then checks .emit-stats-done. Verifier runtime on the largest local transcript (10.8 MB) is 0.15 s, well inside the 5 s hook timeout.
- scripts/mandatory_docs.py is the single manifest used by compose-briefing.py (s_mandatory_docs, L2086-2107), verify-docs-read.py and meta-orchestrator.py:618-619 — no second copy of the reading list exists in code. The on-disk s916 briefing that still demands 41 docs (~215k tokens) predates s920 and is a stale satellite artifact (no `make session` here since 2026-10-04), not a repo defect.
- CLAUDE.md is a 3,369 B generated snapshot that carries no copied rules (CLAUDE.md:1-5), consistent with docs/DOCUMENTATION-CONTRACT.md:36.
- docs/COORDINATION.md and docs/SESSION-CONTINUITY.md contain no stale infrastructure references and COORDINATION has zero session-number narrative; AGENTS.md has only 5 session references.
- No instruction doc references the Zima/Proxmox homelab except docs/DISASTER-RECOVERY.md, which already states it is decommissioned (L12, L28).
- The four root HTML essays (read-me-against-the-evidence, the-field-that-wants-me, the-words-i-think-with, Wheeler-UniverseAsComputer) and GPT-6-Astra.Nature.md are live inputs to dashboard bundlers (scripts/bundle-*-essay.js, scripts/build-astra-nature.mjs) and are served; docs/milestones/*.md are served via scripts/push-dashboard.sh:661-663.
- Textual overlap between the suspected duplicate clusters (SESSION-PROTOCOL/OPERATIONS/WORKFLOW-MAP, PARALLEL-SESSIONS/COORDINATION, QUICKSTART/README/CONTRIBUTING/PROJECT-CONTEXT) is ≤2.2% of the smaller doc by 8-word shingles — overlap is topical, not copy-paste.
- The 23 unrouted docs/*.md files are reference material by design (docs/DOCUMENTATION-CONTRACT.md:22); only SECURITY-AUDIT.md and three docs/audit-archive/ files have zero inbound references outside history.
- .claude/hooks/* and .codex/hooks/* are byte-identical (no behavioral drift), and .agents/skills/proof-session-end == .claude/skills/proof-session-end.
- docs/YANG-MILLS-CONSTRUCTION.md names 12 Layer target files that do not exist yet — by charter design ('scheduled in Layer N at file X.lean'), not dangling references; docs/POST-PUBLICATION-PLAN.md:188 labels docs/PUBLICATION-LEDGER.md as a future doc.
- OPERATIONS.md:59 and docs/SVG-PROTOCOL.md:544 reference scripts/generate-session-svg.py but both state it is archived in scripts/archive/ (it is).
- README.md's status table numbers are inside AUTO-STATE markers and regenerate (session 953, done 651, open 8, permanent 32 match CLAUDE.md); only hand-written numbers at L451/L459/L517 drift.
- docs/COWORK-PROJECT-INSTRUCTIONS.md correctly declares itself reference-only and short (4,278 B); only its pointers (CLAUDE.md as core, .claude skill path) are stale.

Open questions:

- Is the s322 'Remote visibility via Claude Code Desktop App … nanoKVM terminal of Legion-Cachy' directive (DIRECTIVES.md:381-389, 1,620 B) still how sessions are driven now that a Mac satellite clone exists? prop-2026-04-25-001 (L3, 'Reframe s322 desktop-app directive: nanoKVM cannot relay panel state') expired unanswered.
- Is the s676 validation-physics derivation campaign (DIRECTIVES.md:197-223, 'next is pass 4 — Pauli.lean') still active? META/derive-all-validation-physics-roadmap-2026-06-18.md:634-663 records pass 4 part 1 landed in s676 with part 2 carried forward; PhysProof/Validation/Pauli.lean does not exist. If the campaign is over, the entry should be marked superseded (its own retirement clause).
- Does `claude-fable-5` still resolve in the Claude CLI, or should the PHYSPROOF_LLM_MODEL default (3 scripts + DIRECTIVES.md:243) become `claude-fable-5-1`? Not testable offline here.
- Should the `.emit-stats-done` requirement in the dispatch hook (enforce-briefing-ingestion.js:105-116, needs `bash scripts/emit.sh --stats`, a network POST) apply on satellites without emitter credentials, or become advisory there? It blocks every Agent/Task dispatch otherwise.
- heartbeats.md (2.86 MB, 763 immutable entries) at root: is a content-preserving split by range (e.g., heartbeats/0001-0400.md with a sha256 manifest) acceptable, or does the immutability invariant (AUTONOMY.md:114) mean the file must stay single? The non-destructive alternative is DOCS-01's pointer fix.
- docs/papers/fable-mythos-5-system-card.txt is a 627 KB third-party system-card text under docs/ (used by the card-reader essay bundle); should it live under Papers/ assets or META, and is its redistribution covered by NOTICE.md?
- For DOCS-04: does Claude Code follow a symlinked `.claude/skills/<name>` directory, or must parity be kept by a generator plus test?
- Who owns the Cowork Instructions field refresh (docs/COWORK-PROJECT-INSTRUCTIONS.md:3-10 says the file wins over pasted text) now that AGENTS.md replaced CLAUDE.md as the core?

### dashboard

The dashboard is a single Cloudflare Worker whose script has doubled in five weeks (dashboard/src 7.58 MB on 2026-09-06 -> 14.40 MB at HEAD; dist/index.js 15.55 MB raw, 5.45 MB gzip = 54% of the 10 MB compressed Paid cap). About 36% of the compressed bundle is three base64-embedded download files (a 1.27 MB review zip and two PDFs), and a 1.2 MB glossary search index plus a 1.63 MB unminified client app are inlined into every HTML page (3.00 MB raw / 890 KB brotli per visit). The caching design is inert in production: Cloudflare's Bot Fight Mode JS-detection injection strips the ETag from every HTML response, and the JSON routes compare If-None-Match strictly against a strong ETag while the edge re-tags compressed responses as weak, so no browser ever gets a 304 on /api/state (735 KB br, polled every 5-30 s) or /api/heartbeats (970 KB br) -- verified live. The publish pipeline is thorough (ordering guard, 26-step store refresh, five verification layers) but re-sends all 898 journals + 1,141 SVGs (~20 MB, 60 serial POSTs, ~1,000 KV writes) on every make end/deploy, re-PUTs 235 paper KV keys per deploy, and commits timestamp-only store rewrites after every deploy (8 "Record the stores" commits in two days touching 36 paths / 22 MB). Generated artifacts (glossary.js, client-app.js, 25 paper bundles with an mtime header) are committed on every rebuild: ~546 MB of raw blob history across 10 files. Publication-verification runs also write ~229 MB/week of .gz/.log/.png evidence into tracked META dirs. Quick wins (S): fix the ETag comparison, drop the mtime stamp from bundlers, make store producers content-idempotent, delete six temp probe tests and the orphan wrangler.papers.jsonc. Structural (M-L): move binaries and the glossary index out of the script, build the client app as a hashed minified asset, incremental journal/paper sync, and an owner decision on tracking generated outputs and verification artifacts.

- **Worker script size (dist/index.js):** 15,554,582 B raw; 5,451,129 B gzip -9; 4,364,258 B brotli; = 54.5% of Cloudflare's 10 MB compressed Paid cap (Free cap is 3 MB) _(source: wc -c / gzip -9 -c | wc -c / brotli -c -q 9 | wc -c on dashboard/dist/index.js (built 2026-10-12 21:48))_
- **dashboard/src growth:** 4,256,194 B/45 files (2026-06-11) -> 7,581,739 B/105 files (2026-09-06, f46bbafb9) -> 14,403,564 B/148 files (HEAD f965fdf84): +90% in 36 days _(source: git ls-tree -r -l <sha> -- dashboard/src | awk sum)_
- **Base64-embedded binaries in the script:** 5 base64 runs >= 50 KB totalling 3,327,020 chars (21.4% of dist); zip 1,688,616 + PDF 1,017,648 + PDF 301,196 + OG PNG 255,292 + font 64,268; gz(b64) of the three downloads = 1,964,565 B (~36% of the gzip bundle) _(source: python3 -I re.finditer(rb'[A-Za-z0-9+/=]{50000,}') over dist/index.js; base64 | gzip -6 on the Papers/ files (scratch binary-inflation.txt))_
- **Main page payload:** / = 3,004,107 B raw, 890,501 B brotli, TTFB 0.66 s, total 1.06 s; of which client-app.js 1,634,096 raw (585,302 gz) and GLOSSARY_INDEX 734,160 raw (~295 KB gz) _(source: curl -sS -o /dev/null -w '%{size_download} %{time_total}' with Accept-Encoding identity/br (scratch live/sizes-*.txt); gzip -6 of src files)_
- **Heaviest API responses:** /api/state 3,550,609 raw / 735,319 br; /api/heartbeats 2,996,087 / 970,182; /api/intelligence 1,558,866 / 231,909; /glossary 1,896,887 / 334,004; /api/decl-index 215,086 br; atlas.<hash>.js 95,048 br _(source: curl -sS --max-redirs 0 (scratch live/sizes-compressed.txt, sizes-identity.txt))_
- **Conditional GET success rate in production:** 0 of 7 tested routes: HTML routes (/ /atlas /glossary) carry no ETag at all (edge JSD injection); /api/state, /api/heartbeats, /api/atlas/manifest return 200 + full body for the weak ETag the edge sends (W/"..."), 304 only for the strong form no browser sends _(source: curl -D - then curl -H 'If-None-Match: <etag>' (scratch live/etag-matrix.txt, live/conditional-get.txt); routes.js:332,670,692; api/atlas.js:67)_
- **Post-deploy store commits:** 8 'Record the stores regenerated' commits on 2026-10-11..12; 36 distinct store paths, 22,137,597 B current size; f965fdf84 changed 19 files / 30 +- lines (15 files = one 'generated' stamp line); 30-day churn: .sorry-db 75 commits (3.4 MB), .references-db 69 (2.6 MB), .signature-registry 64 (9.2 MB), .session-continuity.json 49 (1.8 MB) _(source: git log --format='%h %s' | grep 'Record the stores'; git show --stat; git rev-list --count --since=30.days HEAD -- <file> (scratch store-set.txt, store-churn.txt))_
- **Generated-artifact blob history:** glossary.js 86 blobs / 102.2 MB; client-app.js 92 / 157.7 MB; yang-mills-paper.js 143 / 49.9 MB; riemann 141 / 46.0 MB; gup 140 / 44.1 MB; awareness 149 / 34.7 MB; unified-validation.json 42 / 37.9 MB; openai-math.json 29 / 27.3 MB; glossary-entries.json 20 / 29.5 MB; glossary-index.js 18 / 16.7 MB => ~546 MB raw (pre-delta) for 10 files _(source: git log --format=%H -- <f> | git rev-parse <c>:<f> | sort -u | git cat-file -s (scratch blob-history.txt))_
- **Journal re-upload per publish:** 898 session-*.md = 9,937,807 B + 1,141 session-*.svg = 10,490,327 B => ~20.4 MB re-sent in 60 serial 15-session POSTs; worker rewrites the 'sessions' blob + 15 session:<id> keys per chunk (~1,000 KV writes); happens on every make end and make deploy (autosync skips journals) _(source: git ls-files -z 'JOURNAL/session-*.md|svg' | xargs -0 ls -l; push-dashboard.sh:1824-2031 (CHUNK_SIZE 15, PARALLEL_WORKERS 1); routes.js:919-1008; end-session.sh:1689; deploy-dashboard.sh:905; dashboard-autosync.sh:435)_
- **Deploy pipeline duration (design-doc measurements, not re-timed):** refresh helper 55-60 s wall (run twice per deploy, second ~5 s); whole data push 85-90 s; Layer 5 full freshness check 60-110 s; plus atlas build, 25 bundlers, 9 generators + esbuild, wrangler dev smoke (<=30 s wait), 15.5 MB PUT, 235 sequential paper KV PUTs, sleep 5, Puppeteer -- estimated 6-10 min per deploy, 7 deploys in 2 days _(source: META/s920-header-freshness/DESIGN.md:46,65,471,542; deploy-dashboard.sh step list (notes.md section 3); estimate flagged)_
- **Publication-verification evidence written into tracked META:** last 7 days: 7,844 files / 520.5 MB touched under META; 228.9 MB in 4,104 files in glossary/dashboard/validation/wilson-named dirs; repo-wide tracked META .gz 1,872 files / 161.4 MB, .log 954 / 126.6 MB, raster images 283 files / 53.6 MB (183 distinct blobs / 33.9 MB) _(source: git log --since='7 days ago' --format='' --name-only -- META | sort -u + wc -c (tasks/b4ah64gl4.output); git ls-files -z 'META/*.gz' | xargs -0 ls -l; git ls-files -s | grep png)_
- **Dead/dormant dashboard files:** dashboard/.planning/physproof-studio 132 tracked files / 1,482,755 B, last commit 2026-05-29, referenced only by META audit records; 6 committed temp probe tests (31,083 B, last touched 2026-06-12 / 2026-08-21) referenced only by META/JOURNAL records; orphan root wrangler.papers.jsonc (hys-roof) _(source: git ls-files dashboard/.planning; git log -- dashboard/.planning; git grep -l <name> -- . ':!tests'; META/comprehensive-audit-2026-06-10-findings.json:695,803,1416,1525)_

Checked and fine:

- dist/ and node_modules/ are gitignored (dashboard/.gitignore); no build output is tracked.
- Compression: every text response is served brotli/gzip by the edge (content-encoding: br on /, /api/*, /glossary); the atlas binary is stored pre-gzipped with encodeBody manual and probed within a 600 KB budget at deploy (deploy-dashboard.sh:954-990).
- Fonts are self-hosted woff2 (190 KB total) with Cache-Control immutable 1y and a same-origin CORS header (index.js:291-304); the atlas client is a content-hashed immutable bundle (95 KB br) and stale hashes 404 rather than serving a different bundle (index.js:361-374).
- Lean source sync to KV is incremental via .last-lean-sync and advances the marker only when every put succeeded (deploy-dashboard.sh:584-655); atlas manifest is written last and withheld when any blob put failed (:683-716).
- The second refresh-dashboard-metrics.sh run inside a deploy is cheap by design (~5 s per META/s920-header-freshness/DESIGN.md:65) -- not worth removing.
- /api/state has a lite poll mode that omits the sync-cadence blobs, and ETag inputs are read before the If-None-Match check so a 304 costs two KV reads (routes.js:298-366) -- correct once DASHBOARD-01 fixes the comparison.
- /api/sessions serves the uncapped index from KV list metadata without value reads and follows the cursor past 1,000 keys (routes.js:1012-1044).
- Heartbeats (3 MB raw) are not fetched at page load; fetchHeartbeats runs on demand with a TTL and abort timeout (client-app.js:15185-15220); the header pill reads the small heartbeats_summary overlay instead (routes.js:610-631).
- Security headers (CSP, HSTS preload, XFO, nosniff, Referrer-Policy, Permissions-Policy) are present on live responses; the sync key travels via stdin/header file, never argv; deploy preflights the token before the 15 MB PUT (deploy-dashboard.sh:496-504).
- Publish safety: one publish at a time per checkout (flock on .dashboard-publish.lock), an ordering guard against rolling back a newer live revision with compare-and-swap in the Worker (push-dashboard.sh:122-273, routes.js:768+), fail-closed on a degenerate .sorry-db, and five post-deploy verification layers that gate the exit code.
- Dependencies are minimal: two devDependencies (esbuild 0.25.12, wrangler 4.94.0 pinned exactly; lock v3, 121 packages, no runtime deps); tests/ depends only on puppeteer ^23. Versions are ~5 months old (miniflare/workerd 2026-05-21) but nothing deprecated was found in the lock; registry freshness was not queried (no network calls beyond the public site).
- Pre-deploy gates catch the known blank-page classes (minify guard, static JS validation, wrangler dev smoke with --max-time, narrative-overclaim gate) and the Puppeteer layer requires positive PASS evidence rather than absence of FAIL (deploy-dashboard.sh:855-899).
- Test wiring: `make test` (Makefile:512-578) runs ~70 tests including the dashboard freshness self-test, browser-selection and deploy-browser-gate doubles; tests/dashboard-smoke.js is the deploy Layer-3 gate. No *.png is committed under tests/.
- The 16 MiB /api/sync payload cap is matched on both sides (push-dashboard.sh:1655, routes.js /api/sync) and the comments already name the durable fix (per-key syncs) rather than another raise.

Open questions:

- Is Cloudflare Bot Fight Mode / JavaScript Detections intentionally enabled for physproof.thisness.us? It injects cdn-cgi/challenge-platform/scripts/jsd/main.js into every HTML page and strips the Worker's HTML ETag/Content-Length (DASHBOARD-05).
- Which Workers plan is the account on? The 5.45 MB compressed script already exceeds the 3 MB Free cap, so Paid (10 MB) is implied; confirming it fixes the real headroom number and whether Static Assets/R2 are available for DASHBOARD-02.
- Should generated build outputs (glossary.js, glossary-index.js, docs/generated/dashboard-glossary.md, unified-validation.json, openai-math.json, src/assets/*-paper.js) remain tracked as 'what the live site serves' (s905/fda369a56, prop-2026-08-30-004), or should the deploy receipt (commit + sha256 of dist/index.js) take over that role (DASHBOARD-09)?
- Is a 'Record the stores regenerated by <sha> deploy' commit after every deploy an intended receipt, or an artifact of producers rewriting timestamps? Would one store commit per session close-out satisfy the s920 freshness directive (DASHBOARD-08)?
- Are the per-run .gz/.log/.png artifacts under META/<verification-run>/ meant to be permanent records (then externalize future ones with a sha256 manifest) or disposable working evidence (then gitignore future runs)? Any change to existing records is the owner's call (DASHBOARD-11).
- Is the 1.27 MB compassionate-intelligence review bundle zip meant to be served by the dashboard Worker at all, or could it live in KV/R2/static assets with the PDFs (DASHBOARD-02)?
- Does the public site have real external visitors polling /api/state, or only the owner's/agents' open tabs? This determines how much bandwidth DASHBOARD-01 saves in practice (the fix is cheap either way).
- dashboard/.planning/physproof-studio (Rust/Leptos prototype, dormant since 2026-05-29): archive by tag and remove from dashboard/, or keep as a planning record (L4 decision, DASHBOARD-12)?
- Would the owner accept moving production deploys to `wrangler deploy` authenticated by CLOUDFLARE_API_TOKEN (non-interactive), retiring the hand-rolled multipart PUT and the wrangler.toml/deploy-script config duplication, as the path to Static Assets?

### process

Static + safely-timed audit of the Claude/Codex hooks, git hooks, daemons, session lifecycle and governance machinery. Per-call hook latency is small (~57 ms and 6-9 processes per Bash call; zero tokens injected on the pass path), but several hooks are dead or inert: cognitive-nudge.sh and mid-session-checkpoint.sh call scripts/_cognitive_silence.py, archived in s797; .hyperresearch/hook.js spends 138 ms per Glob/Grep/Web* writing advice to stderr that Claude Code discards (exit 0) and points at a Linux path with no binary, DB or research/ dir here; .codex/hooks/ is a 7-file duplicate referenced by nothing. On this macOS satellite, GNU-only `stat -c`, `/proc` and `grep -P` break sorry-db-guard (always blocks), ensure-daemons (throttle gone: every Stop spawns a doomed emit-sysmetrics.py; .sysmetrics.pid holds dead pid 91659 while 4093 runs) and start-daemons; the fix has sat uncommitted in stash@{0} since 2026-09-24. The Stop hook auto-starts a daemon that, with the live PHYSPROOF_SYNC_KEY present in this Mac's .env, posts account usage percentages (via the OAuth token in ~/.claude/.credentials.json), session vitals and context every 60 s to the public dashboard and appends ~1,700 telemetry lines/day to the tracked JOURNAL/activity.log (83% telemetry at HEAD; archives 87-91% telemetry bytes, 83 MB tracked). The biggest cost is the autonomous loop: for s941-952 each ~31-44 min cycle spent ~9.5 min in end-session.sh (72 scripts; Phase E sync alone ~5.2 min), ~8.8 min in a silent loop_publish block (git push + full deploy-dashboard.sh + backup-offsite.sh --light, the latter two duplicating Phase E) and ~5.2 min in start-session + briefing ingest, leaving a 6-9 min agent work window (20-28%) across 34 consecutive "+0 proofs" iterations. Governance: 151 proposals, 47 (31%) expired unanswered (39 of them L2, now blanket-authorized by DIRECTIVES s837), median decision latency 7 days, p90 36; directive-audit reports 46 of 51 directives unaudited every close-out. The generated CLAUDE.md state block carries a closure list whose newest entry is 48 sessions old and no exact-commit anchor.

- **Project hook cost per Bash tool call:** ~57 ms (sorry-db-guard 21.1 + plg-emit-guard 16.1 + auto-emit-build 19.5 ms), 6 hook processes (3 bash + 3 jq) + wrapper shells; 0 tokens injected on pass; per 100 Bash calls ~5.7 s / ~900 processes _(source: 5-run timings with printf '{"tool_name":"Bash","tool_input":{"command":"ls"}}' | bash .claude/hooks/<hook>; baselines bash 9.0 ms, jq 16.7 ms, python3 22.4 ms, node 60.9 ms)_
- **Inert/dead hook time:** hyperresearch hook.js 137.6 ms per Glob/Grep/WebSearch/WebFetch with zero effect; cognitive-nudge.sh 55.5 ms per .lean Write/Edit (dead); mid-session-checkpoint.sh 32.7 ms per Stop (dead) _(source: timings as above; git ls-files | grep cognitive_silence -> scripts/archive/_cognitive_silence.py; git log 14633527b (s797); command -v hyperresearch -> MISSING)_
- **Sample session tool mix:** 448 assistant messages; Bash 143, Read 51, Write 14, Edit 11, Agent 10, WebSearch 8, WebFetch 5; implied project-hook time ~8.2 s Bash + 1.8 s hyperresearch + ~1.4 s nudge per session _(source: python3 -I scan of ~/.claude/projects/-Users-m-projects-PhysProof-alpha/924ef9b6-....jsonl (10.7 MB))_
- **Autonomous loop cycle budget (s941-952, 2026-10-12):** end-session ELAPSED 560-587 s; Phase E 309-324 s; silent publish gap (complete -> next session_start) 518-555 s; session_start -> briefing ingested median ~310 s; cycle 31-44 min; agent work window 6-9 min (20-28%) for s941-950; 34 consecutive iterations with +0 proofs _(source: JOURNAL/activity-archive/activity-2026-10.log + JOURNAL/activity.log: pipeline_step complete, session_end, session_start, briefing-ingested timestamps; grep -oE 'session [0-9]+ complete: \+[0-9]+ proofs' -> 34 x +0)_
- **Lifecycle script fan-out:** end-session.sh 2014 lines / 72 distinct scripts (Phases A-E, only total ELAPSED timed); start-session.sh 1189 lines / 64 scripts incl. 21 parallel integrity checks + claude -p narrative; session-loop.sh 931 lines; Makefile 1677 lines _(source: grep -oE '(python3|bash|node) scripts/[A-Za-z0-9_./-]+' scripts/end-session.sh | sort -u | wc -l (72); same for start-session.sh (64))_
- **Daemon running on this satellite from a Stop hook:** emit-sysmetrics.py --interval 30, pid 4093, ppid 1, etime 18:12, RSS 6 MB, 0% CPU; .sysmetrics.pid = 91659 (dead, written 21:56 by a Stop-hook restart); posts emit.sh --stats every 60 s; 865 context + 851 vitals lines appended today _(source: ps -axo pid,ppid,etime,%cpu,rss,command | grep emit-sysmetrics; cat .sysmetrics.pid; ps -p 91659; grep -c '^\[..:..:..\] context |' JOURNAL/activity.log)_
- **Telemetry share of the tracked activity log:** HEAD: 2500/3001 lines (83%) telemetry; 1320 commits touch it; blobs 724 MB logical / 15 MB packed; JOURNAL/activity-archive 83 MB tracked, telemetry bytes 87% (Aug), 90% (Sep), 91% (Oct) _(source: git show HEAD:JOURNAL/activity.log | grep -cE '^\[[0-9:]+\] (context|vitals|sysmetrics|limits|inverter) \|'; git rev-list --objects HEAD -- JOURNAL/activity.log | git cat-file --batch-check='%(objectsize) %(objectsize:disk)'; awk byte share over archive files)_
- **Proposal queue health:** 151 proposals: approved 82, expired 47 (31%; 39 of them L2), withdrawn 15, rejected 3, open 4; decision latency median 7 d, p90 36 d, max 55 d; 67 filed in 2026-08; EXPIRY_DAYS=30 _(source: scratchpad/process/proposals_stats.py over .proposals.json (output in proposals_stats.out))_
- **Directive-audit / meta-review / rigor-suite signal density:** directive-audit: 51 directives, 46 unaudited, 4 pass, 1 warn (runs every close-out); 28 meta-reviews since 2026-04-24, latest 2026-10-12 'minor drift', emission_compliance WARN manual 7.2/15; rigor-suite 9 detectors, 892 findings, 55 actionable (6%); 96 tracked root .*.json reports = 17.9 MB _(source: python3 summaries of .directive-audit.json and .rigor-suite.json; ls META/review-*.md; git ls-files | grep -E '^\.[^/]+\.json$' | xargs wc -c)_
- **Pre-commit gate cost:** gitleaks protect --staged --redact 129 ms on an empty index; bound-widening python every commit (early-exits w/o Validation changes); sorry-db-guard full sorry-scan rebuild only when .lean staged without .sorry-db (WARN by default); dashboard `npm run build` only when dashboard/src staged; journal-staged guards only at close-out; 902 commits / 30 days _(source: timed gitleaks run; .githooks/pre-commit; scripts/*-guard.sh; git rev-list --count --since=30.days HEAD)_
- **Duplicate / stale hook trees:** .codex/hooks/: 7 tracked files byte-identical to .claude/hooks minus plg-emit-guard.sh, 0 references (.codex/hooks.json -> .claude/hooks/ x7); .claude/sessions/: 13 tracked files from 2026-03 with .current-session -> 2026-03-15 _(source: diff -rq .claude/hooks .codex/hooks; grep -c '\.codex/hooks/' .codex/hooks.json -> 0; git ls-files .claude/sessions)_
- **Generated CLAUDE.md block:** CLAUDE.md 3,369 bytes, AUTO block ~2.3 KB regenerated by 3 callers; closure list newest entry s905 (48 sessions old), oldest s394; no HEAD sha or receipt path; mandatory 4-doc core 70 KB (~17.5k tokens); .session-briefing.md 135 KB / 45 sections _(source: scripts/update-claude-context.sh:96-160; callers end-session.sh:912, start-session.sh:357, doc-freshness-guard.sh:72; wc -c)_

Checked and fine:

- enforce-briefing-ingestion.js: 99.6 ms for non-Task tools (immediate approve), 163 ms for a Task with a 10.7 MB transcript; measures the transcript (not self-attestation) using the calling session's transcript_path; correctly returned BLOCK 2/4 core docs on the sample transcript; uses CLAUDE_PROJECT_DIR. Keep as is.
- plg-emit-guard.sh: 16.1 ms on the no-op path, 45.8 ms only when the command mentions emit.sh; has a passing 8-case --self-test; purpose still live (PLG lapses recurred s848/849/904/911). Keep.
- prune-worktrees.sh (SessionStart): 17.9 ms, read-only `git worktree list`, one-line systemMessage, never deletes. Keep.
- Hook token injection on the pass path is zero for every hook; only block reasons (sorry-db, PLG, briefing gate) and the (dead) nudge inject text.
- gitleaks pre-commit: 129 ms on an empty index with --redact; belongs on every commit (AUTONOMY invariant 4).
- check-bound-widening.py: early-exits when no PhysProof/Validation/*.lean differs between HEAD and index; cheap and correct to keep on every commit.
- doc-freshness-guard.sh and closeout-build-guard.sh fire only when a JOURNAL/session-NNN.md is staged, i.e. they are already close-out gates; closeout guard never runs lake.
- post-commit dashboard-autosync.sh is opt-in per seat (DEFAULT_SEATS or .dashboard-autosync.enabled), debounced 90 s with a 600 s minimum, detached, and uses the portable `stat -c || stat -f` idiom; neither marker exists here so this satellite does not autosync. This is the right model for the daemons.
- emit-sysmetrics.py singleton flock prevents duplicate daemons despite the restart storm (pid 91659 exited; 4093 kept running); registry heartbeat updates work.
- git history footprint of JOURNAL/activity.log is 15 MB packed despite 724 MB logical (delta compression), so the telemetry problem is readability/dirty-tree, not repository size.
- rotate-activity-log.sh rotation (10,000-line cap, event-aligned cut, monthly archive) works as documented.
- .proposals.json (387 KB) is not loaded whole into context; the briefing governance capsule summarizes it (prop-2026-04-24-001).
- end-session.sh already skips Phase A read-only checks when no .lean changed since .session-scan-stamp or in warm mode (SKIP_REDUNDANT), and emits the total ELAPSED; Phase E is gated on a successful commit.
- emit.sh --stats advances .emit-stats-done only when the dashboard answers 2xx/3xx, so the freshness watchdog cannot read a push-broken daemon as healthy (2026-06-18 fix holds).
- Makefile `session`/`end` are thin wrappers (start-session.sh + start-daemons.sh; end-session.sh), so the make-as-script recipe in memory remains valid when make is broken on the Mac.

Open questions:

- Is hyperresearch still used on legion-cachy (/home/mischa/projects/PhysProof/.venv/bin/hyperresearch)? If not, remove .hyperresearch/ and the hook everywhere; if yes, should the hook inject additionalContext (deliverable) instead of stderr (discarded)?
- Should any satellite ever post telemetry or account usage (5h/7d %) to the public dashboard? This Mac's .env carries a live PHYSPROOF_SYNC_KEY and the Stop hook has been posting from it; the s905 'two manual checks' before a Mac publish are uncodified. Owner decision on the opt-in default list (DEFAULT_SEATS) and on whether usage limits belong on a public page at all.
- Is the live-feed cognitive nudge still wanted? The latest meta-review still warns on emission compliance (manual 7.2/15), but the hook has been a no-op since s797. Restore scripts/_cognitive_silence.py or delete both hook entries?
- Should the autonomous loop deploy the dashboard and run an off-site backup on every iteration, including the 34 consecutive +0-proof iterations (~9 min each, duplicating Phase E)? If deploy-on-change is acceptable, what maximum staleness should force a deploy?
- Historical telemetry in JOURNAL/activity-archive (83 MB tracked, 87-91% telemetry bytes since August): keep tracked as an immutable record, compress at rest, or externalize with a sha256 manifest? Any removal is L4; this audit only recommends stopping future growth.
- stash@{0} is labelled 'not Claude's' owner work from 2026-09-24. Should those portability fixes be committed as-is (owner authorship), or re-implemented from scratch under the s837 authorization?
- The user's global ~/.claude/hooks/devlog-hook.sh writes full conversation dumps into this repo's .devlog/ (138 files, 10 MB, gitignored) on every Stop/PreCompact. Intended, and should the retention be bounded?
- Two decision systems coexist: the proposal queue (4 open) and the continuity decision registry (48 pending, 6 in conflict per extract-carryforward.py). Which one is authoritative for L3 items going forward?

### qa — Tests, CI, reproducibility & dependency health

The test corpus is large (205 tracked files, 121 harnesses, a 63-line `make test` umbrella, a 51-check `make integrity` suite, a planted-fraud honesty corpus) but its enforcement surface is thin: `make test` is invoked by nothing (not end-session.sh, not .build.yml/verify-checkout.py, not any doc), it is red in a clean clone (exit 2 after 1.25 s on legion 2026-10-11; `header-stats-regression.mjs` exit 1 reproduced locally today) and fails fast, so 58 of its entries have not been exercised by a wired path. 36 of 121 harnesses (30%, 192 KB) are referenced by nothing executable, including 12 committed probe/scratch files (dotfile tests, `*.tmp.js`, a 72 KB report.json). No hosted CI has ever run: SourceHut builds needs a paid account, and the manifest could not pass anyway because Debian trixie's Node 20.19 is below wrangler 4.94's hard Node>=22 floor and the python3-psutil package is absent. Reproducibility basics are sound (all 10 Lake deps public and exact-pinned, no private paths in build-critical scripts, verify-checkout.py records inputs/pins/exits), but the toolchain is a six-month-old RC (v4.30.0-rc1 vs stable v4.35.0 released 2026-10-12; 4853 Mathlib commits behind) with an approved-but-unexecuted L3 bump proposal, the kernel-replay helper pins an archived upstream (lean4checker) while `leanchecker` ships in the toolchain, and the quantumInfo fork's upstream has merged into Physlib (QuantumInfo lib, Lean v4.34.1). Node/Python third-party deps are undeclared or drifting (puppeteer 23 vs 25, wrangler 4.94 vs 4.149, psutil/yaml with no requirements file). Syntax health is clean (108 JS, 52 sh, 312 py files all parse on Node 26 / Python 3.14).

- **Tracked test files / top-level harnesses:** 205 / 121 (84 are fixtures, honesty corpus, coordination Lean, report.json) _(source: git ls-files tests | wc -l; scratchpad/qa/tests-inventory.txt)_
- **Harnesses referenced by nothing outside JOURNAL/META:** 36 of 121 (30%), 192,101 bytes; 12 of them probe/scratch artifacts (127,415 bytes) _(source: git grep -l -F <basename> over non-test, non-journal tracked files; scratchpad/qa/test-refs.txt, orphans-crossref.txt)_
- **make test in a clean clone:** exit 2 after 1.254 s at entry 5 of 63 (heartbeats-stale needs gitignored heartbeats.json); header-stats-regression.mjs exit 1 (C3 refreshLiveActivity) — reproduced locally 2026-10-12 _(source: META/coordination-c6-hydrogen-2026-10-11/verification/baseline-1fff5cb456/make-test.json + make-test.stdout.txt; node tests/header-stats-regression.mjs (scratchpad/qa/header-stats-run.txt))_
- **Paths that invoke make test:** 0 (end-session.sh runs only test-honesty-detectors.py; verify-checkout.py runs make integrity + 4 picks) _(source: git grep -nE '\bmake test\b|\$\(MAKE\) test\b' -- scripts .githooks .build.yml docs AGENTS.md DIRECTIVES.md AUTONOMY.md; scripts/end-session.sh:472-477)_
- **Measured umbrella wall time (entries run individually, legion):** 228.9 s total; top 3 = 166 s (73%): dashboard-freshness-check.py 103.95 s, test-seats.py 34.69 s, session-continuity-browser.js 27.80 s _(source: duration_seconds across baseline-1fff5cb456/*.json (64 runs))_
- **Hosted CI runs to date:** 0 — SourceHut requires a paid account; manifest also incompatible (trixie nodejs 20.19.2 < wrangler MIN_NODE_VERSION 22.0.0; python3-psutil missing) _(source: docs/REPRODUCIBILITY.md 'Hosting status'; JOURNAL/session-920.md:742; packages.debian.org/trixie/nodejs; dashboard/node_modules/wrangler/bin/wrangler.js:5,12-16; .build.yml packages)_
- **Toolchain lag:** pin leanprover/lean4:v4.30.0-rc1 (Mathlib 0c154d67, 2026-04-04) vs stable v4.35.0 (2026-10-12) / v4.34.1 (2026-09-24): 5 minor versions, 4853 Mathlib commits; approved prop-2026-08-02-006 (-> v4.32.2) unexecuted _(source: lean-toolchain; lake-manifest.json; api.github.com lean4 releases; mathlib4 compare v4.30.0-rc1...v4.35.0-rc4 total_commits=4853; .proposals.json)_
- **Kernel replay helper status:** scripts/lean4checker-revision pins commit 'doc: deprecation notice — leanchecker is now built into Lean'; repo deprecated/archived; leanchecker present in ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/bin _(source: git -C .lake/lean4checker log -1; github.com/leanprover/lean4checker README; ls toolchain bin)_
- **Node dependency drift:** puppeteer 23.11.1 (lock 2026-06-10) vs 25.13.0 (needs Node>=22.12); wrangler 4.94.0 vs 4.149.0; esbuild 0.25.12 vs 0.28.2 _(source: tests/package-lock.json; dashboard/package.json; registry.npmjs.org/<pkg>/latest)_
- **Undeclared Python third-party imports in tooling:** yaml (2 scripts), psutil (2 scripts incl. build-status.py under lake-build.sh); no requirements/pyproject at repo level; REPRODUCIBILITY.md lists PyYAML only _(source: import scan over 320 .py files vs sys.stdlib_module_names; git ls-files | grep requirements)_
- **Static syntax health:** node --check 108 JS/MJS/CJS: 0 fail; bash -n 52 scripts/hooks: 0 fail; py_compile 312 files on Python 3.14.2: 0 errors; 0 removed-in-3.13 stdlib modules _(source: scratchpad/qa/node-check-fails.txt, bash-n-fails.txt, py-compile-fails.txt)_
- **Honesty detector coverage:** 10 detector scripts covered by 22-fixture corpus; 61 scripts carry --self-test; 2 detect-*.py covered by neither (detect-prose-restriction.py, detect-witness-depth.py — the latter in INTEGRITY_CHECKS) _(source: scripts/test-honesty-detectors.py CORPUS manifest; grep -- --self-test scripts/*.py; git ls-files 'scripts/detect-*.py')_

Checked and fine:

- Syntax health: node --check on all 108 tracked JS/MJS/CJS test files -> 0 failures; bash -n on tests/*.sh, scripts/*.sh and the 4 .githooks -> 0 failures; py_compile of 312 scripts/tests Python files (copied to scratch) on Python 3.14.2 -> 0 errors.
- Python 3.14 readiness: no imports of modules removed in 3.13 (cgi, imghdr, pipes, telnetlib, crypt, distutils, asynchat, asyncore, imp, ...); only 2 datetime.utcnow() uses in 1 file (deprecated, not removed); no pkgutil.find_loader / ast.Str / pkg_resources / unittest.makeSuite uses.
- Node compatibility: no Node>=22-only features (import.meta.dirname, fs.glob, Array.fromAsync, process.loadEnvFile, node:sqlite, import attributes) in tests/, scripts/ or dashboard/src — the only Node>=22 requirement comes from the wrangler dependency (QA-3).
- Lake dependency pinning: lake-manifest.json lists 10 packages, all public https URLs (9 github.com, 1 git.sr.ht), each with an exact 40-hex rev; lakefile.toml pins (mathlib v4.30.0-rc1, quantumInfo c5b75059d5) match the manifest; the quantumInfo fork is on the public SourceHut mirror, so a credential-free clone resolves everything.
- No absolute paths or private hosts in build-critical files: git grep for /Users/m, /home/, legion, forgejo, zima, git@, ssh:// over Makefile, lakefile.toml, lake-manifest.json, lean-toolchain, .githooks/, scripts/lake-build.sh, lean-oracle.sh, envcheck.sh, verify-checkout.py, repo_state.py, sorry-scan.sh, statement-repairs.py, classify-proof-kind.py -> only two Makefile help/URL echo lines. The 9 files that do carry /home/mischa or /Users/m are comments, Papers figure renderers, an archived script, a hostile-input fixture string (tests/session-continuity-rendering.js:113) and the orphan scripts/.envcheck-cache-test.sh.
- verify-checkout.py design: refuses a dirty tree, hashes every tracked input before/after, records lake dependency rev and dirty state against the pin (rejecting a parent-repo false match), records tool versions and every command exit with log sha256, fails on any source change during the run, writes the receipt outside the checkout with a sha256 sidecar, and labels its claim honestly ('not independent kernel replay'). tests/test-repository-maintenance.py pins the step list.
- Honesty-detector coverage: 10 detector scripts are exercised against the 22-fixture planted-fraud corpus with positive and negative controls (10/10 PASS in the 2026-10-11 clean-clone run), 61 scripts carry --self-test, and test-honesty-detectors.py is on the end-session path (end-session.sh:472) with a stuck emission on failure (:482).
- Git hooks are tracked and active: core.hooksPath = .githooks; pre-commit runs gitleaks (8.30.1 installed locally, .gitleaks.toml tracked and covered by tests/test-gitleaks-config.py), bound-widening (covered by scripts/test-bound-widening.sh, PASS), sorry-db guard, dashboard build gate (real esbuild build, 21 s measured), doc-freshness and closeout-build guards; `make install-hooks` is documented in docs/DISASTER-RECOVERY.md. The gitleaks dependency is fail-closed (no command -v guard), which is acceptable for a secret gate and is called out in .githooks/README.md.
- Debian trixie supplies the `elan` package (3.1.1-6), so the .build.yml packages list is valid apart from the Node version (QA-3).
- Lockfiles exist for both Node packages (tests/package-lock.json 104 packages, dashboard/package-lock.json 121 packages), npm ci in verify-checkout.py is reproducible, and node_modules are gitignored in both directories (.gitignore:70, dashboard/.gitignore:2).
- tests/coordination/lean is a standalone Lake package on the same toolchain with no Mathlib requirement (fast, excluded from the census) and has its own .gitignore; it is wired via `make test-coordination-proofs` and tests/run-coordination-proofs.py.
- Untracked clutter under tests/ (tests/mobile-audit/ 60 MB, 4 PNG screenshots, __pycache__) is all gitignored and local-only; the 2026-06-10 recommendation to untrack mobile-audit PNGs was executed.
- Pre-commit workload is proportionate: gitleaks on staged files is milliseconds; the heavy steps (esbuild build, doc-freshness heal, stale-olean count) run only when dashboard/src or a JOURNAL/session-*.md is staged.
- The lean4checker clone path still works today (the upstream repo is deprecated but clonable at the pinned commit), so existing receipts are not invalidated; QA-5 is a simplification, not a breakage.

Open questions:

- Hosting decision (QA-11): pay for SourceHut builds ($4-12/mo, undocumented VM limits), publish a GitHub mirror and use free Actions (4 vCPU/16 GB/6 h), or register a self-hosted runner on legion-cachy (62 GB, full kernel replay)? Which host may hold a public mirror, and who archives receipts past the provider's retention window?
- Toolchain target (QA-4): refresh the approved prop-2026-08-02-006 to v4.34.1 (matching Physlib) or straight to v4.35.0, and should the privately maintained Lean-QuantumInfo fork be replaced by leanprover-community/physlib's QuantumInfo library at that hop (needs a module-path diff first)?
- Is the header-stats C3 failure ('refreshLiveActivity is not defined', red on legion 2026-10-11 and on this Mac today, no fix commits since) already known to the integrator, and is the corresponding dashboard behaviour (ticking relative times recomputing the live dot) currently broken in production or only in the test harness?
- For the 12 committed probe files and scripts/.envcheck-cache-test.sh (QA-6): delete outright, or move under META/<audit>/probes with a sha256 manifest? Same question for dashboard/.planning/physproof-studio (1.7 MB, 132 files, untouched since 2026-05-29).
- Which `make test` entries are allowed to contact production (25 test files reference physproof.thisness.us) during a verification run, and should verify-checkout.py set an explicit offline flag so receipts never depend on the live site?
- Is the dashboard-freshness planted-stale drill (tests/dashboard-freshness-drill.py, 'design §4.2') still planned? The Makefile target that calls it has always exited 2.
- Should the built-in `leanchecker` replace the external lean4checker build (QA-5) before or after the toolchain bump, and does the owner want a side-by-side replay receipt (wall time, RSS, verdict) as the acceptance evidence?

### focus

Effort allocation and research throughput, measured read-only on main at f965fdf84 (2026-08-13..2026-10-12). Where the bytes go: of 6.66M changed lines in 945 first-parent commits, META evidence is 68.8%, root state dotfiles 18.3%, the activity log 4.1%; all Lean together is 2.5% (core 145,716 lines in 295 commits, Validation 16,172 in 35). By commit content, 36.9% of first-parent commits touch Lean, 15.6% are dashboard-only, 13.4% docs/instructions-only, 12.4% scripts-only and 9.7% bookkeeping-only; by subject pattern 75% are authored work, 14% regenerate/bookkeeping, 7% merges (51 of 60 merged branches are codex/*). Where the proofs go: theorem+lemma declarations grew 5,217 -> 11,091 (+113%; +4,179 in the last 17 days), 350 new .lean files landed and 14 named axioms were retired (2 added), yet the sorry-db headline moved 677 -> 651 (reclassification) and only 4 of 116 sessions recorded a tracked sorry closure. The loop's per-iteration metric is the sorry-db Done delta (end-session.sh:545) and the vitals count 'proved' feed events (session-vitals.py:54), so all 34 completions s911-s952 reported "+0 proofs" while 1,728 theorem declarations landed in Oct 8-12 alone (Wilson constructive QFT 512, Cook-Levin 396, Quantum 248, FiberBundle 235) - the claim is confirmed and the iterations were doing proof work the instrument cannot see. Topic mix s900-953: 41 of 53 journals are proof work (incl. soundness/axiom retirement), 10 publication/dashboard/glossary, 2 verification; 29 of 53 are Codex-authored (all since s922). The 'Ready: 8' queue is 7 kernel-checked statement findings (s920) plus one genuine open target the project decided not to swing at (s937), so the sorry queue is actionable-empty and direction flows through roads; the active RP road records that proof writing is paused until the s952/s953 publication queue catches up, and lifecycle time per iteration tripled (end-session 3.3 min on Aug 31 -> ~9.5 min on Oct 12) while median agent work per iteration fell to 12.6 min (39% of the Oct 12 block, 30% for s941-s950). Seven findings follow: make the throughput metric declaration-based, route the statement-finding walls out of the Ready queue and decide their public presentation, cap lifecycle time, decouple publication from the proof loop, scale the emission quota to the work window, clear the proof-gating decisions (one proposal expires 2026-10-20), and teach the journal-reading instruments the Codex template. Clay restatement prop-2026-08-08-006 is executed, not pending; the toolchain bump prop-2026-08-02-006 is approved and unexecuted but blocks none of the open sorrys.

- **Changed-line share by area, 60 days first-parent (945 commits, 6,660,055 lines):** META 68.8% | root state dotfiles 18.3% | JOURNAL/activity.log 4.1% | Lean core 2.2% (145,716 lines, 295 commits) | dashboard 1.7% | scripts+Makefile+hooks+tests 1.0% | journals+art 0.8% | docs+instructions 0.4% (but touched by 359 commits: README 210, ROADMAP 184, CLAUDE.md 119) | Papers 0.4% | events 0.4% | Lean Validation 0.2% (35 commits). 14-day window: META 81.8%, dotfiles 9.1%, dashboard 1.9%, Lean core 1.7%. _(source: focus/area_stats.py over `git log main --first-parent --since=2026-08-13 --numstat` (area60_fp.out, area14_fp.out))_
- **Commit classification, 60 days:** By content (fp): touches-Lean 349 (36.9%), dashboard-only 147 (15.6%), docs-only 127 (13.4%), scripts-only 117 (12.4%), bookkeeping-only 92 (9.7%), journal/art-only 34, papers-only 11. By subject: authored 712 (75.3%), auto/bookkeeping 130 (13.8%), merge 62, deploy 15, close-out 14, stores-regenerated 8, integrator 4. All commits 1,394 (449 on worker branches); merged branch prefixes: codex/* 51, claude-* 4, seat 3, machine 2. _(source: area60_fp.out / area60_all.out; `git log main --since=2026-08-13 --merges --format=%s`)_
- **Lean inventory and new-vs-modified:** 369 .lean files (13.6 MB) @6ee15d996 2026-08-13 -> 429 @3daefe2c5 09-08 -> 448 @45a20ce86 09-25 -> 719 (21.3 MB) @f965fdf84. 60d fp: 350 distinct new files, 165 modified, 0 deleted (core A321/M492, Validation A29/M67); 14d: 271 new, 105 modified. _(source: `git ls-tree -r -l <commit> -- PhysProof`; `git log --first-parent --name-status --diff-filter=AMD`)_
- **Theorem/lemma declarations at four commits:** core+Validation: 4,090+1,127=5,217 (08-13) -> 4,934+1,263=6,197 (09-08) -> 5,628+1,284=6,912 (09-25) -> 9,563+1,528=11,091 (10-12): +5,874 (+113%) in 60d, +4,179 in 17d. def/instance/structure 3,088 -> 5,397. Axioms 195 -> 194 (14 named retired incl. nelson_analytic_vector_ess_self_adjoint_axiom, stones_theorem_bijection_nontrivial_axiom, weighted_stepFun_L2_convergence, horizontalLift_ode_*; 2 added: minlos_extension_axiom, riemann_hypothesis_axiom). Bare sorry lines 32 -> 40. _(source: `git grep -hE '^[[:space:]]*(theorem|lemma)[[:space:]]' <commit> -- PhysProof/ | wc -l` (macOS git grep lacks \s); axiom names from focus/lean_fp_patch.txt)_
- **Sorry-db throughput vs declaration throughput:** CLAUDE.md Done: 684 (08-12) -> 677 -> 657 (08-26) -> 647 (09-07) -> 644 -> 649 (09-19) -> 650 (10-06) -> 651 (10-11); genuine 580 -> 560, axiom-discharged 81 -> 70 (reclassification, 157 stale excluded). .sorry-db: 866 records (done 825, permanent 32, open 8, orphan 1); closures attributable to sessions >= 830: 6 in 4 sessions (s860:1, s904:2, s905:2, s919:1) = 3.4% of 116 sessions. attempt_history since 08-13: 87 entries on 17 sorrys (6 success, 40 partial, 41 fail). Journals reporting new proved declarations: ~90 of 116 (78%). _(source: `git log -p --since=2026-08-01 -- CLAUDE.md | grep '+- Done:'`; python over .sorry-db attempt_history/last_attempt_notes; focus/journal_digest.txt + heuristic scan s837-899)_
- **'+N proofs' completion metric:** Aug-Oct completion events: 146 x +0, 14 x +20, 2 x +2, 1 x +27. The +20s (s896-s904) were the metric bug fixed by prop-2026-09-12-002. s911..s952: 34 consecutive '+0 proofs' completions (33 distinct sessions; s938 twice) while Done went 649 -> 651 and 1,728 theorem/lemma declarations landed Oct 8-12 (Physics/QFT 512, Foundations/Complexity 396, Physics/Quantum 248, Geometry/FiberBundle 235, ProofEconomy 137). Vitals 'session_proofs' counts 'proved' feed events: 17 in all of October. _(source: `grep -hoE 'session [0-9]+ complete: \+[0-9]+ proofs' JOURNAL/activity-archive/activity-2026-{08,09,10}.log JOURNAL/activity.log`; scripts/end-session.sh:545; scripts/session-vitals.py:54-73; lean_fp_patch.txt by directory)_
- **Loop cycle budget (activity-log reconstruction, dates from vitals ts):** end-session ELAPSED: 198-217 s on Aug 31 (s896-901) -> 276-889 s Sep 25-Oct 6 -> 453-955 s Oct 9-12 (median ~570 s): ~3x in six weeks. Oct 12 block s940-952 (13 iterations, 498 min wall): agent work 195 min (39%), end-session 116 (23%), start->briefing-ingested 90 (18%), complete->next-start gaps 98 (20%); median work/iteration 12.6 min; s941-s950 core: 104 of 349 min (30%). Oct 9 block s929-935: work 44%, end-session 24%, boot 14%, gaps 18%. Aug 31 block: median work 49.5 min, end-session 3.3 min. _(source: focus/session_times.json from session_start / 'briefing ingested' / pipeline_step complete (+ELAPSED) events; consistent with PROCESS-01's 6-9 min windows)_
- **Session cadence:** 33 of 61 days had a first-parent commit (43 any commit). Loop sessions per day s896-953: Aug 31: 7; Sep 8, 11, 15, 19, 21, 22, 25: 1 each; Oct 3: 2, Oct 4: 3, Oct 5: 1, Oct 6: 2, Oct 7: 3, Oct 8: 4, Oct 9: 9, Oct 11: 3, Oct 12: 14. 116 of 117 journals exist for s837-953 (s908 missing). _(source: session_times.json; `ls JOURNAL/session-*.md`)_
- **Topic mix s900-953 (53 journals):** Proof work (new theorems, axiom retirement, soundness repair) 41 (77%); publication/dashboard/glossary 10 (915, 916, 922-928, 951); verification/evidence 2 (920, 921). Closed a tracked sorry: 3 (904, 905, 919). Codex-authored 29/53, all since s922 (mean 1,261 words vs Claude 3,342); 0/29 Codex journals have a 'Sorry status changes' section; 6 of the last 12 (942, 949-953) have no recognized next-step heading. _(source: focus/journal_digest.txt (titles, Goal, headings, sorry-status sections); scripts/extract-carryforward.py SECTION_HEADERS)_
- **Open sorrys / Ready queue:** 8 open, all 'ready' (ready := status in open/ready, _sorry_stats.py:76), blocked 0: self_verification_chain (26 attempts, s649-s920), horizontalLift_exists_unconditional (60), horizontalLift_unique (16, s78-s932), haagKastler_is_lcqft_on_minkowski_unconditional (35), Wightman_massGap_implies_OS_massGap (27), latticeGapSurvivesContinuumLimit_unconditional (29), uv_stability (28), uniform_area_law_unconditional (11, s932-937) + orphan spectral_general_case_stage0. s920 verdict: the first seven are statement findings; 3 are in docs/statement-repairs.json (excluded by next-target.py:38,274-296), 4 only via likely-bug tags; s937 decision: do not swing tactically at the area law. Actionable sorry queue: 0-1. _(source: .sorry-db; META/s920-wall-reverify/VERDICTS.md via JOURNAL/session-920.md:22-31; docs/statement-repairs.json; scripts/next-target.py; JOURNAL/session-937.md, -938.md)_
- **Decisions gating proof work:** prop-2026-08-02-006 toolchain bump: approved L3 2026-08-02 ('execute in s785'), lean-toolchain still v4.30.0-rc1 (72 days) - no open sorry blocked on it. prop-2026-08-08-006 Clay restatement: APPROVED AND EXECUTED s856. Open L2: prop-2026-09-20-001 (build-queue #1 mispriced; filed 09-20, expires 10-20), prop-2026-09-19-002, prop-2026-09-26-001, prop-2026-10-07-001. Queue 151: approved 82, expired 47, withdrawn 15, rejected 3. Continuity: 63 of 69 'decision' records open (no owner field), 26 open followups; s920-statement-finding-walls-open-count open since 10-06. Active RP road: Stage A assigned to Codex 'not before its limit resets on 2026-10-18 04:07 UTC, and only after ... the session 952 and 953 publication checks'; direction audit: 'Further proof writing remains paused until the existing publication queue catches up'. _(source: .proposals.json; lean-toolchain; JOURNAL/continuity/*.json; .roads.json road-2026-10-13-001.authority; META/claude-project/m1-route-options-2026-10-12.md:77; META/claude-project/codex-prompt-2026-10-17.md:119-121)_
- **Mandated per-session outputs:** Emission quota MIN_ACTIVITY_EVENTS=15, MIN_THINKING_EVENTS=3, MIN_SVG_EVENTS=1 (scripts/emission-compliance.py:166-168). 48 compliance records s904-953: EXCELLENT 18, GOOD 5, FAIR 14, LOW 9, POOR 2; loop iterations s929-953: 17 of 24 below GOOD, median manual 6. October stuck events: glossary_coverage_gap 13, driverless_session 12, retro:* 14, journal_quality 3. SVG art added: 244 in 60d (83 in 14d), 1,145 tracked (10.5 MB). heartbeats.md +6,114 lines (34,810). Events per session: s920 184, s928 68, s935 63, s940 36, s950 32, s953 24. META: 201 new top-level dirs in 60d, 133 since Oct 8 (6,299 files), 11 glossary/publication/ledger-named; Codex journals s923-936 carry 1-3 appended 'Publication followup' sections each (30 total). _(source: .emission-compliance.json; activity logs; `git log --diff-filter=A -- 'JOURNAL/*.svg'`; `git log --diff-filter=A --name-only -- META | cut -d/ -f2 | sort -u`; JOURNAL/events/<sid>)_

Checked and fine:

- prop-2026-08-08-006 (Clay axiom restatement) is recorded 'APPROVED AND EXECUTED s856' in .proposals.json; it is not a pending blocker.
- None of the 8 open sorrys is blocked on the unexecuted toolchain bump (prop-2026-08-02-006) or on any blocked_by prerequisite; .sorry-db blocked=0 is consistent with the records.
- The '~34 consecutive +0 proofs' claim is accurate as stated: 34 completion events s911-s952 (33 sessions) read '+0 proofs'; the earlier '+20' values (s896-s904) were the NEW_PROOFS bug that prop-2026-09-12-002 fixed, not real closures.
- The Done headline decline 684 -> 651 since Aug 12 is reclassification/provenance recount (axiom-discharged 81 -> 70, 157 stale records excluded), not lost proofs; axiom count stayed flat (195 -> 194) while 14 named axioms were retired, so no silent axiom growth.
- No Lean file was deleted in 60 days (0 'D' status events on PhysProof/*.lean, first-parent and all commits); 350 files were added, 165 modified.
- Journals exist for 116 of 117 session numbers s837-s953 (only s908 missing); the honesty culture's per-session record is intact and nothing here recommends editing or deleting any journal, heartbeat or continuity record.
- next-target.py already honours docs/statement-repairs.json: the horizontal-lift pair and Wightman_massGap_implies_OS_massGap are excluded from the ranked list (repair_for at scripts/next-target.py:287-288), and the s937/s938 journals confirm the ranked list had shrunk to one target.
- Lean work happens whenever the loop runs: 32 of 33 active first-parent days (41 of 43 all-commit days) include a Lean-touching commit; the idle stretches are loop downtime, not non-proof sessions.
- The .session-briefing.md on this checkout is untracked and dated Session 916 (2026-10-04); its ranking of horizontalLift_unique as #1 predates the s920 repairs registry and was not cited as current.
- Permanent admissions: 32 in .sorry-db matching the CLAUDE.md state block; no finding above proposes closing or discharging any of them.

Open questions:

- What does the loop's current briefing (on legion/the Codex seat, s953) rank as proof targets - one target (uniform_area_law_unconditional), zero, or the roads unit? The Mac copy is the s916 briefing and is untracked, so this could not be verified here.
- Is the 2026-10-12 direction audit's pause on proof writing meant to end with the s952/s953 publication checks, or is it a standing rule that every road unit waits for the publication queue? The RP road text reads as the former; FOCUS-04 assumes the owner wants proof writing to resume independently of publication.
- Does the owner want the public feed's cadence per iteration (today's quota) or per day? FOCUS-05 offers both scalings; the s910 request for 'frequent meaningful updates' does not fix a period.
- How much of each iteration's agent time goes to the journal, SVG, heartbeat and glossary outputs versus Lean? Activity-log timestamps cannot separate them; transcript-level timing (e.g. from ~/.claude/projects jsonl tool-call timestamps) would be needed to put a number on it.
- Validation received 7% of new theorem declarations (401 of 5,874) and 35 of 295 Lean commits after the s921 instruction to prioritise experimental validation; whether that share matches the owner's intended balance is a research-direction question for the owner, not an optimization finding.
- The never-give-up persistence score (scripts/_persistence_score.py) ranks under-attempted and stale targets up; once the four unregistered statement findings are routed out (FOCUS-02), does the formula still have any target to rank, and should the briefing's proof section then be driven by scripts/road.py next instead?

### critic-gaps

Completeness review of the 101 indexed findings against the uncovered candidate areas. Six gaps carried real weight and were investigated with evidence: (1) the lifecycle's own `claude -p` spend — the per-session narrative synthesis has billed $456.27 over 418 calls on legion (+$19.24 over 9 on this Mac), is a cache miss on every compose by construction, ran 45 times in Oct 1-13 (12 times on the +0-proof loop day) and draws on the same OAuth quota whose 7-day gauge the public dashboard showed at 99% today; (2) Lake 4.30 already ships a local/remote artifact cache (`enableArtifactCache`, `LAKE_ARTIFACT_CACHE`, `lake cache get/put`) that the repo never uses while every worktree carries a 9 GB `.lake` clone and satellites rebuild 2.4 GB of PhysProof artifacts; (3) the dashboard's read surface and key operations — 13/13 probed `/api/*` endpoints are public (account usage limits, context usage, host telemetry, briefing with `/home/mischa` paths), one static shared SYNC_KEY on at least two seats with no rotation runbook, a six-month-old security audit and a six-month window in which the gitleaks pre-commit scan had no rules; (4) 236 LLM-written module papers generated 2026-05-29 whose Lean sources have all (235/235) changed since, still served publicly as "Open Problem" pages (one confirmed now-`done` theorem) with no generation stamp and deliberately skipped by the modesty linter; (5) a measured close-out split — Phase A's 57-script detector wave is 220 s of the 569 s median close, all on +0-proof iterations; (6) 91 full Claude transcripts sitting in the public sr.ht history plus three close-out scripts that still list `.devlog/` for auto-staging. backup-offsite.sh, research_notes/, reports/, data/, the shard dirs, the dashboard write-auth code and a bounded HEAD credential scan checked out clean.

- **Narrative-synthesis LLM spend (legion, lifetime):** $456.27 over 418 claude -p calls (396 ok); last call $1.8561, input 144,997 B, effort=high _(source: public /api/briefing line 190 footer `<!-- llm-narrative: fresh ... stats=success_rate=396/418 cost=$1.8561 total_cost=$456.27 -->` (copy in scratch briefing.txt); META footers total_cost=$451.36/$452.92)_
- **Narrative-synthesis spend (Mac satellite):** $19.24 over 9 calls; 9 cache files = 9 distinct keys (100% miss) _(source: .llm-narrative.stats.json (total_attempts 9, total_successes 9, total_cost_usd 19.2402); ls .llm-narrative-cache)_
- **Briefing composes (each = one fresh narrative call):** Aug 140, Sep 15, Oct 1-13: 45; loop day 2026-10-12: 12 composes of 1:34-1:59 each, all +0 proofs _(source: grep -c 'compose complete' JOURNAL/activity-archive/activity-2026-0{8,9,10}.log JOURNAL/activity.log)_
- **Owner account usage gauges published:** d7 99% / h5 2% at 2026-10-13T14:39Z; contextUsage 44% _(source: GET https://physproof.thisness.us/api/state -> usageLimits, contextUsage (scratch public/state.json))_
- **Public GET endpoints without auth:** 13/13 probed return 200: state 3.55 MB (736 KB wire), heartbeats 3.0 MB (970 KB wire), session-continuity 1.5 MB, briefing 168 KB, sysmetrics 64 KB, sessions 120 KB _(source: curl -sS --max-redirs 0 -o f -w '%{http_code} %{size_download}' https://physproof.thisness.us/api/<ep>)_
- **Lake artifact cache support in pinned toolchain:** present and unused: enableArtifactCache, LAKE_ARTIFACT_CACHE, LAKE_CACHE_DIR, LAKE_CACHE_KEY, LAKE_CACHE_ARTIFACT_ENDPOINT, lake cache add/get/put _(source: strings ~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/lib/lean/libLake.a; git grep -i 'artifactcache|LAKE_CACHE|lake cache' -> 0 hits in lakefile.toml/scripts)_
- **Build artifacts duplicated per worktree:** main .lake 9.6 GB (build 2.4 GB, mathlib 6.5 GB, quantumInfo 220 MB); 5 Codex worktrees at 8.7-9.5 GB each; 9,036 build jobs _(source: du -sh .lake .lake/build .lake/packages/*; git worktree list; .last-build-output tail)_
- **Module papers stale vs source:** 235/235 .papers-db entries have a Lean source modified after generated_at (2026-05-28/29); 721 .lean files changed since _(source: per-path `git log -1 --format=%cI -- <file>` vs .papers-db generated_at; git log --since=2026-05-29 --name-only -- PhysProof)_
- **Close-out phase split (16 sessions s938-s952):** median total 569 s = Phase A 220 s (38%) + B-D 35 s + E 312 s (55%); honesty counts land at +216 s; all 16 '+0 proofs' _(source: scratch phase_split.py over activity-2026-10.log + activity.log (pipeline_step complete/phase_a/phase_d/session_end timestamps))_
- **Transcripts in public git history:** 91 files, 4,979,938 B of full conversations at 572799f1f (tracked 2026-03-15..17, 14 commits); 0 credential shapes found _(source: git ls-tree -r -l 572799f1f -- .devlog; git cat-file scan (hist-devlog.txt); curl https://git.sr.ht/~thisness-us/PhysProof-alpha -> 200)_
- **Live transcript sink in checkout:** .devlog/ 138 files, 10,240,300 B, 22,377 messages (machine 'book'), gitignored but listed for auto-staging in 3 scripts _(source: python scan of .devlog/*.json; _session-lib.sh:109, end-session.sh:1564, superend-session.sh:783; .gitignore:60)_

Checked and fine:

- scripts/backup-offsite.sh: light path copies ~/.claude memory + plans + the docs set to gdrive with `rclone copy` (never deletes), excludes .env by design (header + --exclude '.env*'), weekly `git bundle --all` with KEEP_BUNDLES=4; the duplicate --light run per loop cycle is already PROCESS-01 — nothing further to recommend.
- research_notes/ (16 files, 222 KB), reports/ (58 files, 1.4 MB), data/ (6 files, 557 KB): small, no duplication or pipeline cost worth a finding.
- .file-confidence-shards/ (34 files, 939 KB, 2026-05-26) and .lei-audit-shards/ (15 files, 639 KB, 2026-08-29): referenced by detect-modesty-drift.py, lei-audit.py and end-session.sh; not byte-duplicates of the root .file-confidence.json (291 KB) / .lei-audit.json (5.6 MB); negligible footprint.
- .proof-atlas/ (19 files, 9.4 MB), .llm-narrative-cache/ (9 files, 108 KB), .work/ (164 KB): all gitignored (.gitignore:188, :35, :193) and small; .work/papers-link-agents is read by apply-paper-links.py as documented.
- Dashboard write authentication: single gate checkAuth() with constant-time comparison (cors.js:14-34), CORS origin pinned to https://physproof.thisness.us, 11 gated routes, SYNC_KEY held as a Worker secret, bearer-style header not query string — sound as far as static review goes (key operations are the gap, see CRITIC-03).
- Bounded credential scan of HEAD outside META and activity archives (Anthropic/AWS/GitHub/Slack token shapes, private keys, PHYSPROOF_SYNC_KEY assignments): 0 hits; .env and .codex/config.toml are gitignored and absent from `git ls-files`; the 91 historical transcript blobs also contain no credential shapes.
- .claude/worktrees is empty; `git worktree list` matches FOOTPRINT-08's five Codex worktrees — no additional worktree sprawl.
- /api/heartbeats 970 KB no-store fetch and /api/state polling are already covered by DASHBOARD-01 (ETag/304) — not re-reported.
- Papers/ build pipeline beyond the module papers (25 bundlers, mtime stamping, KV re-PUTs, committed bundles) is covered by DASHBOARD-07/09/10; the 1.27 MB compassionate-intelligence review-bundle.zip falls under FOOTPRINT-03.
- The lifecycle's other LLM scripts (generate-narratives.py, generate-papers.py) are one-off and cached (.narratives-db 88,692 tokens, 2026-07-30; .papers-db $154.79, 2026-05-29) and are not invoked by start/end/loop paths — only the narrative synthesis (CRITIC-01) recurs.

Open questions:

- Legion's own .llm-narrative.stats.json and .llm-narrative-cache were not reachable from this Mac; the $456.27 / 418-call figure comes from the published briefing footer. Confirm on legion and check whether the 22 failed attempts (418-396) were billed before failing the quality gate.
- Which public telemetry is intended as a feature? The SPA renders the d7/h5 gauges (client-app.js:14842) and the inverter bars (:15428), so usageLimits, contextUsage, sysmetrics process names and os/kernel may be deliberate transparency; CRITIC-03's minimisation items reduce to path scrubbing plus key operations if the owner wants them kept.
- Lake artifact cache maturity on v4.30.0-rc1: PackageConfig's doc carries no 'experimental' label but says cached targets leave the usual build directory; the interaction with Mathlib's `lake exe cache get`, with `lean4checker`/kernel replay (QA-5) and with the 18 path-dependent scripts needs a one-worktree trial before repo-wide adoption.
- FOOTPRINT-08's ~18 GB reclaim estimate relies on `du`; the worktree .lake copies were made with APFS clonefile (`cp -c`, setup-worktree.sh:40-41), so unchanged Mathlib blocks may already be physically shared and the real reclaimable space is unknown without df before/after.
- Per-script cost inside Phase A cannot be derived from the logs (no events between +0 s and +216 s); CRITIC-05's timers are the prerequisite for naming the dominant detectors.
- Of the module papers' Open Problem blocks, 57 named declarations match nothing in .sorry-db under my first-<code>-tag heuristic; whether they were renamed, proved-and-vanished (the provenance census lists 132 vanished) or simply mis-extracted needs the freshness audit proposed in CRITIC-04.
- Whether the owner wants a second transcript copy inside the checkout at all (the hook is global in ~/.claude/settings.json and also fires in other projects); redirecting it is outside this repository's governance.

