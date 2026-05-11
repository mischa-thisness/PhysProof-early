# Pre-drafting SUMMARY — Yang-Mills Pillar Paper

**Purpose:** consolidate findings from the 5 pre-drafting audits and emit
the recommended CHAPTER-PLAN.md deltas before drafting begins.

**Status:** populated incrementally as each audit completes. **Do not draft
any paper section until this file is complete and all CHAPTER-PLAN deltas
are applied.**

---

## Audit 1 — Reproducibility (release-audit.py)

**Status:** ✅ COMPLETE (agent 1)
**Verdict:** E3 viable, **stronger than assumed**.
**File:** `predrafting/01-reproducibility-audit.md`

### Key findings

- `scripts/release-audit.py` is **stdlib-only Python 3**, **cwd-independent**, runs in **sub-50 ms**.
- Reads 4 JSON files: `.sorry-db`, `.axiom-stratification.json`, `.proof-kind-summary.json`, `.mathlib-contributions.json` — **all four tracked in HEAD**.
- **No `lake build` required to reproduce the paper's audit verdicts.** The README currently buries this under a 5GB Mathlib + 30 min lake build invitation that oversells the cost.
- Public mirror: `git.sr.ht/~thisness-us/PhysProof-alpha`.

### Severity counts

- BLOCKER: 0
- MAJOR: 5 (all doc-level)
- MINOR: 6

### Top 5 MAJOR doc fixes (must land before §1 ships)

1. README "Reproducing the audit verdicts" snippet (3 lines, above `## Building`): explicit *"no Lean build required"* note.
2. Vocabulary glossary in §10 mapping script-vocab (`SHAPED` / `BLOCKED` / L2-L4) to paper-vocab (`green` / `yellow` / `red` / `open`). Or optional `--paper-mode` flag.
3. Document the four data sources in §10 with one-line each; remove redundant `.sorry-db` line from `.gitignore` (only `.sorry-db.tmp` and `.kernel-sorry-db` need ignoring).
4. Data file freshness warning: optional ≤10 LOC for script to emit `# data @ HEAD $HASH ($DATE)` header.
5. Cite the SourceHut mirror URL (`git.sr.ht/~thisness-us/PhysProof-alpha`) in §10 and §1's invitation.

### CHAPTER-PLAN.md deltas

| Section | Current | Delta |
|---|---|---|
| §1 paragraph 4 | *"verifiable at HEAD by running `release-audit.py --pillar yang-mills`"* | Strengthen to *"reproducible in under 50 ms from a clean clone — no Lean build required — by running `python3 scripts/release-audit.py --pillar yang-mills`"*. |
| §1 paragraph 4 | (cites internal command) | Add: cite SourceHut mirror URL `git.sr.ht/~thisness-us/PhysProof-alpha`. |
| §10 word count | 1000–1500 | **Drop to 800–1000.** Script is so lightweight that §10 doesn't need extensive instructions. |
| §10 structure | (sub-parts §10.1–§10.5 in current plan) | Add explicit *vocabulary glossary* sub-part (SHAPED/BLOCKED ↔ green/yellow/red/open). Add *data-file inventory* sub-part naming the four JSON files and their regenerate commands. |
| §10 caveats | "Mathlib version pinning, OS notes" | Remove or de-emphasise — audit doesn't depend on either. Mathlib pinning matters only for the orthogonal "rebuild the source from scratch" path, not for verifying the audit verdicts. |
| §1 reproducibility dependency | "Clean-room reproducibility test" listed as pre-drafting dep | ✅ DONE — verdict is "passes". |

---

## Audit 2 — §6 module path verification

**Status:** ✅ COMPLETE (agent 2)
**Verdict:** 9/9 paths pinned, **9/9 of my guesses WRONG** — but "9 sorry-free companions" headline survives.
**File:** `predrafting/02-module-paths.md`

### Key findings

