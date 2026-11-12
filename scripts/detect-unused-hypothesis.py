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
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _atomic_json import write_json  # noqa: E402
from _lean_comments import strip_comments_and_strings  # noqa: E402
from _lean_decl_re import DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".unused-hypothesis-report.json")

# Proofs where unused hyps are usually intentional (arity / API shape).
TRIVIAL_PROOF_PREFIXES = (
    "rfl", "trivial", "decide", "by decide", "by rfl", "by trivial",
    "by simp", "by norm_num", "by ring", "by omega", "by positivity",
)

# Identifier = word chars + Greek letters + subscripts/superscripts + primes
IDENT_RE = re.compile(r"[A-Za-z_Ͱ-Ͽἀ-῿][\wͰ-Ͽἀ-῿\u2070-\u209f']*")

THEOREM_DECL_RE = decl_re("theorem", "lemma")
STOP_DECL_RE = re.compile(
    r"^[ \t]*"
    + DECL_PREFIX
    + r"(?:theorem|lemma|def|abbrev|axiom|instance|class|structure|inductive|"
    r"opaque|example|namespace|section|end\b|assert_no_sorry|assert_not_vacuous|"
    r"#check|#eval|#print|#guard|/-!)\b"
)


def _find_top_level_assign(text: str) -> int:
    """Return index of first top-level `:=` outside `()`, `{}`, `[]`, `⟨⟩`, or -1."""
    depth = 0
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in "({[\u27e8":
            depth += 1
        elif c in ")}]\u27e9":
            depth = max(0, depth - 1)
        elif depth == 0 and c == ":" and i + 1 < n and text[i + 1] == "=":
            return i
        i += 1
    return -1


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

    clean = strip_comments_and_strings(content)
    lines = clean.split("\n")
    # strip_comments_and_strings preserves line numbering, so the raw source indexes
    # identically. Authors record a deliberate unused hypothesis in prose — in
    # the docstring or an in-body NOTE — and analysis runs on the comment-free
    # text, so that prose was invisible and every documented case was reported
    # as if undiscovered.
    raw_lines = content.split("\n")

    i = 0
    while i < len(lines):
        line = lines[i]
        m = THEOREM_DECL_RE.match(line)
        if not m:
            i += 1
            continue
        name = m.group("name")
        thm_line = i + 1

        # Collect signature through first top-level `:=` (ignoring default binder `:=`)
        sig_parts = [line]
        j = i + 1
        assign_idx = _find_top_level_assign(line)
        while assign_idx < 0 and j < len(lines) and j < i + 250:
            if STOP_DECL_RE.match(lines[j]) or raw_lines[j].strip().startswith("/-!"):
                break
            sig_parts.append(lines[j])
            assign_idx = _find_top_level_assign("\n".join(sig_parts))
            j += 1
        if assign_idx < 0:
            i = j
            continue

        combined = "\n".join(sig_parts)
        sig_text = combined[:assign_idx]
        body_start = combined[assign_idx + 2:]

        # Collect proof body until next declaration (including `private`,
        # `protected`, `noncomputable`, and `@[...]` declarations!) or EOF.
        body_parts = [body_start]
        k = j
        while k < len(lines) and k < j + 500:
            cur = lines[k]
            if STOP_DECL_RE.match(cur) or raw_lines[k].strip().startswith("/-!"):
                break
            # `open X in` is a legal construct INSIDE a proof body and is
            # indented; only a column-0 `open` without `in` starts a new scope.
            if re.match(r"^open\s(?![^\n]*\bin\b)", cur):
                break
            body_parts.append(cur)
            k += 1
        proof_text = "\n".join(body_parts).strip()

        hyps = extract_explicit_hypotheses(sig_text, name)
        # The prose around the declaration, with comments intact: the preceding
        # docstring block plus the raw proof body.
        doc_start = i - 1
        while doc_start > 0 and raw_lines[doc_start - 1].strip() != "":
            doc_start -= 1
            if i - doc_start > 60:
                break
        prose = "\n".join(raw_lines[doc_start:min(k, len(raw_lines))])
        yield {
            "name": name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_line,
            "hypotheses": hyps,
            "proof_text": proof_text,
            "signature_text": sig_text.strip(),
            "prose": prose,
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
    """Parse `name1 name2 : Type` → ['name1', 'name2'] (skipping `(x := val)` without type)."""
    inner = inner.strip()
    # Find first top-level `:` (not `:=` or `::`)
    depth = 0
    colon_idx = -1
    i = 0
    while i < len(inner):
        ch = inner[i]
        if ch in "({[\u27e8":
            depth += 1
        elif ch in ")}]\u27e9":
            depth = max(0, depth - 1)
        elif ch == ":" and depth == 0:
            if i + 1 < len(inner) and inner[i + 1] in ":=":
                return []
            colon_idx = i
            break
        i += 1
    if colon_idx < 0:
        return []
    name_part = inner[:colon_idx]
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



# Tactics that consume local hypotheses IMPLICITLY from context — a proof
# using any of these cannot be scanned by name-match alone. Hypotheses flagged
# as "unused" in such a proof are likely false positives (the tactic reaches
# into the proof context and uses them without naming them).
#
# Session 308: this list is why 7 of the 7 "3+ unused" high-severity findings
# investigated were all implicit-use false positives. The detector now records
# a `confidence` field so consumers can prioritise the truly cosmetic subset.
IMPLICIT_CONTEXT_TACTICS = (
    "linarith", "nlinarith", "polyrith", "omega", "simp", "simpa",
    "positivity", "gcongr", "norm_num", "ring", "ring_nf", "field_simp",
    "aesop", "tauto", "trivial", "decide", "assumption", "exact?",
    "apply?", "bv_omega", "bv_decide",
    # `_` is a word character, so `\bsimp\b` never matched `simp_all` — and
    # `rwa` is `rw ...; assumption`, which closes from the context by name-free
    # search. Both were absent, so hypotheses they consume were reported unused
    # at HIGH confidence (orthProj_ext's `h`, whose removal makes the theorem
    # false; summable_unitary_smul's `hs`).
    "simp_all", "simp_arith", "rwa", "grind", "fun_prop", "bound",
    "measurability", "continuity", "subst_vars", "solve_by_elim",
)

_IMPLICIT_TACTIC_RE = re.compile(
    r"\b(" + "|".join(re.escape(t) for t in IMPLICIT_CONTEXT_TACTICS) + r")\b"
)


def proof_uses_implicit_context_tactic(proof: str) -> bool:
    """Return True if the proof body uses any tactic that can consume
    hypotheses from the local context without naming them explicitly."""
    return bool(_IMPLICIT_TACTIC_RE.search(proof))


# Lean identifiers may end in a prime (`ω'`, `d'`, `x'`). Python's `\b` is a
# transition between a word and a non-word character, and `'` is not a word
# character — so `\bω'\b` requires a word character AFTER the prime and can
# never match `ω' ∈ ...`. Every primed binder therefore counted zero
# occurrences in its own signature and was reported unused, even when it was
# the subject of the conclusion. Match on identifier boundaries instead.
_IDENT_CHARS = r"A-Za-z0-9_'!?Ͱ-Ͽἀ-῿₀-₉"


def _ident_occurrences(name, text):
    return re.findall(
        r"(?<![" + _IDENT_CHARS + r"])" + re.escape(name) + r"(?![" + _IDENT_CHARS + r"])",
        text,
    )


# Phrases this codebase actually uses to record a deliberately-unused binder.
# Mirrors `has_conditional_form_annotation` in detect-conditional-form.py, where
# 21 of 22 findings turned out to be already on record; the same was true here
# for 7 of 13 and nothing surfaced it.
_ANNOTATION_PHRASES = (
    "unused in the proof", "not consumed", "is not used", "are unused",
    "retained for", "for downstream compatibility", "physical context only",
    "type signature is weaker", "tautology by assumption",
    "tautology by definitional unfolding", "the type signature, not the proof",
    "do not discharge", "honest_open_gap", "permanent-by-design",
    "weaker than the intended physics",
)


def has_unused_hypothesis_annotation(thm) -> bool:
    """True when the author already recorded that a binder is not consumed.

    Whitespace is collapsed first: docstrings wrap, so a phrase like "not
    consumed" routinely straddles a line break and a literal substring test
    misses it.
    """
    prose = re.sub(r"\s+", " ", (thm.get("prose") or "")).lower()
    return any(p in prose for p in _ANNOTATION_PHRASES)


def find_unused_hypotheses(thm):
    """Find hypotheses that are TRULY cosmetic:
    don't appear in conclusion, nor in any other binder's type,
    nor in the proof body. A truly cosmetic binder can be removed
    without changing the theorem's meaning.

    Returns `(unused, confidence)` where `confidence ∈ {"high", "low"}`:
    - high: proof is term-mode or uses only explicit-name tactics
    - low: proof uses `linarith` / `omega` / `simp` / etc., which pull
      hypotheses from context implicitly; any "unused" finding here is
      suspect.
    """
    proof = thm["proof_text"]
    if proof_is_trivial(proof):
        return [], "high"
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
        occurrences = len(_ident_occurrences(h, sig_tail))
        if occurrences <= 1:
            # Only appears at its own binding site → cosmetic
            unused.append(h)
    confidence = "low" if (unused and proof_uses_implicit_context_tactic(proof)) else "high"
    return unused, confidence


def scan_all(scan_root=None):
    findings = []
    root_dir = scan_root if scan_root else LEAN_DIR
    for fp in find_lean_files(root_dir):
        for thm in extract_theorems(fp):
            if not thm["hypotheses"]:
                continue
            unused, confidence = find_unused_hypotheses(thm)
            if unused:
                findings.append({
                    "name": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "unused": unused,
                    "total_hypotheses": len(thm["hypotheses"]),
                    "confidence": confidence,
                    "self_annotated": has_unused_hypothesis_annotation(thm),
                    "proof_preview": thm["proof_text"][:160].replace("\n", " "),
                })
    return findings


def run_self_test() -> int:
    """Run isolated regression self-tests in a temporary directory."""
    import tempfile

    with tempfile.TemporaryDirectory() as td:
        sample = os.path.join(td, "Sample.lean")
        with open(sample, "w", encoding="utf-8") as fh:
            fh.write(
                """
axiom closed_goal : 1 = 1

-- Public theorem ignores `h_unused`; immediately followed by `private theorem`
-- that DOES use a binder named `h_unused`! Old scanner concatenated the private
-- theorem onto `pub_thm`'s body and missed `pub_thm` completely.
theorem pub_thm (h_unused : 2 = 2) : 1 = 1 := by
  exact closed_goal

private theorem priv_helper (h_unused : 2 = 2) : 2 = 2 := by
  exact h_unused

@[simp] private lemma attr_priv_unused (h_cosmetic : 3 = 3) : 1 = 1 := by
  exact closed_goal
"""
            )
        res = scan_all(scan_root=td)
        by_name = {r["name"]: r["unused"] for r in res}
        assert by_name.get("pub_thm") == ["h_unused"], f"missed pub_thm: {by_name}"
        assert "priv_helper" not in by_name, f"false positive on priv_helper: {by_name}"
        assert by_name.get("attr_priv_unused") == ["h_cosmetic"], (
            f"missed @[simp] private lemma: {by_name}"
        )

    print("detect-unused-hypothesis.py --self-test: OK")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--self-test", action="store_true",
                    help="Run built-in regression self-tests and exit")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report file; use for adversarial "
                         "self-test against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    if args.self_test:
        return run_self_test()

    skip_report_write = args.root is not None
    findings = scan_all(scan_root=args.root)
    # Sort by (confidence high first, unused-count desc, name asc).
    # High-confidence findings rise to the top — those are the ones actually
    # worth removing the hypothesis for.
    findings.sort(key=lambda x: (
        0 if x.get("confidence") == "high" else 1,
        -len(x["unused"]),
        x["name"],
    ))

    high_conf = [f for f in findings if f.get("confidence") == "high"]
    low_conf = [f for f in findings if f.get("confidence") == "low"]

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "findings": findings,
        "stats": {
            "total_findings": len(findings),
            "findings_with_3plus": sum(1 for f in findings if len(f["unused"]) >= 3),
            "high_confidence": len(high_conf),
            "low_confidence": len(low_conf),
            "high_confidence_3plus": sum(1 for f in high_conf if len(f["unused"]) >= 3),
        },
    }
    if not skip_report_write:
        write_json(REPORT_PATH, report, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
        return

    if args.summary:
        print(f"Unused-hypothesis findings: {len(findings)} (high-confidence {len(high_conf)}, low-confidence {len(low_conf)})")
        print(f"  with 3+ unused: {report['stats']['findings_with_3plus']} total, {report['stats']['high_confidence_3plus']} high-confidence")
        return

    print("=" * 64)
    print(f"UNUSED-HYPOTHESIS SCANNER — {len(findings)} theorems flagged")
    print(f"  high-confidence (truly cosmetic): {len(high_conf)}")
    print(f"  low-confidence (implicit-use tactics may reach these): {len(low_conf)}")
    print("=" * 64)
    print()
    for f in findings[:60]:
        conf = f.get("confidence", "?")
        tag = "★" if conf == "high" else "·"
        print(f"  {tag} {f['file']}:{f['line']}  {f['name']}  [{conf}-conf]")
        print(f"    unused ({len(f['unused'])}/{f['total_hypotheses']}): {', '.join(f['unused'])}")
    if len(findings) > 60:
        print(f"  ... and {len(findings) - 60} more (see {os.path.relpath(REPORT_PATH, PROJECT_DIR)})")
    print()
    print("  ★ = high-confidence (truly cosmetic); · = low-confidence (implicit-use tactics in body)")
    print("=" * 64)


if __name__ == "__main__":
    sys.exit(main() or 0)
