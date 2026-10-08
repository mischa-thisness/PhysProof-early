import PhysProof.Physics.Classical.Lagrangian

set_option autoImplicit false

/-!
# s920 structure census: `AutonomousLagrangian` -- shape of the type

1. `equivFun` : the structure is EXACTLY the bare function type `Q → Q → ℝ`
   (no hidden constraint, no Prop field).
2. `inhabited_all` / `not_subsingleton` : inhabited and NOT a subsingleton at every `Q`
   (including the zero space `PUnit`-like spaces: `Q → Q → ℝ` contains the constants 0 and 1).
3. `freeParticle ≠ oscillator` : two physical inhabitants (same mass, different potential)
   are distinct terms.
4. Side check: `SmoothPath` (same file, docstring "smooth path") elaborates `ContDiff ℝ ⊤`,
   and in this Mathlib `⊤ : WithTop ℕ∞` is `ω` (analytic), not `∞` (smooth).
-/

open PhysProof
open scoped ContDiff

namespace S920AL

section Shape

variable (Q : Type*) [NormedAddCommGroup Q] [InnerProductSpace ℝ Q]

/-- The structure is the bare function type. -/
def equivFun : AutonomousLagrangian Q ≃ (Q → Q → ℝ) where
  toFun L := L.toFun
  invFun f := ⟨f⟩
  left_inv L := by cases L; rfl
  right_inv _ := rfl

theorem eq_iff_toFun (L₁ L₂ : AutonomousLagrangian Q) : L₁ = L₂ ↔ L₁.toFun = L₂.toFun := by
  constructor
  · rintro rfl; rfl
  · intro h; cases L₁; cases L₂; cases h; rfl

/-- Inhabited at every configuration space. -/
theorem inhabited_all : Nonempty (AutonomousLagrangian Q) := ⟨⟨fun _ _ => 0⟩⟩

/-- Not a subsingleton at any configuration space. -/
theorem not_subsingleton : ¬ Subsingleton (AutonomousLagrangian Q) := by
  intro hs
  have h := hs.elim ⟨fun _ _ => 0⟩ ⟨fun _ _ => 1⟩
  have := congrArg (fun L : AutonomousLagrangian Q => L.toFun 0 0) h
  simp at this

end Shape

/-- Free particle, m = 1. -/
noncomputable def freeParticle : AutonomousLagrangian ℝ :=
  kineticMinusPotential ℝ 1 one_pos (fun _ => 0)

/-- Harmonic oscillator, m = 1, V(x) = x²/2. -/
noncomputable def oscillator : AutonomousLagrangian ℝ :=
  kineticMinusPotential ℝ 1 one_pos (fun x => x ^ 2 / 2)

theorem free_ne_osc : freeParticle ≠ oscillator := by
  intro h
  have := congrArg (fun L : AutonomousLagrangian ℝ => L.toFun 1 0) h
  norm_num [freeParticle, oscillator, kineticMinusPotential] at this

/-- Side check: `SmoothPath`'s `ContDiff ℝ ⊤` is the ANALYTIC class `ω`. -/
example (a b : ℝ) : SmoothPath ℝ a b = {q : ℝ → ℝ // ContDiff ℝ ω q} := rfl

end S920AL

#print axioms S920AL.equivFun
#print axioms S920AL.eq_iff_toFun
#print axioms S920AL.inhabited_all
#print axioms S920AL.not_subsingleton
#print axioms S920AL.free_ne_osc
