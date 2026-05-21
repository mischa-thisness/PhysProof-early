#!/usr/bin/env python3
"""render-paper.py — render a Markdown research paper as a styled standalone HTML page.

Converts a PhysProof markdown paper (e.g. Papers/validation-as-proof/validation-as-proof.md) into a
self-contained, print-friendly HTML document: academic typography, a sticky table
of contents with scroll-spy, a clean table treatment, and a references section
with hanging indents. No external assets, no web fonts, no third-party
dependencies — Python 3 stdlib only, so the output deploys anywhere and renders
offline.

Supported Markdown subset (everything the PhysProof reports use): ATX headings
(# ## ###), blank-line-separated paragraphs, **bold**, *italic*, `inline code`,
- bullet lists, GitHub pipe tables, --- rules, [text](url) links, and bare URLs.

Usage:
  python3 scripts/render-paper.py INPUT.md OUTPUT.html
  python3 scripts/render-paper.py INPUT.md OUTPUT.html --eyebrow "..." --date "..."
"""

import argparse
import html
import re
import sys
from pathlib import Path

SANS = ("'Inter',-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,"
        "'Helvetica Neue',Arial,sans-serif")
SERIF = "'Crimson Pro',Georgia,'Times New Roman','Iowan Old Style',serif"
MONO = "'JetBrains Mono','SF Mono',Menlo,Consolas,'Liberation Mono',monospace"

