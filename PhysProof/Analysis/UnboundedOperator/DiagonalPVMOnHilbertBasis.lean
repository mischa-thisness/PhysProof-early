/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The diagonal projection-valued measure on a Hilbert basis (s717)

First rung of the spectral-theorem tie `E(S) = 1_S(T)` — the construction the
CPT ladder (s711 → s714 → s716) and the retirement of `spectral_theorem_axiom`
(deleted s797) both waited on in s717 —
built where the in-house arc is strongest: the diagonal model. Given a Hilbert
basis `b : HilbertBasis ι ℂ H` and a real symbol `lam : ι → ℝ`, the map

    S ↦ diagOnBasis b (indicator of {i | lam i ∈ S}) —

"multiply the i-th coordinate by 1 if `lam i ∈ S`, else 0" — is proved to be a
genuine `ProjectionValuedMeasure`:

* each value is an honest `OrthogonalProjection` (idempotent by
  `indicator · indicator = indicator`; self-adjoint by the real-symbol
  transport `diagOnBasis_isSelfAdjoint`);
* `proj ∅ = 0`, `proj univ = id`, `proj (S ∩ T) = proj S ∘ proj T`
  (the indicator algebra, read through `b.repr`);
* **σ-additivity** — the analytic content: for pairwise-disjoint Borel
  sets the partial sums of projections converge strongly to the
  projection of the union. Proof: finite additivity collapses the
  partial sum to `proj (⋃_{k<n} f k)`; the deficit is the diagonal
  operator of the *tail* indicator, whose coordinates vanish pointwise
  (each covered index is claimed by exactly one set, by disjointness);
  an ε/Finset argument against `lp.hasSum_norm` (Parseval mass) kills
  the tail in norm.

The tie this delivers, honestly scoped: `diagPVM b lam` IS the spectral
measure of the diagonal operator with symbol `lam` in the indicator sense —
`(diagPVM b lam).proj S` is *by construction* `1_S(diag lam)` read
coordinatewise. The two follow-ups this file named in s717 have since landed
in other modules, in these forms: the functional-calculus identity for bounded
continuous `f`, `integralBoundedContinuous (diagPVM b lam) f = diagOnBasis b
(f ∘ lam)` (`integralBoundedContinuous_diagPVM`, DiagonalFunctionalCalculus.lean,
s718), and the general self-adjoint case at Borel grade
(`BoundedTransformLift.spectral_theoremB`, SpectralUniqueness.lean, s781).
`spectral_theorem_axiom` was deleted in s797.

Charter Layer 1 — unbounded-operator spectral theory (the spectral-theorem
stratum). No axiom, no sorry.

## References
* Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.2-3 —
  spectral measures of multiplication operators; the diagonal model as
  the normal form of the spectral theorem.
* Conway, *A Course in Functional Analysis*, IX.2, X.4.
-/

/- @dashboard
id: diagonal_pvm_hb
label: Diagonal PVM (DiagonalPVMOnHilbertBasis)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Constructs diagPVM b lam, the map S ↦ 1_S(diag lam) sending a Borel set to the diagonal indicator operator, and proves it is a genuine ProjectionValuedMeasure — orthogonal projections, the indicator set algebra, and σ-additivity as strong convergence of partial sums via a Parseval-tail ε-Finset argument (tendsto_mulLp_norm_zero).
relevance: First fully-constructed instance in the repository of the spectral-theorem tie E(S) = 1_S(T): by construction diagPVM's projection of S keeps exactly the coordinates with lam i ∈ S, and diagPVM_singleton_repr shows E({r}) is the eigenprojection. Scoped to the diagonal model. The two follow-ups it named in s717 have since landed elsewhere: the continuous functional-calculus identity (integralBoundedContinuous_diagPVM, DiagonalFunctionalCalculus.lean, s718) and the general self-adjoint case at Borel grade (BoundedTransformLift.spectral_theoremB, SpectralUniqueness.lean, s781). spectral_theorem_axiom was deleted in s797. Built in s717 as the rung the CPT ladder and the general-case spectral program stand on.
ref: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalAdjointOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# The diagonal projection-valued measure

