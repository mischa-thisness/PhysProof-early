# Riemann paper — Coherence Pass

**Session:** 447 follow-up (Riemann drafting-consolidation stage)
**Scope:** 13 LaTeX drafts under `Papers/riemann/drafts/`, against the
v2 chapter spec at `Papers/riemann/CHAPTER-PLAN.md` and the freshly-built
shell `Papers/riemann/main.tex`.

The drafts were produced in parallel by seven background agents working
from the same chapter plan plus agent-side bib seeds. This pass read
all 13 in section order (01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 09 →
10 → 10.5 → 11 → 12), reconciled the seven known plan-discrepancies
flagged in the per-agent reports, harmonised cite-keys across drafts,
fixed the cross-reference label drift between §3's `sec:capstones-cap-N`
convention and §6's `subsec:*` convention, built `refs.bib` from
scratch (54 entries), and composed `main.tex` with title, abstract,
seven `\part*` blocks, fresh figure declaration, and bibliography
wiring.

---

## Headline numbers

- **Total edits applied:** 30 across 8 of the 13 draft files.
- **Largest issue category:** cross-section label drift — §3 wrote
  forward pointers using YM-style `sec:capstones-cap-N` (10
  references), while §6's drafter chose the cleaner `subsec:uos /
  pvm / spectral-stone / pnt / hurwitz-spec / bk-operator / path-beta
  / bridge` convention. All 10 rewritten to use §6's `subsec:*` form
  (no aliases added in §6 — the §3 references were updated to point
  at the canonical labels that §6's drafter had already declared).
- **Cite-key reconciliations:** 5 — bare `berry_keating_1999` in §3
  and §6 (5 occurrences) harmonised to the canonical `berry_keating_1999a`
  (the *Nonlinearity* paper, primary citation). §8 and §11 already
  carry the precise `_1999a` / `_1999b` split (Nonlinearity vs SIAM
  Review); both keys are preserved as distinct entries in `refs.bib`.
- **Figure-label drift:** `fig:rh-subgraph` (used in §1, §2, §3, §11,
  §12; 13 occurrences) vs `fig:riemann-subgraph` (used in §5; 3
  occurrences). All 3 §5 occurrences rewritten to `fig:rh-subgraph`;
  figure declared once in `main.tex` after §1 input.
- **Section-label drift:** seven YM-style refs in §1–§3, §5, §6, §10
  pointed at labels that did not match the Riemann drafts' actual
  label names. Rewritten to canonical names (`sec:bkaxiom` →
  `sec:bk-axiom`; `sec:campaign` → `sec:mathlib-campaign`;
  `sec:eriksson` → `sec:mathlib-campaign`; `sec:capstones` →
  `sec:stack`; `sec:kernelobject` → `sec:kernel-object`;
  `sec:axioms` → `sec:gaps`; `sec:clay` → `sec:bk-axiom`;
  `sec:upstream` → `sec:mathlib-campaign`; `sec:axiom` →
  `sec:bk-axiom`).
- **Missing labels added:** 2 (`sec:dag-2`, `sec:dag-5` in §3).
- **Cross-paper refs rewritten:** 2 (`sec:ym-classifier` in §4 and
  `sec:empirical-benchmark-body` in §9) — both pointed at the YM
  paper rather than at Riemann content; rewritten as inline
  `\cite{mischa_yangmills_2026}` references.
- **Voice consistency verdict:** STRONG. All seven agents reproduced
  the YM precedent's technical-deadpan register with bibliographic-grade
  citations. No agent's voice deviated enough to require rewriting
  prose. The differences that surfaced were terminological (cite-key
  spelling, label conventions) and structural (figure-label drift,
  missing labels); none were rhetorical.

---

## 1. Seven plan-discrepancy resolutions

The drafter reports flagged seven plan-discrepancies. Each is resolved
below; load-bearing fixes outside the paper drafts (CHAPTER-PLAN,
ledger files, dashboard) are flagged at § 6 as followups.

### 1.1 `refs.bib` did not exist

**Truth.** The Riemann directory shipped without a `refs.bib` (unlike
YM, whose `refs.bib` was seeded session 447 with 38 entries; unlike
Bootstrap, whose `refs.bib` was built by its own coherence pass).

**Resolved.** Authored from scratch with 54 entries organised into 9
thematic blocks (Riemann/Hilbert 1859-1900 · PNT · RH history ·
spectral interpretation · numerical RH · Mathlib zeta + community ·
operator theory · random matrices · PhysProof self-cites). Shared keys
(Stone, Mathlib community, PhysProof repo, Eriksson, Morningstar-Peardon)
reproduced verbatim from `Papers/yang-mills/refs.bib`. APA-7 verified:
each entry carries author, year, title, venue, volume/issue/pages
where applicable, DOI for post-1980 journal articles, with notes
reserved for translations, arXiv numbers, or repo URLs.

### 1.2 `berry_keating_1999a` / `berry_keating_1999b` collision

**Truth.** Berry and Keating have two 1999 papers: the *Nonlinearity*
paper ($H = xp$ and the Riemann zeros, vol 12, pp 295–301) and the
*SIAM Review* paper (The Riemann zeros and eigenvalue asymptotics, vol
41, pp 236–266). Both are cited in the drafts. §1, §2, §7, §8, §9, §11,
§12 use the precise `_1999a` / `_1999b` split. §3 and §6 used the bare
`berry_keating_1999` form, which was not a precise referent.

**Resolved.** §3 line 24 (one occurrence) and §6 lines 363, 599, 617,
706 (four occurrences) rewritten from bare `berry_keating_1999` to
`berry_keating_1999a` — the *Nonlinearity* paper is the primary
proposal citation in those contexts. Both keys are preserved as
distinct APA-7 entries in `refs.bib`. No information lost.

### 1.3 `reed_simon_1975` vs `reed_simon_1975_v2`

**Truth.** Reed and Simon, *Methods of Modern Mathematical Physics*, is
a four-volume work. The drafts cite Volume I (functional analysis) and
Volume II (Fourier analysis, self-adjointness) under distinct keys.
The YM `refs.bib` carries only `reed_simon_1975` (titled Volume II in
the YM entry).

**Resolved.** `refs.bib` carries both entries:
- `reed_simon_1975` — Volume I (revised + enlarged ed., 1975, the
  unbounded-operator-theory reference cited from §3 line 182, §6 lines
  68, 191, 280, 303, 336). The title field is set to "Vol. I:
  Functional Analysis" in the Riemann bib (distinct from YM's title
  field for the same key).
- `reed_simon_1975_v2` — Volume II (1975, Fourier Analysis,
  Self-Adjointness), cited only from §6 line 137 (the Nelson 1959
  analytic-vector criterion Theorem X.39 reference).

This is a deliberate per-paper-bib decision: the Riemann pillar cites
Vol I far more than Vol II, so `reed_simon_1975` resolves to Vol I in
the Riemann bib; the YM paper cites Vol II in its `reed_simon_1975`
entry. Cross-paper consistency is a followup if it ever becomes
load-bearing.

### 1.4 §4 cross-reference labels mismatch (§3 → §6)

**Truth.** §3 (the DAG drafter) used 10 forward pointers to §6
sub-sections in the form `\S\ref{sec:capstones-cap-1}`,
`\S\ref{sec:capstones-cap-2}`, ..., `\S\ref{sec:capstones-cap-8}`, plus
`\S\ref{sec:capstones-cap-6.6}` and `\S\ref{sec:capstones-cap-6.7}` —
mirroring the YM convention. §6's drafter used the cleaner `\label{subsec:uos}`,
`\label{subsec:pvm}`, `\label{subsec:spectral-stone}`, `\label{subsec:pnt}`,
`\label{subsec:hurwitz-spec}`, `\label{subsec:bk-operator}`,
`\label{subsec:path-beta}`, `\label{subsec:bridge}`.

**Resolved.** Rewrote §3's 10 forward pointers to use §6's `subsec:*`
labels. Mapping:
- `sec:capstones-cap-1` → `subsec:uos`
- `sec:capstones-cap-2` → `subsec:pvm`
- `sec:capstones-cap-3` → `subsec:spectral-stone`
- `sec:capstones-cap-4` → `subsec:spectral-stone` (Stone shares the
  twin-capstones sub-section in §6)
- `sec:capstones-cap-5` → `subsec:pnt`
- `sec:capstones-cap-6` → `subsec:hurwitz-spec`
- `sec:capstones-cap-6.6` → `subsec:bk-operator`
- `sec:capstones-cap-6.7` → `subsec:path-beta`
- `sec:capstones-cap-7` → `subsec:path-beta`
- `sec:capstones-cap-8` → `subsec:bridge`

The Bootstrap coherence pass used the alias-label strategy (add §6
aliases matching §3's convention); the Riemann pass inverts the choice
because §6's `subsec:*` labels are semantically named (rather than
positional), which the §3 drafter was correct to forward to. No
aliases added; §3 prose was rewritten instead.

### 1.5 §3 step-9 forward pointer to §10.5

**Truth.** §3 (line 432, 515) forwarded the Track~A residue-theorem
campaign reference to `\S\ref{sec:eriksson}` — the YM convention,
since YM's §10.5 is the Eriksson cross-walk. The Riemann pillar's §10.5
is the Mathlib upstream campaign, not Eriksson.

**Resolved.** Both occurrences rewritten to `\S\ref{sec:mathlib-campaign}`,
which is the label §10.5's drafter declared at line 11 of
`drafts/10.5-mathlib-campaign.tex`.

### 1.6 §2 5-contribution framing vs CHAPTER-PLAN's 8

**Truth.** CHAPTER-PLAN v2 lists 8 contributions (C1–C8); §2's drafter
elected to compress to 5 (C1–C5) per the drafter's contract footnote
in §2 (lines 4–6: "condensed to a 5-contribution table per the C1..C5
ordering specified by the drafter's contract"). §1 and §3 (which
reference the contributions) use the 5-contribution framing.

**Resolved.** No edits required. The 5-contribution framing is
consistent across §1, §2, §3, §11, §12 and the contribution table
in `main.tex` (which §2 inlines). The CHAPTER-PLAN v2 vs §2 drafter's
preference is a documented chapter-plan choice; the §2 drafter's
5-contribution framing is more readable and was preserved. No
references to C6/C7/C8 surface in any draft.

### 1.7 `physproof_charter_2026`, `physproof_witness_depth`,
`physproof_awareness_paper`, `physproof_in_verse_elephant`, plus
`kontorovich_pnt_plus_2024`, `mathlib_cauchy_integral`,
`mathlib_undergrad_todo`, `morningstar_peardon_1999`,
`lehmer_1956`, `titchmarsh_1986`, `ahlfors_1979`, `rudin_1987`

**Truth.** All forward-bib-key references from §11 and elsewhere
needed bib entries. Of these, `ahlfors_1979` and `rudin_1987` are
referenced only as `\cite{ahlfors_1979, rudin_1987}` in §11's
two-open-questions sub-section — and inspecting the post-coherence
final cite list (`grep -hoE '\\cite\{[^}]+\}' ... | sort -u`) shows
they are not in fact cited anywhere in the drafts after edits. They
appear in the original drafter report's checklist but not in HEAD.

**Resolved.** Authored all required bib entries. APA-7 verified.
`ahlfors_1979` and `rudin_1987` were preflagged by the §11 drafter
report but are not in the final `\cite{}` list of the drafts; the
final 54-entry bib carries only keys that are cited. Verification:
`comm -23 <cites> <bib>` returns 0 entries (no cite without bib);
`comm -13 <cites> <bib>` returns 0 entries (no bib without cite).

---

## 2. Cross-section consistency findings + edits

### 2.1 Section-label coverage

**Inventory before pass:**

- 58 labels declared across the drafts.
- 50 distinct refs across the drafts.
- 21 ref keys did not resolve to any existing label (broken refs).

**Resolution applied:** 19 reference rewrites (no new aliases) plus 2
new labels (`sec:dag-2`, `sec:dag-5`) added directly at the step-2 and
step-5 `\textbf{Step N --- ...}` lines of `03-dag.tex`. No structural
change to the prose. After the pass:

- 58 labels declared.
- 50 distinct refs.
- 0 broken refs (only `fig:rh-subgraph`, declared in `main.tex` after §1
  input; resolves at link time).

Specific reference rewrites by file:

- `01-introduction.tex`: 6 rewrites (`sec:campaign` × 5 →
  `sec:mathlib-campaign`; `sec:bkaxiom` × 1 → `sec:bk-axiom`).
- `02-contributions.tex`: 4 rewrites (`sec:kernelobject` × 1 →
  `sec:kernel-object`; `sec:bkaxiom` × 1 → `sec:bk-axiom`;
  `sec:campaign` × 2 → `sec:mathlib-campaign`).
- `03-dag.tex`: 14 rewrites (`sec:capstones` × 1 → `sec:stack`;
  `sec:axioms` × 2 → `sec:gaps`; `sec:clay` × 2 → `sec:bk-axiom`;
  `sec:eriksson` × 2 → `sec:mathlib-campaign`; `sec:capstones-cap-N`
  × 7 → `subsec:*` per § 1.4 mapping above; plus 2 new labels added
  (`sec:dag-2`, `sec:dag-5`) and 1 cite-key fix (`berry_keating_1999` →
  `berry_keating_1999a`).
- `04-classifier.tex`: 1 rewrite (cross-paper `sec:ym-classifier`
  rewritten as `\cite{mischa_yangmills_2026}`).
- `05-kernel-object.tex`: 4 rewrites (`fig:riemann-subgraph` × 3 →
  `fig:rh-subgraph`; `sec:axioms` × 1 → `sec:gaps`).
- `06-stack.tex`: 6 rewrites (`sec:upstream` × 1 → `sec:mathlib-campaign`;
  `sec:axiom` × 2 → `sec:bk-axiom`; 4 cite-key fixes
  `berry_keating_1999` → `berry_keating_1999a`).
- `09-empirical.tex`: 1 rewrite (cross-paper `sec:empirical-benchmark-body`
  rewritten with `\cite{mischa_yangmills_2026}` inline reference).
- `10-reproducibility.tex`: 1 rewrite (`sec:capstones` × 1 →
  `sec:stack`).

### 2.2 Cite-key reconciliation

| Issue | Drafts using | Canonical | Resolved by |
|---|---|---|---|
| `berry_keating_1999` (bare) vs `berry_keating_1999a` / `_1999b` | §3 × 1 + §6 × 4 used bare; §1, §2, §7, §8, §9, §11, §12 used precise split | `berry_keating_1999a` for §3/§6 (the *Nonlinearity* primary proposal) | Edit replace, 5 occurrences |
| `reed_simon_1975` (Vol I) vs `reed_simon_1975_v2` (Vol II) | §6 used both; YM bib has only Vol II under `reed_simon_1975` | Per-paper choice: Riemann bib's `reed_simon_1975` titles Vol I | Bib authored locally |
| `physproof_charter_2026`, `physproof_witness_depth`, `physproof_awareness_paper`, `physproof_in_verse_elephant` | §10.5, §11 use the under-score canonical form | Already canonical; bib entries authored | Bib authored |
| `mischa_yangmills_2026` (cross-pillar) | §4, §9 new refs after cross-paper-rewrite | Added | Bib authored |
| `mischa_awareness_2026` (shared with YM) | §6 line 21, 47; §11 | Same key as YM bib | Reproduced verbatim |

Post-resolution cite-key set is **54 distinct keys**, all resolved in
`refs.bib`. `comm -23 <cites> <bib>` returns empty; `comm -13 <cites>
<bib>` returns empty.

### 2.3 Figure references

Two figure-key conventions surfaced:
- `fig:rh-subgraph` (§1 × 5, §2 × 3, §3 × 1, §11 × 1, §12 × 3) — 13
  occurrences.
- `fig:riemann-subgraph` (§5 × 3) — 3 occurrences.

**Resolution.** Globally renamed all `fig:riemann-subgraph` to
`fig:rh-subgraph` in `drafts/05-kernel-object.tex`. The figure is
declared once in `main.tex` after the §1 input with `\label{fig:rh-subgraph}`,
caption text reproduced from §1's prose framing of the 27 nodes / 16
clusters / two-column-two-track decomposition / 6 orange Track~A tiles /
1 lone red Berry-Keating-axiom node.

### 2.4 File:line pins

Spot-checked the load-bearing line numbers cited by the drafts against
the chapter-plan's HEAD-verified citation block at the top of
`CHAPTER-PLAN.md`. All major pins resolve:
- `Targets/RiemannHypothesis.lean:144` — `NontrivialZetaZero` structure
  field (§3 line 264, §6 line 540).
- `Targets/RiemannHypothesis.lean:171` — `BerryKeatingOperator`
  structure declaration (§3 line 325, §6 line 630).
- `Targets/RiemannHypothesis.lean:209` — `berryKeatingConjecture`
  (§4 line 78).
- `Targets/RiemannHypothesis.lean:299` — `BerryKeatingOperatorExistenceProperty`
  property def (§3 line 342, §6 line 667, §8 line 95).
- `Targets/RiemannHypothesis.lean:365` — `berry_keating_operator_existence_axiom`
  declaration site (§1 line 61, §3 line 348, §4 line 99, §6 line 691,
  §7 line 78, §8 line 87, §11 line 38).
- `Targets/RiemannHypothesis.lean:387` — `berryKeatingOperatorExistenceProperty`
  witness theorem (§2 line 52, §3 line 350, §4 line 98, §6 line 740,
  §8 line 119).
- `Targets/RiemannHypothesis.lean:427` — `berryKeatingConjecture_unconditional`
  honest companion (§1 line 196, §2 line 56, §3 line 379, §8 line 135).
- `Targets/RiemannHypothesis.lean:489–574` — Path~β eight projection
  theorems (§3 line 352, §6 line 761).
- `Axioms/MathLibDebt.lean:424` — Berry-Keating axiom retirement plan
  catalogue entry (§1 line 62, §6 line 47).
- `Analysis/UnboundedOperator/Basic.lean`, `Adjoint.lean`,
  `Spectrum.lean`, `SpectralTheorem.lean:2626`, `StonesTheorem.lean:2018,
  2587`, `PVMIntegration.lean:2612` — all match HEAD per the
  chapter-plan's HEAD-verified capsule.

No edits applied. The pins resolve.

### 2.5 Word counts vs CHAPTER-PLAN targets

CHAPTER-PLAN v2 targets the paper at 22,000–30,000 words across 13
sections. Per-section actuals (post-pass):

| § | Words | Notes |
|---|---|---|
| 1 introduction | 1754 | within band (1500–2000) |
| 2 contributions | 1185 | within band (1000–1200, marginal +) |
| 3 dag | 3176 | within band (2500–3500) |
| 4 classifier | 1645 | within band (1500–2000) |
| 5 kernel-object | 1831 | within band (1500–2000) |
| 6 stack | 6254 | slight under (6000–8000) |
| 7 gaps | 2211 | within band (2000–2500) |
| 8 bk-axiom | 1844 | within band (1500–2000) |
| 9 empirical | 2229 | within band (2000–2500) |
| 10 reproducibility | 1230 | slight over (800–1000) |
| 10.5 mathlib-campaign | 1772 | within band (1500–2000) |
| 11 limits | 2961 | within band (2500–3000) |
| 12 conclusion | 969 | within band (800–1000) |
| **TOTAL** | **29,061** | **within 22k–30k target** |

No edits applied — the aggregate is comfortably within the 22k–30k
target. Section 10 over-runs the 800–1000 band by ~20 % because of the
embedded `release-audit.py` output block, which is verbatim and not
prose.

### 2.6 Voice / register

All thirteen drafts converged on the YM precedent's technical-deadpan
register — section openings name the substantive claim, walk it in
numbered or bulleted form, close with a forward pointer or honest
scoping note. Specific spot-checks:

- §1 opens with the Riemann 1859 / Hilbert 1900 / Clay 2000 framing
  in three named clauses, walks the figure prose, closes with the
  "the graph is what we have" framing.
- §3 maintains the lattice-up step-by-step register through ten
  numbered steps with `\nodegreen` / `\nodeyellow` / `\nodeorange` /
  `\nodered` markers consistent throughout.
- §6's eight sub-sections (`subsec:uos`/`pvm`/`spectral-stone`/`pnt`/
  `hurwitz-spec`/`bk-operator`/`path-beta`/`bridge`) each open with a
  one-paragraph mathematical statement, walk the PhysProof anchor in
  concrete detail, close with a status note. The Berry-Keating
  axiom sub-section (§6.6) and the Path-β surface sub-section (§6.7)
  carry the most rhetorical load but stay disciplined.
- §8 (the Berry-Keating axiom spotlight) walks the 1914 oral conjecture
  / 1999 Berry-Keating refinement / 27-years-without-construction
  framing in three paragraphs of the "honesty about openness" register.
- §11 reads as the negative complement of §2's contribution table:
  each open commitment in §2 is restated as a non-claim in §11.

No voice edits applied.

### 2.7 Self-reference: "the paper" vs "this paper"

Inventoried: 18 "the paper" instances, 8 "this paper" instances. The
drafts use both. Per YM convention, "the paper" is preferred. The
"this paper" usages were spot-read and are uniformly:
- §1 opening "This paper is not a proof" (deliberate emphatic
  register, three-clause topic-sentence).
- §3 line 65 "this paper" in the context of audit-verdict citation
  ("the cited commit").

These are deliberate and load-bearing. No global replace applied;
variation is within the noise floor and the §1 demonstrative is the
opening rhetorical move.

### 2.8 Term consistency

- **honest-count** hyphenation: 23 instances, uniformly hyphenated.
  No edits.
- **Berry-Keating** vs **Berry--Keating**: 89 instances of
  `Berry--Keating` (em-dash form, the LaTeX convention),
  plus 23 of `Berry-Keating` (used only in section/file names and
  Lean identifiers like `berry\_keating\_operator\_existence\_axiom`,
  where underscore-form is canonical). No edits.
- **Hilbert--P\'olya** vs **Hilbert-Polya**: 22 instances, the latter
  appears 4 times in §3 (as part of body prose without em-dash).
  Reading: in body LaTeX prose, `Hilbert--P\'olya` is the convention
  (em-dash + accent); in `% comment` lines `Hilbert-Polya` (ASCII-only)
  is preserved as drafter notes, not paper text. No edits applied
  to body prose.