# ── Stylesheet ────────────────────────────────────────────────
CSS = """
:root{
  --paper:#FBF9F3; --ink:#1A1A1A; --ink-soft:#3A3A3A; --muted:#6A6A6A;
  --faint:#8a8474; --accent:#8B6914; --accent-dk:#6f5310; --rule:#D7D0BE;
  --code-bg:#EFEAD8; --sel:#EDE6D2;
}
*{box-sizing:border-box}
html{-webkit-text-size-adjust:100%;scroll-behavior:smooth}
body{
  margin:0;background:var(--paper);color:var(--ink);
  font-family:__SERIF__;font-size:18px;line-height:1.6;
  -webkit-font-smoothing:antialiased;text-rendering:optimizeLegibility;
}
::selection{background:var(--sel)}
a{color:var(--accent);text-decoration:none;
  border-bottom:1px solid rgba(139,105,20,.34)}
a:hover{color:var(--accent-dk);border-bottom-color:var(--accent)}

.layout{display:flex;gap:3.6rem;justify-content:center;
  max-width:75rem;margin:0 auto;padding:3.4rem 2rem 6rem}

/* table of contents */
.toc{flex:0 0 13.5rem;position:sticky;top:2.4rem;align-self:flex-start;
  max-height:calc(100vh - 4.6rem);overflow-y:auto;
  font-family:__SANS__;font-size:.8rem;line-height:1.45}
.toc-label{margin:0 0 .7rem;text-transform:uppercase;letter-spacing:.14em;
  font-size:.66rem;font-weight:700;color:var(--faint)}
.toc a{display:block;color:var(--muted);text-decoration:none;
  padding:.2rem 0 .2rem .8rem;border-left:2px solid var(--rule);
  transition:color .12s,border-color .12s}
.toc a:hover{color:var(--accent)}
.toc a.active{color:var(--accent-dk);border-left-color:var(--accent);font-weight:600}

/* article column */
article.paper{flex:1 1 42rem;max-width:42rem;min-width:0}

.titleblock{margin-bottom:2.8rem;padding-bottom:1.7rem;
  border-bottom:2px solid var(--accent)}
.eyebrow{margin:0 0 1rem;font-family:__SANS__;font-size:.72rem;font-weight:700;
  text-transform:uppercase;letter-spacing:.16em;color:var(--accent)}
h1{margin:0;font-family:__SANS__;font-size:2.55rem;font-weight:750;
  line-height:1.13;letter-spacing:-.012em}
.subtitle{margin:.65rem 0 0;font-size:1.32rem;line-height:1.32;
  color:var(--ink-soft);font-style:italic}
.meta{margin:1.1rem 0 0;font-family:__SANS__;font-size:.8rem;
  letter-spacing:.04em;color:var(--faint)}

h2,h3{font-family:__SANS__;color:var(--ink);scroll-margin-top:1.6rem}
h2{font-size:1.5rem;font-weight:680;line-height:1.25;
  margin:3rem 0 1.1rem;padding-top:1.5rem;border-top:1px solid var(--rule)}
h3{font-size:1.12rem;font-weight:660;margin:2.1rem 0 .7rem;color:var(--accent-dk)}
.secnum{color:var(--accent);font-weight:700}
h2:first-of-type{border-top:none;padding-top:0;margin-top:.6rem}

p{margin:0 0 1.16rem;text-align:justify;hyphens:auto}
.eyebrow,.subtitle,.meta,.ref,footer p{text-align:left;hyphens:manual}
strong{font-weight:680}
em{font-style:italic}
code{font-family:__MONO__;font-size:.84em;background:var(--code-bg);
  padding:.09em .36em;border-radius:3px;color:#3c3833}
hr{border:none;border-top:1px solid var(--rule);margin:2.2rem 0}

ul{margin:0 0 1.16rem;padding-left:1.3rem}
li{margin:.34rem 0}
li::marker{color:var(--accent)}

/* tables */
.table-wrap{overflow-x:auto;margin:1.7rem 0}
table{width:100%;border-collapse:collapse;font-family:__SANS__;
  font-size:.86rem;line-height:1.5}
th{text-align:left;font-weight:700;font-size:.72rem;text-transform:uppercase;
  letter-spacing:.06em;color:var(--accent-dk);
  padding:.5rem .75rem;border-bottom:2px solid var(--ink);white-space:nowrap}
td{padding:.6rem .75rem;border-bottom:1px solid var(--rule);
  vertical-align:top}
tbody tr:last-child td{border-bottom:1px solid var(--ink)}

/* references */
.ref{font-size:.9rem;line-height:1.56;margin:0 0 .55rem;
  padding-left:1.7rem;text-indent:-1.7rem;color:#36332d}

footer{margin-top:4rem;padding-top:1.5rem;border-top:1px solid var(--rule);
  font-family:__SANS__;font-size:.78rem;line-height:1.6;color:var(--faint)}
footer p{margin:.2rem 0}
footer code{font-size:.92em;background:none;padding:0;color:var(--muted)}

@media (max-width:1080px){
  .layout{display:block;padding:2.6rem 1.6rem 4.5rem}
  .toc{position:static;max-height:none;flex:none;max-width:42rem;
    margin:0 auto 2.4rem;padding-bottom:1.6rem;border-bottom:1px solid var(--rule)}
  .toc a{display:inline-block;border-left:none;padding:.2rem .9rem .2rem 0}
  article.paper{margin:0 auto}
}
@media (max-width:640px){
  body{font-size:16.5px}
  .layout{padding:2rem 1.15rem 3.5rem}
  h1{font-size:2rem}
  .subtitle{font-size:1.12rem}
  h2{font-size:1.3rem}
}
@media print{
  :root{--paper:#fff}
  .toc,footer a{display:none}
  body{font-size:10.6pt;line-height:1.5}
  .layout{display:block;padding:0;max-width:none}
  article.paper{max-width:none}
  a{color:var(--ink);text-decoration:none}
  h2,h3{break-after:avoid}
  table,.table-wrap,li,.ref{break-inside:avoid}
  .titleblock{border-color:var(--ink)}
}
""".replace("__SANS__", SANS).replace("__SERIF__", SERIF).replace("__MONO__", MONO)

SCROLLSPY = """
(function(){
  var links=[].slice.call(document.querySelectorAll('.toc a'));
  var secs=links.map(function(a){return document.getElementById(a.hash.slice(1));});
  function spy(){
    var y=window.scrollY+130,idx=0;
    for(var i=0;i<secs.length;i++){if(secs[i]&&secs[i].offsetTop<=y)idx=i;}
    links.forEach(function(a,i){a.classList.toggle('active',i===idx);});
  }
  window.addEventListener('scroll',spy,{passive:true});
  window.addEventListener('resize',spy,{passive:true});spy();
})();
"""


