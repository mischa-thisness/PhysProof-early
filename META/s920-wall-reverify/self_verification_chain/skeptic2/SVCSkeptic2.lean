import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Foundations.ItFromBit.GapCorrectness

set_option autoImplicit false

/-!
s920 SKEPTIC 2 for wall `self_verification_chain` (Soundness.lean:574).

Independent re-derivation (no use of the scout's probe declarations, and the
main closure does NOT use the in-tree s803 certificate either):

* S1  exact type identity: `type_of% @self_verification_chain = <verbatim source>` by `rfl`;
      `#check` shows no hidden section variables / universe params.
* S2  from-scratch closure with my own echo program and my own `rfl` lemma.
* S3  maximal slack: ONE program works for EVERY byte function simultaneously
      (quantifiers swapped: ∃ prog, ∀ g env decl fuel, ...).
* S4  links non-vacuous, re-derived independently, fed to the closure.
* S5  restatement check: an injective encoder does NOT block the echo
      (answer-prefix encoder `g a :: ι a`), even with a two-verdict checker.
* S6  an UNCACHED axiom walk (s919 axiom-cache defect: `#print axioms` can
      under-report through inductives) on every claimed theorem and the live one.
-/

namespace S920.Skeptic2

open PhysProof PhysProof.Metatheory

#check @self_verification_chain
#check @typeCheck
#print typeCheck

/-! ### S1: exact type identity (not just one-way application) -/
theorem svc_type_is_verbatim : (type_of% @self_verification_chain) =
  ((∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u)) →
   (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output) →
   (∀ (spec : FiniteSpectrum) (fuel : Nat)
        (_hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) →
   ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)]) := rfl

/-! ### S2: from-scratch closure -/

/-- `,.` again, but my own copy (not the in-tree `bfEcho`). -/
def echo2 : List BFInstruction := [BFInstruction.input, BFInstruction.output]

/-- Reads the FIRST byte and emits it; uniform in the byte and in the rest of the input. -/
theorem echo2_prefix (b : UInt8) (rest : List UInt8) :
    bfRunOnInput echo2 (b :: rest) 3 = some [b] := rfl

theorem skeptic_svc : type_of% @self_verification_chain :=
  fun _ _ _ => ⟨echo2, fun e d f => ⟨[verdictByte (typeCheck e d f)], 3, echo2_prefix _ []⟩⟩

