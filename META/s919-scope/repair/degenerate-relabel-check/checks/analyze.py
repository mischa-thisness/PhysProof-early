import re, sys, glob, os
C = sys.argv[1]
def parse(path):
    txt = open(path, encoding='utf-8').read()
    errs = len(re.findall(r':\d+:\d+: error', txt))
    sorry = 'sorryAx' in txt
    # warnings with line numbers stripped
    warns = sorted(re.sub(r'^.*?\.lean:\d+:\d+: ', '', w) for w in re.findall(r'^.*\.lean:\d+:\d+: warning.*$', txt, re.M))
    # closures
    clos = {}
    for m in re.finditer(r"'([^']+)' depends on axioms: \[([^\]]*)\]|'([^']+)' does not depend on any axioms", txt):
        name = m.group(1) or m.group(3)
        name = re.sub(r'^_private\..*?\.0\.', '', name)
        ax = sorted(a.strip() for a in (m.group(2) or '').split(',') if a.strip())
        clos[name] = ax
    docs = {}
    for m in re.finditer(r'^DOC (\S+) :: (.*)$', txt, re.M):
        docs[re.sub(r'^_private\..*?\.0\.', '', m.group(1))] = m.group(2)
    return errs, sorry, warns, clos, docs
for f in sorted(glob.glob(C + '/out/*.patched-axioms.out')):
    b = os.path.basename(f).split('.')[0]
    pe, ps, pw, pc, pd = parse(C + f'/out/{b}.pristine-axioms.out')
    qe, qs, qw, qc, qd = parse(f)
    print(f'== {b}: errors pristine={pe} patched={qe}; sorryAx {ps}/{qs}; warnings same={pw==qw} ({len(pw)}/{len(qw)}); closures same={pc==qc}')
    for n in qc:
        k = [a for a in qc[n] if a not in ('propext','Classical.choice','Quot.sound')]
        print(f'   {n}: {k}')
    for n in qd:
        print(f'   DOC {n}: {qd[n][:70]}')
        if pd.get(n) != qd[n]:
            print(f'      (pristine: {pd.get(n, "")[:70]})')
