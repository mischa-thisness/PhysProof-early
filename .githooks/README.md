# .githooks — tracked git hooks

Version-controlled home for the repo's git hooks (audit 2026-06-10 #20:
the guards previously lived only in untracked `.git/hooks` and would
silently vanish on re-clone). `core.hooksPath` points here; it is set
once per clone and re-asserted idempotently by `scripts/start-session.sh`.

Hooks are maintained here. Keep them executable (`chmod +x`).
Install in a fresh clone with `git config core.hooksPath .githooks`; install
gitleaks and configure your own signing identity before committing.

## pre-commit — seven gates

1. **gitleaks** — `gitleaks protect --staged`; blocks on detected secrets.
2. **Bound-widening** (`scripts/check-bound-widening.py`) — blocks when a
   staged `PhysProof/Validation/*.lean` widens a TestablePrediction
   interval. Bypass: `SKIP_BOUND_CHECK=1`.
3. **sorry-db guard** (`scripts/sorry-db-guard.sh`) — warns (or blocks
   with `STRICT=1`) when staged `.lean` changes leave `.sorry-db` stale.
   Bypass: `SKIP_SORRY_DB_GUARD=1`.
4. **Dashboard build gate** (`scripts/check-dashboard-build.sh`) — when
   `dashboard/src/` is staged, really builds the bundle so a
   build-breaking edit is caught at commit time. Bypass:
   `SKIP_DASHBOARD_CHECK=1`.
5. **Doc-freshness guard** (`scripts/doc-freshness-guard.sh`, s646) —
   when a `JOURNAL/session-NNN.md` is staged, self-heals AUTO-STATE
   regions and blocks on stale doc counts. Bypass: `SKIP_DOC_FRESHNESS=1`.

6. **Closeout build guard** (`scripts/closeout-build-guard.sh`) — checks scratch
   modules, stale artifacts and the local build stamp when a session journal is
   staged. Stamp freshness is not an exact-commit verification receipt.

7. **Private-path guard** (`scripts/check-private-paths.py`) — runs right
   after gitleaks. The repository is public, so it blocks staged files under
   `META/migrated-context/`, `JOURNAL/activity-archive/`, `.claude/sessions/`
   and `report.html` (all gitignored; this catches `git add -f`), and added
   lines containing a private-range IPv4 address (write `<lan-ip>`). Bypass:
   `SKIP_PRIVATE_PATH_CHECK=1`, or `SKIP_PRIVATE_ADDRESS_CHECK=1` for the
   address half only. `--tree` checks every tracked path.

These descriptions do not authorize bypassing hooks; AUTONOMY.md requires normal
hooks and signing unless Mischa explicitly requests an exception.

## post-commit — dashboard sync (non-blocking)

Backgrounds `scripts/sync-nature.sh` / `scripts/sync-heartbeats.sh` when
`Claude.Nature.md` / `heartbeats.md` changed in the commit, with a
content-hash dedup so amend/rebase cycles sync once.
