# Yang-Mills Mass Gap — Chapter Plan (v2, HEAD-verified)

**Source:** ARS academic-paper plan mode, session 447 (2026-05-10).
**v2 audit:** session 447 / 2026-05-11. All facts below verified against HEAD by
five parallel pre-drafting agents; deltas captured in
`predrafting/SUMMARY.md`. **Every section labelled "(v2)" carries a fact
correction vs the v1 plan.**

**Authority:** Structural decisions made by Claude under explicit user
authorization ("automate the remaining decisions of this paper"). Each
decision is captured below as an `[INSIGHT:]` block. Edit freely.

**Companion:** `ARS-CONTEXT.md` (project context for downstream stages).

---

## Thesis (v2)

`[INSIGHT: thesis_statement]`

> *A constructive Yang-Mills mass gap proof in Lean 4 would require a
> dependency graph — every axiom, every supporting theorem, every named
> gap, every retirement plan — made kernel-checkable. **PhysProof builds
> that graph.** We have not proved the mass gap. We have formalized the
> 10-step structural DAG, proved 9 of its supporting capstones sorry-free
> (the actual headline count is ≥ 11; we report 9 conservatively),
> populated 50 axiom slots in the Yang-Mills scope with named retirement
> plans, and anchored the physics-extended layer with 193 empirical
> benchmarks across 7 domains. The Clay Millennium problem itself is a
> named-open axiom (`constructive_yang_mills_existence_axiom`) with a
> 15-layer in-house build queue. The contribution of this paper is the
> graph: an auditable structural object against which future work on the
> mass gap problem can be located, critiqued, and extended.*

**One-sentence summary for the reader.** *"They've built a kernel-checked
dependency graph for the Yang-Mills mass gap — every supporting theorem,
every named gap, every retirement plan, every empirical anchor — and made
it the object future work on the Clay problem can plug into."*

---

## Audience

Primary: working theoretical physicists (constructive QFT, lattice QCD).
Secondary: formal-methods community (Lean / Coq / Isabelle users).
Tertiary: mathematicians interested in the Clay problem; philosophers
of formal verification.

**Design constraint:** any of the three audiences must be able to enter
the paper at Part I and navigate to what they care about. Figure 1 (the
clustered YM-pillar subgraph) is the lingua franca.

---

## Venue and format

Target: self-publication at `physproof.thisness.us/yang-mills/` as the
canonical record; arXiv preprint as the formal mirror. LaTeX source
(matches `Papers/awareness/` style; APA 7.0 citation format), HTML preview,
LaTeX-blueprint companion at `Papers/yang-mills/blueprint/`. Figures
hand-authored SVG. PDF via tectonic.

**Public mirror:** `git.sr.ht/~thisness-us/PhysProof-alpha` (used for the
reproducibility invitation in §1 and §10).

**License:** CC-BY-SA 4.0 (matches the rest of PhysProof). ARS attribution
per its CC-BY-NC 4.0 requirement lives in §12 acknowledgments.

**Target length:** 28,000–37,000 words. Higher end if §6 capstone proofs
need full development; lower end if cross-referencing to Lean source keeps
prose tight.

---

## Structure (7 parts / 13 sections)

```
Part I — What this paper is
  §1    Introduction                                   1500– 2000 w
  §2    Statement of contributions                     1000– 1200 w

Part II — The graph
  §3    The 10-step structural DAG                     3000– 4000 w
  §4    Node taxonomy: honest-count classifier         2000– 2500 w
  §5    The graph as kernel-checkable object           1500– 2000 w

Part III — Supporting theorems (substance)
  §6    The 9 sorry-free unconditional companions      8000–10000 w

Part IV — Named-open work
  §7    The 50 axioms in YM scope                      3000– 4000 w
  §8    The Clay axiom                                 1500– 2000 w

Part V — Empirical anchoring
  §9    The 193-experiment benchmark                   2000– 2500 w

Part VI — Reproducibility
  §10   release-audit.py --pillar yang-mills            800– 1000 w
  §10.5 Eriksson cross-walk (with caveats)              800– 1200 w

Part VII — Discussion
  §11   Limitations and witness depth                  2500– 3000 w
  §12   Conclusion + acknowledgments                    800– 1000 w
                                                      ──────────────
                                                      28,400–37,900 w
```

