# Pre-drafting SUMMARY — Grand Unified Proof Pillar Paper

**Purpose:** consolidate findings from the 5 pre-drafting audits and emit
the recommended CHAPTER-PLAN.md deltas before drafting begins. Mirrors
`Papers/yang-mills/predrafting/SUMMARY.md` structure for the GUP pillar.

**Status:** ✅ COMPLETE — all five audits ran in parallel during s447,
v1→v2 deltas applied to `Papers/gup/CHAPTER-PLAN.md` in the same
commit.

---

## 1. What the 5 audits found

| # | Audit | Verdict | Severity counts |
|---|---|---|---|
| 1 | Clean-room reproducibility (`release-audit.py --pillar gup`) | NOT viable as written (pre-Phase-A); viable post-fix | 1 BLOCKER / 7 MAJOR / 6 MINOR |
| 2 | §6 module-path verification | **5/6 paths verbatim correct** (sharp contrast with YM's 0/9) | 0 BLOCKER; 1 reclassification risk; 8 anomalies |
| 3 | §7 axiom inventory | **11 axioms, not 10** (v1 missed `private axiom baez_huerta_commutative_axiom`) | 0 BLOCKER; 1 count delta; 5 anomalies; 0 phantom blockers |
| 4 | Figure 1 prototype | LEGIBLE; **5-column horizontal lateral fan** layout wins | 0 BLOCKER; 5 open §1 framing questions |
| 5 | External-audit literature scan | **PhysLean exists and overlaps materially**; PhysProof is NOT first Lean GUT formalization | 0 BLOCKER; SHORT-NOTE recommendation |

**Headline take.** The GUP plan-v1 was written *after* codebase
stabilization, so its module paths were near-perfect (5/6 verbatim), in
sharp contrast with YM's v1 which guessed 9/9 wrong. The two material
corrections that actually moved §7's substance: (a) +1 axiom (private
`baez_huerta_commutative_axiom`); (b) PhysLean's existence forces
contribution reframing from "first Lean GUT formalization" to
*graph-and-capstone* across §1, §2, §11, §12. Audit 1 surfaced a true
BLOCKER — `release-audit.py` was treating `drafted` ledger entries as
cleared, returning `SHAPED` and contradicting the thesis; Phase-A fix
landed before v2 drafting, restoring the `BLOCKED (3 blockers)` verdict
the paper requires.

---

## 2. v1 → v2 deltas applied

Applied in `Papers/gup/CHAPTER-PLAN.md` (every changed section labelled
"(v2)" with a banner correction; new INSIGHT blocks marked "(v2)" in
the collection):

1. **Thesis (v2):** axiom count `10 → 11`; added
   `[INSIGHT: graph_and_capstone_framing]` reframing contribution as
   kernel-checked DAG + capstones + companion convention + YM
   inheritance, NOT "first Lean GUT formalization."
2. **§1 Introduction (v2):** Figure 1 description rewritten to match
   audit 4 (19 nodes, 16 clusters, 5-column horizontal lateral fan,
   10/5/3/1 color distribution). Three callouts updated: YM upstream
   dependency, Spin(10) yellow caveat (axiom-discharge against
   `baez_huerta_commutative_axiom`), three infrastructure blockers
   with HEAD status (Higgs sorry-laden; β-functions 0-sorry-but-no-
   capstone; noSmallSubgroups partially closed). Reproducibility
   verdict capsule rewritten to reflect Phase-A fix.
3. **§2 Statement of contributions (v2):** axiom count
   `10 → 11`; added `[INSIGHT: §2_graph_and_capstone_contribution]`
   naming the C1+C2 division of labour vs PhysLean.
4. **§3 The four-capstone GUT DAG (v2):** §3.4 row gains explicit
   "0 sorrys at HEAD but no unification capstone declared yet"
   clarification (`[INSIGHT: §3.4_zero_sorrys_caveat]`).
5. **§4 Node taxonomy (v2):** added
   `[INSIGHT: §4_classifier_reclassification_risk]` flagging
   `grand_unified_proof_su5` and `_spin10` may reclassify from
   `genuine` to `specified` upon `make conditional-form` re-run.
6. **§5 Graph as kernel-checkable object (v2):** Figure 1 spec
   pinned to audit-4 numbers (8 sorry-db + 11 synthetic; 5-column
   horizontal lateral fan).
7. **§6 The 5 sorry-free capstones (v2):** title updated from
   "5 sorry-free unconditional companions" to "5 sorry-free
   capstones" (more accurate — 4 `_unconditional` + 1 algebraic);
   added new §6.0 framing sub-part; module paths pinned per audit-2
   (5/6 verbatim); added `[INSIGHT: §6.6_bekenstein_axiom_naming]`
   surfacing the bootstrap's axiom-discharge against
   `BekensteinVerificationBoundHolds.placeholder`; added
   `[INSIGHT: §6.2_suEquiv_noSmallSubgroups_link]` surfacing the
   instance-transfer bridge.
