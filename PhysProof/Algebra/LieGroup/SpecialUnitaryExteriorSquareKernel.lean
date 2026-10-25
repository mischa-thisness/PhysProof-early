import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareAction

/-!
# Exact kernel of the actual SU(4) exterior-square action

The concrete six-dimensional action forgets precisely the two scalar matrices
`I` and `-I`. Identity on the real fixed space first earns identity of the
complex second compound. Its minors then force the original matrix to be
scalar. No covering-space or Spin-group identification is assumed here.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryExteriorSquareKernel

open Matrix WithLp SpecialUnitaryRealification SpecialUnitaryExteriorSquareAction

/-- A kernel element fixes every mixed coordinate vector. -/
theorem mixedAction_eq_of_action_eq_one (U : SU4) (h : exteriorSquareAction U = 1)
    (z : MixedSpace) : mixedAction U z = z := by
  have hc := exteriorSquareAction_coordinates U z
  rw [h] at hc
  apply (realCoordinates 3).injective
  apply ofLp_injective 2
  exact (Matrix.one_mulVec _).symm.trans hc |>.symm

/-- Every complex wedge is a complex-linear combination of two real fixed vectors. -/
theorem exists_fixed_decomposition (w : WedgeSpace) :
    ∃ z u : MixedSpace, w = embed z + Complex.I • embed u := by
  refine ⟨toLp 2 ![(w 2 + star (w 3)) / 2, (w 4 - star (w 1)) / 2,
    (w 5 + star (w 0)) / 2],
    toLp 2 ![-Complex.I / 2 * (w 2 - star (w 3)),
      -Complex.I / 2 * (w 4 + star (w 1)),
      -Complex.I / 2 * (w 5 - star (w 0))], ?_⟩
  ext i
  fin_cases i <;>
    simp [embed, Complex.ext_iff,
      Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.div_re, Complex.div_im] <;> ring_nf <;> simp

/-- The real fixed subspace complex-spans all six wedge coordinates. -/
theorem compound_eq_one_of_action_eq_one (U : SU4) (h : exteriorSquareAction U = 1) :
    compound U.val = 1 := by
  have he (z : MixedSpace) : (compound U.val).toEuclideanLin (embed z) = embed z := by
    rw [← embed_mixedAction, mixedAction_eq_of_action_eq_one U h]
  apply (Matrix.toLpLin 2 2).injective
  apply LinearMap.ext
  intro w
  obtain ⟨z, u, rfl⟩ := exists_fixed_decomposition w
  change (compound U.val).toEuclideanLin (embed z + Complex.I • embed u) =
    (1 : Matrix (Fin 6) (Fin 6) ℂ).toEuclideanLin (embed z + Complex.I • embed u)
  rw [map_add, map_smul, he, he, Matrix.toLpLin_one]
  rfl

