#!/usr/bin/env python3
"""
noncomputable-audit.py — Audit noncomputable declarations in PhysProof.

Categorizes every `noncomputable` declaration by:
  - WHY it's noncomputable (analysis types, transitive, classical choice, unnecessary)
  - WHICH LAYER it belongs to (computation, information bridge, physics)
  - WHETHER it could be made computable (constructive alternatives)

The project's "It from Bit" thesis demands that computation (Layer 1) stays computable.
The information bridge (Layer 2) should favor constructive definitions where possible.
Physics (Layer 3) is expected to be noncomputable due to analysis (ℝ, ℂ, integrals).

Usage:
  python3 scripts/noncomputable-audit.py               # full report
  python3 scripts/noncomputable-audit.py --summary      # one-line summary
  python3 scripts/noncomputable-audit.py --json         # machine-readable output
  python3 scripts/noncomputable-audit.py --constructive # highlight constructive opportunities
"""

import os
import re
import sys
import json
import argparse
from pathlib import Path
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")

# ============================================================
# Layer classification
# ============================================================

# Layer 1: Computation — MUST be computable (philosophical requirement)
LAYER1_PATHS = [
    "Foundations/ItFromBit/",
    "Foundations/CellularAutomata.lean",
    "Foundations/ReversibleComputation.lean",
]

# Layer 2: Information Bridge — SHOULD favor computable where possible
LAYER2_PATHS = [
    "Foundations/AlgorithmicInfo/",
    "Foundations/ConstructorTheory/",
    "Foundations/Probability/",
    "Foundations/QuantumDarwinism/",
    "Foundations/Units.lean",
    "Foundations/PhysicalConstants.lean",
    "Physics/Quantum/BekensteinBound.lean",
    "Targets/ItFromBitBridge.lean",
    "Targets/DigitalPhysicsBootstrap.lean",
    "Targets/SpectralGapUndecidability.lean",
    "Targets/SpectralGapHierarchy.lean",
    "Targets/NeuralVerification.lean",
]

# Layer 3: Physics — expected noncomputable (analysis on ℝ, ℂ, Hilbert spaces)
# Everything else falls here by default.

def classify_layer(rel_path: str) -> tuple[int, str]:
    """Returns (layer_number, layer_name) for a file path relative to PhysProof/."""
    for p in LAYER1_PATHS:
        if rel_path.startswith(p):
            return (1, "Computation")
    for p in LAYER2_PATHS:
        if rel_path.startswith(p):
            return (2, "Information Bridge")
    return (3, "Physics")

# ============================================================
# Reason classification (WHY noncomputable)
# ============================================================

# Analysis types that inherently require noncomputable in Lean4/Mathlib
ANALYSIS_TYPES = [
    r'\bReal\b', r'\bℝ\b', r'\bComplex\b', r'\bℂ\b',
    r'\bMeasure\b', r'\bIntegral\b', r'\b∫\b',
    r'\bInnerProductSpace\b', r'\bNormedAddCommGroup\b',
    r'\bContinuousLinearMap\b', r'\bContinuousLinearEquiv\b',
    r'\bSpectral\b', r'\bPVM\b', r'\bProjectionValuedMeasure\b',
    r'\bSchwartzMap\b', r'\bTemperedDistribution\b',
    r'\bHilbertSpace\b', r'\blp\b', r'\bEuclideanSpace\b',
    r'\bReal\.sqrt\b', r'\bReal\.exp\b', r'\bReal\.log\b',
    r'\bComplex\.exp\b', r'\bComplex\.log\b',
    r'\bCFC\b', r'\bcfc\b', r'\bContinuousFunctionalCalculus\b',
    r'\bBoundedContinuousFunction\b',
    r'\bMeasureTheory\b', r'\bBorel\b',
    r'\bL2\b', r'\bLp\b',
    r'\bOperatorNorm\b', r'\bopNorm\b',
    r'\bGaussian\b',
    r'\binner\b', r'\b⟪\b',
    r'\bNNReal\b', r'\bENNReal\b',
]
ANALYSIS_RE = re.compile('|'.join(ANALYSIS_TYPES))

# Classical choice patterns
CLASSICAL_PATTERNS = [
    r'Classical\.choice', r'Classical\.dec\b', r'Classical\.decEq',
    r'Classical\.propDecidable', r'Classical\.em\b',
    r'Exists\.choose', r'Classical\.indefiniteDescription',
]
CLASSICAL_RE = re.compile('|'.join(CLASSICAL_PATTERNS))

# Type alias patterns (potentially removable)
TYPE_ALIAS_RE = re.compile(
    r'noncomputable\s+(?:protected\s+)?(?:abbrev|def)\s+(\w+).*?:\s*Type'
)

