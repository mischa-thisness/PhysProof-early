import sympy as s
z,e=s.symbols('z e');h=-s.Rational(73,100);t=s.Rational(19,100);d=1
H=s.Matrix([[0,h,t*z,d*z,t*z,h],[h,0,h,t*z,d,t],[t/z,h,0,h,t,d/z],[d/z,t/z,h,0,h,t/z],[t/z,d,t,h,0,h],[h,t,d*z,t*z,h,0]])
q=709956025*z*z+289991578*z+709956025
char=H.charpoly(e).as_expr()
num,den=s.fraction(s.cancel(char));rem=s.rem(s.Poly(num,z),s.Poly(q,z)).as_expr();print('char numerator reduced:',s.factor(rem),flush=True)
for j in range(3):
 term=s.diff(char,e,j).subs(e,s.Rational(19,73));tn,td=s.fraction(s.cancel(term));tr=s.rem(s.Poly(tn,z),s.Poly(q,z)).as_expr();print('derivative',j,'numerator remainder',s.factor(tr),flush=True)
# Reduce using z^{-1}=-z-q_linear/q_lead in the quadratic field directly.
# Characteristic coefficients reduce rationally; reduce numerator/denominator separately with modular inverse.
poly=s.Poly(char,e);cs=[]
for c in poly.all_coeffs():
 cn,cd=s.fraction(s.cancel(c));red=s.rem(cn*s.invert(cd,q,z),q,z);cs.append(s.factor(red))
cp=sum(c*e**(6-i) for i,c in enumerate(cs));print('characteristic on q=0:',s.factor(cp),flush=True)
print('roots:',s.nroots(cp,maxsteps=200),flush=True)
