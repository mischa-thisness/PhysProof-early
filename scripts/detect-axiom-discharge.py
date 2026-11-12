#!/usr/bin/env python3
"""
detect-axiom-discharge.py — Detect theorems whose proof is essentially a
single application of a named axiom.

A theorem like

    theorem simply_connected (n : Nat) (hn : 2 <= n) : SimplyConnectedSpace _ :=
      su_n_simply_connected_axiom n hn

is counted as "proved" in .sorry-db, but the proof is just invoking an axiom
that literally states the conclusion. This is one step removed from a `sorry`
with an AUDIT comment — the axiom IS the debt.

We call this "axiom-discharged": the Lean kernel accepts it, but the semantic
content is "assume some_axiom; QED".

Detection strategy
------------------
1. Enumerate all axiom declarations in the project (both public and private).
2. For each theorem, extract the proof body.
3. If the proof's *first token* (first identifier-like word) is the name of
   a project axiom, tag the theorem as "axiom-discharged" and record the
   axiom name.
4. Also flag the `exact <axiom>` / `apply <axiom>` / `by exact <axiom>`
   patterns.
5. Skip Mathlib axioms — we only care about PhysProof's own axioms.

Output: `.axiom-discharge-report.json`

Usage:
    python3 scripts/detect-axiom-discharge.py
    python3 scripts/detect-axiom-discharge.py --summary
    python3 scripts/detect-axiom-discharge.py --json
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import AXIOM_LINE_RE, DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")

IDENT_RE = re.compile(r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿']*")

# Proof-bearing declaration headers — canonical regex from _lean_decl_re
# (covers `private theorem` wrappers like SpectralTheorem.lean's
# tendsto_product_tfc, which the old in-file copy skipped).
THEOREM_DECL_RE = decl_re("theorem", "lemma")


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


from _lean_comments import strip_comments_and_strings as _strip_lean_comments  # noqa: E402


def strip_comments(s):
    """Strip block (/- -/), line (--), and string literals while preserving guillemets."""
    return _strip_lean_comments(s)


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


def collect_axioms(files, clean_cache=None, qualified_map=None):
    """Return dict: axiom_name → [file:line, ...]"""
    axioms = {}
    for fp in files:
        if clean_cache is not None and fp in clean_cache:
            clean = clean_cache[fp]
        else:
            try:
                with open(fp, "r", encoding="utf-8") as fh:
                    content = fh.read()
            except (OSError, UnicodeDecodeError):
                continue
            clean = strip_comments(content)
            if clean_cache is not None:
                clean_cache[fp] = clean
        ns_stack = []
        for i, line in enumerate(clean.split("\n"), 1):
            ns_m = re.match(r"^[ \t]*namespace\s+([A-Za-z0-9_.']+)", line)
            if ns_m:
                ns_stack.append(ns_m.group(1))
                continue
            end_m = re.match(r"^[ \t]*end(?:\s+([A-Za-z0-9_.']+))?\s*$", line)
            if end_m and ns_stack:
                ns_stack.pop()
                continue
            m = AXIOM_LINE_RE.match(line)
            if m:
                name = m.group("name")
                axioms.setdefault(name, []).append(
                    f"{os.path.relpath(fp, PROJECT_DIR)}:{i}"
                )
                if qualified_map is not None and ns_stack:
                    qname = ".".join(ns_stack) + "." + name
                    qualified_map.setdefault(qname, name)
    return axioms


def extract_theorem_proofs(filepath, clean=None):
    """Yield {name, line, proof_text} for each theorem."""
    if clean is None:
        try:
            with open(filepath, "r", encoding="utf-8") as fh:
                content = fh.read()
        except (OSError, UnicodeDecodeError):
            return
        clean = strip_comments(content)
    lines = clean.split("\n")

    i = 0
    while i < len(lines):
        m = THEOREM_DECL_RE.match(lines[i])
        if not m:
            i += 1
            continue
        name = m.group("name")
        thm_line = i + 1

        sig_parts = [lines[i]]
        j = i + 1
        assign_idx = _find_top_level_assign(lines[i])
        while assign_idx < 0 and j < len(lines) and j < i + 250:
            stripped_sig = lines[j].strip()
            if re.match(
                DECL_PREFIX
                + r"(theorem|lemma|def|noncomputable|instance|class|structure|abbrev|opaque|inductive|namespace|end\b|open\s(?![^\n]*\bin\b)|assert_no_sorry|#check|#eval|#print|axiom\b)",
                stripped_sig,
            ):
                break
            sig_parts.append(lines[j])
            assign_idx = _find_top_level_assign("\n".join(sig_parts))
            j += 1
        if assign_idx < 0:
            i = j
            continue
        combined = "\n".join(sig_parts)
        body_start = combined[assign_idx + 2:]
        body_parts = [body_start]
        k = j
        while k < len(lines) and k < j + 300:
            stripped = lines[k].strip()
            if re.match(
                DECL_PREFIX +
                r"(theorem|lemma|def|noncomputable|instance|class|structure|abbrev|opaque|inductive|namespace|end\b|open\s(?![^\n]*\bin\b)|assert_no_sorry|#check|#eval|#print|axiom\b)",
                stripped,
            ):
                break
            body_parts.append(lines[k])
            k += 1
        proof_text = "\n".join(body_parts).strip()
        yield {
            "name": name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_line,
            "proof_text": proof_text,
        }
        i = k if k > i else i + 1


_PROJ_SUFFIX_RE = re.compile(
    r"^@?(.+?)((?:\.(?:mp|mpr|symm|left|right|elim|out|val|"
    r"choose|choose_spec|property|1|2))+)$"
)


def _resolve_axiom_token(token: str, axiom_names, short_to_full=None, qualified_map=None):
    """Resolve `token` (with optional `@` or `.mp`/`.1` suffix) against `axiom_names`."""
    if not token:
        return None
    tok = token.strip().rstrip(",;)").lstrip("@")
    if not tok:
        return None
    if tok in axiom_names:
        return tok
    if qualified_map and tok in qualified_map:
        return qualified_map[tok]
    if short_to_full and tok in short_to_full and len(short_to_full[tok]) == 1:
        return short_to_full[tok][0]
    proj = _PROJ_SUFFIX_RE.match(tok)
    if proj:
        base = proj.group(1).lstrip("@")
        if base in axiom_names:
            return base
        if qualified_map and base in qualified_map:
            return qualified_map[base]
        if short_to_full and base in short_to_full and len(short_to_full[base]) == 1:
            return short_to_full[base][0]
    return None


def _split_tactic_steps(inner: str):
    """Split a `by` block into sequential tactic steps across newlines and top-level `;`."""
    steps = []
    for raw_ln in inner.split("\n"):
        ln = raw_ln.strip()
        if not ln:
            continue
        # Strip leading single-goal focus bullet `·` or `.`
        if ln.startswith("·"):
            ln = ln[1:].strip()
        depth = 0
        buf = []
        for ch in ln:
            if ch in "({[\u27e8":
                depth += 1
                buf.append(ch)
            elif ch in ")}]\u27e9":
                depth = max(0, depth - 1)
                buf.append(ch)
            elif ch == ";" and depth == 0:
                piece = "".join(buf).strip()
                if piece:
                    steps.append(piece)
                buf = []
            else:
                buf.append(ch)
        tail = "".join(buf).strip()
        if tail:
            steps.append(tail)
    return steps


def classify_discharge(proof, axiom_names, short_to_full=None, qualified_map=None):
    """Return axiom_name if the proof is an axiom discharge; else None.

    Patterns (all yield the axiom invoked):
      - `axiom_name arg1 arg2 ...`                  (direct term-mode)
      - `by exact axiom_name ...`                    (tactic-mode exact)
      - `by apply axiom_name ...`                    (tactic-mode apply)
      - `by\n  intro x hx\n  exact axiom_name ...`   (multi-line intro + exact/apply/refine)
      - `@axiom_name ... ...`                        (explicit-mode)
    """
    p = proof.strip()
    if not p:
        return None

    # Direct term-mode / projection-mode (not starting with `by` or `fun`)
    first_tokens = p.split(None, 3)
    if not first_tokens:
        return None
    if first_tokens[0] not in ("by", "fun"):
        hit = _resolve_axiom_token(first_tokens[0], axiom_names, short_to_full, qualified_map)
        if hit:
            return hit

    # Eta-wrapper discharge: `fun x => AXIOM ...`
    eta = re.match(r"fun\b[^=]*=>\s*@?(\S+)", p, flags=re.DOTALL)
    if eta:
        hit = _resolve_axiom_token(eta.group(1), axiom_names, short_to_full, qualified_map)
        if hit:
            return hit

    # Single-line or multi-line `by` block (allowing leading `intro`/`intros`/`rintro`)
    if re.match(r"^by(?:\s|$)", p):
        inner = p[2:]
        for step in _split_tactic_steps(inner):
            if re.match(r"^(?:intro|intros|rintro)\b", step):
                continue
            m = re.match(r"^(?:exact|apply|refine)\s+(?:\(\s*)*@?([^\s()]+)", step)
            if m:
                hit = _resolve_axiom_token(m.group(1), axiom_names, short_to_full, qualified_map)
                if hit:
                    return hit
            break

    return None


def run_self_test() -> int:
    """Run isolated regression self-tests in a temporary directory."""
    import tempfile

    with tempfile.TemporaryDirectory() as td:
        sample = os.path.join(td, "Sample.lean")
        with open(sample, "w", encoding="utf-8") as fh:
            fh.write(
                """
