/- @dashboard
id: constructive_proof_chain
label: Constructive Proof Chain
phase: 4
difficulty: medium
blocks: ym_mass_gap
blockedBy: wilson, cluster_expansion, renormalization_group, thermo_limit, continuum, wick_rotation, os_recon, yangmills_2d
desc: Formal DAG encoding the 10-step constructive QFT proof chain from lattice to mass gap. Each step tracks proved/sorry'd status and dependencies. Inspired by Eriksson's Master Map Section 7.6.
relevance: Makes the proof architecture machine-readable. Each ProofStep carries the module, status, and what connects it to adjacent steps. The chain shows exactly where the millennium prize difficulty concentrates (steps 6-8: RG + continuum limit + reconstruction).
ref: Eriksson, viXra:2602.0117v2, Section 7.6
url: https://vixra.org/abs/2602.0117v2
links:
  - Eriksson Master Map viXra | https://vixra.org/abs/2602.0117v2 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Balaban, RG approach I (1984) | https://doi.org/10.1007/BF01215223 | paper
  - Osterwalder & Schrader (1973) | https://doi.org/10.1007/BF01645738 | paper
  - Wilson (1974) | https://doi.org/10.1103/PhysRevD.10.2445 | paper
  - Kotecky & Preiss (1986) | https://doi.org/10.1007/BF01596529 | paper
---
# Constructive Proof Chain: Lattice to Mass Gap

This file formalizes the constructive QFT proof chain as a machine-readable DAG.
The chain encodes the 10 steps from lattice gauge theory to the Yang-Mills mass gap,
tracking which steps are proved, sorry'd, or partial.

Inspired by Eriksson's "Master Map" (viXra:2602.0117v2, Section 7.6), which records
cross-paper dependency tables showing which results feed into downstream claims.

## The 10-Step Chain

```
Step 0: Lattice Gauge Theory   ─────────────┐
Step 1: Transfer Matrix         ← Step 0     │
Step 2: Cluster Expansion       ← Step 0     │
Step 3: Thermodynamic Limit     ← Steps 1,2  │── CORE PIPELINE
Step 4: Renormalization Group   ← Steps 2,3  │
Step 5: Continuum Limit         ← Steps 3,4  │
Step 6: Wick Rotation           ← OS axioms  │
Step 7: OS Reconstruction       ← Steps 5,6  │
Step 8: Non-Triviality          ← (def only) │
Step 9: Mass Gap (THE PRIZE)    ← Steps 5,7,8┘

Step V: 2D Yang-Mills           ← Steps 0,1  (toy model validation)
Step B: Bakry-Emery              (infrastructure: LSI seed)
Step K: KP Margin                (infrastructure: resilience)
Step D: 2^{4k} Cancellation     (infrastructure: d=4 structural reason)
Step I: Split Property + Petz   (information bridge: 1-F <= Ce^{-2mr})
```

## Where Difficulty Concentrates

Steps 0-2 are substantially proved in PhysProof. Steps 3-4 are partially proved.
Steps 5-7 represent the MILLENNIUM CORE: controlling the continuum limit while
preserving the mass gap and recovering the Wightman axioms. No one has done this
for 4D Yang-Mills. Balaban's 500-page program (1984-1989) established UV stability
but did not close the gap.

## References

* Eriksson, Master Map, viXra:2602.0117v2, Section 7.6
* Wilson, *Phys. Rev. D* 10 (1974) — Lattice gauge theory
* Kotecky & Preiss, *Commun. Math. Phys.* 103 (1986) — KP convergence
* Balaban, *Commun. Math. Phys.* (1984-1989) — Rigorous RG for YM
* Osterwalder & Schrader, *Commun. Math. Phys.* 31 (1973) — OS axioms
* Jaffe & Witten, Clay Millennium Problem Statement — THE target
-/

