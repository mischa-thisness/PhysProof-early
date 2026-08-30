# The LEI Audit — Consolidated Decision Package (legibility · educational value · interestingness)

> One document, one approval session, per the s887 precedent
> (`META/reform-package-2026-08-26.md`): the queue's measured failure mode is
> attrition (31 proposals expired lifetime; silence = rejection at 30 days), so
> every legibility item ships here with an explicit default, each decidable
> against a **visible artifact already in the tree** — the mechanical
> instrument (`make lei`, `.lei-audit.json`, `reports/lei-audit-2026-08-29.md`)
> and the rated sample (`reports/lei-audit-2026-08-29/`). Mark each box, or
> reply with the numbers and yes/no.
>
> Origin: Mischa's directive at `/effort max` — "legibility, educational
> value, interestingness audit" — with three scoping decisions recorded in the
> plan: all six surface families; readers prioritized = curious visitor, Mischa,
> physicist/mathematician peer, the project's own agent reader; **no content
> edits in the audit run** (every fix, even Level 1, is filed here).
> Full findings: `META/lei-audit-2026-08-29.md` + `META/lei-audit/`.
> Filed as **LEI-A = `prop-2026-08-30-001`** (one L3 proposal referencing this file)
> and **LEI-B = `prop-2026-08-30-002`** (one L2 tooling batch under the s837 blanket,
> listed for the audit trail).

## The diagnosis in one paragraph

Every instrument the project owns asks *is this true / is this honest*; none
asks *can a reader follow it, learn from it, or care*. Measured across all six
reading surfaces the shape is the same: **the most interesting content is placed
least legibly, and the legibility instruments measure presence, never
comprehension.** the Lean-native module doc (`/-!`, what hover and doc-gen show) opens
only 1 of 399 files (median line 143; 42 files have none) — although 242 of 399
files do carry prose exposition within their first 40 lines, 270 of them inside
the `@dashboard` YAML block after a `---` line (the instrument's first run
corrected the planning-stage claim; both readings are reported); 43 % of 4,770 insider tokens (`s888`,
`road-003 U4b`, `prop-…`) sit inside the hover docstrings; 27 % of files carry no
worked example; the journal scorer is saturated (16 of the last 18 at 100/100
while shrinking) and its `specificity` dimension rewards jargon; the glossary is
531/531 plain-language covered yet has no "where this breaks" convention and
leaks `s###`; `/` and `/live` — the default landings — carry no orientation
text; a one-character default in `scripts/emit.sh` makes the general-audience
`explain` rung unreachable; the session docs contract is 40 files / 814 KB
(~203 k tokens) and its own manifest records a median of zero mandated docs read
per session before the transcript verifier existed.

## What already ran (no decision needed — blanket-L2 tooling under s837, landed s889)

- `scripts/lei_lib.py` + `scripts/lei-audit.py` — the report-form instrument:
  six collectors, declared normalization maps (`calibrated: false` until the
  judged overlap says otherwise), a mutation-proved self-test
  (`make lei-selftest`: two-sided fixtures, an illegible negative control, four
  mutants that must flip, determinism, schema) and three manual cp-and-plant
  checks. `make lei` prints the per-surface summary; `make lei-run` recomputes.
  **Not** in `INTEGRITY_CHECKS`; promotion is a separate decision after three
  clean runs.
- The first run measured the instrument (five detector bug classes fixed before
  a number was recorded — `instrument.first_run_bug_classes`).
- The rated sample (anchored, persona-hatted, waves ≤ 6), the adjudication
  with its "findings rejected on re-verification" section, and the synthesis.

## The decisions

Level key: **L1** executes after this pass · **L2\*** blanket-authorized
tooling (DIRECTIVES s837; executes next session, journal + live-feed record) ·
**L2** not under the blanket · **L3** propose-and-wait. Nothing below edits a
Lean *statement*, a public *count*, a permanent-by-design sorry, a past
heartbeat, a journal, or a paper's thesis.

### A1 — Renderer keys for the counts that rot  `[ ] yes  [ ] no`
**Default: YES (L2\* keys + L1 marker swaps).** Add `journals`, `papers`,
`docs-mandated`, `glossary-entries`, `proof-kinds` to `scripts/update-doc-state.py`
RENDERERS (25 keys today) and make sure `docs/QUICKSTART.md` is a target (0
markers today); mirror the rule in `check-doc-freshness.py`. Evidence:
QUICKSTART's door says "176 benchmark theorems / 20 focused reference docs /
306 session journals / Two paper sources" (live 235 / 33 / 888 / 12);
"seven/six/twelve papers" across PITCHES / README / papers-index; the glossary's
`TestablePrediction` entry says "56 files, 198 predictions" one line above the
AUTO-STATE 235/68. `check-doc-staleness.py` knows only session numbers and
sorry/axiom counts, so none of these can fire today. ~60 LOC + 8 marker edits.

