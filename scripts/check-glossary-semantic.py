#!/usr/bin/env python3
"""Glossary semantic-link linter.

Catches drift where a link's complete visible text precisely identifies one
glossary concept but the href targets another (e.g. "witness-depth" links to
"#proof-kind"). Catalog IDs, titles and explicit match_terms identify concepts;
broad search aliases and partial hyphenated words do not. Unrecognized prose
labels still need editorial review and are not certified by this check.
Structural integrity audits (id-exists, href-resolves) miss this
because the target IS valid — just wrong.

Discovered in session 289: the AWARENESS glossary entry linked to
"#proof-kind" with the text "witness-depth", because at the time
"witness-depth" had no entry. Two prior integrity audits (sessions
287, 288) had reported 28/28/0 clean while this drift persisted.

Usage:
  python3 scripts/check-glossary-semantic.py [file...]
  python3 scripts/check-glossary-semantic.py --self-test

Default files if no args:
  dashboard/src/html/glossary.js
  docs/DASHBOARD-GLOSSARY.md

Exit codes:
  0 — no findings
  1 — one or more semantic-link findings (review for wrong-target drift)
  2 — self-test failure
"""
from __future__ import annotations

import re
import json
import unicodedata
from html.parser import HTMLParser
from urllib.parse import urlsplit
import sys
import tempfile
from pathlib import Path

SLUG_RE = re.compile(r'\b[a-z0-9]+(?:-[a-z0-9]+)+\b')
ANCHOR_RE = re.compile(r'<a\s+[^>]*href="#([^"]+)"[^>]*>([^<]+)</a>', re.IGNORECASE)
ID_RE = re.compile(r'\bid="([^"]+)"')
MD_LINK_RE = re.compile(r'\[([^\]]+)\]\(#([^\)]+)\)')
MD_HEAD_RE = re.compile(r'\{#([^}]+)\}')