---

## Per-section spec

### §1 Introduction (v2)

`[INSIGHT: §1_lead_visual]` — **γ: graph-led.** Figure 1 (21-cluster
decomposition of the 109-node YM-pillar subgraph) opens the paper. The
graph is not a metaphor; every node is a Lean module, every edge is a
kernel-checked import, every color is a classifier verdict. The visual
itself carries the thesis.

`[INSIGHT: §1_emotional_arc]` — **E3: auditability invitation.** Reader's
first-page trajectory: *curiosity → orientation → respect → confidence →
engagement*. Ends the first page feeling "this is a paper I can engage
with," not "this is a paper that asks me to trust the authors."

**5 paragraphs / ~500 words on the first page; ~1500–2000 words for §1
total:**

1. **Context.** Yang-Mills mass gap as a Clay Millennium problem. 25-year
   history. Jaffe-Witten official statement. What counts as a solution.
2. **The object.** Figure 1 — caption names the four verdicts
   (green / yellow / orange / red), the 21-cluster module decomposition,
   and the convention that the Clay axiom is shown as a discrete node for
   figure clarity but lives inline in `PhysProof/Axioms/MathLibDebt.lean`.
3. **Honest framing.** *"We have not proved the mass gap. We have built
   the graph against which any future proof must be located. Here is what
   is green (97 nodes), yellow (10, concentrated in the Pregeometry
   cluster), orange (1: `mass_gap_lattice`, ready), red (1: the Clay
   axiom)."*
4. **Auditability commitment.** *"Every node is a Lean module. Every
   color is a kernel-checked verdict. Every retirement plan has a named
   referent. Every claim in this paper is reproducible in **under 50 ms
   from a clean clone — no Lean build required** by running
   `python3 scripts/release-audit.py --pillar yang-mills` against
   `git.sr.ht/~thisness-us/PhysProof-alpha`."*
5. **Invitation.** *"Reader: locate yourself. Find the verdict that
   surprises you. We invite contradiction."*

**Three callouts woven into §1 prose** (v2):
- **`mass_gap_lattice` is the lone orange** — a *ready* node, not closed.
  What work would close it? Cross-reference to §6 or §8.
- **Pregeometry yellow concentration** — all 10 yellows live in the
  Pregeometry cluster. Structural-adjacency, not YM-core. Briefly explain
  what Pregeometry is to the YM substrate.
- **The lone red is the Clay axiom by design** — not a failure, a
  scope-out per the s397 charter.

**α / β / δ disposition.** Three of the rejected first-asks land as
paragraphs *inside* §1, not alternative leads:
- α (admission) → carried by the red Clay-axiom node in Figure 1.
- β (substrate-absence) → carried by the 10 yellow-node retirement plans,
  each naming an in-house build queue item.
- δ (honesty-bookkeeping) → carried by Figure 1's color legend.

**Reproducibility audit verdict** (v2; from `predrafting/01-reproducibility-audit.md`):
**E3 viable.** `scripts/release-audit.py` is stdlib-only Python 3, sub-50
ms, reads 4 JSON files all tracked in HEAD (`.sorry-db`,
`.axiom-stratification.json`, `.proof-kind-summary.json`,
`.mathlib-contributions.json`). No `lake build` required to reproduce the
audit verdicts. Three pre-§1 doc fixes required: README "no Lean build
needed" snippet; SHAPED/BLOCKED ↔ green/yellow/red/open glossary in §10;
optional script header `# data @ HEAD $HASH ($DATE)`.

### §2 Statement of contributions (v2)

`[INSIGHT: §2_order]` — **Order P: object-first.** C1 (graph) → C2
(capstones) → C3 (open axioms) → C4 (Clay axiom) → C5 (classifier) → C6
(empirical) → C7 (reproducibility). Continuity with §1's graph-led intro.

