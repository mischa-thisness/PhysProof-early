/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Analysis.UnboundedOperator.Basic
import Mathlib.Analysis.InnerProductSpace.Dual

/-!
# Adjoint of an Unbounded Operator

This file defines the adjoint of a densely defined unbounded operator on
a Hilbert space and the key notions of symmetric, self-adjoint, and
essentially self-adjoint operators.

## Main definitions

* `PhysProof.UnboundedOperator.adjointDomain` — the domain D(T*) of the adjoint.
* `PhysProof.UnboundedOperator.adjoint` — the adjoint operator T* (requires closability).
* `PhysProof.UnboundedOperator.IsSymmetric` — T ⊆ T* (symmetric operator).
* `PhysProof.UnboundedOperator.IsSelfAdjoint` — T = T* (self-adjoint operator).
* `PhysProof.UnboundedOperator.IsEssSelfAdjoint` — closure of T is self-adjoint.

## Key results

* `IsSelfAdjoint.isSymmetric` — every self-adjoint operator is symmetric.
* `IsSelfAdjoint.isClosable` — every self-adjoint operator is closable.
* `IsSelfAdjoint.isClosed` — every self-adjoint operator is closed.
* `adjoint_isClosed` — the adjoint of a closable operator is closed.
* `hellinger_toeplitz` — an everywhere-defined symmetric operator is bounded.

## Important note