### A2 — The README front door  `[ ] yes  [ ] no`
**Default: YES (L1; your review requested — it is the public face).** A
"Start here" block at the top; the six honest-count kinds and PLG defined on
first use; the duplicated ~500-word paragraph (README:394 ≈ :527) collapsed; the
22 `s###` + 15 "session N" tokens moved into a history trailer; CONTRIBUTING's
"Where to look next" lifted above "The one rule". Evidence: README defines
`sorry` and nothing else; `grep -iE "start here|new here"` → 0. ~120 lines.

### A3 — Ledes for `/` and `/live` + a re-openable welcome card  `[ ] yes  [ ] no`
**Default: YES (L2).** The two default landings drop a visitor into a
283-node graph and a telemetry feed with no persistent orientation text; the
welcome card is three sentences, graph-only, dismissed forever. Lede copy in the
PLG voice with a `breaks` clause, as the atlas guide already does. ~80 LOC in
`dashboard/src/html/client-app.js`.

### A4 — Module-header convention  `[ ] yes  [ ] no`
**Default: YES (L1 text).** Amend CONTRIBUTING.md:77-80 (today: brevity only)
and PROTOCOLS.md § Documentation with the header template below (first comment
after the imports, before `@dashboard`). Evidence: only 1/399 files opens with a
Lean-native `/-!` (median line 143; 42 have none), while 270 files carry their
exposition inside the `@dashboard` block after `---` — invisible to hover and
doc-gen, which show `/-!` and `/--` only; the newest road files open their
`desc:` with `road-003 U3` and top the insider-density table
(DerivativeExtraction 32.8, UnitaryBundleLiftStatementAudit 31.4,
PlanarConnectionC1 27.8, SecondOrderExpansion 27.0, PlaquetteExpectation 25.3,
HaarPointExpectation 21.9 tokens per 1000 prose words). ~40 lines.

### A5 — The header lift  `[ ] yes  [ ] no`
**Default: YES (L2 refactor — comment reorder only, statements untouched).**
`scripts/lift-module-header.py` (self-tested, per-directory batches, a build
per batch) + `check-module-header.py` (report-only); headers authored for the 42
files with no `/-!` (2 of which — `Analysis/Matrix/KroneckerMulVec.lean`,
`Physics/Quantum/Pauli.lean` — have no exposition of any kind) and the newest
road files; for the 270 dashboard-body files the lift is a move, not new prose. The `@dashboard` **inserters**
(`enrich-references.py:665`, `apply-paper-links.py:123`) are re-run under test
first; the parsers pattern-match rather than anchor on line 1. 3–4 sessions.

### A6 — Insider-id policy for reader prose + a report-only linter  `[ ] yes  [ ] no`
**Default: YES (L1 text + L2\* linter).** Expand on first use; ≤ 1 id per
`/--` docstring and none in its first sentence; 0 in UI strings and glossary
bodies; unrestricted in NARRATIVE / REFERENCES / `-- NOTE:` / journals.
`check-insider-density.py` ships report-only; its first run is read against
source. Evidence: 4,770 tokens, 43 % in `/--`; 7.72 / 1000 words in the last 30
journals; `s###` ×13, `PVM` ×15, `MORE-audit` ×13, `D3a/D3b/D5x` ×10 in reader
strings. ~120 LOC.

### A7 — Glossary "where this breaks" clause  `[ ] yes  [ ] no`
**Default: YES (L1 content, 2–3 sessions via raters).** A `breaks` field on
the `.plain` card (the atlas `{text, conf, breaks}` shape), authored for the 531
entries from the blind re-rate sample. Evidence: no breaks convention in the
glossary while the atlas guide and the PLG cards both have one; of 383 Lean
PLAIN confidences, 370 sit in the "good" band (60–89), 11 "faithful", 2 "lossy"
(min 55, max 94) — almost no mass in the bands the protocol designed as the
honesty valve.