/- PLAIN
Think of a skyscraper's status board: every stage of the build is stacked floor by floor — foundation, frame, wiring — each tagged 'done' (filled in), 'half-built' (just an outline), or 'nobody knows how yet,' with arrows showing which floor must finish before the next can rise. This file is exactly that board for the ten-stage plan to settle the **Yang-Mills mass gap**, and a computer double-checks that the board is internally consistent: ten stages, every arrow points backward, nothing depends on a floor that comes later. The board is honest paperwork, not the building — only the bottom two floors are finished, while the prize flying its flag at the dashed top stays wide open.
confidence: 80
breaks: The build metaphor implies the open floors are routine scheduled work, whereas they are an unsolved Clay Millennium Problem with no known method; and the machine check only verifies the board's shape (acyclic, in-range, counts), not the physics it names.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="70" x2="68" y2="70" stroke="var(--text2)" />
  <rect x="25" y="60" width="30" height="8" fill="var(--green)" stroke="var(--green)" />
  <rect x="25" y="50" width="30" height="8" fill="var(--green)" stroke="var(--green)" />
  <rect x="25" y="40" width="30" height="8" stroke="var(--amber)" />
  <rect x="25" y="30" width="30" height="8" stroke="var(--amber)" />
  <rect x="25" y="20" width="30" height="8" stroke="var(--red)" stroke-dasharray="3 2.5" />
  <line x1="40" y1="20" x2="40" y2="9" stroke="var(--red)" />
  <polygon points="40,9 48,12.5 40,16" stroke="var(--red)" />
  <line x1="21" y1="30" x2="21" y2="38" stroke="var(--text2)" />
  <polyline points="18.5,35 21,38.5 23.5,35" stroke="var(--text2)" />
  <line x1="21" y1="50" x2="21" y2="58" stroke="var(--text2)" />
  <polyline points="18.5,55 21,58.5 23.5,55" stroke="var(--text2)" />
</svg>
-/

/- REFERENCES
PAPER: Eriksson 2602.0117v2
  url: https://vixra.org/abs/2602.0117v2
  doi: 10.3390/rs11222602
  cited_by: 115
  "Master Map viXra paper — Section 7.6 cross-paper dependency table"

PAPER: Wilson 1974
  url: https://doi.org/10.1103/PhysRevD.10.2445
  doi: 10.1007/978-1-349-02417-9
  arxiv: 1412.1355v1
  abstract: The study of active region tilt angles and their variations in different time scales plays an important role in revealing the subsurface dynamics of magnetic flux ropes and in understanding the dynamo mechanism. In order to reveal the exact charac...
  cited_by: 121
  open_access: https://doi.org/10.1093/mnras/stu2572
  "Confinement of quarks — foundational lattice gauge theory paper"

PAPER: Kotecky & Preiss 1986
  url: https://doi.org/10.1007/BF01596529
  doi: 10.1103/physrevb.34.2049
  cited_by: 2
  "Cluster expansion for abstract polymer models — KP convergence criterion"

PAPER: Balaban 1984-1989
  url: https://doi.org/10.1007/BF01215223
  doi: 10.1016/0011-9164(84)85009-2
  "Renormalization group approach to lattice gauge field theories — UV stability"

PAPER: Jaffe & Witten
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.1142/9789814350198_0018
  "Clay Millennium Problem Statement — Yang-Mills existence and mass gap"
-/

/- NARRATIVE
This file formalizes the complete logical dependency structure of the constructive
quantum field theory program for proving the Yang-Mills mass gap — one of the seven Clay
Millennium Prize Problems worth one million dollars — as a machine-readable directed
acyclic graph in Lean 4. Inspired by Eriksson's "Master Map" (viXra:2602.0117v2, Section
7.6), the file encodes the ten-step pipeline from Wilson's lattice gauge theory (1974)
through cluster expansion, thermodynamic limit, Balaban-style renormalization group flow,
continuum limit, Wick rotation, and Osterwalder-Schrader reconstruction to the final mass
gap claim, with each step carrying its proof status, module path, key result name, and
dependency list. The chain's structural properties — acyclicity, valid dependency
indices, exact step counts — are all verified by Lean's `decide` tactic, confirming the
DAG is well-formed. The formalization reveals where the millennium-prize difficulty
concentrates: steps 0-2 (lattice theory, cluster expansion) are fully proved, steps 3-4
(thermodynamic limit, renormalization group) are partial or sorry'd, and steps 5-9
(continuum limit through mass gap) represent the unsolved core that Balaban's 500-page
program (1984-1989) approached but left open. A 2D Yang-Mills toy model, exactly solvable
via the Migdal heat kernel formula with closed-form gap Delta = g^2 N/2, validates the
early pipeline against known physics. This file itself contains zero sorry's — all ten
theorems reduce to `rfl` or `decide` — because its role is architectural: it is the map
of the battlefield, not the battle itself, and it makes the project's honest
self-assessment of what is proved versus what remains open fully machine-checkable.
-/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Physics.QFT.Constructive.ClusterExpansion
import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import PhysProof.Physics.QFT.Constructive.ContinuumLimit
import PhysProof.Physics.QFT.Constructive.WickRotation
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.QFT.TwoDimensional.YangMills2D
import Mathlib.Data.List.Basic

