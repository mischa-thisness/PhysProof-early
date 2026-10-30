#!/usr/bin/env python3
"""axle-audit.py — Read-only AXLE `extract_decls` audit → dashboard-ready sidecars.

The Q5 "audit" half of the AXLE integration (the "refactor" half stays manual, in a
worktree). Runs `extract_decls` on the given Lean file(s) via the fail-soft scripts/axle.py
client, then:

  - writes `.axle-audit.json` (the sidecar, mirrors the project's detector-report pattern):
    per-decl {kind, type_hash, is_sorry, proof_length, tactic_counts, dep counts} + findings;
  - derives TWO genuine integrity findings that ride EXISTING dashboard schemas with no
    client change (see META/axle-integration-proposal-2026-06-08.md §3c):
      * `axle-sorry-mismatch` (severity high) — AXLE says a decl is_sorry, but .sorry-db
        marks it done (a candidate FALSE-DONE), or vice-versa;
      * `axle-dup-type`       (severity medium) — two decls share a type_hash (alpha-invariant
        duplicate-statement candidate);
  - with `--apply`, folds those findings into `.audit-db` `findings[]` (each carrying the
    `severity` field the node-drawer render gate requires) and writes `.axle-intel.json`
    = {decl_name: {...}} for a future push-dashboard `intelligence['axle']` lane.

This NEVER touches the local build and is fully fail-soft: no API key / network error /
env that can't elaborate the file ⇒ a clear message and exit 0, no files written.

IMPORTANT: under a stock Mathlib-only env, PhysProof modules (which `import PhysProof/...`)
will usually NOT elaborate, so extract_decls returns no documents — that's expected; real
audit value needs a custom environment matching the project pins and source (set AXLE_ENV
to its configured name). Check available environments before using Mathlib-only leaves.

Usage:
    python3 scripts/axle-audit.py FILE.lean [FILE2.lean ...]      # write .axle-audit.json
    python3 scripts/axle-audit.py FILE.lean --apply               # + fold into .audit-db, .axle-intel.json
    python3 scripts/axle-audit.py --files-from manifest.txt
"""

import argparse
import json
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PROJECT_ROOT / "scripts"))
import axle  # fail-soft client

AUDIT_SIDECAR = PROJECT_ROOT / ".axle-audit.json"
INTEL_SIDECAR = PROJECT_ROOT / ".axle-intel.json"
AUDIT_DB = PROJECT_ROOT / ".audit-db"
SORRY_DB = PROJECT_ROOT / ".sorry-db"


def _sorry_status_index() -> dict:
    """decl_name → status from .sorry-db (for the false-done cross-check)."""
    if not SORRY_DB.exists():
        return {}
    try:
        sorrys = json.loads(SORRY_DB.read_text()).get("sorrys", [])
    except Exception:
        return {}
    idx = {}
    for s in sorrys:
        nm = s.get("decl_name") or s.get("name")
        if nm:
            idx[nm] = s.get("status", "")
    return idx


def audit_file(path: str) -> dict:
    """Run extract_decls on one file; return {ok, decls:{name:meta}, error?}."""
    src = Path(path)
    if not src.exists():
        return {"ok": False, "error": f"missing file: {path}"}
    r = axle.extract_decls(src.read_text())
    if r.get("axle_disabled"):
        return {"ok": False, "disabled": True, "reason": r.get("reason")}
    if not r.get("ok"):
        return {"ok": False, "error": r.get("error"), "detail": r.get("detail")}
    docs = r.get("documents") or {}
    decls = {}
    for name, d in docs.items():
        decls[name] = {
            "file": path,
            "kind": d.get("kind"),
            "type_hash": d.get("type_hash"),
            "is_sorry": d.get("is_sorry"),
            "proof_length": d.get("proof_length"),
            "tactic_counts": d.get("tactic_counts"),
            "line": d.get("line_pos"),
            "ext_deps": len(d.get("external_value_dependencies", []))
                        + len(d.get("external_type_dependencies", [])),
            "local_deps": len(d.get("local_value_dependencies", []))
                          + len(d.get("local_type_dependencies", [])),
        }
    return {"ok": True, "decls": decls, "n_docs": len(docs),
            "elaborated": bool(docs),
            "lean_errors": r.get("lean_messages", {}).get("errors")}


