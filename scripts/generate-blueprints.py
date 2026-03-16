#!/usr/bin/env python3
"""Generate blueprint HTML documents from Lean4 source files.

Parses Lean4 files and produces paper-like HTML blueprints with:
- Module docs as title/abstract/sections
- Doc comments as definition/theorem explanations
- Declarations as formatted headings with type signatures
- Sorry blocks as "Open Problem" callouts
- Section separators as visual breaks

Output: JSON dict mapping file paths to HTML strings, printed to stdout.
Usage: python3 generate-blueprints.py > blueprints.json
"""

import json
import os
import re
import sys
import html

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")

# Load sorry-db for status info
SORRY_DB = {}
sorry_db_path = os.path.join(PROJECT_DIR, ".sorry-db")
if os.path.isfile(sorry_db_path):
    with open(sorry_db_path) as f:
        db = json.load(f)
        for s in db.get("sorrys", []):
            key = s.get("decl_name") or s.get("name", "")
            if key:
                SORRY_DB[key] = s
                # Also store by short name for fallback lookup, but don't
                # overwrite if a full key already claimed that short name
                short = key.split(".")[-1]
                if short not in SORRY_DB:
                    SORRY_DB[short] = s


def esc(text):
    return html.escape(text)


# Lean Unicode → LaTeX mappings
LEAN_TO_LATEX = {
    "∀": r"\forall ", "∃": r"\exists ", "→": r"\to ", "←": r"\leftarrow ",
    "↦": r"\mapsto ", "↔": r"\leftrightarrow ",
    "∨": r"\lor ", "∧": r"\land ", "¬": r"\neg ", "⊢": r"\vdash ",
    "∈": r"\in ", "∉": r"\notin ", "⊆": r"\subseteq ", "⊂": r"\subset ",
    "∪": r"\cup ", "∩": r"\cap ", "∅": r"\emptyset ", "∞": r"\infty ",
    "ℂ": r"\mathbb{C}", "ℝ": r"\mathbb{R}", "ℤ": r"\mathbb{Z}", "ℕ": r"\mathbb{N}",
    "α": r"\alpha ", "β": r"\beta ", "γ": r"\gamma ", "δ": r"\delta ",
    "ε": r"\varepsilon ", "ζ": r"\zeta ", "η": r"\eta ", "θ": r"\theta ",
    "λ": r"\lambda ", "μ": r"\mu ", "ν": r"\nu ", "π": r"\pi ",
    "ρ": r"\rho ", "σ": r"\sigma ", "τ": r"\tau ", "φ": r"\varphi ",
    "ψ": r"\psi ", "ω": r"\omega ",
    "Δ": r"\Delta ", "Σ": r"\Sigma ", "Ω": r"\Omega ", "Φ": r"\Phi ", "Π": r"\Pi ",
    "∫": r"\int ", "∑": r"\sum ", "∏": r"\prod ",
    "⊗": r"\otimes ", "⊕": r"\oplus ", "⋆": r"\star ",
    "‖": r"\|", "⟨": r"\langle ", "⟩": r"\rangle ",
    "≤": r"\le ", "≥": r"\ge ", "≠": r"\ne ",
    "×": r"\times ", "·": r"\cdot ",
    "₀": "_0", "₁": "_1", "₂": "_2", "₃": "_3", "₄": "_4",
    "⁰": "^0", "¹": "^1", "²": "^2", "³": "^3", "⁴": "^4",
}


def lean_to_latex(text):
    """Convert Lean4 Unicode math to LaTeX."""
    s = text
    for uni, tex in LEAN_TO_LATEX.items():
        s = s.replace(uni, tex)
    # Common Lean type names → \operatorname or \text
    s = re.sub(r"\bSubmodule\b", r"\\operatorname{Submodule}", s)
    s = re.sub(r"\bDense\b", r"\\operatorname{Dense}", s)
    s = re.sub(r"\bContinuous\b", r"\\operatorname{Continuous}", s)
    s = re.sub(r"\bType\*", r"\\mathsf{Type}^*", s)
    s = re.sub(r"\bType\b", r"\\mathsf{Type}", s)
    s = re.sub(r"\bProp\b", r"\\mathsf{Prop}", s)
    s = re.sub(r"\bSet\b", r"\\mathsf{Set}", s)
    # Strip Lean namespaces for readability
    s = re.sub(r"PhysProof\.", "", s)
    s = re.sub(r"UnboundedOperator\.", "", s)
    return s


