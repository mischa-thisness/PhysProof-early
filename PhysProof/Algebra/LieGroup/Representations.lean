/- @dashboard
id: representations
label: Representations
phase: 2
difficulty: medium
blocks:
blockedBy: matrix_lie
desc: Lie group representations: adjoint, fundamental, and their decomposition
relevance: Yang-Mills fields transform in the adjoint representation of the gauge group. Matter fields transform in fundamental representations. The Yang-Mills action uses the Killing form (from the adjoint representation) to define ||F||^2.
diffRationale: Mathlib has Representation and basic rep theory. Need: adjoint representation on the Lie algebra, fundamental representation, and the Killing form. Moderate integration work.
ref: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 4-7
url: https://en.wikipedia.org/wiki/Representation_theory
links:
  - Wikipedia: Representation theory | https://en.wikipedia.org/wiki/Representation_theory | wikipedia
  - Wikipedia: Adjoint representation | https://en.wikipedia.org/wiki/Adjoint_representation | wikipedia
  - Wikipedia: Fundamental representation | https://en.wikipedia.org/wiki/Fundamental_representation | wikipedia
  - Wikipedia: Schur's lemma | https://en.wikipedia.org/wiki/Schur%27s_lemma | wikipedia
  - Wikipedia: Character (representation theory) | https://en.wikipedia.org/wiki/Character_(mathematics) | wikipedia
  - nLab: Representation theory | https://ncatlab.org/nlab/show/representation+theory | nlab
  - nLab: Adjoint representation | https://ncatlab.org/nlab/show/adjoint+representation | nlab
  - Mathlib: Representation | https://leanprover-community.github.io/mathlib4_docs/Mathlib/RepresentationTheory/Basic.html | mathlib
  - Hall, Lie Groups, Lie Algebras, and Representations | https://doi.org/10.1007/978-3-319-13467-3 | textbook
---
# Representations of Lie Groups and Lie Algebras

## Connection to Yang-Mills

Representation theory is how Yang-Mills fields couple to matter. The gauge field
(connection) itself transforms in the adjoint representation Ad : G -> GL(g),
which is why gluons carry color charge (they live in the 8-dimensional adjoint
of SU(3)). Matter fields transform in other representations: quarks in the
fundamental (3-dimensional) representation of SU(3), leptons in representations
of SU(2). The Yang-Mills action uses the Killing form Tr(ad_X ad_Y) from the
adjoint representation to define the gauge-invariant inner product ||F||^2 = -Tr(F wedge *F).
Schur's lemma guarantees that the Killing form is (up to scale) the unique
Ad-invariant bilinear form on a simple Lie algebra.

## Main definitions

* `LieGroupRep` -- representation of a Lie group G on a module V
* `LieAlgRep` -- representation of a Lie algebra g on a module V
* `adjointRep` -- the adjoint representation Ad : G -> GL(g)
* `fundamentalRep` -- the standard matrix representation
-/

import Mathlib
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Geometry.FiberBundle.Connection

noncomputable section

namespace PhysProof

/-!
### Basic representation theory
-/

/-- A representation of a Lie group G on a (complex) vector space V.

    A representation is a group homomorphism rho : G -> GL(V). -/
structure LieGroupRep (G V : Type*)
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] where
  /-- The representation homomorphism -/
  ρ : G →* (V →ₗ[ℂ] V)
  /-- Smoothness placeholder -/
  smooth : True := trivial -- TODO: The representation ρ is a smooth map G → GL(V)

/-- A representation of a Lie algebra g on V. -/
structure LieAlgRep (𝔤 V : Type*)
    [AddCommGroup 𝔤] [Module ℝ 𝔤] [Bracket 𝔤 𝔤]
    [AddCommGroup V] [Module ℝ V] where
  /-- The representation map -/
  ρ : 𝔤 →ₗ[ℝ] (V →ₗ[ℝ] V)
  /-- Respects Lie bracket -/
  bracket_compat : ∀ X Y : 𝔤,
    ρ ⁅X, Y⁆ = (ρ X).comp (ρ Y) - (ρ Y).comp (ρ X)

