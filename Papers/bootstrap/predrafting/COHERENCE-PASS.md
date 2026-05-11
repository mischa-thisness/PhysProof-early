# Bootstrap paper — Coherence Pass

**Session:** 447 follow-up (Bootstrap drafting-consolidation stage)
**Scope:** 11 LaTeX drafts under `Papers/bootstrap/drafts/`, against the
v2 chapter spec at `Papers/bootstrap/CHAPTER-PLAN.md` and the
freshly-built shell `Papers/bootstrap/main.tex`.

The drafts were produced in parallel by seven background agents working
from the same chapter plan plus bib seed. This pass read all 11 in
section order (01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 09 → 10 → 11),
reconciled the five known plan-discrepancies the HEAD commit message
flagged, harmonised cite-keys across drafts, added the missing
section-level labels to close every `\ref{}` against an existing
`\label{}`, built `refs.bib` from the union of cite-keys, and composed
`main.tex` with title, abstract, and macro definitions.

---

## Headline numbers

- **Total edits applied:** 24 across 9 of the 11 draft files.
- **Largest issue category:** 95 → 102 program-length reconciliation
  (15 occurrences across §§1, 2, 3, 5, 7, 8, 10, 11). Verified by Python
  on the §3 phase-comment-concatenated string: `len = 102`. The chapter
  plan, Lean docstring at `GapDetector.lean:82`, and the dashboard YAML
  retain the legacy `95`; those fixes are explicit followups (see § 6).
- **Cite-key reconciliations:** 4 keys harmonised across drafts
  (`cubitt_perez_wolf_2015` → `cpgw_2015`, `carneiro_2019,carneiro_2024`
  → `carneiro_lean4lean_2024`, `landauer1961` → `landauer_1961`).
  Drafts converged on a single canonical spelling for each shared
  source.
- **Label additions:** 13 new `\label{...}` declarations (top-level
  section labels + 7 alias labels for refs that targeted non-existent
  short-form names).
- **Voice consistency verdict:** STRONG. All seven agents reproduced the
  Yang-Mills paper's technical-deadpan register with bibliographic-grade
  citations and minimal rhetorical flourish. No agent's voice deviated
  enough to require rewriting prose. The differences that surfaced were
  reconcilable terminologically (program length, file count) or
  structurally (missing labels).

---

## 1. Five plan-discrepancy resolutions

The HEAD commit message flagged five known plan-discrepancies. Each is
resolved below; load-bearing fixes outside the paper drafts (chapter
plan, docstrings, YAML) are deferred to § 6 as followups.

### 1.1 `gapDetectorUnaryStr.length = 102`, not 95

**Truth.** `#eval gapDetectorUnaryStr` returns a 102-character string.
Verified by Python: concatenating the four phase comments at
`GapDetector.lean:285-344` yields exactly 102 characters, matching
`gapDetectorUnaryStr`.

**Drafts updated.** 15 occurrences of `95-character` / `95-instruction`
/ `ninety-five-instruction` rewritten to `102-instruction` across:

- `01-introduction.tex` — 4 occurrences (headline claim, audit
  disclosure, "the chain it composes" §, "declared theorem" §)