/-! ### S3: maximal slack — one program for every byte function at once -/
theorem one_program_every_function :
    ∃ prog : List BFInstruction,
      ∀ (g : VEnv → VConstant → Nat → UInt8) (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel = some [g env decl fuel] :=
  ⟨echo2, fun g e d f => ⟨[g e d f], 3, echo2_prefix _ []⟩⟩

/-- Exact characterisation, quantifier-swapped form. -/
theorem one_program_every_function_iff_true :
    (∃ prog : List BFInstruction,
      ∀ (g : VEnv → VConstant → Nat → UInt8) (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel = some [g env decl fuel]) ↔ True :=
  ⟨fun _ => trivial, fun _ => one_program_every_function⟩

/-! ### S4: links non-vacuous (independent re-derivation) -/
theorem link1_holds : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
    typeCheck env decl fuel = .accepted →
    ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u) := by
  intro env decl fuel h
  exact TypeCheckResult.noConfusion h

theorem link2_holds : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
    ∃ (prog : List BFInstruction) (inp : List UInt8) (bfFuel : Nat) (output : List UInt8),
      bfRunOnInput prog inp bfFuel = some output :=
  fun _ _ _ => ⟨[], [], 0, [], rfl⟩

theorem skeptic_svc_instantiated :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel = some [verdictByte (typeCheck env decl fuel)] :=
  skeptic_svc link1_holds link2_holds gapDetectorUnary_correct

/-! ### S5: injectivity of the encoder does not block the echo -/

/-- For ANY type with an injective byte encoding `ι` and ANY verdict function `g`,
    the answer-prefix encoder `a ↦ g a :: ι a` is injective and `,.` pinned-computes `g`. -/
theorem injective_encoder_loophole {α : Type} (ι : α → List UInt8)
    (hι : Function.Injective ι) (g : α → UInt8) :
    ∃ enc : α → List UInt8, Function.Injective enc ∧
      ∃ prog : List BFInstruction, ∀ a, ∃ bfFuel : Nat,
        bfRunOnInput prog (enc a) bfFuel = some [g a] :=
  ⟨fun a => g a :: ι a, fun _ _ h => hι (List.cons.inj h).2,
   echo2, fun a => ⟨3, echo2_prefix _ _⟩⟩

/-- Non-vacuity of S5 at a countable type with a NON-constant (two-verdict) checker. -/
def gToy (l : List UInt8) : UInt8 := if l = [] then 1 else 0

theorem gToy_two_verdicts : gToy [] = 1 ∧ gToy [0] = 0 := by decide

theorem loophole_instantiated :
    ∃ enc : List UInt8 → List UInt8, Function.Injective enc ∧
      ∃ prog : List BFInstruction, ∀ a, ∃ bfFuel : Nat,
        bfRunOnInput prog (enc a) bfFuel = some [gToy a] :=
  injective_encoder_loophole id Function.injective_id gToy

end S920.Skeptic2

/-! ### S6: uncached axiom walk -/
open Lean Elab Command in
def uncachedAxioms (env : Environment) (root : Name) (typeOnly : Bool := false) : Array Name := Id.run do
  let mut visited : NameSet := {}
  let mut stack : List Name := [root]
  let mut axs : Array Name := #[]
  let mut first := true
  while true do
    match stack with
    | [] => break
    | n :: rest =>
      stack := rest
      if visited.contains n then continue
      visited := visited.insert n
      match env.find? n with
      | none => continue
      | some ci =>
        let mut deps : Array Name := ci.type.getUsedConstants
        if !(typeOnly && first) then
          match ci with
          | .defnInfo v => deps := deps ++ v.value.getUsedConstants
          | .thmInfo v => deps := deps ++ v.value.getUsedConstants
          | .opaqueInfo v => deps := deps ++ v.value.getUsedConstants
          | .inductInfo v => deps := deps ++ v.ctors.toArray ++ v.all.toArray
          | .ctorInfo v => deps := deps.push v.induct
          | .recInfo v =>
              deps := deps ++ v.all.toArray
              for r in v.rules do deps := deps ++ r.rhs.getUsedConstants
          | _ => pure ()
        first := false
        if ci matches .axiomInfo _ then axs := axs.push n
        for d in deps do
          unless visited.contains d do stack := d :: stack
  return axs.qsort (fun a b => a.toString < b.toString)

open Lean Elab Command in
elab "#uncached_axioms " id:ident : command => do
  let env ← getEnv
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  logInfo m!"UNCACHED {n}: {uncachedAxioms env n}"

open Lean Elab Command in
elab "#uncached_type_axioms " id:ident : command => do
  let env ← getEnv
  let n ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo id
  logInfo m!"UNCACHED-TYPE-ONLY {n}: {uncachedAxioms env n true}"

#uncached_axioms PhysProof.Metatheory.self_verification_chain
#uncached_type_axioms PhysProof.Metatheory.self_verification_chain
#uncached_axioms PhysProof.Metatheory.self_verification_chain_conclusion_degenerate
#uncached_axioms PhysProof.Metatheory.no_injective_venv_byte_encoder
#uncached_axioms PhysProof.Metatheory.verified_typeCheck_bf_simulable
#uncached_axioms PhysProof.gapDetectorUnary_correct
#uncached_axioms S920.Skeptic2.svc_type_is_verbatim
#uncached_axioms S920.Skeptic2.echo2_prefix
#uncached_axioms S920.Skeptic2.skeptic_svc
#uncached_axioms S920.Skeptic2.one_program_every_function
#uncached_axioms S920.Skeptic2.one_program_every_function_iff_true
#uncached_axioms S920.Skeptic2.link1_holds
#uncached_axioms S920.Skeptic2.skeptic_svc_instantiated
#uncached_axioms S920.Skeptic2.injective_encoder_loophole
#uncached_axioms S920.Skeptic2.loophole_instantiated

#print axioms S920.Skeptic2.svc_type_is_verbatim
#print axioms S920.Skeptic2.echo2_prefix
#print axioms S920.Skeptic2.skeptic_svc
#print axioms S920.Skeptic2.one_program_every_function
#print axioms S920.Skeptic2.one_program_every_function_iff_true
#print axioms S920.Skeptic2.link1_holds
#print axioms S920.Skeptic2.link2_holds
#print axioms S920.Skeptic2.skeptic_svc_instantiated
#print axioms S920.Skeptic2.injective_encoder_loophole
#print axioms S920.Skeptic2.gToy_two_verdicts
#print axioms S920.Skeptic2.loophole_instantiated
#print axioms PhysProof.Metatheory.self_verification_chain
