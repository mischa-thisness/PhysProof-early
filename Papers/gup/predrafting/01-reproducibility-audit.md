# Reproducibility Audit — `release-audit.py --pillar gup`

**Date:** 2026-05-10
**Auditor:** pre-drafting agent (session 447, task #1 for GUP pillar)
**Goal:** verify §1's E3 promise — *"every claim in this paper is reproducible
in under 50 ms from a clean clone — no Lean build required by running
`python3 scripts/release-audit.py --pillar gup`"* — can be kept by an
outsider, given the **partially-blocked** framing (CHAPTER-PLAN v1 §1 ¶3,
§10 ¶3 expect the verdict to be **BLOCKED** with three named infrastructure
blockers: Higgs / β-functions / noSmallSubgroups).

---

## Script invocation (existing repo)

All commands tested from project root with Python 3.14.4:

```
$ time python3 scripts/release-audit.py --pillar gup
=== Pillar 2 — Grand Unified Proof ===
Verdict: SHAPED (0 blocker(s))
Exit criterion: every scope axiom is L2-L4 with named referent; Higgs +
beta-functions + noSmallSubgroups present (proved or named-blocked)
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --pillar gup --json
{ "pillar": "gup", "name": "Pillar 2 — Grand Unified Proof",
  "verdict": "SHAPED", "blockers": [], "blocker_count": 0,
  "estimated_sessions": "20-25" }
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --what-blocks gup
gup: no blockers — pillar is SHAPED.
real    0.04s     exit=0
```

cwd-independence confirmed (`cd /tmp && python3 /home/.../release-audit.py
--pillar gup` → same SHAPED verdict, same 0.04 s).

**Findings (matching YM and Bootstrap):**
- Pure stdlib; no PyPI deps; cwd-independent.
- Reads five tracked-in-HEAD files (`.sorry-db`, `.axiom-stratification.json`,
  `.proof-kind-summary.json`, `.mathlib-contributions.json`,
  `docs/pillar-criteria.json`). All confirmed via `git ls-tree HEAD`.
- Touches no Lean files, no `lake build`, no network. Sub-50 ms.

## Friction list (outsider perspective)

| Severity | Friction | Mitigation |
|---|---|---|
| BLOCKER | **Verdict / chapter-plan mismatch.** Script returns `SHAPED` with 0 blockers and exit 0. CHAPTER-PLAN v1 §1, §7, §8, §10 all assume the verdict is `BLOCKED` with three named blockers (Higgs / β-functions / noSmallSubgroups). The entire paper thesis ("partially blocked, not shaped") depends on the audit emitting BLOCKED. As HEAD stands, the §1 E3 invitation tells the reader *"run the command and see the named blockers"* — and the reader instead sees SHAPED 0-blocker. The paper would mis-cite its own audit script. | **Root cause:** `release-audit.py` lines 199–214 treat `kind: infrastructure` and `kind: mathlib_pr` blockers as cleared whenever the blocker `name` appears in `.mathlib-contributions.json` — even with status `drafted` and PR URL `PENDING-INFRA`. All three GUP blockers are present in the ledger as `drafted` entries (created 2026-04-28). They auto-clear. **Fix paths:** (a) tighten the ledger gate to require `status ∈ {filed, in-review, merged}`, matching the v4.0.0 release-gate logic at line 286; (b) leave the ledger gate as-is but adjust CHAPTER-PLAN §1/§10 to report SHAPED-with-drafted-retirements; (c) reclassify the three blockers in `pillar-criteria.json` from `infrastructure`/`mathlib_pr` to `axiom_class` so they re-engage path-inference. Recommendation: option (a) — `drafted` is a TODO, not a contribution. |
| MAJOR | **Three headline theorems do not exist by name in the Lean source.** Per `pillar-criteria.json:148–152` GUP's `headline_theorems` are `anomaly_cancellation`, `suEquiv`, `grand_unification_consistency`. `grep -nE` against the GUP scope finds: `suEquiv` is a **`def`** not a theorem (`Targets/GrandUnification.lean:127`); `anomaly_cancellation` and `grand_unification_consistency` have **no matching declarations** at all. The script's `_eval_theorem_blocker` line 126 silently treats "not in `.sorry-db`" as "assumed proved", so the three phantom names never trigger a blocker. This is the **GUP analogue of the Bootstrap audit's `ItFromBit` typo**, but worse — three names, not one, and one of them (`suEquiv`) is a real identifier but the wrong kind of declaration. The audit *appears* to verify three GUT capstones; it actually verifies nothing. | Fix `pillar-criteria.json` to match the actual Lean names. Candidates from CHAPTER-PLAN §6 / `Targets/GrandUnification.lean:572–737`: `anomaly_cancels_su5`, `grand_unified_proof_su5_unconditional`, `grand_unified_proof_spin10_unconditional`, `mass_gap_universality_unconditional`, `grand_unified_bootstrap_unconditional`. Apply the s440 unconditional companion set. |
| MAJOR | **CHAPTER-PLAN's "10 GUP-scope axioms (6 L3 + 4 L4)" count is HEAD-verified, but the audit's path-inference does not surface them in any output.** With `scope_axioms_inferred_by_path: true`, the audit *would* surface every L5 / default-reason axiom in scope — but the GUP scope's L4 entries all carry the named reason `"Listed in PhysProof.Axioms.frontierResearchItems (frontier-research)"`, which is non-default, so they pass silently. Reader exits §10 unable to confirm the 10-axiom inventory. | Either (a) §10 cites `scripts/axiom-stratification.py --filter PhysProof/Physics/GUT` as the companion command, or (b) add a `--show-scope-axioms` flag to `release-audit.py`. Same gap pattern as Bootstrap's silent L3 axiom MAJOR. |
| MAJOR | **No `README.md` § telling the reader "no `lake build` required."** Same shared friction as YM and Bootstrap audits flagged. `## Building` leads with `lake exe cache get` (~5 GB) and `lake build` (~30 min); §1 E3 invitation reads as needing a full build. | Three-line `README.md` snippet above `## Building`: *"To reproduce the audit verdicts cited in the paper: `python3 scripts/release-audit.py --pillar gup` — no Lean build required."* One fix benefits all three pillar papers. |
| MAJOR | **Vocabulary mismatch unchanged.** CHAPTER-PLAN §1 ¶3 uses green/yellow/orange/red node coding; script emits `SHAPED`/`BLOCKED`. Mapping promised in §10 sub-part 3. Compounding effect on GUP because the paper specifically claims the *correct* verdict at HEAD is `BLOCKED` (§10 sub-part 3: "GUP currently reports BLOCKED (not SHAPED)") — wrong as of this audit. | Either fix the audit logic (BLOCKER row above) so the §10 statement becomes truthful, OR rewrite §10 to acknowledge the SHAPED verdict and explain why the three blockers were auto-cleared. Either path involves a §10 rewrite. |
| MAJOR | **`.sorry-db` is in `.gitignore` (line 60) AND tracked.** Same finding as YM and Bootstrap audits. | Remove the redundant `.sorry-db` line from `.gitignore`. |
| MAJOR | **The four data files are not regenerable without `lake build`.** Shared with YM and Bootstrap. | Add data-snapshot header to script output; document regenerate commands in §10. |
| MINOR | **`--version 4.0.0` lifts the bar correctly** — line 286 requires `status ∈ {filed, in-review, merged}` for mathlib upstream PR count, so the three drafted GUP blockers do **not** clear at the v4.0.0 audit. But the per-pillar `--pillar gup` audit at line 207 uses `ledger_match = any(name in linked_axioms ...)` with **no status filter**. The inconsistency between the two audit modes is the actual bug. | Unify the gate: either tighten per-pillar audit to require `status ∈ {filed, in-review, merged}`, or loosen the v4.0.0 audit. Option (a) preserves the partially-blocked framing CHAPTER-PLAN depends on. |
| MINOR | **`pillar-criteria.json` GUP `_generated_at_session: 340`** while CHAPTER-PLAN cites s440 unconditional-companion content and the audit ledger entries were created 2026-04-28 (s420-ish). The criteria has drifted relative to the source it claims to mirror. | Touch `pillar-criteria.json` to reflect HEAD theorem names + add a freshness note. |
| MINOR | **`--version 4.0.0` hardcoded.** Same as YM/Bootstrap flagged. | Document accepted versions in `--help`. |
| MINOR | **No `INSTALL.md` / `requirements.txt`.** Shared with YM/Bootstrap. | 5-line `INSTALL.md`. |
| MINOR | **§10 promises sub-50 ms; observed 30–50 ms.** Shared with Bootstrap. | Loosen wording to "well under 100 ms". |
| MINOR | **The three retirement-plan paths in CHAPTER-PLAN §7 are credible but not auditable from the script.** Reader cannot run a command to see Higgs/β-functions/noSmallSubgroups *plans* — only their auto-cleared status. | §7 cites `cat docs/PILLAR-COMPLETION-CRITERIA.md` (§ Pillar 2) as the companion source for retirement plans. |

## Verdict on E3 (auditability invitation)

**E3 cannot be kept as currently worded in CHAPTER-PLAN v1.** The paper's
load-bearing claim — *"GUP is the partially-blocked pillar; run the audit
and you'll see three named blockers"* — is contradicted by the script's
HEAD output. The script returns `SHAPED (0 blockers)` in 0.04 s with exit 0.

**Three load-bearing facts at HEAD (verified):**
1. `python3 scripts/release-audit.py --pillar gup` returns
   `SHAPED (0 blocker(s))` in 0.04 s, exit 0.
2. The 10 GUP-scope axioms exist as documented (6 L3 + 4 L4), all with
   named reasons. The L4 entries route through
   `PhysProof.Axioms.frontierResearchItems` — so the CHAPTER-PLAN §7 axiom
   inventory table is HEAD-accurate.
3. The three "infrastructure / mathlib_pr" blockers are present in
   `.mathlib-contributions.json` as `drafted` entries. The script's
   per-pillar gate at line 207 treats `drafted` as "good enough to clear",
   contradicting the v4.0.0 release-gate at line 286 which requires
   `filed | in-review | merged`.

**Three changes to make E3 land cleanly (GUP-specific deltas):**

1. **Fix the audit-gate inconsistency** (BLOCKER row above, option (a)).
   Per-pillar audit should match v4.0.0 audit: `drafted` ≠ cleared. This
   restores the BLOCKED verdict CHAPTER-PLAN §1/§7/§8/§10 are built on.
2. **Fix the three phantom headline-theorem names** in
   `pillar-criteria.json` (MAJOR row #2 above). Replace `anomaly_cancellation`
   / `suEquiv` / `grand_unification_consistency` with the actual s440
   unconditional-companion set. Same fix pattern as Bootstrap's `ItFromBit`
   → `it_from_bit`, scaled up to three names + a kind correction
   (`suEquiv` is a `def`).
3. **Run the shared README + §10 glossary edits** YM/Bootstrap audits
   recommend. Doc fixes, one fix benefits all three pillar papers.

**Comparison to YM and Bootstrap audits:**

| Audit | Severity counts (BLOCKER / MAJOR / MINOR) | E3 verdict | Headline mismatch? |
|---|---|---|---|
| Yang-Mills (s445) | 0 / 5 / 6 | viable with 3 doc additions | No (named theorems exist) |
| Bootstrap (s446) | 0 / 6 / 6 | viable with 3 changes including 1-theorem-typo fix | Yes — 1 phantom (`ItFromBit`) |
| **GUP (this audit, s447)** | **1 / 7 / 6** | **NOT viable as written; needs script fix + 3 phantom-name fixes + shared doc edits** | **Yes — 3 phantoms (anomaly_cancellation, suEquiv, grand_unification_consistency)** |

GUP is the **first pillar audit with a true BLOCKER**. The other two had
zero BLOCKERs — all friction was MAJOR / MINOR documentation-level. GUP's
BLOCKER is a real script-logic / config-data inconsistency the paper
cannot route around. **Either** the script gate or the chapter plan must
change before §1 can ship.

**No happy path that preserves CHAPTER-PLAN v1's "partially-blocked"
framing without a script or criteria fix.** Recommend fix path (a) from
the BLOCKER row: tighten the per-pillar ledger gate to require
`status ∈ {filed, in-review, merged}`. ≤5 LOC change in `release-audit.py`
lines 199–214, restores partially-blocked framing across all GUP paper
sections, and aligns per-pillar audit with the v4.0.0 release-gate logic.

**One BLOCKER. Seven MAJORs (5 shared with YM/Bootstrap, 2 GUP-specific:
phantom headlines + silent axioms). Six MINORs.**
