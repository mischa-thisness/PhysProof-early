/- @dashboard
id: certified_approx
label: Certified Approximation
phase: 7
difficulty: medium
blocks: finite_dim_spectral, prediction_equiv
blockedBy: computable_real
desc: Rational value + error radius + proof certificate — the currency of computable physics predictions
relevance: Every physical prediction is a CertifiedApprox — a rational number a computer can output, together with a machine-checked proof that it approximates the true value within a known radius. This makes "good enough for predictions" formally precise.
diffRationale: Structure definition and basic operations are straightforward. Error propagation uses only the triangle inequality. The mul operation requires auxiliary bounds.
ref: Tucker, Validated Numerics (2011)
url: https://en.wikipedia.org/wiki/Validated_numerics
links:
  - Tucker 2011: Validated Numerics — A Short Introduction to Rigorous Computations | https://www.jstor.org/stable/j.ctvcm4g18 | book
  - Immler 2018: A verified ODE solver and the Lorenz attractor | https://doi.org/10.1007/s10817-017-9448-y | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-24
---
# Certified Approximations

A certified approximation packages a rational value with a proven error
bound relative to a (possibly noncomputable) real value. This is the
formal currency of computable physics: every prediction about the
physical world is a CertifiedApprox.

## Main definitions

- `CertifiedApprox`              : value + radius + proof
- `CertifiedApprox.add`          : error propagation for addition
- `CertifiedApprox.neg`          : error propagation for negation
- `CertifiedApprox.mulRat`       : multiplication by rational constant
- `CertifiedApprox.certifiesPositive` : certifies true value > 0
- `ComputableReal.certify`       : extract CertifiedApprox at precision n

## Connection to Physics

In quantum mechanics, a measurement yields a rational number (finite
precision instrument reading) that approximates the true expectation
value ⟨ψ|A|ψ⟩ ∈ ℝ. The `CertifiedApprox` structure formalizes this:
the `value` is the instrument reading, the `radius` is the measurement
uncertainty, and the `bound` is the proof that the reading is within
the uncertainty of the true value.
-/

/- NARRATIVE
This file defines the CertifiedApprox structure, the formal currency of computable physics:
a rational value paired with a rational error radius and a machine-checked proof that the
value lies within that radius of the (possibly noncomputable) true real number. Every physical
prediction in the library ultimately produces a CertifiedApprox -- an instrument reading plus
uncertainty bound -- making "good enough for experiment" a type-level guarantee rather than a
hand-waving claim. The file proves that CertifiedApprox is closed under addition, negation,
and rational multiplication via the triangle inequality and standard error propagation, and
provides a certifiesPositive predicate for deciding sign from approximate data. This connects
to ComputableReal.lean upstream (which provides the approximation sequences) and to
FiniteDimSpectral.lean downstream (which computes eigenvalues as CertifiedApprox values),
forming the middle link in the chain from abstract Hilbert-space spectral theory to concrete
rational-arithmetic predictions that a BF program can output.
-/

/- PLAIN
Imagine writing down not just your best guess for a measurement (the **center tick**) but also a guaranteed **margin** — a bracket you promise the true value sits inside, wherever exactly it falls (the dot). This file proves the bookkeeping rules for how those margins grow when you scale or multiply measurements, so a combined answer's margin (the wider bracket below) is never an underestimate. Those rules are proven correct, so a computer can trust them.
confidence: 87
breaks: The drawing shows margins combining generically; it doesn't distinguish add (r1+r2) from scale-by-|q| from the interval-product bound, nor depict the true value being noncomputable.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="16" y1="26" x2="60" y2="26" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="16" y1="21" x2="16" y2="31" stroke="var(--green)"/>
  <line x1="60" y1="21" x2="60" y2="31" stroke="var(--green)"/>
  <line x1="38" y1="18" x2="38" y2="34" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="47" cy="26" r="2.6" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="38" y1="37" x2="38" y2="46" stroke="var(--text2)"/>
  <polyline points="35,43 38,46 41,43" stroke="var(--text2)"/>
  <line x1="10" y1="58" x2="66" y2="58" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="10" y1="53" x2="10" y2="63" stroke="var(--green)"/>
  <line x1="66" y1="53" x2="66" y2="63" stroke="var(--green)"/>
  <line x1="38" y1="50" x2="38" y2="66" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="50" cy="58" r="2.6" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Tucker, "Validated Numerics: A Short Introduction to Rigorous Computations" (2011)
  url: https://doi.org/10.1515/9781400838974
  doi: 10.1515/9781400838974
  cited_by: 294
  "Foundational reference for interval arithmetic and certified computation with error bounds."

