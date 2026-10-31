import PhysProof.Foundations.Complexity.CookLevin.PolynomialMachine
import PhysProof.Foundations.Complexity.PolyTimeClosure

/-!
# Measuring words before computing certificate bounds

Two actual machines count every input bit, including false bits. A generic
three-label machine preserves its source and unrelated tapes, using empty
scratch space. A standalone two-label machine consumes its source and halts
cleanly with the unary length. Composing the latter with the fixed-polynomial
calculator computes p(|input|) in polynomial time. No certificate normalization
or equivalence of NP definitions is asserted here.
-/
namespace PhysProof.CookLevin.Machines.WordLengthMachine
open Turing StateTransition
open Complexity.Binary (Trace)

private theorem transducedLength (bits : List Bool) :
    MachineTransducer.output (fun (_ : Unit) (_ : Bool) => ()) (fun _ _ => [true]) () bits =
      List.replicate bits.length true := by
  induction bits with
  | nil => rfl
  | cons b bs ih =>
    simpa [MachineTransducer.output, List.replicate_succ] using congrArg (true :: ·) ih

section Preserving
variable {K : Type} [DecidableEq K]

/-- Scan, emit one true for either input bit, then restore the source. -/
def preservingProgram (source scratch destination : K) :
    Fin 3 → TM2.Stmt (fun _ : K => Bool) (Fin 3)
      (MachineTransducerCopy.State Unit Unit)
  | 0 => MachineTransducerCopy.scanLoop source scratch () (fun _ _ => 1) 2
  | 1 => MachineTransducerCopy.emitter destination (fun _ _ => ())
      (fun _ _ => [true]) 0 () false
  | _ => MachineTransfer.loopAt scratch source id false 2 none

/-- Exact linear runtime and the complete frame condition: only destination
changes; the source is restored and scratch remains empty. -/
theorem preservingTrace (source scratch destination : K)
    (hs : source ≠ scratch) (hd : source ≠ destination) (ht : scratch ≠ destination)
    (base : K → List Bool) (empty : base scratch = []) :
    (MachineComposition.advance (TM2.step (preservingProgram source scratch destination)))^[
      3 * (base source).length + 2]
      (some ⟨some 0, (((), ()), none), base⟩) =
        some ⟨none, (((), ()), none), Function.update base destination
          (List.replicate (base source).length true ++ base destination)⟩ := by
  have h := MachineTransducerCopy.transduceCopyTrace source scratch destination hs hd ht
    () (fun _ _ => ()) (fun _ _ => [true]) 0 2 (fun _ _ => 1) none
    (preservingProgram source scratch destination) rfl (by intro q b; rfl) rfl
    base empty () () none
  simpa only [transducedLength, List.reverse_replicate] using h

/-- If the destination holds a delimiter and a suffix, the result is the
encoded length followed by that same suffix. -/
theorem preservingUnary (source scratch destination : K)
    (hs : source ≠ scratch) (hd : source ≠ destination) (ht : scratch ≠ destination)
    (base : K → List Bool) (empty : base scratch = [])
    (suffix : List Bool) (delimiter : base destination = false :: suffix) :
    (MachineComposition.advance (TM2.step (preservingProgram source scratch destination)))^[
      3 * (base source).length + 2]
      (some ⟨some 0, (((), ()), none), base⟩) =
        some ⟨none, (((), ()), none), Function.update base destination
          (natBits (base source).length ++ suffix)⟩ := by
  simpa [delimiter, natBits, List.append_assoc] using
    preservingTrace source scratch destination hs hd ht base empty
end Preserving

/-- An independent clean-output machine, usable by generic TM2 composition. -/
def machine : FinTM2 where
  K := Bool
  k₀ := false
  k₁ := true
  Γ _ := Bool
  Λ := Bool
  main := false
  σ := Option Bool
  initialState := none
  m
    | false => .push true (fun _ => false) (.goto fun _ => true)
    | true => .pop false (fun _ b => b)
        (.branch Option.isSome
          (.push true (fun _ => true) (.load (fun _ => none) (.goto fun _ => true)))
          (.load (fun _ => none) .halt))

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine FinTM2.Cfg

def scanCfg (input output : List Bool) : machine.Cfg :=
  ⟨some true, none, fun (k : Bool) => if k then output else input⟩

theorem startStep (bits : List Bool) :
    machine.step (initList machine bits) = some (scanCfg bits [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem scanStep (b : Bool) (bits output : List Bool) :
    machine.step (scanCfg (b :: bits) output) = some (scanCfg bits (true :: output)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem finishStep (output : List Bool) :
    machine.step (scanCfg [] output) = some (haltList machine output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem scanTrace (bits output : List Bool) :
    Trace machine.step (bits.length + 1) (scanCfg bits output)
      (haltList machine (List.replicate bits.length true ++ output)) := by
  induction bits generalizing output with
  | nil => exact .cons (finishStep output) (.refl _)
  | cons b bs ih =>
    have h := Trace.cons (scanStep b bs output) (ih (true :: output))
    simpa only [List.length_cons, List.replicate_succ', List.append_assoc,
      List.singleton_append] using h

theorem lengthTrace (bits : List Bool) :
    Trace machine.step (bits.length + 2) (initList machine bits)
      (haltList machine (natBits bits.length)) := by
  exact .cons (startStep bits) (scanTrace bits [false])

noncomputable def computableInPolyTime :
    TM2ComputableInPolyTime id natBits (List.length (α := Bool)) where
  tm := machine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := Polynomial.X + 2
  outputsFun bits := by
    refine { steps := bits.length + 2, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind machine.step)^[bits.length + 2]
        (some (initList machine (bits.map id))) =
          some (haltList machine ((natBits bits.length).map id))
      simpa only [List.map_id] using (lengthTrace bits).iterate_eq
    · simp

/-- An actual polynomial-time computation of the bound, still separate from
the certificate comparison/padding and verifier composition. -/
noncomputable def polynomialBound (p : Polynomial ℕ) :
    TM2ComputableInPolyTime id natBits (fun bits : List Bool => p.eval bits.length) :=
  Complexity.tm2PolyTimeComp computableInPolyTime (PolynomialMachine.computableInPolyTime p)

example : Trace machine.step 5 (initList machine [false, true, false])
    (haltList machine [true, true, true, false]) := lengthTrace [false, true, false]
example : Trace machine.step 2 (initList machine []) (haltList machine [false]) := lengthTrace []

/- A false bit is data here, not a delimiter. The nonempty suffix and unrelated
tape make this a nontrivial inhabitant of the preservation conclusion. -/
private def exampleTapes : Fin 4 → List Bool
  | 0 => [false, true, false]
  | 1 => []
  | 2 => [false, true, false]
  | _ => [false, false]

example :
    (MachineComposition.advance (TM2.step (preservingProgram (0 : Fin 4) 1 2)))^[11]
      (some ⟨some 0, (((), ()), none), exampleTapes⟩) =
        some ⟨none, (((), ()), none), Function.update exampleTapes 2
          [true, true, true, false, true, false]⟩ :=
  preservingUnary 0 1 2 (by decide) (by decide) (by decide)
    exampleTapes rfl [true, false] rfl

example :
    (Function.update exampleTapes 2 [true, true, true, false, true, false]) 0 =
      [false, true, false] ∧
    (Function.update exampleTapes 2 [true, true, true, false, true, false]) 3 =
      [false, false] := by decide


#check preservingUnary
#check polynomialBound
assert_pure_kernel preservingTrace
assert_pure_kernel computableInPolyTime
assert_pure_kernel polynomialBound
end PhysProof.CookLevin.Machines.WordLengthMachine