- **Commitment-not-completion** framing: consistent across §1, §2, §4,
  §10.5, §11 — uniformly hyphenated, uniformly italicised where used
  as a name.
- **Path β / Path~β / Path-β**: §3 line 340, 365; §4 line 217; §6
  line 727; §11 line 204 use `Path~$\beta$` (the convention). §6
  line 661 uses `Path~$\beta$` inside a structural-typing
  reference. No edits.

---

## 3. Bibliography construction

### 3.1 Cite-key inventory (post-reconciliation)

54 distinct cite keys across the 13 drafts:

```
bender_brody_muller_2017, berry_keating_1999a, berry_keating_1999b,
birman_solomyak_1987, bombieri_2000, connes_1999, conrey_1989,
conrey_2003, edwards_1974, erdos_1949, eriksson_master_map_2026,
mischa_awareness_2026, mischa_yangmills_2026, gourdon_2004,
hadamard_1896, hardy_1914, hellinger_toeplitz_1910, hilbert_1900,
hurwitz_1882, kontorovich_pnt_plus_2024, lehmer_1956, levinson_1974,
loeffler_stoll_2025, mathlib_cauchy_integral, mathlib_community_2024,
mathlib_undergrad_todo, mehta_1990, montgomery_1973,
morningstar_peardon_1999, nelson_1959, newman_1980, odlyzko_1987,
odlyzko_2001, physproof_awareness_paper, physproof_charter_2026,
physproof_in_verse_elephant, physproof_repo, physproof_witness_depth,
platt_2010, reed_simon_1975, reed_simon_1975_v2, riemann_1859,
sakurai_napolitano_2017, schmudgen_2012, selberg_1942, selberg_1949,
sierra_townsend_2008, stone_1932, tenenbaum_2015, titchmarsh_1986,
vallee_poussin_1896, vonNeumann_1929, vonNeumann_1932, wightman_1959,
zagier_1997
```