PAPER: Brisebarre & Joldes, "Chebyshev Interpolation Polynomial-based Tools for Rigorous Computing", ISSAC (2010)
  url: https://doi.org/10.1145/1837934.1837966
  doi: 10.1145/1837934.1837966
  cited_by: 36
  "Rigorous polynomial approximation techniques used in validated numerics."

PAPER: Boldo, Lelay & Melquiond, "Coquelicot: A User-Friendly Library of Real Analysis for Coq", Math. Comput. Sci. 9 (2015) 41-62
  url: https://doi.org/10.1007/s11786-014-0181-1
  doi: 10.1007/s11786-014-0181-1
  cited_by: 112
  "Prior art for formalized certified real-number computation in a proof assistant."
-/

import PhysProof.Foundations.ComputableAnalysis.ComputableReal
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### The CertifiedApprox type -/

/-- A certified approximation: a rational value together with a proven
    error bound relative to a (possibly noncomputable) real value.

    The `value` and `radius` fields are rational numbers (computable).
    The `bound` field is a `Prop` (erased at runtime). So CertifiedApprox
    is computable data + a proof certificate.

    ## Example

    If `bekensteinBound R E = 2πRE` and we compute `value = 62832/10000`
    with `radius = 1/10000`, then `CertifiedApprox (bekensteinBound 1 1)`
    certifies that `|2π - 6.2832| ≤ 0.0001`.

    Reference: Tucker, Validated Numerics (2011), Ch. 1. -/
structure CertifiedApprox (true_value : ℝ) where
  /-- The rational approximation (computable output). -/
  value : ℚ
  /-- The error radius (computable, non-negative). -/
  radius : ℚ
  /-- Radius is non-negative. -/
  radius_nonneg : 0 ≤ radius
  /-- The approximation is within radius of the true value. -/
  bound : |true_value - (value : ℝ)| ≤ (radius : ℝ)

/-! ### Operations preserving certification -/

/-- Add two certified approximations. The error radius adds.

    If |a - x| ≤ r₁ and |b - y| ≤ r₂, then |(a+b) - (x+y)| ≤ r₁ + r₂. -/
def CertifiedApprox.add {a b : ℝ}
    (x : CertifiedApprox a) (y : CertifiedApprox b) :
    CertifiedApprox (a + b) where
  value := x.value + y.value
  radius := x.radius + y.radius
  radius_nonneg := add_nonneg x.radius_nonneg y.radius_nonneg
  bound := by
    push_cast
    calc |a + b - (↑x.value + ↑y.value)|
        = |(a - ↑x.value) + (b - ↑y.value)| := by ring_nf
      _ ≤ |a - ↑x.value| + |b - ↑y.value| := abs_add_le _ _
      _ ≤ ↑x.radius + ↑y.radius := add_le_add x.bound y.bound

/-- Negate a certified approximation.

    If |a - x| ≤ r, then |(-a) - (-x)| ≤ r. -/
def CertifiedApprox.neg {a : ℝ}
    (x : CertifiedApprox a) : CertifiedApprox (-a) where
  value := -x.value
  radius := x.radius
  radius_nonneg := x.radius_nonneg
  bound := by
    show |-a - ↑(-x.value)| ≤ ↑x.radius
    have : -a - ↑(-x.value) = -(a - ↑x.value) := by push_cast; ring
    rw [this, abs_neg]
    exact x.bound

/-- Subtract two certified approximations. The error radius adds.

    If |a - x| ≤ r₁ and |b - y| ≤ r₂, then |(a-b) - (x-y)| ≤ r₁ + r₂. -/
def CertifiedApprox.sub {a b : ℝ}
    (x : CertifiedApprox a) (y : CertifiedApprox b) :
    CertifiedApprox (a - b) :=
  -- a - b = a + (-b)
  have h : a - b = a + (-b) := sub_eq_add_neg a b
  h ▸ x.add y.neg

/-- Multiply a certified approximation by a known rational constant.

    If |a - x| ≤ r, then |qa - qx| = |q| · |a - x| ≤ |q| · r. -/
