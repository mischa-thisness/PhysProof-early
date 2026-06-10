# Comprehensive Audit & Improvement Proposal — 2026-06-10

**Scope:** full project — Lean4 library (292 modules), ~223 tooling scripts,
Cloudflare Workers dashboard, autonomous session loop, state databases,
deploy pipeline, plus three gap-round surfaces (backup/DR, test suite, licensing).

**Method:** three multi-agent workflow waves, 177 agents total. Nine
parallel finders (3 security / 3 performance / 3 reliability surfaces) +
a completeness critic that opened three gap rounds. **Every finding was
adversarially re-verified by an independent agent that had to reproduce
the evidence from the actual files** (HIGH-severity claims required two
independent confirmations). Verifiers recalibrated severity for this
project's real threat model: single-user research machine, public
read-mostly dashboard.

**Tally:** 102 findings raised → **91 confirmed**, 1 contested
(documented-intentional), 10 rejected by verifiers. Confirmed severity:
**5 high / 27 medium / 46 low / 14 info** (most table rows below carry
the *verifier-adjusted* severity, which is often lower than the finder's
claim — and in one honesty-critical case, higher).

Full evidence, impact, and per-finding recommendations:
[`comprehensive-audit-2026-06-10-findings.json`](comprehensive-audit-2026-06-10-findings.json)
(same directory, 92 entries, includes verifier notes).

---

## Executive summary

The April 2026 security audit's fixes have **held**: CSP, SRI, CORS
pinning, DOMPurify sanitization, auth on all 11 write endpoints, gitleaks,
and the mktemp hardening were all re-verified intact. The worker's
security posture is genuinely good. This audit's confirmed risks
concentrate elsewhere, in four themes:

1. **Durability, not security, is the project's biggest exposure.**
   The `origin` remote (Forgejo) runs on `localhost` — the same NVMe
   partition as the working tree. Every "pushed to origin" durability
   guarantee in the lifecycle is a same-disk copy. The only off-machine
   copy is sourcehut, which is synced with an unconditional
   `git push --force`. The cross-session memory corpus (96 files) and
   44 plan files have **zero** copies anywhere — no VCS, no sync, no
   backup. One disk failure plus one mirror mishap loses 646 sessions
   of work permanently.

2. **Fail-open verification gates, everywhere.** `make deploy` exits 0
   when post-deploy verification detects broken production; smoke tests
   short-circuit `/api/*` to empty JSON; `session-loop.sh` discards the
   exit codes of `end-session.sh`/`start-session.sh`; `lean-oracle.sh`
   (behind `make build`) always exits 0 *and* misprints clean builds as
   failed; 11 of 24 `make integrity` checks swallow exit codes with
   `|| true`; the honesty self-test can't fail any caller. The pattern:
   the project distinguishes "checked and passed" from "never checked"
   rigorously in its Lean discipline, but its tooling frequently doesn't.

3. **Two real holes in honest-count integrity** — the project's core
   scientific claim. (a) Deleting or renaming a Lean file with open
   sorrys silently flips them to `done` ("genuine proofs") — verifier
   *raised* this to HIGH. (b) A corrupt `.sorry-db` is silently wiped to
   empty on the next scan and the backup is overwritten with the corrupt
   copy — reproduced end-to-end in a sandbox. Both are S-effort fixes.

4. **One over-scoped credential.** Deploys use the Cloudflare **Global
   API Key** (full account control, not scopeable, not independently
   revocable), cached in the desktop keyring and exercised by the
   unattended loop on every iteration. A scoped Workers+KV token is a
   one-hour replacement.

Performance findings are real but bounded: the `/live` poll ships a 3 MB
JSON every 5–10 s with an ETag that never matches (~200–400 MB/hr per
open tab); the worker bundle carries ~2 MB of paper HTML as JS strings;
telemetry daemons do ~300–400k KV writes/month; 46 Lean modules
`import Mathlib` wholesale (51 % of the library transitively elaborates
against all of Mathlib); and 162 MB of the 304 MiB git pack is
mobile-audit screenshots that are still being committed.

---

## What is already solid (60 verified positives, condensed)

- **Worker security:** all 11 state-mutating endpoints auth-gated with
  body-size caps; path/KV-key params allowlisted or regex-validated;
  DOMPurify on every SVG/innerHTML sink; CORS pinned to the production
  origin; full security-header set on every HTML/SVG route. April-audit
  fixes C1/C2/C3/H1/H4/H5/M6/M10/H8 all verified still in place.
- **Secrets:** `.env` 0600 and never in history; env → keyring → 1Password
  resolution; auth headers via umask-077 mktemp, never argv; gitleaks
  pre-commit active with a one-token allowlist.
