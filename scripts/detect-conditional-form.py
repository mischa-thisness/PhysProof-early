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
from _atomic_json import write_json  # noqa: E402
from _lean_comments import strip_comments_and_strings  # noqa: E402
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


def _unclosed_bracket_depth(text: str) -> int:
    depth = 0
    for c in text:
        if c in "({[\u27e8":
            depth += 1
        elif c in ")}]\u27e9":
            depth = max(0, depth - 1)
    return depth


# A Lean character literal: a quote not glued to an identifier (so `h'` is
# left alone), one character or one escape, and a closing quote.
_CHAR_LITERAL_RE = re.compile(r"(?<![\w'])'(?:\\x[0-9A-Fa-f]{2}|\\u\{[0-9A-Fa-f]+\}|\\.|[^\\'\n])'")

_STOP_DECL_RE = re.compile(
    r"^[ \t]*"
    + DECL_PREFIX
    # Every keyword needs a word boundary: without it a header continuation
    # line such as `classifyCharge x` or `default_value` reads as `class` /
    # `def` and the theorem is dropped before its `:=` is found.
    + r"(theorem\b|def\b|noncomputable\b|instance\b|lemma\b|class\b|structure\b|"
    r"axiom\b|abbrev\b|opaque\b|inductive\b|example\b|"
    r"namespace\b|section\b|end\b|#check|#print|#eval|#guard|"
    r"assert_no_sorry\b|assert_not_vacuous\b|open\s(?![^\n]*\bin\b)|/-!)"
)

_HYP_IDENT_RE = re.compile(
    r"^[A-Za-z_\u0391-\u03C9\u1f00-\u1fff]"
    r"[A-Za-z0-9_'\u00b7\u2070-\u209f\u0391-\u03C9\u1f00-\u1fff!?]*$"
)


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

    clean_content = strip_comments_and_strings(content)
    # Character literals such as `'['` are not strings, so the stripper keeps
    # them; a bracket inside one would unbalance the depth count below and the
    # header's `:=` would never be found. Mask them (same length).
    clean_content = _CHAR_LITERAL_RE.sub(lambda m: " " * len(m.group(0)), clean_content)
    lines = content.split("\n")
    clean_lines = clean_content.split("\n")
    theorems = []

    i = 0
    while i < len(clean_lines):
        cline = clean_lines[i]
        m = THEOREM_DECL_RE.match(cline)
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

        # Accumulate declaration lines until top-level `:=` (ignoring `:=`
        # inside `(x : Nat := 0)` default-value binders and comments/strings).
        clean_decl_lines = [cline]
        raw_decl_lines = [lines[i]]
        j = i + 1
        assign_idx = _find_top_level_assign(cline)
        while j < len(clean_lines) and j < i + 250 and assign_idx < 0:
            # Comment-stripped line only. Testing the raw line too made a
            # comment inside the header (`-- theorem + Jost points ...`) end
            # the header, so the theorem was never scanned.
            if _STOP_DECL_RE.match(clean_lines[j]):
                break
            clean_decl_lines.append(clean_lines[j])
            raw_decl_lines.append(lines[j])
            assign_idx = _find_top_level_assign("\n".join(clean_decl_lines))
            j += 1

        if assign_idx < 0:
            i = j
            continue

        clean_decl_text = "\n".join(clean_decl_lines)
        raw_decl_text = "\n".join(raw_decl_lines)
        clean_signature_text = clean_decl_text[:assign_idx]
        raw_signature_text = raw_decl_text[:assign_idx]
        proof_start_clean = clean_decl_text[assign_idx + 2:].strip()
        proof_start_raw = raw_decl_text[assign_idx + 2:].strip()

        # Collect proof body lines (both clean and raw-with-comments)
        clean_proof_lines = [proof_start_clean] if proof_start_clean else []
        raw_proof_lines = [proof_start_raw] if proof_start_raw else []

        k = j
        while k < len(clean_lines):
            cpline = clean_lines[k]
            rpline = lines[k]
            cpstripped = cpline.strip()
            rpstripped = rpline.strip()

            # Stop at top-level declarations (raw `/-!` check + clean decl check)
            if _STOP_DECL_RE.match(cpline) or rpstripped.startswith("/-!"):
                break

            # Stop at blank line for term-mode proofs ONLY when brackets are closed
            if rpstripped == "" and clean_proof_lines:
                joined_so_far = "\n".join(clean_proof_lines).strip()
                if not joined_so_far.startswith("by") and _unclosed_bracket_depth(joined_so_far) == 0:
                    break
                if joined_so_far.startswith("by"):
                    if k + 1 < len(lines) and lines[k + 1].strip() == "":
                        break

            if cpstripped:
                clean_proof_lines.append(cpstripped)
            elif clean_proof_lines:
                clean_proof_lines.append("")
            if rpstripped:
                raw_proof_lines.append(rpstripped)
            elif raw_proof_lines:
                raw_proof_lines.append("")

            k += 1

        proof_body_clean = "\n".join(clean_proof_lines).strip()
        proof_body_full = "\n".join(raw_proof_lines).strip()

        hyp_names = extract_hypothesis_names(clean_signature_text, thm_name)
        conclusion = extract_conclusion(clean_signature_text)

        theorems.append({
            "name": thm_name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_start_line,
            "hypotheses": hyp_names,
            "conclusion_text": conclusion,
            "proof_body": proof_body_clean,
            "proof_body_with_comments": proof_body_full,
            "signature_text": raw_signature_text.strip(),
            "preceding_doc": preceding_doc,
        })

        i = k

    return theorems