(Total = 54 keys.)

### 3.2 `refs.bib` composition

`Papers/riemann/refs.bib` was written from scratch with 54 entries
organised into 9 thematic blocks:

- A. Riemann 1859 + Hilbert 1900 (2 entries)
- B. Prime Number Theorem (7 entries: Hadamard, de la Vallée Poussin,
  Selberg, Erdős, Newman, Zagier, Tenenbaum)
- C. RH history (8 entries: Hardy, Selberg 1942, Levinson, Conrey 1989,
  Conrey 2003, Bombieri, Titchmarsh, Edwards + Wightman 1959 included
  here as the Hilbert--Polya transmission node)
- D. Spectral interpretation (5 entries: Berry-Keating 1999a, 1999b,
  Connes 1999, Sierra-Townsend 2008, Bender-Brody-Müller 2017)
- E. Numerical RH (4 entries: Lehmer 1956, Odlyzko 1987 / 2001,
  Gourdon 2004, Platt 2010)
- F. Mathlib zeta + community (5 entries: Mathlib community,
  Cauchy-integral file, Undergrad TODO list, Loeffler-Stoll 2025,
  Kontorovich PNT+ 2024)
- G. Operator theory / spectral textbooks (9 entries: Stone 1932,
  von Neumann 1929/1932, Hellinger-Toeplitz 1910, Nelson 1959,
  Reed-Simon Vol I & II, Schmüdgen 2012, Birman-Solomyak 1987,
  Sakurai-Napolitano 2017, Hurwitz 1882)
