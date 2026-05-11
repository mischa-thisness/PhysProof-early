# Riemann Pillar — Pre-Drafting Audit Summary

**Pillar:** 4 of 5 — Riemann Hypothesis (Berry-Keating Spectral Bridge)
**Session:** 448 (v2 audit ingest); audits authored session 447 (2026-05-10)
**Purpose:** record what the five pre-drafting audits found, what v1 → v2
deltas were applied to `CHAPTER-PLAN.md`, what followups they surfaced for
artefacts outside this paper's scope, and the draftability verdict.

Mirrors `Papers/yang-mills/predrafting/SUMMARY.md` in structure and intent.

---

## 1. What the five audits found

| # | Audit | Verdict | Material findings (load-bearing) |
|---|-------|---------|----------------------------------|
| 1 | `01-reproducibility-audit.md` | E3 NOT viable pre-fix | 1 BLOCKER shared with GUP (per-pillar audit-gate over-cleared `drafted` entries — fixed in Phase A of this session); 6 MAJOR (vocabulary mismatch, .gitignore inconsistency, README missing, etc.); 4 MINOR; 2 phantom headline theorems in `pillar-criteria.json`. |
| 2 | `02-module-paths.md` | All §6 paths HEAD-verified | §6.3 twin capstones (spectral + Stone); §6.5 consume-only against Mathlib's `riemannZeta`; iter-15 sorry-free witness at `RiemannHypothesis.lean:387`; Path β surface = **1 witness theorem + 8 projection theorems = 9 kernel-checked names** (resolves v1's count ambiguity). |
| 3 | `03-axiom-inventory.md` | 3 axioms in Riemann scope | All 3 are L4-frontier-research (zero L2 mathlib-debt — notably lighter than YM's 50 / GUP's 11 / Bootstrap's 5). 8 ledger entries total / 0 filed; **1 of 3 Riemann-pillar entries is a true Mathlib upstream candidate** (`residue_theorem`); the other two carry `PhysProof/issues/PENDING-INFRA` sentinels and are in-house infra targets per s397 charter. |
| 4 | `04-figure1-notes.md` (+ prototype.svg, alt-radial.svg) | Layout chosen | 27 nodes / 16 clusters / **two-column-two-track** layout (vertical divider) over radial alternative. 6 orange tiles are the Riemann signature — no prior pillar's Figure 1 has had Track A representation. |
| 5 | `05-mathlib-campaign-state.md` | Commitment-not-completion | 8 drafted entries / 0 filed against the v4.0.0 ≥ 3-PR gate. Cauchy integral formula already in Mathlib; 4 of 5 residue-theorem suite members missing. v4.0.0 gap = 3 PRs. Frame as commitment-not-completion. |

---

## 2. v1 → v2 deltas applied to `CHAPTER-PLAN.md` (20 items)

1. v2 banner — "session 447 / 2026-05-11. All facts below verified against HEAD by five parallel pre-drafting agents."
2. Thesis reframe — Mathlib campaign described as commitment-not-completion.
3. Status reference rewritten to reflect post-Phase-A `BLOCKED (3 blockers)` verdict.
4. §1 Figure 1 details + audit-verdict capsule (27 nodes / two-column-two-track / 6 orange tiles).
5. §2 Contributions table updated (C1 / C3 / C5).
6. §3 DAG: step 9 marked orange (drafted, 0 filed); step 10 lists all three theorems.
7. §6 sub-section count correction (§6 = 8 sub-sections, not 9) — recorded as a fresh INSIGHT.
8. §6.0 framing sub-part added — distinguishes sub-section count from Path β surface count.
9. §6.3 twin capstones (spectral + Stone) — explicit cross-pillar reuse with YM.
10. §6.5 consume-only framing — PhysProof reaches into Mathlib's `riemannZeta` but does not extend it.
11. §6.7 Path β surface — 1 witness theorem + 8 projection theorems = 9 kernel-checked names.
12. §6.8 — three theorems enumerated.
13. §7 scope methodology + 3-axiom inventory.
14. §8 iter-15 walked in concrete detail with retirement plan.
15. §10 verified-at-HEAD output block + Phase A audit-gate-fix finding.
16. §10.5 — commitment-not-completion + the 1-of-3-is-Mathlib distinction made explicit (the 2 in-house infra entries are routed through the ledger for tracking only).
17. §11 ¶4 — Mathlib-campaign mention refreshed.
18. INSIGHT collection — 3 new (v2) `[INSIGHT: …]` blocks recording the count correction, the 1-of-3 distinction, and the Phase A audit-gate finding.
19. Pre-drafting dependencies table — all 5 marked ✅ DONE with material-correction summaries.
20. Open structural questions — 5 items carried forward to drafting.

---

## 3. Followups surfaced (out of this v2's scope)

These belong in separate commits, not in the paper drafting:

1. **`docs/pillar-criteria.json` phantom names** — two Riemann `headline_theorems` (`riemann_zeta_critical_line`, `berry_keating_spectral_interpretation`) have no Lean referent at HEAD. Only `berryKeatingConjecture_unconditional` is real. Land as a separate one-line PR before paper submission, or batch with other pillars' criteria cleanups (Bootstrap also has a typo `"ItFromBit"` → `"it_from_bit"`; GUP has 3 phantoms).
2. **Phase A regression check** — confirm the audit-gate filter doesn't accidentally break YM (it now correctly reports BLOCKED, which is the honest behaviour) or Bootstrap (still SHAPED; verified during this session).
3. **`scripts/render-figure1-riemann.py`** — Figure 1 prototype exists in `predrafting/`; generator script should land in `scripts/` so the figure is reproducible alongside YM's renderer.
4. **`Validation/RiemannNumericalZerosTest.lean`** — A 200-LOC Gourdon-2004 / Platt-2010 anchor file would strengthen §9; not blocking, but recommended.
5. **`residue_theorem` ledger split** — Currently one entry with `pull/PENDING-DRAFT-SERIES`; recommendation per `predrafting/05-mathlib-campaign-state.md` is to keep as one entry until first PR is filed, then split into the 5 named sub-results (Cauchy / singularities / residues / argument principle / Rouché). Decision deferred to first-PR-file moment.

---

## 4. Draftability verdict

**DRAFT-READY.** All 5 pre-drafting audits complete; v2 HEAD-verified; material
corrections recorded; followups tracked separately. The Phase A audit-gate fix
has restored E3 viability — the v1 plan's "named-blocked structure" narrative
is now supported by post-fix audit output. Recommended drafting mode:
**7-parallel-drafter dispatch matching the YM C1 pattern**.

Soft blockers (nice-to-have, non-gating):
- Phantom `headline_theorems` names in `pillar-criteria.json` — v2 prose uses
  the real names throughout; JSON fix is cosmetic.
- `scripts/render-figure1-riemann.py` commit — prototype exists; generator
  should be reproducible from `scripts/`.

Target word count: **22,000–30,000 words**, distributed across 13 sections,
7 parallel drafters. Mirrors YM's structural template; the Riemann-specific
differences are §6.5 (consume-only), §6.7 (Path β = 1+8=9), §10.5
(commitment-not-completion), and §11 (Hilbert-Polya history / Berry-Keating
1999 / Connes / spectral-bridge literature).
