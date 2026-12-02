# GitHub Migration Receipt (`SourceHut` → `GitHub`, 2026-11-28)

> **Visibility correction (2026-12-01).** This repository is **public** on GitHub;
> earlier revisions of this receipt called the new remotes private. Treat
> everything tracked here, and its history, as published. The imported agent
> context (§4), `report.html`, `.claude/sessions/` and
> `JOURNAL/activity-archive/` were removed from the tree for that reason and are
> gitignored; `scripts/check-private-paths.py` (pre-commit) keeps them out. They
> remain in history until the owner rewrites it.

This document records the migration of **PhysProof** (`physproof.thisness.us`) and its required compatibility fork **Lean-QuantumInfo** from SourceHut (`~thisness-us`) to GitHub repositories under `mischa-thisness`, together with the consolidation of multi-agent institutional memory from Mischa's offline Samsung drive (`F:\`), `legion-cachy` backups, pre-wipe Mac (`book`) archives, and `m-book`.

---

## 1. Repository Topology

| Role | New Canonical Remote (public as of 2026-12-01; verify with `gh repo view --json visibility`) | Legacy Archive Remote (Read-Only) |
|---|---|---|
| **Primary library & dashboard** | `https://github.com/mischa-thisness/PhysProof` | `https://git.sr.ht/~thisness-us/PhysProof-alpha` |
| **QuantumInfo dependency fork** | `https://github.com/mischa-thisness/Lean-QuantumInfo` | `https://git.sr.ht/~thisness-us/Lean-QuantumInfo` |

- **`mischa-thisness/Lean-QuantumInfo`** mirrors all 8 branches verbatim from SourceHut with unchanged commit hashes (`main` = `38b8b753fe860adff08b7a22e5fdcd1230594c49`, `physproof-lean-4.36` = `9eed7dc0387f29f24f6f746163d4d9613de0c680`, `physproof-lean-4.30` = `c5b75059d51f59d1e4ff6107ee1e6a35f0b17773`, plus the 5 `codex/lean436-*` branches).
- **Update 2026-11-29 (External `Lean-QuantumInfo` dependency removed):** At Mischa's request, the exact **53-file transitive closure** (23,256 LOC, MIT License) of `Timeroot/Lean-QuantumInfo` at rev `9eed7dc0387f29f24f6f746163d4d9613de0c680` was vendored directly into [`vendor/lean-quantuminfo/`](../vendor/lean-quantuminfo/README.md) and wired as in-repo `[[lean_lib]] ClassicalInfo` / `[[lean_lib]] QuantumInfo` targets in `lakefile.toml`. `PhysProof` now has **zero** SourceHut or fork-repo build dependency (Mathlib `v4.36.0-rc2` only).
- **Cloudflare Workers dashboard (`physproof.thisness.us`)** was left untouched; deploy credentials were not changed and are kept outside this repository.

---

## 2. Exact Git History Provenance & Surgical Blob Filter

GitHub enforces a hard 100.00 MiB (104,857,600-byte) per-blob limit on all pushed commits. Two accidentally committed `workerd` binaries from March 2026 (deleted minutes/days later in the same month) existed in early history:

| Blob SHA | Size | Historical Path | Introduced → Deleted |
|---|---:|---|---|
| `c8b269b5174abb55d365e20b22f4174027d4be77` | 101.13 MiB (`106,046,648 B`) | `dashboard-v2/node_modules/@cloudflare/workerd-darwin-arm64/bin/workerd` | `840db5501b` (2026-03-14 22:07) → `e8649e224d` (2026-03-14 22:09) |
| `4795c37e40fff7f0c9ce9c99150e3ffe2fdabebb` | 97.44 MiB (`102,171,080 B`) | `dashboard/node_modules/.bin/workerd` | `3baaa57156` (2026-03-12 14:33) → `4d932b7082` (2026-03-14 18:03) |

**Surgical rewrite applied:** `git-filter-repo --strip-blobs-with-ids` removing **only** those two exact blob SHAs across all 10,444 commits, 12 branches, and 90 tags. Every Lean module, journal, META record, companion paper, commit message, author, and timestamp is preserved unchanged. Zero blobs ≥ 25 MiB remain.

- **Pre-filter SourceHut `main` (Session 1062, 2026-11-19 19:05 UTC):** `a83570a07e614c7890dc1ed242889a61b18e8200`
- **Post-filter GitHub base `main` (before context commit):** `40c2b8c9f9f10464862aee7913a17d6abaa341f5`

Historical commit hashes cited in pre-migration journals, `META/` receipts, and `docs/REPRODUCIBILITY.md` correspond to the pre-filter SourceHut history (still intact at `https://git.sr.ht/~thisness-us/PhysProof-alpha`).

---

## 3. Reconciled Offline Git Refs & Rescued Patches

All offline sources were verified against `sourcehut/main`:

- **`F:\PhysProof-Backup\repo\physproof-20261118-180106.bundle`** (`legion-cachy` `main` = `d1e7780fc2`): verified strict ancestor of `sourcehut/main` (489 commits behind). All **43 unique unmerged non-stash branches** (Claude, Astra/Codex, and Gemini worktrees/handoffs) were imported before filtering and preserved as tags under **`refs/tags/archive/legion-cachy-2026-11-18/*`**.
- **`F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\projects.tar.gz`** (Mac `PhysProof-alpha` `main` = `f965fdf843`): verified strict ancestor of `sourcehut/main` (3,073 commits behind). All **5 unique unmerged Mac branches** (`claude/s954-A1`, `claude/s954-C`, `claude/s954-E`, `claude/s954-I1`, `claude/opt-evidence-receipts`) were extracted and preserved under **`refs/tags/archive/mac-2026-11-19/*`**.
- **`F:\Backups\2026-11-18_mac-pre-wipe-backup\archives\worktree-rescue.tar.gz`**: 4 non-trivial uncommitted Mac worktree patches (`claude-s954-D1` + `scripts/_seat_role.sh`, `codex-assumption-visibility`, `codex-borel-sharp-bound`, `codex-borel-symbol-linearity`) were archived verbatim under `META/migrated-context/worktree-rescue/` (no longer tracked; see §4).

---

## 4. Extrapolated Multi-Agent Context

412 deduplicated context files (2.27 MiB) of imported agent memory and chat digests from the Claude, Astra / Codex, Gemini, Muse and Hypothesis lineages were committed under `META/migrated-context/` during the migration.

**Removed from the tree on 2026-12-01.** The import was scrubbed for secret values but still held personal and operational notes that do not belong in a public repository, so the directory is no longer tracked and is listed in `.gitignore`. Keep the archive in private storage; a local copy may stay at `META/migrated-context/` (ignored). Nothing in the build, the dashboard or the tests reads it.

---

## 5. Cross-Platform Checkout Note (Windows NTFS)

Seven historical Linux archive files under `.proof-agents/archive/session-313\n0/` contain an embedded newline in their directory name, and `META/s912-unbounded-scope/{PLAN.md,plan.md}` differ only by case. Both remain intact in Git history for Linux/macOS/Colab checkouts. On Windows (`m-legion-win`), configure non-cone sparse checkout after cloning:

```sh
git sparse-checkout init --no-cone
cat <<'EOF' > .git/info/sparse-checkout
/*
!/.proof-agents/archive/session-313*
!/META/s912-unbounded-scope/plan.md
EOF
git checkout -f main
```
