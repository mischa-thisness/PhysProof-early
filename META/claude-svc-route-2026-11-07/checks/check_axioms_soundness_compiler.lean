import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Foundations.ItFromBit.CompilerIOFree

open PhysProof PhysProof.Metatheory

-- Headline axiom closures (worktree build).
#print axioms PhysProof.Metatheory.self_verification_chain_conclusion_degenerate
#print axioms PhysProof.Metatheory.self_verification_chain
#print axioms PhysProof.run_noIO
#print axioms PhysProof.noIOL_compile
#print axioms PhysProof.compile_output_free
#print axioms PhysProof.compile_never_emits_a_byte
#print axioms PhysProof.no_compiled_machine_witnesses_byte_family
#print axioms PhysProof.ioShim_halt_echoes
#print axioms PhysProof.ioShim_witnesses_byte_family
#print axioms PhysProof.ioShim_inc_example

-- The svc instance of the generic family theorem (checked here, not in tree):
-- the live conclusion of self_verification_chain cannot be witnessed by a bare
-- compiled machine.
example (rm : RegisterMachine) :
    ¬ ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput (compile rm) inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)] := by
  intro h
  haveI : Nonempty (VEnv × VConstant × Nat) :=
    ⟨(⟨fun _ => none, fun _ => False⟩, default, 0)⟩
  exact no_compiled_machine_witnesses_byte_family
    (α := VEnv × VConstant × Nat) (fun x => verdictByte (typeCheck x.1 x.2.1 x.2.2))
    ⟨rm, fun x => h x.1 x.2.1 x.2.2⟩

-- Mutation checks of the in-tree statement pin (must FAIL to elaborate):
-- (A) input pinned to a mock encoder.
def encMock : VEnv → VConstant → Nat → List UInt8 := fun _ _ fuel => [UInt8.ofNat fuel]
#check_failure ((fun _ _ _ => self_verification_chain_conclusion_degenerate :
  ((∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u)) →
   (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output) →
   (∀ (spec : FiniteSpectrum) (fuel : Nat)
        (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) →
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (bfFuel : Nat),
          bfRunOnInput prog (encMock env decl fuel) bfFuel =
            some [verdictByte (typeCheck env decl fuel)])))
-- (B) Link 1 dropped.
#check_failure ((fun _ _ _ => self_verification_chain_conclusion_degenerate :
  ((∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output) →
   (∀ (spec : FiniteSpectrum) (fuel : Nat)
        (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) →
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)])))
-- (C) control: the live type, spelled out, DOES elaborate.
example : type_of% @self_verification_chain :=
  fun _ _ _ => self_verification_chain_conclusion_degenerate

-- Tripwire claim check: the certificate's type and value do not mention svc.
open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some ci := env.find? ``PhysProof.Metatheory.self_verification_chain_conclusion_degenerate
    | throwError "missing"
  let t := ci.type.getUsedConstants.contains ``PhysProof.Metatheory.self_verification_chain
  let v := (ci.value?.map (·.getUsedConstants.contains
    ``PhysProof.Metatheory.self_verification_chain)).getD false
  logInfo m!"certificate mentions self_verification_chain: type={t} value={v}"
