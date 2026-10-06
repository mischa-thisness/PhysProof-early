/- @dashboard
id: qd_diagonal_entropy
label: Diagonal Entropy (Shannon Bridge)
phase: 9
difficulty: hard
blocks:
blockedBy: qd_density_operator, shannon_entropy, classical_broadcast, info_joint_distribution, qd_objectivity_bound
domain: quantum_darwinism
witness_level: intended
desc: The Shannon–von Neumann bridge — the diagonal density operator diag(p₁,…,pₙ) built from a finite probability distribution, and the theorem that its von Neumann entropy IS the Shannon entropy of the distribution, S(diag p) = H(p). Proved by connecting Mathlib's choice-ordered LinearMap.IsSymmetric.eigenvalues to the diagonal entries through the characteristic polynomial: both index the same root multiset of charpoly, and the negMulLog sum is permutation-invariant. Also lands casBroadcastSetupH, the Shannon-pinned classical-broadcast setup whose entropy oracles are computed from an explicit distribution rather than declared, and (s858) the tree's first computed von Neumann entropy of a named state — mixedQubit = diag(½,½) via op_injective, so vonNeumannEntropy_mixedQubit evaluates S(mixedQubit) = Real.log 2 and broadcastQubitSetup_system_entropy pins the GHZ instance's oracle to that value.
relevance: Closes the declared/computed gap that ClassicalBroadcast.lean's non-claim 2 named as future work — the classical-broadcast oracles were profile data anchored by a symbolic mixedQubit stand-in; casBroadcastSetupH computes them from p via vonNeumannEntropy_diagonal, so hsystem_entropy is a THEOREM tie, not an rfl on a stand-in. The bridge itself is the standard "classical states are diagonal quantum states" identification, machine-checked at the operator (not matrix) level.
diffRationale: Hard. The statement is textbook but Mathlib's eigenvalues function is an unordered choice sorted in decreasing order; equating the eigenvalue multiset with the diagonal-entry multiset requires the charpoly detour (toMatrix in the coordinate basis = diagonal, charpoly_diagonal, roots_prod, roots_charpoly_eq_eigenvalues, then Multiset injectivity through ℝ → ℂ). Zero axioms, zero sorry.
ref: von Neumann (1932), Ch. V; Nielsen & Chuang (2000), §11.3.1 ("the entropy of a classical-quantum state")
url: https://en.wikipedia.org/wiki/Von_Neumann_entropy
links:
  - Von Neumann entropy (Wikipedia) | https://en.wikipedia.org/wiki/Von_Neumann_entropy | wiki
  - Entropy (information theory) (Wikipedia) | https://en.wikipedia.org/wiki/Entropy_(information_theory) | wiki
  - Nielsen & Chuang, Quantum Computation (2000) | https://doi.org/10.1017/CBO9780511976667 | textbook
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
The bridge between the tree's two entropies. PhysProof carried quantum von
Neumann entropy (QuantumDarwinism/DensityOperator.lean, over eigenvalues of a
density operator) and classical Shannon entropy
(InformationTheory/ShannonEntropy.lean, over a FinDist) as separate towers
with no theorem tying them together. This module builds the canonical
identification: diagonalDensityOperator p is the operator on ℂⁿ that
multiplies coordinate i by pᵢ — the "classical state" diag(p₁,…,pₙ) — and
vonNeumannEntropy_diagonal proves S(diag p) = H(p). The proof is where the
work lives: Mathlib's LinearMap.IsSymmetric.eigenvalues is a choice-ordered
list (sorted decreasing), so the eigenvalues need not equal (p₁,…,pₙ) as a
TUPLE — only as a MULTISET. The charpoly detour makes that precise: the
operator's matrix in the coordinate basis is diagonal, so its characteristic
polynomial is ∏(X - pᵢ); Mathlib's roots_charpoly_eq_eigenvalues says the
same polynomial's roots are the eigenvalue multiset; root multisets are
unique, the ℝ → ℂ coercion is injective, and the negMulLog sum is a multiset
invariant. The payoff theorem casBroadcastSetupH upgrades ClassicalBroadcast's
declared entropy oracles to COMPUTED ones: the system state is
diagonalDensityOperator p, its entropy is H p, and the tie hsystem_entropy is
the bridge theorem itself — exactly the "Shannon-pinned upgrade" that module's
non-claim 2 recorded as future work. Part V (s858) turns the bridge back on
the tree's own anchor state: mixedQubit is identified with the diagonal
operator of the uniform bit (op_injective + one defeq change), so
vonNeumannEntropy_mixedQubit computes S(mixedQubit) = Real.log 2 — the first
von Neumann entropy of a named state the tree has ever evaluated rather than
merely bounded — and broadcastQubitSetup_system_entropy carries the value to
the GHZ instance's oracle.
-/

