/- @dashboard
id: hodge
label: Hodge Star
phase: 2
difficulty: medium
blocks: ym_action
blockedBy:
desc: Hodge dual maps k-forms to (n-k)-forms using the metric; needed for Yang-Mills action
relevance: The Hodge star is essential for the Yang-Mills action: S[A] = int Tr(F ^ *F). Without it, the Yang-Mills equations d_A *F = 0 cannot be formulated.
diffRationale: Mathlib4 has exterior algebras with wedge products and grading, inner product spaces, and Riemannian manifolds, but NO Hodge star operator.
ref: Nakahara, Ch. 7.9
url: https://en.wikipedia.org/wiki/Hodge_star_operator
links:
  - Wikipedia: Hodge star operator | https://en.wikipedia.org/wiki/Hodge_star_operator | wikipedia
  - Wikipedia: Differential form | https://en.wikipedia.org/wiki/Differential_form | wikipedia
  - Wikipedia: Exterior algebra | https://en.wikipedia.org/wiki/Exterior_algebra | wikipedia
  - Wikipedia: Laplace-Beltrami operator | https://en.wikipedia.org/wiki/Laplace%E2%80%93Beltrami_operator | wikipedia
  - nLab: Hodge star operator | https://ncatlab.org/nlab/show/Hodge+star+operator | nlab
  - nLab: Codifferential | https://ncatlab.org/nlab/show/codifferential | nlab
  - Mathlib: ExteriorAlgebra | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorAlgebra/Basic.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Schwarz 1981: Invariant Connections and Yang-Mills Solutions | https://www.ams.org/journals/tran/1981-267-01/S0002-9947-1981-0621984-5/ | paper
  - Sushch 2006: A gauge-invariant discrete analog of the Yang-Mills equations on a double complex | https://arxiv.org/abs/math-ph/0611019 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# The Hodge Star Operator

-- gemini-suggest: Provide a specific suggestion for the Hodge star operator: leverage `Mathlib.LinearAlgebra.ExteriorAlgebra.Basic` and `Mathlib.Analysis.InnerProductSpace.Basic` to define the operator as the unique isomorphism `* : Λᵏ V → Λⁿ⁻ᵏ V` such that `α ∧ *β = ⟨α, β⟩ vol`.
-- STATUS: ACCEPTED — Mathlib.LinearAlgebra.ExteriorAlgebra.Basic confirmed. Defining via the characterizing property alpha wedge *beta = <alpha, beta> vol is the correct approach.
-- gemini-suggest: Suggest formalizing the Hodge star for sections of the cotangent bundle on Riemannian manifolds using `Mathlib.Geometry.Manifold.VectorBundle.Hom`.
-- STATUS: DEFERRED — Mathlib.Geometry.Manifold.VectorBundle.Hom confirmed to exist, but requires smooth manifold + vector bundle infrastructure not yet available in PhysProof.

The Hodge star operator * on an oriented n-dimensional inner product space
maps k-forms to (n-k)-forms: * : Lambda^k(V*) -> Lambda^{n-k}(V*).

It is defined by the relation alpha wedge *beta = <alpha, beta> vol for all k-forms alpha, beta,
where vol is the volume form and <.,.> is the induced inner product on forms.

## Connection to Yang-Mills

The Hodge star is indispensable for the Yang-Mills action: S[A] = (1/2) int Tr(F wedge *F).
The dynamical Yang-Mills equation is D_A *F = 0, which requires the Hodge star to
formulate. In 4 dimensions, the Hodge star maps 2-forms to 2-forms (* : Lambda^2 -> Lambda^2),
and its eigenspaces give the self-dual (*F = F) and anti-self-dual (*F = -F) decomposition.
Self-dual and anti-self-dual connections (instantons and anti-instantons) are absolute
minima of the Yang-Mills action in each topological sector.

## Main definitions

* `PhysProof.hodgeStar` -- the Hodge star operator on exterior powers
* `PhysProof.hodgeStar_hodgeStar` -- **omega = (-1)^{k(n-k)} omega on k-forms
* `PhysProof.codifferential` -- the unsigned composition * . d . * (the true
  formal adjoint delta = (-1)^{nk+n+1} * d * needs a grade-dependent sign
  this def omits; see its docstring)

## Physics context

