#!/usr/bin/env python3
"""Add a plain-language 'In plain terms.' explainer line to each entry of the
markdown mirror docs/DASHBOARD-GLOSSARY.md whose {#slug} matches a generated
explainer. Text only — no SVG (per the user's choice). Idempotent.

Reads .work/glossary-review/explainers.json ({slug:{explainer,svg}}).
"""
import re, json

ROOT = "/home/mischa/projects/PhysProof"
MD = f"{ROOT}/docs/DASHBOARD-GLOSSARY.md"
DATA = f"{ROOT}/.work/glossary-review/explainers.json"

def html_to_md(h):
    h = re.sub(r'<strong>(.*?)</strong>', r'**\1**', h, flags=re.S)
    h = re.sub(r'<em>(.*?)</em>', r'*\1*', h, flags=re.S)
    h = re.sub(r'<code>(.*?)</code>', lambda m: '`' + m.group(1) + '`', h, flags=re.S)
    h = re.sub(r'<a [^>]*>(.*?)</a>', r'\1', h, flags=re.S)
    h = re.sub(r'<[^>]+>', '', h)  # strip any remaining tags
    h = h.replace('&amp;', '&').replace('&lt;', '<').replace('&gt;', '>')
    h = re.sub(r'[ \t]+', ' ', h).strip()
    return h

def main():
    data = json.load(open(DATA))
    text = open(MD).read()
    lines = text.split('\n')
    out = []
    i = 0
    added = 0
    while i < len(lines):
        line = lines[i]
        out.append(line)
        m = re.match(r'^### .*\{#([a-z0-9-]+)\}\s*$', line)
        if m and m.group(1) in data:
            slug = m.group(1)
            expl = html_to_md(data[slug]["explainer"])
            # consume the following blank line(s)
            j = i + 1
            while j < len(lines) and lines[j].strip() == '':
                j += 1
            # drop a prior 'In plain terms.' paragraph if present (idempotent)
            if j < len(lines) and lines[j].startswith('**In plain terms.**'):
                # skip that paragraph + its trailing blank line
                j += 1
                while j < len(lines) and lines[j].strip() == '':
                    j += 1
            out.append('')
            out.append('**In plain terms.** ' + expl)
            out.append('')
            added += 1
            # append the real definition starting at j
            i = j
            continue
        i += 1
    open(MD, 'w').write('\n'.join(out))
    print(f"added/updated 'In plain terms.' lines: {added} in {MD}")

if __name__ == "__main__":
    main()
