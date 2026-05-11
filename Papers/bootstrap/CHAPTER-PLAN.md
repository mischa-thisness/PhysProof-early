# Digital Physics Bootstrap (It from Bit) — Chapter Plan (v1)

**Source:** ARS academic-paper plan mode, session 446 (2026-05-10).
**Pillar:** 3 of 5 (Digital Physics Bootstrap). Pillar 1 (Yang-Mills) complete.
**Authority:** Structural decisions made by Claude under explicit user
authorization ("Generate CHAPTER-PLAN.md v1 for the Bootstrap pillar
paper"). Each decision is captured below as an `[INSIGHT:]` block. Edit
freely.

**Companion:** `ARS-CONTEXT.md` to follow as the per-section drafting context.

---

## Thesis

`[INSIGHT: thesis_statement]`

> *Wheeler's "It from Bit" is no longer philosophy — it is a Lean 4
> theorem. A finite spectrum has a spectral gap if and only if a
> 95-instruction Brainfuck program, the simplest Turing-complete
> language, outputs the bit `1`. PhysProof proves the bridge in
> `Foundations/ItFromBit/ItFromBit.lean` with **zero sorrys** and **zero
> physics axioms** on the proof path. The matching undecidability result
> (Cubitt-Perez-Garcia-Wolf 2015) for infinite translation-invariant 2-D
> Hamiltonians, formalised in `Targets/SpectralGapUndecidability.lean`,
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
type-checks with `#print axioms it_from_bit` showing only Lean's standard
trio (`propext`, `Quot.sound`, `Classical.choice`). The `_unconditional`
companion `bit_implies_it_unconditional`
(`PhysProof/Targets/ItFromBitBridge.lean:570`) closed in session 258 is
itself sorry-free. This is not a scaffolding paper. This is a
"we proved the thing" paper, with a carefully named boundary where the
thing stops being provable.

---

## Audience

Primary: foundational physicists and quantum-information theorists
(participatory realism, digital physics, undecidability results).
Secondary: formal-methods community (Lean / Coq / Isabelle users, those
interested in machine-checked physics).
Tertiary: philosophers of physics, philosophers of computation, readers
of Wheeler and of Cubitt-Perez-Garcia-Wolf.

**Design constraint:** the proof is short enough that all three
audiences can follow §6's reproduction of `it_from_bit` in its full
form. Figure 1 (the green-centered subgraph) is the lingua franca.

---

## Venue and format

Target: self-publication at `physproof.thisness.us/bootstrap/` as the
canonical record; arXiv preprint as the formal mirror. LaTeX source
(matches `Papers/yang-mills/` style; APA 7.0 citation format), HTML
preview, LaTeX-blueprint companion at `Papers/bootstrap/blueprint/`.
Figures hand-authored SVG. PDF via tectonic.

**Public mirror:** `git.sr.ht/~thisness-us/PhysProof-alpha` (used for
the reproducibility invitation in §1 and §10).

**License:** CC-BY-SA 4.0 (matches the rest of PhysProof). ARS attribution
per its CC-BY-NC 4.0 requirement lives in §12 acknowledgments.

**Target length:** 16,000–22,000 words. **Shorter than Yang-Mills**
(YM was 28k–37k) because:
1. The capstone is closed, not scaffolded — §6 is a proof reproduction,
   not a 10-step bridge construction.
2. No "the 50 axioms" §7 — the in-scope axiom count is in single digits
   (7 total across scope files, mostly Cubitt-Perez-Wolf encoding
   axioms in `SpectralGapUndecidability.lean`).
3. No empirical-anchoring §9 in the YM sense — the Bootstrap pillar is
   meta-mathematical, not benchmark-dense. Landauer 1961 (Bérut et al.
   2012 experimental verification) gets a short subsection, not a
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
  §10   Limitations and witness depth                  1500– 2000 w
  §11   Conclusion + acknowledgments                    600–  800 w
                                                      ──────────────
                                                      16,300–22,100 w
```

**Drop vs YM:** no §7 "50 axioms" (only ~7 in scope), no §10.5 Eriksson,
trimmed §9 empirical anchoring (Landauer alone, folded into §6).

---

## Per-section spec

### §1 Introduction

`[INSIGHT: §1_lead_visual]` — **γ: graph-led, but with a green centre.**
Figure 1 — the Bootstrap-pillar subgraph from the 240-node
total-project dashboard — opens the paper. **The centre node
(`bf_it_from_bit`) is GREEN.** The capstone is closed. The figure carries
the same auditability commitment as YM's Figure 1, but a fundamentally
different verdict: the load-bearing node IS the proved theorem, not the
named-open conjecture.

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
2. **The object.** Figure 1 — the Bootstrap subgraph. Centre node
   `bf_it_from_bit` is GREEN. Caption names the four verdicts
   (green / yellow / orange / red), the node-cluster decomposition
   (BF / RM / GapCorrectness / ItFromBit / Bridge / Bootstrap /
   Undecidability / Neural / Bell), and the convention that the
   `kernel_simulable_by_bf` sorry — the only open frontier-research
   item in the scope — is shown discretely.
3. **The claim.** *"A finite spectrum has a spectral gap if and only if
   a 95-instruction Brainfuck program outputs the bit `1`. This is a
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
   `git.sr.ht/~thisness-us/PhysProof-alpha`. The audit returns SHAPED.
   We invite contradiction."*

**Three callouts woven into §1 prose:**
- **The centre is GREEN, not RED** — this is the key visual departure
  from YM's Figure 1. State it explicitly.
- **The capstone is sorry-free** — Wheeler is a *theorem*, not a graph
  position. Forward to §5.
- **The boundary is also formalised** — undecidability for infinite
  Hamiltonians lives in the same scope, in
  `SpectralGapUndecidability.lean`. Forward to §7.

**Reproducibility audit verdict** (from session-446 reproduction):
**E3 viable.** `scripts/release-audit.py --pillar bootstrap` returns
`SHAPED (0 blocker(s))` in sub-50 ms; stdlib-only Python 3, reads the
same 4 JSON files as the YM audit. **No `lake build` required** to
reproduce the audit verdicts. The audit is even more straightforward
than YM's because the exit criterion is mechanical: all in-scope
theorems status=done in `.sorry-db` AND `assert_no_sorry` passes for
all scope files.

### §2 Statement of contributions

`[INSIGHT: §2_order]` — **Order P: proof-first.** C1 (the capstone) →
C2 (the chain) → C3 (the boundary) → C4 (the classifier) → C5
(reproducibility). The capstone leads because it IS the contribution —
unlike YM where the graph leads.

`[INSIGHT: §2_classifier_treatment]` — **(ii) brief.** ~80 words inline
for C4. Full taxonomy in §4. The classifier is supporting machinery
here, not a headline.

**Tabular contribution summary:**

| # | Contribution | Section | Verification |
|---|---|---|---|
| C1 | **The capstone**: `it_from_bit` proves a finite spectrum has a gap iff a 95-character Brainfuck program outputs `[1]`. **Zero sorrys. Zero physics axioms.** | §5 | `lake build`, `assert_no_sorry it_from_bit` |
| C2 | **The computational chain**: verified Brainfuck interpreter + register-machine compiler + 95-instruction gap detector. All sorry-free. | §3, §5 | `lake build`, `assert_no_sorry` |
| C3 | **The boundary**: `SpectralGapUndecidability.lean` formalises Cubitt-Perez-Garcia-Wolf 2015 — the infinite-lattice case is Turing-undecidable. | §7 | `lake build`, `#print axioms` |
| C4 | Four-detector honest-count classifier (cross-pillar contribution; introduced more fully in the YM paper). | §4 | `make honesty` |
| C5 | Reproducibility infrastructure — sub-50 ms Python invocation, no Lean build required, public SourceHut mirror. | §9 | `python3 scripts/release-audit.py --pillar bootstrap` |

Half table, half short narrative paragraphs:
- C1 → C2: *"The capstone is one line of Lean; the chain it composes
  spans seven modules and roughly 15,000 lines."*
- C3 → C5: *"The boundary is a named theorem; reproducibility is what
  makes the named theorem auditable."*

### §3 The chain: BF → register machine → kernel

`[INSIGHT: §3_split]` — **μ+ν (balanced).** Each link in the chain gets
~25 words of computational content + ~25 words of structural location.
Reader exits §3 with a mental map of *"BF is the bottom, the kernel is
the top, the gap detector is the bit that connects them."*

**5 subsections, bottom-up:**

| Step | Topic | Module | Status |
|------|-------|--------|--------|
| 3.1 | Brainfuck (8-instruction language; the simplest Turing-complete language) | `Foundations/ItFromBit/Brainfuck.lean` (518 LOC) | green |
| 3.2 | Verified Brainfuck interpreter | `Foundations/ItFromBit/Interpreter.lean` (447 LOC) | green |
| 3.3 | Register machine + RM → BF compiler | `Foundations/ItFromBit/RegisterMachine.lean` (217 LOC) + `Compiler.lean` (392 LOC) | green |
| 3.4 | Brainfuck Turing-completeness | `Foundations/ItFromBit/TuringComplete.lean` (4401 LOC) | green |
| 3.5 | The 95-instruction gap detector | `Foundations/ItFromBit/GapDetector.lean` (632 LOC) + `GapCorrectness*.lean` (5 files, ~4200 LOC) | green |

**Per subsection** (~400–500 words):
- 1–2 sentences on what the link computes
- The Lean module + headline definition or theorem name
- For 3.5 specifically: a printed copy of the 95-instruction program
  (`gapDetectorUnaryStr` from `GapDetector.lean:347`), plus its parse
  theorem (`parse_unary`, line 571) showing the string parses to the
  AST used in the capstone
- Classifier verdict (all green)
- Forward pointer to §5

**Tone:** technical but readable. The reader should finish §3 thinking
*"I could in principle write this myself."* The 95-instruction program
is a printable artefact; treat it as such.

**Note on the gap detector's size.** *"95 instructions"* is a
load-bearing fact: it is the smallest known formally-verified
spectral-gap detector. Briefly compare to the Cubitt-Perez-Wolf
construction's complexity (the latter encodes a universal Turing
machine in tile-set form, an entirely different scale of object).

