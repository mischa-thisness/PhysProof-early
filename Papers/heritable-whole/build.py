#!/usr/bin/env python3
"""Build the self-contained reading edition; requires markdown-it-py 4.x.

python3 Papers/heritable-whole/build.py [--check]
Only local, reviewed manuscript/media inputs are accepted. No network requests.
"""
import argparse
import base64
import hashlib
import html
import json
import re
from pathlib import Path
import sys

from markdown_it import MarkdownIt

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent))
from plain_language import assets, attach_explanations, load_sections, markdown_guide, reader_intro


def render():
    source = (ROOT / "paper.md").read_text()
    # The designed title block supplies the manuscript's H1 and front matter.
    first_section = re.search(r"^## ", source, re.M)
    if not first_section:
        raise ValueError("Manuscript requires an abstract or first section")
    source = source[first_section.start():]
    # Literal threshold stars inside HTML math must not pair as Markdown emphasis.
    source = source.replace('<sub>*</sub>', '<sub>&#42;</sub>')
    media = (ROOT / "media.html").read_text()
    def inline_svg(match):
        return (ROOT / "figures" / match[1]).read_text()
    media = re.sub(r"<!-- INLINE:([a-z-]+(?:\.mobile)?\.svg) -->", inline_svg, media)
    def downloadable_svg(match):
        encoded = base64.b64encode((ROOT / "figures" / match[1]).read_bytes()).decode()
        return f'href="data:image/svg+xml;base64,{encoded}" download="{match[1]}"'
    media = re.sub(r'href="figures/([a-z-]+(?:\.mobile)?\.svg)" download', downloadable_svg, media)
    sections = dict(re.findall(
        r"<!-- MEDIA:([\w-]+):start -->(.*?)<!-- MEDIA:\1:end -->",
        media, re.S))
    expected = {"causal-map", "discovery-takeover", "integration", "replication"}
    if set(sections) != expected:
        raise ValueError(f"Figure fragments differ: {set(sections) ^ expected}")
    md = MarkdownIt("commonmark", {"html": True}).enable("table")
    for key in expected:
        marker = f"<!-- FIGURE:{key} -->"
        if source.count(marker) != 1:
            raise ValueError(f"Expected one placement of {marker}")
        # Keep the manuscript's numbered caption inside the figure so print
        # cannot strand it on the next page or duplicate the component caption.
        placement = re.search(re.escape(marker) + r"\n\n(\*\*Figure[^\n]+)", source)
        if not placement:
            raise ValueError(f"Missing numbered manuscript caption: {key}")
        fragment = sections[key].strip()
        start = fragment.index("<figcaption>")
        end = fragment.index("</figcaption>", start) + len("</figcaption>")
        old_caption = fragment[start:end]
        download = re.search(r'<a class="hw-download"[^>]+>[^<]+</a>', old_caption)
        caption = md.renderInline(placement[1])
        if download:
            caption += " " + download[0] + "."
        fragment = fragment[:start] + "<figcaption>" + caption + "</figcaption>" + fragment[end:]
        source = source[:placement.start()] + fragment + source[placement.end():]

    tokens = md.parse(source)
    toc = []
    used = set()
    for i, token in enumerate(tokens):
        if token.type != "heading_open":
            continue
        label = tokens[i + 1].content
        slug = re.sub(r"[^a-z0-9]+", "-", label.lower()).strip("-")
        if slug in used:
            raise ValueError(f"Duplicate section slug: {slug}")
        used.add(slug)
        token.attrSet("id", slug)
        if token.tag == "h2":
            toc.append((slug, label))
    body = md.renderer.render(tokens, md.options, {})
    entries = load_sections(ROOT)
    body = reader_intro(len(entries), ROOT.name) + attach_explanations(body, entries)
    body = body.replace("<table>", '<div class="hw-table" role="region" aria-label="Research comparison table" tabindex="0"><table>')
    body = body.replace("</table>", "</table></div>")
    nav = "\n".join(f'<a href="#{slug}">{html.escape(label)}</a>' for slug, label in toc)
    explanation_css, explanation_js = assets()
    css = (ROOT / "paper.css").read_text() + "\n" + (ROOT / "media.css").read_text() + "\n" + explanation_css
    js = (ROOT / "media.js").read_text() + "\n" + explanation_js
    if "</script" in js.lower() or "</style" in css.lower():
        raise ValueError("Unsafe inline asset closing tag")
    word_count = len(re.findall(r"\b[\w’-]+\b", (ROOT / "paper.md").read_text()))
    digest = hashlib.sha256((ROOT / "paper.md").read_bytes()).hexdigest()
    schema = json.dumps({
        "@context": "https://schema.org", "@type": "ScholarlyArticle",
        "headline": "The Heritable Whole", "alternativeHeadline": "A causal framework for computational life",
        "datePublished": "2026-10-09", "version": "1.0",
        "url": "https://physproof.thisness.us/heritable-whole",
        "description": "A critical research synthesis and proposed intervention framework separating replication, establishment, integration and hereditary persistence.",
        "isAccessibleForFree": True, "inLanguage": "en", "creativeWorkStatus": "Research synthesis and proposal; not peer reviewed",
    })
    page = f'''<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#f6f3ec">
<title>The Heritable Whole · PhysProof</title>
<meta name="description" content="When does a collection become an inheritable whole? A causal framework for computational life, with interactive models, critical source analysis and a formalization roadmap.">
<link rel="canonical" href="https://physproof.thisness.us/heritable-whole">
<meta property="og:title" content="The Heritable Whole">
<meta property="og:description" content="A causal framework for computational life. Replication, takeover, integration and inheritance are different tests.">
<meta property="og:type" content="article">
<meta property="og:url" content="https://physproof.thisness.us/heritable-whole">
<script type="application/ld+json">{schema}</script>
<style>{css}</style></head>
<body class="hw-paper">
<a class="hw-skip" href="#manuscript">Skip to the manuscript</a>
<div class="hw-progress" aria-hidden="true"><span id="hw-progress-fill"></span></div>
<div class="hw-publication">
<header class="hw-hero">
<p class="hw-kicker"><a href="/papers">PhysProof / Companion papers</a><span>09 October 2026 · Version 1.0</span></p>
<div class="hw-title-grid"><div><p class="hw-series">Computation · Evolution · Causal inference</p>
<h1>The Heritable<br><em>Whole</em></h1>
<p class="hw-subtitle">A causal framework for computational life</p></div>
<aside class="hw-thesis"><span class="hw-thesis-label">The question</span><p>When does a collection<br>become something<br>that can inherit<br><em>being one?</em></p><span class="hw-thesis-line"></span><p class="hw-thesis-note">Separate the appearance of a replicator from the persistence of an integrated organization.</p></aside></div>
<div class="hw-meta"><p>PhysProof research synthesis · prepared with Codex</p><p>Critical synthesis + proposed methods · Not peer reviewed</p></div>
<div class="hw-actions" aria-label="Paper tools"><a href="#manuscript">Read the paper <span aria-hidden="true">↓</span></a><a href="#hw-guide">Explore the figures</a><a href="/heritable-whole/paper.pdf" download>Download PDF</a><button type="button" id="hw-print">Print</button><a href="/heritable-whole/paper.md" download>Manuscript source</a></div>
</header>
<section class="hw-guide" id="hw-guide" aria-labelledby="hw-guide-title"><div><p class="hw-series">A reader’s guide</p><h2 id="hw-guide-title">Four questions.<br> Different evidence.</h2><p>The diagrams are explanatory models. Their controls generate hypothetical values, not measurements from a new experiment.</p></div>
<div class="hw-guide-links"><a href="#hw-causal-map"><span>01</span><div><strong>What are we measuring?</strong><small>Distinct claims need distinct evidence.</small></div></a><a href="#hw-replication"><span>02</span><div><strong>More copies, or more novelty?</strong><small>Step through an abstract copying model.</small></div></a><a href="#hw-integration"><span>03</span><div><strong>Do the parts form a whole?</strong><small>Separate, reassemble, then transmit.</small></div></a><a href="#hw-discovery-takeover"><span>04</span><div><strong>Appearance or spread?</strong><small>Vary discovery and growth independently.</small></div></a></div></section>
<div class="hw-layout"><aside class="hw-toc"><p class="hw-series">In this paper</p><nav aria-label="Paper contents">{nav}<a href="#hw-interview">Source interview</a><a href="#hw-materials">Research materials</a></nav><p class="hw-reading-time">Approx. {max(1, round(word_count / 230))} min read<br>Four interactive figures</p></aside>
<main id="manuscript" class="hw-manuscript">{body}
<section class="hw-interview" id="hw-interview"><p class="hw-series">Primary media / Context</p><h2>The source interview</h2><p>Blaise Agüera y Arcas speaks with Big Think about computation, evolution and increasing complexity. This interview motivated the research; the paper evaluates its claims against primary literature.</p>
<div class="hw-video" id="hw-video"><div><span class="hw-play-icon" aria-hidden="true">▶</span><p>The engines behind 4 billion years<br>of increasing complexity</p><button type="button" id="hw-load-video">Load the Big Think interview</button><small>Loads a YouTube privacy-enhanced player only when selected.</small></div></div>
<p class="hw-video-links"><a href="https://www.youtube.com/watch?v=9zJL0l99ejQ" rel="noreferrer">Open the original video ↗</a> <a href="https://bigthink.com/series/full-interview/agi-life-consciousness/" rel="noreferrer">Publisher transcript ↗</a></p><p class="hw-source-note">The intake used the publisher’s transcript and video metadata. Captions were unavailable for independent retrieval; chapter times are navigation anchors, not verified quotation timestamps.</p></section>
<section id="hw-materials" class="hw-materials"><p class="hw-series">Inspectable provenance</p><h2>Research materials</h2><p>Follow the evidence from source to claim, and distinguish published observations from proposed tests.</p><div class="hw-material-links"><a href="/heritable-whole/bibliography.json" download>Source ledger <span>JSON ↗</span></a><a href="/heritable-whole/claim-audit.json" download>Claim audit <span>JSON ↗</span></a><a href="/heritable-whole/paper.md" download>Full manuscript <span>Markdown ↗</span></a><a href="/glossary#heritable-whole">Glossary <span>Definition ↗</span></a></div><details><summary>Edition fingerprint</summary><p>SHA-256 of the manuscript source:</p><code class="hw-fingerprint">{digest}</code><p>The page is generated from the manuscript and local visual assets. Browser controls illustrate mathematical assumptions; they do not add empirical results.</p></details></section>
</main></div>
<footer class="hw-footer"><a href="/papers">← All PhysProof papers</a><p>The Heritable Whole · Research synthesis and proposal · 2026</p><a href="#">Back to the beginning ↑</a></footer></div>
<script>{js}</script><script>
(function() {{
  'use strict';
  document.getElementById('hw-print').addEventListener('click', function() {{ window.print(); }});
  document.getElementById('hw-load-video').addEventListener('click', function() {{
    var frame = document.createElement('iframe');
    frame.src = 'https://www.youtube-nocookie.com/embed/9zJL0l99ejQ';
    frame.title = 'Big Think interview with Blaise Agüera y Arcas';
    frame.allow = 'accelerometer; encrypted-media; gyroscope; picture-in-picture';
    frame.allowFullscreen = true; frame.referrerPolicy = 'strict-origin-when-cross-origin';
    document.getElementById('hw-video').replaceChildren(frame);
  }});
  var fill = document.getElementById('hw-progress-fill');
  function progress() {{ var total = document.documentElement.scrollHeight - innerHeight; fill.style.width = (total > 0 ? Math.min(100, scrollY / total * 100) : 100) + '%'; }}
  addEventListener('scroll', progress, {{passive:true}}); addEventListener('resize', progress); progress();
  if ('IntersectionObserver' in window) {{
    var links = Array.from(document.querySelectorAll('.hw-toc nav a'));
    var observer = new IntersectionObserver(function(entries) {{ entries.forEach(function(entry) {{ if (entry.isIntersecting) {{ links.forEach(function(a) {{ var active = a.hash === '#' + entry.target.id; a.classList.toggle('hw-active', active); if (active) a.setAttribute('aria-current','location'); else a.removeAttribute('aria-current'); }}); }} }}); }}, {{rootMargin:'-10% 0px -75% 0px'}});
    document.querySelectorAll('.hw-manuscript h2[id]').forEach(function(h) {{ observer.observe(h); }});
  }}
}})();
</script></body></html>'''
    for name in expected:
        page = page.replace(f'href="#hw-{name}"', f'href="#fig-{name}"')
    return page


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--rendering-pdf", action="store_true", help="Used by render-pdf.mjs while replacing the print edition")
    args = parser.parse_args()
    output = render()
    guide = markdown_guide(ROOT, load_sections(ROOT))
    target = ROOT / "index.html"
    if not args.rendering_pdf:
        receipt_path, pdf_path = ROOT / "pdf-receipt.json", ROOT / "paper.pdf"
        if not receipt_path.exists() or not pdf_path.exists():
            raise SystemExit("Print edition missing: run node Papers/heritable-whole/render-pdf.mjs")
        receipt = json.loads(receipt_path.read_text())
        expected_hashes = {
            "html_sha256": hashlib.sha256(output.encode()).hexdigest(),
            "manuscript_sha256": hashlib.sha256((ROOT / "paper.md").read_bytes()).hexdigest(),
            "renderer_sha256": hashlib.sha256((ROOT / "render-pdf.mjs").read_bytes()).hexdigest(),
            "pdf_sha256": hashlib.sha256(pdf_path.read_bytes()).hexdigest(),
        }
        if any(receipt.get(key) != value for key, value in expected_hashes.items()):
            raise SystemExit("Print edition is stale: run node Papers/heritable-whole/render-pdf.mjs")
    if args.check:
        if not target.exists() or target.read_text() != output:
            raise SystemExit("Reading edition is stale: run build.py")
        if (ROOT / 'plain-language.md').read_text() != guide:
            raise SystemExit('Plain-language download is stale: run build.py')
        print("Reading edition matches manuscript, visual assets and all plain-language explanations.")
    else:
        target.write_text(output)
        (ROOT / 'plain-language.md').write_text(guide)
        print(f"Built {target}: {len(output.encode()):,} bytes")


if __name__ == "__main__":
    main()
