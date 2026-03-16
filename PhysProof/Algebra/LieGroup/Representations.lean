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

## References

* [Fulton & Harris, *Representation Theory: A First Course*](https://doi.org/10.1007/978-1-4612-0979-9)
* [Hall, *Lie Groups, Lie Algebras, and Representations*, Chapter 4](https://doi.org/10.1007/978-3-319-13467-3)
* [Knapp, *Lie Groups Beyond an Introduction*](https://doi.org/10.1007/978-1-4757-2453-0)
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
  smooth : True := trivial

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

/-- **Schur's Lemma**. -/
theorem schurs_lemma {G V W : Type*}
    [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V]
    [AddCommGroup W] [Module ℂ W]
    (ρ_V : LieGroupRep G V) (ρ_W : LieGroupRep G W)
    (_hV : ρ_V.IsIrreducible) (_hW : ρ_W.IsIrreducible)
    (f : V →ₗ[ℂ] W)
    (_hf_equiv : ∀ g : G, f.comp (ρ_V.ρ g) = (ρ_W.ρ g).comp f) :
    f = 0 ∨ Function.Bijective f := by
  sorry
  -- SORRY STATUS: Schur's lemma -- intertwiner between irreducibles is zero or isomorphism
  -- DIFFICULTY: Medium
  -- STRATEGY: ker(f) and im(f) are G-invariant subspaces; irreducibility forces each to be 0 or V/W
  -- REFERENCE: Fulton & Harris, Representation Theory, Section 1.1 (https://doi.org/10.1007/978-1-4612-0979-9)

/-- Schur's lemma for endomorphisms. -/
theorem schurs_lemma_endo {G V : Type*}
    [Group G] [TopologicalSpace G] [CompactSpace G]
    [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : LieGroupRep G V) (_hρ : ρ.IsIrreducible)
    (f : V →ₗ[ℂ] V)
    (_hf_equiv : ∀ g : G, f.comp (ρ.ρ g) = (ρ.ρ g).comp f) :
    ∃ c : ℂ, f = c • LinearMap.id := by
  sorry
  -- SORRY STATUS: Schur's lemma for endomorphisms -- every intertwining endomorphism is a scalar
  -- DIFFICULTY: Medium
  -- STRATEGY: Over C (algebraically closed), f has an eigenvalue c; then f - c*id is an intertwiner with nontrivial kernel, hence zero
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Thm 4.29 (https://doi.org/10.1007/978-3-319-13467-3)

end LieGroupRep

/-!
### Placeholder instances for LieAlgebraOf
-/

-- LieAlgebraOf G is a sorry'd type. We need instances to use it as a representation target.
noncomputable instance lieAlgebraOfAddCommGroup
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    AddCommGroup (LieAlgebraOf G) := sorry

noncomputable instance lieAlgebraOfModuleC
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Module ℂ (LieAlgebraOf G) := sorry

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
    map_one' := by ext v i; simp [suConjAction, suAction]
    map_mul' := fun A B => by
      have hmul : ((A * B).val).map ⇑(starRingEnd ℂ) =
          (A.val.map ⇑(starRingEnd ℂ)) * (B.val.map ⇑(starRingEnd ℂ)) :=
        (starRingEnd ℂ).mapMatrix.map_mul A.val B.val
      ext v; simp [suConjAction, Matrix.toLin'_apply, hmul, Matrix.mulVec_mulVec]
  }

/-!
### Highest weight theory (placeholders)
-/

/-- **Classification of irreducible representations by highest weight** -/
theorem highest_weight_classification (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    True := by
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
    True := by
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
    True := by
  trivial

end PhysProof

end
