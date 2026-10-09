#!/usr/bin/env python3
"""Generate the readable Markdown companion from the canonical visual essay.

The paper's old Markdown and HTML drifted, hiding published corrections. This
small, paper-specific exporter keeps prose, citations and default figure text in
one authoring source. It deliberately omits interactive controls and scripts.
"""
import argparse
from dataclasses import dataclass, field
from html import escape
from html.parser import HTMLParser
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
PAPER = ROOT / "Papers/validation-as-proof"


@dataclass
class Node:
    tag: str
    attrs: dict = field(default_factory=dict)
    children: list = field(default_factory=list)


class Document(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node("root")
        self.stack = [self.root]

    def handle_starttag(self, tag, attrs):
        node = Node(tag, dict(attrs))
        self.stack[-1].children.append(node)
        if tag not in {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}:
            self.stack.append(node)

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if self.stack[-1].tag == tag:
            self.stack.pop()

    def handle_endtag(self, tag):
        if self.stack[-1].tag != tag:
            raise ValueError(f"Unbalanced HTML: expected </{self.stack[-1].tag}>, got </{tag}>")
        self.stack.pop()

    def handle_data(self, data):
        self.stack[-1].children.append(data)


def nodes(node, tag):
    if isinstance(node, str):
        return
    if node.tag == tag:
        yield node
    for child in node.children:
        yield from nodes(child, tag)


def render(node, pre=False):
    if isinstance(node, str):
        return node if pre else re.sub(r"\s+", " ", node)
    tag = node.tag
    if tag in {"style", "script", "nav", "noscript", "input", "button", "select"} or node.attrs.get("data-export") == "skip":
        return ""
    if tag == "svg":
        descriptions = list(nodes(node, "desc")) or list(nodes(node, "title"))
        return "\n\n*Figure: " + " ".join(render(n).strip() for n in descriptions) + "*\n\n"
    if tag == "table":
        rows = [[render(cell).strip().replace("|", "\\|") for cell in row.children if isinstance(cell, Node) and cell.tag in {"th", "td"}] for row in nodes(node, "tr")]
        caption = " ".join(render(n).strip() for n in nodes(node, "caption"))
        lines = ["| " + " | ".join(row) + " |" for row in rows]
        lines.insert(1, "| " + " | ".join("---" for _ in rows[0]) + " |")
        return "\n\n" + caption + "\n\n" + "\n".join(lines) + "\n\n"
    body = "".join(render(c, pre or tag == "pre") for c in node.children)
    if tag == "br":
        return "  \n" if pre else " "
    if tag in {"h1", "h2", "h3"}:
        return "\n\n" + "#" * int(tag[1]) + " " + body.strip() + "\n\n"
    if tag == "a":
        return "[" + body.strip() + "](" + node.attrs["href"] + ")"
    if tag == "code":
        return body if pre else "`" + body + "`"
    if tag == "pre":
        return "\n\n```text\n" + body.strip() + "\n```\n\n"
    if tag in {"strong", "b", "summary"}:
        return "**" + body.strip() + "**" + ("\n\n" if tag == "summary" else "")
    if tag == "em":
        return "*" + body + "*"
    if tag in {"ul", "ol"}:
        items = [c for c in node.children if isinstance(c, Node) and c.tag == "li"]
        return "\n\n" + "\n".join((f"{i}. " if tag == "ol" else "- ") + re.sub(r"\s+", " ", render(c)).strip() for i, c in enumerate(items, 1)) + "\n\n"
    if tag == "blockquote":
        return "\n\n> " + body.strip() + "\n\n"
    if tag == "section" and node.attrs.get("id"):
        return '\n\n<a id="' + escape(node.attrs["id"], quote=True) + '"></a>\n\n' + body.strip() + "\n\n"
    if tag in {"p", "div", "section", "header", "footer", "details"}:
        return "\n\n" + body.strip() + "\n\n"
    return body


def export():
    doc = Document()
    doc.feed((PAPER / "index.html").read_text())
    assert len(doc.stack) == 1, "Unclosed HTML elements"
    main, = nodes(doc.root, "main")
    body = render(main)
    body = re.sub(r"\n[ \t]+", "\n", body)
    body = re.sub(r"\n{3,}", "\n\n", body).strip()
    return "<!-- Generated from index.html by scripts/export-validation-as-proof.py. Do not edit directly. -->\n\n" + body + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = PAPER / "validation-as-proof.md"
    result = export()
    if args.check:
        if not target.exists() or target.read_text() != result:
            raise SystemExit("Markdown companion is stale; run scripts/export-validation-as-proof.py")
        print("Validation as Proof: HTML and Markdown prose are synchronized")
    else:
        target.write_text(result)
        print(f"Wrote {target.relative_to(ROOT)}")
