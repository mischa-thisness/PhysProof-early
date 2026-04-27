# Yang-Mills Mass Gap — Multi-Year Research Collaboration Plan
*Drafted session 339, 2026-04-26. PhysProof project. Stream D research only — no Lean edits, no commitments made.*

> **Reading note.** This document is a *brief for potential collaborators*,
> not a commitment to execute. Section 9 estimates the realistic probability
> of full success; section 10 makes the case for the alternative of NOT
> doing this. Both should be read before any decision.

---

## 1. The problem and why this plan exists

### What the Clay problem actually requires

The official Clay statement (Jaffe & Witten 2000) requires *two* things,
not one:

1. **Existence.** Construct a quantum Yang-Mills theory on $\mathbb{R}^4$
   for any compact simple gauge group $G$, satisfying the Wightman axioms
   (or equivalently, the Osterwalder-Schrader axioms via reconstruction).
   This is a *measure-theoretic* construction problem: produce a
   probability measure $d\mu_G$ on a space of gauge connections modulo
   gauge transformations, prove the Schwinger functions exist as tempered
   distributions, prove reflection positivity, prove Euclidean covariance,
   prove cluster decomposition, prove all required regularity bounds.

2. **Mass gap.** Prove that the Hamiltonian $H$ obtained by Osterwalder-Schrader
   reconstruction has a spectral gap: $\sigma(H) \subseteq \{0\} \cup [\Delta, \infty)$
   for some $\Delta > 0$ depending only on $G$. Equivalently: the two-point
   Schwinger function decays exponentially with a positive rate.

Both steps remain open in 4D. The 2D case is solved (Migdal 1975, Witten 1991);
the 3D case was settled by Magnen-Rivasseau-Sénéor (1993) for SU(2) at
weak coupling but not in full generality. The hard direction in 4D is *not*
the mass gap given the construction — it is *both* having a construction
*and* getting a non-trivial gap from it without the construction collapsing
to a free theory.

### Why this is a research project, not a coding project

A formalization is the *appendix* to a constructive QFT proof, not a
substitute for one. The Lean library can:

- Make a proof kernel-checkable once the human mathematics is in hand.
- Force the prose to specify precisely what's quantified over what.
- Track every lemma chain and surface circularity.
- Provide an auditable, reproducible artefact.

The Lean library **cannot**:

- Invent the renormalization group control argument.
- Decide between Balaban-style RG vs Bauerschmidt-Brydges-Slade (BBS) vs
  cluster expansion vs orbifold zero-mode embedding.
- Fix a fatal gap in someone's preprint by clever tactics.
- Substitute for community refereeing of the underlying mathematics.

This document plans a *human research collaboration* whose Lean output is
the verification surface. The 60-year-old open problem is solved by the
mathematicians; PhysProof verifies that what they produced is what they
say it is.

### What PhysProof provides as starting infrastructure

As of session 331:

- **Wightman axioms** formalized as a structured `WightmanTheory` record
  (W0-W7). First formalization in any proof assistant. File:
  `/home/mischa/projects/PhysProof/PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
  (~1074 lines).
- **Osterwalder-Schrader axioms** as `OSTheory` (~812 lines) +
  `Reconstruction.lean` (~1817 lines) — the OS-to-Wightman bridge as a
  named `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
  (currently a Mathlib-debt axiom; retiring it is a milestone in itself).
- **Unbounded operator spectral theory** with domain tracking, projection-valued
  measures, Stone's theorem. PhysProof is the only Lean project that has this.
- **Lattice scaffolding** in `/home/mischa/projects/PhysProof/PhysProof/Physics/QFT/Constructive/`:
  `LatticeGaugeTheory.lean` (~741), `TransferMatrix.lean` (~848),
  `RenormalizationGroup.lean` (~594), `ClusterExpansion.lean` (~765),
  `ThermodynamicLimit.lean` (~1083), `ContinuumLimit.lean` (~317),
  `WickRotation.lean` (~364), `SymmetryRecovery.lean` (~453),
  `LatticeLimit.lean` (~104).
- **2D SU(N) toy-model validation** in `TwoDimensional/YangMills2D.lean`
  (~518 lines) — the exactly-solvable case as sanity check.
- **184 experiments / 53 Validation files** as benchmark against PDG/CODATA.
- **Honest-count framework** distinguishing genuine proofs from
  conditional-form, axiom-discharged, vacuous "done" work — with five
  detectors and audit-time enforcement.
- **128 named axioms across ~54 files** with stratification and retirement
  paths. Average trust level ~2.34 (lower means closer to kernel).
- **128 named axioms across ~54 files** with stratification and retirement paths.

The current target file `Targets/YangMillsMassGap.lean` carries
`yang_mills_existence_and_mass_gap` (conditional-form) and
`yang_mills_existence_and_mass_gap_unconditional` (axiom-discharged
against `constructive_yang_mills_existence_axiom` in
`MathLibDebt.lean`). Both are kernel-honest; neither claims the
mathematics is closed.

### What this plan does NOT cover

- The actual mass-gap argument. That comes from the human mathematicians.
- Selection of one strategy as "the chosen one." See section 2.
- Funding mechanics (institutional, grant, fellowship). See section 6.
- Career incentives for collaborators (this is not a quick CV win).

---

## 2. The proof strategy under consideration

There is no consensus strategy. A plan that pretends otherwise is fiction.
Five candidate routes exist as of April 2026; each has live work but none
has produced a community-accepted proof.

### 2.1 Eriksson Master Map (Papers 86-90, viXra:2602.0117v2)

