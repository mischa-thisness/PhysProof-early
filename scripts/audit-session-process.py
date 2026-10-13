#!/usr/bin/env python3
"""Read-only syntax inventory and static reference map for session tooling.

This never imports or executes repository scripts. Reference edges are textual
candidates (including comments), not a verified execution graph. Dynamic calls
and runtime behavior require the fixture suites in ``make test-session``.
"""
from __future__ import annotations

import argparse
import hashlib
from collections import Counter
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SUFFIXES = {".py", ".sh", ".js", ".mjs"}
EXCLUDED = {"node_modules", "__pycache__", ".venv", ".git", ".lake"}
ENTRYPOINTS = (
    "scripts/start-session.sh", "scripts/end-session.sh",
    "scripts/superend-session.sh", "scripts/session-loop.sh",
    "scripts/start-parallel-session.sh", "scripts/compose-briefing.py",
)


def inventory(root: Path) -> list[Path]:
    return sorted(p for p in (root / "scripts").rglob("*")
                  if p.is_file() and not p.is_symlink()
                  and p.suffix in SUFFIXES
                  and not any(part in EXCLUDED for part in p.relative_to(root).parts)
                  and p.resolve().is_relative_to(root.resolve()))


def audit(root: Path) -> dict:
    root = root.resolve()
    scripts = inventory(root)
    rows, findings = [], []
    contents = {}
    # Shell/Node startup hooks must not turn a syntax check into execution.
    env = {k: v for k, v in os.environ.items()
           if k not in {"BASH_ENV", "ENV", "NODE_OPTIONS"}}
    for path in scripts:
        rel = path.relative_to(root).as_posix()
        row = {"path": rel, "language": path.suffix, "status": "pass"}
        try:
            data = path.read_bytes()
            row["sha256"] = hashlib.sha256(data).hexdigest()
            contents[rel] = data.decode("utf-8")
            if path.suffix == ".py":
                compile(data, str(path), "exec")
            else:
                executable = "bash" if path.suffix == ".sh" else "node"
                if shutil.which(executable) is None:
                    raise RuntimeError(f"{executable} unavailable; syntax unverified")
                command = (["bash", "-n", str(path)] if executable == "bash"
                           else ["node", "--check", str(path)])
                result = subprocess.run(command, cwd=root, env=env,
                                        capture_output=True, text=True, timeout=30)
                if result.returncode:
                    raise RuntimeError(result.stderr.strip() or
                                       f"checker exited {result.returncode}")
        except (OSError, UnicodeError, SyntaxError, ValueError,
                RuntimeError, subprocess.TimeoutExpired) as exc:
            row["status"] = "fail"
            findings.append({"path": rel, "detail": str(exc)})
        rows.append(row)
    if not scripts:
        findings.append({"path": "scripts/", "detail": "No scripts found; audit unverified"})

    # Match known script basenames and ordinary Python module imports. Deliberately
    # report static *references*: comments/examples are not executable evidence.
    names = {}
    for path in scripts:
        names.setdefault(path.name, []).append(path.relative_to(root).as_posix())
    pattern = re.compile(r"(?<![\w.-])(" + "|".join(re.escape(n) for n in names)
                         + r")(?![\w.-])") if names else None
    edges = {}
    for rel, source in contents.items():
        refs = {dest for m in pattern.finditer(source) for dest in names[m.group(1)]
                if dest != rel} if pattern else set()
        if rel.endswith(".py"):
            for module in re.findall(r"(?:from|import)\s+([\w]+)", source):
                refs.update(names.get(module + ".py", []))
        edges[rel] = sorted(refs - {rel})
    reached, pending = set(), [p for p in ENTRYPOINTS if p in contents]
    while pending:
        rel = pending.pop()
        if rel in reached:
            continue
        reached.add(rel)
        pending.extend(edges[rel])
    for entry in ENTRYPOINTS:
        if entry not in contents:
            findings.append({"path": entry, "detail": "Lifecycle entrypoint missing"})
    return {
        "schema_version": 1,
        "status": "pass" if not findings else "fail",
        "scope": "All Python, shell and JavaScript files under scripts/, including archive/",
        "limits": "Syntax and textual references only; no runtime, Lean build, LLM, network or publication verification",
        "script_count": len(rows),
        "language_counts": dict(sorted(Counter(r["language"] for r in rows).items())),
        "entrypoints": list(ENTRYPOINTS),
        "lifecycle_reference_count": len(reached),
        "lifecycle_references": sorted(reached),
        "reference_edges": {p: edges[p] for p in sorted(reached)},
        "scripts": rows,
        "findings": findings,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--json", action="store_true", help="Print full machine-readable inventory")
    parser.add_argument("--out", type=Path, help="Explicit destination for JSON receipt")
    args = parser.parse_args()
    result = audit(args.root)
    payload = json.dumps(result, indent=2) + "\n"
    if args.out:
        args.out.write_text(payload)
    if args.json:
        print(payload, end="")
    else:
        print(f"Session script audit: {result['status'].upper()} — {result['script_count']} scripts; "
              f"{result['lifecycle_reference_count']} in the static lifecycle reference map")
        print(result["limits"])
        for finding in result["findings"]:
            print(f"  {finding['path']}: {finding['detail']}")
    return 0 if result["status"] == "pass" else 1


if __name__ == "__main__":
    sys.exit(main())
