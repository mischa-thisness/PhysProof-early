import Mathlib.Analysis.Normed.Operator.Basic
import Mathlib.Analysis.Complex.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Uniqueness of bounded implementers on a cyclic field domain

Fields are arbitrary functions preserving a common set `D`; they need not be
bounded, or even linear outside `D`. Thus this applies to unbounded fields whose
whole-space extensions have arbitrary values off their common domain.

An intertwiner carries each finite field word to the corresponding target word.
Two continuous linear maps which agree on the vacuum and implement the same
field transformation therefore agree on every word and on its linear span. If
that span is dense, the maps agree everywhere. As a consequence, covariance and
vacuum invariance imply the multiplication law for a family of bounded maps,
provided the test-label action has that law and the vacuum is cyclic.

Cyclicity is an explicit mathematical premise here, not an asserted property of
any particular quantum field. No representation multiplication law is assumed.
-/

namespace PhysProof.CyclicCovariance

section Words

variable {ι κ H K : Type*}

/-- A finite ordered field word applied to a distinguished vector. -/
def word (φ : ι → H → H) (Ω : H) : List ι → H
  | [] => Ω
  | f :: fs => φ f (word φ Ω fs)

@[simp] theorem word_nil (φ : ι → H → H) (Ω : H) : word φ Ω [] = Ω := rfl

@[simp] theorem word_cons (φ : ι → H → H) (Ω : H) (f : ι) (fs : List ι) :
    word φ Ω (f :: fs) = φ f (word φ Ω fs) := rfl

/-- Reindexing fields is equivalent to mapping the labels in each word. -/
theorem word_map (φ : κ → H → H) (Ω : H) (a : ι → κ) (fs : List ι) :
    word φ Ω (fs.map a) = word (fun f => φ (a f)) Ω fs := by
  induction fs with
  | nil => rfl
  | cons f fs ih => simp only [List.map_cons, word_cons, ih]

/-- Every word stays in the common invariant domain. -/
theorem word_mem (φ : ι → H → H) (Ω : H) (D : Set H) (hΩ : Ω ∈ D)
    (hφ : ∀ f x, x ∈ D → φ f x ∈ D) (fs : List ι) : word φ Ω fs ∈ D := by
  induction fs with
  | nil => exact hΩ
  | cons f fs ih => exact hφ f _ ih

/-- Intertwining on the common domain propagates to arbitrary finite words. -/
theorem map_word (φ : ι → H → H) (ψ : ι → K → K) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D) (A : H → K)
    (hA : ∀ f x, x ∈ D → A (φ f x) = ψ f (A x)) (fs : List ι) :
    A (word φ Ω fs) = word ψ (A Ω) fs := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    rw [word_cons, hA f _ (word_mem φ Ω D hΩ hφ fs), ih, word_cons]

/-- A vacuum-preserving implementer maps a source word to its reindexed word.
The transformed word lies in the common domain by `word_mem`, so preservation
of the entire domain by `A` is unnecessary. -/
theorem map_word_reindex (φ : ι → H → H) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D)
    (a : ι → ι) (A : H → H) (hAΩ : A Ω = Ω)
    (hA : ∀ f x, x ∈ D → A (φ f x) = φ (a f) (A x)) (fs : List ι) :
    A (word φ Ω fs) = word φ Ω (fs.map a) := by
  rw [map_word φ (fun f => φ (a f)) Ω D hΩ hφ A hA, hAΩ, word_map]

/-- Equal vacuum values and the same field intertwining determine every word. -/
theorem eq_on_words (φ : ι → H → H) (ψ : ι → K → K) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D) (A B : H → K)
    (hΩAB : A Ω = B Ω)
    (hA : ∀ f x, x ∈ D → A (φ f x) = ψ f (A x))
    (hB : ∀ f x, x ∈ D → B (φ f x) = ψ f (B x)) :
    Set.EqOn A B (Set.range (word φ Ω)) := by
  rintro _ ⟨fs, rfl⟩
  rw [map_word φ ψ Ω D hΩ hφ A hA, map_word φ ψ Ω D hΩ hφ B hB, hΩAB]

end Words

section Linear

variable {𝕜 ι H K : Type*} [NontriviallyNormedField 𝕜]
  [NormedAddCommGroup H] [NormedSpace 𝕜 H]
  [NormedAddCommGroup K] [NormedSpace 𝕜 K]

