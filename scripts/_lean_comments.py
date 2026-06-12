#!/usr/bin/env python3
"""_lean_comments.py — shared, nested-aware Lean comment/string stripping.

Lean block comments NEST: `/- a /- b -/ c -/` is ONE comment. The regex
`re.sub(r"/-.*?-/", ..., flags=DOTALL)` strips only to the first `-/`, so
the tail of an outer comment is counted as code — any `sorry`/`axiom` word
there inflates token counts (s647 audit finding against narrative-audit.py
and sorry-doc-audit.py). Both strippers below replace stripped content with
SAME-SHAPE whitespace (newlines preserved, other chars → spaces), so line
numbers, columns, and `(?m)^` anchors all stay valid on the cleaned text.

Two entry points:

  strip_block_comments(src)
      Remove `/- ... -/` block comments only (nested-aware). Port of
      tautology-audit.py's _strip_block_comments — line/col preserving.

  strip_comments_and_strings(src)
      Single-pass scanner that removes block comments (nested-aware),
      `--` line comments, AND `"..."` string literals, tracking which
      state it is in. Ordering bugs are impossible by construction: a
      string literal containing `/-` does not open a phantom comment,
      and a comment containing `"` does not open a phantom string. The
      string strip matters for token counting: ProofStatus display
      labels like "sorry'd" and the `sorryD` constructor would otherwise
      be miscounted as real proof-term sorrys (ConstructiveProofChain
      tripped exactly this).
"""
from __future__ import annotations


def strip_block_comments(src: str) -> str:
    """Replace `/- ... -/` block comments (nested-aware) with same-shape
    whitespace so line numbers and columns stay stable."""
    out = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        if depth == 0 and i + 1 < n and src[i] == '/' and src[i + 1] == '-':
            depth = 1
            out.append('  ')
            i += 2
            continue
        if depth > 0:
            if i + 1 < n and src[i] == '/' and src[i + 1] == '-':
                depth += 1
                out.append('  ')
                i += 2
                continue
            if i + 1 < n and src[i] == '-' and src[i + 1] == '/':
                depth -= 1
                out.append('  ')
                i += 2
                continue
            out.append('\n' if src[i] == '\n' else ' ')
            i += 1
            continue
        out.append(src[i])
        i += 1
    return ''.join(out)


def strip_comments_and_strings(src: str) -> str:
    """Remove block comments (nested-aware), `--` line comments, and string
    literals in a single pass, replacing them with same-shape whitespace.

    State machine: code / block-comment(depth) / line-comment / string.
    Strings terminate at an unescaped `"` or (defensively) at a newline —
    raw newlines inside a Lean string literal are a syntax error anyway.
    """
    out = []
    i = 0
    n = len(src)
    depth = 0          # block-comment nesting depth
    in_line = False    # inside a -- line comment
    in_str = False     # inside a "..." string literal
    while i < n:
        c = src[i]
        nxt = src[i + 1] if i + 1 < n else ''
        if in_line:
            if c == '\n':
                in_line = False
                out.append('\n')
            else:
                out.append(' ')
            i += 1
            continue
        if in_str:
            if c == '\\' and nxt:
                out.append('  ')
                i += 2
                continue
            if c == '"':
                in_str = False
                out.append(' ')
                i += 1
                continue
            if c == '\n':       # defensive: unterminated string literal
                in_str = False
                out.append('\n')
                i += 1
                continue
            out.append(' ')
            i += 1
            continue
        if depth > 0:
            if c == '/' and nxt == '-':
                depth += 1
                out.append('  ')
                i += 2
                continue
            if c == '-' and nxt == '/':
                depth -= 1
                out.append('  ')
                i += 2
                continue
            out.append('\n' if c == '\n' else ' ')
            i += 1
            continue
        # in code
        if c == '/' and nxt == '-':
            depth = 1
            out.append('  ')
            i += 2
            continue
        if c == '-' and nxt == '-':
            in_line = True
            out.append('  ')
            i += 2
            continue
        if c == '"':
            in_str = True
            out.append(' ')
            i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)
