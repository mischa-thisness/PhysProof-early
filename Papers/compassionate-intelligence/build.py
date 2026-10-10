#!/usr/bin/env python3
"""Typeset the manuscript; Pandoc and Tectonic are external build dependencies."""
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent


def executable(variable, name):
    value = os.environ.get(variable) or shutil.which(name)
    # Convenience for the creating session; not needed on a configured machine.
    local = Path('/tmp/physproof-paper-tools') / name
    if not value and local.is_file():
        value = str(local)
    if not value:
        raise SystemExit(f'Install {name}, or set {variable} to its executable.')
    return value


def main():
    pandoc = executable('PAPER_PANDOC', 'pandoc')
    tectonic = executable('PAPER_TECTONIC', 'tectonic')
    source = (ROOT / 'paper.md').read_text()
    title = source.splitlines()[0].removeprefix('# ').strip()
    abstract = re.search(r'^## Abstract\s*\n(.*?)(?=^\*\*Keywords:)', source,
                         re.M | re.S)
    if not abstract:
        raise SystemExit('Expected an Abstract followed by Keywords in paper.md.')
    body = source[abstract.end():]
    metadata = {
        'title': title,
        'date': '9 October 2026 · Research manuscript / preprint draft',
        'abstract': abstract.group(1).strip(),
        'lang': 'en-US',
        'reference-section-title': 'References',
    }
    # JSON is valid YAML. The abstract is parsed as Markdown by Pandoc.
    prepared = '---\n' + json.dumps(metadata, ensure_ascii=False) + '\n---\n\n' + body
    with tempfile.TemporaryDirectory(prefix='compassionate-paper-') as tmp:
        md = Path(tmp) / 'typeset.md'
        md.write_text(prepared)
        command = [pandoc, str(md), '--from=markdown+tex_math_dollars+raw_tex',
                   '--to=latex', '--standalone', '--citeproc',
                   '--bibliography', str(ROOT / 'refs.bib'),
                   '--shift-heading-level-by=-1',
                   '--include-in-header', str(ROOT / 'typography.tex'),
                   '--lua-filter', str(ROOT / 'typeset.lua'),
                   '--variable=documentclass:article', '--variable=fontsize:10pt',
                   '--variable=papersize:letter', '--variable=geometry:margin=25mm',
                   '--variable=colorlinks:true', '--variable=urlcolor:paperblue',
                   '--variable=linkcolor:paperblue', '--variable=citecolor:paperblue',
                   '--output', str(ROOT / 'main.tex')]
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        (ROOT / 'pandoc.log').write_text(result.stdout + result.stderr)
        if result.returncode or re.search(r'citation .* not found', result.stderr, re.I):
            raise SystemExit(result.stderr or 'Pandoc conversion failed.')
    result = subprocess.run([tectonic, '--keep-logs', '--outdir', str(ROOT),
                             str(ROOT / 'main.tex')], cwd=ROOT,
                            capture_output=True, text=True)
    (ROOT / 'typesetting.log').write_text(result.stdout + result.stderr)
    if result.returncode:
        raise SystemExit(result.stdout + result.stderr)
    shutil.copyfile(ROOT / 'main.pdf', ROOT / 'compassionate-intelligence.pdf')
    tex = (ROOT / 'main.tex').read_text()
    if '\\includegraphics' in tex or re.search(r'\\input\{', tex):
        raise SystemExit('Expected a self-contained TeX document; external asset found.')
    record = {
        'pandoc': subprocess.check_output([pandoc, '--version'], text=True).splitlines()[0],
        'tectonic': subprocess.check_output([tectonic, '--version'], text=True).strip(),
        'source_sha256': hashlib.sha256(source.encode()).hexdigest(),
        'pdf_sha256': hashlib.sha256((ROOT / 'compassionate-intelligence.pdf').read_bytes()).hexdigest(),
        'tex_sha256': hashlib.sha256(tex.encode()).hexdigest(),
        'scope': 'Document conversion and local PDF compilation, not proof verification.',
    }
    (ROOT / 'typesetting-receipt.json').write_text(json.dumps(record, indent=2) + '\n')
    print(json.dumps(record, indent=2))


if __name__ == '__main__':
    main()
