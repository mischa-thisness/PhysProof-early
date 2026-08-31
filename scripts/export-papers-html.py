#!/usr/bin/env python3
"""export-papers-html.py -- Export .papers-db entries as self-contained HTML files in Papers/.

Each file includes inline CSS, KaTeX CSS/JS from CDN, and the auto-render script.
Ready to open in any browser with no server needed.

Usage:
    python3 scripts/export-papers-html.py          # export all papers
    python3 scripts/export-papers-html.py --clean   # remove Papers/ first
"""

import json
import os
import re
import sys
from pathlib import Path

PAPERS_DB = ".papers-db"
OUTPUT_DIR = "Papers/modules"

TEMPLATE = """\
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} — PhysProof Paper</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<link rel="stylesheet" href="https://fonts.cdnfonts.com/css/latin-modern-roman">
<style>
:root {{
  --text: #e6e6e6; --text3: #888; --heading-color: #ccc;
  --bg2: #1a1a1a; --border: #333; --border3: #6366f1;
  --amber: #f59e0b; --red: #ef4444; --green: #22c55e;
}}
body {{ background: #0a0a0f; margin: 0; padding: 40px 20px; display: flex; justify-content: center; }}
.paper-body {{
  font-family: 'Latin Modern Roman', Georgia, 'Times New Roman', serif;
  font-size: 16px; line-height: 1.9; color: var(--text);
  counter-reset: thm-counter; max-width: 800px; width: 100%;
}}
.paper-body h2 {{ font-size: 22px; margin: 28px 0 10px; color: var(--heading-color); }}
.paper-body h3 {{ font-size: 17px; margin: 20px 0 8px; color: var(--heading-color); }}
.paper-body p {{ margin: 10px 0; }}
.paper-body code {{ color: #22c55e; background: #1a1a1a; padding: 1px 4px; border-radius: 2px; font-size: 14px; }}
.paper-body .katex-display {{ overflow-x: auto; padding: 6px 0; }}
.thm-env {{
  counter-increment: thm-counter; margin: 20px 0; padding: 14px 18px;
  border-left: 3px solid var(--border3);
  background: color-mix(in srgb, var(--bg2) 50%, transparent);
}}
.thm-theorem, .thm-lemma, .thm-proposition, .thm-corollary {{ font-style: italic; }}
.thm-theorem::before {{ content: "Theorem " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }}
.thm-lemma::before {{ content: "Lemma " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }}
.thm-proposition::before {{ content: "Proposition " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }}
.thm-corollary::before {{ content: "Corollary " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }}
.thm-definition::before {{ content: "Definition " counter(thm-counter) ". "; font-weight: bold; }}
.thm-example::before {{ content: "Example " counter(thm-counter) ". "; font-weight: bold; }}
.thm-remark::before {{ content: "Remark " counter(thm-counter) ". "; font-style: italic; }}
.thm-proof {{ margin: 20px 0; padding: 14px 18px; }}
.thm-proof::before {{ content: "Proof. "; font-style: italic; }}
.thm-proof::after {{ content: "\\25A0"; float: right; color: var(--text3); }}
details.proof-collapsible {{ margin: 20px 0; }}
details.proof-collapsible summary {{
  cursor: pointer; font-style: italic; color: var(--text);
  padding: 8px 18px; list-style: none; user-select: none;
}}
details.proof-collapsible summary::before {{ content: "\\25B6  Proof. "; font-style: italic; }}
details.proof-collapsible[open] summary::before {{ content: "\\25BC  Proof. "; }}
details.proof-collapsible summary::-webkit-details-marker {{ display: none; }}
details.proof-collapsible .proof-content {{ padding: 8px 18px; }}
details.proof-collapsible .proof-content::after {{ content: "\\25A0"; float: right; color: var(--text3); }}
.thm-open-problem {{
  margin: 20px 0; padding: 14px 18px;
  border: 2px solid var(--amber); border-radius: 4px;
  background: color-mix(in srgb, var(--amber) 5%, transparent);
}}
.thm-open-problem::before {{
  content: "OPEN PROBLEM"; display: block; font-weight: 700;
  font-size: 11px; letter-spacing: 0.08em; color: var(--amber); margin-bottom: 6px;
}}
.difficulty-badge {{
  float: right; font-size: 10px; padding: 2px 8px; border-radius: 3px;
  background: color-mix(in srgb, var(--red) 15%, transparent); color: var(--red);
}}
a.paper-xref {{ color: var(--amber); text-decoration: none; border-bottom: 1px dotted var(--amber); }}
a.paper-xref:hover {{ color: var(--text); border-bottom-color: var(--text); }}
.see-also {{ margin: 24px 0 12px; padding: 12px 18px; border-top: 1px solid #333; }}
.see-also-title {{ font-weight: 600; font-size: 13px; color: #888; margin-bottom: 8px; }}
.see-also a {{ display: inline-block; margin: 2px 8px 2px 0; font-size: 13px; }}
.paper-footer {{
  margin-top: 40px; padding-top: 16px; border-top: 1px solid #333;
  font-size: 12px; color: #666; text-align: center;
}}
.paper-footer a {{ color: var(--amber); text-decoration: none; }}
@media (max-width: 600px) {{
  body {{ padding: 20px 12px; }}
  .paper-body {{ font-size: 14px; line-height: 1.7; }}
  .thm-env, .thm-proof, .thm-open-problem {{ padding: 10px 12px; }}
}}
</style>
</head>
<body>
<div class="paper-body">
{content}
<div class="paper-footer">
  <a href="https://physproof.thisness.us/">PhysProof</a> — Formalizing physics from first principles in Lean 4
</div>
</div>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"></script>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"></script>
<script>
document.addEventListener("DOMContentLoaded", function() {{
  var pb = document.querySelector(".paper-body");
  renderMathInElement(pb, {{
    delimiters: [
      {{ left: "$$", right: "$$", display: true }},
      {{ left: "$", right: "$", display: false }}
    ],
    throwOnError: false
  }});
  pb.querySelectorAll(".thm-proof").forEach(function(p) {{
    if (p.innerHTML.length > 400) {{
      var d = document.createElement("details");
      d.className = "proof-collapsible";
      var s = document.createElement("summary");
      s.textContent = "";
      var c = document.createElement("div");
      c.className = "proof-content";
      c.innerHTML = p.innerHTML;
      d.appendChild(s);
      d.appendChild(c);
      p.replaceWith(d);
    }}
  }});
  pb.querySelectorAll("a.paper-xref").forEach(function(a) {{
    a.addEventListener("click", function(e) {{
      var f = a.getAttribute("data-file");
      if (f) {{
        var name = f.replace(/\\//g, "_").replace(".lean", "") + ".html";
        a.href = name;
      }}
    }});
  }});
}});
</script>
</body>
</html>
"""