# Section-level noncomputable
NONCOMPUTABLE_SECTION_RE = re.compile(r'^\s*noncomputable\s+section\b')

def classify_reason(decl_line: str, context_lines: list[str]) -> tuple[str, str]:
    """
    Classify WHY a declaration is noncomputable.
    Returns (reason_code, reason_description).
    """
    context_text = ' '.join(context_lines)

    # Check for type alias (potentially removable)
    if TYPE_ALIAS_RE.search(decl_line):
        # Check if the definition body actually uses analysis types
        if not ANALYSIS_RE.search(context_text):
            return ("unnecessary_alias", "Type alias — may not need noncomputable")

    # Check for Classical.choice usage in context
    if CLASSICAL_RE.search(context_text):
        return ("classical_choice", "Uses Classical.choice/dec directly")

    # Check for analysis types in signature/body
    if ANALYSIS_RE.search(context_text):
        return ("analysis", "Depends on analysis types (ℝ, ℂ, norms, integrals)")

    # Check for sorry in body (noncomputable due to sorry'd dependency)
    if re.search(r'\bsorry\b', context_text):
        return ("sorry_dep", "Noncomputable due to sorry'd dependency")

    # Check if it's a simple abbreviation
    if re.search(r'noncomputable\s+(?:protected\s+)?abbrev\b', decl_line):
        return ("abbrev_transitive", "Abbreviation inheriting noncomputable transitively")

    # Check for instance
    if re.search(r'noncomputable\s+(?:scoped\s+)?instance\b', decl_line):
        return ("instance_transitive", "Instance inheriting noncomputable from base type")

    # Default: transitive from other noncomputable defs
    return ("transitive", "Transitive noncomputable (from dependencies)")

# ============================================================
# Parse noncomputable declarations
# ============================================================

DECL_RE = re.compile(
    r'^(\s*noncomputable\s+(?:protected\s+|scoped\s+|private\s+)?'
    r'(?:def|abbrev|instance|theorem|lemma|structure|class|opaque))\s+'
)

def parse_file(filepath: str) -> list[dict]:
    """Parse a Lean file for noncomputable declarations."""
    results = []
    rel_path = os.path.relpath(filepath, LEAN_DIR)
    layer_num, layer_name = classify_layer(rel_path)

    try:
        with open(filepath, 'r') as f:
            lines = f.readlines()
    except (IOError, UnicodeDecodeError):
        return results

    in_noncomputable_section = False
    section_depth = 0

    for i, line in enumerate(lines):
        stripped = line.rstrip()

        # Track noncomputable section blocks
        if NONCOMPUTABLE_SECTION_RE.match(stripped):
            in_noncomputable_section = True
            section_depth += 1
            continue
        if in_noncomputable_section:
            if re.match(r'^\s*section\b', stripped) and not NONCOMPUTABLE_SECTION_RE.match(stripped):
                section_depth += 1
            elif re.match(r'^\s*end\b', stripped):
                section_depth -= 1
                if section_depth <= 0:
                    in_noncomputable_section = False
                    section_depth = 0

        # Check for explicit noncomputable or section-inherited
        is_explicit_noncomputable = bool(re.match(r'\s*noncomputable\s+', stripped))

        # For section-inherited: check if it's a def/instance/etc without explicit noncomputable
        is_section_inherited = False
        if in_noncomputable_section and not is_explicit_noncomputable:
            if re.match(r'\s*(?:protected\s+|scoped\s+|private\s+)?(?:def|abbrev|instance)\s+', stripped):
                is_section_inherited = True

        if not is_explicit_noncomputable and not is_section_inherited:
            continue

        # Extract declaration name
        name_match = re.search(
            r'(?:noncomputable\s+)?(?:protected\s+|scoped\s+|private\s+)?'
            r'(?:def|abbrev|instance|theorem|lemma|structure|class|opaque)\s+'
            r'([^\s:({\[]+)',
            stripped
        )
        if not name_match:
            continue

        decl_name = name_match.group(1)
        decl_kind = "unknown"
        for kind in ["abbrev", "instance", "def", "theorem", "lemma", "structure", "class", "opaque"]:
            if kind in stripped.split(decl_name)[0]:
                decl_kind = kind
                break

        # Gather context (current line + next 10 lines for classification)
        context_start = max(0, i - 2)
        context_end = min(len(lines), i + 12)
        context_lines = [l.rstrip() for l in lines[context_start:context_end]]

        reason_code, reason_desc = classify_reason(stripped, context_lines)

        severity = "info"
        recommendation = None

        if layer_num == 1:
            severity = "critical"
            recommendation = (
                "LAYER 1 VIOLATION: This file is in the computation track. "
                "Remove noncomputable or move to a bridge file."
            )
        elif layer_num == 2:
            if reason_code in ("unnecessary_alias", "abbrev_transitive"):
                severity = "warning"
                recommendation = (
                    "Layer 2 — consider making constructive. "
                    "Type aliases may not need noncomputable."
                )
            elif reason_code == "classical_choice":
                severity = "warning"
                recommendation = (
                    "Layer 2 — uses Classical.choice. "
                    "Consider providing explicit Decidable instances."
                )
            elif reason_code == "analysis":
                severity = "info"
                recommendation = (
                    "Layer 2 — analysis types force noncomputable. "
                    "Consider a parallel computable approximation."
                )
            else:
                severity = "info"
        else:  # Layer 3
            if reason_code == "unnecessary_alias":
                severity = "low"
                recommendation = "Type alias — noncomputable may be removable."
            else:
                severity = "info"

        results.append({
            "file": rel_path,
            "line": i + 1,
            "name": decl_name,
            "kind": decl_kind,
            "layer": layer_num,
            "layer_name": layer_name,
            "reason": reason_code,
            "reason_desc": reason_desc,
            "severity": severity,
            "recommendation": recommendation,
            "section_inherited": is_section_inherited,
        })

    return results


