"""Hand-claim check, N grade only: Hessian of q^2 on S1 x S2 at the minimiser of the tilted family, in proper arc lengths.
(a1, b1, a2, b2): a = R alpha, b = R cos(alpha*) beta. Finite differences in 60-digit decimal."""
from decimal import Decimal as D, getcontext
getcontext().prec=60
def F(R,c,s,L,al1,be1,al2,be2):
    from math import pi
    def sin(x):
        # Taylor, x small or moderate: reduce nothing, enough for |x|<2
        t=x;S=x;n=1
        while abs(t)>D(10)**-55:
            t=-t*x*x/((2*n)*(2*n+1));S+=t;n+=1
        return S
    def cos(x):
        t=D(1);S=D(1);n=1
        while abs(t)>D(10)**-55:
            t=-t*x*x/((2*n-1)*(2*n));S+=t;n+=1
        return S
    # x = R(sin al1 n1 + cos al1 (cos be1 e2 + sin be1 e3)), y = L e2 + R(sin al2 n2 - cos al2 cos be2 e2 + cos al2 sin be2 e3)
    # n1 = (s,c,0,0), n2=(-s,c,0,0)
    sa1,ca1,sb1,cb1=sin(al1),cos(al1),sin(be1),cos(be1)
    sa2,ca2,sb2,cb2=sin(al2),cos(al2),sin(be2),cos(be2)
    x=[R*sa1*s,R*sa1*c,R*ca1*cb1,R*ca1*sb1]
    y=[-R*sa2*s,R*sa2*c,L-R*ca2*cb2,R*ca2*sb2]
    q=[b-a for a,b in zip(x,y)]
    return -q[0]**2+q[1]**2+q[2]**2+q[3]**2
def asin_cos_star(R,c,L):
    # return alpha* with cos alpha*=L/(2 R c^2) by Newton on sin/cos Taylor
    ca=L/(2*R*c*c); 
    # alpha via iteration on tan: use bisect
    lo,hi=D(0),D('1.5707963267948966')
    def cos(x):
        t=D(1);S=D(1);n=1
        while abs(t)>D(10)**-55:
            t=-t*x*x/((2*n-1)*(2*n));S+=t;n+=1
        return S
    for _ in range(190):
        m=(lo+hi)/2
        if cos(m)>ca: lo=m
        else: hi=m
    return (lo+hi)/2,ca
for R,c,s,r0 in [(D(200),D(5)/4,D(3)/4,D('0.005')),(D(2000000),D(5)/4,D(3)/4,D('0.0000005')),(D(1),D(14),(D(14)**2-1).sqrt(),D(2)),(D(100),D(14),(D(14)**2-1).sqrt(),D('0.01'))]:
    L=2*R*c+r0
    al,ca=asin_cos_star(R,c,L)
    h=D('1e-8')
    def G(a1,b1,a2,b2):
        # sign: minimiser has al1 = al2 = al* in these conventions? with q_t=-s R (sin al1 + sin al2)
        return F(R,c,s,L,al+a1/R,b1/(R*ca),al+a2/R,b2/(R*ca))
    f0=G(D(0),D(0),D(0),D(0))
    n=4;H=[[D(0)]*n for _ in range(n)]
    for i in range(n):
        for j in range(n):
            def p(si,sj):
                v=[D(0)]*n; v[i]+=si*h; v[j]+=sj*h; return G(*v)
            H[i][j]=(p(1,1)-p(1,-1)-p(-1,1)+p(-1,-1))/(4*h*h)
    print(f"R={R} c={c:.4f} r0={r0}: F0={f0:.6E}, sym alpha curvature={(H[0][0]+H[2][2]+2*H[0][2])/4:.5f} anti alpha={(H[0][0]+H[2][2]-2*H[0][2])/4:.5f} sym beta={(H[1][1]+H[3][3]+2*H[1][3])/4:.5f} anti beta={(H[1][1]+H[3][3]-2*H[1][3])/4:.5f}  (units: d^2F/da^2 with a=(a1+-a2)/sqrt2 scale; s^2={s*s:.3f}, c^2={c*c:.3f})")
