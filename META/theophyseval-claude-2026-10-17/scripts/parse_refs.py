import re, json, sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')[893:1099]
txt = '\n'.join(lines)
# drop page numbers lines (pure digits)
txt = '\n'.join(l for l in txt.split('\n') if not re.fullmatch(r'\s*\d+\s*', l))
parts = re.split(r'\n?\[(\d+)\]\s', '\n'+txt)
refs = {}
for i in range(1, len(parts)-1, 2):
    n = int(parts[i]); body = parts[i+1]
    body = re.sub(r'-\n', '-', body)          # keep hyphen joins
    body = re.sub(r'\s*\n\s*', ' ', body).strip()
    refs[n] = body
out = []
for n in sorted(refs):
    b = refs[n]
    arx = re.findall(r'arXiv:(\d{4}\.\d{4,5})', b)
    doi = re.findall(r'doi\.or ?g/([^\s]+)', b)
    urls = re.findall(r'https?://\S+', b)
    out.append({"n": n, "text": b, "arxiv": arx, "doi_hint": doi, "urls_raw": urls})
json.dump(out, open(sys.argv[2], 'w'), indent=1, ensure_ascii=False)
print(len(out), [o['n'] for o in out][:5], '...', [o['n'] for o in out][-3:])
for o in out:
    if not o['arxiv']: print(o['n'], o['text'][:150])