/- PLAIN
A quantum die that has already been read out. If a quantum system's state is a
plain list of probabilities sitting on the diagonal — 1/6 for each face, say,
with no quantum interference terms off the diagonal — then its quantum
uncertainty and its ordinary betting-odds uncertainty are the same number.
This file proves that: the von Neumann entropy of the "diagonal" state equals
the Shannon entropy of the probability list. The subtlety the proof must clear
is bookkeeping order: the quantum side lists its uncertainty weights sorted
largest-first (however the library chose to order them), while the classical
list comes in face order — so the proof shows the two lists are the same BAG
of numbers by matching them through a fingerprint that ignores order (the
characteristic polynomial), and entropy only ever reads the bag.
confidence: 90
breaks: "already been read out" oversimplifies — a diagonal state needs no
measurement to have happened, only a chosen basis in which coherences vanish;
and the "fingerprint" image undersells that root multisets determine the
polynomial exactly (it is a lossless fingerprint, not a checksum).
-/

/-
# The diagonal density operator and the Shannon–von Neumann bridge

* `diagonalOp p` — coordinatewise multiplication by `pᵢ` on `ℂⁿ`.
* `toMatrix_diagonalOp` — its matrix in the coordinate basis is `diagonal p`.
* `diagonalDensityOperator p` — packaged as a `DensityOperator`
  (hermitian: real diagonal; positive: `⟪x, Dx⟫ = ∑ pᵢ|xᵢ|²`; trace `∑ pᵢ = 1`).
* `vonNeumannEntropy_diagonal` — **the bridge**: `S(diag p) = H(p)`.
* `casBroadcastSetupH` — the Shannon-pinned classical-broadcast setup
  (mirrors `casBroadcastSetup` with computed oracles).
* `casBroadcastH_arakiLieb` / `_cap` / `_ne` / `_redundancy` (s912) — the
  objectivity-bound premises at `L = H p` and `R_δ = N`, for every `p`.

Proof route for the bridge (multiset-of-roots):
`charpoly (diag p) = ∏(X - C pᵢ)` (coordinate basis + `Matrix.charpoly_diagonal`)
and `charpoly.roots = eigenvalue multiset` (Mathlib
`roots_charpoly_eq_eigenvalues`), so the eigenvalue multiset equals the
`{pᵢ}` multiset after stripping the injective `ℝ → ℂ` coercion, and
`∑ negMulLog` is a multiset invariant.
-/

import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.InformationTheory.ShannonEntropy
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

open InformationTheory
open scoped BigOperators

variable {n : ℕ}

/-! ## Part I: The diagonal operator -/

/-- Coordinatewise multiplication by `pᵢ` on `EuclideanSpace ℂ (Fin n)`:
    the linear map `(x₁,…,xₙ) ↦ (p₁x₁,…,pₙxₙ)`. -/
noncomputable def diagonalOp (p : FinDist (Fin n)) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) where
  toFun x := WithLp.toLp 2 fun i => (p.prob i : ℂ) * x i
  map_add' x y := by
    ext i
    simp [mul_add]
  map_smul' c x := by
    ext i
    simp
    ring

@[simp] lemma diagonalOp_apply (p : FinDist (Fin n))
    (x : EuclideanSpace ℂ (Fin n)) (i : Fin n) :
    diagonalOp p x i = (p.prob i : ℂ) * x i := rfl

/-- In the coordinate (orthonormal) basis, `diagonalOp p` is the diagonal
    matrix with entries `pᵢ`. -/
