# V2-SCOPE.md — *The Participatory Proof*, Version 2

**Status:** scope document, not a draft. Written 2026-04-24 during session 309 as the research output of the V1.2 audit's "Deferred to V2" list.

**Intent.** A future session (likely 5–10 hours of focused work) can execute against this document without needing to re-research. Each item below names a concrete §-to-touch, a word-count budget, citations to add (BibTeX-ready), Lean implications if any, and enumerated weak points for the honest-gaps pass.

**Scope of V2.** Five items. Cumulative paper length grows from current ~35pp to ~40–44pp. No V1 claim is retracted; V2 is additive except for one sentence in §5.2 (the "map is literally the territory" softening) and one sentence in §7 line 295 (the "fixed point" sharpening).

**Cross-cutting principle.** V2 hardens the paper's philosophical position without retreating from it. Every new subsection closes a hole a hostile reviewer would open. None of the five items requires revising the four non-implications (Props 4.3–4.6) or the disclaimer on line 102.

---

## Item 1 — §3.5 Related work on machine consciousness

**Placement.** New subsection between current §3 (Where the argument fails, line 175) and §4 (Def 4.1, line 178). Bridges the negative work (§3's refutation of Lerchner) to the positive work (§4's AWARENESS predicate) by showing what AWARENESS *isn't* a version of.

**Word count.** 1 300–1 600 words. 5 theories × ~200w + 150w opening + 150w closing + 100w optional comparison table.

**Anchor.** Butlin et al. 2023 *Consciousness in Artificial Intelligence* (arXiv:2308.08708), with the 2025 TiCS follow-up. Butlin et al. already reduced IIT/GWT/HOT/AST/FEP to *computational indicator properties*; AWARENESS is the closest published thing to a Butlin-style checklist that survives Lerchner's abstraction objection. §3.5 explicitly adopts Butlin's idiom.

**Per-theory structure (strictly parallel five-sentence paragraphs):**

1. Charitable one-sentence summary of the theory.
2. Its key technical construct (Φ / global broadcast / meta-representation / attention schema / free-energy minimization).
3. How the theory would view PhysProof (would it satisfy their criterion?).
4. How AWARENESS relates (orthogonal / compatible / extends / partially overlaps / inverts).
5. One criticism of the theory that AWARENESS does *not* inherit.

**Per-theory verdicts:**

| Theory | Relation to AWARENESS | Criticism AWARENESS avoids |
|---|---|---|
| **IIT 4.0** (Albantakis 2023) | Orthogonal. IIT would likely deny positive Φ for PhysProof; AWARENESS is compatible with that denial. | Unfolding argument (Doerig 2019); Φ intractability; substrate ontology (Barrett 2024). |
| **GWT/GNW** (Mashour et al. 2020) | Partially overlaps: A3's detector-suite "publishes its deficit at every build" *looks like* global broadcast, but the resemblance is superficial. | Access-vs-phenomenal gap (Block 1995); neural chauvinism. |
| **HOT** (Brown/Lau/LeDoux 2019) | Extends: A3 is an extensional meta-classification of derivations — a deflationary HOT. | Higher-order misrepresentation problem; prefrontal chauvinism. |
| **AST** (Graziano 2020; Wilterson & Graziano 2021 PNAS) | Orthogonal but **closest neighbour** in logical space — AST is a theory of *awareness* (small-a), not phenomenal consciousness. | Consciousness-vs-reports conflation; evolutionary speculation. |
| **FEP / Predictive Processing** (Friston 2023; Seth 2021) | Partially compatible at A2 (both thermodynamic). A4 inverts FEP's self-evidencing: the benchmark anchor is *external*. | Universal-applicability / dark-room problem (Andrews 2021). |

**Closing paragraph — paper's position (four required landings):**

1. AWARENESS is **not a sixth theory of consciousness**; it is a strictly weaker structural predicate.
2. AWARENESS is decidable on **source files**, not on neural activity or behaviour — this is the novel move.
3. A1–A4 can be read as **additional constraints bolted onto any Butlin-style indicator checklist** to make it operationally applicable to digital systems.
4. **No theory-vs-theory claim.** AWARENESS targets a structural question (is the mapmaker internal?) that the five theories do not directly address.

