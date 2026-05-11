# §10.5 Mathlib Upstream Campaign — State Audit

**Pre-drafting task #5 for the Riemann pillar paper.**
**Author:** Claude (autonomous research, session 447, 2026-05-10).
**Replaces:** the YM-paper's `05-eriksson-crosswalk.md` slot. Eriksson is
YM-specific; the Riemann pillar's §10.5 is the Mathlib upstream campaign
treatment instead (per `CHAPTER-PLAN.md` `[INSIGHT: §10.5_replaces_eriksson]`).

---

## 1. Ledger state — verdict line

**Verdict: ZERO PRs filed. The campaign is fully `drafted`, fully
without real PR URLs.** The `v4.0.0` release-audit's ≥ 3-PRs-filed exit
criterion is not satisfied. The paper's §10.5 must say so plainly — this
is the `[INSIGHT: §10.5_state_honesty]` commitment in
`CHAPTER-PLAN.md`.

**Evidence:** `scripts/mathlib-contribution-tracker.py --status` reports
**8 entries, 8 drafted, 0 filed, 0 in-review, 0 merged, 0 closed,
0 rejected**. None of the 8 entries carries a real
`leanprover-community/mathlib4/pull/<N>` integer — every URL is a
sentinel string (`PENDING-DRAFT`, `PENDING-DRAFT-SERIES`, or
`PhysProof/issues/PENDING-INFRA`).

| Status | Count | Entry names |
|--------|-------|-------------|
| drafted | 8 | `weighted_stepFun_L2_convergence`, `spectral_theorem_bounded_self_adjoint`, `higgs_mechanism`, `beta_function_coupling_unification`, `noSmallSubgroups_gleason_yamabe`, **`residue_theorem`**, **`riemann_zeta_specialization`**, **`berry_keating_spectral_bridge`** |
| filed | 0 | — |
| in-review | 0 | — |
| merged | 0 | — |
| closed / rejected | 0 | — |

**Source-of-truth file:** `.mathlib-contributions.json`, HEAD-tracked.
Ledger `generated` timestamp: `2026-04-28T03:17:22+00:00` (session 341
multi-pillar draft expansion). No update since.

---

## 2. Riemann-pillar entries (the 3 of 8 that bear on this paper)

Of the 8 ledger entries, **3 are Riemann-pillar relevant**. The other 5
are YM/GUT/AWARENESS scope and feed the other pillars' §10.5-equivalents.

| Entry | Status | URL field | Linked axioms | Bears on Riemann via |
|-------|--------|-----------|---------------|----------------------|
| `residue_theorem` | drafted | `pull/PENDING-DRAFT-SERIES` | `residue_theorem` | The headline of the residue-theorem suite. Singularities → residues → argument principle → Rouché. Feeds the Hurwitz-zeta specialisation path (CHAPTER-PLAN §6.5) and the spectral bridge (CHAPTER-PLAN §6.8). |
| `riemann_zeta_specialization` | drafted | `PhysProof/issues/PENDING-INFRA` | `riemann_zeta_specialization` | The Hurwitz-zeta → ζ specialisation path. Feeds CHAPTER-PLAN §6.5 directly. URL is a PhysProof-issue sentinel, **not a Mathlib URL** — this is an in-house infrastructure target, not a Mathlib upstream PR. |
| `berry_keating_spectral_bridge` | drafted | `PhysProof/issues/PENDING-INFRA` | `berry_keating_spectral_bridge` | The conditional spectral-bridge construction. Feeds CHAPTER-PLAN §6.8. URL is a PhysProof-issue sentinel — in-house, not Mathlib upstream. |

**Critical caveat for §10.5:** only **one** of the three Riemann-pillar
entries (`residue_theorem`) is targeting Mathlib upstream at all. The
other two (`riemann_zeta_specialization`, `berry_keating_spectral_bridge`)
carry `PhysProof/issues/PENDING-INFRA` URLs — i.e., they are in-house
charter Layer targets routed through the ledger for tracking, not actual
Mathlib upstream candidates. Per the s397 in-house construction charter
(`docs/YANG-MILLS-CONSTRUCTION.md`), this is the correct routing — but
the paper's §10.5 must not present them as Mathlib campaign items.
**The single Mathlib-upstream entry that bears on Riemann is
`residue_theorem`.**

---

## 3. Residue-theorem suite — substructure

The CHAPTER-PLAN §10.5 advertises five named results inside the
residue-theorem suite (CHAPTER-PLAN §10.5 sub-part 2):