lemma toMatrix_diagonalOp (p : FinDist (Fin n)) :
    LinearMap.toMatrix (EuclideanSpace.basisFun (Fin n) ℂ).toBasis
      (EuclideanSpace.basisFun (Fin n) ℂ).toBasis (diagonalOp p)
      = Matrix.diagonal fun i => ((p.prob i : ℝ) : ℂ) := by
  ext i j
  simp only [LinearMap.toMatrix_apply, OrthonormalBasis.coe_toBasis,
    OrthonormalBasis.coe_toBasis_repr_apply, EuclideanSpace.basisFun_repr,
    diagonalOp_apply, EuclideanSpace.basisFun_apply,
    PiLp.single_apply, Matrix.diagonal_apply]
  split <;> simp

/-- The characteristic polynomial of the diagonal operator is
    `∏ᵢ (X - pᵢ)` — the order-free fingerprint of the diagonal entries. -/
lemma charpoly_diagonalOp (p : FinDist (Fin n)) :
    (diagonalOp p).charpoly
      = ∏ i, (Polynomial.X - Polynomial.C ((p.prob i : ℝ) : ℂ)) := by
  rw [← LinearMap.charpoly_toMatrix (diagonalOp p)
      (EuclideanSpace.basisFun (Fin n) ℂ).toBasis,
    toMatrix_diagonalOp, Matrix.charpoly_diagonal]

/-! ## Part II: The diagonal density operator -/

/-- **The diagonal density operator** `diag(p₁,…,pₙ)` of a finite probability
    distribution — the canonical "classical state" of quantum information:
    hermitian (real diagonal), positive (`⟪x, Dx⟫ = ∑ pᵢ|xᵢ|² ≥ 0`), and of
    unit trace (`∑ pᵢ = 1`). -/
noncomputable def diagonalDensityOperator (p : FinDist (Fin n)) :
    DensityOperator (EuclideanSpace ℂ (Fin n)) where
  op := diagonalOp p
  hermitian := fun φ ψ => by
    simp only [PiLp.inner_apply, RCLike.inner_apply, diagonalOp_apply,
      map_mul, Complex.conj_ofReal]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  pos := fun ψ => by
    simp only [PiLp.inner_apply, RCLike.inner_apply, diagonalOp_apply]
    rw [Complex.re_sum]
    refine Finset.sum_nonneg fun i _ => ?_
    have h : (p.prob i : ℂ) * ψ i * (starRingEnd ℂ) (ψ i)
        = ((p.prob i * Complex.normSq (ψ i) : ℝ) : ℂ) := by
      rw [Complex.ofReal_mul, Complex.normSq_eq_conj_mul_self]
      ring
    rw [h, Complex.ofReal_re]
    exact mul_nonneg (p.nonneg i) (Complex.normSq_nonneg _)
  trace_one := by
    rw [LinearMap.trace_eq_matrix_trace ℂ
        (EuclideanSpace.basisFun (Fin n) ℂ).toBasis (diagonalOp p),
      toMatrix_diagonalOp, Matrix.trace_diagonal, ← Complex.ofReal_sum,
      p.sum_one, Complex.ofReal_one]

@[simp] lemma diagonalDensityOperator_op (p : FinDist (Fin n)) :
    (diagonalDensityOperator p).op = diagonalOp p := rfl

/-! ## Part III: The bridge -/

/-- Sums of `negMulLog` over equal index multisets agree — the permutation
    invariance that lets the choice-ordered eigenvalue list meet the
    face-ordered probability list. -/
private lemma sum_negMulLog_congr {m k : ℕ} (f : Fin m → ℝ) (g : Fin k → ℝ)
    (h : Multiset.map f Finset.univ.val = Multiset.map g Finset.univ.val) :
    ∑ i, Real.negMulLog (f i) = ∑ i, Real.negMulLog (g i) := by
  rw [Finset.sum_eq_multiset_sum, Finset.sum_eq_multiset_sum,
    show (fun i => Real.negMulLog (f i)) = Real.negMulLog ∘ f from rfl,
    show (fun i => Real.negMulLog (g i)) = Real.negMulLog ∘ g from rfl,
    ← Multiset.map_map, ← Multiset.map_map, h]