8. **§7 Open work (v2):** axiom count `10 → 11`; per-axiom GUP-use
   counts added (Spin10 ×21 leads); blocker rows expanded with
   HEAD-verified status (Higgs 8 sorrys; β-funcs 0 sorrys, no
   capstone; noSmallSubgroups partial via `SOConnectivity.lean`);
   added `[INSIGHT: §7_phantom_followup]` flagging the
   pillar-criteria.json 3-phantom-headline issue as separate
   followup.
9. **§10 Reproducibility (v2):** updated to reflect Phase-A fix
   landing — verdict at HEAD is `BLOCKED (3 blockers)`, 0.04 s,
   exit 0. Companion commands (`--json`, `--what-blocks gup`)
   added.
10. **§11 Limitations + Discussion (v2):** word budget rises
    `2000–2500 → 2200–2800` to host the new PhysLean short-note;
    added new sub-part 8 *External audit: PhysLean short-note*
    (~200–300 words, structured per audit-5 recommendation:
    PhysLean named (~80 w) + complementary not competing (~80 w)
    + no Eriksson-style external GUT audit (~80 w) + honest
    framing (~60 w)); added `[INSIGHT: §11_physlean_short_note]`.
11. **§12 Conclusion + acknowledgments (v2):** acknowledgments
    list updated to thank PhysLean and Tooby-Smith for the
    parallel digitalization library.
12. **Structure word budget:** §11 +200 words; total
    `24,800–31,500 → 25,000–31,800`.

---

## 3. Followups (NOT part of this paper's drafting scope)

Two items surfaced by the audits as out-of-paper-scope followups:

1. **`pillar-criteria.json` lines 148–152 phantom headlines** (from
   audit 1 MAJOR row #2; cross-confirmed by audit 3 anomaly #1). The
   three declared `headline_theorems` — `anomaly_cancellation`,
   `suEquiv`, `grand_unification_consistency` — do not exist as
   theorems at HEAD. `suEquiv` is a `def`
   (`Targets/GrandUnification.lean:127`), not a theorem; the other
   two have no matching declarations. `release-audit.py`'s
   `_eval_theorem_blocker` silently treats "not in `.sorry-db`" as
   "assumed proved," so the phantoms never trigger a blocker.
   Recommended fix: replace with the s440 unconditional-companion
   set (`anomaly_cancels_su5`,
   `grand_unified_proof_su5_unconditional`,
   `grand_unified_proof_spin10_unconditional`,
   `mass_gap_universality_unconditional`,
   `grand_unified_bootstrap_unconditional`). The paper §6 uses only
   the real names; the criteria-JSON fix is a separate small
   commit.
2. **Shared README "no Lean build needed" + §10 glossary edits**
   (one fix benefits all three pillar papers; not GUP-specific).
   Includes: 3-line README snippet above `## Building`; remove
   redundant `.sorry-db` line from `.gitignore`; add data-snapshot
   header to `release-audit.py` output. Captured in
   `Papers/yang-mills/predrafting/SUMMARY.md` § Audit 1 deltas; no
   duplicate fix needed for GUP.

A third audit-surfaced followup, *re-run `make conditional-form`
against `grand_unified_proof_su5`/`_spin10`*, is tracked in the
`[INSIGHT: §4_classifier_reclassification_risk]` block of
CHAPTER-PLAN.md; it can land before §4 drafting begins without
blocking the rest of the paper.

---

## 4. Draftability verdict

**Drafting can begin without further blocking work.** All five
pre-drafting audits are complete; the BLOCKER from audit 1 has been
cleared by the Phase-A fix; the two followups above do not block any
paper section. The plan is now a tight contract for the drafters:

- 7-parallel-drafter dispatch recommended (mirror YM Phase C1, s447):
  one Opus agent per section group, v2 plan as contract, output to
  `Papers/gup/00-frontmatter.tex` through `12-conclusion.tex`.
- Target length 25–31.8k words; arc shape mirrors YM with PhysLean
  short-note replacing Eriksson cross-walk slot.
- BLOCKED verdict at HEAD is the *correct* verdict for a
  partially-blocked pillar — §1 and §10 are honest about it.
- The contribution framing is *graph-and-capstone* on top of
  PhysLean's prior gauge-group / anomaly-cancellation digitalization
  work; "first formalization of GUTs in Lean" does NOT appear in the
  paper.
