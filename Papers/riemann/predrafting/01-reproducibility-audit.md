# Reproducibility Audit — `release-audit.py --pillar riemann`

**Date:** 2026-05-10
**Auditor:** pre-drafting agent (session 447, task #1 for Riemann pillar)
**Goal:** verify §1's E3 promise — *"every claim in this paper is reproducible
in under 50 ms from a clean clone — no Lean build required by running
`python3 scripts/release-audit.py --pillar riemann`"* — can be kept by an
outsider, given the **SHAPED at the audit boundary (named-blocked structure)**
framing (CHAPTER-PLAN v1 §1, §3, §6.7, §8, §10, §10.5 collectively assume
the verdict is `SHAPED` and that the Berry-Keating axiom is the lone red
node, with three Mathlib-upstream-campaign blockers structurally visible).

---

## Script invocation (existing repo)

All commands tested from project root with Python 3.14.4:

```
$ time python3 scripts/release-audit.py --pillar riemann
=== Pillar 4 — Riemann Hypothesis ===
Verdict: SHAPED (0 blocker(s))
Exit criterion: zeta + functional equation + Berry-Keating either present or
named-blocked; mathlib-contribution-tracker.py shows residue-theorem campaign
progress
real    0.045s    exit=0

$ time python3 scripts/release-audit.py --pillar riemann --json
{ "pillar": "riemann", "name": "Pillar 4 — Riemann Hypothesis",
  "verdict": "SHAPED", "blockers": [], "blocker_count": 0,
  "estimated_sessions": "40-70 (gated on Mathlib residue theorem)" }
real    0.04s     exit=0

$ time python3 scripts/release-audit.py --what-blocks riemann
riemann: no blockers — pillar is SHAPED.
real    0.04s     exit=0
```

cwd-independence reconfirmed (`cd /tmp && python3 /home/.../release-audit.py
--pillar riemann` → same SHAPED verdict, same 0.042 s).

**Findings (matching YM / Bootstrap / GUP):**
- Pure stdlib; no PyPI deps; cwd-independent.
- Reads five tracked-in-HEAD files. All confirmed via `git ls-tree HEAD`.
- Touches no Lean files, no `lake build`, no network. Sub-50 ms.

**Riemann-specific findings:**
- **3 axioms in `Targets/RiemannHypothesis.lean` scope:** L2 `berry_keating_operator_existence_axiom` (mathlibDebtItems, named), L4 `MontgomeryPairCorrelationHolds.placeholder` and L4 `ConnesTraceFormulaHolds.placeholder` (both frontierResearchItems, named). All three named-reason; `scope_axioms_inferred_by_path: true` surfaces none as blockers (correct).
- **Berry-Keating capstone**: `berryKeatingConjecture_unconditional` is `status=done` in `.sorry-db` with tags `[millennium-prize, capstone, honest-unconditional]`. CHAPTER-PLAN §6.7 / §8 set-piece is HEAD-verified.
- **Three Mathlib campaign blockers** in `pillar-criteria.json` (residue_theorem, riemann_zeta_specialization, berry_keating_spectral_bridge) all auto-clear via the GUP-discovered audit-gate bug. See BLOCKER row below.

## Friction list (outsider perspective)

| Severity | Friction | Mitigation |
|---|---|---|
| BLOCKER | **The GUP-discovered audit-gate bug DOES affect Riemann — and more severely than GUP.** Inspection of `.mathlib-contributions.json` confirms all three Riemann blockers are present as `status: drafted` entries: `residue_theorem` (pr=`PENDING-DRAFT-SERIES`), `riemann_zeta_specialization` (pr=`PENDING-INFRA`), `berry_keating_spectral_bridge` (pr=`PENDING-INFRA`). `release-audit.py` lines 199-214 treat these as cleared because the name match at line 204 has no status filter — contradicting the v4.0.0 release-gate at line 286 which requires `status ∈ {filed, in-review, merged}`. CHAPTER-PLAN §1 ¶3, §3 step 9, §6.7 (Track A), §10.5 (the *whole section*), and §11 ¶4 are all built on the premise that the audit *visibly* surfaces these three campaign blockers as named-yellow nodes. With the bug active, the audit emits SHAPED 0-blocker — the §10.5 contribution claim ("Mathlib upstream campaign as contribution; 0 PRs filed against ≥3-PR criterion") cannot be supported by the per-pillar audit output. **Severity is higher than GUP because Riemann has TWO chapter-plan sections (§10.5 entire + §3 track-split) load-bearing on the blocker visibility, vs GUP's one (§7).** | Same fix as recommended in GUP audit: tighten the per-pillar ledger gate at lines 199-214 to require `status ∈ {filed, in-review, merged}`, matching the v4.0.0 audit at line 286. ≤5 LOC. This restores partially-blocked framing for both GUP and Riemann simultaneously. The fix is the same single PR. |
| MAJOR | **Two of three headline_theorems do not exist by name in Lean source.** `pillar-criteria.json:187-190` lists `riemann_zeta_critical_line`, `berry_keating_spectral_interpretation`, `berryKeatingConjecture_unconditional`. `grep -rnE 'theorem (riemann_zeta_critical_line\|berry_keating_spectral_interpretation)'` over `PhysProof/` returns **zero matches** — neither name exists anywhere in the repo. Only `berryKeatingConjecture_unconditional` is real. Same pattern as Bootstrap's `ItFromBit` typo and GUP's three phantoms. The audit silently passes (line 126: "not in sorry-db = assumed proved"). | Fix `pillar-criteria.json` to name actual Lean declarations. Candidates from HEAD-verified `Targets/RiemannHypothesis.lean`: `berryKeatingConjecture` (line 209), `berryKeatingOperatorExistenceProperty` (line 387), `berryKeatingConjecture_unconditional` (line 427), `spectralBridge` (line 598), `riemannHypothesis_conditional` (line 625), `montgomeryPairCorrelation` (line 655), `connesTraceFormula` (line 683), plus the 8 Path β projections at lines 489-580. |
| MAJOR | **§1 E3 invitation's sub-50 ms / no-lake-build claim holds, but the Mathlib upstream campaign state is silent in the audit output.** Per CHAPTER-PLAN §10.5_state_honesty, the paper must report "0 PRs filed against ≥3-PR exit criterion." The per-pillar audit does not emit campaign state — only after the BLOCKER fix above would the audit even *mention* the three drafted entries. Even fixed, the per-pillar audit doesn't surface PR counts. | §10.5 should cite `python3 scripts/mathlib-contribution-tracker.py --status` as the companion command, alongside `--pillar riemann`. Two-command pair, not one. |
| MAJOR | **No `README.md` § telling the reader "no `lake build` required."** Same shared friction as YM, Bootstrap, GUP audits flagged. | Three-line `README.md` snippet — shared fix benefits all four pillar papers. |
| MAJOR | **Vocabulary mismatch.** CHAPTER-PLAN §1 ¶2/§10 sub-part 3 promises a glossary mapping SHAPED/BLOCKED ↔ green/yellow/orange/red/open. Same MAJOR shared across all four pillar audits. | Land the §10 glossary as planned. |
| MAJOR | **`.sorry-db` is in `.gitignore` (line 60) AND tracked.** Same finding as YM / Bootstrap / GUP. | Remove the redundant `.sorry-db` line from `.gitignore`. |
| MAJOR | **The four data files are not regenerable without `lake build`.** Same shared friction. | Add data-snapshot header to script output. |
| MINOR | **`pillar-criteria.json` `_generated_at_session: 340`** — Riemann section drift since s394 (active-pillar rotation) and s447 (chapter plan v1). The headline_theorems list reflects pre-s394 placeholders. | Touch the JSON to reflect HEAD names + bump session anchor. |
| MINOR | **`--version 4.0.0` hardcoded; no `INSTALL.md`; sub-50 ms ≈ 40-50 ms with no slack.** All shared with prior audits. | Same shared doc fixes. |
| MINOR | **The L2 `berry_keating_operator_existence_axiom` is silent in audit output.** Same pattern as Bootstrap's silent L3 (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`) and GUP's silent L4 axioms. CHAPTER-PLAN §8 walks this axiom in detail; reader exits §10 unable to confirm the axiom is L2 with a named referent. | §10 / §8 cites `scripts/axiom-stratification.py --filter PhysProof/Targets/RiemannHypothesis.lean` as the companion command. |
| MINOR | **The two L4 opaque-Prop placeholders (`MontgomeryPairCorrelationHolds`, `ConnesTraceFormulaHolds`) are silent in audit output.** CHAPTER-PLAN §7 names them as Riemann-specific specification gaps. Reader cannot verify from `--pillar riemann` alone that they are L4 `frontier-research`. | Same `axiom-stratification.py --filter` companion command applies. |

## Verdict on E3 (auditability invitation)

**E3 is NOT viable as currently worded in CHAPTER-PLAN v1, for the same
structural reason as GUP — and Riemann's failure mode is worse.** The
audit's HEAD output (`SHAPED 0-blocker`) contradicts CHAPTER-PLAN's
load-bearing "named-blocked structure" framing in §1, §3, §6.7, §8, §10.5,
§11. Without the BLOCKER fix, the paper would cite `--pillar riemann` as
producing visible Mathlib campaign blockers and the reader would observe
zero.

**Three load-bearing facts at HEAD (verified):**
1. `python3 scripts/release-audit.py --pillar riemann` returns
   `SHAPED (0 blocker(s))` in 0.045 s, exit 0.
2. `berryKeatingConjecture_unconditional` is `status=done` in `.sorry-db`
   with `honest-unconditional` tag (§6.7 / §8 set-piece HEAD-verified).
   The s346 iter-15 structural-typing upgrade has shipped.
3. The 3 named "Mathlib campaign" blockers (residue_theorem,
   riemann_zeta_specialization, berry_keating_spectral_bridge) are all
   `status: drafted` in `.mathlib-contributions.json` — 0 filed against
   the ≥3 PR exit criterion, matching CHAPTER-PLAN §10.5_state_honesty.

**Three changes to make E3 land cleanly (Riemann-specific deltas):**

1. **Fix the audit-gate bug** (shared BLOCKER with GUP). Restores
   partially-blocked framing across both GUP and Riemann pillar papers.
   Same ≤5 LOC change at `release-audit.py` lines 199-214.
2. **Fix the two phantom headline-theorem names** in `pillar-criteria.json`.
   Substitute HEAD-verified names from `Targets/RiemannHypothesis.lean`
   (likely: `berryKeatingConjecture`, `berryKeatingOperatorExistenceProperty`,
   `spectralBridge`, `riemannHypothesis_conditional`, plus the 8 Path β
   projections).
3. **Cite companion commands in §10**: `mathlib-contribution-tracker.py
   --status` for campaign state; `axiom-stratification.py --filter` for
   the 3 in-scope axioms (1 L2 named, 2 L4 frontier-research).

**Comparison to prior pillar audits:**

| Audit | Severity counts (BLOCKER / MAJOR / MINOR) | E3 verdict | Phantom theorems |
|---|---|---|---|
| Yang-Mills (s445) | 0 / 5 / 6 | viable with 3 doc additions | None |
| Bootstrap (s446) | 0 / 6 / 6 | viable with 3 changes inc. 1-typo fix | 1 (`ItFromBit`) |
| GUP (s447) | 1 / 7 / 6 | NOT viable; script + 3 phantom fixes + docs | 3 |
| **Riemann (s447, this audit)** | **1 / 6 / 4** | **NOT viable; same script fix as GUP + 2 phantom fixes + docs** | **2** |

Riemann is the **second pillar audit with a real BLOCKER**, and the BLOCKER
is the **same script-logic bug** as GUP — confirmed not GUP-specific but a
shared per-pillar-gate inconsistency affecting any pillar whose criteria
list `kind: infrastructure` or `kind: mathlib_pr` blockers. Fixing this
one bug clears both pillars' audit-vs-chapter-plan contradictions. The
shared-fix economics are excellent: one ≤5 LOC PR restores E3 viability
across two pillar papers.

**One BLOCKER (shared with GUP — same root cause, same fix). Six MAJORs
(4 shared with all prior audits, 1 Riemann-specific phantom-theorem fix,
1 Riemann-specific companion-command guidance). Four MINORs.**

The Riemann pillar's release-audit story is structurally the same as
GUP's, with two phantom-theorem names instead of three and the additional
twist that the Path β projection surface (§6.7) IS a real, verified,
sorry-free downstream pattern — so the audit's silent-pass on phantoms is
masking a genuinely solid stack rather than an empty one. The credibility
risk is real but the underlying Lean content is honest. The fixes are all
config / script / doc — no Lean changes required.