def CertifiedApprox.mulRat {a : ℝ}
    (x : CertifiedApprox a) (q : ℚ) :
    CertifiedApprox (a * (q : ℝ)) where
  value := x.value * q
  radius := |q| * x.radius
  radius_nonneg := mul_nonneg (abs_nonneg q) x.radius_nonneg
  bound := by
    -- Goal: |a * ↑q - ↑(x.value * q)| ≤ ↑(|q| * x.radius)
    -- Strategy: |a * q - value * q| = |q| * |a - value| ≤ |q| * radius
    push_cast
    -- Now everything is in ℝ. Rewrite to factor out q.
    have : a * (↑q : ℝ) - ↑x.value * (↑q : ℝ) = (a - ↑x.value) * (↑q : ℝ) := by ring
    rw [this, abs_mul]
    -- |a - value| * |q| ≤ radius * |q|, but we need |q| * radius
    rw [mul_comm]
    exact mul_le_mul_of_nonneg_left x.bound (abs_nonneg (↑q : ℝ))

/-- Multiply two certified approximations.

    If |a - x| ≤ r₁ and |b - y| ≤ r₂, and we know bounds |a| ≤ A, |b| ≤ B,
    then |ab - xy| ≤ A·r₂ + B·r₁ + r₁·r₂. -/
def CertifiedApprox.mul {a b : ℝ}
    (x : CertifiedApprox a) (y : CertifiedApprox b)
    (bound_a : ℚ) (bound_b : ℚ)
    (_ha : |a| ≤ bound_a) (_hb : |b| ≤ bound_b) :
    CertifiedApprox (a * b) where
  value := x.value * y.value
  radius := bound_a * y.radius + bound_b * x.radius + x.radius * y.radius
  radius_nonneg := by
    have ha0 : (0 : ℚ) ≤ bound_a := by
      have : (0 : ℝ) ≤ (↑bound_a : ℝ) := le_trans (abs_nonneg a) _ha
      exact_mod_cast this
    have hb0 : (0 : ℚ) ≤ bound_b := by
      have : (0 : ℝ) ≤ (↑bound_b : ℝ) := le_trans (abs_nonneg b) _hb
      exact_mod_cast this
    apply add_nonneg (add_nonneg _ _)
        (mul_nonneg x.radius_nonneg y.radius_nonneg)
    · exact mul_nonneg ha0 y.radius_nonneg
    · exact mul_nonneg hb0 x.radius_nonneg
  bound := by
    -- ab - xy = a(b - y) + y(a - x)
    -- |ab - xy| ≤ |a|·|b-y| + |y|·|a-x| ≤ A·r₂ + (B + r₂)·r₁ = A·r₂ + B·r₁ + r₁·r₂
    push_cast
    have hxb := x.bound  -- |a - ↑x.value| ≤ ↑x.radius
    have hyb := y.bound  -- |b - ↑y.value| ≤ ↑y.radius
    -- Bound |↑y.value|: |↑y.value| ≤ |b| + |b - ↑y.value| ≤ B + r₂
    have hyval : |(↑y.value : ℝ)| ≤ ↑bound_b + ↑y.radius := by
      have h1 : |(↑y.value : ℝ)| ≤ |b| + |b - (↑y.value : ℝ)| := by
        -- |y.value| = |y.value - b + b| ≤ |y.value - b| + |b| = |b - y.value| + |b|
        calc |(↑y.value : ℝ)|
            = |(↑y.value - b) + b| := by ring_nf
          _ ≤ |↑y.value - b| + |b| := abs_add_le _ _
          _ = |b - ↑y.value| + |b| := by rw [abs_sub_comm]
          _ = |b| + |b - ↑y.value| := by ring
      linarith
    -- Decompose: ab - xy = a(b - y) + y(a - x)
    have decomp : a * b - ↑x.value * ↑y.value =
        a * (b - ↑y.value) + ↑y.value * (a - ↑x.value) := by ring
    calc |a * b - ↑x.value * ↑y.value|
        = |a * (b - ↑y.value) + ↑y.value * (a - ↑x.value)| := by rw [decomp]
      _ ≤ |a * (b - ↑y.value)| + |↑y.value * (a - ↑x.value)| := abs_add_le _ _
      _ = |a| * |b - ↑y.value| + |(↑y.value : ℝ)| * |a - ↑x.value| := by
          rw [abs_mul, abs_mul]
      _ ≤ ↑bound_a * ↑y.radius +
            (↑bound_b + ↑y.radius) * ↑x.radius := by
          have hr1 : (0 : ℝ) ≤ ↑x.radius := by
            exact_mod_cast x.radius_nonneg
          have hr2 : (0 : ℝ) ≤ ↑y.radius := by
            exact_mod_cast y.radius_nonneg
          have hba : (0 : ℝ) ≤ ↑bound_a :=
            le_trans (abs_nonneg a) _ha
          have hbb : (0 : ℝ) ≤ ↑bound_b :=
            le_trans (abs_nonneg b) _hb
          apply add_le_add
          · exact mul_le_mul _ha hyb (abs_nonneg _) hba
          · exact mul_le_mul hyval hxb (abs_nonneg _)
                (by linarith)
      _ = ↑bound_a * ↑y.radius + ↑bound_b * ↑x.radius + ↑x.radius * ↑y.radius := by ring