def path_to_filename(file_path):
    """Convert PhysProof/Analysis/UnboundedOperator/Adjoint.lean -> PhysProof_Analysis_UnboundedOperator_Adjoint.html"""
    return file_path.replace("/", "_").replace(".lean", "") + ".html"


# `psmallmatrix` is `mathtools`, not `amsmath`, and KaTeX does not implement it
# — it has `pmatrix` and `smallmatrix` but not the combination. The generator
# emits it anyway; `grep -r psmallmatrix PhysProof/` returns zero, so this comes
# from the paper writer, not from any Lean docstring.
#
# s894: found by re-auditing the render window the s848 run had recorded as
# `kv_populate_failed`. Four instances across two files
# (CompactSimple x3, SOConnectivity x1) were producing live `.katex-error`
# spans on published pages, invisible for three sessions because a harness
# fault sat in front of them.
#
# The rewrite is exactly what mathtools defines `psmallmatrix` to be.
_PSMALLMATRIX_RE = re.compile(
    r"\\begin\{psmallmatrix\}(.*?)\\end\{psmallmatrix\}", re.S)


def normalize_katex(paper: str) -> str:
    """Rewrite generated TeX that KaTeX cannot render. Idempotent.

    DELIBERATELY NARROW. The other render defect this audit found — a raw `<`
    inside a math span, which the HTML parser reads as a tag opener and which
    ate a formula plus the following sentence in MatrixLieGroup — is NOT fixed
    here, because the population is not uniform. Measured across all 236 module
    papers: 33 tag-shaped `<` inside math across 16 files, and at least one
    class of those is DELIBERATE markup
    (`\\text{<code>nagata_strictly_above_sql</code>}` in
    HeisenbergMetrologyTest), which a blanket escape would break. Separating
    intentional HTML from an unescaped comparison operator needs a rule nobody
    has written yet; until then the count is an upper bound and this function
    leaves it alone rather than guessing. See
    META/papers-render-audit-2026-08-30.md.
    """
    return _PSMALLMATRIX_RE.sub(
        lambda m: r"\left(\begin{smallmatrix}" + m.group(1) + r"\end{smallmatrix}\right)",
        paper or "")