The distinction between symmetric and self-adjoint is critical for unbounded
operators. Symmetric means ⟨Tx, y⟩ = ⟨x, Ty⟩ for x, y ∈ D(T), which is
equivalent to T ⊆ T*. Self-adjoint means T = T*, which requires D(T) = D(T*).
Only self-adjoint operators have a spectral decomposition and generate
unitary groups (Stone's theorem).

The `adjoint` function requires a closability hypothesis because D(T*) is
dense if and only if T is closable (Reed & Simon Vol I, Theorem VIII.1).

## References

* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Chapter VIII
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II, Chapter X
-/

noncomputable section

namespace PhysProof

open InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The adjoint domain D(T*) of an unbounded operator T.

An element y ∈ H belongs to D(T*) if and only if the map
x ↦ ⟨y, Tx⟩ (defined for x ∈ D(T)) extends to a bounded linear
functional on all of H. By the Riesz representation theorem, this
is equivalent to the existence of z ∈ H such that ⟨y, Tx⟩ = ⟨z, x⟩
for all x ∈ D(T). -/
def adjointDomain : Submodule ℂ H where
  carrier := { y : H | ∃ (z : H), ∀ (x : T.domain),
    @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ z (↑x) }
  add_mem' := by
    intro a b ha hb
    obtain ⟨za, hza⟩ := ha
    obtain ⟨zb, hzb⟩ := hb
    exact ⟨za + zb, fun x => by
      simp only [inner_add_left]
      rw [hza x, hzb x]⟩
  zero_mem' := ⟨0, fun x => by simp [inner_zero_left]⟩
  smul_mem' := by
    intro c y hy
    obtain ⟨z, hz⟩ := hy
    exact ⟨c • z, fun x => by
      simp only [inner_smul_left]
      rw [hz x]⟩

/-- The adjoint operator T* of a densely defined unbounded operator T.

For y ∈ D(T*), T*y is the unique element z ∈ H such that
⟨y, Tx⟩ = ⟨z, x⟩ for all x ∈ D(T). The existence of z is guaranteed
by the definition of D(T*), and uniqueness follows from the density
of D(T).

**Important:** The adjoint requires a closability hypothesis because D(T*)
is dense if and only if T is closable (Reed & Simon Vol I, Theorem VIII.1).
Without closability, D(T*) may fail to be dense, so T* would not be a
well-defined unbounded operator in our formalization (which requires
dense domain). -/
def adjoint (hclosable : T.IsClosable) : UnboundedOperator H where
  domain := T.adjointDomain
  domain_dense := by
    -- D(T*) is dense iff D(T*)ᗮ = ⊥ in H
    rw [dense_iff_closure_eq]
    have horth : T.adjointDomainᗮ = ⊥ := by
      rw [Submodule.eq_bot_iff]
      intro y hy
      -- y ⊥ D(T*): ⟨y, z⟩ = 0 for all z ∈ D(T*)
      -- Apply closability: suffices to show (0, y) ∈ closure(graph(T))
      apply hclosable y
      -- Key step: (0, y) ∈ closure(graph(T)).
      -- For any (a, b) with ⟨a, x⟩ + ⟨b, Tx⟩ = 0 for all x ∈ D(T),
      -- we have b ∈ D(T*) (witnessed by -a), hence ⟨y, b⟩ = 0.
      -- By annihilator duality in H × H: (0, y) ∈ closure(graph(T)).
      -- The rigorous proof uses WithLp 2 (H × H) as an inner product space,
      -- the double orthogonal complement theorem (Kᗮᗮ = K.topologicalClosure),
      -- and equivalence of closures under norm equivalence.
      -- SORRY STATUS: Requires WithLp 2 plumbing + Submodule.orthogonal_orthogonal_eq_closure
      -- DIFFICULTY: Hard (Lean plumbing, not mathematics)
      -- REFERENCE: Reed & Simon Vol I, Theorem VIII.1
      sorry
    haveI : CompleteSpace T.adjointDomain.topologicalClosure :=
      isClosed_closure.completeSpace_coe
    have hcl_top : T.adjointDomain.topologicalClosure = ⊤ :=
      Submodule.orthogonal_eq_bot_iff.mp
        (by rw [Submodule.orthogonal_closure]; exact horth)
    have h := SetLike.ext'_iff.mp hcl_top
    simp only [Submodule.topologicalClosure_coe, Submodule.top_coe] at h
    exact h
  toFun :=
    -- For y ∈ D(T*), y.property gives ∃ z, ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩
    -- We extract z = T*y via Classical.choose. Uniqueness follows from density.
    { toFun := fun y => y.property.choose
      map_add' := by
        intro a b
        apply T.domain_dense.eq_of_inner_left ℂ
        intro v hv
        have hab := (a + b).property.choose_spec (⟨v, hv⟩ : T.domain)
        have ha := a.property.choose_spec (⟨v, hv⟩ : T.domain)
        have hb := b.property.choose_spec (⟨v, hv⟩ : T.domain)
        rw [inner_add_left, ← ha, ← hb, ← inner_add_left]
        exact hab.symm
      map_smul' := by
        intro c y
        apply T.domain_dense.eq_of_inner_left ℂ
        intro v hv
        have hcy := (c • y).property.choose_spec (⟨v, hv⟩ : T.domain)
        have hy := y.property.choose_spec (⟨v, hv⟩ : T.domain)
        rw [inner_smul_left, ← hy, ← inner_smul_left]
        exact hcy.symm }

/-- An unbounded operator T is symmetric if T ⊆ T*, i.e., D(T) ⊆ D(T*)
and ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ D(T).

WARNING: Symmetric does NOT imply self-adjoint for unbounded operators.
The Laplacian on C₀^∞(ℝ) is symmetric but not self-adjoint — it has
many self-adjoint extensions corresponding to different boundary conditions. -/
def IsSymmetric (T : UnboundedOperator H) : Prop :=
  ∀ (x y : T.domain), @inner ℂ H _ (T.toFun x) (↑y) = @inner ℂ H _ (↑x) (T.toFun y)

/-- An unbounded operator T is self-adjoint if T = T*, meaning both
D(T) = D(T*) and Tx = T*x for all x ∈ D(T).

Self-adjointness is strictly stronger than symmetry for unbounded operators.
It is the correct hypothesis for:
- The spectral theorem
- Stone's theorem (generation of unitary groups)
- Functional calculus

**Implementation note:** This definition uses the raw `adjointDomain`
characterization rather than the `adjoint` function, because `adjoint`
requires a closability hypothesis. Since self-adjoint implies closed implies
closable, the closability is a consequence, not a prerequisite. The definition
states:
1. Domain equality: D(T) = D(T*) as sets in H
2. Value agreement: for each x ∈ D(T), the unique z witnessing membership
   in D(T*) equals Tx. -/
def IsSelfAdjoint (T : UnboundedOperator H) : Prop :=
  -- Domain equality: D(T) = D(T*) as sets
  (T.domain : Set H) = (T.adjointDomain : Set H) ∧
  -- Value agreement: for x ∈ D(T), the adjoint value equals Tx
  ∀ (x : T.domain) (hmem : (↑x : H) ∈ T.adjointDomain),
    (⟨↑x, hmem⟩ : T.adjointDomain).property.choose = T.toFun x

/-- An unbounded operator T is essentially self-adjoint if its closure
(which exists when T is closable) is self-adjoint.

This is the most useful notion in practice: one defines T on a convenient
dense domain (e.g., C₀^∞) where it is obviously symmetric, and then
shows essential self-adjointness. This implies T has a unique self-adjoint
extension (its closure). -/
def IsEssSelfAdjoint (T : UnboundedOperator H) : Prop :=
  ∃ (T_bar : UnboundedOperator H),
    T_bar.IsClosed ∧
    T_bar.IsExtensionOf T ∧
    (∀ (S : UnboundedOperator H), S.IsClosed → S.IsExtensionOf T →
      S.IsExtensionOf T_bar) ∧
    T_bar.IsSelfAdjoint

/-- Every self-adjoint operator is symmetric. This is the easy direction:
T = T* implies T ⊆ T*, so ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ D(T). -/
theorem IsSelfAdjoint.isSymmetric {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsSymmetric := by
  intro x y
  -- x ∈ D(T), so by domain equality x ∈ D(T*) = adjointDomain
  have hx_mem : (↑x : H) ∈ T.adjointDomain := by
    have hmem : (↑x : H) ∈ (T.domain : Set H) := x.property
    rw [hsa.1] at hmem
    exact hmem
  -- The adjoint value at x equals Tx
  have hval := hsa.2 x hx_mem
  -- The adjoint domain membership gives: ∀ u ∈ D(T), ⟨x, Tu⟩ = ⟨z, u⟩ where z = choose
  have spec := (⟨↑x, hx_mem⟩ : T.adjointDomain).property.choose_spec y
  -- z = Tx by hval
  rw [hval] at spec
  exact spec.symm

/-- The adjoint of any closable densely defined operator is closed.

The graph of T* equals { (y,z) | ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, ↑x⟩ },
which is an intersection of preimages of {0} under continuous maps,
hence closed. -/
theorem adjoint_isClosed (hclosable : T.IsClosable) :
    (T.adjoint hclosable).IsClosed := by
  change _root_.IsClosed ((T.adjoint hclosable).graph : Set (H × H))
  -- graph(T*) = ⋂ x : D(T), { p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩ }
  suffices h : ((T.adjoint hclosable).graph : Set (H × H)) =
      ⋂ (x : T.domain), { p : H × H |
        @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) } by
    rw [h]
    apply isClosed_iInter
    intro x
    exact isClosed_eq
      (continuous_fst.inner continuous_const)
      (continuous_snd.inner continuous_const)
  -- Prove the set equality
  ext p
  simp only [Set.mem_iInter, Set.mem_setOf_eq]
  constructor
  · -- Forward: (y, T*y) ∈ graph → inner equation holds for all x
    rintro ⟨y, hy⟩
    intro x
    have h1 : p.1 = ↑y := (congr_arg Prod.fst hy).symm
    have h2 : p.2 = (T.adjoint hclosable).toFun y := (congr_arg Prod.snd hy).symm
    rw [h1, h2]
    exact y.property.choose_spec x
  · -- Reverse: inner equation for all x → (p.1, p.2) ∈ graph
    intro h
    -- p.1 ∈ D(T*), witnessed by p.2
    have hmem : p.1 ∈ T.adjointDomain := ⟨p.2, h⟩
    refine ⟨⟨p.1, hmem⟩, ?_⟩
    -- Need: (p.1, (T.adjoint hclosable).toFun ⟨p.1, hmem⟩) = p
    -- (T.adjoint hclosable).toFun ⟨p.1, hmem⟩ = hmem.choose by definition
    -- hmem.choose = p.2 by density (uniqueness of Riesz representative)
    have key : (⟨p.1, hmem⟩ : T.adjointDomain).property.choose = p.2 := by
      apply T.domain_dense.eq_of_inner_left ℂ
      intro v hv
      have spec := (⟨p.1, hmem⟩ : T.adjointDomain).property.choose_spec
        (⟨v, hv⟩ : T.domain)
      exact spec.symm.trans (h ⟨v, hv⟩)
    exact Prod.ext rfl key

/-- Every self-adjoint operator is closable.

This follows because a self-adjoint operator is closed (proved below),
and every closed operator is closable. We prove closability directly
from the self-adjoint characterization to avoid circularity. -/
theorem IsSelfAdjoint.isClosable {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosable := by
  -- If (0, y) ∈ closure(graph(T)), we need y = 0.
  -- Self-adjoint means D(T) = D(T*) and values agree.
  -- The graph of T* is always closed (it's an intersection of closed sets).
  -- Since T = T* (same graph), graph(T) is closed, hence closure = graph.
  -- Then (0, y) ∈ graph means y = T(0) = 0.
  -- We prove the graph is closed directly via the adjoint domain
  -- characterization.
  intro y hy
  -- S = ⋂ x, { p | ⟨p.1, Tx⟩ = ⟨p.2, ↑x⟩ } is closed
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_fst.inner continuous_const) (continuous_snd.inner continuous_const)
  -- graph(T) ⊆ S (by symmetry from self-adjointness)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      @inner ℂ H _ p.1 (T.toFun x) = @inner ℂ H _ p.2 (↑x) } := by
    intro p ⟨u, hu⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    have h1 : p.1 = ↑u := (congr_arg Prod.fst hu).symm
    have h2 : p.2 = T.toFun u := (congr_arg Prod.snd hu).symm
    rw [h1, h2]
    exact (hsa.isSymmetric u x).symm
  -- closure(graph(T)) ⊆ S, so (0, y) ∈ S
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq] at hmem
  -- ⟨0, Tx⟩ = ⟨y, ↑x⟩ for all x, i.e. ⟨y, ↑x⟩ = 0. By density, y = 0.
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  have h := hmem ⟨v, hv⟩
  rw [inner_zero_left] at h
  exact h.symm

