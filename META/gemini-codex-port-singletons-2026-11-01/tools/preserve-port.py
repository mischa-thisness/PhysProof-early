#!/usr/bin/env python3
"""Statement-preservation receipt for the Codex RC2 port.

usage: preserve-port.py <worktree> <orig-rev> <out.json> <ported-dump.jsonl> <Module>...

For each module it compares the ported, Lake-built RC2 declarations with
  (a) Codex's ORIGINAL source compiled on the same RC2 toolchain by the probe
      frontend (dump-rc2-original.jsonl: structural type and data-value hashes),
  (b) Codex's own Lean 4.30.0-rc1 build in Codex's task worktree
      (dump-v430-original.jsonl: pretty-printed types),
  (c) for modules that already existed on main, main's RC2 build
      (dump-main-6e341a14-existing.jsonl), reporting main declarations that
      Codex's version dropped or retyped,
and checks the source text against <orig-rev>: declaration headers identical,
the same assert_pure_kernel set, and no new sorry/admit/native_decide/axiom/
opaque/implemented_by tokens.
"""
import hashlib, json, os, re, subprocess, sys

W, rev, out, ported_dump = sys.argv[1:5]
mods = sys.argv[5:]
HERE = os.path.dirname(os.path.abspath(__file__))


def load(f):
    d = {}
    if not os.path.exists(f):
        return d
    for line in open(f):
        if line.strip():
            x = json.loads(line)
            d.setdefault(x['module'], {})[x['name']] = x
    return d


new = load(ported_dump)
orig = load(os.path.join(HERE, 'dump-rc2-original.jsonl'))
v430 = load(os.path.join(HERE, 'dump-v430-original.jsonl'))
main = load(os.path.join(HERE, 'dump-main-6e341a14-existing.jsonl'))
aux = lambda n: re.search(r'\.(eq_\d+|eq_def|match_\d+|proof_\d+|_proof_\d+|_simp_\d+|_unfold|_sunfold|eq_unfold|splitter|congr_simp|_cstage\d+|_closed_\d+)$', n) is not None or '._' in n
ws = lambda s: re.sub(r'\s+', ' ', s).strip()


def strip(t):
    t = re.sub(r'/-.*?-/', '', t, flags=re.S)
    return re.sub(r'--[^\n]*', '', t)


HDR = re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:(?:noncomputable|private|protected|nonrec|partial|unsafe)\s+)*'
                 r'(theorem|lemma|def|abbrev|instance|structure|class|example|inductive|axiom|opaque)\b(.*?)(?=:=|\bwhere\b|\n\s*\|)',
                 re.S | re.M)
TOK = dict(sorry=r'\bsorry\b', admit=r'\badmit\b', native_decide=r'native_decide', axiom=r'^\s*(?:private\s+)?axiom\b',
           opaque=r'^\s*(?:private\s+)?opaque\b', implemented_by=r'implemented_by', skipKernelTC=r'skipKernelTC',
           maxHeartbeats=r'maxHeartbeats')
guards = lambda t: sorted(re.findall(r'^\s*(assert_pure_kernel|assert_no_sorry)\s+(.*\S)', t, re.M))
guard_lines = lambda t: [l for l in t.splitlines() if re.match(r'^\s*(assert_pure_kernel|assert_no_sorry)\b', l)]
prints = lambda t: sorted(re.findall(r'^\s*#print\s+axioms\s+(\S+)', t, re.M))
hdr = lambda t: [ws(a + b) for a, b in HDR.findall(strip(t))]
rep = dict(worktree=W, original_revision=rev, ported_dump=os.path.basename(ported_dump),
           toolchain='leanprover/lean4:v4.36.0-rc2', mathlib='9d581dfff2e41de989072ea63abf3daf69311520', modules={})