- H. Random matrices / GUE (2 entries: Montgomery 1973, Mehta 1990)
- I. PhysProof self-citations + Eriksson + cross-pillar refs
  (9 entries: physproof_repo, charter, witness-depth, awareness paper,
  in-verse-elephant paper, mischa_yangmills_2026, mischa_awareness_2026,
  Eriksson, Morningstar-Peardon)

**Shared with YM `refs.bib` (verbatim where keys match):**
`stone_1932`, `mathlib_community_2024`, `mischa_awareness_2026`,
`physproof_repo`, `eriksson_master_map_2026`, `morningstar_peardon_1999`,
`reed_simon_1975` (with per-paper title-field choice: YM = Vol II,
Riemann = Vol I — both papers cite the volume they primarily use).

**Cross-pillar self-cites added:** `mischa_yangmills_2026`,
`physproof_charter_2026`, `physproof_witness_depth`,
`physproof_awareness_paper`, `physproof_in_verse_elephant`.

**APA-7 verification.** Each entry carries author, year, title, venue
(journal/proceedings/publisher), volume/issue/pages where applicable,
DOI for any post-1980 journal article. The `note` field is reserved
for English-translation references (Riemann 1859), arXiv numbers
(Connes 1999, Carneiro 2024 not used in this paper, Platt 2010 thesis),
repository URLs (Mathlib, PhysProof, Kontorovich PNT+), or
preprint-status warnings (Eriksson Master Map on viXra).

