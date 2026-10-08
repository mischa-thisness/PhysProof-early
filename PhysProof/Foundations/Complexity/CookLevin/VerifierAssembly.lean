import PhysProof.Foundations.Complexity.CookLevin.UnaryDecision
import PhysProof.Foundations.Complexity.CookLevin.WordLengthMachine
import PhysProof.Foundations.Complexity.CookLevin.FiniteAlphabetBridge

/-!
# An original exact-certificate verifier in the bounded framed class

The actual machine computes the original polynomial certificate length, measures
the supplied certificate and conjoins equality with the original verifier. The
framed source class permits shorter witnesses, but this verifier rejects them.
Thus its accepted language is exactly the original NP language. No definition
of NP is changed, and the reverse encoding conversion is a separate obligation.
The machine correctness domain is `pairBits`-encoded pairs; this theorem makes
no claim about its behavior on malformed raw frames.
-/
namespace PhysProof.CookLevin.VerifierAssembly
open Turing
open Complexity.FiniteComposition
open Machines

def checkLength (p : Polynomial ℕ) (q : List Bool × List Bool) : Bool :=
  decide (q.2.length = p.eval q.1.length)

noncomputable def lengthProgram (p : Polynomial ℕ) :
    PolyProgram pairBits (fun b : Bool => [b]) (checkLength p) := by
  let bound := PolyProgram.ofStock (WordLengthMachine.polynomialBound p)
  let length := PolyProgram.ofStock WordLengthMachine.computableInPolyTime
  let both := (ContextClosure.mapFirst id bound).comp (ContextClosure.mapSecond natBits length)
  exact (both.comp UnaryDecision.equality).congr (checkLength p) (fun q => by
    simp [Function.comp_def, checkLength, eq_comm])

def checkedVerifier (p : Polynomial ℕ) (V : Complexity.DecisionProblem)
    (q : List Bool × List Bool) : Bool :=
  checkLength p q && V (q.1 ++ q.2)

noncomputable def computation (p : Polynomial ℕ) (V : Complexity.DecisionProblem)
    (hV : TM2ComputableInPolyTime id (fun b : Bool => [b]) V) :
    TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) (checkedVerifier p V) :=
  (ContextClosure.conjunction (lengthProgram p)
    (PolyProgram.ofStock (framedOriginalVerifier V hV))).stock

/-- A certificate of the wrong length is rejected even by an otherwise
always-accepting verifier. This covers both shorter and longer certificates. -/
theorem rejects_wrong_length (p : Polynomial ℕ) (V : Complexity.DecisionProblem)
    (x w : List Bool) (h : w.length ≠ p.eval x.length) :
    checkedVerifier p V (x,w) = false := by simp [checkedVerifier, checkLength, h]

/-- Original exact-length NP embeds into the source's bounded-length framed NP.
The witness machine is constructed, including the length test and copying. -/
theorem original_inNP_to_framed (L : Complexity.DecisionProblem)
    (hL : Complexity.InNP L) : CookLevin.InNP (fun x => L x = true) := by
  obtain ⟨p,V,⟨hV⟩,hL⟩ := hL
  refine ⟨NPVerifier.ofPolyTime p (checkedVerifier p V) (computation p V hV), ?_⟩
  intro x
  change L x = true ↔ ∃ w, w.length ≤ p.eval x.length ∧ checkedVerifier p V (x,w) = true
  rw [hL x]
  constructor
  · rintro ⟨w,hw,hv⟩
    exact ⟨w,hw.le,by simp [checkedVerifier, checkLength, hw, hv]⟩
  · rintro ⟨w,_,hw⟩
    have h : w.length = p.eval x.length ∧ V (x ++ w) = true := by
      simpa [checkedVerifier, checkLength] using hw
    exact ⟨w,h⟩

example : checkedVerifier (Polynomial.C 2) (fun _ => true) ([false],[false]) = false := by
  simp [checkedVerifier, checkLength]
example : checkedVerifier (Polynomial.C 2) (fun _ => true) ([false],[false,true]) = true := by
  simp [checkedVerifier, checkLength]
example : checkedVerifier (Polynomial.C 0) (fun _ => true) ([],[]) = true := by
  simp [checkedVerifier, checkLength]
example : checkedVerifier (Polynomial.C 1) (fun _ => false) ([true],[false]) = false := by
  simp [checkedVerifier, checkLength]

#check computation
#check original_inNP_to_framed
assert_pure_kernel computation
assert_pure_kernel rejects_wrong_length
assert_pure_kernel original_inNP_to_framed
end PhysProof.CookLevin.VerifierAssembly