- **Supply chain:** lean-toolchain + every lake dep pinned to exact revs;
  package-lock committed; 0 production npm vulnerabilities; exact-version
  CDN URLs with SRI in the dashboard shell.
- **Build system:** orphan-module guard does a real transitive
  reachability walk (292/292); worktrees get the 20 G olean cache via
  btrfs reflink; the flock build wrapper holds the lock on an inherited
  fd (auto-release on death); session starts skip rebuilds via a
  freshness stamp.
- **Lifecycle:** `set -euo pipefail` + EXIT-trap cleanup in
  start/end-session; structured stop-reason logging; the `until [ -f ]`
  orphaning pattern is fully eradicated; activity log rotated at 10 k
  lines with event-aligned cuts.
- **Data layer:** `sorry-scan` writes tmp+rename with pre-write backup
  and post-write validation; `update-sorry.py`/`attempt-log.py` use
  unique tmp names; state DBs are git-tracked each session (multi-
  generation backup); KV holds only derived data.
- **Deploy:** esbuild-minify gate, V8 + Puppeteer post-deploy render
  checks against production, s576 KV-race fix in place, HTTPS-only sync.
- **Tests/licensing bright spots:** the planted-fraud honesty corpus is
  genuinely good adversarial testing; paper attribution is exemplary;
  dependency licenses are clean.

---

## The five HIGH findings

### H-1. Deploy uses the Cloudflare Global API Key *(security, effort M)*
`scripts/deploy-dashboard.sh:230` sends `X-Auth-Key` (legacy global key,
full account control: all zones, DNS, billing, key rotation) and caches
it to the auto-unlocked desktop keyring (lines 209–211). Exercised
unattended by `loop_publish` every iteration. The April audit checked
*where* credentials live, never their *scope*.
**Fix:** create a scoped API token (Workers Scripts:Edit + Workers KV
Storage:Edit, account-limited), switch the two curl sites to
`Authorization: Bearer`, `secret-tool clear` the global key, rotate it.

### H-2. Deleted/renamed Lean files silently convert open sorrys to "done" *(honesty, effort M — verifier RAISED from medium)*
`scripts/sorry-scan.sh:401-422` flips any disappeared entry to
`done` with no check that the file still exists; the re-derivation pass
just `continue`s on missing files. The headline "Done: 815 genuine
proofs" can be inflated by a file rename — exactly the silent overcount
Core Principle 5 exists to prevent, and none of the four honesty
detectors look here.
**Fix:** on disappearance, check `os.path.exists`; flip to a new
`orphaned` status when the file is gone and surface the count in scan
output. Backfill-audit existing `done` entries whose files are missing.

### H-3. `origin` is the same physical disk as the working tree *(durability, effort S)*
`~/.ssh/config`: `Host forgejo → HostName localhost`. Forgejo's data dir
and the repo share one NVMe partition. Sole off-machine copy: sourcehut,
synced via unconditional `git push --force` (a stale clone can silently
rewind the public mirror — separate confirmed finding). The configured
`forgejo-zima` host (192.168.8.126) is referenced by zero scripts.
**Fix:** `git remote add zima git@forgejo-zima:mischa/PhysProof.git`,
add it to `loop_publish` + end-session Phase D, switch sourcehut sync to
`--force-with-lease`, and add a mirror-lag integrity dimension.

### H-4. Memory corpus (96 files) and 44 plan files have zero copies *(durability, effort S)*
`~/.claude/projects/.../memory/` and `~/.claude/plans/` are not in any
VCS, not synced, not backed up, and no system-level backup exists on
this machine. Unlike the Lean corpus this knowledge is not
re-derivable: 600+ sessions of feedback directives, gotcha catalogs,
and build plans.
**Fix:** `git init` both paths, push to an off-machine private remote
(zima Forgejo or sourcehut private), wire the push into end-session
Phase E. Optionally `snapper create-config /home` for local snapshots.

### H-5. The one test that guards the paradigm dataset is red, and nothing runs it *(reliability, effort S)*
`scripts/extract-paradigm-data.py:93` globs `Validation/*.lean`
non-recursively; Validation/ now has 5 subdirectories. BellTest.lean —
one of the project's three pillars — and every subdirectory module have
silently vanished from the published `/api/paradigm` dataset.
`tests/test_paradigm_data.py` (41 tests, written precisely for this)
fails today with 5 failures — and is referenced by nothing, so it has
been failing invisibly since ~April.
**Fix:** make the glob recursive, refresh 3 stale thresholds, wire the
test into the same end-session block that regenerates the JSON.

---

