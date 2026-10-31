/- @dashboard
id: tight_binding
label: Tight Binding
phase: 1
difficulty: medium
blocks: band_gap
blockedBy: crystal_lattice
desc: Tight-binding Hamiltonian as Hermitian matrix, wraps to UnboundedOperator
relevance: Simplest model producing band structure -- bounded operator on C^N with domain=top
diffRationale: Sorry-free. assert_no_sorry guards sshModel, matrix_isHermitian, toCLM, toUnboundedOperator, isSelfAdjoint, spectrum_eq_eigenvalues, toCLM_isSelfAdjoint and exists_global_isometry. Key bridge from finite-dim to spectral framework.
ref: Ashcroft & Mermin, Solid State Physics, Ch. 10
url: https://en.wikipedia.org/wiki/Tight_binding
links:
  - Tight binding | https://en.wikipedia.org/wiki/Tight_binding | wiki
  - Hubbard model | https://en.wikipedia.org/wiki/Hubbard_model | wiki
  - LCAO method | https://en.wikipedia.org/wiki/Linear_combination_of_atomic_orbitals | wiki
  - Su-Schrieffer-Heeger model | https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model | wiki
  - Band gap | https://en.wikipedia.org/wiki/Band_gap | wiki
  - Mathlib: Matrix.IsHermitian | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Hermitian.html | mathlib
  - Mathlib: ContinuousLinearMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
  - Ashcroft & Mermin, Solid State Physics | https://en.wikipedia.org/wiki/Ashcroft_and_Mermin | edu
  - Slater & Koster 1954: Simplified LCAO method for the periodic potential problem | https://doi.org/10.1103/PhysRev.94.1498 | paper
  - Marques-Wirtz-Verstraete 2021: Tight-binding Model in First and Second Quantization | https://doi.org/10.1007/s13538-021-01027-x | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Tight-Binding Hamiltonian

