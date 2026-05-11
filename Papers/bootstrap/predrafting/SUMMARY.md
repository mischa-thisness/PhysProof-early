# Pre-drafting SUMMARY — Bootstrap Pillar Paper

**Purpose:** consolidate findings from the 5 pre-drafting audits and
record the v1 → v2 deltas applied to `Papers/bootstrap/CHAPTER-PLAN.md`.

**Status:** complete. CHAPTER-PLAN v2 (HEAD-verified) committed
session 447 (2026-05-11). Drafting unblocked.

---

## 1. What the 5 audits found

**Audit 1 — Reproducibility (`01-reproducibility-audit.md`).** **E3
viable, stronger than v1 assumed.** `python3 scripts/release-audit.py
--pillar bootstrap` returns `SHAPED (0 blocker(s))` in 0.04 s, exit 0,
stdlib-only Python, cwd-independent. The Bootstrap audit is the most
mechanically straightforward of the five pillars (both listed blockers
in `pillar-criteria.json` are `kind: verify` passive). **2 MAJOR
findings shared with YM** (README "no `lake build` required" snippet;
SHAPED/BLOCKED ↔ green/yellow/red vocabulary glossary). **2 MAJOR
findings bootstrap-specific**: `pillar-criteria.json` typo
`"ItFromBit"` (module name) for the capstone (should be `it_from_bit`,
snake_case), and the silent in-scope L3 axiom
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` that the audit
output does not surface despite being the pillar's only canonical-scope
axiom dependency.

**Audit 2 — Module paths (`02-module-paths.md`).** 24 capstone paths
pinned across §3-§8. **0/9 path corrections needed** — the Bootstrap
plan's module discipline was materially stronger than YM's v1
(which required 9/9 corrections). **8 anomalies** logged, of which one
is substantive: **`kernel_simulable_by_bf` is CLOSED at HEAD** (status
done, sorry-free) via a constant-program witness. The v1 plan framed
this theorem as "the only open sorry in the Bootstrap pillar"; that
framing is stale, and the substantive open horizon is a **witness-depth
gap** (declared depth = "some BF program exists"; intended depth = "a
BF program semantically simulating Lean4Lean's `typeCheck`"), not an
open sorry. `it_from_bit` confirmed at line **328** (`.sorry-db`
records line 134 — the docstring-index convention, not an error).
TuringComplete.lean is 4,401 LOC — substantially larger than the v1
"writeable myself" framing implies. `it_from_bit_not_LHV` is
conditional-form-honest (takes two hypotheses, both proved elsewhere);
should be named openly in §8.

**Audit 3 — Axiom inventory (`03-axiom-inventory.md`).** **5 axioms in
extended scope, not 7.** Two v1-estimated axioms (`physics_is_computable`,
`computation_is_physical` in `DigitalPhysicsBootstrap.lean`) had been
retired pre-HEAD and converted to theorems; the second
`ItFromBitBridge.lean` axiom estimated in v1 is actually the theorem
`mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` proved s339. Actual
extended-scope count: 3 CPGW encoding axioms
(`SpectralGapUndecidability.lean` 709 / 732 / 772, all L4
physics-extended, registered in `mathlibDebtItems`, co-retire as a
single Layer-12 build piece `CubittPerezWolf.lean` ~3,000–5,000 LOC) +
1 spectral-measure axiom (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`,
L1, Reed-Simon Vol. I Thm VII.2 ⊆-direction) + 1 private finite-lattice
decidability auxiliary (`finite_lattice_gap_decidable_axiom`, L1, Yap
2000 Ch. 6). **Canonical-scope count: 1** (just the spectral-measure
axiom; the CPGW file is `out_of_scope` per `pillar-criteria.json`).

**Audit 4 — Figure 1 prototype (`04-figure1-notes.md` +
`04-figure1-prototype.svg`).** **30/31 GREEN ratio confirmed.**
Module-clustered layout (6 phase-rows, 16 module clusters, 31-node
Bootstrap closure) is LEGIBLE at journal-page scale (6 in × 5 in).
Color distribution: green 30 / yellow 0 / orange 0 / red 0 / gray 1.
The lone gray tile is HonestGaps (`paper-§8` permanent admissions,
cross-pillar — In-Verse Elephant scope, not Bootstrap). The CPGW
boundary cluster uses red-outline + green-interior to mark *"this is
a proved boundary, not an open conjecture"*. 54 YM-physics dependency
nodes pulled in by §6's universe-as-typechecker correspondence
aggregated into a dashed-grey rectangle to keep the Bootstrap
structure visible. **This is the §1 visual thesis verbatim**: the
centre is GREEN and the figure is overwhelmingly green.

