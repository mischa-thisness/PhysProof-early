# Research records, reports and local state

The classification is executable: `python3 scripts/repo_state.py` inventories
tracked root dotfiles with SHA-256 hashes; `--check` rejects the explicit local
allowlist if accidentally tracked again. New unknown files default to retained
research state, never automatic deletion. Classification does not grant permission
to delete history.

| Kind | Treatment | Examples |
|---|---|---|
| Research state | Track and preserve; append immutable history | sorry/admission databases, refuted axioms, decisions, proposals, journals, attempt history, historical logs |
| Reports | Retain legacy paths; archive verification snapshots with input identity | honest-count reports, integrity reports, generated dashboard summaries |
| Local | Ignore; recreate locally | process registry, locks, emission dedup cache, prior-briefing cache, build/checker stamps |
| Configuration | Track | ignore rules, secret-scanner rules, environment template |

The s920 migration untracks only twelve named local files listed in
`scripts/repo_state.py:LOCAL`. `git rm --cached` retains their working files and
all history. It does not remove research logs or a database merely because a
script also writes it. Fresh checkouts must earn their own build stamp.

Legacy report paths are APIs used by scripts and dashboard readers. Moving them
all at once would break those consumers. `.state/MIGRATION-SURFACE.md` is a
historical migration audit, not a current count or an approved deletion list.
New cache and audit tools should use `.state/cache/` and `.state/audits/`.
The explicitly listed `dashboard/src/data/openai-math.json` is also a generated
report: the dashboard build regenerates it from tracked research receipts.
Those authored inputs remain source; this exception does not cover other
dashboard files. Verification records and snapshots the regenerated catalogue.

`verify-checkout.py` records the initial commit/tree, dependency revisions, command
logs and before/after state hashes. It copies report outputs into its receipt
bundle. Each snapshot is explicitly an observation of those bytes after the
listed commands, **not** a claim that every cached report was freshly generated.
A source edit during checks invalidates the exact-source result. Changes to
research/report state are listed so reviewers can inspect generated effects.

CI bundles are downloadable on successful SourceHut jobs and expire under the
provider's retention policy. Failed runs print the receipt in their job log;
SourceHut does not upload artifacts for failed jobs. Archive a verified release's
bundle and SHA-256 under a durable release/evidence destination before expiry.
Receipt directories are create-only and not committed into the source they verify.
