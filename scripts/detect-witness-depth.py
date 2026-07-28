#!/usr/bin/env python3
"""
detect-witness-depth.py — The fifth honest-count dimension.

Witness depth (`docs/WITNESS-DEPTH.md`) is the gap between a theorem
proved at a *declared* (stub) witness level and the same theorem at
the *intended* (rich) witness level. The four session-247 detectors
(`conditional-form`, `axiom-discharge`, `exfalso`, `unused-hyp`) are
structural and miss this entire category.

The session-247 `_unconditional` companion convention is the project's
mechanism for tracking witness-depth honesty: every conditional-form
capstone is paired with an `*_unconditional` sorry that states the same
conclusion *without* the smuggled hypotheses or axiomatic scaffolding.

This detector takes that convention and makes it auditable. For every
`_unconditional` companion in `.sorry-db` (tagged `honest-unconditional`)
it:

  1. Locates the conditional partner (drop `_unconditional` suffix).
  2. Records each side's classification (genuine / specified /
     axiom_discharged / sorry).
  3. Computes the depth gap:
        - smuggled_hypotheses: hyp names present in conditional but
          absent in unconditional
        - witness_axioms: axioms the conditional discharges to (from
          .axiom-discharge-report.json)
        - kind_delta: the proof_kind delta between the two sides
  4. Surfaces orphans:
        - unconditional with no conditional partner in source
        - conditional-form theorems with no unconditional companion

Output: `.witness-depth-report.json` consumed by the dashboard's
proof-kind modal and by the briefing composer.

Usage:
    python3 scripts/detect-witness-depth.py             # human-readable
    python3 scripts/detect-witness-depth.py --json      # machine-readable
    python3 scripts/detect-witness-depth.py --summary   # one-line counts
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONDITIONAL_REPORT = os.path.join(PROJECT_DIR, ".conditional-form-report.json")
AXIOM_DISCHARGE_REPORT = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")
AXIOM_STRATIFICATION = os.path.join(PROJECT_DIR, ".axiom-stratification.json")
PROOF_KIND_SUMMARY = os.path.join(PROJECT_DIR, ".proof-kind-summary.json")
REPORT_PATH = os.path.join(PROJECT_DIR, ".witness-depth-report.json")


def load_json(path, default=None):
    if not os.path.exists(path):
        return default if default is not None else {}
    with open(path, "r") as fh:
        return json.load(fh)


def find_lean_files(root):
    out = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                out.append(os.path.join(dirpath, f))
    return sorted(out)


def extract_proof_body(filepath, target_name):
    """Return the proof body (text after `:=`) for the named theorem.

    Used to scan for axiom mentions inside structured proofs that
    don't trip the axiom-discharge detector's first-token rule
    (e.g. `⟨axiom1, axiom2, axiom3, axiom4⟩` tuple discharges).
    """
    try:
        with open(filepath, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        return None
    lines = content.split("\n")
    for i, ln in enumerate(lines):
        m = DECL_RE.match(ln)
        if not m or m.group(1) != target_name:
            continue
        # Walk forward to find `:=`
        body_lines = []
        j = i
        seen_assign = False
        while j < len(lines) and j < i + 300:
            l = lines[j]
            if not seen_assign and ":=" in l:
                body_lines.append(l.split(":=", 1)[1])
                seen_assign = True
            elif seen_assign:
                # Stop at the next top-level decl
                stripped = l.strip()
                if re.match(
                    r"^(theorem|lemma|def|noncomputable|instance|class|"
                    r"structure|namespace|end\s|open\\s(?![^\\n]*\\bin\\b)|axiom\b)",
                    stripped,
                ):
                    break
                body_lines.append(l)
            j += 1
        if seen_assign:
            return "\n".join(body_lines)
    return None


# ---------------------------------------------------------------------------
# Signature extraction.
#
# We only need the explicit binder names and the file/line of each
# `theorem` declaration whose name matches one of our targets. A full
# parse would be overkill; the same regex-bounded heuristics that the
# four session-247 detectors use are sufficient here.
# ---------------------------------------------------------------------------

DECL_RE = re.compile(
    r"^\s*(?:protected\s+|noncomputable\s+|private\s+)*"
    r"(?:theorem|lemma)\s+(\S+)"
)


def extract_decl_signature(filepath, target_name):
    """Return {file, line, hypotheses: [...], conclusion: str} for the named
    theorem, or None if not found.

    `hypotheses` is the list of explicit-binder names (parameters in
    parentheses). Implicit `{...}` and instance `[...]` binders are
    not counted — they're conventionally not load-bearing in the
    conditional-form fraud pattern.
    """
    try:
        with open(filepath, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        return None
    lines = content.split("\n")

    i = 0
    while i < len(lines):
        m = DECL_RE.match(lines[i])
        if not m or m.group(1) != target_name:
            i += 1
            continue

        # Walk forward, accumulating signature until we hit `:=`
        sig_parts = [lines[i]]
        j = i + 1
        combined = lines[i]
        while ":=" not in combined and j < len(lines) and j < i + 200:
            sig_parts.append(lines[j])
            combined = "\n".join(sig_parts)
            j += 1
        if ":=" not in combined:
            return None

        signature = combined.split(":=", 1)[0]

        # Extract explicit binders: parentheses-delimited groups containing `:`.
        hyp_names = []
        depth = 0
        depth_curly = 0
        depth_square = 0
        buf = []
        capturing = False
        # Scan after the theorem name to skip the name itself
        sig_to_scan = signature[m.end():]
        k = 0
        while k < len(sig_to_scan):
            c = sig_to_scan[k]
            if c == "(":
                if depth == 0 and depth_curly == 0 and depth_square == 0:
                    capturing = True
                    buf = []
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0 and capturing:
                    capturing = False
                    inside = "".join(buf)
                    # Match `name1 name2 : Type` - extract names before the `:`
                    if ":" in inside:
                        name_part = inside.split(":", 1)[0].strip()
                        for nm in name_part.split():
                            nm = nm.strip()
                            if nm and not nm.startswith("_"):
                                hyp_names.append(nm)
            elif c == "{":
                depth_curly += 1
            elif c == "}":
                depth_curly -= 1
            elif c == "[":
                depth_square += 1
            elif c == "]":
                depth_square -= 1
            else:
                if capturing:
                    buf.append(c)
            k += 1

        # Conclusion: text after the last top-level `:` in the signature
        # (skipping `:` inside parens/brackets and `::` / `:=` operators)
        depth = 0
        last_colon = -1
        sig_str = signature
        idx = 0
        while idx < len(sig_str):
            ch = sig_str[idx]
            if ch in "({[":
                depth += 1
            elif ch in ")}]":
                depth = max(0, depth - 1)
            elif ch == ":" and depth == 0:
                if idx + 1 < len(sig_str) and sig_str[idx + 1] in ":=":
                    pass
                else:
                    last_colon = idx
            idx += 1
        conclusion = sig_str[last_colon + 1:].strip() if last_colon >= 0 else ""

        return {
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": i + 1,
            "hypotheses": hyp_names,
            "conclusion": conclusion[:300],
        }
    return None


# ---------------------------------------------------------------------------
# Companion discovery.
# ---------------------------------------------------------------------------

def find_companions(sorry_db, lean_files):
    """Return a list of {unconditional, candidate_conditional_name, source}
    where source is 'sorry-db-tag', 'sorry-db-suffix', or 'source-only'.

    Strategy: combine three sources to reduce blind spots —
      1. Anything in .sorry-db tagged `honest-unconditional` (canonical).
      2. Anything in .sorry-db whose name ends with `_unconditional`
         (catches missed-tag cases).
      3. Source-grep for `_unconditional` decls (catches silent
         companions outside .sorry-db).
    """
    seen_names = set()
    companions = []

    # 1+2: scan sorry-db
    for entry in sorry_db.get("sorrys", []):
        nm = entry.get("decl_name") or ""
        if not nm or nm in seen_names:
            continue
        tags = entry.get("tags", [])
        is_companion = (
            "honest-unconditional" in tags
            or nm.endswith("_unconditional")
        )
        if not is_companion:
            continue
        seen_names.add(nm)
        candidate_partner = nm[:-len("_unconditional")] if nm.endswith("_unconditional") else None
        companions.append({
            "unconditional_name": nm,
            "unconditional_file": entry.get("file", ""),
            "unconditional_line": entry.get("line", 0),
            "unconditional_status": entry.get("status", "?"),
            "unconditional_tags": tags,
            "candidate_partner": candidate_partner,
            "source": "sorry-db-tag" if "honest-unconditional" in tags else "sorry-db-suffix",
        })

    # 3: source-grep for additional _unconditional decls not in sorry-db
    pattern = re.compile(r"^\s*(?:protected\s+|noncomputable\s+|private\s+)*"
                         r"(?:theorem|lemma)\s+(\S*_unconditional)\b")
    for fp in lean_files:
        try:
            with open(fp, "r", encoding="utf-8") as fh:
                content = fh.read()
        except (OSError, UnicodeDecodeError):
            continue
        for ln_no, ln in enumerate(content.split("\n"), start=1):
            m = pattern.match(ln)
            if not m:
                continue
            nm = m.group(1)
            if nm in seen_names:
                continue
            seen_names.add(nm)
            companions.append({
                "unconditional_name": nm,
                "unconditional_file": os.path.relpath(fp, PROJECT_DIR),
                "unconditional_line": ln_no,
                "unconditional_status": "source-only",
                "unconditional_tags": [],
                "candidate_partner": nm[:-len("_unconditional")],
                "source": "source-only",
            })

    return companions


# ---------------------------------------------------------------------------
# Depth-gap computation.
# ---------------------------------------------------------------------------

def compute_depth_gap(companion, lean_files, axiom_discharge_lookup,
                      conditional_lookup, proof_kind_lookup,
                      project_axiom_names):
    """Fill in the depth-gap fields for a single companion."""
    cand = companion.get("candidate_partner")
    cond_sig = None
    uncond_sig = None
    cond_body = None

    # Find signatures by scanning the file the unconditional lives in first
    # (typical: both live in the same file), then fall back to global scan.
    scan_order = []
    primary = os.path.join(PROJECT_DIR, companion.get("unconditional_file", ""))
    if os.path.isfile(primary):
        scan_order.append(primary)
    for fp in lean_files:
        if fp not in scan_order:
            scan_order.append(fp)

    for fp in scan_order:
        if uncond_sig is None:
            uncond_sig = extract_decl_signature(fp, companion["unconditional_name"])
        if cand and cond_sig is None:
            cond_sig = extract_decl_signature(fp, cand)
            if cond_sig:
                cond_body = extract_proof_body(fp, cand)
        if uncond_sig and (cond_sig or not cand):
            break

    cond_hyps = set(cond_sig["hypotheses"]) if cond_sig else set()
    uncond_hyps = set(uncond_sig["hypotheses"]) if uncond_sig else set()
    smuggled = sorted(cond_hyps - uncond_hyps)
    shared = sorted(cond_hyps & uncond_hyps)

    cond_kind = proof_kind_lookup.get(cand or "", "?") if cand else "?"
    uncond_kind = proof_kind_lookup.get(companion["unconditional_name"], companion["unconditional_status"])

    # Axiom-discharge: prefer detector-flagged result; fall back to scanning
    # the proof body for any project-axiom names (catches tuple-of-axioms
    # patterns like `⟨axiom1, axiom2, ...⟩` that the first-token detector
    # misses).
    witness_axioms = []
    if cand and cand in axiom_discharge_lookup:
        witness_axioms = [axiom_discharge_lookup[cand].get("axiom", "?")]
    elif cond_body and project_axiom_names:
        # Token-level scan: identifiers in the proof body that match a
        # project axiom name.
        body_tokens = set(re.findall(r"[A-Za-z_][\w']*", cond_body))
        witness_axioms = sorted(body_tokens & project_axiom_names)

    is_specified = bool(cand and cand in conditional_lookup)

    classification = classify_pair(cond_sig, cond_kind, uncond_kind,
                                    smuggled, witness_axioms, is_specified)

    return {
        "pair_name": cand or companion["unconditional_name"].replace("_unconditional", ""),
        "conditional": (
            {
                "name": cand,
                "file": cond_sig["file"] if cond_sig else None,
                "line": cond_sig["line"] if cond_sig else None,
                "kind": cond_kind,
                "hypotheses": sorted(cond_hyps),
                "conclusion_preview": (cond_sig["conclusion"][:120] if cond_sig else None),
            }
            if cond_sig else
            {"name": cand, "file": None, "line": None, "kind": "missing"}
        ),
        "unconditional": {
            "name": companion["unconditional_name"],
            "file": uncond_sig["file"] if uncond_sig else companion["unconditional_file"],
            "line": uncond_sig["line"] if uncond_sig else companion["unconditional_line"],
            "status": companion["unconditional_status"],
            "tags": companion["unconditional_tags"],
            "hypotheses": sorted(uncond_hyps),
            "conclusion_preview": (uncond_sig["conclusion"][:120] if uncond_sig else None),
        },
        "depth_gap": {
            "smuggled_hypotheses": smuggled,
            "shared_hypotheses": shared,
            "witness_axioms": witness_axioms,
            "is_specified_conditional": is_specified,
            "classification": classification,
        },
        "discovery_source": companion["source"],
    }


def classify_pair(cond_sig, cond_kind, uncond_kind, smuggled,
                  witness_axioms, is_specified):
    """Return a short label describing the depth-gap shape.

    Labels:
      - "axiom-shim"      conditional discharges to project axioms;
                          unconditional retains the open work
      - "specification"   conditional is conditional-form (specified);
                          unconditional retains the open work
      - "smuggle-only"    conditional has hyps that the unconditional lacks
                          but no axiom discharge / specification detected
      - "kind-divergent"  conditional's kind differs from unconditional's
                          but no clear smuggle/axiom signal
      - "no-conditional"  unconditional has no source partner found
      - "type-equivalent" both have identical hypotheses (suspicious —
                          should not need an unconditional companion)
    """
    if cond_sig is None:
        return "no-conditional"
    if witness_axioms:
        return "axiom-shim"
    if is_specified:
        return "specification"
    if smuggled:
        return "smuggle-only"
    if cond_kind != uncond_kind and uncond_kind in ("stuck", "ready", "blocked", "open"):
        return "kind-divergent"
    return "type-equivalent"


# ---------------------------------------------------------------------------
# Orphan detection.
# ---------------------------------------------------------------------------

def find_orphan_specified(conditional_lookup, companions):
    """Return conditional-form theorems with no `_unconditional` companion.

    Naming convention: an unconditional companion is named `<name>_unconditional`.
    """
    have_companion = {c.get("candidate_partner") for c in companions}
    orphans = []
    for nm, entry in conditional_lookup.items():
        if nm in have_companion:
            continue
        # We expect an `<nm>_unconditional` to exist if this is a capstone
        orphans.append({
            "conditional_name": nm,
            "file": entry.get("file"),
            "line": entry.get("line"),
            "classification": entry.get("classification"),
            "expected_companion": f"{nm}_unconditional",
        })
    return orphans


# ---------------------------------------------------------------------------
# Main.
# ---------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true",
                    help="Print the full report JSON to stdout")
    ap.add_argument("--summary", action="store_true",
                    help="One-line summary only")
    args = ap.parse_args()

    sorry_db = load_json(SORRY_DB, {"sorrys": []})
    cf_report = load_json(CONDITIONAL_REPORT, {"conditional_form": [], "tautological": []})
    ad_report = load_json(AXIOM_DISCHARGE_REPORT, {"findings": []})
    ax_strat = load_json(AXIOM_STRATIFICATION, {"axioms": []})
    proof_kind = load_json(PROOF_KIND_SUMMARY, {})

    conditional_lookup = {}
    for e in cf_report.get("conditional_form", []) + cf_report.get("tautological", []):
        conditional_lookup[e["name"]] = e
    axiom_discharge_lookup = {f["theorem"]: f for f in ad_report.get("findings", [])}
    proof_kind_lookup = {
        e.get("decl_name") or e.get("name", ""): e.get("proof_kind", e.get("status", "?"))
        for e in sorry_db.get("sorrys", [])
        if e.get("decl_name") or e.get("name")
    }
    project_axiom_names = {a["name"] for a in ax_strat.get("axioms", [])}
    # Also include the short tail of dotted axiom names (`Ns.foo` → `foo`)
    for a in ax_strat.get("axioms", []):
        if "." in a["name"]:
            project_axiom_names.add(a["name"].split(".")[-1])

    lean_files = find_lean_files(LEAN_DIR)
    companions = find_companions(sorry_db, lean_files)

    pairs = [
        compute_depth_gap(c, lean_files, axiom_discharge_lookup,
                          conditional_lookup, proof_kind_lookup,
                          project_axiom_names)
        for c in companions
    ]

    orphan_specified = find_orphan_specified(conditional_lookup, companions)

    by_classification = {}
    for p in pairs:
        cls = p["depth_gap"]["classification"]
        by_classification.setdefault(cls, 0)
        by_classification[cls] += 1

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "stats": {
            "companions_total": len(pairs),
            "by_classification": by_classification,
            "orphan_specified_count": len(orphan_specified),
        },
        "pairs": sorted(pairs, key=lambda p: p["pair_name"]),
        "orphan_specified": orphan_specified,
        "methodology": (
            "For each `_unconditional` companion (tagged honest-unconditional "
            "or named with the suffix), compute the conditional partner and "
            "extract the depth gap: smuggled hypotheses, witness axioms, and "
            "proof-kind delta. Orphan-specified are conditional-form capstones "
            "with no `_unconditional` companion; the session-247 convention "
            "requires every conditional-form capstone to have one."
        ),
    }

    with open(REPORT_PATH, "w") as fh:
        json.dump(report, fh, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
        return 0

    if args.summary:
        print(
            f"Witness-depth pairs: {len(pairs)} "
            f"({', '.join(f'{k}={v}' for k, v in sorted(by_classification.items()))}); "
            f"orphan-specified: {len(orphan_specified)}"
        )
        return 0

    print("=" * 70)
    print(f"WITNESS-DEPTH AUDIT — {len(pairs)} `_unconditional` companions")
    print("=" * 70)
    print()
    for cls in sorted(by_classification):
        print(f"  {cls:<20} {by_classification[cls]}")
    print()
    print(f"  Orphan conditional-form (no companion): {len(orphan_specified)}")
    print()
    print("─" * 70)
    print("PAIRS")
    print("─" * 70)
    for p in sorted(pairs, key=lambda p: p["pair_name"]):
        cls = p["depth_gap"]["classification"]
        smuggled = p["depth_gap"]["smuggled_hypotheses"]
        axioms = p["depth_gap"]["witness_axioms"]
        cond_kind = (p["conditional"] or {}).get("kind", "?")
        uncond_status = p["unconditional"]["status"]
        print(f"  {p['pair_name']}")
        print(f"    classification: {cls}")
        print(f"    conditional[{cond_kind}]   ↔   unconditional[{uncond_status}]")
        if smuggled:
            print(f"    smuggled hypotheses: {', '.join(smuggled[:5])}"
                  + (" …" if len(smuggled) > 5 else ""))
        if axioms:
            print(f"    witness axioms: {', '.join(axioms)}")
        print()

    if orphan_specified:
        print("─" * 70)
        print(f"ORPHAN CONDITIONAL-FORM ({len(orphan_specified)})")
        print("─" * 70)
        for o in orphan_specified[:10]:
            print(f"  {o['conditional_name']}  →  expected: {o['expected_companion']}")
        if len(orphan_specified) > 10:
            print(f"  ... and {len(orphan_specified) - 10} more")
        print()

    print("=" * 70)
    print(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