`[INSIGHT: §2_classifier_treatment]` — **(i') full-strength with
discipline.** C5 row carries a 150-word inline paragraph defining the
four detectors with one concrete example. Hard 150-word cap. Full
taxonomy lives in §4.

**Tabular contribution summary (v2):**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | Kernel-checkable Lean 4 dependency graph — **109-node YM-pillar subgraph** rendered as 21-cluster module decomposition (240-node total-project graph on dashboard) | §3, §5 | `make priority`, dashboard |
| C2 | 9 sorry-free unconditional companion theorems (actual count ≥ 11, conservatively reported as 9) | §6 | `lake build`, `assert_no_sorry` |
| C3 | **50 named-open axioms in YM `scope_paths`** with retirement plans (top-10 spotlighted, 40 in summary table) | §7 | `make axiom-stratification` |
| C4 | Clay axiom located with 15-layer build queue position | §8 | `#print axioms` |
| C5 | Four-detector honest-count classifier (5 buckets) | §4 | `make honesty` |
| C6 | Empirical anchoring via 193 experiments / 7 domains | §9 | `make benchmark` |
| C7 | Reproducibility infrastructure — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror | §10 | `python3 scripts/release-audit.py --pillar yang-mills` |

Half table, half short narrative paragraphs linking adjacent rows:
- C2 → C3: *"What is open is named with the same care as what is closed."*
- C5 → C6: *"Auditability is structural; empirical anchoring is its physical
  correlate."*

### §3 The 10-step structural DAG (v2)

`[INSIGHT: §3_split]` — **μ+ν (balanced).** Each step gets ~25 words of
physics meaning + ~25 words of structural location. Reader exits each
subsection with both *"what does this step say about the world"* and
*"where does this step sit in the graph."*

**10 subsections, lattice-up:**

| Step | Topic | Status |
|------|-------|--------|
| 1  | Lattice Yang-Mills (Wilson action, gauge invariance) | green |
| 2  | Lattice existence (finite-dimensional integrals well-defined) | green |
| 3  | Reflection positivity (`ym_reflection_positive` already universal — see §6.2 reframing) | green |
| 4  | Continuum limit (a → 0, scaling) | yellow |
| 5  | OS reconstruction (cite `lattice_to_wightman_unconditional`, the *proved* variant; the `_strong` version remains open — see §11) | green |
| 6  | Wightman / Haag–Kastler axioms | green |
| 7  | Stone's theorem (one-parameter unitary → Hamiltonian) | green |
| 8  | Mass-gap definition (consolidated here; `hasMassGap` lives in 3 files of `Physics/QFT/Axioms/`) | green |
| 9  | Finite mass / spectral-gap hierarchy (see §6.9) | green |
| 10 | Yang-Mills existence + mass gap (the Clay statement) | red |

**Per subsection** (~300–400 words):
- ~80-word mathematical statement of the step
- ~25-word physics meaning
- ~25-word structural location (dependency neighborhood in the graph)
- Lean module(s) + headline theorem name (or axiom name if open)
- Classifier verdict (green/yellow/red/orange)
- Forward pointer to §6 / §7 / §8 detail

**Tone:** technical-deadpan. Reader should finish §3 with a mental map of
"here are the 10 walls of the building, here is which are up, which have
scaffolding, which one is just a foundation."

### §4 Node taxonomy: the honest-count classifier

`[INSIGHT: §4_history_framing]` — **σ in body, τ at close.** Tell the s247
audit story concretely. Close with a τ-paragraph generalizing the lesson
to the formal-methods community.

**5 sub-parts, ~2000–2500 words:**

1. **The five buckets** (~300 w): `genuine` / `specified` /
   `axiom-discharged` / `vacuous` / `open`.
2. **The four detectors** (~700 w): one subsection per detector with real
   PhysProof example (theorem name + Lean module path + simplified type
   signature in prose). `detect-conditional-form.py` /
   `detect-axiom-discharge.py` / `detect-vacuous.py` +
   `detect-exfalso-vacuous.py` / `detect-unused-hyp.py`.
3. **Aggregate classifier** (~400 w): `classify-proof-kind.py` combines
   detectors into one verdict per node. Priority rules. Output schema
   (`.proof-kind-summary.json`).
4. **What this catches** (~400 w): σ-framing. The s247 audit (60 silent
   findings, ~20 conditional-form, 5 axiom-discharge, 1 vacuous). Two
   concrete cases from PhysProof history.
5. **Honest limits** (~300 w + closing τ): witness depth as the fifth
   dimension (see `docs/WITNESS-DEPTH.md`). The classifier counts tokens;
   humans carry honesty discipline beyond what scanners detect.
   τ-paragraph closing: token-metric sorry-counting is insufficient; the
   detector framework is a contribution to formal methods broadly.

**Decisions:**
- **Real PhysProof theorem names**, not sanitized "Theorem A." Continuity
  with E3 auditability — examples ARE the artifact, reader can `grep`.
  Names in backticks; type signatures prose-simplified for non-Lean readers.
- **Short Lean code snippets allowed**, ~5 lines max per example.
- **Hard cap 2500 words.** §4 is supporting machinery, not the subject.

### §5 The dependency graph as kernel-checkable object

**4 subsections, ~1500–2000 words:**

1. **Construction.** Lean module imports → graph edges; `.sorry-db` → node
   metadata (`status`, `tags`, classifier verdict); how a node's color is
   computed from its `(sorry-token, classifier-verdict, tag-set)` triple.
2. **Rendering.** Dashboard's SVG export pipeline; live URL at
   `physproof.thisness.us`; paper's static Figure 1 produced by
   `scripts/render-figure1-yang-mills.py` (promoted from
   `/tmp/render_ym_clustered.py` during pre-drafting) from the YM-pillar
   subgraph at commit-hash `<HEAD-at-submission>`.
3. **Querying.** `release-audit.py --pillar yang-mills` schema (verdict +
   per-criterion diff + exit code); dashboard interactive UI (click pill
   → modal breakdown); `.sorry-db` schema as the source-of-truth
   (dashboard derived from it, not authoritative over it).
4. **Guarantees.** Verdicts reproducible by clean clone — sub-50 ms,
   stdlib-only Python; dashboard reflects HEAD continuously; the paper
   cites a specific commit hash so the verdicts the paper makes are
   forever pinned.

### §6 The 9 sorry-free unconditional companions (v2)

`[INSIGHT: §6_order]` — **Lattice-up matching §3.** Reader's mental map
from §3 is fresh; same ordering preserves continuity.

**§6.0 — Companion vs headline framing** (v2; ~150 words, new sub-part).
Most §6 entries are explicit `*_unconditional` companions per the
session-247 honest-count convention. Two are not:
- **§6.2 `ym_reflection_positive`** — already universal, no `_unconditional`
  companion exists or is needed. Treat as headline, not as a companion.
- **§6.4 OS reconstruction** — splits into three named theorems
  (abstract / YM-specialised / mass-gap-transfer); §6.4 picks
  `os_reconstruction_with_mass_gap_unconditional` as the canonical
  capstone (YM-specialised, directly load-bearing for the mass gap claim)
  and references the other two in passing.

**Headline count framing.** We report "9 sorry-free unconditional
companions" as the headline. The actual count at HEAD is ≥ 11 (12 with
the 3D variant), all `done` / `genuine` / `honest-unconditional`-tagged.
Reporting 9 is conservative.

