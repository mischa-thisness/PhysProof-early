#!/usr/bin/env python3
"""Statement-preservation receipt for a ported E8 batch, built by Lake in a worker checkout.

usage: preserve.py <worktree> <base-sha> <out.json> <Module>...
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
HDR=re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+|private\s+|protected\s+)*(theorem|lemma|def|abbrev|instance|structure|class|example|inductive)\b(.*?)(?=:=|\bwhere\b|\n\s*\|)',re.S|re.M)
rep=dict(worktree=W,base=base,toolchain='leanprover/lean4:v4.36.0-rc2',mathlib='9d581dfff2e41de989072ea63abf3daf69311520',modules={})
allok=True
for m in mods:
    rel=m.replace('.','/')+'.lean'
    o=subprocess.run(['git','-C',W,'show',f'{base}:{rel}'],capture_output=True,text=True).stdout; s=open(os.path.join(W,rel)).read()
    N,O,V=new.get(m,{}),orig.get(m,{}),v430.get(m,{})
    guards=lambda t: sorted(re.findall(r'^\s*assert_pure_kernel\s+(\S+)',t,re.M))
    cnt=lambda t,p: len(re.findall(p,strip(t),re.M))
    hdr=lambda t: [ws(a+b) for a,b in HDR.findall(strip(t))]
    x=dict(source_sha256=hashlib.sha256(s.encode()).hexdigest(), base_sha256=hashlib.sha256(o.encode()).hexdigest(),
      declarations=dict(ported=len(N),rc2_original=len(O),v430=len(V)),
      type_hash_changed_vs_rc2_original=[n for n in O if n in N and O[n]['typeHash']!=N[n]['typeHash'] and not aux(n)],
      data_value_changed_vs_rc2_original=[n for n in O if n in N and O[n]['valueHash'] and O[n]['valueHash']!=N[n]['valueHash'] and not aux(n)],
      rc2_original_had_sorry_type=[n for n in O if O[n]['hasSorryType']],
      missing_vs_rc2_original=[n for n in O if n not in N and not aux(n)], missing_vs_v430=[n for n in V if n not in N and not aux(n)],
      added_vs_v430=[n for n in N if n not in V and not aux(n)],
      pp_type_differs_vs_v430=[n for n in V if n in N and ws(V[n]['type'])!=ws(N[n]['type']) and not aux(n)],
      ported_type_has_sorry=[n for n in N if N[n]['hasSorryType']],
      declaration_headers_identical=hdr(o)==hdr(s), declaration_header_count=len(hdr(s)),
      assert_pure_kernel=dict(base=len(guards(o)),ported=len(guards(s)),same_set=guards(o)==guards(s)),
      tokens={k:[cnt(o,p),cnt(s,p)] for k,p in dict(sorry=r'\bsorry\b',admit=r'\badmit\b',native_decide=r'native_decide',axiom=r'^\s*axiom\b',implemented_by=r'implemented_by').items()})
    ok=(not x['type_hash_changed_vs_rc2_original'] and not x['missing_vs_rc2_original'] and not x['missing_vs_v430'] and not x['added_vs_v430']
        and not x['pp_type_differs_vs_v430'] and not x['ported_type_has_sorry'] and x['declaration_headers_identical'] and x['assert_pure_kernel']['same_set']
        and all(v[1]<=v[0] for v in x['tokens'].values()))
    x['preserved']=ok; allok&=ok; rep['modules'][m]=x
rep['all_preserved']=allok
json.dump(rep,open(out,'w'),indent=1,ensure_ascii=False); print(json.dumps({m:v['preserved'] for m,v in rep['modules'].items()}|{'all':allok}))
