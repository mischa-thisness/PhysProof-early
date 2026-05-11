# §11 External Audit Note — GUT Formalization Literature Scan

**Pre-drafting task #5 for the Grand Unified Proof pillar paper.**
**Author:** Claude (autonomous research, session 447, 2026-05-10).

This audit replaces the YM pillar's Eriksson cross-walk (which exists
because Eriksson 2026 advertises a 29-test mechanical audit specific to
YM). For GUP, the analogous question is whether *any* external
proof-assistant framework exists that the paper would need to cite,
contrast with, or cross-walk against.

---

## TL;DR verdict

**The closest external framework is PhysLean (formerly HepLean,
Tooby-Smith 2024).** It is real, peer-published, on GitHub, and overlaps
the GUP pillar substantively: it formalizes the SU(5) and Pati-Salam
gauge groups, local anomaly cancellation, CKM-matrix structure, and
Two-Higgs-Doublet stability — and listed Spin(10) GUT group-theoretic
properties as a *project idea* (not done). No analogue of Eriksson's
29-test audit specification exists for GUT proofs.

PhysProof is **not** the first Lean formalization of GUT-adjacent
material. PhysProof is the first to wire GUT structure to a
kernel-checked DAG with capstone-level theorems and an honest-count
classifier framework, and (to current knowledge) the first to formalize
unconditional companion theorems for the SU(5) and Spin(10) capstones
on top of the YM mass-gap dependency. The phrase "first formalization
of GUTs in Lean" should NOT appear in the paper.

**§11 recommendation: SHORT-NOTE** (200-300 words). PhysLean is named
and contrasted; the GUP pillar's relation to PhysLean is stated
honestly; no full cross-walk is constructed because PhysLean does not
advertise a comparable test specification.

---

## Frameworks searched (5)

### 1. PhysLean (Tooby-Smith et al.)

