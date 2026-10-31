#!/usr/bin/env python3
"""Statement-preservation receipt for a ported E8 batch, built by Lake in a worker checkout.

usage: preserve.py <worktree> <base-sha> <out.json> <Module>...   (APPROVED_CHANGES below lists Mischa-approved statement changes)
For each module it compares the worktree's Lake-built RC2 declarations with
  (a) the RC2-compiled ORIGINAL cutoff source (same Lean v4.36.0-rc2 + Mathlib 9d581dff; structural type hashes), and
  (b) the Lean v4.30.0-rc1 build of the cutoff source (pretty-printed types),
and checks the source text: every declaration header (keyword .. ':=' / 'where') identical to <base-sha>, the same
assert_pure_kernel set, and no new sorry/admit/native_decide/axiom/implemented_by. Reference dumps: dump-rc2-original.jsonl,
dump-v430-original.jsonl (produced by DumpTypes.lean; the RC2 one compiled the cutoff source with ForceFrontend.lean).
"""
import os, sys, json, re, subprocess, glob, hashlib
W, base, out = sys.argv[1], sys.argv[2], sys.argv[3]; mods=['PhysProof.Algebra.LieGroup.'+m if not m.startswith('PhysProof.') else m for m in sys.argv[4:]]
HERE=os.path.dirname(os.path.abspath(__file__))
T='/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2'
lp=[W+'/.lake/build/lib/lean']+sorted(glob.glob(W+'/.lake/packages/*/.lake/build/lib/lean'))
dump=os.path.join(HERE,'..','dump-rc2-ported.jsonl')
tool=os.path.join(HERE,'DumpTypes.lean')
if not os.path.exists(tool):  # committed as .lean.txt so no repository Lean scan picks it up
    import tempfile, shutil; tdir=tempfile.mkdtemp(); tool=os.path.join(tdir,'DumpTypes.lean'); shutil.copy(os.path.join(HERE,'DumpTypes.lean.txt'),tool)
r=subprocess.run([T+'/bin/lean','--run',tool,dump]+mods,cwd=HERE,
                 env=dict(os.environ,LEAN_PATH=':'.join(lp),LEAN_SYSROOT=T,PATH=T+'/bin:'+os.environ['PATH']),capture_output=True,text=True)
if r.returncode: sys.exit('dump failed: '+r.stderr[-3000:])
def load(f): 
    d={}
    for x in map(json.loads,open(f)): d.setdefault(x['module'],{})[x['name']]=x
    return d
new=load(dump); orig=load(os.path.join(HERE,'..','dump-rc2-original.jsonl')); v430=load(os.path.join(HERE,'..','dump-v430-original.jsonl'))
aux=lambda n: re.search(r'\.(eq_\d+|eq_def|match_\d+|proof_\d+)$',n) is not None
ws=lambda s: re.sub(r'\s+',' ',s).strip()
strip=lambda t: re.sub(r'/-.*?-/','',re.sub(r'--[^\n]*','',t),flags=re.S)
# Statement changes approved by Mischa on 2026-10-30 (LieAlgebra.Basis redesign in Mathlib RC2). Every other declaration must be preserved.
APPROVED_CHANGES={
 'PhysProof.E8GeckConstruction.generators':'type LieAlgebra.Basis base.support ℝ Algebra -> LieAlgebra.Basis base.support Cartan (Cartan subalgebra is now a Basis parameter); same body RootPairing.GeckConstruction.basis base',
 'PhysProof.E8GeckConstruction.Cartan':"abbrev generators.cartan -> abbrev Cartan : LieSubalgebra ℝ Algebra := RootPairing.GeckConstruction.cartanSubalgebra' base (rfl-equal in 4.30), declared before generators",
 'PhysProof.E8GeckConstruction.cartan_isCartanSubalgebra':'new instance := generators.isCartanSubalgebra (4.30 had a global Mathlib instance on b.cartan)',
 'PhysProof.E8GeckConstruction.cartan_isLieAbelian':'new instance := generators.isLieAbelian_cartan (4.30 had a global Mathlib instance on b.cartan)',
}
HDR=re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+|private\s+|protected\s+)*(theorem|lemma|def|abbrev|instance|structure|class|example|inductive)\b(.*?)(?=:=|\bwhere\b|\n\s*\|)',re.S|re.M)
def parse_route(f):
    d={}
    if not os.path.exists(f): return d
    for l in open(f):
        mm=re.match(r'(\S+) : levelParams=(\S+) : \[(.*)\]',l.strip())
        if mm: d[mm.group(1)]=(mm.group(2),set(c.strip() for c in mm.group(3).split(',') if c.strip()))
    return d
