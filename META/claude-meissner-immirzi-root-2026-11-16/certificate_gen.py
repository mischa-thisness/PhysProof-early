"""Exact-rational certificate generator for PhysProof/Validation/QuantumGravity/MeissnerImmirziRoot.lean.

Untrusted helper: it chooses the decimals (sqrt brackets h_k / l_k, exponents y_k, splits m_k,
per-term bounds d_k / e_k, ratio r and tail bound) with Python Fractions; every number it emits
is re-checked in the Lean kernel by norm_num, so nothing here is relied on for correctness.
Run `python3 certificate_gen.py` for the margins, and
`python3 certificate_emit_lean.py <this dir> main|sharp` to regenerate the Lean bracket theorems.
"""
from fractions import Fraction as F
from math import factorial, ceil, floor, isqrt, sqrt, exp
import sys

PI_HI = F('3.141593'); PI_LO = F('3.141592')
K = 10
SC = 10**6   # decimal scale for h, l, y
DS = 10**8   # decimal scale for term bounds

def taylor(x, m, k=K):
    z = x / m
    assert abs(z) <= 1
    S = sum(z**i / factorial(i) for i in range(k))
    E = abs(z)**k * F(k+1, factorial(k)*k)
    return S, E

def dec(fr, scale):
    # exact decimal string of fr which must be integer/scale
    n = fr * scale
    assert n.denominator == 1
    n = n.numerator
    s = str(abs(n)).rjust(len(str(scale)), '0')
    ip, fp = s[:-len(str(scale))+1], s[-len(str(scale))+1:]
    out = (ip or '0') + '.' + fp
    out = out.rstrip('0').rstrip('.')
    return ('-' if n < 0 else '') + out

def ceil_dec(fr, scale): return F(-((-fr.numerator*scale)//fr.denominator), scale)
def floor_dec(fr, scale): return F((fr.numerator*scale)//fr.denominator, scale)

def sqrt_hi(N):  # smallest h = a/SC with h^2 >= N
    a = isqrt(N*SC*SC)
    if a*a < N*SC*SC: a += 1
    return F(a, SC)
def sqrt_lo(N):
    a = isqrt(N*SC*SC)
    return F(a, SC)

def lower_side(gamma, N):
    g = F(gamma)
    rows = []; tot = F(0)
    for n in range(N):
        A = (n+1)*(n+3)
        h = sqrt_hi(A); assert h*h >= A
        y = ceil_dec(PI_HI*g*h, SC); assert PI_HI*g*h <= y
        m = max(1, ceil(y))
        S, E = taylor(-y, m)
        assert S - E >= 0
        lo = 2*(S-E)**m
        d = floor_dec(lo, DS); assert d <= lo
        rows.append((n, h, y, m, d)); tot += d
    return rows, tot

def upper_side(gamma, N):
    g = F(gamma)
    rows = []; tot = F(0)
    for n in range(N):
        A = (n+1)*(n+3)
        l = sqrt_lo(A); assert l*l <= A
        y = floor_dec(PI_LO*g*l, SC); assert y <= PI_LO*g*l
        m = max(1, ceil(y))
        S, E = taylor(-y, m)
        hi = 2*(S+E)**m
        e = ceil_dec(hi, DS); assert e >= hi
        rows.append((n, l, y, m, e)); tot += e
    # tail ratio
    yr = floor_dec(PI_LO*g, SC)
    S, E = taylor(-yr, 1)
    r = ceil_dec(S+E, DS); assert r >= S+E and r < 1
    tail = 2*r**(N+1)/(1-r)
    t = ceil_dec(tail, DS)
    return rows, tot, (yr, r, t)

if __name__ == '__main__':
    for gamma, N in [('0.237', 9), ('0.2375', 13)]:
        rows, tot = lower_side(gamma, N)
        print('LOWER', gamma, N, float(tot), float(tot-1))
    for gamma, N in [('0.238', 10), ('0.2376', 14)]:
        rows, tot, (yr, r, t) = upper_side(gamma, N)
        print('UPPER', gamma, N, float(tot), float(r), float(t), float(tot + t - 1))

NN = "norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]"

def lean_lower(name, gamma, N, doc):
    rows, tot = lower_side(gamma, N)
    out = [f"/-- {doc} -/", f"theorem {name} : 1 < meissnerSum {gamma} := by"]
    for (n, h, y, m, d) in rows:
        out.append(f"  have h{n} : ({dec(d, DS)} : ℝ) ≤ punctureTerm {gamma} {n} :=")
        out.append(f"    le_punctureTerm_of_bounds (h := {dec(h, SC)}) (y := {dec(y, SC)}) (m := {m})")
        out.append(f"      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)")
        out.append(f"      (by norm_num [abs_le]) (by {NN}) (by {NN})")
    out.append(f"  have hs := sum_range_le_meissnerSum (γ := {gamma}) (by norm_num) {N}")
    out.append(f"  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs")
    out.append(f"  linarith")
    return "\n".join(out), tot

def lean_upper(name, gamma, N, doc):
    rows, tot, (yr, r, t) = upper_side(gamma, N)
    out = [f"/-- {doc} -/", f"theorem {name} : meissnerSum {gamma} < 1 := by"]
    for (n, l, y, m, e) in rows:
        out.append(f"  have h{n} : punctureTerm {gamma} {n} ≤ ({dec(e, DS)} : ℝ) :=")
        out.append(f"    punctureTerm_le_of_bounds (l := {dec(l, SC)}) (y := {dec(y, SC)}) (m := {m})")
        out.append(f"      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)")
        out.append(f"      (by norm_num [abs_le]) (by {NN})")
    out.append(f"  have hr : Real.exp (-(Real.pi * {gamma})) ≤ ({dec(r, DS)} : ℝ) :=")
    out.append(f"    exp_neg_pi_mul_le_of (y := {dec(yr, SC)}) (by norm_num) (by norm_num) (by norm_num [abs_le])")
    out.append(f"      (by {NN})")
    out.append(f"  have hs := meissnerSum_le_sum_range_add_tail (γ := {gamma}) (by norm_num) hr (by norm_num) {N}")
    out.append(f"  have ht : 2 * ({dec(r, DS)} : ℝ) ^ ({N} + 1) / (1 - {dec(r, DS)}) ≤ {dec(t, DS)} := by norm_num")
    out.append(f"  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs")
    out.append(f"  linarith")
    return "\n".join(out), tot, t