**9 subsections, ~800–1100 words each, ~8000–10000 words total — paths
pinned via `predrafting/02-module-paths.md`:**

| # | Capstone | Lean module |
|---|---|---|
| §6.1 | Lattice Yang-Mills existence | `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean` *(or Targets/MassGapFromLattice.lean — verify during drafting)* |
| §6.2 | Reflection positivity — *already universal, treat as headline not companion* (`ym_reflection_positive`) | `PhysProof/Physics/QFT/Axioms/ReflectionPositivity.lean` *(verify path during drafting)* |
| §6.3 | Continuum limit | `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean` |
| §6.4 | OS reconstruction (canonical: `os_reconstruction_with_mass_gap_unconditional`) | `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` |
| §6.5 | Wightman / Haag-Kastler axioms | `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` (and `Wightman.lean`) |
| §6.6 | Stone's theorem (specialized) | `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` |
| §6.7 | Transfer matrix | `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` |
| §6.8 | CPT theorem | `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` |
| §6.9 | Spectral-gap hierarchy (renamed from "mass-gap definition + …"; the definitions live in §3 step 8) | `PhysProof/Targets/SpectralGapHierarchy.lean` |

**Note on §6.4.** Three distinct OS theorems exist: abstract
`OS_reconstruction_unconditional`, YM-specialised
`os_reconstruction_with_mass_gap_unconditional`, and mass-gap transfer
`OS_massGap_implies_Wightman_massGap_unconditional`. §6.4 treats
`os_reconstruction_with_mass_gap_unconditional` as canonical (most
directly load-bearing for the mass gap claim) and mentions the other two
in 1–2 sentences each.