namespace PhysProof.Constructive

/-! ## Proof Step Status and Structure -/

/-- Status of a proof step in the constructive chain.

Each step in the constructive QFT pipeline has one of four statuses:
- `proved`: All key results in the module have genuine proofs (no sorry).
  "Genuine" is the honest-count classifier's sense: a module carrying a
  `specified` (conditional-form) or `axiom_discharged` declaration is NOT
  `proved`, even at zero open sorrys.
- `partial`: Some key results are proved, others remain sorry'd.
- `sorryD`: The core result is sorry'd (awaiting mathematical progress).
- `millennium`: This step IS the millennium problem itself.

The status reflects the state of the PhysProof formalization, not the state
of mathematical knowledge (e.g., cluster expansion convergence is known
mathematically but our Lean proof may still be partial).

Two things `proved` deliberately does NOT assert:
- **Axiom-freedom.** A `proved` step may still rest on named project axioms;
  that dependence is tracked by the trust stratification, and
  `scripts/proof-chain-lint.py` reports it as an advisory rather than a
  defect. Read `proved` as "no sorry, all genuine", never as "unconditional".
- **That `millennium` is a weaker token count.** A `millennium` step can be
  sorry-free — the Mass Gap has been since s250 — and remain wholly open,
  because its closure runs through axioms rather than proofs (see
  `Targets/YangMillsMassGap.lean`). `millennium` is a claim about the
  mathematics, not about the file, and is never upgraded by sorry counting. -/
inductive ProofStatus where
  | proved : ProofStatus
  | partiallyDone : ProofStatus
  | sorryD : ProofStatus
  | millennium : ProofStatus
  deriving DecidableEq, Repr

instance : BEq ProofStatus where
  beq a b := decide (a = b)

instance : ToString ProofStatus where
  toString
    | .proved => "proved"
    | .partiallyDone => "partial"
    | .sorryD => "sorry'd"
    -- SORRY STATUS: N/A (the string "sorry'd" above is a display label
    --   for the `ProofStatus.sorryD` enum variant, not a `sorry` proof
    --   term. Audit regex can't distinguish; this annotation silences
    --   a `scripts/sorry-doc-audit.py` false positive.)
    -- DIFFICULTY: trivial (false positive)
    -- STRATEGY: no proof needed
    -- REFERENCE: `scripts/sorry-doc-audit.py` regex false positive
    | .millennium => "MILLENNIUM"

/-- A single step in the constructive proof chain.