class LinkText(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.target = None
        self.parts = []
        self.pairs = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            href = dict(attrs).get("href", "")
            parsed = urlsplit(href)
            if href.startswith("#") or (not parsed.netloc and parsed.path in {"glossary", "/glossary"}):
                self.target, self.parts = parsed.fragment, []

    def handle_data(self, data):
        if self.target is not None:
            self.parts.append(data)

    def handle_endtag(self, tag):
        if tag == "a" and self.target is not None:
            self.pairs.append(("".join(self.parts).strip(), self.target))
            self.target, self.parts = None, []


def extract_pairs(content: str) -> list[tuple[str, str]]:
    """Extract full visible link text, including inline code/emphasis."""
    parser = LinkText()
    parser.feed(content)
    return parser.pairs + [(m[1].strip(), m[2].strip()) for m in MD_LINK_RE.finditer(content)]


def normalized_label(value: str) -> str:
    value = unicodedata.normalize("NFKC", value).casefold()
    return " ".join(re.sub(r"[-‐‑‒–—−]", " ", value).split()).strip(" .,:;¶")


def catalog_terms(entries: list[dict]) -> dict[str, set[str]]:
    """Only precise vocabulary is evidence of a wrong target; search aliases are broad."""
    catalog: dict[str, set[str]] = {}
    for entry in entries:
        for value in [entry["id"], entry["title"], *entry.get("match_terms", [])]:
            catalog.setdefault(normalized_label(value), set()).add(entry["id"])
    return catalog


def extract_ids(content: str) -> set[str]:
    """Extract all anchor ids (HTML id= and markdown {#...})."""
    ids: set[str] = set()
    ids.update(ID_RE.findall(content))
    ids.update(MD_HEAD_RE.findall(content))
    return ids


def slug_tokens(text: str) -> list[str]:
    """Return slug-looking tokens (lowercase, hyphen-joined) in text."""
    return SLUG_RE.findall(text.lower())


def lint_file(path: str, catalog: dict[str, set[str]] | None = None) -> list[tuple[str, str, str, str]]:
    """Resolve whole link labels, so `self-adjoint operator` is not split into slugs.

    Unknown descriptive link labels are not judged scientifically correct by this
    check. The structural checker separately verifies their destination exists.
    Ad-hoc documents without a catalogue retain the original slug regression rule.
    """
    content = Path(path).read_text()
    ids = extract_ids(content)
    if catalog is None:
        source = Path(__file__).resolve().parent.parent / "dashboard/src/data/glossary-entries.json"
        catalog = catalog_terms(json.loads(source.read_text())) if source.exists() else {}
    findings: list[tuple[str, str, str, str]] = []
    for text, href in extract_pairs(content):
        destinations = catalog.get(normalized_label(text), set())
        if destinations:
            if href not in destinations:
                findings.append((text, href, ", ".join(sorted(destinations)), "high"))
        elif not catalog:
            for slug in slug_tokens(text):
                if slug != href.lower():
                    findings.append((text, href, slug, "high" if slug in ids else "medium"))
    return findings


SELF_TEST_FIXTURES = [
    (
        "s289-drift-pre-fix-html",
        '<h3 id="proof-kind">proof kind</h3>'
        '<a href="#proof-kind">witness-depth</a>',
        1,
    ),
    (
        "s289-drift-post-fix-html",
        '<h3 id="proof-kind">proof kind</h3>'
        '<h3 id="witness-depth">witness depth</h3>'
        '<a href="#witness-depth">witness-depth</a>',
        0,
    ),
    (
        "plain-text-link",
        '<h3 id="triangle">Triangle</h3>'
        '<a href="#triangle">Triangle pattern</a>',
        0,
    ),
    (
        "acronym-link",
        '<h3 id="pvm">PVM</h3><a href="#pvm">PVM</a>',
        0,
    ),
    (
        "markdown-drift",
        "### proof kind {#proof-kind}\n[witness-depth](#proof-kind)",
        1,
    ),
    (
        "markdown-clean",
        "### witness depth {#witness-depth}\n[witness-depth](#witness-depth)",
        0,
    ),
    (
        "multi-slug-in-text-one-mismatch",
        '<h3 id="it-from-bit">it from bit</h3>'
        '<h3 id="witness-depth">witness depth</h3>'
        '<a href="#it-from-bit">witness-depth</a>',
        1,
    ),
]


def self_test() -> int:
    failures: list[str] = []
    for name, content, expected in SELF_TEST_FIXTURES:
        suffix = ".md" if "markdown" in name else ".js"
        with tempfile.NamedTemporaryFile(
            mode="w", suffix=suffix, delete=False
        ) as f:
            f.write(content)
            tmp = f.name
        try:
            findings = lint_file(tmp, catalog={})
            if len(findings) != expected:
                failures.append(
                    f"{name}: expected {expected} findings, got "
                    f"{len(findings)} — {findings}"
                )
        finally:
            Path(tmp).unlink(missing_ok=True)
    catalogue = catalog_terms([
        {"id": "self-adjoint-operator", "title": "self-adjoint operator", "match_terms": ["self-adjointness"], "aliases": ["operator"]},
        {"id": "essential-self-adjointness", "title": "essential self-adjointness", "match_terms": []},
        {"id": "mass-gap", "title": "mass gap", "match_terms": ["Yang–Mills"]},
        {"id": "yang-mills-2d", "title": "2D Yang–Mills", "match_terms": []},
    ])
    with tempfile.TemporaryDirectory() as folder:
        p = Path(folder) / "links.html"
        p.write_text('<a href="#self-adjoint-operator"><code>self-adjoint operator</code></a>'
                     '<a href="#essential-self-adjointness">essential self-adjointness</a>'
                     '<a href="#yang-mills-2d">Yang-Mills</a>'
                     '<a href="#mass-gap">operator</a>')
        found = lint_file(str(p), catalogue)
        if len(found) != 1 or found[0][0] != "Yang-Mills":
            failures.append(f"catalogue resolution expected only wrong 2D Yang-Mills target: {found}")
    if failures:
        print("SELF-TEST FAILURES:")
        for f in failures:
            print(f"  - {f}")
        return 2
    print(f"SELF-TEST: {len(SELF_TEST_FIXTURES) + 1} fixtures PASS")
    return 0


def main(argv: list[str]) -> int:
    if "--self-test" in argv:
        return self_test()
    args = [a for a in argv[1:] if not a.startswith("-")]
    if not args:
        args = [
            "dashboard/src/html/glossary.js",
            "docs/DASHBOARD-GLOSSARY.md",
        ]
    total = 0
    for path in args:
        if not Path(path).exists():
            print(f"skip: {path} not found")
            continue
        findings = lint_file(path)
        if findings:
            print(f"{path}:")
            for text, href, slug, severity in findings:
                print(
                    f'  [{severity}] text "{text}" -> #{href}  '
                    f'(expected target: {slug})'
                )
            total += len(findings)
        else:
            print(f"{path}: clean")
    if total > 0:
        print(
            f"\n{total} semantic-link finding(s) — "
            "review each for wrong-target drift (see session 289)"
        )
        return 1
    print("\nAll glossary files pass semantic-link check")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