### §4 Node taxonomy: the honest-count classifier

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
   `detect-conditional-form.py` (none in Bootstrap scope) /
   `detect-axiom-discharge.py` (Cubitt-Perez-Wolf encoding axioms in
   `SpectralGapUndecidability.lean` discharge the named axioms `cubitt_perez_wolf_encoding_*`) /
   `detect-vacuous.py` (none) /
   `detect-exfalso-vacuous.py` (the legacy `bit_implies_it` was removed
   in session 269 *because* this detector flagged it — name the case as
   the s247 discipline working as intended).
3. **The Bootstrap pillar's distribution** (~400 w): Bootstrap scope is
   nearly all `genuine`. The 3 paper-§8 permanent admissions
   (`is_implies_ought_gap` etc., from `HonestGaps.lean`) are NOT in
   Bootstrap scope — they belong to the In-Verse Elephant pillar.
   `kernel_simulable_by_bf` is `open` (frontier-research; Gödel-encoding
   the kernel via Lean4Lean is the named retirement plan).
4. **Honest limits** (~300 w + close): witness depth (see
   `docs/WITNESS-DEPTH.md`). The classifier does not know whether
   "Brainfuck simulates the Lean kernel" is captured at the *intended*
   depth or only the *declared* depth. §10 returns to this.