[Eriksson Master Map audit](https://github.com/lluiseriksson/ym-audit)
claims a constructive solution via:

- Lattice → Balaban RG step (Paper 86)
- Coupling recursion $g_{k+1}^{-2} = g_k^{-2} + b_0 + r_k$ (App A.2)
- Cluster/polymer expansion with quantitative KP margin 1.41 (Paper 87,
  Section A.4)
- $2^{4k}$ cancellation as structural reason d=4 works (Section 14.2)
- Bakry-Émery curvature $\mathrm{Ric}_{SU(N)} = N/4$ giving log-Sobolev
  constant (Section 14.1)
- OS axiom verification with vanishing rate $\eta^2 |\log \eta^{-1}| \to 0$
  (Paper 88, Thm 4.2)
- Petz recovery argument: mass gap → Split Property → Wilson area law decay
  (Paper 89, Section 16)

**Why it's interesting:**

- 29 mechanical "audit" tests on a public GitHub repo, all pass in ~70s
  on Colab. Provides specific numerical targets for any formalization.
- The structural argument is *legible*: each step has a named theorem,
  named bound, named threat-model.
- Already partially mirrored in PhysProof (sessions 135-138; see
  `reference_eriksson_master_map.md` in agent memory).

**Why it might not work:**

- **viXra preprint, not arXiv.** No journal submission record visible.
  No senior mathematician has publicly endorsed the programme. Audit
  tests are mechanical (`numpy`/`scipy` numerical checks) and demonstrate
  internal consistency, not correctness of the underlying analysis.
- Short paper-trail and no community refereeing. The constructive QFT
  community is small (~30 active researchers) and unusually conservative
  about claimed proofs of Clay-class results.
- A 29-test audit *cannot* certify the mass-gap claim. It can only certify
  that certain numerical bounds in the paper are arithmetically consistent.
- *Risk profile:* committing 24-36 months to formalizing Eriksson before
  the community has weighed in is the single largest scope-failure mode
  in this plan.

**Mitigation:** secure at least one senior constructive-QFT mathematician
whose research judgment Mischa trusts to either (a) endorse Eriksson as a
real candidate, or (b) name a fatal gap, *before* deep Lean commitment.

### 2.2 Balaban renormalization group (1984-1989)

Tadeusz Balaban's ~1000-page programme established UV stability of 4D
lattice Yang-Mills via rigorous multi-scale block-spin RG. Published in
*Communications in Mathematical Physics* across ~14 papers.

**Status:** UV stability is *proved* (community-accepted, in Springer-published
form). Mass gap is *not*. Balaban's argument controls the renormalization
flow but does not itself produce the gap; the IR (long-distance) confinement
analysis is what's missing.

**Recent expository review:** Dimock (2013, "The Renormalization Group
According to Balaban") in two parts — small fields and large fields —
is the canonical modernization.

**Why it's interesting:**

- Best-refereed RG framework for 4D lattice YM in existence.
- The estimates are quantitative and could in principle be machine-checked.
- Already ~500 pages of structured analysis to mirror.

**Why it's hard:**

- Even the *small-field* part is dense and uses non-trivial probability
  theory not yet in Mathlib.
- Mass gap requires going *beyond* Balaban: composing his RG control with
  a separate IR / cluster argument that has never been completed in
  full generality.

### 2.3 Magnen-Rivasseau-Sénéor 3D extension to 4D

The MRS 1993 result for 3D YM (`Construction of YM4 with an infrared
cutoff`, *Comm. Math. Phys.*) is the closest thing to a constructive
mass-gap argument. The 4D extension was attempted in the late 1990s
and stalled.

**Why it's interesting:**

- 3D *is* a community-accepted constructive QFT result. Provides a
  template for what a 4D proof would look like.
- Would mirror infrastructure (cluster expansion + UV regularization +
  IR control) that PhysProof already has scaffolded.

**Why it's hard:**

- The 3D-to-4D step is not a routine extension; the field-theoretic
  estimates change qualitatively because of dimensional scaling.
- Rivasseau (Paris-Sud, retired ~2018) and Sénéor (École Polytechnique,
  deceased 2018) — the original team is no longer assembling it.

### 2.4 Bauerschmidt-Brydges-Slade (BBS) renormalization

BBS developed a rigorous RG for $\phi^4$ models in d=4 with a different
technical approach (more probabilistic, less Balaban). Their book
*Introduction to a Renormalisation Group Method* (2019) provides the
modern framework.

**Status:** BBS framework has been used to settle several 4D mean-field
critical exponents and the Coulomb-gas model. The Yang-Mills extension
is *not* done.

**Why it's interesting:**

- Active and modern. Brydges, Slade, Bauerschmidt are all alive,
  productive, and have students.
- Brydges-Spencer-style cluster expansions are well-understood; could
  serve as the "cluster expansion" leg of the OS-axiom verification.

**Why it's hard:**

- The framework has not yet been demonstrated for non-Abelian gauge
  theory. Adapting it is itself a research project.
- Compatibility with Yang-Mills gauge invariance is not yet established
  in any published work.

### 2.5 Chatterjee-Cao-Adhikari probabilistic / large-N

Chatterjee's 2020 result that *strong* mass gap (decay under arbitrary
boundary conditions) plus center symmetry implies Wilson area law
(*Comm. Math. Phys.* 2021) is the most-cited recent rigorous result on
the gap-confinement relation.

Cao-Chatterjee (2024): a state space for 3D Euclidean Yang-Mills.
Chatterjee 2024: scaling limit of SU(2) lattice YM-Higgs. Cao-Park-Chatterjee
(2025): dynamical approach to area law for lattice Yang-Mills (arXiv:2509.04688).

**Why it's interesting:**

- Active, growing programme with mainstream-mathematician buy-in.
- Probabilistic approach is more amenable to Mathlib (which has measure
  theory, lacks distribution-theoretic QFT machinery).
- 2024 mini-course (Fields Institute) explicitly identified open problems.

**Why it's hard:**

- These are *partial results*, not a strategy for the full Clay statement.
- The "strong mass gap" hypothesis is itself open. Chatterjee's theorem
  is `strong gap → confinement`, not `(some construction) → strong gap`.

### Why no single strategy is named "THE plan"

The honest position: nobody knows which of these will work. A serious
collaboration plan must be **strategy-agnostic at the start** and pick
based on:

1. Which mathematician(s) commit (each has a research bias).
2. Where the formal infrastructure is closest to completion.
3. Where Mathlib's growth trajectory aligns over the next 12-18 months
   (functional integration / Schwartz / nuclearity work — see §4).

Sections 5-9 below assume the **strategy is chosen at month 6** after a
4-6 month exploratory phase, not at month 0.

---

## 3. Required collaborators (named roles, not named individuals)

### Role A: Senior constructive-QFT mathematician (1-2 people)

**Required expertise:**

- Constructive QFT track record (CMP / Annals / ATMP papers).
- Comfort with one of the five strategies in §2.
- Willingness to *lead the maths*. Mischa cannot drive the math content;
  the collaboration fails if there is no human mathematician at the wheel.
- Ideally tenured (so the timeline does not blow up their career).

**Candidate pools** (no individual yet contacted):

- **Glimm-Jaffe lineage:** Joel Feldman, Jürg Fröhlich, Antti Kupiainen,
  Krzysztof Gawedzki, Tom Spencer, Ezra Getzler. Most are emeritus or
  late-career. Several still publish.
- **Magnen-Sénéor / Rivasseau descendants:** François David, Razvan
  Gurau, Sylvain Carrozza. Active, mid-career.
- **Brydges-Slade lineage:** David Brydges (UBC, emeritus), Gordon Slade
  (UBC, emeritus), Roland Bauerschmidt (Cambridge → IAS, mid-career).
  BBS is the most active modern lineage.
- **Probabilistic / lattice:** Sourav Chatterjee (Stanford), Sky Cao
  (Stanford / MIT), Ron Peled (Tel Aviv), Arka Adhikari (Maryland).
- **AQFT angle:** Klaus Fredenhagen (Hamburg, emeritus), Detlev Buchholz
  (Göttingen, emeritus), Christoph Schweigert (Hamburg).

**Realistic ask:** 1-2 of the *mid-career* researchers (Bauerschmidt,
Cao, Adhikari, Carrozza, Gurau) plus 1 emeritus advisor. The mid-career
researcher drives the math; the emeritus advisor referees and lends
weight. **No individual has been approached as of session 339.**

### Role B: Mathlib4 community contributor(s) (1-2 people)

**Required expertise:**

- Active Mathlib maintainer or near-maintainer status.
- Domain interest in functional analysis / measure theory / operator
  theory / differential geometry.
- Familiarity with the PR review queue and the Mathlib cultural norms.

**Specific Mathlib topics:** see §4. The contributor(s) shepherd
PhysProof-originating PRs through the review queue (which currently
has ~300 PRs in backlog, median wait ~2 weeks).

**Candidate pools:** Mathlib maintainers list and the analysis-track
maintainers in particular. Heather Macbeth, Yury Kudryashov, Sébastien
Gouëzel are visible in the unbounded-operator and measure-theory areas.
Joseph Tooby-Smith (PhysLean) for the QFT-side coordination.

### Role C: Lean 4 / Mathlib formalization expert (1 person, full-time)

**Required expertise:**

- Senior Lean 4 proof engineer (>2 years, comfortable with
  metaprogramming, tactics, performance).
- Comfortable with constructive QFT mathematics at the textbook level
  (Glimm-Jaffe Ch 6-12, Streater-Wightman, Reed-Simon Vol II).
- Track record of large refactors (multi-thousand-line modules).

**Candidate pools:** Lean FRO research engineers; Mathlib4 contributors
who have published formalization papers (Doll, Cipollina, Tooby-Smith,
Massot, Macbeth, etc.). Realistic ask: 1 dedicated person at FTE for
24-36 months. Not a part-time gig.

### Role D: PhysProof maintainer (Mischa)

**Role:**

- Project lead. Bridge between human-proof and Lean encoding.
- Owns the integrity infrastructure (audit, honest-count, dashboard).
- Sets scope, prevents scope-creep, decides between honest-axiom vs
  formalize-now tradeoffs.
- Public face. Manages the Validation/ benchmark suite. Coordinates
  the dashboard, the AWARENESS paper line, the Eriksson mirror.

**Does not own:** the mathematical content of the proof. That goes to A.

### Role E: Optional — physics referee (0-1 person, advisory)

**Role:**

- Sanity-check on physical realism. Asks "would a physicist recognize
  this as their theory?"
- Reviews the connection to PDG / lattice QCD / phenomenology.
- Catches definitional bugs that pass Lean's typechecker but fail
  physics common sense.

**Candidate pools:** lattice-QCD theorist (e.g., Christine Davies,
Stephan Dürr, Carleton DeTar) or a HEP theorist with a constructive bent.

---

## 4. Required Mathlib upstream contributions

This is where the project actually lives or dies on a 12-18 month
timescale. Each item is an open Mathlib gap PhysProof would push on.

### M-1: Symmetric/exterior power inner-product instances

- **Status:** open as of Mathlib v4.30.0-rc1 (April 2026). Tracked in
  `PhysProof/Axioms/MathLibDebt.lean`.
- **What's needed:** `InnerProductSpace ℂ (Sym[ℂ]^n h)` and
  `InnerProductSpace ℂ (⋀[ℂ]^n h)` for `h` an `InnerProductSpace ℂ`.
- **Reference:** Reed & Simon Vol. II Ch. X.7 (Fock space construction).
- **Scope:** ~500 LOC, 2-3 PRs. Already prototyped in PhysProof under
  `Mathlib/HilbertTensorProduct.lean` (session 268).
- **Review-cycle estimate:** 4-8 weeks given Mathlib backlog.
- **Why this can't be a private fork:** boson/fermion Fock infrastructure
  is reusable for *all* QFT formalizations downstream. PhysLean and
  Douglas-OSforGFF would both consume it.

### M-2: Schwartz functions and tempered distributions on $\mathbb{R}^n$

- **Status:** partial. Doll (arXiv:2510.24060) gives Schwartz functions in
  Lean. Tempered distribution framework is downstream but not yet stable.
- **What's needed:** the full framework $\mathcal{S}(\mathbb{R}^n) \to \mathbb{C}$
  with topology, dual space $\mathcal{S}'(\mathbb{R}^n)$ as tempered
  distributions, multilinear $\mathcal{S}^n \to \mathbb{C}$ for n-point
  Wightman/Schwinger functions.
- **Scope:** ~3000-5000 LOC. Multiple PRs over 6-12 months.
- **Why this can't be a private fork:** the Wightman axioms cannot even
  be *stated* without distribution theory in the kernel.

### M-3: Minlos's theorem and Gaussian measures on $\mathcal{S}'$

- **Status:** Cipollina (Lean community, 2025-2026) has a formalization;
  axiom-free as of recent releases. Douglas-OSforGFF uses it.
- **What's needed:** Minlos as a Mathlib theorem (currently lives in
  Douglas-OSforGFF). Generic Gaussian-measure construction on
  $\mathcal{S}'(\mathbb{R}^n)$.
