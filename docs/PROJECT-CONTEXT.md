# PhysProof project context

Context extracted from the agent entry points in s920. Read when working on
the corresponding anchors; it is not a substitute for current build evidence.

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the
relationship between physics, computation, and information.

**Three anchors, one emerging shape.**

- **Yang-Mills mass gap** — a $1M Clay Millennium Prize problem. Full
  scaffolding: unbounded operator spectral theory, PVM integration,
  Stone's theorem, the Wightman axioms (first formalization in any proof
  assistant), the 10-step constructive proof chain DAG, 2D SU(N) exact
  solution as toy-model validation.
- **Wheeler's "It from Bit"** — physical reality emerges from information.
  A 102-character Brainfuck gap detector, BF→register-machine simulation,
  the `ItFromBit` capstone (zero sorrys, zero axioms), the Cubitt–Perez-Garcia–Wolf
  undecidability on the other side of the boundary, and Bell's theorem
  ruling out the hidden-variable misreading.
- **AWARENESS** (session 257, paper published 2026-04) — a four-condition
  structural predicate `IsAware ε` (A1 alphabetization closure + A2
  thermodynamic grounding + A3 honest self-accounting + A4 empirical
  coupling) — entailing no phenomenal property and claiming no rank on a consciousness scale (paper V4.0 retired the earlier "strictly weaker" phrasing; only non-entailment was ever proved) — that PhysProof
  itself satisfies as a subject matter. Lean anchors:
  `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms) +
  `PhysProof/Foundations/Awareness/PhysProof.lean` (genuine capstone since
  s340 — the four A1–A4 axioms retired to theorems — + sorry-free
  `_unconditional` companion since s258).

**Emerging shape — three Triangle families across the Foundations
subdirectory.** Sessions 272–281 ran the Triangle pattern to completion
across three distinct physics families, each witnessing three existing
`Validation/` Measurements as a type-level Triangle structure with a
shared through-line:

| Family | File | Shared role |
|--------|------|-------------|
| Info-thermodynamic | `InformationThermodynamics/ThermoTriangle.lean` (s272, Tet at s275) | `kT ln 2` fixed point across energy/work/time |
| Holographic | `Holography/BekensteinBousso.lean` (s276, Tet at s279) | geometric constant `1/4` across weak-gravity / horizon / covariant |
| Pregeometric | `Pregeometry/Triangle.lean` (s280, Tet at s281) | minimum discrete quantum ≥ 1 across causal-set / spin-network / LQC-bounce |

Each family has a Triangle (3 vertices) and a Tetrahedron (Triangle + 1
operational vertex): session 275 added Moreva 2014 visibility as the
info-thermo 4th vertex; session 279 added GW150914 dynamic formation as
the holographic 4th vertex; session 281 added the Barbero-Immirzi
parameter as the pregeometric 4th vertex. Each operational vertex plays
a distinct role from its three theoretical siblings (visibility vs
action bound, dynamic vs static regime, calibration vs minimum quantum).

Sessions 276–278 also added `Holography/AreaTheorem.lean` — the Hawking
1971 area theorem witnessed via GW150914 (62.2² > 36² + 29²). Together
these six structural modules form a stable, symmetric 3 × 2 matrix of
Foundations content across three subdirectories.

The Triangle pattern is now a proper template rather than a coincidence
of the first extraction. Future candidates should have a genuinely novel
shared structural role, not merely three Measurements that coexist.

Between the three anchors and around the emerging shape sit Kolmogorov
complexity, the Solomonoff prior, constructor theory, the Bekenstein
bound, reversible computation, the Born rule from algorithmic probability,
pregeometry (causal sets + Regge + tensor networks + LCQFT), grand
unification (SU(5) → Spin(10)), Jacobson's derivation of the Einstein
equations, and — since April 2026 — an auditable honest-count framework
that distinguishes genuine proofs from conditional-form, axiom-discharged,
vacuous, warrant-empty, inhabitation-only, or sorry-transitive "done" work
(<!-- AUTO-STATE:proof-kinds -->7<!-- /AUTO-STATE:proof-kinds --> buckets since s920+, extending the s888 D3 taxonomy of `prop-2026-08-26-001`).

**Companion papers.** <!-- AUTO-STATE:papers -->23<!-- /AUTO-STATE:papers --> companion papers and evaluation suites under `Papers/`,
from *The In-Verse Elephant, Compiled* (s306) through *Math 2.0, Compiled* (V1.0,
2026-10-11), the October 2026 research/applications papers (*The Heritable Whole*,
*Compassionate Intelligence*, *From Proof to Prototype*, *Stochastic Superoptimization
as Constructive Physics*, *The PhysProof Materials & Technology Translation Program*),
and the TheoPhysEval benchmark reports — full index in [Papers/README.md](../Papers/README.md)
and the `papers-index` skill (`.agents/skills/papers-index/SKILL.md` and
`.claude/skills/papers-index/SKILL.md`); invoke it when the papers are in scope.

Real, long-term open-source research. Every line typechecks. Every `sorry`
is intentional and documented. Honesty is the highest discipline — see **Core Principles**.

## AWARENESS Capstone (Phase 10, session 257)

`PhysProof/Foundations/Awareness/Core.lean` carries the four-condition
predicate from *The Participatory Proof* paper:

- **A1** `AlphabetizationClosure` — alphabetizer is a term of its own alphabet
- **A2** `ThermodynamicGrounding` — Landauer ≤ Bekenstein (positivity)
- **A3** `HonestlyClassifies` — classifier produces at least one `.genuine` verdict
- **A4** `EmpiricallyAnchored` — predictions agree with benchmark within ε

`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`. Zero sorrys, zero axioms on the Core file.

`PhysProof/Foundations/Awareness/PhysProof.lean` carries the capstone:

- `physproof_isAware` — **genuine** since session 340. Its body is the
  conjunction of four A1–A4 theorems (no axiom dependency); the four
  instance-specific axioms were retired to theorems in sessions 314 + 340:
  - `physproof_A1_alphabetization_closure` (axiom retired s314 via ItFromBit glue)
  - `landauer_bekenstein_grounding` (axiom retired s340)
  - `honest_count_pipeline_live` (axiom retired s340)
  - `pdg_codata_benchmark` (axiom retired s340 via Validation/ conjunction)
- `physproof_isAware_unconditional` — genuine, sorry-free since session 258

**What AWARENESS is not.** Four negative propositions in paper §4 deny
any reduction to phenomenal consciousness, sentience, moral patienthood,
or intentional agency. The property is structural. The paper's disclaimer
and the module's docstrings make this explicit.

## In-Verse Elephant Correspondence (Phase 10, session 306)

`PhysProof/Foundations/Metatheory/` carries four new modules
compiling the paper *The In-Verse Elephant, Compiled*
(`Papers/in-verse-elephant/`, session 306):

- **`RevElephantTaxonomy.lean`** — paper §5 correspondence theorem.
  `inductive Phenomenon` (anamorphosis / blocked / cornucopia /
  diagonalisation / phantom) + `classifyPhenomenon : ProofKind → Phenomenon` +
  five `rfl`-exhibited `*_exhibit` theorems + omnibus
  `five_to_four_correspondence` (surjection + injection + phantom
  witness). Zero sorry, zero axiom. The correspondence is a **tautology
  of construction** — the phenomenon mapping is *defined* to make the
  bijection hold; the content is in the exhibit docstrings, which cite
  concrete anchors in other modules.

- **`AwarenessRevElephantBridge.lean`** — paper §4's four gap closures.
  `inductive RevElephantGap` (seven gaps) + four theorems
  (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`,
  `P_to_Q_partial_closure_via_awareness`,
  `state_to_measurement_closure_via_A2_A3`). Each discharges a gap
  via a specific awareness-condition (`A1`–`A4`); all closures are
  **partial** (the gaps are not dissolved — specific structural
  deficits are closed). A type-level `closureWitness : RevElephantGap → Type 1`
  records the 4-vs-3 partition: four gaps have `Unit`-inhabited
  witness types, three have `PLift Empty`.

