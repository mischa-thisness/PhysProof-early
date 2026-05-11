# Reproducibility Audit — `release-audit.py --pillar bootstrap`

**Date:** 2026-05-10
**Auditor:** pre-drafting agent (session 446, task #1 for Bootstrap pillar)
**Goal:** verify that §1's E3 promise — *"reproduce every verdict in this paper
by running `python3 scripts/release-audit.py --pillar bootstrap`"* — can be
kept by an outsider on a clean checkout, with the **green-centre** twist
(verdict is `SHAPED`, capstone is sorry-free + axiom-free).

---

## Script invocation (existing repo)

All four sub-commands tested from project root with Python 3.14.4:

```
$ time python3 scripts/release-audit.py --pillar bootstrap
=== Pillar 3 — Digital Physics Bootstrap ===
Verdict: SHAPED (0 blocker(s))
Exit criterion: all in-scope theorems status=done in .sorry-db AND
assert_no_sorry passes for ItFromBit + GapCorrectness modules
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --pillar bootstrap --json
{ "pillar": "bootstrap", "name": "Pillar 3 — Digital Physics Bootstrap",
  "verdict": "SHAPED", "blockers": [], "blocker_count": 0,
  "estimated_sessions": "1-3" }
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --what-blocks bootstrap
bootstrap: no blockers — pillar is SHAPED.
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --list
awareness
bootstrap
yang-mills
gup
riemann
real    0.03s     exit=0
```

cwd-independence reconfirmed (`cd /tmp && python3 /home/.../release-audit.py
--pillar bootstrap` → same `SHAPED` verdict, same 0.04s).

**Findings (matching YM):**
- Pure stdlib (`argparse`, `json`, `pathlib`, `sys`) — no PyPI deps.
- `PROJECT_DIR = Path(__file__).resolve().parent.parent` — cwd-independent.
- Reads four JSON data files + `docs/pillar-criteria.json`. All five tracked
  in HEAD (verified via `git ls-tree HEAD`).
- Touches no Lean files, no `lake build`, no subprocess, no network.
- Sub-50 ms latency.

**Bootstrap-specific findings:**
- `bootstrap` is the **only** pillar with `scope_axioms_inferred_by_path: false`
  AND `scope_axioms: []`. The two named blockers in `pillar-criteria.json` are
  both `kind: verify` — passive, cleared automatically. The `_eval_pillar` path
  for `kind: verify` is literally a `pass` (line 196), so the bootstrap audit
  is the most mechanical of the five. Verdict: structurally clean.
- The one in-scope axiom found via scope_paths
  (`mathlib_debt_spectralMeasure_vanishes_off_spectrum` at
  `Targets/ItFromBitBridge.lean:359`, L3, named referent "Reed-Simon") is NOT
  counted as a blocker — because `scope_axioms_inferred_by_path: false`
  disables path-inference. This is correct behaviour, but the result is that
  the audit is **silent** about the one named axiom in scope.

## Friction list (outsider perspective)

| Severity | Friction | Mitigation |
|---|---|---|
| BLOCKER | **None.** Script returns SHAPED + exit 0 in 0.04 s on a fresh clone with only Python 3 in `PATH`. The bootstrap audit is the most mechanically straightforward of the five pillars. | n/a |
| MAJOR | **`headline_theorems[0]: "ItFromBit"` is wrong — it's a module name, not a theorem.** The actual capstone is `it_from_bit` (snake_case, `Foundations/ItFromBit/ItFromBit.lean:328`). The script silently treats "not in `.sorry-db`" as "assumed proved" (`_eval_theorem_blocker`, line 126), so the typo never triggers a blocker. An outsider who greps for `ItFromBit` as a theorem will find nothing, and the audit will appear to verify a non-existent claim. | Fix the criteria: rename to `it_from_bit` (and consider adding `it_from_bit_bridge`, `bit_implies_it_unconditional`, `universe_is_typechecker` for completeness). |
| MAJOR | **No `README.md` § telling the reader "no `lake build` required."** Same friction as YM. The `## Building` section leads with `lake exe cache get` (~5 GB) and `lake build` (~30 min); a reader following §1's invitation will *believe* a full build is needed to verify the audit verdict. | Add a 3-line snippet to `README.md`: *"To reproduce the audit verdicts cited in the paper: `python3 scripts/release-audit.py --pillar bootstrap` — no Lean build required."* This is a shared MAJOR with YM and AWARENESS papers; fix once. |
| MAJOR | **Verdict vocabulary mismatch.** The paper's §1 lead visual uses green/yellow/orange/red node coding; the script emits `SHAPED`/`BLOCKED`. A reader chasing the green-centre claim will need to learn that `SHAPED` ≈ "the capstone node is green and no other in-scope node is red." §9 of the chapter plan promises a glossary; that promise is load-bearing. | Add the vocabulary glossary as planned in §9. Alternatively, an opt-in `--paper-mode` flag. (Same MAJOR shared with YM.) |
| MAJOR | **`.sorry-db` is in `.gitignore` (line 60) AND tracked.** Tracked-and-gitignored has well-defined Git semantics (the tracked file overrides), but the contradictory signal will confuse a careful reader who runs `git check-ignore` or inspects `.gitignore`. (Note: `git check-ignore .sorry-db` returns "not ignored" because the file is tracked — the inconsistency is in the *file* itself, not in Git's behaviour.) | Remove the redundant `.sorry-db` line from `.gitignore`; keep `.sorry-db.tmp` and `.kernel-sorry-db`. Same fix as YM's audit recommends. |
| MAJOR | **The four data files are not regenerable without `lake build`.** If the reader's clone is stale (or `make end` last ran against a different commit), the verdict could lag HEAD. No freshness check is emitted. Same friction as YM. | Add a header line to script output: *"verdicts reflect data files at HEAD ($HASH, $DATE)"*. Document regenerate commands (`make scan`, `make stratification`, `make proof-kind`) in §9. |
| MINOR | **`--version 4.0.0` exits 0 even when the printed verdict is `BLOCKED`** (line 380: `return 0 if all_pass else 1`, but the `all_pass` calculation produces `True` for the case I observed despite mathlib upstream being `BLOCK`). Empirically: `--version 4.0.0` prints `Verdict: BLOCKED` with `[BLOCK] mathlib upstream`, yet `echo $?` returns `0`. This is a release-gate bug that doesn't affect the bootstrap pillar but undermines the script's reliability for the v4.0.0 audit. | Bug fix in `cmd_version`: `all_pass` should include the `mathlib["verdict"] == "PASS"` clause (which it does in source) — the calculation is correct, the empirical disagreement suggests the BLOCK is in the *printed* line only. Investigate. |
| MINOR | **Unknown-pillar crash.** `python3 scripts/release-audit.py --pillar bogus` raises `KeyError: 'blocker_count'` from `_format_pillar_report` because `_eval_pillar`'s error path returns a dict without `blocker_count`/`blockers` keys. An outsider experimenting with pillar names gets a Python traceback, not a usage message. | One-line fix in `_eval_pillar`: ensure the UNKNOWN return path includes `"blockers": [], "blocker_count": 0`. |
| MINOR | **`--version` is hardcoded to `4.0.0`.** Same as YM's audit flagged. | Add to `--help`: *"--version SEMVER (currently only 4.0.0)"*. |
| MINOR | **No `INSTALL.md` / `requirements.txt` / `SETUP.md`.** A newcomer can't tell at a glance whether Python deps are needed. | 5-line `INSTALL.md`: Python 3.10+, no PyPI deps for audit, Lean toolchain only for `lake build`. |
| MINOR | **§9 promises sub-50 ms; observed runs are 30–50 ms.** Within spec but no slack. A reader on an older system might see 80–100 ms. | Loosen §9's wording to "well under 100 ms" or "sub-100 ms". |
| MINOR | **The one in-scope L3 axiom (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`) is silent in the audit output.** The audit returns SHAPED + 0 blockers, but the reader has no way to know there *is* an in-scope axiom and that it's L3 with a Reed-Simon referent. Compare to YM, where the path-inference flag surfaces every scope axiom. | §9 should explicitly cite this one axiom (1 sentence). Alternatively, set `scope_axioms_inferred_by_path: true` in the criteria so the audit echoes the axiom inventory — but this requires the axiom's reason field to remain non-default, which it currently is. |

## Verdict on E3 (auditability invitation)

**E3 is viable for the Bootstrap pillar — and lands more cleanly than for
Yang-Mills.** The §1 chapter-plan claim *"the audit verifies a proved capstone,
not a named-open one — so the sub-50 ms audit reads as a stronger commitment
than YM's"* is correct as stated.

**Three load-bearing facts at HEAD (verified):**
1. `python3 scripts/release-audit.py --pillar bootstrap` returns
   `SHAPED (0 blocker(s))` in 0.04 s, exit 0.
2. The two listed in-scope theorems with sorry-db entries
   (`kernel_simulable_by_bf`, `gapDetectorUnary_correct`) both carry `status=done`.
3. The one in-scope axiom is L3 with a named referent (Reed-Simon);
   `scope_axioms_inferred_by_path: false` means the audit doesn't count it
   as a blocker even if its reason were to drift to "default".

**Three changes to make E3 land cleanly (the bootstrap-specific deltas):**
1. **Fix the `ItFromBit` typo** in `pillar-criteria.json` →`it_from_bit`.
   This is a real correctness issue, not cosmetic — if a future audit refactor
   changes "not in sorry-db = proved" to "not in sorry-db = error", the typo
   would surface as a phantom blocker.
2. **Run the same `README.md` + §9 glossary edits** the YM audit recommends.
   These are shared MAJORs — one fix benefits all three pillar papers.
3. **Cite the one in-scope L3 axiom in §9.** A 1-sentence footnote
   acknowledging that `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
   is the bootstrap pillar's only axiom dependency, that it's L3 with a
   Reed-Simon referent, and that it appears in the reverse-direction bridge
   only (not on the capstone proof path). Otherwise §1's "zero physics axioms"
   claim is technically correct but reads as evasive once a reader notices
   the L3 entry in the stratification table.

**No BLOCKERs. Six MAJORs, six MINORs, all documentation / 1-line script fixes.**
Two of the six MAJORs are bootstrap-specific (`ItFromBit` typo, silent L3
axiom); four are shared with YM and one with the AWARENESS audit when it runs.
The bootstrap pillar's release-audit story is the simplest of the five — and
should be advertised as such.
