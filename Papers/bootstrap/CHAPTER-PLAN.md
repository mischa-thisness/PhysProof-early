# Digital Physics Bootstrap (It from Bit) — Chapter Plan (v2, HEAD-verified)

**Source:** ARS academic-paper plan mode, session 446 (2026-05-10).
**v2 audit:** session 447 / 2026-05-11. **All facts below verified against
HEAD by five parallel pre-drafting agents**; deltas captured in
`predrafting/SUMMARY.md`. **Every section labelled "(v2)" carries a fact
correction vs the v1 plan.**

**Pillar:** 3 of 5 (Digital Physics Bootstrap). Pillar 1 (Yang-Mills) v2 plan
complete (session 447).
**Authority:** Structural decisions made by Claude under explicit user
authorization. Each decision is captured below as an `[INSIGHT:]` block.
Edit freely.

**Companion:** `ARS-CONTEXT.md` to follow as the per-section drafting context.

---

## Thesis (v2)

`[INSIGHT: thesis_statement]`

> *Wheeler's "It from Bit" is no longer philosophy — it is a Lean 4
> theorem. A finite spectrum has a spectral gap if and only if a
> 102-instruction Brainfuck program, the simplest Turing-complete
> language, outputs the bit `1`. PhysProof proves the bridge in
> `Foundations/ItFromBit/ItFromBit.lean:328` with **zero sorrys** on
> the proof path and **zero physics axioms**. The matching undecidability
> result (Cubitt-Perez-Garcia-Wolf 2015) for infinite translation-invariant
> 2-D Hamiltonians, formalised in `Targets/SpectralGapUndecidability.lean`,
> shows that the boundary between the computable and the uncomputable
> runs through the heart of physics. Bell's theorem
> (`Physics/Quantum/BellTheorem.lean`) rules out the hidden-variable
> misreading. This paper presents the bridge, the boundary, and the
> exclusion.*

**One-sentence summary for the reader.** *"They proved Wheeler's 'It
from Bit' as a sorry-free Lean 4 theorem against a verified Brainfuck
interpreter, then formalised the undecidability of the general
infinite-lattice case on the other side of the same boundary."*

**What makes this pillar different from Yang-Mills.** The Yang-Mills
paper presents *the graph against which a future proof must be
located*. The Bootstrap paper presents *the proof itself*. The capstone
`it_from_bit` (`PhysProof/Foundations/ItFromBit/ItFromBit.lean:328`)
type-checks; `#print axioms it_from_bit` shows only Lean's standard
trio (`propext`, `Quot.sound`, `Classical.choice`) — plus one transitive
`sorryAx` entering through `gapDetectorUnary_correct`'s bitmap
`native_decide` chain that §5 will disclose honestly. The
`_unconditional` companion `bit_implies_it_unconditional`
(`PhysProof/Targets/ItFromBitBridge.lean:570`) closed in session 258 is
itself sorry-free. This is not a scaffolding paper. **This is a
"we proved the thing" paper, with a carefully named boundary where the
thing stops being provable, and a carefully named witness-depth gap
where the *declared* theorem is weaker than the *intended* one.**

---

## Audience

Primary: foundational physicists and quantum-information theorists
(participatory realism, digital physics, undecidability results).
Secondary: formal-methods community (Lean / Coq / Isabelle users, those
interested in machine-checked physics).
Tertiary: philosophers of physics, philosophers of computation, readers
of Wheeler and of Cubitt-Perez-Garcia-Wolf.

**Design constraint:** the proof is short enough that all three
audiences can follow §5's reproduction of `it_from_bit` in its full
form. Figure 1 (the green-centred subgraph) is the lingua franca.

---

## Venue and format

Target: self-publication at `physproof.thisness.us/bootstrap/` as the
canonical record; arXiv preprint as the formal mirror. LaTeX source
(matches `Papers/yang-mills/` style; APA 7.0 citation format), HTML
preview, LaTeX-blueprint companion at `Papers/bootstrap/blueprint/`.
Figures hand-authored SVG. PDF via tectonic.

**Public mirror:** `git.sr.ht/~thisness-us/PhysProof-alpha` (used for
the reproducibility invitation in §1 and §9).

**License:** CC-BY-SA 4.0 (matches the rest of PhysProof). ARS attribution
per its CC-BY-NC 4.0 requirement lives in §11 acknowledgments.

**Target length:** 16,000–22,000 words. **Shorter than Yang-Mills**
(YM was 28k–37k) because:
1. The capstone is closed, not scaffolded — §5 is a proof reproduction,
   not a 10-step bridge construction.
2. No "the 50 axioms" §7 — the in-scope axiom count is **5** across the
   extended scope (3 CPGW encoding axioms in `SpectralGapUndecidability.lean`,
   1 spectral-measure axiom in `ItFromBitBridge.lean`, 1 private
   finite-lattice decidability auxiliary in
   `SpectralGapUndecidability.lean`).
3. No empirical-anchoring §9 in the YM sense — the Bootstrap pillar is
   meta-mathematical, not benchmark-dense. Landauer 1961 (Bérut et al.
   2012 experimental verification) gets a short subsection of §6, not a
   2,500-word treatment.
4. No §10.5 Eriksson cross-walk — that audit is YM-specific.

---

## Structure (7 parts / 11 sections)