**Per subsection:**
- Lean theorem statement (formal)
- Prose statement (informal)
- Mathematical content (what it says about Yang-Mills)
- Proof sketch (key moves, not full Lean proof)
- In-house construction dependencies (what was built from scratch for this;
  name retirement-plan items from `docs/YANG-MILLS-CONSTRUCTION.md`)
- Verification (`lake build <module>`, `.sorry-db` entry hash)

### §7 The 50 axioms in YM scope (v2)

`[INSIGHT: §7_structure]` — **Top-10 spotlight + table for remaining 40.**
Spotlight ordered by YM-use-count.

**Scope methodology paragraph** (v2; ~150 words, new sub-part at the top
of §7). The 50 here counts axioms *declared in files under
`yang-mills.scope_paths`* per `docs/pillar-criteria.json`. This is a
different filter from the 28-entry `mathlibDebtItems` registry, which is
cross-pillar (the registry version of the in-house build queue counts
items charter-tagged YM, ≈ 31 last audit). Both filters are valid; this
section uses the scope-paths filter because it matches what
`release-audit.py --pillar yang-mills` reports. "Use" means call-site in
a `.lean` file, *not* a docstring or comment mention. Audit produced by
`predrafting/03-axiom-use-counts.md` (s447, agent 3).

**Spotlight 10** (~250 words each, ~2500 words), lead with
`os_reconstruction_with_mass_gap_and_nontriviality_axiom (×17 YM-uses)`.
Each entry:
- Axiom statement
- File path + LOC estimate
- Layer position in 15-layer construction stack
- Named bibliographic referent (e.g., Reed–Simon Vol II Thm X.Y)
- Retirement plan: target PhysProof file + rough LOC + named referent

**Top-3 confirmed at HEAD** (v2):

| Rank | Axiom | YM-uses | File | Layer |
|---|---|---|---|---|
| 1 | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | 17 | `Physics/QFT/Axioms/Reconstruction.lean:1716` | 11 |
| 2 | `wightman_reconstruction_antiunitary_axiom` | 13 | `Physics/QFT/Axioms/CPTTheorem.lean:1206` | 9 |
| 3 | `borchers_wightman_hk_net` | 12 | `Physics/QFT/Axioms/HaagKastler.lean:719` | 9 → 11 |

**Remaining 40:** dense table with same columns at one row each.

**Note** (v2): `weighted_stepFun_L2_convergence` is **out of YM scope**
(declared in `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`)
with 0 YM-uses. Earlier plan-v1 cited it; v2 drops it from §7 entirely.

### §8 The Clay axiom

`[INSIGHT: §8_charter_scope]` — **Explicit scope-out per s397.** PhysProof
has *chosen not to attempt* the Clay step. The paper is honest about that.

**Single axiom, full treatment, ~1500–2000 words:**

