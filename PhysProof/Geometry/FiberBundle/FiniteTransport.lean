/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Order.Interval.Set.LinearOrder
import Mathlib.Data.Real.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Finite assembly of local interval transports

An interval piece is a chart valid throughout a closed time window. The
interface requires only local agreement on the *same* window, the split law
within one chart, and the identity on a singleton. The main theorem derives
agreement for arbitrary finite chains, even with unrelated subdivisions.
The analytic instantiation proves these local laws by ODE uniqueness and
smooth frame covariance; global chain agreement is not an input.
-/
set_option autoImplicit false
universe u v
namespace PhysProof

/-- Local interval maps and their elementary laws. Fibres may vary with time. -/
structure IntervalTransportSystem (F : ℝ → Type u) where
  Piece : ℝ → ℝ → Type v
  ordered : ∀ {a b}, Piece a b → a ≤ b
  map : ∀ {a b}, Piece a b → F a → F b
  restrict : ∀ {a b} (_p : Piece a b) {c d}, a ≤ c → d ≤ b → c ≤ d → Piece c d
  map_refl : ∀ {a} (p : Piece a a) (z : F a), map p z = z
  map_unique : ∀ {a b} (p q : Piece a b) (z : F a), map p z = map q z
  map_split : ∀ {a b} (p : Piece a b) {c} (hac : a ≤ c) (hcb : c ≤ b) (z : F a),
    map (restrict p hac le_rfl hcb) (map (restrict p le_rfl hcb hac) z) = map p z

namespace IntervalTransportSystem
variable {F : ℝ → Type u} (S : IntervalTransportSystem.{u, v} F)

/-- A finite chronological itinerary of chart-contained windows. -/
inductive Chain : ℝ → ℝ → Type (max u v) where
  | nil (a : ℝ) : Chain a a
  | cons {a c b : ℝ} (piece : S.Piece a c) (tail : Chain c b) : Chain a b

namespace Chain
variable {S} {a b c : ℝ}

/-- Number of chart windows in the itinerary. -/
def length : {a b : ℝ} → S.Chain a b → ℕ
  | _, _, .nil _ => 0
  | _, _, .cons _ q => q.length + 1

/-- Compose the actual local maps in chronological order. -/
def eval : {a b : ℝ} → S.Chain a b → F a → F b
  | _, _, .nil _, z => z
  | _, _, .cons p q, z => q.eval (S.map p z)

/-- Every itinerary is nondecreasing in time. -/
theorem ordered : {a b : ℝ} → (q : S.Chain a b) → a ≤ b
  | _, _, .nil _ => le_rfl
  | _, _, .cons p q => (S.ordered p).trans q.ordered

/-- An itinerary confined to one time has no transport effect, including
arbitrarily many repeated zero-length windows. -/
theorem eval_refl_aux {a b : ℝ} (q : S.Chain a b) :
    ∀ (_ : a = b) (z : F a), HEq (q.eval z) z := by
  induction q with
  | nil => intro _ _; rfl
  | @cons a c b p q ih =>
    intro h z
    subst b
    have hc : c = a := le_antisymm q.ordered (S.ordered p)
    subst c
    simpa only [eval, S.map_refl] using ih rfl z

theorem eval_refl {a : ℝ} (q : S.Chain a a) (z : F a) : q.eval z = z :=
  eq_of_heq (q.eval_refl_aux rfl z)

/-- Any two finite chart itineraries with the same endpoints give the same map.
At each step split whichever first window is longer. This consumes a window
from one itinerary, so the induction decreases even at repeated endpoints. -/
theorem eval_eq {a b : ℝ} (q r : S.Chain a b) (z : F a) : q.eval z = r.eval z := by
  cases q with
  | nil => exact (r.eval_refl z).symm
  | @cons a c b p q =>
    cases r with
    | nil => exact (Chain.cons p q).eval_refl z
    | @cons a d b p' r =>
      by_cases hcd : c ≤ d
      · let left := S.restrict p' le_rfl hcd (S.ordered p)
        let right := S.restrict p' (S.ordered p) le_rfl hcd
        have heq := eval_eq q (Chain.cons right r) (S.map p z)
        have hlocal : S.map p z = S.map left z := S.map_unique p left z
        simpa only [eval, hlocal, left, right,
          S.map_split p' (S.ordered p) hcd z] using heq
      · have hdc := le_of_not_ge hcd
        let left := S.restrict p le_rfl hdc (S.ordered p')
        let right := S.restrict p (S.ordered p') le_rfl hdc
        have heq := eval_eq (Chain.cons right q) r (S.map p' z)
        have hlocal : S.map p' z = S.map left z := S.map_unique p' left z
        simpa only [eval, hlocal, left, right,
          S.map_split p (S.ordered p') hdc z] using heq
termination_by q.length + r.length
decreasing_by all_goals simp_all [length]

/-- Concatenate finite itineraries. -/
def append : {a b c : ℝ} → S.Chain a b → S.Chain b c → S.Chain a c
  | _, _, _, .nil _, r => r
  | _, _, _, .cons p q, r => .cons p (q.append r)

/-- Evaluation respects chronological concatenation. -/
theorem eval_append (q : S.Chain a b) (r : S.Chain b c) (z : F a) :
    (q.append r).eval z = r.eval (q.eval z) := by
  induction q with
  | nil => rfl
  | cons p q ih => exact ih r (S.map p z)

/-- A finite itinerary reaches every intermediate time. -/
theorem exists_prefix {a b : ℝ} (q : S.Chain a b) :
    ∀ (t : ℝ), a ≤ t → t ≤ b → Nonempty (S.Chain a t) := by
  induction q with
  | @nil x =>
    intro t hat htb
    have ht : t = x := le_antisymm htb hat
    subst t
    exact ⟨.nil _⟩
  | @cons a c b p q ih =>
    intro t hat htb
    by_cases htc : t ≤ c
    · exact ⟨.cons (S.restrict p le_rfl htc hat) (.nil _)⟩
    · obtain ⟨r⟩ := ih t (le_of_not_ge htc) htb
      exact ⟨.cons p r⟩

#check eval_eq
assert_pure_kernel eval_eq
assert_pure_kernel exists_prefix
end Chain
end IntervalTransportSystem
end PhysProof