- **Scope:** ~1500 LOC migration.
- **Review-cycle estimate:** 6-12 weeks.

### M-4: Principal bundles and connections

- **Status:** Mathlib has fibre bundles. Principal bundles are
  partially built. Connections-on-principal-bundles is open. Some
  recent activity (Massot, Rothgang) on Riemannian manifolds.
- **What's needed:** a full principal-$G$-bundle library: total space,
  base, structure group, transition functions, gauge transformations,
  curvature 2-form, Yang-Mills functional.
- **Scope:** estimated 5000-10000 LOC; requires non-trivial differential
  geometry that Mathlib is still building.
- **Review-cycle estimate:** 12-24 months.
- **Why this can't be a private fork:** gauge theory in the literal
  geometric sense (not the lattice-discretization sense) requires this.
  PhysProof currently uses simplified placeholders (`GaugeField`,
  `EuclideanSpace ℝ (Fin 4)` as Lie algebra stand-in).

### M-5: Exterior-power Gram-determinant inner product

- **Status:** PhysProof's Boson/Fermion Fock-space ladder uses this.
  Sessions 318-322 closed the boson side; session 331 started the fermion
  side. Two named axioms remain pending Rung 3 (`fermionicCreation`/
  `fermionicAnnihilationComponent_bounded_axiom`).
