import PhysProof.Foundations.Metatheory.Soundness
import PhysProof.Foundations.ItFromBit.GapCorrectness

set_option autoImplicit false

/-!
s920 wall re-verify: `self_verification_chain`, the pinned-input restatement.

The docstring's planned fix removes the `∃ inp` slack by pinning the BF input
to an encoding of `(env, decl, fuel)`. Here:

* `Pinned tc enc` — that restated conclusion, for an arbitrary checker `tc`;
* `pinned_factors` — a NECESSARY condition: `Pinned tc enc` forces the verdict
  byte to factor through `enc` (BF is deterministic across fuel);
* `pinned_refutable_every_encoder` — at the current `VEnv` type, for EVERY
  encoder some checker is NOT pinned-BF-simulable (via s803's
  `no_injective_venv_byte_encoder`), so the pinned form is a genuine constraint
  on the checker (non-degenerate as a predicate on `tc`), while it is trivially
  true at the constant stub (`pinned_stub`).
-/

namespace S920.SVC2

open PhysProof PhysProof.Metatheory

/-- BF output is independent of the fuel at which a run halts. -/
theorem bfRunOnInput_det (prog : List BFInstruction) (inp : List UInt8) (k₁ k₂ : Nat)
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

/-- The pinned-input restatement of the chain's conclusion, for a checker `tc`. -/
def Pinned (tc : VEnv → VConstant → Nat → TypeCheckResult)
    (enc : VEnv → VConstant → Nat → List UInt8) : Prop :=
  ∃ prog : List BFInstruction,
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ bfFuel : Nat,
        bfRunOnInput prog (enc env decl fuel) bfFuel = some [verdictByte (tc env decl fuel)]

/-- At the live stub the pinned form holds for every encoder (re-check of F4). -/
theorem pinned_stub (enc : VEnv → VConstant → Nat → List UInt8) : Pinned typeCheck enc :=
  ⟨[.increment, .increment, .output], fun _ _ _ => ⟨10, rfl⟩⟩

/-- **Necessary condition.** A pinned BF simulation forces the verdict byte to
    factor through the encoder. -/
theorem pinned_factors (tc : VEnv → VConstant → Nat → TypeCheckResult)
    (enc : VEnv → VConstant → Nat → List UInt8) (hP : Pinned tc enc)
    (e₁ e₂ : VEnv) (d₁ d₂ : VConstant) (f₁ f₂ : Nat)
    (hcol : enc e₁ d₁ f₁ = enc e₂ d₂ f₂) :
    verdictByte (tc e₁ d₁ f₁) = verdictByte (tc e₂ d₂ f₂) := by
  obtain ⟨prog, hprog⟩ := hP
  obtain ⟨k₁, h₁⟩ := hprog e₁ d₁ f₁
  obtain ⟨k₂, h₂⟩ := hprog e₂ d₂ f₂
  rw [hcol] at h₁
  have h := bfRunOnInput_det _ _ _ _ _ _ h₁ h₂
  simpa using h

/-- **For every encoder, some checker is not pinned-BF-simulable** (current `VEnv`
    type). Non-vacuity: `pinned_stub` shows `Pinned typeCheck enc` holds, so
    `Pinned · enc` is a genuinely checker-discriminating predicate. -/
theorem pinned_refutable_every_encoder (enc : VEnv → VConstant → Nat → List UInt8) :
    ∃ tc : VEnv → VConstant → Nat → TypeCheckResult, ¬ Pinned tc enc := by
  classical
  by_contra hall
  apply no_injective_venv_byte_encoder (fun e => enc e default 0)
  intro e₁ e₂ hcol
  by_contra hne
  apply hall
  refine ⟨fun e _ _ => if e = e₁ then .accepted else .outOfFuel, fun hP => ?_⟩
  have h := pinned_factors _ enc hP e₁ e₂ default default 0 0 hcol
  rw [if_pos rfl, if_neg (Ne.symm hne)] at h
  exact absurd h (by decide)

end S920.SVC2

#print axioms S920.SVC2.bfRunOnInput_det
#print axioms S920.SVC2.pinned_stub
#print axioms S920.SVC2.pinned_factors
#print axioms S920.SVC2.pinned_refutable_every_encoder
