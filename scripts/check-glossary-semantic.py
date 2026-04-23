#!/usr/bin/env python3
"""Glossary semantic-link linter.

Catches the class of drift where a link's visible text is a slug-like
phrase (e.g. "witness-depth") that differs from the href anchor (e.g.
"#proof-kind"), even when both text and anchor are individually valid.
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
import sys
import tempfile
from pathlib import Path

SLUG_RE = re.compile(r'\b[a-z0-9]+(?:-[a-z0-9]+)+\b')
ANCHOR_RE = re.compile(r'<a\s+[^>]*href="#([^"]+)"[^>]*>([^<]+)</a>', re.IGNORECASE)
ID_RE = re.compile(r'\bid="([^"]+)"')
MD_LINK_RE = re.compile(r'\[([^\]]+)\]\(#([^\)]+)\)')
MD_HEAD_RE = re.compile(r'\{#([^}]+)\}')


def extract_pairs(content: str) -> list[tuple[str, str]]:
    """Extract (link_text, href_target) pairs from HTML and markdown."""
    pairs: list[tuple[str, str]] = []
    for m in ANCHOR_RE.finditer(content):
        pairs.append((m.group(2).strip(), m.group(1).strip()))
    for m in MD_LINK_RE.finditer(content):
        pairs.append((m.group(1).strip(), m.group(2).strip()))
    return pairs


def extract_ids(content: str) -> set[str]:
    """Extract all anchor ids (HTML id= and markdown {#...})."""
    ids: set[str] = set()
    ids.update(ID_RE.findall(content))
    ids.update(MD_HEAD_RE.findall(content))
    return ids


def slug_tokens(text: str) -> list[str]:
    """Return slug-looking tokens (lowercase, hyphen-joined) in text."""
    return SLUG_RE.findall(text.lower())


def lint_file(path: str) -> list[tuple[str, str, str, str]]:
    """Return findings: (link_text, href, mismatch_slug, severity)."""
    content = Path(path).read_text()
    ids = extract_ids(content)
    pairs = extract_pairs(content)
    findings: list[tuple[str, str, str, str]] = []
    for text, href in pairs:
        for slug in slug_tokens(text):
            if slug != href.lower():
                severity = "high" if slug in ids else "medium"
                findings.append((text, href, slug, severity))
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
            findings = lint_file(tmp)
            if len(findings) != expected:
                failures.append(
                    f"{name}: expected {expected} findings, got "
                    f"{len(findings)} — {findings}"
                )
        finally:
            Path(tmp).unlink(missing_ok=True)
    if failures:
        print("SELF-TEST FAILURES:")
        for f in failures:
            print(f"  - {f}")
        return 2
    print(f"SELF-TEST: {len(SELF_TEST_FIXTURES)} fixtures PASS")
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
                    f'(slug "{slug}" differs from href)'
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