/-- Two linear intertwiners agreeing on the vacuum agree on the algebraic word span. -/
theorem eq_on_wordSpan (φ : ι → H → H) (ψ : ι → K → K) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D) (A B : H →ₗ[𝕜] K)
    (hΩAB : A Ω = B Ω)
    (hA : ∀ f x, x ∈ D → A (φ f x) = ψ f (A x))
    (hB : ∀ f x, x ∈ D → B (φ f x) = ψ f (B x)) :
    Set.EqOn A B (Submodule.span 𝕜 (Set.range (word φ Ω)) : Set H) :=
  LinearMap.eqOn_span' (eq_on_words φ ψ Ω D hΩ hφ A B hΩAB hA hB)

/-- A cyclic vacuum uniquely determines a bounded field intertwiner from its vacuum value. -/
theorem eq_of_dense_wordSpan (φ : ι → H → H) (ψ : ι → K → K) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D)
    (hcyclic : Dense (Submodule.span 𝕜 (Set.range (word φ Ω)) : Set H))
    (A B : H →L[𝕜] K) (hΩAB : A Ω = B Ω)
    (hA : ∀ f x, x ∈ D → A (φ f x) = ψ f (A x))
    (hB : ∀ f x, x ∈ D → B (φ f x) = ψ f (B x)) : A = B :=
  ContinuousLinearMap.ext_on hcyclic (eq_on_words φ ψ Ω D hΩ hφ A B hΩAB hA hB)

/-- A bounded map fixing a cyclic vacuum and commuting with every field is the identity. -/
theorem eq_one_of_fixes_vacuum_and_commutes
    (φ : ι → H → H) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D)
    (hcyclic : Dense (Submodule.span 𝕜 (Set.range (word φ Ω)) : Set H))
    (A : H →L[𝕜] H) (hAΩ : A Ω = Ω)
    (hcomm : ∀ f x, x ∈ D → A (φ f x) = φ f (A x)) : A = 1 := by
  apply eq_of_dense_wordSpan φ φ Ω D hΩ hφ hcyclic A 1
  · exact hAΩ
  · exact hcomm
  · intro f x _
    rfl

/-- Covariance, vacuum invariance and cyclicity force multiplicativity.

Only multiplication and its compatibility with the label action are required of
`G`; no law for `U` and no group identity law are used as premises. Nor is
preservation of all of `D` by `U` required: covariance maps each word to an
explicit transformed word, which is already in `D`. -/
theorem mul_eq_of_covariance {G : Type*} [Mul G]
    (φ : ι → H → H) (Ω : H) (D : Set H)
    (hΩ : Ω ∈ D) (hφ : ∀ f x, x ∈ D → φ f x ∈ D)
    (hcyclic : Dense (Submodule.span 𝕜 (Set.range (word φ Ω)) : Set H))
    (act : G → ι → ι) (hact : ∀ g h f, act (g * h) f = act g (act h f))
    (U : G → H →L[𝕜] H) (hUΩ : ∀ g, U g Ω = Ω)
    (hcov : ∀ g f x, x ∈ D → U g (φ f x) = φ (act g f) (U g x))
    (g h : G) : U (g * h) = U g * U h := by
  apply ContinuousLinearMap.ext_on hcyclic
  rintro _ ⟨fs, rfl⟩
  change U (g * h) (word φ Ω fs) = U g (U h (word φ Ω fs))
  rw [map_word_reindex φ Ω D hΩ hφ (act (g * h)) (U (g * h))
      (hUΩ (g * h)) (hcov (g * h)),
    map_word_reindex φ Ω D hΩ hφ (act h) (U h) (hUΩ h) (hcov h),
    map_word_reindex φ Ω D hΩ hφ (act g) (U g) (hUΩ g) (hcov g)]
  rw [List.map_map, show act (g * h) = act g ∘ act h from funext (hact g h)]

end Linear

section Controls

/-- A concrete two-dimensional cyclic field: interchange the coordinates. -/
def swapField (_ : Unit) (x : ℂ × ℂ) : ℂ × ℂ := (x.2, x.1)

/-- Its first two words give the two coordinate vectors, so their span is all of `ℂ²`. -/
theorem swapField_wordSpan_eq_top :
    Submodule.span ℂ (Set.range (word swapField ((1, 0) : ℂ × ℂ))) = ⊤ := by
  apply top_unique
  intro x _
  have h0 : ((1, 0) : ℂ × ℂ) ∈
      Submodule.span ℂ (Set.range (word swapField ((1, 0) : ℂ × ℂ))) :=
    Submodule.subset_span ⟨[], rfl⟩
  have h1 : ((0, 1) : ℂ × ℂ) ∈
      Submodule.span ℂ (Set.range (word swapField ((1, 0) : ℂ × ℂ))) :=
    Submodule.subset_span ⟨[()], rfl⟩
  have hx := Submodule.add_mem _ (Submodule.smul_mem _ x.1 h0)
    (Submodule.smul_mem _ x.2 h1)
  simpa using hx

