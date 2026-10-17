#!/usr/bin/env python3
"""Generate the reading edition from the open main.tex; never generate a PDF.

Generation requires Pandoc 3.9. PAPER_PANDOC may select its executable.
--check uses the standard library only and verifies exact retained input/output
hashes, fragment links, citations and MathML. The LaTeX remains canonical.
"""
import argparse
import hashlib
import html
from html.parser import HTMLParser
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
INPUTS = ('main.tex', 'web-style.css', 'web-template.html', 'publication-audit.json', 'source-audit.json', 'build_web.py')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inputs():
    return {name: sha(HERE / name) for name in INPUTS}


class Inspector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
        self.links = []
        self.math = 0
        self.citations = 0
        self.external_assets = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if 'id' in a:
            self.ids.append(a['id'])
        if tag == 'a':
            self.links.append(a.get('href', ''))
        if tag == 'math':
            self.math += 1
        if tag == 'span' and a.get('class') == 'citation':
            self.citations += 1
        if tag in ('script', 'img', 'iframe') and a.get('src'):
            self.external_assets.append(a['src'])
        if tag == 'link' and a.get('rel') == 'stylesheet':
            self.external_assets.append(a.get('href'))


def inspect(page):
    p = Inspector(); p.feed(page)
    assert len(p.ids) == len(set(p.ids)), 'Duplicate reading-edition IDs'
    missing = sorted({x[1:] for x in p.links if x.startswith('#') and x[1:] not in p.ids})
    assert not missing, f'Broken fragment links: {missing}'
    assert p.math >= 160, 'Mathematical content disappeared'
    assert p.citations >= 7, 'Citation links disappeared'
    assert not p.external_assets, 'The reading edition must not require remote assets'
    assert not re.search(r'class="math (?:inline|display)"', page), 'Unrendered TeX fallback'
    assert not re.search(r'\{\{[A-Z_]+\}\}', page), 'Unresolved template marker'
    assert '<h1>' in page and 'id="abstract"' in page and 'id="references"' in page
    return {'mathml_expressions': p.math, 'citation_groups': p.citations,
            'fragment_links_checked': sum(x.startswith('#') for x in p.links),
            'remote_assets': len(p.external_assets)}


def check():
    r = json.loads((HERE / 'web-receipt.json').read_text())
    assert r['source_sha256'] == inputs(), 'Reading inputs changed; regenerate with build_web.py'
    assert r['html_sha256'] == sha(HERE / 'index.html'), 'HTML differs from receipt'
    assert r['inspection'] == inspect((HERE / 'index.html').read_text()), 'Inspection receipt differs'
    audit = json.loads((HERE / 'publication-audit.json').read_text())
    assert audit['manuscript_sha256'] == sha(HERE / 'main.tex'), 'Public audit is stale'
    print(json.dumps({'reading_edition': 'verified', **r['inspection'],
                      'source_sha256': r['source_sha256']['main.tex']}))


def build():
    pandoc = os.environ.get('PAPER_PANDOC') or shutil.which('pandoc')
    if not pandoc:
        raise SystemExit('Set PAPER_PANDOC to Pandoc 3.9. --check does not require Pandoc.')
    version = subprocess.check_output([pandoc, '--version'], text=True).splitlines()[0]
    if version != 'pandoc 3.9':
        raise SystemExit('Expected pandoc 3.9; found ' + version)
    source = (HERE / 'main.tex').read_text()
    preamble = source.split(r'\begin{document}', 1)[0]

    def render(text):
        r = subprocess.run([pandoc, '--from=latex', '--to=html5', '--mathml',
                            '--section-divs', '--shift-heading-level-by=1', '--wrap=none'],
                           input=text, text=True, capture_output=True, check=True)
        if r.stderr.strip():
            raise ValueError('Pandoc diagnostics: ' + r.stderr)
        return r.stdout

    def fragment(text):
        return render(preamble + '\n\\begin{document}\n' + text + '\n\\end{document}\n')

    bib_match = re.search(r'\\begin\{thebibliography\}\{[^}]+\}(.*?)\\end\{thebibliography\}', source, re.S)
    assert bib_match, 'Manual bibliography absent'
    bibs = re.findall(r'\\bibitem\{([^}]+)\}(.*?)(?=\\bibitem|\Z)', bib_match[1], re.S)
    refs = {key: i for i, (key, _) in enumerate(bibs, 1)}
    assert len(bibs) == len(refs) == 7
    body = render(source[:bib_match.start()] + source[bib_match.end():])

    def cite(m):
        keys = html.unescape(m[1]).split()
        if any(k not in refs for k in keys):
            raise ValueError('Unresolved citation: ' + repr(keys))
        return '<span class="citation">[' + ', '.join(
            f'<a href="#ref-{k}" aria-label="Reference {refs[k]}">{refs[k]}</a>' for k in keys) + ']</span>'

    body = re.sub(r'<span class="citation" data-cites="([^"]+)"></span>', cite, body)
    # Pandoc retains equation labels in the TeX annotation but does not make
    # a MathML target. Preserve that source label as the display's HTML ID.
    def equation_target(m):
        block = m[0]
        labels = re.findall(r'\\label\{([^}]+)\}', html.unescape(block))
        assert len(labels) <= 1, 'Unexpected multiple labels in a math display'
        return block.replace('<math ', '<math id="' + html.escape(labels[0], quote=True) + '" ', 1) if labels else block
    body = re.sub(r'<math display="block".*?</math>', equation_target, body, flags=re.S)
    body = body.replace('data-reference="eq:reduced">[eq:reduced]</a>',
                        'data-reference="eq:reduced">the reduced equations</a>')
    abstract = re.search(r'\\begin\{abstract\}(.*?)\\end\{abstract\}', source, re.S)
    assert abstract
    body = '<section id="abstract"><h2>Abstract</h2>' + fragment(abstract[1]) + '</section>\n' + body
    body += '<section id="references"><h2>References</h2><ol class="references">' + ''.join(
        '<li id="ref-' + key + '">' + fragment(text) + '</li>' for key, text in bibs) + '</ol></section>'
    body = re.sub(r'(<table\b[^>]*>)', r'<div class="table-scroll" tabindex="0" role="region" aria-label="Paper data table">\1', body)
    body = body.replace('</table>', '</table></div>')
    headings = re.findall(r'<section id="([^"]+)"[^>]*>\s*<h2[^>]*>(.*?)</h2>', body, re.S)
    toc = ''.join('<li><a href="#' + anchor + '">' + re.sub('<[^>]+>', '', label) + '</a></li>' for anchor, label in headings)
    page = (HERE / 'web-template.html').read_text()
    for marker, value in {'STYLE': (HERE / 'web-style.css').read_text(), 'CONTENTS': toc,
                          'MANUSCRIPT': body, 'SOURCE_SHA': sha(HERE / 'main.tex')}.items():
        page = page.replace('{{' + marker + '}}', value)
    inspection = inspect(page)
    (HERE / 'index.html').write_text(page)
    receipt = {'schema_version': 1, 'source_sha256': inputs(), 'html_sha256': sha(HERE / 'index.html'),
               'pandoc': version, 'pandoc_binary_sha256': sha(Path(pandoc)), 'inspection': inspection,
               'scope': 'Reading edition derived from canonical main.tex; MathML and citation links; no new PDF or scientific result.'}
    (HERE / 'web-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    check()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    check() if args.check else build()
