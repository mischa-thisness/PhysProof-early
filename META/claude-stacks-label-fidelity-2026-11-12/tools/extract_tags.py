"""Extract the pinned Stacks Project text for sampled tags (data read only; run with python3 -I).
usage: extract_tags.py <stacks-project checkout> <faithfulness-sample.json> <out.json>
Output holds GFDL text: keep it in scratch, never commit it.
"""
import json, os, re, sys
sp, samplef, outf = sys.argv[1:4]
tags = {}
for line in open(os.path.join(sp, 'tags', 'tags'), encoding='utf-8'):
    if line.startswith('#') or ',' not in line: continue
    t, lab = line.strip().split(',', 1); tags[t] = lab
stems = sorted([f[:-4] for f in os.listdir(sp) if f.endswith('.tex')], key=len, reverse=True)
ENV = r'(lemma|proposition|theorem|remark|remarks|definition|example|exercise|situation|equation|item|section|subsection)'
out = {}
for it in json.load(open(samplef)):
    tag = it['tag']; full = tags.get(tag)
    rec = {'tag': tag, 'label': full}
    if not full:
        rec['error'] = 'tag not in tags/tags'; out[tag] = rec; continue
    stem = next((s for s in stems if full.startswith(s + '-')), None)
    lab = full[len(stem) + 1:]
    lines = open(os.path.join(sp, stem + '.tex'), encoding='utf-8').read().split('\n')
    idx = next((i for i, l in enumerate(lines) if '\\label{' + lab + '}' in l), None)
    rec.update(file=stem + '.tex', short_label=lab)
    if idx is None:
        rec['error'] = 'label not found'; out[tag] = rec; continue
    # enclosing environment: nearest \begin{env} at or above the label line
    b = idx
    while b > 0 and not re.search(r'\\begin\{' + ENV + r'\}|\\(sub)?section\{', lines[b]): b -= 1
    m = re.search(r'\\begin\{' + ENV + r'\}', lines[b])
    if m:
        env = m.group(1); e = idx
        while e < len(lines) - 1 and ('\\end{' + env + '}') not in lines[e]: e += 1
    else:
        env = 'section'; e = min(len(lines) - 1, idx + 40)
    rec.update(env=env, line_begin=b + 1, line_end=e + 1, label_line=idx + 1,
               statement='\n'.join(lines[b:e + 1]),
               context_before='\n'.join(lines[max(0, b - 45):b]),
               context_after='\n'.join(lines[e + 1:e + 26]))
    out[tag] = rec
json.dump(out, open(outf, 'w'), indent=1, ensure_ascii=False)
for t, r in out.items():
    print(t, r.get('file'), r.get('env'), r.get('line_begin'), r.get('line_end'), r.get('error', ''))