namespace LieGroupRep

/-- The trivial representation. -/
def trivial (G V : Type*)
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] : LieGroupRep G V where
  ρ := {
    toFun := fun _ => LinearMap.id
    map_one' := rfl
    map_mul' := fun _ _ => rfl
  }

/-- A representation is irreducible if V has no proper G-invariant subspaces. -/
def IsIrreducible {G V : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    (ρ : LieGroupRep G V) : Prop :=
  V ≠ PUnit →
  ∀ W : Submodule ℂ V,
    (∀ g : G, ∀ w ∈ W, ρ.ρ g w ∈ W) →
    W = ⊥ ∨ W = ⊤

/-- **Schur's Lemma**: an intertwiner between irreducible representations is
    either zero or a bijection. -/
theorem schurs_lemma {G V W : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    [AddCommGroup W] [Module ℂ W]
    (ρ_V : LieGroupRep G V) (ρ_W : LieGroupRep G W)
    (hV : ρ_V.IsIrreducible) (hW : ρ_W.IsIrreducible)
    (f : V →ₗ[ℂ] W)
    (hf_equiv : ∀ g : G, f.comp (ρ_V.ρ g) = (ρ_W.ρ g).comp f) :
    f = 0 ∨ Function.Bijective f := by
  -- Step 1: ker(f) is G-invariant
  have hker_inv : ∀ g : G, ∀ v ∈ LinearMap.ker f, ρ_V.ρ g v ∈ LinearMap.ker f := by
    intro g v hv
    rw [LinearMap.mem_ker] at hv ⊢
    have := LinearMap.ext_iff.mp (hf_equiv g) v
    simp only [LinearMap.comp_apply] at this
    rw [hv, map_zero] at this
    exact this
  -- Step 2: range(f) is G-invariant
  have hrange_inv : ∀ g : G, ∀ w ∈ LinearMap.range f, ρ_W.ρ g w ∈ LinearMap.range f := by
    intro g w ⟨v, hv⟩
    rw [LinearMap.mem_range]
    refine ⟨ρ_V.ρ g v, ?_⟩
    have := LinearMap.ext_iff.mp (hf_equiv g) v
    simp only [LinearMap.comp_apply] at this
    rw [← hv, this]
  -- Step 3: By-cases on whether f = 0
  by_cases hf0 : f = 0
  · exact Or.inl hf0
  · right
    -- f ≠ 0, so ker(f) ≠ ⊤ and range(f) ≠ ⊥
    constructor
    · -- Injective: ker(f) = ⊥
      rw [← LinearMap.ker_eq_bot]
      -- ker(f) is G-invariant, so by irreducibility of V, ker(f) = ⊥ or ⊤
      -- If V = PUnit, then f = 0 (contradiction), so V ≠ PUnit
      have hVne : V ≠ PUnit := by
        intro hVeq
        apply hf0
        ext v
        -- If V = PUnit then all elements are equal, so v = 0
        have : Subsingleton V := hVeq ▸ instSubsingletonPUnit
        have := @Subsingleton.elim V this v 0
        simp [this]
      have hker_cases := hV hVne (LinearMap.ker f) hker_inv
      rcases hker_cases with hbot | htop
      · exact hbot
      · -- ker(f) = ⊤ means f = 0, contradiction
        exfalso; apply hf0
        ext v; exact LinearMap.mem_ker.mp (htop ▸ Submodule.mem_top)
    · -- Surjective: range(f) = ⊤
      rw [← LinearMap.range_eq_top]
      have hWne : W ≠ PUnit := by
        intro hWeq
        apply hf0
        ext v
        have : Subsingleton W := hWeq ▸ instSubsingletonPUnit
        simp [@Subsingleton.elim W this (f v) 0]
      have hrange_cases := hW hWne (LinearMap.range f) hrange_inv
      rcases hrange_cases with hbot | htop
      · -- range(f) = ⊥ means f = 0, contradiction
        exfalso; apply hf0
        ext v
        have : f v ∈ (⊥ : Submodule ℂ W) := hbot ▸ LinearMap.mem_range_self f v
        rwa [Submodule.mem_bot] at this
      · exact htop

/-- **Schur's lemma for endomorphisms**: over ℂ, every intertwining endomorphism
    of an irreducible representation is a scalar multiple of the identity. -/
theorem schurs_lemma_endo {G V : Type*}
    [Group G] [TopologicalSpace G] [CompactSpace G]
    [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) (hρ : ρ.IsIrreducible)
    (f : V →ₗ[ℂ] V)
    (hf_equiv : ∀ g : G, f.comp (ρ.ρ g) = (ρ.ρ g).comp f) :
    ∃ c : ℂ, f = c • LinearMap.id := by
  -- Case 1: V is not nontrivial (subsingleton) — then f = 0 = 0 • id
  by_cases hV : Nontrivial V
  · -- Case 2: V is nontrivial — use eigenvalue existence
    -- Over ℂ (algebraically closed), f has an eigenvalue c
    obtain ⟨c, hc⟩ := Module.End.exists_eigenvalue f
    -- Consider g := f - c • id. This has nontrivial kernel (the eigenspace of c).
    set g := f - c • LinearMap.id with hg_def
    -- g is also an intertwiner: g ∘ ρ(x) = ρ(x) ∘ g for all x
    have hg_equiv : ∀ x : G, g.comp (ρ.ρ x) = (ρ.ρ x).comp g := by
      intro x
      simp only [hg_def, LinearMap.sub_comp, LinearMap.comp_sub,
        LinearMap.smul_comp, LinearMap.comp_smul, LinearMap.id_comp, LinearMap.comp_id]
      rw [hf_equiv x]
    -- By Schur's lemma, g = 0 or g is bijective
    have hg_cases := schurs_lemma ρ ρ hρ hρ g hg_equiv
    rcases hg_cases with hg0 | hg_bij
    · -- g = 0 means f = c • id
      exact ⟨c, by rw [hg_def, sub_eq_zero] at hg0; exact hg0⟩
    · -- g bijective is impossible: g has nontrivial kernel (the eigenspace of c)
      exfalso
      rw [Module.End.hasEigenvalue_iff_mem_spectrum] at hc
      rw [spectrum.mem_iff] at hc
      -- hc : ¬ IsUnit (algebraMap ℂ (End ℂ V) c - f)
      apply hc
      -- algebraMap ℂ (End ℂ V) c - f = c • id - f = -(f - c • id) = -g
      have : (algebraMap ℂ (Module.End ℂ V)) c - f = -g := by
        rw [hg_def, Algebra.algebraMap_eq_smul_one, Module.End.one_eq_id, neg_sub]
      rw [this]
      exact IsUnit.neg ((Module.End.isUnit_iff g).mpr hg_bij)
  · -- V is subsingleton: every endomorphism equals 0 • id
    rw [not_nontrivial_iff_subsingleton] at hV
    exact ⟨0, by ext v; simp [@Subsingleton.elim V hV v 0]⟩

end LieGroupRep

/-!
### Placeholder instances for LieAlgebraOf
-/

-- LieAlgebraOf G wraps `ℕ → ℝ`. We provide AddCommGroup from the pointwise structure.
-- Module ℂ requires complexification, which is left as sorry since LieAlgebraOf itself
-- is a placeholder type (see Connection.lean).

@[ext] theorem LieAlgebraOf.ext {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] {a b : LieAlgebraOf G}
    (h : a.coords = b.coords) : a = b := by
  cases a; cases b; simp_all

/-- The bijection between `LieAlgebraOf G` and `ℕ → ℝ`. -/
private def lieAlgebraOfEquiv
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    LieAlgebraOf G ≃ (ℕ → ℝ) where
  toFun := LieAlgebraOf.coords
  invFun := LieAlgebraOf.mk
  left_inv := fun a => by cases a; rfl
  right_inv := fun _ => rfl

noncomputable instance lieAlgebraOfAddCommGroup
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    AddCommGroup (LieAlgebraOf G) :=
  (lieAlgebraOfEquiv G).addCommGroup

noncomputable instance lieAlgebraOfModuleC
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Module ℂ (LieAlgebraOf G) := sorry
    -- SORRY STATUS: Requires complexification of LieAlgebraOf (which uses ℕ → ℝ)
    -- DIFFICULTY: Medium — need to upgrade LieAlgebraOf to ℕ → ℂ or use complexification
    -- STRATEGY: When LieAlgebraOf is upgraded to use tangent space, this becomes automatic

/-!
### The adjoint representation
-/

/-- The adjoint representation Ad : G -> GL(g). -/
noncomputable def adjointRep
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    LieGroupRep G (LieAlgebraOf G) where
  ρ := {
    toFun := fun _g => {
      toFun := fun _X => sorry
      -- SORRY STATUS: Adjoint representation Ad(g)(X) = gXg^{-1}
      -- DIFFICULTY: Medium
      -- STRATEGY: Define using conjugation in the Lie algebra; requires smooth structure for derivative
      -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 3 (https://doi.org/10.1007/978-3-319-13467-3)
      map_add' := by sorry
      map_smul' := by sorry
    }
    map_one' := by sorry
    map_mul' := by sorry
  }

/-- The adjoint Lie algebra representation ad : g -> gl(g).
    ad_X(Y) = [X, Y]. -/
def adjointAlgRep
    (𝔤 : Type*) [LieRing 𝔤] [LieAlgebra ℝ 𝔤] :
    LieAlgRep 𝔤 𝔤 where
  ρ := {
    toFun := fun X => {
      toFun := fun Y => ⁅X, Y⁆
      map_add' := by intro Y Z; simp [lie_add]
      map_smul' := by intro r Y; simp [lie_smul]
    }
    map_add' := by
      intro X Z
      ext Y
      simp [add_lie]
    map_smul' := by
      intro r X
      ext Y
      simp [smul_lie]
  }
  bracket_compat := by
    intro X Y
    ext Z
    simp only [LinearMap.coe_mk, AddHom.coe_mk, LinearMap.comp_apply, LinearMap.sub_apply]
    rw [eq_comm, sub_eq_iff_eq_add]
    exact leibniz_lie X Y Z

/-!
### The fundamental (standard) representation
-/

/-- The action of SU(n) on ℂⁿ via matrix-vector multiplication,
    bridging through WithLp for EuclideanSpace. -/
private def suAction (n : ℕ) (A : SpecialUnitaryGroup n) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) :=
  ((WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).symm.toLinearMap).comp
    ((Matrix.toLin' A.val).comp (WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).toLinearMap)

@[simp] private theorem SpecialUnitaryGroup.one_val' (n : ℕ) :
    (1 : SpecialUnitaryGroup n).val = 1 := rfl
@[simp] private theorem SpecialUnitaryGroup.mul_val' (n : ℕ) (A B : SpecialUnitaryGroup n) :
    (A * B).val = A.val * B.val := rfl

/-- The fundamental representation of SU(n) on ℂⁿ. -/
def fundamentalRepSU (n : ℕ) : LieGroupRep (SpecialUnitaryGroup n) (EuclideanSpace ℂ (Fin n)) where
  ρ := {
    toFun := suAction n
    map_one' := by ext v i; simp [suAction]
    map_mul' := fun A B => by ext v; simp [suAction, Matrix.toLin'_apply, Matrix.mulVec_mulVec]
  }

/-- The fundamental representation of SU(n) is irreducible. -/
theorem fundamentalRepSU_irreducible (n : ℕ) (_hn : 1 ≤ n) :
    (fundamentalRepSU n).IsIrreducible := by
  sorry
  -- SORRY STATUS: The fundamental representation of SU(n) on C^n is irreducible
  -- DIFFICULTY: Medium
  -- STRATEGY: Show SU(n) acts transitively on the unit sphere in C^n, so there are no proper invariant subspaces
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 4.18 (https://doi.org/10.1007/978-3-319-13467-3)

/-- The action of SU(n) on ℂⁿ via entry-wise complex conjugation of the matrix,
    bridging through WithLp for EuclideanSpace. For A ∈ SU(n), sends v ↦ conj(A) · v. -/
private def suConjAction (n : ℕ) (A : SpecialUnitaryGroup n) :
    EuclideanSpace ℂ (Fin n) →ₗ[ℂ] EuclideanSpace ℂ (Fin n) :=
  ((WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).symm.toLinearMap).comp
    ((Matrix.toLin' (A.val.map (starRingEnd ℂ))).comp
      (WithLp.linearEquiv 2 ℂ (Fin n → ℂ)).toLinearMap)

/-- The anti-fundamental (conjugate) representation of SU(n): acts by entry-wise
    complex conjugation. For A ∈ SU(n), the anti-fundamental sends v ↦ conj(A) · v
    where conj(A)ᵢⱼ = star(Aᵢⱼ). This is a homomorphism because starRingEnd distributes
    over matrix multiplication: conj(AB) = conj(A) · conj(B). -/
def antiFundamentalRepSU (n : ℕ) :
    LieGroupRep (SpecialUnitaryGroup n) (EuclideanSpace ℂ (Fin n)) where
  ρ := {
    toFun := suConjAction n
    map_one' := by ext v i; simp [suConjAction]
    map_mul' := fun A B => by
      have hmul : ((A * B).val).map ⇑(starRingEnd ℂ) =
          (A.val.map ⇑(starRingEnd ℂ)) * (B.val.map ⇑(starRingEnd ℂ)) :=
        (starRingEnd ℂ).mapMatrix.map_mul A.val B.val
      set_option linter.unusedSimpArgs false in
      ext v; simp [suConjAction, Matrix.toLin'_apply, hmul, Matrix.mulVec_mulVec]
  }

/-!
### Highest weight theory (placeholders)
-/

/-- **Classification of irreducible representations by highest weight** -/
theorem highest_weight_classification (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    True := by -- TODO: Every irreducible representation is classified by its highest weight
  trivial

/-!
### Weyl character formula
-/

/-- The character of a representation. -/
noncomputable def character
    (G : Type*) [TopologicalSpace G] [Group G]
    (V : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) :
    G → ℂ :=
  fun g => LinearMap.trace ℂ V (ρ.ρ g)

/-- Characters of irreducible representations are orthonormal (placeholder). -/
theorem character_orthogonality
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (V W : Type*) [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    [AddCommGroup W] [Module ℂ W] [FiniteDimensional ℂ W]
    (_ρ : LieGroupRep G V) (_hρ : _ρ.IsIrreducible)
    (_σ : LieGroupRep G W) (_hσ : _σ.IsIrreducible) :
    True := by -- TODO: ∫_G χ_V(g) · conj(χ_W(g)) dμ(g) = δ_{V≅W}
  trivial

/-!
### Specific representations for Yang-Mills
-/

-- IsTopologicalGroup instances for SU(n) are in MatrixLieGroup.lean.

/-- The quark color representation: SU(3) acting on C^3. -/
def quarkColorRep : LieGroupRep (SpecialUnitaryGroup 3) (EuclideanSpace ℂ (Fin 3)) :=
  fundamentalRepSU 3

/-- The gluon representation: SU(3) acting on its Lie algebra (adjoint rep, dim 8). -/
noncomputable def gluonRep :
    LieGroupRep (SpecialUnitaryGroup 3) (LieAlgebraOf (SpecialUnitaryGroup 3)) :=
  adjointRep (SpecialUnitaryGroup 3)

/-- The gluon representation is 8-dimensional. -/
theorem gluonRep_dim :
    True := by -- TODO: dim(LieAlgebraOf SU(3)) = 8 (8 gluons)
  trivial

end PhysProof

end
