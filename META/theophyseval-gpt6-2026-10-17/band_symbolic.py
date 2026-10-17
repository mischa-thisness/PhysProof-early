#!/usr/bin/env python3
"""Exact characteristic-polynomial certificate on one symmetry line.

This verifies the existence of an algebraic double root. It does not prove
that these are all degeneracies throughout the two-dimensional Brillouin zone.
"""
import hashlib
import json
from pathlib import Path

import sympy as s

z, e = s.symbols('z e', nonzero=True)
th, tt, td = -s.Rational(73,100), s.Rational(19,100), s.Integer(1)
h = s.zeros(6)
for a,b in [(0,1),(1,2),(2,3),(3,4),(4,5),(5,0)]:
    h[a,b] = h[b,a] = th
for a,b,value in [(0,2,tt*z),(0,3,td*z),(0,4,tt*z),
                   (1,3,tt*z),(1,4,td),(1,5,tt),
                   (2,4,tt),(2,5,td/z),(3,5,tt/z)]:
    h[a,b],h[b,a] = value,value.subs(z,1/z)
characteristic = s.factor((e*s.eye(6)-h).det())
energy = s.Rational(19,73)
poly = 709956025*z**2+289991578*z+709956025
expected = -621*poly**2/(1182298642882812500000*z**2)
assert s.factor(characteristic.subs(e,energy)-expected)==0
# Both the polynomial and its energy derivative vanish modulo the quadratic.
derivative = s.together(s.diff(characteristic,e).subs(e,energy))
remainder = s.rem(s.fraction(derivative)[0],poly,z)
assert remainder == 0
cosine = -s.Rational(144995789,709956025)
position = s.acos(cosine)/(2*s.pi)
result = {'line':'u=0, z=exp(2*pi*i*v)',
          'energy':str(energy),'cos_2pi_v':str(cosine),
          'v_40_digits':str(s.N(position,40)),
          'determinant_at_energy':str(expected),
          'derivative_remainder':str(remainder),
          'source_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
          'sympy_version':s.__version__,
          'scope':'Exact symbolic identity at rational hoppings; not a Lean proof or global completeness certificate.'}
output=Path(__file__).with_name('band-symbolic-results.json')
output.write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