- **All 9 of CHAPTER-PLAN.md §6's guessed module paths are wrong.** Pattern: I assumed flat `Physics/QFT/<Topic>.lean`; actual codebase nests under `Physics/QFT/Axioms/` (OS, Wightman, HaagKastler, CPTTheorem, Reconstruction) and `Physics/QFT/Constructive/` (LatticeGaugeTheory, TransferMatrix, ContinuumLimit), with many lattice/OS capstones in `PhysProof/Targets/*.lean`. Stone's lives at `StonesTheorem.lean` (plural + suffix).
- **Headline "9 sorry-free unconditional companions" SURVIVES** — actual count is ≥ 11 (12 with 3D variant), all `done` / `genuine` / `honest-unconditional`-tagged, 3 of them millennium-prize-tagged. The plan's conservative headline holds.
- **8 anomalies** require §6 restructuring (not just path updates):
  1. **§6.2 (reflection positivity) has NO `_unconditional` companion** — `ym_reflection_positive` is already universal. Paper must frame honestly: not a companion, the headline theorem itself.
  2. **§6.4 (OS reconstruction) is really 2–3 distinct theorems**: abstract `OS_reconstruction_unconditional`, YM-specialized `os_reconstruction_with_mass_gap_unconditional`, and the mass-gap transfer `OS_massGap_implies_Wightman_massGap_unconditional`.
  3. **§6.9 conflates `hasMassGap` definitions (3 files in `Physics/QFT/Axioms/`) with the hierarchy theorem in `Targets/SpectralGapHierarchy.lean`.** Rename to "Spectral-gap hierarchy" or split.
  4. **`lattice_to_wightman_unconditional_strong` is OPEN** — the weaker `lattice_to_wightman_unconditional` is `done`/`genuine`/capstone. Paper should cite the latter, not the former.

### CHAPTER-PLAN.md deltas

| Section | Current | Delta |
|---|---|---|
| §6 module paths | All 9 guessed paths | **Replace with the 9 pinned paths from `predrafting/02-module-paths.md`** (verbatim). |
| §6 capstone count | "9 sorry-free companions" | **Keep "9" as conservative**; in narrative, note actual count is ≥ 11 (12 with 3D variant). |
| §6.2 framing | "Reflection positivity — `_unconditional` companion" | **Reframe**: `ym_reflection_positive` is already universal — *the headline theorem, not a companion*. Add a §6.0 introductory paragraph that explains the difference. |
| §6.4 structure | "OS reconstruction" (singular) | **Split into §6.4a / §6.4b / §6.4c** OR pick one as the canonical capstone and note the others in passing. Recommendation: pick `os_reconstruction_with_mass_gap_unconditional` (YM-specialized, directly relevant to mass gap) as canonical. |
| §6.9 structure | "Mass-gap definition + spectral gap hierarchy" | **Rename to "Spectral-gap hierarchy"**; treat `hasMassGap` definitions in passing or in §3 (DAG step 8) where the definition naturally belongs. |
| §3 step 6/7 citation | "lattice_to_wightman_unconditional_strong" | **Cite `lattice_to_wightman_unconditional`** (the proved variant); note the strong-form open in §11. |
| §11 limitations | (no mention) | Add: `lattice_to_wightman_unconditional_strong` is the strongest version, currently open. Honest naming required. |

---

## Audit 3 — §7 axiom use-count audit

**Status:** ✅ COMPLETE (agent 3)
**Verdict:** Both my plan numbers and lead axiom were **wrong**.
**File:** `predrafting/03-axiom-use-counts.md`

### Key findings

- **Total YM-pillar axiom count at HEAD: 50, not 31.** The "31" in CHAPTER-PLAN was closer to the 28-entry `mathlibDebtItems` registry (cross-pillar in-house build queue, not YM-only). §7's scope methodology needs an explicit paragraph distinguishing "axioms in YM scope_paths" from "mathlib-debt items charter-tagged YM".
- **Lead axiom in CHAPTER-PLAN (`weighted_stepFun_L2_convergence ×11`) FAILS verification:**
  - Number wrong: word-bounded total is 14 (not 11).
  - Only **1 actual call-site** (`PVMIntegration.lean:2149`); the other 13 are docstring/comment mentions.
  - Scope wrong: declared in `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`, **not in `yang-mills.scope_paths`**. YM-use count: **0**.