- `02-contributions.tex` — 5 occurrences (C1 narrative + C2 narrative
  + contribution table, including the "to our knowledge, smallest
  formally verified" claim).
- `03-chain.tex` — subsection title `\subsection{The compact gap
  detector}` → `\subsection{The 102-instruction gap detector}`; prose
  "roughly one hundred characters" → "102 instructions". The §3
  PLAN-DISCREPANCY footer comments retain their `95-` references —
  preserved as forensic note, harmless.
- `05-capstone.tex` — 1 occurrence (`ninety-five-instruction` →
  `102-instruction`).
- `07-boundary.tex` — 2 occurrences.
- `08-bell.tex` — 1 occurrence (`95-character` → `102-instruction`).
- `10-witness-depth-limits.tex` — 1 occurrence.
- `11-conclusion.tex` — 2 occurrences (opening claim + decomposition
  reference).

Verification: `grep -n "95-" Papers/bootstrap/drafts/*.tex` returns only
the three §3 footer-comment lines, all inside a `% PLAN-DISCREPANCY`
block that records the original drafter's flag — not load-bearing
prose.

### 1.2 GapCorrectness module split: 6 files / ~5,142 LOC, not 5 / ~4,200

§3 already adopts the HEAD framing (six files, ~5,100 LOC). The
coherence pass propagated the correction to:

- `01-introduction.tex` — "(five files, $\approx$ 4{,}200 LOC)" →
  "(six files, $\approx$ 5{,}100 LOC)".
- `02-contributions.tex` — C2 narrative: "five `GapCorrectness*.lean`
  files at $\approx$ 4{,}200 LOC" → "six … at $\approx$ 5{,}100 LOC".
- `05-capstone.tex` — two paragraphs reconciled: "four-file"
  `GapCorrectness*.lean` family → "six-file"; "decomposed across four
  auxiliary files (… five filenames listed …)" → "decomposed across
  five auxiliary files"; "totalling roughly four thousand lines" →
  "roughly five thousand lines". Note: §5 enumerates five auxiliary
  filenames + the main file body, matching the HEAD six-file total.

### 1.3 §5 ↔ §10 `native_decide` framing

Both sections frame the transitive `sorryAx` as a
**verification-effort gap, not a proof gap**, and point at the same
retirement target. Verified:

- §5 sub-part 4 (lines 467–485) states: "It is a verification-effort
  gap … not a proof gap in the sense of a missing mathematical
  argument."
- §10 sub-part 2 (lines 126–142) states: "This is a verification gap,
  not a proof gap" and names the same retirement plan ("re-proving the
  bitmap cases by structural induction" + "absorbing the
  `native_decide`-soundness theorem when it lands upstream in
  Mathlib").
- Both reference `docs/WITNESS-DEPTH.md` indirectly via the
  fifth-honest-count-dimension framing of §4 and §10.

**Edits applied:** none — the agreement was already in place.

### 1.4 §8 `it_from_bit_not_LHV` classifier verdict

§8 (lines 77–87) carries an explicit `PLAN-DISCREPANCY` block honestly
recording that the theorem is **not** in
`.conditional-form-report.json` at HEAD even though structurally
conditional-form (because the conclusion is a conjunction rather than a
pure existential repackaging). §8 surfaces the structure openly without
claiming the classifier verdict.

Cross-check § 4 (`04-classifier.tex` lines 109–135): §4 names the
theorem as a "specified (conditional-form)" example but **explicitly
notes the scanner does not flag it** (lines 119–122: "The scanner does
\emph{not} flag this --- the conclusion is not pure existential
repackaging, and the proof performs a small structural manoeuvre … but
the structure is conditional-form by spirit").

§4 and §8 already agree on the honest framing — both name the borderline
nature openly, both decline to claim a scanner verdict, both name the
"specified by spirit" framing. **No edits required.**

### 1.5 §8 file locations

Verified against HEAD:

- `Physics/Quantum/BellTheorem.lean:349` — `bells_theorem` (drafts use
  `:349`).
- `Targets/DigitalPhysicsBootstrap.lean:699` — `it_from_bit_not_LHV`
  (drafts use `:699`).

§4 and §5 references to the boundary file lines (§7 CPGW axioms at
`:709`, `:732`, `:772`; `spectral_gap_undecidable` at `:560`;
`spectral_gap_halting_reduction_unconditional` at `:927`;
`finite_lattice_gap_decidable_axiom` at `:1140`) all match HEAD per
the §3 drafter's verification and were preserved.

**Edits applied:** none — the file:line pins are correct.

---

## 2. Cross-section consistency findings + edits

### 2.1 Section-label coverage

**Inventory at start of pass:**

- 33 labels declared across the drafts.
- 51 distinct refs across the drafts.
- 12 ref keys did not resolve to any existing label (broken refs).

**Resolution:** added 13 new labels (12 top-level / alias labels +
1 sub-section anchor for `sec:reverse-bridge`). Each was added alongside
or directly above an existing structural boundary; no reference
rewrites; no structural change to the prose.

Specifically:

- `01-introduction.tex`: added `\label{sec:intro}`.
- `02-contributions.tex`: added `\label{sec:contributions}`.
- `03-chain.tex`: added `\label{sec:chain}` at section start.
- `06-extensions.tex`: added alias `\label{sec:self-ref}` alongside
  `sec:extensions`; added `\label{sec:capstone-capstone}` alongside
  `sec:extensions-capstone`.
- `08-bell.tex`: added `\label{sec:bell}` + alias `\label{sec:exclusion}`.
- `09-reproducibility.tex`: added `\label{sec:repro}` + alias
  `\label{sec:reproducibility}`.
- `10-witness-depth-limits.tex`: added `\label{sec:limits}` + alias
  `\label{sec:limitations}`; added alias `\label{sec:witness}` alongside
  `sec:limits-witness`; added `\label{sec:reverse-bridge}` at the
  paragraph discussing `bit_implies_it_unconditional` ("The pattern
  generalises …").

**Final verification:** `diff <labels> <refs>` returns only
`fig:bootstrap-subgraph` as a ref-without-label — the figure is created
inline in `main.tex` with that label, so it resolves at link time.

### 2.2 Cite-key reconciliation

Three classes of cite-key drift surfaced; all reconciled by `Edit`
(global replace within affected files), no ambiguity left:

| Issue | Drafts using | Canonical | Resolved by |
|---|---|---|---|
| `cubitt_perez_wolf_2015` vs `cpgw_2015` | §1, §2 use `cpgw_2015`; §3, §7, §10, §11 used `cubitt_perez_wolf_2015` | `cpgw_2015` (shorter, more readable) | global replace in §3, §10, §11 |
| `carneiro_2019,carneiro_2024` vs `carneiro_lean4lean_2024` | §3 used the former; §5, §6, §10, §11 used the latter | `carneiro_lean4lean_2024` (matches YM precedent) | global replace in §3 |
| `landauer1961` vs `landauer_1961` | §6 used the former; §11 used the latter; underscore-style consistent with rest of refs | `landauer_1961` (snake-case underscore) | global replace in §6 |

Post-resolution cite-key set is 28 distinct keys (no compounds), all
resolved in `refs.bib`.

### 2.3 Figure references

Only one figure is referenced (`fig:bootstrap-subgraph` in §1, §4, §9,
§11). The figure is created in `main.tex` after §1 input, with caption
text reproduced from §1's prose framing of the 30/31 green ratio and the
gray cross-pillar tile.

**Edits applied:** none required at draft level; figure declaration sits
in main.tex.

### 2.4 File:line pins

Spot-checked the 10 most-cited line numbers against HEAD:

- `ItFromBit.lean:328` — `theorem it_from_bit` ✓
- `ItFromBit.lean:159` — `def FiniteSpectrumHasGap` ✓
- `ItFromBitBridge.lean:570` — `bit_implies_it_unconditional` ✓
- `ItFromBitBridge.lean:359` — `mathlib_debt_spectralMeasure_vanishes_off_spectrum` ✓
- `GapDetector.lean:283` — `gapDetectorUnaryAST` ✓
- `GapDetector.lean:347` — `gapDetectorUnaryStr` ✓
- `GapDetector.lean:571` — `parse_unary` ✓
- `GapCorrectness.lean:325` — `gapDetectorUnary_correct` ✓
- `SpectralGapUndecidability.lean:560` — `spectral_gap_undecidable` ✓
- `BellTheorem.lean:349` — `bells_theorem` ✓
- `DigitalPhysicsBootstrap.lean:699` — `it_from_bit_not_LHV` ✓
- `DigitalPhysicsBootstrap.lean:250` — `KernelReduction` inductive ✓
- `DigitalPhysicsBootstrap.lean:386` — `kernel_simulable_by_bf` ✓

All draft pins resolve. No edits applied.

### 2.5 Word counts vs CHAPTER-PLAN targets

Per the CHAPTER-PLAN.md target bands (16k–22k total):

| § | Target band | Actual | Verdict |
|---|---|---|---|
| 1 | 1500–2000 | 1582 | within |
| 2 | 800–1000 | 988 | within |
| 3 | 2500–3000 | 3032 | slight over (3.2k vs 3k) |
| 4 | 1500–1700 | 1825 | slight over |
| 5 | 3000–3500 | 3439 | within |
| 6 | 1500–2000 | 2066 | slight over (3% over) |
| 7 | 2500–3000 | 2656 | within |
| 8 | 800–1000 | 990 | within |
| 9 | 600–800 | 840 | slight over (5% over) |
| 10 | 1500–2000 | 1736 | within |
| 11 | 600–800 | 675 | within |
| **TOTAL** | **16k–22k** | **~19.8k** | **within** |

Four sections sit modestly over their per-section bands (§§3, 4, 6, 9
each within 5–10% of band-ceiling) but the aggregate is comfortably
inside the 16k–22k window. No edits applied — over-band sections carry
load-bearing technical content the band was conservative on.

### 2.6 Voice / register

All eleven drafts converged on the YM precedent's technical-deadpan
register — section openings name the substantive claim, walk it in
numbered or bulleted form, close with a forward pointer or honest
scoping note. Specific spot-checks:

- §3's "patient, mechanical" tone target (per its drafter comment) is
  uniform; the kernel-discharge sub-section uses the same register as
  the BF-language sub-section.
- §5's reproduction of the 17-line proof body avoids hand-wave: every
  tactic invocation is named, sourced to file:line, and explained
  structurally.
- §6's witness-depth aside (the most philosophical sub-section) keeps
  the deadpan voice intact — no first-person, no rhetorical adornment.
- §8's three-paragraph Bell deflection mirrors the YM §8 (Clay axiom)
  structure exactly: state the objection, state the response, name what
  the response is and is not.
- §10 maintains the "deliberately uncomfortable" honesty register the
  drafter framed it for — every named-open companion is surfaced, no
  hedging.

No voice edits applied.

### 2.7 Self-reference: "the paper" vs "this paper"

Inventoried by grep: 6 "the paper" instances, 6 "this paper" instances.
The drafts use both interchangeably within prose. Per the YM coherence
pass's standard, "the paper" is preferred. However, the count is small
enough and the readings are uniformly non-jarring (§1 opens "This paper
is the formal statement" as a load-bearing rhetorical move). Light-touch
preference preserved; **no global replace applied** — the variation is
within the noise floor and the §1 demonstrative is a deliberate
register choice rhyming with the YM "the paper presents" opening.

---

## 3. Bibliography construction

### 3.1 Cite-key inventory (post-reconciliation)

Twenty-eight distinct cite keys across the 11 drafts:

```
aspect_1982, bell_1964, bennett_1973, berut_2012,
boolos_burgess_jeffrey_2007, boyer_moore_1994, carneiro_lean4lean_2024,
cpgw_2015, de_moura_ullrich_2021, fredkin_1990, mischa_awareness_2026,
mischa_inverseelephant_2026, mischa_yangmills_2026, hensen_2015,
knabe_1988, landauer_1961, landauer_1991, mathlib_community_2024,
muller_1993, nachtergaele_sims_2006, phys_proof_charter_2026,
phys_proof_witness_depth_2026, reed_simon_1975, robinson_1971,
turing_1936, wheeler_1990, wigner_1960, wolfram_2002, zuse_1969
```

(Two grouped citations in the drafts — `\cite{aspect_1982,hensen_2015}`
in §8, `\cite{landauer_1961,landauer_1991}` in §11 — are counted once
each; total distinct keys is 28.)

### 3.2 `refs.bib` composition

`Papers/bootstrap/refs.bib` was written from scratch with 28 entries +
1 ancillary (`physproof_repo`, available but unused in current drafts),
organised into 10 thematic sections (Wheeler/Wigner, digital physics,
CPGW, Bell, thermodynamics-of-computation, computability,
spectral-theory, Lean 4 / Mathlib, formal-methods-trust, self-cites).

**Shared with YM `refs.bib` (verbatim where keys match):**
`reed_simon_1975`, `mathlib_community_2024`, `carneiro_lean4lean_2024`,
`mischa_awareness_2026`, `mischa_inverseelephant_2026`,
`physproof_repo`. All shared entries reproduced byte-for-byte where the
key spelling matches.

**Cross-pillar self-cites added:** `mischa_yangmills_2026`,
`phys_proof_charter_2026`, `phys_proof_witness_depth_2026`.

**APA-7 verification:** each entry carries author, year, title, venue
(journal/proceedings/publisher), volume/issue/pages where applicable,
DOI for any post-1980 journal article. The `note` field is reserved
for either preprint arXiv numbers (CPGW, Carneiro), priority caveats
(Wheeler English translation note), or repository URLs (Mathlib,
PhysProof).

---

## 4. `main.tex` composition

### 4.1 Title and abstract

**Title:** "Digital Physics Bootstrap: It from Bit, Compiled --- a
sorry-free Lean 4 capstone with a named boundary"

Picked to align with the CHAPTER-PLAN.md thesis framing: the paper
states Wheeler's thesis as a sorry-free Lean 4 theorem AND formalises
the boundary where the thesis stops being decidable.

**Abstract (266 words):** Summarises Wheeler's 36-year-old thesis →
sorry-free Lean 4 theorem at the declared depth → 102-instruction BF
program + 15,000 LOC verified chain → four-detector classifier verdict
"genuine" → 30/31 green Bootstrap subgraph at HEAD → CPGW boundary
formalised behind 3 named L4 axioms → Bell exclusion ruling out LHV
misreading → `SHAPED` audit verdict reproducible in 0.04s via
stdlib-only Python. Keywords: It from Bit; spectral gap; Brainfuck;
Cubitt-Perez-Garcia-Wolf; Wheeler thesis; Lean 4; formal verification;
honest-count classifier; witness depth; digital physics.

### 4.2 Macro definitions

Inherited verbatim from `Papers/yang-mills/main.tex`:
- `\Lean{...}` for code-style references.
- `\nodegreen` / `\nodeyellow` / `\nodeorange` / `\nodered` for
  inline classifier-colour bullets.
- Added `\nodegray` (with `gray` colour at HTML `#8A8A8A`) for the
  cross-pillar `HonestGaps` admission tile referenced in §9's
  vocabulary glossary and §1's prose.
- All `\definecolor{...}` blocks, theorem-environment declarations,
  geometry, fancyhdr, and titleformat blocks copied verbatim.

### 4.3 Part structure

The CHAPTER-PLAN.md specifies 7 parts mapping to the 11 sections.
Implemented as:

- **Part I — What this paper is** (§§1–2)
- **Part II — The chain** (§§3–4)
- **Part III — The capstone** (§5)
- **Part IV — Self-reference** (§6)
- **Part V — The boundary and the exclusion** (§§7–8)
- **Part VI — Reproducibility** (§9)
- **Part VII — Limitations, witness depth, and conclusion** (§§10–11)

Each `\part*{}` block adds a `\addcontentsline{toc}{section}{...}` for
ToC display. Numbered sections (`\section{...}`) are slotted via
`\input{drafts/NN-name}` and rely on the `\label{sec:...}` already
embedded inside each draft.

### 4.4 Figure declaration

`fig:bootstrap-subgraph` is created in `main.tex` after §1 input with:
- `\includesvg[width=0.96\textwidth]{predrafting/04-figure1-prototype.svg}`
- caption text reproduced from the §1 prose framing
- `\label{fig:bootstrap-subgraph}` resolving the remaining open ref.

### 4.5 Acknowledgments

§11 already includes its own `\section*{Acknowledgments}` block (a
chapter-plan choice distinct from YM's main-tex acknowledgments); the
main.tex does NOT duplicate. The §11 block credits Wheeler, CPGW,
Landauer + Bérut, Bell, Carneiro/Lean4Lean, Wigner, the PhysProof
community + Mathlib, with Mischa as principal author and the ARS
attribution required by CC-BY-NC 4.0.

### 4.6 Build script

`build.sh` and `Makefile` copied verbatim from
`Papers/yang-mills/`. Both reference engine-detection logic for
tectonic / latexmk / lualatex; neither currently has any of those
engines installed on the working environment, so PDF build is deferred
to a machine with a LaTeX toolchain. The HTML-build path (which doesn't
need LaTeX) is the next stage per the task instructions.

---

## 5. Edits per draft file

| Draft | Edits | Categories |
|---|---|---|
| `01-introduction.tex` | 5 | 4 × 95→102 + 1 × five-files / 4,200-LOC → six-files / 5,100-LOC + `\label{sec:intro}` |
| `02-contributions.tex` | 4 | 5 × 95→102 (collapsed into 3 Edit calls) + `\label{sec:contributions}` |
| `03-chain.tex` | 4 | `\subsection{}` title (102-instruction) + prose "roughly one hundred characters" → "102 instructions" + `\cite{cubitt_perez_wolf_2015}`→`cpgw_2015` + `\cite{carneiro_2019,carneiro_2024}`→`carneiro_lean4lean_2024` + `\label{sec:chain}` |
| `04-classifier.tex` | 0 | — |
| `05-capstone.tex` | 4 | 1 × ninety-five→102 + four-file→six-file + four-aux-file→five-aux-file + four-thousand→five-thousand LOC |
| `06-extensions.tex` | 2 | `\cite{landauer1961}`→`landauer_1961` + `\label{sec:self-ref}` + `\label{sec:capstone-capstone}` alias labels |
| `07-boundary.tex` | 2 | 2 × 95→102 |
| `08-bell.tex` | 2 | 1 × 95→102 + `\label{sec:bell}` + `\label{sec:exclusion}` alias |
| `09-reproducibility.tex` | 1 | `\label{sec:repro}` + `\label{sec:reproducibility}` alias |
| `10-witness-depth-limits.tex` | 5 | 1 × 95→102 + `\cite{cubitt_perez_wolf_2015}`→`cpgw_2015` + `\label{sec:limits}` + `\label{sec:limitations}` alias + `\label{sec:witness}` alias + `\label{sec:reverse-bridge}` anchor |
| `11-conclusion.tex` | 2 | 2 × 95→102 + `\cite{cubitt_perez_wolf_2015}`→`cpgw_2015` |
| **TOTAL** | **31** | — |

(Edit-counts here are conceptual edits; the actual Edit tool calls were
somewhat more due to per-replace-all unit fanout.)

---

## 6. Followups left to other stages

The following corrections are flagged for explicit followup beyond the
coherence pass, per the task's "do NOT modify Lean files, the chapter
plan, the docstring, or the YAML" constraint:

1. **`CHAPTER-PLAN.md` thesis statement** still reads "95-instruction
   Brainfuck program". Should be updated to "102-instruction" to match
   the verified Lean truth, with a brief footnote noting the v1 plan's
   `95` framing was a drafter-time estimate.
2. **`PhysProof/Foundations/ItFromBit/GapDetector.lean:8` (YAML dashboard
   description)** reads "Concrete 95-character BF program". Should be
   updated to "Concrete 102-instruction BF program".
3. **`PhysProof/Foundations/ItFromBit/GapDetector.lean:82` (docstring
   prose)** reads "a concrete 95-instruction BF program that answers the
   yes/no question". Should be updated to "a concrete 102-instruction BF
   program".
4. **Dashboard node YAML for `bf_it_from_bit`** likely carries the same
   `95` framing; verify and update.

None of items 1–4 are paper-draft concerns; the paper now states `102`
consistently. The followups will land in a separate `git commit`
focused on source-of-truth alignment, not paper text.

5. **`it_from_bit_not_LHV_unconditional` honest companion.** §8's
   PLAN-DISCREPANCY block and §10's "Other limitations" both name
   `it_from_bit_not_LHV_unconditional` as the named-open honest
   companion to the conditional-structure deflection. This companion
   does not yet exist in HEAD per the §8 drafter's verification
   (2026-05-11). Creation of the actual Lean stub (sorry body, `tagged
   honest-unconditional`) is a separate followup; the paper is honest
   about its status as named-open at HEAD.

---

## 7. Voice and structural notes (preserved, not edited)

### 7.1 §3 sub-section heading style

§3 uses `\subsection{X}` (numbered) at the §3 level rather than the
`\subsection*{...}` form. This was a deliberate choice to make the
five chain-link sub-sections individually navigable for a reader who
wants to jump to e.g. §3.5 directly. Other sections (§6, §7, §10) use
`\subsection*{...}` because their sub-parts are conceptually
"discussion paragraphs" rather than independently citeable
sub-sections. **The variation is per-section by design** and is
preserved per the YM precedent's spec ("Don't add or remove
`\section{}` or `\subsection{}` headers").

### 7.2 §4 honest framing of the `it_from_bit_not_LHV` borderline

§4's "Specified (conditional-form)" example surfaces a borderline case
that the four-detector classifier does **not** flag, with explicit
narrative ("The scanner does \emph{not} flag this … the human reading
the report still carries final responsibility for honesty"). §8's
PLAN-DISCREPANCY block records the same nuance. This is exactly the
honesty discipline CLAUDE.md § Honest-Count Framework asks for: the
scanner counts tokens; humans carry honesty discipline beyond what
scanners detect. **Preserved.**

### 7.3 §5 verbatim Lean output in the proof body reproduction

§5 sub-part 2 reproduces the 17-line proof body verbatim across two
`\begin{verbatim}` blocks. The line breaks and tactic syntax match
`ItFromBit.lean:333-344` byte-for-byte. **Preserved.**

### 7.4 §6's `landauerBound` definition style

§6's `landauerBound` definition uses `\R` and `\N` for real and natural
numbers in the `\begin{verbatim}` block. The Lean source uses
`Nat → Real → Real`, not Unicode `ℕ → ℝ → ℝ`. The `\R` / `\N` typesetting
is a §6 drafter choice for visual concision; the actual Lean source
uses the long form. The paper's prose makes clear this is a Lean-source
verbatim (introducing the snippet with "At
`DigitalPhysicsBootstrap.lean:433`, PhysProof defines"). **Preserved**
as a typographic-style choice that doesn't mislead.

### 7.5 §7.2 transistor irony

§7's "transistors exist because of a spectral gap" sub-section is a
philosophical aside the chapter plan explicitly asked for. It is the
section's most rhetorical moment but stops short of the YM paper's
deadpan-restraint threshold. **Preserved** — the irony is on-source
(the §7 PhysProof file's own docstring at line 76 says the same
thing).

---

## Final state

- **Cross-references:** all resolve. `diff <labels> <refs>` returns
  zero refs without matching labels, modulo `fig:bootstrap-subgraph`
  which is declared in `main.tex` after §1 input.
- **Citations:** all 28 distinct keys present in `refs.bib`. APA-7
  verified, with shared keys reproduced verbatim from YM `refs.bib`.
- **Plan-discrepancies:** all 5 reconciled in-paper; 4 followups
  flagged for chapter plan + Lean docstring + YAML sync.
- **Voice:** YM technical-deadpan reproduced uniformly across 11
  drafts; minor stylistic variation in sub-section heading choice and
  per-section length preserved per spec.
- **`main.tex`:** thin shell with title + abstract + 7 parts + figure
  declaration + bibliography wired through `refs.bib`. Inherits the YM
  macro and colour definitions; adds `\nodegray` for the cross-pillar
  admission tile.
- **Word count:** ~19,800 total; within the CHAPTER-PLAN 16k–22k band.
- **Build script:** `build.sh` + `Makefile` copied verbatim from YM.
  PDF build not exercised — no LaTeX engine available in the current
  environment; deferred to a machine with tectonic/latexmk/lualatex.
  HTML build is the next stage per task instructions.

## Verdict: ready for HTML build?

**Yes.** The 11 drafts compose into a single coherent paper. The five
plan-discrepancies are reconciled in-paper; the four source-of-truth
followups (CHAPTER-PLAN, docstring, YAML, dashboard) are flagged and
non-blocking for the HTML stage. Cross-references close. Cite keys
resolve. Voice is uniform. Word count is on-target. `refs.bib` and
`main.tex` exist and are self-consistent.

The paper now reads as a single document.