def extract_hypothesis_names(signature, thm_name):
    """Extract hypothesis parameter names from a comment-stripped theorem signature."""
    names = []
    sig = signature
    m = re.search(
        DECL_PREFIX + r'(?:theorem|lemma)\s+' + re.escape(thm_name), sig
    )
    if m:
        sig = sig[m.end():]

    # Strip conclusion (everything from the last top-level `:` onward)
    depth = 0
    last_colon = -1
    idx = 0
    while idx < len(sig):
        ch = sig[idx]
        if ch in "({[\u27e8":
            depth += 1
        elif ch in ")}]\u27e9":
            depth = max(0, depth - 1)
        elif ch == ":" and depth == 0:
            if idx + 1 < len(sig) and sig[idx + 1] in ":=":
                idx += 2
                continue
            last_colon = idx
        idx += 1
    if last_colon >= 0:
        sig = sig[:last_colon]

    # Walk top-level binder groups `(...)`, `{...}`, `[...]` so nested types
    # and default values `(x : Nat := 0)` never pollute binder name extraction.
    bdepth = 0
    buf = []
    for ch in sig:
        if ch in "({[":
            if bdepth == 0:
                buf = []
            else:
                buf.append(ch)
            bdepth += 1
        elif ch in ")}]":
            bdepth = max(0, bdepth - 1)
            if bdepth == 0:
                inner = "".join(buf).strip()
                # Find first top-level `:` (not `:=` or `::`) inside binder
                inner_depth = 0
                colon_pos = -1
                bi = 0
                while bi < len(inner):
                    bc = inner[bi]
                    if bc in "({[\u27e8":
                        inner_depth += 1
                    elif bc in ")}]\u27e9":
                        inner_depth = max(0, inner_depth - 1)
                    elif bc == ":" and inner_depth == 0:
                        if bi + 1 < len(inner) and inner[bi + 1] in ":=":
                            break
                        colon_pos = bi
                        break
                    bi += 1
                if colon_pos >= 0:
                    name_part = inner[:colon_pos].strip()
                    for tok in name_part.split():
                        tok = tok.strip()
                        if (
                            tok
                            # `_h` is a real hypothesis: the underscore only
                            # silences the unused-variable linter. Only a bare
                            # `_` cannot be referenced.
                            and tok != "_"
                            and tok not in ("theorem", "protected", "def", "lemma", "noncomputable")
                            and _HYP_IDENT_RE.match(tok)
                        ):
                            names.append(tok)
            else:
                buf.append(ch)
        elif bdepth > 0:
            buf.append(ch)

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
    Possibly multi-line or nested: <name1,\n  name2,\n  <D, hD, hgap>>

    Requires >= 50% of elements to be hypothesis names AND >= 2 such refs.
    """
    collapsed = re.sub(r"\s+", " ", proof).strip()

    # Must start with angle bracket (Unicode or ASCII)
    if not (collapsed.startswith("\u27e8") or collapsed.startswith("<")):
        return None

    ctor_content = extract_angle_bracket_content(collapsed)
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

    # Proof must be term-mode (no `by`)
    if proof.lstrip().startswith("by"):
        return None

    # Collapse whitespace across lines (comments already stripped)
    proof_clean = re.sub(r'\s+', ' ', re.sub(r'--.*$', '', proof, flags=re.MULTILINE)).strip()
    if not proof_clean or len(proof_clean) > 200 or ";" in proof_clean:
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

def run_self_test() -> int:
    """Run isolated regression self-tests in a temporary directory."""
    import tempfile

    with tempfile.TemporaryDirectory() as td:
        sample = os.path.join(td, "Sample.lean")
        with open(sample, "w", encoding="utf-8") as fh:
            fh.write(
                """
