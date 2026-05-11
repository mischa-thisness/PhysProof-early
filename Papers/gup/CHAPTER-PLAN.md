# Grand Unified Proof — Chapter Plan (v2, HEAD-verified)

**Source:** Pillar 2 plan mode, session 447 (2026-05-10). Companion to
`Papers/yang-mills/CHAPTER-PLAN.md` (v2, HEAD-verified) and the second
pillar paper in the PhysProof five-pillar series.

**v2 audit:** session 447 / 2026-05-11. All facts below verified against HEAD
by five parallel pre-drafting agents; deltas captured in
`predrafting/SUMMARY.md`. **Every section labelled "(v2)" carries a fact
correction vs the v1 plan.**

**Authority:** Structural decisions made by Claude under explicit user
authorization. Each decision is captured below as an `[INSIGHT:]` block.
Edit freely.

**Companion:** `ARS-CONTEXT.md` (to be drafted as a downstream artefact).

---

## Thesis (v2)

`[INSIGHT: thesis_statement]`

> *A constructive grand-unification proof in Lean 4 would require a
> dependency graph — every gauge-group embedding, every anomaly
> cancellation, every Higgs orbit, every running-coupling β-function, every
> named-open axiom, every retirement plan — made kernel-checkable.
> **PhysProof builds that graph.** We have not proved grand unification.
> The empirical conjecture (does SU(5), Spin(10), or any other unifying
> simple group describe nature; do the gauge couplings actually meet at
> one scale; does the proton decay) is not in this paper's scope. We have
> formalized the four-capstone GUT structure, proved 5 sorry-free
> capstones covering anomaly cancellation, the `suEquiv` bridge,
> mass-gap universality, the SU(5) Georgi-Glashow capstone, the
> Spin(10) Baez-Huerta capstone, and the grand unified bootstrap;
> populated **11 axiom slots** in the GUP scope (7 L3 + 4 L4) with
> stratification levels and named bibliographic referents; and anchored
> the physics-extended layer with the proton-lifetime / weak-mixing-angle /
> asymptotic-freedom Validation triple. Three infrastructure blockers
> remain named-open with PhysProof retirement plans: the Higgs mechanism
> in `SymmetryBreaking.lean` (~8 sessions), the β-functions and
> coupling-unification proof in `CouplingUnification.lean` (~8 sessions),
> and the `noSmallSubgroups` / Gleason-Yamabe fragment (~5 sessions).
> The contribution of this paper is the graph: an auditable structural
> object against which future work on grand unification can be located,
> critiqued, and extended.*

**One-sentence summary for the reader.** *"They've built a
kernel-checked dependency graph for grand unification — every gauge-group
embedding, every named-open infrastructure piece, every Validation anchor
— wired downstream of the Yang-Mills mass gap and ready for whoever
closes the three named blockers."*

`[INSIGHT: gup_vs_ym_framing]` — **Pillar 2 is partially blocked, not
shaped.** Per `release-audit.py --pillar gup` and
`docs/PILLAR-COMPLETION-CRITERIA.md`, GUP has three named-open
infrastructure blockers (Higgs, β-functions, noSmallSubgroups). The
thesis above states this directly. The paper does not frame GUP as
"shaped with zero blockers" the way YM is. The 20–25-session estimate
in pillar-criteria.json is the honest measure.

`[INSIGHT: no_single_clay_axiom]` — **Grand unification has no single
"Clay axiom" equivalent.** Unlike Yang-Mills (where the entire pillar
collapses onto `constructive_yang_mills_existence_axiom`), grand
unification is a *family* of open questions: (a) is any unifying simple
group the right one; (b) do the couplings actually unify; (c) does the
proton decay; (d) is there a right-handed neutrino. The paper §8 treats
this absence as *content*, not a missing piece: GUP is structurally
plural in a way YM is not. The closest analogues in PhysProof are the
three named-open infrastructure blockers plus the downstream Yang-Mills
existence axiom that GUP inherits transitively.

`[INSIGHT: graph_and_capstone_framing]` — **(v2)** **PhysProof's
contribution is graph-and-capstone, not first-formalization.** Per
`predrafting/05-literature-scan.md`, PhysLean (Tooby-Smith et al.,
arXiv:2405.08863, CPC 2025; renamed from HepLean) already formalizes
SU(5), Pati-Salam, local anomaly cancellation, the Two-Higgs-Doublet
stability proof (which found a non-trivial error in
Maniatis–von Manteuffel–Nachtmann–Nagel 2006), and CKM-matrix
structure. **PhysProof is not the first Lean formalization of
GUT-adjacent material.** PhysProof is the first to wire GUT structure
to a kernel-checked DAG with capstone-level theorems, the
`_unconditional`-companion convention, the honest-count classifier,
and the YM mass-gap inheritance. PhysLean is broad and shallow across
HEP; PhysProof's GUP pillar is narrow and deep on the four-capstone
GUT DAG. The two libraries are complementary, not competing. §11 carries
a 200–300-word short note making this contrast explicit. The phrase
"first formalization of GUTs in Lean" does NOT appear in the paper.

---

## Audience

Primary: theoretical physicists in particle phenomenology and GUT model
building (Georgi-Glashow lineage, Pati-Salam lineage, Spin(10) lineage,
beyond-standard-model phenomenology).
Secondary: formal-methods community (Lean / Coq / Isabelle users) —
particularly readers interested in how representation-theory and Lie
group infrastructure ports to a proof assistant, and how a
capstone-oriented graph (PhysProof) relates to a digitalization library
(PhysLean).
Tertiary: grand-unification-curious mathematicians; philosophers of
formal verification interested in how a "partially blocked" pillar
differs in shape from a "shaped" one.

**Design constraint:** the three audiences must each be able to enter at
Part I and navigate to what they care about. Figure 1 (the clustered
GUP-pillar subgraph) is the lingua franca, paralleling YM's Figure 1.

---

## Venue and format

Target: self-publication at `physproof.thisness.us/gup/` as the canonical
record; arXiv preprint as the formal mirror. LaTeX source (matches
`Papers/yang-mills/` style; APA 7.0 citation format), HTML preview,
LaTeX-blueprint companion at `Papers/gup/blueprint/`. Figures
hand-authored SVG. PDF via tectonic.

**Public mirror:** `git.sr.ht/~thisness-us/PhysProof-alpha` (used for the
reproducibility invitation in §1 and §10).

**License:** CC-BY-SA 4.0 (matches the rest of PhysProof). ARS attribution
per its CC-BY-NC 4.0 requirement lives in §12 acknowledgments.

