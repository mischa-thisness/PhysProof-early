#!/usr/bin/env python3
"""_ledger_lists.py — read a `def <name> : List String := [ ... ]` block out of a
Lean file (PhysProof/Axioms/MathLibDebt.lean's `mathlibDebtItems` and
`frontierResearchItems`) without being cut short by a bracket in a comment.

Why this exists (s913). axiom-stratification.py located each list with the
non-greedy regex `\\[(.*?)\\]`, which ends at the FIRST `]` after the opening
bracket, including one inside a `--` comment. The s913 re-pricing of the Stone
entry wrote "[Nontrivial H]" in a comment at MathLibDebt.lean:279, the parse
stopped there after 5 of the list's 55 entries, and 42 live debt axioms
silently fell from Mathlib-debt (level 2) to level 4 or 5; release-audit then
read the Yang-Mills pillar as BLOCKED (33) instead of BLOCKED (3), and the
trust-weighted headline as 590.3 instead of 597.5. An older comment (now :1124)
(`!![-1,0,-2; 0,-2,0; -2,0,1]`) had already been hiding 3 tail entries since
it was written. scripts/push-dashboard.sh's `_reg_body` had solved the same
trap with a comment-aware line walk; this module is the comment-aware reader
for Python callers.

`list_block` scans characters, skipping `--` line comments, nested `/- … -/`
block comments and string literals, and returns the text between the opening
bracket and ITS matching bracket. `entry_lines` is an independent,
line-oriented count (entry lines up to the first line that is exactly `]`);
callers compare the two and warn loudly on disagreement, so a future layout
change fails visibly instead of silently.

Self-test (planted fixtures, each of which the old regex gets wrong):
    python3 scripts/_ledger_lists.py --self-test
"""
from __future__ import annotations

import re
import sys
from typing import List, Optional

_OPEN_RE = r"def\s+{name}\s*:\s*List\s+String\s*:?=\s*\["
_ENTRY_LINE_RE = re.compile(r'^\s*"([^"\\]+)"\s*,?\s*(--.*)?$')


def list_block(content: str, name: str) -> Optional[str]:
    """Body of `def <name> : List String := [ … ]`, between the opening bracket
    and its matching closing bracket, ignoring brackets inside `--` comments,
    `/- … -/` comments (nested) and string literals. None when the def, its
    opening bracket, or a matching close is missing."""
    m = re.search(_OPEN_RE.format(name=re.escape(name)), content)
    if not m:
        return None
    start = i = m.end()
    n, depth = len(content), 1
    while i < n:
        if content.startswith("--", i):
            j = content.find("\n", i)
            i = n if j < 0 else j + 1
            continue
        if content.startswith("/-", i):
            nest, i = 1, i + 2
            while i < n and nest:
                if content.startswith("/-", i):
                    nest, i = nest + 1, i + 2
                elif content.startswith("-/", i):
                    nest, i = nest - 1, i + 2
                else:
                    i += 1
            continue
        c = content[i]
        if c == '"':
            i += 1
            while i < n and content[i] != '"':
                i += 2 if content[i] == "\\" else 1
            i += 1
            continue
        if c == "[":
            depth += 1
        elif c == "]":
            depth -= 1
            if depth == 0:
                return content[start:i]
        i += 1
    return None


def entry_lines(content: str, name: str) -> Optional[List[str]]:
    """Independent count: the quoted entries on their own lines between the
    `def <name>` line and the first line that is exactly `]` (the ledger's
    layout). None when either end is missing."""
    lines = content.split("\n")
    k = next((i for i, ln in enumerate(lines)
              if re.match(r"\s*def\s+" + re.escape(name) + r"\b", ln)), None)
    if k is None:
        return None
    out: List[str] = []
    for ln in lines[k + 1:]:
        if ln.strip() == "]":
            return out
        mm = _ENTRY_LINE_RE.match(ln)
        if mm:
            out.append(mm.group(1))
    return None


def _self_test() -> int:
    old = lambda c, nm: (re.search(_OPEN_RE.format(name=nm) + r"(.*?)\]", c, re.DOTALL) or [None, ""])[1]
    base = ('def items : List String :=\n  [ -- opening comment\n'
            '    "a_axiom",\n      -- see [Nontrivial H] here\n'
            '    "b_axiom",\n      -- half-open interval (0, 1] and a dangling arXiv [2101.\n'
            '    "c_axiom",\n      /- a stray ] in a block comment -/\n'
            '    "d₀_axiom",\n      /- nested /- [ -/ still a comment ] -/\n'
            '    "e]str",\n  ]\n'
            'def other : List String := [ "z" ]\n')
    want = ["a_axiom", "b_axiom", "c_axiom", "d₀_axiom", "e]str"]
    fails = 0

    def check(label: str, ok: bool) -> None:
        nonlocal fails
        print(f"  {'pass' if ok else 'FAIL'}  {label}")
        fails += 0 if ok else 1

    blk = list_block(base, "items")
    got = re.findall(r'"([^"\\]+)"', "\n".join(ln.split("--")[0] for ln in (blk or "").split("\n")))
    check("list_block reads all five entries past unbalanced brackets in line comments, block comments, a nested block comment and a string", got == want)
    check("entry_lines agrees with list_block", entry_lines(base, "items") == want)
    check("mutation control: the pre-s913 regex stops at the first comment bracket",
          re.findall(r'"([^"\\]+)"', old(base, "items")) == ["a_axiom"])
    check("an unclosed list returns None, not a truncated block",
          list_block(base.replace("  ]\n", "", 1).split("def other")[0], "items") is None)
    check("a missing def returns None", list_block(base, "nope") is None and entry_lines(base, "nope") is None)
    check("a second list is read independently", list_block(base, "other").strip() == '"z"')
    print("_ledger_lists self-test: " + ("all 6 cases pass" if not fails else f"{fails} FAILED"))
    return 1 if fails else 0


if __name__ == "__main__":
    if "--self-test" in sys.argv[1:]:
        sys.exit(_self_test())
    print(__doc__)