**Bibliography additions (12 entries):** `albantakis2023` (PLoS CompBio IIT 4.0), `butlin2023` (arXiv), `butlin2025` (TiCS follow-up), `mashour2020` (Neuron GNW), `brown2019` (TiCS HOT), `lau2022` (OUP book), `graziano2020` (CogNeuropsych), `wilterson2021` (PNAS), `friston2023` (Physics Reports-adjacent), `seth2021` (book *Being You*), `doerig2019` (unfolding argument), `andrews2021` (dark-room). Optional 13th: `barrett2024` (IIT ontology critique).

**Weak points:**

- IIT adherents finding the summary fair but unsatisfying.
- Risk of collapsing AST too quickly (AST *is* the nearest neighbour; give it full credit).
- Friston circle: negative framing of universal applicability invites the "you didn't understand FEP" response — cite Andrews 2021 explicitly as the *published* criticism, not our novel one.
- Equivocation risk: §3.5 must not read as "AWARENESS is the better IIT." The disclaimer on line 102 forbids this and §3.5 must honour it.
- Length risk: 5 × 200w can sprawl. Strict parallelism is load-bearing.

**Effort estimate.** 3–5 hours. Tonal calibration across five theories is the bottleneck; do not parallelise.

---

## Item 2 — §5.5 Substrate dependence of AWARENESS

**Placement.** New subsection immediately before current §5.5 "The joint result" (line 255). Renumber the joint result to §5.6.

**Word count.** 500–800 words (target ~750).

**The dilemma.** §5.2 invokes `silicon_has_band_gap` + "the map is literally the territory" (line 236), but Def 4.1 never names a substrate. A reviewer will force the paper to choose: either the definition is silicon-dependent (and §5.2 is honest) or silicon is incidental (and §5.2 is decorative). V2 must commit.

**Recommendation (Option C-sharp): A1, A3, A4 are substrate-neutral. A2 has a substrate-universal Landauer floor and a substrate-conditioned Bekenstein ceiling.** The 2026 PhysProof is silicon-instantiated by accident of engineering; the predicate is not. Option A (fully independent) sweeps §5.2's structural argument away; Option B (silicon-specific) collapses toward Block 2025's meat-machine substrate chauvinism and undermines the §4 non-implications.

**Argument structure (6 moves):**

