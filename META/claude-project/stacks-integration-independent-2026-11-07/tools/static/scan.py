"""Static text scan of the Stacks clone (reads files as data; never runs Lean)."""
import os, re, sys, json, hashlib
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lexmask import mask

MODS = r'(?:(?:private|protected|public|noncomputable|unsafe|partial|nonrec|meta|scoped|local)\s+)*'
ATTRBLK = r'(?:@\[(?:[^\[\]"]|"(?:[^"\\]|\\.)*"|\[[^\]]*\])*\]\s*)*'
DECL_RE = re.compile(r'^[ \t]*' + ATTRBLK + MODS +
    r'(theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example|irreducible_def)\b[ \t]*(\S*)', re.M)
CMD_RE = re.compile(r'^[ \t]*(?:@\[[^\]\n]*\]\s*)?(?:(?:noncomputable|public|meta|private)\s+)*(namespace|section|end|mutual)\b[ \t]*([^\s]*)', re.M)
AFTER_ATTR_RE = re.compile(r'\s*' + ATTRBLK + MODS +
    r'(theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example|irreducible_def)\b[ \t]*(\S*)')

TRUST = {
 'sorry': r'\bsorry\b', 'admit': r'\badmit\b', 'sorryAx': r'\bsorryAx\b',
 'native_decide': r'\bnative_decide\b', 'decide_native': r'\bdecide\s*\+native\b|\bnative\s*:=\s*true\b',
 'decide_kernel': r'\bdecide\s*\+kernel\b|\bkernel\s*:=\s*true\b', 'bv_decide': r'\bbv_decide\b',
 'axiom_word': r'\baxiom\b', 'implemented_by': r'\bimplemented_by\b', 'extern': r'\bextern\b',
 'unsafe': r'\bunsafe\w*', 'opaque': r'\bopaque\b', 'set_option_debug': r'\bset_option\s+debug\.',
 'skipKernelTC': r'skipKernelTC', 'reduceBool': r'\b(?:Lean\.)?(?:ofReduceBool|reduceBool|ofReduceNat|trustCompiler)\b',
 'maxHeartbeats0': r'\bset_option\s+(?:\w+\.)*maxHeartbeats\s+0\b', 'csimp': r'\bcsimp\b',
 'hash_exit': r'^[ \t]*#exit\b', 'hash_eval': r'^[ \t]*#eval\b', 'run_cmd': r'^[ \t]*run_(?:cmd|elab|meta|tac)\b',
 'addDeclRaw': r'\b(?:addDeclWithoutChecking|addDeclCore|unsafeCast|ofExceptKernelException|Kernel\.Environment|replayConsts)\b',
 'allowUnsafeReducibility': r'allowUnsafeReducibility', 'modifyEnv': r'\b(?:modifyEnv|setEnv)\b',
 'Lean_import': r'^[ \t]*(?:public\s+)?(?:meta\s+)?import\s+Lean\b', 'meta_import': r'^[ \t]*(?:public\s+)?meta\s+import\b',
 'debug_any': r'\bdebug\.\w+',
}
TRUST = {k: re.compile(v, re.M) for k, v in TRUST.items()}
META_RE = re.compile(r'^[ \t]*(?:@\[[^\]\n]*\]\s*)?(?:(?:scoped|local|private|public|meta|protected)\s+)*'
    r'(elab_rules|elab|macro_rules|macro|syntax|declare_syntax_cat|initialize|builtin_initialize|simproc|dsimproc|'
    r'notation3|notation|infixl|infixr|infix|prefix|postfix|register_option|register_simp_attr|declare_aesop_rule_sets|meta\s+def|meta\s+section)\b', re.M)
SETOPT_RE = re.compile(r'\bset_option\s+([\w.]+)\s+(\S+)')
TACUSE = {k: re.compile(v) for k, v in {
 'kernel_apply': r'(?<![\w.])kernel_apply\b', 'kernel_have': r'(?<![\w.])kernel_have\b', 'kernel_congr': r'(?<![\w.])kernel_congr\b',
 'heq_congr': r'(?<![\w.])heq_congr\b(?!_)', 'heq_congr_full': r'(?<![\w.])heq_congr_full\b', 'heq_split_map_comp': r'(?<![\w.])heq_split_map_comp\b',
 'unfold_arg%': r'(?<![\w.])unfold_arg%', 'arg_of%': r'(?<![\w.])arg_of%', 'pull_app%': r'(?<![\w.])pull_app%', 'pull_app_until%': r'(?<![\w.])pull_app_until%',
 'stacks_tags_cmd': r'#stacks_tags', 'ega_sga_tags_cmd': r'#ega_sga_tags'}.items()}