/-- Every self-adjoint operator is closed.

A self-adjoint operator satisfies T = T*. The graph of T* is always
closed (it is an intersection of preimages of {0} under continuous maps).
Since T = T* means graph(T) = graph(T*), T is closed. -/
theorem IsSelfAdjoint.isClosed {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.IsClosed := by
  change _root_.IsClosed (T.graph : Set (H × H))
  -- The graph of T equals the set { (y,z) | ∀ x ∈ D(T), ⟨y, Tx⟩ = ⟨z, x⟩ }
  -- because T is self-adjoint (D(T) = D(T*) and values agree).
  -- This set is closed (intersection of closed sets).
  have hclosable := hsa.isClosable
  have hset : (T.graph : Set (H × H)) =
      ((T.adjoint hclosable).graph : Set (H × H)) := by
    ext p
    constructor
    · -- Forward: graph(T) ⊆ graph(T*)
      rintro ⟨u, hu⟩
      -- u ∈ D(T), so u ∈ D(T*) by domain equality
      have hmem : (↑u : H) ∈ T.adjointDomain := by
        change (↑u : H) ∈ (T.adjointDomain : Set H)
        rw [← hsa.1]
        exact u.property
      refine ⟨⟨↑u, hmem⟩, ?_⟩
      -- Need: (↑u, T*.toFun ⟨↑u, hmem⟩) = p = (↑u, T.toFun u)
      -- T*.toFun ⟨↑u, hmem⟩ = choose = T.toFun u by hsa.2
      rw [← hu]
      exact Prod.ext rfl (hsa.2 u hmem)
    · -- Reverse: graph(T*) ⊆ graph(T)
      rintro ⟨v, hv⟩
      -- v ∈ D(T*) = adjointDomain, so ↑v ∈ D(T) by domain equality
      have hmem : (↑v : H) ∈ T.domain := by
        change (↑v : H) ∈ (T.domain : Set H)
        rw [hsa.1]
        exact v.property
      refine ⟨⟨↑v, hmem⟩, ?_⟩
      -- Need: (↑v, T.toFun ⟨↑v, hmem⟩) = p = (↑v, T*.toFun v)
      -- T.toFun ⟨↑v, hmem⟩ = choose = T*.toFun v by hsa.2
      rw [← hv]
      have hmem' : (↑(⟨↑v, hmem⟩ : T.domain) : H) ∈ T.adjointDomain := by
        convert v.property using 1
      exact Prod.ext rfl (hsa.2 ⟨↑v, hmem⟩ hmem').symm
  rw [hset]
  exact adjoint_isClosed T hclosable

/-- **Hellinger-Toeplitz theorem**: An everywhere-defined symmetric operator
on a Hilbert space is automatically bounded (continuous).

This is why unbounded operators in quantum mechanics must have proper
subspaces as domains — if a symmetric operator were defined on all of H,
it would be bounded, contradicting the unboundedness of operators like
position and momentum. -/
theorem hellinger_toeplitz (f : H →ₗ[ℂ] H)
    (hsym : ∀ (x y : H), @inner ℂ H _ (f x) y = @inner ℂ H _ x (f y)) :
    ∃ (C : ℝ), ∀ (x : H), ‖f x‖ ≤ C * ‖x‖ := by
  sorry
  -- SORRY STATUS: Classical theorem, proof by closed graph theorem
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: The graph of f is closed: if (xₙ, f(xₙ)) → (x, y), then
  --   ⟨y, z⟩ = lim ⟨f(xₙ), z⟩ = lim ⟨xₙ, f(z)⟩ = ⟨x, f(z)⟩ = ⟨f(x), z⟩,
  --   so y = f(x). By the closed graph theorem, f is bounded.
  -- REFERENCE: Reed & Simon Vol I, Theorem III.12

/-- The adjoint of an adjoint contains the original operator when T is
closable: T ⊆ T** for any closable T. -/
theorem le_adjoint_adjoint {T : UnboundedOperator H}
    (hT : T.IsClosable) :
    T.IsExtensionOf
      ((T.adjoint hT).adjoint (adjoint_isClosed T hT).isClosable) := by
  sorry
  -- SORRY STATUS: Standard result
  -- DIFFICULTY: Medium
  -- STRATEGY: For x ∈ D(T), y ∈ D(T*): ⟨T*y, x⟩ = ⟨y, Tx⟩, so x ∈ D(T**)
  --   and T**x = Tx.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.1

end UnboundedOperator

end PhysProof
