# Grand Unified Proof — Chapter Plan (v1)

**Source:** Pillar 2 plan mode, session 447 (2026-05-10). Drafted as the
companion to `Papers/yang-mills/CHAPTER-PLAN.md` (v2, HEAD-verified) and
the second pillar paper in the PhysProof five-pillar series.

**Authority:** Structural decisions made by Claude under explicit user
authorization ("generate CHAPTER-PLAN.md v1 for GUP"). Each decision is
captured below as an `[INSIGHT:]` block. Edit freely.

**Pre-drafting status:** Not yet audited. Five HEAD-verification audits
(mirroring YM's predrafting cycle) are listed in **Pre-drafting
dependencies** below; none have run. v1 facts below are HEAD-believed but
not HEAD-verified — every claim becomes a v2 candidate correction target.

**Companion:** `ARS-CONTEXT.md` (to be drafted as a downstream artefact).

---

## Thesis (v1)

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
> unconditional companions covering anomaly cancellation, the `suEquiv`
> bridge, mass-gap universality, the SU(5) Georgi-Glashow capstone, the
> Spin(10) Baez-Huerta capstone, and the grand unified bootstrap;
> populated 10 axiom slots in the GUP scope with stratification levels L3
> (Killing-Cartan classification, Baez-Huerta embeddings) and L4
> (Elitzur, FMS, Pati-Salam spin isomorphism, Bekenstein-verification);
> and anchored the physics-extended layer with the
> proton-lifetime / weak-mixing-angle / asymptotic-freedom Validation
> triple. Three infrastructure blockers remain named-open with PhysProof
> retirement plans: the Higgs mechanism in `SymmetryBreaking.lean`
> (~8 sessions), the β-functions and coupling-unification proof in
> `CouplingUnification.lean` (~8 sessions), and the
> `noSmallSubgroups` / Gleason-Yamabe fragment (~5 sessions). The
> contribution of this paper is the graph: an auditable structural object
> against which future work on grand unification can be located,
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

---

## Audience

Primary: theoretical physicists in particle phenomenology and GUT model
building (Georgi-Glashow lineage, Pati-Salam lineage, Spin(10) lineage,
beyond-standard-model phenomenology).
Secondary: formal-methods community (Lean / Coq / Isabelle users) —
particularly readers interested in how representation-theory and Lie
group infrastructure ports to a proof assistant.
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
capstone-count is smaller (5 sorry-free unconditional companions vs YM's
9–11) and (b) the open-blocker list is named but not yet built (§7 is
denser per axiom but lighter in aggregate than YM §7's 50-axiom catalog).

`[INSIGHT: target_length_smaller]` — **24-32k word target, ~5k below YM.**
GUP's open-blocker list is shorter, its axiom catalog is smaller (10 vs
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
  §6    The 5 sorry-free unconditional companions      5500– 7000 w

Part IV — Named-open work
  §7    The 10 axioms in GUP scope + 3 infrastructure
        blockers                                       3500– 4500 w
  §8    Why GUP has no single Clay axiom               1200– 1500 w

Part V — Empirical anchoring
  §9    Proton decay, weak mixing, coupling running    1800– 2300 w

Part VI — Reproducibility
  §10   release-audit.py --pillar gup                   800– 1000 w

Part VII — Discussion
  §11   Limitations and witness depth                  2000– 2500 w
  §12   Conclusion + acknowledgments                    800– 1000 w
                                                      ──────────────
                                                      24,800–31,500 w
```

`[INSIGHT: structure_count_match]` — **7 parts / 13 sections to mirror
YM exactly.** Same parts, same section count, with §10.5 (the YM
Eriksson cross-walk) absorbed into §11 limitations as a 200-word note
on external audit frameworks for GUP (none currently published with
PhysProof-comparable resolution).

---

## Per-section spec

### §1 Introduction (v1)

`[INSIGHT: §1_lead_visual]` — **γ: graph-led.** Figure 1 (GUP-pillar
subgraph — the four-capstone GUT DAG plus the three named-open
infrastructure blockers, rendered as a clustered module decomposition)
opens the paper. The graph is not a metaphor; every node is a Lean
module, every edge is a kernel-checked import, every color is a
classifier verdict. The Yang-Mills mass-gap node is rendered as an
*upstream input* (a single node colored according to its YM-pillar
verdict, which at HEAD is the YM Clay axiom).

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
   (green / yellow / orange / red), the GUP-pillar cluster decomposition,
   the upstream Yang-Mills node, and the three named-open infrastructure
   nodes (Higgs / β-functions / noSmallSubgroups).
3. **Honest framing.** *"We have not proved grand unification. We have
   built the graph against which any future proof must be located. Here
   is what is green (anomaly cancellation, `suEquiv` bridge, SU(5)
   embedding, Spin(10) representation-theory skeleton), yellow (3 named
   infrastructure blockers: Higgs / β-functions / noSmallSubgroups),
   orange (none at the GUP boundary itself), red (the inherited YM Clay
   axiom and the 4 GUP L4 placeholder axioms for Elitzur / FMS /
   Pati-Salam spin isomorphism / Bekenstein verification)."*
4. **Auditability commitment.** *"Every node is a Lean module. Every
   color is a kernel-checked verdict. Every retirement plan has a named
   referent. Every claim in this paper is reproducible in **under 50 ms
   from a clean clone — no Lean build required** by running
   `python3 scripts/release-audit.py --pillar gup` against
   `git.sr.ht/~thisness-us/PhysProof-alpha`."*
5. **Invitation.** *"Reader: locate yourself. If you want to attack a
   named blocker, the three retirement plans in §7 each name a target
   file, a rough LOC, and a bibliographic referent. We invite
   contradiction and contribution."*

**Three callouts woven into §1 prose:**
- **The upstream Yang-Mills dependency.** GUP `_unconditional`
  companions discharge their mass-gap conjuncts via
  `yang_mills_existence_and_mass_gap_unconditional`. The Clay-axiom
  inheritance is named, not hidden.
- **The Spin(10) full-fermion-content closure is out of scope** per
  `docs/PILLAR-COMPLETION-CRITERIA.md` — it sits on the frontier of
  representation theory and is deliberately deferred.
- **The three infrastructure blockers are named, not Mathlib-blocked.**
  Per the s397 charter (`docs/YANG-MILLS-CONSTRUCTION.md`), the GUP
  blockers are also in-house build-queue items: Higgs in
  `SymmetryBreaking.lean`, β-functions in `CouplingUnification.lean`,
  Gleason-Yamabe / noSmallSubgroups as a Geometry / topology layer.

### §2 Statement of contributions (v1)

`[INSIGHT: §2_order]` — **Order P: object-first.** C1 (graph) → C2
(capstones) → C3 (open axioms + infrastructure blockers) → C4 (why no
single Clay axiom) → C5 (classifier cross-reference) → C6 (empirical) →
C7 (reproducibility). Continuity with §1's graph-led intro.

`[INSIGHT: §2_classifier_treatment]` — **(ii) cross-reference.** GUP §4
is a *thin* restatement of YM §4 (the classifier is the same; the four
detectors are the same). C5 row carries one paragraph pointing to YM §4
for full treatment.

**Tabular contribution summary:**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | Kernel-checkable Lean 4 dependency graph — GUP-pillar subgraph rendered as clustered module decomposition with upstream YM dependency surfaced | §3, §5 | `make priority`, dashboard |
| C2 | 5 sorry-free unconditional companion theorems covering anomaly cancellation, `suEquiv` bridge, mass-gap universality, SU(5) capstone, Spin(10) capstone, and grand unified bootstrap | §6 | `lake build`, `assert_no_sorry` |
| C3 | 10 named axioms in GUP scope (L3 + L4) with named referents; 3 named-open infrastructure blockers with retirement plans | §7 | `make axiom-stratification` |
| C4 | Plural-not-single open structure: why GUP has no Clay-axiom analogue | §8 | (structural, not auditable) |
| C5 | Four-detector honest-count classifier — *cross-reference* to YM §4 | §4 | `make honesty` |
| C6 | Empirical anchoring — proton lifetime (Super-K 2020), weak mixing angle (PDG 2024), asymptotic freedom (CMS / ATLAS) | §9 | `make benchmark` |
| C7 | Reproducibility — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror | §10 | `python3 scripts/release-audit.py --pillar gup` |

Half table, half short narrative paragraphs linking adjacent rows:
- C2 → C3: *"The five capstones are downstream of the three named
  infrastructure blockers; the blockers' retirement order determines
  which capstones strengthen first."*
- C3 → C4: *"The 10 axioms have named referents; the three blockers have
  retirement plans; but the empirical conjecture that any specific group
  is the right grand-unifying one has no single mathematical surrogate."*
- C5 → C6: *"The classifier is shared with YM; the empirical anchoring
  is specific to GUP."*

### §3 The four-capstone GUT DAG (v1)

`[INSIGHT: §3_capstone_decomposition]` — **Four GUT capstones, not 10
DAG steps.** Unlike YM's lattice-up 10-step DAG, GUP's structure is a
four-way capstone fan (Georgi-Glashow / Pati-Salam / Spin(10) / SM
embedding) plus the universality theorem and the bootstrap closure.
This is a different shape and the section is written that way.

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
| §3.4 | Coupling unification (β-functions, RGE flow) | yellow (named-open: β-functions) |
| §3.5 | Mass-gap universality across compact simple G | green (via YM `_unconditional` discharge) |
| §3.6 | Grand unified bootstrap (philosophical closure) | green (axiom-discharged; honest companion sorry-free) |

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

### §5 The dependency graph as kernel-checkable object (v1)

`[INSIGHT: §5_cross_reference]` — **Cross-reference YM §5 for the
construction / rendering / querying machinery.** GUP §5 reports only
GUP-specific facts: how the subgraph is extracted, how the upstream YM
dependency is visualized, where the dashboard live URL is.

**3 sub-parts, ~1000–1500 words:**

1. **Construction.** Lean module imports → graph edges within
   `PhysProof/Physics/GUT/` and `PhysProof/Targets/GrandUnification.lean`,
   plus the upstream-YM dependency edges that surface the Clay-axiom
   inheritance. `.sorry-db` → node metadata.
2. **Rendering.** Static Figure 1 produced by
   `scripts/render-figure1-gup.py` (to be promoted from a pre-drafting
   prototype) from the GUP-pillar subgraph at commit-hash
   `<HEAD-at-submission>`.
3. **Querying.** `release-audit.py --pillar gup` schema; cross-reference
   to YM §5 for the full machinery.

### §6 The 5 sorry-free unconditional companions (v1)

`[INSIGHT: §6_order]` — **Capstone-out matching §3.** Reader's mental
map from §3 is fresh; same ordering preserves continuity.

`[INSIGHT: §6_count_is_5]` — **5 unconditional companions at HEAD.** Per
`Targets/GrandUnification.lean:572–737`, the unconditional companions
landed in session 440 are: `grand_unified_proof_su5_unconditional`,
`grand_unified_proof_spin10_unconditional`,
`mass_gap_universality_unconditional`, and
`grand_unified_bootstrap_unconditional`. The fifth is the algebraic
`anomaly_cancels_su5` theorem (genuine, not a companion). Reporting 5
combines four `_unconditional` companions and the one fully-discharged
algebraic capstone, paralleling YM's "report 9 conservatively" framing.

**6 subsections, ~900–1200 words each, ~5500–7000 words total — paths
to be HEAD-verified in pre-drafting audit 02:**

| # | Capstone | Lean module |
|---|---|---|
| §6.1 | Anomaly cancellation (`anomaly_cancels_su5`) | `PhysProof/Physics/GUT/AnomalyCancellation.lean` |
| §6.2 | `suEquiv` bridge (PhysProof ↔ Mathlib SU(n)) | `PhysProof/Targets/GrandUnification.lean` |
| §6.3 | SU(5) Georgi-Glashow capstone (`grand_unified_proof_su5_unconditional`) | `PhysProof/Targets/GrandUnification.lean` |
| §6.4 | Spin(10) Baez-Huerta capstone (`grand_unified_proof_spin10_unconditional`) | `PhysProof/Targets/GrandUnification.lean` |
| §6.5 | Mass-gap universality (`mass_gap_universality_unconditional`) | `PhysProof/Targets/GrandUnification.lean` |
| §6.6 | Grand unified bootstrap (`grand_unified_bootstrap_unconditional`) | `PhysProof/Targets/GrandUnification.lean` |

**Per subsection:**
- Lean theorem statement (formal)
- Prose statement (informal)
- Mathematical content (what it says about grand unification)
- Proof sketch (key moves — for the four `_unconditional` companions,
  the move is "discharge mass-gap conjunct via
  `yang_mills_existence_and_mass_gap_unconditional` at the matching
  gauge group")
- In-house construction dependencies (the `suEquiv` bridge as the
  representative non-trivial in-house construction)
- Verification (`lake build <module>`, `assert_no_sorry` guard listed
  at `Targets/GrandUnification.lean:743–748`)

`[INSIGHT: §6_upstream_ym]` — **Honest naming of YM upstream
dependency.** Each `_unconditional` companion in GUP discharges its
mass-gap conjunct via the YM unconditional axiom. §6 names this chain
explicitly in every relevant subsection — *not* as a hidden detail but
as the load-bearing closure mechanism. Reader exits §6 understanding
that "GUP sorry-free unconditional" is *contingent on* "YM unconditional
sorry-free via constructive_yang_mills_existence_axiom."

### §7 Open work: 10 axioms + 3 infrastructure blockers (v1)

`[INSIGHT: §7_structure]` — **Two-part: axiom catalog + blocker
retirement plans.** Unlike YM §7 (50 axioms, top-10 spotlight + table
for remaining 40), GUP §7 has only 10 axioms and 3 named infrastructure
blockers. Both fit comfortably in full treatment.

**Scope methodology paragraph** (~150 words, first sub-part). The 10 here
counts axioms *declared in files under* `gup.scope_paths` per
`docs/pillar-criteria.json` (`PhysProof/Physics/GUT/` and
`PhysProof/Targets/GrandUnification.lean`). Per
`.axiom-stratification.json`, the GUP-scope distribution is **6 L3 +
4 L4 = 10 axioms**. (HEAD-verification in pre-drafting audit 03.)

**Part A — 10 GUP-scope axioms** (~2000 words):

| Axiom | Level | File | Named referent |
|---|---|---|---|
| `Spin10` | L3 | `Physics/GUT/Spin10Model.lean:123` | Killing-Cartan classification of simple Lie groups |
| `Spin10.instGroup` | L3 | `Physics/GUT/Spin10Model.lean:125` | Killing-Cartan classification |
| `Spin10.instTopologicalSpace` | L3 | `Physics/GUT/Spin10Model.lean:126` | Killing-Cartan classification |
| `Spin10.instCompactSimpleLieGroup` | L3 | `Physics/GUT/Spin10Model.lean:131` | Killing-Cartan classification |
| `inclSU5_Spin10` | L3 | `Physics/GUT/Spin10Model.lean:201` | Baez-Huerta 2010, standard representation theory |
| `inclPS_Spin10` | L3 | `Physics/GUT/Spin10Model.lean:213` | Baez-Huerta 2010, standard representation theory |
| `PatiSalamSpinIsomorphismHolds.placeholder` | L4 | `Physics/GUT/PatiSalam.lean:620` | Pati-Salam 1974 + Baez-Huerta 2010 |
| `ElitzurTheoremHolds.placeholder` | L4 | `Physics/GUT/SymmetryBreaking.lean:656` | Elitzur 1975 (gauge symmetry cannot break spontaneously on lattice) |
| `FmsMechanismHolds.placeholder` | L4 | `Physics/GUT/SymmetryBreaking.lean:681` | Fröhlich-Morchio-Strocchi 1981 |
| `BekensteinVerificationBoundHolds.placeholder` | L4 | `Targets/GrandUnification.lean:506` | Bekenstein 1981 (verification-side bound) |

Each entry (~150 words): axiom statement, file:line, layer position
(where applicable in the 15-layer charter stack), named bibliographic
referent, retirement plan.

**Part B — 3 named-open infrastructure blockers** (~1500 words):

Per `docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 2:

| # | Blocker | Target file | Estimated sessions |
|---|---------|-------------|-------------------|
| 1 | Higgs mechanism (symmetry breaking, orbit analysis of adjoint action) | `PhysProof/Physics/GUT/SymmetryBreaking.lean` | 8 |
| 2 | β-functions / coupling unification | `PhysProof/Physics/GUT/CouplingUnification.lean` | 8 |
| 3 | `noSmallSubgroups` / Gleason-Yamabe | `PhysProof/Algebra/LieGroup/CompactSimple.lean` (already partial) or upstream Mathlib | 5 |

Each entry (~500 words): what the blocker says mathematically, what the
retirement plan looks like (specific lemmas to prove, named referents),
which downstream capstones strengthen on closure.

`[INSIGHT: §7_charter_alignment]` — **GUP's 3 blockers are in-house
build-queue items per the s397 charter.** Per
`docs/YANG-MILLS-CONSTRUCTION.md`, the GUP infrastructure blockers are
not "Mathlib-blocked" — they are PhysProof build-queue items with
named target files and rough LOC. The Gleason-Yamabe fragment is the
one possible exception (upstream Mathlib *or* in-house), retained as
optionally-upstream per `pillar-criteria.json`.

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

### §10 Reproducibility (v1)

`[INSIGHT: §10_command]` — **Single command lead.** `python3
scripts/release-audit.py --pillar gup` reproduces every audit-line
verdict the paper makes — sub-50 ms, stdlib-only Python, no Lean build
required.

**5 sub-parts, ~800–1000 words:**

1. **The one command.** Sub-50 ms invocation. What it outputs (verdict +
   per-criterion diff + exit code).
2. **Clone path.** Same as YM §10. Python 3.10+, no PyPI dependencies.
   No `lake build` required to reproduce the audit verdicts.
3. **Vocabulary glossary.** SHAPED / BLOCKED from `release-audit.py` ↔
   green / yellow / orange / red / open in Figure 1 and the paper text.
   Note: GUP currently reports BLOCKED (not SHAPED) due to the three
   named infrastructure blockers — this is the *correct* verdict and
   the paper is honest about it.
4. **Data file inventory.** Same four JSON files as YM §10
   (`.sorry-db`, `.axiom-stratification.json`,
   `.proof-kind-summary.json`, `.mathlib-contributions.json`); all
   tracked in HEAD.
5. **Dashboard live URL.** `physproof.thisness.us` for interactive
   inspection. Cross-reference to YM §10 for full machinery.

### §11 Limitations + Discussion (v1)

`[INSIGHT: §11_witness_depth]` — **Explicit witness-depth discussion**
for the 5 capstones (declared vs intended).

`[INSIGHT: §11_external_audit_note]` — **No PhysProof-comparable
external GUP audit at HEAD.** YM has Eriksson 2026 (with caveats); GUP
has no equivalent peer-or-viXra-published audit framework at this
resolution. §11 names this as a limitation: future work would benefit
from an external GUT-audit framework comparable to Eriksson's YM
master map.

**Sub-parts, ~2000–2500 words:**

1. **Grand unification is not proved.** Restate the negative claim
   from §1 with §8's specificity. The empirical conjecture is plural;
   the named open blockers are three.
2. **The three named blockers have plans, not proofs.** Each retirement
   plan is credible (named target file + LOC + bibliographic referent),
   but credibility ≠ proof.
3. **The L4 placeholder axioms are weakest.** Four GUP-scope axioms
   sit at level L4 (Elitzur, FMS, Pati-Salam spin isomorphism,
   Bekenstein verification). These are placeholders for theorems that
   exist in the physics literature but are not yet formalized in
   PhysProof or Mathlib. Each needs a retirement plan.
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
7. **No external GUP-audit framework at HEAD.** Future work
   would benefit from a Master-Map-style external audit (the YM
   equivalent being Eriksson 2026, viXra). The closest GUP
   external surveys are textbook treatments (Mohapatra, Ross,
   Langacker) which do not enumerate testable structural claims at
   the resolution Eriksson does for YM.
8. **No permanent-by-design admissions in the GUP pillar.** Those
   live in the AWARENESS / In-Verse Elephant papers; the conceptual
   pattern is named here for completeness.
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
   the three named infrastructure blockers), critique (file an issue
   against a node verdict), fork (clone and walk the graph yourself).
5. Acknowledgments: ARS attribution, Mathlib upstream, Lean community,
   Mischa as project author, the GUT model-building community
   (Georgi-Glashow lineage, Pati-Salam lineage, Baez-Huerta) for the
   substrate this paper sits on.

---

## INSIGHT collection (v1)

```
[INSIGHT: thesis_statement]          Thesis G (graph as object; grand unification not proved; plural open structure)
[INSIGHT: gup_vs_ym_framing]         Pillar 2 is partially blocked, not shaped — named-open 3-blocker structure
[INSIGHT: no_single_clay_axiom]      No single axiom analogous to YM's Clay axiom; structurally plural
[INSIGHT: target_length_smaller]     24-32k word target, ~5k below YM
[INSIGHT: structure_count_match]     7 parts / 13 sections to mirror YM (§10.5 folded into §11)
[INSIGHT: §1_lead_visual]            γ — Figure 1 (graph with upstream YM node) opens the paper
[INSIGHT: §1_emotional_arc]          E3 — auditability invitation with partial-blocker tilt
[INSIGHT: §2_order]                  P — object-first (C1 → C2 → C3 → C4 → ...)
[INSIGHT: §2_classifier_treatment]   (ii) — thin cross-reference to YM §4 in §2 C5 row
[INSIGHT: §3_capstone_decomposition] Four-capstone fan + universality + bootstrap, not 10-step DAG
[INSIGHT: §3_split]                  μ+ν — balanced physics/structure annotation
[INSIGHT: §4_cross_reference]        Thin restatement; full classifier in YM §4
[INSIGHT: §5_cross_reference]        Cross-reference YM §5 for graph machinery
[INSIGHT: §6_order]                  capstone-out matching §3
[INSIGHT: §6_count_is_5]             5 unconditional companions reported (4 _unconditional + 1 algebraic)
[INSIGHT: §6_upstream_ym]            YM Clay-axiom inheritance named in every §6 subsection
[INSIGHT: §7_structure]              Two-part: 10 axioms + 3 infrastructure blockers, no spotlight cut needed
[INSIGHT: §7_charter_alignment]      GUP blockers as in-house build-queue items per s397 charter
[INSIGHT: §8_plural_open_structure]  GUP has no Clay-axiom analogue; structurally plural is the correct shape
[INSIGHT: §9_framing]                empirical anchoring as constraint, not proof
[INSIGHT: §9_gup_anchors]            Three named anchors: proton lifetime, weak mixing, asymptotic freedom
[INSIGHT: §10_command]               release-audit.py --pillar gup; expects BLOCKED verdict at HEAD
[INSIGHT: §11_witness_depth]         explicit declared-vs-intended discussion per capstone (Spin(10) is thin)
[INSIGHT: §11_external_audit_note]   No PhysProof-comparable external GUP audit at HEAD; future-work item
[INSIGHT: §12_acknowledgments]       ARS attribution per CC-BY-NC
```

---

## Pre-drafting dependencies — not yet run (v1)

Five HEAD-verification audits to run before promoting v1 to v2. Mirror
YM's pre-drafting cycle. Each writes a report to
`Papers/gup/predrafting/0N-*.md`; the consolidated delta log will live
at `predrafting/SUMMARY.md`.

| # | Audit | Status | Expected output |
|---|---|---|---|
| 1 | Clean-room reproducibility test | ⏳ TODO | Verify `release-audit.py --pillar gup` returns expected BLOCKED verdict on clean clone; sub-50 ms target |
| 2 | §6 module-path verification | ⏳ TODO | Confirm all 6 capstone Lean module paths at HEAD; spot-check `assert_no_sorry` guards |
| 3 | §7 axiom enumeration audit | ⏳ TODO | Confirm 10-axiom count (6 L3 + 4 L4) at HEAD against `.axiom-stratification.json` |
| 4 | Figure 1 prototype | ⏳ TODO | Render GUP-pillar subgraph as clustered module decomposition with upstream YM node surfaced |
| 5 | External-audit literature scan | ⏳ TODO | Confirm no PhysProof-comparable external GUP audit framework exists at HEAD (or surface one if found) |

`[INSIGHT: predrafting_audit_5_swap]` — **Audit 5 replaces YM's
Eriksson cross-walk.** YM's audit 5 was "verify the Eriksson reference
and reconstruct the 39-test cross-walk." GUP's audit 5 is a *negative*
audit: confirm that no peer-or-viXra-published external GUT audit
framework exists at PhysProof-comparable resolution. The expected
finding is null; if any reviewer surfaces an analogue during drafting,
§11's external-audit-note paragraph upgrades to a §10.5-style
cross-walk.

---

## Next stage

This Chapter Plan v1 (not yet HEAD-verified) completes initial plan
mode for the Grand Unified Proof pillar paper. Next stage options:

1. **Run pre-drafting audits** — execute the five audits above in
   parallel (paralleling YM's session-447 dispatch). Produces v2 plan
   with HEAD-verified facts and any material corrections.
2. **`/ars-full`** — run the 10-stage academic-paper drafting pipeline
   *now*, accepting that v1 facts may need v2 correction during
   drafting. Higher risk of mid-draft fact churn.
3. **Manual chapter-by-chapter drafting** — Mischa + Claude draft each
   section directly, using this plan as spec. Lower cost, tighter
   control, but same v1-fact-correction risk.
4. **Iterate on this plan** — revisit individual `[INSIGHT:]`
   decisions before any drafting. Recommended if the §3 four-capstone
   fan vs YM 10-step DAG shape divergence warrants more upfront
   discussion.

**The pre-drafting dependencies are NOT complete.** Per YM's experience
(v1 had 12 % vacuous/false-statement rate corrected by v2 audits),
running the five audits before drafting is the safer path. Recommended
sequence: option 1 → option 3.
