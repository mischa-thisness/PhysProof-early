/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: lean/OAI/Analysis/CoulombIonization/Model.lean
PhysProof changes: namespace/imports; omitted unrelated Thomas–Fermi and
ionization-asymptotic definitions. See LICENSES/Apache-2.0.txt.
-/
import Mathlib.Analysis.CStarAlgebra.Classes
import Mathlib.Analysis.Calculus.ContDiff.Defs
import Mathlib.Analysis.Calculus.LineDeriv.Basic
import Mathlib.Analysis.Normed.Lp.MeasurableSpace
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Haar.OfBasis
import Mathlib.Tactic

namespace PhysProof

open MeasureTheory Filter
open scoped Topology BigOperators ContDiff

noncomputable section
namespace CoulombAtom

abbrev Space := EuclideanSpace ℝ (Fin 3)
abbrev Configuration (N : ℕ) := Fin N → Space
abbrev Spins (N : ℕ) := Fin N → Fin 2

structure FormVector (N : ℕ) where
  value : Spins N → Configuration N → ℂ
  gradient : Spins N → Fin N → Fin 3 → Configuration N → ℂ

def direction {N : ℕ} (i : Fin N) (a : Fin 3) : Configuration N :=
  Pi.single i (EuclideanSpace.single a 1)

def FormAdmissible {N : ℕ} (ψ : FormVector N) : Prop :=
  (∀ s, MemLp (ψ.value s) 2) ∧
  (∀ s i a, MemLp (ψ.gradient s i a) 2) ∧
  (∀ s i a (φ : Configuration N → ℝ),
    ContDiff ℝ ∞ φ → HasCompactSupport φ →
    (∫ x, ψ.value s x * Complex.ofReal (lineDeriv ℝ φ x (direction i a))) =
      -(∫ x, ψ.gradient s i a x * (φ x : ℂ))) ∧
  (∀ (π : Equiv.Perm (Fin N)) s, ∀ᵐ x,
    ψ.value (s ∘ π) (x ∘ π) =
      (((Equiv.Perm.sign π : ℤ) : ℂ) * ψ.value s x)) ∧
  (∑ s : Spins N, ∫ x, ‖ψ.value s x‖ ^ 2) = 1 ∧
  (∀ s i, Integrable (fun x => ‖ψ.value s x‖ ^ 2 / ‖x i‖)) ∧
  (∀ s i j, i ≠ j →
    Integrable (fun x => ‖ψ.value s x‖ ^ 2 / ‖x i - x j‖))

def formEnergy {N : ℕ} (Z : ℝ) (ψ : FormVector N) : ℝ :=
  (1 / 2 : ℝ) *
      (∑ s : Spins N, ∑ i : Fin N, ∑ a : Fin 3,
        (∫ x, ‖ψ.gradient s i a x‖ ^ 2)) -
    Z * (∑ s : Spins N, ∑ i : Fin N,
      (∫ x, ‖ψ.value s x‖ ^ 2 / ‖x i‖)) +
    (∑ s : Spins N, ∑ i : Fin N, ∑ j : Fin N,
      if i < j then (∫ x, ‖ψ.value s x‖ ^ 2 / ‖x i - x j‖) else 0)

def energy (Z : ℝ) (N : ℕ) : ℝ :=
  if N = 0 then 0 else sInf {e | ∃ ψ : FormVector N,
    FormAdmissible ψ ∧ formEnergy Z ψ = e}


end CoulombAtom

end

end PhysProof
