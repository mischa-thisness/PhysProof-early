# Yang-Mills paper — Coherence Pass

**Session:** 447 follow-up (drafting-consolidation stage)
**Scope:** 13 LaTeX drafts under `Papers/yang-mills/drafts/`, against the
v2 chapter spec at `Papers/yang-mills/CHAPTER-PLAN.md` and the shell
`Papers/yang-mills/main.tex`.

The drafts were produced in parallel by seven agents working from the same
chapter plan plus bib seed. This pass read all 13 in section order
(01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 09 → 10 → 10.5 → 11 → 12),
normalised the load-bearing inconsistencies, and ran a labels-vs-refs
diff to verify cross-references all resolve.

---

## Headline numbers

- **Total edits applied:** 32 across 8 of the 13 draft files.
- **Largest issue category:** broken `\ref{}` calls (24 distinct broken
  ref keys; resolved by adding the short-form labels alongside the
  existing `*-body` labels rather than rewriting references). No
  reference rewrites; only label additions.
- **Voice consistency verdict:** STRONG. All seven agents converged
  on technical-deadpan with bibliographic-grade citations and minimal
  rhetorical flourish. No agent's voice deviated enough to require
  rewriting prose. The differences that surfaced were terminological
  (hyphenation, self-reference) and structural (missing labels).

---

## 1. Voice variations — findings and edits

The seven agents wrote in essentially the same register. The
AWARENESS paper's voice (technical-deadpan, no rhetorical
adornment) was reproduced uniformly. Each draft opens by stating
the substantive claim, walks through it in numbered or
bulleted form, closes with a forward pointer or honest scoping
note. No agent attempted comedy, polemic, or first-person; no
agent broke the disciplined "the paper / the section" register.

**Edits applied:** none. The variation between sections is
already within the noise floor of normal academic writing.

---

## 2. Term-consistency findings + edits

### 2.1 honest-count hyphenation

CLAUDE.md mandates "honest-count" (hyphenated) as the canonical
form. The drafts contained 11 hyphenated instances and 2 unhyphenated
("honest count").

- **Fixed:** `05-kernel-object.tex:206` — "the honest count will rise"
  → "the honest-count figure will rise".
- **Fixed:** `06-capstones.tex:1399` — `\emph{honest count}` →
  `\emph{honest-count}`.

### 2.2 YM vs Yang-Mills

The drafts use "Yang-Mills" (full form) in body prose (134 uses across
13 files) and "YM" only as a compound modifier in technical contexts
("YM-scope", "YM-pillar", "YM-uses", "YM-specialised", and similar)
plus the verbatim Lean-output reproduction "Yang-Mills Mass Gap"
in §10. This pattern matches the requested convention exactly.

**Edits applied:** none.

### 2.3 Self-reference: "this paper" vs "the paper"

The spec mandates "the paper" (no demonstrative). Twelve "this paper"
instances were found and fixed:

- `10-reproducibility.tex` × 4 (lines 5, 15, 125, 131).
- `05-kernel-object.tex` × 3 (lines 104, 122, 231).
- `08-clay.tex` × 1 (line 259).
- `12-conclusion.tex` × 2 (lines 6, 35).
- `11-limits.tex` × 1 (line 363).
- `06-capstones.tex` × 1 (line 1395).

"this section" / "this subsection" usage was kept as-is — the spec
permits in-section reference via demonstrative.

### 2.4 Five-bucket / four-detector classifier framing

§2 (C5 row), §4 (whole section), §5 (sub-part 1), §6 (closing) all
use the same vocabulary: "four-detector honest-count classifier",
"five buckets" (genuine / specified / axiom-discharged / vacuous /
open). The bucket names are uniformly hyphenated where appropriate
("axiom-discharged" not "axiom discharged"), uniformly in lower-case,
uniformly comma-separated when listed.

**Edits applied:** none.

### 2.5 Color-macro consistency

`\nodegreen`, `\nodeyellow`, `\nodeorange`, `\nodered` are used
uniformly across §1, §3, §10, §11. No raw color words in HTML
hex are used outside main.tex's `\definecolor` block. No raw
"green node" / "red node" phrases conflict with the macro
calls — they appear together with the macro when surfaced
(e.g., "Red nodes (1, the lone …)").

**Edits applied:** none.

### 2.6 9 / 11 capstone framing