`diagPVM b lam` sends a Borel set `S` to the diagonal operator of the indicator
symbol — by construction `1_S` of the diagonal operator, read coordinatewise —
and is proved to satisfy every PVM law, including σ-additivity by an ε-Finset
argument against the Parseval mass. The spectral measure of the diagonal model,
stated and proved there only. The general self-adjoint case is proved elsewhere
at Borel grade: `BoundedTransformLift.spectral_theoremB`
(PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean, s781) gives every
self-adjoint `T` on a nontrivial complex Hilbert space exactly one `BorelPVM`
`E` (projections on measurable sets only) with `RepresentsBW T hsa E`. It makes
no claim at the all-sets `ProjectionValuedMeasure` grade that `diagPVM` uses.
Built in s717; sorry-free, no axioms.
-/
/- PLAIN
Think of a soundboard where each channel i carries a numeric label. For every set S of label values there is a filter that passes the channels whose label falls in S and mutes the rest; the file proves this family of filters is a genuine **projection-valued measure**: filtering twice equals filtering once, disjoint filters combine by addition, and infinitely many disjoint filters still add up correctly in the limit.
confidence: 85
breaks: the limit sense is strong operator convergence controlled by a Parseval tail estimate, finer than everyday adding up
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="58" x2="72" y2="58" stroke="var(--text3)"/>
  <circle cx="18" cy="58" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="30" cy="58" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="44" cy="58" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="60" cy="58" r="2" fill="var(--text2)" stroke="none"/>
  <rect x="24" y="46" width="26" height="20" rx="3" stroke="var(--amber)"/>
  <text x="26" y="42" font-size="7" fill="var(--amber)" stroke="none">is weight in V?</text>
  <path d="M12 22 L20 30 L34 14" stroke="var(--green)" stroke-width="2.4"/>
  <text x="40" y="24" font-size="7" fill="var(--green)" stroke="none">projector answers</text>
  <text x="10" y="76" font-size="7" fill="var(--text3)" stroke="none">a measure whose values are projections</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalAdjointOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Util.AssertNoSorry

open scoped ENNReal
open Filter Function

namespace PhysProof

namespace UnboundedOperator

variable {ι : Type*} [Nonempty ι] {H : Type*} [NormedAddCommGroup H]
  [InnerProductSpace ℂ H]

/-! ### The indicator symbol and its algebra -/

/-- The **indicator symbol** of a Borel set `S` along the eigenvalue map
    `lam`: the `ι`-indexed 0/1 sequence that is `1` exactly where
    `lam i ∈ S`. `diagOnBasis` of this symbol is "`1_S` of the diagonal
    operator", read coordinatewise. -/
noncomputable def indSymbol (lam : ι → ℝ) (S : Set ℝ) : ι → ℂ :=
  fun i => Set.indicator S (fun _ => (1 : ℂ)) (lam i)

lemma indSymbol_apply_mem {lam : ι → ℝ} {S : Set ℝ} {i : ι} (h : lam i ∈ S) :
    indSymbol lam S i = 1 := Set.indicator_of_mem h _

lemma indSymbol_apply_notMem {lam : ι → ℝ} {S : Set ℝ} {i : ι} (h : lam i ∉ S) :
    indSymbol lam S i = 0 := Set.indicator_of_notMem h _

lemma indSymbol_norm_le (lam : ι → ℝ) (S : Set ℝ) :
    ∀ i, ‖indSymbol lam S i‖ ≤ 1 := by
  intro i
  by_cases h : lam i ∈ S
  · rw [indSymbol_apply_mem h]; simp
  · rw [indSymbol_apply_notMem h]; simp