/-! ### Positivity certification -/

/-- A certified approximation certifies the true value is positive
    if the value minus the radius is positive.

    Intuitively: if the lower end of the error interval is above zero,
    then the true value must be above zero. -/
def CertifiedApprox.certifiesPositive {v : ℝ}
    (approx : CertifiedApprox v) : Prop :=
  (approx.radius : ℝ) < (approx.value : ℝ)

/-- If a CertifiedApprox certifies positive, the true value is positive.

    Proof: v ≥ value - radius > 0 (since value > radius). -/
theorem CertifiedApprox.positive_of_certifiesPositive {v : ℝ}
    (approx : CertifiedApprox v) (h : approx.certifiesPositive) :
    0 < v := by
  -- From |v - value| ≤ radius, we extract v ≥ value - radius.
  -- Since certifiesPositive says radius < value, we get v > 0.
  have hbound := approx.bound
  -- neg_abs_le gives -(|v - ↑value|) ≤ v - ↑value, so
  -- v ≥ ↑value - |v - ↑value| ≥ ↑value - ↑radius
  have hlo : v ≥ (↑approx.value : ℝ) - (↑approx.radius : ℝ) := by
    linarith [neg_abs_le (v - (↑approx.value : ℝ))]
  -- certifiesPositive: (↑radius : ℝ) < (↑value : ℝ), i.e., value - radius > 0
  unfold certifiesPositive at h
  linarith

/-- A CertifiedApprox with small enough radius witnesses precision.

    If the radius is less than ε, the true value is within ε. -/
theorem CertifiedApprox.precision_witness {v : ℝ}
    (approx : CertifiedApprox v) (ε : ℝ) (hε : (approx.radius : ℝ) < ε) :
    |v - (approx.value : ℝ)| < ε :=
  lt_of_le_of_lt approx.bound hε

/-! ### Connection to ComputableReal -/

/-- Extract a CertifiedApprox from a ComputableReal at precision n.

    The n-th approximation has error ≤ 1/(n+1). This converts the
    infinite stream of approximations into a single certified value
    at a chosen precision level.

    This is the key interface: a physicist says "give me 6 digits"
    (n = 999999), and gets back a rational number certified to be
    within 10⁻⁶ of the true value. -/
noncomputable def ComputableReal.certify (x : ComputableReal) (n : ℕ) :
    CertifiedApprox x.toReal where
  value := x.approx n
  radius := 1 / (↑n + 1)
  radius_nonneg := by positivity
  bound := by
    -- Follows directly from ComputableReal.error_bound:
    -- |x.toReal - ↑(x.approx n)| ≤ 1 / (↑n + 1)
    have h := x.error_bound n
    -- Need to show the ℚ cast 1/(↑n+1) matches the ℝ expression 1/(↑n+1)
    convert h using 1
    push_cast
    ring

/-! ### Zero and trivial certificates -/

/-- The trivial certificate: 0 approximates 0 with radius 0. -/
def CertifiedApprox.zero : CertifiedApprox (0 : ℝ) where
  value := 0
  radius := 0
  radius_nonneg := le_refl 0
  bound := by simp

/-- A certified approximation at any desired precision for a known rational.

    Since the true value IS the rational number, radius = 0 suffices. -/
def CertifiedApprox.ofRat (q : ℚ) : CertifiedApprox (q : ℝ) where
  value := q
  radius := 0
  radius_nonneg := le_refl 0
  bound := by simp

/-! ### Type checks -/

#check CertifiedApprox
#check CertifiedApprox.add
#check CertifiedApprox.neg
#check CertifiedApprox.sub
#check CertifiedApprox.mulRat
#check CertifiedApprox.mul
#check CertifiedApprox.certifiesPositive
#check CertifiedApprox.positive_of_certifiesPositive
#check ComputableReal.certify

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry CertifiedApprox.positive_of_certifiesPositive
end PhysProof
-- ============================================================