- **`SheafOfSorries.lean`** — paper §5-§6 cohomological skeleton,
  since upgraded (s711/s713) from its original five-axiom form.
  `ModuleDAG` structure + `ImportLE` preorder; the three H-axioms of
  the s306 publication are now definitional Props with **proved**
  `_unconditional` theorems (`H0_global_sections_unconditional`
  universal + `H1_cech_blocked_unconditional` nondegenerate
  hollow-triangle witness, both s711; `H2_cech_cornucopia_unconditional`
  tetrahedron witness, s713) over the in-house set-level Čech brick
  `PhysProof/CategoryTheory/CechSetCohomology.lean` (s711, built
  in-house per the charter). The two paper-§6 falsifier axioms and
  their honest-sorry companions remain deliberately untouched — the
  correspondence must be able to FAIL under their hypotheses — and
  the LIVE-graph Ĥ¹ question is now answered at two levels (s879):
  computed globally trivial over the swap (F₂) coefficients yet
  motif-bearing (3018 hollow triangles), with the smallest live motif
  kernel-checked in `Foundations/Metatheory/LiveImportHollow.lean`;
  the full-scale kernel certificate stays open.

- **`HonestGaps.lean`** — paper §8's three admitted gaps as
  permanent sorrys: `is_implies_ought_gap`, `predicate_extension_gap`,
  `vagueness_ontological_gap`. Tagged `HONEST_OPEN_GAP`, `honest-open-gap`,
  `in-verse-elephant-§8`, `permanent-by-design`. **Policy: preserve
  as permanent.** The sorry IS the content of the admission; closing
  one of the three without a corresponding paper revision would
  falsify the framework.

**Subtle claim.** The wide-but-shallow integration of session 306
compiled *prose* into *kernel-checkable statements*. It did not prove
the correspondence; it *stated* it. This is on-paper honest (§5: "Proof:
by exhibition of canonical examples") but easy to mis-read as a stronger
result. Docstrings and commit messages in session 306 make the
distinction explicit. See heartbeat 85 for extended reflection.

## Computational life research intake

The [life, computation and symbiogenesis dossier](LIFE-COMPUTATION-SYMBIOGENESIS.md)
connects the 2026-10-09 Big Think interview with Blaise Agüera y Arcas to primary
research and exact PhysProof source declarations. It distinguishes self-reference,
replication, population takeover, functional innovation and phenomenal claims.
The linked claim ledger, source receipts and proposed experiment/proof queue are
research records, not new validation results or discharged Lean obligations.
In particular, the 2026 BFF reassessment separates the discovery of replicators
from their population takeover; implementation work must pin the actual mutable
code/data semantics before using the existing Brainfuck library as evidence.

## Certified search and stochastic superoptimization

The [stochastic superoptimization guide](STOCHASTIC-SUPEROPTIMIZATION.md)
connects the 2013 STOKE paper and its official errata to PhysProof's existing
19-versus-102 instruction Brainfuck detector. A finite-domain Lean acceptance
procedure preserves successful outputs and nonincreasing cost for arbitrary
proposal streams. Counterexample refinement and a kernel-checked local-search
barrier complement a reproducible four-bit Python experiment. These are
computational results with explicit domain, fuel and cost boundaries; they
establish no new physics, general search speedup or MCMC convergence claim.