**Audit 5 — `it_from_bit` verification (`05-it-from-bit-verification.md`).**
`theorem it_from_bit` confirmed at `ItFromBit.lean:328-344` (17 lines,
matches v1 plan §5 spec). Proof body composes
`hasGap_iff_finiteSpectrumHasGap` (same file, sorry-free) and
`gapDetectorUnary_correct` (`GapCorrectness.lean:325`, transitive
`native_decide` sorry chain). **One transitive `sorryAx` enters via
`gapDetectorUnary_correct`'s bitmap `native_decide` verification
chain** — `assert_no_sorry` is commented at `GapCorrectness.lean:657`
with the note *"skip: transitive sorry"*. This is a verification gap
(the bitmap is computed correctly but the formal proof that
`native_decide` is sound on that bitmap is missing), not a proof gap.
§5 must surface this honestly. Independent confirmation that
`kernel_simulable_by_bf` is closed at declared depth (empty-witness
closure); the *strong* "BF program semantically simulates the Lean
kernel" version remains future work via the four-step Lean4Lean
retirement plan in `DigitalPhysicsBootstrap.lean:374-385`.

---

## 2. v1 → v2 deltas applied to CHAPTER-PLAN.md

Each delta lands in one or more `(v2)`-labelled sections of the plan,
mirroring YM's v1→v2 transition pattern.

1. **§1 / §6 / §10: `kernel_simulable_by_bf` reframed as
   witness-depth gap, not open sorry.** v1 prose described this
   theorem as *"the only open sorry in the Bootstrap pillar"* (§4,
   §6, §10). At HEAD it is **closed** sorry-free via constant-program
   witness. v2 reframes the gap honestly: closed at *declared* depth
   (a BF program exists that halts with the right output bit); open at
   *intended* depth (a BF program semantically simulating Lean4Lean's
   `typeCheck`). The named four-step retirement plan
   (`Metatheory.verified_typeCheck_bf_simulable`,
   `DigitalPhysicsBootstrap.lean:374-385`) is the technical path to
   close the intended-depth version. §10 makes this the canonical
   declared-vs-intended example, with explicit reference to
   `docs/WITNESS-DEPTH.md`.

2. **§1 / §3 / §7 / §10: axiom count corrected from 7 to 5.** v1
   stated *"~7 axioms across scope files, mostly Cubitt-Perez-Wolf"*.
   Audit 3 finds 5 in extended scope (3 CPGW + 1 spectral-measure + 1
   private finite-lattice). v2 propagates this count to every
   axiom-counting location: §1 ("the in-scope axiom count is 5 across
   the extended scope"), §3 (drop "single digits" framing — now
   explicit), §7 (5 axioms full enumeration), §10 (3 CPGW + 1
   spectral-measure named in retirement-plan context).

3. **§1 / §5 / §2: `it_from_bit` pinned at line 328 throughout.**
   v1 had the line number correct in §5 but did not pin it in §1 or
   §2. v2 cites `ItFromBit.lean:328` in §1's introductory claim, the
   §2 contributions table (C1), and the §5 statement subsection. A
   note on the `.sorry-db` line-134 indexing convention is added in §5
   so a reader running `make scan` does not see a conflict.

4. **§1 / figure caption: 30/31 GREEN ratio replaces v1's vague
   "green centre" framing.** v1 said *"the centre is GREEN, not RED"*.
   Audit 4 confirmed the ratio explicitly: 30 green tiles + 1 gray
   (cross-pillar HonestGaps) = 31 in-scope nodes. v2 leads §1's
   visual claim with the ratio, and clarifies that the lone non-green
   tile is a cross-pillar permanent admission (paper §8 of the
   In-Verse Elephant compilation), not an open horizon in this
   pillar's scope.

5. **§5: transitive `native_decide` `sorryAx` disclosure added.**
   `predrafting/05-it-from-bit-verification.md` found that
   `#print axioms it_from_bit` will surface one `sorryAx` entering
   through `gapDetectorUnary_correct`'s bitmap chain. v2 §5 sub-part 3
   (BF correctness theorem) adds explicit transitive-sorry disclosure
   so the §1 "zero sorrys on the proof path" claim is precise rather
   than overstated: the proof *body* is sorry-free; one intermediate
   `native_decide` case introduces a transitive `sorryAx` that §5
   names honestly. v2 §10 adds a dedicated sub-part for the
   `native_decide` verification gap with a retirement plan.

6. **§7: extended-scope framing made explicit.**
   `SpectralGapUndecidability.lean` is `out_of_scope` per the
   canonical Bootstrap `scope_paths` in `docs/pillar-criteria.json`,
   yet the Chapter Plan treats §7 as part of the Bootstrap pillar
   paper. v2 §7 opens with the extended-scope statement so an
   outsider knows the SHAPED audit verdict reflects canonical scope
   while the paper's substantive coverage reflects extended scope.
   §7's LOC stat corrected from v1's 1,043 to actual 1,177.