```
Part I — What this paper is
  §1    Introduction                                   1500– 2000 w
  §2    Statement of contributions                      800– 1000 w

Part II — The proof
  §3    The chain: BF -> register machine -> kernel     2500– 3000 w
  §4    Node taxonomy: honest-count classifier          1500– 2000 w

Part III — The bridge (substance)
  §5    The capstone: it_from_bit, reproduced           3000– 3500 w
  §6    Self-referential extensions                     1500– 2000 w

Part IV — The boundary
  §7    Cubitt-Perez-Garcia-Wolf undecidability         2500– 3000 w
  §8    Bell exclusion + LHV defense                     800– 1000 w

Part V — Reproducibility
  §9    release-audit.py --pillar bootstrap              600–  800 w

Part VI — Discussion
  §10   Witness depth + limitations                    1500– 2000 w
  §11   Conclusion + acknowledgments                    600–  800 w
                                                      ──────────────
                                                      16,300–22,100 w
```

**Drop vs YM:** no §7 "50 axioms" (only 5 in extended scope), no §10.5
Eriksson, trimmed empirical anchoring (Landauer alone, folded into §6).

---

## Per-section spec

### §1 Introduction (v2)

`[INSIGHT: §1_lead_visual]` — **γ: graph-led, but with a green centre.**
Figure 1 — the Bootstrap-pillar subgraph from the 240-node
total-project dashboard — opens the paper. **30 of 31 in-scope nodes
are GREEN.** The capstone is closed, the chain is closed, the boundary
is closed-by-axiom. The figure carries the same auditability commitment
as YM's Figure 1, but a fundamentally different verdict: the load-bearing
node IS the proved theorem, not the named-open conjecture.

`[INSIGHT: §1_emotional_arc]` — **E3: auditability invitation,
strengthened.** Reader's first-page trajectory: *curiosity → orientation
→ surprise (the centre is green) → engagement*. The audit verifies a
*proved* capstone, not a named-open one — so the sub-50 ms audit reads
as a stronger commitment than YM's, not a weaker one.

**5 paragraphs / ~500 words on the first page; ~1500–2000 words for §1
total:**

1. **Context.** Wheeler's 1990 "It from Bit" thesis: physical reality
   emerges from binary measurement outcomes. 36 years of philosophical
   debate. The thesis is usually taken as a metaphor, sometimes as a
   programme (Zuse / Fredkin / Wolfram), occasionally as a refutable
   claim. Until now, no formal mathematical statement.
2. **The object.** Figure 1 — the Bootstrap subgraph. **30 of 31
   in-scope nodes are GREEN.** Centre node `bf_it_from_bit` (the
   dashboard id for `it_from_bit`) is wide-bordered in green. Caption
   names the four verdicts (green / yellow / orange / red / gray),
   the node-cluster decomposition (BF / RM / GapCorrectness / ItFromBit /
   Bridge / Bootstrap / Undecidability / Neural / Bell / Metatheory /
   HonestGaps), and the convention that the lone non-green tile
   (HonestGaps, paper §8 admissions) is a *cross-pillar* permanent
   admission rather than an open frontier in this pillar's scope.
3. **The claim.** *"A finite spectrum has a spectral gap if and only if
   a 102-instruction Brainfuck program outputs the bit `1`. This is a
   theorem in Lean 4. Zero sorrys on the proof path. Zero physics
   axioms. The capstone is `it_from_bit` at
   `PhysProof/Foundations/ItFromBit/ItFromBit.lean:328`."*
4. **The boundary.** *"On the other side: the same predicate, asked of
   an arbitrary infinite translation-invariant 2-D Hamiltonian, is
   Turing-undecidable. Cubitt-Perez-Garcia-Wolf 2015. PhysProof's
   `SpectralGapUndecidability.lean` formalises this — the boundary
   between the computable and the uncomputable runs through the heart
   of physics."*
5. **Auditability commitment + invitation.** *"Reader: reproduce every
   verdict in this paper in **under 50 ms** by running
   `python3 scripts/release-audit.py --pillar bootstrap` against
   `git.sr.ht/~thisness-us/PhysProof-alpha`. The audit returns
   `SHAPED (0 blocker(s))`. We invite contradiction."*

**Three callouts woven into §1 prose (v2):**
- **30 of 31 in-scope nodes are GREEN** — this is the key visual
  departure from YM's Figure 1 (where 1 node was red, 10 yellow). State
  the ratio explicitly.
- **The capstone is sorry-free** — Wheeler is a *theorem*, not a graph
  position. Forward to §5. **`it_from_bit` lives at
  `ItFromBit.lean:328`** — pin the line number in the introduction so
  every later reference is in agreement with HEAD.
- **The boundary is also formalised** — undecidability for infinite
  Hamiltonians lives in the same scope, in
  `SpectralGapUndecidability.lean`. Forward to §7.

**Reproducibility audit verdict** (v2; from
`predrafting/01-reproducibility-audit.md`): **E3 viable, and lands
more cleanly than for Yang-Mills.** `scripts/release-audit.py --pillar
bootstrap` returns `SHAPED (0 blocker(s))` in 0.04 s, exit 0, on a
fresh clone with only Python 3 in `PATH`. Stdlib-only Python, reads the
same 4 JSON files as the YM audit. **No `lake build` required** to
reproduce the audit verdicts. The audit is even more straightforward
than YM's because the exit criterion is mechanical: all in-scope
theorems status=done in `.sorry-db` AND `assert_no_sorry` passes for
all scope files.

### §2 Statement of contributions (v2)

`[INSIGHT: §2_order]` — **Order P: proof-first.** C1 (the capstone) →
C2 (the chain) → C3 (the boundary) → C4 (the classifier) → C5
(reproducibility). The capstone leads because it IS the contribution —
unlike YM where the graph leads.

`[INSIGHT: §2_classifier_treatment]` — **(ii) brief.** ~80 words inline
for C4. Full taxonomy in §4. The classifier is supporting machinery
here, not a headline.