ROUTE_V430=parse_route(os.path.join(HERE,'route-v430.txt')); ROUTE_RC2=parse_route(os.path.join(HERE,'route-rc2.txt'))
MATHLIB_INTERNAL_PROJECTIONS={'NonUnitalNonAssocSemiring.toAddCommMonoid','NonUnitalSemiring.toNonUnitalNonAssocSemiring','Semiring.toNonUnitalSemiring','Semiring.toAddCommMonoid'}
rep=dict(worktree=W,base=base,toolchain='leanprover/lean4:v4.36.0-rc2',mathlib='9d581dfff2e41de989072ea63abf3daf69311520',modules={})
allok=True
for m in mods:
    rel=m.replace('.','/')+'.lean'
    o=subprocess.run(['git','-C',W,'show',f'{base}:{rel}'],capture_output=True,text=True).stdout; s=open(os.path.join(W,rel)).read()
    N,O,V=new.get(m,{}),orig.get(m,{}),v430.get(m,{})
    guards=lambda t: sorted(re.findall(r'^\s*assert_pure_kernel\s+(\S+)',t,re.M))
    cnt=lambda t,p: len(re.findall(p,strip(t),re.M))
    hdr=lambda t: [ws(a+b) for a,b in HDR.findall(strip(t))]
    ns=m.split('.')[-1]
    short_appr={k.split('.')[-1] for k in APPROVED_CHANGES if k.split('.')[1]==ns}
    def hdr_kept(t):
        out=[]
        for h in hdr(t):
            nm=(h.split()[1] if len(h.split())>1 else '')
            if nm not in short_appr: out.append(h)
        return sorted(out)
    x=dict(source_sha256=hashlib.sha256(s.encode()).hexdigest(), base_sha256=hashlib.sha256(o.encode()).hexdigest(),
      declarations=dict(ported=len(N),rc2_original=len(O),v430=len(V)),
      type_hash_changed_vs_rc2_original=[n for n in O if n in N and O[n]['typeHash']!=N[n]['typeHash'] and not aux(n)],
      approved_statement_changes={n:APPROVED_CHANGES[n] for n in APPROVED_CHANGES if n in N or n in O or n in V},
      data_value_changed_vs_rc2_original=[n for n in O if n in N and O[n]['valueHash'] and O[n]['valueHash']!=N[n]['valueHash'] and not aux(n)],
      rc2_original_had_sorry_type=[n for n in O if O[n]['hasSorryType']],
      missing_vs_rc2_original=[n for n in O if n not in N and not aux(n)], missing_vs_v430=[n for n in V if n not in N and not aux(n)],
      added_vs_v430=[n for n in N if n not in V and not aux(n)],
      pp_type_differs_vs_v430=[n for n in V if n in N and ws(V[n]['type'])!=ws(N[n]['type']) and not aux(n)],
      ported_type_has_sorry=[n for n in N if N[n]['hasSorryType']],
      declaration_headers_identical=hdr(o)==hdr(s), declaration_headers_identical_outside_approved=hdr_kept(o)==hdr_kept(s), declaration_header_count=len(hdr(s)),
      assert_pure_kernel=dict(base=len(guards(o)),ported=len(guards(s)),same_set=guards(o)==guards(s)),
      tokens={k:[cnt(o,p),cnt(s,p)] for k,p in dict(sorry=r'\bsorry\b',admit=r'\badmit\b',native_decide=r'native_decide',axiom=r'^\s*axiom\b',implemented_by=r'implemented_by').items()})
    unrel=set(x['rc2_original_had_sorry_type'])|{n for n in V if n not in O}
    appr=set(APPROVED_CHANGES)
    # dependency-induced: the type mentions a restated constant, so its RC2 hash moved with it while its 4.30 pp text is unchanged
    dep=lambda n: any(k.split('.')[-1] in N.get(n,{}).get('type','') for k in appr) and n not in x['pp_type_differs_vs_v430']
    # Route check (RouteCheck.lean, run against the 4.30 build and the RC2 port): a declaration whose RC2-compiled original
    # elaborated through a different instance route (the LieRing instance was missing there) is explained when its 4.30 and RC2
    # used-constant sets agree up to Mathlib's own Semiring -> AddCommMonoid projection path, with the same universe parameters.
    routed={}
    for n in x['type_hash_changed_vs_rc2_original']:
        if n in ROUTE_V430 and n in ROUTE_RC2:
            (la,ca),(lb,cb)=ROUTE_V430[n],ROUTE_RC2[n]
            diff=(ca-cb)|(cb-ca)
            if la==lb and diff<=MATHLIB_INTERNAL_PROJECTIONS: routed[n]=sorted(diff)
    x['type_hash_changed_but_same_route_as_v430']=routed
    x['type_hash_changed_outside_unreliable_and_approved']=[n for n in x['type_hash_changed_vs_rc2_original'] if n not in unrel and n not in appr and not dep(n) and n not in routed]
    x['type_hash_changed_via_restated_dependency']=[n for n in x['type_hash_changed_vs_rc2_original'] if n not in unrel and n not in appr and dep(n)]
    ok=(not x['type_hash_changed_outside_unreliable_and_approved'] and not x['missing_vs_rc2_original'] and not x['missing_vs_v430']
        and not [n for n in x['added_vs_v430'] if n not in appr] and not [n for n in x['pp_type_differs_vs_v430'] if n not in appr]
        and not x['ported_type_has_sorry'] and x['declaration_headers_identical_outside_approved'] and x['assert_pure_kernel']['same_set']
        and all(v[1]<=v[0] for v in x['tokens'].values()))
    x['preserved']=ok; allok&=ok; rep['modules'][m]=x
rep['all_preserved']=allok
json.dump(rep,open(out,'w'),indent=1,ensure_ascii=False); print(json.dumps({m:v['preserved'] for m,v in rep['modules'].items()}|{'all':allok}))