## Contested (documented-intentional) — recorded, not proposed

**Budget gate fail-open / not wired into the loop** (`budget-guard.py`).
One verifier confirmed the mechanics, the other established it as a
deliberate, documented design: s320 removed shell-level budget stops,
the s397 charter forbids early loop termination, and s614 placed
enforcement in the agent's per-iteration protocol. Residual hardening
idea (LOW): `--check-pause` exits 0 on *stale/missing* telemetry, which
contradicts the s614 memo's own "never act on stale budget data"; a
date-aware staleness check (epoch in the `limits` line) is a separate
confirmed LOW finding and worth doing regardless.

---

## Remediation proposal — seven phases

Phasing favors (1) existential risk first, (2) honesty-critical second,
(3) everything else by value-per-effort. Effort: S < 1 h, M < 1 day,
L = multi-session. Items marked **[Mischa]** need a user decision per
AUTONOMY.md before execution; everything else is auto-executable in a
normal session.

### Phase 0 — Durability triage (1 session; mostly S)
| Action | Findings closed |
|---|---|
| Add zima as a second remote; wire into loop_publish + Phase D | H-3 |
| `--force-with-lease` for sourcehut + mirror-lag integrity check | H-3, RPO finding |
| `git init` + off-machine push for memory/ and plans/; wire into Phase E | H-4 |
| **[Mischa]** Create scoped CF token, swap deploy auth, clear keyring, rotate Global Key | H-1 |
| `snapper` config for /home + weekly rclone of untracked load-bearing paths | no-system-backup |
| Write docs/DISASTER-RECOVERY.md (untracked load-bearing paths: .env, hooks, memory) | restore-path finding |

### Phase 1 — Honest-count integrity (1 session; S/M)
- `sorry-scan.sh`: missing-file → `orphaned` not `done` (+ backfill audit of existing done entries) — **H-2**.
- `sorry-scan.sh`: fail loudly on unparseable existing DB; count-floor guard on rewrite; only overwrite `.bak` from a parsed-good source — closes the silent-wipe.
- `flock` on all `.sorry-db` writers + unique tmp names (pattern already exists in `lake-build.sh`); same for the daemon registry (3 writers share one tmp path).
- Same-filesystem mktemp for `heartbeats.md` / activity-log rotation (cross-fs `mv` from tmpfs is non-atomic today).
- Wire the honesty self-test into INTEGRITY_CHECKS so it can actually fail a session.

### Phase 2 — Fail-closed lifecycle (1–2 sessions; S/M)
- `make deploy`: exit non-zero when post-deploy verification fails; add 4–6 real API-route probes to the smoke test.
- Wire the 13 paper bundle scripts into deploy (`for b in scripts/bundle-*.js; do node $b; done`) — ends the recurring stale-paper class.
- `session-loop.sh`: capture end/start-session exit codes → `log_stop_reason`, fail-closed.
- `lean-oracle.sh`: port the `grep -c || echo 0` fix from lake-build.sh; propagate `$BUILD_EXIT`.
- `lake-build.sh`: never proceed unlocked on flock timeout; persist real exit codes in a sidecar instead of grepping the log; delete the dead `OTHER_PID` line.
- End-session staged-index guard (snapshot `git diff --cached --name-only` before/after staging; abort on foreign entries) — finally scripts the s575 discipline.
- Remove the two stale "85 % budget gate" texts (Makefile + generated protocol); add epoch timestamp to the `limits` line for date-aware staleness.
- Audit the 11 `|| true` integrity checks: each either propagates or is documented advisory.

### Phase 3 — Dashboard performance (1 session; M)
- `/api/state`: compute ETag from 2 KV reads and early-return 304 *before* the other 12; stop folding sysmetrics-bumped `last-activity` into the ETag for pollers that didn't request telemetry. (Verifier correction: payload is 67 % `current-state`, not sessions — fix the dominant key first.)
- SPA shell: content-hash ETag + `max-age=300, stale-while-revalidate`; move og-stats client-side. Same caching treatment for `/api/heartbeats` (1.2 MB served `no-store`, changes ~hourly).
- Session sync: re-put only the incoming chunk's `session:` keys (one-line fix, ~100× write reduction).
- Batch telemetry POSTs (daemons accumulate 2–5 min); skip the `last-activity` put for pure-telemetry events.
- **[Mischa]** Move paper HTML/figures from bundled JS strings to KV (drops worker bundle from 4.15 MB to ~2 MB; papers stop requiring redeploys). Worth a short design check first.