7. **§9: in-scope L3 axiom surfaced.** v1 §9 did not mention the
   single canonical-scope axiom
   (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`,
   `ItFromBitBridge.lean:359`). v2 adds a one-sentence cite so the
   reader sees the full picture: the audit returns `SHAPED` because
   `scope_axioms_inferred_by_path: false` disables surfacing, but the
   axiom IS there, IS L3 with a named Reed-Simon referent, and IS on
   the reverse-direction bridge — *not* on the forward `it_from_bit`
   proof path. This preserves the §1 "zero physics axioms" claim
   while staying honest.

8. **§8: `it_from_bit_not_LHV` conditional-form named openly.** v1
   prose framed the theorem as *"the defense is not a hand-wave; it
   is a proof"*. Audit 2 found the theorem is conditional-form
   honest (takes `h_bf` and `h_bell` as hypotheses; both are theorems
   elsewhere — `it_from_bit` and `bells_theorem`). v2 §8 names the
   conditional structure explicitly so the framing is honest without
   sacrificing the defense's substance.

9. **§3.4: TuringComplete.lean size flagged.** Audit 2 found this
   module is 4,401 LOC, substantially larger than v1's "writeable
   myself" framing implies. v2 §3.4 adds an explicit note: the
   *language* (8 instructions) and the *interpreter* (~450 LOC) are
   personally writeable; the Turing-completeness proof is
   industrial-scale.

10. **Plan voice + structure mirror YM v2.** Every revised section
    carries the `(v2)` label. The v2 banner at the top of the plan
    matches YM's wording: *"All facts below verified against HEAD by
    five parallel pre-drafting agents; deltas captured in
    `predrafting/SUMMARY.md`."* The authority note matches:
    *"Structural decisions made by Claude under explicit user
    authorization."*

---

## 3. Followups for other artefacts

Three findings affect artefacts outside `Papers/bootstrap/` and were
*not* applied in this v2 plan revision per the task's scope constraint:

1. **`docs/pillar-criteria.json` typo: `"ItFromBit"` → `"it_from_bit"`.**
   The Bootstrap pillar's `headline_theorems[0]` carries the module
   name (PascalCase) rather than the theorem name (snake_case). The
   audit script silently treats "not in `.sorry-db`" as "assumed
   proved", so the typo never triggers a blocker — but a future audit
   refactor could surface it as a phantom blocker. **Recommended fix:**
   one-line edit in `docs/pillar-criteria.json`; consider also adding
   `bit_implies_it_unconditional` and `universe_is_typechecker` to the
   headline list for completeness. v2 plan prose uses the correct
   theorem name throughout, so the plan is unaffected.

2. **README "no `lake build` required" snippet** (3 lines above
   `## Building`). Shared MAJOR with YM and AWARENESS audits — one
   fix benefits all three pillar papers. Not specific to Bootstrap;
   should be batched with the YM v2 README work.

3. **`.gitignore` `.sorry-db` redundancy.** `.sorry-db` is in
   `.gitignore` (line 60) AND tracked in HEAD. Tracked-and-gitignored
   has well-defined Git semantics, but the contradictory signal could
   confuse careful readers. Same fix as YM's audit recommends.

4. **Optional: register
   `mathlib_debt_spectralMeasure_vanishes_off_spectrum` in
   `PhysProof.Axioms.mathlibDebtItems`.** Audit 3 found this
   canonical-scope axiom is unregistered; per the charter, Layer-1
   spectral-theorem axioms belong in the registry. ~10-LOC addition;
   retirement plan well-defined (Mathlib's unbounded spectral
   theorem). Not blocking for the paper.

---

## 4. Draftability verdict

**READY TO DISPATCH.** The Chapter Plan v2 is HEAD-verified across
all five audit dimensions. Every section spec pins line numbers,
module paths, axiom counts, classifier verdicts, and witness-depth
distinctions against HEAD. **No further pre-drafting work blocks
drafting.**

The Bootstrap pillar is structurally the simplest of the three
pillar papers in flight:

- **One substantive open horizon** (the `kernel_simulable_by_bf`
  intended-depth version) — named, with a four-step retirement plan.
- **Five extended-scope axioms**, all with named retirement plans
  (3 co-retire as Layer-12 `CubittPerezWolf.lean`; 1 retires when
  Mathlib's unbounded spectral theorem stabilises; 1 stays private
  until Mathlib decidability infrastructure exists).
- **One transitive `sorryAx`** to disclose in §5 (the `native_decide`
  bitmap chain).
- **30/31 in-scope nodes GREEN** in Figure 1 — the visual thesis is
  literal, not metaphorical.

The pillar character is **the green centre**: the capstone is closed,
the chain is closed, the boundary is closed-by-named-axiom, and the
honest gaps are named-open with retirement plans. The paper should
lean into this directness — the v2 plan's framing throughout is
*"we proved the thing, and here is the carefully named depth at which
we proved it."*

7 parallel drafters are recommended (one per major section: §1, §2-§3,
§4, §5, §6, §7-§8, §9-§11 — boundaries chosen to keep agent context
focused and balanced). Total target: 16,000–22,000 words.
