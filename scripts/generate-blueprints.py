#!/usr/bin/env python3
"""Generate blueprint HTML documents from Lean4 source files.

Parses Lean4 files and produces paper-like HTML blueprints with:
- Module docs as title/abstract/sections
- Doc comments as definition/theorem explanations
- Declarations as formatted headings with type signatures
- Sorry blocks as "Open Problem" callouts with difficulty colors
- Section separators as visual breaks
- Cross-file hyperlinks between declarations
- Per-file progress bars (N/M sorrys resolved)
- Import dependency graphs per file
- #check and example usage statements
- Full index page organized by layer

Output modes:
  JSON (default):  python3 generate-blueprints.py
  Static HTML:     python3 generate-blueprints.py --static [output-dir]
  Index only:      python3 generate-blueprints.py --index
"""

import json
import os
import re
import sys
import html
import base64
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")

# ============================================================
# Sorry database
# ============================================================

SORRY_DB = {}
SORRY_DB_RAW = {}
sorry_db_path = os.path.join(PROJECT_DIR, ".sorry-db")
if os.path.isfile(sorry_db_path):
    with open(sorry_db_path) as f:
        SORRY_DB_RAW = json.load(f)
        for s in SORRY_DB_RAW.get("sorrys", []):
            key = s.get("decl_name") or s.get("name", "")
            if key:
                SORRY_DB[key] = s
                short = key.split(".")[-1]
                if short not in SORRY_DB:
                    SORRY_DB[short] = s


def esc(text):
    return html.escape(text)


# ============================================================
# Lean Unicode -> LaTeX mappings (expanded)
# ============================================================

LEAN_TO_LATEX = {
    # Quantifiers and arrows
    "\u2200": r"\forall ", "\u2203": r"\exists ",
    "\u2192": r"\to ", "\u2190": r"\leftarrow ",
    "\u21a6": r"\mapsto ", "\u2194": r"\leftrightarrow ",
    "\u27f6": r"\longrightarrow ", "\u21aa": r"\hookrightarrow ",
    "\u21a0": r"\twoheadrightarrow ",
    # Logic
    "\u2228": r"\lor ", "\u2227": r"\land ", "\u00ac": r"\neg ",
    "\u22a2": r"\vdash ", "\u22a8": r"\models ",
    # Sets
    "\u2208": r"\in ", "\u2209": r"\notin ",
    "\u2286": r"\subseteq ", "\u2282": r"\subset ",
    "\u222a": r"\cup ", "\u2229": r"\cap ",
    "\u2205": r"\emptyset ", "\u221e": r"\infty ",
    # Number sets
    "\u2102": r"\mathbb{C}", "\u211d": r"\mathbb{R}",
    "\u2124": r"\mathbb{Z}", "\u2115": r"\mathbb{N}",
    "\u211a": r"\mathbb{Q}",
    # Greek lowercase
    "\u03b1": r"\alpha ", "\u03b2": r"\beta ", "\u03b3": r"\gamma ",
    "\u03b4": r"\delta ", "\u03b5": r"\varepsilon ", "\u03b6": r"\zeta ",
    "\u03b7": r"\eta ", "\u03b8": r"\theta ", "\u03b9": r"\iota ",
    "\u03ba": r"\kappa ", "\u03bb": r"\lambda ", "\u03bc": r"\mu ",
    "\u03bd": r"\nu ", "\u03c0": r"\pi ", "\u03c1": r"\rho ",
    "\u03c3": r"\sigma ", "\u03c4": r"\tau ", "\u03c6": r"\varphi ",
    "\u03c7": r"\chi ", "\u03c8": r"\psi ", "\u03c9": r"\omega ",
    "\u03be": r"\xi ",
    # Greek uppercase
    "\u0394": r"\Delta ", "\u03a3": r"\Sigma ", "\u03a9": r"\Omega ",
    "\u03a6": r"\Phi ", "\u03a0": r"\Pi ", "\u0393": r"\Gamma ",
    "\u039b": r"\Lambda ", "\u0398": r"\Theta ", "\u039e": r"\Xi ",
    "\u03a8": r"\Psi ",
    # Operators
    "\u222b": r"\int ", "\u2211": r"\sum ", "\u220f": r"\prod ",
    "\u2297": r"\otimes ", "\u2295": r"\oplus ", "\u22c6": r"\star ",
    "\u2016": r"\|", "\u27e8": r"\langle ", "\u27e9": r"\rangle ",
    "\u2264": r"\le ", "\u2265": r"\ge ", "\u2260": r"\ne ",
    "\u00d7": r"\times ", "\u00b7": r"\cdot ",
    "\u2218": r"\circ ", "\u2202": r"\partial ", "\u2207": r"\nabla ",
    "\u2245": r"\cong ", "\u2243": r"\simeq ", "\u2248": r"\approx ",
    # Fraktur letters (Lie algebras)
    "\U0001d524": r"\mathfrak{g}", "\U0001d525": r"\mathfrak{h}",
    "\U0001d52b": r"\mathfrak{n}", "\U0001d530": r"\mathfrak{s}",
    "\U0001d532": r"\mathfrak{u}", "\U0001d52d": r"\mathfrak{p}",
    "\U0001d528": r"\mathfrak{k}", "\U0001d529": r"\mathfrak{l}",
    "\U0001d52a": r"\mathfrak{m}",
    # Lie bracket
    "\u2045": r"[", "\u2046": r"]",
    # Special symbols
    "\u2020": r"^{\dagger}", "\u22a5": r"\bot ", "\u22a4": r"\top ",
    "\u2113": r"\ell ", "\u210f": r"\hbar ",
    # Subscripts
    "\u2080": "_0", "\u2081": "_1", "\u2082": "_2", "\u2083": "_3",
    "\u2084": "_4", "\u2085": "_5", "\u2086": "_6", "\u2087": "_7",
    "\u2088": "_8", "\u2089": "_9",
    "\u2099": "_n", "\u2098": "_m", "\u2096": "_k",
    "\u2097": r"_{\ell}",
    # Superscripts
    "\u2070": "^0", "\u00b9": "^1", "\u00b2": "^2", "\u00b3": "^3",
    "\u2074": "^4", "\u2075": "^5", "\u2076": "^6", "\u2077": "^7",
    "\u2078": "^8", "\u2079": "^9",
    "\u207f": "^n",
}


