import PhysProof.Foundations.Complexity.PolyTime
import PhysProof.Foundations.Complexity.FiniteComposition
import PhysProof.Util.AssertPureKernel

/-!
# Polynomial-time preprocessing and complement

Actual TM2 machines witness both closure properties. Composition constructs a
machine and bounds its output-transfer overhead. Boolean negation consumes
one input bit, writes its complement, resets the internal register, and halts
in one step. The existing InP/InNP definitions are unchanged.
-/
namespace PhysProof.Complexity

/-- Polynomial-time preprocessing preserves membership in P. -/
theorem InP.precompose {L : DecisionProblem} (hL : InP L)
    {f : List Bool → List Bool}
    (hf : Turing.TM2ComputableInPolyTime id id f) : InP (L ∘ f) := by
  obtain ⟨p⟩ := hL
  exact ⟨tm2PolyTimeComp hf p⟩

/-- A one-step transducer for a single encoded Boolean. -/
def boolNotMachine : Turing.FinTM2 where
  K := Bool
  k₀ := false
  k₁ := true
  Γ := fun _ => Bool
  Λ := Unit
  main := ()
  σ := Bool
  initialState := false
  m := fun _ =>
    Turing.TM2.Stmt.pop false (fun _ b => b.getD false)
      (Turing.TM2.Stmt.push true (fun b => !b)
        (Turing.TM2.Stmt.load (fun _ => false) Turing.TM2.Stmt.halt))

theorem boolNot_step (b : Bool) :
    boolNotMachine.step (Turing.initList boolNotMachine [b]) =
      some (Turing.haltList boolNotMachine [!b]) := by
  change some (Turing.TM2.Cfg.mk none false _) = some (Turing.TM2.Cfg.mk none false _)
  congr 2
  funext k
  cases k <;> rfl

noncomputable def boolNotComputable :
    Turing.TM2ComputableInPolyTime (fun b : Bool => [b]) (fun b : Bool => [b]) Bool.not where
  tm := boolNotMachine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := 1
  outputsFun b := by
    refine { steps := 1, evals_in_steps := ?_, steps_le_m := ?_ }
    · change boolNotMachine.step (Turing.initList boolNotMachine [b]) =
        some (Turing.haltList boolNotMachine [!b])
      exact boolNot_step b
    · simp

/-- Complement closure on the actual decision-problem definition. -/
theorem InP.complement {L : DecisionProblem} (hL : InP L) : InP (fun x => !(L x)) := by
  obtain ⟨p⟩ := hL
  exact ⟨tm2PolyTimeComp p boolNotComputable⟩

/-- A concrete new inhabitant of P, derived by the complement construction. -/
theorem inP_const_false : InP (fun _ => false) := inP_const_true.complement

#check InP.precompose
#check InP.complement
example : InP (fun _ => false) := inP_const_false
assert_pure_kernel InP.precompose
assert_pure_kernel InP.complement
assert_pure_kernel inP_const_false
end PhysProof.Complexity