### A8 — Same-file contradiction sweep  `[ ] yes  [ ] no`
**Default: YES (L1, sequenced after A14).** WORKFLOW-MAP's "Quick mental
model" (contradicts its own s397 text), DASHBOARD-GLOSSARY "four bins" (six
since s888), QUICKSTART's four-kind table, PILLAR-COMPLETION-CRITERIA's mirror
(the JSON wins). STRATEGY's Riemann line is already covered by D1's execution.
~150 lines.

### A9 — Papers: ledger row, render plumbing, plain-terms boxes  `[ ] README row  [ ] render plumbing  [ ] boxes: awareness  [ ] in-verse  [ ] chiang-reply  [ ] cyclic-universe  [ ] compression  [ ] validation-as-proof  [ ] proof-indigestion  [ ] language-of-thought  [ ] common-model`
**Defaults: README row YES (L1) · render plumbing YES (L2\*) · boxes: your
call per paper (L3 — additive, each with its own PLG confidence).** Evidence:
`Papers/README.md` omits `einselection-coarse-grained`; the render audit has
been RED 225/250 since 2026-08-17 (25 `kv_populate_failed` module renders);
"In plain terms" boxes exist at any density in 3 of 12 papers. The masthead
item is `prop-2026-08-19-001`, cited not duplicated.

### A10 — Status-doc "§0 one-line answer" blocks  `[ ] yes  [ ] no`
**Default: YES (L1, after A14).** `§0` answer + "What this is NOT" + "Last
verified: sN" for LAND-CRITERIA, AXIOM-DISCHARGE-PROTOCOL, RIGOR-DETECTORS,
DASHBOARD-GUIDE, BRIEFING-SYSTEM — the QUANTUM-GRAVITY-ROADMAP shape, which is
the corpus's best-read doc. Evidence: banner-supersedes-body (LAND-CRITERIA,
MATHLIB-BLOCKERS), correction-by-accretion (AXIOM-DISCHARGE-PROTOCOL),
chronological appendix accretion (RIGOR-DETECTORS, DASHBOARD-GUIDE 72 KB).

### A11 — `/lessons` synthesis  `[ ] yes  [ ] later`
**Default: LATER (L2 view redesign, 2 sessions).** Replace the 5,000+
journal fragments bucketed by journal headings with curated cards in the
Symptom / Wrong reflex / Root cause / Fix / Origin form (PROOF-PATTERNS H1–H6,
COERCION-DISPLAY-PATTERNS). Feed the `.file-confidence` `documentation` axis (a
constant "pass" since s498) from the LEI per-file score at the next re-rate.

### A12 — Tour narration authored  `[ ] yes  [ ] no`
**Default: YES (L2\* mechanism + L1 content).** A `pathways[].stops[].narration`
field with `desc` fallback in `scripts/build-proof-atlas.py:2491`; 13 chapters'
narration authored. Evidence: every guided tour narrates with
`truncate_words(node.desc, 160)` from `.sorry-db`.

### A13 — Journal scorer  `[ ] yes  [ ] no`
**Default: YES (L2\*).** Persist `.journal-quality.json` history; demote
`specificity` to report-only; add LEI columns **outside** the 100-point total.
Evidence: 16 of the last 18 journals score 100/100 while shrinking 11.6 → 8.5 KB;
`specificity_score = min(15, 15·backticks/words/0.05)` rewards jargon; no score
is persisted, so the saturation was invisible.

### A14 — The always-load contract  `[ ] a  [ ] b  [ ] c  [ ] d  [ ] e  [ ] f`
**Defaults: all YES. L3 — this is the load-bearing item.** Evidence:
814,312 B ≈ 203.6 k tokens per session; the manifest's own record ("median 0 of
36 mandated docs read per session; 19 of 25 sessions read zero"); the
transcript verifier needed a *tiling* clause because DASHBOARD-GUIDE (72.7 KB)
exceeds the Read cap; CLAUDE.md § Reference Documents already declares two tiers
(21 "always-load" ≈ 469 KB) while `scripts/mandatory_docs.py` globs `docs/*.md`
into one; three mandated docs are named nowhere in CLAUDE.md (AXIOM-LEDGER,
RIGOR-DETECTORS, DISASTER-RECOVERY); MATHLIB-BLOCKERS-REPORT is listed
reference-only yet mandated; ARC-289-299 declares itself "not maintained";
PILLAR-COMPLETION-CRITERIA contradicts the charter. Boxes:
- (a) CLAUDE.md's "Always-load" heading becomes the contract — an explicit
  `SESSION_TIER` list replaces the glob.
- (b) new `docs/*.md` land in the reference tier; promotion to core is the L3
  act (today the glob makes every new doc Level 3 by accident).