1. **Cauchy integral formula** on bounded domains.
2. **Singularities classification** — removable / pole / essential.
3. **Residue formula** for meromorphic functions.
4. **Argument principle** — counts zeros − poles in a contour.
5. **Rouché's theorem** — perturbation argument for zero count.

**Current ledger reality:** these five results are not five tracked
entries. They are **one entry** (`residue_theorem`) with sentinel URL
`pull/PENDING-DRAFT-SERIES`. The "series" implies multiple PRs will
spin out of the single drafted entry; none has been filed. **No PR
numbers exist.**

This is the chief tension between the paper's §10.5 narrative
ambition and the ledger's current state: the §10.5 sub-part 2
list-of-five reads as five concrete pending PRs, while the ledger
records one drafted intent. The paper must either (a) split
`residue_theorem` into five tracked entries before drafting and update
the ledger correspondingly, or (b) state that the five named results
are the planned PR series within the single drafted intent and revisit
splitting at filing time. **Recommendation (b)** is more honest given
the current state.

---

## 4. Mathlib upstream reality check (external)

WebSearch (May 2026) of the Lean/Mathlib documentation surface for
each of the five residue-theorem suite results:

| Result | Mathlib4 status (May 2026) | Source |
|--------|----------------------------|--------|
| Cauchy integral formula | **Present** for functions ℂ → E into a complex Banach space, via `Mathlib.Analysis.Complex.CauchyIntegral` (PR #10000 landed for simple-domain version) | Mathlib4 docs / leanprover-community blog |
| Singularities classification | Partial — removable singularity is in Mathlib; pole/essential classification framework is incomplete | `mathlib-overview.html` (undergrad complex analysis section) |
| Residue formula | **Missing.** Explicitly listed under "Missing undergraduate mathematics in mathlib" (functions of one complex variable section) | `leanprover-community.github.io/undergrad_todo.html` |
| Argument principle | **Missing.** Not in Mathlib's 100-theorems index; not in complex-analysis overview | mathlib-overview.html / 100.html |
| Rouché's theorem | **Missing.** Same — not in Mathlib's complex-analysis surface | mathlib-overview.html |

**External-PR-survey result:** no PRs filed externally to PhysProof's
tracker that would close the residue-theorem suite. The Cauchy integral
formula is the only one of the five that is in Mathlib at all
(via PR #10000, ~April 2024 era based on PR number gap, predates
PhysProof's tracker). The other four are open Mathlib gaps that the
PhysProof `residue_theorem` drafted entry is *intended* to fill — but
nothing is filed yet.

**Implication for §10.5:** the campaign's framing as a "PhysProof
contribution to the entire Lean community" (CHAPTER-PLAN §10.5
sub-part 1) is **substantively correct** — these results are
genuinely missing from Mathlib and would benefit PNT+, strongpnt,
Loeffler-Stoll, and future L-function work. The framing is **not yet
delivered** — no PR has been filed.

---

## 5. v4.0.0 release-audit exit criterion verdict

**Exit criterion (per `pillar-criteria.json` / release-audit.py):**
≥ 3 PRs filed in the Mathlib contribution tracker.

**Current state:** **0 PRs filed.** (8 entries drafted, 0 filed.)

**Verdict: EXIT CRITERION NOT MET.**

The v4.0.0 release-audit is **BLOCKED on cross-cutting Mathlib upstream
PR filings**, consistent with the session-341 / session-342 audit
summary (`session 342: L5 audit PASS (27→0), all 5 pillars + L5 audit
SHAPED, ... v4.0.0 BLOCKED only on mathlib upstream PRs (need 3+,
requires Mischa GitHub action)`).

Gap to exit criterion: **3 PR filings**, with the lowest-cost route
being to split `residue_theorem` into ≥ 3 of the five named results
(Cauchy integral generalisation + singularities classification + residue
formula are the natural first three) and file them as a coordinated
series. The other 5 ledger entries can also be filed but are
out-of-scope for the Riemann pillar paper's §10.5.

---

## 6. Recommendation for §10.5 content

**Verdict: WRITE §10.5 AS COMMITMENT-NOT-COMPLETION, MATCHING
CHAPTER-PLAN `[INSIGHT: §10.5_state_honesty]`.**

### What §10.5 should say (~1500–2000 words, matching CHAPTER-PLAN)

1. **Why the campaign matters as a paper contribution** (~250 w). The
   Mathlib residue-theorem suite is a genuine community-wide gap; PhysProof
   has both the motivation (Riemann pillar) and the in-house infrastructure
   (Hurwitz-zeta specialisation path, Berry-Keating structure) to lead
   the campaign. Frame as "engineering contribution committed-to, not
   yet delivered."

2. **What's in the campaign** (~500 w). The five named results with
   their Mathlib status verified at HEAD (table from §4 above). Be
   explicit that Cauchy integral formula is *already in Mathlib* — the
   campaign's PR series begins one level above CIF: singularities
   classification, residue formula, argument principle, Rouché.

3. **Current state, honestly** (~400 w). **Single load-bearing
   paragraph:** *"As of the cited commit, the Mathlib contribution
   ledger records 8 drafted entries and 0 filed. The residue-theorem
   entry, which is the Riemann-pillar's single Mathlib upstream
   candidate, carries the sentinel URL `pull/PENDING-DRAFT-SERIES` —
   no GitHub PR has been opened. The v4.0.0 release-audit's ≥ 3-PR
   exit criterion is not satisfied. The two other Riemann-relevant
   ledger entries (`riemann_zeta_specialization`,
   `berry_keating_spectral_bridge`) are in-house infrastructure
   targets routed through the ledger for tracking convenience and are
   not Mathlib upstream candidates per the s397 charter."*

4. **What timelines look like** (~250 w). Mathlib PR review for
   complex-analysis infrastructure typically 1–3 months for
   medium-difficulty PRs, longer for novel infrastructure (residue
   formula, argument principle). The campaign's filing→review→merge
   timeline is measured in quarters. The paper notes this without
   complaining — Mathlib review is appropriately thorough.

5. **Cross-reference to ledger and tooling** (~200 w + closing). The
   ledger lives at `.mathlib-contributions.json`; `scripts/mathlib-contribution-tracker.py
   --status` prints the current state; HEAD diffs are visible in the
   Riemann-pillar dashboard subgraph. The dashboard will surface each
   PR's state as a yellow node when drafted, green when merged. The
   campaign's progress is forever pinned at the cited commit hash;
   readers may track future state via the SourceHut mirror.

### What §10.5 should NOT do

- **Do not present the 8 ledger entries as 8 Riemann-pillar PRs.** Only
  `residue_theorem` is Mathlib-upstream-and-Riemann-relevant. The 2
  `PENDING-INFRA` Riemann entries are in-house targets per s397, not
  Mathlib PRs.
- **Do not split the 5 named residue results into 5 ledger entries
  before filing.** The current single-entry, multi-PR-series framing
  matches the actual filing strategy. Re-splitting prematurely would
  generate stale ledger noise.
- **Do not editorialise about Mathlib timing.** State the typical
  cadence and move on.
- **Do not over-claim "PhysProof is leading the campaign."** Until the
  first PR is filed, the campaign is committed-to, not delivered.

### Drafting-time dependencies

1. **Verify ledger state at draft-time commit.** Re-run
   `python3 scripts/mathlib-contribution-tracker.py --status` against
   the paper's cited commit hash. If any entry has moved from `drafted`
   to `filed`/`in-review`/`merged`, update §10.5 accordingly. The
   honest-count discipline applies: status changes mid-draft must
   land in the paper.

2. **If ≥ 1 PR is filed before submission**, replace the
   "0 PRs filed" headline with the actual count and PR URLs. The
   §10.5 narrative arc (commitment → filing → exit-criterion gap)
   shifts but remains honest.

3. **Decide on the five-named-results split timing.** Recommendation:
   keep as one ledger entry until the first PR is filed; split into
   five entries at filing time so each filing is independently
   trackable. This matches the actual GitHub PR cadence (one PR per
   theorem family).

---

## 7. Summary count for the paper

For the §10.5 honest-count paragraph:

- **Ledger entries total:** 8
- **Ledger entries drafted:** 8
- **Ledger entries filed:** 0
- **Ledger entries in-review:** 0
- **Ledger entries merged:** 0
- **Riemann-pillar entries (subset):** 3 (`residue_theorem`,
  `riemann_zeta_specialization`, `berry_keating_spectral_bridge`)
- **Riemann-pillar Mathlib-upstream entries:** **1**
  (`residue_theorem`) — the other 2 are in-house targets
- **PRs needed for v4.0.0 exit criterion:** 3
- **PRs currently filed:** 0
- **Gap:** 3

---

*End of pre-drafting task #5.*