def scan_all_files() -> list[dict]:
    """Scan all Lean files in PhysProof/."""
    all_results = []
    for root, dirs, files in os.walk(LEAN_DIR):
        # Skip test directories
        dirs[:] = [d for d in dirs if d != "Test"]
        for fname in sorted(files):
            if fname.endswith('.lean'):
                filepath = os.path.join(root, fname)
                all_results.extend(parse_file(filepath))
    return all_results


# ============================================================
# Reporting
# ============================================================

def format_summary(results: list[dict]) -> str:
    """One-line summary for session briefing."""
    total = len(results)
    by_layer = defaultdict(int)
    by_reason = defaultdict(int)
    by_severity = defaultdict(int)
    constructive_opportunities = 0

    for r in results:
        by_layer[r["layer"]] += 1
        by_reason[r["reason"]] += 1
        by_severity[r["severity"]] += 1
        if r["recommendation"]:
            constructive_opportunities += 1

    critical = by_severity.get("critical", 0)

    layer1 = by_layer.get(1, 0)
    layer2 = by_layer.get(2, 0)
    layer3 = by_layer.get(3, 0)

    unnecessary = by_reason.get("unnecessary_alias", 0)
    classical = by_reason.get("classical_choice", 0)

    # All Layer 2 items are constructive opportunities
    constructive_opps = layer2

    parts = [
        f"Noncomputable: {total} declarations",
        f"L1(compute)={layer1} L2(bridge)={layer2} L3(physics)={layer3}",
    ]

    if critical > 0:
        parts.append(f"CRITICAL: {critical} Layer 1 violations!")
    if constructive_opps > 0:
        parts.append(f"{constructive_opps} constructive opportunities")
    if classical > 0:
        parts.append(f"{classical} use Classical.choice")
    if unnecessary > 0:
        parts.append(f"{unnecessary} potentially removable")

    return " | ".join(parts)


