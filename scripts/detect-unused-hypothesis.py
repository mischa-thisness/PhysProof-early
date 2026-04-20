#!/usr/bin/env python3
"""
detect-unused-hypothesis.py — Detect theorems whose declared hypotheses are
never referenced in the proof body.

A theorem like

    theorem foo (h : P) (g : Q) : R := by exact bar

typechecks and counts toward "proved", but `h` and `g` are load-bearing
only by existing. If the proof never mentions `h` or `g`, they are cosmetic
window-dressing — the theorem is really `R := bar`, with the `(h : P)` and
`(g : Q)` adding imagined constraints that never bind.

This is related to but distinct from conditional-form detection: a
conditional-form theorem uses its hypotheses (as tuple components) but to
trivial effect; an unused-hypothesis theorem truly ignores them.

Detection strategy
------------------
1. Parse each theorem's signature — extract explicit `(name : Type)` binders.
2. Parse the proof body — get the term/tactic text.
3. For each explicit binder name, check whether it appears as an identifier
   in the proof body (word-boundary match, Unicode-aware).
4. Skip autobound binders `{...}` and typeclass binders `[...]` — those
   are conventionally unused-by-name.
5. Skip names starting with `_` (explicitly marked as ignored).
6. Skip `rfl`/`trivial`/`by decide` proofs — those have no room for hyps
   and the binder presence is likely intentional (e.g., for arity).

Output: `.unused-hypothesis-report.json`

Usage:
    python3 scripts/detect-unused-hypothesis.py
    python3 scripts/detect-unused-hypothesis.py --summary
    python3 scripts/detect-unused-hypothesis.py --json
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".unused-hypothesis-report.json")

# Proofs where unused hyps are usually intentional (arity / API shape).
TRIVIAL_PROOF_PREFIXES = (
    "rfl", "trivial", "decide", "by decide", "by rfl", "by trivial",
    "by simp", "by norm_num", "by ring", "by omega", "by positivity",
)

# Identifier = word chars + Greek letters + Unicode letters already used in project
IDENT_RE = re.compile(r"[A-Za-z_Ͱ-Ͽἀ-῿][\wͰ-Ͽἀ-῿']*")


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def strip_block_comments(s):
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if depth == 0 and s[i:i+2] == "/-":
            depth = 1
            i += 2
            continue
        if depth > 0 and s[i:i+2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i+2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    return "".join(out)


def extract_theorems(filepath):
    """Yield (name, line, explicit_hyps, proof_text) for each theorem."""
    try:
        with open(filepath, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        return

    clean = strip_block_comments(content)
    clean = re.sub(r"--.*$", "", clean, flags=re.MULTILINE)
    lines = clean.split("\n")

    i = 0
    while i < len(lines):
        line = lines[i]
        m = re.match(r"^\s*(theorem|lemma)\s+(\S+)", line)
        if not m:
            i += 1
            continue
        name = m.group(2)
        thm_line = i + 1

        # Collect signature through first `:=`
        sig_parts = [line]
        j = i + 1
        combined = line
        while ":=" not in combined and j < len(lines) and j < i + 200:
            sig_parts.append(lines[j])
            combined = "\n".join(sig_parts)
            j += 1
        if ":=" not in combined:
            i = j
            continue

        sig_text, _, body_start = combined.partition(":=")

        # Collect proof body until a blank line + next top-level decl,
        # or end of file.
        body_parts = [body_start]
        k = j
        while k < len(lines) and k < j + 500:
            cur = lines[k]
            stripped = cur.strip()
            if re.match(r"^(theorem|lemma|def|noncomputable|instance|class|structure|namespace|end\s|open\s|assert_no_sorry|#check|#eval|#print)\b", stripped):
                break
            body_parts.append(cur)
            k += 1
        proof_text = "\n".join(body_parts).strip()

        hyps = extract_explicit_hypotheses(sig_text, name)
        yield {
            "name": name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_line,
            "hypotheses": hyps,
            "proof_text": proof_text,
            "signature_text": sig_text.strip(),
        }
        i = k if k > i else i + 1


def extract_explicit_hypotheses(signature, thm_name):
    """Extract explicit parenthesized binders like `(name : Type)`.

    Multiple names per binder allowed: `(a b : Nat)` → ['a', 'b'].
    Skips {auto}, [typeclass], and binders with no name part.
    """
    # Strip theorem keyword + name from the front
    sig = signature
    m = re.search(r"(theorem|lemma)\s+" + re.escape(thm_name), sig)
    if m:
        sig = sig[m.end():]
    # Strip conclusion (everything after the last top-level `:`)
    sig = _strip_conclusion(sig)

    names = []
    # Walk character-by-character to find `(...)` groups at depth 0.
    depth = 0
    buf = []
    open_ch = None
    for ch in sig:
        if ch in "({[⟨":
            if depth == 0:
                open_ch = ch
                buf = []
            depth += 1
            continue
        if ch in ")}]⟩":
            depth -= 1
            if depth == 0 and open_ch == "(":
                names.extend(_parse_binder_names("".join(buf)))
            open_ch = None
            continue
        if depth >= 1 and open_ch == "(":
            buf.append(ch)
    return names


def _parse_binder_names(inner):
    """Parse `name1 name2 : Type` → ['name1', 'name2']."""
    inner = inner.strip()
    if ":" not in inner:
        return []
    name_part, _, _rest = inner.partition(":")
    names = []
    for tok in name_part.split():
        tok = tok.strip()
        # Skip binder modifiers
        if tok in ("@", "noncomputable", "protected"):
            continue
        # Skip anonymous or underscore
        if tok.startswith("_"):
            continue
        if IDENT_RE.fullmatch(tok):
            names.append(tok)
    return names


def _strip_conclusion(sig):
    """Remove the final `: ReturnType` from a signature."""
    depth = 0
    last_colon = -1
    i = 0
    while i < len(sig):
        c = sig[i]
        if c in "({[⟨":
            depth += 1
        elif c in ")}]⟩":
            depth = max(0, depth - 1)
        elif c == ":" and depth == 0:
            if i + 1 < len(sig) and sig[i + 1] in ":=":
                pass
            else:
                last_colon = i
        i += 1
    if last_colon < 0:
        return sig
    return sig[:last_colon]


def proof_is_trivial(proof_text):
    s = proof_text.strip()
    for prefix in TRIVIAL_PROOF_PREFIXES:
        if s == prefix or s.startswith(prefix + " ") or s.startswith(prefix + "\n"):
            return True
    return False


def find_unused_hypotheses(thm):
    """Find hypotheses that are TRULY cosmetic:
    don't appear in conclusion, nor in any other binder's type,
    nor in the proof body. A truly cosmetic binder can be removed
    without changing the theorem's meaning.
    """
    proof = thm["proof_text"]
    if proof_is_trivial(proof):
        return []
    sig = thm["signature_text"]
    # Strip only the theorem-keyword + name prefix from the signature, keep binders + conclusion
    m = re.search(r"(theorem|lemma)\s+" + re.escape(thm["name"]), sig)
    sig_tail = sig[m.end():] if m else sig
    used = set(IDENT_RE.findall(proof))
    sig_idents = set(IDENT_RE.findall(sig_tail))
    # Count occurrences of each name in the signature — a binder that appears
    # only once (its own declaration) and not elsewhere is cosmetic.
    unused = []
    for h in thm["hypotheses"]:
        if h in used:
            continue  # appears in proof body → used
        occurrences = len(re.findall(r"\b" + re.escape(h) + r"\b", sig_tail))
        if occurrences <= 1:
            # Only appears at its own binding site → cosmetic
            unused.append(h)
    return unused


def scan_all():
    findings = []
    for fp in find_lean_files(LEAN_DIR):
        for thm in extract_theorems(fp):
            if not thm["hypotheses"]:
                continue
            unused = find_unused_hypotheses(thm)
            if unused:
                findings.append({
                    "name": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "unused": unused,
                    "total_hypotheses": len(thm["hypotheses"]),
                    "proof_preview": thm["proof_text"][:160].replace("\n", " "),
                })
    return findings


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    args = ap.parse_args()

    findings = scan_all()
    # Sort by (unused-count desc, name asc)
    findings.sort(key=lambda x: (-len(x["unused"]), x["name"]))

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "findings": findings,
        "stats": {
            "total_findings": len(findings),
            "findings_with_3plus": sum(1 for f in findings if len(f["unused"]) >= 3),
        },
    }
    with open(REPORT_PATH, "w") as fh:
        json.dump(report, fh, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
        return

    if args.summary:
        print(f"Unused-hypothesis findings: {len(findings)}")
        print(f"  with 3+ unused: {report['stats']['findings_with_3plus']}")
        return

    print("=" * 64)
    print(f"UNUSED-HYPOTHESIS SCANNER — {len(findings)} theorems flagged")
    print("=" * 64)
    print()
    for f in findings[:60]:
        print(f"  {f['file']}:{f['line']}  {f['name']}")
        print(f"    unused ({len(f['unused'])}/{f['total_hypotheses']}): {', '.join(f['unused'])}")
    if len(findings) > 60:
        print(f"  ... and {len(findings) - 60} more (see {os.path.relpath(REPORT_PATH, PROJECT_DIR)})")
    print()
    print("=" * 64)


if __name__ == "__main__":
    main()