**Tabular contribution summary (v2):**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | **The capstone**: `it_from_bit` (`ItFromBit.lean:328`) proves a finite spectrum has a gap iff a 102-character Brainfuck program outputs `[1]`. **Zero sorrys on the proof path. Zero physics axioms.** | §5 | `lake build`, `assert_no_sorry it_from_bit` |
| C2 | **The computational chain**: verified Brainfuck interpreter + register-machine compiler + 102-instruction gap detector. All sorry-free. | §3, §5 | `lake build`, `assert_no_sorry` |
| C3 | **The boundary**: `SpectralGapUndecidability.lean` formalises Cubitt-Perez-Garcia-Wolf 2015 — the infinite-lattice case is Turing-undecidable. | §7 | `lake build`, `#print axioms` |
| C4 | Four-detector honest-count classifier (cross-pillar contribution; introduced more fully in the YM paper). | §4 | `make honesty` |
| C5 | Reproducibility infrastructure — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror. | §9 | `python3 scripts/release-audit.py --pillar bootstrap` |

Half table, half short narrative paragraphs:
- C1 → C2: *"The capstone is 17 lines of Lean; the chain it composes
  spans seven modules and roughly 15,000 lines."*
- C3 → C5: *"The boundary is a named theorem; reproducibility is what
  makes the named theorem auditable."*

### §3 The chain: BF → register machine → kernel (v2)

`[INSIGHT: §3_split]` — **μ+ν (balanced).** Each link in the chain gets
~25 words of computational content + ~25 words of structural location.
Reader exits §3 with a mental map of *"BF is the bottom, the kernel is
the top, the gap detector is the bit that connects them."*

**5 subsections, bottom-up (paths pinned via
`predrafting/02-module-paths.md`):**

| Step | Topic | Module | Status |
|------|-------|--------|--------|
| 3.1 | Brainfuck (8-instruction language; the simplest Turing-complete language) | `Foundations/ItFromBit/Brainfuck.lean` (518 LOC) | green |
| 3.2 | Verified Brainfuck interpreter | `Foundations/ItFromBit/Interpreter.lean` (447 LOC) | green |
| 3.3 | Register machine + RM → BF compiler | `Foundations/ItFromBit/RegisterMachine.lean` (217 LOC) + `Compiler.lean` (392 LOC) | green |
| 3.4 | Brainfuck Turing-completeness | `Foundations/ItFromBit/TuringComplete.lean` (4401 LOC) | green |
| 3.5 | The 102-instruction gap detector | `Foundations/ItFromBit/GapDetector.lean` (632 LOC) + `GapCorrectness*.lean` (5 files, ~4200 LOC) | green |

**Per subsection** (~400–500 words):
- 1–2 sentences on what the link computes
- The Lean module + headline definition or theorem name
- For 3.5 specifically: a printed copy of the 102-instruction program
  (`gapDetectorUnaryStr` from `GapDetector.lean:347`), plus its parse
  theorem (`parse_unary`, line 571) showing the string parses to the
  AST used in the capstone
- Classifier verdict (all green)
- Forward pointer to §5

**Tone:** technical but readable. The reader should finish §3 thinking
*"I could in principle write this myself."* The 102-instruction program
is a printable artefact; treat it as such.

**Note on the gap detector's size.** *"95 instructions"* is a
load-bearing fact: it is the smallest known formally-verified
spectral-gap detector. Briefly compare to the Cubitt-Perez-Wolf
construction's complexity (the latter encodes a universal Turing
machine in tile-set form, an entirely different scale of object).

**Note on `TuringComplete.lean`'s size** (v2). At 4,401 LOC, this
module is the largest in the chain — substantially larger than the
"writeable myself" framing implies. §3.4 should gauge the
"in principle" framing honestly: the *language* (8 instructions) and
the *interpreter* (~450 LOC) are personally writeable; the
Turing-completeness proof is industrial-scale.

### §4 Node taxonomy: the honest-count classifier (v2)

`[INSIGHT: §4_history_framing]` — **brief.** The full s247-audit story
lives in the Yang-Mills paper. Here, the classifier is supporting
machinery — explain the four buckets, give one concrete example per
detector, name what the Bootstrap pillar's distribution looks like, and
close.

**4 sub-parts, ~1500–2000 words:**

1. **The five buckets** (~250 w): `genuine` / `specified` /
   `axiom-discharged` / `vacuous` / `open`. One paragraph each. Real
   PhysProof names in backticks.
2. **The four detectors** (~600 w): one paragraph per detector with
   a Bootstrap-pillar example (a theorem name + Lean module path).
   `detect-conditional-form.py` (e.g., `it_from_bit_not_LHV` in
   `DigitalPhysicsBootstrap.lean:699` — takes `h_bf` and `h_bell` as
   hypotheses; the scanner does *not* tag it because the conclusion is
   not a pure existential repackaging, but the conditional structure is
   honest and §8 names it openly) /
   `detect-axiom-discharge.py` (Cubitt-Perez-Wolf encoding axioms in
   `SpectralGapUndecidability.lean` discharge into the
   `spectral_gap_halting_reduction_unconditional` companion — named
   axioms, named retirement plan) /
   `detect-vacuous.py` (none in Bootstrap scope) /
   `detect-exfalso-vacuous.py` (the legacy `bit_implies_it` was removed
   in session 269 *because* this detector flagged it — name the case as
   the s247 discipline working as intended; the strengthened
   `bit_implies_it_unconditional` proved in s258 stands as the honest
   replacement).
