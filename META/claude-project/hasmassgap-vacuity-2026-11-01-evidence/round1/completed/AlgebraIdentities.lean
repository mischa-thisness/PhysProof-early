import Mathlib
/-- asymmetric interval: half-width squared minus centre squared is r1*r2 -/
theorem asym_radical (r1 r2 : ℝ) : ((r1+r2)/2)^2 - ((r2-r1)/2)^2 = r1*r2 := by ring
/-- rod pair: for points on opposite hyperbolae the (x0,x1) part of z^2 is (d^2/2)(1+cosh(a-b)) -/
theorem rod_pair_sep (d a b : ℝ) :
    -((d/2)*Real.sinh a + (d/2)*Real.sinh b)^2 + ((d/2)*Real.cosh a + (d/2)*Real.cosh b)^2
      = (d^2/2)*(1+Real.cosh (a-b)) := by
  have h1 := Real.cosh_sq a
  have h2 := Real.cosh_sq b
  rw [Real.cosh_sub]
  nlinarith [h1, h2]
theorem rod_pair_ge (d a b s : ℝ) :
    d^2 ≤ -((d/2)*Real.sinh a + (d/2)*Real.sinh b)^2 + ((d/2)*Real.cosh a + (d/2)*Real.cosh b)^2 + s^2 := by
  rw [rod_pair_sep]
  have : 1 ≤ Real.cosh (a-b) := Real.one_le_cosh _
  nlinarith [sq_nonneg d, sq_nonneg s]
/-- hyperplane rods are self-spacelike: |v|<1 -/
theorem vrod_self (v da ds : ℝ) (hv : v^2 < 1) (hs : ds ≠ 0) :
    0 < -(v*ds)^2 + da^2 + ds^2 := by
  have : 0 < ds^2 := by positivity
  nlinarith [sq_nonneg da]
/-- Lenz configuration: x=(0,a c,a s,0), y=(b ch,0,0,b sh): z^2=a^2-b^2 when c^2+s^2=1 -/
theorem lenz (a b c s r : ℝ) (h : c^2+s^2=1) :
    -(0 - b*Real.cosh r)^2 + (a*c)^2 + (a*s)^2 + (0 - b*Real.sinh r)^2 = a^2 - b^2 := by
  have h1 := Real.cosh_sq r
  have : (a*c)^2+(a*s)^2 = a^2 := by rw [mul_pow,mul_pow,← mul_add,h,mul_one]
  nlinarith [h1, this]
#print axioms asym_radical
#print axioms rod_pair_ge
#print axioms vrod_self
#print axioms lenz