### Phase 4 — Repo, build & supply chain (1–2 sessions)
- Untrack `tests/mobile-audit*` PNGs + gitignore (162 MB of the pack; stops the bleeding without history rewrite).
- Move the three pre-commit guards into tracked `.githooks/` + `core.hooksPath` (re-asserted in start-session) — the Makefile comment already assumes this layout.
- MathJax: pin exact version + SRI across 10 `Papers/*/index.html`, regenerate bundles (the one true C1-class gap left).
- Re-pin wrangler exactly (L8 regression; clears the moderate `ws` advisory in the dev chain).
- Wire `lake exe cache get` into start-session/lake-build when toolchain/manifest changed; have setup-worktree.sh create/verify the quantumInfo symlink.
- **[Mischa]** Pin or vendor `../Lean-QuantumInfo` (currently an unpinned, locally-dirty path dep — a fresh clone cannot build; "every line typechecks" is certified against a state that exists nowhere in VCS). Commit the dirty SteinsLemma.lean first.
- **[Mischa]** The deferred April history purge (D2) has grown 6×: ~240 MB dead weight (two 100 MB workerd binaries + 110 versions of a 23 MB log). A git-filter-repo pass needs your sign-off + synchronized re-clone of both remotes; until then, the archive-rotation fix (commit monthly logs once, gzipped) stops the O(n²) growth.
- Delete or relocate `dashboard/.planning/physproof-studio` (5.2 GB stale build artifacts; also an unaudited second app with tracked lockfiles).

### Phase 5 — Tests & CI (1–2 sessions)
- Fix the paradigm glob + thresholds; wire `test_paradigm_data.py` into end-session — **H-5, do in Phase 0 if preferred; it is S and red today**.
- Triage the 12 orphaned test files: wire / fix-then-wire / delete. Add a `make test` umbrella.
- Wire `test-bound-widening.sh` (a model regression test, currently orphaned) into INTEGRITY_CHECKS.
- Rewrite `test-briefing-composition.py` against the current briefing contract; wire into start-session.
- Minimal sourcehut `.builds` manifest: syntax tier (py_compile / bash -n / node --check / paradigm test) so *something* off-machine validates every push.
- (L) Golden-corpus regression test for the sorry-db write path + classify-proof-kind, extending the planted-fraud pattern.

### Phase 6 — Licensing & IP hygiene (½ session + decisions)
- Add Apache-2.0 text for the verbatim Mathlib PR backport (SchurHadamard) + a NOTICE/THIRD-PARTY file; OFL text for the vendored JetBrains Mono.
- **[Mischa]** Resolve the licensing split: 40 Lean files carry Apache-2.0/other headers inside a repo-wide CC0 dedication; Claude.Nature.md declares CC-BY-SA inside CC0. Pick the intended scheme; the audit only flags the contradiction.
- State the inbound contribution license in CONTRIBUTING.md.

---

## Full findings tables

### High (5)

| # | Sev | Cat | Effort | Finding | Primary file |
|---|-----|-----|--------|---------|--------------|
| 1 | high | secu | M | Deploy uses the Cloudflare Global API Key — over-scoped, keyring-cached, loop-exercised | `scripts/deploy-dashboard.sh:230` |
| 2 | high | qual | M | Deleting/renaming a Lean file with open sorrys silently marks them 'done' | `scripts/sorry-scan.sh:401-422` |
| 3 | high | reli | S | Entire 646-session corpus has one off-machine copy; 'origin' is the same physical disk | `~/.ssh/config:20-22` |
| 4 | high | reli | S | Memory corpus (96 files) + 44 plan files: zero copies anywhere | `~/.claude/.../memory/` |
| 5 | high | reli | S | Orphaned test_paradigm_data.py is red today on a real regression (Validation/ subdirs dropped from /api/paradigm) | `scripts/extract-paradigm-data.py:93` |

### Medium (27)

