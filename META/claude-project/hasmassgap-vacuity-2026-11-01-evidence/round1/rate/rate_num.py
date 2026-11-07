# Independent float check of the 2 pi normalization: 1+1 toy, Gaussian test, density rho = F(E,p)F(-E,-p)/(2E)
# with Mathlib-style Fourier 2 pi conventions. Slope of log |G(R)| should approach -2 pi m.
import math
m=1.0; a=0.05
def rho(p):
    E=math.sqrt(p*p+m*m)
    return math.exp(-4*math.pi**2*a*a*(2*p*p+m*m))/(2*E)
L=12.0; n=240000; h=2*L/n
ps=[-L+i*h for i in range(n+1)]
rs=[rho(p) for p in ps]
def G(R):
    return h*sum(r*math.cos(2*math.pi*p*R) for r,p in zip(rs,ps))
prev=None
for R in [0.5,0.75,1.0,1.25,1.5,1.75,2.0,2.25,2.5]:
    g=G(R)
    s=(math.log(abs(g))-prev[1])/(R-prev[0]) if prev else float('nan')
    print(f"R={R:.2f} G={g:.4e} slope={s:.3f} vs -2 pi m={-2*math.pi*m:.3f}; -2 pi m - 1/(2R) = {-2*math.pi*m-0.5/(R-0.125):.3f}")
    prev=(R,math.log(abs(g)))