- **Reference:** Tooby-Smith, J. *HepLean: Digitalising high energy
  physics*, arXiv:2405.08863 (May 2024); published *Computer Physics
  Communications* vol 308 (2025); GitHub
  [`HEPLean/PhysLean`](https://github.com/HEPLean/PhysLean); website
  [`physlean.com`](https://physlean.com). Renamed from HepLean.
- **Description:** Lean 4 library digitalizing high-energy physics
  results. Three demonstrated domains: (a) CKM matrices in flavour
  physics, (b) local anomaly cancellation (with reference to
  arXiv:1912.10022 charge-equation solving), (c) Higgs physics
  including the Two-Higgs-Doublet potential. The 2HDM stability
  formalization found a non-trivial error in Maniatis-von
  Manteuffel-Nachtmann-Nagel 2006 — first physics-paper-error
  discovered via formalization.
- **GUP overlap:** *Substantial.* Directly relevant files identified
  in the PhysLean repository:
  - `PhysLean/Particles/StandardModel/Basic.lean` — SM gauge group
  - `PhysLean/Particles/BeyondTheStandardModel/PatiSalam/Basic.lean`
    — Pati-Salam SU(4) × SU(2) × SU(2)
  - Georgi-Glashow SU(5) gauge group also formalized
  - Local anomaly cancellation as a polynomial-equation system
  - `physlean.com/ProjectIdeas` lists "group-theoretic properties of
    SU(5), Spin(10), and Pati-Salam" as a proposed (not completed)
    project — explicit confirmation that Spin(10) is **not yet**
    formalized in PhysLean.
- **Decision: CITE and CONTRAST.** PhysLean is the only published Lean
  formalization that overlaps GUP pillar content. §11 must name it,
  describe what it covers, and locate PhysProof's GUP pillar
  relative to it.
- **Contrast points the §11 short note should make:**
  - PhysLean is a *digitalization library* (definitions, examples,
    selected theorems) — broad and shallow across HEP. PhysProof's
    GUP pillar is *capstone-oriented* — narrow and deep on the four-
    capstone GUT DAG with `_unconditional` companions discharged
    through the YM mass-gap inheritance.
  - PhysLean has not (yet) formalized Spin(10) GUT or coupling
    unification or proton-decay structure; PhysProof's GUP pillar
    formalizes Spin(10) capstone structure plus 10 axiom slots
    covering Killing-Cartan classification and Baez-Huerta
    embeddings.
  - PhysLean has not adopted the honest-count classifier framework
    or unconditional companion convention. The two libraries are
    complementary, not competing.

### 2. Bourgne et al. — Coq finite group representation theory

- **Reference:** Bourgne et al. *Finite Groups Representation Theory
  with Coq*, Springer LNCS 5625 (2009); HAL inria-00377431.
- **Description:** Coq formalization of finite group representation
  theory, including Maschke's theorem (every finite group
  representation is a direct sum of irreducibles). Foundational
  representation theory, not particle physics.
- **GUP overlap:** *Marginal.* Underpins what would be needed for full
  Lie-group representation work, but doesn't touch SU(5) / Spin(10) /
  Pati-Salam directly and is not about continuous gauge groups. No
  particle-physics application.
- **Decision: SKIP.** Mention in §11 only if the paper needs to
  illustrate that "representation theory in proof assistants exists"
  as background. The Bourgne work is the wrong genus (finite, not
  Lie). PhysProof's Lie-group representation work draws from Mathlib
  (Oliver Nash's Lie-algebra formalization) and PhysProof's in-house
  `suEquiv` bridge, not from Bourgne.

### 3. Mathlib Lie-algebra / Lie-group infrastructure

- **Reference:** Nash, O. *Formalising Lie algebras*, arXiv:2112.04570
  (2022); plus arXiv:2505.19975 (2025) classification of
  low-dimensional solvable Lie algebras in Lean.
- **Description:** Mathlib carries Lie-algebra infrastructure; recent
  work (May 2025) classified solvable Lie algebras of dimension ≤ 3.
  This is upstream infrastructure PhysProof consumes via Mathlib.
- **GUP overlap:** *Infrastructure dependency, not a competing
  framework.* Mathlib's Lie-algebra work is what GUP would build on,
  not an external GUT formalization. The Killing-Cartan classification
  (which GUP §7 names as a level-L3 referent for the Spin(10) axiom
  slots) is not yet formalized in Mathlib at the depth GUP needs.
- **Decision: SKIP** in §11 (already implicit in §7's axiom catalog).
  Mathlib is named throughout the paper as PhysProof's upstream
  library; no separate external-audit treatment needed.

### 4. Flyspeck (Hales) and the "physics-adjacent" hypothesis

- **Reference:** Hales et al. *A formal proof of the Kepler
  conjecture*, arXiv:1501.02155 (2015); *Forum of Mathematics, Pi*
  (2017).
- **Description:** HOL Light + Isabelle/HOL formal proof of the
  Kepler conjecture (sphere-packing density). The user's task
  description mentions "Flyspeck has a small particle-physics
  adjacency."
- **GUP overlap:** *None substantive.* Flyspeck is purely
  mathematical (sphere packing in ℝ³). The closest particle-physics
  adjacency would be that sphere packings inform lattice models, but
  no Flyspeck output bears on grand unification, gauge groups, or
  anomaly cancellation. No verified citation links Flyspeck to GUT
  formalization.
- **Decision: SKIP.** The user's prompt floated Flyspeck as a
  candidate. The literature does not support including it. If §11
  needs a "purely-mathematical formalization that shows the field is
  mature" reference, Flyspeck is fine for that one-line role, but it
  should not be mis-characterized as a GUT precedent.

### 5. Isabelle/HOL gauge-integral work and HOL-family physics

- **Reference:** Shi, Y. et al. *The Gauge Integral Theory in HOL4*,
  *Journal of Applied Mathematics* (2013); related Harrison work on
  the gauge integral in HOL Light.
- **Description:** "Gauge integral" here means the
  Henstock-Kurzweil-style integral (a measure-theory concept), not
  "gauge theory" in the particle-physics sense. False-cognate hit.
  HOL-family proof assistants have no published GUT formalization.
- **GUP overlap:** *None.* This is a vocabulary collision, not an
  overlap.
- **Decision: SKIP.** Worth documenting here so future audit cycles
  don't re-investigate it. The phrase "gauge theory in HOL Light"
  retrieves analysis, not physics.

---

## What was NOT found

The following were searched for and produced no results:

- A peer-or-viXra-published 29-test-style external audit framework
  for GUT proofs analogous to Eriksson's Master Map for YM.
- A formalization of Baez-Huerta 2010 ("Algebra of Grand Unified
  Theories") in any proof assistant. The Baez-Huerta paper is widely
  cited but appears to be unformalized as of HEAD.
- A Coq, Lean, Isabelle, or HOL formalization of SO(10) / Spin(10)
  GUT specifically. PhysLean lists this as a project idea, not done.
- A formalization of the β-function machinery for gauge coupling
  unification.
- A formalization of the Higgs orbit analysis for GUT symmetry
  breaking.
- A Bourgne-style Coq formalization of CKM-matrix structure
  (the "Bourgne et al. Coq quark mixing" candidate the user
  prompted with) — could not be verified as an existing publication.
  The Coq CKM-formalization claim should NOT appear in the paper
  unless an authoritative citation is supplied during drafting.

---

## Honest verdict on "first Lean GUT formalization"

PhysProof's GUP pillar is **not** the first Lean formalization of
GUT-adjacent material — PhysLean has SU(5) and Pati-Salam gauge groups
and local anomaly cancellation already in repo. PhysProof's GUP
pillar **is** (to current knowledge):

- The first Lean formalization to wire Spin(10) GUT capstone structure
  (PhysLean lists this as a project idea, not done).
- The first formalization (any proof assistant) to wire GUT
  capstones to the YM mass-gap pillar via unconditional companions
  discharging through `yang_mills_existence_and_mass_gap_unconditional`.
- The first formalization to apply the honest-count classifier and
  `_unconditional` companion convention to GUT capstones.

The paper should phrase the contribution as the *graph-and-capstone*
contribution, not as a first-formalization claim.

---

## §11 external-audit subsection — recommendation

**SHORT-NOTE** (200–300 words within §11 limitations). Structure:

1. **PhysLean named** (~80 w). Tooby-Smith arXiv:2405.08863, CPC 2025
   publication, GitHub link. State explicitly what PhysLean covers
   (SU(5), Pati-Salam, anomaly cancellation, 2HDM, CKM) and what
   PhysProof's GUP pillar covers that PhysLean does not yet (Spin(10)
   capstone structure, mass-gap universality discharged through YM,
   the honest-count classifier framework).

2. **Complementary, not competing** (~80 w). PhysLean is a broad-and-
   shallow digitalization library; PhysProof's GUP pillar is narrow-
   and-deep on the four-capstone GUT DAG with honest-count classifier
   verdicts and named open infrastructure blockers. Future
   collaboration is the right framing — PhysLean's gauge-group and
   anomaly-cancellation infrastructure could upstream-feed PhysProof,
   and PhysProof's capstone + classifier framework could be portable
   to PhysLean's broader HEP coverage.

3. **No Eriksson-style external audit exists** (~80 w). Unlike the YM
   pillar where Eriksson 2026 (viXra) advertises a 29-test mechanical
   audit, no published GUT-proof framework provides a comparable
   testable specification. Textbook treatments (Mohapatra, Ross,
   Langacker) do not enumerate testable structural claims at this
   resolution. Future work would benefit from a Master-Map-style
   external GUT audit; the GUP pillar paper does not construct one.

4. **Honest framing** (~60 w). PhysProof is not the first to formalize
   GUT-adjacent material in Lean. The GUP pillar contribution is the
   capstone-and-graph structure plus the YM-dependency wiring, not
   pioneering-status.

The §11 short note replaces what would have been YM's §10.5 Eriksson
cross-walk; the GUP-§10.5 slot does not exist as a separate section
in the current chapter plan (per the v1 plan's `[INSIGHT:
structure_count_match]` decision to absorb the YM §10.5 slot into §11).

### Alternative if PhysLean overlap turns out to be deeper

If pre-drafting audit 02 (§6 module-path verification) surfaces that
PhysLean has formalized more than this scan documents — e.g., if
PhysLean has shipped Spin(10) since the latest published state — then
upgrade to **FULL-CROSS-WALK** (~600 w as a §10.5-style subsection):
a small table mapping PhysLean modules to PhysProof GUP-pillar
capstones, with verdict legend (covered-by-PhysLean / covered-by-both
/ unique-to-PhysProof / unique-to-PhysLean). Defer this decision to
pre-drafting audit 02.

### What §11 must NOT do

- Do NOT claim PhysProof is the "first Lean GUT formalization."
  PhysLean exists and overlaps materially.
- Do NOT cite a Coq CKM-formalization by Bourgne et al. unless a
  named, verifiable publication is supplied during drafting. The
  user's prompt floated this candidate; the scan could not verify
  it; the Bourgne Coq finite-group-representation work is real but
  it is *not* about CKM matrices.
- Do NOT cite Flyspeck as a particle-physics-adjacent formal proof.
  The adjacency claim is not supported by the literature.
- Do NOT extend the contrast to viXra / Eriksson — that is a YM-
  pillar discussion, not GUP. §11 should mention Eriksson only as
  a "by way of contrast, the YM pillar has an external audit
  framework; the GUP pillar does not" one-sentence pointer.

---

## Drafting-time dependencies

1. **Re-verify PhysLean state at draft-time.** PhysLean is an active
   project; new commits may have landed between this scan and §11
   drafting. Re-run the PhysLean repository check immediately before
   §11 ships.
2. **Verify the PhysLean publication record.** This scan reports
   Tooby-Smith, *Computer Physics Communications* vol 308 (2025)
   based on search-result snippets. Confirm the volume / page numbers
   against the actual journal record before §11 cites it.
3. **Reach out to Tooby-Smith (optional).** Direct contact would
   strengthen the contrast and could surface unpublished PhysLean
   work that is not yet in the repository. Out of scope for
   pre-drafting; suggested for the §12 acknowledgments stage.

---

## Sources

- [HepLean: Digitalising high energy physics (arXiv:2405.08863)](https://arxiv.org/abs/2405.08863)
- [PhysLean GitHub repository](https://github.com/HEPLean/PhysLean)
- [PhysLean Project Ideas page](https://physlean.com/ProjectIdeas)
- [Formalizing the stability of the two Higgs doublet model potential into Lean (arXiv:2603.08139)](https://arxiv.org/html/2603.08139)
- [Baez & Huerta, *The Algebra of Grand Unified Theories* (arXiv:0904.1556)](https://arxiv.org/abs/0904.1556)
- [Bourgne et al., *Finite Groups Representation Theory with Coq* (HAL inria-00377431)](https://inria.hal.science/inria-00377431v1/document)
- [Oliver Nash, *Formalising Lie algebras* (arXiv:2112.04570)](https://arxiv.org/pdf/2112.04570)
- [Classification of low-dimensional solvable Lie algebras in Lean (arXiv:2505.19975)](https://arxiv.org/html/2505.19975v1)
- [Hales et al., *A formal proof of the Kepler conjecture* (arXiv:1501.02155)](https://arxiv.org/abs/1501.02155)
- [Solving local anomaly equations (arXiv:1912.10022)](https://ar5iv.labs.arxiv.org/html/1912.10022)

---

*End of pre-drafting task #5.*