- **What's needed:** Mathlib's `ExteriorAlgebra` extended with the Gram-
  determinant inner product on totally antisymmetric tensors over a
  Hilbert space.
- **Scope:** ~1000 LOC. Already partially built locally.
- **Review-cycle estimate:** 8-16 weeks.

### M-6: OS reconstruction theorem framework

- **Status:** Douglas-OSforGFF formalizes OS axioms for the d=4 Gaussian
  Free Field (~32,000 LOC, 47 files, axiom-free). PhysProof has a
  `Reconstruction.lean` (~1817 lines) with the OS-to-Wightman bridge as
  a *named axiom* (`os_reconstruction_with_mass_gap_and_nontriviality_axiom`).
- **What's needed:** lift OS-to-Wightman reconstruction from a Mathlib-debt
  axiom in PhysProof to a kernel theorem in Mathlib (or PhysLean as a
  subdirectory). This is the "OS reconstruction theorem" of Osterwalder-
  Schrader 1973/1975 in fully formalized form, with mass-gap transfer
  (Euclidean exponential decay → Hamiltonian spectral gap).
- **Scope:** ~10000-20000 LOC.
- **Review-cycle estimate:** 18-30 months.
- **Why this can't be a private fork:** every constructive-QFT-meets-Lean
  effort needs this. PhysLean, PhysProof, and Douglas-OSforGFF would
  consume it.

### M-7: Lattice gauge theory infrastructure

- **Status:** PhysProof scaffolds it (`LatticeGaugeTheory.lean`,
  `TransferMatrix.lean`, `RenormalizationGroup.lean`, `ClusterExpansion.lean`,
  ...). Mathlib has nothing.
- **What's needed:** abstract block-spin RG transformation,
  Wilson action, transfer matrix as a self-adjoint compact operator,
  thermodynamic limit, continuum limit framework.
- **Scope:** ~5000-10000 LOC migration of PhysProof scaffolding.
- **Review-cycle estimate:** 12-24 months. May not migrate at all if
  PhysLean absorbs it instead.

---

## 5. Milestones (preprint → submission → publication)

The timeline assumes:

- A complete team forms by month 0.
- One mathematician collaborator is committed at ≥30% time.
- One Lean engineer is at FTE.
- Mathlib upstream proceeds at its current pace (no acceleration assumed).
- The selected proof strategy survives community pre-vetting at month 6.

### M0 (months 0-3): Team formation + strategy pre-vetting

- Identify and recruit 1-2 mathematician collaborators (Role A).
- Recruit Lean engineer (Role C).
- Formalize 4-5 candidate strategies as 1-page "proof skeletons" with
  named theorems and dependencies. Include all 5 from §2.
- Commission an external review of the Eriksson Master Map by at least
  one constructive-QFT mathematician. Outcome: GO / NO-GO on Eriksson.
- Inventory the existing PhysProof QFT scaffold; produce a public 30-page
  "what we have" document.

**Exit criterion:** decision matrix on which strategy to pursue, with
named risks, signed by the mathematician collaborator.

### M1 (months 3-6): Strategy commit + Mathlib roadmap

- Commit to one primary strategy (with one fallback). Document the choice
  publicly.
- Negotiate the Mathlib upstream roadmap with maintainers. Specifically
  M-1 (symmetric/exterior power IPS), M-2 (Schwartz/tempered distributions),
  M-3 (Minlos/Gaussian measures), and M-5 (exterior-power Gram).