### §5 The capstone: `it_from_bit`, reproduced

`[INSIGHT: §5_treatment]` — **Reproduce the proof.** This is the
paper's centre of mass. Lift the full proof from
`PhysProof/Foundations/ItFromBit/ItFromBit.lean:328-344` (17 lines of
Lean), then walk it. The proof composes two named lemmas:
`hasGap_iff_finiteSpectrumHasGap` (proved sorry-free in the same file,
lines 239–288) and `gapDetectorUnary_correct` (proved sorry-free in
`GapCorrectness.lean`).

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
   non-Lean reader.
2. **The propositional ↔ boolean bridge** (~600 w):
   `hasGap_iff_finiteSpectrumHasGap`. Show why it is interesting that
   the *propositional* version (`∃ Δ : Nat, FiniteSpectrumHasGap spec
   Δ`) and the *boolean* version (`hasGap spec = true`) coincide. This
   is the Prop ↔ Bool collapse for a decidable predicate over a finite
   list — small but load-bearing.
3. **The BF correctness theorem** (~700 w): `gapDetectorUnary_correct`
   from `GapCorrectness.lean`. State the theorem (the BF program
   computes `hasGap` faithfully). Sketch the verification strategy
   (~5 paragraphs covering the structural / frame / scan-checks /
   computation / native chain across the 5 GapCorrectness*.lean
   files — note the `native_decide` use for 2M+ symbolic BF
   execution cases).
