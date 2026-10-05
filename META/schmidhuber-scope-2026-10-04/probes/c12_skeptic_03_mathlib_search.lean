/-
Scoping file (mathematical skeptic, c12). Library search only: does Mathlib already close part (ii)?
An `exact?` failure below is an expected search result, not a defect.
-/
import Mathlib

set_option autoImplicit false

-- (a) the headline lemma
example (f : ℝ → ℤ) (t d : ℝ) (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 := by
  exact?

-- (b) the continuity core: a function into ℤ that is continuous at t is eventually constant
example (f : ℝ → ℤ) (t : ℝ) (h : ContinuousAt f t) : ∀ᶠ s in nhds t, f s = f t := by
  exact?

-- (c) recursion-theorem shape
example (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ)
    (hF : ∀ t (r r' : ℕ → ℝ), (∀ i, i ≤ t → r i = r' i) → F t r = F t r') :
    ∃! r : ℕ → ℝ, r 0 = r0 ∧ ∀ t, r (t + 1) = F t r := by
  exact?