/-- Unit second minors force every off-diagonal entry to vanish.
The three minors used in each case are the two-dimensional Cramer identity,
with a third coordinate chosen outside the row/column pair. -/
theorem offDiagonal_eq_zero_of_compound_eq_one (A : Matrix (Fin 4) (Fin 4) ℂ)
    (h : compound A = 1) (i j : Fin 4) (hij : i ≠ j) : A i j = 0 := by
  have hm (r c : Fin 6) := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℂ => M r c) h
  fin_cases i <;> fin_cases j
  · exact (hij rfl).elim
  · have hd := hm 3 3
    change A 1 1 * A 2 2 - A 1 2 * A 2 1 = 1 at hd
    have hx := hm 1 3
    change A 0 1 * A 2 2 - A 0 2 * A 2 1 = 0 at hx
    have hy := hm 0 3
    change A 0 1 * A 1 2 - A 0 2 * A 1 1 = 0 at hy
    change A 0 1 = 0
    linear_combination A 1 1 * hx - A 2 1 * hy - A 0 1 * hd
  · have hd := hm 3 3
    change A 1 1 * A 2 2 - A 1 2 * A 2 1 = 1 at hd
    have hx := hm 0 3
    change A 0 1 * A 1 2 - A 0 2 * A 1 1 = 0 at hx
    have hy := hm 1 3
    change A 0 1 * A 2 2 - A 0 2 * A 2 1 = 0 at hy
    change A 0 2 = 0
    linear_combination -A 2 2 * hx + A 1 2 * hy - A 0 2 * hd
  · have hd := hm 4 4
    change A 1 1 * A 3 3 - A 1 3 * A 3 1 = 1 at hd
    have hx := hm 0 4
    change A 0 1 * A 1 3 - A 0 3 * A 1 1 = 0 at hx
    have hy := hm 2 4
    change A 0 1 * A 3 3 - A 0 3 * A 3 1 = 0 at hy
    change A 0 3 = 0
    linear_combination -A 3 3 * hx + A 1 3 * hy - A 0 3 * hd
  · have hd := hm 1 1
    change A 0 0 * A 2 2 - A 0 2 * A 2 0 = 1 at hd
    have hx := hm 3 1
    change A 1 0 * A 2 2 - A 1 2 * A 2 0 = 0 at hx
    have hy := hm 0 1
    change A 0 0 * A 1 2 - A 0 2 * A 1 0 = 0 at hy
    change A 1 0 = 0
    linear_combination A 0 0 * hx + A 2 0 * hy - A 1 0 * hd
  · exact (hij rfl).elim
  · have hd := hm 1 1
    change A 0 0 * A 2 2 - A 0 2 * A 2 0 = 1 at hd
    have hx := hm 0 1
    change A 0 0 * A 1 2 - A 0 2 * A 1 0 = 0 at hx
    have hy := hm 3 1
    change A 1 0 * A 2 2 - A 1 2 * A 2 0 = 0 at hy
    change A 1 2 = 0
    linear_combination A 2 2 * hx + A 0 2 * hy - A 1 2 * hd
  · have hd := hm 2 2
    change A 0 0 * A 3 3 - A 0 3 * A 3 0 = 1 at hd
    have hx := hm 0 2
    change A 0 0 * A 1 3 - A 0 3 * A 1 0 = 0 at hx
    have hy := hm 4 2
    change A 1 0 * A 3 3 - A 1 3 * A 3 0 = 0 at hy
    change A 1 3 = 0
    linear_combination A 3 3 * hx + A 0 3 * hy - A 1 3 * hd
  · have hd := hm 0 0
    change A 0 0 * A 1 1 - A 0 1 * A 1 0 = 1 at hd
    have hx := hm 3 0
    change A 1 0 * A 2 1 - A 1 1 * A 2 0 = 0 at hx
    have hy := hm 1 0
    change A 0 0 * A 2 1 - A 0 1 * A 2 0 = 0 at hy
    change A 2 0 = 0
    linear_combination -A 0 0 * hx + A 1 0 * hy - A 2 0 * hd
  · have hd := hm 0 0
    change A 0 0 * A 1 1 - A 0 1 * A 1 0 = 1 at hd
    have hx := hm 1 0
    change A 0 0 * A 2 1 - A 0 1 * A 2 0 = 0 at hx
    have hy := hm 3 0
    change A 1 0 * A 2 1 - A 1 1 * A 2 0 = 0 at hy
    change A 2 1 = 0
    linear_combination A 1 1 * hx - A 0 1 * hy - A 2 1 * hd
  · exact (hij rfl).elim
  · have hd := hm 2 2
    change A 0 0 * A 3 3 - A 0 3 * A 3 0 = 1 at hd
    have hx := hm 1 2
    change A 0 0 * A 2 3 - A 0 3 * A 2 0 = 0 at hx
    have hy := hm 5 2
    change A 2 0 * A 3 3 - A 2 3 * A 3 0 = 0 at hy
    change A 2 3 = 0
    linear_combination A 3 3 * hx + A 0 3 * hy - A 2 3 * hd
  · have hd := hm 0 0
    change A 0 0 * A 1 1 - A 0 1 * A 1 0 = 1 at hd
    have hx := hm 4 0
    change A 1 0 * A 3 1 - A 1 1 * A 3 0 = 0 at hx
    have hy := hm 2 0
    change A 0 0 * A 3 1 - A 0 1 * A 3 0 = 0 at hy
    change A 3 0 = 0
    linear_combination -A 0 0 * hx + A 1 0 * hy - A 3 0 * hd
  · have hd := hm 0 0
    change A 0 0 * A 1 1 - A 0 1 * A 1 0 = 1 at hd
    have hx := hm 2 0
    change A 0 0 * A 3 1 - A 0 1 * A 3 0 = 0 at hx
    have hy := hm 4 0
    change A 1 0 * A 3 1 - A 1 1 * A 3 0 = 0 at hy
    change A 3 1 = 0
    linear_combination A 1 1 * hx - A 0 1 * hy - A 3 1 * hd
  · have hd := hm 1 1
    change A 0 0 * A 2 2 - A 0 2 * A 2 0 = 1 at hd
    have hx := hm 2 1
    change A 0 0 * A 3 2 - A 0 2 * A 3 0 = 0 at hx
    have hy := hm 5 1
    change A 2 0 * A 3 2 - A 2 2 * A 3 0 = 0 at hy
    change A 3 2 = 0
    linear_combination A 2 2 * hx - A 0 2 * hy - A 3 2 * hd
  · exact (hij rfl).elim