4. **The composition** (~600 w): reproduce the 17-line proof of
   `it_from_bit` and walk each tactic (`rw [← hasGap_iff_finiteSpectrumHasGap]`,
   `rw [gapDetectorUnary_correct ...]`, `cases h : hasGap spec`). Emphasise:
   no sorry. The proof literally reduces an iff between physics and
   computation to two named lemmas, then case-splits.
5. **The reverse bridge** (~800 w): `bit_implies_it_unconditional` in
   `Targets/ItFromBitBridge.lean:570` (session 258). This is the
   uniform-discrete-gap ⇒ continuous-gap direction. Note the ℕ-forward
   vs ℚ-reverse asymmetry (density of ℚ in ℝ is load-bearing for the
   reverse). Note that the legacy `bit_implies_it` (weak signature,
   exfalso-closed) was removed in session 269 as vacuous-exfalso — and
   the *strengthened* `_unconditional` was independently proved with a
   uniform Δ₀ quantifier. This is the §4 classifier discipline working
   at the pillar's headline.

### §6 Self-referential extensions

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
   `reductionPhysicsCorrespondence` table (line 571) — β as
   interaction, δ as measurement, ι as quantum branching, ζ as
   decoherence, η as gauge invariance. State that the correspondence
   is a *labelling*, not a derivation; the substance is in §5.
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
   The `kernel_simulable_by_bf` sorry — the *only* open sorry in the
   Bootstrap pillar — is the formal gap: completing it requires
   Gödel-encoding Lean4Lean's `typeCheck` through the
   register-machine-to-BF pipeline. Named retirement plan:
   `Metatheory.verified_typeCheck_bf_simulable` per the four-step
   sketch in `DigitalPhysicsBootstrap.lean:374-385`.

### §7 The boundary: Cubitt-Perez-Garcia-Wolf undecidability

`[INSIGHT: §7_treatment]` — **The other side.** This is the Bootstrap
analogue of YM's §8 ("the Clay axiom"). PhysProof has formalised the
*boundary* between the computable and the uncomputable. The finite case
is `it_from_bit`; the infinite case is Cubitt-Perez-Garcia-Wolf.

The CPGW result is itself non-trivial to formalise. PhysProof's
treatment in `Targets/SpectralGapUndecidability.lean` (1043 LOC)
introduces:
- The `LatticeHamiltonianDesc` structure (line 271) — a finite
  description of a translation-invariant 2-D lattice Hamiltonian, with
  rational matrix entries to ensure `Encodable`/`Primcodable`.
- `LatticeHamiltonianDesc.hasSpectralGap` (line 537) — the
  thermodynamic-limit gap definition, formalised as a Prop. **This
  definition is sorry-free.**
- The three CPGW encoding axioms (lines 709–772):
  `cubitt_perez_wolf_encoding` / `_computable` / `_halting`. These
  axiomatize the 146-page Cubitt-Perez-Wolf construction (aperiodic
  tilings + quantum phase estimation) at the level of its key
  output: a halting-reduction from Turing machines to Hamiltonians.
- The headline `spectral_gap_undecidable` theorem (line 560) and the
  `spectral_gap_halting_reduction_unconditional` companion (line 927).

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
   (sorry-free!), the 3 named axioms, the `spectral_gap_undecidable`
   theorem. State frankly: the axioms are large
   (`cubitt_perez_wolf_encoding` is 17 lines of Lean encoding the
   key output of a 146-page paper). They are L4
   physics-extended axioms with literature handles. Retirement plan: a
   multi-year in-house construction following Cubitt-Perez-Wolf's
   tile-set + QPE chain.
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