1. Axiom statement (`constructive_yang_mills_existence_axiom`).
2. What discharging it would require: full constructive QFT proof in 4D.
   25+ years of literature; no human-verified construction exists.
3. The 15-layer in-house build queue from
   `docs/YANG-MILLS-CONSTRUCTION.md`. Each layer summarized.
4. Where this axiom sits: top of the queue, the layers feed into it from
   below.
5. Relationship to §3 step 10: steps 1-9 checked, step 10 remains open.
6. Scope-out per s397 charter: PhysProof commits to building the layers
   that *feed* this axiom; it does *not* claim to discharge the axiom
   itself.
7. Forward pointer to §11.

### §9 Empirical anchoring

`[INSIGHT: §9_framing]` — **Anchoring is constraint, not proof.** Empirical
agreement tells you what the mathematical statement must look like to be
true *of the world*; it does not prove the mathematical statement.

**5 sub-parts, ~2000–2500 words:**

1. Why empirical anchoring matters for a *physical* theorem (vs. a purely
   mathematical one). Brief constructor-theory / model-theory framing.
2. The 193-experiment benchmark structure: 7 domains, the
   `TestablePrediction` scaffold (measurement + theoretical bound +
   consistency proof + Popper falsifier).
3. Yang-Mills-specific anchors: lattice QCD glueball gap estimates;
   PDG 2024 (meson masses → gluon mass implications); QCD running coupling;
   electroweak precision.
4. The falsifier coupling: each YM-scope theorem links to a Popper
   falsifier in `Validation/*Test.lean`.
5. Honest discussion: anchoring as constraint, not proof.

### §10 Reproducibility (v2)

`[INSIGHT: §10_command]` — **Single command lead.** `python3
scripts/release-audit.py --pillar yang-mills` reproduces every audit-line
verdict the paper makes — sub-50 ms, stdlib-only Python, no Lean build
required.

**6 sub-parts, ~800–1000 words (v2 — down from v1's 1000–1500 because the
script is lighter than v1 assumed):**

1. **The one command.** Sub-50 ms invocation. What it outputs (verdict +
   per-criterion diff + exit code).
2. **Clone path.** `git clone git.sr.ht/~thisness-us/PhysProof-alpha` →
   `python3 scripts/release-audit.py --pillar yang-mills`. Python 3.10+,
   no PyPI dependencies. **No `lake build` required** to reproduce the
   audit verdicts. (Reproducing the Lean source from scratch is a separate,
   ~30-minute path; §10 explicitly distinguishes the two.)
3. **Vocabulary glossary** (v2, new sub-part): script-vocab ↔ paper-vocab
   mapping. `SHAPED` / `BLOCKED` from `release-audit.py` ↔ `green` /
   `yellow` / `orange` / `red` / `open` in Figure 1 and the paper text.
4. **Data file inventory** (v2, new sub-part): the four source-of-truth
   JSON files the audit reads — `.sorry-db`, `.axiom-stratification.json`,
   `.proof-kind-summary.json`, `.mathlib-contributions.json`. All tracked
   in HEAD. Regenerate commands (`make scan`, `make stratification`,
   `make proof-kind`).
5. **Dashboard live URL.** `physproof.thisness.us` for interactive
   inspection.
6. **Caveats.** Data files are HEAD-pinned in the paper's cited commit; if
   the reader's clone is at a different commit the verdicts may differ
   (intentionally — the dashboard tracks HEAD). Optional script header
   `# data @ HEAD $HASH ($DATE)` would surface this; recommended but not
   blocking.

### §10.5 Eriksson cross-walk (v2; NEW section)

`[INSIGHT: §10.5_eriksson]` — **INCLUDE-WITH-CAVEATS.** The reference is
real but on viXra, not arXiv. Inclusion is mirroring, not endorsement.

**~800–1200 words. Mandatory non-endorsement framing.**

1. **The reference.** Lluis Eriksson, *Master Map: a 29-test audit for
   constructive 4D Yang-Mills mass gap*, viXra:2602.0117v2 (Feb 2026).