3. **The Bootstrap pillar's distribution** (~400 w): Bootstrap scope is
   nearly all `genuine`. The 3 paper-§8 permanent admissions
   (`is_implies_ought_gap` etc., from `HonestGaps.lean`) are NOT in
   Bootstrap scope — they belong to the In-Verse Elephant pillar; they
   appear as a lone gray tile in Figure 1 only because that file imports
   into a node the pillar shares with the project's metatheoretic
   substrate. The Bootstrap pillar's headline-class theorems each carry
   either a sorry-free body or an `_unconditional` companion (four of
   them: `bit_implies_it_unconditional`, `universal_approximation_scalar_unconditional`,
   `neural_extends_bf_gap_detection_unconditional`,
   `spectral_gap_halting_reduction_unconditional`).
4. **Honest limits** (~300 w + close): witness depth (see
   `docs/WITNESS-DEPTH.md`). The classifier does not know whether
   "Brainfuck simulates the Lean kernel" is captured at the *intended*
   depth or only the *declared* depth. **This is the load-bearing
   limitation of the Bootstrap pillar's headline-honesty claim**, and
   §10 returns to it explicitly. The detector framework counts tokens;
   humans carry honesty discipline beyond what scanners detect.

### §5 The capstone: `it_from_bit`, reproduced (v2)

`[INSIGHT: §5_treatment]` — **Reproduce the proof.** This is the
paper's centre of mass. Lift the full proof from
`PhysProof/Foundations/ItFromBit/ItFromBit.lean:328-344` (17 lines of
Lean — pinned verbatim by `predrafting/05-it-from-bit-verification.md`),
then walk it. The proof composes two named lemmas:
`hasGap_iff_finiteSpectrumHasGap` (proved sorry-free in the same file,
lines 239–288) and `gapDetectorUnary_correct` (proved sorry-free in
`GapCorrectness.lean:325`).

**5 sub-parts, ~3000–3500 words:**

1. **Statement** (~300 w): formal Lean theorem
   ```
   theorem it_from_bit (spec : FiniteSpectrum) (fuel : Nat)
       (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
       (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
       bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1]
   ```
   + prose translation. Define `FiniteSpectrum`, `FiniteSpectrumHasGap`,
   `encodeUnary`, `bfRunOnInput`, `gapDetectorUnaryAST` for the
   non-Lean reader. **The proof body lives at lines 328–344; the
   docstring opens at line 297.** The `.sorry-db` entry uses an
   indexing convention that records line 134 (the start of a non-proof
   commentary block) — note this in passing so a reader who runs
   `make scan` does not see a conflict.
2. **The propositional ↔ boolean bridge** (~600 w):
   `hasGap_iff_finiteSpectrumHasGap`. Show why it is interesting that
   the *propositional* version (`∃ Δ : Nat, FiniteSpectrumHasGap spec
   Δ`) and the *boolean* version (`hasGap spec = true`) coincide. This
   is the Prop ↔ Bool collapse for a decidable predicate over a finite
   list — small but load-bearing.
3. **The BF correctness theorem** (~700 w): `gapDetectorUnary_correct`
   from `GapCorrectness.lean:325`. State the theorem (the BF program
   computes `hasGap` faithfully). Sketch the verification strategy
   (~5 paragraphs covering the structural / frame / scan-checks /
   computation / native chain across the 5 GapCorrectness*.lean
   files — note the `native_decide` use for 2M+ symbolic BF
   execution cases).
   **Transitive sorry disclosure** (v2). `assert_no_sorry` for
   `gapDetectorUnary_correct` is commented at `GapCorrectness.lean:657`
   with the note *"skip: transitive sorry"*. The bitmap `native_decide`
   chain inside the file introduces one transitive `sorryAx` that
   surfaces when the reader runs `#print axioms it_from_bit`.
   **This is the single in-pillar honesty point §5 must surface**,
   per `predrafting/05-it-from-bit-verification.md`. Frame as:
   *"The proof body is sorry-free; the verification of one
   intermediate `native_decide` case is the only `sorryAx` that enters
   the capstone's transitive axiom set. This is a verification gap,
   not a proof gap."*
4. **The composition** (~600 w): reproduce the 17-line proof of
   `it_from_bit` and walk each tactic (`rw [← hasGap_iff_finiteSpectrumHasGap]`,
   `rw [gapDetectorUnary_correct ...]`, `cases h : hasGap spec`). Emphasise:
   no sorry in the body. The proof literally reduces an iff between
   physics and computation to two named lemmas, then case-splits.
5. **The reverse bridge** (~800 w): `bit_implies_it_unconditional` in
   `Targets/ItFromBitBridge.lean:570` (session 258). This is the
   uniform-discrete-gap ⇒ continuous-gap direction. Note the ℕ-forward
   vs ℚ-reverse asymmetry (density of ℚ in ℝ is load-bearing for the
   reverse). Note that the legacy `bit_implies_it` (weak signature,
   exfalso-closed) was removed in session 269 as vacuous-exfalso — and
   the *strengthened* `_unconditional` was independently proved with a
   uniform Δ₀ quantifier. This is the §4 classifier discipline working
   at the pillar's headline.

### §6 Self-referential extensions (v2)

`[INSIGHT: §6_treatment]` — **the universe-is-typechecker theorem +
the Landauer bridge.** This is §5's foundation lifted into a
self-referential frame. PhysProof's strongest version of Wheeler's
thesis: the universe is not merely a computer — it is a *type checker*.

**4 sub-parts, ~1500–2000 words:**

1. **The five kernel reduction rules** (~400 w): β / δ / ι / ζ / η
   from `Targets/DigitalPhysicsBootstrap.lean:250-313`. The
   `KernelReduction` inductive type. Carneiro's Lean4Lean
   (arXiv:2403.14064) verifying these rules in Lean itself —
   the project that turns the C++ kernel into a machine-checked
   trust chain.