This file defines the [tight-binding](https://en.wikipedia.org/wiki/Tight_binding)
Hamiltonian on a crystal lattice -- the simplest model that produces
[band structure](https://en.wikipedia.org/wiki/Electronic_band_structure) and
[band gaps](https://en.wikipedia.org/wiki/Band_gap).

## Main definitions

* `PhysProof.TightBindingHamiltonian` -- a tight-binding Hamiltonian
  specified by hopping integrals and on-site energies
* `PhysProof.sshModel` -- the [SSH model](https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model) with alternating hoppings
* `PhysProof.TightBindingHamiltonian.toMatrix` -- the Hamiltonian as
  a Hermitian matrix
* `PhysProof.TightBindingHamiltonian.toUnboundedOperator` -- wrapped
  as an UnboundedOperator with domain = top

## Physics context

The [tight-binding model](https://en.wikipedia.org/wiki/Tight_binding)
approximates electrons in a crystal as hopping between atomic orbitals
on lattice sites (the [LCAO method](https://en.wikipedia.org/wiki/Linear_combination_of_atomic_orbitals)):

  H = - sum_{<i,j>} t_{ij} |i><j| + sum_i V_i |i><i|

where t_{ij} is the hopping amplitude between sites i and j, and V_i
is the on-site energy at site i. This is a bounded self-adjoint
operator on C^N (finite-dimensional), making it the simplest nontrivial
instance of the spectral gap framework.

The key insight for PhysProof: a tight-binding Hamiltonian is a
BOUNDED operator, so it wraps into UnboundedOperator with domain = top.
Its [spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics))
(= band gap) can then be stated with `HasMassGap`; this file does not do so,
`BandGap.lean` does (as `HasBandGap`, for `sshModel` with N ≥ 2 and t1 ≠ t2).

The [Hubbard model](https://en.wikipedia.org/wiki/Hubbard_model)
generalizes tight-binding by adding electron-electron interactions, but
the non-interacting case here already captures band gaps.

## Connection to Yang-Mills

This file bridges finite-dimensional linear algebra to the unbounded
operator spectral framework used for the
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/).
The `toUnboundedOperator` wrapper puts these finite-dimensional
Hamiltonians in the same `UnboundedOperator` type that `HasMassGap` takes,
so the predicate can be stated for them (`BandGap.lean` does this).
-/

/- PLAIN
Picture electrons as marbles hopping along a row of evenly spaced cups, where a bookkeeping table records how easily a marble jumps from each cup to its neighbors. In the **SSH model** the jumps alternate strong-weak-strong-weak, and when the two jump strengths differ, the marbles' allowed energies split into two bands with a forbidden gap between them — exactly why some materials carry current and others block it. The file proves that this small, tidy table behaves like a genuine physical observable (it is its own mirror image, conjugate-flipped) and that the very same gap-detecting machinery built for far harder problems clicks onto it unchanged.
confidence: 70
breaks: The classical marbles miss that the real object is a quantum amplitude on a Hermitian matrix and miss the SSH gap's topological character; the drawing shows the band gap but not the file's actual payoff — wrapping a finite bounded operator into the unbounded-operator spectral framework.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="22" r="3" stroke="var(--text2)"/>
  <circle cx="30" cy="22" r="3" stroke="var(--text2)"/>
  <circle cx="50" cy="22" r="3" stroke="var(--text2)"/>
  <circle cx="68" cy="22" r="3" stroke="var(--text2)"/>
  <circle cx="12" cy="22" r="1.3" fill="var(--green)" stroke="var(--green)"/>
  <line x1="15" y1="22" x2="27" y2="22" stroke="var(--green)" stroke-width="2.8"/>
  <line x1="33" y1="22" x2="47" y2="22" stroke="var(--amber)" stroke-width="1.3"/>
  <line x1="53" y1="22" x2="65" y2="22" stroke="var(--green)" stroke-width="2.8"/>
  <rect x="24" y="42" width="34" height="5" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <rect x="24" y="64" width="34" height="5" rx="1.5" fill="var(--green)" stroke="var(--green)"/>
  <line x1="16" y1="47" x2="16" y2="64" stroke="var(--amber)"/>
  <line x1="13" y1="47" x2="19" y2="47" stroke="var(--amber)"/>
  <line x1="13" y1="64" x2="19" y2="64" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Ashcroft & Mermin, Solid State Physics
  "Ch. 10: the tight-binding (LCAO) method for computing band structure from atomic orbitals"

PAPER: Su, Schrieffer & Heeger 1979
  url: https://doi.org/10.1103/PhysRevLett.42.1698
  doi: 10.1103/PhysRevLett.42.1698
  "Solitons in polyacetylene — the SSH model with alternating hopping amplitudes and topological band gap"

TEXTBOOK: Altland & Simons, Condensed Matter Field Theory
  url: https://doi.org/10.1017/cbo9780511804236
  doi: 10.1017/cbo9780511804236
  cited_by: 246
  "Ch. 2.2: tight-binding models, Hubbard model, and band theory from second quantization"

PAPER: Asboth, Oroszlany & Palyi 2016
  url: https://doi.org/10.1007/978-3-319-25607-8
  doi: 10.1007/978-3-319-25607-8
  "A Short Course on Topological Insulators — SSH model as simplest topological insulator"

PAPER: [Asbóth et al., A Short Course on Topological Insulators; Ashcroft & Mermin, Solid State Physics](https://link.springer.com/book/10.1007/978-3-319-25607-8)
  url: https://link.springer.com/book/10.1007/978-3-319-25607-8
  doi: 10.1007/978-3-319-25607-8
  cited_by: 863

PAPER: [Arnold, Mathematical Methods of Classical Mechanics](https://link.springer.com/book/10.1007/978-1-4757-2063-1)
  url: https://link.springer.com/book/10.1007/978-1-4757-2063-1
  doi: 10.1007/978-1-4757-2063-1
  cited_by: 3202

PAPER: [Reed & Simon Vol. I, Thm VIII.2 (Hellinger-Toeplitz)](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
-/

/- NARRATIVE
This file formalizes the tight-binding Hamiltonian -- the simplest quantum-mechanical
model that explains why some materials conduct electricity and others do not, by
producing the band structure and band gaps that govern electronic behavior in crystals.
Following Ashcroft and Mermin's LCAO treatment (Ch. 10) and the Su-Schrieffer-Heeger
model of polyacetylene (1979), the formalization constructs a Hermitian matrix on C^N
from hopping integrals and on-site energies, then wraps it as a continuous linear map and
finally as an UnboundedOperator with full domain, proving self-adjointness and the
finite-dimensional spectral theorem (spectrum equals the set of eigenvalues) along the
way. The proof of self-adjointness proceeds by lifting matrix Hermiticity through the
star-algebra structure of ContinuousLinearMap to inner-product symmetry, then verifying
domain equality and value agreement for the unbounded operator adjoint; the spectral
characterization uses rank-nullity to establish that injectivity of the shifted operator
is equivalent to the absence of eigenvalues. The SSH model instantiation, with its
alternating hopping amplitudes t1 and t2, is the open-chain model whose infinite-chain
(bulk) band gap is 2||t1| - |t2|| (2|t1 - t2| for same-sign hoppings); no gap size is
proved for this finite chain (BandGap.lean's ssh_has_band_gap gives only an existential
gap, for N >= 2 unit cells and t1 /= t2). It describes the solitonic excitations observed in
polyacetylene and serves as the prototypical topological insulator studied by Asboth,
Oroszlany, and Palyi (2016).
All eleven declarations in the file are sorry-free (eight carry assert_no_sorry guards), making this
a complete verification of the bridge from finite-dimensional condensed matter
Hamiltonians to the unbounded operator spectral framework. No declaration in this file
uses HasMassGap; BandGap.lean applies that predicate (as HasBandGap) to sshModel's operator
for chains of N >= 2 unit cells with t1 /= t2.
-/

import PhysProof.Physics.CondensedMatter.CrystalLattice
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Util.AssertNoSorry

-- gemini-suggest: Formalize the Peierls substitution t_ij -> t_ij exp(i q/hbar integral_i^j A . dl)
-- to include the effects of an external magnetic field in the tight-binding model.
-- STATUS: DEFERRED — requires gauge field infrastructure from Phase 2 (Connection.lean)

set_option autoImplicit false

namespace PhysProof

/-- A tight-binding Hamiltonian on N sites.

The Hamiltonian is specified by:
- `hopping i j`: the hopping integral between sites i and j
- `onsite i`: the on-site energy at site i

The resulting operator is H = sum_{i,j} hopping(i,j) |i><j| + sum_i onsite(i) |i><i|
which is a Hermitian matrix on C^N. -/
structure TightBindingHamiltonian (N : ℕ) where
  /-- Hopping integrals t_{ij} between sites -/
  hopping : Fin N → Fin N → ℂ
  /-- On-site energies V_i -/
  onsite : Fin N → ℝ
  /-- Hermiticity: H_{ij} = conj(H_{ji}) -/
  hermitian : ∀ (i j : Fin N),
    hopping i j = starRingEnd ℂ (hopping j i)

/-- The SSH (Su-Schrieffer-Heeger) model: a 1D chain with alternating
hopping amplitudes t1, t2. This is the simplest model with a
topological band gap.

The chain has 2N sites with hopping pattern:
  --t1--t2--t1--t2--t1--t2--

In the infinite-chain (bulk) limit the band gap is 2||t1| - |t2|| (2|t1 - t2| for
same-sign hoppings). For this finite open chain no gap size is proved here:
`ssh_has_band_gap` (in `BandGap.lean`) gives only an existential gap, for N ≥ 2 and
t1 ≠ t2, and when |t2| > |t1| edge modes sit near zero energy. -/
def sshModel (N : ℕ) (t1 t2 : ℝ) : TightBindingHamiltonian (2 * N) where
  hopping := fun i j =>
    if j.val = i.val + 1 ∨ i.val = j.val + 1 then
      if (min i.val j.val) % 2 = 0 then (t1 : ℂ) else (t2 : ℂ)
    else 0
  onsite := fun _ => 0
  hermitian := fun i j => by
    have h1 : (i.val = j.val + 1 ∨ j.val = i.val + 1) =
              (j.val = i.val + 1 ∨ i.val = j.val + 1) := propext Or.comm
    have h2 : min j.val i.val = min i.val j.val := Nat.min_comm j.val i.val
    simp only [h1, h2]
    split_ifs <;> simp [Complex.conj_ofReal, map_zero]

/-- The tight-binding Hamiltonian as an explicit Hermitian matrix on ℂ^N.

The matrix elements are H_{ij} = hopping(i, j) + delta_{ij} onsite(i),
combining the hopping integrals (off-diagonal) with the on-site energies
(diagonal). The Hermiticity condition hopping(i, j) = conj(hopping(j, i))
ensures the matrix is self-adjoint, as required for a physical observable.

Reference: Ashcroft & Mermin, Solid State Physics, Ch. 10. -/
def TightBindingHamiltonian.toMatrix {N : ℕ}
    (H : TightBindingHamiltonian N) : Matrix (Fin N) (Fin N) ℂ :=
  Matrix.of (fun i j => H.hopping i j + if i = j then (H.onsite i : ℂ) else 0)

/-- The matrix of a tight-binding Hamiltonian is Hermitian (H = H^dagger).

This follows directly from the Hermiticity condition in the
`TightBindingHamiltonian` structure: hopping(i, j) = conj(hopping(j, i))
ensures H_{ij} = conj(H_{ji}), and the on-site energies are real. -/
theorem TightBindingHamiltonian.matrix_isHermitian {N : ℕ}
    (H : TightBindingHamiltonian N) :
    H.toMatrix.IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply, toMatrix, Matrix.of_apply]
  rw [star_add, H.hermitian i j]
  congr 1
  by_cases hij : j = i
  · subst hij; simp [Complex.conj_ofReal]
  · rw [if_neg hij, if_neg (Ne.symm hij), star_zero]

/-- The tight-binding Hamiltonian as a continuous linear map on C^N.
Since the space is finite-dimensional, this is automatically bounded. -/
noncomputable def TightBindingHamiltonian.toCLM {N : ℕ}
    (H : TightBindingHamiltonian N) :
    EuclideanSpace ℂ (Fin N) →L[ℂ] EuclideanSpace ℂ (Fin N) :=
  ⟨Matrix.toEuclideanLin H.toMatrix,
   (Matrix.toEuclideanLin H.toMatrix).continuous_of_finiteDimensional⟩

/-- The tight-binding Hamiltonian as an UnboundedOperator with domain = top.

This is the key bridge: a bounded operator on a finite-dimensional space
is trivially an unbounded operator with full domain. This lets us apply
the entire spectral gap / HasMassGap framework to band gap problems. -/
noncomputable def TightBindingHamiltonian.toUnboundedOperator {N : ℕ}
    (H : TightBindingHamiltonian N)
    [Fact (0 < N)] :
    UnboundedOperator (EuclideanSpace ℂ (Fin N)) :=
  UnboundedOperator.ofContinuousLinearMap H.toCLM

/-- The wrapped UnboundedOperator is self-adjoint.
(Self-adjointness for bounded operators with full domain
reduces to symmetry, which follows from Hermiticity of the matrix.) -/
theorem TightBindingHamiltonian.isSelfAdjoint {N : ℕ}
    (H : TightBindingHamiltonian N)
    [Fact (0 < N)] :
    H.toUnboundedOperator.IsSelfAdjoint := by
  set T := H.toUnboundedOperator with hT_def
  -- Step 1: H.toCLM = toEuclideanCLM H.toMatrix (same linear map, same CLM)
  have hclm_eq : H.toCLM = Matrix.toEuclideanCLM (𝕜 := ℂ) H.toMatrix :=
    ContinuousLinearMap.ext (fun _ => rfl)
  -- Step 2: The CLM is self-adjoint (matrix Hermiticity + star-algebra equivalence)
  have hclm_sa : IsSelfAdjoint H.toCLM := by
    rw [hclm_eq, IsSelfAdjoint, ← map_star]
    congr 1
    exact H.matrix_isHermitian
  -- Step 3: Inner product symmetry from CLM self-adjointness
  have hsym : ∀ (x y : EuclideanSpace ℂ (Fin N)),
      @inner ℂ _ _ (H.toCLM x) y = @inner ℂ _ _ x (H.toCLM y) := by
    intro x y
    rw [← ContinuousLinearMap.adjoint_inner_right]
    congr 1
    exact congr_fun (congr_arg _ hclm_sa) y
  -- Step 4: Prove UnboundedOperator.IsSelfAdjoint
  refine ⟨?_, ?_⟩
  · -- Domain equality: D(T) = D(T*), both are ⊤ as sets
    ext h
    constructor
    · -- h ∈ D(T) = ⊤ → h ∈ D(T*)
      intro _
      -- Witness z = toCLM h, using inner product symmetry
      exact ⟨H.toCLM h, fun x => (hsym h (↑x)).symm⟩
    · -- h ∈ D(T*) → h ∈ D(T) = ⊤
      intro _
      exact Submodule.mem_top
  · -- Value agreement: adjoint value = T value
    intro x hmem
    apply T.domain_dense.eq_of_inner_left ℂ
    intro v hv
    have spec := hmem.choose_spec ⟨v, hv⟩
    -- spec : ⟨↑x, T.toFun ⟨v, hv⟩⟩ = ⟨hmem.choose, ↑⟨v, hv⟩⟩
    -- Goal: ⟨hmem.choose, v⟩ = ⟨T.toFun x, v⟩
    -- From spec (swapping sides): ⟨hmem.choose, v⟩ = ⟨↑x, T.toFun ⟨v, hv⟩⟩
    -- T.toFun ⟨v, hv⟩ = toCLM v, T.toFun x = toCLM ↑x
    -- By hsym: ⟨↑x, toCLM v⟩ = ⟨toCLM ↑x, v⟩ = ⟨T.toFun x, v⟩
    rw [← spec]
    show @inner ℂ _ _ (↑x) (T.toFun ⟨v, hv⟩) = @inner ℂ _ _ (T.toFun x) v
    -- Both T.toFun applications are toCLM applied to the coercion
    change @inner ℂ _ _ (↑x) (H.toCLM v) = @inner ℂ _ _ (H.toCLM ↑x) v
    exact (hsym ↑x v).symm

/-- **The bounded operator `H.toCLM` is self-adjoint** (Mathlib `IsSelfAdjoint`),
directly from Hermiticity of the tight-binding matrix. Exposed standalone (s582)
so the Stone Stage-4 capstone for bounded self-adjoint operators
(`UnboundedOperator.boundedSelfAdjoint_exists_global_isometry`, s581) can be
applied to this concrete Hamiltonian — the proof is the local `have hclm_sa`
inside `isSelfAdjoint` above. -/
theorem TightBindingHamiltonian.toCLM_isSelfAdjoint {N : ℕ}
    (H : TightBindingHamiltonian N) :
    IsSelfAdjoint H.toCLM := by
  have hclm_eq : H.toCLM = Matrix.toEuclideanCLM (𝕜 := ℂ) H.toMatrix :=
    ContinuousLinearMap.ext (fun _ => rfl)
  rw [hclm_eq, IsSelfAdjoint, ← map_star]
  congr 1
  exact H.matrix_isHermitian

/-- **Unconditional time evolution for a tight-binding Hamiltonian** (s582).

A genuine, multi-eigenvalue Hermitian (tight-binding) Hamiltonian `H`, embedded as
a bounded self-adjoint operator on the finite-dimensional state space
`EuclideanSpace ℂ (Fin N)`, gets a real global isometry `U(s) = e^{is·H}` on **all**
of `H` with **no** remaining hypothesis — the Stone Stage-4 capstone instantiated on
a concrete condensed-matter model. A strictly richer concrete witness than the
zero/identity operators: a bounded generator with a nontrivial multi-point spectrum.
Follows from `boundedSelfAdjoint_exists_global_isometry` (s581: every bounded vector
is entire, so the Nelson density input is met unconditionally for a bounded
generator) applied to `H.toCLM_isSelfAdjoint`. -/
theorem TightBindingHamiltonian.exists_global_isometry {N : ℕ}
    (H : TightBindingHamiltonian N) [Fact (0 < N)] (s : ℝ) :
    ∃ Φ : EuclideanSpace ℂ (Fin N) →ₗᵢ[ℂ] EuclideanSpace ℂ (Fin N),
      ∀ v : (UnboundedOperator.candidateU_global H.toUnboundedOperator
              (Complex.I * (s : ℂ))).domain,
        Φ (v : EuclideanSpace ℂ (Fin N))
          = UnboundedOperator.candidateU_global H.toUnboundedOperator
              (Complex.I * (s : ℂ)) v :=
  UnboundedOperator.boundedSelfAdjoint_exists_global_isometry H.toCLM_isSelfAdjoint s

/-- For `ofContinuousLinearMap`, `shiftByScalar z` acts as (f - z * id) on the
underlying space. This is the key computation linking the unbounded operator
spectrum to eigenvalues of the original bounded operator. -/
private lemma ofCLM_shift_apply {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    [CompleteSpace E] (f : E →L[ℂ] E) (z : ℂ) (v : E) :
    (UnboundedOperator.ofContinuousLinearMap f).shiftByScalar z
      ⟨v, Submodule.mem_top⟩ = f v - z • v := rfl

/-- The spectrum of a tight-binding Hamiltonian is the set of eigenvalues
of the Hermitian matrix. (Finite-dimensional spectral theorem.) -/
theorem TightBindingHamiltonian.spectrum_eq_eigenvalues {N : ℕ}
    (H : TightBindingHamiltonian N) [Fact (0 < N)] :
    H.toUnboundedOperator.spectrum =
      { z : ℂ | ∃ (v : EuclideanSpace ℂ (Fin N)),
        v ≠ 0 ∧ H.toCLM v = z • v } := by
  ext z
  simp only [UnboundedOperator.spectrum, Set.mem_compl_iff, Set.mem_setOf_eq]
  constructor
  · -- z ∈ spectrum → eigenvalue exists
    intro hz
    by_contra h_no_ev
    push_neg at h_no_ev
    apply hz; clear hz
    -- Define shift as a linear endomorphism on E directly
    set shift := H.toCLM.toLinearMap - z • LinearMap.id
    -- shift is injective (no eigenvector ↔ trivial kernel)
    have hshift_inj : Function.Injective shift := by
      intro a b hab
      by_contra h_ne
      simp only [shift, LinearMap.sub_apply, ContinuousLinearMap.coe_coe,
        LinearMap.smul_apply, LinearMap.id_apply] at hab
      exact h_no_ev (a - b) (sub_ne_zero.mpr h_ne) (by
        rw [← sub_eq_zero, map_sub, smul_sub, sub_sub_sub_comm, sub_eq_zero]; exact hab)
    -- In finite dim, injective → surjective (rank-nullity)
    have hshift_surj : Function.Surjective shift :=
      LinearMap.injective_iff_surjective.mp hshift_inj
    -- Lift to shiftByScalar
    have hinj : Function.Injective (H.toUnboundedOperator.shiftByScalar z) := by
      intro ⟨a, _⟩ ⟨b, _⟩ hab
      exact Subtype.ext (hshift_inj (show shift a = shift b from hab))
    have hsurj : Function.Surjective (H.toUnboundedOperator.shiftByScalar z) := by
      intro y
      obtain ⟨x, hx⟩ := hshift_surj y
      exact ⟨⟨x, Submodule.mem_top⟩, show shift x = y from hx⟩
    -- The operator from a ContinuousLinearMap is closed (graph is closed)
    have hclosed : H.toUnboundedOperator.IsClosed := by
      change _root_.IsClosed (H.toUnboundedOperator.graph :
        Set (EuclideanSpace ℂ (Fin N) × EuclideanSpace ℂ (Fin N)))
      apply IsSeqClosed.isClosed
      intro u p hu hlim
      -- u n ∈ graph means ∃ x_n, (↑x_n, T x_n) = u n
      have hfst : Filter.Tendsto (fun n => (u n).1) Filter.atTop (nhds p.1) :=
        (continuous_fst.tendsto _).comp hlim
      have hsnd : Filter.Tendsto (fun n => (u n).2) Filter.atTop (nhds p.2) :=
        (continuous_snd.tendsto _).comp hlim
      -- Extract graph membership data
      choose xu hxu using hu
      have hvals : ∀ n, (u n).1 = ↑(xu n) ∧ (u n).2 = H.toCLM ↑(xu n) := by
        intro n
        have := hxu n
        exact ⟨(congr_arg Prod.fst this).symm, (congr_arg Prod.snd this).symm⟩
      -- T is continuous: fst(u n) → p.1 implies T(fst(u n)) → T(p.1)
      have hTconv : Filter.Tendsto (fun n => H.toCLM (u n).1) Filter.atTop (nhds (H.toCLM p.1)) :=
        (H.toCLM.continuous.tendsto _).comp hfst
      -- But snd(u n) = T(fst(u n)), so snd(u n) → T(p.1) as well
      have hsnd' : Filter.Tendsto (fun n => (u n).2) Filter.atTop (nhds (H.toCLM p.1)) := by
        have : (fun n => (u n).2) = (fun n => H.toCLM (u n).1) := by
          ext n; rw [(hvals n).2, (hvals n).1]
        rw [this]; exact hTconv
      have hp2 : p.2 = H.toCLM p.1 := tendsto_nhds_unique hsnd hsnd'
      refine ⟨⟨p.1, Submodule.mem_top⟩, ?_⟩
      -- Goal: (↑⟨p.1, _⟩, T.toFun ⟨p.1, _⟩) = p
      -- T.toFun ⟨p.1, _⟩ = toCLM p.1 = p.2 by hp2
      have : H.toUnboundedOperator.toFun ⟨p.1, Submodule.mem_top⟩ = H.toCLM p.1 := rfl
      rw [Prod.mk.injEq]; exact ⟨rfl, by rw [this, hp2]⟩
    exact ⟨⟨hinj, hsurj⟩, UnboundedOperator.closed_bijective_boundedInverse
      H.toUnboundedOperator z hclosed hinj hsurj⟩
  · -- eigenvalue → z ∈ spectrum
    rintro ⟨v, hv_ne, hv_ev⟩
    intro ⟨⟨hinj, _⟩, _⟩
    let x : H.toUnboundedOperator.domain := ⟨v, Submodule.mem_top⟩
    have hx_zero : H.toUnboundedOperator.shiftByScalar z x = 0 :=
      show H.toCLM v - z • v = 0 from by rw [hv_ev, sub_self]
    have hx_ne : x ≠ 0 := fun h => hv_ne (congr_arg Subtype.val h)
    exact hx_ne (hinj (by rw [hx_zero, map_zero]))

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry TightBindingHamiltonian.isSelfAdjoint
assert_no_sorry TightBindingHamiltonian.matrix_isHermitian
assert_no_sorry TightBindingHamiltonian.spectrum_eq_eigenvalues
assert_no_sorry TightBindingHamiltonian.toCLM
assert_no_sorry TightBindingHamiltonian.toUnboundedOperator
assert_no_sorry sshModel
-- s582: concrete tight-binding Stone instance (bounded self-adjoint, s581 capstone)
assert_no_sorry TightBindingHamiltonian.toCLM_isSelfAdjoint
assert_no_sorry TightBindingHamiltonian.exists_global_isometry
end PhysProof
-- ============================================================