- Open the first 3-5 PRs against Mathlib.
- Begin the structural skeleton in PhysProof: name every theorem in the
  proof tree, classify each as `proved` / `axiom-debt` / `sorry`.

**Exit criterion:** Mathlib PR queue has ≥3 open PRs; structural
skeleton has ≤50 named open sorrys for the chosen strategy.

### M2 (months 6-12): Lattice + RG step, with quantitative bounds

- Formalize the chosen strategy's lattice-side construction.
  - For Eriksson: the Balaban-style RG iteration with the coupling
    recursion $g_{k+1}^{-2} = g_k^{-2} + b_0 + r_k$ and KP margin
    bound 1.41.
  - For Balaban: small-field RG step with Dimock 2013 as the spec.
  - For BBS: adaptation of the BBS framework to Wilson lattice action.
- Verify against PhysProof's existing `Validation/ParticleZooTest.lean`
  benchmarks.
- Land at least 5 Mathlib PRs from M1.

**Exit criterion:** RG step proves rigorously in Lean, with quantitative
constants matching the chosen strategy's published bounds.

### M3 (months 12-18): Cluster/polymer expansion + thermodynamic limit

- Formalize the cluster expansion at the chosen strategy's level of
  detail. KP-style polymer expansion with explicit convergence radius.
- Formalize the thermodynamic limit (volume → ∞).
- Land additional 5-10 Mathlib PRs.

**Exit criterion:** the lattice theory is constructed in infinite volume,
sorry-free at the kernel level. UV cutoff is still present.

### M4 (months 18-24): UV stability + OS axiom verification

- Formalize the UV stability argument (continuum limit a → 0 with
  renormalized couplings).
- Verify all 5 OS axioms (OS0 analyticity, OS1 regularity, OS2 Euclidean
  invariance, OS3 reflection positivity, OS4 cluster decomposition).
- Land OS reconstruction (M-6 from §4) as a Mathlib theorem or PhysLean
  module, replacing the current axiom in `Reconstruction.lean`.

**Exit criterion:** an OS theory exists in Lean and satisfies all 5 axioms
with axiom-free proofs.

### M5 (months 24-30): Mass-gap derivation + Wightman reconstruction

- Prove exponential decay of the two-point Schwinger function (this is
  the actual mass-gap content).
- Apply the now-formalized OS reconstruction to obtain a Wightman theory.
- Prove that the Wightman Hamiltonian inherits the mass gap from the
  Euclidean exponential decay.
- Prove non-triviality (the S-matrix is not the identity; equivalently,
  the field operators create non-vacuum states).

**Exit criterion:** `yang_mills_existence_and_mass_gap_unconditional`
is closed by a *composition of theorems* (not by a Mathlib-debt axiom).

### M6 (months 30-36): Writeup, peer review, submission

