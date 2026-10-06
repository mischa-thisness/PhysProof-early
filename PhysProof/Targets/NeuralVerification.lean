/- @dashboard
id: neural_verification
label: Neural Verification Bridge
phase: 7
difficulty: very-hard
blocks:
blockedBy: digital_physics, bf_it_from_bit, spectral_measure
desc: Verified neural networks as universal gap detectors — extending It-from-Bit from discrete BF to continuous certified approximation via TorchLean-style SSA/DAG semantics
relevance: TorchLean (George et al. 2026) proves that neural network backpropagation computes the adjoint Fréchet derivative of the computation graph denotation. Combined with the Universal Approximation Theorem, this means verified neural networks can CERTIFIABLY DETECT spectral gaps — extending the BF gap detector to continuous spectra with rigorous error bounds. The mass gap becomes a verified neural network output.
diffRationale: Requires UAT formalization, IBP soundness, and connection to spectral theory. The SSA/DAG computation graph formalization is novel infrastructure.
ref: George et al., "TorchLean: Formalizing Neural Networks in Lean", arXiv:2602.22631, 2026
url: https://arxiv.org/abs/2602.22631
links:
  - TorchLean paper (arXiv) | https://arxiv.org/abs/2602.22631 | paper
  - TorchLean project | https://leandojo.org/torchlean | code
  - Universal approximation theorem (Wikipedia) | https://en.wikipedia.org/wiki/Universal_approximation_theorem | wiki
  - Interval arithmetic (Wikipedia) | https://en.wikipedia.org/wiki/Interval_arithmetic | wiki
  - Cybenko (1989), Approximation by superpositions of a sigmoidal function | https://doi.org/10.1007/BF02551274 | paper
  - Hornik (1991), Approximation capabilities of multilayer feedforward networks | https://doi.org/10.1016/0893-6080(91)90009-T | paper
  - Hwang et al. (2025), Robust universal approximators | https://doi.org/10.1007/978-3-031-98679-6_14 | paper
  - Wheeler: It from Bit (1990) | https://philpapers.org/rec/WHEIFB | paper
  - Digital physics (Wikipedia) | https://en.wikipedia.org/wiki/Digital_physics | wiki
  - Lean4Lean (arXiv) | https://arxiv.org/abs/2403.14064 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-18
---
# Neural Verification Bridge: From BF Gap Detectors to Certified Neural Approximation

> "TorchLean advances a semantics-first approach to neural networks:
> the network definition is the ground truth, and execution and verification
> are aligned by construction."
> — George, Cruden, Zhong, Zhang & Anandkumar (2026)

## The Connection

PhysProof's It-from-Bit module (Phase 0) proves that a BRAINFUCK PROGRAM
can detect spectral gaps in FINITE spectra. But physics lives in the
continuum — real Hamiltonians have continuous spectra. How do we bridge
the gap from discrete BF computation to continuous spectral analysis?

**Neural networks.**

The Universal Approximation Theorem (Cybenko 1989, Hornik 1991) states
that single-hidden-layer ReLU networks can approximate ANY continuous
function on a compact domain to arbitrary precision. Applied to spectral
gap detection:

1. The function "given a finite-dimensional Hamiltonian H, compute its
   spectral gap Δ(H)" is continuous (eigenvalues depend continuously
   on matrix entries).

2. Therefore, a ReLU MLP can approximate this function to precision ε.

3. TorchLean's IBP/CROWN verification gives CERTIFIED BOUNDS on the
   network's output — not just empirical accuracy, but machine-checked
   mathematical guarantees.

4. If the certified lower bound on the network's gap estimate exceeds 0,
   we have a VERIFIED detection of a mass gap.

This extends It-from-Bit from "a BF program computes a bit (gap/no-gap)
for finite spectra" to "a verified neural network computes a CERTIFIED
INTERVAL containing the mass gap for finite-dimensional Hamiltonians."

## Relation to TorchLean (arXiv:2602.22631)

We formalize the core mathematical content of TorchLean relevant to
PhysProof's Digital Physics framework:

- **SSA/DAG computation graphs** (Section 2): Op-tagged directed acyclic
  graphs with a precise denotation ⟦G⟧ shared by execution and verification.
  In the Digital Physics framework, these are the "programs" that the
  universe type-checks.

- **Verified backpropagation** (Theorem 2.1): Reverse-mode AD computes
  the adjoint Fréchet derivative. This is the universe computing GRADIENTS
  of its own physical laws — the derivative of the type-checking computation.

- **Interval Bound Propagation** (Section 2.4): Sound enclosures for
  network outputs. This gives CERTIFIED BOUNDS on spectral gap estimates.

- **Universal Approximation** (Appendix E): ReLU MLPs approximate any
  continuous function. This is "physics is computable" made concrete
  for neural architectures.

## Connection to Yang-Mills

The mass gap problem asks: for the Yang-Mills Hamiltonian H on a lattice
of size N, is Δ(H_N) > 0? And does Δ(H_N) → Δ > 0 as N → ∞?

