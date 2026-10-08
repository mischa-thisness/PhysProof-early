import PhysProof.Foundations.Complexity.CookLevin.MachinePrimitives

/-! Transfers between Boolean-equivalent tape alphabets with a Boolean register.
The exact trace retains every other tape, including nonempty saved context. -/
namespace PhysProof.CookLevin.Machines.BitTransfer
open Turing
open Complexity.Binary (Trace)
open MachineTransfer (tapesAt)

variable {K Λ σ : Type} {Γ : K → Type} [DecidableEq K]

def exit (target : Option Λ) : TM2.Stmt Γ Λ (σ × Option Bool) :=
  match target with
  | none => .halt
  | some l => .goto fun _ => l

def loop (src dst : K) (ea : Γ src ≃ Bool) (eb : Γ dst ≃ Bool)
    (label : Λ) (target : Option Λ) : TM2.Stmt Γ Λ (σ × Option Bool) :=
  .pop src (fun s b => (s.1, b.map ea))
    (.branch (fun s => s.2.isSome)
      (.push dst (fun s => eb.symm (s.2.getD false))
        (.load (fun s => (s.1, none)) (.goto fun _ => label)))
      (.load (fun s => (s.1, none)) (exit target)))

theorem replace_source (src dst : K) (hne : src ≠ dst)
    (base : ∀ k, List (Γ k)) (xs zs : List (Γ src)) (ys : List (Γ dst)) :
    Function.update (tapesAt src dst base xs ys) src zs = tapesAt src dst base zs ys := by
  funext k
  by_cases hs : k = src
  · subst k; simp [tapesAt, hne]
  · by_cases hd : k = dst
    · subst k; simp [tapesAt, Ne.symm hne]
    · simp [tapesAt, hs, hd]

theorem replace_target (src dst : K) (base : ∀ k, List (Γ k))
    (xs : List (Γ src)) (ys zs : List (Γ dst)) :
    Function.update (tapesAt src dst base xs ys) dst zs = tapesAt src dst base xs zs := by
  simp [tapesAt]

theorem trace (src dst : K) (hne : src ≠ dst)
    (ea : Γ src ≃ Bool) (eb : Γ dst ≃ Bool) (label : Λ) (target : Option Λ)
    (code : Λ → TM2.Stmt Γ Λ (σ × Option Bool))
    (hcode : code label = loop src dst ea eb label target)
    (base : ∀ k, List (Γ k)) (xs ys : List Bool) (s : σ) :
    Trace (TM2.step code) (xs.length + 1)
      ⟨some label, (s, none), tapesAt src dst base (xs.map ea.symm) (ys.map eb.symm)⟩
      ⟨target, (s, none), tapesAt src dst base [] ((xs.reverse ++ ys).map eb.symm)⟩ := by
  induction xs generalizing ys with
  | nil =>
    apply Trace.cons _ (Trace.refl _)
    change some (TM2.stepAux (code label) _ _) = _
    rw [hcode]
    cases target <;>
      simp [loop, exit, TM2.stepAux, hne, replace_source]
  | cons b xs ih =>
    have first : TM2.step code
        ⟨some label, (s, none), tapesAt src dst base ((b :: xs).map ea.symm) (ys.map eb.symm)⟩ =
        some ⟨some label, (s, none),
          tapesAt src dst base (xs.map ea.symm) ((b :: ys).map eb.symm)⟩ := by
      change some (TM2.stepAux (code label) _ _) = _
      rw [hcode]
      simp [loop, TM2.stepAux, hne, replace_source, replace_target]
    simpa [List.reverse_cons, List.append_assoc] using Trace.cons first (ih (b :: ys))

theorem fromTapes (src dst : K) (hne : src ≠ dst)
    (ea : Γ src ≃ Bool) (eb : Γ dst ≃ Bool) (label : Λ) (target : Option Λ)
    (code : Λ → TM2.Stmt Γ Λ (σ × Option Bool))
    (hcode : code label = loop src dst ea eb label target)
    (base : ∀ k, List (Γ k)) (s : σ) :
    Trace (TM2.step code) ((base src).length + 1)
      ⟨some label, (s, none), base⟩
      ⟨target, (s, none), tapesAt src dst base []
        ((base src).reverse.map (fun a => eb.symm (ea a)) ++ base dst)⟩ := by
  simpa [List.map_map, Function.comp_def, List.map_reverse] using
    trace src dst hne ea eb label target code hcode base
      ((base src).map ea) ((base dst).map eb) s

#check fromTapes
assert_pure_kernel fromTapes
end PhysProof.CookLevin.Machines.BitTransfer
