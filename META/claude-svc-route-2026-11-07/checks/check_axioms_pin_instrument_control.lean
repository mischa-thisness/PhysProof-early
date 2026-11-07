import PhysProof.Foundations.Metatheory.Soundness
open PhysProof PhysProof.Metatheory
set_option linter.unusedVariables false
-- Instrument control: must ERROR ('unexpected success') on the live type.
#check_failure ((
  no_implicit_lambda% fun (_ : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        typeCheck env decl fuel = .accepted →
        ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u))
      (_ : ∀ (_env : VEnv) (_decl : VConstant) (_fuel : Nat),
        ∃ (prog : List BFInstruction) (inp : List UInt8)
          (bfFuel : Nat) (output : List UInt8),
          bfRunOnInput prog inp bfFuel = some output)
      (_ : ∀ (spec : FiniteSpectrum) (fuel : Nat)
          (_hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
        bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
          some [if hasGap spec then 1 else 0]) =>
    no_implicit_lambda% self_verification_chain_conclusion_degenerate :
  type_of% @self_verification_chain))
