import PhysProof.Foundations.Complexity.CookLevin.PaddingMachine
import PhysProof.Foundations.Complexity.CookLevin.FrameDecoderMachine
import PhysProof.Foundations.Complexity.FiniteComposition

/-! Actual machine composition of envelope construction followed by total
certificate decoding. This checks interoperability of the two encodings and
clean-output interfaces; it does not assemble an NP verifier. The composed
runtime includes the established composition machine's transfer overhead. -/
namespace PhysProof.CookLevin.Machines.EnvelopeRoundTrip
open Turing

noncomputable def computableInPolyTime :
    TM2ComputableInPolyTime PaddingMachine.inputBits FrameDecoderMachine.outputBits
      (fun p : ℕ × List Bool => some p.2) := by
  have run := Complexity.tm2PolyTimeComp PaddingMachine.computableInPolyTime
    FrameDecoderMachine.computableInPolyTime
  simpa only [Function.comp_def, CertificatePadding.decode_pad] using run

example : CertificatePadding.decode (CertificatePadding.pad 3 [false, true]) =
    some [false, true] := CertificatePadding.decode_pad _ _

#check computableInPolyTime
assert_pure_kernel computableInPolyTime
end PhysProof.CookLevin.Machines.EnvelopeRoundTrip
