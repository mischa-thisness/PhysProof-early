import argparse,importlib.util,pathlib,hashlib,json,math,sys
sys.dont_write_bytecode=True
import numpy as np
from scipy.optimize import minimize_scalar
parser=argparse.ArgumentParser();parser.add_argument('--source',type=pathlib.Path,default=pathlib.Path(__file__).resolve().parents[1]/'theophyseval-gpt6-2026-10-17'/'local_calculations.py');root=parser.parse_args().source
spec=importlib.util.spec_from_file_location('root_calc',root);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
def literal(u,v,phi=0):
 P=np.exp(2j*np.pi*u);Q=np.exp(2j*np.pi*v);h=-.73;t=.19;d=1;a=np.exp(1j*phi)
 return np.array([[0,h*a,t*P*Q,d*Q,t*Q,h/a],[h/a,0,h*a,t*Q,d/P,t/P],[t/P/Q,h/a,0,h*a,t/P,d/P/Q],[d/Q,t/Q,h/a,0,h*a,t/P/Q],[t/Q,d*P,t*P,h/a,0,h*a],[h*a,t*P,d*P*Q,t*P*Q,h/a,0]],complex)
rng=np.random.default_rng(87123);err=max(np.max(abs(literal(u,v,f)-m.hamiltonian(u,v,f))) for u,v,f in rng.random((100,3)))
a=np.arccos(-144995789/709956025)/(2*np.pi);E=19/73
nodes=[(0,a),(0,1-a),(a,0),(a,1-a),(1-a,0),(1-a,a)]
checks=[]
for u,v in nodes:
 w=np.linalg.eigvalsh(literal(u,v)); vec=[]; sep=[]
 for t in np.linspace(0,2*np.pi,1025)[:-1]:
  e,V=np.linalg.eigh(literal(u+.0015*np.cos(t),v+.0015*np.sin(t)));vec.append(V[:,2]);sep.append(min(e[2]-e[1],e[3]-e[2]))
 ovs=np.array([np.vdot(vec[i],vec[(i+1)%len(vec)]) for i in range(len(vec))]);phase=np.angle(np.exp(1j*np.angle(ovs).sum()))%(2*np.pi)
 checks.append({'uv':[u,v],'evals':w.tolist(),'E_residual':float(max(abs(w[2:4]-E))),'loop_minimum_band3_separation':min(sep),'loop_minimum_overlap':float(min(abs(ovs))),'berry_phase':float(phase)})
# Independently optimize symmetry line rather than root's differential evolution.
g=lambda t:np.linalg.eigvalsh(literal(t,0,.15))
opts=[minimize_scalar(f,bounds=(.2,.35),method='bounded',options={'xatol':1e-14}) for f in [lambda t:g(t)[3]-g(t)[2],lambda t:g(t)[3],lambda t:-g(t)[2]]]
print(json.dumps({'source_sha':hashlib.sha256(root.read_bytes()).hexdigest(),'literal_matrix_max_error':float(err),'a':float(a),'node_checks':checks,'symmetry_line_optima':[{'location':float(o.x),'value':float(o.fun)} for o in opts],'indirect_gap':float(opts[1].fun+opts[2].fun)},indent=2),flush=True)
# Independent Kubo formula with analytical derivatives. Prompt forward-overlap convention => +2 Im.
def row_h_du_dv(u,vs,phi):
 n=len(vs);H=np.zeros((n,6,6),complex);du=H.copy();dv=H.copy();p=np.exp(2j*np.pi*u);q=np.exp(2j*np.pi*vs)
 for a,b in [(0,1),(1,2),(2,3),(3,4),(4,5),(5,0)]:
  z=-.73*np.exp(1j*phi);H[:,a,b]=z;H[:,b,a]=z.conjugate()
 for a,b,c,x,y in [(0,2,.19,1,1),(0,3,1,0,1),(0,4,.19,0,1),(1,3,.19,0,1),(1,4,1,-1,0),(1,5,.19,-1,0),(2,4,.19,-1,0),(2,5,1,-1,-1),(3,5,.19,-1,-1)]:
  z=c*p**x*q**y;H[:,a,b]=z;H[:,b,a]=z.conj();du[:,a,b]=2j*np.pi*x*z;du[:,b,a]=du[:,a,b].conj();dv[:,a,b]=2j*np.pi*y*z;dv[:,b,a]=dv[:,a,b].conj()
 return H,du,dv
for n in [201,401,801]:
 total=0
 for i in range(n):
  H,du,dv=row_h_du_dv((i+.5)/n,(np.arange(n)+.5)/n,.15);es,V=np.linalg.eigh(H);A=V.conj().transpose(0,2,1)@du@V;B=V.conj().transpose(0,2,1)@dv@V
  total+=(2*np.imag(A[:,:3,3:]*B[:,3:,:3].transpose(0,2,1))/(es[:,:3,None]-es[:,None,3:])**2).sum()
 print('Kubo Chern',n,total/(n*n*2*np.pi),flush=True)
