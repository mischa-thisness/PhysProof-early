#!/usr/bin/env python3
"""Lexical migration audit; compiled guards and review remain separate evidence."""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--base", default="dd3145b01284f9eedb8b447060609db2d50f29f5")
parser.add_argument("--source-root", type=Path, default=ROOT)
parser.add_argument("--output", type=Path, default=Path(__file__).with_name("preservation.json"))
args = parser.parse_args()
BASE = args.base
SOURCE = args.source_root.resolve()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True)


def headers(code):
    """Compare named theorem/lemma headers up to a top-level body delimiter."""
    result = []
    for match in decl_re("theorem", "lemma", multiline=True).finditer(code):
        pos, depth = match.end(), 0
        while pos < len(code):
            if not depth and code[pos:pos + 2] == ":=":
                break
            char = code[pos]
            if char in "([{⟨":
                depth += 1
            elif char in ")] }⟩".replace(" ", ""):
                depth -= 1
            pos += 1
        result.append((match["name"], " ".join(code[match.start():pos].split())))
    return result


rows = []
base_paths = set(git("ls-tree", "-r", "--name-only", BASE, "--", "PhysProof").splitlines())
after_paths = {str(p.relative_to(SOURCE)) for p in (SOURCE / "PhysProof").rglob("*.lean")}
for path in sorted(base_paths | after_paths):
    if not path.endswith(".lean"):
        continue
    before = git("show", f"{BASE}:{path}") if path in base_paths else ""
    after = (SOURCE / path).read_text() if path in after_paths else ""
    if before == after:
        continue
    a, b = map(strip_comments_and_strings, (before, after))
    ah, bh = headers(a), headers(b)
    removed = list((collections.Counter(ah) - collections.Counter(bh)).elements())
    added = list((collections.Counter(bh) - collections.Counter(ah)).elements())
    count = lambda text, pattern: len(re.findall(pattern, text, re.M))
    patterns = {
        "sorry_tokens": r"\bsorry\b",
        "explicit_axioms": r"^\s*(?:(?:private|protected)\s+)?axiom\s+",
        "native_decide_tokens": r"\bnative_decide\b",
        "pure_kernel_guards": r"^\s*assert_pure_kernel\s+",
        "no_sorry_guards": r"^\s*assert_no_sorry\s+",
        "compatibility_options": r"\bset_option\s+backward\.",
    }
    rows.append({"path": path, "sha256": hashlib.sha256(after.encode()).hexdigest(),
                 "named_proof_headers_before": len(ah),
                 "named_proof_headers_after": len(bh),
                 "named_proof_headers_unchanged": ah == bh,
                 "removed_or_changed_headers": removed,
                 "added_or_changed_headers": added,
                 "counts": {k: {"before": count(a, p), "after": count(b, p)}
                            for k, p in patterns.items()}})

out = {"schema_version": 1, "base_commit": BASE,
       "observed_head": git("rev-parse", "HEAD").strip(),
       "source_root": str(SOURCE),
       "scope": "Changed PhysProof Lean source compared with the migration base",
       "limitations": "Lexical named proof headers and token counts only; does not establish semantic equivalence, full declaration API preservation or kernel acceptance. Namespace/representation changes require explicit review.",
       "files": rows}
destination = args.output
destination.write_text(json.dumps(out, indent=2) + "\n")
print(f"Audited {len(rows)} changed Lean files")
for row in rows:
    differences = {k: v for k, v in row["counts"].items() if v["before"] != v["after"]}
    if not row["named_proof_headers_unchanged"] or differences:
        print(row["path"], "headers equal:", row["named_proof_headers_unchanged"], differences)