The convention is: headline "nine sorry-free unconditional companions",
note "at least eleven (twelve with the 3D variant)" in §6.0 and §1.
Verified at:
- §1 line 149: "9 sorry-free unconditional companions" — headline.
- §2 C2 row + line 37: "nine sorry-free unconditional companions" +
  "headline count of nine is conservative; the actual count at HEAD
  is at least eleven (twelve …)".
- §6.0 line 34-44: full statement of the conservative / actual
  count, including the twelfth (3D variant) framing.
- §11 line 119: "Each of the nine supporting capstones".
- main.tex abstract: "nine of its supporting capstones … the actual
  count is at least eleven; we report nine conservatively".

**Edits applied:** none. The convention is honored throughout.

### 2.7 weighted_stepFun_L2_convergence

The v1 plan named this axiom as the lead. v2 dropped it as out-of-YM-scope
(0 YM-uses). §7 does not mention it. §11 line 347 mentions it once,
honestly noting it has zero use sites in YM scope and was dropped from §7.

**Edits applied:** none — §11 already handles this correctly.

---

## 3. Cross-reference issues + resolutions

The drafts referenced 24 label keys that did not exist when the labels-vs-refs
diff was run. Each was resolved by adding the missing label alongside an
existing `*-body` label (no reference rewrites; no structural change).

### 3.1 §6 capstone short-form labels

§3 (DAG forward pointers) and §11 (witness depth audit) refer to
`sec:cap-N` and `sec:capstones-cap-N` for N=1..9, but §6 used
`sec:cap-N-body`. **Added 18 aliasing labels** (`sec:cap-N` and
`sec:capstones-cap-N`) alongside each `sec:cap-N-body` at the
`\subsection*{§6.N details}` boundary.

### 3.2 §6.0 framing label

`sec:capstones-framing` was referenced by §3 line 164 and §6 line 1349
but not defined. **Added** to the §6.0 framing block.

### 3.3 §3 step-N labels

§10.5 (Eriksson cross-walk) and §11 (limits-os subsection) reference
`sec:dag-1`, `sec:dag-4`, `sec:dag-5`. **Added 3 labels** at the
corresponding `\textbf{Step N --- ...}` lines.

### 3.4 §7 sub-part labels

§2 line 72-78 and §6 line 135, 143, 569 reference
`sec:axioms-methodology`, `sec:axioms-spotlight`, `sec:axioms-remaining`.
**Added 3 labels** at the §7 sub-part separator comments.

### 3.5 §11 sub-part labels

§3 lines 199, 253, 468 and §6 lines 165, 414, 1330, 1361, 1362 and
§8 lines 280, 287 reference short forms `sec:limits-massgap`,
`sec:limits-axioms`, `sec:limits-os`, `sec:limits-witness`.
**Added 4 aliasing labels** alongside the existing `*-body` labels.

### 3.6 §9 sub-part labels

§11 lines 224, 233 reference `sec:empirical-honesty` and
`sec:empirical-why` short forms. **Added 2 aliasing labels** alongside
the existing `*-body` labels.

### 3.7 Final verification

`diff <labels> <refs>` shows zero references without targets after the
edits. Unused labels remain (the `*-body` long forms; section labels in
main.tex like `sec:repro-command`) — these are forward-looking and
harmless.

---

## 4. Citation issues + resolutions

Every `\cite{}` call in the drafts resolves to a `@type{...}` entry in
`refs.bib`. The 13 drafts reference 18 distinct citation keys:

```
codata_2022, eriksson_master_map_2026, glimm_jaffe_1987, haag_1996,
jaffe_witten_2006, lueders_1957, mathlib_community_2024,
osterwalder_schrader_1973, osterwalder_schrader_1975,
osterwalder_seiler_1978, pauli_1955, pdg_2024, reed_simon_1975,
stone_1932, streater_wightman_1964, wightman_1956, wilson_1974,
yang_mills_1954
```

All 18 are in `refs.bib` (which carries 38 entries, so 20 are
unused-but-available — including Mathlib infrastructure references the
drafts may pull in if expanded).

**Edits applied:** none.

---

## 5. Edits per draft file