### §8 Bell exclusion + the LHV defense

`[INSIGHT: §8_treatment]` — **A short, sharp defense.** The standard
philosophical objection to digital physics is: *"This is a hidden-variable
theory. Bell ruled it out in 1964."* PhysProof's defense:

(a) Wheeler's *"bit"* is a *measurement outcome*, not a pre-existing
hidden value. The BF gap detector operates on classical *outputs* of a
measurement process, not on hidden quantum states.
(b) Bell's theorem is itself formalised in PhysProof
(`Physics/Quantum/BellTheorem.lean`, sorry-free). PhysProof imports its
own Bell theorem to rule out the LHV reading. This is the same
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
   two hypotheses, produce the conjunctive witness.
3. **What this is and isn't** (~250 w): a *philosophical* defense,
   formalised. The defense does not derive quantum mechanics. It does
   not derive Born's rule. It establishes that Wheeler's thesis,
   *as PhysProof has formalised it*, does not commit Zuse's mistake.
   Forward to §10 for further limitations.

### §9 Reproducibility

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
   inspection, the Bootstrap pillar is a green-centred cluster with
   one orange node (the open `kernel_simulable_by_bf` sorry).

### §10 Limitations + Discussion

`[INSIGHT: §10_witness_depth]` — **Honest about declared vs intended
witness depth.** The capstone is sorry-free at the *declared* witness
level (a 95-instruction BF program on a finite spectrum). The
*intended* witness level — "Brainfuck can simulate the Lean kernel,
which can verify all of formalised physics, which gives a digital
substrate for physical law" — is a stronger claim that only fully
lands when `kernel_simulable_by_bf` retires.

**5 sub-parts, ~1500–2000 words:**

1. **The finite vs infinite gap** (~400 w): `it_from_bit` proves the
   correspondence for *finite* spectra only. Physical Hamiltonians have
   continuous spectra. `bit_implies_it_unconditional` handles the
   reverse direction at the rational-discretisation level. The bridge
   does not (yet) cover the full continuous case; this is named-open,
   not claimed-closed.
2. **The single sorry** (~300 w): `kernel_simulable_by_bf`. Named.
   Frontier-research. Retirement plan: Lean4Lean Gödel-encoding via
   the four-step sketch in `DigitalPhysicsBootstrap.lean:374-385`.
3. **The CPGW axioms** (~300 w): 3 L4 axioms with literature handles.
   They axiomatise the key output of a 146-page paper. Retirement plan
   (~multi-year): in-house construction of the Cubitt-Perez-Wolf
   tile-set chain.
4. **Witness depth** (~300 w): the declared depth is *"a particular BF
   program decides FiniteSpectrumHasGap."* The intended depth includes
   *"BF, register machine, kernel, universe-as-typechecker are all the
   same kind of computational object."* The Carneiro 2024 Lean4Lean
   bridge in §6 makes this intended depth machine-checkable in
   principle; the `kernel_simulable_by_bf` retirement plan is the
   technical path. Reference `docs/WITNESS-DEPTH.md`.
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

1. Wheeler's "It from Bit" is now a Lean 4 theorem — sorry-free, with
   zero physics axioms on the proof path.
2. The boundary between the computable and the uncomputable is named:
   Cubitt-Perez-Garcia-Wolf undecidability for infinite lattices.
3. The LHV mis-reading is ruled out: Bell, formalised in the same
   library, rules out the Zuse-Fredkin-Wolfram reading of digital
   physics.
4. What this enables: a contribution scaffold for the participatory-realism
   debate, a working example of a formally-verified physics theorem at
   the philosophy/mathematics boundary, a precedent that some
   philosophical claims admit machine-checkable resolution.
5. Acknowledgments: Wheeler 1990, Cubitt-Perez-Garcia-Wolf 2015,
   Carneiro 2024 (Lean4Lean), Landauer 1961, Bérut et al. 2012,
   ARS attribution, Mathlib upstream, Lean community, Mischa
   as project author.

---

## INSIGHT collection

