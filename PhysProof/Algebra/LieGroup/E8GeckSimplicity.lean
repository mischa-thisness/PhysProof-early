import PhysProof.Algebra.LieGroup.E8GeckRootIdentification
import Mathlib.Algebra.Lie.Weights.IsSimple
import Mathlib.Algebra.Lie.Prod

/-!
# Simplicity of the actual split real E8 algebra

The earned root equivalence intertwines the actual reflections. Pulling back
invariant subspaces therefore transports the proved E8 irreducibility to the
actual Cartan root system. The Killing-algebra criterion gives simplicity over
ℝ. This result is about the split matrix algebra, not a compact form or group.
-/

noncomputable section
namespace PhysProof.E8GeckSimplicity
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRootIdentification
open LieAlgebra LieModule
local instance : DecidableEq Root := Classical.decEq _
local instance : LieAlgebra.IsKilling ℝ Algebra := E8GeckKillingForm.isKilling
local instance : IsTriangularizable ℝ Cartan Algebra := cartan_triangularizable
local notation "Q" => LieAlgebra.IsKilling.rootSystem Cartan

/-- The actual root equivalence conjugates every reflection on the full weight space. -/
theorem reflection_intertwining (i : Root) (x : Fin 8 → ℝ) :
    rootEquivalence.toHom.weightMap (pairing.reflection i x) =
      (Q).reflection (rootEquivalence.toHom.indexEquiv i)
        (rootEquivalence.toHom.weightMap x) := by
  let F := rootEquivalence.toHom
  have hp : (Q).coroot' (F.indexEquiv i) (F.weightMap x) = pairing.coroot' i x := by
    have h := LinearMap.congr_fun
      (RootPairing.Hom.weight_coweight_transpose_apply pairing Q
        ((Q).coroot (F.indexEquiv i)) F) x
    change (Q).toLinearMap (F.weightMap x) ((Q).coroot (F.indexEquiv i)) =
      pairing.toLinearMap x (F.coweightMap ((Q).coroot (F.indexEquiv i))) at h
    rw [RootPairing.Hom.coroot_coweightMap_apply, Equiv.symm_apply_apply] at h
    exact h
  change F.weightMap (pairing.reflection i x) = (Q).reflection (F.indexEquiv i) (F.weightMap x)
  simp only [RootPairing.reflection_apply, map_sub, map_smul,
    RootPairing.Hom.root_weightMap_apply, hp]

/-- Irreducibility is transported by the earned reflection intertwining, not assumed. -/
theorem actual_root_irreducible : (Q).IsIrreducible := by
  -- RC2: `RootPairing.Equiv.weightEquiv` now takes `P Q` implicitly (`variable {P Q}` in
  -- `namespace Equiv`, Mathlib/LinearAlgebra/RootSystem/Hom.lean:282,285; same body as 4.30
  -- :272); both are inferred from `rootEquivalence`'s type (`(Q := _)` cannot parse: `Q` is
  -- a local notation token here).
  let e := RootPairing.Equiv.weightEquiv rootEquivalence
  letI : Nontrivial (Module.Dual ℝ Cartan) := e.symm.nontrivial
  apply RootPairing.IsIrreducible.mk'
  intro q hstable hne
  let p := q.comap e.toLinearMap
  have hpstable : ∀ i, p ∈ Module.End.invtSubmodule (pairing.reflection i) := by
    intro i
    apply (Module.End.mem_invtSubmodule_iff_forall_mem_of_mem _).mpr
    intro x hx
    change e (pairing.reflection i x) ∈ q
    change e x ∈ q at hx
    have h := ((Module.End.mem_invtSubmodule_iff_forall_mem_of_mem _).mp
      (hstable (rootEquivalence.toHom.indexEquiv i))) (e x) hx
    rw [show e (pairing.reflection i x) =
      (Q).reflection (rootEquivalence.toHom.indexEquiv i) (e x) from
        reflection_intertwining i x]
    exact h
  have hpne : p ≠ ⊥ := by
    intro hp
    apply hne
    apply bot_unique
    intro y hy
    obtain ⟨x, rfl⟩ := e.surjective y
    have hx : x ∈ p := hy
    rw [hp] at hx
    have hx0 : x = 0 := (Submodule.mem_bot ℝ).mp hx
    simpa only [Submodule.mem_bot, map_zero] using congrArg e hx0
  have hptop : p = ⊤ :=
    RootPairing.IsIrreducible.eq_top_of_invtSubmodule_reflection p hpstable hpne
  apply top_unique
  intro y _
  obtain ⟨x, rfl⟩ := e.surjective y
  have hx : x ∈ p := by rw [hptop]; exact Submodule.mem_top
  exact hx

