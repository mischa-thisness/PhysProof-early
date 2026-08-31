#!/usr/bin/env python3
"""export-papers-html.py -- Export .papers-db entries as self-contained HTML files in Papers/.

Each file includes inline CSS, KaTeX CSS/JS from CDN, and the auto-render script.
Ready to open in any browser with no server needed.

Usage:
    python3 scripts/export-papers-html.py          # export all papers
    python3 scripts/export-papers-html.py --clean   # remove Papers/ first
"""

import collections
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


# ---------------------------------------------------------------------------
# The `<`-in-math class (s894 measured it, s895 wrote the rule).
#
# A raw `<` inside a math span is read by the HTML parser as a tag opener
# BEFORE KaTeX ever sees the text, so it swallows markup until the next `>`.
# In MatrixLieGroup that ate a formula and the sentence after it:
#   $$...\big(\{(i,j): i<j\} \sqcup ...$$   rendered as
#   "\mathrm{SUBasisIndex}(n) \;=\; \big(\{(i,j): i recording, respectively, ..."
# Invisible to a delimiter-balance check, because the delimiters ARE balanced.
#
# s894 declined to fix it because the population was not uniform and named the
# missing piece exactly: "separating intentional HTML from an unescaped
# comparison operator needs a rule nobody has written yet". This is that rule,
# and it is small because the measured population is small. All 33 tag-shaped
# `<` inside math were read at source:
#
#   29  comparison operators   i<j · k<m · r'<r · \sum_{i<2n} · 0<C · a<b
#                              · I<J<K · 0<m · \prod_{i<j}          15 files
#    4  DELIBERATE markup      \text{<code>nagata_strictly_above_sql</code>}
#                              and its </code> partner    HeisenbergMetrologyTest
#
# THE RULE: inside a math span, a tag-shaped `<` is left alone iff it opens a
# recognized inline HTML tag from the allowlist below; every other one becomes
# `\lt` (a KaTeX/MathJax macro, so the character never reaches the HTML
# parser). A `<` followed by whitespace or an operator is not tag-shaped and
# the browser never mistook it for markup, so it is left alone too — the fix
# stays exactly as wide as the defect.
_REWRITE_COUNTS = collections.Counter()

_MATH_SPAN_RE = re.compile(r"\$\$.*?\$\$|\$[^$\n]*?\$|\\\[.*?\\\]|\\\(.*?\\\)", re.S)

# Inline tags a paper writer might legitimately place inside \text{...}.
_HTML_TAG_RE = re.compile(
    r"</?(?:code|kbd|var|samp|sub|sup|em|strong|b|i|u|span|br)\b[^<>]*/?>")

_TAGISH_LT_RE = re.compile(r"<(?=[A-Za-z/])")


def _escape_lt_in_span(span: str) -> str:
    """Escape tag-shaped `<` in one math span, preserving allowlisted HTML."""
    out, cursor = [], 0
    for tag in _HTML_TAG_RE.finditer(span):
        out.append(_TAGISH_LT_RE.sub(r"\\lt ", span[cursor:tag.start()]))
        out.append(tag.group(0))          # a real tag: leave it exactly alone
        cursor = tag.end()
    out.append(_TAGISH_LT_RE.sub(r"\\lt ", span[cursor:]))
    return "".join(out)


def escape_math_lt(paper: str) -> str:
    """Apply the `<`-in-math rule to every math span. Idempotent.

    Idempotent because the replacement is `\\lt `, which contains no `<`, and
    because an allowlisted tag is copied through byte-for-byte.
    """
    return _MATH_SPAN_RE.sub(lambda m: _escape_lt_in_span(m.group(0)), paper or "")


# A bare `\end{}` / `\begin{}` names no environment and is never valid TeX, so
# KaTeX aborts the whole span: CouplingUnification's unification condition
# rendered as a red ParseError box on the published page ("Expected 'EOF', got
# '\end'"). ONE instance across all 235 papers — a one-off, not a class — but
# it is stripped here rather than in `.papers-db` because `.papers-db` is a
# generated artifact and a hand-fix there leaves nothing to catch a recurrence
# the next time `make papers` runs. Nothing can be lost: the delimiter carries
# no content, and the formula around this one is complete without it.
_EMPTY_ENV_RE = re.compile(r"\\(?:begin|end)\{\s*\}")


def normalize_katex(paper: str) -> str:
    """Rewrite generated TeX that KaTeX cannot render. Idempotent.

    Three rewrites, all measured in META/papers-render-audit-2026-08-30.md:
    `psmallmatrix` (a mathtools environment KaTeX does not implement, 4
    instances / 2 files), the `<`-in-math class documented above
    `escape_math_lt` (29 instances / 15 files), and the bare empty environment
    above (1 instance / 1 file).

    Every rewrite is counted into `_REWRITE_COUNTS` so `main()` can print its
    own footprint — a silent transform over 235 published pages is exactly the
    kind of thing that becomes invisible and then unauditable.
    """
    text = paper or ""

    before = len(_PSMALLMATRIX_RE.findall(text))
    text = _PSMALLMATRIX_RE.sub(
        lambda m: r"\left(\begin{smallmatrix}" + m.group(1) + r"\end{smallmatrix}\right)",
        text)
    _REWRITE_COUNTS["psmallmatrix"] += before

    lt_before = _count_tagish_lt_in_math(text)
    text = escape_math_lt(text)
    _REWRITE_COUNTS["lt_in_math"] += lt_before - _count_tagish_lt_in_math(text)

    empty = len(_EMPTY_ENV_RE.findall(text))
    text = _EMPTY_ENV_RE.sub("", text)
    _REWRITE_COUNTS["empty_env"] += empty

    return text


