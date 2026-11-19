#!/usr/bin/env python3
"""Outside-kernel cross-check of the positronium O(m alpha^4) S-state coefficients.

Not part of the Lean build. Stdlib only, exact Fractions.

Route 1 (cited formula): Czarnecki, Melnikov & Yelkhovsky, Phys. Rev. A 59, 4316 (1999),
arXiv:hep-ph/9901394v2, eqs. (91)-(93), truncated at m alpha^4:
    E(J,n) = E_aver(n) + (1/4 - delta_J0) E_hfs(n),
    E_aver(n) = -m a^2/(4 n^2) + (m a^4/(16 n^3)) (11/(4n) - 1),   E_hfs(n) = (7/12) m a^4/n^3.

Route 2 (independent): expectation values of the e+e- Breit-Pauli operators plus the one-photon
annihilation contact term, in exact Coulomb nS wavefunctions with reduced mass mu = m/2, computed
here by exact polynomial-times-exponential integration (int_0^inf r^k e^{-b r} dr = k!/b^{k+1}).
Units: a_Bohr = 1/(mu alpha) = 1 in the radial integrals; every term is reported in units of m a^4.
  kinetic        -p^4/(4 m^3)                       -> -J/64,   J = int (R'' + 2R'/r)^2 r^2 dr
  Darwin         (pi a/m^2) delta(r)                ->  R(0)^2/32
  orbit-orbit    -(a/(2m^2)) p_i (d_ij/r + r_i r_j/r^3) p_j -> -I/8, I = int R'^2 r dr
  annihilation   (2 pi a/m^2)(3/4 + s1.s2) delta(r) ->  3 R(0)^2/64  +  s1.s2 * R(0)^2/16
  Fermi contact  (8 pi a/(3 m^2)) s1.s2 delta(r)    ->  s1.s2 * R(0)^2/12
Spin-orbit and tensor terms vanish in S states (angular average). The operator forms are the
standard ones; this script checks their S-state expectation values, not the operators.
"""
from fractions import Fraction as F
from math import comb, factorial

def laguerre1(k):
    # generalized Laguerre L_k^{(1)}(x) coefficients in x
    return [F((-1) ** i * comb(k + 1, k - i), factorial(i)) for i in range(k + 1)]

def poly_mul(p, q):
    out = [F(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            out[i + j] += a * b
    return out

def poly_der(p):
    return [i * p[i] for i in range(1, len(p))] or [F(0)]

def integ(p, beta):
    # int_0^inf (sum p_k r^k) e^{-beta r} dr
    return sum(c * factorial(k) / beta ** (k + 1) for k, c in enumerate(p))

def s_state(n):
    # u(r) = P(r) e^{-r/n}, P(r) = L_{n-1}^{(1)}(2r/n)
    lag = laguerre1(n - 1)
    P = [c * F(2, n) ** i for i, c in enumerate(lag)]
    beta = F(1, n)
    # derivative of P e^{-beta r} = (P' - beta P) e^{-beta r}
    D1 = [a - beta * b for a, b in zip(poly_der(P) + [F(0)], P)]
    D2 = [a - beta * b for a, b in zip(poly_der(D1) + [F(0)], D1)]
    N = integ(poly_mul(poly_mul(P, P), [0, 0, 1]), 2 * beta)          # int u^2 r^2
    I = integ(poly_mul(poly_mul(D1, D1), [0, 1]), 2 * beta) / N        # int R'^2 r
    # (R'' + 2R'/r)^2 r^2 = (r R'' + 2 R')^2
    rR2 = poly_mul([0, 1], D2)
    T = [a + 2 * b for a, b in zip(rR2, D1 + [F(0)])]
    J = integ(poly_mul(T, T), 2 * beta) / N
    R0sq = P[0] ** 2 / N
    inv_r = integ(poly_mul(poly_mul(P, P), [0, 1]), 2 * beta) / N
    return dict(I=I, J=J, R0sq=R0sq, inv_r=inv_r)

ok = True
for n in range(1, 7):
    s = s_state(n)
    assert s["inv_r"] == F(1, n * n), (n, s["inv_r"])          # <1/r> = 1/(n^2 a)
    assert s["R0sq"] == F(4, n ** 3), (n, s["R0sq"])           # R(0)^2 = 4/(n^3 a^3)
    kin = -s["J"] / 64
    dar = s["R0sq"] / 32
    oo = -s["I"] / 8
    ann_avg = 3 * s["R0sq"] / 64
    aver = kin + dar + oo + ann_avg
    hfs = s["R0sq"] / 12 + s["R0sq"] / 16
    cmy_aver = F(1, 16 * n ** 3) * (F(11, 4 * n) - 1)
    cmy_hfs = F(7, 12 * n ** 3)
    closed_kin = F(3, 64 * n ** 4) - F(1, 8 * n ** 3)
    closed_oo = F(1, 8 * n ** 4) - F(1, 4 * n ** 3)
    row_ok = (aver == cmy_aver and hfs == cmy_hfs and kin == closed_kin and oo == closed_oo
              and dar == F(1, 8 * n ** 3) and ann_avg == F(3, 16 * n ** 3))
    ok &= row_ok
    print(f"n={n}: kinetic={kin} Darwin={dar} orbit-orbit={oo} annih(avg)={ann_avg} "
          f"-> E_aver={aver} (CMY {cmy_aver}); E_hfs={hfs} (CMY {cmy_hfs}) {'OK' if row_ok else 'MISMATCH'}")

# the 1S-2S triplet coefficient and the numbers the Lean module brackets
def coeff(n, triplet):
    return F(1, 16 * n ** 3) * (F(11, 4 * n) - 1) + (F(1, 4) if triplet else F(-3, 4)) * F(7, 12 * n ** 3)
c = coeff(2, True) - coeff(1, True)
R = F(3289841960250800)                 # rydbergFrequency (CODATA 2018), Hz
ainv = F(137035999177, 10 ** 9)          # alpha_inverse_codata2022
U = 2 * R / ainv ** 2                    # m alpha^4 c^2 / h
nu0 = F(3, 8) * R
nu4 = nu0 + c * U
datum, sigma = F(1233607216400000), F(3200000)
print("coefficient f(2)-f(1) =", c)
print("m a^4/h [GHz] =", float(U) / 1e9, "; shift [MHz] =", float(c * U) / 1e6)
print("nu4 [MHz] =", float(nu4) / 1e6, "; datum - nu4 [MHz] =", float(datum - nu4) / 1e6,
      "; relative =", float(datum / nu4 - 1))
print("naive/alpha4 residual ratio =", float((datum - nu0) / (datum - nu4)))
print("ground hfs (7/12) m a^4/h [GHz] =", float(F(7, 12) * U) / 1e9)
print("CMY 1999 eq. (97) total theory 1233607222.18 MHz: minus nu4 =",
      1233607222.18 - float(nu4) / 1e6, "MHz; datum minus it =", 1233607216.4 - 1233607222.18, "MHz")
print("ALL ROWS OK" if ok else "MISMATCH FOUND")
raise SystemExit(0 if ok else 1)