/-- The full matrix is diagonal, proved from its actual compound. -/
theorem diagonal_of_compound_eq_one (A : Matrix (Fin 4) (Fin 4) ℂ)
    (h : compound A = 1) : A = Matrix.diagonal (fun i => A i i) := by
  ext i j
  by_cases hij : i = j
  · subst j; simp
  · rw [Matrix.diagonal_apply_ne _ hij]
    exact offDiagonal_eq_zero_of_compound_eq_one A h i j hij

/-- Four complex diagonal entries with all wedge products one are a common sign. -/
theorem scalar_sign_of_pair_products (a b c d : ℂ)
    (hab : a * b = 1) (hac : a * c = 1) (had : a * d = 1) (hbc : b * c = 1) :
    (a = 1 ∧ b = 1 ∧ c = 1 ∧ d = 1) ∨
      (a = -1 ∧ b = -1 ∧ c = -1 ∧ d = -1) := by
  have haa : a * a = 1 := by
    linear_combination -a * a * hbc + a * c * hab + hac
  rcases sq_eq_one_iff.mp (by simpa only [pow_two] using haa) with ha | ha
  · left
    rw [ha] at hab hac had
    exact ⟨ha, by simpa using hab, by simpa using hac, by simpa using had⟩
  · right
    rw [ha] at hab hac had
    exact ⟨ha, by linear_combination -hab, by linear_combination -hac,
      by linear_combination -had⟩

/-- An arbitrary complex four-by-four matrix with trivial second compound is `±I`. -/
theorem matrix_eq_sign_of_compound_eq_one (A : Matrix (Fin 4) (Fin 4) ℂ)
    (h : compound A = 1) : A = 1 ∨ A = -1 := by
  have hd := diagonal_of_compound_eq_one A h
  have hc := h
  rw [hd, compound_diagonal] at hc
  have h0 := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℂ => M 0 0) hc
  have h1 := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℂ => M 1 1) hc
  have h2 := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℂ => M 2 2) hc
  have h3 := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℂ => M 3 3) hc
  change A 0 0 * A 1 1 = 1 at h0
  change A 0 0 * A 2 2 = 1 at h1
  change A 0 0 * A 3 3 = 1 at h2
  change A 1 1 * A 2 2 = 1 at h3
  rcases scalar_sign_of_pair_products _ _ _ _ h0 h1 h2 h3 with hp | hn
  · left
    rw [hd]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [Fin.ext_iff, hp.1, hp.2.1, hp.2.2.1, hp.2.2.2]
  · right
    rw [hd]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [Fin.ext_iff, hn.1, hn.2.1, hn.2.2.1, hn.2.2.2]