lemma indSymbol_star (lam : ι → ℝ) (S : Set ℝ) :
    ∀ i, star (indSymbol lam S i) = indSymbol lam S i := by
  intro i
  by_cases h : lam i ∈ S
  · rw [indSymbol_apply_mem h]; simp
  · rw [indSymbol_apply_notMem h]; simp

/-- The indicator algebra: pointwise product = indicator of the
    intersection. -/
lemma indSymbol_mul (lam : ι → ℝ) (S T : Set ℝ) (i : ι) :
    indSymbol lam S i * indSymbol lam T i = indSymbol lam (S ∩ T) i := by
  by_cases hS : lam i ∈ S <;> by_cases hT : lam i ∈ T
  · rw [indSymbol_apply_mem hS, indSymbol_apply_mem hT,
      indSymbol_apply_mem (Set.mem_inter hS hT)]; ring
  · rw [indSymbol_apply_mem hS, indSymbol_apply_notMem hT,
      indSymbol_apply_notMem (S := S ∩ T) (fun h => hT h.2)]; ring
  · rw [indSymbol_apply_notMem hS, indSymbol_apply_mem hT,
      indSymbol_apply_notMem (S := S ∩ T) (fun h => hS h.1)]; ring
  · rw [indSymbol_apply_notMem hS, indSymbol_apply_notMem hT,
      indSymbol_apply_notMem (S := S ∩ T) (fun h => hS h.1)]; ring

/-- Additivity of the indicator symbol on a disjoint union. -/
lemma indSymbol_union_disjoint (lam : ι → ℝ) {S T : Set ℝ}
    (hST : Disjoint S T) (i : ι) :
    indSymbol lam (S ∪ T) i = indSymbol lam S i + indSymbol lam T i := by
  by_cases hS : lam i ∈ S
  · have hT : lam i ∉ T := fun hT => Set.disjoint_iff.mp hST ⟨hS, hT⟩
    rw [indSymbol_apply_mem (Set.mem_union_left _ hS),
      indSymbol_apply_mem hS, indSymbol_apply_notMem hT, add_zero]
  · by_cases hT : lam i ∈ T
    · rw [indSymbol_apply_mem (Set.mem_union_right _ hT),
        indSymbol_apply_notMem hS, indSymbol_apply_mem hT, zero_add]
    · rw [indSymbol_apply_notMem (S := S ∪ T) (fun h => h.elim hS hT),
        indSymbol_apply_notMem hS, indSymbol_apply_notMem hT, add_zero]

/-- Subtractivity on a set difference (for `T ⊆ S`). -/
lemma indSymbol_diff (lam : ι → ℝ) {S T : Set ℝ} (hTS : T ⊆ S) (i : ι) :
    indSymbol lam (S \ T) i = indSymbol lam S i - indSymbol lam T i := by
  by_cases hT : lam i ∈ T
  · rw [indSymbol_apply_notMem (S := S \ T) (fun h => h.2 hT),
      indSymbol_apply_mem (hTS hT), indSymbol_apply_mem hT, sub_self]
  · by_cases hS : lam i ∈ S
    · rw [indSymbol_apply_mem ((Set.mem_diff _).mpr ⟨hS, hT⟩),
        indSymbol_apply_mem hS, indSymbol_apply_notMem hT, sub_zero]
    · rw [indSymbol_apply_notMem (S := S \ T) (fun h => hS h.1),
        indSymbol_apply_notMem hS, indSymbol_apply_notMem hT, sub_zero]

/-! ### Coordinatewise extensionality and algebra of `diagOnBasis` -/

/-- Two vectors with the same basis coordinates are equal. -/
lemma eq_of_repr_eq (b : HilbertBasis ι ℂ H) {y z : H}
    (h : ∀ i, (b.repr y : ∀ _ : ι, ℂ) i = (b.repr z : ∀ _ : ι, ℂ) i) : y = z := by
  have : b.repr y = b.repr z := lp.ext (funext h)
  exact b.repr.injective this

