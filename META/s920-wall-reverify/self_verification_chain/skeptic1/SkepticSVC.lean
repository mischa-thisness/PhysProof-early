import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Foundations.ItFromBit.GapCorrectness

set_option autoImplicit false

/-!
s920 SKEPTIC 1 on `self_verification_chain` — independent re-check.

* K1: the live constant's type, printed (universe params, binder shape).
* K2: an INDEPENDENT closure of the statement written out verbatim from the
  source text (not via `type_of%`, not via the in-tree s803 certificate), with
  the echo program built inline.
* K3: the same closure checked against `type_of% @self_verification_chain`
  (so the verbatim text and the olean constant agree).
* K4: control — the stub route really depends on the stub: for a NON-constant
  checker, no fixed-input BF program emits the verdict byte (BF determinism).
  The echo route has no such dependence (K2 works for every checker).
* K5: where `propext`/`IsDefEq` enter: the bare statement type (a `def` of
  the Prop) already carries them, so they are not from the proof.
-/

namespace S920.SVCSk

open PhysProof PhysProof.Metatheory

-- K1
#check @self_verification_chain
#print self_verification_chain

-- K2: verbatim statement from Soundness.lean:574-597, closed independently.
theorem svc_verbatim
    (h_sound : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u))
    (h_bf : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output)
    (h_itfrombit : ∀ (spec : FiniteSpectrum) (fuel : Nat)
        (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)] :=
  ⟨[BFInstruction.input, BFInstruction.output], fun env decl fuel =>
    ⟨[verdictByte (typeCheck env decl fuel)], 10, rfl⟩⟩

-- K3: the verbatim closure has exactly the live constant's type.
theorem svc_typeof : type_of% @self_verification_chain := @svc_verbatim

-- K2': the echo closure is uniform in the checker (no stub use).
theorem echo_any_checker (tc : VEnv → VConstant → Nat → TypeCheckResult) :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel = some [verdictByte (tc env decl fuel)] :=
  ⟨[BFInstruction.input, BFInstruction.output], fun env decl fuel =>
    ⟨[verdictByte (tc env decl fuel)], 10, rfl⟩⟩

-- K4 (control): BF output is fuel-independent, so a fixed-input program
-- cannot emit two different verdict bytes.
theorem bf_det (prog : List BFInstruction) (inp : List UInt8) (k₁ k₂ : Nat)
    (o₁ o₂ : List UInt8) (h₁ : bfRunOnInput prog inp k₁ = some o₁)
    (h₂ : bfRunOnInput prog inp k₂ = some o₂) : o₁ = o₂ := by
  unfold bfRunOnInput at h₁ h₂
  obtain ⟨s₁, hs₁, rfl⟩ := Option.map_eq_some_iff.mp h₁
  obtain ⟨s₂, hs₂, rfl⟩ := Option.map_eq_some_iff.mp h₂
  have a := bfRun_fuel_mono prog _ k₁ k₂ s₁ hs₁
  have b := bfRun_fuel_mono prog _ k₂ k₁ s₂ hs₂
  rw [Nat.add_comm, a] at b
  simp only [Option.some.injEq] at b
  rw [b]

/-- A non-constant checker (verdict depends on fuel only). -/
def tcVar (_e : VEnv) (_d : VConstant) (f : Nat) : TypeCheckResult :=
  if f = 0 then .accepted else .outOfFuel

/-- Control: the fixed-input (stub-style) route FAILS for a non-constant
    checker, so `svc_as_stated_stub` genuinely leans on the constant stub. -/
theorem fixed_input_fails_nonconstant :
    ¬ ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ bfFuel : Nat,
          bfRunOnInput prog [] bfFuel = some [verdictByte (tcVar env decl fuel)] := by
  rintro ⟨prog, h⟩
  let e0 : VEnv := { constants := fun _ => none, defeqs := fun _ => False }
  obtain ⟨k₀, h₀⟩ := h e0 default 0
  obtain ⟨k₁, h₁⟩ := h e0 default 1
  have := bf_det _ _ _ _ _ _ h₀ h₁
  simp [tcVar, verdictByte] at this

/-- Non-vacuity of the control's quantifier domain: the live stub DOES admit a
    fixed-input program (so the control is discriminating, not trivially false). -/
theorem fixed_input_holds_stub :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ bfFuel : Nat,
          bfRunOnInput prog [] bfFuel = some [verdictByte (typeCheck env decl fuel)] :=
  ⟨[.increment, .increment, .output], fun _ _ _ => ⟨10, rfl⟩⟩

-- K5: axioms carried by the bare statement (no proof involved).
def SVCType : Prop := type_of% @self_verification_chain

/-- The live verdict byte function is the constant 2 (the stub), checked. -/
theorem verdict_is_two (e : VEnv) (d : VConstant) (f : Nat) :
    verdictByte (typeCheck e d f) = 2 := rfl

end S920.SVCSk

#print axioms S920.SVCSk.svc_verbatim
#print axioms S920.SVCSk.svc_typeof
#print axioms S920.SVCSk.echo_any_checker
#print axioms S920.SVCSk.bf_det
#print axioms S920.SVCSk.fixed_input_fails_nonconstant
#print axioms S920.SVCSk.fixed_input_holds_stub
#print axioms S920.SVCSk.SVCType
#print axioms S920.SVCSk.verdict_is_two
#print axioms PhysProof.Metatheory.self_verification_chain_conclusion_degenerate
#print axioms PhysProof.Metatheory.verified_typeCheck_bf_simulable
#print axioms PhysProof.gapDetectorUnary_correct
#print axioms PhysProof.Metatheory.no_injective_venv_byte_encoder
#print axioms PhysProof.Metatheory.self_verification_chain
