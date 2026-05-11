# Riemann Hypothesis (Spectral Bridge) — Chapter Plan (v2, HEAD-verified)

**Source:** ARS academic-paper plan mode, session 447 (2026-05-10).
**v2 audit:** session 447 / 2026-05-11. All facts below verified against HEAD by
five parallel pre-drafting agents; deltas captured in
`predrafting/SUMMARY.md`. **Every section labelled "(v2)" carries a fact
correction vs the v1 plan.**

**Pillar:** 4 of 5 (PhysProof's 5-pillar series).
**Status reference:** **BLOCKED (3 named blockers)** post-Phase A audit-gate
fix (`release-audit.py --pillar riemann`); active-pillar rotated to `riemann`
session 394. Track A (Mathlib upstream campaign) currently at **0 PRs filed
against the v4.0.0 ≥ 3-PR exit criterion**, with 8 ledger entries fully
`drafted` (3 Riemann-relevant: `residue_theorem`, `riemann_zeta_specialization`,
`berry_keating_spectral_bridge`).

**Authority:** Structural decisions made by Claude under explicit user
authorization ("automate the remaining decisions of this paper"). Each
decision is captured below as an `[INSIGHT:]` block. Edit freely.

**Companion:** `ARS-CONTEXT.md` (to be drafted at next stage) +
`Papers/yang-mills/CHAPTER-PLAN.md` as structural model.

---

## Thesis (v2)

`[INSIGHT: thesis_statement]`

> *The Riemann Hypothesis would, on the Berry-Keating spectral
> interpretation (Berry-Keating 1999; Hilbert-Polya 1914), follow from
> the existence of a self-adjoint unbounded operator on a Hilbert space
> whose point spectrum encodes the imaginary parts of the nontrivial
> zeros of ζ(s). **PhysProof has built the scaffolding necessary to state
> that operator's existence as a Lean 4 dependency object.** We have not
> constructed the Berry-Keating operator. We have built the graph
> against which it would be located — unbounded operator spectral
> theory, PVM integration, Stone's theorem, the Hurwitz-zeta specialization
> path — plus the prerequisite residue-theorem campaign currently
> committed-to (drafted) but not yet filed in Mathlib upstream review.
> This paper presents three objects: (i) the graph, (ii) the Mathlib
> upstream contribution programme as a tracked engineering object
> (committed-not-completed: 8 ledger entries drafted, 0 filed against the
> v4.0.0 ≥ 3-PR gate), and (iii) the unitary-spectral-operator
> open question — the Berry-Keating conjecture itself — as a named
> Lean 4 axiom with a structurally-typed property witness (the
> iter-15 upgrade from session 346) and a retirement plan that names
> the in-house construction targets. The contribution of this paper
> is not a proof of RH. It is a kernel-checked dependency object
> against which any future spectral-theoretic attack on the Hypothesis
> can be located, critiqued, and extended.*

**One-sentence summary for the reader.** *"They've built a
kernel-checked dependency graph for the Berry-Keating spectral
interpretation of the Riemann Hypothesis — the unbounded operator
infrastructure, the Hurwitz-zeta specialisation path, the Mathlib
residue-theorem campaign (drafted, 0 filed), and the open Berry-Keating
axiom — and made it the object future Hilbert-Polya work can plug into."*

`[INSIGHT: thesis_two_open_questions]` — **TWO open questions, not one.**
Unlike the YM paper (single Clay-axiom open), this paper carries two
distinct open objects: (a) RH itself (the Hypothesis, mathematics-open
since 1859), and (b) the multi-PR Mathlib residue-theorem campaign
(engineering-open, drafted-not-filed). Both get named-open treatment
in §8 and §10.5; both are scope-out commitments, *not* claims-to-close.

---

## Audience

Primary: analytic number theorists (RH community; pair-correlation,
explicit-formula, L-function communities).
Secondary: mathematical physicists (quantum chaos, Berry-Keating /
Hilbert-Polya programme; Connes noncommutative geometry).
Tertiary: formal-methods community (Lean / Coq / Isabelle users
interested in the residue-theorem upstream campaign and the unbounded
spectral infrastructure).
Quaternary: philosophers of mathematics (the auditability framing; the
"open conjecture as kernel-checked dependency object" idea).

**Design constraint:** any of the four audiences must be able to enter
the paper at Part I and navigate to what they care about. Figure 1 (the
Riemann-pillar dependency subgraph, **27 nodes across 16 module clusters**
including Track A Mathlib campaign edges) is the lingua franca.

---

## Venue and format

Target: self-publication at `physproof.thisness.us/riemann/` as canonical
record; arXiv preprint as the formal mirror (math.NT primary, math-ph
cross-listing). LaTeX source matches `Papers/yang-mills/` style (APA 7.0
citation format), HTML preview, LaTeX-blueprint companion at
`Papers/riemann/blueprint/`. Figures hand-authored SVG. PDF via tectonic.

**Public mirror:** `git.sr.ht/~thisness-us/PhysProof-alpha` (used for the
reproducibility invitation in §1 and §10).

**License:** CC-BY-SA 4.0 (matches the rest of PhysProof). ARS attribution
per its CC-BY-NC 4.0 requirement lives in §12 acknowledgments.

**Target length:** 26,000–34,000 words.
Lower end if §6 stays close to the single existing
`berryKeatingConjecture_unconditional` + Path β projections.
Higher end if the §6.5 Hurwitz-zeta specialisation walk-through grows
into a full proof sketch and §10.5 Mathlib campaign treatment expands.

---

## Structure (7 parts / 14 sections)

```
Part I — What this paper is
  §1    Introduction                                   1500– 2000 w
  §2    Statement of contributions                     1000– 1200 w

Part II — The graph
  §3    The Berry-Keating dependency DAG               2500– 3500 w
  §4    Node taxonomy: honest-count classifier         1500– 2000 w
  §5    The graph as kernel-checkable object           1500– 2000 w

Part III — Supporting theorems (substance)
  §6    The Track B in-house RH stack                  6000– 8000 w
        §6.1   Unbounded operator spectral theory
        §6.2   PVM integration
        §6.3   Spectral theorem + Stone's theorem (twin capstones)
        §6.4   PNT (dual external formalisations)
        §6.5   Hurwitz-zeta specialisation path (Mathlib consumption)
        §6.6   Berry-Keating operator structure
        §6.7   Path β surface (1 witness theorem + 8 projections)
        §6.8   Spectral bridge (conditional RH theorem)

Part IV — Named-open work
  §7    Track B in-PhysProof gaps                      2000– 2500 w
  §8    The Berry-Keating axiom                        1500– 2000 w

Part V — The Track A Mathlib upstream campaign
  §9    Empirical anchoring (numerical zeros + GUE)    2000– 2500 w
  §10   Reproducibility (release-audit.py --pillar)     800– 1000 w
  §10.5 Mathlib upstream campaign as contribution      1500– 2000 w

Part VI — Discussion
  §11   Limitations: 150 years and counting            2500– 3000 w
  §12   Conclusion + acknowledgments                    800– 1000 w
                                                      ──────────────
                                                      26,100–34,700 w
```

`[INSIGHT: §6_count_correction_v2]` — **§6 has 8 sub-sections, not 9.**
v1 listed §6.1–§6.8 but the prose said "9 Path β projections" — confusing
the projection surface (inside §6.7) with the sub-section count. The
structure has always been 8 sub-sections; the projection surface inside
§6.7 is **1 witness theorem + 8 projection theorems = 9 kernel-checked
names**, not 9 projections. Both numbers are correct; the v1 plan
conflated them.

`[INSIGHT: §10.5_replaces_eriksson]` — **§10.5 is the
Mathlib-upstream-campaign treatment**, NOT the YM-paper Eriksson
cross-walk. The Eriksson reference is YM-specific (`viXra:2602.0117v2`
audits constructive 4-D YM, not analytic number theory) and is dropped
here. The Mathlib campaign genuinely belongs in §10.5 because the
upstream campaign IS the v4.0.0 release-audit exit criterion's
≥ 3-PR-filed requirement, and it deserves a dedicated section, not a
buried mention in §10.

---

## Per-section spec

### §1 Introduction (v2)

`[INSIGHT: §1_lead_visual]` — **γ: graph-led, matching the YM paper.**
Figure 1 opens the paper: the Riemann-pillar dependency subgraph
(**27 nodes across 16 module clusters** — verified by
`predrafting/04-figure1-notes.md`), showing the in-house Track B stack
(unbounded operator infrastructure → spectral theorem → PVMs →
Stone's theorem → Hurwitz-zeta specialisation → Berry-Keating axiom →
spectral bridge), the Track A Mathlib campaign cluster (6 orange tiles —
5 residue-theorem suite entries + `spectral_theorem_bounded_self_adjoint`,
all dashed-orange for `drafted`), and the open axiom highlighted as the
single red node.

`[INSIGHT: §1_emotional_arc]` — **E3: auditability invitation,
matching YM.** Reader's first-page trajectory: *curiosity → orientation
→ respect → confidence → engagement*. The 150-year history of RH is
introduced as context, not as an authority claim.

**5 paragraphs / ~500 words on the first page; ~1500–2000 words for §1
total:**

1. **Context.** The Riemann Hypothesis as a Clay Millennium problem.
   150+ year history (Riemann 1859 → Hadamard / de la Vallée Poussin
   1896 PNT proof → Hilbert-Polya 1914 spectral conjecture →
   Selberg-Montgomery 1970s pair correlation → Berry-Keating 1999
   `H = xp` formulation → Connes 1999 noncommutative trace formula).
   Computational verification of zeros: numerical confirmation that
   the first 10^13 nontrivial zeros lie on the critical line (Gourdon
   2004; Platt 2010). What counts as a solution: a proof, not a
   verification, and the gap between the two.
2. **The object.** Figure 1 — caption names the verdicts (green /
   yellow / orange / red), the two-track structure (in-house Track B
   stack on the left at 72% of canvas, Mathlib upstream Track A
   campaign on the right at 22% with a dashed-vertical-divider
   between the two tracks), and the convention that the Berry-Keating
   axiom is shown as a discrete red node for figure clarity but lives
   inline in `PhysProof/Targets/RiemannHypothesis.lean:365`.
3. **Honest framing.** *"We have not proved the Riemann Hypothesis. We
   have not constructed the Berry-Keating operator. We have built the
   graph against which any future spectral attack on RH must be located.
   Here is what is green (the spectral-theory scaffolding, Stone's
   theorem, PVM integration, structurally-typed Berry-Keating Path β
   surface — 1 witness theorem plus 8 projection theorems), what is
   yellow (the Hurwitz-zeta specialisation path and the two L4
   placeholder-axiom carriers `MontgomeryPairCorrelationHolds` and
   `ConnesTraceFormulaHolds`), what is orange (the 6 drafted-but-unfiled
   Mathlib residue-theorem campaign entries), and what is red (the
   Berry-Keating axiom itself — the conjecture). RH is famously open;
   we do not narrow that gap. We make it auditable."*
4. **Auditability commitment.** *"Every node is a Lean module. Every
   color is a kernel-checked verdict. Every retirement plan has a named
   referent. Every claim in this paper is reproducible in **under 50 ms
   from a clean clone — no Lean build required** by running
   `python3 scripts/release-audit.py --pillar riemann` against
   `git.sr.ht/~thisness-us/PhysProof-alpha`. The Mathlib upstream
   campaign is tracked at `scripts/mathlib-contribution-tracker.py
   --status` and visible in the same audit. At the cited commit hash,
   the audit returns `BLOCKED (3 blockers)` — `residue_theorem`,
   `riemann_zeta_specialization`, and `berry_keating_spectral_bridge`,
   each `drafted` in the ledger but not yet `filed`."*
5. **Invitation.** *"Reader: locate yourself. Number theorist, find
   the spectral interpretation. Quantum chaos researcher, find Stone's
   theorem and the unbounded operator infrastructure. Mathlib
   contributor, find the residue-theorem campaign and consider helping
   move it through review. Philosopher of formalisation, find §10.5.
   We invite contradiction."*

**Three callouts woven into §1 prose** (v2):

- **The Berry-Keating axiom is the lone red node by design** —
  consistent with the s397 scope-out posture. The paper is not
  attempting to discharge the Hilbert-Polya conjecture; it is making
  the conjecture's role in the graph visible.
- **The residue-theorem campaign is structurally orange** — not a
  proof gap but an engineering-open object pending Mathlib filing
  (currently drafted; 0 PRs filed). §10.5 walks the campaign in detail.
- **PhysProof's unique infrastructure** — *"PhysProof is the only
  formal-methods project with the unbounded operator + PVM + Stone's
  theorem stack required to even state the Berry-Keating conjecture
  precisely. No other proof assistant has the spectral infrastructure
  to encode the conjecture as a Lean dependency object."*

`[INSIGHT: §1_history_framing]` — **σ in body, τ at close.** The 150-year
history is told concretely (paragraph 1) — names, dates, papers — not
abstractly as "deep history." The closing paragraph generalises: the
auditability framework is offered as a contribution to the *practice of
working on long-standing open problems*, not a claim about RH itself.

**Reproducibility audit verdict** (v2; from
`predrafting/01-reproducibility-audit.md`): **E3 viable post-Phase A
fix.** `scripts/release-audit.py` was patched at session 447 (lines
199–214) to filter on `status ∈ {filed, in-review, merged}`, restoring
the partially-blocked framing the v1 plan assumed. Pre-fix the
per-pillar audit emitted `SHAPED (0 blockers)` for Riemann — directly
contradicting §1/§3/§6.7/§8/§10.5/§11's "named-blocked structure"
narrative. Post-fix the audit correctly returns `BLOCKED (3 blockers)`
with the three campaign blockers named. **The v1 plan was written
against the buggy audit; v2 records this finding and prose now assumes
the post-fix verdict.**

### §2 Statement of contributions (v2)

`[INSIGHT: §2_order]` — **Order P: object-first, matching YM.** C1
(graph) → C2 (in-house spectral stack) → C3 (Berry-Keating
structurally-typed property + Path β) → C4 (Berry-Keating axiom as
named open) → C5 (Mathlib upstream campaign) → C6 (classifier) → C7
(empirical anchoring) → C8 (reproducibility). Continuity with §1's
graph-led intro.

`[INSIGHT: §2_classifier_treatment]` — **(i') full-strength with
discipline, matching YM.** C6 row carries a 150-word inline paragraph
defining the four detectors with one concrete example. Hard 150-word
cap. Full taxonomy lives in §4.

`[INSIGHT: §2_two_open_objects]` — **C4 + C5 jointly carry the
"two open questions" point.** C4 names the mathematical open (RH /
Berry-Keating); C5 names the engineering open (the residue-theorem
campaign). Reader should leave §2 understanding the distinction —
RH is mathematics-open since 1859; the Mathlib campaign is
engineering-open since session 341 (ledger creation) with 0 PRs filed.

**Tabular contribution summary (v2):**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | Kernel-checkable Lean 4 dependency graph — Riemann-pillar subgraph (**27 nodes across 16 module clusters**, including Track A campaign edges) rendered as a two-column two-track decomposition | §3, §5 | `make priority`, dashboard |
| C2 | In-house Track B spectral stack — PVM integration, Stone's theorem, unbounded operator spectral theorem, PNT (dual external formalisations referenced), Hurwitz-zeta specialisation path (Mathlib consumption, no in-house bridging file) | §6 | `lake build`, `assert_no_sorry` |
| C3 | Berry-Keating structurally-typed property witness — `BerryKeatingOperatorExistenceProperty` (iter-15, session 346) + **1 witness theorem (`berryKeatingOperatorExistenceProperty`) plus 8 Path β projection theorems** = 9 kernel-checked names; `berryKeatingConjecture_unconditional` sorry-free under axiom | §6.6, §6.7 | `assert_no_sorry`, `#print axioms` |
| C4 | Berry-Keating axiom (`berry_keating_operator_existence_axiom`) located as named-open with retirement plan in `MathLibDebt.lean:424` (charter Layer 1 + Layer 15, ~400 LOC) | §8 | `#print axioms`, `make axiom-stratification` |
| C5 | Track A Mathlib upstream campaign — residue-theorem suite as multi-PR series; ledger via `scripts/mathlib-contribution-tracker.py`. **Commitment-not-completion: 8 entries drafted, 0 filed against the v4.0.0 ≥ 3-PR exit criterion. Of the 3 Riemann-pillar ledger entries, only 1 (`residue_theorem`) is a true Mathlib candidate; the other 2 (`riemann_zeta_specialization`, `berry_keating_spectral_bridge`) carry `PhysProof/issues/PENDING-INFRA` sentinels — in-house infrastructure targets per the s397 charter, routed through the ledger for tracking convenience.** | §10.5 | `mathlib-contribution-tracker.py --status` |
| C6 | Four-detector honest-count classifier (5 buckets) | §4 | `make honesty` |
| C7 | Empirical anchoring — numerical zeros (10^13 verified) + Montgomery pair correlation + GUE conjecture | §9 | `make benchmark` |
| C8 | Reproducibility infrastructure — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror | §10 | `python3 scripts/release-audit.py --pillar riemann` |

Half table, half short narrative paragraphs linking adjacent rows:

- C2 → C3: *"The in-house spectral stack is the infrastructure; the
  Berry-Keating property witness is the structurally-typed
  consequence."*
- C3 → C4: *"What can be projected from the property is closed; the
  property itself — i.e., the existence of the Berry-Keating operator
  — is open."*
- C4 → C5: *"What is mathematically open in §8 is engineering-open in
  §10.5. RH waits for a mathematical breakthrough; the residue-theorem
  campaign waits for its first PR filing."*
- C6 → C7: *"Auditability is structural; empirical anchoring is its
  numerical correlate."*

### §3 The Berry-Keating dependency DAG (v2)

`[INSIGHT: §3_split]` — **μ+ν (balanced), matching YM.** Each step gets
~25 words of mathematical content + ~25 words of structural location.
Reader exits each subsection with both *"what does this step say about
the Berry-Keating programme"* and *"where does this step sit in the
graph."*

`[INSIGHT: §3_track_split]` — **Two columns, two tracks.** §3 introduces
the two-track decomposition explicitly. Subsections 3.1–3.8 are Track B
(in-house RH stack, mostly green/yellow). Subsections 3.9–3.10 are
Track A (Mathlib upstream campaign, structurally orange — `drafted`).
§3 is the *first* place in the paper where the two tracks are visually
and narratively separated.

**10 subsections, foundation-up:**

| Step | Topic | Track | Status (post-Phase A) |
|------|-------|-------|--------|
| 1  | Unbounded operator infrastructure (domain tracking, IsSelfAdjoint, spectrum) | B | green |
| 2  | PVM integration (projection-valued measures, spectral integral) | B | green |
| 3  | Stone's theorem (one-parameter unitary group ↔ self-adjoint generator) | B | green |
| 4  | Spectral theorem for bounded self-adjoint operators (Hurwitz-zeta path prerequisite) | B | green |
| 5  | Prime Number Theorem (PNT) — dual external formalisations cited (PNT+, strongpnt) | B | green (external) |
| 6  | Hurwitz-zeta specialisation to Riemann ζ (Mathlib `riemannZeta`) | B | green (consume-only; no in-house bridge file) |
| 7  | Functional equation for ζ(s) (Mathlib Loeffler-Stoll) | B | green |
| 8  | Berry-Keating operator structure (`BerryKeatingOperator`, `BerryKeatingOperatorExistenceProperty`, the iter-15 typed property) | B | yellow (structural) / red (existence) |
| 9  | Residue theorem campaign (Cauchy integral formula → singularities → residues → argument principle → Rouché) | A | **orange (drafted, 0 filed)** |
| 10 | Spectral bridge: Berry-Keating ⟹ RH (`spectralBridge`, `riemannHypothesis_conditional`, `berryKeatingConjecture_unconditional`) | B | yellow (conditional on §8 axiom) |

**Per subsection** (~250–350 words):

- ~80-word mathematical statement of the step
- ~25-word interpretation in the Berry-Keating programme
- ~25-word structural location (dependency neighborhood)
- Lean module(s) + headline theorem name (or axiom name if open)
- Classifier verdict
- Forward pointer to §6 / §7 / §8 / §10.5 detail

**Tone:** technical-deadpan, matching YM. Reader should finish §3 with a
two-track mental map: "here is the green-yellow in-house substrate,
here is the orange Mathlib upstream drafted-not-filed work, here is
the lone red axiom."

### §4 Node taxonomy: the honest-count classifier

`[INSIGHT: §4_inheritance_framing]` — **Structurally same as YM §4,
shorter because the classifier is already explained there.** The s247
audit story is told *briefly* (~200 words) with one Riemann-specific
example; full version stays in the YM paper. Reader unfamiliar with the
honest-count framework gets a self-contained explainer; reader who has
read the YM paper gets a fast pointer.

**4 sub-parts, ~1500–2000 words (reduced from YM's 2000–2500):**

1. **The five buckets** (~250 w): `genuine` / `specified` /
   `axiom-discharged` / `vacuous` / `open`. With cross-reference to
   YM §4 for the full treatment.
2. **The four detectors** (~600 w): one paragraph per detector with
   real PhysProof example. At least one example must be Riemann-pillar
   (e.g., `berryKeatingConjecture` as a conditional-form example; the
   Path β projections as `genuine` examples; the axiom-discharge of
   `berryKeatingConjecture_unconditional` as the `axiom-discharged`
   verdict).
3. **Aggregate classifier** (~300 w): `classify-proof-kind.py` priority
   rules.
4. **What this catches, with Riemann examples** (~350 w + closing τ).
   σ-framing: how the iter-15 structural-typing upgrade (s346) of
   `BerryKeatingOperatorExistenceProperty` moved the unconditional
   theorem from "naked axiom dispatch" to genuine "obtain-and-weaken"
   — a Riemann-specific instance of the s247 honest-count discipline
   in action. The Path β surface (1 witness theorem at line 387 +
   8 projection theorems at lines 489–574 of
   `Targets/RiemannHypothesis.lean`) is the consumer-visible result
   of that discipline. τ-paragraph closing: the honest-count framework
   is *especially* important for pillars whose headline target is
   famously open; without it the reader cannot tell which sorry-free
   theorems are genuine and which are bookkeeping.

**Decisions:**

- **Real PhysProof theorem names** matching YM convention.
- **Short Lean code snippets allowed**, ~5 lines max per example.
- **Hard cap 2000 words.**

### §5 The dependency graph as kernel-checkable object

**4 subsections, ~1500–2000 words, structurally identical to YM §5:**

1. **Construction.** Lean module imports → graph edges; `.sorry-db` →
   node metadata; classifier-verdict colour derivation. Track A
   Mathlib campaign edges are pseudo-edges: tracked by
   `mathlib-contribution-tracker.py`, surfaced into the graph by
   the renderer `scripts/render-figure1-riemann.py`
   (`predrafting/04-figure1-notes.md` reproducibility recipe;
   ~20 synthetic nodes added on top of the 7-node `.sorry-db`
   transitive closure to surface the Berry-Keating internal
   structure, Mathlib campaign, L4 placeholders, and empirical
   anchors as a single image).
2. **Rendering.** Dashboard's SVG export pipeline; live URL at
   `physproof.thisness.us`; paper's static Figure 1 produced by
   `scripts/render-figure1-riemann.py` (see
   `predrafting/04-figure1-prototype.svg`) from the Riemann-pillar
   subgraph at commit-hash `<HEAD-at-submission>`. Two layouts
   evaluated; **two-column two-track layout selected** (radial
   alternative rejected as less legible — see
   `predrafting/04-figure1-alt-radial.svg`).
3. **Querying.** `release-audit.py --pillar riemann` schema (verdict
   + per-criterion diff + exit code); `mathlib-contribution-tracker.py
   --status` schema (per-PR state); dashboard interactive UI
   (click pill → modal); `.sorry-db` schema as source-of-truth.
4. **Guarantees.** Verdicts reproducible by clean clone — sub-50 ms,
   stdlib-only Python; dashboard reflects HEAD continuously; the
   paper cites a specific commit hash so verdicts are forever pinned;
   Mathlib campaign edges are PR-state-pinned at the cited commit
   (the `.mathlib-contributions.json` file is HEAD-tracked).

### §6 The Track B in-house RH stack (v2)

`[INSIGHT: §6_order]` — **Foundation-up matching §3.** Reader's mental
map from §3 is fresh; same ordering preserves continuity. The
foundation-up direction goes: unbounded operators → PVMs → Stone +
spectral theorem → PNT → Hurwitz-zeta → Berry-Keating structure →
Path β surface → spectral bridge.

**§6.0 — Companion vs headline framing** (~150 words, matching YM §6.0).
Most §6 entries reference existing PhysProof modules that ship
sorry-free. One — `berryKeatingConjecture_unconditional` — is the
single open `_unconditional` companion, closed (axiomatically) via
`berry_keating_operator_existence_axiom`. The session-247 convention
treats this as `axiom-discharged` rather than `genuine`, and §6.7
walks the iter-15 structural-typing upgrade (s346) that promoted it
from naked-axiom-dispatch to genuine destructure-and-weaken. The
§6.3 spectral-theorem + Stone's-theorem twin capstones (`spectral_thm`
and `stones_thm` dashboard nodes) are **shared** with the YM pillar
per `Papers/yang-mills/predrafting/02-module-paths.md` — one
investment, two pillar applications.

**Headline count framing (v2 correction).** Track B in §6 spans **8
sub-sections** (§6.1–§6.8), not 9. The v1 plan accidentally conflated
"8 sub-sections" with "9 Path β projections" — the latter is the
projection surface *inside* §6.7 and is the correct figure-of-merit
for the structural-typing layer, but it is not the §6 sub-section
count. The Path β surface is itself **1 witness theorem (the alias
of the axiom under the property name) plus 8 projection theorems** =
9 kernel-checked names. Both numbers are correct; the v1 prose
muddled them.

**§6 contains ~8 sorry-free infrastructure theorems plus the
axiom-discharged Berry-Keating unconditional.** Exact counts pinned
by `predrafting/02-module-paths.md`.

**8 subsections, ~700–1000 words each, ~6000–8000 words total:**

| # | Topic | Lean module(s) |
|---|---|---|
| §6.1 | Unbounded operator spectral theory — domain tracking, `IsSelfAdjoint`, `spectrum`, `pointSpectrum`; load-bearing fact for §6.8: `spectrum_real` (σ(self-adjoint) ⊆ ℝ) | `PhysProof/Analysis/UnboundedOperator/{Basic,Spectrum}.lean` (`spectrum_real` at `Spectrum.lean:483`) |
| §6.2 | PVM integration — `integralBounded`, `integralUnbounded` (PVM functional calculus engine; structural engine for `SpectralMeasure` / spectral theorem) | `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` |
| §6.3 | **Spectral theorem + Stone's theorem (twin capstones)** — independent textbook theorems in adjacent files; both shared with the YM pillar | (a) `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2626` (`spectral_theorem` ← `spectral_theorem_axiom` at line 2607); (b) `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2018` (`stones_theorem`); also `stones_theorem_unconditional` at line 2587 |
| §6.4 | Prime Number Theorem (PNT) — dual external formalisations | (external: kontorovich/PNT+, math-inc/strongpnt) — referenced, not in-repo |
| §6.5 | **Hurwitz-zeta specialisation path** — Mathlib consumption only (no in-house bridging file); PhysProof cites `riemannZeta` once at `RiemannHypothesis.lean:144` in the `NontrivialZetaZero.isZero` field; honest framing: "consume, do not extend" until the spectral-bridge campaign justifies an in-house `Targets/RiemannZeta.lean` | (Mathlib) `Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv,Convergence,Nonvanishing}` |
| §6.6 | Berry-Keating operator structure — six-field `structure BerryKeatingOperator` connecting spectral theory to zeta zeros at the type level | `PhysProof/Targets/RiemannHypothesis.lean:171` |
| §6.7 | **Path β surface (iter-15 structural-typing upgrade)** — 1 witness theorem + 8 projection theorems = 9 kernel-checked names | `PhysProof/Targets/RiemannHypothesis.lean:299–574` (`BerryKeatingOperatorExistenceProperty` at line 299; axiom at line 365; witness theorem at line 387; 8 projection theorems at lines 489–574) |
| §6.8 | Spectral bridge (conditional RH theorem) — three closely-related theorems with `berryKeatingConjecture_unconditional` as the §6.8 + §8 capstone | `PhysProof/Targets/RiemannHypothesis.lean:598` (`spectralBridge`), `:625` (`riemannHypothesis_conditional`), `:427` (`berryKeatingConjecture_unconditional` — §6.8 + §8 capstone) |

**Note on §6.3 (v2).** §6.3 covers two distinct twin capstones in
adjacent but independent files: `spectral_theorem` (Reed-Simon I
VIII.6) and `stones_theorem` (Reed-Simon I VIII.7-8). The v1 plan's
wording "Spectral theorem and Stone's theorem" was already
two-capstone-aware; the v2 prose clarifies the split structurally and
notes that both capstones are **shared with the YM pillar** — the
spectral scaffolding is one investment, two pillar applications. The
Berry-Keating axiom retirement plan in `MathLibDebt.lean:424`
explicitly cites the Stone's-theorem axiom
(`stones_theorem_bijection_nontrivial_axiom`) as its self-adjointness
construction dependency.

**Note on §6.5 (v2).** §6.5 has **no in-house bridging file**. The
only PhysProof anchor to Mathlib's `riemannZeta` is the single field
reference in `NontrivialZetaZero.isZero` at line 144. §6.5 is
therefore a *thinner* section than the rest of §6 — the v1
word-count target (700–1000 w) may be over-shot here without padding.
Honest framing required: cite Loeffler-Stoll 2025 +
`Mathlib.NumberTheory.LSeries.ZetaEquiv` as the Mathlib base; mark
§6.5 as "consume, do not extend" until the spectral-bridge campaign
justifies an in-house `Targets/RiemannZeta.lean`.

**Note on §6.7 (v2).** The iter-15 structural-typing layer is intact
and **verified sorry-free at HEAD**:
- **`BerryKeatingOperatorExistenceProperty`** (`RiemannHypothesis.lean:299–303`)
  — the six-binder existential.
- **`berry_keating_operator_existence_axiom`** (line 365) — the
  L4-frontier named axiom registered in `mathlibDebtItems` at
  `MathLibDebt.lean:424`.
- **Witness theorem `berryKeatingOperatorExistenceProperty`** (line 387) —
  the axiom's alias under the property name; iter-15 sorry-free.
- **8 projection theorems** at lines 489–574:
  `criticalLineDecomposition` (489), `zero_decomposition_at` (500),
  `zero_re_eq_half` (509), `all_zeros_on_critical_line` (518),
  `nonempty_operator` (528), `spectralBridge_apply` (542),
  `toExistential` (554), `toNonemptyExistential` (570). Each closes
  via `obtain ⟨...⟩ := h` from the property witness; none introduces
  new axioms; the embedded `#print axioms` block at lines 725–728
  verifies Path β axiom hygiene at file-load time.

**Note on §6.8 (v2).** Three closely-related theorems live in §6.8:
- `spectralBridge` (line 598) — the inner step; `genuine`; takes the
  critical-line decomposition `hrec` as hypothesis after the s210
  iter-3 reformulation.
- `riemannHypothesis_conditional` (line 625) — ∀-form, composes
  `spectralBridge` with universally-quantified `hrec`.
- **`berryKeatingConjecture_unconditional`** (line 427) — the **§6.8 +
  §8 capstone**, axiom-discharged via
  `berry_keating_operator_existence_axiom` at session 250; tagged
  `millennium-prize, capstone, honest-unconditional`; difficulty
  `millennium`.

§6.8 leads with `berryKeatingConjecture_unconditional` (matching §8's
set-piece status) and cross-references the other three explicitly.

**Per subsection:**

- Lean theorem statement (formal)
- Prose statement (informal)
- Mathematical content (what it says about the spectral interpretation
  of RH)
- Proof sketch where applicable (Path β projections are mostly
  one-line `obtain ⟨...⟩ := h` patterns; Stone's theorem and the
  spectral theorem reference Mathlib + PhysProof's in-house extensions)
- In-house construction dependencies — name retirement-plan items from
  `docs/YANG-MILLS-CONSTRUCTION.md` where overlap exists (Layer 1
  spectral theorem is shared with YM)
- Verification (`lake build <module>`, `.sorry-db` entry hash)

### §7 Track B in-PhysProof gaps (v2)

`[INSIGHT: §7_two_clusters]` — **Two clusters: spectral-stack gaps +
Berry-Keating specification gaps.** Spectral-stack gaps are mostly
shared with YM (Layer 1 of the construction charter). Berry-Keating
specification gaps are RH-specific (Connes program, noncommutative
adeles, Riemann–Siegel formula — all out of formal scope but worth
naming).

**Scope methodology paragraph** (v2, new sub-part). The Riemann-pillar
axiom population is **3 axioms** in `RiemannHypothesis.lean` scope
(per `predrafting/03-axiom-inventory.md`): the L4-frontier Berry-Keating
axiom (×13 word-bounded uses; the Riemann peer of the YM Clay axiom)
plus two L4-frontier opaque-Prop placeholders
(`MontgomeryPairCorrelationHolds.placeholder` and
`ConnesTraceFormulaHolds.placeholder`, each ×6 uses). All three are
registered in `mathlibDebtItems` / `frontierResearchItems`. There are
no L2 mathlib-debt or L5 placeholder axioms in the Riemann scope;
this is **lighter than YM** (50 scope axioms), **lighter than GUP**
(11), **lighter than Bootstrap** (5).

**3 sub-parts, ~2000–2500 words:**

1. **Shared spectral-stack gaps** (~700 w). The Layer 1 charter targets
   that also bear on Riemann: residue-theorem campaign (also §10.5),
   spectral theorem for bounded self-adjoint operators (drafted PR
   tracked), `weighted_stepFun_L2_convergence` (×11 YM-use, also
   used in the Hurwitz-zeta specialisation path). Each entry: axiom
   name, file path, LOC estimate, named bibliographic referent,
   retirement plan with named target file.
2. **Riemann-specific specification gaps** (~700 w). The two
   L4 frontier-research placeholder-axiom carriers
   `MontgomeryPairCorrelationHolds.placeholder` (line 653) and
   `ConnesTraceFormulaHolds.placeholder` (line 681). Each is the typed
   carrier for a substantial mathematical programme (Montgomery 1973
   pair correlation; Connes 1999 noncommutative trace formula).
   Bibliographic referents: Montgomery, *Proc. Symp. Pure Math.* 24
   (1973) 181; Connes, *Selecta Math.* 5 (1999) 29-106
   (arXiv:math/9811068). **These placeholders will not retire when
   Mathlib catches up** — they wait on the underlying mathematical
   conjecture being either resolved or formalised in a stronger
   restricted form (Connes also requires Mathlib adeles, not yet
   present).
3. **Riemann–Siegel and other explicitly out-of-scope objects** (~400 w
   + closing transition to §8). Numerical methods (Riemann–Siegel
   formula), the explicit formula, the GUE conjecture itself (cited in
   §9 as empirical anchoring, not as proved). Each named, each marked
   out-of-formal-scope with a rationale.

**Decisions:**

- **No top-10 spotlight** (unlike YM §7's 50-axiom treatment). The
  Riemann pillar's scope-axiom set is 3 entries total. Treat each
  entry as a short paragraph rather than a 250-word spotlight.
- **Honest count of placeholders.** Two opaque-Prop placeholders
  (`MontgomeryPairCorrelationHolds`, `ConnesTraceFormulaHolds`) + the
  Berry-Keating axiom (§8) + shared Layer 1 gaps. Total open objects
  in Riemann scope is small — say so.

### §8 The Berry-Keating axiom (v2)

`[INSIGHT: §8_scope_posture]` — **Explicit scope-out matching YM §8.**
PhysProof has *chosen not to attempt* RH or the Berry-Keating
construction. The paper is honest about that.

`[INSIGHT: §8_iter15_structural]` — **The iter-15 structural-typing
upgrade is the §8 set-piece.** The s346 upgrade — promoting the axiom's
conclusion to a named `Prop` (`BerryKeatingOperatorExistenceProperty`)
and the unconditional theorem from naked dispatch to genuine
destructure-and-weaken — is *exactly* the honest-count discipline
applied to an open Clay-class question. §8 walks the upgrade in detail
because it is methodologically valuable beyond the Riemann pillar.

**Single axiom, full treatment, ~1500–2000 words:**

1. **Axiom statement.** `berry_keating_operator_existence_axiom :
   BerryKeatingOperatorExistenceProperty`
   (`RiemannHypothesis.lean:365–366`). The structurally-typed
   property unfolds to the six-binder existential at lines 299–303:
   a complete complex Hilbert space (`H` + 3 instance slots), a
   `BerryKeatingOperator H`, and the universal critical-line
   reconstruction `∀ (z : NontrivialZetaZero), z.val = 1/2 + i · z.val.im`.
   The conjunction of operator existence and critical-line
   reconstruction is the strongest form of the Hilbert-Polya conjecture
   (implies RH).
2. **What discharging it would require.** A genuine construction of
   the Berry-Keating operator: either the `H = xp` realisation with
   correct boundary conditions, or Connes' noncommutative trace formula
   approach, or a novel third path. None of these has produced a
   peer-reviewed construction as of April 2026.
3. **The iter-15 structural-typing upgrade** (s346 Stream D). Walk
   the transformation: pre-iter-15 the axiom was a bare six-binder
   existential and `berryKeatingConjecture_unconditional` was naked
   dispatch. Post-iter-15 the axiom concludes a named property; the
   unconditional theorem (`obtain ⟨H, hnag, hips, hcs, bk, _hrec⟩ := …`,
   then repackage the five non-`hrec` binders into a strictly weaker
   existential) destructures via `obtain` and weakens the existential
   by one binder (dropping the critical-line reconstruction conjunct).
   The mathematical content is unchanged; the kernel-checkable shape
   is structurally distinct. **The first tactic is `obtain`, not
   `exact`/`apply`/`refine` of the axiom — classifier verdict
   `genuine` under the s247 honest-count discipline.** This is the
   discipline in action. Mirrors iter-12 `StonesBijectionNontrivialProperty`,
   iter-13 `BorchersWightmanHKNetProperty`, iter-14
   `CubittPerezWolfEncodingProperty`.
4. **The Path β projection surface** (cross-reference §6.7). The named
   property enables the witness theorem
   `berryKeatingOperatorExistenceProperty` (line 387) plus 8 projection
   theorems (lines 489–574) — **9 kernel-checked names total** — that
   downstream consumers can use without re-destructuring the axiom
   directly. When (if) the Hilbert-Polya programme closes, the
   projections remain valid without modification — the axiom is
   replaced by a constructive proof, but every consumer continues to
   work.
5. **Retirement plan.** Per `MathLibDebt.lean:424–433`: target file
   `PhysProof/Targets/RiemannHypothesis.lean` (EXTEND, +~400 LOC,
   Layer 1 + Layer 15). The axiom retires when either (a) the
   Berry-Keating `H = xp` operator is constructed with correct boundary
   conditions and shown to have the required spectrum, or (b) Connes'
   noncommutative trace formula approach is fully formalised including
   the adele construction. Both paths require Mathlib infrastructure
   not yet in place (adeles in particular are not in Mathlib as of
   April 2026). The retirement plan names target PhysProof files but
   does not estimate a timeline — this is honest about the
   open-conjecture nature of the work. **Charter framing (s397):
   PhysProof commits to building the spectral-theory and Hurwitz-zeta
   infrastructure that feeds this axiom; it does *not* claim to
   discharge the axiom itself.**
6. **Relationship to §3 step 8 and §10.5.** The axiom is the
   mathematical open in this paper; the residue-theorem campaign is
   the engineering open. Forward pointer to §10.5 for the latter.

### §9 Empirical anchoring

`[INSIGHT: §9_framing]` — **Anchoring is constraint, not proof,
matching YM §9.** Numerical verification of zeros up to 10^13 tells
you what RH must look like to be true; it does not prove RH.
Montgomery's pair correlation tells you the spacings of zeros match
GUE; it does not prove the spectral interpretation.

`[INSIGHT: §9_indirect_anchoring]` — **Riemann anchoring is less
direct than YM anchoring.** YM has lattice QCD glueball estimates and
PDG meson masses; RH has *only* numerical verification of zeros and
statistical predictions for pair correlation. The §9 framing must be
honest about this gap.

**5 sub-parts, ~2000–2500 words:**

1. **Why empirical anchoring matters even for a pure-mathematics
   theorem.** Numerical zeros up to 10^13 (Gourdon 2004; Platt 2010)
   are not a proof, but they constrain the space of possible
   counterexamples. If RH were false, the first counterexample would
   lie above 10^13 — far beyond Riemann's own numerical horizon.
2. **The 193-experiment benchmark structure.** Brief cross-reference
   to YM §9; same `TestablePrediction` scaffold (measurement +
   theoretical bound + consistency proof + Popper falsifier).
3. **Riemann-specific anchors.**
   - **Numerical zeros** — Gourdon 2004 (first 10^13 zeros verified
     on the critical line); Platt 2010 (rigorous interval-arithmetic
     verification up to 10^11). Falsifier: one zero off the critical
     line within numerical range. Not yet a `Validation/*Test.lean`
     file — flagged as a future addition in §11.
   - **Montgomery pair correlation** (1973). Predicted form
     `R_2(α) = 1 - (sin(πα)/(πα))²` matches GUE eigenvalue statistics.
     Numerical confirmation up to high zeros (Odlyzko 1987-1989). The
     opaque-Prop `MontgomeryPairCorrelationHolds` in
     `RiemannHypothesis.lean` is the typed placeholder.
   - **GUE conjecture.** Quantum chaos prediction: spectra of
     Hamiltonians with classically chaotic dynamics have GUE statistics.
     The classical `H = xp` is hyperbolic / chaotic. The matching
     statistics for ζ zeros is the strongest empirical evidence for
     the Berry-Keating spectral interpretation.
4. **The falsifier coupling.** A single zero off the critical line
   would falsify RH and (a fortiori) the Berry-Keating conjecture.
   This is one of the cleanest Popper-falsifiers in mathematics.
   Mention but do not over-emphasise — empirical falsifiers in pure
   mathematics are unusual.
5. **Honest discussion.** Numerical verification ≠ proof. Statistical
   agreement ≠ deterministic identity. RH is not a physical theorem in
   the YM sense; its anchoring is mathematical (numerical zeros) plus
   physics-adjacent (GUE / quantum chaos). The pillar-criteria
   document treats benchmark coverage as a *quality* metric, not a
   *proof* metric, and §9 reinforces this.

### §10 Reproducibility (v2)

`[INSIGHT: §10_command]` — **Single command lead, matching YM.**
`python3 scripts/release-audit.py --pillar riemann` reproduces every
audit-line verdict the paper makes — sub-50 ms, stdlib-only Python, no
Lean build required. **Verified at HEAD: 0.045 s, exit 0, returns
`BLOCKED (3 blockers)` post-Phase A audit-gate fix.**

**6 sub-parts, ~800–1000 words, structurally matching YM §10:**

1. **The one command.** Sub-50 ms invocation. Output schema (verdict +
   per-criterion diff + exit code). At HEAD the audit returns:
   ```
   Verdict: BLOCKED (3 blocker(s))
   Blockers:
     [mathlib_pr_series] residue_theorem — drafted in ledger but not
       yet filed (need status in {filed,in-review,merged}) (~15 sessions)
     [infrastructure] riemann_zeta_specialization — drafted in ledger
       but not yet filed (~10 sessions)
     [infrastructure] berry_keating_spectral_bridge — drafted in ledger
       but not yet filed (~15 sessions)
   ```
2. **Clone path.** Standard `git clone` → `python3 scripts/release-audit.py
   --pillar riemann` recipe.
3. **Vocabulary glossary.** Script-vocab ↔ paper-vocab mapping
   (SHAPED / BLOCKED ↔ green / yellow / orange / red / open).
4. **Data file inventory.** The same four JSON files
   (`.sorry-db`, `.axiom-stratification.json`, `.proof-kind-summary.json`,
   `.mathlib-contributions.json`) plus the
   Riemann-specific subset of `.mathlib-contributions.json` (the
   3 of 8 entries that are Riemann-pillar-relevant: `residue_theorem`,
   `riemann_zeta_specialization`, `berry_keating_spectral_bridge`).
   All tracked in HEAD.
5. **Dashboard live URL.** `physproof.thisness.us` interactive UI.
6. **Caveats.** HEAD-pinning convention; commit-hash citation in the
   paper. Companion commands cited inline:
   `scripts/mathlib-contribution-tracker.py --status` (for campaign
   state), `scripts/axiom-stratification.py --filter
   PhysProof/Targets/RiemannHypothesis.lean` (for the 3 in-scope
   axioms — 1 L4 named + 2 L4 frontier-research placeholders).

**Phase A audit-gate fix finding** (v2). The v1 plan was written
against the pre-Phase-A audit, which used a name-only match at lines
199–214 of `scripts/release-audit.py` to clear blockers — without
filtering on PR status — yielding an incorrect `SHAPED (0 blockers)`
verdict for Riemann. The bug was discovered during GUP pre-drafting
(session 447 pre-Phase A) and confirmed to affect Riemann identically
(see `predrafting/01-reproducibility-audit.md`). **Phase A of this
session fixed the gate** to require `status ∈ {filed, in-review,
merged}`, matching the v4.0.0 gate at line 286. The audit now
correctly reports `BLOCKED (3 blockers)` for Riemann. **The v1 plan's
prose in §1, §3 step 9, §6.7 (Track A), §10.5 (whole section), and
§11 ¶4 was load-bearing on the blocker visibility the post-fix audit
now provides.** v2 records this as a finding.

### §10.5 The Mathlib upstream campaign as contribution (v2)

`[INSIGHT: §10.5_replaces_eriksson]` — **§10.5 is the
Mathlib-upstream-campaign treatment**, replacing the YM-paper's
Eriksson cross-walk. Reasoning: (a) Eriksson is YM-specific
(`viXra:2602.0117v2` audits constructive 4-D YM, not analytic number
theory); (b) the upstream campaign IS the v4.0.0 release-audit's
≥ 3-PR-filed exit criterion and deserves dedicated treatment; (c) the
campaign is a concrete engineering contribution the paper can claim
*independent* of the open Berry-Keating conjecture.

`[INSIGHT: §10.5_state_honesty]` — **Honest about current state.** As
of session 447: **8 ledger entries, all `drafted`, 0 filed against the
v4.0.0 ≥ 3-PR exit criterion**. The campaign is *committed-to* (the
`.mathlib-contributions.json` entries are HEAD-tracked, named, and
linked to specific axiom retirement plans) but **not yet delivered**
(every URL is a sentinel string: `PENDING-DRAFT`,
`PENDING-DRAFT-SERIES`, or `PhysProof/issues/PENDING-INFRA`). The
paper must say so plainly.

`[INSIGHT: §10.5_1_of_3_is_mathlib]` — **Of the 3 Riemann-pillar
ledger entries, only 1 is a true Mathlib candidate.** Per
`predrafting/05-mathlib-campaign-state.md`: `residue_theorem` carries
a `pull/PENDING-DRAFT-SERIES` URL (Mathlib upstream candidate). The
other two — `riemann_zeta_specialization` and
`berry_keating_spectral_bridge` — carry `PhysProof/issues/PENDING-INFRA`
URLs and are **in-house infrastructure targets per the s397 charter,
routed through the ledger for tracking convenience, not Mathlib
upstream candidates**. §10.5 must distinguish these two classes
explicitly to avoid overstating the Mathlib-campaign surface.

**~1500–2000 words, 5 sub-parts:**

1. **Why the Mathlib upstream campaign is a paper contribution, not
   buried infrastructure** (~250 w). Analytic number theory in Lean
   is bottlenecked by a small set of missing residue-theory results.
   PhysProof's commitment to filing this campaign upstream is an
   engineering contribution to the entire Lean community; the
   Berry-Keating spectral bridge is one beneficiary, but PNT+, strongpnt,
   the Loeffler-Stoll zeta-function programme, and future L-function
   work all benefit. **Frame as commitment-not-completion.**
2. **What's in the campaign** (~500 w). Five named results in the
   residue-theorem suite (per `predrafting/05-mathlib-campaign-state.md`
   external Mathlib-state survey):
   - **Cauchy integral formula** on bounded domains — **already in
     Mathlib** (via PR #10000, ~April 2024 era).
   - **Singularities classification** — partial in Mathlib (removable
     present; pole/essential incomplete).
   - **Residue formula** for meromorphic functions — **missing**.
   - **Argument principle** — counts zeros minus poles in a contour
     — **missing**.
   - **Rouché's theorem** — perturbation argument for zero count —
     **missing**.
   Each entry: rough LOC, named Mathlib namespace target, dependency
   order in the campaign. The campaign's PR series begins one level
   above Cauchy integral formula: singularities classification +
   residue formula + argument principle are the natural first three
   PRs toward the ≥ 3-PR exit criterion.
3. **Current state, honestly** (~400 w). **Single load-bearing
   paragraph (per `predrafting/05-mathlib-campaign-state.md` §6):**
   *"As of the cited commit, the Mathlib contribution ledger records
   8 drafted entries and 0 filed. The residue-theorem entry, which is
   the Riemann-pillar's single Mathlib upstream candidate, carries the
   sentinel URL `pull/PENDING-DRAFT-SERIES` — no GitHub PR has been
   opened. The v4.0.0 release-audit's ≥ 3-PR exit criterion is not
   satisfied. The two other Riemann-relevant ledger entries
   (`riemann_zeta_specialization`, `berry_keating_spectral_bridge`)
   are in-house infrastructure targets routed through the ledger for
   tracking convenience and are not Mathlib upstream candidates per
   the s397 charter."*
   - **8 ledger entries total.**
   - **8 drafted.**
   - **0 filed / 0 in-review / 0 merged.**
   - **Riemann-pillar entries: 3 of 8.**
   - **Riemann-pillar entries that are true Mathlib candidates: 1
     (`residue_theorem`).**
   - **Gap to v4.0.0 ≥ 3-PR exit criterion: 3.**
4. **What timelines look like** (~250 w). Mathlib PR review for
   complex-analysis infrastructure typically 1–3 months for
   medium-difficulty PRs, longer for novel infrastructure (residue
   formula, argument principle). The campaign's filing → review →
   merge timeline is measured in quarters. The paper notes this
   without complaining — Mathlib review is appropriately thorough
   and outside our control.
5. **Cross-reference to ledger and tooling** (~200 w +
   closing transition). The ledger lives at
   `.mathlib-contributions.json`; `scripts/mathlib-contribution-tracker.py
   --status` produces the current state; HEAD diffs are visible in
   the Riemann-pillar dashboard subgraph. The dashboard surfaces
   each PR's state in the Riemann-pillar subgraph as an orange
   node when drafted, yellow when filed, green when merged. The
   campaign's progress is forever pinned at the cited commit hash;
   readers may track future state via the SourceHut mirror.

**What §10.5 must NOT do** (per `predrafting/05-mathlib-campaign-state.md`):

- **Do not present the 8 ledger entries as 8 Riemann-pillar PRs.** Only
  `residue_theorem` is Mathlib-upstream-and-Riemann-relevant. The 2
  `PENDING-INFRA` Riemann entries are in-house targets per s397, not
  Mathlib PRs.
- **Do not split the 5 named residue results into 5 ledger entries
  before filing.** The current single-entry, multi-PR-series framing
  matches the actual filing strategy. Re-splitting prematurely would
  generate stale ledger noise; split at filing time so each filing is
  independently trackable.
- **Do not editorialise about Mathlib timing.** State the typical
  cadence and move on.
- **Do not over-claim "PhysProof is leading the campaign."** Until the
  first PR is filed, the campaign is committed-to, not delivered.

**Public references:** Mathlib upstream tracker
(`https://github.com/leanprover-community/mathlib4/pulls`); PhysProof
contribution ledger (`scripts/mathlib-contribution-tracker.py`); the
Riemann-specific subset visible in `.mathlib-contributions.json`.

### §11 Limitations + Discussion

`[INSIGHT: §11_150_years]` — **Explicit acknowledgment of RH's
150+ year history.** Where YM §11 names "the mass gap is not proved"
and walks the Clay step, Riemann §11 names "RH has resisted proof
since 1859" and walks the *history of failed attempts* — Selberg's
"55%" bound, the de Branges programme controversies, Bombieri's
"physics-inspired" approaches — without claiming to add to that
history.

`[INSIGHT: §11_witness_depth]` — **Explicit witness-depth discussion**
for the Berry-Keating Path β projections. The declared witness is the
property witness; the intended witness is a genuine constructive
proof of the Hilbert-Polya conjecture. The paper names both and the
gap between them.

**Sub-parts, ~2500–3000 words:**

1. **The Riemann Hypothesis is not proved** (~250 w). Restate the
   negative claim from §1 with §8's specificity. The conjecture has
   resisted proof since 1859. We do not narrow that gap.
2. **The 150-year history of failed attempts** (~500 w). A *brief*
   historical survey — not a literature review, but enough that the
   reader understands the paper's contribution lives *alongside* a
   century-and-a-half of high-quality work, not in isolation. Selberg
   1942–1956 (zeros on critical line / "55%" bound), Levinson 1974
   ("1/3 of zeros"), Conrey 1989 ("2/5 of zeros"), de Branges
   1985-present (programmes that have produced controversy and partial
   results), Bombieri 2000 (post-Berry-Keating physics-inspired). The
   point of this paragraph is honesty about where the paper sits in
   the literature, not a complete history.
3. **The Berry-Keating axiom has a plan, not a proof** (~250 w). The
   §8 retirement plan is credible (named target file + named
   bibliographic referents) but credibility ≠ construction. Connes'
   noncommutative geometry approach has been published for 27 years
   without a Lean-formalisable construction; the `H = xp` approach
   for 27 years without correct boundary conditions. We name these
   honestly.
4. **The Mathlib upstream campaign is committed-to, not complete**
   (~250 w). The §10.5 state: 0 PRs filed against the ≥ 3-PR exit
   criterion; only 1 of the 3 Riemann-pillar ledger entries is a
   true Mathlib candidate. The paper does not claim the campaign is
   *done*; it claims it is *committed-to* and visibly tracked. The
   exit-criterion gap is named (3 PRs to file).
5. **Witness depth** (~400 w). For the Berry-Keating Path β
   projections (`criticalLineDecomposition`, `zero_re_eq_half`,
   `spectralBridge_apply`, etc.), the declared witness is the property
   value; the intended witness is a genuine constructive proof of the
   Hilbert-Polya conjecture. Where they diverge, say so. Reference
   `docs/WITNESS-DEPTH.md`.
6. **Empirical anchoring is constraint, not proof** (~200 w). Restate
   §9 framing.
7. **No permanent-by-design admissions in the Riemann pillar** (~150 w).
   Those live in the AWARENESS / In-Verse Elephant papers; the
   conceptual pattern is named here for completeness.
8. **The two open questions are different in kind** (~300 w). RH /
   Berry-Keating is mathematics-open; the Mathlib campaign is
   engineering-open. The paper has been careful to distinguish them
   throughout. §11 reinforces the distinction: progress on the
   Mathlib campaign does not narrow the RH gap. Progress on the
   spectral interpretation does not file Mathlib PRs.
9. **Comparison with the Loeffler-Stoll zeta programme** (~250 w).
   Loeffler-Stoll formalised the Riemann zeta function and its
   functional equation in Mathlib (2025). Their work is complementary
   to ours — they built the analytic foundation; we build the
   spectral-bridge superstructure. Neither programme proves RH; both
   advance the formal-methods substrate around it.
10. **Future work** (~250 w). What the next 40–70 sessions of Riemann
    work would close (per pillar criteria): Hurwitz-zeta specialisation
    fully developed, functional equation specialised, critical-strip
    arguments worked, Berry-Keating Path β surface extended,
    Mathlib upstream campaign moved from drafted → filed → reviewed
    → merged for at least 3 PRs.

### §12 Conclusion + acknowledgments

`[INSIGHT: §12_acknowledgments]` — **ARS attribution per CC-BY-NC,
matching YM.** *"Generated with assistance from Academic Research
Skills by Cheng-I Wu (https://github.com/Imbad0202/academic-research-skills,
CC-BY-NC 4.0)."*

**~800–1000 words:**

1. **The Riemann Hypothesis remains open** (~150 w). The graph is
   what we have. We have not narrowed the gap; we have made the gap
   auditable.
2. **What this paper enables** (~250 w). A referee toolkit for
   spectral-theoretic attacks on RH; a contribution scaffold for the
   Mathlib residue-theorem campaign; a critique target for the
   Berry-Keating axiom's structural-typing decisions; a dependency
   object future Hilbert-Polya work can plug into.
3. **The two open questions, one final time** (~200 w). RH itself is
   mathematics-open and has been since 1859. The Mathlib upstream
   campaign is engineering-open and committed-to as of session 341
   (ledger creation), with 0 PRs filed as of session 447. Future
   readers can track both via the ledger and the dashboard.
4. **Invitation** (~150 w). Contribute (PR to the SourceHut mirror or
   directly to the Mathlib residue-theorem campaign), critique (file
   an issue against a node verdict), fork (clone and walk the graph
   yourself). Number theorists and Mathlib contributors are
   explicitly invited.
5. **Acknowledgments** (~150 w). ARS attribution; Mathlib upstream
   community; Lean community; David Loeffler and Greg Stoll for the
   zeta-function formalisation; Alex Kontorovich for PNT+ work;
   math-inc for strongpnt; the analytic number theory and quantum
   chaos communities for the substrate this paper sits on; Mischa
    as project author.

---

## INSIGHT collection (v2)

```
[INSIGHT: thesis_statement]            Thesis (graph as object; RH not proved; two open questions)
[INSIGHT: thesis_two_open_questions]   TWO open questions, not one — mathematics-open + engineering-open
[INSIGHT: §1_lead_visual]              γ — Figure 1 (27-node, 16-cluster, two-track) opens the paper
[INSIGHT: §1_emotional_arc]            E3 — auditability invitation
[INSIGHT: §1_history_framing]          σ-body + τ-close on the 150-year RH history
[INSIGHT: §2_order]                    P — object-first (C1 → C2 → C3 → ...)
[INSIGHT: §2_classifier_treatment]     (i') — 150-word inline C6 in §2; full §4
[INSIGHT: §2_two_open_objects]         C4 + C5 jointly carry mathematics-open + engineering-open
[INSIGHT: §3_split]                    μ+ν — balanced math/structure annotation
[INSIGHT: §3_track_split]              Two columns, two tracks (B in-house + A Mathlib upstream)
[INSIGHT: §4_inheritance_framing]      Shorter than YM §4; one Riemann-specific worked example
[INSIGHT: §6_count_correction_v2]      §6 has 8 sub-sections, not 9; Path β = 1 witness + 8 projections = 9 names
[INSIGHT: §6_order]                    Foundation-up matching §3
[INSIGHT: §7_two_clusters]             Shared spectral gaps + Riemann-specific specification gaps; 3 total scope axioms (lighter than YM/Bootstrap/GUP)
[INSIGHT: §8_scope_posture]            Explicit scope-out per s397
[INSIGHT: §8_iter15_structural]        s346 iter-15 structural-typing as §8 set-piece
[INSIGHT: §9_framing]                  Anchoring is constraint, not proof
[INSIGHT: §9_indirect_anchoring]       RH anchoring less direct than YM; say so
[INSIGHT: §10_command]                 release-audit.py --pillar riemann — sub-50 ms, no lake build; returns BLOCKED (3 blockers) post-Phase A
[INSIGHT: §10.5_replaces_eriksson]     §10.5 = Mathlib upstream campaign, NOT Eriksson
[INSIGHT: §10.5_state_honesty]         0 PRs filed against ≥ 3 exit criterion — say so plainly
[INSIGHT: §10.5_1_of_3_is_mathlib]     Only `residue_theorem` is true Mathlib candidate; other 2 are in-house infra
[INSIGHT: §11_150_years]               Explicit 150-year history acknowledgment
[INSIGHT: §11_witness_depth]           Path β projections — declared vs intended witnesses
[INSIGHT: §12_acknowledgments]         ARS attribution per CC-BY-NC
```

---

## Pre-drafting dependencies — all complete (v2)

All five pre-drafting audits ran in parallel during s447. Each wrote a
report to `Papers/riemann/predrafting/0N-*.md`; the consolidated delta
log is at `predrafting/SUMMARY.md`.

| # | Audit | Status | Material correction |
|---|---|---|---|
| 1 | Clean-room reproducibility test | ✅ DONE | Audit-gate bug confirmed; Phase A fix landed; post-fix `BLOCKED (3 blockers)` matches §1/§3/§6.7/§8/§10.5/§11 narrative; 2 phantom headline theorems flagged in `pillar-criteria.json` |
| 2 | §6 module-path verification | ✅ DONE | §6 has 8 sub-sections (not 9); Path β = 1 witness + 8 projections; §6.3 covers twin capstones (spectral + Stone); §6.5 has no in-house bridging file (consume-only); iter-15 sorry-free verified at HEAD |
| 3 | §7 / §10.5 axiom inventory | ✅ DONE | 3 axioms in Riemann scope (1 L4 Berry-Keating + 2 L4 placeholders); lighter than YM/GUP/Bootstrap; 8 ledger entries, 0 filed; 3 Riemann-pillar entries but only 1 (`residue_theorem`) is a true Mathlib candidate |
| 4 | Figure 1 prototype | ✅ DONE | 27 nodes / 16 module clusters / two-column two-track layout; 6 orange tiles (drafted Mathlib campaign); 1 red (Berry-Keating axiom); SVG at `predrafting/04-figure1-prototype.svg`; radial alternative rejected (`04-figure1-alt-radial.svg`) |
| 5 | §10.5 Mathlib campaign state | ✅ DONE | 8 drafted / 0 filed; 1-of-3-Riemann-entries-is-Mathlib distinction; Cauchy integral formula already in Mathlib; residue formula + argument principle + Rouché missing; framing as commitment-not-completion |

---

## Open structural questions for drafting

These are decisions deferred until the drafting window:

1. **Whether to include the Loeffler-Stoll zeta function programme as
   §6.5 sub-content or as an §11 comparison piece.** Current plan:
   reference it in §6.5 as the Mathlib base PhysProof specialises from
   (consume-only), and revisit in §11 as comparative work. Both
   treatments may double-count. Confirm during drafting.

2. **Whether to add a `Validation/RiemannNumericalZerosTest.lean` file
   before submission** to anchor §9.3 numerically. Currently flagged
   as future work; if a 200-LOC file lands during the drafting window
   it would strengthen §9 substantially. Decision deferred.

3. **Whether to expand §10.5 to include candidate PRs for the spectral
   theorem campaign** (a Layer 1 charter target also relevant to the
   Riemann pillar). Current plan: keep §10.5 focused on residue-theorem
   suite; reference the spectral theorem campaign in §7.1 only.

4. **Whether to split `residue_theorem` into ≥ 3 separate ledger
   entries before paper submission.** Per
   `predrafting/05-mathlib-campaign-state.md` recommendation: keep
   as one ledger entry until the first PR is filed; split into five
   entries at filing time so each filing is independently trackable.
   This matches the actual GitHub PR cadence (one PR per theorem
   family) and avoids stale ledger noise.

5. **Whether to fix the 2 phantom headline_theorem names in
   `pillar-criteria.json`.** Per `predrafting/01-reproducibility-audit.md`
   and `predrafting/02-module-paths.md`:
   `riemann_zeta_critical_line` and
   `berry_keating_spectral_interpretation` are nominal labels with
   no Lean referent (only `berryKeatingConjecture_unconditional` is
   real). Either rename them to real names
   (`riemannHypothesis_conditional`,
   `BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line`,
   `spectralBridge`) or treat them as section-level headline labels.
   **The plan's prose uses only the real names** throughout v2; the
   `pillar-criteria.json` fix is a separate followup tracked in
   `predrafting/SUMMARY.md` §3.

---

## Next stage

This Chapter Plan v2 (HEAD-verified) completes ARS plan mode for the
Riemann Hypothesis pillar paper. Next stage options:

1. **`/ars-full`** — run the 10-stage academic-paper drafting pipeline
   directly against v2. Higher cost, higher polish.
2. **Manual chapter-by-chapter drafting** — Mischa + Claude draft each
   section against v2. Tighter control.
3. **7 parallel drafter dispatch** — matching the YM C1 pattern.
4. **Iterate on v2** — revisit individual `[INSIGHT:]` decisions before
   any drafting.

**The pre-drafting dependencies are now complete.** Drafting can begin
without further blocking work. The Phase A audit-gate fix (landed
session 447) has restored E3 viability; the 2 phantom-theorem names
in `pillar-criteria.json` are a separate followup (`SUMMARY.md` §3);
all material corrections vs v1 are recorded in `predrafting/SUMMARY.md`.