- **Actual top-3 by YM-use-count:**
  1. `os_reconstruction_with_mass_gap_and_nontriviality_axiom` — **17 YM-uses** (`PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1716`, Layer 11)
  2. `wightman_reconstruction_antiunitary_axiom` — 13 YM-uses (`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1206`, Layer 9)
  3. `borchers_wightman_hk_net` — 12 YM-uses (`PhysProof/Physics/QFT/Axioms/HaagKastler.lean:719`, Layer 9-bridge-to-11)

### CHAPTER-PLAN.md deltas

| Section | Current | Delta |
|---|---|---|
| §7 axiom count | "31 mathlib-debt axioms" | **"50 axioms in YM scope_paths"**, with explicit methodology paragraph distinguishing scope filter ("axioms declared in `yang-mills.scope_paths`") from registry filter ("`mathlibDebtItems` charter-tagged YM"). |
| §7 lead axiom | `weighted_stepFun_L2_convergence (×11)` | **Replace with `os_reconstruction_with_mass_gap_and_nontriviality_axiom (×17)`** as the lead spotlight. Drop `weighted_stepFun_L2_convergence` from §7 entirely (out-of-scope for YM pillar). |
| §7 top-10 ordering | "use-count ordering" | Apply the ranked top-10 from `predrafting/03-axiom-use-counts.md` verbatim. |
| §7 remaining count | "remaining 21" | **"remaining 40"** (50 total − 10 spotlight). |
| §7 methodology paragraph | (none) | Add ~150-word paragraph at the top of §7 explaining the scope filter: which axioms count, why the registry count differs from the scope count, what "use" means (call-site vs docstring), how the audit was run. |
| §3 / §1 references to ×11 | (anywhere CHAPTER-PLAN cited weighted_stepFun_L2_convergence as an example) | **Remove** — out-of-YM-scope. |

---

## Audit 4 — Figure 1 prototype

**Status:** ✅ COMPLETE (agent 4)
**Verdict:** LEGIBLE — but only at the module-clustered layout, not raw-node.
**Files:** `predrafting/04-figure1-prototype.svg`, `predrafting/04-figure1-notes.md`

### Key findings

- **YM-pillar subgraph is 109 nodes** (not 240). The 240 figure in CHAPTER-PLAN was the *whole project*; YM-pillar scope per `docs/PILLAR-COMPLETION-CRITERIA.md` filters to 109. **This is a material correction to §1.**
  - 54 in YM-pillar scope + 54 math-infrastructure dependencies + 1 synthetic Clay-axiom node.
- **Raw hierarchical layout: ILLEGIBLE.** Widest layer had 60 nodes packed into 6 inches = 6.5 pt horizontal spacing per node with 1.6 pt circles.
- **Module-clustered layout: LEGIBLE.** 21 cluster boxes laid out in 6 phase-rows, color tiles per node inside each box. Clusters average 1.49 × 0.41 in with 10.5-pt titles and 7.4-pt node tiles.
- **Color distribution:** green 97 / yellow 10 / orange 1 / red 1 / gray 0.
- **Lone orange:** `mass_gap_lattice` (ready status — *interesting*; deserves callout in §1).
- **Lone red:** the Clay axiom (as expected).
- **Yellow concentration:** all 10 yellows cluster in the **Pregeometry** module. This is a structural fact about the YM substrate (general relativity / quantum gravity foundations) worth noting in §1.

### CHAPTER-PLAN.md deltas

| Section | Current | Delta |
|---|---|---|
| §1 prose | "Figure 1 (Yang-Mills subgraph, ~240 nodes color-coded)" | **Recast to "Figure 1: 21-cluster decomposition of the 109-node YM-pillar subgraph"**. Distinguish "240-node project graph" (dashboard) from "109-node pillar subgraph" (paper). |
| §1 figure description | (raw node-graph implied) | Clustered layout: 21 module-cluster boxes in 6 phase-rows; color tiles per node inside each box. |
| §1 caption | (default Figure 1 caption) | Required disclosures: (1) Clay axiom shown as a discrete node for figure clarity but lives inline in `PhysProof/Axioms/MathLibDebt.lean`; (2) validation anchors decision needed (in-figure or off-figure?). |
| §1 narrative | (uniform "color-coded" treatment) | Three callouts for §1 prose: (a) `mass_gap_lattice` lone orange (READY) — what work would close it; (b) Pregeometry yellow concentration — structural-adjacency rather than YM-core; (c) the lone red is the Clay axiom by design. |
| Generator script | (none) | Promote `/tmp/render_ym_clustered.py` to `scripts/render-figure1-yang-mills.py` so the figure is reproducible at HEAD. Reinforces §10's auditability story. |

