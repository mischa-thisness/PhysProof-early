/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: Main.lean 658–707; finite-pattern acceptance tests and correctness.
See tableau-runtime-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.TableauQueries

noncomputable section
open scoped Classical
namespace PhysProof.CookLevin.NPTableau
open BoundedExpr Turing
attribute [local instance] FinTM2.ΛFin FinTM2.kFin FinTM2.σFin

def decodedPattern (V : NPVerifier) (p : NumberedCSP.Pattern (queryNumber V))
    (s : TableauSlot V.computation.tm) : Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ :=
  (alphabetCodec V).decode (fun b => p (slotIndex V (.inl (s,b))))

def rawAccepts (V : NPVerifier) (p : NumberedCSP.Pattern (queryNumber V)) (x : List Bool) (e : Nat) : Bool :=
  let H := horizon V x.length
  let S := capacity V x.length
  let a := decodedPattern V p
  if e < S+1 then rawInitialAccepts V x e (a ∘ Sum.inl)
  else if e-(S+1) < H*(S+1) then
    rawStepAccepts V.computation.tm.m S ((e-(S+1))%(S+1)) (a ∘ Sum.inr ∘ Sum.inl)
  else decide ((a (.inr (.inr ()))).2 V.computation.tm.k₁ = some (V.computation.outputAlphabet.invFun true))

theorem rawAccepts_def (V : NPVerifier) (p : NumberedCSP.Pattern (queryNumber V)) :
    FDef (r:=1) (fun x a => rawAccepts V p x (a 0)) := by
  have hS := (capacity_def (r:=1) V).add (Def.lit 1)
  have hd := (Def.arg (0 : Fin 1)).sub hS
  have hh := (PDef.lt (Def.arg (0 : Fin 1)) hS).ite
    (rawInitialAccepts_def V (Def.arg 0) (decodedPattern V p ∘ Sum.inl))
    ((PDef.lt hd ((horizon_def V).mul hS)).ite
      (rawStepAccepts_def V.computation.tm.m (capacity_def V) (hd.mod hS)
        (decodedPattern V p ∘ Sum.inr ∘ Sum.inl))
        (FDef.const (decide (((decodedPattern V p) (.inr (.inr ()))).2 V.computation.tm.k₁ =
          some (V.computation.outputAlphabet.invFun true)))))
  apply hh.congr
  intro x a
  dsimp [rawAccepts]
  split_ifs <;> rfl

theorem rawAccepts_correct (V : NPVerifier) (x : List Bool)
    (e : Fin (canonicalVerifier V x).events) (p : NumberedCSP.Pattern (queryNumber V)) :
    rawAccepts V p x e.val = (canonicalVerifier V x).accepts e p := by
  change Fin (eventCount (horizon V x.length) (capacity V x.length)) at e
  unfold rawAccepts canonicalVerifier
  dsimp [LocalCSP.padAt,LocalCSP.booleanize,tests,tableau]
  unfold decodeEvent
  split_ifs with hi hs
  · exact rawInitialAccepts_eq V x ⟨e.val,hi⟩ _
  · have hh := rawStepAccepts_eq V.computation.tm.m
        (finProdFinEquiv.symm ⟨e.val-(capacity V x.length+1),hs⟩).2
          (decodedPattern V p ∘ Sum.inr ∘ Sum.inl)
    apply hh.trans
    apply Bool.eq_iff_iff.mpr
    simp only [stepAccepts,decide_eq_true_eq]
    rfl
  · rfl
end PhysProof.CookLevin.NPTableau
end