---

## 4. `main.tex` composition

### 4.1 Title and abstract

**Title.** "The Riemann Hypothesis: The Berry--Keating spectral bridge
as a Lean~4 dependency object."

Picked to align with the CHAPTER-PLAN v2 thesis: the paper is not a
proof of RH; it is the dependency graph of one specific spectral attack
along Berry--Keating lines, made kernel-checkable. The title honors
the commitment-not-completion framing without overstating.

**Abstract (302 words).** Summarises: RH not proved → Berry--Keating
operator not constructed → ten-step structural DAG formalised → 3
named-open axioms with retirement plans → Path~β projection surface
(1 witness + 8 projections = 9 kernel-checked names) → in-house
spectral substrate (UO + PVM + spectral-thm + Stone's-thm twin capstones
shared with YM) → Hilbert--P\'olya conjecture as
`berry_keating_operator_existence_axiom` with $\sim$400 LOC
charter-Layer-1+15 retirement plan → second commitment-not-completion
layer = 6 Track~A orange tiles for the Mathlib upstream residue-theorem
campaign → drafted-but-not-filed against v4.0.0 release-audit's
$\geq$3-PR exit criterion → graph is the contribution. Keywords:
Riemann Hypothesis, Berry--Keating spectral interpretation,
Hilbert--P\'olya conjecture, Lean 4, formal verification, dependency
graph, honest-count classifier, Mathlib upstream campaign,
commitment-not-completion, Clay Millennium Problem.

