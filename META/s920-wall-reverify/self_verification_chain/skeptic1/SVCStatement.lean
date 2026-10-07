import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Foundations.ItFromBit.GapCorrectness

set_option autoImplicit false

/-!
s920 wall re-verify: `self_verification_chain` (Soundness.lean:574).

* the live statement is provable as stated (two independent routes), with
  none of its three link binders used;
* exact characterisation: the conclusion shape holds for EVERY byte-valued
  function of `(env, decl, fuel)`, so it is independent of `typeCheck`;
* the three link binders are jointly satisfiable (non-vacuity of the
  hypotheses — the statement is not true "because the premises are false");
* pinning the input (the docstring's planned restatement) does NOT remove the
  degeneracy while `typeCheck` is the constant stub: a constant program
  closes the pinned form for every encoder.
-/

namespace S920.SVC

open PhysProof PhysProof.Metatheory

/-- The live conclusion, generalised over the emitted byte. -/
def ConclusionFor (f : VEnv → VConstant → Nat → UInt8) : Prop :=
  ∃ prog : List BFInstruction,
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (inp : List UInt8) (bfFuel : Nat),
        bfRunOnInput prog inp bfFuel = some [f env decl fuel]

/-- Fidelity: the live statement is `links → ConclusionFor (verdictByte ∘ typeCheck)`
    (checked by elaborating `self_verification_chain` at this type). -/
example :
    (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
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
    ConclusionFor (fun e d f => verdictByte (typeCheck e d f)) :=
  @self_verification_chain

/-- **Exact characterisation (echo route).** The conclusion shape holds for every
    byte-valued function — it carries no information about the byte. -/
theorem conclusionFor_any (f : VEnv → VConstant → Nat → UInt8) : ConclusionFor f :=
  ⟨bfEcho, fun env decl fuel => ⟨[f env decl fuel], 10, bf_echo_reproduces_byte _⟩⟩

/-- Independence from the checker: the conclusion holds for ANY checker `tc`,
    including a real one, so it says nothing about `typeCheck`. -/
theorem conclusion_any_checker (tc : VEnv → VConstant → Nat → TypeCheckResult) :
    ConclusionFor (fun e d f => verdictByte (tc e d f)) :=
  conclusionFor_any _

/-- `ConclusionFor f ↔ True` uniformly in `f`. -/
theorem conclusionFor_iff_true (f : VEnv → VConstant → Nat → UInt8) :
    ConclusionFor f ↔ True :=
  ⟨fun _ => trivial, fun _ => conclusionFor_any f⟩

/-- **The live statement, provable as stated (echo route)** — no link binder used. -/
theorem svc_as_stated_echo : type_of% @self_verification_chain :=
  fun _ _ _ => self_verification_chain_conclusion_degenerate

/-- The constant program `++.` (emit byte 2 = `verdictByte .outOfFuel`). -/
def bfTwo : List BFInstruction := [.increment, .increment, .output]

/-- `++.` ignores its input entirely: uniform in `inp`. -/
theorem bfTwo_any_input (inp : List UInt8) : bfRunOnInput bfTwo inp 10 = some [2] := rfl

/-- **The live statement, provable as stated (stub route)** — the constant
    `.outOfFuel` stub makes the verdict byte the constant 2; input `[]`. -/
theorem svc_as_stated_stub : type_of% @self_verification_chain :=
  fun _ _ _ => ⟨bfTwo, fun _ _ _ => ⟨[], 10, bfTwo_any_input []⟩⟩

/-- Exact characterisation of the live statement. -/
theorem svc_iff_true : type_of% @self_verification_chain ↔ True :=
  ⟨fun _ => trivial, fun _ => svc_as_stated_echo⟩

/-- **Non-vacuity of the premises.** The three link binders are jointly
    satisfiable: Link 1 from the stub (its own hypothesis never holds — so Link 1
    is itself degenerate), Link 2 from the empty program, Link 3 from the
    in-tree `gapDetectorUnary_correct`. -/
theorem links_jointly_satisfiable :
    (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u)) ∧
    (∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output) ∧
    (∀ (spec : FiniteSpectrum) (fuel : Nat)
        (_hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) :=
  ⟨fun _ _ _ h => absurd h (by simp [typeCheck]),
   verified_typeCheck_bf_simulable,
   gapDetectorUnary_correct⟩

/-- Binder fidelity: the satisfiable links feed the live binders (proof via the
    sorry-free echo route, not via the sorry'd live theorem). -/
theorem svc_instantiated :
    ConclusionFor (fun e d f => verdictByte (typeCheck e d f)) :=
  svc_as_stated_echo links_jointly_satisfiable.1 links_jointly_satisfiable.2.1
    links_jointly_satisfiable.2.2

/-- **The docstring's planned restatement (pin `inp`) is still degenerate while
    `typeCheck` is the stub**: for EVERY input encoder, a constant program closes it. -/
theorem pinned_input_still_degenerate (enc : VEnv → VConstant → Nat → List UInt8) :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ bfFuel : Nat,
          bfRunOnInput prog (enc env decl fuel) bfFuel =
            some [verdictByte (typeCheck env decl fuel)] :=
  ⟨bfTwo, fun e d f => ⟨10, bfTwo_any_input (enc e d f)⟩⟩

end S920.SVC

#print axioms S920.SVC.conclusionFor_any
#print axioms S920.SVC.conclusion_any_checker
#print axioms S920.SVC.conclusionFor_iff_true
#print axioms S920.SVC.svc_as_stated_echo
#print axioms S920.SVC.bfTwo_any_input
#print axioms S920.SVC.svc_as_stated_stub
#print axioms S920.SVC.svc_iff_true
#print axioms S920.SVC.links_jointly_satisfiable
#print axioms S920.SVC.svc_instantiated
#print axioms S920.SVC.pinned_input_still_degenerate
#print axioms PhysProof.Metatheory.self_verification_chain