def derive_findings(all_decls: dict, sorry_status: dict) -> list:
    findings = []
    # (1) is_sorry vs .sorry-db false-done cross-check
    for name, m in all_decls.items():
        st = sorry_status.get(name)
        if m.get("is_sorry") and st == "done":
            findings.append({
                "file": m["file"], "severity": "high", "type": "axle-sorry-mismatch",
                "line": m.get("line") or 0,
                "reason": f"{name}: AXLE extract_decls reports is_sorry=true but .sorry-db status=done (false-done candidate)",
            })
        elif m.get("is_sorry") is False and st in ("stuck", "open"):
            findings.append({
                "file": m["file"], "severity": "medium", "type": "axle-sorry-mismatch",
                "line": m.get("line") or 0,
                "reason": f"{name}: AXLE reports no sorry but .sorry-db status={st} (stale-open candidate)",
            })
    # (2) type_hash duplicate-statement candidates
    by_hash = {}
    for name, m in all_decls.items():
        h = m.get("type_hash")
        if h is not None:
            by_hash.setdefault(h, []).append((name, m))
    for h, group in by_hash.items():
        if len(group) > 1:
            names = ", ".join(n for n, _ in group)
            fnm, fm = group[0]
            findings.append({
                "file": fm["file"], "severity": "medium", "type": "axle-dup-type",
                "line": fm.get("line") or 0,
                "reason": f"alpha-invariant type_hash {h} shared by {len(group)} decls: {names}",
            })
    return findings


def apply_to_audit_db(findings: list):
    """Fold AXLE findings into .audit-db findings[] (idempotent — drops prior axle-* first)."""
    if not AUDIT_DB.exists():
        print("  .audit-db missing — skipping --apply audit-db merge")
        return
    try:
        db = json.loads(AUDIT_DB.read_text())
    except Exception as e:
        print(f"  .audit-db unreadable ({e}) — skipping merge")
        return
    existing = [f for f in db.get("findings", []) if not str(f.get("type", "")).startswith("axle-")]
    db["findings"] = existing + findings
    AUDIT_DB.write_text(json.dumps(db, indent=2))
    print(f"  .audit-db ← {len(findings)} axle-* findings folded in (severity-tagged; render-gate ready)")


def write_intel_sidecar(all_decls: dict, sorry_status: dict):
    intel = {}
    for name, m in all_decls.items():
        intel[name] = {
            "verdict": "sorry" if m.get("is_sorry") else "clean",
            "type_hash": m.get("type_hash"),
            "kind": m.get("kind"),
            "proof_length": m.get("proof_length"),
            "ext_deps": m.get("ext_deps"),
            "sorry_db_status": sorry_status.get(name),
        }
    INTEL_SIDECAR.write_text(json.dumps({"axle": intel}, indent=2))
    print(f"  .axle-intel.json ← {len(intel)} decls (push-dashboard intelligence['axle'] lane)")


def main(argv=None):
    p = argparse.ArgumentParser(description="AXLE extract_decls audit → dashboard sidecars (fail-soft)")
    p.add_argument("files", nargs="*", help="Lean files to audit")
    p.add_argument("--files-from", help="file with one path per line")
    p.add_argument("--apply", action="store_true", help="fold findings into .audit-db + write .axle-intel.json")
    a = p.parse_args(argv)

    files = list(a.files)
    if a.files_from:
        files += [l.strip() for l in Path(a.files_from).read_text().splitlines() if l.strip()]
    if not files:
        print("no files given. e.g. python3 scripts/axle-audit.py PhysProof/Foundations/Metatheory/HonestGaps.lean")
        return 2

    if not axle.is_enabled():
        print("AXLE_API_KEY not set — audit skipped (local build remains the gate). "
              "Free key: https://axle.axiommath.ai/app/console")
        return 0

    sorry_status = _sorry_status_index()
    all_decls, per_file = {}, []
    for f in files:
        res = audit_file(f)
        per_file.append({"file": f, **{k: res.get(k) for k in ("ok", "n_docs", "elaborated", "error", "disabled")}})
        if res.get("disabled"):
            print(f"  {f}: AXLE disabled"); continue
        if not res.get("ok"):
            print(f"  {f}: fail-soft ({res.get('error')})"); continue
        if not res.get("elaborated"):
            print(f"  {f}: 0 decls — env could not elaborate (expected under stock env for "
                  f"PhysProof modules; needs Track-A custom env)")
            continue
        print(f"  {f}: {res['n_docs']} decls")
        all_decls.update(res["decls"])

    findings = derive_findings(all_decls, sorry_status)
    sidecar = {
        "generated": "axle-audit.py",
        "environment": axle.default_env(),
        "files": per_file,
        "n_decls": len(all_decls),
        "decls": all_decls,
        "findings": findings,
        "stats": {
            "decls": len(all_decls),
            "sorry_mismatch": sum(1 for f in findings if f["type"] == "axle-sorry-mismatch"),
            "dup_type": sum(1 for f in findings if f["type"] == "axle-dup-type"),
        },
    }
    AUDIT_SIDECAR.write_text(json.dumps(sidecar, indent=2))
    print(f"\n.axle-audit.json written: {len(all_decls)} decls, {len(findings)} findings "
          f"({sidecar['stats']['sorry_mismatch']} sorry-mismatch, {sidecar['stats']['dup_type']} dup-type)")

    if a.apply:
        apply_to_audit_db(findings)
        write_intel_sidecar(all_decls, sorry_status)
    else:
        print("(--apply to fold findings into .audit-db + write .axle-intel.json)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
