#!/usr/bin/env python3
# V-rods canonical correlation for 2+1 kernel W3=exp(-m r)/(4 pi r) (x3-invariant regions in 3+1, zero x3 momentum sector).
# Compactly supported cubic B-spline Cauchy data on the flat hyperplane t=v x2, mirror under j=(t,x1)->(-t,-x1).
# Gives LOWER bounds on c (finite subspace of K(O1)); supports strictly inside O1.
import numpy as np, sys, time
m=1.0
MUT=1.0
def bspline_vals(u):
    # centred cubic B-spline with support [-2,2], integral 1
    a=np.abs(u); out=np.zeros_like(a)
    i=a<1; out[i]=(4-6*a[i]**2+3*a[i]**3)/6
    i=(a>=1)&(a<2); out[i]=(2-a[i])**3/6
    return out
def gram_tables(h,q=8,P=48.0):
    # lattice-offset tables for R_pipi=1/(2w), R_phiphi=w/2 on spline basis, via FFT on fine mesh
    n=int(round(P*q/h)); dx=h/q; L=n*dx
    k=2*np.pi*np.fft.fftfreq(n,d=dx)
    s=np.sinc(k*h/(2*np.pi))**4*h   # B-hat(k)
    K1,K2=np.meshgrid(k,k,indexing='ij')
    w=np.sqrt(m*m+K1**2+K2**2)
    S2=(s[:,None]*s[None,:])**2
    Rpp=np.fft.ifft2(S2/(2*w)).real/(dx*dx)   # (1/L^2)*sum -> ifft2 gives (1/n^2) sum; (1/L^2)=(1/(n dx)^2)
    Rff=np.fft.ifft2(S2*w/2).real/(dx*dx)
    return Rpp[::q,::q],Rff[::q,::q],int(round(P/h))
def spline_overlap_1d(h):
    # 1D L2 overlap of cubic splines at lattice offsets 0..3 (times h)
    return np.array([151/315,397/1680,1/42,1/5040])*h
def build(d,v,h,Sig,Xi,qg=2):
    g=1/np.sqrt(1-v*v)
    # basis: (ix,js) centre positions on lattice; support = centre +- 2h
    sc=np.arange(-int(Sig/h),int(Sig/h)+1)*h
    centers=[]
    for s in sc:
        # max a_min on support in sigma; a_min is convex even in sigma so the max is at an end
        smax=abs(s)+2*h
        amin=np.sqrt(d*d/4+(v*g*smax)**2)
        i0=int(np.ceil((amin+2*h)/h))
        for i in range(i0,i0+int(Xi/h)+1):
            centers.append((i,int(round(s/h))))
    centers=np.array(centers)
    return centers,g
def kernels(xq,sq,wq_idx,v,g,d):
    pass