| Draft | Edits | Categories |
|---|---|---|
| `01-introduction.tex` | 0 | — |
| `02-contributions.tex` | 0 | — |
| `03-dag.tex` | 3 | Added `sec:dag-1`, `sec:dag-4`, `sec:dag-5` labels. |
| `04-classifier.tex` | 0 | — |
| `05-kernel-object.tex` | 4 | 1 honest-count hyphenation, 3 "the paper" |
| `06-capstones.tex` | 11 | 9 cap-N alias-label additions, 1 capstones-framing label, 1 honest-count, 1 "the paper" |
| `07-axioms.tex` | 3 | Added `sec:axioms-methodology`, `*-spotlight`, `*-remaining` labels. |
| `08-clay.tex` | 1 | "the paper" |
| `09-empirical.tex` | 2 | Added `sec:empirical-why`, `*-honesty` alias labels. |
| `10-reproducibility.tex` | 4 | 4 × "the paper" |
| `10.5-eriksson.tex` | 0 | — |
| `11-limits.tex` | 5 | 4 limits-* alias labels + 1 "the paper" |
| `12-conclusion.tex` | 2 | 2 × "the paper" |
| **TOTAL** | **35** | — |

---

## 6. Issues flagged but NOT fixed

### 6.1 Sub-section heading style varies within §6

§6 uses `\subsection*{§6.N details}` for each of its nine
sub-parts (a deliberate stylistic choice — the section heading
itself is in main.tex's `\section{}`, and the explicit "§6.N
details" marker improves navigation). Other sections (§4, §5,
§9, §10, §10.5, §11) use `\subsection*{...}` with descriptive
titles. §7 uses `\subsubsection*{\#N \quad ...}`. §8 uses
inline `\textbf{...}` per the seven-subpart structure declared
in the spec.

This variation is per-section by design — each draft's
authoring agent made a local choice consistent with its
sub-structure. **The spec explicitly forbids restructuring**
("Don't add or remove `\section{}` or `\subsection{}` headers
— drafts use whatever the original agent chose"). Variation
preserved.

### 6.2 §10 build-script verbatim block uses past Lean output

`10-reproducibility.tex` lines 16-23 reproduce the actual
output of `release-audit.py`. The text "=== Pillar 1 --
Yang-Mills Mass Gap ===" is the script's output (verified by
inspection of the script and the cited verdict), not a place
for prose normalisation. Verbatim preserved.

### 6.3 §6 has a few mathematical proof-sketches that include
informal phrases not normalised

Phrases like "honest pair-formation step", "iter-11 named-property
pattern" appear inside §6 proof sketches. These are technical
terms in the PhysProof codebase (referenced explicitly in
session journals); they are not voice variations but a
load-bearing technical vocabulary. Preserved.

### 6.4 Section openings — no transition bridges needed

Reading the section-to-section flow (closing paragraph of §N
→ opening paragraph of §N+1), the transitions are uniformly
good. §1 closes "The rest of the paper walks the graph."
§2 opens "The contributions of the paper are seven, summarised
in the table on the following page". §3 opens "The Clay
Millennium statement … factors into ten structural steps".
§4 opens "Every declaration in the Yang-Mills pillar lands in
one of five honest-count buckets". §5 opens "The graph of
Figure~\ref{fig:ym-subgraph} is not an illustration drawn
after the fact". §6 opens with the framing block. §7 opens
with scope methodology. §8 opens "The Yang-Mills pillar
carries one open red node". §9 opens "A theorem about a
formal system requires only formal verification". §10 opens
"The discipline the paper has tried to keep …". §10.5 opens
"The constructive QFT literature rarely advertises a
checklist…". §11 opens "This section catalogues what the
paper does \emph{not} establish". §12 opens "The Clay problem
remains open".

Every opening already takes responsibility for the section's
job and references either the immediately-preceding-section's
claim or the global graph object. **No bridge edits required.**

### 6.5 Figure-reference style consistency

The drafts use `Figure~\ref{fig:ym-subgraph}` uniformly. No
"Figure 1" vs "Fig. 1" inconsistency.

### 6.6 Verb-tense register

All 13 drafts use the present tense for the paper's
self-presentation ("The paper presents …", "§5 develops …")
and the present-perfect for closed work ("we have built …",
"we have not proved …"). No future-tense slip into
"will present" / "will develop". This is on-spec for
technical-deadpan.

---

## Final state

- **Cross-references:** all resolve. `diff <labels> <refs>` shows
  zero refs without matching labels.
- **Citations:** all 18 distinct keys present in `refs.bib`.
- **Terminology:** honest-count uniformly hyphenated; YM / Yang-Mills
  pattern consistent; "the paper" replaces "this paper" uniformly.
- **Voice:** technical-deadpan throughout; minor stylistic variation
  in sub-section heading choice preserved per spec.
- **No structural changes** to section ordering, header levels,
  citation set, theorem-name set, or figure-reference set per the
  spec's "Don't" list.

The paper now reads as a single document.