def lean_to_latex(text):
    """Convert Lean4 Unicode math to LaTeX."""
    s = text
    for uni, tex in LEAN_TO_LATEX.items():
        s = s.replace(uni, tex)
    # Common Lean type names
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
    return f'<span class="{cls}" data-tex="{escaped_tex}">{escaped_tex}</span>'


def render_lean_sig_as_latex(sig_text):
    """Convert a Lean type signature into a LaTeX math block."""
    s = sig_text.strip()
    s = re.sub(r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s+\S+", "", s).strip()
    if " : " in s:
        parts = s.split(" : ", 1)
        params = parts[0].strip()
        ret_type = parts[1].strip()
        ret_type = re.sub(r"\s*(:=.*|by\s*$|where\s*$)", "", ret_type).strip()
        if not ret_type:
            return None
        tex = lean_to_latex(ret_type)
        if params and params.startswith("("):
            param_tex = lean_to_latex(params)
            tex = param_tex + " : " + tex
        return tex
    return None


# ============================================================
# Lean file parser (expanded with #check, imports)
# ============================================================

def parse_lean_file(filepath):
    """Parse a Lean file into structured blocks."""
    with open(filepath, "r") as f:
        content = f.read()
    lines = content.split("\n")
    blocks = []
    imports = []
    checks = []
    i = 0

    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        # Import lines
        if stripped.startswith("import "):
            imports.append(stripped[7:].strip())
            i += 1
            continue

        # #check statements
        if stripped.startswith("#check "):
            checks.append(stripped[7:].strip())
            i += 1
            continue

        # example blocks
        if stripped.startswith("example") and (":=" in stripped or ": " in stripped):
            ex_lines = [line]
            j = i + 1
            while j < min(i + 10, len(lines)):
                t = lines[j].strip()
                if t == "" or t.startswith("--") or re.match(r"^(theorem|def|structure|class|instance|abbrev|#check|example)\s", t):
                    break
                ex_lines.append(lines[j])
                j += 1
            checks.append("\n".join(ex_lines))
            i = j
            continue

        # @dashboard block
        if stripped == "/- @dashboard":
            dash_lines = []
            i += 1
            while i < len(lines) and not lines[i].strip().endswith("-/"):
                dash_lines.append(lines[i])
                i += 1
            if i < len(lines):
                last = lines[i].strip()
                if last != "-/":
                    dash_lines.append(last[:-2])
            full = "\n".join(dash_lines)
            parts = re.split(r'\n---\s*\n', full, maxsplit=1)
            if len(parts) > 1:
                blocks.append(("module_doc", parts[1].rstrip()))
            i += 1
            continue

        # Module-level doc: /-! ... -/
        if stripped.startswith("/-!"):
            doc = []
            if stripped == "/-!":
                i += 1
                while i < len(lines) and not lines[i].strip().endswith("-/"):
                    doc.append(lines[i])
                    i += 1
            else:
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

        # Section separator: -- ==== or /-! ### ... -/
        if stripped.startswith("-- ===="):
            title = ""
            if i + 1 < len(lines) and lines[i + 1].strip().startswith("-- ") and not lines[i + 1].strip().startswith("-- ==="):
                title = lines[i + 1].strip()[3:].strip()
                i += 1
            if i + 1 < len(lines) and lines[i + 1].strip().startswith("-- ==="):
                i += 1
            blocks.append(("section", title))
            i += 1
            continue

        # Declaration
        decl_match = re.match(
            r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s+(\S+)",
            stripped,
        )
        if decl_match:
            kind = decl_match.group(2)
            name = decl_match.group(3)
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
                    for m in range(k + 1, min(k + 10, len(lines))):
                        ct = lines[m].strip()
                        if ct.startswith("--") and not ct.startswith("-- DIFFICULTY") and not ct.startswith("-- REFERENCE") and not ct.startswith("-- SORRY"):
                            strat += " " + ct[2:].strip()
                        else:
                            break
                    sorry_info["strategy"] = strat
                elif t.startswith("-- REFERENCE:"):
                    sorry_info["reference"] = t[13:].strip()
                if t == "" and has_sorry:
                    break
                if re.match(r"^(noncomputable\s+)?(theorem|def|structure|class|instance|abbrev)\s", t):
                    break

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

        i += 1

    return blocks, imports, checks


# ============================================================
# Cross-file infrastructure
# ============================================================

def build_declaration_index(all_files_data):
    """Build a map: declaration_name -> file_path for cross-linking."""
    index = {}
    for rel_path, (blocks, _, _) in all_files_data.items():
        for btype, bdata in blocks:
            if btype == "declaration":
                name = bdata["name"]
                short = name.split(".")[-1] if "." in name else name
                index[name] = rel_path
                if short not in index:
                    index[short] = rel_path
    return index


def build_import_graph(all_files_data):
    """Build import and reverse-import maps."""
    imports_map = {}  # file -> list of imported files
    imported_by = {}  # file -> list of files that import it

    for rel_path, (_, imports, _) in all_files_data.items():
        physproof_imports = []
        for imp in imports:
            if imp.startswith("PhysProof."):
                # Convert module path to file path
                fpath = imp.replace(".", "/") + ".lean"
                physproof_imports.append(fpath)
        imports_map[rel_path] = physproof_imports

    # Build reverse map
    for rel_path, deps in imports_map.items():
        for dep in deps:
            if dep not in imported_by:
                imported_by[dep] = []
            imported_by[dep].append(rel_path)

    return imports_map, imported_by


def count_file_sorrys(rel_path):
    """Count total and done sorrys for a file from the sorry database."""
    total = 0
    done = 0
    for s in SORRY_DB_RAW.get("sorrys", []):
        loc = s.get("location", "")
        if rel_path in loc or loc.endswith(os.path.basename(rel_path)):
            total += 1
            if s.get("status") == "done":
                done += 1
    return total, done


# ============================================================
# Render helpers
# ============================================================

MATH_CHARS = set("\u2200\u2203\u2192\u2190\u21a6\u2194\u2208\u2209\u2286\u2282\u222a\u2229\u2205\u221e\u2102\u211d\u2124\u2115\u222b\u2211\u220f\u2297\u2295\u27e8\u27e9\u2264\u2265\u2260\u00d7\u03b1\u03b2\u03b3\u03b4\u03b5\u03b6\u03b7\u03b8\u03bb\u03bc\u03bd\u03c0\u03c1\u03c3\u03c4\u03c6\u03c8\u03c9\u0394\u03a3\u03a9\u03a6\u03a0\u2016\u2080\u2081\u2082\u2083\u2084\u2070\u00b9\u00b2\u00b3\u2074\u22c6\u2218\u2202\u2207")


def has_math_chars(text):
    return any(c in MATH_CHARS for c in text)


def mathify_prose(text):
    """Find math-like substrings in prose and wrap them as KaTeX spans."""
    math_region = re.compile(
        r'[A-Za-z_]*[' + re.escape("".join(MATH_CHARS)) + r'][^\s]*'
        r'(?:\s*[=+\-*/|,:<>\u2264\u2265\u2260\u2208\u2286\u222a\u2229\u2192\u2190\u2297\u2295]\s*'
        r'[^\s]*[' + re.escape("".join(MATH_CHARS)) + r'A-Za-z0-9_{}()\[\]|^/]*)*'
    )
    parts = []
    pos = 0
    for m in math_region.finditer(text):
        before = text[pos:m.start()]
        if before:
            parts.append(esc(before))
        expr = m.group(0).strip().rstrip(".,;:")
        trailing = m.group(0)[len(expr):]
        tex = lean_to_latex(expr)
        parts.append(math_span(tex))
        if trailing:
            parts.append(esc(trailing))
        pos = m.end()
    remaining = text[pos:]
    if remaining:
        parts.append(esc(remaining))
    return "".join(parts)


def render_prose(text):
    """Render prose text with inline math auto-detection."""
    result = []
    pos = 0
    pattern = re.compile(r'(`[^`]+`|\*\*[^*]+\*\*|\*[^*]+\*)')
    for m in pattern.finditer(text):
        before = text[pos:m.start()]
        if before:
            result.append(mathify_prose(before))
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
    remaining = text[pos:]
    if remaining:
        result.append(mathify_prose(remaining))
    return "".join(result)


def render_markdown_section(text):
    """Render markdown-like text from module docs to HTML."""
    lines = text.split("\n")
    merged = []
    for line in lines:
        stripped = line.strip()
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
        elif stripped.startswith("### "):
            flush_prose()
            out.append(f'<h4 class="bp-subsection">{esc(stripped[4:])}</h4>')
        elif stripped.startswith("* `"):
            flush_prose()
            m = re.match(r"\*\s+`([^`]+)`\s*[\u2014\u2013-]\s*(.*)", stripped)
            if m:
                out.append(f'<div class="bp-bullet"><code class="bp-name">{esc(m.group(1))}</code> \u2014 {render_prose(m.group(2))}</div>')
            else:
                out.append(f'<div class="bp-bullet">{render_prose(stripped[2:])}</div>')
        elif stripped.startswith("* ") or stripped.startswith("- "):
            flush_prose()
            out.append(f'<div class="bp-bullet">{render_prose(stripped[2:])}</div>')
        elif stripped == "":
            flush_prose()
        else:
            prose_buf.append(stripped)

    flush_prose()
    return "\n".join(out)


def linkify_types(text, decl_index, current_file):
    """Replace known type names with cross-file hyperlinks."""
    # Find declaration names that appear in the text and link them
    words = set(re.findall(r'\b([A-Z][A-Za-z0-9_]+)\b', text))
    for word in words:
        if word in decl_index and decl_index[word] != current_file:
            target = decl_index[word]
            # Link to the blueprint of the target file
            target_id = target.replace("/", "_").replace(".lean", "")
            text = re.sub(
                r'\b' + re.escape(word) + r'\b',
                f'<a class="bp-xref" href="#{target_id}" data-file="{esc(target)}" '
                f'title="{esc(target)}">{word}</a>',
                text, count=1
            )
    return text


# ============================================================
# Progress bar renderer
# ============================================================

def render_progress_bar(rel_path, blocks):
    """Render a sorry progress bar for the file."""
    total_sorrys = 0
    proved = 0
    for btype, bdata in blocks:
        if btype == "declaration":
            if bdata["has_sorry"]:
                total_sorrys += 1
            elif bdata["is_proved"]:
                proved += 1

    # Also check sorry-db for more accurate counts
    db_total, db_done = count_file_sorrys(rel_path)
    if db_total > 0:
        total_sorrys = max(total_sorrys, db_total - db_done)
        proved = max(proved, db_done)

    total = total_sorrys + proved
    if total == 0:
        return '<div class="bp-progress"><span class="bp-progress-label">No sorrys in this file</span><div class="bp-progress-bar"><div class="bp-progress-fill" style="width:100%;background:#22DD77"></div></div></div>'

    pct = int(100 * proved / total) if total > 0 else 0
    color = "#22DD77" if pct == 100 else "#FFCC00" if pct >= 50 else "#FF6644"
    return (
        f'<div class="bp-progress">'
        f'<span class="bp-progress-label">{proved}/{total} resolved ({pct}%)</span>'
        f'<div class="bp-progress-bar"><div class="bp-progress-fill" style="width:{pct}%;background:{color}"></div></div>'
        f'</div>'
    )


# ============================================================
# Dependency graph renderer
# ============================================================

def render_dependency_graph(rel_path, imports_map, imported_by):
    """Render a mini dependency graph for a file."""
    deps = imports_map.get(rel_path, [])
    rev_deps = imported_by.get(rel_path, [])

    if not deps and not rev_deps:
        return ""

    parts = ['<div class="bp-deps">']

    if deps:
        parts.append('<div class="bp-deps-section"><strong>Imports:</strong> ')
        dep_links = []
        for d in sorted(deps):
            short = d.replace("PhysProof/", "").replace(".lean", "").replace("/", ".")
            dep_id = d.replace("/", "_").replace(".lean", "")
            dep_links.append(f'<a class="bp-dep-link" href="#{dep_id}" data-file="{esc(d)}">{esc(short)}</a>')
        parts.append(", ".join(dep_links))
        parts.append('</div>')

    if rev_deps:
        parts.append('<div class="bp-deps-section"><strong>Imported by:</strong> ')
        rev_links = []
        for d in sorted(rev_deps):
            short = d.replace("PhysProof/", "").replace(".lean", "").replace("/", ".")
            dep_id = d.replace("/", "_").replace(".lean", "")
            rev_links.append(f'<a class="bp-dep-link" href="#{dep_id}" data-file="{esc(d)}">{esc(short)}</a>')
        parts.append(", ".join(rev_links))
        parts.append('</div>')

    parts.append('</div>')
    return "\n".join(parts)


# ============================================================
# #check / example renderer
# ============================================================

def render_checks(checks):
    """Render #check and example statements as usage examples."""
    if not checks:
        return ""
    parts = ['<div class="bp-checks">',
             '<h4 class="bp-subsection">Usage Examples</h4>']
    for c in checks:
        if "\n" in c:
            # Multi-line example
            parts.append(f'<pre class="bp-check-code">{esc(c)}</pre>')
        else:
            # Single-line #check
            tex = lean_to_latex(c)
            parts.append(f'<div class="bp-check-item"><code class="bp-inline">#check</code> {math_span(tex)}</div>')
    parts.append('</div>')
    return "\n".join(parts)


# ============================================================
# Main blueprint renderer
# ============================================================

def render_blueprint(blocks, rel_path, checks, decl_index, imports_map, imported_by):
    """Render parsed blocks into blueprint HTML."""
    parts = []
    pending_doc = None

    # Table of contents (auto-generated from sections)
    toc_entries = []
    for btype, bdata in blocks:
        if btype == "section" and bdata:
            toc_entries.append(bdata)
        if btype == "module_doc":
            for line in bdata.split("\n"):
                s = line.strip()
                if s.startswith("## "):
                    toc_entries.append(s[3:])

    # Progress bar
    parts.append(render_progress_bar(rel_path, blocks))

    # Dependency graph
    dep_html = render_dependency_graph(rel_path, imports_map, imported_by)
    if dep_html:
        parts.append(dep_html)

    # Table of contents (if enough sections)
    if len(toc_entries) >= 3:
        parts.append('<nav class="bp-toc"><strong>Contents:</strong> ')
        toc_links = []
        for entry in toc_entries:
            anchor = re.sub(r'[^a-zA-Z0-9]', '-', entry.lower()).strip('-')
            toc_links.append(f'<a href="#{anchor}">{esc(entry)}</a>')
        parts.append(' | '.join(toc_links))
        parts.append('</nav>')

    # Main content
    for btype, bdata in blocks:
        if btype == "module_doc":
            parts.append(render_markdown_section(bdata))

        elif btype == "doc_comment":
            pending_doc = bdata

        elif btype == "section":
            if bdata:
                anchor = re.sub(r'[^a-zA-Z0-9]', '-', bdata.lower()).strip('-')
                parts.append(f'<div class="bp-divider"></div>')
                parts.append(f'<h3 class="bp-section" id="{anchor}">{esc(bdata)}</h3>')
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

            parts.append(f'<div class="bp-decl{"" if not d["has_sorry"] else " bp-decl-open"}" id="decl-{esc(short)}">')
            parts.append(f'<div class="bp-decl-head"><span class="bp-kind" style="color:{kind_color}">{kind_label}</span> <span class="bp-decl-name">{esc(short)}</span> {status_html}</div>')

            # Doc comment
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

            # Type signature with cross-links
            sig = d["signature"].strip()
            latex_sig = render_lean_sig_as_latex(sig)
            if latex_sig:
                parts.append(f'<div class="bp-sig-latex">{math_span(latex_sig)}</div>')

            # Lean source with cross-file hyperlinks
            linked_sig = linkify_types(esc(sig), decl_index, rel_path)
            parts.append(f'<details class="bp-sig-details"><summary>Lean source</summary><pre class="bp-sig">{linked_sig}</pre></details>')

            # Sorry info callout with enhanced rendering
            if d["has_sorry"]:
                si = d["sorry_info"]
                db = d["db_entry"]
                parts.append('<div class="bp-open-box">')

                # Difficulty with color badge
                diff = si.get("difficulty") or db.get("difficulty", "")
                if diff and diff != "unknown":
                    diff_colors = {
                        "Easy": "#22DD77", "easy": "#22DD77",
                        "Medium": "#FFCC00", "medium": "#FFCC00",
                        "Medium-Hard": "#FF8822", "medium-hard": "#FF8822",
                        "Hard": "#FF4444", "hard": "#FF4444",
                        "Very Hard": "#FF2222", "very-hard": "#FF2222", "Very hard": "#FF2222",
                        "millennium": "#FF00FF",
                    }
                    dc = diff_colors.get(diff, "#888")
                    parts.append(f'<span class="bp-diff-badge" style="background:{dc};color:#000;padding:1px 8px;border-radius:3px;font-size:11px;font-weight:bold">{esc(diff)}</span>')

                # Status description
                status_desc = si.get("status") or db.get("description", "")
                if status_desc:
                    parts.append(f'<div class="bp-sorry-status">{render_prose(status_desc)}</div>')

                # Strategy
                strat = si.get("strategy") or db.get("strategy", "")
                if strat:
                    parts.append(f'<div class="bp-strategy"><strong>Strategy:</strong> {render_prose(strat)}</div>')

                # Reference with auto-linking
                ref = si.get("reference") or db.get("reference", "")
                if ref:
                    # Auto-link URLs in references
                    linked_ref = re.sub(
                        r'\[(.*?)\]\((https?://\S+)\)',
                        r'<a href="\2" target="_blank">\1</a>',
                        esc(ref)
                    )
                    # Also link bare URLs
                    linked_ref = re.sub(
                        r'(https?://\S+)',
                        r'<a href="\1" target="_blank">\1</a>',
                        linked_ref
                    )
                    parts.append(f'<div class="bp-ref"><strong>Reference:</strong> {linked_ref}</div>')

                parts.append('</div>')

            parts.append('</div>')

        pending_doc = None

    # #check / example section at the end
    if checks:
        parts.append(render_checks(checks))

    return "\n".join(parts)


# ============================================================
# Index page
# ============================================================

LAYER_ORDER = [
    ("Foundations", "PhysProof/Foundations/"),
    ("Analysis", "PhysProof/Analysis/"),
    ("Algebra", "PhysProof/Algebra/"),
    ("Geometry", "PhysProof/Geometry/"),
    ("Classical Physics", "PhysProof/Physics/Classical/"),
    ("Quantum Physics", "PhysProof/Physics/Quantum/"),
    ("Condensed Matter", "PhysProof/Physics/CondensedMatter/"),
    ("Quantum Field Theory", "PhysProof/Physics/QFT/"),
    ("Targets", "PhysProof/Targets/"),
]


def render_index_page(all_files_data):
    """Generate an HTML index page listing all blueprints by layer."""
    parts = []
    parts.append('<div class="bp-index">')
    parts.append('<h1 class="bp-index-title">PhysProof Blueprint Index</h1>')
    parts.append(f'<p class="bp-index-subtitle">{len(all_files_data)} Lean source files across {len(LAYER_ORDER)} layers</p>')

    # Overall stats
    total_sorrys = 0
    total_proved = 0
    total_decls = 0
    for rel_path, (blocks, _, _) in all_files_data.items():
        for btype, bdata in blocks:
            if btype == "declaration":
                total_decls += 1
                if bdata["has_sorry"]:
                    total_sorrys += 1
                elif bdata["is_proved"]:
                    total_proved += 1
    total = total_sorrys + total_proved
    pct = int(100 * total_proved / total) if total > 0 else 0
    parts.append(f'<div class="bp-index-stats">')
    parts.append(f'<span>{total_decls} declarations</span> | ')
    parts.append(f'<span>{total_proved} proved</span> | ')
    parts.append(f'<span>{total_sorrys} open</span> | ')
    parts.append(f'<span>{pct}% complete</span>')
    parts.append(f'</div>')

    # Files grouped by layer
    categorized = {layer: [] for layer, _ in LAYER_ORDER}
    uncategorized = []

    for rel_path in sorted(all_files_data.keys()):
        placed = False
        for layer, prefix in LAYER_ORDER:
            if rel_path.startswith(prefix):
                categorized[layer].append(rel_path)
                placed = True
                break
        if not placed:
            uncategorized.append(rel_path)

    for layer, prefix in LAYER_ORDER:
        files = categorized[layer]
        if not files:
            continue
        parts.append(f'<div class="bp-index-layer">')
        parts.append(f'<h2 class="bp-index-layer-title">{esc(layer)}</h2>')
        parts.append('<div class="bp-index-files">')

        for rel_path in files:
            blocks, _, _ = all_files_data[rel_path]
            short = rel_path.replace("PhysProof/", "").replace(".lean", "")
            file_id = rel_path.replace("/", "_").replace(".lean", "")

            # Count sorrys for this file
            n_sorry = sum(1 for bt, bd in blocks if bt == "declaration" and bd["has_sorry"])
            n_proved = sum(1 for bt, bd in blocks if bt == "declaration" and bd["is_proved"])
            n_complete = sum(1 for bt, bd in blocks if bt == "declaration" and not bd["has_sorry"] and not bd["is_proved"])
            n_total = n_sorry + n_proved + n_complete

            # Status color
            if n_sorry == 0 and n_proved > 0:
                status_dot = "#22DD77"  # all proved
            elif n_sorry == 0:
                status_dot = "#888"  # no sorrys (definitions only)
            elif n_proved > 0:
                status_dot = "#FFCC00"  # mixed
            else:
                status_dot = "#FF6644"  # all open

            # Extract first line of module doc as description
            desc = ""
            for bt, bd in blocks:
                if bt == "module_doc":
                    first_line = bd.strip().split("\n")[0].strip()
                    if first_line.startswith("# "):
                        first_line = first_line[2:]
                    desc = first_line[:100]
                    break

            parts.append(f'<div class="bp-index-file">')
            parts.append(f'<span class="bp-index-dot" style="background:{status_dot}"></span>')
            parts.append(f'<a class="bp-index-link blueprint-link" href="#{file_id}" data-file="{esc(rel_path)}">{esc(short)}</a>')
            if n_total > 0:
                parts.append(f'<span class="bp-index-count">{n_proved}/{n_sorry + n_proved}</span>')
            if desc:
                parts.append(f'<span class="bp-index-desc">{esc(desc)}</span>')
            parts.append(f'</div>')

        parts.append('</div></div>')

    if uncategorized:
        parts.append(f'<div class="bp-index-layer"><h2>Other</h2><div class="bp-index-files">')
        for rel_path in uncategorized:
            short = rel_path.replace("PhysProof/", "").replace(".lean", "")
            parts.append(f'<div class="bp-index-file"><a class="bp-index-link" href="#">{esc(short)}</a></div>')
        parts.append('</div></div>')

    parts.append('</div>')
    return "\n".join(parts)


# ============================================================
# Static HTML output
# ============================================================

STATIC_CSS = """
body { font-family: 'Inter', -apple-system, sans-serif; background: #0d0d0d; color: #e0e0e0; margin: 0; padding: 0; }
.bp-container { max-width: 900px; margin: 0 auto; padding: 20px 30px; }
.bp-nav { display: flex; gap: 12px; align-items: center; padding: 12px 0; border-bottom: 1px solid #222; margin-bottom: 20px; }
.bp-nav a { color: #88aaff; text-decoration: none; font-size: 13px; }
.bp-nav a:hover { text-decoration: underline; }
h1, h2, h3, h4 { margin-top: 24px; }
h1 { color: #fff; font-size: 22px; }
h2.bp-title { color: #fff; font-size: 20px; border-bottom: 1px solid #333; padding-bottom: 6px; }
h3.bp-section { color: #88aaff; font-size: 15px; margin-top: 24px; }
h4.bp-subsection { color: #aaa; font-size: 13px; margin-top: 16px; }
.bp-text, .bp-doc, .bp-doc-detail { color: #ccc; line-height: 1.6; font-size: 13px; margin: 8px 0; }
.bp-doc-detail { color: #999; font-size: 12px; }
.bp-bullet { padding-left: 16px; margin: 4px 0; font-size: 13px; color: #ccc; }
.bp-bullet::before { content: "\\2022 "; color: #555; }
.bp-divider { border-top: 1px solid #222; margin: 20px 0; }
.bp-decl { margin: 16px 0; padding: 12px 16px; background: #111; border-radius: 6px; border-left: 3px solid #333; }
.bp-decl-open { border-left-color: #FF6644; }
.bp-decl-head { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.bp-kind { font-size: 10px; font-weight: bold; text-transform: uppercase; letter-spacing: 0.5px; }
.bp-decl-name { font-family: 'JetBrains Mono', monospace; font-size: 14px; color: #fff; font-weight: 600; }
.bp-proved { font-size: 10px; background: #22DD77; color: #000; padding: 1px 6px; border-radius: 3px; font-weight: bold; }
.bp-sorry { font-size: 10px; background: #FF6644; color: #000; padding: 1px 6px; border-radius: 3px; font-weight: bold; }
.bp-complete { font-size: 10px; background: #555; color: #fff; padding: 1px 6px; border-radius: 3px; }
.bp-sig-latex { margin: 6px 0; padding: 6px 10px; background: #0a0a0a; border-radius: 4px; overflow-x: auto; }
.bp-sig-details { margin: 2px 0; }
.bp-sig-details summary { font-size: 9px; color: #555; cursor: pointer; }
.bp-sig { font-family: 'JetBrains Mono', monospace; font-size: 11px; color: #999; white-space: pre-wrap; line-height: 1.4; }
.bp-inline { font-family: 'JetBrains Mono', monospace; font-size: 12px; color: #88aaff; background: #1a1a1a; padding: 1px 4px; border-radius: 2px; }
.bp-name { font-family: 'JetBrains Mono', monospace; font-size: 12px; color: #fff; }
.bp-open-box { margin: 8px 0; padding: 8px 12px; background: #1a0a0a; border: 1px solid #441111; border-radius: 4px; font-size: 12px; }
.bp-diff-badge { display: inline-block; margin-bottom: 4px; }
.bp-sorry-status { color: #ccc; margin: 4px 0; }
.bp-strategy { color: #aaa; margin: 4px 0; font-size: 11px; }
.bp-ref { color: #888; margin: 4px 0; font-size: 11px; }
.bp-ref a { color: #6688cc; }
.bp-math, .bp-math-block { font-family: 'KaTeX_Math', serif; }
.bp-progress { margin: 8px 0 16px 0; display: flex; align-items: center; gap: 10px; }
.bp-progress-label { font-size: 11px; color: #888; white-space: nowrap; }
.bp-progress-bar { flex: 1; height: 6px; background: #222; border-radius: 3px; overflow: hidden; }
.bp-progress-fill { height: 100%; border-radius: 3px; transition: width 0.3s; }
.bp-deps { margin: 8px 0; padding: 8px 12px; background: #0a0a11; border-radius: 4px; font-size: 11px; }
.bp-deps-section { margin: 2px 0; color: #888; }
.bp-dep-link { color: #6688cc; text-decoration: none; }
.bp-dep-link:hover { text-decoration: underline; }
.bp-xref { color: #aa88ff; text-decoration: none; border-bottom: 1px dotted #aa88ff44; }
.bp-xref:hover { color: #ccaaff; text-decoration: underline; }
.bp-toc { margin: 8px 0 16px 0; padding: 8px 12px; background: #0a0a0a; border-radius: 4px; font-size: 11px; color: #666; }
.bp-toc a { color: #6688cc; text-decoration: none; }
.bp-toc a:hover { text-decoration: underline; }
.bp-checks { margin: 16px 0; padding: 12px; background: #0a110a; border: 1px solid #114411; border-radius: 4px; }
.bp-check-item { margin: 4px 0; font-size: 12px; }
.bp-check-code { font-family: 'JetBrains Mono', monospace; font-size: 11px; color: #aaddaa; background: #0a0a0a; padding: 8px; border-radius: 4px; }
/* Index page */
.bp-index { padding: 20px 0; }
.bp-index-title { color: #fff; font-size: 24px; margin-bottom: 4px; }
.bp-index-subtitle { color: #888; font-size: 13px; margin-bottom: 16px; }
.bp-index-stats { font-size: 13px; color: #aaa; margin-bottom: 24px; padding: 8px 12px; background: #111; border-radius: 4px; }
.bp-index-layer { margin-bottom: 24px; }
.bp-index-layer-title { color: #88aaff; font-size: 16px; border-bottom: 1px solid #222; padding-bottom: 4px; }
.bp-index-files { padding-left: 8px; }
.bp-index-file { display: flex; align-items: center; gap: 8px; padding: 4px 0; font-size: 13px; }
.bp-index-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
.bp-index-link { color: #ccc; text-decoration: none; font-family: 'JetBrains Mono', monospace; font-size: 12px; }
.bp-index-link:hover { color: #fff; text-decoration: underline; }
.bp-index-count { color: #888; font-size: 11px; }
.bp-index-desc { color: #666; font-size: 11px; flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
@media print {
  body { background: #fff; color: #000; }
  .bp-decl { background: #f8f8f8; border-left-color: #ccc; }
  .bp-decl-open { border-left-color: #cc4444; }
  .bp-sig { color: #333; }
  .bp-open-box { background: #fff0f0; border-color: #cc4444; }
  .bp-progress-bar { background: #eee; }
  .bp-deps { background: #f0f0ff; }
  a { color: #2244aa; }
}
"""

STATIC_HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{title} - PhysProof Blueprint</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.9/dist/katex.min.css">
<style>{css}</style>
</head>
<body>
<div class="bp-container">
<nav class="bp-nav">
  <a href="index.html">Index</a>
  <span style="color:#333">|</span>
  <span style="color:#666;font-size:12px">{breadcrumb}</span>
</nav>
{content}
</div>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.9/dist/katex.min.js"></script>
<script>
document.querySelectorAll('.bp-math,.bp-math-block').forEach(el => {{
  try {{
    katex.render(el.dataset.tex, el, {{
      throwOnError: false,
      displayMode: el.classList.contains('bp-math-block')
    }});
  }} catch(e) {{}}
}});
// Cross-file links: navigate to the target blueprint
document.querySelectorAll('.bp-xref,.bp-dep-link,.bp-index-link.blueprint-link').forEach(a => {{
  a.addEventListener('click', e => {{
    const file = a.dataset.file;
    if (file) {{
      e.preventDefault();
      const target = file.replace(/\\//g, '_').replace('.lean', '') + '.html';
      window.location.href = target;
    }}
  }});
}});
</script>
</body>
</html>
"""


def generate_static_html(all_files_data, blueprints, index_html, output_dir):
    """Write static HTML files to output directory."""
    out = Path(output_dir)
    out.mkdir(parents=True, exist_ok=True)

    # Write index
    index_page = STATIC_HTML_TEMPLATE.format(
        title="Index",
        css=STATIC_CSS,
        breadcrumb="PhysProof Blueprint Index",
        content=index_html,
    )
    (out / "index.html").write_text(index_page)

    # Write individual blueprint pages
    for rel_path, bp_html in blueprints.items():
        file_id = rel_path.replace("/", "_").replace(".lean", "")
        short = rel_path.replace("PhysProof/", "").replace(".lean", "")
        page = STATIC_HTML_TEMPLATE.format(
            title=short,
            css=STATIC_CSS,
            breadcrumb=f'<a href="index.html">PhysProof</a> / {esc(short)}',
            content=bp_html,
        )
        (out / f"{file_id}.html").write_text(page)

    print(f"Generated {len(blueprints) + 1} HTML files in {output_dir}", file=sys.stderr)


# ============================================================
# Main
# ============================================================

def main():
    static_mode = "--static" in sys.argv
    index_mode = "--index" in sys.argv
    output_dir = "docs/blueprints"

    # Parse --static [dir]
    if static_mode:
        idx = sys.argv.index("--static")
        if idx + 1 < len(sys.argv) and not sys.argv[idx + 1].startswith("-"):
            output_dir = sys.argv[idx + 1]

    # Parse all files
    all_files_data = {}
    for root, dirs, files in os.walk(LEAN_DIR):
        for fname in sorted(files):
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            rel = os.path.relpath(fpath, PROJECT_DIR)
            try:
                blocks, imports, checks = parse_lean_file(fpath)
                all_files_data[rel] = (blocks, imports, checks)
            except Exception as e:
                print(f"Warning: {rel}: {e}", file=sys.stderr)

    # Build cross-referencing infrastructure
    decl_index = build_declaration_index(all_files_data)
    imports_map, imported_by = build_import_graph(all_files_data)

    # Render all blueprints
    blueprints = {}
    for rel_path, (blocks, imports, checks) in all_files_data.items():
        try:
            bp_html = render_blueprint(blocks, rel_path, checks, decl_index, imports_map, imported_by)
            if bp_html.strip():
                blueprints[rel_path] = bp_html
        except Exception as e:
            print(f"Warning: render {rel_path}: {e}", file=sys.stderr)

    # Generate index
    index_html = render_index_page(all_files_data)

    if static_mode:
        generate_static_html(all_files_data, blueprints, index_html, output_dir)
    elif index_mode:
        print(index_html)
    else:
        # JSON output (original mode for dashboard sync)
        blueprints["_index"] = index_html
        json.dump(blueprints, sys.stdout)


if __name__ == "__main__":
    main()