/-- **THE SHANNON–VON NEUMANN BRIDGE**: the von Neumann entropy of the
    diagonal density operator IS the Shannon entropy of the distribution,
    `S(diag p) = H(p)`.

    Mathlib's `LinearMap.IsSymmetric.eigenvalues` is a choice-ordered
    (decreasing) list, so the identification runs through the
    order-free charpoly: `charpoly (diag p) = ∏(X - pᵢ)` has root multiset
    `{pᵢ}` (`roots_prod` + `roots_X_sub_C`), Mathlib's
    `roots_charpoly_eq_eigenvalues` says the same roots are the eigenvalue
    multiset, `ℝ → ℂ` is injective, and `∑ negMulLog` only reads the
    multiset. -/
theorem vonNeumannEntropy_diagonal (p : FinDist (Fin n)) :
    vonNeumannEntropy (diagonalDensityOperator p) = H p := by
  -- Concrete side: root multiset of the charpoly is the probability list.
  have hrootsD : (diagonalDensityOperator p).op.charpoly.roots
      = Multiset.map (fun i => ((p.prob i : ℝ) : ℂ)) Finset.univ.val := by
    rw [diagonalDensityOperator_op, charpoly_diagonalOp,
      Polynomial.roots_prod _ _ (by
        simp [Finset.prod_ne_zero_iff, Polynomial.X_sub_C_ne_zero])]
    simp
  -- Abstract side: root multiset is the eigenvalue list (Mathlib).
  have hrootsE := (diagonalDensityOperator p).isSymmetric
    |>.roots_charpoly_eq_eigenvalues rfl
  -- Same multiset over ℂ …
  have hC : Multiset.map
        (RCLike.ofReal ∘ (diagonalDensityOperator p).isSymmetric.eigenvalues rfl)
        Finset.univ.val
      = Multiset.map (fun i => ((p.prob i : ℝ) : ℂ)) Finset.univ.val := by
    rw [← hrootsE, hrootsD]
  -- … hence over ℝ, by stripping the injective coercion (mapping `re` back).
  have hR : Multiset.map ((diagonalDensityOperator p).isSymmetric.eigenvalues rfl)
        Finset.univ.val
      = Multiset.map p.prob Finset.univ.val := by
    have h2 := congrArg (Multiset.map (RCLike.re (K := ℂ))) hC
    simpa [Multiset.map_map, Function.comp_def] using h2
  -- The entropy sum only reads the multiset.
  unfold vonNeumannEntropy H
  exact sum_negMulLog_congr _ _ hR

/-! ## Part IV: The Shannon-pinned classical broadcast

`ClassicalBroadcast.lean` non-claim 2 recorded its entropy oracles as
DECLARED profile data with `ρ_S = mixedQubit` a symbolic stand-in, naming
"a diagonal-density/FinDist bridge computing these oracles from an explicit
distribution" as future work. This is that upgrade: the macro-bit carries an
arbitrary explicit distribution `p`, the system state is the diagonal density
operator OF `p`, and the entropy tie is the bridge theorem — a computed
equality, not an `rfl` on a stand-in. -/

/-- **The Shannon-pinned classical broadcast**: one macro-bit with explicit
    distribution `p`, perfectly copied into `N` agents. Mirrors
    `casBroadcastSetup`, with `ρ_S := diagonalDensityOperator p`,
    `system_entropy := H p`, and the von Neumann tie discharged by
    `vonNeumannEntropy_diagonal` rather than declared. -/
noncomputable def casBroadcastSetupH (N : ℕ) (p : FinDist (Fin 2)) :
    QDarwinismSetup N where
  H_S := EuclideanSpace ℂ (Fin 2)
  H_E := fun _ => EuclideanSpace ℂ (Fin 2)
  ρ_S := diagonalDensityOperator p
  system_entropy := H p
  hsystem_entropy := (vonNeumannEntropy_diagonal p).symm
  S_fragment := fun F => if F = ∅ then 0 else H p
  S_system_fragment := fun _ => H p
  S_fragment_nonneg := fun F => by
    split
    · exact le_rfl
    · exact H_nonneg p
  S_system_fragment_nonneg := fun _ => H_nonneg p
  subadditivity := fun F => by
    have h0 := H_nonneg p
    split <;> linarith

