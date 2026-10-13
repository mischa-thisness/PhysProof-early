#!/usr/bin/env python3
"""Build an offline, self-contained reading edition from reviewed local inputs.

python3 Papers/stochastic-superoptimization/build.py [--check]
PDF creation is explicit: node Papers/stochastic-superoptimization/render-pdf.mjs
"""
import argparse
import hashlib
import html
import json
from pathlib import Path
import re
import sys

from markdown_it import MarkdownIt

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from plain_language import assets, attach_explanations, load_sections, markdown_guide, reader_intro


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def render():
    source = (HERE / "paper.md").read_text()
    body = source[source.index("## Abstract"):]
    figure = (HERE / "figure.html").read_text()
    assert body.count("<!-- FIGURE:barrier -->") == 1
    body = body.replace("<!-- FIGURE:barrier -->", figure)
    md = MarkdownIt("commonmark", {"html": True}).enable("table")
    tokens = md.parse(body)
    toc = []
    for i, token in enumerate(tokens):
        if token.type == "heading_open":
            label = tokens[i + 1].content
            slug = re.sub(r"[^a-z0-9]+", "-", label.lower()).strip("-")
            token.attrSet("id", slug)
            if token.tag == "h2":
                toc.append((slug, label))
    rendered = md.renderer.render(tokens, md.options, {})
    entries = load_sections(HERE)
    rendered = attach_explanations(rendered, entries)
    # Make numeric source references usable in the reading and print editions.
    def citations(match):
        numbers = []
        for chunk in match[1].split(","):
            if "–" in chunk:
                a, b = map(int, chunk.split("–")); numbers.extend(range(a, b + 1))
            else:
                numbers.append(int(chunk))
        return '<span class="citations">[' + ', '.join(f'<a href="#ref-{n}" aria-label="Reference {n}">{n}</a>' for n in numbers) + ']</span>'
    # Avoid nested links in references themselves: only link the preceding body.
    before, reference = rendered.split('<h2 id="references-and-evidence">', 1)
    parts = re.split(r"(<code\b[^>]*>.*?</code>|<pre\b[^>]*>.*?</pre>)", before, flags=re.S)
    before = "".join(part if i % 2 else re.sub(r"\[([1-9](?:[–,][1-9])*)\]", citations, part) for i, part in enumerate(parts))
    rendered = before + '<h2 id="references-and-evidence">' + reference
    rendered = rendered.replace("<table>", '<div class="table-scroll" tabindex="0" role="region" aria-label="Complete finite experiment results"><table>')
    rendered = rendered.replace("</table>", "</table></div>")
    plg_css, plg_js = assets()
    css = (HERE / "paper.css").read_text() + "\n" + plg_css
    js = (HERE / "paper.js").read_text() + "\n" + plg_js
    if "</style" in css.lower() or "</script" in js.lower():
        raise ValueError("Unsafe inline closing tag")
    nav = ''.join(f'<a href="#{slug}">{html.escape(label)}</a>' for slug, label in toc)
    metadata = json.dumps({"@context":"https://schema.org","@type":"ScholarlyArticle","headline":"Let Search Wander","alternativeHeadline":"Certified incumbents and the limits of stochastic superoptimization","dateCreated":"2026-10-13","version":"1.0","isAccessibleForFree":True,"inLanguage":"en","creativeWorkStatus":"Research manuscript; not peer reviewed","url":"https://physproof.thisness.us/stochastic-superoptimization"})
    page = f'''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Let Search Wander · PhysProof</title><meta name="description" content="Certified incumbents and the limits of stochastic superoptimization: Lean guarantees, an interactive obstruction, and a complete finite search experiment.">
<meta name="theme-color" content="#f5f1e8"><link rel="canonical" href="https://physproof.thisness.us/stochastic-superoptimization">
<meta property="og:title" content="Let Search Wander"><meta property="og:type" content="article"><meta property="og:description" content="A search may visit wrong programs while its checked incumbent stays correct.">
<script type="application/ld+json">{metadata}</script><style>{css}</style></head>
<body><a class="skip" href="#stoke-paper">Skip to manuscript</a>
<div class="publication"><header class="hero">
<div class="topline"><a href="/papers">PhysProof / Companion papers</a><span>13 October 2026 · v1.0</span></div>
<div class="title-grid"><div><p class="eyebrow">Computation · Formal methods · Search</p><h1>Let Search<br><em>Wander.</em></h1><p class="subtitle">Certified incumbents and the limits<br>of stochastic superoptimization</p></div>
<aside class="hero-note"><span class="note-label">The central distinction</span><p>The search can<br>be wrong.<br><strong>The result<br>must be checked.</strong></p><div class="mini-path" aria-label="Correct search state, incorrect search state, correct search state"><span>2 NOTs</span><b aria-hidden="true">→</b><span class="wrong">1 NOT</span><b aria-hidden="true">→</b><span>0 NOTs</span></div></aside></div>
<div class="byline"><span>PhysProof research manuscript · prepared with Codex</span><span>Formal results + finite computation · Not peer reviewed</span></div>
<nav class="downloads" aria-label="Paper downloads"><a class="primary" href="#abstract">Read the paper ↓</a><a href="#not-lab">Explore the example</a><a href="/stochastic-superoptimization/paper.pdf" download>PDF</a><a href="/stochastic-superoptimization/paper.md" download>Markdown</a><a href="/stochastic-superoptimization/refs.bib" download>BibTeX</a><a href="/stochastic-superoptimization/claim-audit.json" download>Claim audit</a><button type="button" id="print-paper" hidden>Print</button></nav>
</header>
<section class="reader-start" aria-label="Reading guide"><div><p class="eyebrow">What this paper establishes</p><p class="start-thesis">Protect the incumbent.<br>Let proposals explore.</p></div><div><p>A finite Lean contract keeps accepted outputs correct and cost nonincreasing. A tiny obstruction explains why incorrect search states can help. A bounded experiment records successes and failures.</p><p class="scope-note">The search experiment is a four-bit Python model. It is not STOKE replication, a verified Python implementation, or a new physics result.</p></div></section>
<div class="layout"><aside class="toc"><p class="eyebrow">In this paper</p><nav aria-label="Contents">{nav}</nav><p class="reading-time">About 17 minutes<br>One interactive example</p></aside>
<main id="stoke-paper" class="manuscript">{reader_intro(len(entries), HERE.name)}{rendered}
<section class="materials" aria-labelledby="materials-title"><p class="eyebrow">Inspectable evidence</p><h2 id="materials-title">Read the contract with the result</h2><p>The claim audit includes exact Lean declarations, source fingerprints, the complete finite experiment and source-bound validation receipts. The manuscript pins reviewed dependency commit <code>0495096bf3ea7479c3612d27207a8dfaedb86f98</code>; canonical integration and publication are separate events.</p><div class="downloads"><a href="/stochastic-superoptimization/claim-audit.json" download>Claim and evidence audit</a><a href="/stochastic-superoptimization/plain-language.md" download>Plain-language companion</a></div><details><summary>Manuscript fingerprint</summary><code class="fingerprint">{sha(HERE / 'paper.md')}</code><p>SHA-256 of the canonical Markdown source. The interactive diagram is an illustration of the stated model, not a Lean execution.</p></details></section>
</main></div><footer><a href="/papers">← All companion papers</a><span>Let Search Wander · PhysProof · 2026</span><a href="#">Back to top ↑</a></footer></div><script>{js}</script></body></html>'''
    return page, markdown_guide(HERE, entries)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check", action="store_true")
    p.add_argument("--rendering-pdf", action="store_true")
    a = p.parse_args()
    page, guide = render()
    expected = {"index.html": page, "plain-language.md": guide}
    if a.check:
        for name, content in expected.items():
            if not (HERE / name).exists() or (HERE / name).read_text() != content:
                raise SystemExit(f"Stale reading artifact: {name}")
    else:
        for name, content in expected.items():
            (HERE / name).write_text(content)
    if not a.rendering_pdf:
        receipt_path = HERE / "pdf-receipt.json"
        if not receipt_path.exists():
            raise SystemExit("Print edition missing: run render-pdf.mjs")
        receipt = json.loads(receipt_path.read_text())
        hashes = {"html_sha256":hashlib.sha256(page.encode()).hexdigest(),"manuscript_sha256":sha(HERE / "paper.md"),"renderer_sha256":sha(HERE / "render-pdf.mjs"),"pdf_sha256":sha(HERE / "paper.pdf")}
        if any(receipt.get(k) != v for k, v in hashes.items()):
            raise SystemExit("Print edition is stale: run render-pdf.mjs")
    print("Reading edition, plain-language coverage and print receipt are current." if a.check else "Built self-contained reading edition.")


if __name__ == "__main__":
    main()
