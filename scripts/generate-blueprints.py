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
                SORRY_DB[key.split(".")[-1]] = s


def esc(text):
    return html.escape(text)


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

        # Module-level doc: /-! ... -/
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

            # Check sorry-db for proven status
            short_name = name.split(".")[-1] if "." in name else name
            db_entry = SORRY_DB.get(short_name, {})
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


def render_markdown_section(text):
    """Render markdown-like text from module docs to HTML."""
    out = []
    for line in text.split("\n"):
        stripped = line.strip()
        if stripped.startswith("# "):
            out.append(f'<h2 class="bp-title">{esc(stripped[2:])}</h2>')
        elif stripped.startswith("## "):
            out.append(f'<h3 class="bp-section">{esc(stripped[3:])}</h3>')
        elif stripped.startswith("* `"):
            # Bullet: * `name` — description
            m = re.match(r"\*\s+`([^`]+)`\s*[—–-]\s*(.*)", stripped)
            if m:
                out.append(f'<div class="bp-bullet"><code class="bp-name">{esc(m.group(1))}</code> — {esc(m.group(2))}</div>')
            else:
                out.append(f'<div class="bp-bullet">{esc(stripped[2:])}</div>')
        elif stripped.startswith("* "):
            out.append(f'<div class="bp-bullet">{esc(stripped[2:])}</div>')
        elif stripped.startswith("- "):
            out.append(f'<div class="bp-bullet">{esc(stripped[2:])}</div>')
        elif stripped == "":
            out.append('<div class="bp-spacer"></div>')
        else:
            # Inline code
            rendered = re.sub(r"`([^`]+)`", r'<code class="bp-inline">\1</code>', esc(stripped))
            # Bold
            rendered = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", rendered)
            out.append(f'<p class="bp-text">{rendered}</p>')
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

            # Doc comment
            if pending_doc:
                # First line as summary, rest as detail
                doc_lines = pending_doc.strip().split("\n")
                summary = doc_lines[0]
                parts.append(f'<p class="bp-doc">{esc(summary)}</p>')
                if len(doc_lines) > 1:
                    rest = "\n".join(doc_lines[1:]).strip()
                    if rest:
                        rendered = render_markdown_section(rest)
                        parts.append(f'<div class="bp-doc-detail">{rendered}</div>')
                pending_doc = None

            # Type signature (as code block)
            sig = d["signature"].strip()
            # Clean up the signature for display
            parts.append(f'<pre class="bp-sig">{esc(sig)}</pre>')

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