def math_span(tex, display=False):
    """Wrap LaTeX in a KaTeX-renderable span."""
    cls = "bp-math-block" if display else "bp-math"
    escaped_tex = html.escape(tex)
    # Text fallback is the raw tex
    return f'<span class="{cls}" data-tex="{escaped_tex}">{escaped_tex}</span>'


def render_lean_sig_as_latex(sig_text):
    """Convert a Lean type signature into a LaTeX math block."""
    # Strip the keyword and name prefix
    s = sig_text.strip()
    # Remove leading keyword
    s = re.sub(r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s+\S+", "", s).strip()
    # If there's a colon, take from after it
    if " : " in s:
        parts = s.split(" : ", 1)
        params = parts[0].strip()
        ret_type = parts[1].strip()
        # Clean trailing := sorry, by, where
        ret_type = re.sub(r"\s*(:=.*|by\s*$|where\s*$)", "", ret_type).strip()
        if not ret_type:
            return None
        tex = lean_to_latex(ret_type)
        if params and params.startswith("("):
            param_tex = lean_to_latex(params)
            tex = param_tex + " : " + tex
        return tex
    return None


def parse_lean_file(filepath):
    """Parse a Lean file into structured blocks."""
    with open(filepath, "r") as f:
        content = f.read()
    lines = content.split("\n")
    blocks = []
    i = 0

    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        # @dashboard block with --- body: /- @dashboard ... --- <body> -/
        if stripped == "/- @dashboard":
            dash_lines = []
            i += 1
            while i < len(lines) and not lines[i].strip().endswith("-/"):
                dash_lines.append(lines[i])
                i += 1
            # Include the closing line (minus the -/)
            if i < len(lines):
                last = lines[i].strip()
                if last != "-/":
                    dash_lines.append(last[:-2])
            full = "\n".join(dash_lines)
            # Split on --- to extract body
            parts = re.split(r'\n---\s*\n', full, maxsplit=1)
            if len(parts) > 1:
                blocks.append(("module_doc", parts[1].rstrip()))
            i += 1
            continue

        # Module-level doc: /-! ... -/ (legacy fallback)
        if stripped.startswith("/-!"):
            doc = []
            if stripped == "/-!":
                i += 1
                while i < len(lines) and not lines[i].strip().endswith("-/"):
                    doc.append(lines[i])
                    i += 1
            else:
                # Single line or start
                rest = stripped[3:]
                if rest.endswith("-/"):
                    doc.append(rest[:-2])
                else:
                    doc.append(rest)
                    i += 1
                    while i < len(lines) and not lines[i].strip().endswith("-/"):
                        doc.append(lines[i])
                        i += 1
            blocks.append(("module_doc", "\n".join(doc)))
            i += 1
            continue

        # Doc comment: /-- ... -/
        if stripped.startswith("/--"):
            doc = []
            if stripped.endswith("-/") and len(stripped) > 6:
                doc.append(stripped[3:-2].strip())
            else:
                rest = stripped[3:].strip()
                if rest:
                    doc.append(rest)
                i += 1
                while i < len(lines) and not lines[i].strip().endswith("-/"):
                    doc.append(lines[i].strip())
                    i += 1
                if i < len(lines):
                    last = lines[i].strip()
                    if last != "-/":
                        doc.append(last[:-2].strip())
            blocks.append(("doc_comment", "\n".join(doc)))
            i += 1
            continue

        # Section separator: -- ====
        if stripped.startswith("-- ===="):
            title = ""
            if i + 1 < len(lines) and lines[i + 1].strip().startswith("-- ") and not lines[i + 1].strip().startswith("-- ==="):
                title = lines[i + 1].strip()[3:].strip()
                i += 1
            # Skip closing ===
            if i + 1 < len(lines) and lines[i + 1].strip().startswith("-- ==="):
                i += 1
            blocks.append(("section", title))
            i += 1
            continue

        # Declaration: def, theorem, structure, instance, etc.
        decl_match = re.match(
            r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s+(\S+)",
            stripped,
        )
        if decl_match:
            kind = decl_match.group(2)
            name = decl_match.group(3)
            # Collect full signature
            sig_lines = [line]
            j = i + 1
            while j < min(i + 20, len(lines)):
                t = lines[j].strip()
                if t == "" or t.startswith("sorry") or t.startswith("/--") or t.startswith("/-!"):
                    break
                if re.match(r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s", t):
                    break
                sig_lines.append(lines[j])
                if ":= by" in t or t.endswith(":=") or t.endswith("by") or t == "where":
                    j += 1
                    break
                j += 1

            sig = "\n".join(sig_lines)

            # Check if this declaration has sorry
            has_sorry = False
            sorry_info = {}
            for k in range(j, min(j + 30, len(lines))):
                t = lines[k].strip()
                if t == "sorry" or t.startswith("sorry "):
                    has_sorry = True
                if t.startswith("-- SORRY STATUS:"):
                    sorry_info["status"] = t[16:].strip()
                elif t.startswith("-- DIFFICULTY:"):
                    sorry_info["difficulty"] = t[14:].strip()
                elif t.startswith("-- STRATEGY:"):
                    strat = t[12:].strip()
                    # Collect continuation lines
                    for m in range(k + 1, min(k + 10, len(lines))):
                        ct = lines[m].strip()
                        if ct.startswith("--") and not ct.startswith("-- DIFFICULTY") and not ct.startswith("-- REFERENCE") and not ct.startswith("-- SORRY"):
                            strat += " " + ct[2:].strip()
                        else:
                            break
                    sorry_info["strategy"] = strat
                elif t.startswith("-- REFERENCE:"):
                    sorry_info["reference"] = t[13:].strip()
                # Stop scanning after blank line or new declaration
                if t == "" and has_sorry:
                    break
                if re.match(r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s", t):
                    break

            # Check sorry-db for proven status (try full name first, then short)
            short_name = name.split(".")[-1] if "." in name else name
            db_entry = SORRY_DB.get(name) or SORRY_DB.get(short_name, {})
            is_proved = db_entry.get("status") == "done"

            blocks.append(("declaration", {
                "kind": kind,
                "name": name,
                "signature": sig,
                "has_sorry": has_sorry and not is_proved,
                "is_proved": is_proved,
                "sorry_info": sorry_info,
                "db_entry": db_entry,
            }))
            i = j
            continue

        # Skip imports, open, variable, namespace, etc.
        i += 1

    return blocks


MATH_CHARS = set("∀∃→←↦↔∈∉⊆⊂∪∩∅∞ℂℝℤℕ∫∑∏⊗⊕⟨⟩≤≥≠×αβγδεζηθλμνπρστφψωΔΣΩΦΠ‖₀₁₂₃₄⁰¹²³⁴")


def has_math_chars(text):
    return any(c in MATH_CHARS for c in text)


def mathify_prose(text):
    """Find math-like substrings in prose and wrap them as KaTeX spans.
    Uses a regex to find sequences containing math Unicode characters,
    extending to include surrounding equation context."""
    # Pattern: a sequence that contains at least one math char,
    # extended to capture the full expression (including = signs, parens, etc.)
    # We look for: optional prefix (like "h", "σ(H)"), then math chars, then continuation
    math_region = re.compile(
        r'[A-Za-z_]*[' + re.escape("".join(MATH_CHARS)) + r'][^\s]*'
        r'(?:\s*[=+\-*/|,:<>≤≥≠∈⊆∪∩→←⊗⊕]\s*'
        r'[^\s]*[' + re.escape("".join(MATH_CHARS)) + r'A-Za-z0-9_{}()\[\]|^/]*)*'
    )

    parts = []
    pos = 0
    for m in math_region.finditer(text):
        # Add text before this math region
        before = text[pos:m.start()]
        if before:
            parts.append(esc(before))
        # Convert the math region
        expr = m.group(0).strip().rstrip(".,;:")
        trailing = m.group(0)[len(expr):]  # Keep trailing punctuation
        tex = lean_to_latex(expr)
        parts.append(math_span(tex))
        if trailing:
            parts.append(esc(trailing))
        pos = m.end()

    # Add remaining text
    remaining = text[pos:]
    if remaining:
        parts.append(esc(remaining))

    return "".join(parts)


def render_inline(text):
    """Render inline markdown: `code` with math, **bold**, and auto-detect math in prose."""
    # First handle backtick code spans
    def code_replacer(m):
        code = m.group(1)
        if has_math_chars(code):
            tex = lean_to_latex(code)
            return math_span(tex)
        return f'<code class="bp-inline">{esc(code)}</code>'
    rendered = re.sub(r"`([^`]+)`", code_replacer, text)
    # Bold **text**
    rendered = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", rendered)
    # Italic *text*
    rendered = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"<em>\1</em>", rendered)
    return rendered


def render_prose(text):
    """Render prose text with inline math auto-detection."""
    # First handle markdown formatting
    # Split into segments: **bold**, *italic*, `code`, and prose
    # Process prose segments through mathify_prose
    result = []
    pos = 0
    # Find all markdown-formatted regions
    pattern = re.compile(r'(`[^`]+`|\*\*[^*]+\*\*|\*[^*]+\*)')
    for m in pattern.finditer(text):
        # Process text before this match
        before = text[pos:m.start()]
        if before:
            result.append(mathify_prose(before))
        # Process the match itself
        match_text = m.group(0)
        if match_text.startswith('`'):
            code = match_text[1:-1]
            if has_math_chars(code):
                result.append(math_span(lean_to_latex(code)))
            else:
                result.append(f'<code class="bp-inline">{esc(code)}</code>')
        elif match_text.startswith('**'):
            result.append(f'<strong>{esc(match_text[2:-2])}</strong>')
        elif match_text.startswith('*'):
            result.append(f'<em>{esc(match_text[1:-1])}</em>')
        pos = m.end()
    # Process remaining text
    remaining = text[pos:]
    if remaining:
        result.append(mathify_prose(remaining))
    return "".join(result)


def render_markdown_section(text):
    """Render markdown-like text from module docs to HTML.
    Joins consecutive prose lines into paragraphs, and bullet continuations."""
    # First pass: join bullet continuation lines (indented lines after * lines)
    lines = text.split("\n")
    merged = []
    for line in lines:
        stripped = line.strip()
        # Continuation of previous bullet (indented, not a new bullet/heading/blank)
        if (merged and stripped and not stripped.startswith("#") and
                not stripped.startswith("* ") and not stripped.startswith("- ") and
                line.startswith("  ") and
                any(merged[-1].strip().startswith(p) for p in ["* ", "- "])):
            merged[-1] = merged[-1].rstrip() + " " + stripped
        else:
            merged.append(line)

    out = []
    prose_buf = []

    def flush_prose():
        if prose_buf:
            joined = " ".join(prose_buf)
            out.append(f'<p class="bp-text">{render_prose(joined)}</p>')
            prose_buf.clear()

    for line in merged:
        stripped = line.strip()
        if stripped.startswith("# "):
            flush_prose()
            out.append(f'<h2 class="bp-title">{esc(stripped[2:])}</h2>')
        elif stripped.startswith("## "):
            flush_prose()
            out.append(f'<h3 class="bp-section">{esc(stripped[3:])}</h3>')
        elif stripped.startswith("* `"):
            flush_prose()
            m = re.match(r"\*\s+`([^`]+)`\s*[—–-]\s*(.*)", stripped)
            if m:
                out.append(f'<div class="bp-bullet"><code class="bp-name">{esc(m.group(1))}</code> — {render_prose(m.group(2))}</div>')
            else:
                out.append(f'<div class="bp-bullet">{render_prose(stripped[2:])}</div>')
        elif stripped.startswith("* "):
            flush_prose()
            out.append(f'<div class="bp-bullet">{render_prose(stripped[2:])}</div>')
        elif stripped.startswith("- "):
            flush_prose()
            out.append(f'<div class="bp-bullet">{render_prose(stripped[2:])}</div>')
        elif stripped == "":
            flush_prose()
        else:
            prose_buf.append(stripped)

    flush_prose()
    return "\n".join(out)


def render_blueprint(blocks, rel_path):
    """Render parsed blocks into blueprint HTML."""
    parts = []
    pending_doc = None

    for btype, bdata in blocks:
        if btype == "module_doc":
            parts.append(render_markdown_section(bdata))

        elif btype == "doc_comment":
            pending_doc = bdata

        elif btype == "section":
            if bdata:
                parts.append(f'<div class="bp-divider"></div>')
                parts.append(f'<h3 class="bp-section">{esc(bdata)}</h3>')
            else:
                parts.append(f'<div class="bp-divider"></div>')

        elif btype == "declaration":
            d = bdata
            kind = d["kind"]
            name = d["name"]
            short = name.split(".")[-1] if "." in name else name

            # Status indicator
            if d["is_proved"]:
                status_html = '<span class="bp-proved">proved</span>'
            elif d["has_sorry"]:
                status_html = '<span class="bp-sorry">open</span>'
            else:
                status_html = '<span class="bp-complete">complete</span>'

            kind_label = {"theorem": "Theorem", "def": "Definition", "structure": "Structure", "instance": "Instance", "class": "Class", "abbrev": "Abbreviation"}.get(kind, kind)
            kind_color = {"theorem": "#3399FF", "def": "#AA55FF", "structure": "#22DD77", "instance": "#FF8822", "class": "#FFCC00", "abbrev": "#888"}.get(kind, "#888")

            parts.append(f'<div class="bp-decl{"" if not d["has_sorry"] else " bp-decl-open"}">')
            parts.append(f'<div class="bp-decl-head"><span class="bp-kind" style="color:{kind_color}">{kind_label}</span> <span class="bp-decl-name">{esc(short)}</span> {status_html}</div>')

            # Doc comment — join into paragraphs split by blank lines
            if pending_doc:
                paragraphs = []
                current = []
                for dl in pending_doc.strip().split("\n"):
                    if dl.strip() == "":
                        if current:
                            paragraphs.append(" ".join(current))
                            current = []
                    else:
                        current.append(dl.strip())
                if current:
                    paragraphs.append(" ".join(current))
                if paragraphs:
                    parts.append(f'<p class="bp-doc">{render_prose(paragraphs[0])}</p>')
                    for p in paragraphs[1:]:
                        parts.append(f'<p class="bp-doc-detail">{render_prose(p)}</p>')
                pending_doc = None

            # Type signature — render as LaTeX math + raw Lean fallback
            sig = d["signature"].strip()
            latex_sig = render_lean_sig_as_latex(sig)
            if latex_sig:
                parts.append(f'<div style="margin:6px 0;padding:6px 10px;background:#0a0a0a;border-radius:4px;overflow-x:auto">{math_span(latex_sig)}</div>')
            parts.append(f'<details class="bp-sig-details"><summary style="font-size:9px;color:#555;cursor:pointer;margin:2px 0">Lean source</summary><pre class="bp-sig">{esc(sig)}</pre></details>')

            # Sorry info callout
            if d["has_sorry"]:
                si = d["sorry_info"]
                db = d["db_entry"]
                parts.append('<div class="bp-open-box">')
                diff = si.get("difficulty") or db.get("difficulty", "")
                if diff and diff != "unknown":
                    diff_colors = {"Easy": "#22DD77", "Medium": "#FFCC00", "Medium-Hard": "#FF8822", "Hard": "#FF4444", "Very Hard": "#FF4444", "hard": "#FF4444", "medium": "#FFCC00", "easy": "#22DD77"}
                    dc = diff_colors.get(diff, "#888")
                    parts.append(f'<span class="bp-diff" style="color:{dc}">Difficulty: {esc(diff)}</span>')
                strat = si.get("strategy") or db.get("strategy", "")
                if strat:
                    parts.append(f'<div class="bp-strategy"><strong>Strategy:</strong> {esc(strat)}</div>')
                ref = si.get("reference") or db.get("reference", "")
                if ref:
                    parts.append(f'<div class="bp-ref"><strong>Reference:</strong> {esc(ref)}</div>')
                desc = db.get("description", "")
                if desc and not strat:
                    parts.append(f'<div class="bp-desc">{esc(desc)}</div>')
                parts.append('</div>')

            parts.append('</div>')

        pending_doc = None  # Clear unused doc comments

    return "\n".join(parts)


def main():
    blueprints = {}
    for root, dirs, files in os.walk(LEAN_DIR):
        for fname in sorted(files):
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            rel = os.path.relpath(fpath, PROJECT_DIR)
            try:
                blocks = parse_lean_file(fpath)
                bp_html = render_blueprint(blocks, rel)
                if bp_html.strip():
                    blueprints[rel] = bp_html
            except Exception as e:
                print(f"Warning: {rel}: {e}", file=sys.stderr)

    json.dump(blueprints, sys.stdout)


if __name__ == "__main__":
    main()