---

## Audit 5 — Eriksson cross-walk

**Status:** ✅ COMPLETE (agent 5)
**Verdict:** Reference is **REAL but on viXra, not arXiv** — significant caveats.
**File:** `predrafting/05-eriksson-crosswalk.md`

### Key findings

- **Eriksson Master Map is real:** viXra:2602.0117v2 (Lluis Eriksson, Feb 2026).
- **Internal audit already exists:** session-339 produced `.planning/ym-eriksson-gap-report.md` (501 lines) auditing PhysProof against the Master Map.
- **Collaboration plan exists** at `.planning/ym-collaboration-plan.md` § 2.1 treating Eriksson as one of five live proof-strategy candidates.
- **Public audit repo:** `lluiseriksson/ym-audit` on GitHub.
- **Six PhysProof markdown files** independently reference the work.
- **The Master Map is on viXra**, which is *not* peer-reviewed. Citing it requires careful framing.
- **Audit-tests are mechanical numerical consistency checks**, not analytical certification — important distinction for a formalization paper.
- **Reconstruction caveat:** session-339 reconstructs 39 finer-grained tests against Eriksson's stated 29 (the original list is not in the local copy).

### Cross-walk summary (session-339 reconstruction)

- 8 addressed (genuine)
- 17 partial (type-correct but weakened — most of OS/reconstruction/cluster/Petz layer)
- 6 stub (opaque placeholders + trivial-vacuum witnesses)
- 2 not-addressed (block-spin step preserving transfer positivity + 2^{4k} cancellation)

### §10.5 recommendation: **INCLUDE-WITH-ERIKSSON, with mandatory caveats**

Caveats to embed in §10.5:
1. viXra not arXiv; no peer-review status.
2. Mirroring ≠ endorsement.
3. Audit-tests are mechanical numerical consistency, not analytical certification.
4. Session-339 reconstruction gives 39 rows; Eriksson's stated count is 29; re-verify against the preprint directly OR be explicit the reconstruction is finer-grained.

### Fallback option

If §10.5 risks reading as endorsement of non-peer-reviewed work, move the cross-walk to a **one-page supplementary appendix linked from §11 limitations** rather than the main reproducibility section.

### CHAPTER-PLAN.md deltas

| Section | Current | Delta |
|---|---|---|
| §10.5 status | "decide if worth adding" | **INCLUDE with caveats**, OR move to supplementary appendix. |
| §10.5 source data | (none) | Reference session-339's `.planning/ym-eriksson-gap-report.md` as the load-bearing internal audit; cite the viXra ID `2602.0117v2`; cite Eriksson's public audit repo `github.com/lluiseriksson/ym-audit`. |
| §10.5 framing | (none) | Required non-endorsement language. viXra ≠ arXiv. Mechanical audit ≠ analytical certification. |
| §10.5 row count | (was 29) | Use the session-339 reconstruction's 39 rows, with explicit footnote on why the count differs from Eriksson's stated 29. |
| §11 limitations | (no Eriksson mention) | If §10.5 moves to supplementary appendix, cross-link from §11. Either way, §11 should reflect that the Eriksson cross-walk is *one external lens*, not the only or canonical one. |
| New refs.bib entries | (none) | Need: Eriksson 2026 viXra entry + Eriksson public audit repo entry + Glimm-Jaffe 1987 (the canonical constructive QFT alternative audit framework, for contrast in §10.5 / §11). |

---

## Aggregate next step

When all 5 audits complete:

1. Apply all CHAPTER-PLAN.md deltas in a single commit.
2. Decide drafting mode: `/ars-full` (10-stage automated pipeline) or manual chapter-by-chapter.
3. Begin drafting.