/-- The actual generated split real E8 Lie algebra is simple. -/
theorem isSimple : LieAlgebra.IsSimple ℝ Algebra :=
  (LieAlgebra.IsKilling.isSimple_iff_isIrreducible (H := Cartan)).mp actual_root_irreducible

local instance : LieAlgebra.IsSimple ℝ Algebra := isSimple

theorem ideal_dichotomy (I : LieIdeal ℝ Algebra) : I = ⊥ ∨ I = ⊤ :=
  LieAlgebra.IsSimple.eq_bot_or_eq_top I

/-- Every genuine nonzero element generates the entire algebra as a Lie ideal. -/
theorem ideal_eq_top_of_nonzero {I : LieIdeal ℝ Algebra} {x : Algebra}
    (hx : x ∈ I) (hne : x ≠ 0) : I = ⊤ := by
  rcases ideal_dichotomy I with hI | hI
  · rw [hI, LieSubmodule.mem_bot] at hx
    exact False.elim (hne hx)
  · exact hI

theorem lieSpan_singleton (x : Algebra) (hx : x ≠ 0) :
    LieSubmodule.lieSpan ℝ Algebra ({x} : Set Algebra) = ⊤ :=
  ideal_eq_top_of_nonzero (LieSubmodule.subset_lieSpan (Set.mem_singleton x)) hx

/-- The actual Cartan generator is a nonzero ideal generator. -/
theorem cartan_generator_ideal_control :
    LieSubmodule.lieSpan ℝ Algebra ({generators.h (baseIndex 0)} : Set Algebra) = ⊤ :=
  lieSpan_singleton _ (generators.sl2 (baseIndex 0)).h_ne_zero

/-- The actual simple-root generators witness noncommutativity. -/
theorem nonabelian_control :
    ⁅generators.e (baseIndex 0), generators.f (baseIndex 0)⁆ =
      generators.h (baseIndex 0) ∧ generators.h (baseIndex 0) ≠ 0 :=
  ⟨(generators.sl2 (baseIndex 0)).lie_e_f, (generators.sl2 (baseIndex 0)).h_ne_zero⟩

/-- The product has a genuine proper nonzero ideal, unlike the actual E8 factor. -/
theorem product_ideal_control :
    (LieHom.fst ℝ Algebra Algebra).ker ≠ ⊥ ∧
      (LieHom.fst ℝ Algebra Algebra).ker ≠ ⊤ := by
  have hh : generators.h (baseIndex 0) ≠ 0 := (generators.sl2 (baseIndex 0)).h_ne_zero
  constructor
  · intro he
    have hm : (0, generators.h (baseIndex 0)) ∈ (LieHom.fst ℝ Algebra Algebra).ker := by
      rw [LieHom.mem_ker]
      rfl
    rw [he, LieSubmodule.mem_bot] at hm
    exact hh (congrArg Prod.snd hm)
  · intro he
    have hm : (generators.h (baseIndex 0), 0) ∈ (LieHom.fst ℝ Algebra Algebra).ker := by
      rw [he]; exact LieSubmodule.mem_top _
    rw [LieHom.mem_ker] at hm
    exact hh hm

theorem product_not_simple : ¬ LieAlgebra.IsSimple ℝ (Algebra × Algebra) := by
  intro h
  letI := h
  rcases LieAlgebra.IsSimple.eq_bot_or_eq_top (LieHom.fst ℝ Algebra Algebra).ker with h | h
  · exact product_ideal_control.1 h
  · exact product_ideal_control.2 h

#check isSimple
#check ideal_dichotomy
#check product_not_simple
example : LieAlgebra.IsSimple ℝ Algebra := isSimple

assert_pure_kernel reflection_intertwining
assert_pure_kernel actual_root_irreducible
assert_pure_kernel isSimple
assert_pure_kernel ideal_dichotomy
assert_pure_kernel ideal_eq_top_of_nonzero
assert_pure_kernel lieSpan_singleton
assert_pure_kernel cartan_generator_ideal_control
assert_pure_kernel nonabelian_control
assert_pure_kernel product_ideal_control
assert_pure_kernel product_not_simple
#print axioms reflection_intertwining
#print axioms actual_root_irreducible
#print axioms isSimple
#print axioms cartan_generator_ideal_control
#print axioms nonabelian_control
#print axioms product_not_simple
end PhysProof.E8GeckSimplicity