| # | Sev | Cat | Effort | Finding | Primary file |
|---|-----|-----|--------|---------|--------------|
| 1 | medium | secu | S | Untrusted Home Assistant API response interpolated into `python3 -c` (local code execution) | `scripts/push-inverter.sh:152-164` |
| 2 | medium | perf | S | Mobile-audit screenshot PNGs are 53% of the git pack (162 MB) and are still being committed | `.gitignore:58` |
| 3 | medium | reli | S | No paper bundle step is wired into any deploy path — all 13 served paper assets depend on manual regeneration | `scripts/deploy-dashboard.sh:33` |
| 4 | medium | reli | S | make deploy exits 0 even when post-deploy verification detects broken production — autonomous loop reports success on a broken site | `scripts/deploy-dashboard.sh:445` |
| 5 | medium | reli | M | Smoke tests never exercise API routes — /api/* is short-circuited to empty JSON, so a broken API ships invisibly | `tests/dashboard-smoke.js:81` |
| 6 | medium | reli | S | make build / make check (lean-oracle.sh) always exits 0 and misreports clean builds as failed | `scripts/lean-oracle.sh:29` |
| 7 | medium | perf | M | /api/state live poll ships a 3.0 MB JSON (569 KB gz) every 5-10 s, and the ETag 304 path still performs all 14 KV reads | `dashboard/src/api/routes.js:80` |
| 8 | medium | reli | S | Corrupt .sorry-db silently wipes all 815 done-entry provenance on next scan, and the backup is overwritten with the corrupt copy | `scripts/sorry-scan.sh:105-115` |
| 9 | medium | secu | S | MathJax loaded on all live paper pages with no SRI and a floating version tag (C1-class gap) | `Papers/awareness/index.html:16` |
| 10 | medium | reli | M | Lean build depends on an unpinned, locally-dirty path dependency (../Lean-QuantumInfo) | `lakefile.toml` |
| 11 | medium | reli | S | lake-build.sh lock-wait times out at 600s and then 'proceeds anyway' — the stampede guard disables itself exactly during long builds | `scripts/lake-build.sh:61` |
| 12 | medium | reli | S | Worktree builds depend on an unmanaged hand-made symlink for the quantumInfo path dependency | `lakefile.toml:21` |
| 13 | medium | perf | M | SPA shell (572 KB gz, ~1.5 MB raw) is rebuilt and re-downloaded on every page view due to Cache-Control: no-cache and no ETag | `dashboard/src/index.js:437` |
| 14 | medium | perf | S | Session sync write amplification: every POST /api/sessions chunk rewrites ~100+ per-session KV keys | `dashboard/src/api/routes.js:519` |
| 15 | medium | reli | M | session-loop.sh discards exit codes of end-session.sh and start-session.sh — integrity failures silently roll into the next iteration | `scripts/session-loop.sh:498` |
| 16 | medium | reli | M | s575 shared-git-index hazard still unguarded: end-session Phase D blanket-stages whole directories then bare-commits the entire index | `scripts/end-session.sh:1251` |
| 17 | medium | reli | S | lake-build.sh: 600s lock-wait timeout deliberately falls through to a concurrent build, and cached exit codes are inferred from grep | `scripts/lake-build.sh:61` |
| 18 | medium | reli | S | Off-machine RPO: nominally one session, unbounded under silent failure, and rewindable to negative by the force-push | `/home/mischa/projects/PhysProof/scripts/end-session.sh:1352` |
| 19 | medium | reli | M | No system-level backup of any kind exists on legion-cachy — not even local snapshots | `/etc/snapper/configs` |
| 20 | medium | reli | M | Restore-from-clone path is undocumented and silently drops the honesty/secret-scanning guards | `/home/mischa/projects/PhysProof/.git/hooks/pre-commit:1-7` |
| 21 | medium | qual | S | The honesty-machinery self-test — the only regression harness for the project's core scientific claim — cannot fail any caller on any invocation path | `/home/mischa/projects/PhysProof/scripts/end-session.sh` |
| 22 | medium | qual | M | 12 of 15 test files in tests/ are referenced by nothing: no Makefile target, no lifecycle script, no hook | `/home/mischa/projects/PhysProof/tests` |
| 23 | medium | reli | M | test-briefing-composition.py asserts a briefing format that no longer exists; compose-briefing.py (2315 lines, honesty-critical, changed 6 days ago) has zero working coverage | `/home/mischa/projects/PhysProof/tests/test-briefing-composit` |
| 24 | medium | reli | M | Zero CI on any remote: no .github/workflows, no sourcehut .builds manifest, no Forgejo Actions — nothing off-machine ever validates a push | `/home/mischa/projects/PhysProof/.git/config` |
| 25 | medium | qual | S | scripts/test-bound-widening.sh — the regression test for the pre-commit bound-widening gate — is itself orphaned | `/home/mischa/projects/PhysProof/scripts/test-bound-widening.` |
| 26 | medium | qual | L | The sorry-db write path, classify-proof-kind.py, and the emit pipeline — the most honesty-critical tooling — have no regression coverage at all | `/home/mischa/projects/PhysProof/scripts/update-sorry.py` |
| 27 | medium | qual | S | Verbatim Apache-2.0 Mathlib PR backport redistributed without the Apache-2.0 license text; its header points at a LICENSE file that is actually CC0 | `PhysProof/Mathlib/SchurHadamard.lean:2-4,14` |

### Low (46)

| # | Sev | Cat | Effort | Finding | Primary file |
|---|-----|-----|--------|---------|--------------|
| 1 | low | secu | S | SRI regression: KaTeX scripts dynamically loaded into shell.js have no integrity attribute | `dashboard/src/html/shell.js:10993` |
| 2 | low | reli | M | No rate limiting on expensive unauthenticated GET endpoints; in-memory limiter is per-isolate | `dashboard/src/api/routes.js:1089` |
| 3 | low | secu | L | CSP allows 'unsafe-inline' in script-src, neutralizing CSP as an XSS control | `dashboard/src/index.js:33` |
| 4 | low | secu | S | Markdown link renderer has no URL-scheme allowlist (javascript: href) | `dashboard/src/html/shell.js:5034` |
| 5 | low | secu | M | Sync key and HA token passed as curl CLI args (visible in `ps aux`) — partial regression of prior audit's stdin pattern | `scripts/push-dashboard.sh:845` |
| 6 | low | secu | S | Long-lived Home Assistant token transmitted over plaintext HTTP | `scripts/push-inverter.sh:112` |
| 7 | low | perf | S | dashboard/.planning/physproof-studio holds 5.2 GB of stale, untracked build artifacts | `dashboard/.planning/physproof-studio` |
| 8 | low | perf | S | Duplicate nested Mathlib build inside the quantumInfo lake package (6.8 GB) | `.lake/packages/quantumInfo/.lake/packages` |
| 9 | low | perf | S | Daemon activity logs (41 MB and growing ~10-23 MB/month) are tracked in git and committed ~100×/month | `JOURNAL/activity-archive` |
| 10 | low | perf | M | Deferred history purge from the April audit has grown 6×: ~240 MB of the 304 MiB pack is dead weight | `SECURITY-AUDIT.md:172` |
| 11 | low | qual | S | .sorry-db.prev-briefing — a byte-near-identical copy of .sorry-db — is tracked and committed every session | `.sorry-db.prev-briefing` |
| 12 | low | reli | S | SourceHut mirror sync is an unconditional `git push --force` — a stale clone silently rewinds the public mirror | `scripts/sync-sourcehut.sh:23` |
| 13 | low | reli | M | Worker config split-brain: production deploy bypasses wrangler.toml; compatibility_date/account/KV IDs duplicated; orphan root wrangler.papers.jsonc remains a known footgun | `scripts/deploy-dashboard.sh:251` |
| 14 | low | reli | S | Budget gate is fail-open and not wired into the loop: unknown/stale telemetry both return 'work allowed' | `scripts/budget-guard.py:219` |
| 15 | low | qual | L | Git history carries ~200MB of accidentally-committed workerd binaries plus 110 re-committed versions of a 23MB log; pack is 304MiB and growing | `JOURNAL/activity-archive/activity-2026-05.log` |
| 16 | low | perf | L | 46 modules import Mathlib wholesale; 51% of the library transitively elaborates against all of Mathlib | `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:1` |
| 17 | low | perf | S | No automated `lake exe cache get` anywhere in the lifecycle — a toolchain/Mathlib bump sends the unattended loop into an hours-long source build | `docs/SESSION-PROTOCOL.md:14` |
| 18 | low | perf | M | Worker bundle is 4.15 MB (1.34 MB gz) with ~2 MB of static paper HTML/figures compiled in as JS strings | `dashboard/src/index.js:10` |
| 19 | low | perf | M | Telemetry daemons generate ~300-400k KV writes/month steady-state, each sysmetrics tick a read-modify-write of the whole ring | `dashboard/src/api/routes.js:213` |
| 20 | low | reli | S | budget-guard staleness detection aliases at 24h: a day-old limits line can read as 0s old | `scripts/budget-guard.py:56` |
| 21 | low | reli | M | Daemon kill-by-PID has no identity verification — PID reuse after reboot can kill an unrelated process | `scripts/emit-sysmetrics.py:92` |
| 22 | low | reli | M | Daemon registry and PID files have no locking: concurrent read-modify-write and a TOCTOU singleton race | `scripts/start-daemons.sh:21` |
| 23 | low | qual | S | Autonomous agent receives contradictory budget-stop instructions: Makefile and the generated protocol still describe the retired 85% gate | `Makefile:197` |
| 24 | low | reli | S | No file locking on any state DB; two concurrent scans share the fixed tmp path .sorry-db.tmp and can install interleaved JSON | `scripts/sorry-scan.sh:645` |
| 25 | low | reli | S | Daemon registry: three writers race on the same file AND the same tmp path; a clobbered heartbeat triggers `kill` of a healthy daemon | `scripts/start-daemons.sh:83-87` |
| 26 | low | reli | S | heartbeats.md (1.5MB source of truth) is rewritten via cross-filesystem mv from /tmp — non-atomic; crash truncates the full heartbeat history | `scripts/emit-heartbeat.sh:183-191` |
| 27 | low | reli | M | activity.log rotation and emit-queue flush silently drop events appended during their read-rewrite window | `scripts/rotate-activity-log.sh:66-104` |
| 28 | low | secu | S | Regression of audit fix L8: wrangler back on a caret range, and the locked dev chain carries a known-vulnerable ws | `dashboard/package.json:13` |
| 29 | low | secu | S | All three pre-commit security/integrity guards live only in untracked .git/hooks — one re-clone away from silently disappearing | `.git/hooks/pre-commit` |
| 30 | low | reli | S | lake-build.sh cache-reuse path infers the other build's exit code by grepping the log, and dead OTHER_PID code file-locks a file literally named '9' | `scripts/lake-build.sh:83` |
| 31 | low | qual | M | check-imports.sh generates an importGraph-based redundancy checker that is never executed — the advertised analysis silently doesn't run | `scripts/check-imports.sh:21` |
| 32 | low | perf | M | Global maxHeartbeats = 500000 (2.5x default) in lakefile.toml masks slow elaboration library-wide | `lakefile.toml:12` |
| 33 | low | perf | S | PostToolUse hook runs `lake env lean --version` (~0.31 s) on every .lean Write/Edit and validates nothing about the file | `.claude/settings.json:45` |
| 34 | low | perf | S | /api/heartbeats serves ~1.2 MB raw (538 KB gz) with Cache-Control: no-cache, no-store for content that changes about once per hour | `dashboard/src/api/routes.js:322` |
| 35 | low | perf | S | push-inverter daemon spawns ~50 processes and 25 sequential HTTP round-trips to Home Assistant per 60 s tick | `scripts/push-inverter.sh:118` |
| 36 | low | reli | S | Failure notification terminates at best-effort dashboard emits — no escalation path when the loop degrades unattended | `scripts/session-loop.sh:192` |
| 37 | low | reli | S | Six state files are written with in-place open('w') instead of the repo's own tmp+rename standard | `scripts/strategy-index.py:447` |
| 38 | low | reli | S | sorry-db-guard.sh is a staleness warner only: WARN by default, swallows scanner failure, and mutates .sorry-db as a pre-commit side effect — it cannot catch the data-loss modes above | `scripts/sorry-db-guard.sh:64-88` |
| 39 | low | reli | S | 457 MB of raw session transcripts — the deepest provenance layer — are single-copy on the dying disk | `/home/mischa/.claude/projects/-home-mischa-projects-PhysProo` |
| 40 | low | reli | S | .env (10 secrets) is single-copy, but every secret is recoverable by rotation — RTO hours, no permanent loss | `/home/mischa/projects/PhysProof/.env` |
| 41 | low | qual | S | 11 of the 24 advertised `make integrity` checks swallow their exit codes with `\|\| true` — nearly half the integrity suite cannot fail it | `/home/mischa/projects/PhysProof/Makefile` |
| 42 | low | qual | S | Hard bit-rot in the orphaned puppeteer probes: flipbook-smoke.js targets a deleted directory; test-validated-modal.js cannot fail by design | `/home/mischa/projects/PhysProof/tests/flipbook-smoke.js` |
| 43 | low | qual | S | 40 Lean files carry copyright headers that contradict the repo-wide CC0 dedication (32 claim Apache-2.0 'as described in the file LICENSE', 22 claim 'All rights reserved') | `PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.` |
| 44 | low | qual | S | No NOTICE / THIRD-PARTY / ATTRIBUTIONS file; the README's blanket one-line CC0 claim admits no exceptions despite at least four classes of non-CC0 content | `README.md:529-531` |
| 45 | low | qual | S | Claude.Nature.md declares itself CC-BY-SA 4.0 inside the CC0-dedicated repo — a share-alike license the blanket dedication contradicts; the file is also republished live | `Claude.Nature.md:4-5` |
| 46 | low | qual | S | Quoted third-party texts in published papers (Chiang's Atlantic essay, Jaimungal's plenary) are swept under the repo-wide CC0 label, including in compiled served assets | `Papers/chiang-reply/index.html:90,98,494; Papers/in-verse-el` |

### Info / observations (14)

| # | Sev | Cat | Effort | Finding | Primary file |
|---|-----|-----|--------|---------|--------------|
| 1 | info | secu | S | Papers static-asset worker (wrangler.papers.jsonc) serves HTML with no security headers | `wrangler.papers.jsonc:8` |
| 2 | info | reli | S | loop_publish pushes origin only — sourcehut omitted from the loop's durable-publish guarantee, and end-session's sourcehut failure is reduced to one log line | `scripts/session-loop.sh:189` |
| 3 | info | secu | S | Regression of SECURITY-AUDIT L8: wrangler unpinned back to a caret range (^4.85.0) | `dashboard/package.json:13` |
| 4 | info | secu | S | Repo-controlled paths interpolated into inline Python in deploy/sync | `scripts/push-dashboard.sh:307-312` |
| 5 | info | perf | S | Session-start milestone axiom trace runs 5 sequential `lake env lean` elaborations, re-loading the same import trees | `scripts/start-session.sh:633` |
| 6 | info | qual | S | Audit doc drift: H9's 'generated DB files untracked' fix was deliberately reversed but SECURITY-AUDIT.md still records it as fixed | `.gitignore:78` |
| 7 | info | qual | S | A second, unaudited application (physproof-studio: Rust + 2 npm lockfiles + 5.2GB build artifacts) lives tracked inside dashboard/.planning | `dashboard/.planning/physproof-studio/Cargo.lock` |
| 8 | info | perf | S | Scan/tooling hot path is healthy — full-repo re-parse is cheap and session-start is parallelized (observation) | `scripts/sorry-scan.sh:154` |
| 9 | info | qual | S | Prior-audit fix H9 (untrack generated DBs) was deliberately reverted but SECURITY-AUDIT.md still records it as fixed | `.gitignore:76-78` |
| 10 | info | reli | S | Only `main` is mirrored off-machine: all 6 tags and ~10 branches live solely on the same-disk pair | `/home/mischa/projects/PhysProof/scripts/sync-sourcehut.sh:23` |
| 11 | info | qual | S | The dashboard smoke test is advertised as 'the gate: pass before commit' but no hook or target enforces it — it is an instruction to the agent | `/home/mischa/projects/PhysProof/docs/DASHBOARD-GUIDE.md` |
| 12 | info | qual | S | Vendored JetBrains Mono woff2 fonts (SIL OFL 1.1) redistributed and served without the OFL license text or copyright notice anywhere in the repo | `dashboard/src/fonts/ (jetbrains-mono-v21-latin-{regular,600,` |
| 13 | info | qual | S | CONTRIBUTING.md never states the inbound license — contributions are not explicitly dedicated to CC0 | `CONTRIBUTING.md:1-139` |
| 14 | info | qual | S | Embedded base64 JPEG ('hyper-flag') in the dashboard shell has no provenance or license note | `dashboard/src/html/shell.js:4563` |

---

## Appendix — findings rejected by adversarial verification (10)

Each was re-checked against the cited files and found not to reproduce,
already mitigated, or an intentional documented tradeoff:

- (sec-dashboard) Unauthenticated POST /api/data/:dataset/refresh triggers outbound fetches and KV writes
- (sec-dashboard) Public /api/state exposes API token budget, host system metrics, and home power/telemetry
- (perf-repo) Per-session commit weight ~16 MB compressed per 100 commits, dominated by whole-file snapshots of heartbeats.md and regenerated report JSONs
- (perf-repo) Misc untracked scratch accumulations: .forensic-2026-05-27 (19 MB), .hyperresearch.db (23 MB), tests/node_modules (46 MB), .venv (742 MB)
- (rel-deploy) KV data sync failures are completely silent — kv_put_file swallows errors and success is reported unconditionally
- (sec-scripts) Predictable /tmp usage-cache path written via shell redirect (symlink-follow / cache poisoning)
- (sec-supplychain) Worker CSP blocks the Google Fonts stylesheets that every live paper page requests
- (perf-build) make integrity spawns three separate full-environment `lake env lean` evals concurrently
- (sec-scripts) `eval` of grepped .env lines in sync scripts
- (gap:backup-disaster-recovery-for-the-613-ses) Gitignored research artifacts with no second copy: forensic raw snapshot is the only non-regenerable piece

## Appendix — method notes

- Wave 1 (94 agents): 9 finders + per-finding adversarial verifiers; a
  rate-limit window killed ~50 verifiers mid-flight. Findings with zero
  collected verdicts were NOT counted as rejected — they were re-queued.
- Wave 2 (83 agents): re-verified all 48 unresolved findings (HIGH claims
  got 2 independent verifiers) and ran the completeness critic, which
  opened the three gap rounds (backup/DR, test suite, licensing).
- Verifiers reproduced evidence directly: re-ran greps, measured live
  endpoint sizes, sandbox-reproduced the .sorry-db wipe and the
  lean-oracle exit-code bug, and checked DIRECTIVES/charter docs for
  intentional-design exonerations before confirming anything.

