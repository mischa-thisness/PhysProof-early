import PhysProof.Foundations.Complexity.CookLevin.Encoding
import PhysProof.Foundations.Complexity.CookLevin.FiniteAlphabetBridge
import PhysProof.Foundations.Complexity.PolyTimeClosure

/-!
# A linear-time unary-header removal machine

An actual TM2 removes the leading unary header in at most input length plus one
steps. Composing it with an original polynomial-time verifier computes that
verifier on the concatenated input/certificate from a source-framed input.
This conversion does not enforce certificate length or prove NP-class equality.
-/
namespace PhysProof.CookLevin
open Turing StateTransition
open Complexity.Binary (Trace)

/-- Remove all leading true bits and the next delimiter, if present. -/
def stripHeader : List Bool → List Bool
  | [] => []
  | false :: rest => rest
  | true :: rest => stripHeader rest

/-- Exact number of TM2 transitions used by header removal. -/
def headerSteps : List Bool → ℕ
  | [] | false :: _ => 1
  | true :: rest => headerSteps rest + 1

def stripHeaderMachine : FinTM2 where
  K := Unit
  k₀ := ()
  k₁ := ()
  Γ _ := Bool
  Λ := Unit
  main := ()
  σ := Bool
  initialState := false
  m _ := .peek () (fun _ b => b.getD false)
    (.pop () (fun v _ => v)
      (.branch id (.load (fun _ => false) (.goto (fun _ => ())))
        (.load (fun _ => false) .halt)))

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] stripHeaderMachine FinTM2.Cfg

theorem stripHeader_step_true (rest : List Bool) :
    stripHeaderMachine.step (initList stripHeaderMachine (true :: rest)) =
      some (initList stripHeaderMachine rest) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2

theorem stripHeader_step_false (rest : List Bool) :
    stripHeaderMachine.step (initList stripHeaderMachine (false :: rest)) =
      some (haltList stripHeaderMachine rest) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2

theorem stripHeader_step_nil :
    stripHeaderMachine.step (initList stripHeaderMachine []) =
      some (haltList stripHeaderMachine []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2

theorem stripHeader_trace (bits : List Bool) :
    Trace stripHeaderMachine.step (headerSteps bits) (initList stripHeaderMachine bits)
      (haltList stripHeaderMachine (stripHeader bits)) := by
  induction bits with
  | nil => exact .cons stripHeader_step_nil (.refl _)
  | cons b rest ih =>
    cases b with
    | false => exact .cons (stripHeader_step_false rest) (.refl _)
    | true => exact .cons (stripHeader_step_true rest) ih

theorem headerSteps_le (bits : List Bool) : headerSteps bits ≤ bits.length + 1 := by
  induction bits with
  | nil => rfl
  | cons b rest ih => cases b <;> simp only [headerSteps, List.length_cons] <;> omega

noncomputable def stripHeaderComputable :
    TM2ComputableInPolyTime id id stripHeader where
  tm := stripHeaderMachine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := Polynomial.X + 1
  outputsFun bits := by
    refine { steps := headerSteps bits, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind stripHeaderMachine.step)^[headerSteps bits]
        (some (initList stripHeaderMachine (bits.map id))) =
          some (haltList stripHeaderMachine ((stripHeader bits).map id))
      simpa only [List.map_id] using (stripHeader_trace bits).iterate_eq
    · simpa using headerSteps_le bits

theorem stripHeader_natBits (n : ℕ) (rest : List Bool) :
    stripHeader (natBits n ++ rest) = rest := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simpa only [natBits, List.replicate_succ, List.cons_append, List.singleton_append,
      List.append_assoc, stripHeader] using ih

theorem stripHeader_pairBits (p : List Bool × List Bool) :
    stripHeader (pairBits p) = p.1 ++ p.2 := by
  simpa only [pairBits, List.append_assoc] using
    stripHeader_natBits p.1.length (p.1 ++ p.2)

/-- Framed input is converted by an actual polynomial-time machine before checking.
This only runs the original verifier; it does not impose a certificate-length test. -/
noncomputable def framedOriginalVerifier (V : Complexity.DecisionProblem)
    (h : TM2ComputableInPolyTime id (fun b : Bool => [b]) V) :
    TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) (fun p => V (p.1 ++ p.2)) := by
  let c := Complexity.tm2PolyTimeComp stripHeaderComputable h
  exact {
    toTM2ComputableAux := c.toTM2ComputableAux
    time := c.time
    outputsFun := fun p => by
      simpa only [Function.comp_apply, stripHeader_pairBits, id_eq] using c.outputsFun (pairBits p) }


/-- Original NP has a finite-alphabet framed verifier when its exact-length
certificate clause is retained. This is deliberately not `CookLevin.InNP`. -/
theorem original_inNP_has_framed_exact_verifier (L : Complexity.DecisionProblem)
    (hL : Complexity.InNP L) :
    ∃ V : NPVerifier, ∀ x, L x = true ↔ ∃ w,
      w.length = V.witnessBound.eval x.length ∧ V.verify (x,w) = true := by
  obtain ⟨p,V,⟨h⟩,hV⟩ := hL
  exact ⟨NPVerifier.ofPolyTime p (fun q => V (q.1 ++ q.2))
    (framedOriginalVerifier V h),hV⟩

example : stripHeader (pairBits ([true,false],[false,true])) =
    [true,false,false,true] := stripHeader_pairBits _
example : headerSteps [true,true,false,true] = 3 := rfl
example : stripHeader [true,true] = [] := rfl

#check framedOriginalVerifier
assert_pure_kernel stripHeaderComputable
assert_pure_kernel framedOriginalVerifier
assert_pure_kernel original_inNP_has_framed_exact_verifier
end PhysProof.CookLevin
