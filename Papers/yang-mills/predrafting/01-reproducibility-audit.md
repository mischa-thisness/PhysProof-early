# Reproducibility Audit — `release-audit.py --pillar yang-mills`

**Date:** 2026-05-10
**Auditor:** pre-drafting agent (session 445)
**Goal:** verify that §1's E3 promise — *"every claim in this paper can be
verified at HEAD by running `release-audit.py --pillar yang-mills`"* — can be
kept by an outsider on a clean checkout.

---

## Script invocation (existing repo)

All four sub-commands tested from project root with Python 3.14.4:

```
$ time python3 scripts/release-audit.py --help
... usage banner ...
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --list
awareness
bootstrap
yang-mills
gup
riemann
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --pillar yang-mills
=== Pillar 1 — Yang-Mills Mass Gap ===
Verdict: SHAPED (0 blocker(s))
Exit criterion: every scope axiom is L2-L4 with named referent; every
YM-scope unconditional companion is status=done OR carries mathlib-blocker
tag with named referent
real    0.05s     exit=0

$ time python3 scripts/release-audit.py --pillar yang-mills --json
{ "pillar": "yang-mills", "name": "Pillar 1 — Yang-Mills Mass Gap",
  "verdict": "SHAPED", "blockers": [], "blocker_count": 0,
  "estimated_sessions": "25-40", ... }
real    0.05s     exit=0

$ time python3 scripts/release-audit.py --what-blocks yang-mills
yang-mills: no blockers — pillar is SHAPED.
real    0.04s     exit=0
```

Also tested cwd-independence:
```
$ cd /tmp && python3 /home/.../scripts/release-audit.py --pillar yang-mills
=== Pillar 1 — Yang-Mills Mass Gap === ... SHAPED ... exit=0
```

**Findings:**
- Pure stdlib (`argparse`, `json`, `pathlib`, `sys`) — no PyPI deps.
- `PROJECT_DIR = Path(__file__).resolve().parent.parent` — script is
  **cwd-independent**, works from anywhere.
- Reads four files: `.sorry-db`, `.axiom-stratification.json`,
  `.proof-kind-summary.json`, `.mathlib-contributions.json`. All four are
  **tracked in HEAD** (verified via `git ls-tree HEAD`), so a fresh clone
  receives them.
- Reads `docs/pillar-criteria.json` (also tracked).
- Touches **no** Lean files, calls **no** APIs, runs **no** subprocess.
- Sub-50 ms latency. No network, no build prerequisite.

## Friction list (outsider perspective)