theorem swapField_cyclic :
    Dense (Submodule.span ℂ (Set.range (word swapField ((1, 0) : ℂ × ℂ))) :
      Set (ℂ × ℂ)) := by
  rw [swapField_wordSpan_eq_top]
  exact dense_univ

/-- This uses intertwining to determine the second coordinate from the first. -/
theorem swapField_implementer_unique (A B : (ℂ × ℂ) →L[ℂ] (ℂ × ℂ))
    (hΩ : A (1, 0) = B (1, 0))
    (hA : ∀ x, A (swapField () x) = swapField () (A x))
    (hB : ∀ x, B (swapField () x) = swapField () (B x)) : A = B := by
  apply eq_of_dense_wordSpan swapField swapField (1, 0) Set.univ
    (Set.mem_univ _) (fun _ _ _ => Set.mem_univ _) swapField_cyclic A B hΩ
  · intro f x _
    cases f
    exact hA x
  · intro f x _
    cases f
    exact hB x

/-- The first-coordinate projection is a bounded map distinct from the identity. -/
noncomputable def firstCoordinate : (ℂ × ℂ) →L[ℂ] (ℂ × ℂ) :=
  (ContinuousLinearMap.fst ℂ ℂ ℂ).prod 0

@[simp] theorem firstCoordinate_apply (x : ℂ × ℂ) :
    firstCoordinate x = (x.1, 0) := rfl

theorem firstCoordinate_ne_one : firstCoordinate ≠ 1 := by
  intro h
  have he := congrArg (fun A : (ℂ × ℂ) →L[ℂ] (ℂ × ℂ) => (A (0, 1)).2) h
  norm_num [firstCoordinate] at he

/-- Even with a cyclic vacuum, agreement at the vacuum alone does not determine a map. -/
theorem intertwining_is_needed :
    Dense (Submodule.span ℂ (Set.range (word swapField ((1, 0) : ℂ × ℂ))) :
      Set (ℂ × ℂ)) ∧
    firstCoordinate (1, 0) = (1 : (ℂ × ℂ) →L[ℂ] (ℂ × ℂ)) (1, 0) ∧
    firstCoordinate ≠ 1 ∧
    firstCoordinate (swapField () (1, 0)) ≠ swapField () (firstCoordinate (1, 0)) := by
  refine ⟨swapField_cyclic, rfl, firstCoordinate_ne_one, ?_⟩
  intro h
  have := congrArg Prod.snd h
  norm_num [swapField] at this

/-- An identity field leaves a one-dimensional word span: both maps fix the
vacuum and intertwine, but they differ on the unused second coordinate. -/
theorem cyclicity_is_needed :
    (∀ (_f : Unit) (x : ℂ × ℂ), firstCoordinate (id x) = id (firstCoordinate x)) ∧
    firstCoordinate (1, 0) = (1 : (ℂ × ℂ) →L[ℂ] (ℂ × ℂ)) (1, 0) ∧
    firstCoordinate ≠ 1 ∧
    ¬ Dense (Submodule.span ℂ
      (Set.range (word (fun _ : Unit => id) ((1, 0) : ℂ × ℂ))) : Set (ℂ × ℂ)) := by
  refine ⟨fun _ _ => rfl, rfl, firstCoordinate_ne_one, ?_⟩
  intro hdense
  apply firstCoordinate_ne_one
  apply eq_one_of_fixes_vacuum_and_commutes (fun _ : Unit => id) (1, 0) Set.univ
    (Set.mem_univ _) (fun _ _ _ => Set.mem_univ _) hdense firstCoordinate rfl
  intro _ _ _
  rfl

example : word swapField ((1, 0) : ℂ × ℂ) [(), (), ()] = (0, 1) := rfl

end Controls

#check word
#check map_word
#check eq_of_dense_wordSpan
#check mul_eq_of_covariance

assert_pure_kernel word_map
assert_pure_kernel word_mem
assert_pure_kernel map_word
assert_pure_kernel map_word_reindex
assert_pure_kernel eq_on_words
assert_pure_kernel eq_on_wordSpan
assert_pure_kernel eq_of_dense_wordSpan
assert_pure_kernel eq_one_of_fixes_vacuum_and_commutes
assert_pure_kernel mul_eq_of_covariance
assert_pure_kernel swapField_wordSpan_eq_top
assert_pure_kernel swapField_implementer_unique
assert_pure_kernel intertwining_is_needed
assert_pure_kernel cyclicity_is_needed
#print axioms mul_eq_of_covariance

end PhysProof.CyclicCovariance