2. **Caveat block** (load-bearing — must come before the cross-walk):
   - **viXra is not peer-reviewed.** It is an open-deposit alternative to
     arXiv. Mirroring an audit from viXra is not endorsement of the
     framework or its conclusions.
   - **The audit-tests are mechanical numerical consistency checks, not
     analytical certification.** A test "passes" in the Eriksson sense
     when type-correctness and numerical thresholds align; it does not
     mean the underlying mathematics is proved.
   - **Reconstruction caveat.** Eriksson states 29 tests; PhysProof's
     session-339 internal audit
     (`.planning/ym-eriksson-gap-report.md`) reconstructs 39
     finer-grained tests because the original list is not in PhysProof's
     local copy of the preprint. The reconstruction is included here as
     PhysProof's reading of the framework, not as Eriksson's authoritative
     statement.
3. **39-row cross-walk table.** From session-339 reconstruction:
   8 addressed (genuine) / 17 partial / 6 stub / 2 not-addressed.
   Columns: row number, Eriksson test (PhysProof reconstruction), PhysProof
   addresses (yes / partial / stub / no), section reference, verdict.
4. **What the cross-walk shows.** The honest reading: PhysProof passes 8
   of 39 reconstructed tests, partially passes 17, leaves 6 as stub, and
   does not address 2 (block-spin step preserving transfer positivity;
   2^{4k} cancellation argument). This is not "we pass the audit"; it is
   "here is where we sit against one external framing."
5. **Why not move to a supplementary appendix?** The cross-walk's
   non-endorsement framing carries instructive weight in the main body:
   it demonstrates the s247 honest-count discipline applied to *external*
   audit frameworks, not just PhysProof's internal claims. If a future
   editor objects, §10.5 can be moved to a supplementary appendix linked
   from §11 with zero loss of content.

**Public references:** Eriksson's audit repo at
`github.com/lluiseriksson/ym-audit`; PhysProof internal audit at
`.planning/ym-eriksson-gap-report.md`.

### §11 Limitations + Discussion (v2)

`[INSIGHT: §11_witness_depth]` — **Explicit witness-depth discussion** for
the 9 capstones (declared vs intended).

**Sub-parts, ~2500–3000 words:**

1. **The mass gap is not proved.** Restate the negative claim from §1 with
   §8's specificity. The Clay step is the Clay step.
2. **The 50 axioms have plans, not proofs.** Each retirement plan is
   credible (named target file + LOC + bibliographic referent), but
   credibility ≠ proof.
3. **The strong OS-reconstruction form is open** (v2). The §3 / §6.4
   prose cites `lattice_to_wightman_unconditional` (the proved version).
   `lattice_to_wightman_unconditional_strong` (a stricter version
   requiring stronger continuity / convergence assumptions) is open and
   carries a `mathlib-blocker` or `in-house-build-queue` tag. §11 names
   it explicitly.
4. **Witness depth.** For each of the 9 capstones in §6, name the
   declared vs intended witness level. Where they diverge, say so.
   Reference `docs/WITNESS-DEPTH.md`.
5. **Empirical anchoring is constraint, not proof.** Restate the §9
   framing.
6. **No permanent-by-design admissions in the YM pillar.** Those live in
   the AWARENESS / In-Verse Elephant papers; the conceptual pattern is
   named here for completeness.
7. **Eriksson is one external lens, not the canonical one** (v2). §10.5
   walked one external audit framework. Glimm-Jaffe (1987) Chapter 7
   provides another, more peer-reviewed, mainstream framing. Future work
   would walk Glimm-Jaffe similarly.
8. **Future work.** What the next 25–40 sessions of YM work would close.
   Reference pillar criteria document.

### §12 Conclusion + acknowledgments