namespace Ns
axiom my_ax (n : Nat) : n = n
end Ns
axiom Dotted.ax_two (n : Nat) : n = n

-- 1. Default binder `:=` in signature + multi-line intro -> exact discharge
theorem discharged_multiline (cfg : Nat := 0) (n : Nat) : ∀ m : Nat, m = m := by
  intro m
  exact Ns.my_ax m

-- 2. Short-name tactic discharge after rintro
theorem discharged_short : ∀ n : Nat, n = n := by
  rintro n
  apply ax_two

-- 3. Genuine proof (must NOT be flagged)
theorem genuine_refl (cfg : Nat := 0) (n : Nat) : n = n := by
  intro
  rfl
"""
            )
        files = [sample]
        clean_cache = {}
        qualified_map = {}
        axioms = collect_axioms(files, clean_cache=clean_cache, qualified_map=qualified_map)
        axiom_names = set(axioms.keys())
        short_to_full = {}
        for full in axiom_names:
            if "." in full:
                short_to_full.setdefault(full.split(".")[-1], []).append(full)
        hits = {}
        for thm in extract_theorem_proofs(sample, clean=clean_cache.get(sample)):
            ax = classify_discharge(
                thm["proof_text"],
                axiom_names,
                short_to_full=short_to_full,
                qualified_map=qualified_map,
            )
            if ax:
                hits[thm["name"]] = ax
        assert hits.get("discharged_multiline") == "my_ax", f"missed multiline: {hits}"
        assert hits.get("discharged_short") == "Dotted.ax_two", f"missed short: {hits}"
        assert "genuine_refl" not in hits, f"false positive on genuine_refl: {hits}"

    print("detect-axiom-discharge.py --self-test: OK")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--self-test", action="store_true",
                    help="Run built-in regression self-tests and exit")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when axiom-discharged theorems exist "
                         "(CI/gate mode; fails closed with exit 2 when "
                         "nothing was scanned)")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report file; use for adversarial "
                         "self-test against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    if args.self_test:
        return run_self_test()

    scan_root = args.root if args.root else LEAN_DIR
    skip_report_write = args.root is not None
    files = find_lean_files(scan_root)
    clean_cache = {}
    qualified_map = {}
    axioms = collect_axioms(files, clean_cache=clean_cache, qualified_map=qualified_map)
    axiom_names = set(axioms.keys())
    # Also allow `Namespace.axiom_name` references to resolve to `axiom_name`
    short_to_full = {}
    for full in axiom_names:
        if "." in full:
            short_to_full.setdefault(full.split(".")[-1], []).append(full)

    findings = []
    for fp in files:
        for thm in extract_theorem_proofs(fp, clean=clean_cache.get(fp)):
            axiom = classify_discharge(
                thm["proof_text"],
                axiom_names,
                short_to_full=short_to_full,
                qualified_map=qualified_map,
            )
            if axiom:
                findings.append({
                    "theorem": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "axiom": axiom,
                    "axiom_location": axioms.get(axiom, [None])[0],
                    "proof_preview": thm["proof_text"][:140].replace("\n", " "),
                })

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "total_axioms": len(axiom_names),
        "total_findings": len(findings),
        "findings": findings,
    }
    if not skip_report_write:
        from _atomic_json import write_json
        write_json(REPORT_PATH, report)

    # Gate mode: nonzero exit on findings; fail CLOSED when the scan saw
    # nothing (a missing/unreadable tree must not pass a gate).
    gate_exit = 0
    if args.gate:
        if not files:
            print("GATE FAIL (closed): no Lean files scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif findings:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        print(f"Axiom-discharged theorems: {len(findings)} / axioms in project: {len(axiom_names)}")
        return gate_exit

    print("=" * 70)
    print(f"AXIOM-DISCHARGE SCANNER — {len(findings)} theorems flagged")
    print(f"  Project axioms: {len(axiom_names)}")
    print("=" * 70)
    print()
    for f in findings[:80]:
        print(f"  {f['file']}:{f['line']}  {f['theorem']}")
        print(f"    discharges → {f['axiom']}   (axiom at {f['axiom_location']})")
    if len(findings) > 80:
        print(f"  ... and {len(findings) - 80} more (see {os.path.relpath(REPORT_PATH, PROJECT_DIR)})")
    print()
    print("=" * 70)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
