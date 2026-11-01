#!/usr/bin/env python3
"""Reproduce the bounded source audit without regenerating canonical reports.

Run at the repository root with PYTHONDONTWRITEBYTECODE=1. JSON goes to stdout;
redirect it only to an owned evidence path. No builds or lifecycle commands.
"""
from collections import Counter
from datetime import datetime, timezone
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
SPEC = importlib.util.spec_from_file_location("index", ROOT / "scripts/build-decl-index.py")
INDEX = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(INDEX)


def read(name):
    return json.loads((ROOT / name).read_text())


files = sorted((ROOT / "PhysProof").rglob("*.lean")) + [ROOT / "PhysProof.lean"]
kinds, sorrys = Counter(), []
source_hashes = {}
total_lines = total_bytes = 0
for path in files:
    data = path.read_bytes()
    text = data.decode()
    relative = str(path.relative_to(ROOT))
    source_hashes[relative] = hashlib.sha256(data).hexdigest()
    total_bytes += len(data)
    total_lines += len(text.splitlines())
    kinds.update(row[1] for row in INDEX.scan_file(str(path), relative, text))
    code = INDEX.code_for_scan(text)
    for match in re.finditer(r"\bsorry\b", code):
        sorrys.append({"file": relative, "line": code.count("\n", 0, match.start()) + 1})

db = read(".sorry-db")
summary = read(".proof-kind-summary.json")
closure = read(".genuine-closure-report.json")
census = read(".axiom-closure-census.json")
commands = [
    ["bash", "scripts/check-orphans.sh"],
    ["python3", "scripts/validate-deps.py", "--summary"],
    ["python3", "scripts/detect-vacuous.py", "--summary"],
    ["python3", "scripts/structure-field-audit.py", "--summary"],
    ["python3", "scripts/instance-sorry-audit.py", "--summary"],
    ["python3", "scripts/detect-conditional-form.py", "--root", "PhysProof", "--summary"],
    ["python3", "scripts/detect-degenerate-witness.py", "--root", "PhysProof", "--registry", ".refused-escapes.json", "--sorry-db", ".sorry-db", "--summary"],
    ["python3", "scripts/detect-kernel-trust-extension.py", "--root", "PhysProof", "--summary"],
    ["python3", "tests/decl-index.py"],
]
receipts = []
for command in commands:
    result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
    receipts.append({"command": command, "exit_code": result.returncode,
                     "stdout": result.stdout, "stderr": result.stderr})

report = {
    "schema_version": 1,
    "author": "Codex Lean source audit worker",
    "generated": datetime.now(timezone.utc).isoformat(),
    "source_base": "a45df3cc18b83246bf5fa7a4647ba3ddd7583acd",
    "scope": "All PhysProof/**/*.lean plus PhysProof.lean; lexical inventory, source-wide static detectors, selected semantic examples. Not semantic review of every theorem or an independent build.",
    "inventory": {"library_modules": len(files) - 1, "root_modules": 1,
                  "source_lines": total_lines, "source_bytes": total_bytes,
                  "named_lexical_declarations": sum(kinds.values()),
                  "declarations_by_index_kind": dict(kinds),
                  "sorry_tokens": len(sorrys), "sorry_files": len({row['file'] for row in sorrys}),
                  "sorry_sites": sorrys},
    "source_file_sha256": [{"file": name, "sha256": digest} for name, digest in source_hashes.items()],
    "sorry_db": {"generated": db["generated"], "records": len(db["sorrys"]),
                 "nodes": len(db["nodes"]), "status_counts": dict(Counter(row.get("status") for row in db["sorrys"])),
                 "stats": db["stats"]},
    "proof_kind_snapshot": summary,
    "genuine_closure_snapshot": closure,
    "census_snapshot": {key: census.get(key) for key in ("generated", "scanned", "pure", "impure_count", "query_scope", "coverage", "census_id", "binding_sha256")},
    "validation": receipts,
    "limitations": [
        "No Lean build or independent kernel replay; the fresh worker has no .lake compiled artifacts.",
        "Tracked census reports are retained producer evidence; their generation time is not proof of source-artifact correspondence.",
        "Named lexical declarations exclude anonymous instances/examples, generated helpers and elaboration-created declarations.",
        "Scanner handles ordinary single-line declaration headers, not every Lean macro or multiline escaped identifier.",
        "Source-form genuine is not equivalent to standard-axiom closure; five tracked genuine identities remain unresolved.",
        "Detector report exits are not universal statement-validity proofs; candidate findings require semantic review.",
        "Known source specification repairs and 32 permanent admissions are preserved, not reclassified or weakened.",
    ],
}
print(json.dumps(report, ensure_ascii=False, indent=2))
