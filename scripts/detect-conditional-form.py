#!/usr/bin/env python3
"""
detect-conditional-form.py -- Detect conditional-form tautologies in PhysProof.

A conditional-form theorem takes its conclusion as hypotheses and repackages
them into the return type with existential/conjunction wrapping. Example:

    theorem foo (qft : WightmanTheory) (hgap : qft.hasMassGap Delta) :
        exists qft, qft.hasMassGap Delta :=
      <H_space, ..., qft, hgap>

This passes assert_no_sorry but proves nothing -- it is P -> P with wrapping.

Session 212 audit found yang_mills_existence_and_mass_gap in this category.

Detection strategy (HIGH PRECISION):
  1. PRIMARY: proof is an anonymous constructor (angle brackets) whose
     elements are predominantly hypothesis parameter names.
  2. SECONDARY: conclusion has existential quantifiers AND the proof is
     a short term-mode expression composed almost entirely of hypothesis
     names (no real lemma calls, no tactic blocks with induction/cases).

Usage:
  python3 scripts/detect-conditional-form.py              # scan and report
  python3 scripts/detect-conditional-form.py --json        # JSON only (no stderr)
  python3 scripts/detect-conditional-form.py --summary     # counts only

Output:
  .conditional-form-report.json
"""

import json
import os
import re
import sys
import argparse
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")
REPORT_PATH = os.path.join(PROJECT_DIR, ".conditional-form-report.json")


# ============================================================
# Theorem extraction
# ============================================================

# Proof-bearing declaration headers (theorem/lemma + modifiers/attributes).
THEOREM_DECL_RE = decl_re("theorem", "lemma")