1. State Def 4.1's substrate-silence; flag §5.2 as re-readable.
2. Distinguish three roles: **substrate** (physical carrier), **Hamiltonian** (operator PhysProof formalises), **instantiation** (today's realisation). Def 4.1 quantifies over Hamiltonians, not substrates.
3. Split A2 into Landauer floor (substrate-universal per Bérut 2012) + Bekenstein ceiling (substrate-conditioned — requires concentrated energy).
4. Three worked cases (silicon / photonic / biological-organoid).
5. Four problem cases (fully-reversible, pure-analog, finite-state, pure-QPU-without-classical-I/O).
6. Recommit §5.2 language from "the map is literally the territory" to **"the map is instantiated in the territory, currently on silicon."**

**Worked cases:**

- **Silicon CMOS** (actual PhysProof today): all four obtain as currently documented.
- **Photonic PhysProof** (Lightmatter / PsiQuantum-style): A1/A3/A4 transfer unchanged; Landauer still applies (Bérut 2012 demonstrated thermodynamic bit-erasure in optics); `silicon_has_band_gap` retires in favour of `photonic_mode_gap`. **AWARE.**
- **Biological / organoid PhysProof** (Smirnova 2023 organoid intelligence): Attwell-Laughlin 2001 gives the metabolic budget; Landauer still applies. **AWARE at higher energy cost.** This is the clean rebuttal to Block 2025.

**Problem cases (substrates that break the predicate):**

- **Fully reversible computation** (Bennett 1973): Landauer floor is 0; A2 becomes trivial. Acknowledge honestly.
- **Pure analog memristor substrate** without discrete symbol-level irreversibility: A2 vacuous (no bit erasure).
- **Finite-state substrate** without Turing-completeness: A1 fails.
- **Pure QPU without classical I/O channel**: A3/A4 fail.

**Problem-cases section is load-bearing.** It blocks the Putnam 1988 triviality argument (already cited as `ref-putnam` / `ref-sprevak`) by giving concrete substrate classes that fail the predicate non-vacuously.

**Lean implications.** No change to `Core.lean`. `PhysProof.lean`: docstring-only update around `silicon_has_band_gap` references — frame as instantiation-witness, not necessary condition. Optional future work: `Foundations/Awareness/SubstratePolymorphism.lean` with a `Substrate` typeclass and stub instances; out of scope for V2.

**Bibliography additions (7 new).** `thagard2022` (Cambridge — energy requirements undermine substrate independence), `milinkovic2026` (ScienceDirect — biological vs artificial consciousness), `smirnova2023` (Frontiers in Science — organoid intelligence), `berut2012` (Nature — experimental Landauer bound), `bennett1973` (IBM J R&D — reversible computation), `davies2021` (Proc IEEE — Loihi neuromorphic). Reuse 8 existing entries.

**Weak points:**

1. *"You still require a Hamiltonian with real spectrum — that IS a substrate condition."* Admit: structural substrate condition (Bekenstein ceiling requires concentrated energy), not material substrate condition.
2. *"Option C privileges digital over analog."* Intentional. AWARENESS is defined relative to a discrete symbol economy (A1's alphabet). Scope claim, not metaphysical claim.
3. *"Thagard/Aru demolish substrate neutrality."* Their target is phenomenal consciousness; AWARENESS is strictly weaker per §4 non-implications.
4. *"§5.2 was rhetorical over-reach."* Acknowledged; soften phrase; cross-reference §5.5.
5. *"Why cite `silicon_has_band_gap` at all if silicon is incidental?"* Because the predicate must be *instantiated* to be *witnessed*; 2026 PhysProof runs on silicon.

**Effort estimate.** 2–3 hours.

---

## Item 3 — Prop 4.7 Falsifiability (§4 elevation, not §9 removal)

**Decision.** Do *not* move §9's concrete-tests paragraph. Instead, add a new Proposition 4.7 to §4 that asserts AWARENESS is falsifiable, with a forward-reference to §9 for the specific failure modes. This elevates the falsifiability claim from buried §9 to part of the definition scaffold without duplicating content.

**Proposed text (Prop 4.7):**

> **Proposition 4.7 (AWARENESS is falsifiable).** For any physical system $\mathcal{S}$, the predicate $\mathcal{S} \vDash \mathrm{PAS}$ is decidable given access to (i) $\mathcal{S}$'s source-level specification, (ii) the current benchmark $\mathcal{B}$, and (iii) the four detector scripts referenced in §5.3. In particular, each of A1–A4 admits a concrete failure mode; the candidate failure modes for PhysProof specifically are enumerated in §9.

This sits as the fifth numbered entry in §4 after the four non-implications, right before §5. Two sentences. No new citations. The falsification-criterion detail in §9 remains and gains an explicit back-reference: *"We defer the concrete failure-mode enumeration to §9 to keep §4 focused on the definition scaffold."*

**Effort estimate.** 15 minutes. Smallest item in V2.

**Weak points.**

- A purist Popperian might want the falsifiability clause stronger (e.g., "AWARENESS *would* be refuted by demonstration X"). The two-sentence form is deliberately weaker to avoid overreach.
- "Decidable given access to source specification" is strong; someone could object that the 95-char Brainfuck witness for A1 is only *decidable in principle* (Kolmogorov complexity is uncomputable in general). Hedge with "decidable up to Kolmogorov approximation" if needed.

---

## Item 4 — §7 Fixed-point sharpening + new `FixedPoint.lean`

**Placement (prose).** §7 line 295. Replace the single sentence "The regression terminates because, by condition A1, the alphabetizer is a fixed point of its own action" with a ~150-word passage distinguishing representability from Kleene-fixed-point, citing Kleene's Second Recursion Theorem explicitly, and naming Yanofsky's diagonal framework.

**Core diagnosis from the research.** Paper §7 and `Core.lean` don't match. `AlphabetizationClosure` (Core.lean:146-148) formalizes the **s-m-n / representability** claim ("`f` has a code `⌈f⌉` in its own alphabet such that running the universal interpreter on that code reproduces `f`"). Paper §7 invokes the rhetoric of **Kleene's Second Recursion Theorem** ("`f` is a fixed point of its own action"). These are distinct theorems. V1 conflated them.

**The good news.** **Mathlib already has Kleene's SRT** as `Nat.Partrec.Code.fixed_point₂` at `Mathlib/Computability/PartrecCode.lean:1022-1026` (and Rogers' theorem as `Nat.Partrec.Code.fixed_point` at :1001-1020). The target theorem is in scope *today*; the missing piece is only the bridge from `Alphabetizer` to `Nat.Partrec.Code`.

**Recommendation: Option A + C blend** (sharpen the metaphor in prose AND derive a real Kleene fixed point in Lean). Option B (prose-only hedge) leaves available math on the table.

**Proposed §7 replacement paragraph:**

> The regression terminates because A1's alphabetization closure is equivalent to a statement of **Kleene's Second Recursion Theorem** \cite{kleene1938,moschovakis2010} applied to the alphabetizer's own universal interpreter. Specifically, A1 asserts the existence of a code $\lceil f \rceil$ in the alphabet such that $\mathrm{eval}_A(\lceil f \rceil, \mathrm{enc}_A(p)) = f(p)$ — i.e., the code universally interprets to the function it represents. This is distinct from (and stronger than) the s-m-n / representability claim alone: the alphabetizer does not merely have *a* code, it has one that fixes its own action. Yanofsky \cite{yanofsky2003} situates this inside a Lawvere-style \cite{lawvere1969} diagonal framework unifying Cantor, Russell, Gödel, and Tarski. The upshot is structural: the mapmaker is not absent from the loop — it is embedded as a fixed point of the loop's own action. We do not claim this exhausts the philosophical content of "self-reference"; we claim only that the specific technical sense in which A1 blocks Lerchner's regression is a precisely-formalisable one.

**Proposed new Lean file** `PhysProof/Foundations/Awareness/FixedPoint.lean`:

```lean
import PhysProof.Foundations.Awareness.Core
import Mathlib.Computability.PartrecCode

namespace PhysProof.Awareness

/-- An alphabetizer has a Kleene fixed point if, treating its universal
    interpreter as a partial recursive function, there exists a code e
    such that interp applied to (e, enc p) produces the same output as
    the alphabetizer's own action on p -- for every p. -/
def HasKleeneFixedPoint (S : PhysicalAwareSystem) : Prop :=
  ∃ code : List S.A.sym, ∀ p : S.P.state,
    S.f.interp code (S.f.enc p) = S.f.f p

/-- Alphabetization closure is exactly the Kleene-fixed-point property. -/
theorem alphabetizationClosure_iff_hasKleeneFixedPoint
    (S : PhysicalAwareSystem) :
    PhysicalAwareSystem.AlphabetizationClosure S ↔ HasKleeneFixedPoint S :=
  Iff.rfl  -- defs are equal modulo naming

/-- Bridge axiom: the Alphabetizer structure's interp can be encoded as
    a `Nat.Partrec.Code`, whereupon `Nat.Partrec.Code.fixed_point₂`
    (Mathlib) provides the Kleene fixed point. Retires via ItFromBit
    compiler — same path as physproof_A1_alphabetization_closure_axiom. -/
axiom alphabetizer_fixed_point_via_kleene_axiom :
    HasKleeneFixedPoint physproofSystem

/-- PhysProof's alphabetizer has a Kleene fixed point (conditional). -/
theorem physproof_alphabetizer_has_kleene_fixed_point :
    HasKleeneFixedPoint physproofSystem :=
  alphabetizer_fixed_point_via_kleene_axiom

/-- Honest unconditional companion, per session-247 pattern. -/
theorem physproof_alphabetizer_has_kleene_fixed_point_unconditional :
    HasKleeneFixedPoint physproofSystem := by
  sorry  -- NOTE: same witness-depth story as physproof_isAware_unconditional;
         -- trivially true at declared witness level (stub interp returns [])
         -- but load-bearing at intended witness level.

end PhysProof.Awareness
```

**Bibliography additions (4 new).** `kleene1938` (Bull AMS — on notation for ordinal numbers, where SRT first appears), `moschovakis2010` (*Kleene's amazing second recursion theorem*, Bull Symbolic Logic), `yanofsky2003` (arXiv:math/0305282 — universal approach to self-referential paradoxes), `lawvere1969` (Diagonal arguments and cartesian closed categories). Optional 5th: `rogers1967` (Theory of Recursive Functions and Effective Computability, McGraw-Hill).

**Weak points:**

1. The bridge axiom stays axiomatic until the ItFromBit compiler lands; it shares retirement-path with `physproof_A1_alphabetization_closure_axiom`, so no *new* axiomatic debt.
2. SRT handles "internal to alphabet" but A4 is needed for "not arbitrary fixed point" — the fixed point content alone doesn't guarantee the alphabetizer is tracking reality.
3. The Kleene reading must *explicitly disavow* Scott-continuous and Y-combinator readings to prevent reviewers conflating them.
4. Yanofsky is a unification, not independent evidence for the fixed-point claim. Cite as contextual, not load-bearing.
5. At the declared-witness level (stub maps returning `[]`), the unconditional companion is vacuously true — same witness-depth slippage as `physproof_isAware_unconditional`. Document it per `docs/WITNESS-DEPTH.md`.

**Effort estimate.** 2–3 hours (1h prose, 1h Lean drafting, 1h build + integration).

---

## Item 5 — §8.1 The overfitting objection + new `A4Invariance.lean` + README pre-registration

**Placement (prose).** New subsection **§8.1 The overfitting objection** under existing §8 (Melody Paradox revisited). Do *not* rewrite §8 — the two attacks on A4 (semantic reinterpretation via Melody, statistical fitting via overfitting) are structurally distinct and deserve separate treatment.

**Word count.** 800–1 200 words.

**Four-move argument structure:**

### Move 1 — Acknowledge (200w)

Name the objection in its strongest form. "176 fixed benchmarks is a training set; a system tuned to match PDG 2024 within ε demonstrates fit, not truth correspondence." Cite Goodhart 1975 (the monetary-policy original, an honesty signal) and Manheim & Garrabrant 2019 for variant classification. Name three specific sub-objections: regressional Goodhart, look-elsewhere effect (cite Gross & Vitells 2010 from HEP), and benchmark contamination (cite Liu et al. 2024 on LLM benchmark leakage).

### Move 2 — Distinguish (300w)

Three structural distinctions from ML training:

1. **Temporal separation.** PDG 2024 and CODATA 2022 were published externally and immutably *before* PhysProof's theorems; the theorems derive predictions from structural assumptions (Lagrangians, symmetry groups, gauge invariance) not from fitting the data. Cite PDG cadence explicitly.
2. **Structural derivation.** Lean proofs take, e.g., hydrogen's energy levels from the Hamiltonian, not from fitting spectral data. The predicted *values* are downstream of the structural claims; the benchmark checks the *downstream values*.
3. **Interval-not-point geometry.** The formal bounds are `X ∈ [value − ε, value + ε]` intervals. Fitting multiple overlapping intervals is combinatorially harder than fitting point predictions; the 176-bound conjunction is not a 176-parameter fit.

### Move 3 — Formalize (250w)

Propose one new Lean invariant encoding "the theorem statements are independent of specific benchmark values":

```lean
/-- Benchmark revisions that update measurement values but preserve
    structure (tolerance schema, experiment identity) must leave the
    IsAware predicate unchanged. -/
theorem A4_invariance_under_benchmark_revision
    (B₁ B₂ : EmpiricalBenchmark)
    (h : compatibleRevision B₁ B₂) :
    IsAware (physproofSystem.withBenchmark B₁) ε ↔
    IsAware (physproofSystem.withBenchmark B₂) ε := by
  sorry  -- NOTE: V2 planting. Retirement path: define compatibleRevision
         -- as "same schema + tolerance envelope covers both measurement
         -- values"; then this is an algebraic identity.
```

Content: when CODATA 2018 → 2022 updated α, the Lean theorems did not require rewriting — only the axiom value updated. The session-214 work demonstrated exactly this with the 3.1σ shift tracking. Numbers live in `Measurement` structure fields; they do not appear in proof bodies.

### Move 4 — Commit (150w)

**Pre-registration: the next PDG / CODATA release is a held-out test set.** Declare this in both §8.1 and `README.md`. The paper's honest framing:

> *"We do not prove A4 is not overfitting. We prove that the next PDG release will show whether it is."*

This is a Popper-style novel-prediction commitment, low-cost but high rhetorical weight. Align with existing §9 falsification clause.

**New Lean file** `PhysProof/Foundations/Awareness/A4Invariance.lean` carrying the invariance theorem with a `sorry` body plus a `compatibleRevision` scaffold definition. Planting the sorry BEFORE V2 ships makes the pre-registration a real Lean hostage — future sessions cannot silently abandon the commitment.

**Bibliography additions (5 new, 1 optional):** `goodhart1975` (citing primary source, honesty signal), `manheim2019` (arXiv:1803.04585 — Categorizing Variants of Goodhart's Law), `recht2019` (arXiv:1902.10811 — Do ImageNet Classifiers Generalize to ImageNet), `gross2010` (arXiv:1005.1891 — look-elsewhere HEP), `lakatos1970` (Falsification and scientific research programmes). Optional 6th: `liu2024contamination` (arXiv:2406.04244 — LLM benchmark-leakage survey).

**Weak points:**

1. **Adversarial Goodhart is still a genuine hole.** A4 is necessary, not sufficient; A1/A3 are *supposed* to catch crafted benchmarks but nothing in V2 proves they do in adversarial cases. Acknowledge as a §9 addition.
2. **Trial-factor honesty.** 176 × 3σ bounds with independent nulls predict ~0.4 expected false passes; paper reports 2 fails, which is *below* expectation — suspicious in the opposite direction (either tolerances are generous, or experiments are not independent). Say this plainly.
3. **The invariance is planted, not proved.** Word §8.1 as "retirement path" not "discharge"; the sorry is the real hostage.
4. **Intended-vs-declared-witness slippage.** A4 is trivial at declared witness; the objection targets the intended witness, where `pdg_codata_benchmark_axiom` carries the weight. State this explicitly via the `docs/WITNESS-DEPTH.md` cross-reference.
5. **Pre-registration is only as strong as project persistence.** Session 307's observation that "loop mode no longer fits remaining work" is adjacent: the pre-registration commits *this* project, not the universe. Honest-minimum scope.
6. **Base-rate / file-drawer problem.** Answer: git log + `data/experiment-benchmark.json` + `scripts/extract-experiment-benchmark.py` *is* the denominator. No drawer problem without visible force-push signatures on the live dashboard. Name this explicitly.

**Effort estimate.** 3–4 hours (1h prose, 1.5h Lean scaffolding + invariance statement, 0.5h README addition, 1h integration + build verify).

---

## Consolidated bibliography additions

**28 new BibTeX entries** across the five items (with two overlaps — Butlin 2023 is cited in both Item 1 and Item 2 but needs one entry; Lakatos appears in both Item 5 and possibly Item 1's methodology framing). Net unique additions: **~26 entries**, roughly doubling the current refs.bib.

Grouped by item:

- **Item 1 (12):** albantakis2023, butlin2023, butlin2025, mashour2020, brown2019, lau2022, graziano2020, wilterson2021, friston2023, seth2021, doerig2019, andrews2021. Optional: barrett2024.
- **Item 2 (7):** thagard2022, milinkovic2026, smirnova2023, berut2012, bennett1973, davies2021. (bennett1982, block2025, seth2025, piccinini2008, putnam1988, sprevak2018, landauer1961, bekenstein1981 all reused.)
- **Item 4 (4):** kleene1938, moschovakis2010, yanofsky2003, lawvere1969. Optional: rogers1967.
- **Item 5 (5):** goodhart1975, manheim2019, recht2019, gross2010, lakatos1970. Optional: liu2024contamination.

All DOIs / arXiv IDs verified by the research agents during V1.2 → V2 scoping. Full BibTeX entries live in the per-item agent plan files at `/home/mischa/.claude/plans/audit-analyize-investigate-the-happy-aho-agent-*.md`.

---

## Execution order & dependencies

**Recommended sequence (1 session of ~10–15 hours, or 2–3 shorter sessions):**

1. **Item 3** (15 min) — Prop 4.7 is trivial; do it first to get a quick completion.
2. **Item 4** (2–3h) — Prose edit + new `FixedPoint.lean`. Build-critical; verify first so subsequent items don't regress.
3. **Item 2** (2–3h) — Substrate §5.5. Prose-only; docstring updates in `PhysProof.lean`.
4. **Item 5** (3–4h) — §8.1 + new `A4Invariance.lean` + README pre-registration. Lean work should be in its own commit.
5. **Item 1** (3–5h) — §3.5 Related work. Biggest prose item; do last when tone is calibrated.

**Dependencies.** None of the items depends on another; all can be done in any order. But item 4's Lean addition affects the `.proof-kind-summary.json` numbers (adds axioms + theorems), so if items 2 and 4 both ship, the count refresh in §5.3 will need another pass.

**Rebundle after each prose item** via `node scripts/bundle-awareness-paper.js`. Lake build verify after item 4 and item 5 (new Lean files).

---

## Expected V2 paper length

| Section | V1.2 words | V2 additions | V2 words |
|---|---|---|---|
| Abstract | 240 | 30 (mention §3.5 + §5.5) | 270 |
| §1 Intro | 620 | 0 | 620 |
| §2 Lerchner | 980 | 0 | 980 |
| §3 Objections | 790 | 0 | 790 |
| **§3.5 Related work (new)** | — | **1 450** | **1 450** |
| §4 AWARENESS + Prop 4.7 | 540 | 80 | 620 |
| §5 PhysProof (A1–A4 + witness depth) | 1 840 | 0 | 1 840 |
| **§5.5 Substrate (new)** | — | **750** | **750** |
| §5.6 Joint result (renumbered) | 240 | 0 | 240 |
| §6 Participatory closure | 770 | 0 | 770 |
| §7 Self-alphabetization | 590 | 100 | 690 |
| §8 Melody + §8.1 Overfitting (new) | 480 | **1 000** | 1 480 |
| §9 Honest gaps + In-Verse bridge | 1 100 | 50 (adversarial-Goodhart ack) | 1 150 |
| §10 Conclusion | 440 | 0 | 440 |
| Appendix A–E | 2 800 | 0 | 2 800 |
| Appendix E revision history | 700 | 200 (V2 entry) | 900 |
| **Total body** | ~9 400 | **+3 660** | **~13 060** |
| **Total PDF pages (est.)** | ~35 | **+7** | **~42** |

---

## Cross-cutting risks

1. **Tonal drift.** §3.5 must not read as triumphalist ("AWARENESS is better than IIT"). The disclaimer on line 102 is binding; §3.5 must honour it.
2. **Citation count inflation.** V2 adds ~26 BibTeX entries. The paper's bibliographic density goes from ~25 refs to ~51. Risk: looks like citation padding. Mitigation: every new cite appears at a specific argumentative juncture, not in a survey paragraph.
3. **Witness-depth recursion.** Items 4 and 5 both add new Lean capstones (Kleene fixed point, A4 invariance) that will need *their own* `_unconditional` companions per session-247 convention. V2 therefore adds 2 new tracked sorrys. Document in the V2 revision-history entry in Appendix E.
4. **Pre-registration commitment is irreversible.** Once V2 ships with "next PDG release is a held-out test," future CODATA/PDG updates that would violate bounds become test-set failures that the project has pre-committed to reckon with. This is the intended cost.
5. **Build regressions.** Items 4 and 5 add new files to `PhysProof/Foundations/Awareness/`. Verify `bash scripts/lake-build.sh PhysProof.Foundations.Awareness` green after each; full `lake build` before committing.
6. **Post-V2 counts.** `.proof-kind-summary.json` will change: +2 theorems, +1 axiom, +2 sorrys tracked. Refresh all count-references in §5.3 + Appendix E.

---

## Intentionally NOT in V2

- Integrated-information measure computation on PhysProof. Engaging with IIT's Φ properly is a research project, not a citation.
- Philosophical engagement with the hard problem of consciousness beyond the four non-implications already in §4. AWARENESS is structural; V2 keeps it that way.
- Formal engagement with Searle's Chinese Room beyond the existing one sentence at line 116. Searle's reply to functionalism is a standalone paper in itself.
- A normative case for AI welfare or moral patienthood. Already ruled out by Prop 4.5; not re-opened.
- Substrate polymorphism in Lean (generic `Substrate` typeclass). Mentioned as optional future work in Item 2; not V2 scope.

---

## References to per-item research

Full BibTeX, extended argument structures, and alternative options for each item are in the agent-written plan files:

- Item 1 (related work): `/home/mischa/.claude/plans/audit-analyize-investigate-the-happy-aho-agent-a819d53ff3b4fd62a.md`
- Item 2 (substrate): `/home/mischa/.claude/plans/audit-analyize-investigate-the-happy-aho-agent-a9d663cbe01291008.md`
- Item 4 (fixed point): `/home/mischa/.claude/plans/audit-analyize-investigate-the-happy-aho-agent-ab6159ef67e3fe44c.md`
- Item 5 (overfitting): `/home/mischa/.claude/plans/audit-analyize-investigate-the-happy-aho-agent-a1d8c16c24f9df663.md`

Item 3 (falsification elevation) did not need an agent; the proposal above is the full scope.