PROSE = {k: re.compile(v, re.I) for k, v in {
 'conditional': r'\bconditional(?:ly)?\b', 'unconditional': r'\bunconditional(?:ly)?\b',
 'defer': r'\bdefer\w*', 'special_case': r'\bspecial[- ]cases?\b', 'weaker': r'\bweak(?:er|ening|ened|en|ens)\b',
 'restriction_of_generality': r'\brestrict\w* (?:of|in) generality\b|\bless general\b|\bnot in (?:its|the|full) generality\b|\bin less generality\b',
 'case_restriction': r'\b(?:noetherian|affine|finite[- ]type|field|reduced|separated|quasi-compact|smooth|local|projective|finite|characteristic[- ]zero|algebraically closed)\s+case\b',
 'untagged': r'\buntagged\b|\bnot tagged\b|\bno declaration (?:in this (?:file|module) )?carries\b|\bcarr(?:y|ies) no `?@\[stacks|\bis not tagged\b|\bare not tagged\b|\bwithout (?:a|the|any) `?@\[stacks|\bdoes not carry (?:a|the|any) `?@\[stacks|\bnot carry `?@\[stacks',
 'named_hypothesis': r'\bnamed hypothes[ie]s\b|\bas a hypothesis\b|\btaken as hypothes[ie]s\b',
 'not_in_library': r'\bnot (?:yet )?in this library\b|\bnot (?:yet )?formali[sz]ed\b|\bnot (?:yet )?proved\b|\bremains? open\b',
 'stronger_hyp': r'\bextra hypothes[ie]s\b|\badditional hypothes[ie]s\b|\bhypothesis the tag does not have\b|\bstronger hypothes[ie]s\b',
}.items()}

def find_bracket_end(s, i):
    # s[i] == '['; return index after matching ']' (string-aware)
    depth = 0; n = len(s); j = i
    while j < n:
        c = s[j]
        if c == '"':
            j += 1
            while j < n and s[j] != '"':
                j += 2 if s[j] == '\\' else 1
        elif c == '[': depth += 1
        elif c == ']':
            depth -= 1
            if depth == 0: return j + 1
        j += 1
    return n

def split_top(s):
    out, cur, depth, j, n = [], [], 0, 0, len(s)
    while j < n:
        c = s[j]
        if c == '"':
            k = j + 1
            while k < n and s[k] != '"':
                k += 2 if s[k] == '\\' else 1
            cur.append(s[j:k+1]); j = k + 1; continue
        if c in '([{': depth += 1
        elif c in ')]}': depth -= 1
        if c == ',' and depth == 0:
            out.append(''.join(cur)); cur = []
        else: cur.append(c)
        j += 1
    out.append(''.join(cur)); return out

TAGENTRY = re.compile(r'^\s*(?:(?:scoped|local)\s+)?(stacks_fixed|stacks|kerodon)\s+([0-9A-Za-z]+)\s*(?:"((?:[^"\\]|\\.)*)")?\s*$', re.S)
REFENTRY = re.compile(r'^\s*(?:(?:scoped|local)\s+)?(ega|sga)\s+"((?:[^"\\]|\\.)*)"\s*(?:"((?:[^"\\]|\\.)*)")?\s*$', re.S)
LOOSE = re.compile(r'^\s*(?:(?:scoped|local)\s+)?(stacks_fixed|stacks|kerodon|ega|sga)\b')
ADDSTACKS = re.compile(r'^[ \t]*add_to_stacks\s+([0-9A-Za-z]+)(?:\s+"((?:[^"\\]|\\.)*)")?\s+([^\s]+)', re.M | re.S)
ADDREF = re.compile(r'^[ \t]*add_to_(ega|sga)\s+"((?:[^"\\]|\\.)*)"(?:\s+"((?:[^"\\]|\\.)*)")?\s+([^\s]+)', re.M | re.S)
ADDLOOSE = re.compile(r'\badd_to_(?:stacks|ega|sga)\b')
ATTRCMD = re.compile(r'^[ \t]*(?:(?:scoped|local)\s+)?attribute\s*\[', re.M)

def lineno(starts, pos):
    import bisect
    return bisect.bisect_right(starts, pos)