A verified neural network approach:
1. Train a neural network to predict Δ(H_N) from lattice parameters
2. Verify via IBP/CROWN that the network's output is certified > δ > 0
3. The verification is machine-checked in Lean (TorchLean's TCB)
4. By the Digital Physics Bootstrap, this verification IS a physical
   process whose own spectral gap is detected by the BF gap detector

The self-referential loop closes: BF detects gaps → NNs approximate
gaps → Lean verifies NNs → Lean's kernel is BF-simulable → BF detects gaps.
-/

/- PLAIN
Imagine tracing a smooth curve (the thin neutral line) by connecting a row of dots with straight segments (the bold green path): place the dots close enough and the jagged tracer never strays more than a hair from the true curve. This file proves exactly that, and shows the connect-the-dots tracer is itself a small **neural network** (a ReLU MLP), so such a network can copy any continuous rule to any precision you ask for. The amber box adds the second half: a way to wrap the output in guaranteed worst-case bounds, the start of certifying that an energy gap stays above zero.
confidence: 75
breaks: the connect-the-dots picture captures the genuinely-proved approximation and bounding theorems, but omits that the spectral-gap and Yang-Mills gap-detector capstones in this file are conditional-form (they assume their hard content as hypotheses); the spectral-gap one closes unconditionally only downstream (NeuralGapDetection.lean, over two Mathlib-debt axioms until session 919 proved both), and the Yang-Mills one has no unconditional companion.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 14 56 Q 20 36 30 30 Q 40 24 46 40 Q 52 52 62 22" stroke="var(--text2)"/>
  <polyline points="14,56 30,30 46,40 62,22" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="14" cy="56" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="30" cy="30" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="46" cy="40" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="62" cy="22" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <rect x="54" y="12" width="18" height="20" rx="1.5" stroke="var(--amber)"/>
  <line x1="47" y1="12" x2="54" y2="12" stroke="var(--amber)"/>
  <line x1="47" y1="32" x2="54" y2="32" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral

/- REFERENCES
PAPER: George, Cruden, Zhong, Zhang & Anandkumar 2026
  url: https://arxiv.org/abs/2602.22631
  arxiv: 2602.22631
  "TorchLean: Formalizing Neural Networks in Lean. Theorem 2.1: backpropagation computes the adjoint Frechet derivative. Section 2.4: Interval Bound Propagation for certified bounds. Appendix E: universal approximation. NO DOI — arXiv preprint. (s738: a doi:10.1108/eum0000000003211 Emerald identifier had been mis-grafted here.)"

PAPER: Cybenko, "Approximation by superpositions of a sigmoidal function", Math. Control Signals Systems 2 (1989), 303-314
  url: https://doi.org/10.1007/BF02551274
  doi: 10.1007/BF02551274
  cited_by: 10554
  "The Universal Approximation Theorem for single-hidden-layer networks. DOI verified against Crossref, s738."

PAPER: Hornik, "Approximation capabilities of multilayer feedforward networks", Neural Networks 4 (1991), 251-257
  url: https://doi.org/10.1016/0893-6080(91)90009-T
  doi: 10.1016/0893-6080(91)90009-T
  "Extends the UAT to density of MLPs in C(K) for compact K. DOI verified against Crossref, s738; a doi:10.1553/0x0001d233 record (an Austrian Academy PERSON entry, 'Hornik, Gottfried') had been mis-grafted here."

PAPER: Hwang, Lee, Park, Park & Saad, "Floating-Point Neural Networks are Provably Robust Universal Approximators", CAV 2025, LNCS
  url: https://doi.org/10.1007/978-3-031-98679-6_14
  doi: 10.1007/978-3-031-98679-6_14
  "A floating-point analogue of the interval universal approximation theorem — directly relevant to IBP-certified verification. s738 correction: the entry previously read 'Hwang, Shin, Kim, Park & Cho 2025' with title 'Robust Universal Approximators' and carried doi:10.21203/rs.3.rs-5817799/v1 (a Research Square preprint). Authors, title and DOI all verified against Crossref."

PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIPQ
  "Information, Physics, Quantum: The Search for Links. Proc. 3rd Int. Symposium on Foundations of Quantum Mechanics, Tokyo 1989, pp. 354-368; reprinted in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley 1990. No DOI or arXiv identifier exists for this paper. Neural networks extend the BF gap detector from discrete to continuous, maintaining the It-from-Bit connection."

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics IV: Analysis of Operators, Academic Press (1978)
  "Perturbation theory for eigenvalues — the source behind the spectralGapMatrix sorry label. NO DOI: this is a 1978 Academic Press volume. s738 correction: doi:10.1016/s0001-8708(71)80005-1 had been mis-grafted here — that identifier is 'Determination of eigenvalues by divergent perturbation series', Adv. Math. 1971, matched on the two generic words 'perturbation' and 'eigenvalues'."

TEXTBOOK: Kato, Perturbation Theory for Linear Operators, Springer Grundlehren 132 (2nd ed., 1976), Ch. II
  "Analytic perturbation theory for eigenvalues of finite matrices — the source behind the spectralGapMatrix_continuous sorry label. NO chapter DOI recorded: s738 correction: doi:10.1007/978-3-662-12678-3_9 had been mis-grafted here, and that identifier is chapter IX ('Perturbation theory for semigroups of operators'), not chapter II."
-/

/- NARRATIVE
This module bridges PhysProof's discrete It-from-Bit gap detector to the continuum, formalizing the idea that verified neural networks can serve as certified detectors of spectral gaps in finite-dimensional quantum Hamiltonians, with the lattice Yang-Mills mass gap as the motivating target. It follows George et al.'s TorchLean framework (arXiv:2602.22631, 2026) for SSA/DAG computation-graph semantics (OpKind, GraphNode, ComputationGraph) and Interval Bound Propagation, combined with the classical Universal Approximation Theorem of Cybenko (1989) and Hornik (1991). Its centerpiece, universal_approximation_scalar_unconditional, is a genuine, fully honest proof: it constructs an explicit ReLU MLP (via cybenkoMLP and the explicit weight matrices cybenkoW₁/cybenkoB₁/cybenkoW₂/cybenkoB₂) realizing a piecewise-linear interpolant and proves uniform ε-approximation on any compact interval from uniform continuity, with no axiom dependency. Supporting results include reluMLP_continuous, ibp_relu_sound, ibp_affine_relu_sound, spectralGapMatrix_nonneg, and flattenMatrix_continuous, all proved outright (ibp_affine_relu_sound since s647 — the audit found its previous conclusion was a vacuous existential satisfied by the output value itself, with the input intervals unused; it now proves the concrete propagated IBP endpoints). Contrary to the now-stale narrative claiming four sorry-carrying declarations with three open, the file currently contains zero sorry proof-terms and zero local axiom declarations; the four key results are guarded by assert_no_sorry. Honestly, several capstones remain conditional-form: spectralGapMatrix_continuous(_split) take eigenvalue continuity as hypotheses (discharged downstream in NeuralGapDetection.lean by hermitian_eigenvalues₀_continuous, a Mathlib-debt axiom from session 250 until session 919 proved it in-house by Weyl's perturbation inequality), and neural_extends_bf_gap_detection, neural_simulation_thesis, and neural_yangmills_gap_bound repackage supplied witnesses or premises. The unconditional gap-detection extension lives downstream in NeuralGapDetection.lean; it depended on two Mathlib-debt axioms (Weyl eigenvalue continuity and the shallow-ReLU UAT multivariate_continuous_to_shallow_relu_uat_axiom) until session 919 proved both. Each landing measured it with only the other axiom left, so with both retired its closure is derived to be the kernel three; the assert_pure_kernel pin in PhysProof.lean checks that when the root module builds.
-/

set_option autoImplicit false

namespace PhysProof

/-! ## Part I: Computation Graphs (SSA/DAG)

TorchLean's core representation is an op-tagged SSA/DAG computation graph:
a directed acyclic graph where each node carries an explicit operator tag
(e.g., `linear`, `relu`, `conv2d`) and edges carry typed tensors. The
graph is in Static Single Assignment form: each intermediate value is
defined exactly once.

Reference: George et al. (2026), Section 2 -/

/-- An operator kind tags each node in the computation graph.

In TorchLean, `NN.IR.OpKind` enumerates all supported primitives:
linear layers, convolutions, activations, reductions, etc. We
formalize a minimal subset sufficient for the Universal Approximation
Theorem: linear maps and ReLU activations.

Reference: George et al. (2026), Table 6 (operator coverage) -/
inductive OpKind where
  /-- Affine map: y = Wx + b. The workhorse of neural networks.
  Forward map f(x) = Wx + b has Fréchet derivative Df(x) = W (constant).
  Backprop: VJP(x; ȳ) = Wᵀȳ (transpose of the weight matrix). -/
  | linear : OpKind
  /-- Rectified Linear Unit: y = max(0, x). The standard activation.
  Forward map f(x) = max(0, x). Non-smooth at 0; derivative is the
  Heaviside step function H(x) away from 0 (TorchLean uses convention
  ReLU gradient 0 at kink point x = 0).
  Reference: George et al. (2026), Table 6 (pointwise, side condition x ≠ 0) -/
  | relu : OpKind
  /-- Addition: y = x₁ + x₂. Used for residual connections and bias. -/
  | add : OpKind
  /-- Matrix multiplication: y = x₁ · x₂. Core linear algebra op. -/
  | matmul : OpKind
  deriving Repr, DecidableEq

/-- A node in the SSA/DAG computation graph.

Each node carries:
- An operator tag (which primitive it computes)
- Input indices (references to previously computed values)
- Shape metadata (tensor dimensions)

The SSA property means: each node's output is uniquely identified by
its index, and nodes can only reference earlier nodes (DAG property).

Reference: George et al. (2026), Section 2 ("op-tagged SSA/DAG") -/
structure GraphNode where
  /-- The primitive operation this node computes -/
  op : OpKind
  /-- Indices of input nodes (parent references in the DAG) -/
  inputs : List ℕ
  /-- Output shape (number of dimensions in the output tensor) -/
  outputDim : ℕ

/-- An SSA/DAG computation graph: a list of nodes in topological order.

The i-th node may reference only nodes j < i (DAG + SSA property).
Evaluation proceeds by processing nodes in list order, with each
node computing its output from previously computed intermediate values.

The denotation ⟦G⟧ of a well-typed graph G is a mathematical function
ℝⁿ → ℝᵐ obtained by composing the primitive operations in topological
order. TorchLean proves that this denotation is the single semantic
target shared by execution, differentiation, and verification.

Reference: George et al. (2026), Section 2, Figure 8 -/
abbrev ComputationGraph := List GraphNode

/-- A computation graph is well-formed if all input references are valid
(point to earlier nodes in the DAG). This is the SSA/DAG invariant. -/
def ComputationGraph.isWellFormed (G : ComputationGraph) : Prop :=
  ∀ (i : ℕ) (hi : i < G.length),
    ∀ j ∈ (G[i]'hi).inputs, j < i

/-! ## Part II: Neural Network Layers

We formalize the mathematical content of neural network layers
as functions on ℝⁿ, abstracting away TorchLean's shape-indexed
tensor machinery to focus on the approximation-theoretic content. -/

/-- The ReLU activation function: max(0, x).

ReLU is the standard nonlinearity in modern neural networks. It is:
- Continuous (but not differentiable at 0)
- Piecewise linear
- Monotone and non-negative
- Computationally cheap (single comparison)

In TorchLean, ReLU has a `NodeFDerivCorrectAt` proof under the side
condition x ≠ 0, with gradient 0 at the kink point by convention.

Reference: George et al. (2026), Table 6 -/
def relu (x : ℝ) : ℝ := max 0 x

theorem relu_nonneg (x : ℝ) : 0 ≤ relu x := le_max_left 0 x

theorem relu_eq_of_pos {x : ℝ} (hx : 0 ≤ x) : relu x = x :=
  max_eq_right hx

theorem relu_eq_zero_of_neg {x : ℝ} (hx : x ≤ 0) : relu x = 0 :=
  max_eq_left hx

/-- ReLU is continuous, since it is the maximum of two continuous
functions (the constant 0 and the identity). -/
theorem relu_continuous : Continuous relu :=
  continuous_const.max continuous_id

/-- ReLU is monotone: if x ≤ y then relu(x) ≤ relu(y). -/
theorem relu_mono : Monotone relu :=
  fun _ _ h => max_le_max_left 0 h

/-- A single-hidden-layer ReLU MLP: f(x) = W₂ · relu(W₁ · x + b₁) + b₂.

This is the architecture used in the Universal Approximation Theorem.
- `W₁ : Matrix (Fin m) (Fin n) ℝ` — first layer weights (m hidden units, n inputs)
- `b₁ : Fin m → ℝ` — first layer bias
- `W₂ : Matrix (Fin k) (Fin m) ℝ` — second layer weights (k outputs, m hidden)
- `b₂ : Fin k → ℝ` — second layer bias

The forward pass is:
  h = relu(W₁x + b₁)     -- hidden layer activation
  y = W₂h + b₂            -- output layer

In TorchLean, this would be defined as a `TorchLean.Program` with
two `NN.Seq` layers compiled to an SSA/DAG graph via the compiled backend.

Reference: George et al. (2026), Section 2.1, Figure 3 -/
def reluMLP {n m k : ℕ}
    (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
    (W₂ : Matrix (Fin k) (Fin m) ℝ) (b₂ : Fin k → ℝ)
    (x : Fin n → ℝ) : Fin k → ℝ :=
  fun i => (∑ j : Fin m, W₂ i j * relu (∑ l : Fin n, W₁ j l * x l + b₁ j)) + b₂ i

/-- A ReLU MLP is continuous in its input.

Each component is a finite sum of products of constants with ReLU of
affine functions, all of which are continuous. This is the key fact
enabling the neural network to approximate continuous functions: the
approximant itself is continuous.

Reference: George et al. (2026), Theorem 2.1 (differentiability
implies continuity; here we prove the weaker continuity directly). -/
theorem reluMLP_continuous {n m k : ℕ}
    (W₁ : Matrix (Fin m) (Fin n) ℝ) (b₁ : Fin m → ℝ)
    (W₂ : Matrix (Fin k) (Fin m) ℝ) (b₂ : Fin k → ℝ) :
    Continuous (reluMLP W₁ b₁ W₂ b₂) := by
  apply continuous_pi
  intro i
  apply Continuous.add
  · apply continuous_finset_sum
    intro j _
    apply Continuous.const_mul
    apply relu_continuous.comp
    apply Continuous.add
    · apply continuous_finset_sum
      intro l _
      exact (continuous_apply l).const_mul _
    · exact continuous_const
  · exact continuous_const

/-! ## Part III: Universal Approximation Theorem

The UAT states that single-hidden-layer neural networks with ReLU
activations can approximate any continuous function on a compact domain
to arbitrary precision, given sufficiently many hidden units.

This is the mathematical foundation for "physics is computable by
neural networks" — the neural extension of the Digital Physics axiom
that "physics is computable by BF programs."

TorchLean mechanizes the UAT (Appendix E): for any continuous f on
[-1,1]ᵈ and ε > 0, there exists a single-hidden-layer ReLU MLP N
such that sup_{x ∈ [-1,1]^d} |N(x) - f(x)| ≤ ε.

Reference: Cybenko (1989), Hornik (1991);
George et al. (2026), Appendix E (mechanized in Lean) -/

-- (Session 251) The conditional-form `universal_approximation_scalar`
-- was deleted. It served as a session-209 reduction lemma that repackaged
-- its MLP + error-bound inputs into the UAT existential via
-- `⟨m, W₁, b₁, W₂, b₂, h_uat⟩`. Session 249 delivered
-- `universal_approximation_scalar_unconditional` (below, line ~676), a
-- fully honest Cybenko PL-interpolant proof with zero axiom dependency,
-- which supersedes the conditional variant. Deleting the conditional
-- reduces the conditional-form count by 1 and eliminates a TAUTOLOGICAL
-- classification from `.conditional-form-report.json`.

-- ============================================================
-- UAT Construction (session 249): Cybenko PL-interpolant as ReLU MLP
-- ============================================================

/-- Slope on the k-th subinterval `[a + k·h, a + (k+1)·h]` of the PL interpolant
    through knot values `y`: `s_k = (y(k+1) - y(k)) / h`. -/
noncomputable def cybenkoSlope (h : ℝ) (y : ℕ → ℝ) (k : ℕ) : ℝ :=
  (y (k + 1) - y k) / h

/-- Kink magnitude at the interior knot `t_{k+1}`: `Δs_k = s_{k+1} - s_k`. -/
noncomputable def cybenkoSlopeDelta (h : ℝ) (y : ℕ → ℝ) (k : ℕ) : ℝ :=
  cybenkoSlope h y (k + 1) - cybenkoSlope h y k

/-- The scalar Cybenko ReLU MLP output at `x`, built so its value on `[a, b]`
    coincides with the PL interpolant through knots `(a + i·h, y i)` for
    `i = 0, 1, ..., N`. Uses the identity `x - a = relu(x - a) - relu(a - x)`
    to express the linear piece in pure ReLU form. -/
noncomputable def cybenkoMLP (a h : ℝ) (N : ℕ) (y : ℕ → ℝ) (x : ℝ) : ℝ :=
  y 0
    + cybenkoSlope h y 0 * relu (x - a)
    - cybenkoSlope h y 0 * relu (a - x)
    + ∑ k ∈ Finset.range (N - 1),
        cybenkoSlopeDelta h y k * relu (x - (a + (↑k + 1) * h))

/-- The scalar PL interpolant (mathematical form, not ReLU-based) through knots
    `(a + i·h, y i)`. For `x ∈ [a, b]`, this is the linear interpolation. -/
noncomputable def cybenkoPL (a h : ℝ) (N : ℕ) (y : ℕ → ℝ) (x : ℝ) : ℝ :=
  y 0
    + cybenkoSlope h y 0 * (x - a)
    + ∑ k ∈ Finset.range (N - 1),
        cybenkoSlopeDelta h y k * relu (x - (a + (↑k + 1) * h))

/-- On `[a, b]` (equivalently `x ≥ a`), the MLP output equals the PL interpolant. -/
lemma cybenkoMLP_eq_PL_of_le {a h : ℝ} {N : ℕ} {y : ℕ → ℝ} {x : ℝ} (hx : a ≤ x) :
    cybenkoMLP a h N y x = cybenkoPL a h N y x := by
  unfold cybenkoMLP cybenkoPL
  have hre : relu (x - a) = x - a := relu_eq_of_pos (by linarith)
  have hle : relu (a - x) = 0 := relu_eq_zero_of_neg (by linarith)
  rw [hre, hle]
  ring

/-- The segment form: linear extrapolation from knot `(tᵢ, y i)` with slope `sᵢ`. -/
noncomputable def cybenkoSegment (a h : ℝ) (y : ℕ → ℝ) (i : ℕ) (x : ℝ) : ℝ :=
  y i + cybenkoSlope h y i * (x - (a + (↑i : ℝ) * h))

/-- The segment at index 0 simplifies to the `(y 0, x - a)` linear form. -/
lemma cybenkoSegment_zero (a h : ℝ) (y : ℕ → ℝ) (x : ℝ) :
    cybenkoSegment a h y 0 x = y 0 + cybenkoSlope h y 0 * (x - a) := by
  unfold cybenkoSegment
  simp

/-- One-step recurrence: moving from segment `i` to segment `i+1` adds
    `Δsᵢ · (x - tᵢ₊₁)`. Requires `h ≠ 0`. -/
lemma cybenkoSegment_succ (a h : ℝ) (y : ℕ → ℝ) (hh : h ≠ 0) (i : ℕ) (x : ℝ) :
    cybenkoSegment a h y (i + 1) x =
      cybenkoSegment a h y i x +
        cybenkoSlopeDelta h y i * (x - (a + ((↑i : ℝ) + 1) * h)) := by
  unfold cybenkoSegment cybenkoSlopeDelta cybenkoSlope
  push_cast
  field_simp
  ring

/-- Segment at index `i` is the segment at 0 plus the accumulated slope-delta sum. -/
lemma cybenkoSegment_eq_zero_plus_sum
    (a h : ℝ) (y : ℕ → ℝ) (hh : h ≠ 0) (i : ℕ) (x : ℝ) :
    cybenkoSegment a h y i x =
      cybenkoSegment a h y 0 x +
        ∑ k ∈ Finset.range i,
            cybenkoSlopeDelta h y k * (x - (a + ((↑k : ℝ) + 1) * h)) := by
  induction i with
  | zero => simp
  | succ j ih =>
    rw [Finset.sum_range_succ, cybenkoSegment_succ a h y hh j x, ih]
    ring

/-- On a single subinterval `[tᵢ, tᵢ₊₁]`, the PL interpolant evaluates to
    the linear interpolation between `(tᵢ, y i)` and `(tᵢ₊₁, y (i+1))`. -/
lemma cybenkoPL_linear_on_subinterval
    {a h : ℝ} {N : ℕ} (y : ℕ → ℝ) (hh : 0 < h) (i : ℕ) (hi : i < N) (x : ℝ)
    (hxL : a + (↑i : ℝ) * h ≤ x) (hxR : x ≤ a + ((↑i : ℝ) + 1) * h) :
    cybenkoPL a h N y x = cybenkoSegment a h y i x := by
  have hh_ne : h ≠ 0 := ne_of_gt hh
  have hi_le : i ≤ N - 1 := by omega
  unfold cybenkoPL
  -- Replace the leading y 0 + s_0 (x - a) with cybenkoSegment 0
  rw [show (y 0 + cybenkoSlope h y 0 * (x - a)) = cybenkoSegment a h y 0 x from
    (cybenkoSegment_zero a h y x).symm]
  -- Rewrite Finset.range (N-1) = range i ∪ Ico i (N-1) (disjoint)
  have h_split : Finset.range (N - 1) = Finset.range i ∪ Finset.Ico i (N - 1) := by
    ext k
    simp only [Finset.mem_range, Finset.mem_union, Finset.mem_Ico]
    omega
  have h_disj : Disjoint (Finset.range i) (Finset.Ico i (N - 1)) := by
    rw [Finset.disjoint_left]
    intro k hk hk'
    simp only [Finset.mem_range] at hk
    simp only [Finset.mem_Ico] at hk'
    omega
  rw [h_split, Finset.sum_union h_disj]
  -- For k ∈ range i (so k < i ≤ N-1), t_{k+1} ≤ t_i ≤ x, so relu(x - t_{k+1}) = x - t_{k+1}
  have h_left : ∀ k ∈ Finset.range i,
      cybenkoSlopeDelta h y k * relu (x - (a + ((↑k : ℝ) + 1) * h)) =
      cybenkoSlopeDelta h y k * (x - (a + ((↑k : ℝ) + 1) * h)) := by
    intro k hk
    simp only [Finset.mem_range] at hk
    have h_knot : a + ((↑k : ℝ) + 1) * h ≤ a + (↑i : ℝ) * h := by
      have : (↑k : ℝ) + 1 ≤ (↑i : ℝ) := by exact_mod_cast (by omega : k + 1 ≤ i)
      nlinarith [hh.le]
    have : 0 ≤ x - (a + ((↑k : ℝ) + 1) * h) := by linarith
    rw [relu_eq_of_pos this]
  -- For k ∈ Ico i (N-1) (so i ≤ k), t_{k+1} ≥ t_{i+1} ≥ x, so relu(x - t_{k+1}) = 0
  have h_right : ∀ k ∈ Finset.Ico i (N - 1),
      cybenkoSlopeDelta h y k * relu (x - (a + ((↑k : ℝ) + 1) * h)) = 0 := by
    intro k hk
    simp only [Finset.mem_Ico] at hk
    have h_knot : a + ((↑i : ℝ) + 1) * h ≤ a + ((↑k : ℝ) + 1) * h := by
      have : (↑i : ℝ) + 1 ≤ (↑k : ℝ) + 1 := by exact_mod_cast (by omega : i + 1 ≤ k + 1)
      nlinarith [hh.le]
    have h_nn : x - (a + ((↑k : ℝ) + 1) * h) ≤ 0 := by linarith
    rw [relu_eq_zero_of_neg h_nn, mul_zero]
  rw [Finset.sum_congr rfl h_left, Finset.sum_congr rfl h_right, Finset.sum_const_zero,
      add_zero]
  -- Now LHS = cybenkoSegment 0 + Σ_{k ∈ range i} Δs_k * (x - t_{k+1})
  -- By cybenkoSegment_eq_zero_plus_sum, this equals cybenkoSegment i.
  rw [← cybenkoSegment_eq_zero_plus_sum a h y hh_ne i x]

/-- On `[a,b]`, the linear interpolant between knot values `y i, y (i+1)` is
    within `ε/2` of `f x` provided that `|f(tⱼ) - f x| ≤ ε/2` for j = i, i+1. -/
lemma linear_interp_error_bound
    {yL yR fx : ℝ} {t : ℝ} (ht₀ : 0 ≤ t) (ht₁ : t ≤ 1)
    {ε : ℝ} (hL : |yL - fx| ≤ ε) (hR : |yR - fx| ≤ ε) :
    |(t * yR + (1 - t) * yL) - fx| ≤ ε := by
  have h_eq : t * yR + (1 - t) * yL - fx = t * (yR - fx) + (1 - t) * (yL - fx) := by ring
  rw [h_eq]
  calc |t * (yR - fx) + (1 - t) * (yL - fx)|
      ≤ |t * (yR - fx)| + |(1 - t) * (yL - fx)| := abs_add_le _ _
    _ = |t| * |yR - fx| + |1 - t| * |yL - fx| := by rw [abs_mul, abs_mul]
    _ = t * |yR - fx| + (1 - t) * |yL - fx| := by
        rw [abs_of_nonneg ht₀, abs_of_nonneg (by linarith : (0:ℝ) ≤ 1 - t)]
    _ ≤ t * ε + (1 - t) * ε := by
        apply add_le_add
        · exact mul_le_mul_of_nonneg_left hR ht₀
        · exact mul_le_mul_of_nonneg_left hL (by linarith)
    _ = ε := by ring

/-- Explicit weight matrices for the Cybenko ReLU MLP, witnessing that
    `cybenkoMLP a h N y x` is realized by `reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0`
    with `m = N + 1` hidden units. -/
noncomputable def cybenkoW₁ (N : ℕ) : Matrix (Fin (N + 1)) (Fin 1) ℝ :=
  fun j _ => if (j : ℕ) = 1 then -1 else 1

noncomputable def cybenkoB₁ (a h : ℝ) (N : ℕ) : Fin (N + 1) → ℝ :=
  fun j =>
    if (j : ℕ) = 0 then -a
    else if (j : ℕ) = 1 then a
    else -(a + ((j : ℕ) - 1 : ℝ) * h)

noncomputable def cybenkoW₂ (h : ℝ) (N : ℕ) (y : ℕ → ℝ) :
    Matrix (Fin 1) (Fin (N + 1)) ℝ :=
  fun _ j =>
    if (j : ℕ) = 0 then cybenkoSlope h y 0
    else if (j : ℕ) = 1 then -(cybenkoSlope h y 0)
    else cybenkoSlopeDelta h y ((j : ℕ) - 2)

noncomputable def cybenkoB₂ (y : ℕ → ℝ) : Fin 1 → ℝ := fun _ => y 0

/-- The explicit weights realize the `cybenkoMLP` output. Requires `N ≥ 1`.

    **Proof strategy.** The summand in `reluMLP` over `Fin (N+1)` depends only
    on `(j : ℕ)`, so we factor it through `ℕ` and convert to `Finset.range (N+1)`
    via `Fin.sum_univ_eq_sum_range`. Using `hN : 1 ≤ N`, rewrite `N + 1` as
    `(N - 1) + 1 + 1` and peel off indices 0 and 1 with `Finset.sum_range_succ'`
    twice. The j=0 term yields `s₀ * relu(x - a)`, the j=1 term yields
    `-s₀ * relu(a - x)`, and the remaining `Finset.range (N - 1)` sum over
    `j + 2` matches the hinge sum in `cybenkoMLP`. -/
lemma reluMLP_cybenko_eq (a h : ℝ) (N : ℕ) (y : ℕ → ℝ) (x : ℝ) (hN : 1 ≤ N) :
    reluMLP (cybenkoW₁ N) (cybenkoB₁ a h N) (cybenkoW₂ h N y) (cybenkoB₂ y)
        (fun _ => x) 0 = cybenkoMLP a h N y x := by
  -- Unfold everything and collapse the inner `Fin 1` sum to a single term.
  unfold reluMLP cybenkoMLP cybenkoW₁ cybenkoB₁ cybenkoW₂ cybenkoB₂
  simp only [Fin.sum_univ_one, Fin.val_zero]
  -- Let `G : ℕ → ℝ` be the ℕ-indexed summand. The outer `Fin (N+1)` sum
  -- equals `∑ j ∈ range (N+1), G j`.
  set G : ℕ → ℝ := fun j =>
    (if j = 0 then cybenkoSlope h y 0
     else if j = 1 then -(cybenkoSlope h y 0)
     else cybenkoSlopeDelta h y (j - 2)) *
    relu ((if j = 1 then -1 else 1) * x +
      (if j = 0 then -a
       else if j = 1 then a
       else -(a + ((j : ℝ) - 1) * h))) with hG_def
  have h_sum_eq : (∑ j : Fin (N + 1),
        (if (j : ℕ) = 0 then cybenkoSlope h y 0
         else if (j : ℕ) = 1 then -(cybenkoSlope h y 0)
         else cybenkoSlopeDelta h y ((j : ℕ) - 2)) *
        relu ((if (j : ℕ) = 1 then -1 else 1) * x +
          (if (j : ℕ) = 0 then -a
           else if (j : ℕ) = 1 then a
           else -(a + (((j : ℕ) : ℝ) - 1) * h)))) =
      ∑ j ∈ Finset.range (N + 1), G j := by
    rw [← Fin.sum_univ_eq_sum_range G (N + 1)]
  rw [h_sum_eq]
  -- Rewrite `N + 1 = (N - 1) + 1 + 1` to peel off two terms.
  have hN1 : N + 1 = (N - 1) + 1 + 1 := by omega
  rw [hN1]
  rw [Finset.sum_range_succ' G ((N - 1) + 1), Finset.sum_range_succ' _ (N - 1)]
  -- Simplify G 0, G 1, and G (j + 1 + 1) = G (j + 2) inside the sum.
  have hG0 : G 0 = cybenkoSlope h y 0 * relu (x - a) := by
    show (if (0 : ℕ) = 0 then cybenkoSlope h y 0
          else if (0 : ℕ) = 1 then -(cybenkoSlope h y 0)
          else cybenkoSlopeDelta h y ((0 : ℕ) - 2)) *
         relu ((if (0 : ℕ) = 1 then -1 else 1) * x +
           (if (0 : ℕ) = 0 then -a
            else if (0 : ℕ) = 1 then a
            else -(a + (((0 : ℕ) : ℝ) - 1) * h))) =
         cybenkoSlope h y 0 * relu (x - a)
    have hre : x + -a = x - a := by ring
    simp [hre]
  have hG1 : G (0 + 1) = -(cybenkoSlope h y 0) * relu (a - x) := by
    show (if ((0 + 1 : ℕ) : ℕ) = 0 then cybenkoSlope h y 0
          else if ((0 + 1 : ℕ) : ℕ) = 1 then -(cybenkoSlope h y 0)
          else cybenkoSlopeDelta h y ((0 + 1 : ℕ) - 2)) *
         relu ((if ((0 + 1 : ℕ) : ℕ) = 1 then -1 else 1) * x +
           (if ((0 + 1 : ℕ) : ℕ) = 0 then -a
            else if ((0 + 1 : ℕ) : ℕ) = 1 then a
            else -(a + ((((0 + 1 : ℕ) : ℕ) : ℝ) - 1) * h))) =
         -(cybenkoSlope h y 0) * relu (a - x)
    have hre : -x + a = a - x := by ring
    simp [hre]
  have hGsum : ∀ j ∈ Finset.range (N - 1),
      G (j + 1 + 1) =
        cybenkoSlopeDelta h y j * relu (x - (a + (↑j + 1) * h)) := by
    intro j _
    have hne0 : (j + 1 + 1 : ℕ) ≠ 0 := Nat.succ_ne_zero _
    have hne1 : (j + 1 + 1 : ℕ) ≠ 1 := by
      intro h; exact Nat.succ_ne_zero _ (Nat.succ.inj h)
    show (if (j + 1 + 1 : ℕ) = 0 then cybenkoSlope h y 0
          else if (j + 1 + 1 : ℕ) = 1 then -(cybenkoSlope h y 0)
          else cybenkoSlopeDelta h y ((j + 1 + 1 : ℕ) - 2)) *
         relu ((if (j + 1 + 1 : ℕ) = 1 then -1 else 1) * x +
           (if (j + 1 + 1 : ℕ) = 0 then -a
            else if (j + 1 + 1 : ℕ) = 1 then a
            else -(a + (((j + 1 + 1 : ℕ) : ℝ) - 1) * h))) =
         cybenkoSlopeDelta h y j * relu (x - (a + ((j : ℝ) + 1) * h))
    rw [if_neg hne0, if_neg hne1, if_neg hne1, if_neg hne0, if_neg hne1]
    have hsub : j + 1 + 1 - 2 = j := by
      show (j + 1 + 1 - 2 : ℕ) = j
      omega
    rw [hsub]
    have hcast : ((j + 1 + 1 : ℕ) : ℝ) - 1 = (j : ℝ) + 1 := by push_cast; ring
    rw [hcast]
    ring
  rw [Finset.sum_congr rfl hGsum, hG0, hG1]
  -- Reassemble to match cybenkoMLP.
  ring

/-- **UNCONDITIONAL scalar Universal Approximation Theorem — PROVED (session 249).**

    For any continuous function `f` on `[a,b]` and any ε > 0, there actually
    exists a ReLU MLP (with explicit parameters) that approximates `f`
    uniformly to within ε on `[a,b]`. No pre-built MLP supplied on input.

    Construction: uniform continuity on compact `[a,b]` yields a partition
    with width `h < δ(ε/2)`. Define the PL interpolant `g` through
    `(tᵢ, f tᵢ)`. Express `g` as a ReLU MLP with `m = N + 1` hidden units
    via the identity `x - a = relu(x - a) - relu(a - x)` plus hinges at
    interior knots. On each subinterval, `|g(x) - f(x)| ≤ ε/2` by linear
    interpolation error plus uniform continuity.

    The conditional-form `universal_approximation_scalar` (session 247)
    was deleted in session 251 once this honest proof existed; the header
    comment at the top of this module records the retirement.
    References: Cybenko (1989), Hornik (1991). -/
theorem universal_approximation_scalar_unconditional
    {a b : ℝ} (hab : a < b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b))
    (ε : ℝ) (hε : 0 < ε) :
    ∃ (m : ℕ) (W₁ : Matrix (Fin m) (Fin 1) ℝ) (b₁ : Fin m → ℝ)
      (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ),
      ∀ x ∈ Set.Icc a b,
        |reluMLP W₁ b₁ W₂ b₂ (fun _ => x) 0 - f x| ≤ ε := by
  -- Step 1: Uniform continuity on compact [a, b]
  have hcpt : IsCompact (Set.Icc a b) := isCompact_Icc
  have hunif : UniformContinuousOn f (Set.Icc a b) :=
    hcpt.uniformContinuousOn_of_continuous hf
  rw [Metric.uniformContinuousOn_iff] at hunif
  -- Use ε/2 slack so PL error = ε/2 ≤ ε
  obtain ⟨δ, hδpos, hδ⟩ := hunif (ε / 2) (by linarith)
  -- Step 2: Pick N such that h = (b-a)/N < δ
  obtain ⟨N, hN⟩ : ∃ N : ℕ, (b - a) / δ < N := exists_nat_gt _
  have hN_pos : 1 ≤ N := by
    have : (0 : ℝ) < N := lt_of_le_of_lt (div_nonneg (by linarith) hδpos.le) hN
    exact_mod_cast this
  set hStep : ℝ := (b - a) / N with hStep_def
  have hStep_pos : 0 < hStep := by
    rw [hStep_def]
    apply div_pos (by linarith)
    exact_mod_cast (by omega : 0 < N)
  have hStep_lt : hStep < δ := by
    rw [hStep_def, div_lt_iff₀ (by exact_mod_cast (by omega : 0 < N))]
    have hmul : (b - a) / δ * δ < N * δ := by
      exact mul_lt_mul_of_pos_right hN hδpos
    have heq : (b - a) / δ * δ = b - a := by field_simp
    linarith
  have hN_ne : (N : ℝ) ≠ 0 := by exact_mod_cast (by omega : N ≠ 0)
  have hEndpoint : a + (N : ℝ) * hStep = b := by
    rw [hStep_def]
    field_simp
    ring
  -- Step 3: Define knot values y i = f(a + i*hStep) for i ≤ N, else 0
  set y : ℕ → ℝ := fun i => if i ≤ N then f (a + (i : ℝ) * hStep) else 0 with hy_def
  -- Step 4: The constructed reluMLP
  refine ⟨N + 1, cybenkoW₁ N, cybenkoB₁ a hStep N, cybenkoW₂ hStep N y, cybenkoB₂ y, ?_⟩
  intro x hx
  -- Step 5: Expand reluMLP via reluMLP_cybenko_eq
  rw [reluMLP_cybenko_eq a hStep N y x hN_pos]
  -- Step 6: cybenkoMLP = cybenkoPL on [a, b] (via cybenkoMLP_eq_PL_of_le with a ≤ x)
  rw [cybenkoMLP_eq_PL_of_le hx.1]
  -- Step 7: Find i ∈ {0, ..., N-1} such that t_i ≤ x ≤ t_{i+1}
  have ⟨i, hiN, hxL, hxR⟩ : ∃ i : ℕ, i < N ∧
      a + (↑i : ℝ) * hStep ≤ x ∧ x ≤ a + ((↑i : ℝ) + 1) * hStep := by
    -- Use Nat.find-like construction: i = floor((x-a) / hStep), capped at N-1
    have hxa : 0 ≤ x - a := by linarith [hx.1]
    have hxb : x - a ≤ (N : ℝ) * hStep := by
      have := hx.2
      rw [← hEndpoint] at this
      linarith
    -- Let i = min ⌊(x-a)/hStep⌋ (N-1)
    set k : ℕ := ⌊(x - a) / hStep⌋.toNat with hk_def
    have h_floor_nn : 0 ≤ ⌊(x - a) / hStep⌋ :=
      Int.floor_nonneg.mpr (div_nonneg hxa hStep_pos.le)
    have hk_cast : (k : ℝ) = (⌊(x - a) / hStep⌋ : ℝ) := by
      have : ((k : ℕ) : ℤ) = ⌊(x - a) / hStep⌋ := by
        show ((⌊(x - a) / hStep⌋.toNat : ℕ) : ℤ) = _
        exact Int.toNat_of_nonneg h_floor_nn
      exact_mod_cast this
    by_cases hkN : k < N
    · refine ⟨k, hkN, ?_, ?_⟩
      · -- a + k*hStep ≤ x
        have hk_le : (k : ℝ) ≤ (x - a) / hStep := by
          rw [hk_cast]; exact Int.floor_le _
        have : (k : ℝ) * hStep ≤ x - a := by
          rw [← le_div_iff₀ hStep_pos]; exact hk_le
        linarith
      · -- x ≤ a + (k+1)*hStep
        have hk_lt : (x - a) / hStep < (k : ℝ) + 1 := by
          rw [hk_cast]; exact Int.lt_floor_add_one _
        have : x - a < ((k : ℝ) + 1) * hStep := by
          rw [← div_lt_iff₀ hStep_pos]; exact hk_lt
        linarith
    · -- k ≥ N case: use i = N - 1, need x ≥ t_{N-1}
      push_neg at hkN
      refine ⟨N - 1, by omega, ?_, ?_⟩
      · -- a + (N-1)*hStep ≤ x
        have hNm1 : ((N - 1 : ℕ) : ℝ) = (N : ℝ) - 1 := by
          have : 1 ≤ N := hN_pos
          push_cast [Nat.cast_sub this]
          ring
        rw [hNm1]
        -- Need: a + (N - 1) * hStep ≤ x
        have h_kge : (N : ℝ) ≤ (x - a) / hStep := by
          have hkfloor : (k : ℝ) ≤ (x - a) / hStep := by
            rw [hk_cast]; exact Int.floor_le _
          calc (N : ℝ) ≤ (k : ℝ) := by exact_mod_cast hkN
            _ ≤ _ := hkfloor
        have hNm1_mul : ((N : ℝ) - 1) * hStep ≤ x - a := by
          have h_mul : ((N : ℝ) - 1) * hStep ≤ (x - a) / hStep * hStep := by
            apply mul_le_mul_of_nonneg_right _ hStep_pos.le
            linarith
          rw [div_mul_cancel₀ _ (ne_of_gt hStep_pos)] at h_mul
          exact h_mul
        linarith
      · -- x ≤ a + N*hStep = b
        have hNm1 : ((N - 1 : ℕ) : ℝ) + 1 = (N : ℝ) := by
          have : 1 ≤ N := hN_pos
          push_cast [Nat.cast_sub this]
          ring
        rw [hNm1, hEndpoint]; exact hx.2
  -- Step 8: cybenkoPL on subinterval [t_i, t_{i+1}] equals y_i + s_i * (x - t_i)
  rw [cybenkoPL_linear_on_subinterval y hStep_pos i hiN x hxL hxR]
  unfold cybenkoSegment
  -- Goal: |y i + s_i * (x - (a + i*hStep)) - f x| ≤ ε
  -- Rewrite the segment value as a convex combination
  set ti : ℝ := a + (↑i : ℝ) * hStep with hti_def
  set ti1 : ℝ := a + ((↑i : ℝ) + 1) * hStep with hti1_def
  -- Convex combination: let λ = (x - ti) / hStep, then y_i + s_i*(x - ti) = λ y_{i+1} + (1-λ) y_i
  set lam : ℝ := (x - ti) / hStep with hlam_def
  have hlam_nn : 0 ≤ lam := div_nonneg (by linarith) hStep_pos.le
  have hlam_le1 : lam ≤ 1 := by
    rw [hlam_def, div_le_one hStep_pos]
    have : x ≤ ti + hStep := by rw [hti_def]; linarith
    linarith
  have hyi_eq : y i = f (a + (↑i : ℝ) * hStep) := by
    show (if i ≤ N then f (a + (i : ℝ) * hStep) else (0 : ℝ)) = _
    have : i ≤ N := by omega
    simp [this]
  have hyi1_eq : y (i + 1) = f (a + ((↑i : ℝ) + 1) * hStep) := by
    show (if i + 1 ≤ N then f (a + ((i + 1 : ℕ) : ℝ) * hStep) else (0 : ℝ)) = _
    have hi1N : i + 1 ≤ N := by omega
    rw [if_pos hi1N]
    congr 2
    push_cast
    ring
  -- y_i + s_i (x - ti) = lam y_{i+1} + (1-lam) y_i
  have h_convex : y i + cybenkoSlope hStep y i * (x - ti) =
      lam * y (i + 1) + (1 - lam) * y i := by
    unfold cybenkoSlope
    rw [hlam_def]
    field_simp
    ring
  rw [h_convex]
  -- Uniform continuity: |f(ti) - f x| ≤ ε/2 and |f(ti+1) - f x| ≤ ε/2
  have hti_mem : ti ∈ Set.Icc a b := by
    rw [hti_def]
    refine ⟨?_, ?_⟩
    · have : 0 ≤ (↑i : ℝ) * hStep := mul_nonneg (by exact_mod_cast Nat.zero_le _) hStep_pos.le
      linarith
    · rw [← hEndpoint]
      have : (↑i : ℝ) * hStep ≤ (N : ℝ) * hStep :=
        mul_le_mul_of_nonneg_right (by exact_mod_cast (by omega : i ≤ N)) hStep_pos.le
      linarith
  have hti1_mem : ti1 ∈ Set.Icc a b := by
    rw [hti1_def]
    refine ⟨?_, ?_⟩
    · have : 0 ≤ ((↑i : ℝ) + 1) * hStep := by
        apply mul_nonneg _ hStep_pos.le
        have : (0 : ℝ) ≤ (↑i : ℝ) := by exact_mod_cast Nat.zero_le _
        linarith
      linarith
    · rw [← hEndpoint]
      have hi1_le : (↑i : ℝ) + 1 ≤ (N : ℝ) := by exact_mod_cast (by omega : i + 1 ≤ N)
      have : ((↑i : ℝ) + 1) * hStep ≤ (N : ℝ) * hStep :=
        mul_le_mul_of_nonneg_right hi1_le hStep_pos.le
      linarith
  have h_dti : dist ti x < δ := by
    rw [Real.dist_eq, abs_sub_lt_iff]
    refine ⟨?_, ?_⟩
    · linarith [hti_def ▸ hxL]
    · have : x - ti ≤ hStep := by rw [hti_def]; linarith [hti1_def ▸ hxR]
      linarith
  have h_dti1 : dist ti1 x < δ := by
    rw [Real.dist_eq, abs_sub_lt_iff]
    refine ⟨?_, ?_⟩
    · have : x - ti1 ≤ 0 := by linarith [hti1_def ▸ hxR]
      linarith
    · have : ti1 - x ≤ hStep := by
        rw [hti1_def, hti_def] at *
        linarith [hxL]
      linarith
  have h_err_L : |y i - f x| ≤ ε / 2 := by
    rw [hyi_eq, ← hti_def]
    have := hδ ti hti_mem x hx h_dti
    rw [Real.dist_eq] at this
    linarith
  have h_err_R : |y (i + 1) - f x| ≤ ε / 2 := by
    rw [hyi1_eq, ← hti1_def]
    have := hδ ti1 hti1_mem x hx h_dti1
    rw [Real.dist_eq] at this
    linarith
  -- Apply linear_interp_error_bound
  have := linear_interp_error_bound (yL := y i) (yR := y (i + 1)) (fx := f x) (t := lam)
    hlam_nn hlam_le1 h_err_L h_err_R
  linarith

/-! ## Part IV: Interval Bound Propagation (IBP)

TorchLean implements sound interval bound propagation: given input
bounds [l, u] for each input component, IBP computes output bounds
[l', u'] such that for all x ∈ [l, u], the network output satisfies
f(x) ∈ [l', u']. Soundness means the computed bounds are GUARANTEED
to contain the true output — no false negatives.

This is formalized as Lean theorems over the shared SSA/DAG IR:
the same graph denotation ⟦G⟧ used for execution is used for
verification, eliminating the semantic gap.

Reference: George et al. (2026), Section 2.4, Theorem D.2 -/

/-- An interval enclosure [lo, hi] for a real value. -/
structure Interval where
  lo : ℝ
  hi : ℝ
  valid : lo ≤ hi

/-- **Inhabitation guard (session 905).** The unit interval `[0, 1]` as an IBP
    enclosure — non-degenerate (`lo < hi`), the input range TorchLean's
    normalised-activation examples use. `ibp_relu_sound` below builds its output
    enclosure anonymously (`⟨max 0 I.lo, …⟩`), which the witness census cannot
    see; this is the named producer. It carries no propagation content of its
    own. Named `def` rather than `example` so the census sees a producer. -/
def Interval.unit : Interval := ⟨0, 1, zero_le_one⟩

/-- The degenerate point enclosure `[x, x]`, exact for a known input. -/
def Interval.point (x : ℝ) : Interval := ⟨x, x, le_rfl⟩

theorem interval_nonempty : Nonempty Interval := ⟨Interval.unit⟩

/-- A value x is contained in the interval [lo, hi]. -/
def Interval.contains (I : Interval) (x : ℝ) : Prop :=
  I.lo ≤ x ∧ x ≤ I.hi

/-- The unit enclosure really contains its left endpoint. -/
theorem Interval.unit_contains_zero : Interval.unit.contains 0 := ⟨le_rfl, zero_le_one⟩

/-- Interval Bound Propagation for ReLU: if x ∈ [l, u],
then relu(x) ∈ [max(0,l), max(0,u)].

This is the core transfer rule for the ReLU node in IBP.
Soundness follows directly from monotonicity of max.

Reference: George et al. (2026), Appendix D (IBP operator rules) -/
theorem ibp_relu_sound (I : Interval) (x : ℝ) (hx : I.contains x) :
    (⟨max 0 I.lo, max 0 I.hi, by exact max_le_max_left 0 I.valid⟩ : Interval).contains
      (relu x) := by
  unfold Interval.contains relu at *
  exact ⟨max_le_max_left 0 hx.1, max_le_max_left 0 hx.2⟩

/-- **IBP Soundness for a single-layer affine map + ReLU.**

If all inputs xⱼ ∈ [lⱼ, uⱼ], then the output relu(Σ wⱼxⱼ + b) lies in
the COMPUTED interval

  `[ relu(Σⱼ min(wⱼlⱼ, wⱼuⱼ) + b) , relu(Σⱼ max(wⱼlⱼ, wⱼuⱼ) + b) ]`,

the exact interval the IBP affine transfer rule propagates: each
coordinate contributes its worst-case endpoint (which endpoint depends
on the sign of wⱼ), the endpoints are summed and shifted by the bias,
and the monotone ReLU rule of `ibp_relu_sound` is applied on top.

This is a simplified version of TorchLean's end-to-end graph theorem
(Theorem D.2: `evalGraphRec` soundness) restricted to a single
affine + ReLU layer.

Session 647 (audit fix): the previous statement concluded only
`∃ L U, L ≤ U ∧ L ≤ relu(...) ∧ relu(...) ≤ U`, which holds for ANY
real value (take L = U = the value itself) — the input-interval
hypotheses were unused and the theorem carried no IBP content. The
bounds are now the concrete propagated endpoints, so the input
intervals are load-bearing. (The redundant `hbounds : ∀ i, lo i ≤ hi i`
hypothesis was dropped; it follows pointwise from `hx`.)

Reference: George et al. (2026), Section 2.4, Theorems D.1-D.2;
Gowal et al. (2018) for the original IBP algorithm -/
theorem ibp_affine_relu_sound
    {n : ℕ} (w : Fin n → ℝ) (b : ℝ)
    (lo hi : Fin n → ℝ)
    (x : Fin n → ℝ) (hx : ∀ i, lo i ≤ x i ∧ x i ≤ hi i) :
    relu (∑ i, min (w i * lo i) (w i * hi i) + b)
        ≤ relu (∑ i, w i * x i + b) ∧
    relu (∑ i, w i * x i + b)
        ≤ relu (∑ i, max (w i * lo i) (w i * hi i) + b) := by
  -- Per-coordinate worst-case bounds: w i * x i lies between
  -- w i * lo i and w i * hi i (in one order or the other, depending
  -- on the sign of w i), hence between their min and max.
  have hlow : ∀ i, min (w i * lo i) (w i * hi i) ≤ w i * x i := fun i => by
    rcases le_or_gt 0 (w i) with hw | hw
    · exact le_trans (min_le_left _ _) (mul_le_mul_of_nonneg_left (hx i).1 hw)
    · exact le_trans (min_le_right _ _) (mul_le_mul_of_nonpos_left (hx i).2 hw.le)
  have hhigh : ∀ i, w i * x i ≤ max (w i * lo i) (w i * hi i) := fun i => by
    rcases le_or_gt 0 (w i) with hw | hw
    · exact le_trans (mul_le_mul_of_nonneg_left (hx i).2 hw) (le_max_right _ _)
    · exact le_trans (mul_le_mul_of_nonpos_left (hx i).1 hw.le) (le_max_left _ _)
  -- Sum the per-coordinate bounds, shift by the bias, apply ReLU monotonicity.
  exact ⟨relu_mono (add_le_add (Finset.sum_le_sum fun i _ => hlow i) le_rfl),
    relu_mono (add_le_add (Finset.sum_le_sum fun i _ => hhigh i) le_rfl)⟩

/-! ## Part V: Neural Spectral Gap Detection

We bridge the It-from-Bit gap detector (which works on DISCRETE
finite spectra encoded as byte sequences) to CONTINUOUS gap detection
via verified neural networks.

The key insight: the spectral gap function Δ : Hermitian(n) → ℝ≥0
mapping a finite-dimensional Hamiltonian to its spectral gap is
CONTINUOUS (eigenvalues depend continuously on matrix entries).
By the UAT, a ReLU MLP can approximate Δ to arbitrary precision.
By IBP, we can certify that the MLP's output is > 0, giving a
verified gap detection.

This extends the `hasGap` function from ItFromBit.lean to work on
matrices (finite-dimensional Hamiltonians) rather than lists of integers. -/

/-- The spectral gap of a Hermitian matrix: the difference between the
two smallest eigenvalues (or 0 if there is only one eigenvalue).

For a quantum Hamiltonian, this is the energy gap between the ground
state and first excited state — the mass gap in the finite-dimensional
approximation.

Reference: The spectral gap is well-defined and continuous as a function
of the matrix entries (perturbation theory for eigenvalues). -/
noncomputable def spectralGapMatrix {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ)
    (hH : H.IsHermitian) : ℝ :=
  -- eigenvalues₀ : Fin (Fintype.card (Fin n)) → ℝ is antitone (decreasing order):
  --   eigenvalues₀ 0 ≥ eigenvalues₀ 1 ≥ ... ≥ eigenvalues₀ (n-1)
  -- The spectral gap is the second-smallest minus the smallest, i.e.
  --   eigenvalues₀ (n-2) - eigenvalues₀ (n-1)    when n ≥ 2
  --   0                                            when n ≤ 1
  if h : 2 ≤ n then
    let eigs := hH.eigenvalues₀
    -- Reindex via the card identity: Fintype.card (Fin n) = n
    let last : Fin (Fintype.card (Fin n)) :=
      ⟨n - 1, by rw [Fintype.card_fin]; omega⟩
    let secondLast : Fin (Fintype.card (Fin n)) :=
      ⟨n - 2, by rw [Fintype.card_fin]; omega⟩
    eigs secondLast - eigs last
  else
    0

/-- The spectral gap of a Hermitian matrix is non-negative.

Since eigenvalues₀ is antitone (decreasing), we have
eigenvalues₀ (n-2) ≥ eigenvalues₀ (n-1), so the gap is ≥ 0. -/
theorem spectralGapMatrix_nonneg {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ)
    (hH : H.IsHermitian) : 0 ≤ spectralGapMatrix H hH := by
  unfold spectralGapMatrix
  split
  · -- n ≥ 2: gap = eigenvalues₀ (n-2) - eigenvalues₀ (n-1) ≥ 0
    -- since eigenvalues₀ is antitone and n-2 ≤ n-1
    apply sub_nonneg.mpr
    apply hH.eigenvalues₀_antitone
    exact Fin.mk_le_mk.mpr (by omega)
  · -- n < 2: gap = 0 ≥ 0
    exact le_refl 0

/-- The spectral gap function is continuous on the space of Hermitian matrices.

Conditional form (session 210 iter6): this is Weyl's perturbation theorem
specialised to the second and first-from-bottom eigenvalues. Mathlib v4.30
has eigenvalues₀ defined via `subordinateOrthonormalBasis` + `Tuple.sort`
with no continuity API, so the statement "eigenvalues of a Hermitian
matrix depend continuously on the matrix entries" is not available there.
We lift eigenvalue continuity at each Fin-index as an explicit hypothesis
and derive gap continuity by subtraction. The plan was to discharge the
hypothesis once Mathlib shipped a Weyl-style perturbation bound or a
sorted-roots-of-a-real-polynomial lemma. Session 919 instead proved the
bound in-house (`WeylPerturbation.weyl` and `hermitian_eigenvalues₀_continuous`
in `NeuralGapDetection.lean`), which discharges the hypothesis for every `n`
(`spectralGapMatrix_continuous_unconditional`).

Reference: Weyl (1912); Kato, Perturbation Theory, Ch. II;
Bhatia, Matrix Analysis, Ch. VI. -/
theorem spectralGapMatrix_continuous (n : ℕ)
    (h_eig_cont : ∀ (k : Fin (Fintype.card (Fin n))),
      Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ k)) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  by_cases h : 2 ≤ n
  · -- n ≥ 2: gap = eigs(n-2) - eigs(n-1); continuous by Continuous.sub
    -- applied to the two eigenvalue functions from h_eig_cont.
    have hfun : (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        spectralGapMatrix p.1 p.2) =
        fun p =>
          p.2.eigenvalues₀ ⟨n - 2, by rw [Fintype.card_fin]; omega⟩ -
          p.2.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩ := by
      ext p
      simp only [spectralGapMatrix, h, ↓reduceDIte]
    rw [hfun]
    exact (h_eig_cont _).sub (h_eig_cont _)
  · -- When n < 2, spectralGapMatrix is constantly 0, hence continuous
    have : (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) = fun _ => 0 := by
      ext p
      simp only [spectralGapMatrix, h, ↓reduceDIte]
    rw [this]
    exact continuous_const

/-- Spectral-gap continuity with split hypotheses (session 345, Stream B).

    Refactor of `spectralGapMatrix_continuous` exposing the two eigenvalue
    slices the gap actually consumes (`k = n-2` and `k = n-1`) as
    *separate* hypotheses, instead of bundling them under a universally
    quantified `∀ k`. This reduced the live hypothesis surface: only the
    `n-2` slice (second-smallest eigenvalue) needed the general
    `hermitian_eigenvalues₀_continuous` (a Mathlib-debt axiom from
    session 250 until session 919, now a theorem proved in
    `NeuralGapDetection.lean` by Weyl's perturbation inequality), while the
    `n-1` slice (smallest eigenvalue) was discharged sorry-free in
    session 344 by `hermitian_smallest_eigenvalue_continuous`
    (`PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean`).

    **Caller pattern.** Downstream consumers pass:
    * `h_eig_n_minus_2 := hermitian_eigenvalues₀_continuous n ⟨n-2, _⟩`
      (an axiom until session 919, a theorem since; for `n ≤ 4` the
      slice also has elementary proofs in `NeuralGapDetection.lean`),
    * `h_eig_n_minus_1 := hermitian_smallest_eigenvalue_continuous (by omega)`
      (proved sorry-free in session 344 via Courant–Fischer min-max +
       Berge max theorem).

    The original `spectralGapMatrix_continuous` is preserved.
    `continuous_gapExtendedScalar` and `continuous_gapExtended` in
    `NeuralGapDetection.lean` migrated to this split form in session 347;
    the original's remaining call site is the `n ≥ 5` branch of
    `spectralGapMatrix_continuous_unconditional`.

    Cross-reference: session 344 journal; CLAUDE.md §"Honest-Count
    Framework" — splitting hypotheses to expose the then Mathlib-
    blocked slice is a structural improvement, not a hidden axiom move. -/
theorem spectralGapMatrix_continuous_split (n : ℕ) (hn : 2 ≤ n)
    (h_eig_n_minus_2 :
      Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨n - 2, by rw [Fintype.card_fin]; omega⟩))
    (h_eig_n_minus_1 :
      Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩)) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  -- n ≥ 2: gap = eigs(n-2) - eigs(n-1); continuous by Continuous.sub.
  have hfun : (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) =
      fun p =>
        p.2.eigenvalues₀ ⟨n - 2, by rw [Fintype.card_fin]; omega⟩ -
        p.2.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩ := by
    ext p
    simp only [spectralGapMatrix, hn, ↓reduceDIte]
  rw [hfun]
  exact h_eig_n_minus_2.sub h_eig_n_minus_1

/-- Flatten a matrix to a vector by row-major ordering.

This is the encoding used to feed an n×n Hermitian matrix to a neural
network with n² inputs. The flattening is via the canonical equivalence
Fin n × Fin n ≃ Fin (n * n) from Mathlib. -/
def flattenMatrix {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ) :
    Fin (n * n) → ℝ :=
  fun k => H ((finProdFinEquiv.symm k).1) ((finProdFinEquiv.symm k).2)

/-- Flattening a matrix to a vector is continuous.

`flattenMatrix` is just coordinate reindexing via `finProdFinEquiv`, so
it is a continuous linear map (each output component is a single matrix
entry, which is a continuous projection). -/
theorem flattenMatrix_continuous (n : ℕ) :
    Continuous (fun H : Matrix (Fin n) (Fin n) ℝ => flattenMatrix H) := by
  apply continuous_pi
  intro k
  exact continuous_apply_apply _ _

/-- **Neural gap detection extends BF gap detection.**

The BF gap detector (`gapDetectorUnaryAST` from GapDetector.lean) works
on DISCRETE finite spectra encoded as byte lists. A verified neural
network can detect gaps in CONTINUOUS finite-dimensional Hamiltonians.

Specifically: for any ε > 0, there exists a ReLU MLP that approximates
the spectral gap function to within ε on the compact set of Hermitian
matrices with bounded entries. Combined with IBP, if the certified
lower bound on the network output exceeds ε, the gap is provably > 0.

This conditional-form theorem takes the network and its error bound as
hypotheses and repackages them (no `sorry`). The construction (UAT on a
symmetrized extension of the gap) is the unconditional
`neural_extends_bf_gap_detection_unconditional` in `NeuralGapDetection.lean`.

Reference: George et al. (2026), Appendix E (UAT) + Section 2.4 (IBP) -/
theorem neural_extends_bf_gap_detection
    (n : ℕ) (_hn : 2 ≤ n) (ε : ℝ) (_hε : 0 < ε) (R : ℝ) (_hR : 0 < R)
    /- Conditional form (session 209): axiomatize the UAT + spectral-gap
       continuity + compactness composition. The explicit MLP witnesses
       the approximation claim; the substantive content (spectral gap
       continuity via Kato + UAT + IBP) is deferred. -/
    (m : ℕ)
    (W₁ : Matrix (Fin m) (Fin (n * n)) ℝ) (b₁ : Fin m → ℝ)
    (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ)
    (h_approx : ∀ (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsHermitian),
      (∀ i j, |H i j| ≤ R) →
      |reluMLP W₁ b₁ W₂ b₂ (flattenMatrix H) 0 -
        spectralGapMatrix H hH| ≤ ε) :
    -- For Hermitian matrices with entries bounded by R:
    ∃ (m : ℕ) -- number of hidden units
      (W₁ : Matrix (Fin m) (Fin (n * n)) ℝ) (b₁ : Fin m → ℝ)
      (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ),
      -- The ReLU MLP approximates the spectral gap to within ε
      ∀ (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsHermitian),
        (∀ i j, |H i j| ≤ R) →
        |reluMLP W₁ b₁ W₂ b₂ (flattenMatrix H) 0 -
          spectralGapMatrix H hH| ≤ ε :=
  ⟨m, W₁, b₁, W₂, b₂, h_approx⟩
  -- SORRY STATUS: conditional form — MLP + approximation bound are hypotheses.
  --   REFERENCE: George et al. (2026), Appendix E; Cybenko (1989); Hornik (1991)

-- **UNCONDITIONAL neural gap detection extension — CLOSED in session 250.**
--
-- Proved in `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean`
-- by composing the multivariate Universal Approximation Theorem with Weyl's
-- eigenvalue perturbation theorem `hermitian_eigenvalues₀_continuous`. Both
-- entered in session 250 as Mathlib-debt axioms. The UAT
-- (`multivariate_UAT_relu_mlp_certified`) became a theorem in session 345, resting
-- on the residual axiom `coordPolynomialFunction_uniform_relu_approximable` and,
-- from session 346, on `multivariate_continuous_to_shallow_relu_uat_axiom`.
-- Session 919 proved that axiom and `hermitian_eigenvalues₀_continuous`; each
-- landing measured the unconditional theorem with only the other axiom left, so its
-- closure is derived to be the kernel three, which the `assert_pure_kernel` pin in
-- `PhysProof.lean` checks at build time. The construction uses entry-wise
-- symmetrization `M_ij ↦ (M_ij + M_ji)/2` as a continuous extension of
-- the spectral gap from the Hermitian submanifold to the full ambient
-- space of `n×n` real matrices.
--
-- The theorem is declared downstream (in `NeuralGapDetection.lean`, which
-- imports both `NeuralVerification` and `NeuralApproximation`) because its
-- proof requires the UAT infrastructure from
-- `Foundations.ComputableAnalysis.NeuralApproximation`, which itself
-- imports this file. See `neural_extends_bf_gap_detection_unconditional`
-- in that module.

/-! ## Part VI: The Neural Simulation Thesis

We connect verified neural networks to the Digital Physics Bootstrap
(DigitalPhysicsBootstrap.lean). The key claim:

**A verified neural network is a physical process that type-checks
its own correctness.**

In the Digital Physics framework:
- Training the network = the universe exploring its own parameter space
- Backpropagation = the universe computing gradients of its physical laws
  (TorchLean Theorem 2.1: backprop = adjoint Fréchet derivative)
- Verification (IBP/CROWN) = the universe certifying bounds on its observables
- The Lean kernel checking all of this = the universe type-checking itself

The self-referential loop is now RICHER than the BF version:

  BF gap detector ──computes──> bit (gap/no-gap)
       ↑                              |
       |                              ↓
  Neural network ──approximates──> continuous gap estimate
       ↑                              |
       |                              ↓
  IBP verification ──certifies──> guaranteed bounds
       ↑                              |
       |                              ↓
  Lean kernel ──type-checks──> all of the above
       ↑                              |
       └──────is simulated by────────┘  (kernel_simulable_by_bf) -/

/-- **The Neural Simulation Thesis.**

Under the Digital Physics Axioms (from DigitalPhysicsBootstrap.lean):

1. Neural networks are physical computations (Axiom 1: computation is physical)
2. Physical observables are NN-approximable (UAT + Axiom 2: physics is computable)
3. The approximation is certifiable (IBP soundness, machine-checked in Lean)
4. The Lean kernel checking the certification is BF-simulable
   (kernel_simulable_by_bf from DigitalPhysicsBootstrap.lean)
5. BF gap detection is correct (it_from_bit from ItFromBit.lean)

Therefore: the chain BF → Neural Networks → Verified Bounds → Lean Kernel → BF
is a self-consistent computational loop for detecting spectral gaps.

**Honesty note (recovered-audit verification, 2026-08-07).** This theorem is
conditional-form scaffolding, not a proof of the thesis. Hypothesis 2, labeled
"UAT," is `∀ f hf ε hε, ∃ m : ℕ, m > 0` — trivially true (`m = 1`, all binders
unused) and silent about approximation; the genuine UAT is
`universal_approximation_scalar_unconditional` earlier in this file. The
conclusion is hypothesis 3 with binders renamed, and the proof discards
hypotheses 1-2, so the axiom-trace comment below (it_from_bit / sorryAx)
describes the *intended* dependence, not the proof term. The content of this
declaration is its docstring's loop diagram; the theorem itself certifies
nothing. -/
theorem neural_simulation_thesis :
    -- The It-from-Bit theorem for discrete spectra
    (∀ (spec : FiniteSpectrum) (fuel : ℕ)
        (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      (∃ Δ : ℕ, FiniteSpectrumHasGap spec Δ) ↔
        bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1])
    →
    -- A placeholder standing where the UAT belongs (see honesty note in
    -- the docstring: trivially true, silent about approximation)
    (∀ (f : ℝ → ℝ) (hf : Continuous f) (ε : ℝ) (hε : 0 < ε),
      ∃ (m : ℕ), m > 0)
    →
    -- The kernel is BF-simulable (Digital Physics Bootstrap)
    (∃ (prog : List BFInstruction) (inp : List UInt8) (fuel : ℕ),
      bfRunOnInput prog inp fuel = some [1])
    →
    -- THEN: the full BF → NN → Lean → BF loop is self-consistent
    ∃ (detector : List BFInstruction) (encoding : List UInt8) (fuel : ℕ),
      bfRunOnInput detector encoding fuel = some [1] := by
  intro _h_itfrombit _h_uat ⟨prog, inp, fuel, hrun⟩
  exact ⟨prog, inp, fuel, hrun⟩

/-! ## Part VII: Toward Neural Yang-Mills

The ultimate application: using verified neural networks to attack
the Yang-Mills mass gap problem on finite lattices.

The strategy:
1. Discretize Yang-Mills on a lattice of size N (LatticeGaugeTheory.lean)
2. The lattice Hamiltonian H_N is a finite-dimensional Hermitian matrix
3. Train a neural network to predict Δ(H_N) from lattice parameters
4. Verify via IBP/CROWN that Δ(H_N) > δ > 0 for all N in a range
5. The continuum limit N → ∞ remains the open mathematical problem

The neural approach doesn't SOLVE Yang-Mills — it provides NUMERICAL
EVIDENCE with MACHINE-CHECKED ERROR BOUNDS. This is stronger than
purely numerical computation (which has no formal error guarantees)
but weaker than a full mathematical proof (which would require
controlling the continuum limit).

In the Digital Physics framework, this is the universe using neural
networks (which ARE physical processes — they run on GPUs dissipating
energy per Landauer's principle) to certifiably bound the spectral
gap of its own fundamental interaction (Yang-Mills). -/

/-- **The Neural Yang-Mills Gap Bound.**

For a lattice Yang-Mills Hamiltonian of size N with gauge group G,
if a verified neural network certifies that the spectral gap > δ > 0
with IBP-verified bounds, then the finite-dimensional Hamiltonian
provably has a mass gap ≥ δ.

This does NOT prove the continuum Yang-Mills mass gap (which requires
N → ∞), but provides formally verified numerical evidence.

The connection to PhysProof:
- `HasMassGap` from SpectralMeasure.lean defines the continuous mass gap
- `spectralGapMatrix` approximates this for finite-dimensional Hamiltonians
- The neural network approximates `spectralGapMatrix`
- IBP certifies the approximation error
- The chain: HasMassGap ← continuum limit ← spectralGapMatrix ← neural net ← IBP

**Honesty note (unused-hypothesis audit, session 749).** `hδ : 0 < δ` is
**not consumed**, and the proof is a projection: `h_continuum` already asserts
`∃ Δ, HasMassGap Ham hsa E Δ ∧ δ ≤ Δ`, and the conclusion drops the second
conjunct. The content of this theorem is therefore its *type* — it names the
continuum-limit step as the outstanding obligation — not its proof. The hard
part is `h_continuum` itself, which is assumed here, not established.
-/
theorem neural_yangmills_gap_bound
    {H_hilb : Type*} [NormedAddCommGroup H_hilb] [InnerProductSpace ℂ H_hilb]
    [CompleteSpace H_hilb]
    (Ham : UnboundedOperator H_hilb) (hsa : Ham.IsSelfAdjoint)
    (E : SpectralMeasure Ham hsa)
    -- If a verified neural network certifies gap > δ on a
    -- finite-dimensional approximation...
    (δ : ℝ) (hδ : 0 < δ)
    -- ...and the finite-dimensional gap bounds the infinite-dimensional one
    -- (this is the hard part — controlling the continuum limit)
    (h_continuum : ∃ Δ : ℝ, HasMassGap Ham hsa E Δ ∧ δ ≤ Δ) :
    -- Then the full Yang-Mills theory has a mass gap
    ∃ Δ : ℝ, HasMassGap Ham hsa E Δ := by
  obtain ⟨Δ, hgap, _⟩ := h_continuum
  exact ⟨Δ, hgap⟩

-- ================================================================
-- Axiom traces: what does the Neural Simulation Thesis depend on?
-- ================================================================

-- The neural_simulation_thesis depends on:
--   - it_from_bit (via DigitalPhysicsBootstrap → ItFromBit)
--   - BF interpreter and gap detector infrastructure
--   - Standard Lean axioms (propext, Classical.choice, Quot.sound)
--   - sorryAx (from gapDetectorUnary_correct)
--
-- The scalar UAT was closed honestly in session 249 (`universal_approximation_scalar_unconditional`,
-- line ~629) with no axiom dependency. The multivariate UAT
-- `multivariate_UAT_relu_mlp_certified` (NeuralApproximation.lean; a Mathlib-debt axiom
-- in session 250, a theorem since session 345) rested on the axiom
-- `multivariate_continuous_to_shallow_relu_uat_axiom` until session 919 proved it. The
-- extension to spectral gap detection (`neural_extends_bf_gap_detection_unconditional` in
-- `NeuralGapDetection.lean`) composes that with `hermitian_eigenvalues₀_continuous` (Weyl
-- perturbation; a Mathlib-debt axiom until session 919, now proved). Since session 919
-- the multivariate UAT is measured pure kernel; the extension's kernel-three closure is
-- derived from the two landings and checked by its `assert_pure_kernel` pin in
-- `PhysProof.lean`.

#check @neural_simulation_thesis
#check @neural_extends_bf_gap_detection
#check @neural_yangmills_gap_bound
#print axioms neural_simulation_thesis
#print axioms spectralGapMatrix_continuous_split

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry neural_extends_bf_gap_detection
assert_no_sorry spectralGapMatrix_continuous
assert_no_sorry spectralGapMatrix_continuous_split
assert_no_sorry universal_approximation_scalar_unconditional
-- s905 witness census: named inhabitation guard for `Interval`.
assert_no_sorry interval_nonempty
assert_no_sorry Interval.unit_contains_zero
end PhysProof
-- ============================================================
