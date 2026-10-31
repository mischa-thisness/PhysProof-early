#!/usr/bin/env python3
"""Statement- and definition-preservation receipt for E8 batch 3 (adapted from batch 2's tools/preserve.py), built by Lake in a worker checkout.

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
def strip(t):
    """Remove Lean comments: nested /- ... -/ blocks (docstrings included) and -- line comments, skipping string literals."""
    out=[]; i=0; depth=0; n=len(t)
    while i<n:
        if depth==0 and t[i]=='"':
            j=i+1
            while j<n and t[j]!='"': j+=2 if t[j]=='\\' else 1
            out.append(t[i:j+1]); i=j+1; continue
        if t.startswith('/-',i): depth+=1; i+=2; continue
        if depth>0 and t.startswith('-/',i): depth-=1; i+=2; continue
        if depth>0: out.append('\n' if t[i]=='\n' else ''); i+=1; continue
        if t.startswith('--',i):
            j=t.find('\n',i); i=n if j<0 else j; continue
        out.append(t[i]); i+=1
    return ''.join(out)
# Batch 3 has NO approved statement changes. The four batch-2 restatements (Mischa-approved 2026-10-30, LieAlgebra.Basis
# redesign) live upstream in E8GeckConstruction; a batch-3 declaration whose type mentions them may move its RC2 hash while
# its 4.30 pretty-printed text stays identical ("via_restated_dependency").
APPROVED_CHANGES={}
UPSTREAM_RESTATED={
 'PhysProof.E8GeckConstruction.generators','PhysProof.E8GeckConstruction.Cartan',
 'PhysProof.E8GeckConstruction.cartan_isCartanSubalgebra','PhysProof.E8GeckConstruction.cartan_isLieAbelian'}
# Definition bodies whose TEXT had to change although their type did not. Flagged for Mischa's review (2026-10-30); the value
# sameness evidence is sameness/ (rfl in 4.30 and in RC2 against one expression).
REVIEW_FLAGGED_RESPELLINGS={
 'PhysProof.E8GeckCompactLocalSlice.projectKernel':"Submodule.IsCompl.projection isCompl_kernel_complement -> Submodule.projection kernel complement isCompl_kernel_complement (4.30 implicit {p q} became explicit in RC2; the deprecated alias keeps them explicit)",
 'PhysProof.E8GeckCompactLocalSlice.projectComplement':"Submodule.IsCompl.projection isCompl_kernel_complement.symm -> Submodule.projection complement kernel isCompl_kernel_complement.symm (same cause)",
}
# The exact text substitution each flagged body may undergo: base chunk with OLD replaced by NEW must equal the ported chunk
# (whitespace-normalized, comments stripped). A different respelling, e.g. one with the roles swapped, fails here.
FLAGGED_SUBSTITUTION={
 'PhysProof.E8GeckCompactLocalSlice.projectKernel':('Submodule.IsCompl.projection isCompl_kernel_complement)','Submodule.projection kernel complement isCompl_kernel_complement)'),
 'PhysProof.E8GeckCompactLocalSlice.projectComplement':('Submodule.IsCompl.projection isCompl_kernel_complement.symm)','Submodule.projection complement kernel isCompl_kernel_complement.symm)'),
}
# Definitions whose body text changed only inside a Prop-valued proof field; the named data line must be byte-identical in base and port.
PROOF_FIELD_ONLY={
 'PhysProof.E8GeckCompactSimplicity.idealProjection':'toLinearMap := (ideal_complement I).projection',
}
# The only new top-level commands a port may add (restoring the 4.30 global instance locally, at its 4.30 priority).
ALLOWED_NEW_TOPLEVEL={'attribute [local instance 100] LieRing.ofAssociativeRing'}
HDR=re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+|private\s+|protected\s+)*(theorem|lemma|def|abbrev|instance|structure|class|example|inductive)\b(.*?)(?=:=|\bwhere\b|\n\s*\|)',re.S|re.M)
# Route judgement comes from route-receipt.json (tools/route_compare.py over route/route-{v430,rc2-ported}.jsonl): a declaration
# whose core constants match 4.30 up to the named RC2 causes there is "same route as 4.30".
ROUTE=json.load(open(os.path.join(HERE,'..','route-receipt.json')))
ROUTE_UNEXPLAINED=set(ROUTE['unexplained'])|set(ROUTE['names_only_v430'])|set(ROUTE['names_only_rc2'])|set(ROUTE['level_params_or_prop_changed'])
# A name can only be route-judged if both route dumps contain it (private declarations included).
ROUTE_NAMES=set.intersection(*[{json.loads(l)['name'] for l in open(os.path.join(HERE,'..','route',f)) if l.strip()} for f in ('route-v430.jsonl','route-rc2-ported.jsonl')])
# The reference-compile receipt (tools/reference_check.py): per module, every type hash and every proof-erased data hash
# of the port equals the unchanged base source compiled in the port's own RC2 context, and no declaration uses sorry or
# a non-standard axiom. Statement and value preservation are gated on it.
REFERENCE=json.load(open(os.path.join(HERE,'..','reference-receipt.json')))
rep=dict(route_receipt_ok=ROUTE['ok'],reference_receipt_all_ok=REFERENCE['all_ok'],approved_statement_changes=APPROVED_CHANGES,upstream_restated=sorted(UPSTREAM_RESTATED),review_flagged_respellings=REVIEW_FLAGGED_RESPELLINGS,flagged_substitution=FLAGGED_SUBSTITUTION,proof_field_only=PROOF_FIELD_ONLY,allowed_new_toplevel=sorted(ALLOWED_NEW_TOPLEVEL),worktree=W,base=base,toolchain='leanprover/lean4:v4.36.0-rc2',mathlib='9d581dfff2e41de989072ea63abf3daf69311520',modules={})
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
      tokens={k:[cnt(o,p),cnt(s,p)] for k,p in dict(sorry=r'\bsorry\b',sorryAx=r'\bsorryAx\b',admit=r'\badmit\b',stop=r'(?<![\w.])stop\b',native=r'\bnative',ofReduceBool=r'ofReduceBool',trustCompiler=r'trustCompiler',axiom=r'\baxiom\b',exit=r'#exit',implemented_by=r'implemented_by',extern=r'@\[extern').items()})
    unrel=set(x['rc2_original_had_sorry_type'])|{n for n in V if n not in O}
    appr=set(APPROVED_CHANGES)
    # dependency-induced: the type mentions a restated constant, so its RC2 hash moved with it while its 4.30 pp text is unchanged
    dep=lambda n: any(re.search(r'\b'+re.escape(k.split('.')[-1])+r'\b',N.get(n,{}).get('type','')) for k in UPSTREAM_RESTATED) and n not in x['pp_type_differs_vs_v430']
    # Route check: a declaration whose RC2-compiled original elaborated through a different instance route (that original was
    # compiled against unported upstream modules, where the LieRing instance was missing) is explained when its pretty-printed
    # type equals 4.30 and route-receipt.json finds its core constants equal to 4.30 up to the named RC2 causes.
    routed={n:sorted(ROUTE['explained'].get(n,{}).get('type',{})) or ['type-side core constants identical to 4.30'] for n in x['type_hash_changed_vs_rc2_original']
            if ROUTE['ok'] and n in ROUTE_NAMES and n not in ROUTE_UNEXPLAINED and n not in x['pp_type_differs_vs_v430']}
    x['type_hash_changed_but_same_route_as_v430']=routed
    x['type_hash_changed_outside_unreliable_and_approved']=[n for n in x['type_hash_changed_vs_rc2_original'] if n not in unrel and n not in appr and not dep(n) and n not in routed]
    x['type_hash_changed_via_restated_dependency']=[n for n in x['type_hash_changed_vs_rc2_original'] if n not in unrel and n not in appr and dep(n)]
    # Definition-body text check (types are covered above; this catches a changed VALUE under an unchanged header).
    DECL=re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+|private\s+|protected\s+)*(theorem|lemma|def|abbrev|instance|structure|class|example|inductive)\b\s*(.*)$')
    def chunks(t):
        # A chunk runs from a zero-indent declaration line to the next zero-indent line; every other
        # zero-indent line is a top-level command (attribute, open, local instance, assert_pure_kernel, ...).
        out={}; tops=[]; cur=None
        for l in strip(t).split('\n'):
            if l and not l[0].isspace():
                dm=DECL.match(l)
                if dm:
                    kind,rest=dm.group(1),dm.group(2).split()
                    named=rest and not rest[0].startswith((':','[','(','{'))
                    cur=(kind,rest[0] if named else '<anon>'+ws(dm.group(2))); out[cur]=[l]
                else:
                    cur=None; tops.append(ws(l))
            elif cur is not None: out[cur].append(l)
        return {k:ws('\n'.join(v)) for k,v in out.items()}, tops
    cb,tb=chunks(o); cs,ts=chunks(s)
    defkinds={'def','abbrev','instance','structure','class','inductive'}
    x['definition_bodies_changed']=sorted(f'{ns}.{k[1]}' for k in cs if k[0] in defkinds and k in cb and cb[k]!=cs[k])
    x['declarations_added_or_removed_in_source']=sorted({f'{k[0]} {k[1]}' for k in set(cs)^set(cb)})
    full=lambda n: 'PhysProof.'+n
    kmap={f'{ns}.{k[1]}':k for k in cs}
    def flagged_exact(n):
        o_,n_=FLAGGED_SUBSTITUTION[full(n)]; k=kmap[n]
        return cb[k].count(o_)==1 and cb[k].replace(o_,n_)==cs[k]
    x['review_flagged_respellings']={full(n):dict(note=REVIEW_FLAGGED_RESPELLINGS[full(n)],exact_substitution=flagged_exact(n)) for n in x['definition_bodies_changed'] if full(n) in REVIEW_FLAGGED_RESPELLINGS}
    pf={}
    for n in x['definition_bodies_changed']:
        if full(n) in PROOF_FIELD_ONLY:
            line=PROOF_FIELD_ONLY[full(n)]; k=kmap[n]
            head=lambda t: t.split("map_lie' :=")[0]
            pf[full(n)]=dict(data_line=line, in_base=line in cb[k], in_port=line in cs[k],
                             chunk_identical_before_map_lie=("map_lie' :=" in cb[k] and "map_lie' :=" in cs[k] and head(cb[k])==head(cs[k])))
    x['proof_field_only_changes']=pf
    x['definition_bodies_changed_unexplained']=[n for n in x['definition_bodies_changed'] if not (full(n) in x['review_flagged_respellings'] and x['review_flagged_respellings'][full(n)]['exact_substitution']) and not (full(n) in pf and pf[full(n)]['in_base'] and pf[full(n)]['in_port'] and pf[full(n)]['chunk_identical_before_map_lie'])]
    import collections
    newtop=collections.Counter(ts)-collections.Counter(tb); gonetop=collections.Counter(tb)-collections.Counter(ts)
    x['toplevel_commands_added']=sorted(newtop.elements()); x['toplevel_commands_removed']=sorted(gonetop.elements())
    body_ok=(not x['definition_bodies_changed_unexplained'] and not x['declarations_added_or_removed_in_source']
             and set(x['toplevel_commands_added'])<=ALLOWED_NEW_TOPLEVEL and not x['toplevel_commands_removed'])
    x['definition_bodies_ok']=body_ok
    x['pp_type_differs_vs_v430_but_identical_to_rc2_original']=[n for n in x['pp_type_differs_vs_v430'] if n in O and n in N and not O[n]['hasSorryType'] and O[n]['typeHash']==N[n]['typeHash']]
    pp_bad=[n for n in x['pp_type_differs_vs_v430'] if n not in appr and n not in x['pp_type_differs_vs_v430_but_identical_to_rc2_original']]
    ok=(not x['type_hash_changed_outside_unreliable_and_approved'] and not x['missing_vs_rc2_original'] and not x['missing_vs_v430']
        and not [n for n in x['added_vs_v430'] if n not in appr] and not pp_bad
        and not x['ported_type_has_sorry'] and x['declaration_headers_identical_outside_approved'] and x['assert_pure_kernel']['same_set']
        and all(v[1]<=v[0] for v in x['tokens'].values()) and body_ok and REFERENCE['modules'][ns]['ok'])
    x['reference_compile_ok']=REFERENCE['modules'][ns]['ok']
    x['preserved']=ok; allok&=ok; rep['modules'][m]=x
rep['all_preserved']=allok
json.dump(rep,open(out,'w'),indent=1,ensure_ascii=False); print(json.dumps({m:v['preserved'] for m,v in rep['modules'].items()}|{'all':allok}))
