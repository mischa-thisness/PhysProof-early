#!/usr/bin/env python3
"""Read-only preservation check for the bounded HOMDipTest additions.

Remove only the new import, the named appended bridge section, and its three
guards. Compare all remaining Lean code with the pinned base, ignoring nested
comments and whitespace outside string literals. Existing strings stay exact.
This is a source-preservation check, not Lean elaboration or kernel replay.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

BASE = "5dd1fec875bca46e4a78c1936f4999d69168072e"
PATH = "PhysProof/Validation/QuantumInfo/HOMDipTest.lean"
MARKER = "/-! ## Derived classical model class and the unchanged observation intervals"
NAMES = (
    "hom_randomized_classical_visibility_band",
    "hom_1987_excludes_randomized_classical_model",
    "hom_modern_excludes_randomized_classical_model",
)


def canonical_code(text):
    result = []
    index, depth = 0, 0
    in_string, space_pending = False, False
    while index < len(text):
        if depth:
            if text.startswith("/-", index):
                depth += 1
                index += 2
            elif text.startswith("-/", index):
                depth -= 1
                index += 2
            else:
                index += 1
            continue
        if in_string:
            char = text[index]
            result.append(char)
            index += 1
            if char == "\\" and index < len(text):
                result.append(text[index])
                index += 1
            elif char == '"':
                in_string = False
            continue
        if text.startswith("/-", index):
            depth = 1
            space_pending = True
            index += 2
        elif text.startswith("--", index):
            next_line = text.find("\n", index)
            index = len(text) if next_line < 0 else next_line
            space_pending = True
        elif text[index].isspace():
            space_pending = True
            index += 1
        else:
            if space_pending and result:
                result.append(" ")
            space_pending = False
            char = text[index]
            result.append(char)
            in_string = char == '"'
            index += 1
    if depth or in_string:
        raise ValueError("unterminated comment or string in compared source")
    return "".join(result)


def remove_once(text, fragment):
    if text.count(fragment) != 1:
        raise ValueError("expected exactly one declared addition: " + fragment.strip())
    return text.replace(fragment, "", 1)


def sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--base", default=BASE)
    args = parser.parse_args()
    root = args.root.resolve()
    environment = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
    base_source = subprocess.check_output(
        ["git", "--no-replace-objects", "-C", str(root), "show", args.base + ":" + PATH],
        text=True, env=environment, timeout=30,
    )
    current_source = (root / PATH).read_text(encoding="utf-8")
    remaining = remove_once(current_source, "import PhysProof.Physics.Quantum.ClassicalHOM\n")
    if remaining.count(MARKER) != 1:
        raise ValueError("expected exactly one appended bridge section")
    start = remaining.index(MARKER)
    end = remaining.index("\nend PhysProof", start)
    remaining = remaining[:start] + remaining[end:]
    for name in NAMES:
        remaining = remove_once(remaining, "assert_pure_kernel PhysProof." + name + "\n")
    old_code, retained_code = canonical_code(base_source), canonical_code(remaining)
    matched = old_code == retained_code
    print(json.dumps({
        "status": "matched" if matched else "mismatch",
        "base": args.base,
        "path": PATH,
        "base_source_sha256": sha(base_source),
        "current_source_sha256": sha(current_source),
        "base_canonical_code_sha256": sha(old_code),
        "retained_canonical_code_sha256": sha(retained_code),
        "scope": "Existing Lean declarations, values, signatures and proof bodies; comments and code whitespace excluded; string contents preserved.",
        "excluded_additions": ["ClassicalHOM import", "named appended bridge section", *NAMES],
        "limitations": "Source comparison only. Does not establish elaborated-name identity, kernel replay, experiment provenance or publication.",
    }, indent=2))
    return 0 if matched else 1


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        print(json.dumps({"status": "unavailable", "error": str(error)}))
        sys.exit(2)