def assemble(d,v,h,Sig,Xi,qg=2,verbose=True):
    centers,g=build(d,v,h,Sig,Xi)
    N=len(centers)
    Rpp,Rff,Pn=gram_tables(h)
    di=centers[:,0][:,None]-centers[:,0][None,:]
    dj=centers[:,1][:,None]-centers[:,1][None,:]
    n=Rpp.shape[0]
    Gpp=Rpp[di%n,dj%n]; Gff=Rff[di%n,dj%n]
    # mass matrix for imaginary part
    ov=spline_overlap_1d(h)
    def o1(a):
        a=np.abs(a); out=np.zeros(a.shape); mk=a<4; out[mk]=ov[a[mk]]; return out
    Mass=o1(di)*o1(dj)
    # fine quadrature grid (spacing h/qg) covering all supports
    dq=h/qg
    ximin=(centers[:,0].min()-2)*h; ximax=(centers[:,0].max()+2)*h
    simin=(centers[:,1].min()-2)*h; simax=(centers[:,1].max()+2)*h
    xs=np.arange(ximin,ximax+dq/2,dq); ss=np.arange(simin,simax+dq/2,dq)
    # sparse evaluation of the basis on the grid
    rows=[];cols=[];vals=[]
    pts={}
    def pid(ix,js):
        key=(ix,js)
        if key not in pts: pts[key]=len(pts)
        return pts[key]
    off=np.arange(-2*qg+1,2*qg)
    b1=bspline_vals(off/qg)/qg*1.0   # value*dq/h -> integral normalisation: spline height 1 * dq, see below
    for a,(ci,cj) in enumerate(centers):
        ix0=ci*qg; js0=cj*qg
        for o1i,bi in zip(off,b1):
            for o2j,bj in zip(off,b1):
                rows.append(pid(ix0+o1i,js0+o2j)); cols.append(a); vals.append(bi*bj*h*h)
    M=len(pts); keys=np.array(list(pts.keys()))
    xiq=keys[:,0]*dq; siq=keys[:,1]*dq
    rows=np.array(rows);cols=np.array(cols);vals=np.array(vals)
    Bdense=np.zeros((M,N)); np.add.at(Bdense,(rows,cols),vals)
    # physical coordinates
    t=g*v*siq; x1=xiq; x2=g*siq
    # z = X - j X' = (t+t', x1+x1', x2-x2')
    z0=t[:,None]+t[None,:]; z1=x1[:,None]+x1[None,:]; z2=x2[:,None]-x2[None,:]
    r2=-z0**2+z1**2+z2**2
    rmin=np.sqrt(r2.min())
    r=np.sqrt(r2)
    F=np.exp(-m*r)/(4*np.pi*r)
    Fp=F*(-m-1/r)                 # F'
    G1=Fp/r
    # G1' = F''/r - F'/r^2; F''= F*((m+1/r)^2+1/r^2)
    Fpp=F*((m+1/r)**2+1/r**2)
    G2=(Fpp/r-Fp/r**2)/r
    # n=g(1,0,v), jn=g(-1,0,v); Minkowski (-,+,+): n.z=g(-z0+v z2); jn.z=g(z0+v z2); n.jn=g^2(1+v^2)
    nz=g*(-z0+v*z2); jnz=g*(z0+v*z2); njn=g*g*(1+v*v)
    # Kernel blocks, x-slot on the left, y=jX' on the right.
    Kpp=F
    Kfp=G1*nz            # n.d_x W acting at x, pi at y
    Kpf=-G1*jnz          # (jn).d_y W, pi at x, phi at y
    Kff=-(G1*njn+MUT*G2*nz*jnz)
    C=np.zeros((2*N,2*N))
    C[:N,:N]=Bdense.T@Kpp@Bdense
    C[:N,N:]=Bdense.T@Kpf@Bdense
    C[N:,:N]=Bdense.T@Kfp@Bdense
    C[N:,N:]=Bdense.T@Kff@Bdense
    # support-based effective separation: include spline supports exactly via supports' corners
    R=np.zeros((2*N,2*N)); R[:N,:N]=Gpp; R[N:,N:]=Gff
    A=np.zeros((2*N,2*N)); A[:N,N:]=Mass/2; A[N:,:N]=-Mass/2
    return dict(C=C,R=R,A=A,N=N,rmin=rmin,centers=centers,g=g)
def analyse(o):
    C,R,A=o['C'],o['R'],o['A']
    Cs=(C+C.T)/2
    asym=np.abs(C-C.T).max()/np.abs(C).max()
    ev,V=np.linalg.eigh(R)
    keep=ev>1e-11*ev.max()
    W=V[:,keep]/np.sqrt(ev[keep])
    Cn=W.T@Cs@W
    lam=np.linalg.eigvalsh(Cn)
    An=W.T@A@W     # antisym, |eig|<=1
    # K-form lower-bound denominator: R^{1/2} sqrt(1+An^2) R^{1/2}
    mu2,U=np.linalg.eigh(-An@An)
    mu2=np.clip(mu2,0,1)
    s=np.sqrt(1-mu2)
    # c_K = lam_max( s^{-1/2} Cn s^{-1/2} ) restricted to s>1e-6
    keep2=s>1e-5
    T=U[:,keep2]/np.sqrt(s[keep2])
    lamK=np.linalg.eigvalsh(T.T@Cn@T)
    return dict(c=lam.max(),cmin=lam.min(),rank=keep.sum(),asym=asym,cK=lamK.max(),muMax=np.sqrt(mu2.max()),smin=s.min())
if __name__=="__main__":
    d=float(sys.argv[1]);v=float(sys.argv[2]);h=float(sys.argv[3]);Sig=float(sys.argv[4]);Xi=float(sys.argv[5])
    t0=time.time()
    o=assemble(d,v,h,Sig,Xi)
    a=analyse(o)
    print(f"d={d} v={v} h={h} Sig={Sig} Xi={Xi} N={o['N']} rmin(grid)={o['rmin']:.4f} c={a['c']:.4e} cmin={a['cmin']:.2e} c/exp(-rmin)={a['c']/np.exp(-m*o['rmin']):.4f} c/exp(-d)={a['c']/np.exp(-m*d):.4f} cK={a['cK']:.4e} cK/exp(-d)={a['cK']/np.exp(-m*d):.4f} mu_max={a['muMax']:.4f} asym={a['asym']:.1e} rank={a['rank']} t={time.time()-t0:.1f}s",flush=True)