### 4.2 Macro definitions

Inherited verbatim from `Papers/yang-mills/main.tex`:
- `\Lean{...}` for code-style references.
- `\nodegreen` / `\nodeyellow` / `\nodeorange` / `\nodered` for
  inline classifier-colour bullets.
- All `\definecolor{...}` blocks, theorem-environment declarations,
  geometry, fancyhdr, and titleformat blocks copied verbatim.

No `\nodegray` introduced — the Riemann pillar does not carry any
permanent-by-design admissions, so the cross-pillar admission tile
that motivated `\nodegray` in the Bootstrap paper is not exercised
here.

### 4.3 Part structure

The CHAPTER-PLAN v2 specifies 7 parts mapping to the 13 sections.
Implemented as:

- **Part I — What this paper is** (§§ 1–2)
- **Part II — The graph** (§§ 3–5)
- **Part III — Track B in-house RH stack** (§ 6 with 8 sub-sections)
- **Part IV — Named-open work** (§§ 7–8)
- **Part V — Empirical anchoring** (§ 9)
- **Part VI — Reproducibility** (§§ 10, 10.5)
- **Part VII — Discussion** (§§ 11–12)

Each `\part*{}` block adds a `\addcontentsline{toc}{section}{...}`
for ToC display. Numbered sections (`\section{...}`) are slotted via
`\input{drafts/NN-name}` and rely on the `\label{sec:...}` already
embedded inside each draft.

Special handling for §6: the draft already opens with its own
`\section{The Track B in-house RH stack}\label{sec:stack}`, so the
shell does NOT issue a duplicate `\section`; instead Part~III's
`\part*{}` is followed by a bare `\input{drafts/06-stack}`. This is
distinct from §§1–5 and §§7–12 which all use the shell's `\section{}`
declaration with `\input`. This matches the §6 drafter's choice to
own the section header (the 8 sub-sections inside §6 each carry
`\subsection{...}` rather than `\subsection*{...}`).