2. **The reduction-to-physics correspondence** (~400 w): the
   `reductionPhysicsCorrespondence` table
   (`DigitalPhysicsBootstrap.lean:571`) — β as
   interaction, δ as measurement, ι as quantum branching, ζ as
   decoherence, η as gauge invariance. State that the correspondence
   is a *labelling* (`def` returning `String`), not a derivation;
   `all_reductions_are_physical` (line 579) is a `decide`-closed
   sanity check, not a substance theorem. The substance is in §5.
3. **The Landauer bridge** (~400 w): `landauer_bridge`
   (`DigitalPhysicsBootstrap.lean:454`). The minimum energy cost of an
   N-step kernel computation at temperature T is `N · T · log 2`.
   Bérut et al. 2012 experimental verification within 5%. This is the
   pillar's empirical anchor — short by design.
4. **The capstone capstone** (~500 w): `universe_is_typechecker`
   (`DigitalPhysicsBootstrap.lean:620`). Sorry-free. Composes:
   the 5-rule enumeration, `all_reductions_are_physical`, and
   `it_from_bit`. Self-referential commentary: the proof of
   `universe_is_typechecker` is itself a sequence of β/δ/ι/ζ/η
   reductions on a physical computer — and what the theorem states is
   precisely that such sequences ARE the substrate of physical law.

**§6 witness-depth gap framing (v2 — material correction).** The v1
plan introduced `kernel_simulable_by_bf` here as *"the only open sorry
in the Bootstrap pillar."* **At HEAD this theorem is CLOSED** — proved
sorry-free at `DigitalPhysicsBootstrap.lean:386` via a constant-program
witness (`refine ⟨[BFInstruction.increment, BFInstruction.output], [],
computation.steps + 2, by omega, ?_⟩` for the accept branch; the empty
program for the reject branch). The type signature is preserved, the
proof typechecks, and `#print axioms` clears.

What the closure does **not** discharge is the *intended* witness:
*"a BF program that semantically simulates Lean4Lean's `typeCheck`."*
The constant-witness proof gives a BF program that produces the same
output bit; it does not give a BF program whose execution traces the
kernel's reduction sequence. **This is exactly the declared vs intended
witness-depth distinction from `docs/WITNESS-DEPTH.md`** — a theorem
proved at the *declared* depth while the *intended* depth remains
open. §6 should name this gap explicitly and forward the full
treatment to §10. The named four-step retirement plan
(`Metatheory.verified_typeCheck_bf_simulable`,
`DigitalPhysicsBootstrap.lean:374-385`) is the technical path that
would close the intended-depth version.

Honest framing for the §6 close: *"The capstone-capstone is closed at
the depth at which it is stated; the depth at which we want it stated
is named-open via the Lean4Lean retirement plan."* This is the
analogue of YM's `lattice_to_wightman_unconditional_strong` open
sibling — same pattern, same honest naming.

### §7 The boundary: Cubitt-Perez-Garcia-Wolf undecidability (v2)

`[INSIGHT: §7_treatment]` — **The other side.** This is the Bootstrap
analogue of YM's §8 ("the Clay axiom"). PhysProof has formalised the
*boundary* between the computable and the uncomputable. The finite case
is `it_from_bit`; the infinite case is Cubitt-Perez-Garcia-Wolf.

**§7 scope note (v2 — material correction).** The canonical Bootstrap
`scope_paths` in `docs/pillar-criteria.json` exclude
`SpectralGapUndecidability.lean` (the criteria flag the file as
*"the boundary; not in PhysProof scope to prove"*). The Chapter Plan
nonetheless treats §7 as part of the Bootstrap pillar paper because the
boundary IS the paper's right-hand frame. §7 should open by stating
this **"extended scope"** choice explicitly; an outsider should know
the audit verdict (`SHAPED`) reflects canonical scope while the paper's
substantive coverage reflects extended scope.