def format_full_report(results: list[dict]) -> str:
    """Full human-readable report."""
    lines = []
    lines.append("=" * 60)
    lines.append("  PhysProof Noncomputable Audit")
    lines.append("  'Favor constructive bits!'")
    lines.append("=" * 60)

    total = len(results)
    by_layer = defaultdict(list)
    by_reason = defaultdict(int)
    by_file = defaultdict(int)

    for r in results:
        by_layer[r["layer"]].append(r)
        by_reason[r["reason"]] += 1
        by_file[r["file"]] += 1

    lines.append(f"\n  Total noncomputable declarations: {total}")
    lines.append("")

    # Layer breakdown
    lines.append("  Layer breakdown:")
    layer_labels = {1: "Computation (MUST be computable)", 2: "Information Bridge (SHOULD favor computable)", 3: "Physics (expected noncomputable)"}
    for layer in [1, 2, 3]:
        count = len(by_layer.get(layer, []))
        label = layer_labels[layer]
        icon = "✓" if (layer == 1 and count == 0) or layer == 3 else ("⚠" if count > 0 and layer <= 2 else "✓")
        lines.append(f"    {icon} Layer {layer} ({label}): {count}")

    lines.append("")

    # Reason breakdown
    lines.append("  Reason breakdown:")
    reason_labels = {
        "analysis": "Analysis types (ℝ, ℂ, norms, integrals)",
        "transitive": "Transitive (from dependencies)",
        "instance_transitive": "Instance (inherits from base type)",
        "abbrev_transitive": "Abbreviation (inherits transitively)",
        "classical_choice": "Classical.choice / dec usage",
        "unnecessary_alias": "Potentially removable type alias",
        "sorry_dep": "Sorry'd dependency",
    }
    for reason, count in sorted(by_reason.items(), key=lambda x: -x[1]):
        label = reason_labels.get(reason, reason)
        lines.append(f"    {count:4d}  {label}")

    # Critical: Layer 1 violations
    layer1_items = by_layer.get(1, [])
    if layer1_items:
        lines.append("")
        lines.append("  " + "!" * 50)
        lines.append("  !! LAYER 1 VIOLATIONS (computation track)")
        lines.append("  !! These MUST be computable per It-from-Bit thesis")
        lines.append("  " + "!" * 50)
        for r in layer1_items:
            lines.append(f"    {r['file']}:{r['line']}  {r['kind']} {r['name']}")
            lines.append(f"      Reason: {r['reason_desc']}")
            if r["recommendation"]:
                lines.append(f"      Fix: {r['recommendation']}")

    # Warnings: Layer 2 constructive opportunities
    layer2_opportunities = [r for r in by_layer.get(2, []) if r.get("recommendation")]
    if layer2_opportunities:
        lines.append("")
        lines.append("-" * 60)
        lines.append("  CONSTRUCTIVE OPPORTUNITIES (Layer 2 — Information Bridge)")
        lines.append("  These work but could favor constructive approaches")
        lines.append("-" * 60)
        for r in layer2_opportunities:
            lines.append(f"    {r['file']}:{r['line']}  {r['kind']} {r['name']}")
            lines.append(f"      Reason: {r['reason_desc']}")
            lines.append(f"      Suggestion: {r['recommendation']}")
            lines.append("")

    # Low: potentially removable (Layer 3)
    removable = [r for r in results if r["reason"] == "unnecessary_alias" and r["layer"] == 3]
    if removable:
        lines.append("")
        lines.append("-" * 60)
        lines.append("  POTENTIALLY REMOVABLE (Layer 3 — type aliases)")
        lines.append("-" * 60)
        for r in removable:
            lines.append(f"    {r['file']}:{r['line']}  {r['kind']} {r['name']}")

    # Top files
    lines.append("")
    lines.append("-" * 60)
    lines.append("  Top 15 files by noncomputable count")
    lines.append("-" * 60)
    for filepath, count in sorted(by_file.items(), key=lambda x: -x[1])[:15]:
        layer_num, layer_name = classify_layer(filepath)
        marker = " ← L1!" if layer_num == 1 else (" ← L2" if layer_num == 2 else "")
        lines.append(f"    {count:3d}  {filepath}{marker}")

    lines.append("")
    lines.append("=" * 60)
    return "\n".join(lines)


def format_constructive(results: list[dict]) -> str:
    """Report focused on constructive opportunities."""
    lines = []
    lines.append("=" * 60)
    lines.append("  Constructive Opportunities Report")
    lines.append("  'Always favor constructive bits!'")
    lines.append("=" * 60)

    opportunities = [r for r in results if r.get("recommendation")]
    if not opportunities:
        lines.append("\n  No constructive opportunities found. All noncomputable")
        lines.append("  declarations are in Layer 3 (Physics) with justified reasons.")
        return "\n".join(lines)

    by_layer = defaultdict(list)
    for r in opportunities:
        by_layer[r["layer"]].append(r)

    for layer in [1, 2, 3]:
        items = by_layer.get(layer, [])
        if not items:
            continue
        layer_labels = {1: "CRITICAL — Computation Track", 2: "SUGGESTED — Information Bridge", 3: "OPTIONAL — Physics"}
        lines.append(f"\n  --- Layer {layer}: {layer_labels[layer]} ---")
        for r in items:
            sev_icon = {"critical": "🔴", "warning": "🟡", "low": "🔵"}.get(r["severity"], "⚪")
            lines.append(f"\n  {sev_icon} {r['name']} ({r['kind']})")
            lines.append(f"     File: {r['file']}:{r['line']}")
            lines.append(f"     Reason: {r['reason_desc']}")
            lines.append(f"     → {r['recommendation']}")

    lines.append("")
    lines.append("=" * 60)
    return "\n".join(lines)


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(description="Audit noncomputable declarations in PhysProof")
    parser.add_argument("--summary", action="store_true", help="One-line summary")
    parser.add_argument("--json", action="store_true", help="JSON output")
    parser.add_argument("--constructive", action="store_true", help="Focus on constructive opportunities")
    args = parser.parse_args()

    results = scan_all_files()

    if args.json:
        print(json.dumps(results, indent=2))
    elif args.summary:
        print(format_summary(results))
    elif args.constructive:
        print(format_constructive(results))
    else:
        print(format_full_report(results))

    # Exit code: nonzero if Layer 1 violations
    layer1_violations = [r for r in results if r["layer"] == 1]
    sys.exit(1 if layer1_violations else 0)


if __name__ == "__main__":
    main()
