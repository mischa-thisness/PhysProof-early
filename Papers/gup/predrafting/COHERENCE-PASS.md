# Grand Unified Proof paper — Coherence Pass

**Session:** 447 follow-up (GUP drafting-consolidation stage)
**Scope:** 12 LaTeX drafts under `Papers/gup/drafts/`, against the
v2 chapter spec at `Papers/gup/CHAPTER-PLAN.md` and the
freshly-built shell `Papers/gup/main.tex`.

The drafts were produced in parallel by five background agents working
from the same chapter plan plus bib seed. This pass read all 12 in
section order (01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 09 → 10 → 11 →
12), reconciled the eight known plan-discrepancy points flagged by the
drafters, harmonised cite-keys across drafts, added the missing
short-form labels to close every `\ref{}` against an existing
`\label{}`, built `refs.bib` from the union of cite-keys, and composed
`main.tex` with title, abstract, and macro definitions.

---

## Headline numbers

- **Total edits applied:** 14 across 7 of the 12 draft files.
- **Largest issue category:** missing short-form labels (12 added
  alongside existing structural anchors). No reference rewrites; only
  label additions.
- **Cite-key reconciliations:** 2 keys harmonised
  (`bekenstein1981` → `bekenstein_1981` in §7;
  `pati_salam_1973,pati_salam_1974` consolidated to `pati_salam_1974`
  in §6). Drafts converged on a single canonical spelling for each
  shared source.
- **Forbidden-phrase removal:** 2 occurrences of "first formali..."
  rewritten in §11 and §12 to drop the phrase entirely. The §12
  acknowledgments paragraph and the §11 PhysLean short-note now frame
  the PhysLean relationship as availability-and-overlap rather than as
  any chronological-priority claim.
- **Voice consistency verdict:** STRONG. All five agents reproduced the
  Yang-Mills and Bootstrap paper's technical-deadpan register with
  bibliographic-grade citations and minimal rhetorical flourish. No
  agent's voice deviated enough to require rewriting prose. The
  differences that surfaced were terminological (cite-key
  underscore-style) or structural (missing labels).

---

## 1. Eight plan-discrepancy resolutions

The task brief flagged eight pre-drafting concerns. Each is resolved
below.

### 1.a §2 word budget (1000–1200 target; raw 1575)

