#!/usr/bin/env python3
"""Build or verify the reading edition without changing the manuscript or PDF.

Generation needs Pandoc 3.x with citeproc. `--check` needs only Python's standard
library and validates the retained HTML against its exact source hashes, so a
dashboard build does not silently depend on a machine-local Pandoc installation.
"""
import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from plain_language import assets, attach_explanations, load_sections, markdown_guide, reader_intro

INPUTS = ('paper.md', 'refs.bib', 'build_web.py', 'web-style.css',
          'web-template.html', 'figures/physical-care-loop.svg',
          'figures/binary-information-value.svg', 'plain-language.json',
          '../plain_language.py', '../plain-language.css', '../plain-language.js',
          '../../scripts/plg_lib.py')


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def sources():
    return {name: digest(HERE / name) for name in INPUTS}


def check():
    entries = load_sections(HERE)
    receipt = json.loads((HERE / 'web-receipt.json').read_text())
    if receipt['source_sha256'] != sources():
        raise SystemExit('Reading edition inputs changed. Run build_web.py to regenerate.')
    if receipt['html_sha256'] != digest(HERE / 'index.html'):
        raise SystemExit('Reading edition HTML differs from its receipt.')
    if (HERE / 'plain-language.md').read_text() != markdown_guide(HERE, entries):
        raise SystemExit('Plain-language download is stale. Run build_web.py.')
    print(f'Compassionate intelligence: all {len(INPUTS)} reading inputs and {len(entries)} explanations match.')


def build():
    pandoc = (os.environ.get('PAPER_PANDOC') or shutil.which('pandoc')
              or '/tmp/physproof-paper-tools/pandoc')
    source = (HERE / 'paper.md').read_text()
    # The reading header repeats the exact manuscript title and date.
    body = source[source.index('## Abstract'):]
    command = [pandoc, '--from=markdown+tex_math_dollars', '--to=html5',
               '--citeproc', '--bibliography=refs.bib', '--math-method=katex',
               '--metadata=reference-section-title:References', '--wrap=none']
    result = subprocess.run(command, input=body, text=True, capture_output=True,
                            cwd=HERE, check=True)
    if result.stderr.strip():
        raise SystemExit('Pandoc emitted diagnostics: ' + result.stderr)
    rendered = result.stdout

    def figure(match):
        filename = match[1]
        raw = (HERE / filename).read_text()
        raw = raw[raw.index('<svg'):]
        prefix = Path(filename).stem + '-'
        # Both authored SVGs may have Matplotlib's generic IDs. Prefix every
        # fragment consistently so the two drawings remain independent.
        ids = re.findall(r'\bid="([^"]+)"', raw)
        for name in sorted(ids, key=len, reverse=True):
            raw = raw.replace('id="' + name + '"', 'id="' + prefix + name + '"')
            raw = raw.replace('#' + name + '"', '#' + prefix + name + '"')
            raw = raw.replace('#' + name + ')', '#' + prefix + name + ')')
        raw = raw.replace('<svg ', '<svg role="img" aria-label="' +
                          html.escape(Path(filename).stem.replace('-', ' '), quote=True) + '" ', 1)
        return raw

    rendered, count = re.subn(r'<img src="(figures/[a-z-]+\.svg)"[^>]*?/?>', figure, rendered)
    if count != 2:
        raise SystemExit(f'Expected exactly two authored figures; found {count}.')
    if re.search(r'\[@|src="figures/', rendered):
        raise SystemExit('Unresolved citation or external figure in rendered manuscript.')
    headings = re.findall(r'<h2 id="([^"]+)">(.*?)</h2>', rendered, re.S)
    toc = ''.join('<li><a href="#' + html.escape(anchor, quote=True) + '">' +
                  re.sub('<[^>]+>', '', label) + '</a></li>' for anchor, label in headings)
    template = (HERE / 'web-template.html').read_text()
    entries = load_sections(HERE)
    rendered = reader_intro(len(entries), HERE.name) + attach_explanations(rendered, entries)
    explanation_css, explanation_js = assets()
    output = template.replace('{{STYLE}}', (HERE / 'web-style.css').read_text() + '\n' + explanation_css)
    output = output.replace('{{PLAIN_LANGUAGE_SCRIPT}}', explanation_js)
    output = output.replace('{{CONTENTS}}', toc).replace('{{MANUSCRIPT}}', rendered)
    if '{{' in output or '}}' in output:
        # TeX contains braces; only named template placeholders are unresolved.
        if re.search(r'\{\{(?:STYLE|CONTENTS|MANUSCRIPT|PLAIN_LANGUAGE_SCRIPT)\}\}', output):
            raise SystemExit('Unresolved reading-edition placeholder.')
    (HERE / 'index.html').write_text(output)
    (HERE / 'plain-language.md').write_text(markdown_guide(HERE, entries))
    receipt = {'schema_version': 1, 'source_sha256': sources(),
               'html_sha256': digest(HERE / 'index.html'),
               'pandoc': subprocess.check_output([pandoc, '--version'], text=True).splitlines()[0],
               'figures_embedded': count, 'reference_entries': len(re.findall(r'id="ref-', rendered)),
               'plain_language_sections': len(entries),
               'scope': 'Reviewed manuscript with a separately authored, confidence-rated explanatory layer; no new proof or experimental validation.'}
    (HERE / 'web-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    check()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    check() if args.check else build()