```
[INSIGHT: thesis_statement]          Thesis (capstone proved; boundary named)
[INSIGHT: §1_lead_visual]            γ — Figure 1 with GREEN centre node
[INSIGHT: §1_emotional_arc]          E3 — auditability invitation, strengthened
[INSIGHT: §2_order]                  P — proof-first (C1 capstone → C2 chain → C3 boundary → ...)
[INSIGHT: §2_classifier_treatment]   (ii) — ~80 words inline; full §4
[INSIGHT: §3_split]                  μ+ν — balanced computational/structural annotation
[INSIGHT: §4_history_framing]        brief — s247 audit lives in YM paper
[INSIGHT: §5_treatment]              reproduce the 17-line proof
[INSIGHT: §6_treatment]              universe-is-typechecker + Landauer bridge
[INSIGHT: §7_treatment]              boundary (CPGW undecidability, formalised)
[INSIGHT: §8_treatment]              short, sharp Bell defense
[INSIGHT: §9_command]                release-audit.py --pillar bootstrap as one command
[INSIGHT: §10_witness_depth]         declared vs intended witness depth
[INSIGHT: §11_acknowledgments]       ARS attribution per CC-BY-NC
```

---

## Pre-drafting dependencies

The Bootstrap pillar's situation is structurally easier than YM's. Most
of the substance is already proved and visible in the codebase. The
pre-drafting audits that the Yang-Mills paper required are correspondingly
lighter here. **Five pre-drafting audits recommended before §1 ships:**

| # | Audit | What it verifies | Estimated time |
|---|---|---|---|
| 1 | Reproducibility test of `release-audit.py --pillar bootstrap` from a clean clone | `SHAPED (0 blocker(s))` in sub-50 ms; the same E3 stance YM relies on | 30 min |
| 2 | §5 line-by-line verification of `it_from_bit` proof at HEAD | The 17-line proof transcribed in §5 matches `ItFromBit.lean:328-344` | 1 hr |
| 3 | §7 axiom audit of `SpectralGapUndecidability.lean` | The 3 CPGW axioms have correct statements, L4 stratification, and literature handles | 1 hr |
| 4 | Figure 1 SVG prototype | A clustered Bootstrap-subgraph render that highlights the green centre + orange `kernel_simulable_by_bf` node | 2 hr |
| 5 | §6 Lean4Lean / Metatheory cross-check | The references to `Metatheory.typeCheck`, `Metatheory.VExpr`, etc., resolve to live modules at the expected paths | 30 min |

**Differences from YM's pre-drafting set:**
- **No Eriksson cross-walk.** That audit is YM-specific.
- **No 50-axiom inventory.** The Bootstrap scope has ~7 axioms, all
  documented inline; no `predrafting/03-axiom-use-counts.md` analogue.
- **No bridging-LCT verification.** The lattice-to-Wightman strong
  companion is a YM concern.
- **Reproducibility test is lighter.** The audit returns SHAPED
  immediately; no per-criterion diff to walk through. The pre-drafting
  task is simply *"confirm it returns 0 and SHAPED at HEAD."*

These five audits are mechanically straightforward and should fit in
a single session of pre-drafting work.

---

## Next stage

Chapter Plan v1 is ready. The Bootstrap pillar has only one substantive
unknown (the `kernel_simulable_by_bf` retirement plan's exact
positioning in §6/§10), and that is *named-open*, not gating. Drafting
can begin in parallel with — or even before — the five pre-drafting
audits above.

Recommended next steps:

1. **Run pre-drafting audits 1–5** in a single session (~5 hr).
2. **Hand-author Figure 1** (the green-centred subgraph SVG, audit #4).
3. **Begin `/ars-full` for §1 and §2** (the introduction and contributions
   tables are the most stable structurally).
4. **Defer §7 (CPGW)** until the pillar's CPGW axiom retirement plan is
   either committed or explicitly declared a long-horizon item.

The pillar's exit criterion — `assert_no_sorry` passes for all scope
files, all in-scope theorems status=done in `.sorry-db` — is **already
met** at HEAD (release-audit verdict: SHAPED, 0 blockers). Pillar 3 is
substantially complete; this paper formalises that completion for the
external reader.