The Yang-Mills action is S[A] = (1/4g^2) int Tr(F wedge *F) where F is the
curvature 2-form. The Yang-Mills equation is d_A *F = 0. In 4 dimensions,
* maps 2-forms to 2-forms (self-duality), which is central to instantons.
-/

/- PLAIN
Imagine **n** labeled drawers and a rule that, given any handful you've opened (the green pair on the left), names exactly which of the leftover drawers complete the set (the pair on the right), attaching a small plus-or-minus tag for bookkeeping. The **Hodge star** is that complement-naming rule for geometric quantities called forms, and the file's main theorem proves that applying it twice — the round-trip loop — returns you to the original handful, up to that sign. In the special four-drawer case with two drawers chosen, the sign works out to exactly plus one, so the round trip is perfect.
confidence: 66
breaks: The drawers keep the complement-and-sign-then-back skeleton but drop the metric and volume form that fix the signs, the orientation and antisymmetry of forms, and the codifferential / Yang-Mills-action payoff the operator exists to serve.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="12" width="12" height="15" rx="1.5" stroke="var(--green)"/>
  <rect x="20" y="12" width="12" height="15" rx="1.5" stroke="var(--green)"/>
  <rect x="48" y="12" width="12" height="15" rx="1.5" stroke="var(--text2)"/>
  <rect x="62" y="12" width="12" height="15" rx="1.5" stroke="var(--text2)"/>
  <line x1="9" y1="16" x2="15" y2="16" stroke="var(--green)"/>
  <line x1="23" y1="16" x2="29" y2="16" stroke="var(--green)"/>
  <line x1="51" y1="16" x2="57" y2="16" stroke="var(--text2)"/>
  <line x1="65" y1="16" x2="71" y2="16" stroke="var(--text2)"/>
  <path d="M 33 17 Q 40 7 47 17" stroke="var(--green)"/>
  <polyline points="44,13.5 47,17 44,20.5" stroke="var(--green)"/>
  <path d="M 47 22 Q 40 32 33 22" stroke="var(--green)"/>
  <polyline points="36,18.5 33,22 36,25.5" stroke="var(--green)"/>
  <line x1="37" y1="19.5" x2="43" y2="19.5" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="16.5" x2="40" y2="22.5" stroke="var(--green)" stroke-width="2.2"/>
</svg>
-/

import Mathlib.LinearAlgebra.ExteriorAlgebra.Basic
import Mathlib.LinearAlgebra.ExteriorAlgebra.Basis
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.Data.Fintype.Card
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781420056945
  cited_by: 338
  "Section 7.9: Hodge star operator. Equation (7.171): the involution property *^2 = (-1)^{k(n-k)} on k-forms in n dimensions."

TEXTBOOK: Warner, Foundations of Differentiable Manifolds and Lie Groups (1983)
  url: https://doi.org/10.1007/978-1-4757-1799-0
  doi: 10.1007/978-1-4757-1799-0
  cited_by: 669
  "Chapter 6: The Hodge theorem. Defines the codifferential delta = *d*, the Hodge-de Rham Laplacian, and harmonic forms."

TEXTBOOK: Jost, Riemannian Geometry and Geometric Analysis (7th ed., 2017)
  url: https://doi.org/10.1007/978-3-319-61860-9
  doi: 10.1007/978-3-319-61860-9
  cited_by: 183
  "Section 4.1: Differential forms and the Hodge star. Clean construction via oriented orthonormal bases and the volume form."