allok = True
for m in mods:
    rel = m.replace('.', '/') + '.lean'
    o = subprocess.run(['git', '-C', W, 'show', f'{rev}:{rel}'], capture_output=True, text=True).stdout
    s = open(os.path.join(W, rel)).read()
    N, O, V, M = new.get(m, {}), orig.get(m, {}), v430.get(m, {}), main.get(m, {})
    ho, hs = hdr(o), hdr(s)
    x = dict(
        source_sha256=hashlib.sha256(s.encode()).hexdigest(), original_sha256=hashlib.sha256(o.encode()).hexdigest(),
        source_identical=(o == s),
        declarations=dict(ported=len(N), rc2_original=len(O), v430=len(V), main=len(M)),
        type_hash_changed_vs_rc2_original=sorted(n for n in O if n in N and O[n]['typeHash'] != N[n]['typeHash'] and not aux(n)),
        data_value_changed_vs_rc2_original=sorted(n for n in O if n in N and O[n]['valueHash'] and O[n]['valueHash'] != N[n]['valueHash'] and not aux(n)),
        data_changed_beyond_proofs=sorted(n for n in O if n in N and O[n].get('valueHashNoProofs') and O[n]['valueHashNoProofs'] != N[n].get('valueHashNoProofs') and not O[n].get('valueHasSorry') and not aux(n)),
        data_changed_where_rc2_original_value_had_sorry=sorted(n for n in O if n in N and O[n].get('valueHashNoProofs') and O[n]['valueHashNoProofs'] != N[n].get('valueHashNoProofs') and O[n].get('valueHasSorry') and not aux(n)),
        rc2_original_value_had_sorry=sorted(n for n in O if O[n].get('valueHasSorry')),
        ported_value_has_sorry=sorted(n for n in N if N[n].get('valueHasSorry')),
        rc2_original_had_sorry_type=sorted(n for n in O if O[n]['hasSorryType']),
        missing_vs_rc2_original=sorted(n for n in O if n not in N and not aux(n)),
        added_vs_rc2_original=sorted(n for n in N if n not in O and not aux(n)),
        missing_vs_v430=sorted(n for n in V if n not in N and not aux(n)),
        added_vs_v430=sorted(n for n in N if n not in V and not aux(n)),
        pp_type_differs_vs_v430=sorted(n for n in V if n in N and ws(V[n]['type']) != ws(N[n]['type']) and not aux(n)),
        ported_type_has_sorry=sorted(n for n in N if N[n]['hasSorryType']),
        main_declarations_missing=sorted(n for n in M if n not in N and not aux(n)),
        main_type_hash_changed=sorted(n for n in M if n in N and M[n]['typeHash'] != N[n]['typeHash'] and not aux(n)),
        main_kind_or_value_changed=sorted(f"{n}: {M[n]['kind']} -> {N[n]['kind']}" for n in M if n in N and (M[n]['kind'] != N[n]['kind'] or M[n].get('valueHash') != N[n].get('valueHash')) and not aux(n)),
        main_declarations_added=sorted(n for n in N if M and n not in M and not aux(n)),
        declaration_headers_identical=(ho == hs), declaration_header_count=len(hs),
        header_diffs=[dict(original=a, ported=b) for a, b in zip(ho, hs) if a != b][:20],
        guards=dict(original=len(guards(o)), ported=len(guards(s)), same_set=guards(o) == guards(s),
                    lines_byte_identical=guard_lines(o) == guard_lines(s)),
        print_axioms=dict(original=len(prints(o)), ported=len(prints(s)), same_set=prints(o) == prints(s)),
        tokens={k: [len(re.findall(p, strip(o), re.M)), len(re.findall(p, strip(s), re.M))] for k, p in TOK.items()})
    x['v430_dump_available'] = bool(V)
    x['pp_types_identical_to_v430'] = bool(V) and not x['pp_type_differs_vs_v430'] and not x['missing_vs_v430'] and not x['added_vs_v430']
    ok = (bool(N) and bool(O) and not x['type_hash_changed_vs_rc2_original'] and not x['data_changed_beyond_proofs']
          and not x['data_changed_where_rc2_original_value_had_sorry'] and not x['ported_value_has_sorry']
          and not x['missing_vs_rc2_original'] and not x['added_vs_rc2_original'] and not x['ported_type_has_sorry']
          and (not V or (not x['missing_vs_v430'] and not x['added_vs_v430']))
          and x['declaration_headers_identical'] and x['guards']['same_set'] and x['guards']['lines_byte_identical']
          and x['print_axioms']['same_set']
          and all(v[1] <= v[0] for v in x['tokens'].values()))
    x['preserved'] = ok
    allok &= ok
    rep['modules'][m] = x
rep['all_preserved'] = allok
json.dump(rep, open(out, 'w'), indent=1, ensure_ascii=False)
print(json.dumps({m.split('.')[-1]: v['preserved'] for m, v in rep['modules'].items()} | {'all': allok}))