def scan(args):
    root, rel = args
    path = os.path.join(root, rel)
    with open(path, encoding='utf-8', errors='replace') as fh:
        text = fh.read()
    ws, co, cm = mask(text)
    starts = [0] + [m.end() for m in re.finditer('\n', text)]
    ln = lambda p: lineno(starts, p)
    rec = {'p': rel, 'L': text.count('\n') + (0 if text.endswith('\n') or not text else 1), 'B': len(text.encode('utf-8'))}
    # first non-comment, non-blank line
    first = ''
    for line in co.split('\n'):
        if line.strip(): first = line.strip(); break
    rec['first'] = first[:60]
    # namespace events and declarations
    events = []
    for m in CMD_RE.finditer(co): events.append((m.start(), 'cmd', m.group(1), m.group(2)))
    for m in DECL_RE.finditer(co): events.append((m.start(1), 'decl', m.group(1), m.group(2)))
    events.sort()
    stack = []  # list of (kind, [components])
    decls = {}; names = []; newdefs = []
    for pos, typ, kw, arg in events:
        if typ == 'cmd':
            if kw == 'namespace': stack.append(('ns', arg.split('.') if arg else []))
            elif kw == 'section': stack.append(('sec', []))
            elif kw == 'mutual': stack.append(('mut', []))
            elif kw == 'end':
                if stack: stack.pop()
        else:
            name = arg
            if kw == 'class' and name in ('inductive', 'abbrev'):
                kw = 'class ' + name
                m2 = re.match(r'\S+\s+(\S*)', co[pos + len("class") + 1:pos + 400])
                name = m2.group(1) if m2 else ''
            name = re.split(r'[\s:({\[⦃]', name)[0] if name else ''
            decls[kw] = decls.get(kw, 0) + 1
            if name and not name.startswith('(') and kw not in ('example',):
                if name.startswith('_root_.'): full = name[len('_root_.'):]
                else: full = '.'.join([c for k, cs in stack for c in cs] + [name])
                names.append(full)
                if kw in ('def', 'abbrev', 'structure', 'class', 'class inductive', 'class abbrev', 'inductive', 'irreducible_def', 'opaque'):
                    newdefs.append([kw, full, ln(pos)])
    rec['decls'] = decls; rec['names'] = names; rec['newdefs'] = newdefs
    # tags
    tags = []; loose = 0
    for m in re.finditer(r'@\[', ws):
        b = m.start() + 1; e = find_bracket_end(ws, b)
        body = ws[b+1:e-1]
        if not re.search(r'\b(?:stacks_fixed|stacks|kerodon|ega|sga)\b', body): continue
        am = AFTER_ATTR_RE.match(ws, e)
        dk, dn = (am.group(1), re.split(r'[\s:({\[⦃]', am.group(2))[0]) if am else ('?', '?')
        for ent in split_top(body):
            t = TAGENTRY.match(ent); r = REFENTRY.match(ent)
            if t: tags.append([t.group(1), t.group(2), t.group(3), ln(m.start()), dk, dn, 'at'])
            elif r: tags.append([r.group(1), r.group(2), r.group(3), ln(m.start()), dk, dn, 'at'])
            elif LOOSE.match(ent): loose += 1; tags.append(['?LOOSE', ent.strip()[:80], None, ln(m.start()), dk, dn, 'at'])
    for m in ATTRCMD.finditer(ws):
        b = m.end() - 1; e = find_bracket_end(ws, b); body = ws[b+1:e-1]
        if not re.search(r'\b(?:stacks_fixed|stacks|kerodon|ega|sga)\b', body): continue
        tgt = ws[e:ws.find('\n', e) if ws.find('\n', e) >= 0 else len(ws)].split()
        for ent in split_top(body):
            t = TAGENTRY.match(ent); r = REFENTRY.match(ent)
            if t: tags.append([t.group(1), t.group(2), t.group(3), ln(m.start()), 'attribute', ' '.join(tgt)[:120], 'cmd'])
            elif r: tags.append([r.group(1), r.group(2), r.group(3), ln(m.start()), 'attribute', ' '.join(tgt)[:120], 'cmd'])
            elif LOOSE.match(ent): loose += 1
    rec['tags'] = tags; rec['loose'] = loose
    adds = []
    for m in ADDSTACKS.finditer(ws): adds.append(['stacks', m.group(1), m.group(2), m.group(3), ln(m.start())])
    for m in ADDREF.finditer(ws): adds.append([m.group(1), m.group(2), m.group(3), m.group(4), ln(m.start())])
    rec['adds'] = adds; rec['addloose'] = len(ADDLOOSE.findall(co))
    # trust
    trust = []
    for k, rx in TRUST.items():
        for m in rx.finditer(co):
            l = ln(m.start()); trust.append([k, l, text.split('\n')[l-1].strip()[:140] if k not in ('modifyEnv',) else ''])
    rec['trust'] = trust
    rec['meta'] = [[m.group(1), ln(m.start())] for m in META_RE.finditer(co)]
    so = {}
    for m in SETOPT_RE.finditer(co):
        key = m.group(1) + ('=' + m.group(2) if m.group(1).endswith('maxHeartbeats') or m.group(1) in ('maxRecDepth',) else '')
        so[key] = so.get(key, 0) + 1
    rec['setopt'] = so
    tu = {}
    for k, rx in TACUSE.items():
        c = len(rx.findall(co))
        if c: tu[k] = c
    rec['tacuse'] = tu
    pr = {}
    for k, rx in PROSE.items():
        c = len(rx.findall(cm))
        if c: pr[k] = c
    rec['prose'] = pr
    rec['sha00'] = hashlib.sha256(rel.encode()).hexdigest()[:2] == '00'
    return rec

if __name__ == '__main__':
    root, out = sys.argv[1], sys.argv[2]
    rels = []
    for tier in sys.argv[3:]:
        for dp, dn, fn in os.walk(os.path.join(root, tier)):
            dn.sort()
            for f in sorted(fn):
                if f.endswith('.lean'):
                    rels.append(os.path.relpath(os.path.join(dp, f), root))
    with Pool(12) as pool, open(out, 'w') as fo:
        for rec in pool.imap(scan, [(root, r) for r in rels], chunksize=64):
            fo.write(json.dumps(rec, ensure_ascii=False) + '\n')
    print('files', len(rels))
