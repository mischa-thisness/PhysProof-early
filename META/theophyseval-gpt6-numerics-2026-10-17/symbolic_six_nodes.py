import sympy as s
z,e=s.symbols('z e');h=-s.Rational(73,100);t=s.Rational(19,100);q=709956025*z*z+289991578*z+709956025
quartic=2218612578125000*e**4+1154894218750000*e**3-13779297716718750*e**2-3422641054028400*e+20659484615601483
target=(73*e-19)**2*quartic/s.Integer(11822986428828125000)
for P,Q in [(1,z),(z,1),(z,1/z)]:
 P,Q=s.sympify(P),s.sympify(Q)
 H=s.Matrix([[0,h,t*P*Q,Q,t*Q,h],[h,0,h,t*Q,1/P,t/P],[t/P/Q,h,0,h,t/P,1/P/Q],[1/Q,t/Q,h,0,h,t/P/Q],[t/Q,P,t*P,h,0,h],[h,t*P,P*Q,t*P*Q,h,0]])
 # Ensure Python divisions by literal 1 did not introduce Floats.
 H=H.applyfunc(lambda x:s.Rational(str(x)) if isinstance(x,s.Float) else x)
 cp=H.charpoly(e).as_expr();coeff=s.Poly(cp,e).all_coeffs();red=[]
 for c in coeff:
  cn,cd=s.fraction(s.cancel(c));red.append(s.factor(s.rem(cn*s.invert(cd,q,z),q,z)))
 result=sum(c*e**(6-i) for i,c in enumerate(red));print('slice',P,Q,'same reduced characteristic',s.simplify(result-target)==0,flush=True)
print('exact quartic roots below E',s.Poly(quartic,e).count_roots(-s.oo,s.Rational(19,73)),flush=True)
print('exact quartic roots above E',s.Poly(quartic,e).count_roots(s.Rational(19,73),s.oo),flush=True)
print('quartic at E',s.factor(quartic.subs(e,s.Rational(19,73))),flush=True)
