#!/usr/bin/env python3
"""_lean_decl_re.py — the ONE canonical Lean declaration-header regex.

Single source of truth for matching Lean 4 declaration headers in the
honesty detectors and census scripts. Follows the ``_heartbeat_re.py``
precedent: before this module each scanner carried its own drifted copy
of the same regex, and the drift was a silent false-negative class in
build-gated honesty machinery (s647 audit): ``tautology-audit.py`` and
``detect-vacuous.py`` missed every ``private theorem``, the axiom census
(``axiom-dependency-matrix.py`` / ``axiom-stratification.py``) missed all
``private axiom`` declarations, and ``detect-conditional-form.py``
skipped every ``lemma``. A tautological or axiom-discharged proof could
hide behind a ``private`` modifier.

Handles, on a single line:
  - attribute blocks before the keyword: ``@[simp]``, ``@[simp, norm_cast]``,
    any number of them (``@[a] @[b] theorem …``)
  - modifiers in any order, any subset: ``private`` / ``protected`` /
    ``noncomputable`` / ``partial`` / ``unsafe`` / ``scoped`` / ``local``
    (so ``private axiom``, ``private noncomputable def``,
    ``noncomputable private def`` all match)
  - declaration kinds: theorem / lemma / def / abbrev / axiom / instance /
    structure / class / inductive / opaque
  - unicode identifiers (``σ_mult'``, ``Ns.foo``, ``M_φ_selfAdjoint``)

Known non-matches (intentional, same as every predecessor copy):
  - anonymous instances (``instance : Foo where``) — no name to census
  - attribute blocks on their *own* line above the keyword — the
    declaration line itself still matches, so nothing is lost
  - ``«quoted identifiers with spaces»`` — vanishingly rare in this repo

Named capture groups:
  indent — leading indentation ([ \\t]* only, so re.MULTILINE callers get
           exact line positions — \\s* would swallow newlines)
  kind   — the declaration keyword (theorem / lemma / axiom / …)
  name   — the declared identifier (dots, primes, unicode all included)

Building blocks (``ATTRS`` / ``MODIFIERS``) are exported so scanners can
compose their own stop-at-next-declaration regexes with the same
modifier tolerance.
"""
from __future__ import annotations

import re
from typing import Tuple

# Attribute blocks on the declaration line: `@[simp]`, `@[nolint foo]`, …
# [ \t]* (not \s*) so a MULTILINE match never starts on a previous line.
ATTRS = r"(?:@\[[^\]]*\][ \t]*)*"

# Declaration modifiers — any order, any subset.
MODIFIERS = (
    r"(?:(?:private|protected|noncomputable|partial|unsafe|scoped|local)"
    r"[ \t]+)*"
)

# Everything that can precede the declaration keyword on its line.
DECL_PREFIX = ATTRS + MODIFIERS

# All declaration kinds the honesty/census scripts care about.
KINDS: Tuple[str, ...] = (
    "theorem", "lemma", "def", "abbrev", "axiom", "instance",
    "structure", "class", "inductive", "opaque",
)

# Identifier: any run of non-space, non-delimiter chars. Covers unicode,
# primes (foo'), dots (Ns.foo), subscripts — everything Lean allows that
# the scanners need.
NAME = r"(?P<name>[^\s:({\[⟨]+)"


def decl_re(*kinds: str, multiline: bool = False) -> "re.Pattern[str]":
    """Compile THE declaration-header regex, restricted to `kinds`
    (defaults to all of `KINDS`).

    With ``multiline=True`` the pattern is compiled with ``re.MULTILINE``
    for `finditer` over whole-file content; the `[ \\t]*` indent keeps
    `m.start()`-based line arithmetic exact.
    """
    ks = kinds if kinds else KINDS
    pat = (
        r"^(?P<indent>[ \t]*)" + DECL_PREFIX
        + r"(?P<kind>" + "|".join(ks) + r")\s+" + NAME
    )
    return re.compile(pat, re.MULTILINE if multiline else 0)


# THE canonical instances. Import these instead of re-deriving.
DECL_RE = decl_re()                                  # every kind
THEOREM_RE = decl_re("theorem", "lemma")             # proof-bearing decls
AXIOM_RE = decl_re("axiom", multiline=True)          # axiom census (finditer)
AXIOM_LINE_RE = decl_re("axiom")                     # axiom census (per-line)
BODY_STOP_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX
    + r"(?:theorem|lemma|def|abbrev|axiom|instance|class|structure|inductive"
    r"|opaque|example|namespace|end\b|open\s(?![^\n]*\bin\b)|section\b|attribute\b|variable\b"
    r"|assert_no_sorry|assert_not_vacuous|#check|#eval|#print|#guard|/-!)"
)