**Target length:** 24,000–32,000 words. Shorter than YM because (a) the
capstone-count is smaller (5 sorry-free capstones vs YM's 9–11) and
(b) the open-blocker list is named but not yet built (§7 is denser per
axiom but lighter in aggregate than YM §7's 50-axiom catalog).

`[INSIGHT: target_length_smaller]` — **24-32k word target, ~5k below YM.**
GUP's open-blocker list is shorter, its axiom catalog is smaller (11 vs
50), and §8's "no single Clay axiom" framing replaces YM §8's full
treatment of one axiom. The Spin(10) and SU(5) capstones in §6 will
expand if reviewers want fuller representation-theory content.

---

## Structure (7 parts / 13 sections)

```
Part I — What this paper is
  §1    Introduction                                   1500– 2000 w
  §2    Statement of contributions                     1000– 1200 w

Part II — The graph
  §3    The four-capstone GUT DAG                      2500– 3500 w
  §4    Node taxonomy: honest-count classifier         1200– 1500 w
        (cross-reference YM §4; minimal restatement)
  §5    The graph as kernel-checkable object           1000– 1500 w
        (cross-reference YM §5)

Part III — Supporting theorems (substance)
  §6    The 5 sorry-free capstones                     5500– 7000 w

Part IV — Named-open work
  §7    The 11 axioms in GUP scope + 3 infrastructure
        blockers                                       3500– 4500 w
  §8    Why GUP has no single Clay axiom               1200– 1500 w

Part V — Empirical anchoring
  §9    Proton decay, weak mixing, coupling running    1800– 2300 w

Part VI — Reproducibility
  §10   release-audit.py --pillar gup                   800– 1000 w

Part VII — Discussion
  §11   Limitations, external audit, witness depth     2200– 2800 w
  §12   Conclusion + acknowledgments                    800– 1000 w
                                                      ──────────────
                                                      25,000–31,800 w
```

`[INSIGHT: structure_count_match]` — **7 parts / 13 sections to mirror
YM exactly.** Same parts, same section count, with §10.5 (the YM
Eriksson cross-walk) absorbed into §11 as the PhysLean comparison short
note (~200–300 words). The §11 word budget rises by ~200 vs the v1 plan
to host this note.

---

## Per-section spec

### §1 Introduction (v2)

`[INSIGHT: §1_lead_visual]` — **γ: graph-led.** Figure 1 (the **19-node
GUP-pillar subgraph** — 8 in-scope `.sorry-db` nodes + 1 synthetic
upstream YM Clay axiom + 3 synthetic named-open infrastructure blockers
+ 4 synthetic L4 placeholder axioms + 3 synthetic empirical-anchor
nodes — rendered as a **5-column horizontal lateral fan** with 16
clusters per `predrafting/04-figure1-notes.md`) opens the paper. The
graph is not a metaphor; every sorry-db node is a Lean module, every
edge is a kernel-checked import or named dependency, every color is a
classifier verdict. The Yang-Mills mass-gap node is rendered as an
*upstream input* (a single dashed-red node lower-left, arcs into the
capstone).

`[INSIGHT: §1_emotional_arc]` — **E3: auditability invitation.** Reader's
first-page trajectory: *curiosity → orientation → respect → confidence →
engagement*. Same as YM, with a distinct closing tilt: GUP is a
*partially-blocked* pillar, and the paper invites the reader to locate
where they would attack the three named blockers.

**5 paragraphs / ~500 words on the first page; ~1500–2000 words for §1
total:**

1. **Context.** Grand unification as a 50-year programme (Georgi-Glashow
   1974, Pati-Salam 1974, Spin(10) 1975, Baez-Huerta 2010 algebraic
   reframing). What "grand unification" empirically claims: gauge
   couplings unify at ~10¹⁶ GeV, the proton decays, fermions fit into
   irreducible representations of a single simple group.
2. **The object.** Figure 1 — caption names the four verdicts
   (green / yellow / orange / red), the lateral-fan decomposition, the
   upstream Yang-Mills dashed-red node, and the three named-open
   infrastructure nodes (Higgs / β-functions / noSmallSubgroups). The
   audit-4 distribution lands here: **10 green / 5 yellow / 3 orange /
   1 red** across 19 nodes.
3. **Honest framing.** *"We have not proved grand unification. We have
   built the graph against which any future proof must be located. Here
   is what is green (anomaly cancellation, `suEquiv` bridge,
   mass-gap universality, grand unified bootstrap, SM gauge group),
   yellow (4 L4 placeholder axioms — Elitzur / FMS / Pati-Salam spin
   isomorphism / Bekenstein verification — and the Spin(10) tile, which
   reads yellow because its capstone is axiom-discharged against
   `baez_huerta_commutative_axiom`), orange (3 named-open infrastructure
   blockers: Higgs / β-functions / noSmallSubgroups), red (the inherited
   YM Clay axiom)."*
4. **Auditability commitment.** *"Every node is a Lean module. Every
   color is a kernel-checked verdict. Every retirement plan has a named
   referent. Every claim in this paper is reproducible in **under 50 ms
   from a clean clone — no Lean build required** by running
   `python3 scripts/release-audit.py --pillar gup` against
   `git.sr.ht/~thisness-us/PhysProof-alpha`. At HEAD the verdict is
   **BLOCKED** with the three named infrastructure blockers — this is
   the correct verdict and the paper is honest about it."*
5. **Invitation.** *"Reader: locate yourself. If you want to attack a
   named blocker, the three retirement plans in §7 each name a target
   file, a rough LOC, and a bibliographic referent. We invite
   contradiction and contribution."*

**Three callouts woven into §1 prose** (v2):
- **The upstream Yang-Mills dependency.** GUP `_unconditional`
  companions discharge their mass-gap conjuncts via
  `yang_mills_existence_and_mass_gap_unconditional` (the YM headline
  pinned at `PhysProof/Targets/YangMillsMassGap.lean:387` per
  `Papers/yang-mills/predrafting/02-module-paths.md`). The Clay-axiom
  inheritance is named, not hidden — and visible as the dashed-red edge
  in Figure 1.
- **The Spin(10) full-fermion-content closure is out of scope** per
  `docs/PILLAR-COMPLETION-CRITERIA.md` — it sits on the frontier of
  representation theory and is deliberately deferred. The yellow
  Spin(10) tile in Figure 1 reads yellow not because Spin(10) is
  *broken* but because its capstone is axiom-discharged against the
  private `baez_huerta_commutative_axiom`.
- **The three infrastructure blockers are named, not Mathlib-blocked.**
  Per the s397 charter (`docs/YANG-MILLS-CONSTRUCTION.md`), the GUP
  blockers are in-house build-queue items: Higgs in
  `SymmetryBreaking.lean` (real file, 32 KB, 8 sorrys gating
  `stabilizer_is_standard_model`); β-functions in
  `CouplingUnification.lean` (**real file, 0 sorrys at HEAD** — the
  blocker is "no unification capstone declared yet," not "sorry count
  > 0"); Gleason-Yamabe / noSmallSubgroups partially closed via
  `SOConnectivity.lean`'s SO(n,ℝ)/SO(n,ℂ) instances, only the
  SU(n) → Mathlib bridge remains.

**Reproducibility audit verdict** (v2; from
`predrafting/01-reproducibility-audit.md`): **E3 viable after the
Phase-A audit fix landed.** The pre-drafting audit surfaced a BLOCKER:
v1 of `release-audit.py` treated `drafted` ledger entries as cleared,
returning `SHAPED (0 blocker(s))` and contradicting the paper's
"partially-blocked" thesis. The s447 Phase-A fix tightened the
per-pillar gate to require `status ∈ {filed, in-review, merged}`,
matching the v4.0.0 release-gate logic. At HEAD post-fix, the script
returns `BLOCKED (3 blocker(s))` in 0.04 s, exit 0 — restoring the §1
E3 invitation truthfully. The shared README "no Lean build needed"
snippet + §10 glossary fixes carry over from YM/Bootstrap audits.

### §2 Statement of contributions (v2)

`[INSIGHT: §2_order]` — **Order P: object-first.** C1 (graph) → C2
(capstones) → C3 (open axioms + infrastructure blockers) → C4 (why no
single Clay axiom) → C5 (classifier cross-reference) → C6 (empirical) →
C7 (reproducibility). Continuity with §1's graph-led intro.

`[INSIGHT: §2_classifier_treatment]` — **(ii) cross-reference.** GUP §4
is a *thin* restatement of YM §4 (the classifier is the same; the four
detectors are the same). C5 row carries one paragraph pointing to YM §4
for full treatment.

**Tabular contribution summary (v2):**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | Kernel-checkable Lean 4 dependency graph — GUP-pillar subgraph (8 in-scope `.sorry-db` nodes + 11 synthetic nodes for inherited YM axiom, named-open blockers, L4 placeholders, empirical anchors) rendered as **5-column horizontal lateral fan** with upstream YM dependency surfaced | §3, §5 | `make priority`, dashboard |
| C2 | **5 sorry-free capstones** covering anomaly cancellation, `suEquiv` bridge, mass-gap universality, SU(5) Georgi-Glashow, Spin(10) Baez-Huerta, and grand unified bootstrap — composed of 4 `_unconditional` companions (s440) + 1 fully-discharged algebraic capstone | §6 | `lake build`, `assert_no_sorry` |
| C3 | **11 named axioms** in GUP scope (7 L3 + 4 L4) with named referents; **3 named-open infrastructure blockers** with retirement plans | §7 | `make axiom-stratification` |
| C4 | Plural-not-single open structure: why GUP has no Clay-axiom analogue | §8 | (structural, not auditable) |
| C5 | Four-detector honest-count classifier — *cross-reference* to YM §4 | §4 | `make honesty` |
| C6 | Empirical anchoring — proton lifetime (Super-K 2020), weak mixing angle (PDG 2024), asymptotic freedom (CMS / ATLAS) | §9 | `make benchmark` |
| C7 | Reproducibility — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror; BLOCKED verdict at HEAD post-Phase-A fix | §10 | `python3 scripts/release-audit.py --pillar gup` |

Half table, half short narrative paragraphs linking adjacent rows:
- C2 → C3: *"The five capstones are downstream of the three named
  infrastructure blockers; the blockers' retirement order determines
  which capstones strengthen first."*
- C3 → C4: *"The 11 axioms have named referents; the three blockers have
  retirement plans; but the empirical conjecture that any specific group
  is the right grand-unifying one has no single mathematical surrogate."*
- C5 → C6: *"The classifier is shared with YM; the empirical anchoring
  is specific to GUP."*

`[INSIGHT: §2_graph_and_capstone_contribution]` — **(v2)** The C1 + C2
rows should be read together as the *graph-and-capstone* contribution
that §11's PhysLean short-note frames. PhysLean covers more
gauge-group and anomaly-cancellation material at the digitalization
layer; PhysProof contributes the kernel-checked DAG plus the
capstone-level theorems on top of the YM mass-gap dependency. §2 names
this division of labour in one sentence between C2 and C3.

### §3 The four-capstone GUT DAG (v2)

`[INSIGHT: §3_capstone_decomposition]` — **Four GUT capstones, not 10
DAG steps.** Unlike YM's lattice-up 10-step DAG, GUP's structure is a
four-way capstone fan (Georgi-Glashow / Pati-Salam / Spin(10) / SM
embedding) plus the universality theorem and the bootstrap closure.
This is a different shape and the section is written that way — the
lateral-fan layout of Figure 1 (audit 04) is the structural correlate.

`[INSIGHT: §3_split]` — **μ+ν (balanced).** Each capstone gets ~25 words
of physics meaning + ~25 words of structural location. Reader exits each
subsection with both *"what does this capstone say about the world"*
and *"where does this capstone sit in the graph."*

**6 subsections, ~2500–3500 words total:**

| # | Topic | Status |
|---|-------|--------|
| §3.1 | Standard-Model gauge-group embedding (SM ↪ G with Z₆ kernel) | green |
| §3.2 | Anomaly cancellation (A(5̄) + A(10) = 0; Spin(10) auto) | green |
| §3.3 | Symmetry breaking (Higgs mechanism, orbit analysis) | yellow (named-open: Higgs) |
| §3.4 | Coupling unification (β-functions, RGE flow) | yellow (named-open: β-functions; **0 sorrys at HEAD but no unification capstone declared yet**) |
| §3.5 | Mass-gap universality across compact simple G | green (via YM `_unconditional` discharge) |
| §3.6 | Grand unified bootstrap (philosophical closure) | green (axiom-discharged against `BekensteinVerificationBoundHolds.placeholder`; honest companion sorry-free) |

**Per subsection** (~400–600 words):
- ~80-word mathematical statement of the capstone
- ~25-word physics meaning
- ~25-word structural location (dependency neighborhood in the graph)
- Lean module(s) + headline theorem name
- Classifier verdict (green/yellow/red/orange)
- Forward pointer to §6 / §7 / §8 detail

**Tone:** technical-deadpan. Reader should finish §3 with a mental map
of "here are the four walls of the GUT building, two are up, two have
named scaffolding, and there is an upstream wall (Yang-Mills mass gap)
shared with Pillar 1."

`[INSIGHT: §3.4_zero_sorrys_caveat]` — **(v2)** The §3.4 row must say
plainly that `CouplingUnification.lean` has 0 sorrys at HEAD but no
unification capstone has been declared yet. Per
`predrafting/03-axiom-inventory.md` blocker-row #2: the blocker is
*"no unification capstone declared yet,"* not *"sorry-count > 0."*
Reader mis-read risk: "yellow with 0 sorrys" sounds contradictory if
not explained.

### §4 Node taxonomy: cross-reference to YM §4 (v1)

`[INSIGHT: §4_cross_reference]` — **Thin restatement.** GUP §4 cites
YM §4 for full treatment and includes only what is GUP-specific:
the per-GUP-axiom classifier verdicts and the three infrastructure
blockers' classifier-tag status.

**3 sub-parts, ~1200–1500 words:**

1. **Bucket recap** (~300 w): five buckets reused from YM §4
   (`genuine` / `specified` / `axiom-discharged` / `vacuous` / `open`).
   No new buckets for GUP.
2. **GUP-specific classifier verdicts** (~600 w): a small table mapping
   each GUP capstone to its (sorry-token, classifier-verdict, tag-set)
   triple. Five entries plus the three infrastructure blockers.
3. **The s247 honest-count discipline carried forward** (~300 w):
   pointer to YM §4 for the four detectors. GUP's
   `_unconditional`-companion set follows the same pattern: the
   conditional-form capstones (`grand_unified_proof_su5`,
   `grand_unified_proof_spin10`, `mass_gap_universality`,
   `grand_unified_bootstrap`) each have a paired `_unconditional`
   companion (all status=done s440), per
   `Targets/GrandUnification.lean:572–737`.

`[INSIGHT: §4_classifier_reclassification_risk]` — **(v2)** Per
`predrafting/02-module-paths.md` anomaly #1: `.sorry-db` reports
`grand_unified_proof_su5` and `grand_unified_proof_spin10` as
`proof_kind=genuine`, despite both being structurally conditional-form
(take mass-gap hypothesis, project into existential conclusion). Either
(a) the conditional-form detector failed to flag them and a
`make conditional-form` re-run will reclassify, or (b) the additional
algebraic content (anomaly-cancellation, embedding injectivity,
gauge-boson count) lifts the body past the tuple-projection threshold.
§4's GUP-specific classifier table should reflect the result of the
re-run; if reclassification lands, the table changes the verdict from
`genuine` to `specified` for both.

### §5 The dependency graph as kernel-checkable object (v1)

`[INSIGHT: §5_cross_reference]` — **Cross-reference YM §5 for the
construction / rendering / querying machinery.** GUP §5 reports only
GUP-specific facts: how the subgraph is extracted, how the upstream YM
dependency is visualized, where the dashboard live URL is.

**3 sub-parts, ~1000–1500 words:**

1. **Construction.** Lean module imports → graph edges within
   `PhysProof/Physics/GUT/` and `PhysProof/Targets/GrandUnification.lean`,
   plus the upstream-YM dependency edges that surface the Clay-axiom
   inheritance. `.sorry-db` → node metadata (8 in-scope GUP nodes).
2. **Rendering.** Static Figure 1 produced by
   `scripts/render-figure1-gup.py` (production renderer per
   `predrafting/04-figure1-notes.md`; adapted from the YM/Bootstrap
   sibling renderers) from the GUP-pillar subgraph at commit-hash
   `<HEAD-at-submission>`. Layout: 5-column horizontal lateral fan,
   16 clusters, 19 nodes total (8 sorry-db + 11 synthetic).
3. **Querying.** `release-audit.py --pillar gup` schema (verdict at
   HEAD post-Phase-A is **BLOCKED**); cross-reference to YM §5 for
   the full machinery.

### §6 The 5 sorry-free capstones (v2)

`[INSIGHT: §6_order]` — **Capstone-out matching §3.** Reader's mental
map from §3 is fresh; same ordering preserves continuity.

`[INSIGHT: §6_count_is_5]` — **5 capstones at HEAD.** Per
`predrafting/02-module-paths.md` (5 of 6 guessed paths verbatim
correct), the capstone roster is: `anomaly_cancels_su5` (fully
discharged algebraic), `def suEquiv` + supporting lemmas
(scaffolding, not a capstone proper), and the four `_unconditional`
companions from session 440: `grand_unified_proof_su5_unconditional`,
`grand_unified_proof_spin10_unconditional`,
`mass_gap_universality_unconditional`, and
`grand_unified_bootstrap_unconditional`. Counting:
**4 `_unconditional` companions + 1 fully-discharged algebraic
capstone = 5 sorry-free capstones**, with `suEquiv` (a `def` + 4
supporting lemmas) treated as bridge infrastructure that underwrites
the `instCompactSimpleLieGroupSU_mathlib` instance transfer.

**§6.0 — Capstone vs scaffolding framing** (v2; ~150 words, new
sub-part). Three of the five tile entries are explicit
`*_unconditional` companions per the session-247 honest-count
convention. One is a fully-discharged algebraic theorem
(`anomaly_cancels_su5`). One is a bridge `def` (`suEquiv`) plus 4
supporting lemmas — counted as scaffolding-vs-capstone, included in §6
as a structural-context subsection but not toward the capstone tally.
The `_unconditional` companion roster lands in session 440; each
discharges its YM mass-gap conjunct(s) via
`yang_mills_existence_and_mass_gap_unconditional`, making the Clay-axiom
inheritance syntactically visible.

**6 subsections, ~900–1200 words each, ~5500–7000 words total — paths
HEAD-verified by `predrafting/02-module-paths.md` (5/6 verbatim):**

| # | Capstone | Lean module |
|---|---|---|
| §6.1 | Anomaly cancellation (`anomaly_cancels_su5`, line 199) | `PhysProof/Physics/GUT/AnomalyCancellation.lean` |
| §6.2 | `suEquiv` bridge (`def suEquiv` line 127 + 4 supporting lemmas) | `PhysProof/Targets/GrandUnification.lean` |
| §6.3 | SU(5) Georgi-Glashow capstone (`grand_unified_proof_su5_unconditional` line 572) | `PhysProof/Targets/GrandUnification.lean` |
| §6.4 | Spin(10) Baez-Huerta capstone (`grand_unified_proof_spin10_unconditional` line 616) | `PhysProof/Targets/GrandUnification.lean` |
| §6.5 | Mass-gap universality (`mass_gap_universality_unconditional` line 654) | `PhysProof/Targets/GrandUnification.lean` |
| §6.6 | Grand unified bootstrap (`grand_unified_bootstrap_unconditional` line 707) | `PhysProof/Targets/GrandUnification.lean` |

**Per subsection:**
- Lean theorem statement (formal)
- Prose statement (informal)
- Mathematical content (what it says about grand unification)
- Proof sketch (key moves — for the four `_unconditional` companions,
  the move is "discharge mass-gap conjunct via
  `yang_mills_existence_and_mass_gap_unconditional` at the matching
  gauge group")
- In-house construction dependencies (`suEquiv` as the representative
  non-trivial in-house construction; the
  `instCompactSimpleLieGroupSU_mathlib` transfer instance)
- Verification (`lake build <module>`, `assert_no_sorry` guard listed
  at `Targets/GrandUnification.lean:743–748` — ACTIVE on all four
  `_unconditional` companions, SKIPPED on the conditional-form
  variants with named upstream sorry dependency
  [`baez_huerta_commutative`,
  `inclSM_range_eq_stabilizer → stabilizer_le_inclSM_range`])

`[INSIGHT: §6_upstream_ym]` — **Honest naming of YM upstream
dependency.** Each `_unconditional` companion in GUP discharges its
mass-gap conjunct via the YM unconditional axiom. §6 names this chain
explicitly in every relevant subsection — *not* as a hidden detail but
as the load-bearing closure mechanism. Reader exits §6 understanding
that "GUP sorry-free unconditional" is *contingent on* "YM unconditional
sorry-free via constructive_yang_mills_existence_axiom."

`[INSIGHT: §6.6_bekenstein_axiom_naming]` — **(v2)** §6.6's honest
framing must surface the load-bearing L4-placeholder axiom.
`grand_unified_bootstrap_unconditional` discharges
`BekensteinVerificationBoundHolds.placeholder` (`Targets/GrandUnification.lean:506`,
the L4-frontier axiom enumerated as row 10 of §7 Part A). The body
appears sorry-free because the file has no `sorry` token at that
declaration, but the verdict per CHAPTER-PLAN §6.6 is
*axiom-discharged*; the §6.6 prose must say this plainly and
cross-reference to §7 Part A row 10. Per
`predrafting/02-module-paths.md` anomaly #5.

`[INSIGHT: §6.2_suEquiv_noSmallSubgroups_link]` — **(v2)** §6.2 should
mention the bridge that surfaces the `noSmallSubgroups` blocker. The
`instCompactSimpleLieGroupSU_mathlib` instance transfer (line 171)
depends on `noSmallSubgroups` upstream — per the
`Targets/GrandUnification.lean:164–169` docstring: *"All fields except
`noSmallSubgroups` are fully proved in CompactSimple.lean. Topology
mismatch propagates here as 1 sorry per instance."* §6.2 surfaces the
§7 Part B blocker #3 (Gleason-Yamabe / SU(n) bridge, ~5 sessions) as
a structurally adjacent open piece.

### §7 Open work: 11 axioms + 3 infrastructure blockers (v2)

`[INSIGHT: §7_structure]` — **Two-part: axiom catalog + blocker
retirement plans.** Unlike YM §7 (50 axioms, top-10 spotlight + table
for remaining 40), GUP §7 has only **11 axioms** and 3 named
infrastructure blockers. Both fit comfortably in full treatment.

**Scope methodology paragraph** (~150 words, first sub-part). The 11
here counts axioms *declared in files under* `gup.scope_paths` per
`docs/pillar-criteria.json` (`PhysProof/Physics/GUT/` and
`PhysProof/Targets/GrandUnification.lean`). Per
`predrafting/03-axiom-inventory.md`, the GUP-scope distribution is
**7 L3 + 4 L4 = 11 axioms** — one above the v1 plan's count because
v1 missed the `private axiom baez_huerta_commutative_axiom` at
`Physics/GUT/Spin10Model.lean:255`. The private auxiliary discharges
`inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS` and is
consumed by `baez_huerta_commutative_diagram` at line 273. Mirrors
the Bootstrap pillar's `finite_lattice_gap_decidable_axiom` private
pattern. Layer assignment: L3 (commutative-diagram closure between
named L3 embeddings; not in `frontierResearchItems`, not in
`mathlibDebtItems`).

**Part A — 11 GUP-scope axioms** (~2000 words):

| Axiom | Level | GUP-use | File:line | Named referent |
|---|---|---|---|---|
| `Spin10` | L3 | 21 | `Physics/GUT/Spin10Model.lean:123` | Killing-Cartan classification of simple Lie groups |
| `inclSU5_Spin10` | L3 | 9 | `Physics/GUT/Spin10Model.lean:201` | Baez-Huerta 2010, standard representation theory |
| `inclPS_Spin10` | L3 | 9 | `Physics/GUT/Spin10Model.lean:213` | Baez-Huerta 2010, standard representation theory |
| `BekensteinVerificationBoundHolds.placeholder` | L4 (frontier) | 3 | `Targets/GrandUnification.lean:506` | Bekenstein 1981 (verification-side bound) |
| `baez_huerta_commutative_axiom` (private) | L3 | 3 | `Physics/GUT/Spin10Model.lean:255` | Baez-Huerta 2010 commutative diagram |
| `Spin10.instGroup` | L3 | 2 | `Physics/GUT/Spin10Model.lean:125` | Killing-Cartan classification |
| `Spin10.instTopologicalSpace` | L3 | 2 | `Physics/GUT/Spin10Model.lean:126` | Killing-Cartan classification |
| `Spin10.instCompactSimpleLieGroup` | L3 | 2 | `Physics/GUT/Spin10Model.lean:131` | Killing-Cartan classification |
| `PatiSalamSpinIsomorphismHolds.placeholder` | L4 (frontier) | 2 | `Physics/GUT/PatiSalam.lean:620` | Pati-Salam 1974 + Baez-Huerta 2010 |
| `ElitzurTheoremHolds.placeholder` | L4 (frontier) | 2 | `Physics/GUT/SymmetryBreaking.lean:656` | Elitzur 1975 (gauge symmetry cannot break spontaneously on lattice) |
| `FmsMechanismHolds.placeholder` | L4 (frontier) | 2 | `Physics/GUT/SymmetryBreaking.lean:681` | Fröhlich-Morchio-Strocchi 1981 |

**Spotlight ordering** (~250 w each for the top 3, ~80 w each for the
remaining 8). Lead with `Spin10 (×21 GUP-uses)` — the type axiom, the
dominant L3 surface, anchor of the 7-axiom Spin(10) cluster (type + 3
instances + 2 embeddings + 1 commutativity axiom). Co-retires as a
single Spin(10) representation-theory build piece when Mathlib's
Clifford-algebra Spin(n) infrastructure stabilizes.

Each entry: axiom statement, file:line, layer position (where
applicable in the 15-layer charter stack), named bibliographic
referent, retirement plan.

**Part B — 3 named-open infrastructure blockers** (~1500 words):

Per `docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 2, all three HEAD-
verified by `predrafting/03-axiom-inventory.md`:

| # | Blocker | Target file | HEAD status | Estimated sessions |
|---|---------|-------------|-------------|-------------------|
| 1 | Higgs mechanism (symmetry breaking, orbit analysis of adjoint action) | `PhysProof/Physics/GUT/SymmetryBreaking.lean` | real — file exists (32 KB, 8 sorrys gating `stabilizer_is_standard_model`; `assert_no_sorry` disabled at lines 725 + 743) | 8 |
| 2 | β-functions / coupling unification | `PhysProof/Physics/GUT/CouplingUnification.lean` | real — file exists (12 KB), **0 sorrys at HEAD**; 4 asymptotic-freedom theorems land via `betaCoeff_SM` definitional unfolding; the *unification* proof (Δα_inv(M_GUT) = 0 at one scale) is not yet declared | 8 |
| 3 | `noSmallSubgroups` / Gleason-Yamabe | partial: `Algebra/LieGroup/CompactSimple.lean:253` (field defined) + `Targets/GrandUnification.lean:168` (SU(n) bridge sorry-equivalent) | real — SO(n,ℝ)/SO(n,ℂ) closed via `SOConnectivity.lean:3108, 3196` (`matrix_noSmallSubgroups_real/complex`); SU(n) → Mathlib `Matrix.specialUnitaryGroup` topology-mismatch bridge remains | 5 |

Each entry (~500 words): what the blocker says mathematically, what the
retirement plan looks like (specific lemmas to prove, named referents),
which downstream capstones strengthen on closure. Blocker #2's row must
clarify "0 sorrys, but no unification capstone declared yet" so reader
does not mis-read as "sorry-laden file." Blocker #3's row should reflect
the partial-closure state: SO families are closed; the remaining gap is
the SU(n) bridge, narrower than the original Gleason-Yamabe framing.

`[INSIGHT: §7_charter_alignment]` — **GUP's 3 blockers are in-house
build-queue items per the s397 charter.** Per
`docs/YANG-MILLS-CONSTRUCTION.md`, the GUP infrastructure blockers are
not "Mathlib-blocked" — they are PhysProof build-queue items with
named target files and rough LOC. The Gleason-Yamabe fragment is the
one possible exception (upstream Mathlib *or* in-house) and the
`pillar-criteria.json` `kind=mathlib_pr` annotation reflects the
optionally-upstream classification.

`[INSIGHT: §7_phantom_followup]` — **(v2)** Per
`predrafting/01-reproducibility-audit.md` MAJOR row #2 (and
`predrafting/03-axiom-inventory.md` anomaly #1): `pillar-criteria.json`
lines 148–152 declare GUP's `headline_theorems` as
`anomaly_cancellation`, `suEquiv`, `grand_unification_consistency`.
**These three names do not exist as theorems at HEAD.** `suEquiv` is a
`def`, not a theorem (`Targets/GrandUnification.lean:127`);
`anomaly_cancellation` and `grand_unification_consistency` have no
matching declarations at all. The §6 prose uses only the real names
(`anomaly_cancels_su5`, the four `_unconditional` companions); the
criteria-JSON phantom-name fix is **a separate followup tracked in
`predrafting/SUMMARY.md`**, not part of this paper's drafting scope.

### §8 Why GUP has no single Clay axiom (v1)

`[INSIGHT: §8_plural_open_structure]` — **GUP is structurally plural,
not single-axiom.** This is the section that most departs from YM. YM
§8 treats one axiom (`constructive_yang_mills_existence_axiom`); GUP
§8 explains why there is no analogue and what that means.

**Single section, ~1200–1500 words:**

1. **The empirical conjecture is plural.** Grand unification names a
   *family* of conjectures: (a) does the SM gauge group embed into a
   unifying simple G that nature actually realises; (b) do the gauge
   couplings unify at one scale; (c) does the proton decay (and at what
   rate); (d) is there a right-handed neutrino; (e) is supersymmetry
   needed for unification.
2. **No single mathematical surrogate.** Each open question has its own
   mathematical content (anomaly cancellation is closed; symmetry
   breaking is named-open; coupling unification is named-open;
   right-handed neutrino is a representation-theory consequence already
   formalized). No single axiom states "grand unification holds."
3. **The closest analogue: the inherited YM axiom.** GUP's
   `_unconditional` companions discharge through
   `constructive_yang_mills_existence_axiom`. In this sense, *Yang-Mills
   is GUP's Clay axiom* — proving the YM mass gap unconditionally for
   any specific compact simple G would unblock GUP's mass-gap conjunct
   instances.
4. **Why this is not a missing piece.** A pillar whose open structure is
   plural is not a deficit of formalization; it is the *correct* shape
   of the empirical question. The paper's contribution is to make this
   plurality kernel-checkable: each open question is a distinct named
   blocker, not a single hidden axiom.
5. **Forward pointer to §11 (limitations).** The honest limit is that
   *some* of these open questions (especially "is supersymmetry needed")
   are not even in PhysProof's scope — they are conjectures about
   nature, not theorems-in-waiting.

### §9 Empirical anchoring (v1)

`[INSIGHT: §9_framing]` — **Anchoring is constraint, not proof.**
Identical framing to YM §9. Empirical agreement tells you what the
mathematical statement must look like to be true *of the world*; it does
not prove the mathematical statement.

`[INSIGHT: §9_gup_anchors]` — **Three named anchors.** Proton lifetime
(Super-K 2020), weak mixing angle (PDG 2024), asymptotic freedom
(CMS / ATLAS). Each lives in a `PhysProof/Validation/ParticlePhysics/`
file with the `TestablePrediction` scaffold (measurement + theoretical
bound + consistency proof + falsifier). These are the GUT-relevant
anchors; GUP inherits the broader 193-experiment benchmark from
PhysProof's cross-pillar coverage.

**4 sub-parts, ~1800–2300 words:**

1. Why empirical anchoring matters for a *grand unified* theorem (vs.
   a purely group-theoretic one). Brief BSM-phenomenology framing.
2. The three GUP-specific anchors:
   - **Proton lifetime** — Super-K 2020, p → e⁺π⁰ lower bound 2.4 × 10³⁴
     years (`Validation/ParticlePhysics/GUTTest.lean`).
   - **Weak mixing angle** — PDG 2024 MS-bar scheme,
     sin²θ_W(M_Z) = 0.23121 ± 0.00004
     (`Validation/ParticlePhysics/GUTTest.lean`).
   - **Asymptotic freedom** — CMS 2015 / ATLAS 2024, running of α_s from
     1.78 GeV to 1 TeV (`Validation/ParticlePhysics/AsymptoticFreedomTest.lean`).
3. The cross-Validation linkage: GUT-relevant nearby anchors —
   electroweak precision (Z mass, W mass), top-quark mass for
   running-coupling RGE inputs, neutrino oscillations as right-handed
   neutrino evidence.
4. Honest discussion: each anchor is a constraint, not a proof of
   unification. Super-K's lower bound rules out the simplest minimal
   SU(5) but does not rule out flipped SU(5), Spin(10), or
   supersymmetric extensions. The empirical evidence narrows the
   GUT-candidate space without selecting a unique winner.

### §10 Reproducibility (v2)

`[INSIGHT: §10_command]` — **Single command lead.** `python3
scripts/release-audit.py --pillar gup` reproduces every audit-line
verdict the paper makes — sub-50 ms, stdlib-only Python, no Lean build
required. At HEAD post-Phase-A fix the verdict is **BLOCKED** with the
three named infrastructure blockers, exit 0.

**5 sub-parts, ~800–1000 words:**

1. **The one command.** Sub-50 ms invocation. What it outputs (BLOCKED
   verdict + the three named blockers + exit 0). Optional companion:
   `python3 scripts/release-audit.py --pillar gup --json` for
   structured output; `python3 scripts/release-audit.py --what-blocks gup`
   for the blocker list.
2. **Clone path.** Same as YM §10. Python 3.10+, no PyPI dependencies.
   No `lake build` required to reproduce the audit verdicts.
3. **Vocabulary glossary.** SHAPED / BLOCKED from `release-audit.py` ↔
   green / yellow / orange / red / open in Figure 1 and the paper text.
   At HEAD GUP reports **BLOCKED** — this is the correct verdict for a
   partially-blocked pillar and the paper is honest about it.
4. **Data file inventory.** Same four JSON files as YM §10
   (`.sorry-db`, `.axiom-stratification.json`,
   `.proof-kind-summary.json`, `.mathlib-contributions.json`); all
   tracked in HEAD. Plus `docs/pillar-criteria.json` for scope_paths
   + headline_theorems + blockers.
5. **Dashboard live URL.** `physproof.thisness.us` for interactive
   inspection. Cross-reference to YM §10 for full machinery.

### §11 Limitations + Discussion (v2)

`[INSIGHT: §11_witness_depth]` — **Explicit witness-depth discussion**
for the 5 capstones (declared vs intended).

`[INSIGHT: §11_physlean_short_note]` — **(v2)** PhysLean comparison
short-note replaces YM's Eriksson cross-walk slot. Per
`predrafting/05-literature-scan.md`: PhysLean (Tooby-Smith,
arXiv:2405.08863, CPC 2025; GitHub `HEPLean/PhysLean`; renamed from
HepLean) already formalizes SU(5), Pati-Salam, local anomaly
cancellation (with reference to arXiv:1912.10022 charge-equation
solving), Two-Higgs-Doublet stability (first physics-paper-error
discovered via formalization, in Maniatis–von Manteuffel–Nachtmann–
Nagel 2006), and CKM-matrix structure. **PhysProof is not the first
Lean formalization of GUT-adjacent material.** §11 sub-part 8 carries
the short-note (~200–300 words).

**Sub-parts, ~2200–2800 words:**

1. **Grand unification is not proved.** Restate the negative claim
   from §1 with §8's specificity. The empirical conjecture is plural;
   the named open blockers are three.
2. **The three named blockers have plans, not proofs.** Each retirement
   plan is credible (named target file + LOC + bibliographic referent),
   but credibility ≠ proof. Plainly: blocker #1 (Higgs) is real and
   sorry-laden in `SymmetryBreaking.lean`; blocker #2 (β-functions) is
   real but the file currently has 0 sorrys with no unification capstone
   declared — the gap is in capstone-stating, not capstone-proving;
   blocker #3 (`noSmallSubgroups`) is partially closed and the
   remaining piece is the SU(n) bridge.
3. **The L4 placeholder axioms are weakest.** Four GUP-scope axioms
   sit at level L4 (Elitzur, FMS, Pati-Salam spin isomorphism,
   Bekenstein verification). These are placeholders for theorems that
   exist in the physics literature but are not yet formalized in
   PhysProof or Mathlib. Each needs a retirement plan. The Bekenstein
   placeholder load-bears on §6.6 (the `grand_unified_bootstrap`
   axiom-discharge).
4. **Witness depth.** For each of the 5 capstones in §6, name the
   declared vs intended witness level. The Spin(10) capstone is
   particularly thin: the full fermion-content closure is out of
   scope per `pillar-criteria.json` and remains a frontier item.
   Reference `docs/WITNESS-DEPTH.md`.
5. **Empirical anchoring is constraint, not proof.** Restate the §9
   framing.
6. **The upstream YM dependency is a real constraint.** GUP's
   `_unconditional` companions are sorry-free *contingent on* the YM
   unconditional axiom remaining axiom-discharged at the Clay step.
   If YM mass-gap turns out to be false for some specific G, GUP's
   `mass_gap_universality_unconditional` falls.
7. **No permanent-by-design admissions in the GUP pillar.** Those
   live in the AWARENESS / In-Verse Elephant papers; the conceptual
   pattern is named here for completeness.
8. **External audit: PhysLean short-note** (~200–300 words, v2).
   PhysLean (Tooby-Smith arXiv:2405.08863, CPC 2025; GitHub link;
   `physlean.com`) is the only published Lean formalization that
   overlaps GUP pillar content. Structure of the short-note:
   - **PhysLean named** (~80 w): what PhysLean covers — SM gauge
     group (`PhysLean/Particles/StandardModel/Basic.lean`),
     Pati-Salam (`PhysLean/Particles/BeyondTheStandardModel/PatiSalam/Basic.lean`),
     Georgi-Glashow SU(5), local anomaly cancellation as a
     polynomial-equation system, 2HDM stability, CKM matrices —
     and what PhysProof's GUP pillar covers that PhysLean does not
     yet: Spin(10) capstone structure (PhysLean's `ProjectIdeas`
     page lists Spin(10) as a proposed project, not done),
     mass-gap universality discharged through YM, the honest-count
     classifier framework, the `_unconditional` companion convention.
   - **Complementary, not competing** (~80 w): PhysLean is a
     broad-and-shallow digitalization library; PhysProof's GUP pillar
     is narrow-and-deep on the four-capstone GUT DAG with honest-count
     classifier verdicts and named-open infrastructure blockers.
     Future collaboration is the right framing — PhysLean's
     gauge-group and anomaly-cancellation infrastructure could
     upstream-feed PhysProof, and PhysProof's capstone-and-classifier
     framework could be portable to PhysLean's broader HEP coverage.
   - **No Eriksson-style external GUT audit** (~80 w): unlike the YM
     pillar where Eriksson 2026 (viXra) advertises a 29-test
     mechanical audit, no published GUT-proof framework provides a
     comparable testable specification. Textbook treatments
     (Mohapatra, Ross, Langacker) do not enumerate testable
     structural claims at this resolution. Future work would benefit
     from a Master-Map-style external GUT audit; this paper does not
     construct one.
   - **Honest framing** (~60 w): PhysProof is not the first to
     formalize GUT-adjacent material in Lean. The GUP pillar's
     contribution is the *capstone-and-graph* structure plus the
     YM-dependency wiring, not pioneering-status.
9. **Future work.** What the next 20–25 sessions of GUP work would
   close. Reference `pillar-criteria.json` § gup.

### §12 Conclusion + acknowledgments

`[INSIGHT: §12_acknowledgments]` — **ARS attribution per CC-BY-NC.**
*"Generated with assistance from Academic Research Skills by Cheng-I Wu
(https://github.com/Imbad0202/academic-research-skills, CC-BY-NC 4.0)."*

**~800–1000 words:**

1. Grand unification remains open as a family of empirical conjectures.
   The graph is what we have.
2. Where the next mathematical breakthrough would need to come from
   (Higgs mechanism formalization, β-function machinery, Gleason-Yamabe
   topology, full Spin(10) representation theory).
3. What this paper enables: a referee toolkit, a contribution scaffold,
   a critique target.
4. Invitation: contribute (PR to the SourceHut mirror — attack one of
   the three named infrastructure blockers, or contribute to PhysLean
   and feed upstream), critique (file an issue against a node verdict),
   fork (clone and walk the graph yourself).
5. Acknowledgments: ARS attribution, Mathlib upstream, Lean community,
   PhysLean and Tooby-Smith for the parallel digitalization library
   that the §11 short note contrasts with, Mischa as project
   author, the GUT model-building community (Georgi-Glashow lineage,
   Pati-Salam lineage, Baez-Huerta) for the substrate this paper sits
   on.

---

## INSIGHT collection (v2)

```
[INSIGHT: thesis_statement]                Thesis G (graph as object; grand unification not proved; plural open structure)
[INSIGHT: gup_vs_ym_framing]               Pillar 2 is partially blocked, not shaped — named-open 3-blocker structure
[INSIGHT: no_single_clay_axiom]            No single axiom analogous to YM's Clay axiom; structurally plural
[INSIGHT: graph_and_capstone_framing]      (v2) PhysProof's contribution is graph-and-capstone, not first-formalization (PhysLean overlaps)
[INSIGHT: target_length_smaller]           24-32k word target, ~5k below YM
[INSIGHT: structure_count_match]           7 parts / 13 sections to mirror YM (§10.5 absorbed into §11 as PhysLean short-note)
[INSIGHT: §1_lead_visual]                  γ — Figure 1 (5-column lateral fan, 19 nodes, 10/5/3/1 color distribution) opens the paper
[INSIGHT: §1_emotional_arc]                E3 — auditability invitation with partial-blocker tilt
[INSIGHT: §2_order]                        P — object-first (C1 → C2 → C3 → C4 → ...)
[INSIGHT: §2_classifier_treatment]         (ii) — thin cross-reference to YM §4 in §2 C5 row
[INSIGHT: §2_graph_and_capstone_contribution]  (v2) C1 + C2 framed as graph-and-capstone vs PhysLean's digitalization layer
[INSIGHT: §3_capstone_decomposition]       Four-capstone fan + universality + bootstrap, not 10-step DAG
[INSIGHT: §3_split]                        μ+ν — balanced physics/structure annotation
[INSIGHT: §3.4_zero_sorrys_caveat]         (v2) CouplingUnification.lean has 0 sorrys but no unification capstone — clarify in row
[INSIGHT: §4_cross_reference]              Thin restatement; full classifier in YM §4
[INSIGHT: §4_classifier_reclassification_risk]  (v2) `grand_unified_proof_su5/spin10` may reclassify from `genuine` to `specified`
[INSIGHT: §5_cross_reference]              Cross-reference YM §5 for graph machinery
[INSIGHT: §6_order]                        capstone-out matching §3
[INSIGHT: §6_count_is_5]                   5 capstones reported (4 _unconditional + 1 algebraic; suEquiv counted as scaffolding)
[INSIGHT: §6_upstream_ym]                  YM Clay-axiom inheritance named in every §6 subsection
[INSIGHT: §6.6_bekenstein_axiom_naming]    (v2) Bootstrap's axiom-discharge against BekensteinVerificationBoundHolds.placeholder named explicitly
[INSIGHT: §6.2_suEquiv_noSmallSubgroups_link]  (v2) §6.2 surfaces the noSmallSubgroups bridge openly
[INSIGHT: §7_structure]                    Two-part: 11 axioms (7 L3 + 4 L4) + 3 infrastructure blockers, no spotlight cut needed
[INSIGHT: §7_charter_alignment]            GUP blockers as in-house build-queue items per s397 charter
[INSIGHT: §7_phantom_followup]             (v2) 3 phantom headline names in pillar-criteria.json — followup, not paper scope
[INSIGHT: §8_plural_open_structure]        GUP has no Clay-axiom analogue; structurally plural is the correct shape
[INSIGHT: §9_framing]                      empirical anchoring as constraint, not proof
[INSIGHT: §9_gup_anchors]                  Three named anchors: proton lifetime, weak mixing, asymptotic freedom
[INSIGHT: §10_command]                     release-audit.py --pillar gup; BLOCKED verdict at HEAD post-Phase-A fix
[INSIGHT: §11_witness_depth]               explicit declared-vs-intended discussion per capstone (Spin(10) is thin)
[INSIGHT: §11_physlean_short_note]         (v2) 200–300-word PhysLean comparison short-note replacing YM's §10.5 Eriksson cross-walk slot
[INSIGHT: §12_acknowledgments]             ARS attribution per CC-BY-NC; PhysLean and Tooby-Smith named
```

---

## Pre-drafting dependencies — all complete (v2)

All five pre-drafting audits ran in parallel during s447. Each wrote a
report to `Papers/gup/predrafting/0N-*.md`; the consolidated delta log
is at `predrafting/SUMMARY.md`.

| # | Audit | Status | Material correction |
|---|---|---|---|
| 1 | Clean-room reproducibility test | ✅ DONE | 1 BLOCKER (Phase-A fix landed: per-pillar status filter now requires `filed/in-review/merged`) + 7 MAJOR + 6 MINOR. Verdict at HEAD post-fix: `BLOCKED (3 blocker(s))`, 0.04 s. |
| 2 | §6 module-path verification | ✅ DONE | **5/6 paths verbatim correct** (sharp contrast with YM's 0/9). Capstone count 5 confirmed. §6.6 axiom-discharge against `BekensteinVerificationBoundHolds.placeholder` surfaced; §6.2 `noSmallSubgroups` bridge surfaced; reclassification risk for SU(5)/Spin(10) flagged. |
| 3 | §7 axiom inventory | ✅ DONE | **11 axioms, not 10** — v1 missed `private axiom baez_huerta_commutative_axiom`. 7 L3 + 4 L4. Three named-open blockers all HEAD-verified, all real, three caveats added (β-funcs 0-sorry, noSmallSubgroups partial, private auxiliary). |
| 4 | Figure 1 prototype | ✅ DONE | 19 nodes (8 sorry-db + 11 synthetic), 16 clusters, **5-column horizontal lateral fan** layout wins over vertical alt on three load-bearing criteria; **10 green / 5 yellow / 3 orange / 1 red** distribution lands §1 thesis verbatim. SVG at `predrafting/04-figure1-prototype.svg`. |
| 5 | External-audit literature scan | ✅ DONE | **PhysLean (HepLean) exists and overlaps materially** — SU(5), Pati-Salam, anomaly cancellation, 2HDM, CKM all present. Spin(10) listed as PhysLean project idea (not done). PhysProof is NOT first Lean GUT formalization. §11 short-note recommendation: 200–300 words contrasting graph-and-capstone (PhysProof) with broad-digitalization (PhysLean). No published Eriksson-equivalent for GUT proofs. |

---

## Next stage

This Chapter Plan v2 (HEAD-verified) completes ARS plan mode for the
Grand Unified Proof pillar paper. Next stage options:

1. **`/ars-full`** — run the 10-stage academic-paper drafting pipeline.
   Highest cost, highest polish.
2. **Manual chapter-by-chapter drafting** — Mischa + Claude draft each
   section directly, using this plan as spec. Lower cost, tighter
   control.
3. **7-parallel-drafter dispatch** — mirror the Yang-Mills s447 Phase
   C1 dispatch: 7 Opus agents drafting §1–§12 in parallel, each given
   the v2 plan as the contract. Recommended path given GUP is the
   middle pillar and the plan is tight.

**The pre-drafting dependencies are now complete.** Drafting can begin
without further blocking work. Two followups are tracked separately
in `predrafting/SUMMARY.md` and are NOT part of this paper's drafting
scope: (a) the 3-phantom-headline-name fix in `pillar-criteria.json`
lines 148–152 (replace `anomaly_cancellation`, `suEquiv`,
`grand_unification_consistency` with real s440 unconditional-companion
names); (b) the shared README "no Lean build needed" snippet + §10
glossary edits (one-fix-benefits-three-pillar-papers).