/-- Composition of diagonal operators multiplies the symbols
    (coordinatewise form). -/
lemma diagOnBasis_comp_apply (b : HilbertBasis ι ℂ H) (c d : ι → ℂ)
    (M N : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (hN : ∀ i, ‖d i‖ ≤ N) (x : H) (i : ι) :
    (b.repr (diagOnBasis b c M hM (diagOnBasis b d N hN x)) : ∀ _ : ι, ℂ) i
      = (c i * d i) * (b.repr x : ∀ _ : ι, ℂ) i := by
  rw [diagOnBasis_repr_apply, diagOnBasis_repr_apply, mul_assoc]

/-- Pointwise-equal bounded symbols give the same diagonal operator. -/
lemma diagOnBasis_congr_symbol (b : HilbertBasis ι ℂ H) {c d : ι → ℂ}
    {M N : ℝ} (hM : ∀ i, ‖c i‖ ≤ M) (hN : ∀ i, ‖d i‖ ≤ N)
    (h : ∀ i, c i = d i) (x : H) :
    diagOnBasis b c M hM x = diagOnBasis b d N hN x := by
  refine eq_of_repr_eq b (fun i => ?_)
  rw [diagOnBasis_repr_apply, diagOnBasis_repr_apply, h]

/-- Additivity of the diagonal operator in the symbol (pointwise form). -/
lemma diagOnBasis_add_symbol (b : HilbertBasis ι ℂ H) (c d : ι → ℂ)
    (M N : ℝ) (hM : ∀ i, ‖c i‖ ≤ M) (hN : ∀ i, ‖d i‖ ≤ N) (x : H) :
    diagOnBasis b (fun i => c i + d i) (M + N)
        (fun i => le_trans (norm_add_le _ _) (add_le_add (hM i) (hN i))) x
      = diagOnBasis b c M hM x + diagOnBasis b d N hN x := by
  refine eq_of_repr_eq b (fun i => ?_)
  rw [diagOnBasis_repr_apply, map_add]
  simp only [lp.coeFn_add, Pi.add_apply, diagOnBasis_repr_apply]
  ring

/-! ### The diagonal spectral projections -/

variable [CompleteSpace H]

/-- **The diagonal spectral projection** `E(S) = 1_S(diag lam)`:
    multiplication of the `i`-th coordinate by `1` if `lam i ∈ S`, by
    `0` otherwise. An honest `OrthogonalProjection`. -/
noncomputable def diagProj (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (S : Set ℝ) : OrthogonalProjection H where
  toClm := diagOnBasis b (indSymbol lam S) 1 (indSymbol_norm_le lam S)
  idempotent := by
    ext x
    refine eq_of_repr_eq b (fun i => ?_)
    rw [ContinuousLinearMap.comp_apply, diagOnBasis_comp_apply,
      diagOnBasis_repr_apply, indSymbol_mul, Set.inter_self]
  self_adjoint := by
    intro x y
    have hsa : _root_.IsSelfAdjoint (diagOnBasis b (indSymbol lam S) 1
        (indSymbol_norm_le lam S)) :=
      diagOnBasis_isSelfAdjoint b _ 1 _ (indSymbol_star lam S)
    calc @inner ℂ H _ (diagOnBasis b (indSymbol lam S) 1
          (indSymbol_norm_le lam S) x) y
        = @inner ℂ H _ ((ContinuousLinearMap.adjoint
            (diagOnBasis b (indSymbol lam S) 1 (indSymbol_norm_le lam S))) x) y := by
          rw [hsa.adjoint_eq]
      _ = @inner ℂ H _ x (diagOnBasis b (indSymbol lam S) 1
            (indSymbol_norm_le lam S) y) :=
          ContinuousLinearMap.adjoint_inner_left _ y x

@[simp] lemma diagProj_repr_apply (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (S : Set ℝ) (x : H) (i : ι) :
    (b.repr ((diagProj b lam S).toClm x) : ∀ _ : ι, ℂ) i
      = indSymbol lam S i * (b.repr x : ∀ _ : ι, ℂ) i :=
  diagOnBasis_repr_apply b _ 1 _ x i

/-! ### The lp tail lemma — the analytic heart of σ-additivity -/

/-- **Vanishing-tail lemma.** For `f₀ ∈ ℓ²` and a sequence of 0/1-bounded
    symbols `χ n` that vanish pointwise eventually (each coordinate is
    claimed by at most finitely many `n`), the multiplication operators
    kill `f₀` in the limit: `‖mulLp (χ n) f₀‖ → 0`. The ε/Finset
    argument against the Parseval mass `lp.hasSum_norm`. -/
lemma tendsto_mulLp_norm_zero (f₀ : lp (fun _ : ι => ℂ) 2)
    (χ : ℕ → ι → ℂ) (hbdd : ∀ n i, ‖χ n i‖ ≤ 1)
    (hvanish : ∀ i, ∃ N, ∀ n ≥ N, χ n i = 0) :
    Tendsto (fun n => ‖mulLp (E := fun _ : ι => ℂ) (χ n) 1 (hbdd n) f₀‖)
      atTop (nhds 0) := by
  have h2 : (0 : ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  set g : ι → ℝ := fun i => ‖(f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal with hg_def
  have hg_nonneg : ∀ i, 0 ≤ g i := fun i => by
    simp only [hg_def]; positivity
  have hsummable : Summable g := (lp.hasSum_norm h2 f₀).summable
  rw [Metric.tendsto_atTop]
  intro ε hε
  have hε2 : (0 : ℝ) < ε ^ (2 : ℝ≥0∞).toReal := Real.rpow_pos_of_pos hε _
  -- A Finset F outside which the Parseval mass is < ε².
  have htail := tendsto_tsum_compl_atTop_zero (G := ℝ) g
  obtain ⟨F, hF⟩ := (htail.eventually (gt_mem_nhds hε2)).exists
  -- Every coordinate in F is eventually killed by χ.
  choose Nof hNof using hvanish
  set N₀ : ℕ := F.sup Nof with hN₀
  refine ⟨N₀, fun n hn => ?_⟩
  have hkillF : ∀ i ∈ F, χ n i = 0 := fun i hi =>
    hNof i n (le_trans (Finset.le_sup hi) hn)
  -- The n-th squared coordinate masses.
  set hcur : ι → ℝ :=
    fun i => ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal with hcur_def
  have hcur_nonneg : ∀ i, 0 ≤ hcur i := fun i => by
    simp only [hcur_def]; positivity
  have hcur_le : ∀ i, hcur i ≤ g i := by
    intro i
    simp only [hcur_def, hg_def]
    refine Real.rpow_le_rpow (norm_nonneg _) ?_ h2.le
    calc ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖
        = ‖χ n i‖ * ‖(f₀ : ∀ _ : ι, ℂ) i‖ := norm_mul _ _
      _ ≤ 1 * ‖(f₀ : ∀ _ : ι, ℂ) i‖ :=
          mul_le_mul_of_nonneg_right (hbdd n i) (norm_nonneg _)
      _ = ‖(f₀ : ∀ _ : ι, ℂ) i‖ := one_mul _
  have hcur_summable : Summable hcur :=
    Summable.of_nonneg_of_le hcur_nonneg hcur_le hsummable
  -- hcur is supported off F …
  have hsupp : Function.support hcur ⊆ (↑F : Set ι)ᶜ := by
    intro i hi
    simp only [Set.mem_compl_iff, Finset.mem_coe]
    intro hiF
    apply hi
    simp only [hcur_def, hkillF i hiF, zero_mul, norm_zero]
    exact Real.zero_rpow (by norm_num)
  -- … so its total mass is bounded by the off-F Parseval tail.
  have hsum_bound : ∑' i, hcur i < ε ^ (2 : ℝ≥0∞).toReal := by
    have hrestrict : ∑' i, hcur i = ∑' i : {i // i ∉ F}, hcur i := by
      rw [← tsum_subtype_eq_of_support_subset (s := (↑F : Set ι)ᶜ) hsupp]
      rfl
    rw [hrestrict]
    calc ∑' i : {i // i ∉ F}, hcur i
        ≤ ∑' i : {i // i ∉ F}, g i :=
          (hcur_summable.subtype _).tsum_le_tsum (fun i => hcur_le i)
            (hsummable.subtype _)
      _ < ε ^ (2 : ℝ≥0∞).toReal := hF
  -- Convert the squared bound back to a norm bound.
  have hnorm_sq : ‖mulLp (E := fun _ : ι => ℂ) (χ n) 1 (hbdd n) f₀‖
      ^ (2 : ℝ≥0∞).toReal = ∑' i, hcur i := by
    rw [lp.norm_rpow_eq_tsum h2]
    refine tsum_congr (fun i => ?_)
    simp only [hcur_def, mulLp_apply, smul_eq_mul]
  have hlt : ‖mulLp (E := fun _ : ι => ℂ) (χ n) 1 (hbdd n) f₀‖ < ε := by
    by_contra hge
    push_neg at hge
    have := Real.rpow_le_rpow hε.le hge h2.le
    rw [hnorm_sq] at this
    exact absurd (lt_of_le_of_lt this hsum_bound) (lt_irrefl _)
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (norm_nonneg _)]
  exact hlt

/-! ### σ-additivity and the diagonal PVM -/

/-- Finite additivity: on the first `n` sets of a pairwise-disjoint
    family, the sum of diagonal projections is the projection of the
    finite union (coordinatewise: exactly one summand fires). -/
lemma sum_diagProj_apply (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (f : ℕ → Set ℝ) (hf : Pairwise (Disjoint on f)) (n : ℕ) (x : H) :
    ∑ k ∈ Finset.range n, (diagProj b lam (f k)).toClm x
      = (diagProj b lam (⋃ k ∈ Finset.range n, f k)).toClm x := by
  induction n with
  | zero =>
    simp only [Finset.range_zero, Finset.sum_empty]
    refine (eq_of_repr_eq b (fun i => ?_)).symm
    rw [diagProj_repr_apply]
    have : (⋃ k ∈ (∅ : Finset ℕ), f k) = (∅ : Set ℝ) := by simp
    rw [this, indSymbol_apply_notMem (Set.notMem_empty _), zero_mul, map_zero]
    rfl
  | succ n ih =>
    rw [Finset.sum_range_succ, ih]
    refine eq_of_repr_eq b (fun i => ?_)
    have hunion : (⋃ k ∈ Finset.range (n + 1), f k)
        = (⋃ k ∈ Finset.range n, f k) ∪ f n := by
      ext t
      simp only [Set.mem_iUnion, Finset.mem_range, Set.mem_union]
      constructor
      · rintro ⟨k, hk, ht⟩
        rcases Nat.lt_succ_iff_lt_or_eq.mp hk with h | rfl
        · exact Or.inl ⟨k, h, ht⟩
        · exact Or.inr ht
      · rintro (⟨k, hk, ht⟩ | ht)
        · exact ⟨k, Nat.lt_succ_of_lt hk, ht⟩
        · exact ⟨n, Nat.lt_succ_self n, ht⟩
    have hdisj : Disjoint (⋃ k ∈ Finset.range n, f k) (f n) := by
      refine Set.disjoint_iUnion_left.mpr (fun k => ?_)
      refine Set.disjoint_iUnion_left.mpr (fun hk => ?_)
      exact hf (Nat.ne_of_lt (Finset.mem_range.mp hk))
    rw [map_add]
    simp only [lp.coeFn_add, Pi.add_apply, diagProj_repr_apply, hunion,
      indSymbol_union_disjoint lam hdisj]
    ring

/-- **σ-additivity of the diagonal projections** — the analytic heart:
    for a pairwise-disjoint family, the partial sums of projections
    converge strongly to the projection of the union. The deficit
    after `n` steps is the diagonal operator of the tail indicator,
    which dies by `tendsto_mulLp_norm_zero`. -/
theorem diagProj_iUnion_disjoint (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (f : ℕ → Set ℝ) (hf : Pairwise (Disjoint on f)) (x : H) :
    Tendsto (fun n => ∑ k ∈ Finset.range n, (diagProj b lam (f k)).toClm x)
      atTop (nhds ((diagProj b lam (⋃ k, f k)).toClm x)) := by
  -- Collapse partial sums to finite-union projections.
  have hcollapse : ∀ n, ∑ k ∈ Finset.range n, (diagProj b lam (f k)).toClm x
      = (diagProj b lam (⋃ k ∈ Finset.range n, f k)).toClm x :=
    fun n => sum_diagProj_apply b lam f hf n x
  simp only [hcollapse]
  -- The deficit is the diagonal operator of the tail indicator.
  rw [← tendsto_sub_nhds_zero_iff]
  have hdeficit : ∀ n,
      (diagProj b lam (⋃ k ∈ Finset.range n, f k)).toClm x
        - (diagProj b lam (⋃ k, f k)).toClm x
      = - (diagOnBasis b (indSymbol lam ((⋃ k, f k) \ ⋃ k ∈ Finset.range n, f k))
            1 (indSymbol_norm_le lam _) x) := by
    intro n
    refine eq_of_repr_eq b (fun i => ?_)
    have hsub : (⋃ k ∈ Finset.range n, f k) ⊆ ⋃ k, f k := by
      refine Set.iUnion_subset (fun k => Set.iUnion_subset (fun _ => ?_))
      exact Set.subset_iUnion f k
    rw [map_sub, map_neg]
    simp only [lp.coeFn_sub, lp.coeFn_neg, Pi.sub_apply, Pi.neg_apply,
      diagProj_repr_apply, diagOnBasis_repr_apply,
      indSymbol_diff lam hsub]
    ring
  simp only [hdeficit]
  have hpos : Tendsto (fun n =>
      diagOnBasis b (indSymbol lam ((⋃ k, f k) \ ⋃ k ∈ Finset.range n, f k))
        1 (indSymbol_norm_le lam _) x) atTop (nhds 0) := by
    rw [tendsto_zero_iff_norm_tendsto_zero]
    have hnorm_eq : ∀ n,
        ‖diagOnBasis b (indSymbol lam ((⋃ k, f k) \ ⋃ k ∈ Finset.range n, f k))
          1 (indSymbol_norm_le lam _) x‖
        = ‖mulLp (E := fun _ : ι => ℂ)
            (indSymbol lam ((⋃ k, f k) \ ⋃ k ∈ Finset.range n, f k))
            1 (indSymbol_norm_le lam _) (b.repr x)‖ := fun n => by
      rw [diagOnBasis_apply, LinearIsometryEquiv.norm_map]
    simp only [hnorm_eq]
    refine tendsto_mulLp_norm_zero (b.repr x) _ _ (fun i => ?_)
    by_cases hcov : lam i ∈ ⋃ k, f k
    · obtain ⟨k₀, hk₀⟩ := Set.mem_iUnion.mp hcov
      refine ⟨k₀ + 1, fun n hn => ?_⟩
      refine indSymbol_apply_notMem (fun hmem => hmem.2 ?_)
      exact Set.mem_biUnion (Finset.mem_range.mpr (lt_of_lt_of_le (Nat.lt_succ_self k₀) hn)) hk₀
    · exact ⟨0, fun n _ => indSymbol_apply_notMem (fun hmem => hcov hmem.1)⟩
  simpa using hpos.neg

/-! ### The diagonal PVM -/

/-- Projection equality from CLM equality (local copy of the
    destructure-and-compare idiom; the shared home for this helper is a
    consolidation item — `AntiunitaryConjugation.lean` carries the same
    statement). -/
private lemma projExt {P Q : OrthogonalProjection H} (h : P.toClm = Q.toClm) :
    P = Q := by
  cases P; cases Q
  simpa using h

/-- **The diagonal projection-valued measure**: `S ↦ 1_S(diag lam)` is a
    genuine PVM. The set-algebra laws are the indicator algebra read
    coordinatewise; σ-additivity is `diagProj_iUnion_disjoint`. This is
    the spectral measure of the diagonal operator with symbol `lam`, by
    construction — the first fully-constructed instance of the
    spectral-theorem tie `E(S) = 1_S(T)` in the repository. -/
noncomputable def diagPVM (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) :
    ProjectionValuedMeasure H where
  proj := diagProj b lam
  proj_empty := by
    refine projExt ?_
    ext x
    refine eq_of_repr_eq b (fun i => ?_)
    rw [diagProj_repr_apply, indSymbol_apply_notMem (Set.notMem_empty _),
      zero_mul]
    have hz : (OrthogonalProjection.zero (H := H)).toClm x = 0 := rfl
    rw [hz, map_zero]
    rfl
  proj_univ := by
    refine projExt ?_
    ext x
    refine eq_of_repr_eq b (fun i => ?_)
    rw [diagProj_repr_apply, indSymbol_apply_mem (Set.mem_univ _), one_mul]
    rfl
  proj_inter := by
    intro S T
    ext x
    refine eq_of_repr_eq b (fun i => ?_)
    rw [ContinuousLinearMap.comp_apply]
    show (b.repr ((diagProj b lam (S ∩ T)).toClm x) : ∀ _ : ι, ℂ) i
      = (b.repr ((diagProj b lam S).toClm ((diagProj b lam T).toClm x)) : ∀ _ : ι, ℂ) i
    rw [diagProj_repr_apply, diagProj_repr_apply, diagProj_repr_apply,
      ← indSymbol_mul]
    ring
  proj_iUnion_disjoint := diagProj_iUnion_disjoint b lam

@[simp] lemma diagPVM_proj (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (S : Set ℝ) :
    (diagPVM b lam).proj S = diagProj b lam S := rfl

/-- **The tie, read coordinatewise**: the diagonal PVM's projection of a
    singleton `{r}` keeps exactly the eigencoordinates `lam i = r` —
    `E({r})` is the eigenprojection, as the spectral theorem demands. -/
lemma diagPVM_singleton_repr (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (r : ℝ) (x : H) (i : ι) :
    (b.repr (((diagPVM b lam).proj {r}).toClm x) : ∀ _ : ι, ℂ) i
      = if lam i = r then (b.repr x : ∀ _ : ι, ℂ) i else 0 := by
  rw [diagPVM_proj, diagProj_repr_apply]
  by_cases h : lam i = r
  · rw [indSymbol_apply_mem (by simpa using h), if_pos h, one_mul]
  · rw [indSymbol_apply_notMem (by simpa using h), if_neg h, zero_mul]

/-! ### Inline regression checks -/

#check @diagPVM
#check @diagProj_iUnion_disjoint
#check @tendsto_mulLp_norm_zero
#check @diagPVM_singleton_repr

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s717): the diagonal PVM is entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.indSymbol
assert_no_sorry UnboundedOperator.diagProj
assert_no_sorry UnboundedOperator.tendsto_mulLp_norm_zero
assert_no_sorry UnboundedOperator.sum_diagProj_apply
assert_no_sorry UnboundedOperator.diagProj_iUnion_disjoint
assert_no_sorry UnboundedOperator.diagPVM
assert_no_sorry UnboundedOperator.diagPVM_singleton_repr
end PhysProof
-- ============================================================