/-- Exact kernel of the earned SU(4) to SO(6) homomorphism. -/
theorem exteriorSquareAction_eq_one_iff (U : SU4) :
    exteriorSquareAction U = 1 ↔ U = 1 ∨ U = negativeIdentity := by
  constructor
  · intro h
    rcases matrix_eq_sign_of_compound_eq_one U.val
      (compound_eq_one_of_action_eq_one U h) with hp | hn
    · exact Or.inl (Subtype.ext hp)
    · right
      apply Subtype.ext
      rw [hn]
      ext i j
      fin_cases i <;> fin_cases j <;>
        norm_num [negativeIdentity, Matrix.diagonal_apply, Matrix.one_apply, Fin.ext_iff]
  · rintro (rfl | rfl)
    · exact map_one _
    · exact central_action_controls.1

/-- The kernel subgroup has exactly the two explicitly constructed scalar elements. -/
theorem mem_kernel_iff (U : SU4) : U ∈ exteriorSquareAction.ker ↔
    U = 1 ∨ U = negativeIdentity := exteriorSquareAction_eq_one_iff U

/-- The order-four central scalar remains visibly outside the kernel. -/
theorem quarterIdentity_not_mem_kernel : quarterIdentity ∉ exteriorSquareAction.ker := by
  intro h
  have he : exteriorSquareAction quarterIdentity = 1 := h
  have hm := central_action_controls.2.1
  rw [he] at hm
  have hc := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℝ => M 0 0) hm
  change (1 : ℝ) = -1 at hc
  norm_num at hc

/-- Both kernel elements are present and distinct; the next central element is excluded. -/
theorem kernel_controls : (1 : SU4) ∈ exteriorSquareAction.ker ∧
    negativeIdentity ∈ exteriorSquareAction.ker ∧ negativeIdentity ≠ 1 ∧
    quarterIdentity ∉ exteriorSquareAction.ker :=
  ⟨(mem_kernel_iff 1).mpr (Or.inl rfl),
    (mem_kernel_iff negativeIdentity).mpr (Or.inr rfl),
    negativeIdentity_ne_one, quarterIdentity_not_mem_kernel⟩

example : exteriorSquareAction (1 : SU4) = 1 := map_one _
example : exteriorSquareAction negativeIdentity = 1 := central_action_controls.1
example : exteriorSquareAction quarterIdentity ≠ 1 := quarterIdentity_not_mem_kernel

#check exteriorSquareAction_eq_one_iff
#check mem_kernel_iff
#check kernel_controls
assert_pure_kernel mixedAction_eq_of_action_eq_one
assert_pure_kernel exists_fixed_decomposition
assert_pure_kernel compound_eq_one_of_action_eq_one
assert_pure_kernel offDiagonal_eq_zero_of_compound_eq_one
assert_pure_kernel diagonal_of_compound_eq_one
assert_pure_kernel scalar_sign_of_pair_products
assert_pure_kernel matrix_eq_sign_of_compound_eq_one
assert_pure_kernel exteriorSquareAction_eq_one_iff
assert_pure_kernel mem_kernel_iff
assert_pure_kernel quarterIdentity_not_mem_kernel
assert_pure_kernel kernel_controls
#print axioms exists_fixed_decomposition
#print axioms matrix_eq_sign_of_compound_eq_one
#print axioms exteriorSquareAction_eq_one_iff
#print axioms kernel_controls

end PhysProof.SpecialUnitaryExteriorSquareKernel