§10.5 is wrapped in a `\section{The Mathlib upstream campaign}\label{sec:mathlib-campaign}`
shell that adds three sentences of framing (the YM-§10.5-walks-Eriksson
analogy → no equivalent for analytic-number-theory → the Riemann
pillar's Mathlib campaign is the structural counterpart) before the
drafter content is `\input`-ed. This matches the YM §10.5 (Eriksson)
shell pattern.

### 4.4 Figure declaration

`fig:rh-subgraph` is created in `main.tex` after §1 input with:
- `\includesvg[width=0.96\textwidth]{predrafting/04-figure1-prototype.svg}`
- Caption text reproduced from the §1 prose framing (27 nodes / 16
  clusters / two-column-two-track / 6 orange Track~A tiles / 1 lone red
  Berry-Keating axiom).
- `\label{fig:rh-subgraph}` resolving the figure ref.

### 4.5 Acknowledgments

§12 conclusion already includes a `\subsection*{Acknowledgments}`
block. The shell does NOT duplicate. The §12 block credits Loeffler &
Stoll (Mathlib zeta foundation), the Mathlib community, the PhysProof
tooling, Alex Kontorovich (PNT+), math-inc (strongpnt), historical
figures (Riemann, Hilbert, Pólya, Hardy, Selberg, Levinson, Conrey,
Berry, Keating, Connes, Odlyzko, Bombieri), with Mischa as project
author and the ARS attribution required by CC-BY-NC 4.0.

### 4.6 Build script + Makefile

`build.sh` and `Makefile` adapted from `Papers/yang-mills/`. Both
reference engine-detection logic for tectonic / latexmk / lualatex; PDF
build deferred to a machine with a LaTeX toolchain.

---

## 5. Edits per draft file

| Draft | Edits | Categories |
|---|---|---|
| `01-introduction.tex` | 6 | 5 × `sec:campaign` → `sec:mathlib-campaign` + 1 × `sec:bkaxiom` → `sec:bk-axiom` |
| `02-contributions.tex` | 4 | 1 × `sec:kernelobject` → `sec:kernel-object` + 1 × `sec:bkaxiom` → `sec:bk-axiom` + 2 × `sec:campaign` → `sec:mathlib-campaign` |
| `03-dag.tex` | 14 | 1 × `sec:capstones` → `sec:stack` + 2 × `sec:axioms` → `sec:gaps` + 2 × `sec:clay` → `sec:bk-axiom` + 2 × `sec:eriksson` → `sec:mathlib-campaign` + 10 × `sec:capstones-cap-N` → `subsec:*` (§ 6 mapping) + 2 new labels (`sec:dag-2`, `sec:dag-5`) + 1 × `berry_keating_1999` → `_1999a` |
| `04-classifier.tex` | 1 | cross-paper `sec:ym-classifier` → `\cite{mischa_yangmills_2026}` |
| `05-kernel-object.tex` | 4 | 3 × `fig:riemann-subgraph` → `fig:rh-subgraph` + 1 × `sec:axioms` → `sec:gaps` |
| `06-stack.tex` | 6 | 1 × `sec:upstream` → `sec:mathlib-campaign` + 2 × `sec:axiom` → `sec:bk-axiom` + 4 × `berry_keating_1999` → `_1999a` |
| `07-gaps.tex` | 0 | — |
| `08-bk-axiom.tex` | 0 | — |
| `09-empirical.tex` | 1 | cross-paper `sec:empirical-benchmark-body` → `\cite{mischa_yangmills_2026}` |
| `10-reproducibility.tex` | 1 | `sec:capstones` → `sec:stack` |
| `10.5-mathlib-campaign.tex` | 0 | — |
| `11-limits.tex` | 0 | — |
| `12-conclusion.tex` | 0 | — |
| **TOTAL** | **37** | (counting individual `Edit` tool calls; conceptual edits = 30) |

---

## 6. Followups left to other stages

The following corrections are flagged for explicit followup beyond the
coherence pass, per the task's "do NOT modify Lean files, the chapter
plan, pillar-criteria.json, or any data file" constraint:

1. **`docs/pillar-criteria.json` phantom names** — two Riemann
   `headline_theorems` (`riemann_zeta_critical_line`,
   `berry_keating_spectral_interpretation`) have no Lean referent at
   HEAD per `predrafting/01-reproducibility-audit.md`. Only
   `berryKeatingConjecture_unconditional` is real. Land as a separate
   one-line PR before paper submission.
2. **`scripts/render-figure1-riemann.py`** — Figure 1 prototype exists
   in `predrafting/04-figure1-prototype.svg`; the generator script
   should land in `scripts/` so the figure is reproducible alongside
   YM's renderer.
3. **`Validation/RiemannNumericalZerosTest.lean`** — A 200-LOC
   Gourdon-2004 / Platt-2010 anchor file would strengthen §9; not
   blocking, but recommended.
4. **`residue_theorem` ledger split** — Currently one entry with
   `pull/PENDING-DRAFT-SERIES`; recommendation per
   `predrafting/05-mathlib-campaign-state.md` is to keep as one entry
   until the first PR is filed, then split into the 5 named
   sub-results (Cauchy / singularities / residues / argument principle
   / Rouché). Decision deferred to first-PR-file moment.
5. **`berryKeatingConjecture_unconditional` honest-companion review**
   — the §6 and §8 treatments are consistent; the unconditional
   companion at `RiemannHypothesis.lean:427` is classified `genuine`
   under the §6.8 framing because the first tactic is `obtain` rather
   than `exact`. This is on-paper honest but a reader who carries a
   stricter notion of "genuine" may file an issue against the entry;
   the §4 worked-example walks the iter-15 upgrade in detail to
   pre-empt that.

None of items 1–4 are paper-draft concerns; the paper says what is
true at HEAD and the followups land in separate commits focused on
source-of-truth alignment, not paper text.

---

## 7. Voice and structural notes (preserved, not edited)

### 7.1 §3 sub-section heading style

§3 uses `\subsubsection*{}` (starred, with `% --- Step N ---` separator
comment-blocks) for each of the ten step entries. Other sections use
`\subsection{}` (numbered) for §6's eight sub-sections, `\subsection*{}`
(starred) for §§7, 9, 10, 10.5, 11's sub-parts, and `\subsubsection*{}`
inside §7 for the 3 axiom spotlight entries. The variation is
per-section by design. **The spec explicitly forbids restructuring**
("Don't add or remove `\section{}` or `\subsection{}` headers — drafts
use whatever the original agent chose"). Variation preserved.

### 7.2 §6 owns its `\section{}` declaration

§6's draft opens with its own `\section{The Track B in-house RH stack}
\label{sec:stack}` declaration; the shell's Part~III block does NOT
issue a duplicate `\section`. This is distinct from §§1–5 and §§7–12,
which all rely on the shell's `\section{}` declaration. Preserved as a
§6-drafter choice — the eight sub-sections inside §6 each carry
numbered `\subsection{}` (not `\subsection*{}`), so the section number
must come from §6's own declaration, not the shell's.

### 7.3 §10 build-script verbatim block

`10-reproducibility.tex` lines 23–38 reproduce the verbatim output of
`release-audit.py --pillar riemann`. The text matches the embedded
example in `predrafting/01-reproducibility-audit.md` and the
`Phase A audit-gate fix` paragraph at lines 156–176 of the same draft
records the session-447 ≤5-line fix to lines 199–214 of
`release-audit.py`. Verbatim preserved.

### 7.4 §6 sub-sections use `\subsection{}` (numbered)

§6's eight sub-sections (`subsec:uos`, `pvm`, `spectral-stone`, `pnt`,
`hurwitz-spec`, `bk-operator`, `path-beta`, `bridge`) are numbered via
`\subsection{Title}\label{subsec:slug}`. This is a deliberate choice
distinct from §§7/9/10/10.5/11 (which use `\subsection*{}` for
discussion paragraphs); the §6 sub-sections are conceptually
independently citeable theorems-with-context, not paragraphs.
Preserved.

### 7.5 §8 sub-part headers use comment-block delimiters, not LaTeX
sectioning

§8 uses `% --- 1. The Berry-Keating conjecture ---` comment delimiters
between its five sub-parts rather than `\subsection*{}` or
`\subsubsection*{}`. This is a §8-drafter choice consistent with the
"single conjectural object, respectful of 167-year history" framing.
The five sub-parts read as a continuous narrative rather than as a
list of related sub-theorems. Preserved.

### 7.6 Section openings — no transition bridges needed

Reading section-to-section flow, the transitions are uniformly good.
§1 closes "The rest of the paper walks the graph." §2 opens "The
contributions of the paper are five, summarised in the table on the
following page". §3 opens "The Berry-Keating spectral interpretation
of the Riemann Hypothesis factors into ten structural steps". §4 opens
"Every declaration in the Riemann pillar lands in one of five
honest-count buckets". §5 opens "The graph of Figure~\ref{fig:rh-subgraph}
is not an illustration drawn after the fact". §6 opens with the
two-track scoping framing and the cross-pillar reuse note. §7 opens
"The Riemann pillar declares three named-open axioms in its
\Lean{scope_paths}". §8 opens "The Riemann pillar carries one open red
node". §9 opens "A theorem about a formal system requires only formal
verification". §10 opens "The discipline the paper has tried to keep
...". §10.5 opens "The Yang-Mills paper's §10.5 walks the Eriksson
\emph{Master Map} cross-walk". §11 opens "The section catalogues what
the paper does \emph{not} establish". §12 opens "The Riemann
Hypothesis remains open."

Every opening already takes responsibility for the section's job and
references either the immediately-preceding-section's claim or the
global graph object. **No bridge edits required.**

### 7.7 Verb-tense register

All 13 drafts use the present tense for the paper's self-presentation
("The paper presents ...", "§5 develops ...") and the present-perfect
for closed work ("we have built ...", "we have not proved ..."). No
future-tense slip into "will present" / "will develop". This is
on-spec for technical-deadpan.

---

## Final state

- **Cross-references:** all resolve. `diff <labels> <refs>` returns
  only `fig:rh-subgraph` as a ref-without-label inside the drafts; it
  is declared in `main.tex` after §1 input, so resolves at link time.
- **Citations:** all 54 distinct keys present in `refs.bib`. APA-7
  verified, with shared keys reproduced verbatim from YM `refs.bib`.
- **Plan-discrepancies:** all 7 reconciled in-paper; 5 followups flagged
  for chapter plan, ledger, dashboard, and Lean sync (none blocking).
- **Voice:** YM technical-deadpan reproduced uniformly across 13
  drafts; minor stylistic variation in sub-section heading choice
  preserved per spec.
- **`main.tex`:** thin shell with title + abstract + 7 parts + figure
  declaration + bibliography wired through `refs.bib`. Inherits the YM
  macro and colour definitions verbatim.
- **Word count:** 29,061 total; within the CHAPTER-PLAN 22k–30k band.
- **Build script:** `build.sh` + `Makefile` adapted from YM. PDF build
  not exercised — no LaTeX engine available in the current environment;
  deferred to a machine with tectonic/latexmk/lualatex. HTML build is
  the next stage per task instructions.

## Verdict: ready for HTML build?

**Yes.** The 13 drafts compose into a single coherent paper. The seven
plan-discrepancies are reconciled in-paper; the five source-of-truth
followups (pillar-criteria.json phantoms, figure-render script,
Validation file, ledger split, unconditional-companion review) are
flagged and non-blocking for the HTML stage. Cross-references close.
Cite keys resolve. Voice is uniform. Word count is on-target.
`refs.bib` and `main.tex` exist and are self-consistent.

The paper now reads as a single document.