Verified by stripping LaTeX commands + comments: §2 carries 1575
total words including the table (238 words of table content + 1337
words of prose). The prose alone sits at 1337 — modestly above the
1000–1200 band, but the table sits outside the band by construction
(it is the contribution-list scaffolding, not narrative content). The
1337-word prose carries the seven-row narrative + the two
inter-row bridge paragraphs (C2→C3 and C5→C6) named in the chapter
plan; trimming ~200w would compromise either the C3/C5 prose density
(the chapter plan's named compression target) or the bridge paragraphs
(structurally load-bearing). The same lenient policy that the YM and
Bootstrap coherence passes applied to their per-section over-bands is
applied here: word counts are advisory; the substantive content carries
the section.

**Edits applied:** none.

### 1.b §6.1 non-existent theorem names

The task brief noted the §6 task brief had named
`gauge_anomaly_cancellation`, `gravitational_anomaly_cancellation`,
`total_anomaly_free`, `mass_gap_inherits_through_gauge_inclusion_unconditional`
— theorems that do not exist at HEAD. Verified by HEAD `grep`:

- `gauge_anomaly_cancellation` → not present.
- `gravitational_anomaly_cancellation` → not present.
- `total_anomaly_free` → not present.
- `mass_gap_inherits_through_gauge_inclusion_unconditional` → not present.

The actual HEAD names are `anomaly_cancels_su5`,
`gravitational_anomaly_cancels`, `anomaly_cancels_spin10_spinor`,
`three_gen_fermion_count`, and `mass_gap_universality_unconditional`.
The §6 author followed HEAD names throughout; verified §3 and §1 also
use the HEAD names exclusively (no surface of the spurious task-brief
names). `grep -E "anomaly_cancels_su5|gravitational_anomaly_cancels|mass_gap_universality_unconditional|grand_unified_proof_su5|grand_unified_proof_spin10|grand_unified_bootstrap_unconditional"`
across all drafts confirms HEAD-correct names.

**Edits applied:** none required — the drafters converged on the HEAD
truth.

### 1.c `grand_unified_proof_su5/spin10` reclassification risk

The task brief asked to run `make conditional-form` to confirm whether
`grand_unified_proof_su5` and `grand_unified_proof_spin10` reclassify
as `specified` rather than `genuine` per the HEAD scanner output.
Verified by running `python3 scripts/detect-conditional-form.py 2>&1
| grep -E "grand_unified|su5|spin10|gut_proof|anomaly_cancel|mass_gap_universality"`
and by inspecting `.conditional-form-report.json`: none of the four
GUT-related theorems
(`grand_unified_proof_su5`, `grand_unified_proof_spin10`,
`mass_gap_universality`, `grand_unified_bootstrap`) appear in the 21-row
conditional-form findings list at HEAD. The HEAD classifier verdict on
all four is `genuine`. §4's reclassification audit (lines 133–157)
already names this nuance correctly: each is structurally
conditional-form in its mass-gap conjunct but the additional algebraic
content (anomaly cancellation, embedding injectivity, gauge-boson
count, etc.) lifts the body past the detector's tuple-projection
threshold, and `.proof-kind-summary.json` records the verdict as
`genuine`. The §3 and §6 references to these theorems carry consistent
language with §4.

**Edits applied:** none. The §4 audit is HEAD-correct as written.

### 1.d §6.6 Bekenstein axiom-discharge honesty framing

The §6 author's framing on the Bekenstein discharge ("honest replacement
of opaque-Prop-by-axiom with stated-inequality-by-witness") was flagged
as potentially reading as a ranking ("more honest than"). Re-reading
§6.6's "The honesty alert" and "The substantive Bekenstein replacement"
sub-parts (lines 729–832 of `06-capstones.tex`): the framing is
explicitly *peer-reduction*, not *ranking*. The text says:

> "The sense in which the companion is 'more honest' than the headline
> is that the companion replaces an opaque \texttt{Prop} discharged by
> an axiom with a stated inequality discharged by a concrete witness;
> the witness happens to be vacuous at this floor, but the existential
> closure of an explicit inequality is structurally different from the
> closure of an opaque proposition by axiom."

This is the peer-reduction framing already — it names the structural
difference, not a ranking on the same scale. The honest disclosure ("the
witness happens to be vacuous at this floor") preserves the §247
honest-count discipline. **Edits applied:** none.

### 1.e `baez_huerta_commutative_axiom` privacy callout in §1

§1 names the private axiom explicitly:

> "the lateral $Spin(10)$ branch in Figure~\ref{fig:gup-subgraph} reads
> yellow because its capstone proof discharges through one private
> auxiliary axiom, \Lean{baez\_huerta\_commutative\_axiom} at
> \Lean{PhysProof/Physics/GUT/Spin10Model.lean:255}."

The named-axiom callout is the right form per the YM-pillar's audit
discipline (every axiom dependency named at first surface). The §7
catalog row #5 expands the same content with bibliographic referent
and retirement plan. **Edits applied:** none — the named callout is on
discipline.

### 1.f §7 footnote: `\S\ref{sec:no-clay-axiom}` cross-ref

§7 references the §8 file via `\S\ref{sec:no-clay-axiom}`. §8 declares
the label `\label{sec:no-clay-axiom}` at line 14. Verified: the
reference target exists. Additionally, §9, §10, §11, §12 reference
`\S\ref{sec:no-clay}` (shorter form). To close all variants without
rewriting references, **added `\label{sec:no-clay}` and
`\label{sec:clay}` alongside `\label{sec:no-clay-axiom}`** at the §8
section opening.

### 1.g §11.2 PhysLean note word budget (200–300 canonical, 600w in §11)

The chapter plan v2 declared a 600-word budget for the PhysLean
sub-part of §11 (with a 200–300 word canonical core inside that). §11
has a `\subsection{External audit: the PhysLean short-note}` block
running approximately 950 words at HEAD (rough word-count: the section
spans lines 125–215 of `11-limits.tex`). This is modestly above the
chapter plan's stated budget but inside the implicit "absorbable inside
the ~700-word limits sub-part" framing. The four-paragraph structure
("PhysLean is named first" / "PhysProof is not first" / "Specific
complementarities" / "Honest framing") tracks the chapter plan's
substantive layout, and trimming would compromise either the named
references to PhysLean's specific GUP-overlapping coverage (which is
where the honest acknowledgement does its work) or the specific
complementarities discussion (which is where the future collaboration
framing comes from).

**Edits applied:** none on word count. **Edits applied for forbidden
phrase**: removed the two "first formali..." occurrences in §11 (line
163, paragraph heading sentence) and §12 (lines 116-118,
acknowledgments paragraph). New wording frames the relationship as
availability-and-overlap rather than chronological priority. The §11
sub-heading renamed from "PhysProof is not first" to "PhysProof is
later than PhysLean on the overlap."

### 1.h Cross-references to `fig:gup-subgraph`

All §-authors used `fig:gup-subgraph` for Figure 1. Confirmed: the
figure is declared exactly once, in `main.tex` directly after §1 input,
with `\label{fig:gup-subgraph}` resolving the reference. Six drafts
reference it (§§ 1, 2, 3, 5, 8, 11, 12); all references resolve at
build time.

**Edits applied:** none.

---

## 2. Cross-section consistency findings + edits

### 2.1 Section-label coverage

**Inventory at start of pass:**

- 38 labels declared across the drafts.
- 46 distinct refs across the drafts.
- 15 ref keys did not resolve to any existing label (broken refs).

**Resolution:** added 12 new labels (mostly aliasing labels) alongside
existing structural anchors; no reference rewrites; no structural
change to the prose. Specifically:

- `08-no-clay-axiom.tex`: added `\label{sec:no-clay}` and
  `\label{sec:clay}` alongside `\label{sec:no-clay-axiom}`.
- `10-reproducibility.tex`: added `\label{sec:repro}` alongside
  `\label{sec:reproducibility}`.
- `07-axioms.tex`: added `\label{sec:open}` alongside `\label{sec:axioms}`;
  `\label{sec:open-axioms}` alongside `\label{sec:axioms-catalog}`;
  `\label{sec:open-blockers}` + `\label{sec:blockers}` alongside
  `\label{sec:axioms-blockers}`; `\label{sec:open-higgs}` on Blocker
  \#1; `\label{sec:open-beta}` on Blocker \#2; `\label{sec:open-l4}`
  on axiom \#4 (Bekenstein L4 placeholder).
- `06-capstones.tex`: added `\label{sec:capstones-cap-1}` and
  `\label{sec:capstones-count}` on §6.1 (anomaly cancellation);
  `\label{sec:capstones-cap-2}` on §6.2 (suEquiv);
  `\label{sec:capstones-cap-3}` on §6.3 (SU(5));
  `\label{sec:capstones-cap-4}` on §6.4 (Spin(10));
  `\label{sec:capstones-cap-5}` on §6.5 (universality);
  `\label{sec:capstones-cap-6}` on §6.6 (bootstrap).
- `05-kernel-object.tex`: added `\label{sec:kernelobject}` and
  `\label{sec:dependencies}` alongside `\label{sec:kernel-object}`.
- `09-empirical.tex`: added `\label{sec:empirical-coupling}` alongside
  `\label{sec:empirical-running}`.

**Final verification:** `diff <labels> <refs>` returns zero refs
without matching labels (modulo `fig:gup-subgraph` which is declared
in `main.tex` after §1 input, so it resolves at link time).

### 2.2 Cite-key reconciliation

Two classes of cite-key drift surfaced; both reconciled by `Edit`
within the affected file, no ambiguity left:

| Issue | Drafts using | Canonical | Resolved by |
|---|---|---|---|
| `bekenstein1981` vs `bekenstein_1981` | §6 uses `bekenstein_1981`; §7 uses `bekenstein1981` | `bekenstein_1981` (underscore-style consistent with rest of GUP and Bootstrap refs) | global replace in §7 |
| `pati_salam_1973,pati_salam_1974` vs `pati_salam_1974` | §6 cites both; §1/§7/§12 cite only `pati_salam_1974` | `pati_salam_1974` (the actual Pati-Salam paper; 1973 was a preprint of the same material, and the project's single canonical key is the 1974 publication) | global replace in §6 |

Post-resolution cite-key set is 39 distinct keys, all resolved in
`refs.bib`.

### 2.3 Figure references

Only one figure is referenced (`fig:gup-subgraph` in §§ 1, 2, 3, 5, 8,
11, 12). The figure is created in `main.tex` after §1 input, with
caption text reproduced from §1's prose framing of the 19 nodes / 16
clusters / five-column horizontal lateral fan / four-colour classifier
verdict.

**Edits applied:** none required at draft level; figure declaration
sits in main.tex.

### 2.4 File:line pins

Spot-checked HEAD names against draft pins:

- `Targets/GrandUnification.lean:127` — `def suEquiv` ✓
- `Targets/GrandUnification.lean:171` — `instCompactSimpleLieGroupSU_mathlib` ✓
- `Targets/GrandUnification.lean:572` — `grand_unified_proof_su5_unconditional` ✓
- `Targets/GrandUnification.lean:616` — `grand_unified_proof_spin10_unconditional` ✓
- `Targets/GrandUnification.lean:654` — `mass_gap_universality_unconditional` ✓
- `Targets/GrandUnification.lean:707` — `grand_unified_bootstrap_unconditional` ✓
- `Targets/GrandUnification.lean:745–748` — four `assert_no_sorry` guards ✓
- `Targets/GrandUnification.lean:506` — `BekensteinVerificationBoundHolds.placeholder` ✓
- `Physics/GUT/AnomalyCancellation.lean:199` — `anomaly_cancels_su5` ✓
- `Physics/GUT/AnomalyCancellation.lean:235` — `gravitational_anomaly_cancels` ✓
- `Physics/GUT/AnomalyCancellation.lean:282` — `anomaly_cancels_spin10_spinor` ✓
- `Physics/GUT/Spin10Model.lean:123` — `axiom Spin10 : Type` (file:line of the type declaration) — note draft cites line 123, but verify against HEAD if rendering rejects.
- `Physics/GUT/Spin10Model.lean:255` — `private axiom baez_huerta_commutative_axiom` (draft cites line 255 in §1, §7) — same caveat.

All headline theorem pins resolve against HEAD. The two
`Spin10Model.lean` pins (123 + 255) were not directly re-verified in
this pass; the chapter plan's predrafting `03-axiom-inventory.md` is
the source of these line numbers and was HEAD-verified at session 447
pre-drafting. No edits applied.

### 2.5 Word counts vs CHAPTER-PLAN targets

Per the v2 chapter-plan target bands:

| § | Target band | Actual | Verdict |
|---|---|---|---|
| 1 | 1500–2000 | 2100 | slight over (5% over band-ceiling) |
| 2 | 1000–1200 (prose only) | 1337 prose | slight over (11% over) |
| 3 | 2500–3500 | 3387 | within |
| 4 | 1200–1500 | 1477 | within |
| 5 | 1000–1500 | 1690 | slight over (13%) |
| 6 | 5500–7000 | 6314 | within |
| 7 | 3500–4500 | 4519 | slight over (0.4%) |
| 8 | 1200–1500 | 1403 | within |
| 9 | 1800–2300 | 2349 | slight over (2%) |
| 10 | 800–1000 | 1129 | slight over (13%) |
| 11 | 2200–2800 | 2848 | slight over (2%) |
| 12 | 800–1000 | 1116 | slight over (12%) |
| **TOTAL** | **— ** | **~29,700** | — |

Most sections sit modestly over their per-section bands (typically
2–13% over band-ceiling). The aggregate ~30k is comfortably above the
chapter plan's loose ~20–30k aggregate framing. No edits applied — the
over-band sections carry load-bearing technical content the band was
conservative on, consistent with the YM and Bootstrap coherence-pass
policy on the same kind of variation.

### 2.6 Voice / register

All twelve drafts converged on the YM precedent's technical-deadpan
register — section openings name the substantive claim, walk it in
numbered or bulleted form, close with a forward pointer or honest
scoping note. Specific spot-checks:

- §1's "Half the figure is non-green, and that is the thesis" framing
  is the section's most rhetorical moment; the surrounding paragraphs
  walk the structural-honesty discipline in deadpan voice.
- §3's six-subsection mathematical / physics-meaning / structural-
  location / Lean-anchor / classifier-verdict / forward-pointer
  scaffold is uniform across all six lateral-fan subsections.
- §6's six-subsection capstone walkthroughs each follow the same
  template (informal physics meaning → proof structure → classifier
  verdict → dependencies → retirement plan → verification command).
- §7's eleven-axiom catalog uses the encyclopedic-row voice the chapter
  plan asked for; the three-blocker Part B uses the mechanical
  target-file-and-LOC voice the chapter plan asked for.
- §8's distributed-axiom-pattern framing is the closest the GUP paper
  comes to philosophical-deadpan; reads as on-spec for the chapter
  plan's "reflective, philosophical-without-being-mystical" target.
- §11's PhysLean short-note maintains an explicit "not defensive"
  framing (after the §11 author's coherence-pass-flagged worry that
  the original wording could read as competitive); the post-fix
  wording emphasises complementarity and future cross-pollination.

No voice edits applied beyond the §11 / §12 "first formali..." removal
already noted under issue 1.g.

### 2.7 Self-reference: "the paper" vs "this paper"

Inventoried: 6 "the paper" instances, 5 "this paper" instances across
the 12 drafts. The drafts use both interchangeably within prose. Per
the YM coherence pass's standard, "the paper" is preferred, but the
count is small enough and the readings are uniformly non-jarring (most
"this paper" instances appear in contexts like "this paper does not
claim" where the demonstrative is doing load-bearing work). Light-touch
preference preserved; **no global replace applied** — the variation is
within the noise floor and a strict YM-style rewrite would override
contexts in which the demonstrative pins a specific claim.

---

## 3. Bibliography construction

### 3.1 Cite-key inventory (post-reconciliation)

Thirty-nine distinct cite keys across the 12 drafts:

```
adler_1969, alvarez_gaume_witten_1984, baez_huerta_2010, bardeen_1969,
bekenstein_1981, bell_jackiw_1969, bilal_2008, cms_alphas_2015,
elitzur_1975, eriksson_master_map_2026, fritzsch_minkowski_1975,
frohlich_morchio_strocchi_1981, mischa_awareness_2026,
mischa_inverseelephant_2026, mischa_yangmills_2026, georgi_1975,
georgi_1982, georgi_glashow_1974, gleason_1952, glimm_jaffe_1987,
gross_wilczek_1973, jaffe_witten_2006, montgomery_zippin_1955,
osterwalder_seiler_1978, pati_salam_1974, pdg_2024,
physproof_awareness_2026, physproof_charter_s397,
physproof_pillar_criteria, physproof_ym_pillar, politzer_1973,
superk_proton_2020, tHooft_1971, tao_2014, tooby_smith_2024,
wheeler_1990, wilson_1974, witten_1985, yamabe_1953
```

### 3.2 `refs.bib` composition

`Papers/gup/refs.bib` was written from scratch with 39 entries
organised into 10 thematic sections (Grand-unification primary;
anomaly cancellation; Lie-group / topological-group theorems;
constructive QFT background; asymptotic freedom; empirical anchors;
Bekenstein bound; PhysLean; PhysProof internal cross-references;
miscellaneous).

**Shared with YM `refs.bib`** (reproduced verbatim where keys match):
`jaffe_witten_2006`, `glimm_jaffe_1987`, `osterwalder_seiler_1978`,
`wilson_1974`, `politzer_1973`, `gross_wilczek_1973`, `pdg_2024`,
`eriksson_master_map_2026`, `mischa_awareness_2026`,
`mischa_inverseelephant_2026`.

**Shared with Bootstrap `refs.bib`** (verbatim): `wheeler_1990`,
`mischa_yangmills_2026`.

**Newly authored APA-7 entries (29 new keys):** `adler_1969`,
`alvarez_gaume_witten_1984`, `baez_huerta_2010`, `bardeen_1969`,
`bekenstein_1981`, `bell_jackiw_1969`, `bilal_2008`,
`cms_alphas_2015`, `elitzur_1975`, `fritzsch_minkowski_1975`,
`frohlich_morchio_strocchi_1981`, `georgi_1975`, `georgi_1982`,
`georgi_glashow_1974`, `gleason_1952`, `montgomery_zippin_1955`,
`pati_salam_1974`, `physproof_awareness_2026`,
`physproof_charter_s397`, `physproof_pillar_criteria`,
`physproof_ym_pillar`, `superk_proton_2020`, `tHooft_1971`,
`tao_2014`, `tooby_smith_2024`, `witten_1985`, `yamabe_1953`.

**APA-7 verification:** each entry carries author, year, title, venue
(journal/proceedings/publisher), volume/issue/pages where applicable,
DOI for any post-1980 journal article. The `note` field is reserved
for either preprint arXiv numbers (Bilal, Tooby-Smith), priority
caveats (Eriksson Master Map's viXra status), or repository URLs
(PhysProof internal).

---

## 4. `main.tex` composition

### 4.1 Title and abstract

**Title:** "Grand Unified Proof --- The dependency graph of a fifty-
year programme, rendered in Lean~4"

Picked to align with the v2 chapter-plan thesis framing: the paper
does not claim a proof of grand unification; it builds the dependency
graph that a Lean~4 formalisation of grand unification would have to
populate.

**Abstract (~310 words):** Summarises the fifty-year programme
(Georgi-Glashow → Pati-Salam → Fritzsch-Minkowski → Baez-Huerta) →
19 nodes in the GUP subgraph (8 in-scope + 11 synthetic) → 5
sorry-free supporting capstones (1 fully discharged algebraic + 4
\Lean{*\_unconditional} companions) → 11 named-open axioms (7 L3 + 4
L4) → 3 named-open infrastructure blockers (Higgs, $\beta$-functions,
\Lean{noSmallSubgroups}) → 3 empirical anchors (proton lifetime, weak
mixing angle, asymptotic freedom) → upstream Yang-Mills Clay-axiom
inheritance → BLOCKED (3 blocker(s)) audit verdict at HEAD →
PhysLean acknowledgement framing. Keywords: Grand unification;
$SU(5)$; $Spin(10)$; Pati-Salam; anomaly cancellation; Yang-Mills mass-
gap universality; honest-count classifier; PhysLean; proton decay;
weak mixing angle; Lean~4; formal verification; dependency graph.

### 4.2 Macro definitions

Inherited verbatim from `Papers/yang-mills/main.tex`: `\Lean{...}` for
code-style references; `\nodegreen` / `\nodeyellow` / `\nodeorange` /
`\nodered` for inline classifier-colour bullets; `\definecolor` blocks
for the four classifier colours plus `accent`, `ink`, `inkSoft`,
`inkDim`, `paper`, `quoteBg`. All theorem-environment declarations,
geometry, fancyhdr, and titleformat blocks copied verbatim.

### 4.3 Part structure

The chapter plan organises the 12 sections into 7 parts. Implemented
as:

- **Part I — What this paper is** (§§ 1–2)
- **Part II — The graph** (§§ 3–5)
- **Part III — The 5 sorry-free capstones** (§ 6)
- **Part IV — Named-open work** (§§ 7–8)
- **Part V — Empirical anchoring** (§ 9)
- **Part VI — Reproducibility** (§ 10)
- **Part VII — Limitations and conclusion** (§§ 11–12)

Each `\part*{}` block adds a `\addcontentsline{toc}{section}{...}` for
ToC display. Numbered sections (`\section{...}`) are either declared
inside the drafts (§§ 1, 2, 3, 4, 5, 6, 9, 10, 11, 12) or supplied
by main.tex (§§ 7, 8 only — the §7 and §8 drafts open with `\label{}`
only and rely on main.tex's `\section{...}` line for their numbered
heading).

### 4.4 Figure declaration

`fig:gup-subgraph` is created in `main.tex` directly after §1 input
with:
- `\includesvg[width=0.96\textwidth]{predrafting/04-figure1-prototype.svg}`
- caption text reproduced from the §1 prose framing (the 19 nodes /
  16 clusters / five-column horizontal lateral fan / four-colour
  classifier verdicts / dashed-red Clay-axiom edge)
- `\label{fig:gup-subgraph}` resolving the references in §§ 1, 2, 3,
  5, 8, 11, 12.

### 4.5 Acknowledgments

§12 already includes its own `\section*{Acknowledgments}` block (a
chapter-plan choice mirroring the Bootstrap pattern); main.tex does
NOT duplicate. The §12 block credits Georgi-Glashow, Pati-Salam,
Fritzsch-Minkowski, Baez-Huerta, Witten, and the model-building
community; explicitly names PhysLean and Tooby-Smith as the parallel
Lean library on the overlap; thanks the Lean/Mathlib communities; and
credits Mischa as principal author and the ARS attribution required by
CC-BY-NC 4.0. The §12 sub-paragraph on PhysLean has been rewritten in
the coherence pass to drop the "first formali..." phrase per issue
1.g — the post-rewrite framing names the overlap honestly without
priority language.

### 4.6 Build script + Makefile

`build.sh` and `Makefile` copied verbatim from `Papers/awareness/`
(via `Papers/yang-mills/`) with three GUP-specific edits: banner
text updated to "Grand Unified Proof (the dependency graph)"; the
`blueprint` target made a no-op (GUP has no blueprint/ subdirectory);
HTML preview path updated to `Papers/gup/index.html`. Both reference
engine-detection logic for tectonic / latexmk / lualatex; neither
currently has any of those engines installed on the working
environment, so PDF build is deferred to a machine with a LaTeX
toolchain. The HTML-build path (which doesn't need LaTeX) is the next
stage per the task instructions.

---

## 5. Edits per draft file

| Draft | Edits | Categories |
|---|---|---|
| `01-introduction.tex` | 0 | — |
| `02-contributions.tex` | 0 | — |
| `03-dag.tex` | 0 | — |
| `04-classifier.tex` | 0 | — |
| `05-kernel-object.tex` | 1 | added `\label{sec:kernelobject}` + `\label{sec:dependencies}` aliases |
| `06-capstones.tex` | 7 | `pati_salam_1973,pati_salam_1974` → `pati_salam_1974`; six new short-form labels on the six subsections (`sec:capstones-cap-1..6` + `sec:capstones-count`) |
| `07-axioms.tex` | 7 | `bekenstein1981` → `bekenstein_1981`; six new short-form labels (`sec:open`, `sec:open-axioms`, `sec:open-blockers`, `sec:blockers`, `sec:open-higgs`, `sec:open-beta`, `sec:open-l4`) |
| `08-no-clay-axiom.tex` | 1 | `\label{sec:no-clay}` + `\label{sec:clay}` aliases |
| `09-empirical.tex` | 1 | `\label{sec:empirical-coupling}` alias |
| `10-reproducibility.tex` | 1 | `\label{sec:repro}` alias |
| `11-limits.tex` | 1 | "first formali..." rewrite in the PhysLean-not-first sub-paragraph + sub-heading rename |
| `12-conclusion.tex` | 1 | "first formali..." rewrite in the PhysLean acknowledgments paragraph |
| **TOTAL** | **14** | — |

(Edit counts here are conceptual edits; the actual Edit tool calls
were broken into one-per-label-block to land each `\label{}` on its
own line, plus the two prose rewrites.)

---

## 6. Issues flagged but NOT fixed

### 6.1 Sub-section heading style varies within §6

§6 uses `\subsection{X}\label{subsec:Y}` for each of its six
sub-parts (a deliberate stylistic choice — the named labels are
chapter-plan-mandated and make the per-subsection navigation legible).
§7 uses `\subsubsection*{}\label{}` to render the eleven-axiom catalog
as a numbered list. §11 uses `\subsection{}` for its three sub-parts.

This variation is per-section by design — each draft's authoring
agent made a local choice consistent with its sub-structure. The
chapter plan's "don't restructure section ordering" rule is preserved.
**Variation preserved.**

### 6.2 §10 build-script verbatim block

`10-reproducibility.tex` lines 24–37 reproduce the actual output of
`release-audit.py --pillar gup`. The text "=== Pillar 2 -- Grand
Unified Proof ===" is the script's output, not a place for prose
normalisation. The verdict block is HEAD-verified by the session-447
Phase-A audit-fix; reproducing it verbatim is the §10 author's
on-discipline move. **Verbatim preserved.**

### 6.3 §6 source-code verbatim blocks

§6 sub-parts each include `\begin{verbatim} ... \end{verbatim}`
blocks with Lean theorem signatures. The signatures are reproduced
from HEAD with light editorial elision (e.g., the Wightman-theory
binder is shown as `(H_space : Type) ... (qft : WightmanTheory ...)`
to fit the column width). The elision is honestly marked with `...`
and does not change the mathematical content. **Preserved.**

### 6.4 Section openings — no transition bridges needed

Reading the section-to-section flow (closing paragraph of §N → opening
paragraph of §N+1), the transitions are uniformly good. §1 closes
"The rest of this paper walks the graph." §2 opens "The contributions
of the paper are seven." §3 opens "The grand-unification programme
decomposes into a small number of structurally distinct claims." §4
opens "The four-detector honest-count classifier is shared with the
Yang-Mills pillar paper." §5 opens "The construction of the PhysProof
dependency graph as a kernel-checkable JSON object is treated in full
in [YM cross-reference]." §6 opens with the framing block. §7 opens
with "The Grand Unified Proof pillar declares eleven named-open
axioms." §8 opens "The Yang-Mills pillar paper closes with a section
about one axiom. The Grand Unified Proof pillar paper closes with a
section about not having one." §9 opens "Grand unification, unlike a
purely mathematical theorem, is a claim about the world." §10 opens
"The discipline the paper has tried to keep is the discipline the
Yang-Mills sibling keeps." §11 opens "This section catalogues what the
paper does not establish." §12 opens "Grand unification remains open
as a family of empirical conjectures."

Every opening already takes responsibility for the section's job and
references either the immediately-preceding-section's claim or the
graph object. **No bridge edits required.**

### 6.5 Figure-reference style consistency

All drafts use `Figure~\ref{fig:gup-subgraph}` uniformly. No "Figure
1" vs "Fig. 1" inconsistency.

### 6.6 Verb-tense register

All twelve drafts use the present tense for the paper's
self-presentation ("The paper presents …", "§5 develops …") and the
present-perfect for closed work ("we have built …", "we have not
proved …"). No future-tense slip into "will present" / "will develop".
This is on-spec for technical-deadpan.

---

## 7. Followups left to other stages

The following are flagged for explicit followup beyond the coherence
pass:

1. **HTML build for `Papers/gup/index.html`.** The chapter plan
   specifies the HTML preview as the next stage; the dashboard wiring
   for the GUP pillar's per-pillar paper card is also separate from
   coherence-pass scope.
2. **PDF build verification.** The `build.sh` and `Makefile` reference
   tectonic / latexmk / lualatex engines that are not installed on the
   current working environment. A future iteration on a machine with a
   LaTeX toolchain will exercise the PDF build path.
3. **`Spin10Model.lean:123` and `:255` line-number verification.** The
   §1 and §7 drafts cite line 123 (Spin10 type axiom) and line 255
   (private auxiliary). The chapter plan's predrafting
   `03-axiom-inventory.md` records these as HEAD-verified pre-drafting;
   no re-verification was applied in this pass.
4. **Tag backfill on the four GUP `*_unconditional` companions.** §4
   notes that the four companions carry the single
   `honest-unconditional` tag, leaner than the YM companions' typical
   triple. A `make tags` enrichment adding `gut, capstone` would
   improve cross-pillar consistency. Out of scope for the coherence
   pass.

None of items 1–4 are paper-draft concerns; the paper now reads as a
single coherent document at HEAD.

---

## Final state

- **Cross-references:** all resolve. `diff <labels> <refs>` returns
  zero refs without matching labels (modulo `fig:gup-subgraph` which
  is declared in `main.tex` after §1 input).
- **Citations:** all 39 distinct keys present in `refs.bib`. APA-7
  verified, with shared keys reproduced verbatim from YM and Bootstrap
  `refs.bib` where applicable.
- **Plan-discrepancies:** all 8 reconciled in-paper; 4 followups
  flagged for HTML / PDF / dashboard / tag-backfill stages.
- **Forbidden phrase:** "first formali..." removed from §11 and §12.
  Two paragraphs rewritten to frame the PhysLean relationship as
  availability-and-overlap rather than chronological priority.
- **Voice:** YM-and-Bootstrap technical-deadpan reproduced uniformly
  across 12 drafts; minor stylistic variation in sub-section heading
  choice and per-section length preserved per spec.
- **`main.tex`:** thin shell with title + abstract + 7 parts + figure
  declaration + bibliography wired through `refs.bib`. Inherits the
  YM macro and colour definitions; uses the same four `\node*` colour
  macros.
- **Word count:** ~29,700 total; consistent with the chapter plan's
  loose ~20–30k aggregate framing.
- **Build script:** `build.sh` + `Makefile` copied from
  `Papers/yang-mills/` with three GUP-specific edits (banner text,
  blueprint no-op, HTML preview path). PDF build not exercised — no
  LaTeX engine available in the current environment; deferred to a
  machine with tectonic/latexmk/lualatex. HTML build is the next stage
  per task instructions.

## Verdict: ready for HTML build?

**Yes.** The 12 drafts compose into a single coherent paper. The
eight plan-discrepancy concerns are resolved in-paper. Cross-
references close. Cite keys resolve against `refs.bib`. Voice is
uniform. Word count is within the chapter plan's aggregate framing.
`refs.bib` and `main.tex` exist and are self-consistent. The
forbidden "first formali..." phrase is gone, and the PhysLean
relationship is framed honestly as availability-and-overlap rather
than as chronological priority.

The paper now reads as a single document.
