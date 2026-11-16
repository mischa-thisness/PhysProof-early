# PhysProof Roadmap

Forward-looking view. For session-by-session state, see [`CLAUDE.md`](CLAUDE.md) § "Current Project State". For the strategic framing, see [`docs/STRATEGY.md`](docs/STRATEGY.md). For per-phase execution detail, see [`.planning/`](.planning/).

---

## Current state (session <!-- AUTO-STATE:session -->1061<!-- /AUTO-STATE:session -->)

Counts below are AUTO-STATE markers refilled by `scripts/update-doc-state.py`;
they track the live source-of-truth files rather than a snapshot. This block
was frozen at session 307 until the session-789 documentation audit.

**Open sorrys: <!-- AUTO-STATE:counts:open -->8<!-- /AUTO-STATE:counts:open -->** (1 attackable now and 7 held for statement review on 2026-11-12, per `.effort-summary.json`), plus <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions (paper-§8 `HonestGaps`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`, `LanguageOfThought`, `Sun`) which are **not** a backlog.

**Honest done: <!-- AUTO-STATE:counts:headline -->650 = 570 genuine + 22 specified + 58 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->**, of <!-- AUTO-STATE:counts:total -->865<!-- /AUTO-STATE:counts:total --> tracked declarations. Silent axiom-discharge count: 0.

**Axioms: <!-- AUTO-STATE:axioms -->91 axioms<!-- /AUTO-STATE:axioms -->** at <!-- AUTO-STATE:axioms:levels -->L2 20 · L3 5 · L4 65 · L5 1<!-- /AUTO-STATE:axioms:levels -->. Average trust level <!-- AUTO-STATE:axioms:trust-avg -->1.64<!-- /AUTO-STATE:axioms:trust-avg --> against a ≥ 2.20 target; <!-- AUTO-STATE:axioms:coverage-pct -->0.0%<!-- /AUTO-STATE:axioms:coverage-pct --> occur in measured axiom closures of registered validation witnesses (checked receipt reuse permitted; proof dependence is distinct from experimental confirmation, and unregistered rows remain unmeasured).

**Validation benchmark rows: <!-- AUTO-STATE:experiments -->373<!-- /AUTO-STATE:experiments --> across <!-- AUTO-STATE:validation-files -->90<!-- /AUTO-STATE:validation-files --> files in 7 domains** (<!-- AUTO-STATE:experiments-passfail -->366 pass / 6 fail<!-- /AUTO-STATE:experiments-passfail -->). Every physics domain is past the ≥ 20 threshold.

**Library: <!-- AUTO-STATE:lean-files -->1301<!-- /AUTO-STATE:lean-files --> Lean files, <!-- AUTO-STATE:lean-loc -->736500<!-- /AUTO-STATE:lean-loc --> lines, <!-- AUTO-STATE:dashboard-nodes -->643<!-- /AUTO-STATE:dashboard-nodes --> dashboard nodes.**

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

## Precision hydrogen: corrections selected by experiment

The 2026 centroid constrains an exact correction combination together with
the stored 2013 1S–2S interval. Coupled radial Coulomb–Dirac equations, explicit
polynomial solutions for all four levels and certified radical enclosures give
a 4.323419–4.323422 GHz correction, leaving 1.062022–1.062026 GHz unexplained by
the one-body model.

The finite-mass extension retains the displayed finite-mass terms of CODATA Eq. (30).
Their algebra follows from a specified energy expression; the physical mass law
is not derived from the current project axioms. The angular term cancels in the
1:2 fine-structure centroid, and the remaining term lowers the transition ratio
for every positive proton/electron mass ratio on the stated coupling box. Across
the authored mass envelope [1836.15267, 1836.15268], it shifts the prediction
calibrated to 1S–2S by −5.148 to −5.142 MHz. The required omitted combination is
therefore 1.067167–1.067171 GHz. The unified theorem preserves the Rydberg,
Dirac-only and retained finite-mass failures, with a positive first-line fit
showing that the exclusion premise is achievable.

**Next:** derive and bound the combination of omitted corrections to both
transitions, including higher-order recoil, radiative and finite-size terms.
The displayed numerical envelope covers input variation, not a physical
remainder. A complete comparison also needs the measurement model and covariance.
A common reduced-mass rescaling cannot repair the ratio. The relativistic
Dirac operator domain and spectral completeness remain separate obligations;
the nonrelativistic Coulomb realization is already proved in `HydrogenForm`. No new benchmark row is counted for these
consequences of existing observations.
[Radial derivation and source review](META/hydrogen-correction-936/research.md);
[finite-mass conventions and remaining proof obligations](META/hydrogen-recoil-936/research-recoil.md).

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

## Compiled-paper line (sessions 306 → 763 cohort; <!-- AUTO-STATE:papers -->24<!-- /AUTO-STATE:papers --> companion papers total)

The In-Verse Elephant established a repeatable move: take a serious outside
argument, compile it into a machine-checkable register-sort of claims, and let
the verdict distribution be the result. Each paper contributes its own
permanent-by-design admissions under the same DO-NOT-DISCHARGE policy. The table
below covers the sessions 306 → 763 cohort; see [`Papers/README.md`](Papers/README.md)
for the complete <!-- AUTO-STATE:papers -->24<!-- /AUTO-STATE:papers -->-paper status ledger (including the later compiled papers
through *Math 2.0*, the October 2026 research/applications papers, and the
TheoPhysEval benchmark suites).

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

1. **In-house debt axioms (L2, currently <!-- AUTO-STATE:axioms:levels -->L2 20 · L3 5 · L4 65 · L5 1<!-- /AUTO-STATE:axioms:levels -->).** Tracked in `PhysProof/Axioms/MathLibDebt.lean` and inventoried in [docs/MATHLIB-BLOCKERS-REPORT.md](docs/MATHLIB-BLOCKERS-REPORT.md) — read that document as the build queue its charter banner says it is.
2. **The L5 placeholder.** One axiom sits at L5: `KillingFormNegativeDefinite.placeholder` (`PhysProof/Algebra/LieGroup/CompactSimple.lean`). It exists *because* s648 removed a degenerate-witness fake proof and replaced it with an honest named debt axiom — the level went 0 → 1 as the tree got more honest. It matches the `opaque P : Prop; axiom P.placeholder : P` shape that `axiom-stratification.py`'s ledgers exempt, but was never registered in `frontierResearchItems` or `mathlibDebtItems`. Whether it is L2 (Knapp Cor. IV.4.29, textbook) or L4 (blocked on our own placeholder `LieAlgebraOf` type) is an open classification call.
3. **Trust average below target.** <!-- AUTO-STATE:axioms:trust-avg -->1.64<!-- /AUTO-STATE:axioms:trust-avg --> against the ≥ 2.20 goal.

## Open items from session 917 (milestone checklist)

> **Dated milestone checklist (captured at session 917, 2026-10-06; current project state is session <!-- AUTO-STATE:session -->1061<!-- /AUTO-STATE:session -->).** The 22 items below record the action list from the session-917 close-out and the 2026-10-05 two-seat merge, with their `JOURNAL/continuity/` decision IDs preserved so `/roadmap` can join each entry against its live resolution status. For live continuity records across all sessions up to <!-- AUTO-STATE:session -->1061<!-- /AUTO-STATE:session -->, consult `JOURNAL/continuity/decisions.jsonl` (`python3 scripts/session-record.py status`) and `.session-continuity.json`.

Each item has a decision record in `JOURNAL/continuity/`, and the session
briefing lists it under "Recorded decisions". When an item is done, add a
followup record with `python3 scripts/session-record.py add` (status `answered` or
`resolved`, with evidence), then delete its entry here.

Each entry names its decision id in parentheses, as (`decision-id`). The
dashboard's `/roadmap` page shows the current status of that record beside it.
Items 6–19 come from the two-seat merge of 2026-10-05; their evidence is
`META/s913-mac-merge/MERGE-RECORD.md` ("Open at the merge" and "After the merge
commit").

### From the session-917 close-out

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
   about 300–500 lines (uncalibrated). **Done in s918**: proved, pure kernel
   (`BayesLearnerProgress.expected_total_reward_le_card`, Part 9, about 330 lines),
   with a kernel-checked witness that the budget term is necessary; register row
   C39 moved to `scopeBoundary`. Only the truth needs full support.
5. **Curiosity as an acting agent** (`s917-curiosity-agent-thesis`). Decide
   whether to build a minimal acting-agent layer, a finite MDP or bandit with a
   compression-progress reward, so that Schmidhuber's third thesis can be
   stated at all. First check whether any other in-tree consumer would use it.
   A design decision first; HARD if built.

### Owner decisions from the two-seat merge

6. **Six leaked test events on the live feed** (`s917-merge-test-events`). A
   merge verification run pushed six test `note` events ("This is an actual test
   observation"; sessions 913, 916 and 917) to `/api/events`. Six correction
   follow-up records mark them; nothing was deleted. Delete them from the live
   store, or keep them beside the corrections. A decision; small either way.
7. **Emission targets** (`s917-emission-targets`). `OPERATIONS.md` and
   `DIRECTIVES.md` state "15 manual activity + 3 thinking + 1 SVG per session",
   and `scripts/emission-compliance.py` scores against `MIN_ACTIVITY_EVENTS = 15`.
   `docs/SESSION-CONTINUITY.md` says "Frequency is not an event quota". Decide
   which stands, then align the other side. A decision, then EASY.
8. **Session numbers across two seats** (`s917-seat-session-numbering`).
   `scripts/start-session.sh` allocates the highest `JOURNAL/session-N.md` plus
   one, and nothing reserves a number across seats, so two seats that have not
   pulled each other's journals take the same number. Choose a permanent way for the Linux and Mac
   seats to coordinate. A design decision; build size depends on the choice.
9. **Upward import edge** (`s917-regioncapacity-import-edge`). The Mac seat
   registered the edge `Foundations.QuantumDarwinism.RegionCapacity` →
   `Physics.Quantum.DirichletBox` in `.architecture-layers-baseline.json` as
   explicit debt, with a written reason, and the merge kept it; the layering
   gate (`scripts/check-architecture-layers.py`) reserves baseline writes for
   an explicit human decision. Accept it, or heal it by moving the resonator
   mathematics below `Foundations`. A decision; the healing is not sized.
10. **Three proposal expirations** (`s917-mac-proposal-expirations`). The Mac
    seat expired `prop-2026-08-30-001`, `prop-2026-08-31-001` and
    `prop-2026-09-01-001` in `.proposals.json` (2026-10-04T00:32:05Z), and the
    merge kept them. Confirm them, or reopen any. A decision.

### Lifecycle fixes found on the Linux seat

11. **Close-out journal selectors** (`s917-end-session-journal-selectors`). Five
    selectors in `scripts/end-session.sh` (lines 763, 969, 1012, 1195 and 1321,
    re-run at 1342) take `ls -t JOURNAL/session-*.md | head -1`: the most
    recently modified journal, not the one the content gate checked. Select by
    session number. EASY.
12. **Journal gate and quoted markers** (`s917-journal-gate-quoted-markers`).
    `scripts/journal-quality.py` (line 383) rejects any journal whose text
    contains its draft markers, including honest prose that quotes them.
    Match the markers only where they act as markers. EASY.
13. **Publishing a stale continuity report** (`s917-push-dashboard-continuity-rebuild`).
    `scripts/push-dashboard.sh` sends the tracked `.session-continuity.json`
    without rebuilding it. The live report (generated 2026-10-06T01:40Z) lacks
    the two follow-ups recorded at 19:44–19:45 MDT, among them the
    `session-917-allocation` resolution. Rebuild with
    `scripts/build-session-continuity.py` before sending. EASY.
14. **Daemon hook in a worktree** (`s917-ensure-daemons-worktree-cd`).
    `.claude/hooks/ensure-daemons.sh` changes to `git rev-parse --show-toplevel`,
    so a session working in a worktree stops the main checkout's metrics daemons
    and starts its own (it happened on 2026-10-05, 09:39–09:45 MDT). Change to
    the parent of `git rev-parse --git-common-dir` instead. EASY.

### Content

15. **Progress annotations** (`s917-progress-evidence-review`).
    `data/progress-evidence.json` is the Mac seat's hand-reviewed file. Its label
    "Session 914 · Stone correspondence" and two unpinned line numbers need a
    reviewed edit; until then `/progress` shows those panels as stale. EASY,
    but it needs review.
16. **The working label `s913`** (`s917-s913-relabel-pass`). In living text
    (everything outside `META/`, `JOURNAL/` and `heartbeats.md`), `s913` means
    the Linux seat's work that became session 917, except in six Mac-seat record
    ids that mean the Mac seat's own session 913. `git grep -o s913` counted 140
    such mentions at the merge and counts 199 at `8bbb4b673`. A relabel pass is a
    separate, reviewable change. MEDIUM.

### Only on the MacBook (not reachable from Linux)

17. **Mac-only work** (`s917-macbook-only-work`). The branch
    `preserve-offdiag-299cd7a2` (at `299cd7a2a…`) and a dirty, deliberately
    uncommitted `META/s912-unbounded-scope/PLAN.md` exist only on the MacBook.
    Push or discard them from that machine. A decision for the Mac seat.

### Housekeeping

18. **Heartbeat 666 has no plain-language gloss** (`s917-heartbeat-666-gloss`).
    The strict heartbeat lint failed on #666 at the merge and on both parents.
    Since heartbeat 686 it falls outside the lint's default 20-entry window, so
    `heartbeat-lint.py --strict` passes again; with `--recent 21` it still
    fails. Add a gloss or record an exemption. EASY.
19. **Merge leftovers** (`s917-merge-leftovers-cleanup`). Delete
    `/home/mischa/projects/.physproof-merge-s913` (2.2 GB),
    `/home/mischa/projects/.physproof-merge-s913-landing-backup` (27 MB) and
    `.lake/build.pre-merge-20261005T101442` (1.6 GB) once the owner is satisfied
    with the merge. Measured with `du -sh` on 2026-10-05. TRIVIAL, but
    irreversible.

### Carried forward from the Mac seat's session 915

These two decisions were recorded in session 916 from the session-915 journal
("What should happen next"); neither has a follow-up yet.

20. **Census source fingerprints** (`census-source-fingerprints`). Record the
    source fingerprint when an axiom census is generated, so historical
    comparisons on `/progress` need fewer retrospective pairing reviews. Session
    915 rated further historical comparisons MEDIUM without it.
21. **Declaration index scopes** (`declaration-index-scopes`). The older
    declaration index treats some `end` of a Lean section as the end of a
    namespace, which shortens names the compiler records correctly. Repair it,
    keeping compiler-resolved names and regression controls. Not sized.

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