/-- The Shannon-pinned broadcast keeps the classical plateau: `I(S:F) = H(p)`
    at every nonempty fragment (mirror of `casBroadcast_plateau`). -/
theorem casBroadcastH_plateau (N : ℕ) (p : FinDist (Fin 2))
    (F : Finset (Fin N)) (hFe : F ≠ ∅) :
    fragmentMutualInfo (casBroadcastSetupH N p) F =
      (casBroadcastSetupH N p).system_entropy := by
  change H p + (if F = ∅ then (0 : ℝ) else H p) - H p = H p
  rw [if_neg hFe]
  ring

/-! ### The objectivity-bound premises on the Shannon-pinned broadcast (s912)

The three oracle-level premises of `objectivity_geometrically_bounded`
(`hAL`, `hcap` at `L = H p`, `hne`) and the redundancy `R_δ = N`, each proved
ONCE here for every distribution `p`, so downstream witnesses
(`RegionCapacity.lean`) cite them instead of re-deriving them. -/

/-- Araki–Lieb direction at the oracle level on the Shannon-pinned broadcast:
    `S(ρ_S) − S(ρ_F) ≤ S(ρ_SF)` for every fragment. -/
theorem casBroadcastH_arakiLieb (N : ℕ) (p : FinDist (Fin 2)) (F : Finset (Fin N)) :
    (casBroadcastSetupH N p).system_entropy - (casBroadcastSetupH N p).S_fragment F ≤
      (casBroadcastSetupH N p).S_system_fragment F := by
  change H p - (if F = ∅ then (0 : ℝ) else H p) ≤ H p
  have := H_nonneg p
  split <;> linarith

/-- Capacity coupling at `L = H p`: a fragment's entropy is at most
    `|F| · H p`. -/
theorem casBroadcastH_cap (N : ℕ) (p : FinDist (Fin 2)) (F : Finset (Fin N)) :
    (casBroadcastSetupH N p).S_fragment F ≤ (F.card : ℝ) * H p := by
  change (if F = ∅ then (0 : ℝ) else H p) ≤ (F.card : ℝ) * H p
  have hH := H_nonneg p
  by_cases hFe : F = ∅
  · subst hFe; rw [if_pos rfl]; simp
  · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
      exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
    rw [if_neg hFe]; nlinarith

/-- Non-vacuity: a single fragment already meets the `(1-δ)` threshold (it sits
    on the classical plateau). -/
