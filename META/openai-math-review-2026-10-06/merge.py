"""Merge all reviewer JSONL files into one 372-family dataset for the report."""
import json, glob, os, re, sys
from collections import Counter

R = os.path.dirname(os.path.abspath(__file__))
fams = json.load(open(os.path.join(R, 'raw/families.json')))
clusters = json.load(open(os.path.join(R, 'clusters.json')))
chal_counts = json.load(open(os.path.join(R, 'family_challenge_counts.json')))
scope = {}
for line in open(os.path.join(R, 'units', 'J_methodology', 'scope_table.jsonl')):
    line = line.strip()
    if line:
        d = json.loads(line)
        scope[d['family']] = d

cluster_of = {n: k for k, v in clusters.items() for n in v}
verdicts = {}
for f in glob.glob(os.path.join(R, 'units', '*', '*.jsonl')):
    if 'scope_table' in f or 'J_methodology' in f or 'K_infrastructure' in f:
        continue
    for line in open(f):
        line = line.strip()
        if not line:
            continue
        try:
            d = json.loads(line)
        except Exception as e:
            print('BAD', f, e, file=sys.stderr)
            continue
        n = str(d.get('family', '')).zfill(3)
        verdicts[n] = d  # last write wins (agents may rewrite)

def tier(t):
    t = (t or '').upper()
    for k in ('T1', 'T2', 'T3', 'T4'):
        if t.startswith(k):
            return k
    return 'UNCHECKABLE' if 'UNCHECK' in t else '?'

def clean_title(s):
    s = re.sub(r'\$`?([^$`]*)`?\$', r'\1', s)
    s = s.replace('\\H{o}', 'ő').replace("\\'e", 'é').replace('\\"o', 'ö').replace('\\"u', 'ü')
    s = s.replace("\\'a", 'á').replace('\\`e', 'è').replace('--', '–').replace('\\textquotesingle', "'")
    s = re.sub(r'\\(mathrm|operatorname|mathbb|mathcal)\{([^}]*)\}', r'\2', s)
    s = s.replace('\\overline{\\mathbb Q}', 'Q̄').replace('\\mathbb ', '').replace('\\', '')
    s = s.replace('{', '').replace('}', '')
    return s

rows, missing = [], []
for f in fams:
    n = f['n']
    v = verdicts.get(n)
    if v is None:
        missing.append(n)
    sc = scope.get(n, {})
    rows.append({
        'n': n,
        'title': clean_title(f['title']),
        'disc': f['sec'],
        'cluster': cluster_of.get(n, '?'),
        'tier': tier(v.get('tier')) if v else 'MISSING',
        'lean_n': chal_counts.get(n, 0),
        'scope': sc.get('class', '') if chal_counts.get(n) else 'none',
        'certified': sc.get('certified', ''),
        'gap': sc.get('gap', ''),
        'contribution': (v or {}).get('contribution', ''),
        'gaps': (v or {}).get('gaps', ''),
        'anchors': (v or {}).get('physproof_anchors', []),
    })

print('rows', len(rows), 'missing verdicts', missing)
print(Counter(r['tier'] for r in rows))
print(Counter((r['disc'], r['tier']) for r in rows if r['tier'] in ('T1', 'T2')))
json.dump(rows, open(os.path.join(R, 'families_merged.json'), 'w'), ensure_ascii=False, indent=0)