def find_lean_files(root):
    """Find all .lean files under root."""
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def extract_theorems(filepath):
    """Extract theorem declarations from a Lean file.

    Returns list of dicts with keys:
      name, line, hypotheses, conclusion_text, proof_body, signature_text
    """
    try:
        with open(filepath, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        return []

    lines = content.split("\n")
    theorems = []

    # Track block comment nesting to skip `theorem` inside /- ... -/
    comment_depth = 0

    i = 0
    while i < len(lines):
        line = lines[i]

        # Update block comment depth (handles nested /- /- ... -/ -/)
        j_scan = 0
        while j_scan < len(line) - 1:
            if line[j_scan:j_scan+2] == "/-":
                comment_depth += 1
                j_scan += 2
            elif line[j_scan:j_scan+2] == "-/":
                comment_depth = max(0, comment_depth - 1)
                j_scan += 2
            else:
                j_scan += 1

        # Skip lines inside block comments
        if comment_depth > 0:
            i += 1
            continue

        # Skip line comments
        stripped_for_comment = line.lstrip()
        if stripped_for_comment.startswith("--"):
            i += 1
            continue

        # Match theorem declaration start. Allow dots in the name so that
        # namespaced/dotted decls (e.g. `MyClass.exists_pos_gap`) are reported
        # under their full identifier; otherwise the truncated prefix fails to
        # match `decl_name` in `.sorry-db` and inflates the silent count.
        # Canonical regex from _lean_decl_re: also covers `lemma`, `private`/
        # other modifiers, and same-line @[…] attributes — the old in-file
        # copy skipped every lemma and private theorem.
        m = THEOREM_DECL_RE.match(line)
        if not m:
            i += 1
            continue

        thm_name = m.group("name")
        thm_start_line = i + 1  # 1-indexed

        # Capture immediately-preceding docstring / line comments so the
        # self-annotation check can see honest "Conditional form" notes that
        # live above the `theorem` keyword (Lean idiomatic style).
        preceding_doc_lines = []
        scan_idx = i - 1
        in_block_doc = False
        while scan_idx >= 0:
            prev = lines[scan_idx]
            prev_stripped = prev.strip()
            if in_block_doc:
                preceding_doc_lines.append(prev)
                if prev_stripped.startswith("/--") or prev_stripped.startswith("/-"):
                    in_block_doc = False
                    break
                scan_idx -= 1
                continue
            if prev_stripped == "":
                if preceding_doc_lines:
                    break
                scan_idx -= 1
                continue
            if prev_stripped.endswith("-/"):
                preceding_doc_lines.append(prev)
                in_block_doc = True
                scan_idx -= 1
                continue
            if prev_stripped.startswith("--"):
                preceding_doc_lines.append(prev)
                scan_idx -= 1
                continue
            break
        preceding_doc = "\n".join(reversed(preceding_doc_lines))

        # Accumulate the full declaration up to and including `:=`
        decl_lines = [line]
        j = i + 1
        found_assign = ":=" in re.sub(r"--.*$", "", line)
        while j < len(lines) and not found_assign:
            decl_lines.append(lines[j])
            if ":=" in re.sub(r"--.*$", "", lines[j]):
                found_assign = True
            j += 1

        if not found_assign:
            i = j
            continue

        # Split declaration at `:=` to get signature vs proof
        decl_text = "\n".join(decl_lines)
        assign_idx = decl_text.rfind(":=")
        signature_text = decl_text[:assign_idx]
        proof_start_text = decl_text[assign_idx + 2:].strip()

        # Collect proof body lines
        proof_lines = []
        if proof_start_text:
            proof_lines.append(proof_start_text)

        k = j
        while k < len(lines):
            pline = lines[k]
            pstripped = pline.strip()

            # Stop at top-level declarations (DECL_PREFIX tolerates @[…]
            # attributes and private/protected/… modifiers, so a following
            # `private theorem` ends this proof body instead of bleeding in)
            if re.match(
                DECL_PREFIX +
                r'(theorem|def|noncomputable|instance|lemma|class|structure|'
                r'axiom\b|abbrev\b|opaque\b|inductive\b|'
                r'namespace|section|end\s|#check|#print|#eval|'
                r'assert_no_sorry|open\s(?![^\n]*\bin\b)|/-!)',
                pstripped,
            ):
                break

            # Stop at blank line for term-mode proofs
            if pstripped == "" and proof_lines:
                first_proof = proof_lines[0].strip() if proof_lines else ""
                if not first_proof.startswith("by"):
                    break
                # For `by` blocks allow one blank line but stop at double
                if k + 1 < len(lines) and lines[k + 1].strip() == "":
                    break

            if pstripped:
                proof_lines.append(pstripped)
            elif proof_lines:
                proof_lines.append("")

            k += 1

        proof_body_full = "\n".join(proof_lines).strip()

        # Strip trailing comments for classification (need the clean term)
        clean_proof_lines = []
        for pl in proof_body_full.split("\n"):
            ps = pl.strip()
            if ps.startswith("--") and not clean_proof_lines:
                continue
            if ps.startswith("--") and clean_proof_lines:
                break
            clean_proof_lines.append(ps)
        proof_body_clean = "\n".join(clean_proof_lines).strip()

        hyp_names = extract_hypothesis_names(signature_text, thm_name)
        conclusion = extract_conclusion(signature_text)

        theorems.append({
            "name": thm_name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_start_line,
            "hypotheses": hyp_names,
            "conclusion_text": conclusion,
            "proof_body": proof_body_clean,
            "proof_body_with_comments": proof_body_full,
            "signature_text": signature_text.strip(),
            "preceding_doc": preceding_doc,
        })

        i = k

    return theorems


def extract_hypothesis_names(signature, thm_name):
    """Extract hypothesis parameter names from a theorem signature."""
    names = []
    sig = signature
    m = re.search(
        DECL_PREFIX + r'(?:theorem|lemma)\s+' + re.escape(thm_name), sig
    )
    if m:
        sig = sig[m.end():]

    for m in re.finditer(r'[(\[{]\s*([\w_]+(?:\s+[\w_]+)*)\s*:', sig):
        name_str = m.group(1).strip()
        for n in name_str.split():
            n = n.strip()
            if n and n not in ("theorem", "protected", "def", "lemma"):
                names.append(n)

    return names


def extract_conclusion(signature):
    """Extract the conclusion (return type) from the signature.

    The conclusion is everything after the last top-level `:` that is not
    inside brackets and is not `::` or `:=`.
    """
    depth = 0
    last_colon = -1
    i = 0
    text = signature
    while i < len(text):
        c = text[i]
        if c in "({[":
            depth += 1
        elif c in ")}]":
            depth = max(0, depth - 1)
        elif c == ":" and depth == 0:
            if i + 1 < len(text) and text[i + 1] in ":=":
                pass
            else:
                last_colon = i
        i += 1

    if last_colon < 0:
        return ""
    return text[last_colon + 1:].strip()


# ============================================================
# Classification
# ============================================================

def classify_theorem(thm):
    """Classify a theorem as conditional-form, tautological, or normal.

    Returns (classification, reason) or (None, None) if normal.

    HIGH PRECISION: focuses on the anonymous-constructor signal to
    minimize false positives. A theorem is conditional-form if and
    only if its proof is structurally a tuple of hypothesis names.
    """
    proof = thm["proof_body"]
    hyp_names = thm["hypotheses"]
    conclusion = thm["conclusion_text"]

    if not proof or not hyp_names:
        return None, None

    proof_stripped = proof.strip()
    if is_trivial_arithmetic(proof_stripped):
        return None, None

    # PRIMARY: anonymous constructor whose elements are hypothesis names
    result = check_anonymous_constructor(proof_stripped, hyp_names)
    if result:
        return "CONDITIONAL-FORM", result

    # SECONDARY: term-mode proof that is a single function application
    # composed entirely of hypothesis names, with an existential conclusion.
    # This catches patterns like:
    #   `freeScalarField_massGap m hm h_vanish h_nonzero`
    # where the "proof" is just forwarding hypotheses to another conditional-
    # form lemma, AND the conclusion is existential.
    result = check_termmode_forwarding(proof_stripped, hyp_names, conclusion)
    if result:
        return "TAUTOLOGICAL", result

    return None, None


def is_trivial_arithmetic(proof):
    """Check if proof is trivial arithmetic (norm_num, decide, etc.)."""
    trivial_patterns = [
        r'^by\s+norm_num\b', r'^by\s+decide\b', r'^by\s+simp\b',
        r'^by\s+ring\b', r'^by\s+omega\b', r'^by\s+rfl\b',
        r'^rfl\b', r'^trivial\b', r'^by\s+exact\s+rfl\b',
        r'^by\s+linarith\b', r'^by\s+positivity\b',
        r'^by\s+exact_mod_cast\b',
    ]
    first_line = proof.split("\n")[0].strip()
    for pat in trivial_patterns:
        if re.match(pat, first_line):
            return True
    return False


def check_anonymous_constructor(proof, hyp_names):
    """Check if proof is an anonymous constructor using hypothesis names.

    Pattern: <name1, name2, name3, ...>
    Possibly nested: <name1, inst1, inst2, name2, <D, hD, hgap>>

    Requires >= 50% of elements to be hypothesis names AND >= 2 such refs.
    """
    first_line = proof.split("\n")[0].strip()

    # Must start with angle bracket (Unicode or ASCII)
    if not (first_line.startswith("\u27e8") or first_line.startswith("<")):
        return None

    ctor_content = extract_angle_bracket_content(first_line)
    if not ctor_content:
        return None

    elements = split_top_level(ctor_content, ",")
    elements = [e.strip() for e in elements if e.strip()]
    if not elements:
        return None

    hyp_set = set(hyp_names)
    hyp_refs = 0
    other_refs = 0

    for elem in elements:
        elem_clean = elem.strip()
        if elem_clean in hyp_set:
            hyp_refs += 1
        elif elem_clean.startswith("\u27e8") or elem_clean.startswith("<"):
            # Nested constructor -- count inner hypothesis references
            inner = extract_angle_bracket_content(elem_clean)
            if inner:
                inner_elems = split_top_level(inner, ",")
                inner_hyp = sum(
                    1 for ie in inner_elems if ie.strip() in hyp_set
                )
                if inner_hyp > 0:
                    hyp_refs += inner_hyp
                else:
                    other_refs += 1
            else:
                other_refs += 1
        else:
            other_refs += 1

    if hyp_refs == 0:
        return None

    total = hyp_refs + other_refs
    ratio = hyp_refs / total if total > 0 else 0

    if ratio > 0.5 and hyp_refs >= 2:
        display = ", ".join(elements[:6])
        if len(elements) > 6:
            display += ", ..."
        return (
            f"Anonymous constructor with {hyp_refs}/{total} elements "
            f"from hypotheses: {display}"
        )

    return None


def check_termmode_forwarding(proof, hyp_names, conclusion):
    """Check for term-mode proofs that forward hypotheses to another lemma.

    Catches the pattern where the proof is a single function call whose
    arguments are ALL hypothesis names, AND the conclusion is existential.

    Example:
        theorem free_scalar_has_mass_gap ... :
            ... hasMassGap m :=
          freeScalarField_massGap m hm h_vanish h_nonzero

    This is conditional-form if the called function is itself conditional-
    form (propagating the pattern). We flag it when the conclusion is
    existential and the proof is purely hypothesis forwarding.
    """
    if not conclusion:
        return None

    # Must have existential in conclusion
    if not re.search(r'\u2203|\bexists\b|\bExists\b', conclusion):
        return None

    # Proof must be single-line, term-mode (no `by`)
    if "\n" in proof or proof.startswith("by"):
        return None

    # Remove comments
    proof_clean = re.sub(r'--.*$', '', proof).strip()
    if not proof_clean or len(proof_clean) > 200:
        return None

    # Split into tokens
    tokens = proof_clean.split()
    if len(tokens) < 3:
        return None

    # First token should be the lemma name (not a hypothesis)
    hyp_set = set(hyp_names)
    lemma_name = tokens[0]
    if lemma_name in hyp_set:
        return None

    # All remaining tokens should be hypothesis names
    arg_tokens = tokens[1:]
    hyp_args = [t for t in arg_tokens if t in hyp_set]

    # Require ALL arguments to be hypothesis names and at least 3
    if len(hyp_args) == len(arg_tokens) and len(hyp_args) >= 3:
        return (
            f"Forwards {len(hyp_args)} hypotheses to `{lemma_name}` "
            f"with existential conclusion"
        )

    return None


def extract_angle_bracket_content(text):
    """Extract content inside outermost angle brackets."""
    start_chars = {"\u27e8": "\u27e9", "<": ">"}
    if not text:
        return None

    first_char = text[0]
    if first_char not in start_chars:
        return None

    end_char = start_chars[first_char]
    depth = 0
    i = 0
    start = -1
    while i < len(text):
        c = text[i]
        if c == first_char:
            if depth == 0:
                start = i + 1
            depth += 1
        elif c == end_char:
            depth -= 1
            if depth == 0:
                return text[start:i]
        i += 1

    if start >= 0:
        return text[start:]
    return None


def split_top_level(text, sep):
    """Split text by separator at the top level (not inside brackets)."""
    depth = 0
    parts = []
    current = []
    for c in text:
        if c in "({[\u27e8<":
            depth += 1
            current.append(c)
        elif c in ")}]\u27e9>":
            depth = max(0, depth - 1)
            current.append(c)
        elif c == sep and depth == 0:
            parts.append("".join(current))
            current = []
        else:
            current.append(c)
    if current:
        parts.append("".join(current))
    return parts


# ============================================================
# Sorry-DB cross-reference
# ============================================================

def load_sorry_db():
    """Load the sorry database and return done entries as a set of names."""
    if not os.path.exists(SORRY_DB_PATH):
        return set()
    try:
        with open(SORRY_DB_PATH, "r") as fh:
            db = json.load(fh)
    except (json.JSONDecodeError, OSError):
        return set()

    done_names = set()
    sorrys = db.get("sorrys", [])
    if isinstance(sorrys, list):
        for entry in sorrys:
            if isinstance(entry, dict) and entry.get("status") == "done":
                name = entry.get("decl_name") or entry.get("name", "")
                if name:
                    done_names.add(name)
    elif isinstance(sorrys, dict):
        for key, entry in sorrys.items():
            if isinstance(entry, dict) and entry.get("status") == "done":
                done_names.add(key)

    return done_names


# ============================================================
# Self-annotation check
# ============================================================

def has_conditional_form_annotation(thm):
    """Check if the theorem already has a 'conditional form' annotation.

    Scans the signature, the proof body (including discarded comments),
    and the immediately-preceding docstring / line-comment block. The
    idiomatic places authors mark a theorem as conditional vary across
    files, so all three regions count.
    """
    parts = [
        thm.get("signature_text", ""),
        thm.get("proof_body", ""),
        thm.get("proof_body_with_comments", ""),
        thm.get("preceding_doc", ""),
    ]
    full = "\n".join(parts)
    return "conditional form" in full.lower() or "CONDITIONAL" in full


ALLOWLIST_PATH = os.path.join(PROJECT_DIR, ".conditional-form-allowlist.json")


def load_allowlist():
    """Load `.conditional-form-allowlist.json` (s849). Every entry needs
    `name` + `reason`; entries are reported in their own bucket, never
    silently dropped. The allowlist covers the rare done-counted finding
    that is honestly disclosed in words the annotation scan does not
    recognise (today: one axiom-discharge whose docstring says
    "Discharged … via …_axiom"). Missing file → empty allowlist."""
    try:
        with open(ALLOWLIST_PATH) as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError):
        return {}
    out = {}
    for e in data.get("entries", []):
        name, reason = e.get("name"), e.get("reason")
        if name and reason:
            out[name] = reason
    return out


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Detect conditional-form tautologies in PhysProof"
    )
    parser.add_argument("--json", action="store_true",
                        help="JSON output only (no stderr)")
    parser.add_argument("--summary", action="store_true",
                        help="Summary counts only")
    parser.add_argument("--gate", action="store_true",
                        help="Exit 1 when UNDISCLOSED done-counted "
                             "conditional-form/tautological theorems exist — "
                             "i.e. neither self-annotated in source ('conditional "
                             "form' / 'CONDITIONAL') nor in "
                             ".conditional-form-allowlist.json (CI/gate mode; "
                             "fails closed with exit 2 when nothing was scanned)")
    parser.add_argument("--root", type=str, default=None,
                        help="Override Lean source root (skips writing the "
                             "production report file; use for adversarial "
                             "self-test against tests/honesty-fraud-corpus/)")
    args = parser.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    skip_report_write = args.root is not None
    lean_files = find_lean_files(scan_root)
    done_names = load_sorry_db() if not skip_report_write else set()

    total_theorems = 0
    conditional_form = []
    tautological = []

    for filepath in lean_files:
        theorems = extract_theorems(filepath)
        total_theorems += len(theorems)

        for thm in theorems:
            classification, reason = classify_theorem(thm)
            if classification:
                entry = {
                    "name": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "classification": classification,
                    "reason": reason,
                    "self_annotated": has_conditional_form_annotation(thm),
                    "counted_as_done": thm["name"] in done_names,
                }
                if classification == "CONDITIONAL-FORM":
                    conditional_form.append(entry)
                elif classification == "TAUTOLOGICAL":
                    tautological.append(entry)

    # Count done-but-conditional
    done_conditional = sum(
        1 for e in conditional_form + tautological if e["counted_as_done"]
    )
    # s849 gate semantics: a done-counted finding is DISCLOSED when the source
    # self-annotates it (the project's `_unconditional`-companion convention
    # marks every reduction lemma "conditional form") or when a reasoned
    # allowlist entry covers it. The gate fires only on the undisclosed rest —
    # the same disclosed/undisclosed split `construction-tautology-gate` uses.
    allowlist = load_allowlist() if not skip_report_write else {}
    undisclosed = []
    allowlisted = []
    for e in conditional_form + tautological:
        if not e["counted_as_done"]:
            continue
        if e["self_annotated"]:
            continue
        if e["name"] in allowlist:
            e["allowlist_reason"] = allowlist[e["name"]]
            allowlisted.append(e)
        else:
            undisclosed.append(e)

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "conditional_form": conditional_form,
        "tautological": tautological,
        "stats": {
            "total_theorems": total_theorems,
            "conditional_count": len(conditional_form),
            "tautological_count": len(tautological),
            "done_counted": done_conditional,
            "done_counted_undisclosed": len(undisclosed),
            "done_counted_allowlisted": len(allowlisted),
        },
        "undisclosed": undisclosed,
        "allowlisted": allowlisted,
        "done_count_adjustment": (
            f"{done_conditional} theorems counted as 'done' are actually "
            f"conditional-form"
        ),
    }

    if not skip_report_write:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    # Gate mode: nonzero exit on done-counted findings; fail CLOSED when the
    # scan saw nothing (a missing/unreadable tree must not pass a gate).
    gate_exit = 0
    if args.gate:
        if total_theorems == 0:
            print("GATE FAIL (closed): no theorems scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif undisclosed:
            print(f"GATE FAIL: {len(undisclosed)} done-counted conditional-form/"
                  f"tautological theorem(s) neither self-annotated nor "
                  f"allowlisted:", file=sys.stderr)
            for e in undisclosed:
                print(f"  - {e['name']}  ({e['file']}:{e['line']}) — "
                      f"{e['reason']}", file=sys.stderr)
            print("  Fix: add an in-source 'conditional form' disclosure + an "
                  "_unconditional companion, or a reasoned entry in "
                  ".conditional-form-allowlist.json", file=sys.stderr)
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit

    # Print summary to stderr
    eprint = lambda *a, **kw: print(*a, file=sys.stderr, **kw)

    if args.summary:
        # Summary block only — the report file above is still written, so
        # classify-proof-kind.py's `--summary` refresh path keeps working.
        eprint(f"SUMMARY: {len(conditional_form)} conditional-form, "
               f"{len(tautological)} tautological "
               f"/ {total_theorems} total theorems")
        if done_conditional > 0:
            eprint(f"WARNING: {done_conditional} theorems counted as 'done' "
                   f"are conditional-form "
                   f"({len(undisclosed)} undisclosed, "
                   f"{len(allowlisted)} allowlisted, "
                   f"{done_conditional - len(undisclosed) - len(allowlisted)} "
                   f"self-annotated)")
        if not skip_report_write:
            eprint(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")
        return gate_exit

    eprint("=" * 64)
    eprint("CONDITIONAL-FORM TAUTOLOGY DETECTOR")
    eprint("=" * 64)
    eprint(f"Scanned {len(lean_files)} files, {total_theorems} theorems")
    eprint()

    if conditional_form:
        eprint(f"CONDITIONAL-FORM ({len(conditional_form)}):")
        eprint("-" * 64)
        for e in conditional_form:
            marker = " [DONE]" if e["counted_as_done"] else ""
            annotated = " [self-annotated]" if e["self_annotated"] else ""
            eprint(f"  {e['name']}{marker}{annotated}")
            eprint(f"    {e['file']}:{e['line']}")
            eprint(f"    {e['reason']}")
            eprint()

    if tautological:
        eprint(f"TAUTOLOGICAL ({len(tautological)}):")
        eprint("-" * 64)
        for e in tautological:
            marker = " [DONE]" if e["counted_as_done"] else ""
            annotated = " [self-annotated]" if e["self_annotated"] else ""
            eprint(f"  {e['name']}{marker}{annotated}")
            eprint(f"    {e['file']}:{e['line']}")
            eprint(f"    {e['reason']}")
            eprint()

    if not conditional_form and not tautological:
        eprint("No conditional-form tautologies detected.")
        eprint()

    eprint("=" * 64)
    eprint(f"SUMMARY: {len(conditional_form)} conditional-form, "
           f"{len(tautological)} tautological "
           f"/ {total_theorems} total theorems")
    if done_conditional > 0:
        eprint(f"WARNING: {done_conditional} theorems counted as 'done' "
               f"are conditional-form")
    eprint(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")
    eprint("=" * 64)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
