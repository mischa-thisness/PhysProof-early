"""Numerical cross-checks for AluminumPippardPenetration.lean (session 1062).

Pure-Python (no third-party packages). Not a proof: the Lean module proves the
integrals and brackets. This script reproduces the numbers quoted in the module
docstrings and the large-q limit of Pippard's kernel, which the module cites.
"""
import math
from fractions import Fraction as F

me = F(91093837139, 10**41)      # CODATA 2022
mu0 = F(125663706127, 10**17)    # CODATA 2022
e = F(1602176634, 10**28)        # SI exact
n = F(1806) * 10**26             # Ashcroft-Mermin Table 1.1 (cited)

L2 = me / (mu0 * n * e**2) * 10**18
print("lambda_L^2 [nm^2] =", float(L2), " lambda_L [nm] =", math.sqrt(L2))
print("density where lambda_L = 30 nm:", float(n * L2 / 900))
for nn in (F(32, 10) * 10**28, F(31, 10) * 10**28, F(602, 100) * 10**28):
    print("  n =", float(nn), " lambda_L =", math.sqrt(me / (mu0 * nn * e**2) * 10**18))

cD = math.sqrt(3) / (2 * math.pi)
cS = (8 / 9) ** 3 * cD
for xi in (1500, 1600, 1700):
    d = (cD * xi * float(L2)) ** (1 / 3)
    s = (cS * xi * float(L2)) ** (1 / 3)
    d16 = (cD * xi * 256) ** (1 / 3)
    print(f"  xi0={xi}: diffuse {d:.3f}  specular {s:.3f}  9/8-variant {9/8*d:.3f}"
          f"  diffuse(lamL=16) {d16:.3f}  specular(lamL=16) {8/9*d16:.3f}")

def simpson(f, a, b, n=200000):
    h = (b - a) / n
    acc = f(a) + f(b)
    for i in range(1, n):
        acc += (4 if i % 2 else 2) * f(a + i * h)
    return acc * h / 3

# map [0,1) -> [0,inf) by q = t/(1-t)
I = simpson(lambda t: 0.0 if t >= 1 else (t / (1 - t)) / ((t / (1 - t)) ** 3 + 1) / (1 - t) ** 2,
            0, 1 - 1e-12)
J = simpson(lambda t: 0.0 if t <= 0 or t >= 1 else
            math.log1p((1 - t) ** 3 / t ** 3) / (1 - t) ** 2, 1e-12, 1 - 1e-9)
print("int x/(x^3+1)   =", I, " 2pi/(3sqrt3) =", 2 * math.pi / (3 * math.sqrt(3)))
print("int ln(1+x^-3)  =", J, " 2pi/sqrt3    =", 2 * math.pi / math.sqrt(3))
lam_s = (2 / math.pi) * I
lam_d = math.pi / J
print("diffuse/specular depth ratio (K = 1/q):", lam_d / lam_s, " 9/8 =", 9 / 8)

# Pippard kernel K(q) lambda_L^2 xi0 with xi = xi0 = 1 vs closed form and 3pi/(4q)
def g(x):
    return 4 / 3 if x < 1e-6 else 4 * (math.sin(x) - x * math.cos(x)) / x**3
def K(q, nn=400000, R=60.0):
    h = R / nn
    acc = 0.0
    for i in range(1, nn):
        r = i * h
        acc += (4 if i % 2 else 2) * math.exp(-r) * g(q * r)
    acc += math.exp(-R) * g(q * R)
    return 0.75 * acc * h / 3
for q in (1.0, 50.0, 400.0):
    closed = (3 / (2 * q**3)) * ((1 + q * q) * math.atan(q) - q)
    print(f"  q={q}: numeric {K(q):.6f}  closed {closed:.6f}  3pi/(4q) {3*math.pi/(4*q):.6f}")