| Severity | Friction | Mitigation |
|---|---|---|
| BLOCKER | **None.** The script runs read-only from a fresh clone in under 50 ms with only Python 3 in `PATH`. | n/a |
| MAJOR   | No `README.md` § telling the reader "to verify the pillar claim, run X — no `lake build` required, ~50 ms." `README.md`'s `## Building` section instead leads with `lake exe cache get` (~5 GB) and `lake build` (~30 min Mathlib + ~30 min PhysProof), so a reader following §1's invitation will *believe* a full build is needed. | Add 3-line snippet to `README.md` before `## Building`: *"To reproduce the audit verdicts cited in the paper, no Lean build is needed: `git clone … && python3 scripts/release-audit.py --pillar yang-mills`."* |
| MAJOR   | `release-audit.py`'s output uses the verdict word **SHAPED**, which paper readers will not know. The paper's §1 says *"green/yellow/red/open"*, but the script emits `SHAPED` / `BLOCKED` and an L2-L4 stratification level. A reader chasing the verdict needs a glossary. | Either add an explicit `--paper-mode` flag that prints the paper's color vocabulary, or document the mapping in §10. |
| MAJOR   | The four data files (`.sorry-db`, `.axiom-stratification.json`, `.proof-kind-summary.json`, `.mathlib-contributions.json`) are **dotfiles**. Newcomers to `ls` may not see them and assume the script is reading nothing. `.sorry-db` is also *pattern-matched* in `.gitignore` (line 2: `.sorry-db`) — confusing because the file is also tracked. Tracked-and-gitignored has well-defined semantics, but a careful reader runs `git check-ignore` and gets a contradictory signal. | Document the four data sources in §10 with one-line each. Consider removing the redundant `.sorry-db` line from `.gitignore` (only `.sorry-db.tmp` and `.kernel-sorry-db` need to be ignored). |
| MAJOR   | The data files are **not regenerable from a clean clone without `lake build`**. If the reader's clone is stale (or if `make end` was last run on a different commit), the verdict could be out-of-date. Yet no warning or freshness check is emitted. `make scan` regenerates `.sorry-db` (requires lake build), `make stratification` regenerates `.axiom-stratification.json`, `make proof-kind` regenerates `.proof-kind-summary.json`. Nothing in the script checks file mtimes vs. last commit. | Add a header comment in the script's output: *"verdicts reflect data files at HEAD ($HASH, $DATE)"*. Document the regenerate commands in §10. |
| MINOR   | `--version 4.0.0` is the only accepted release version — hardcoded check at line 348. An outsider experimenting with `--version` won't realize it's a one-value parameter until they get the cryptic stderr `only --version 4.0.0 supported`. | Add to `--help` text: *"--version SEMVER (currently only 4.0.0)"* and surface accepted values in `--list`. |
| MINOR   | `docs/pillar-criteria.json` has an embedded `_comment` key but no field-by-field schema. The "scope_axioms_inferred_by_path: true" flag is opaque to readers. | Add a JSON Schema file or a §10 appendix walking through one pillar entry field-by-field. |
| MINOR   | The script's JSON output uses unicode em-dash characters (`Pillar 1 — Yang-Mills`). When fed into downstream `jq` pipelines on platforms with non-UTF-8 locales this can confuse copy-paste. | Cosmetic — could add `ensure_ascii=False` in `json.dumps` to produce the literal em-dash, or document UTF-8 expectation. |
| MINOR   | The script's *python shebang* uses `#!/usr/bin/env python3` but is not marked executable (run requires `python3 scripts/release-audit.py …`). README and CHAPTER-PLAN consistently use the `python3 …` form, so this is internally consistent — flagged only because someone copy-pasting from `--help`'s self-name (`release-audit.py`) might try a bare invocation. | Optional: `chmod +x scripts/release-audit.py` + document the `./scripts/...` form. |
| MINOR   | No `requirements.txt` / `INSTALL.md` / `SETUP.md` exists in the repo. Newcomer cannot tell whether *any* Python packages are needed before invoking the script. (None are; but the absence of the file makes that ambiguous.) | Add a 5-line `INSTALL.md` listing: Python 3.10+, no PyPI deps for the audit, Lean toolchain only for `lake build` reproduction. |
| MINOR   | The paper-grade `CHAPTER-PLAN.md` line 168 lists *"public `.sorry-db`"* as part of C7. The repo's public mirror is `git.sr.ht/~thisness-us/PhysProof-alpha` (verified via `git remote -v`), and `.sorry-db` is tracked there. But §10 should explicitly link the public URL so the outsider clones the *intended* mirror, not the private `forgejo` origin. | Cite the SourceHut mirror URL in §10 and the §1 invitation. |

## Recommendation

**E3's promise can be kept as written**, with three small doc additions. The
load-bearing script is exactly what §1 implies: stdlib-only, sub-50 ms,
cwd-independent, read-only against four committed JSON data files. No
`lake build` is needed to reproduce the paper's audit-line verdicts. This
is a much better reproducibility story than §1 currently advertises — the
reader does NOT need 5 GB of Mathlib oleans + 30 min of building to check
the paper's claims.

**Three doc changes to make E3 land:**

1. **`README.md` audit snippet** (~5 lines): a new sub-section above `## Building` titled "Reproducing the audit verdicts" with the one-liner `python3 scripts/release-audit.py --pillar yang-mills` and an explicit note that no Lean build is required for *this* command.
2. **§10 content** (already planned at 1000–1500 w): include the verdict vocabulary glossary (SHAPED/BLOCKED ↔ green/yellow/red/open), the four data-file inventory with regenerate commands, and the SourceHut mirror URL.
3. **Tiny script changes** *(optional, ≤10 LOC)*: emit a header like `# data: .sorry-db @ HEAD $HASH ($DATE)` so the outsider knows what snapshot they're reading; document accepted `--version` values in `--help`.

If those three changes ship before §1, no downgrade to E2 is needed.

**No BLOCKERS.** Five MAJORs, six MINORs, all documentation-level.
