import PhysProof.Foundations.Complexity.CookLevin.WordSelectors
import PhysProof.Foundations.Complexity.CookLevin.VerifierAssembly

/-!
# The reverse encoding bridge, with an actual verifier machine

Bounded source certificates are padded, escaped and preceded by 11. A total
linear-time parser recovers the question and envelope from the right. The
verifier checks the envelope's exact length, successful certificate decoding,
and the original framed verification. The exact-length convention forces the
recovered question to be the real input, even for adversarial witnesses.
Both NP definitions remain unchanged. This does not construct a CNF reduction.
-/
namespace PhysProof.CookLevin.ReverseVerifier
open Turing
open Complexity.FiniteComposition
open Machines
open MarkerEnvelope

noncomputable def envelopePolynomial (p : Polynomial ℕ) : Polynomial ℕ := 2 * p + 1

def decoded (q : List Bool × List Bool) : List Bool × List Bool :=
  (q.1, (CertificatePadding.decode q.2).getD [])

def envelopeCheck (p : Polynomial ℕ) (V : (List Bool × List Bool) → Bool)
    (q : List Bool × List Bool) : Bool :=
  decide (q.2.length = 2 * p.eval q.1.length + 1) &&
    ((CertificatePadding.decode q.2).isSome && V (decoded q))

noncomputable def envelopeProgram (p : Polynomial ℕ) (V : (List Bool × List Bool) → Bool)
    (hV : TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) V) :
    PolyProgram pairBits (fun b : Bool => [b]) (envelopeCheck p V) := by
  let validity := (WordSelectors.second.comp
    (PolyProgram.ofStock FrameValidityMachine.computableInPolyTime)).congr
      (fun q => (CertificatePadding.decode q.2).isSome) (fun q => by
        simp [CertificatePadding.decode])
  let decodeWord := (PolyProgram.ofStock FrameDecoderMachine.computableInPolyTime).comp
    WordSelectors.wordValue
  let decodePair := ContextClosure.mapSecond id decodeWord
  exact (ContextClosure.conjunction (VerifierAssembly.lengthProgram (envelopePolynomial p))
    (ContextClosure.conjunction validity (decodePair.comp (PolyProgram.ofStock hV)))).congr
      (envelopeCheck p V) (fun q => by
        simp [envelopeCheck, decoded, envelopePolynomial, VerifierAssembly.checkLength])

def verify (p : Polynomial ℕ) (V : (List Bool × List Bool) → Bool)
    (bits : List Bool) : Bool :=
  (unpack bits).isSome && envelopeCheck p V ((unpack bits).getD ([], []))

noncomputable def computation (p : Polynomial ℕ) (V : (List Bool × List Bool) → Bool)
    (hV : TM2ComputableInPolyTime pairBits (fun b : Bool => [b]) V) :
    TM2ComputableInPolyTime id (fun b : Bool => [b]) (verify p V) :=
  ((ContextClosure.conjunction (MarkerParserMachine.polyProgram.comp WordSelectors.pairValid)
    ((MarkerParserMachine.polyProgram.comp WordSelectors.pairValue).comp
      (envelopeProgram p V hV))).congr (verify p V) (fun _ => rfl)).stock

theorem verify_iff (p : Polynomial ℕ) (V : (List Bool × List Bool) → Bool)
    (bits : List Bool) : verify p V bits = true ↔
      ∃ x envelope certificate, unpack bits = some (x, envelope) ∧
        envelope.length = 2 * p.eval x.length + 1 ∧
        CertificatePadding.decode envelope = some certificate ∧ V (x, certificate) = true := by
  cases hu : unpack bits with
  | none => simp [verify, hu]
  | some q =>
    rcases q with ⟨x, e⟩
    cases hd : CertificatePadding.decode e with
    | none => simp [verify, envelopeCheck, decoded, hu, hd]
    | some c =>
      simp [verify, envelopeCheck, decoded, hu, hd]

/-- The source verifier's bounded witnesses yield exact witnesses of length 4p+4.
All parsing, copying, checks and verification are performed by constructed TM2s. -/
theorem framed_inNP_to_original (L : Complexity.DecisionProblem)
    (hL : CookLevin.InNP (fun x => L x = true)) : Complexity.InNP L := by
  obtain ⟨V, hV⟩ := hL
  refine ⟨witnessPolynomial V.witnessBound, verify V.witnessBound V.verify,
    ⟨computation V.witnessBound V.verify V.computation⟩, ?_⟩
  intro x
  have hx : (L x = true) ↔ V.Accepts x := hV x
  rw [hx]
  constructor
  · rintro ⟨w, hw, hv⟩
    refine ⟨witness (V.witnessBound.eval x.length) w, witness_length _ _ _ hw, ?_⟩
    apply (verify_iff _ _ _).2
    refine ⟨x, CertificatePadding.pad (V.witnessBound.eval x.length) w, w, ?_,
      CertificatePadding.pad_length _ _ hw, CertificatePadding.decode_pad _ _, hv⟩
    simpa [witness, pack, List.append_assoc] using
      unpack_pack x (CertificatePadding.pad (V.witnessBound.eval x.length) w)
  · rintro ⟨w, hw, hv⟩
    obtain ⟨y, e, c, hs, he, hd, ha⟩ := (verify_iff _ _ _).1 hv
    have hxy := recovered_question V.witnessBound x w y e hw hs he
    subst y
    exact ⟨c, CertificatePadding.decoded_length_le _ _ _ he hd, ha⟩

/-- Equivalence of the unchanged original exact-concatenation and source
bounded-framing definitions of NP. Neither direction assumes a reduction. -/
theorem inNP_iff_framed (L : Complexity.DecisionProblem) :
    Complexity.InNP L ↔ CookLevin.InNP (fun x => L x = true) :=
  ⟨VerifierAssembly.original_inNP_to_framed L, framed_inNP_to_original L⟩

example : verify (Polynomial.C 0) (fun _ => true) [false, true] = false := rfl
example : verify (Polynomial.C 0) (fun _ => true) [] = false := rfl
example : verify (Polynomial.C 0) (fun _ => true) (pack [true, true] [false]) = true := by
  simp [verify, unpack_pack, envelopeCheck, CertificatePadding.decode, unpairBits, readHeader]

/-- Even an always-accepting source verifier cannot bypass the size gate. -/
example : verify (Polynomial.C 0) (fun _ => true) (pack [] [true, false, false]) = false := by
  simp [verify, unpack_pack, envelopeCheck]
/-- Correct size is insufficient when the envelope itself is malformed. -/
example : verify (Polynomial.C 1) (fun _ => true) (pack [] [true, true, true]) = false := by
  simp [verify, unpack_pack, envelopeCheck, CertificatePadding.decode, unpairBits, readHeader]
example : verify (Polynomial.C 0) (fun _ => false) (pack [] [false]) = false := by
  simp [verify, unpack_pack, envelopeCheck]

#check inNP_iff_framed
assert_pure_kernel computation
assert_pure_kernel verify_iff
assert_pure_kernel framed_inNP_to_original
assert_pure_kernel inNP_iff_framed
end PhysProof.CookLevin.ReverseVerifier