-- 1. Multi-line anonymous constructor + default binder + block comment in header + primed/subscripted hyps
theorem multiline_cond
    (cfg : Nat := 0)
    /- block comment with := and (fake : A) inside header -/
    (a : Nat) (h' : a = a) (h₁ : a = a) :
    ∃ x, x = x ∧ x = x :=
  ⟨a,
   h',
   h₁⟩

-- 2. Genuine proof (must NOT be flagged)
theorem genuine_thm (a : Nat) (h' : a = 0) : a + 0 = 0 := by
  omega

-- 3. Header holding a comment line that starts with a declaration keyword
theorem header_comment_keyword
    (a : Nat)
    /- a block comment inside the header whose continuation lines start
       theorem + Jost points (the CPTTheorem.lean shape)
       structure + nontriviality (the Reconstruction.lean shape) -/
    (h : a = a) :
    ∃ x, x = x ∧ x = x :=
  ⟨a, h, h⟩

-- 4. Header continuation line that starts with an identifier whose prefix
--    is a declaration keyword (`classify...`, `default...`)
theorem header_keyword_prefix (a : Nat) (classifyThing : a = a) (h : a = a ∧
    classifyThing = classifyThing) :
    ∃ x, x = x ∧ x = x :=
  ⟨a, classifyThing, classifyThing⟩

-- 5. Underscore-prefixed hypothesis repackaged by the anonymous constructor
theorem underscore_hyp (a : Nat) (_hgap : a = a) : ∃ x, x = x :=
  ⟨a, _hgap⟩

-- 6. A bracket inside a character literal in the header
theorem char_literal_bracket (s : List Char) (h : ('[' :: s) = ('[' :: s)) (h' : s = s) :
    ∃ x : List Char, x = x ∧ s = s :=
  ⟨s, h', h'⟩

/-/-- A doc comment whose opener has a stray slash-dash in front of it (the
    VericodingTest.lean:1804 shape). Lean consumes the character after a
    top-level opener, so this is ONE block comment and the theorem below is
    compiled. -/
theorem after_stray_opener (a : Nat) (h : a = a) : ∃ x, x = x :=
  ⟨a, h⟩
"""
            )
        thms = extract_theorems(sample)
        by_name = {t["name"]: classify_theorem(t) for t in thms}
        assert by_name.get("multiline_cond", (None, None))[0] == "CONDITIONAL-FORM", (
            f"expected CONDITIONAL-FORM for multiline_cond, got {by_name.get('multiline_cond')}"
        )
        assert by_name.get("genuine_thm", (None, None))[0] is None, (
            f"unexpected flag on genuine_thm: {by_name.get('genuine_thm')}"
        )
        for nm in ("header_comment_keyword", "header_keyword_prefix", "underscore_hyp",
                   "after_stray_opener", "char_literal_bracket"):
            assert nm in by_name, f"{nm} was not extracted at all (header parser dropped it)"
            assert by_name[nm][0] == "CONDITIONAL-FORM", (
                f"expected CONDITIONAL-FORM for {nm}, got {by_name[nm]}"
            )

    print("detect-conditional-form.py --self-test: OK")
    return 0


def main():
    parser = argparse.ArgumentParser(
        description="Detect conditional-form tautologies in PhysProof"
    )
    parser.add_argument("--json", action="store_true",
                        help="JSON output only (no stderr)")
    parser.add_argument("--summary", action="store_true",
                        help="Summary counts only")
    parser.add_argument("--self-test", action="store_true",
                        help="Run built-in regression self-tests and exit")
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

    if args.self_test:
        return run_self_test()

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
        write_json(REPORT_PATH, report, indent=2)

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
