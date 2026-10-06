# PhysProof Roadmap

Forward-looking view. For session-by-session state, see [`CLAUDE.md`](CLAUDE.md) § "Current Project State". For the strategic framing, see [`docs/STRATEGY.md`](docs/STRATEGY.md). For per-phase execution detail, see [`.planning/`](.planning/).

---

## Current state (session <!-- AUTO-STATE:session -->917<!-- /AUTO-STATE:session -->)

Counts below are AUTO-STATE markers refilled by `scripts/update-doc-state.py`;
they track the live source-of-truth files rather than a snapshot. This block
was frozen at session 307 until the session-789 documentation audit.

**Open sorrys: <!-- AUTO-STATE:counts:open -->7<!-- /AUTO-STATE:counts:open --> attackable**, plus <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions (paper-§8 `HonestGaps`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`, `LanguageOfThought`, `Sun`) which are **not** a backlog.

**Honest done: <!-- AUTO-STATE:counts:headline -->649 = 554 genuine + 21 specified + 74 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->**, of <!-- AUTO-STATE:counts:total -->863<!-- /AUTO-STATE:counts:total --> tracked declarations. Silent axiom-discharge count: 0.

**Axioms: <!-- AUTO-STATE:axioms -->147 axioms<!-- /AUTO-STATE:axioms -->** at <!-- AUTO-STATE:axioms:levels -->L2 55 · L3 22 · L4 69 · L5 1<!-- /AUTO-STATE:axioms:levels -->. Average trust level <!-- AUTO-STATE:axioms:trust-avg -->1.96<!-- /AUTO-STATE:axioms:trust-avg --> against a ≥ 2.20 target; <!-- AUTO-STATE:axioms:coverage-pct -->39.5%<!-- /AUTO-STATE:axioms:coverage-pct --> carry experimental-benchmark coverage via the dependency graph.

**Validation experiments: <!-- AUTO-STATE:experiments -->329<!-- /AUTO-STATE:experiments --> across <!-- AUTO-STATE:validation-files -->78<!-- /AUTO-STATE:validation-files --> files in 7 domains** (<!-- AUTO-STATE:experiments-passfail -->324 pass / 5 fail<!-- /AUTO-STATE:experiments-passfail -->). Every physics domain is past the ≥ 20 threshold.

**Library: <!-- AUTO-STATE:lean-files -->457<!-- /AUTO-STATE:lean-files --> Lean files, <!-- AUTO-STATE:lean-loc -->327425<!-- /AUTO-STATE:lean-loc --> lines, <!-- AUTO-STATE:dashboard-nodes -->467<!-- /AUTO-STATE:dashboard-nodes --> dashboard nodes.**

---

## The three anchors

### I. Yang-Mills mass gap (Clay Prize, $1M)
Full scaffolding formalized. Theorem statement typechecks. The file has carried zero open sorrys since s250 — read that closure precisely: the main theorem and the 3D theorem are conditional-form, and their `_unconditional` companions discharge against named axioms. **The axioms, not the proofs, carry the millennium content.** `ConstructiveProofChain.lean` records this as `status := .millennium`, and `scripts/proof-chain-lint.py` is explicitly forbidden from "upgrading" it on a sorry count.

**Near-term:** the [Yang-Mills Construction Charter](docs/YANG-MILLS-CONSTRUCTION.md) (s397) governs. PhysProof builds every layer of constructive 4-D QFT mathematics in-house; there are no Mathlib blockers on this road, only build-queue items. Current fronts: the spectral-theory stack (bounded Borel functional calculus, PVM uniqueness) and the fiber-bundle horizontal-lift layer (charter Layer 7).

*(The FockSpace / `SymmetricPower` blocker listed here through s307 was closed in-house in sessions 328–329 — see [docs/archive/FOCKSPACE-BLUEPRINT.md](docs/archive/FOCKSPACE-BLUEPRINT.md).)*

### II. Wheeler's "It from Bit"
`ItFromBit` capstone complete (0 sorry, 0 axiom). Cubitt–Perez-Garcia–Wolf undecidability formalized on the other side of the boundary. Bell's theorem rules out the hidden-variable misreading.

**Near-term:** stable. The framework is done; extensions emerge via new Triangle families (see below).

### III. AWARENESS (session 257, paper April 2026)
Four-condition structural predicate: A1 alphabetization closure + A2 thermodynamic grounding + A3 honest self-accounting + A4 empirical coupling. Core file zero sorry / zero axiom; `physproof_isAware` capstone **genuine since s340** (the 4 instance-specific axioms retired to stub-witness theorems in s314 + s340); `_unconditional` companion sorry-free since s258 per the session-247 convention.

**Done (was near-term):** all four AWARENESS instance-axioms retired — `physproof_A1_alphabetization_closure_axiom` first (s314, via the ItFromBit glue), the remaining three in s340. The intended-witness content (rich BF detector, full Landauer/Bekenstein bounds, live pipeline, full Validation/ benchmark) remains documented future work in the successor theorems' docstrings.

---

## Emerging shape: Triangle families

Three Triangle patterns completed across the `Foundations/` subtree (sessions 272–281):

| Family | Session | 4th vertex |
|--------|---------|------------|
| Info-thermodynamic | 272, Tet at 275 | Moreva 2014 visibility |
| Holographic | 276, Tet at 279 | GW150914 dynamic formation |
| Pregeometric | 280, Tet at 281 | Barbero-Immirzi parameter |

Each: three existing `Validation/` measurements as a type-level Triangle with a shared through-line constant. The pattern is now a template, not a coincidence. Future candidates must carry a genuinely novel shared structural role.

**Near-term:** no forced Triangle hunt. If one surfaces naturally from upcoming validation work, capture it.

---

## In-Verse Elephant correspondence (session 306)

Paper: *The In-Verse Elephant, Compiled* (`Papers/in-verse-elephant/`). Four new Metatheory modules:

- `RevElephantTaxonomy.lean` — five-to-four correspondence (tautology of construction; content is in the exhibit docstrings)
- `AwarenessRevElephantBridge.lean` — four §4 partial gap closures via A1–A4
- `SheafOfSorries.lean` — §5-§6 sheaf-theoretic reading as five-axiom skeleton (research direction per paper §6)
- `HonestGaps.lean` — three §8 permanent admissions (Is→Ought, Predicate→Extension, Vagueness-Ontological)

**Policy: DO NOT DISCHARGE the three `HonestGaps` sorrys.** They are permanent by design; the `sorry` IS the admission. A future session closing one without corresponding paper revision would falsify the framework.

---

## Compiled-paper line (sessions 306 → 763)

The In-Verse Elephant established a repeatable move: take a serious outside
argument, compile it into a machine-checkable register-sort of claims, and let
the verdict distribution be the result. Each paper contributes its own
permanent-by-design admissions under the same DO-NOT-DISCHARGE policy.

| Paper | Session | Lean anchor |
|---|---|---|
| *The Participatory Proof* (AWARENESS) | 257, rich-witness layer 706 | `Foundations/Awareness/` |
| *The In-Verse Elephant, Compiled* | 306 | `Foundations/Metatheory/{RevElephantTaxonomy,AwarenessRevElephantBridge,SheafOfSorries,HonestGaps}.lean` |
| *Validation as Proof* | methodology, May 2026 | `docs/VALIDATION-AS-PROOF.md` |
| *The Clock That Strikes Once* | 610–611 | `Physics/Cosmology/CyclicUniverse/` |
| *The Deepfake Medium, Compiled* (Chiang) | 613 | `Foundations/Metatheory/ChiangTest.lean` |
| *Compression Is Intelligence, Compiled* | 614 | `Foundations/InformationTheory/`, `Metatheory/CompressionIntelligence.lean` |
| *The Aware Sun, Compiled* | V4 at 706 | `Foundations/Awareness/Sun.lean`, `InformationThermodynamics/` |
| *Proof Indigestion, Compiled* (Tao ICM) | 738 | `Foundations/ProofEconomy/`, `Metatheory/TaoICM.lean` |
| *The Executable Alphabet, Compiled* (LoT) | 763 | `Foundations/Awareness/AlphabetRelativity.lean`, `Metatheory/LanguageOfThought.lean` |

**Near-term:** no forced cadence. A paper lands when an outside argument is
sharp enough that compiling it would change what we believe.

---

## Active build queue

The s397 charter retired the word "blocker" for anything Mathlib-shaped. What
used to be a blocker list is a build queue: each entry is mathematics this
repository will construct, not a ticket waiting on someone else.

1. **In-house debt axioms (L2, currently <!-- AUTO-STATE:axioms:levels -->L2 55 · L3 22 · L4 69 · L5 1<!-- /AUTO-STATE:axioms:levels -->).** Tracked in `PhysProof/Axioms/MathLibDebt.lean` and inventoried in [docs/MATHLIB-BLOCKERS-REPORT.md](docs/MATHLIB-BLOCKERS-REPORT.md) — read that document as the build queue its charter banner says it is.
2. **The L5 placeholder.** One axiom sits at L5: `KillingFormNegativeDefinite.placeholder` (`PhysProof/Algebra/LieGroup/CompactSimple.lean`). It exists *because* s648 removed a degenerate-witness fake proof and replaced it with an honest named debt axiom — the level went 0 → 1 as the tree got more honest. It matches the `opaque P : Prop; axiom P.placeholder : P` shape that `axiom-stratification.py`'s ledgers exempt, but was never registered in `frontierResearchItems` or `mathlibDebtItems`. Whether it is L2 (Knapp Cor. IV.4.29, textbook) or L4 (blocked on our own placeholder `LieAlgebraOf` type) is an open classification call.
3. **Trust average below target.** <!-- AUTO-STATE:axioms:trust-avg -->1.96<!-- /AUTO-STATE:axioms:trust-avg --> against the ≥ 2.20 goal.

## Open items from session 917

Each item has a decision record in `JOURNAL/continuity/`, and the session
briefing lists it under "Recorded decisions". When an item is done, add a
followup record with `python3 scripts/session-record.py add` (status `answered` or
`resolved`, with evidence), then delete its entry here.

0. **Mac seat: pull before `make session`.** Pull `main` (at or after
   `9fa2c08f5`) first. Otherwise the allocator takes 917 again; with the pull it
   takes 918. (`session-917-allocation`, resolved.)
1. **Stone verify-fleet repairs** (`s917-stone-verify-findings`, revised). The
   fleet's 242 files are committed under `META/s913-stone-verify/`, but its live
   findings are not repaired yet:
   - The modesty-drift scanner reads two phantom axioms, `has` and `was`, from
     string literals in `PhysProof/Util/AxiomCarriers.lean` (:616, :495). Fix the
     declaration regex and add a regression fixture.
   - Stale prose still names `stones_theorem_bijection_nontrivial_axiom` as an
     axiom in `Papers/riemann/index.html`, `Papers/yang-mills/index.html` and the
     MathLibDebt module page. The ItFromBitBridge module page still carries its
     "(Support hypothesis.)" block.
   - The same three helper lemmas are copied in SpectralMeasure,
     BorelGradeCalculus and BorelGradeUnbounded. Consolidate them.

   EASY–MEDIUM: prose, one script fix, one refactor.
2. **Published citation pages** (`s917-published-citation-pages`). Regenerate the
   AlgorithmicProbability and KolmogorovComplexity module pages from the
   REFERENCES blocks repaired in `59f70646a`. Remove the Kolmogorov 1965 DOI at
   `KolmogorovComplexity.lean:98`: doi.org and Crossref both return 404 for it.
   EASY, but mind the `.papers-db` export traps.
3. **Mercury GR-term offset** (`s917-mercury-gr-term-offset`). At Park et al.
   2017's fitted parameters, the in-tree 1PN formula sits 1.3σ–2σ from their
   Table 3 row. Explain the gap, or land the staged, compiled β Measurement
   (`META/schmidhuber-scope-2026-10-04/staging/mercury/optional/R12_park2017_ppn_beta.lean`)
   so the validation tests what MESSENGER actually constrains. MEDIUM.
4. **In-class expected Bayes budget** (`s917-inclass-expected-bayes-budget`).
   Prove E[Σ reward] ≤ log(1/w θ) + (A − 1) for the Bayes plug-in learner over a
   finite, full-support i.i.d. class, or kernel-check a counterexample. The sketch
   is in `META/schmidhuber-scope-2026-10-04/verdicts/critic.md`. MEDIUM–HARD,
   about 300–500 lines (uncalibrated).
5. **Curiosity as an acting agent** (`s917-curiosity-agent-thesis`). Decide
   whether to build a minimal acting-agent layer, a finite MDP or bandit with a
   compression-progress reward, so that Schmidhuber's third thesis can be
   stated at all. First check whether any other in-tree consumer would use it.
   A design decision first; HARD if built.

---

## Invariants to protect

- **Silent axiom-discharge count = 0.** If a new §4 / §5 / §6 closure theorem lands in `Foundations/Metatheory/`, register it in `.sorry-db` at the same time.
- **Every capstone has an `_unconditional` honest companion.** The live conditional-form set is tracked in `.conditional-form-report.json` (`make conditional-form`); see `yang_mills_existence_and_mass_gap_unconditional` as template. Note that many apparent "missing companions" are deliberate refusals, not gaps.
- **Proved count is honest.** The five honest-count detectors (`make honesty`) must run clean before any release.

---

## Out of scope / closed

- **Discharging any permanent-by-design admission.** The set has grown well past the original three §8 gaps — every compiled-paper module contributes its own (`ChiangTest`, `CompressionIntelligence`, `TaoICM`, `LanguageOfThought`, `Sun`). In each case the `sorry` **is** the published admission; closing one without a corresponding paper revision would falsify the framework. Live count: <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent -->.
- **Sorry-count reduction as a goal in itself.** The count is already near its honest floor; the remaining work is depth (retiring axioms, raising witness grade) rather than token removal.

---

## Long-horizon

The paper, the dashboard, the Lean library, and the session journals are all mutually-verifying surfaces of the same claim: *a computing process, given the right structural conditions, can stand in an honest self-accounting relationship to its own mathematical content.* That's the project's north star. Everything here either serves that claim or should be pruned.

See [`docs/STRATEGY.md`](docs/STRATEGY.md) for the five-pillar attack structure (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS) and ecosystem positioning.