def _count_tagish_lt_in_math(text: str) -> int:
    """How many tag-shaped `<` sit inside a math span. The escape's own meter."""
    return sum(len(_TAGISH_LT_RE.findall(m.group(0)))
               for m in _MATH_SPAN_RE.finditer(text))


# ---------------------------------------------------------------------------
# Self-test. Every case below is a real string from .papers-db or the exact
# mutation that would break the rule; `--self-test` is wired into `make papers`
# callers via a non-zero exit.
_SELF_TEST_CASES = [
    # (name, input, expected, why)
    ("comparison-inline",
     r"$i<j$", r"$i\lt j$",
     "MatrixLieGroup: the smallest real instance"),
    ("comparison-display",
     r"$$\big(\{(i,j): i<j\} \sqcup \{(i,j): i<j\}\big)$$",
     r"$$\big(\{(i,j): i\lt j\} \sqcup \{(i,j): i\lt j\}\big)$$",
     "MatrixLieGroup: the formula that was eaten on the live page"),
    # The boundary of the rule, found by this self-test failing on my first
    # expectation. HTML5's tag-open state requires an ASCII LETTER after `<`,
    # so `i<2n` was never a defect and is not one of the 33 — the measurement
    # matched this span on its `<n`, not on its `<2`. Escaping it anyway would
    # be a wider fix than the defect, and both forms render identically, so the
    # rule leaves it. This case exists to keep a later widening honest.
    ("digit-is-not-tag-shaped",
     r"$\sum_{i<2n} = \sum_{j<n}$", r"$\sum_{i<2n} = \sum_{j\lt n}$",
     "PVMIntegration: `<2` is not a tag opener; `<n` is"),
    ("chained",
     r"$$\sum_{I<J<K} x$$", r"$$\sum_{I\lt J\lt K} x$$",
     "SpinNetwork: two operators in one subscript"),
    ("deliberate-code-tag",
     r"$$1 < 1.3 (\text{<code>nagata_strictly_above_sql</code>}),$$",
     r"$$1 < 1.3 (\text{<code>nagata_strictly_above_sql</code>}),$$",
     "HeisenbergMetrologyTest: the ONE deliberate class, untouched"),
    ("space-is-not-tag-shaped",
     r"$a < b$", r"$a < b$",
     "the browser never mistook `< ` for a tag, so the fix does not reach it"),
    ("prose-outside-math",
     "see <code>foo</code> and a<b in prose",
     "see <code>foo</code> and a<b in prose",
     "math-only: prose HTML is the paper writer's, not ours to rewrite"),
    ("empty-env-strip",
     r"$$\alpha_1^{-1} = \alpha_2^{-1}. \end{}$$",
     r"$$\alpha_1^{-1} = \alpha_2^{-1}. $$",
     "CouplingUnification: a bare \\end{} aborts the whole span in KaTeX",
     "normalize"),
    ("mixed-span",
     r"$$0<C \text{ and } \text{<code>x</code>} \text{ and } 0<m$$",
     r"$$0\lt C \text{ and } \text{<code>x</code>} \text{ and } 0\lt m$$",
     "one span carrying both classes: the allowlist must not shadow the escape"),
]


def _self_test() -> int:
    failures = 0
    for case in _SELF_TEST_CASES:
        # A case is (name, src, want, why) against `escape_math_lt`, or
        # (name, src, want, why, "normalize") against the whole pipeline.
        name, src, want, why = case[:4]
        fn = normalize_katex if len(case) > 4 and case[4] == "normalize" else escape_math_lt
        got = fn(src)
        ok = got == want
        # Idempotence is part of the contract: `make papers` re-exports.
        idem = fn(got) == got
        if not ok or not idem:
            failures += 1
            print(f"  FAIL  {name:24s} ({why})")
            if not ok:
                print(f"        want {want!r}")
                print(f"        got  {got!r}")
            if not idem:
                print(f"        NOT IDEMPOTENT: {fn(got)!r}")
        else:
            print(f"  PASS  {name:24s} ({why})")

    # psmallmatrix, the s894 rewrite, still applies and composes with the new one.
    combo = normalize_katex(
        r"$$\begin{psmallmatrix} 1 & 0 \\ 0 & B\end{psmallmatrix}, i<j$$")
    if r"\begin{smallmatrix}" not in combo or r"i\lt j" not in combo:
        failures += 1
        print(f"  FAIL  {'psmallmatrix-compose':24s} -> {combo!r}")
    else:
        print(f"  PASS  {'psmallmatrix-compose':24s} (both rewrites in one span)")

    print(f"\nexport-papers-html self-test: "
          f"{len(_SELF_TEST_CASES) + 1 - failures}/{len(_SELF_TEST_CASES) + 1} passed")
    return 1 if failures else 0


def main():
    if "--self-test" in sys.argv:
        sys.exit(_self_test())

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

    # Say what was rewritten. These transforms change published pages, and a
    # silent one is a transform nobody can audit — the same failure that let
    # `kv_populate_failed` stand for three sessions as though it named a
    # property of the papers. Expected footprint at s895: psmallmatrix=4,
    # lt_in_math=29, empty_env=1. A number that moves without a paper changing
    # is a signal, not noise.
    if _REWRITE_COUNTS:
        summary = " ".join(f"{k}={v}" for k, v in sorted(_REWRITE_COUNTS.items()))
        print(f"  KaTeX rewrites applied: {summary}")


if __name__ == "__main__":
    main()
