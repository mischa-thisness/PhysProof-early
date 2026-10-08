import PhysProof.Foundations.Complexity.FiniteAlphabet
import PhysProof.Foundations.Complexity.CookLevin.Model
import PhysProof.Foundations.Complexity.PolyTime

/-!
# Eliminating the work-alphabet side condition

The source verifier's finite-work-alphabet premise is redundant: a polynomial-time
TM2 computation can be restricted without changing its input/output encodings,
function or time polynomial. This addresses the alphabet mismatch only. The
source's unary framing and bounded certificates are still different from the
original PhysProof concatenation and exact-length convention.
-/
namespace PhysProof.CookLevin
open TM2FiniteAlphabet

/-- Build a source-model verifier from a computation with arbitrary work alphabets. -/
noncomputable def NPVerifier.ofPolyTime (p : Polynomial ℕ)
    (verify : List Bool × List Bool → Bool)
    (h : Turing.TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) verify) : NPVerifier where
  witnessBound := p
  verify := verify
  computation := restrictPolyTime h
  finiteAlphabet := restrictPolyTime_finite h

/-- Finite alphabets add no restriction to the source's framed verifier class. -/
theorem inNP_iff_unrestricted_alphabet (L : List Bool → Prop) :
    InNP L ↔ ∃ (p : Polynomial ℕ) (verify : List Bool × List Bool → Bool),
      Nonempty (Turing.TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) verify) ∧
      ∀ x, L x ↔ ∃ w, w.length ≤ p.eval x.length ∧ verify (x,w) = true := by
  constructor
  · rintro ⟨V,hV⟩
    exact ⟨V.witnessBound,V.verify,⟨V.computation⟩,hV⟩
  · rintro ⟨p,verify,⟨h⟩,hV⟩
    exact ⟨NPVerifier.ofPolyTime p verify h,hV⟩

/-- PhysProof's original P definition also always has a finite-alphabet witness. -/
theorem original_inP_iff_finite_alphabet (L : Complexity.DecisionProblem) :
    Complexity.InP L ↔ ∃ h : Turing.TM2ComputableInPolyTime
      (fun x : List Bool => x) (fun b : Bool => [b]) L, FiniteAlphabet h.tm := by
  constructor
  · rintro ⟨h⟩
    exact ⟨restrictPolyTime h,restrictPolyTime_finite h⟩
  · rintro ⟨h,_⟩
    exact ⟨h⟩

example : ∃ h : Turing.TM2ComputableInPolyTime
    (fun x : List Bool => x) (fun b : Bool => [b]) (fun _ => true),
    FiniteAlphabet h.tm :=
  (original_inP_iff_finite_alphabet _).mp Complexity.inP_const_true

#check inNP_iff_unrestricted_alphabet
#check original_inP_iff_finite_alphabet
assert_pure_kernel inNP_iff_unrestricted_alphabet
assert_pure_kernel original_inP_iff_finite_alphabet
end PhysProof.CookLevin