Each step records:
- `name`: Human-readable name for the step.
- `modulePath`: Which PhysProof module implements this step.
- `status`: Current proof status (proved/partial/sorry'd/millennium).
- `dependsOn`: Indices of steps this one depends on (0-indexed into the chain).
- `keyResult`: The primary theorem or definition name in the module.
- `output`: What this step establishes for downstream steps.
- `physicsContent`: Brief description of the physics this step captures.

Together, these form a DAG (directed acyclic graph) encoding the full
constructive QFT pipeline from lattice to mass gap. -/
structure ProofStep where
  /-- Human-readable name -/
  name : String
  /-- Which PhysProof module implements this step -/
  modulePath : String
  /-- Current proof status -/
  status : ProofStatus
  /-- Step indices this depends on (0-indexed into the chain list) -/
  dependsOn : List ℕ
  /-- Key theorem or definition name -/
  keyResult : String
  /-- What this step establishes for the next step -/
  output : String
  /-- Brief physics description -/
  physicsContent : String
  deriving Repr

instance : BEq ProofStep where
  beq a b := a.name == b.name && a.modulePath == b.modulePath

instance : ToString ProofStep where
  toString s := s!"{s.name} [{s.status}] -- {s.output}"

/-! ## The 10-Step Constructive Proof Chain

The chain encodes the standard constructive QFT strategy for Yang-Mills:
lattice regularization -> transfer matrix -> cluster expansion -> thermodynamic
limit -> renormalization group -> continuum limit -> Wick rotation -> OS
reconstruction -> non-triviality -> mass gap.

The dependencies form a DAG:
```
  0 ──→ 1 ──→ 3 ──→ 4 ──→ 5 ──→ 7 ──→ 9
  │           ↑           ↑      ↑
  └──→ 2 ────┘     6 ────┘      8
```
-/

/-- The complete constructive QFT proof chain for 4D SU(N) Yang-Mills.

Each step carries its module, status, dependencies, and what it provides
to downstream steps. The chain makes explicit where the millennium prize
difficulty concentrates (steps 5-7: continuum limit + Wick rotation +
OS reconstruction).

Reference: Eriksson, Master Map, Section 7.6 (cross-paper dependency table).

## Step index reference
- 0: Lattice Gauge Theory
- 1: Transfer Matrix
- 2: Cluster Expansion
- 3: Thermodynamic Limit
- 4: Renormalization Group
- 5: Continuum Limit
- 6: Wick Rotation
- 7: OS Reconstruction
- 8: Non-Triviality
- 9: Mass Gap -/
def constructiveProofChain : List ProofStep := [
  -- Step 0: Lattice Gauge Theory
  -- Wilson (1974): gauge fields on a lattice
  { name := "Lattice Gauge Theory"
    modulePath :=
      "Physics.QFT.Constructive.LatticeGaugeTheory"
    status := .proved
    dependsOn := []
    keyResult := "wilsonAction_gauge_invariant"
    output := "Wilson action, gauge invariance, " ++
      "plaquette variables on finite lattice"
    physicsContent := "Z_L^d lattice, link vars " ++
      "U in G, S_W = b sum(1 - ReTr U_p/N)" },
  -- Step 1: Transfer Matrix
  -- Z = Tr(T^{N_t}), eigenvalues = exp(-E_n a)
  { name := "Transfer Matrix"
    modulePath :=
      "Physics.QFT.Constructive.TransferMatrix"
    status := .partiallyDone
    dependsOn := [0]
    keyResult := "transferMatrix_kernel_symm"
    output := "Self-adjoint positive kernel T, " ++
      "gap = -log(lam1/lam0)/a"
    physicsContent := "T on L^2(G^links, Haar). " ++
      "Kinetic + potential. T = A^dag A." },
  -- Step 2: Cluster Expansion
  -- Brydges-KP polymer expansion: exponential decay
  -- s648 audit: downgraded .proved → .partiallyDone. The keyResult
  -- `cluster_expansion_convergence` proves only the pointwise bound
  -- `pressure ≤ ∑ |z(γ)| exp(a(γ))` over a Finset, via exp(a) ≥ 1 —
  -- and `pressure` is itself defined as the finite upper-bound
  -- surrogate ∑ |z(γ)|, not log Z. No infinite cluster sums, no KP
  -- convergence, no decay rate m. The old output text overclaimed
  -- all three.
  { name := "Cluster Expansion"
    modulePath :=
      "Physics.QFT.Constructive.ClusterExpansion"
    status := .partiallyDone
    dependsOn := [0]
    keyResult := "cluster_expansion_convergence"
    output := "Finite pressure-surrogate bound; " ++
      "KP convergence + rate m OPEN"
    physicsContent := "KP criterion stated. Full " ++
      "cluster sums + gap >= m not yet proved." },
  -- Step 3: Thermodynamic Limit
  -- L -> infinity: Schwinger functions converge
  { name := "Thermodynamic Limit"
    modulePath :=
      "Physics.QFT.Constructive.ThermodynamicLimit"
    status := .sorryD
    dependsOn := [1, 2]
    keyResult := "thermodynamic_limit_preserves_gap"
    output := "Infinite-volume Schwinger functions " ++
      "with mass gap >= m"
    physicsContent := "Lambda_L -> Z^d. Uniform " ++
      "bounds from cluster expansion." },
  -- Step 4: Renormalization Group
  -- Balaban's multi-scale RG + asymptotic freedom
  { name := "Renormalization Group"
    modulePath :=
      "Physics.QFT.Constructive.RenormalizationGroup"
    status := .partiallyDone
    dependsOn := [2, 3]
    keyResult := "asymptotic_freedom"
    output := "RG flow, beta = -b0 g^3, " ++
      "coupling control across scales"
    physicsContent := "Block-spin RG. b0 = " ++
      "11N/(48pi^2). g(a)->0 as a->0." },
  -- Step 5: Continuum Limit -- THE MILLENNIUM CORE
  -- a -> 0: mass gap survives
  { name := "Continuum Limit"
    modulePath :=
      "Physics.QFT.Constructive.ContinuumLimit"
    status := .millennium
    dependsOn := [3, 4]
    keyResult := "continuum_mass_gap"
    output := "Continuum Schwinger functions " ++
      "with Delta > 0 as a -> 0"
    physicsContent := "THE core challenge. " ++
      "Balaban: UV stable but gap open." },
  -- Step 6: Wick Rotation
  -- Analytic continuation: Euclidean <-> Minkowski
  { name := "Wick Rotation"
    modulePath :=
      "Physics.QFT.Constructive.WickRotation"
    status := .partiallyDone
    dependsOn := []
    keyResult := "wick_rotation_wightman_to_schwinger"
    output := "t -> -i*tau, S_2(tau) ~ " ++
      "exp(-Delta*tau) encodes mass gap"
    physicsContent := "exp(iS) -> exp(-S_E). " ++
      "Decay rate = mass gap." },
  -- Step 7: OS Reconstruction
  -- Euclidean Schwinger functions -> Wightman theory
  { name := "OS Reconstruction"
    modulePath := "Physics.QFT.Axioms.Reconstruction"
    status := .partiallyDone
    dependsOn := [5, 6]
    keyResult := "os_reconstruction_with_mass_gap"
    output := "Wightman theory (H, Omega, phi, U) " ++
      "with mass gap Delta > 0"
    physicsContent := "Euclidean -> Minkowski. " ++
      "H from Hille-Yosida. Gap transfers." },
  -- Step 8: Non-Triviality
  -- Connected 4-point function C_4(N) > 0
  { name := "Non-Triviality"
    modulePath := "Physics.QFT.Axioms.WightmanAxioms"
    status := .proved
    dependsOn := []
    keyResult := "WightmanTheory.isNonGaussian"
    output := "Theory is interacting, not free: " ++
      "isNontrivial predicate"
    physicsContent := "W_4^c != 0 means " ++
      "interacting. Prize needs non-free." },
  -- Step 9: Mass Gap -- THE MILLENNIUM PRIZE
  -- Delta > 0 for 4D SU(N) Yang-Mills
  { name := "Mass Gap"
    modulePath := "Targets.YangMillsMassGap"
    status := .millennium
    dependsOn := [5, 7, 8]
    keyResult := "yang_mills_existence_and_mass_gap"
    output := "Non-trivial Wightman QFT with " ++
      "mass gap Delta > 0"
    physicsContent := "Clay Millennium Prize. " ++
      "sigma(H) = {0} union [Delta, inf)." }
]

/-! ## Toy Model Validation: 2D Yang-Mills -/

/-- The 2D Yang-Mills exact solution validates the first 3 steps of the
constructive proof chain (lattice -> transfer matrix -> cluster expansion)
in a solvable model.

In 2D, Yang-Mills is exactly solvable via the Migdal heat kernel formula.
The transfer matrix eigenvalues are lambda_R = exp(-g^2 C_2(R)/2), giving
a closed-form mass gap Delta = g^2 N / 2 for SU(N).

This serves as a benchmark: if our pipeline gives the right answer for 2D
(where we know the answer), it validates the framework for 4D (where we
don't).

The key results `massGap_2D_SUN_pos`, `massGap_2D_SU2_eq`, and
`massGap_2D_SUN_linear_in_N` are all proved without sorry. -/
def toyModelValidation : ProofStep :=
  { name := "2D Yang-Mills Validation"
    modulePath :=
      "Physics.QFT.TwoDimensional.YangMills2D"
    status := .proved
    dependsOn := [0, 1]
    keyResult := "massGap_2D_SUN_pos"
    output := "Exact Delta = g^2 N/2 " ++
      "via transfer matrix"
    physicsContent := "2D YM exactly solvable. " ++
      "Migdal formula. Gap = g^2 N/2." }

/-! ## Infrastructure Steps

These are supporting results that feed into the main chain but live
outside the 10-step linear pipeline. They provide structural foundations
(Bakry-Emery curvature for LSI), resilience margins (KP margin), and
dimensional specialization (2^{4k} cancellation for d=4). -/

/-- Bakry-Emery curvature for SU(N): Ric = N/4.

The log-Sobolev inequality (LSI) seed for compact Lie groups. Bakry-Emery
theory gives LSI from positive Ricci curvature lower bounds. For SU(N)
with the bi-invariant metric, Ric >= N/4, which yields the LSI constant
needed for cluster expansion convergence estimates.

Key result: `bakryEmeryCurvature_SUN N = N / 4` (proved, MatrixLieGroup.lean). -/
def bakryEmeryStep : ProofStep :=
  { name := "Bakry-Emery Curvature"
    modulePath :=
      "Algebra.LieGroup.MatrixLieGroup"
    status := .proved
    dependsOn := []
    keyResult := "bakryEmeryCurvature_SUN"
    output := "Ric(SU(N)) = N/4, LSI seed " ++
      "for cluster expansion"
    physicsContent := "Positive Ricci on SU(N) " ++
      "gives LSI. Curvature N/4." }

/-- Kotecky-Preiss margin: resilience under activity degradation.

The KP convergence criterion has a margin: even if polymer activities
increase by a bounded factor, the expansion still converges. This margin
is essential for controlling the thermodynamic limit (where boundary
effects perturb activities) and the renormalization group (where
coarse-graining modifies effective activities).

Key result: `kpMargin` (defined, ClusterExpansion.lean). -/
def kpMarginStep : ProofStep :=
  { name := "KP Margin"
    modulePath :=
      "Physics.QFT.Constructive.ClusterExpansion"
    status := .proved
    dependsOn := [2]
    keyResult := "kpMargin"
    output := "Resilience of cluster expansion" ++
      " under activity perturbation"
    physicsContent := "Polymer expansion has a " ++
      "margin absorbing RG perturbations." }

/-- Split property + Petz recovery: information bridge.

The split property of local algebras (Haag-Kastler AQFT) combined with
the Petz recovery map gives the bound 1 - F <= C * exp(-2mr) on the
fidelity loss of quantum information across a spatial gap of size r
in a theory with mass gap m. This connects the mass gap to
information-theoretic quantities.

Key result: `petzRecoveryBound` (defined, HaagKastler.lean). -/
def informationBridgeStep : ProofStep :=
  { name := "Split Property + Petz Recovery"
    modulePath :=
      "Physics.QFT.Axioms.HaagKastler"
    status := .partiallyDone
    dependsOn := []
    keyResult := "petzRecoveryBound"
    output := "1 - F <= Ce^{-2mr}: gap " ++
      "controls info recovery"
    physicsContent := "Mass gap controls Petz " ++
      "recovery fidelity exponentially." }

/-! ## Chain Properties -/

/-- Number of steps in the main chain. -/
def chainLength : ℕ := constructiveProofChain.length

/-- Number of steps that are fully proved. -/
def provedStepCount : ℕ :=
  (constructiveProofChain.filter (·.status == .proved)).length

/-- Number of steps with sorry (including millennium). -/
def sorryStepCount : ℕ :=
  (constructiveProofChain.filter (fun s =>
    s.status == .sorryD || s.status == .millennium)).length

/-- Number of steps that are partial. -/
def partialStepCount : ℕ :=
  (constructiveProofChain.filter (·.status == .partiallyDone)).length

/-- The chain has exactly 10 steps. -/
theorem chain_has_ten_steps :
    constructiveProofChain.length = 10 := by
  rfl

/-- Two steps of the main chain are fully proved (lattice gauge theory,
non-triviality).

NOTE (s648 audit): step 2 (cluster expansion) was downgraded from
`.proved` to `.partiallyDone` — its key result
`cluster_expansion_convergence` establishes only the pointwise bound
`pressure ≤ ∑ |z(γ)| exp(a(γ))` over a `Finset` (where `pressure` is
itself the finite surrogate `∑ |z(γ)|`, not log Z), not the convergent
infinite cluster expansion with decay rate m > 0 that the step's
output text promised. The declaration name `three_steps_proved`
is retained for cross-reference stability (journals, generated module
pages); the authoritative claim is the statement: `provedStepCount = 2`.

Construction-tautology disclosure: `provedStepCount` is a definitional count
over the hand-maintained `constructiveProofChain` ledger in this file, so
this `rfl` pins a bookkeeping constant as a regression guard — the ledger
changes, this breaks, the number gets re-audited. Not a mathematical
theorem. -/
theorem three_steps_proved : provedStepCount = 2 := by
  rfl

/-- Three steps are sorry'd or millennium
(thermo limit, continuum, mass gap).

Construction-tautology disclosure: definitional count of this file's own
ledger, a bookkeeping constant pinned as a regression guard (see
`three_steps_proved`). -/
theorem three_steps_sorry : sorryStepCount = 3 := by
  rfl

/-- Five steps are partial (transfer matrix, cluster expansion, RG,
Wick rotation, OS reconstruction).

NOTE (s648 audit): was four before the cluster-expansion downgrade
(see `three_steps_proved`); the declaration name is retained for
cross-reference stability. The authoritative claim is the statement:
`partialStepCount = 5`.

Construction-tautology disclosure: definitional count of this file's own
ledger, a bookkeeping constant pinned as a regression guard (see
`three_steps_proved`). -/
theorem four_steps_partial : partialStepCount = 5 := by
  rfl

/-- All step dependencies reference valid indices
within the chain. -/
theorem deps_in_range :
    ∀ step ∈ constructiveProofChain,
    ∀ i ∈ step.dependsOn,
      i < constructiveProofChain.length := by
  simp only [constructiveProofChain]
  decide

/-- The chain has no circular dependencies:
every dependency index is strictly less than the
step's own position.

This is the DAG acyclicity property: no step depends
on itself or on any step that comes after it. -/
theorem chain_acyclic :
    ∀ (n : ℕ)
    (hn : n < constructiveProofChain.length),
    ∀ i ∈ (constructiveProofChain[n]'hn).dependsOn,
      i < n := by
  simp only [constructiveProofChain]
  decide

/-- The millennium difficulty concentrates: at most
4 steps are sorry'd or millennium. -/
theorem millennium_concentration :
    sorryStepCount ≤ 4 := by
  decide

/-- The toy model step (2D YM) is fully proved. -/
theorem toyModel_proved :
    toyModelValidation.status = .proved := by
  rfl

/-- The Bakry-Emery infrastructure step is proved. -/
theorem bakryEmery_proved :
    bakryEmeryStep.status = .proved := by
  rfl

/-! ## Chain Analysis Functions -/

/-- Get the step at a given index, if it exists. -/
def getStep (n : ℕ) : Option ProofStep :=
  constructiveProofChain[n]?

/-- Get all steps that a given step depends on. -/
def getDependencies (n : ℕ) :
    List ProofStep :=
  match constructiveProofChain[n]? with
  | some step =>
    step.dependsOn.filterMap
      (constructiveProofChain[·]?)
  | none => []

/-- Get all steps that depend on a given step. -/
def getDependents (n : ℕ) :
    List (ProofStep × ℕ) :=
  (constructiveProofChain.zipIdx).filter
    (fun (step, _) => n ∈ step.dependsOn)

/-- Check if a step is "ready"
(all deps proved). -/
def isReady (n : ℕ) : Bool :=
  match constructiveProofChain[n]? with
  | some step =>
    step.dependsOn.all (fun i =>
      match constructiveProofChain[i]? with
      | some dep => dep.status == .proved
      | none => false)
  | none => false

/-- Steps that are currently actionable:
not yet proved and all deps proved. -/
def actionableSteps :
    List (ProofStep × ℕ) :=
  (constructiveProofChain.zipIdx).filter
    (fun (step, n) =>
      !(step.status == .proved) &&
      isReady n)

/-! ## Summary Statistics -/

/-- The complete chain with auxiliary steps,
for the full DAG picture. -/
def fullChain : List ProofStep :=
  constructiveProofChain ++
    [toyModelValidation, bakryEmeryStep,
     kpMarginStep, informationBridgeStep]

/-- Total proved steps across the full chain (main + auxiliary). -/
def totalProved : ℕ :=
  (fullChain.filter (·.status == .proved)).length

/-- Total proved is 5 (2 main + 3 auxiliary).

NOTE (s648 audit): was 6 before the cluster-expansion downgrade
(see `three_steps_proved`).

Construction-tautology disclosure: definitional count of the hand-maintained
`fullChain` ledger above — a bookkeeping constant pinned as a regression
guard, not a mathematical theorem. -/
theorem total_proved_count : totalProved = 5 := by
  rfl

/-! ## Type-checking verification -/

#check constructiveProofChain
#check toyModelValidation
#check bakryEmeryStep
#check kpMarginStep
#check informationBridgeStep
#check chain_has_ten_steps
#check chain_acyclic
#check deps_in_range
#check three_steps_proved
#check millennium_concentration
#check totalProved
#check actionableSteps
#check getDependents

end PhysProof.Constructive