- Companion mathematics paper for human readers (~150-200 pages,
  in the style of Glimm-Jaffe's *Quantum Physics*).
- Lean library as a permanent appendix; a snapshot DOI'd via Zenodo.
- Pre-submission review: circulate the paper to 3-5 senior referees in
  the field for *informal* sign-off before journal submission. This is
  cultural protocol in constructive QFT and skipping it has burned past
  preprints.
- Submission to *Annals of Mathematics* or *Communications in Mathematical
  Physics* or *Inventiones*. Expect 12-24 months in review.

**Exit criterion:** journal submission with public arXiv preprint,
public Lean library, public 184+ Validation benchmarks all green.

---

## 6. Risk register

### R-1: The chosen strategy doesn't survive peer review

- **Likelihood:** moderate-to-high. The constructive QFT community is
  small and unusually conservative. Multiple recent claimed proofs
  (arXiv:2506.00284, arXiv:1406.4177, viXra:2504.0192, viXra:2407.0176,
  etc.) have been withdrawn, ignored, or quietly disputed.
- **Magnitude:** catastrophic for the headline claim, but recoverable
  for the infrastructure.
- **Mitigation:** strategy pre-vetting at M0. External review by ≥2
  senior mathematicians before deep formal commitment. Build the Mathlib
  upstream items (§4) early — they are valuable independent of which
  strategy wins.

### R-2: Mathlib upstream is slower than projected

- **Likelihood:** high. Mathlib review queue currently ~300 PRs deep,
  median wait ~2 weeks per PR. Big PRs (M-2, M-4, M-6) can take months.
  Mathlib Initiative is targeting <1 week 90% review by Sept 2026 but
  this is aspirational.
- **Magnitude:** delays the timeline by 3-6 months per blocked dependency.
- **Mitigation:** parallel Mathlib track from M0. Recruit Mathlib
  maintainers (Role B) early. Prepare to fork Mathlib internally for
  PhysProof use if a PR stalls beyond 3 months.

### R-3: A different team scoops the result

- **Likelihood:** moderate. Constructive QFT is a small field but
  several candidate proofs are circulating; a community-accepted
  resolution could arrive from any direction (Chatterjee programme,
  BBS-derived, even a pure lattice approach).
- **Magnitude:** depends. If the scoop is *with* a Lean formalization,
  this plan is dead. If the scoop is *without* a Lean formalization,
  this plan repurposes to formalize the new result.
- **Mitigation:** stay strategy-agnostic; the infrastructure is more
  durable than the headline claim. The honest-count framework, the
  Validation benchmarks, the unbounded operator spectral theory are
  all independent of which Yang-Mills proof wins.

### R-4: Scope creep into adjacent open problems

- **Likelihood:** moderate. Yang-Mills in d=2 is solved; d=3 is solved
  (MRS 1993); d=4 is the Clay problem. Easy to drift into re-proving
  d=2 or d=3 as cover for not making d=4 progress.
- **Magnitude:** wastes 6-12 months without advancing the headline.
- **Mitigation:** the Validation benchmark suite already covers d=2
  (`YangMills2D.lean`). At every milestone gate, audit: are we doing
  4D work or are we re-proving solved cases?

### R-5: Funding / sustainability

- **Cost shape:**
  - Role A (mathematician, 30% time × 36 months × $250k/yr fully loaded):
    ~$225k.
  - Role C (Lean engineer, FTE × 36 months × $200k/yr fully loaded):
    ~$600k.
  - Role D (Mischa) — currently self-funded; for this plan to be viable
    Mischa needs either institutional affiliation or grant funding at
    ~$150k/yr × 3 = ~$450k.
  - Role B and E: small honoraria + travel ~$50k total.
  - Compute and infrastructure: ~$50k (Mathlib CI, dashboard hosting,
    storage). Already mostly in place at PhysProof.
  - Conferences, travel, paper-fees: ~$75k.
  - **Total:** ~$1.5M over 3 years.
- **Funding sources to consider:**
  - Simons Foundation Math + Physical Sciences Targeted Grant (~$2M, 5 yrs).
  - Sloan Foundation grant (~$300k, 2 yrs) for the Lean side.
  - Lean Focused Research Organization (Lean FRO) potentially partners on
    Role C.
  - Clay Mathematics Institute itself could be approached, though they
    typically do not fund attempts at the prizes.
  - NSF Mathematical Sciences (DMS-Probability, DMS-Mathematical Physics).
  - Industry: not realistic for a multi-year math project.
- **Magnitude if unfunded:** fatal. A 36-month full-time effort cannot
  be done evenings-and-weekends.
- **Mitigation:** secure Phase 1 funding (M0-M3, ~$200k) before
  committing the team. Have a "dignified exit" plan if larger funding
  doesn't materialize.

### R-6: Lean / Mathlib fundamental limits

- **Likelihood:** low. Lean 4 / Mathlib has demonstrated capacity for
  Clay-class formalization (Polynomial Freiman-Ruzsa, prime-number
  theorem, sphere eversion, etc.). But constructive QFT is more
  measure-theoretic and distribution-theoretic than these targets.
- **Magnitude:** could force a 6-12 month "infrastructure tax" on the
  proof timeline.
- **Mitigation:** front-load §4 Mathlib work. Coordinate with PhysLean,
  Douglas-OSforGFF, and Mathlib analysis maintainers from M0.

### R-7: Mischa's own bandwidth

- **Likelihood:** high if Mischa attempts to drive both PhysProof's
  4 other pillars *and* the YM collaboration simultaneously.
- **Magnitude:** project drift; nothing lands well.
- **Mitigation:** explicit re-prioritization. Pursuing YM at this depth
  means deferring AWARENESS-line papers, GUP, RH, and parts of Bootstrap.
  See §8 and §10.

---

## 7. What PhysProof contributes (and what it does NOT)

### Contributes

- **Lean 4 scaffolding** in place since session ~150:
  - `Physics/QFT/Axioms/WightmanAxioms.lean` (~1074 lines)
  - `Physics/QFT/Axioms/OsterwalderSchrader.lean` (~812 lines)
  - `Physics/QFT/Axioms/Reconstruction.lean` (~1817 lines)
  - `Physics/QFT/Constructive/*.lean` (~5000 lines total across 9 files)
  - `Physics/QFT/TwoDimensional/YangMills2D.lean` (~518 lines)
  - `Targets/YangMillsMassGap.lean`, `MassGapFromLattice.lean`,
    `MassGapFromOS.lean`
  - `Mathlib/HilbertTensorProduct.lean` (session 268; the FockSpace
    refactor entry point)
- **2D SU(N) toy-model** as sanity check.
- **Honest-count framework** — five detectors prevent fake closures
  (conditional-form, axiom-discharged, vacuous, exfalso, unused-hyp).
- **Auto-audit + CI integrity checks** (23 dimensions, 3 build-gated
  linters, glossary-semantic linting).
- **184 experiment / 53-file Validation benchmark** for empirical
  sanity-checks of any constructed theory.
- **The 10-step constructive proof chain DAG** in
  `PhysProof/Targets/ConstructiveProofChain.lean`.
- **Kernel-checked publication target** — the Lean library *is* the
  appendix. No "trust me" steps.
- **Public dashboard** at physproof.thisness.us with live integrity
  metrics and burndown.
- **Living infrastructure:** sessions 1-339 have produced a *culture*
  of honesty audits, retrospective scrutiny, and self-skepticism. That
  culture is durable and is itself project value.

### Does NOT contribute

- **The mathematical content of the proof.** That comes from the human
  mathematicians.
- **The novel mass-gap argument.** That's what makes this a research
  project rather than a coding project.
- **The choice between strategies in §2.** That's a research judgment
  call belonging to Role A.
- **Mathlib's review velocity.** PhysProof can supply PRs but cannot
  speed up other people's review queues.
- **A guarantee.** The Clay problem may not be solved in 36 months.
  This is research with research-grade risk.

---

## 8. Inputs required from Mischa

Before this plan can move from "draft" to "execute":

1. **Decision: pursue or not.** The current PhysProof shape (5 pillars,
   AWARENESS papers, Validation breadth, autonomous proof loop) is
   already healthy and produces durable value. Pursuing YM at this depth
   means deprioritizing other lines.

2. **Mathematician collaborator identification.** No realistic path
   exists without 1-2 senior mathematicians committing. This is gating.
   Without a name, this plan does not start. Mischa must be willing
   to write cold-call letters and accept rejections.

3. **Funding source.** The cost shape in R-5 is real. A 36-month
   project on volunteer time is not credible. Either grant funding or
   institutional affiliation (Lean FRO partnership? IAS membership?
   Simons Society of Fellows?) is required.

4. **Roadmap re-prioritization.** PhysProof currently maintains 5
   pillars. Pursuing YM at depth means at least 50% defer on the
   others. Specifically:
   - GUP: backburner.
   - RH/Berry-Keating: backburner.
   - AWARENESS papers: maintenance only (no new papers).
   - Bootstrap pillar: Validation breadth continues but no new
     theoretical pushes.

5. **Public commitment vs private exploration.** A public commitment
   to "PhysProof is attempting the Clay Yang-Mills proof" carries
   reputational risk. Private exploration carries less but is harder
   to fundraise around. The choice affects communication strategy.

6. **Time horizon honesty.** Mischa must be willing to spend 36 months
   on a project that may end with a "no proof, but published Lean
   formalization of the partial framework" outcome. See §9.

---

## 9. Honest assessment

### Probability of full success in 36 months with best-case team

- **Full Clay proof, peer-accepted, Lean-verified:** **~5-8%.**

  This is research. The Clay problem has been open since the original
  Yang-Mills paper in 1954 (formal mass-gap question crystallized
  later). Many capable teams have tried. The community has not converged
  on a strategy. Several recent claimed proofs have been withdrawn or
  ignored. Even with a perfect team and perfect funding, the *underlying
  mathematics may simply not be ready*.

- **Full Clay proof + Lean verification, but submitted within 60 months
  (i.e. plan slips):** **~10-15%.**

- **Strategic partial result (say: 4D YM existence without mass gap, or
  mass gap conditional on construction, or 3D YM mass gap formalized
  fully) with Lean verification, published in a tier-1 journal:**
  **~25-35%.**

- **Substantial Lean infrastructure delivered (Mathlib upstream M-1
  through M-5 landed; OS reconstruction theorem formalized; Wightman
  axioms infrastructure permanent), even if no Clay-class result:**
  **~70-80%.**

### Consolation prizes

If the full proof doesn't land, the project still produces:

- A published Lean formalization of the Eriksson programme (or whichever
  strategy is chosen) as a permanent piece of constructive QFT
  infrastructure. This is independently valuable.
- 5-10 Mathlib upstream PRs landed (M-1 through M-7 above).
- The first formal Wightman axioms / OS reconstruction infrastructure in
  any proof assistant becomes the de facto standard.
- The community has a kernel-checked baseline against which any future
  proof attempt can be audited.
- PhysProof's reputation as a place where serious formalization attempts
  on hard problems happen, even when they don't fully close.
- A 36-month deep collaboration record with senior mathematicians, which
  is durable career capital for everyone involved.
- The Validation benchmark and honest-count framework hardened by
  sustained contact with research-grade mathematics.
- A published `Communications in Mathematical Physics` or `Annals` paper
  on the partial result.

These are non-trivial. A 70-80% probability of substantial infrastructure
delivery is *not* a failure mode — it's the realistic baseline.

### What "failure" actually looks like

- Year 1 ends without strategy commit (R-1 hit).
- Year 2 ends without any Mathlib PR landed (R-2 hit hard).
- Year 3 ends with the team scattering, a partial preprint, no journal
  submission, the headline claim withdrawn or quietly dropped.
- The Lean library remains in place with much new infrastructure, but
  the mass-gap theorem is still axiom-discharged or sorry'd.

This outcome is recoverable. PhysProof has the framework to honestly
say "we attempted, we built infrastructure, we did not close the headline."
The honest-count framework was *designed* for exactly this scenario.

---

## 10. Alternative: not doing this

The current PhysProof project shape is healthy:

- 0 attackable open sorrys (as of session 331; all 3 stuck are
  paper-§8 permanent admissions).
- 689 genuine proofs, 65 axiom-discharged, 20 conditional-form
  (all with `_unconditional` companions), 1 vacuous.
- 184 validated experiments across 7 domains.
- 5 pillars (Yang-Mills + GUP + Bootstrap + RH + AWARENESS) plus the
  Information-Thermodynamic Triangle emerging shape.
- Two published papers (`Papers/awareness/`, `Papers/in-verse-elephant/`).
- Active autonomous proof loop running through end-of-session lifecycle.
- Public dashboard with live integrity metrics.
- 337+ sessions of cumulative knowledge.

**The case for not doing this:**

- **The current shape is rare and valuable.** Few projects have a
  honest-count framework + integrity audits + AWARENESS-paper line +
  Validation benchmarks + autonomous loop. Disrupting this for a
  ~5-8% probability of Clay-prize success is a bad expected-value
  trade if you weight infrastructure preservation.
- **Scope discipline is a project virtue.** PhysProof has consistently
  resisted premature deep-dives. Maintaining that discipline is itself
  a contribution to the formalization-physics culture.
- **The YM scaffold is already valuable as scaffold.** Wightman axioms,
  OS axioms, the lattice infrastructure — these are useful even without
  the Clay-class capstone. They become foundations for *whoever*
  eventually proves the Clay result, whether or not that's PhysProof.
- **Other pillars produce results faster.** The AWARENESS line in
  particular has produced 2 papers in ~50 sessions; another 3 sessions
  might produce another one. RH/Berry-Keating could produce a tier-1
  paper without a Clay-class commitment.
- **Mischa's bandwidth is finite.** A YM-collaboration commitment
  effectively suspends the 5-pillar architecture for 24-36 months.
  That cost is real.

**The case for doing this anyway:**

- Wheeler's "It from Bit" thesis fits Yang-Mills uniquely; the
  AWARENESS framework lands harder when the Clay-class capstone
  participates.
- A successful collaboration would establish PhysProof as the canonical
  Lean home for constructive QFT, which is durable beyond the YM
  question.
- Even partial success (~70-80% of substantial infrastructure
  delivery) is on its own a good outcome relative to the alternative
  of "continue current trajectory."
- The current trajectory has a known ceiling. Without a Clay-class
  result, PhysProof is "an interesting library and dashboard." With
  even a partial Clay result, it's "the system that formalized
  constructive 4D YM."

The decision is genuine. Both options are honest.

---

## 11. References

### Eriksson Master Map programme

- Lluis Eriksson, *The Master Map — Audit Experiments Report* (viXra:2602.0117v2, February 2026), [https://github.com/lluiseriksson/ym-audit](https://github.com/lluiseriksson/ym-audit). 29 numerical audit tests; not peer-reviewed.

### Constructive QFT classical references

- Jaffe & Witten, *Quantum Yang-Mills Theory*, Clay Millennium Prize problem statement (2000). [https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf)
- Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of View*, Springer 1981. doi:10.1007/978-1-4612-4728-9. The standard reference; Ch. 6-12 cover constructive scalar models, Ch. 19 covers gauge theory.
- Streater & Wightman, *PCT, Spin and Statistics, and All That*, Princeton 1964/2000.
- Osterwalder & Schrader, *Axioms for Euclidean Green's Functions*, Comm. Math. Phys. 31 (1973) 83-112. doi:10.1007/BF01645738.
- Magnen, Rivasseau & Sénéor, *Construction of YM4 with an infrared cutoff*, Comm. Math. Phys. 155 (1993) 325-383.

### Renormalization group programmes

- Balaban, *Regularity and decay of lattice Green's functions*, Comm. Math. Phys. 89 (1983); plus 13 follow-ups in Comm. Math. Phys. 95-119 (1984-1989). Approximately 1000 pages. Key entry: doi:10.1007/BF01215223.
- Dimock, *The Renormalization Group According to Balaban — I. Small fields*, Rev. Math. Phys. 25 (2013); II: *Large fields*, Rev. Math. Phys. 26 (2014). Modern expository review.
- Bauerschmidt, Brydges, Slade, *Introduction to a Renormalisation Group Method*, Lect. Notes Math. 2242, Springer 2019.

### Recent (2020-2026) literature

- Chatterjee, *A probabilistic mechanism for quark confinement*, Comm. Math. Phys. (2021), arXiv:2006.16229. Strong mass gap implies Wilson area law.
- Cao & Chatterjee, *A state space for 3D Euclidean Yang-Mills theories*, Comm. Math. Phys. 405 (2024).
- Chatterjee, *A scaling limit of SU(2) lattice Yang-Mills-Higgs theory*, arXiv:2401.10507 (2024).
- Cao, Park & Chatterjee, *Dynamical approach to area law for lattice Yang-Mills*, arXiv:2509.04688 (2025).

### Recent claimed proofs (cautionary references)

- Jacobsen, *A Constructive Proof of Existence and Mass Gap for Pure SU(3) Yang-Mills in Four-Dimensional Space-Time*, [arXiv:2506.00284](https://arxiv.org/abs/2506.00284) (May 2025; **withdrawn by arXiv Admin**).
- Bledsoe, *A Constructive Proof of the Yang-Mills Mass Gap for SU(3)*, SSRN preprint, abstract 5467406.
- Rietz, *Constructive Yang-Mills Mass Gap UIDT v3.7.0*, PhilArchive RIECYM (2025). Not refereed.
- Multiple viXra preprints (2407.0176, 2504.0192, 2506.2484). Not refereed; provided as cautionary examples of the "claimed proof" landscape.

### Lean / Mathlib formalization

- Douglas et al., *Formalization of QFT*, [arXiv:2603.15770](https://arxiv.org/abs/2603.15770) (2026). Free Gaussian QFT in d=4 with all OS axioms; ~32,000 LOC, 47 files, axiom-free.
- Tooby-Smith, *Digitalizing Wick's theorem*, [arXiv:2505.07939](https://arxiv.org/abs/2505.07939) (2025); part of PhysLean.
- Tooby-Smith, *A Perspective on Interactive Theorem Provers in Physics*, Adv. Sci. 2025. doi:10.1002/advs.202517294.
- Doll, *Schwartz functions in Lean*, arXiv:2510.24060 (2025).
- Cipollina, independent formalization of Minlos / Gaussian measures (2025-2026, Lean community).
- Mathlib Initiative, *Roadmap*, [https://mathlib-initiative.org/roadmap/](https://mathlib-initiative.org/roadmap/). Targets <1 week 90% review by September 2026.
- *Growing Mathlib: maintenance of a large scale mathematical library*, arXiv:2508.21593 (2025). Discusses ~300-PR review backlog.
- Lean Millennium Prize Problems, [https://github.com/lean-dojo/LeanMillenniumPrizeProblems](https://github.com/lean-dojo/LeanMillenniumPrizeProblems).
- PhysLean repository, [https://github.com/HEPLean/PhysLean](https://github.com/HEPLean/PhysLean). Active library merging with Lean-QuantumInfo.
- Douglas OSforGFF repository, [https://github.com/mrdouglasny/OSforGFF](https://github.com/mrdouglasny/OSforGFF). Companion to the formalization paper.

### Confinement and large-N

- Chatterjee, *Rigorous solution of strongly coupled SO(N) lattice gauge theory in the large N limit*, [arXiv:1502.07719](https://arxiv.org/abs/1502.07719) (2015). Gauge-string duality on the lattice.

### PhysProof internal references

- `/home/mischa/projects/PhysProof/CLAUDE.md` — project anchors.
- `/home/mischa/projects/PhysProof/docs/STRATEGY.md` — 5-pillar architecture.
- `/home/mischa/projects/PhysProof/docs/MATHLIB-BLOCKERS-REPORT.md` — per-sorry Mathlib blocker snapshot.
- `/home/mischa/projects/PhysProof/PhysProof/Axioms/MathLibDebt.lean` — current Mathlib-debt axiom inventory.
- `/home/mischa/projects/PhysProof/PhysProof/Targets/YangMillsMassGap.lean` — current target file (conditional-form + unconditional + axiom).
- `/home/mischa/projects/PhysProof/PhysProof/Targets/MassGapFromOS.lean` — Euclidean strategy scaffold.
- `/home/mischa/projects/PhysProof/PhysProof/Targets/MassGapFromLattice.lean` — Lattice strategy scaffold.
- Eriksson reference: agent memory `reference_eriksson_master_map.md`.
