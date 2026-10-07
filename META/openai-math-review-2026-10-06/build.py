import json, os, re
R = os.path.dirname(os.path.abspath(__file__))
rows = json.load(open(os.path.join(R, 'families_merged.json')))

def trunc(s, n):
    s = re.sub(r'\s+', ' ', str(s or '')).strip()
    return s if len(s) <= n else s[:n].rsplit(' ', 1)[0] + ' …'

out = []
for r in rows:
    big = r['tier'] in ('T1', 'T2')
    note = r['contribution'] or ''
    out.append({
        'n': r['n'], 'title': r['title'], 'disc': r['disc'], 'tier': r['tier'],
        'lean_n': r['lean_n'], 'scope': r['scope'],
        'note': trunc(note, 900 if big else 380),
        'certified': trunc(r['certified'], 420) if r['lean_n'] else '',
        'gapl': trunc(r['gap'], 300) if r['lean_n'] else '',
        'gaps': trunc(r['gaps'], 600) if big else '',
        'anchors': [trunc(a, 120) for a in (r['anchors'] or [])][:6] if big else [],
    })
t = open(os.path.join(R, 'report', 'template.html')).read()
for k in ('ACTIONS', 'STALE', 'PILLARS'):
    t = t.replace('<!--%s-->' % k, open(os.path.join(R, 'report', 'frag_%s.html' % k.lower())).read())
data = json.dumps(out, ensure_ascii=False).replace('</', '<\\/')
t = t.replace('/*DATA*/[]', data)
open(os.path.join(R, 'report', 'physproof-openai-math.html'), 'w').write(t)
print('bytes', len(t.encode()))