- (c) retire MATHLIB-BLOCKERS-REPORT and ARC-289-299 to `docs/archive` with
  `docs/audit-archive/STALE.md` entries (precedent: FOCKSPACE-BLUEPRINT, s329).
- (d) a core-tier byte budget ≤ 400 KB, printed by `mandatory_docs.py --json`
  and the briefing.
- (e) a read-this-first ordering (QUICKSTART → CLAUDE → AUTONOMY/DIRECTIVES →
  PROTOCOLS/OPERATIONS → topical), rendered in the briefing.
- (f) `docs/LEGIBILITY-PROTOCOL.md` (< 500 lines) created in the reference tier
  as the long-run home of the house style below.

### A15 — `explain` depth default  `[ ] yes  [ ] no`
**Default: YES (L2\*, two lines).** `scripts/emit.sh:413` `DEPTH="${4:-2}"` →
`1` (and `:593`); align DASHBOARD-GUIDE's event table. Evidence, verified at
source: the renderer at `client-app.js:15274` documents depth 1 as the default
but a value always arrives, so no `explain` event reaches the Intuitive rung
unless authored with an explicit `1`; 217 explain events all time.

### A16 — PLG plumbing  `[ ] yes  [ ] no`
**Default: YES (L2\*).** Repair the `.plg-confidence.json` parse default
(619/623 "lossy", stale since 2026-06-23); make the journal stub emit the
canonical `Analogy confidence: N/100` line; print the `--plg-gate` result at
`make end` without blocking; default the heartbeat helper to
`<!-- plg: conf=N -->`. Prospective only — past heartbeats are immutable
(AUTONOMY invariant 5). Evidence: 2 of 5 recent journals fail the gate on line
*format* alone; over the whole post-#400 population only 105 of 224 heartbeats
carry a marker in a recognized form, and the twelve most recent (611–622) all
lack one — `heartbeat-lint` reports 18 missing because it scans only its
recent window.

## House style (recommendations; only presence checks may ever gate, after three clean runs)

**Lean module header** — first comment after the `import`s, before `@dashboard`:
```
/-! # <Title in words>
One-line answer: <what this file establishes or refutes, no ids>.
## Main definitions  `foo`, `bar`
## Main results      `baz` — <one clause each>
## Why this matters  <physics or road context, plain>
## Where it breaks   <the honest seam: open sorrys, refuted axioms carried, scope limits>
Provenance: s826, road-003 U3  (ids live here, not in the sentences above) -/
```
**Status docs** — `§0` one-line answer + "What this is NOT" + "Last verified: sN".
**Lessons** — Symptom / Wrong reflex / Root cause / Working pattern / Origin.
**Insider ids** — expand on first use; ≤ 1 per `/--` docstring and none in its
first sentence; 0 in UI strings and glossary bodies; free in NARRATIVE /
REFERENCES / `-- NOTE:` / journals.
**PLG canonical forms** — journals `Analogy confidence: N/100` +
`Breaks down where:`; heartbeats `<!-- plg: conf=N breaks="…" -->`; Lean
`/- PLAIN … confidence: N / breaks: … -/`; the inline parenthetical stays
accepted and is never emitted by tooling.
**The principle-caption rule generalized** (SVG-PROTOCOL commitment 4): every
module header and glossary entry carries one plain *why* sentence and a
`Where it breaks` clause.

The cautionary tale printed beside every recommendation: the journal scorer's
saturation — 5 % backticks = 15/15, 16 of 18 perfect scores while journals
shrank, nothing persisted. Scored quantities (density, confidence values,
interestingness) stay report-only forever; the PLG protocol's own rule — *the
strength of the analogy is not graded, only the honesty of its disclosure* — is
the design principle.

## What must not change

Permanent-by-design sorrys (26); past heartbeats (invariant 5); past journals
(invariant 7); paper theses and the §8 admissions; Lean *statements* (every Lean
item above reorders comments only); public counts; the honest-count taxonomy.

## Process experiments logged with this package

- `lei_reader_prose_insider_density` — baseline 7.72 / 1000 words, direction
  lower, horizon 10 sessions.
- `mandated_docs_bytes` — baseline 814,312, direction lower, horizon 6 sessions
  (falsifier: unchanged means the contract decision stalled or was rejected —
  retire the item, do not re-file).
- `journal_quality_100_share` — baseline 0.89, direction lower after A13
  (falsifier: still ≥ 0.8 with shrinking median bytes means the scorer is still
  saturated — cap more dimensions).