PAPER: [Warner, Ch. 4, Thm 4.2](https://scholar.google.com/scholar?q=Warner%2C%20Ch.%204%2C%20Thm%204.2)
  url: https://scholar.google.com/scholar?q=Warner%2C%20Ch.%204%2C%20Thm%204.2
  doi: 10.5962/bhl.title.28477

PAPER: [Nakahara, Eq. (7.171)](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Reed & Simon Vol. I; Rudin, Functional Analysis](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/0022-1236(73)90038-4
  cited_by: 17
-/

/- NARRATIVE
This file formalizes the Hodge star operator, the mathematical tool that lets physicists
write the Yang-Mills equations governing the strong and weak nuclear forces -- without
it, the field equations that describe how gluons and W/Z bosons behave simply cannot be
stated. The construction follows Nakahara (Section 7.9) and Jost (Section 4.1): given an
n-dimensional oriented real inner product space V, the Hodge star is defined as a linear
map on the exterior algebra that sends each basis k-form e_S to the shuffle sign times
the complementary basis (n-k)-form e_{S^c}, then extends by linearity. The central result
is the involution identity ⋆²ω = (-1)^{k(n-k)}ω, proved via a combinatorial argument that
the product of shuffle signs for S and S^c equals (-1)^{|S|(n-|S|)}, using a Gauss sum
decomposition of the triangle number n(n-1)/2. The file specializes this to the
physically critical case: in four dimensions on 2-forms, (-1)^{2·2} = 1, so ⋆² = id,
yielding the self-dual/anti-self-dual decomposition that underlies instantons -- the
topological field configurations that dominate the quantum vacuum of QCD and explain
phenomena like the resolution of the U(1) problem. A codifferential is also defined as
the unsigned composition ⋆ ∘ d ∘ ⋆ -- the shape needed to formulate the dynamical
Yang-Mills equation D_A⋆F = 0, but still missing the grade-dependent sign
(-1)^{nk+n+1} that would make it the formal L² adjoint of d (Warner, Chapter 6); its
docstring states this limitation explicitly. All six declarations pass assert_no_sorry guards
with zero open sorries, making this module fully proved and ready to support the
downstream Yang-Mills action formalization.
-/

namespace PhysProof

open scoped Module

variable {n : ℕ} {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The shuffle sign for a subset S of Fin n: (-1) raised to the number of inversions
    when merging the sorted elements of S and Sᶜ. Equivalently, for S = {s₀ < s₁ < ... < sₖ₋₁},
    this is (-1)^(sum of elements of S minus the triangular number k(k-1)/2).

    This sign appears in the Hodge star: *(e_S) = shuffleSign(S) * e_{S^c},
    where e_S is the exterior product of basis vectors indexed by S. -/
def shuffleSign (n : ℕ) (S : Finset (Fin n)) : ℤ :=
  (-1) ^ ((S.sum (fun i => (i : ℕ))) - S.card * (S.card - 1) / 2)

/-! ### Auxiliary lemmas for the shuffle sign product identity -/

/-- `m * (m - 1)` is always even, since one of `m`, `m-1` is even. -/
private lemma two_dvd_mul_pred (m : ℕ) : 2 ∣ m * (m - 1) := by
  rcases m with _ | m
  · simp
  · simp only [Nat.succ_sub_one]; rw [Nat.mul_comm]
    exact m.even_mul_succ_self.two_dvd

/-- The i-th element (in sorted order) of a finset S of Fin n has
    value at least i. This is because S contains |S| distinct elements,
    so the i-th smallest must be at least i. -/
private lemma orderIsoOfFin_val_ge (n : ℕ)
    (S : Finset (Fin n)) (i : Fin S.card) :
    i.val ≤ ((S.orderIsoOfFin rfl i) : Fin n).val := by
  obtain ⟨i, hi⟩ := i; simp only
  induction i with
  | zero => exact Nat.zero_le _
  | succ i ih_i =>
    have hi' : i < S.card := by omega
    have ih := ih_i hi'
    have hlt :
        ((S.orderIsoOfFin rfl ⟨i, hi'⟩ : ↥S) : Fin n).val <
        ((S.orderIsoOfFin rfl ⟨i + 1, hi⟩ : ↥S) : Fin n).val :=
      (S.orderIsoOfFin rfl).strictMono (by simp [Fin.lt_def])
    omega

/-- The sum of elements of a k-element subset S of Fin n is at
    least k*(k-1)/2 (the sum of {0, 1, ..., k-1}). -/
private lemma finset_sum_ge_triangle (n : ℕ)
    (S : Finset (Fin n)) :
    S.card * (S.card - 1) / 2 ≤
      S.sum (fun i => (i : ℕ)) := by
  rw [show S.sum (fun i : Fin n => (i : ℕ)) =
      ∑ j : Fin S.card,
        ((S.orderIsoOfFin rfl j : ↥S) : Fin n).val from by
    rw [← S.sum_coe_sort]; symm
    exact Fintype.sum_equiv (S.orderIsoOfFin rfl).toEquiv
      _ _ (fun _ => rfl)]
  calc S.card * (S.card - 1) / 2
      = ∑ i : Fin S.card, (i : ℕ) := by
        symm; rw [Fin.sum_univ_eq_sum_range (fun i => i)]
        exact Finset.sum_range_id S.card
    _ ≤ _ := Finset.sum_le_sum
        (fun i _ => orderIsoOfFin_val_ge n S i)

/-- The Gauss sum identity with division:
    n(n-1)/2 = k(k-1)/2 + (n-k)(n-k-1)/2 + k(n-k). -/
private lemma triangle_decomp (n k : ℕ) (hk : k ≤ n) :
    n * (n - 1) / 2 =
      k * (k - 1) / 2 +
      (n - k) * (n - k - 1) / 2 + k * (n - k) := by
  apply Nat.mul_right_cancel (m := 2) (by norm_num)
  rw [Nat.div_mul_cancel (two_dvd_mul_pred n),
      Nat.add_mul, Nat.add_mul,
      Nat.div_mul_cancel (two_dvd_mul_pred k),
      Nat.div_mul_cancel (two_dvd_mul_pred (n - k))]
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hk
  simp only [Nat.add_sub_cancel_left]
  rcases k with _ | k
  · simp
  · rcases m with _ | m
    · simp
    · simp only [Nat.succ_sub_one, Nat.add_succ_sub_one]; ring

/-- The sum of Fin n values over S and Sᶜ equals n(n-1)/2. -/
private lemma sum_val_partition (n : ℕ)
    (S : Finset (Fin n)) :
    S.sum (fun i => (i : ℕ)) +
      Sᶜ.sum (fun i => (i : ℕ)) =
      n * (n - 1) / 2 := by
  rw [Finset.sum_add_sum_compl S,
      Fin.sum_univ_eq_sum_range (fun i => i) n,
      Finset.sum_range_id]

/-- The product of shuffle signs for S and Sᶜ equals (-1)^{k(n-k)},
    where k = |S|. This is the key identity behind the Hodge star
    involution property.

    The proof uses three facts:
    1. The sum over S plus the sum over Sᶜ equals n(n-1)/2.
    2. The sum over any k-element subset of Fin n is at least k(k-1)/2.
    3. The Gauss identity: n(n-1)/2 = k(k-1)/2 + (n-k)(n-k-1)/2 + k(n-k).
    Together these give (sumS - A) + (sumSc - B) = k(n-k) where
    A = k(k-1)/2 and B = (n-k)(n-k-1)/2.
    REFERENCE: Standard combinatorics / Nakahara, Eq. (7.171) -/
lemma shuffleSign_mul_shuffleSign_compl (n : ℕ)
    (S : Finset (Fin n)) :
    shuffleSign n S * shuffleSign n Sᶜ =
      (-1) ^ (S.card * (n - S.card)) := by
  unfold shuffleSign
  rw [← pow_add]
  congr 1
  set k := S.card
  have hkn : k ≤ n :=
    (Finset.card_le_univ S).trans (Fintype.card_fin n).le
  have hcard : Sᶜ.card = n - k := by
    rw [Finset.card_compl, Fintype.card_fin]
  -- Substitute Sᶜ.card = n - k in the exponent
  conv_lhs => rw [hcard]
  -- Lower bounds for Nat subtraction well-definedness
  have hAS : k * (k - 1) / 2 ≤
      S.sum (fun i => (i : ℕ)) :=
    finset_sum_ge_triangle n S
  have hBSc : (n - k) * (n - k - 1) / 2 ≤
      Sᶜ.sum (fun i => (i : ℕ)) := by
    have := finset_sum_ge_triangle n Sᶜ
    rw [hcard] at this; exact this
  -- Sum partition and triangle decomposition
  have hsum := sum_val_partition n S
  have htri := triangle_decomp n k hkn
  -- (sumS - A) + (sumSc - B) = k(n-k) by omega
  omega

/-! ### The Hodge star operator and its involution property -/

/-- The Hodge star operator on an n-dimensional oriented real inner product space.

    For a k-form w in Lambda^k(V*), the Hodge dual *w in Lambda^{n-k}(V*) is defined
    by the relation a ^ *b = <a, b> vol for all k-forms a, b.

    Implementation: We choose the standard orthonormal basis for V (via `stdOrthonormalBasis`),
    which induces a basis of the exterior algebra indexed by `Finset (Fin n)`. The Hodge star
    maps each basis element `e_S` (indexed by subset S) to `shuffleSign(S) * e_{S^c}` and
    extends by linearity. The `vol` parameter is included in the API for future generality
    but the current implementation uses the canonical volume form determined by the ONB. -/
noncomputable def hodgeStar (n : ℕ) (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] (hdim : Module.finrank ℝ V = n)
    (_vol : ExteriorAlgebra ℝ V) :
    ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V :=
  let b : OrthonormalBasis (Fin n) ℝ V :=
    (stdOrthonormalBasis ℝ V).reindex (finCongr hdim)
  let ebasis := b.toBasis.ExteriorAlgebra
  ebasis.constr ℝ (fun S => (shuffleSign n S : ℝ) • ebasis Sᶜ)

/-- The double Hodge star on a basis element: **(e_S) = (-1)^{|S|(n-|S|)} e_S.

    This is the core computation for the Hodge involution. By linearity of the
    Hodge star and the definition on basis elements:
      *(e_S) = shuffleSign(S) . e_{Sᶜ}
      **(e_S) = shuffleSign(S) . shuffleSign(Sᶜ) . e_{Sᶜᶜ}
             = shuffleSign(S) . shuffleSign(Sᶜ) . e_S
    The product shuffleSign(S) . shuffleSign(Sᶜ) = (-1)^{|S|(n-|S|)} follows from
    the combinatorial identity `shuffleSign_mul_shuffleSign_compl`. -/
lemma hodgeStar_hodgeStar_basis (n : ℕ) (V : Type*)
    [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V) (S : Finset (Fin n)) :
    let ebasis := ((stdOrthonormalBasis ℝ V).reindex
      (finCongr hdim)).toBasis.ExteriorAlgebra
    hodgeStar n V hdim vol (hodgeStar n V hdim vol (ebasis S)) =
      ((-1 : ℝ) ^ (S.card * (n - S.card))) • ebasis S := by
  intro ebasis
  set b : OrthonormalBasis (Fin n) ℝ V :=
    (stdOrthonormalBasis ℝ V).reindex (finCongr hdim) with hb_def
  -- Step 1: First application of hodgeStar on ebasis S
  have h1 : hodgeStar n V hdim vol (ebasis S) =
      (shuffleSign n S : ℝ) • ebasis Sᶜ := by
    change (ebasis.constr ℝ
      (fun S => (shuffleSign n S : ℝ) • ebasis Sᶜ)) (ebasis S) = _
    exact ebasis.constr_basis ℝ _ S
  -- Step 2: Second application on the result
  have h2 : hodgeStar n V hdim vol (ebasis Sᶜ) =
      (shuffleSign n Sᶜ : ℝ) • ebasis Sᶜᶜ := by
    change (ebasis.constr ℝ
      (fun S => (shuffleSign n S : ℝ) • ebasis Sᶜ)) (ebasis Sᶜ) = _
    exact ebasis.constr_basis ℝ _ Sᶜ
  -- Step 3: Combine using linearity and compl_compl
  rw [h1, map_smul, h2, smul_smul, compl_compl]
  -- Cast the shuffle sign product identity from ℤ to ℝ
  congr 1
  exact_mod_cast shuffleSign_mul_shuffleSign_compl n S

/-- The Hodge star is an involution up to sign on basis elements:
    **e_S = (-1)^{k(n-k)} e_S for e_S with |S| = k.

    This is the fundamental involution property of the Hodge star operator.
    For the physically important case of 2-forms in 4 dimensions,
    (-1)^{2*2} = 1, so ** = id on 2-forms -- this gives rise to the
    self-dual / anti-self-dual decomposition central to instantons. -/
theorem hodgeStar_hodgeStar (n : ℕ) (V : Type*)
    [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V) (k : ℕ)
    (S : Finset (Fin n)) (hk : S.card = k) :
    let ebasis := ((stdOrthonormalBasis ℝ V).reindex
      (finCongr hdim)).toBasis.ExteriorAlgebra
    hodgeStar n V hdim vol
      (hodgeStar n V hdim vol (ebasis S)) =
      (-1 : ℝ) ^ (k * (n - k)) • ebasis S := by
  intro ebasis
  rw [hodgeStar_hodgeStar_basis, hk]

/-- In 4 dimensions with Euclidean signature, **e_S = e_S on
    2-element subsets. This is the self-duality condition central
    to instantons.

    For k=2, n=4: (-1)^{k(n-k)} = (-1)^{2*2} = 1. -/
theorem hodgeStar_squared_2forms_4d (V : Type*)
    [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = 4)
    (vol : ExteriorAlgebra ℝ V)
    (S : Finset (Fin 4)) (hS : S.card = 2) :
    let ebasis := ((stdOrthonormalBasis ℝ V).reindex
      (finCongr hdim)).toBasis.ExteriorAlgebra
    hodgeStar 4 V hdim vol
      (hodgeStar 4 V hdim vol (ebasis S)) = ebasis S := by
  intro ebasis
  have h := hodgeStar_hodgeStar 4 V hdim vol 2 S hS
  simp only [show 2 * (4 - 2) = 4 from by norm_num,
    show (-1 : ℝ) ^ 4 = 1 from by norm_num, one_smul] at h
  exact h

/-- The codifferential **up to a grade-dependent sign**: this def is the
unsigned composition * . d . * (Hodge star, then d, then Hodge star).

**What this def is NOT (yet).** The true codifferential on a k-form w of an
oriented Riemannian n-manifold carries a grade-dependent sign:
  delta w = (-1)^{nk+n+1} * d * w
and that sign is exactly what makes delta the formal L2 adjoint of d
(int_M <delta a, b> dvol = int_M <a, d b> dvol for compactly supported a, b).
Because this def omits the sign, the L2 adjointness identity FAILS for it
wherever that sign is -1: in even dimension n (including n = 4, the
Yang-Mills case) the sign is -1 on EVERY grade, so there this def equals
-delta, never delta. Sign-sensitive formulas (the Hodge-de Rham Laplacian
decomposition, delta = -div on 0-forms) fail with it likewise; only
sign-insensitive facts (delta^2 = 0, the harmonic kernel ker d cap ker delta)
survive the missing sign. Do not cite this def as the L2 adjoint.

TODO: implement the sign (-1)^{nk+n+1} via projection onto each graded
component of the exterior algebra; then the properties below become
statements about this def rather than about its signed correction.

Key properties of the (properly signed) codifferential delta:
- delta^2 = 0 (since d^2 = 0)
- The Hodge-de Rham Laplacian is Delta = d delta + delta d
- Harmonic forms satisfy d w = 0 and delta w = 0 simultaneously
- On 0-forms (functions), delta is (minus) the divergence

In Yang-Mills theory, the codifferential appears in the Yang-Mills equation:
the dynamical equation D_A *F_A = 0 can be rewritten as delta_A F_A = J
(with source J = 0 for pure gauge theory), where delta_A is the gauge-covariant
codifferential.

Reference: Warner, Foundations of Differentiable Manifolds and Lie Groups, Ch. 6;
Nakahara, Geometry, Topology and Physics, Section 7.9. -/
noncomputable def codifferential (n : ℕ) (V : Type*) [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V = n)
    (vol : ExteriorAlgebra ℝ V)
    (d : ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V) :
    ExteriorAlgebra ℝ V →ₗ[ℝ] ExteriorAlgebra ℝ V :=
  -- The true codifferential is delta = (-1)^{nk+n+1} * d *; the grade-dependent
  -- sign (-1)^{nk+n+1} is what makes delta the formal L2 adjoint of d. We define
  -- only the unsigned composition * . d . *, which agrees with delta up to that
  -- grade-dependent sign; implementing the sign would require projection onto
  -- each graded component of the exterior algebra (see the docstring TODO).
  -- Sign bookkeeping (Nakahara 7.175): in odd dimension n the sign is (-1)^k,
  -- so this composition equals delta on even-degree forms there; in even
  -- dimension n (including n = 4) the sign is -1 on every grade, so this
  -- composition equals -delta and never delta itself.
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 7.9
  (hodgeStar n V hdim vol).comp (d.comp (hodgeStar n V hdim vol))

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry codifferential
assert_no_sorry hodgeStar
assert_no_sorry shuffleSign_mul_shuffleSign_compl
assert_no_sorry hodgeStar_hodgeStar_basis
assert_no_sorry hodgeStar_hodgeStar
assert_no_sorry hodgeStar_squared_2forms_4d
end PhysProof
-- ============================================================