theorem casBroadcastH_ne (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (δ : ℝ) (hδ0 : 0 ≤ δ) :
    ∃ F : Finset (Fin N),
      fragmentMutualInfo (casBroadcastSetupH N p) F ≥
        (1 - δ) * (casBroadcastSetupH N p).system_entropy := by
  refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
  rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
  have := H_nonneg p
  change H p ≥ (1 - δ) * H p
  nlinarith

/-- The Shannon-pinned broadcast at any nondegenerate `p` has minimal
    sufficient fraction `1/N` (mirror of `casBroadcast_minSufficientFraction`,
    with `0 < H p` in place of `mixedQubit` positivity). -/
theorem casBroadcastH_minSufficientFraction (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    minSufficientFraction (casBroadcastSetupH N p) δ = 1 / N := by
  have hN0 : 0 < N := hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN0
  have hI_empty : fragmentMutualInfo (casBroadcastSetupH N p) ∅ = 0 := by
    change H p + (if (∅ : Finset (Fin N)) = ∅ then (0 : ℝ) else H p) - H p = 0
    rw [if_pos rfl]; ring
  have hmem : fragmentMutualInfo (casBroadcastSetupH N p) {(⟨0, hN0⟩ : Fin N)} ≥
      (1 - δ) * (casBroadcastSetupH N p).system_entropy := by
    rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
    change H p ≥ (1 - δ) * H p
    nlinarith
  unfold minSufficientFraction
  apply le_antisymm
  · apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · refine ⟨{(⟨0, hN0⟩ : Fin N)}, hmem, ?_⟩
      rw [Finset.card_singleton]
      norm_num
  · apply le_csInf
    · exact ⟨_, {(⟨0, hN0⟩ : Fin N)}, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      have hFe : F ≠ ∅ := by
        intro hFempty
        subst hFempty
        rw [hI_empty] at hF
        have hF' : (0 : ℝ) ≥ (1 - δ) * H p := hF
        have hpos := mul_pos (by linarith : (0:ℝ) < 1 - δ) hH
        linarith
      have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [div_le_div_iff₀ hN_pos hN_pos]
      exact mul_le_mul_of_nonneg_right hcard hN_pos.le

/-- **Redundancy of the Shannon-pinned broadcast**: `R_δ = N` for every
    nondegenerate `p` (mirror of `casBroadcast_redundancy`). -/
theorem casBroadcastH_redundancy (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetupH N p) δ = N := by
  unfold redundancy
  rw [casBroadcastH_minSufficientFraction N hN p hH δ hδ0 hδ1, one_div_one_div]

/-! ## Part V: The first computed von Neumann entropy of a named state

`mixedQubit` (ObjectivityBound.lean) has carried only POSITIVITY since
s841 — proved via non-purity, the value ln 2 never computed. The bridge
changes that: `mixedQubit` IS the diagonal density operator of the
uniform two-point distribution, so its entropy is `H` of that
distribution — `Real.log 2`, exactly. The stand-in every oracle-level
instance anchors to is now an evaluated quantity. -/

/-- The uniform two-point distribution, with a literal `1 / 2` so the
    identification with `mixedQubit` below is definitionally transparent.
    (Agrees with `uniformDist (Fin 2)` — see the inline test.) -/
noncomputable def uniformTwo : FinDist (Fin 2) where
  prob := fun _ => 1 / 2
  nonneg := fun _ => by norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

@[simp] lemma uniformTwo_prob (i : Fin 2) : uniformTwo.prob i = 1 / 2 := rfl

/-- Shannon entropy of the uniform bit: `H = log 2` (one bit, in nats). -/
theorem H_uniformTwo : H uniformTwo = Real.log 2 := by
  unfold H
  rw [Fin.sum_univ_two]
  simp only [uniformTwo_prob, Real.negMulLog, one_div, Real.log_inv]
  ring

/-- **The identification**: `mixedQubit` is the diagonal density operator
    of the uniform bit. Both operators multiply every coordinate by 1/2;
    `DensityOperator.op_injective` closes the rest by proof irrelevance. -/
theorem mixedQubit_eq_diagonal :
    mixedQubit = diagonalDensityOperator uniformTwo := by
  apply DensityOperator.op_injective
  refine LinearMap.ext fun x => ?_
  ext i
  change ((2⁻¹ : ℝ) : ℂ) * x i = ((1 / 2 : ℝ) : ℂ) * x i
  norm_num

/-- **The first computed von Neumann entropy of a named state in the
    tree**: `S(mixedQubit) = Real.log 2`, exactly. Until s858 the tree
    knew only `0 < S(mixedQubit)` (`mixedQubit_entropy_pos`, via
    non-purity); the diagonal bridge evaluates it. -/
theorem vonNeumannEntropy_mixedQubit :
    vonNeumannEntropy mixedQubit = Real.log 2 := by
  rw [mixedQubit_eq_diagonal, vonNeumannEntropy_diagonal, H_uniformTwo]

/-- The GHZ instance's entropy oracle, evaluated: the `system_entropy`
    every `broadcastQubitSetup` theorem is stated against equals
    `Real.log 2`. -/
theorem broadcastQubitSetup_system_entropy :
    broadcastQubitSetup.system_entropy = Real.log 2 := by
  change vonNeumannEntropy mixedQubit = Real.log 2
  exact vonNeumannEntropy_mixedQubit

-- The computed value agrees with the computation-free positivity route
-- (`mixedQubit_entropy_pos` is untouched; this rederives it).
example : 0 < vonNeumannEntropy mixedQubit := by
  rw [vonNeumannEntropy_mixedQubit]; exact Real.log_pos (by norm_num)

-- The literal-probability distribution IS the library uniform.
example : uniformTwo = uniformDist (Fin 2) := by
  ext i; simp [uniformDist]

-- And its entropy matches the library's log-card formula.
example : H uniformTwo = Real.log (Fintype.card (Fin 2)) := by
  rw [H_uniformTwo]; norm_num

/-! ### Inline tests (CLAUDE.md principle 6) -/

-- The bridge instantiates: the uniform diagonal state on ℂ² has entropy
-- log 2 — one bit, computed through the QUANTUM side.
example :
    vonNeumannEntropy (diagonalDensityOperator (uniformDist (Fin 2)))
      = Real.log 2 := by
  rw [vonNeumannEntropy_diagonal, H_uniform_eq_log_card]
  norm_num

-- A deterministic (one-hot) diagonal state is pure-entropy-zero.
example :
    vonNeumannEntropy (diagonalDensityOperator (dirac (0 : Fin 3))) = 0 := by
  rw [vonNeumannEntropy_diagonal, H_dirac]

-- The Shannon-pinned setup's entropy oracle at the uniform macro-bit.
example :
    (casBroadcastSetupH 3 (uniformDist (Fin 2))).system_entropy
      = Real.log 2 := by
  change H (uniformDist (Fin 2)) = Real.log 2
  rw [H_uniform_eq_log_card]
  norm_num

-- The diagonal operator acts as advertised on a coordinate vector.
example (p : FinDist (Fin 2)) :
    diagonalOp p (EuclideanSpace.basisFun (Fin 2) ℂ 0) 0
      = (p.prob 0 : ℂ) := by
  simp

#check @diagonalDensityOperator
#check @vonNeumannEntropy_diagonal
#check @casBroadcastSetupH
#check @casBroadcastH_plateau
#check @casBroadcastH_arakiLieb
#check @casBroadcastH_cap
#check @casBroadcastH_ne
#check @casBroadcastH_minSufficientFraction
#check @casBroadcastH_redundancy
#check @uniformTwo
#check @H_uniformTwo
#check @mixedQubit_eq_diagonal
#check @vonNeumannEntropy_mixedQubit
#check @broadcastQubitSetup_system_entropy

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.toMatrix_diagonalOp
assert_no_sorry QuantumDarwinism.charpoly_diagonalOp
assert_no_sorry QuantumDarwinism.vonNeumannEntropy_diagonal
assert_no_sorry QuantumDarwinism.casBroadcastH_plateau
assert_no_sorry QuantumDarwinism.casBroadcastH_arakiLieb
assert_no_sorry QuantumDarwinism.casBroadcastH_cap
assert_no_sorry QuantumDarwinism.casBroadcastH_ne
assert_no_sorry QuantumDarwinism.casBroadcastH_minSufficientFraction
assert_no_sorry QuantumDarwinism.casBroadcastH_redundancy
assert_no_sorry QuantumDarwinism.H_uniformTwo
assert_no_sorry QuantumDarwinism.mixedQubit_eq_diagonal
assert_no_sorry QuantumDarwinism.vonNeumannEntropy_mixedQubit
assert_no_sorry QuantumDarwinism.broadcastQubitSetup_system_entropy
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards.
-- The bridge routes around every project axiom: diagonalDensityOperator is
-- built from Mathlib alone, and the eigenvalue identification uses Mathlib's
-- spectral/charpoly API — nothing here touches strongSubadditivity
-- (axiom-discharged until session 919; now pure kernel) or any
-- PhysProof axiom.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel vonNeumannEntropy_diagonal
assert_pure_kernel casBroadcastH_plateau
assert_pure_kernel casBroadcastH_arakiLieb
assert_pure_kernel casBroadcastH_cap
assert_pure_kernel casBroadcastH_ne
assert_pure_kernel casBroadcastH_minSufficientFraction
assert_pure_kernel casBroadcastH_redundancy
assert_pure_kernel H_uniformTwo
assert_pure_kernel mixedQubit_eq_diagonal
assert_pure_kernel vonNeumannEntropy_mixedQubit
assert_pure_kernel broadcastQubitSetup_system_entropy
end PhysProof.QuantumDarwinism
-- ============================================================