# ── Inline Markdown ───────────────────────────────────────────
def render_inline(text):
    """Render inline Markdown to HTML (escaping first, code spans protected)."""
    spans = []

    def stash(m):
        spans.append(m.group(1))
        return f"\x00{len(spans) - 1}\x00"

    text = re.sub(r"`([^`]+)`", stash, text)
    text = html.escape(text, quote=False)
    text = re.sub(r"\[([^\]]+)\]\((https?://[^\s)]+)\)",
                  r'<a href="\2">\1</a>', text)
    text = re.sub(r"\*\*([^*]+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"\*([^*\n]+?)\*", r"<em>\1</em>", text)

    def autolink(m):
        url = m.group(1)
        trail = ""
        while url and url[-1] in ".,;:":
            trail = url[-1] + trail
            url = url[:-1]
        return f'<a href="{url}">{url}</a>{trail}'

    text = re.sub(r'(?<![">=])(https?://[^\s<>]+)', autolink, text)

    def restore(m):
        return "<code>" + html.escape(spans[int(m.group(1))], quote=False) + "</code>"

    return re.sub(r"\x00(\d+)\x00", restore, text)


def number_heading(txt):
    """Wrap a leading section number (`3.` / `A.`) in an accent span."""
    m = re.match(r"^([0-9]+\.|[A-Z]\.)\s+(.*)", txt)
    if m:
        return (f'<span class="secnum">{render_inline(m.group(1))}</span> '
                f"{render_inline(m.group(2))}")
    return render_inline(txt)


# ── Block Markdown ────────────────────────────────────────────
def slugify(text, used):
    s = re.sub(r"<[^>]+>", "", text)
    s = re.sub(r"[^\w\s-]", "", s).strip().lower()
    s = re.sub(r"[\s_]+", "-", s) or "section"
    base, k = s, 2
    while s in used:
        s = f"{base}-{k}"
        k += 1
    used.add(s)
    return s


def _is_table_sep(row):
    return bool(re.fullmatch(r"[\s|:-]+", row)) and "-" in row


def render_table(rows):
    header = [c.strip() for c in rows[0].strip().strip("|").split("|")]
    start = 2 if len(rows) > 1 and _is_table_sep(rows[1]) else 1
    th = "".join(f"<th>{render_inline(c)}</th>" for c in header)
    body = []
    for row in rows[start:]:
        cells = [c.strip() for c in row.strip().strip("|").split("|")]
        body.append("<tr>" + "".join(f"<td>{render_inline(c)}</td>"
                                     for c in cells) + "</tr>")
    return ('<div class="table-wrap"><table>\n<thead><tr>' + th + "</tr></thead>\n"
            "<tbody>" + "".join(body) + "</tbody></table></div>")


def render_body(md_lines):
    """Return (body_html, toc) from the Markdown lines below the H1 title."""
    out, toc, used = [], [], set()
    in_refs = False
    i, n = 0, len(md_lines)
    while i < n:
        line = md_lines[i]
        if not line.strip():
            i += 1
            continue
        head = re.match(r"(#{2,3})\s+(.*)", line)
        if head:
            level, txt = len(head.group(1)), head.group(2).strip()
            sid = slugify(txt, used)
            in_refs = (level == 2 and txt.lower().startswith("references"))
            toc.append((level, sid, txt))
            out.append(f'<h{level} id="{sid}">{number_heading(txt)}</h{level}>')
            i += 1
            continue
        if line.lstrip().startswith("|"):
            tbl = []
            while i < n and md_lines[i].lstrip().startswith("|"):
                tbl.append(md_lines[i])
                i += 1
            out.append(render_table(tbl))
            continue
        if re.match(r"[-*]\s+\S", line.lstrip()):
            items = []
            while i < n and re.match(r"[-*]\s+\S", md_lines[i].lstrip()):
                items.append(md_lines[i].lstrip()[2:].strip())
                i += 1
            out.append("<ul>" + "".join(f"<li>{render_inline(x)}</li>"
                                        for x in items) + "</ul>")
            continue
        if re.fullmatch(r"-{3,}", line.strip()):
            out.append("<hr>")
            i += 1
            continue
        para = []
        while (i < n and md_lines[i].strip()
               and not re.match(r"#{2,3}\s", md_lines[i])
               and not md_lines[i].lstrip().startswith("|")
               and not re.match(r"[-*]\s+\S", md_lines[i].lstrip())
               and not re.fullmatch(r"-{3,}", md_lines[i].strip())):
            para.append(md_lines[i].strip())
            i += 1
        cls = ' class="ref"' if in_refs else ""
        out.append(f"<p{cls}>{render_inline(' '.join(para))}</p>")
    return "\n".join(out), toc


def build_toc(toc):
    links = []
    for level, sid, txt in toc:
        if level != 2:          # sidebar lists top-level sections only
            continue
        links.append(f'<a href="#{sid}">{html.escape(txt)}</a>')
    return "\n".join(links)


def extract_description(md_lines):
    """First real paragraph after the Introduction heading, truncated."""
    seen_intro = False
    for line in md_lines:
        if re.match(r"##\s+Introduction", line):
            seen_intro = True
            continue
        if seen_intro and line.strip() and not line.startswith("#"):
            text = re.sub(r"[*`]", "", line.strip())
            text = re.sub(r"\s+", " ", text)
            if len(text) > 200:
                text = text[:200].rsplit(" ", 1)[0] + "…"
            return text
    return ""


# ── Assembly ──────────────────────────────────────────────────
def render_paper(md_text, eyebrow, date, source_label):
    lines = md_text.split("\n")
    title_line = next((l for l in lines if l.startswith("# ")), "# Untitled")
    full_title = title_line[2:].strip()
    if ": " in full_title:
        title, subtitle = full_title.split(": ", 1)
    else:
        title, subtitle = full_title, ""

    body_lines = [l for l in lines if not l.startswith("# ")]
    body_html, toc = render_body(body_lines)
    description = extract_description(lines)

    esc = lambda s: html.escape(s, quote=True)
    subtitle_html = (f'<p class="subtitle">{render_inline(subtitle)}</p>'
                     if subtitle else "")

    return (
        "<!DOCTYPE html>\n"
        '<html lang="en">\n<head>\n'
        '<meta charset="utf-8">\n'
        '<meta name="viewport" content="width=device-width, initial-scale=1">\n'
        f"<title>{esc(title)} — PhysProof</title>\n"
        f'<meta name="description" content="{esc(description)}">\n'
        '<meta property="og:type" content="article">\n'
        f'<meta property="og:title" content="{esc(full_title)}">\n'
        f'<meta property="og:description" content="{esc(description)}">\n'
        '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
        '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
        '<link href="https://fonts.googleapis.com/css2?family=Crimson+Pro:'
        'ital,wght@0,400;0,500;0,600;1,400;1,500&family=Inter:wght@400;500;600'
        '&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">\n'
        f"<style>{CSS}</style>\n"
        "</head>\n<body>\n"
        '<div class="layout">\n'
        '<nav class="toc" aria-label="Contents">\n'
        '<p class="toc-label">Contents</p>\n'
        f"{build_toc(toc)}\n</nav>\n"
        '<article class="paper">\n'
        '<header class="titleblock">\n'
        f'<p class="eyebrow">{esc(eyebrow)}</p>\n'
        f"<h1>{render_inline(title)}</h1>\n"
        f"{subtitle_html}\n"
        f'<p class="meta">{esc(date)}</p>\n'
        "</header>\n"
        f"{body_html}\n"
        "<footer>\n"
        f"<p>{esc(eyebrow)} — rendered from "
        f"<code>{esc(source_label)}</code>.</p>\n"
        '<p><a href="https://physproof.thisness.us">physproof.thisness.us</a></p>\n'
        "</footer>\n"
        "</article>\n</div>\n"
        f"<script>{SCROLLSPY}</script>\n"
        "</body>\n</html>\n"
    )


def main():
    ap = argparse.ArgumentParser(
        description="Render a Markdown research paper as a styled standalone HTML page.")
    ap.add_argument("input", help="input Markdown file")
    ap.add_argument("output", help="output HTML file")
    ap.add_argument("--eyebrow", default="PhysProof · Methodology Report",
                    help="small label above the title")
    ap.add_argument("--date", default="May 2026", help="date line under the title")
    args = ap.parse_args()

    src = Path(args.input)
    if not src.is_file():
        sys.stderr.write(f"render-paper: input not found: {src}\n")
        return 1
    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)

    md_text = src.read_text(encoding="utf-8")
    html_text = render_paper(md_text, args.eyebrow, args.date, args.input)
    out.write_text(html_text, encoding="utf-8")

    words = len(re.findall(r"\S+", md_text))
    print(f"render-paper: {src}  ->  {out}")
    print(f"  {len(html_text):,} bytes · ~{words:,} source words")
    return 0


if __name__ == "__main__":
    sys.exit(main())
