# Independent numeric cross-check of the rods construction, no Lean involved.
import math, random
random.seed(20261104)
def sq(q): return -q[0]**2+q[1]**2+q[2]**2+q[3]**2
def inner(a,b): return -a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]
def sub(a,b): return [a[i]-b[i] for i in range(4)]
def add(a,b,t): return [a[i]+t*b[i] for i in range(4)]
def in_rod(x,s,W,e,c):
    t=1.25*x[0]-s*x[2]; y=1.25*x[2]-s*x[0]
    return abs(x[1]-c)+abs(t)<e and abs(x[3])+abs(t)<e and abs(y)+abs(t)<W
def sample_rod(s,W,e,c):
    # sample frame coords (t,y,a,b) with the three constraints, map back
    while True:
        t=random.uniform(-e,e); y=random.uniform(-W,W); a=random.uniform(-e,e); b=random.uniform(-e,e)
        if abs(a)+abs(t)<e and abs(b)+abs(t)<e and abs(y)+abs(t)<W:
            x=[1.25*t+s*y, a+c, 1.25*y+s*t, b]
            assert in_rod(x,s,W,e,c)
            return x
worst=[]
for d,r in [(1.0,1.0),(1.0,0.1),(0.3,2.0),(5.0,0.5)]:
    W=2*d+6*d*d/r; l=d*d/W; e=l/9; L=1.5*W+l; eta=W-l
    O=(0.75,W,e,0.0); V=(-0.75,W,e,-L)
    # pair lower bound, sampled and at extreme corners along the rod axes
    mn=float('inf')
    for _ in range(200000):
        x=sample_rod(*O); y=sample_rod(*V)
        mn=min(mn,sq(sub(x,y)))
    assert mn>=d*d, (d,r,mn)
    # the four witnesses
    xA=[.75*eta,0,1.25*eta,0]; xB=[-v for v in xA]
    yA=[-.75*eta,-L,1.25*eta,0]; yB=[.75*eta,-L,-1.25*eta,0]
    assert in_rod(xA,*O) and in_rod(xB,*O) and in_rod(yA,*V) and in_rod(yB,*V)
    qA=sub(yA,xA); qB=sub(yB,xB)
    # no-collar: for random unit timelike u, some |t|=5l shift is causal for A or B
    t0=5*l
    assert t0<r
    for _ in range(200000):
        v=[random.gauss(0,1)*random.choice([0.01,1,10,100]) for _ in range(3)]
        u0=random.choice([-1,1])*math.sqrt(1+sum(c*c for c in v)); u=[u0]+v
        ok=False
        for q in (qA,qB):
            for t in (t0,-t0):
                if sq(add(q,u,t))<=0: ok=True
        assert ok,(d,r,u)
    # control: collar l/2 along e0, sampled
    u=[1,0,0,0]; mnc=float('inf')
    for _ in range(100000):
        x=sample_rod(*O); y=sample_rod(*V); t=random.uniform(-l/2,l/2)
        mnc=min(mnc,sq(sub(add(y,u,t),x)))
    assert mnc>0
    print(f"d={d} r={r} W={W:.4f} l={l:.5f} L={L:.4f}: min q^2 sampled={mn:.4f} (d^2={d*d}); t0=5l={t0:.4f}; min collar square at |t|<l/2 ={mnc:.4f}")
