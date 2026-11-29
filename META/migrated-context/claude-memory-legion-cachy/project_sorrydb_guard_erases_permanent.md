---
name: sorrydb_guard_erases_permanent
description: "s787 — the pre-commit sorry-db-guard's advised \"git add .sorry-db && amend\" erases all 26 proof_kind:permanent tags and meta.vacuous_count; scan does not classify"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7fdd4ec3-f2df-4052-9545-1a6e4ae3f9f0
  modified: 2026-08-03T20:40:05.062Z
---

The pre-commit `sorry-db-guard` rebuilds `.sorry-db` with `scripts/sorry-scan.sh`
and, when the hash drifts, tells you to `git add .sorry-db && git commit --amend
--no-edit`. **Following that advice erases data.** `sorry-scan.sh` does not write
the `proof_kind` field — `scripts/classify-proof-kind.py` does, as a separate
downstream pass. So a fresh scan has **0** `proof_kind: permanent` entries where
the committed DB has **26**: every permanent-by-design admission (HonestGaps,
ChiangTest, aware-sun, compression-intelligence, language-of-thought).

The same rebuild also drops the trailing `"meta": {"vacuous_count": N}` block.
`scripts/end-session.sh` reads it with a `-1` fallback and compares against
`AFTER_VACUOUS`, so a later `make end` sees `-1 -> 0` and prints a spurious
`!! VACUOUS REGRESSION`.

**Why:** editing any `.lean` file shifts line numbers, which drifts the DB hash,
which trips the guard on almost every proof commit — so this is the *common*
path, not an edge case. Erasing the permanent tags would let downstream tooling
(briefing ranker, honest-count, attack-target selection) re-surface the 26
documented admissions as attackable open sorrys, which is exactly what
AUTONOMY.md invariant #2 exists to prevent. Nothing in the build would catch it.

**How to apply:** after any `sorry-scan.sh` rebuild, run
`python3 scripts/classify-proof-kind.py` before committing, and confirm
`sum(1 for e in json.load(open('.sorry-db'))['sorrys'] if e.get('proof_kind')=='permanent') == 26`.
Restore `meta.vacuous_count` from `python3 scripts/detect-vacuous.py --json`
(its `total` key — **not** the proof-kind classifier's vacuous count, which
counts the disclosed tautology `gluonRep_dim` and reads 1 where the correct
baseline is 0). Proposal filed s787 to fix the guard itself.

Related: [[concurrent_committer_main]] — a concurrent committer had
`heartbeats.md` staged during this same amend and it was swept in, so check
`git diff --cached --name-only` before every `--amend`.
