#!/usr/bin/env python3
"""Aggregate findings/*.jsonl + verdicts/*.jsonl into markdown tables for the audit report.
Usage: python3 aggregate.py [--full]  (writes aggregate.md next to itself and prints a summary)"""
import glob, json, os, sys, collections, re

S = os.path.dirname(os.path.abspath(__file__))
F, V = f'{S}/findings', f'{S}/verdicts'
FULL = '--full' in sys.argv

SEV_ORDER = {'critical': 0, 'major': 1, 'minor': 2, 'enhancement': 3, 'info': 4}
PAPER_UNITS = ['awareness', 'in-verse-elephant', 'chiang-reply', 'compression-intelligence', 'proof-indigestion',
               'language-of-thought', 'common-model', 'aware-sun', 'objectivity-geometry', 'einselection-coarse-grained',
               'quantum-cyclic-universe', 'validation-as-proof', 'yang-mills', 'bootstrap', 'gup', 'riemann', 'signed-riesz',
               'modules-and-ledgers']
RESEARCH_UNITS = ['mathlib-lean', 'constructive-qft-yang-mills', 'quantum-darwinism', 'machine-awareness',
                  'information-compression-proofs', 'cosmology-itfrombit-undecidability', 'pregeometry-holography-gravity',
                  'particle-data-codata']

def load(path):
    out = []
    if not os.path.exists(path):
        return out
    for i, l in enumerate(open(path, errors='ignore')):
        l = l.strip()
        if not l:
            continue
        try:
            out.append(json.loads(l))
        except Exception:
            out.append({'_badjson': l[:200], 'id': f'BAD-{i}'})
    return out

units = {}
for f in sorted(glob.glob(f'{F}/*.jsonl')):
    k = os.path.basename(f)[:-6]
    fs = load(f)
    vs = {v.get('id'): v for v in load(f'{V}/{k}.jsonl')}
    done = os.path.exists(f'{F}/{k}.done')
    vdone = os.path.exists(f'{V}/{k}.done')
    for x in fs:
        v = vs.get(x.get('id'))
        x['_verdict'] = v
        r = (v or {}).get('reproduce') or (v or {}).get('verdict')  # research verifier uses 'verdict'
        h = (v or {}).get('handled')
        fx = (v or {}).get('fix')
        if v is None:
            st = 'unverified'
        elif r == 'refuted':
            st = 'refuted'
        elif h == 'already_handled':
            st = 'already_handled'
        elif r in ('confirmed', 'partially'):
            st = 'confirmed' if r == 'confirmed' else 'confirmed_partially'
        elif r == 'cannot_check':
            st = 'cannot_check'
        else:
            st = 'unverified'
        x['_status'] = st
        x['_fix'] = fx
    units[k] = {'findings': fs, 'done': done, 'vdone': vdone, 'n_verdicts': len(vs)}

def kind(k):
    if k in RESEARCH_UNITS: return 'research'
    if k.startswith('U') or k in ('toolchain-and-deps__audit', 'published-counts__audit'): return 'source'
    return 'papers'

# ---- summary
tot = collections.Counter(); bystatus = collections.Counter(); bysev = collections.Counter()
for k, u in units.items():
    for x in u['findings']:
        tot[kind(k)] += 1; bystatus[x['_status']] += 1; bysev[x.get('severity', '?')] += 1
summary = [f"units with findings: {len(units)}  (done: {sum(u['done'] for u in units.values())}, verified: {sum(u['vdone'] for u in units.values())})",
           f"findings by kind: {dict(tot)}", f"by severity: {dict(bysev)}", f"by verification status: {dict(bystatus)}"]
print('\n'.join(summary))

def esc(s, n=None):
    s = str(s if s is not None else '').replace('\n', ' ').replace('|', '\\|')
    return s if n is None or len(s) <= n else s[:n - 1] + '…'

md = ['# Aggregate of audit findings (generated)', '', *summary, '']
for section, keys in (('Papers', [k for k in units if kind(k) == 'papers']),
                      ('Source', [k for k in units if kind(k) == 'source']),
                      ('Field research', [k for k in units if kind(k) == 'research'])):
    md += [f'## {section}', '']
    for k in sorted(keys):
        u = units[k]
        fs = sorted(u['findings'], key=lambda x: (SEV_ORDER.get(x.get('severity', 'info'), 9), str(x.get('id'))))
        c = collections.Counter(x.get('severity', '?') for x in fs)
        cs = collections.Counter(x['_status'] for x in fs)
        md += [f"### {k}  — {len(fs)} findings {dict(c)} · finder {'DONE' if u['done'] else 'PARTIAL'} · verifier {'DONE' if u['vdone'] else ('PARTIAL' if u['n_verdicts'] else 'NOT RUN')} · status {dict(cs)}", '']
        if kind(k) == 'research':
            md += ['| id | sev | verdict | title | date | affects | action |', '|---|---|---|---|---|---|---|']
            for x in fs:
                md.append(f"| {x.get('id')} | {x.get('severity')} | {x['_status']} | [{esc(x.get('title'), 90)}]({x.get('url')}) | {esc(x.get('date'), 12)} | {esc(x.get('affects'), 110)} | {esc(x.get('action'), 160 if not FULL else None)} |")
        else:
            md += ['| id | sev | status | location | claim → evidence | fix | fix-verdict |', '|---|---|---|---|---|---|---|']
            for x in fs:
                v = x['_verdict'] or {}
                corr = v.get('corrected_finding') or ''
                claim = esc(x.get('claim'), 160 if not FULL else None)
                ev = esc(x.get('evidence'), 220 if not FULL else None)
                fix = esc(x.get('proposed_fix'), 160 if not FULL else None)
                md.append(f"| {x.get('id')} | {x.get('severity')} | {x['_status']}{(' — ' + esc(corr, 140)) if corr else ''} | {esc(x.get('location'), 110)} | **{claim}** → {ev} | {fix} | {x['_fix'] or ''} |")
        md.append('')
open(f'{S}/aggregate.md', 'w').write('\n'.join(md))
print('wrote', f'{S}/aggregate.md', len('\n'.join(md)), 'bytes')
