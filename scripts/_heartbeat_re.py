#!/usr/bin/env python3
"""_heartbeat_re.py — the ONE canonical heartbeat-header regex + helpers.

Single source of truth for parsing ``### Heartbeat N`` headers in
``heartbeats.md``. Imported by ``extract-heartbeats.py``,
``extract-heartbeat-signals.py`` and ``extract-heartbeat-digest.py`` so the
five-copy "keep this in sync" hazard — the cause of the old 252/219/244 count
disagreement — cannot drift again.

The two non-Python consumers cannot import this module:
  - ``scripts/emit-heartbeat.sh`` (bash) uses ``grep -oE '^### Heartbeat [0-9]+'``
  - ``~/.claude/hooks/nature-heartbeat.js`` (node) uses ``/^###\\s+Heartbeat\\s+(\\d+)\\b/gm``
``scripts/heartbeat-lint.py``'s cross-path count check guards those two copies:
if a header is written in a form one path counts and another misses (e.g. a
double space ``###  Heartbeat 306``), the lint fails loud.

Tolerated header forms (every entry MUST count):
  ### Heartbeat 253
  ### Heartbeat 3, The Resting Tower        (inline title — early/multi-track era)
  ### Heartbeat (sub-agent foo) 19          (sub-agent namespace, s453)
  ### Heartbeat Codex repository verification (named label)

Named capture groups:
  sub   — optional sub-agent role (None for main-orchestrator entries)
  num   — the heartbeat integer, or None for a named label
  label — a named label, or None for an integer header
  rest  — trailing text on the header line (an inline title, if any)
"""
from __future__ import annotations

import re
from typing import List

# THE canonical regex. \s+ (not literal spaces) so a stray double space still
# counts; named groups so callers never depend on positional indices.
HB_HEADER_RE = re.compile(
    r"^###[ \t]+Heartbeat[ \t]+(?:\(sub-agent[ \t]+(?P<sub>[^)\n]+)\)[ \t]+)?"
    r"(?:(?P<num>[0-9]+)\b(?P<rest>[^\n]*)|(?P<label>[^\s\n][^\n]*))$",
    re.MULTILINE,
)

# The stricter pattern bash/grep uses (literal single space, no sub-agent
# tolerance). Exposed so heartbeat-lint can compare the two counts and catch a
# header that escapes the bash monotonic-enforcement path.
HB_HEADER_BASH_RE = re.compile(r"^### Heartbeat [0-9]+", re.MULTILINE)


def labels(text: str) -> List[int]:
    """All heartbeat numbers, in document order (newest-first as stored)."""
    return [int(m.group("num")) for m in HB_HEADER_RE.finditer(text)
            if m.group("num") is not None]


def label(match: re.Match) -> str:
    """Authored label without interpreting named labels as counter values."""
    return (match.group("num") or match.group("label")).strip()


def count(text: str) -> int:
    """Canonical entry count."""
    return sum(1 for _ in HB_HEADER_RE.finditer(text))


def max_label(text: str) -> int:
    """Largest heartbeat number, or 0 if none."""
    ls = labels(text)
    return max(ls) if ls else 0