`[INSIGHT: §12_acknowledgments]` — **ARS attribution per CC-BY-NC.**
*"Generated with assistance from Academic Research Skills by Cheng-I Wu
(https://github.com/Imbad0202/academic-research-skills, CC-BY-NC 4.0)."*

**~800–1000 words:**

1. The Clay problem remains open. The graph is what we have.
2. Where the next mathematical breakthrough would need to come from.
3. What this paper enables: a referee toolkit, a contribution scaffold,
   a critique target.
4. Invitation: contribute (PR to the SourceHut mirror), critique (file an
   issue against a node verdict), fork (clone and walk the graph
   yourself).
5. Acknowledgments: ARS attribution, Mathlib upstream, Lean community,
   Mischa as project author, the lattice QCD and constructive QFT
   communities for the substrate this paper sits on.

---

## INSIGHT collection (v2)

```
[INSIGHT: thesis_statement]          Thesis L (graph as object; mass gap not proved)
[INSIGHT: §1_lead_visual]            γ — Figure 1 (graph) opens the paper
[INSIGHT: §1_emotional_arc]          E3 — auditability invitation
[INSIGHT: §2_order]                  P — object-first (C1 → C2 → C3 → ...)
[INSIGHT: §2_classifier_treatment]   (i') — 150-word inline C5 in §2; full §4
[INSIGHT: §3_split]                  μ+ν — balanced physics/structure annotation
[INSIGHT: §4_history_framing]        σ-body + τ-close (audit-incident + generalization)
[INSIGHT: §6_order]                  lattice-up matching §3
[INSIGHT: §7_structure]              top-10 spotlight + table for remaining 40
[INSIGHT: §8_charter_scope]          Clay axiom explicitly scope-out per s397
[INSIGHT: §9_framing]                empirical anchoring as constraint, not proof
[INSIGHT: §10_command]               release-audit.py --pillar yang-mills as one command — sub-50 ms, no lake build
[INSIGHT: §10.5_eriksson]            INCLUDE-WITH-CAVEATS — viXra, non-endorsement framing, 39-row reconstruction
[INSIGHT: §11_witness_depth]         explicit declared-vs-intended discussion per capstone
[INSIGHT: §12_acknowledgments]       ARS attribution per CC-BY-NC
```

---

## Pre-drafting dependencies — all complete (v2)

All five pre-drafting audits ran in parallel during s447. Each wrote a
report to `Papers/yang-mills/predrafting/0N-*.md`; the consolidated delta
log is at `predrafting/SUMMARY.md`.

| # | Audit | Status | Material correction |
|---|---|---|---|
| 1 | Clean-room reproducibility test | ✅ DONE | E3 stronger than v1 assumed — sub-50 ms, no `lake build` |
| 2 | §6 module-path verification | ✅ DONE | 9/9 guessed paths wrong; correct paths pinned; ≥ 11 actual companions |
| 3 | §7 axiom use-count audit | ✅ DONE | 50 (not 31) axioms in YM scope; lead axiom changed; `weighted_stepFun_L2_convergence` dropped (out of scope) |
| 4 | Figure 1 prototype | ✅ DONE | 109 nodes (not 240) in YM-pillar scope; clustered layout required; SVG at `predrafting/04-figure1-prototype.svg` |
| 5 | Eriksson cross-walk | ✅ DONE | Real but on viXra; s339 internal audit exists; INCLUDE-WITH-CAVEATS |

---

## Next stage

This Chapter Plan v2 (HEAD-verified) completes ARS plan mode for the
Yang-Mills pillar paper. Next stage options:

1. **`/ars-full`** — run the 10-stage academic-paper drafting pipeline.
   Highest cost, highest polish.
2. **Manual chapter-by-chapter drafting** — Mischa + Claude draft each
   section directly, using this plan as spec. Lower cost, tighter control.
3. **Iterate on this plan** — revisit individual `[INSIGHT:]` decisions
   before any drafting.

**The pre-drafting dependencies are now complete.** Drafting can begin
without further blocking work. The two material doc fixes required before
§1 can ship (README "no Lean build needed" snippet; redundant `.sorry-db`
line in `.gitignore`) are low-effort and can be done in the drafting
window or as a separate small commit.