def main():
    clean = "--clean" in sys.argv

    if not os.path.isfile(PAPERS_DB):
        print(f"ERROR: {PAPERS_DB} not found. Run 'make papers' first.", file=sys.stderr)
        sys.exit(1)

    with open(PAPERS_DB) as f:
        db = json.load(f)

    files = db.get("files", {})
    if not files:
        print("No papers in .papers-db.")
        sys.exit(0)

    if clean and os.path.isdir(OUTPUT_DIR):
        for entry in os.listdir(OUTPUT_DIR):
            full = os.path.join(OUTPUT_DIR, entry)
            if os.path.isfile(full) and entry.endswith(".html"):
                os.unlink(full)

    os.makedirs(OUTPUT_DIR, exist_ok=True)

    count = 0
    for file_path, data in sorted(files.items()):
        paper = data.get("paper", "")
        if not paper:
            continue

        label = data.get("label", file_path.split("/")[-1].replace(".lean", ""))
        filename = path_to_filename(file_path)
        html = TEMPLATE.format(title=label, content=normalize_katex(paper))

        out_path = os.path.join(OUTPUT_DIR, filename)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(html)
        count += 1

    # Generate index.html
    index_entries = []
    for file_path, data in sorted(files.items()):
        if not data.get("paper"):
            continue
        label = data.get("label", file_path.split("/")[-1].replace(".lean", ""))
        filename = path_to_filename(file_path)
        index_entries.append(f'<li><a href="{filename}">{label}</a> <span style="color:#666;font-size:12px">— {file_path}</span></li>')

    index_html = f"""<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>PhysProof Papers</title>
<style>
body {{ background:#0a0a0f; color:#e6e6e6; font-family:'Latin Modern Roman',Georgia,serif; padding:40px 20px; max-width:800px; margin:0 auto; }}
h1 {{ font-size:24px; color:#ccc; }}
p {{ color:#888; font-size:14px; }}
ul {{ list-style:none; padding:0; }}
li {{ margin:6px 0; }}
a {{ color:#f59e0b; text-decoration:none; border-bottom:1px dotted #f59e0b; }}
a:hover {{ color:#fff; border-bottom-color:#fff; }}
</style></head><body>
<h1>PhysProof Mathematical Papers</h1>
<p>{count} papers — PhD-level mathematical exposition of formal physics in Lean 4</p>
<ul>
{"".join(index_entries)}
</ul>
<p style="margin-top:30px"><a href="https://physproof.thisness.us/">physproof.thisness.us</a></p>
</body></html>"""

    with open(os.path.join(OUTPUT_DIR, "index.html"), "w") as f:
        f.write(index_html)

    print(f"Exported {count} papers + index.html to {OUTPUT_DIR}/")


if __name__ == "__main__":
    main()