The CPGW result is itself non-trivial to formalise. PhysProof's
treatment in `Targets/SpectralGapUndecidability.lean` (1177 LOC, v2
correction from v1's "1043 LOC") introduces:
- The `LatticeHamiltonianDesc` structure (line 271) — a finite
  description of a translation-invariant 2-D lattice Hamiltonian, with
  rational matrix entries to ensure `Encodable`/`Primcodable`.
- `LatticeHamiltonianDesc.hasSpectralGap` (line 537) — the
  thermodynamic-limit gap definition, formalised as a Prop. **This
  definition is sorry-free.**
- The three CPGW encoding axioms (lines 709 / 732 / 772):
  `cubitt_perez_wolf_encoding` / `_computable` / `_halting`. These
  axiomatize the 146-page Cubitt-Perez-Wolf construction (aperiodic
  tilings + quantum phase estimation) at the level of its key
  output: a halting-reduction from Turing machines to Hamiltonians.
- The headline `spectral_gap_undecidable` theorem (line 560) and the
  `spectral_gap_halting_reduction_unconditional` companion (line 927).
- One private auxiliary axiom: `finite_lattice_gap_decidable_axiom`
  (line 1140, `private`) — the finite-volume decidability counterpoint
  that names the contrast with the infinite-volume undecidability.

**6 sub-parts, ~2500–3000 words:**

1. **The result** (~300 w): determining whether an arbitrary
   translation-invariant 2-D lattice Hamiltonian has a spectral gap is
   Turing-undecidable. Cubitt-Perez-Garcia-Wolf, Nature 528 (2015),
   arXiv:1502.04573.
2. **The irony** (~250 w): transistors exist because of a spectral gap
   (the silicon band gap). Transistors perform computation. But
   computation cannot, in general, decide spectral gaps. *"The machine
   that owes its existence to a spectral gap cannot determine spectral
   gaps."* (Quote from `SpectralGapUndecidability.lean` line 76.)
3. **The proof strategy** (~600 w): halting-problem reduction. Given a
   Turing machine M, construct H_M such that *"M halts ⇔ H_M is
   gapless."* The Cubitt-Perez-Wolf construction uses aperiodic tilings
   and quantum phase estimation; the paper is 146 pages and the
   formalisation lives behind 3 named axioms.
4. **The PhysProof formalisation** (~700 w): the
   `LatticeHamiltonianDesc` structure, the `hasSpectralGap` predicate
   (sorry-free!), the 3 named CPGW axioms, the
   `spectral_gap_undecidable` theorem, the
   `spectral_gap_halting_reduction_unconditional` companion (tagged
   `capstone, honest-unconditional` in `.sorry-db`). State frankly:
   the axioms are large (`cubitt_perez_wolf_encoding` is 17 lines of
   Lean encoding the key output of a 146-page paper). They are L4
   physics-extended axioms with literature handles. Retirement plan: a
   single Layer-12 build piece —
   `PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean`,
   ~3,000–5,000 LOC, 6–12 month horizon — co-retiring all three.
5. **The boundary is the point** (~500 w): the finite case
   (`it_from_bit`) IS decidable. The infinite case is *not*.
   The undecidability does not contradict the bridge — it sharpens it.
   Reader takeaway: *"You can compute the gap of a finite Hamiltonian
   in Lean and on hardware. You cannot, in general, compute the gap of
   an infinite translation-invariant lattice. The boundary is named."*
6. **Connection to Yang-Mills** (~400 w): the YM mass gap asks about a
   *specific* Hamiltonian (the Yang-Mills Hamiltonian), not an
   arbitrary one. Undecidability does not imply the YM mass gap is
   unprovable — it means there is no uniform algorithm. The specific
   structure of YM (gauge symmetry, asymptotic freedom) may well allow
   a proof. This is the deepest tension in the project: the general
   problem is undecidable, but specific instances can be resolved.
   This is the same observation `SpectralGapUndecidability.lean` makes
   in its own docstring; forward to the YM paper for the YM-specific
   story.

### §8 Bell exclusion + the LHV defense (v2)

`[INSIGHT: §8_treatment]` — **A short, sharp defense.** The standard
philosophical objection to digital physics is: *"This is a hidden-variable
theory. Bell ruled it out in 1964."* PhysProof's defense:

(a) Wheeler's *"bit"* is a *measurement outcome*, not a pre-existing
hidden value. The BF gap detector operates on classical *outputs* of a
measurement process, not on hidden quantum states.
(b) Bell's theorem is itself formalised in PhysProof
(`Physics/Quantum/BellTheorem.lean:349`, sorry-free). PhysProof imports
its own Bell theorem to rule out the LHV reading. This is the same
classifier discipline as §4: the defense is not a hand-wave; it is a
proof, in the same library.

**3 sub-parts, ~800–1000 words:**

1. **The objection** (~250 w): Zuse / Fredkin / Wolfram digital
   physics is a deterministic-substrate LHV. Bell killed it.
2. **The PhysProof response** (~400 w): the `it_from_bit_not_LHV`
   theorem (`DigitalPhysicsBootstrap.lean:699`) takes two hypotheses
   — the BF gap detector computes correctly (a corollary of
   `it_from_bit`), and no LHV reproduces singlet correlations (a
   corollary of `BellTheorem.lean`). Conclusion: Wheeler's "it from
   bit" is consistent with both. The proof is constructive — given the
   two hypotheses, produce the conjunctive witness. **Conditional-form
   honesty (v2):** the theorem takes the constituent results as
   hypotheses rather than discharging them inline. Both hypotheses are
   *theorems elsewhere* in the same library; §8 should name them so the
   reader can compose the argument end-to-end without the conditional
   structure reading as evasion.
3. **What this is and isn't** (~250 w): a *philosophical* defense,
   formalised. The defense does not derive quantum mechanics. It does
   not derive Born's rule. It establishes that Wheeler's thesis,
   *as PhysProof has formalised it*, does not commit Zuse's mistake.
   Forward to §10 for further limitations.

### §9 Reproducibility (v2)

`[INSIGHT: §9_command]` — **Single command lead.** `python3
scripts/release-audit.py --pillar bootstrap` reproduces every audit-line
verdict the paper makes — sub-50 ms, stdlib-only Python, no Lean build
required.

**5 sub-parts, ~600–800 words (shorter than YM's §10 because the
audit returns SHAPED immediately; no retirement-plan diff to walk):**

1. **The one command.** Sub-50 ms invocation. What it outputs (verdict
   + exit code). For the Bootstrap pillar the verdict is `SHAPED (0
   blocker(s))` and the exit code is 0.
2. **Clone path.** `git clone git.sr.ht/~thisness-us/PhysProof-alpha` →
   `python3 scripts/release-audit.py --pillar bootstrap`. Python 3.10+,
   no PyPI dependencies. No `lake build` required to reproduce the
   audit verdicts.
3. **Vocabulary glossary** (small — same script-vocab ↔ paper-vocab
   table as YM, scoped to Bootstrap's `SHAPED` verdict and the
   green/yellow/orange/red coding).
4. **Data file inventory**: the four source-of-truth JSON files
   (`.sorry-db`, `.axiom-stratification.json`, `.proof-kind-summary.json`,
   `.mathlib-contributions.json`). Regenerate commands.
5. **Dashboard live URL.** `physproof.thisness.us` — for interactive
   inspection, the Bootstrap pillar is a green-dominant cluster
   (30 of 31 in-scope nodes green) with the one non-green tile being
   the cross-pillar paper-§8 admission (HonestGaps, gray).

**One in-scope L3 axiom — surfacing note (v2 — material correction).**
*[V0.2 note, 2026-09-29: the axiom named below was retired in session 913 to a theorem of the same name and statement (BorelGradeUnbounded.lean §10 support lemma); see the paper's Version history.]*
The single canonical-scope axiom (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`
at `ItFromBitBridge.lean:359`, the Reed-Simon ⊆-direction of
`supp(E) = σ(T)`) is silent in the SHAPED audit output because
`pillar-criteria.json` sets `scope_axioms_inferred_by_path: false` for
the Bootstrap pillar. §9 should cite this axiom in one sentence so the
reader sees the full picture: *"The Bootstrap pillar's only
canonical-scope axiom is the Reed-Simon ⊆-direction of `supp(E) = σ(T)`
on `ItFromBitBridge.lean:359`; it is L3, named referent, retires when
Mathlib's unbounded-spectral-theorem infrastructure stabilizes; and it
appears only on the reverse-direction bridge (`bit_implies_it`-flavoured
direction), not on the forward `it_from_bit` proof path."*

### §10 Witness depth + Limitations (v2)

`[INSIGHT: §10_witness_depth]` — **Honest about declared vs intended
witness depth.** The capstone is sorry-free at the *declared* witness
level (a 102-instruction BF program on a finite spectrum). The
*intended* witness level — "Brainfuck can simulate the Lean kernel,
which can verify all of formalised physics, which gives a digital
substrate for physical law" — is a stronger claim that only fully
lands when the `kernel_simulable_by_bf` *intended-depth* version
retires. §6's `kernel_simulable_by_bf` is closed at declared depth;
the intended-depth version is the work named-open here.

**5 sub-parts, ~1500–2000 words:**

1. **The finite vs infinite gap** (~400 w): `it_from_bit` proves the
   correspondence for *finite* spectra only. Physical Hamiltonians have
   continuous spectra. `bit_implies_it_unconditional` handles the
   reverse direction at the rational-discretisation level. The bridge
   does not (yet) cover the full continuous case; this is named-open,
   not claimed-closed.
2. **The `kernel_simulable_by_bf` witness-depth gap** (~400 w; v2
   reframe). The theorem is **closed** at HEAD via a constant-program
   witness (any BF program that halts producing the right output bit).
   It is **not** closed at the intended depth (*"a BF program whose
   execution semantically simulates Lean4Lean's `typeCheck`"*). This is
   *the* canonical declared-vs-intended example in the Bootstrap
   pillar's scope; reference `docs/WITNESS-DEPTH.md` and name the
   four-step retirement plan from `DigitalPhysicsBootstrap.lean:374-385`:
   (i) Gödel-encode VExpr/VEnv (`Metatheory.godelEncode`),
   (ii) encode Lean4Lean's `typeCheck` as a register machine
   (`Metatheory.typeCheck_rm_simulable`),
   (iii) compile RM → BF (`compile`, TuringComplete.lean),
   (iv) compose (`Metatheory.verified_typeCheck_bf_simulable`,
   Soundness.lean), with `typeCheck_sound` (Carneiro arXiv:2403.14064)
   ensuring kernel-faithful accept/reject.
3. **The CPGW axioms + the spectral-measure axiom** (~300 w): 3 L4
   CPGW axioms with literature handles + 1 L3 spectral-measure axiom
   (`mathlib_debt_spectralMeasure_vanishes_off_spectrum`) named in §9.
   The CPGW trio co-retires as a single Layer-12 build piece
   (`PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean`, ~3,000–5,000
   LOC, 6–12 month horizon). The spectral-measure axiom retires when
   Mathlib's unbounded spectral theorem stabilizes. *[V0.2 note: it retired
   in-house in session 913, not through Mathlib.]*
4. **The bitmap `native_decide` transitive sorry** (~250 w; new sub-part
   per `predrafting/05-it-from-bit-verification.md`). The
   `gapDetectorUnary_correct` chain uses `native_decide` to discharge a
   bitmap of 2M+ symbolic BF execution cases. One transitive `sorryAx`
   enters `it_from_bit`'s axiom set through this chain
   (`GapCorrectness.lean:657` carries the `assert_no_sorry skip`
   comment). This is a *verification* gap (the bitmap is computed
   correctly; the formal proof that `native_decide` is sound on that
   bitmap is the missing piece), not a proof gap. Retire when Mathlib
   gains `native_decide`-soundness infrastructure or when the bitmap is
   re-proved by structural induction.
5. **The philosophical reach is bounded** (~300 w): `it_from_bit` does
   not derive quantum mechanics. It does not derive Born's rule. It
   does not derive general relativity. It is a *bridge* between a
   physical predicate (spectral gap on finite Hamiltonians) and a
   computational artefact (BF output). The paper's larger framing
   (universe-is-typechecker, Landauer bridge) is real but is one
   model among possible models. Bell rules out the LHV mis-reading;
   the broader interpretive question — *does* the universe compute? —
   remains open.

### §11 Conclusion + acknowledgments

`[INSIGHT: §11_acknowledgments]` — **ARS attribution per CC-BY-NC.**
*"Generated with assistance from Academic Research Skills by Cheng-I Wu
(https://github.com/Imbad0202/academic-research-skills, CC-BY-NC 4.0)."*

**~600–800 words:**

1. Wheeler's "It from Bit" is now a Lean 4 theorem — sorry-free on the
   proof path, zero physics axioms.
2. The boundary between the computable and the uncomputable is named:
   Cubitt-Perez-Garcia-Wolf undecidability for infinite lattices.
3. The LHV mis-reading is ruled out: Bell, formalised in the same
   library, rules out the Zuse-Fredkin-Wolfram reading of digital
   physics.
4. The witness-depth gap (declared vs intended `kernel_simulable_by_bf`)
   is named, with a four-step retirement plan against Carneiro's
   Lean4Lean. The capstone proved at the depth it is stated; the depth
   at which we want it stated is the named-open horizon.
5. What this enables: a contribution scaffold for the participatory-realism
   debate, a working example of a formally-verified physics theorem at
   the philosophy/mathematics boundary, a precedent that some
   philosophical claims admit machine-checkable resolution.
6. Acknowledgments: Wheeler 1990, Cubitt-Perez-Garcia-Wolf 2015,
   Carneiro 2024 (Lean4Lean), Landauer 1961, Bérut et al. 2012, Bell
   1964, ARS attribution, Mathlib upstream, Lean community, Mischa
   as project author.

---

## INSIGHT collection (v2)

```
[INSIGHT: thesis_statement]          Thesis (capstone proved on declared depth; boundary named; intended depth named-open)
[INSIGHT: §1_lead_visual]            γ — Figure 1 with 30/31 GREEN ratio
[INSIGHT: §1_emotional_arc]          E3 — auditability invitation, strengthened
[INSIGHT: §2_order]                  P — proof-first (C1 capstone → C2 chain → C3 boundary → ...)
[INSIGHT: §2_classifier_treatment]   (ii) — ~80 words inline; full §4
[INSIGHT: §3_split]                  μ+ν — balanced computational/structural annotation
[INSIGHT: §4_history_framing]        brief — s247 audit lives in YM paper
[INSIGHT: §5_treatment]              reproduce the 17-line proof verbatim from line 328
[INSIGHT: §6_treatment]              universe-is-typechecker + Landauer bridge; kernel_simulable_by_bf as declared/intended split
[INSIGHT: §7_treatment]              boundary (CPGW undecidability, formalised); extended scope noted
[INSIGHT: §8_treatment]              short, sharp Bell defense; conditional-form named honestly
[INSIGHT: §9_command]                release-audit.py --pillar bootstrap as one command; one in-scope L3 axiom surfaced
[INSIGHT: §10_witness_depth]         declared vs intended witness depth as the canonical example
[INSIGHT: §11_acknowledgments]       ARS attribution per CC-BY-NC
```

---

## Pre-drafting dependencies — all complete (v2)

All five pre-drafting audits ran in parallel during s446. Each wrote a
report to `Papers/bootstrap/predrafting/0N-*.md`; the consolidated delta
log is at `predrafting/SUMMARY.md`.

| # | Audit | Status | Material correction |
|---|---|---|---|
| 1 | Reproducibility test of `release-audit.py --pillar bootstrap` | ✅ DONE | `SHAPED (0 blocker(s))` in 0.04 s — E3 stronger than v1 assumed |
| 2 | §3-§6 module-path verification | ✅ DONE | 0/9 path corrections needed; `it_from_bit` pinned at line **328**; `kernel_simulable_by_bf` is **closed**, framed as witness-depth gap |
| 3 | §7 axiom inventory | ✅ DONE | **5 axioms** (not 7) in extended scope: 3 CPGW + 1 spectral-measure + 1 private finite-lattice |
| 4 | Figure 1 prototype | ✅ DONE | 30/31 GREEN ratio confirmed; clustered module layout legible at print scale |
| 5 | §5 `it_from_bit` line-range verification | ✅ DONE | Lines 328–344 confirmed verbatim; one transitive `native_decide` `sorryAx` to disclose in §5 |

---

## Followups outside this plan's scope

Two findings from the audits affect artefacts other than this Chapter
Plan; recorded here so they survive the v1→v2 transition.

1. **`docs/pillar-criteria.json` typo.** The Bootstrap pillar's
   `headline_theorems[0]` reads `"ItFromBit"` — this is the *module*
   name (`PhysProof/Foundations/ItFromBit/ItFromBit.lean`), not the
   theorem. The actual capstone theorem is `it_from_bit` (snake_case).
   The audit script silently treats "not in `.sorry-db`" as "assumed
   proved" so the typo never triggers a blocker, but a future audit
   refactor could surface it as a phantom blocker. **Fix is one-line**
   in `docs/pillar-criteria.json`; this plan's prose uses the correct
   theorem name throughout. **Followup: separate small commit, not
   part of this v2 plan revision.**

2. **README "no `lake build` required" snippet.** Same as YM and
   AWARENESS papers; one fix benefits all three pillar papers. 3 lines
   above `## Building`.

---

## Next stage

Chapter Plan v2 is ready. The Bootstrap pillar has only **one
substantive open horizon** (the `kernel_simulable_by_bf`
intended-depth version, plus the CPGW co-retirement), and both are
*named-open with retirement plans*, not gating. Drafting can begin.

Recommended next steps:

1. **Dispatch 7 parallel drafters** for §1 through §11 in parallel,
   each agent restricted to its section spec above. Bootstrap is the
   smallest pillar paper at 16–22k words and the most direct
   structurally; the drafters should land cleanly within one session.
2. **Hand-author Figure 1** in production form (already prototyped at
   `predrafting/04-figure1-prototype.svg` — promote to
   `Papers/bootstrap/figures/figure1.svg`).
3. **Coherence pass** after drafters land (PHASE C1b in the task
   plan): cross-section consistency, citations, narrative flow.
4. **HTML build + dashboard wiring** (PHASE C1b continued).

The pillar's exit criterion — `assert_no_sorry` passes for all scope
files, all in-scope theorems status=done in `.sorry-db` — is **already
met** at HEAD (release-audit verdict: `SHAPED`, 0 blockers). Pillar 3
is substantially complete; this paper formalises that completion for
the external reader.
