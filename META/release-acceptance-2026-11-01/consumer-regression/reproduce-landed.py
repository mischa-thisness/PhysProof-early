#!/usr/bin/env python3
"""Bounded exact-object controls: no compiler, registry, or canonical output writes."""
import ast
import collections
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import types

ROOT = Path(__file__).resolve().parents[3]
REV = "4f5c5ada31397ffb2759011d7d7f790deed67be8"
sys.path.insert(0, str(ROOT / "scripts"))
sources = {}


def source(path):
    data = subprocess.check_output(["git", "show", REV + ":" + path], cwd=ROOT)
    sources[path] = hashlib.sha256(data).hexdigest()
    return data.decode()


def functions(path, names, env):
    tree = ast.parse(source(path))
    selected = [n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.ClassDef)) and n.name in names]
    exec(compile(ast.Module(body=selected, type_ignores=[]), path, "exec"), env)
    return env


out = {"commit": REV, "limits": "AST-extracted exact functions with bounded synthetic inputs; no pipeline build or kernel execution"}
p = functions("scripts/build-progress-observatory.py", ["strict_census_status", "valid_census", "closure"],
              {"ROOT": ROOT, "VALID_CENSUS_SCOPES": ("declaring-module-v2-all-constants",),
               "CensusView": type("CensusView", (dict,), {}), "KERNEL": set(), "normalize_name": lambda n: n})
c = {"query_scope": "declaring-module-v2-all-constants", "scanned": 1, "pure": 1,
     "impure_count": 0, "module_totals": {"PhysProof.A": {"pure": 1, "impure": 0}},
     "impure": {}, "lean_max_mtime": 100}
with tempfile.TemporaryDirectory() as td:
    out["progress_unbound"] = {"valid_arithmetic": p["valid_census"](c),
        "strict_status": p["strict_census_status"](Path(td), c, {}),
        "mtime_fallback_accepts": c["lean_max_mtime"] >= 100,
        "unmeasured_closure": sorted(p["closure"]("unmeasured", {"unmeasured": {"module": "PhysProof.A"}}, c))}
    bound = dict(c, binding={"placeholder": True})
    out["progress_missing_import"] = p["strict_census_status"](Path(td), bound, {})

# Execute the exact checker class: the legacy predicate has no strict evaluator invocation.
d = {"__name__": "landed_freshness", "__file__": str(ROOT / "scripts/check-dashboard-freshness.py")}
exec(compile(source("scripts/check-dashboard-freshness.py"), d["__file__"], "exec"), d)
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    (root / ".axiom-closure-census.json").write_text(json.dumps({"lean_max_mtime": 100, "generated": "2026-11-01T00:00:00Z"}))
    ck = types.SimpleNamespace(root=root, notes=[], _derive_cache={}, glob_mtimes=lambda pat: [(100, "fixture")])
    out["dashboard_unbound"] = {"accepted": d["Checker"].derive_census_contract(ck), "detail": ck._derive_cache["_census_detail"]}

env = {"collections": collections, "norm_name": lambda n: n, "KERNEL_THREE": set(),
       "THEOREM_LIKE": {"t"}, "COMPILER_TRUSTED_NAMES": set(), "FLAG": {},
       "STATUS": {k: k for k in ["KERNEL_PURE", "UNCENSUSED"]},
       "TRUST": {"KERNEL_PURE": 0, "UNCENSUSED": 9, "COMPILER_TRUSTED": 8, "UNSTRATIFIED": 7}}
env["load_json"] = lambda p: {"impure": {}} if p.endswith("census.json") else {"pure_names": ["PhysProof.unmeasured"]} if p.endswith("pure.json") else {}
functions("scripts/build-proof-atlas.py", ["stage6_semantics"], env)
dc = types.SimpleNamespace(name="PhysProof.unmeasured", file="PhysProof/A.lean", short="unmeasured", line=1,
                           marks=[], sorry=None, sorry_status="", proof_kind="", private=False, kind="t")
a = types.SimpleNamespace(census_current=True, decl_index={"f": []}, report={}, decls=[dc], timer=types.SimpleNamespace(stage=lambda _: None))
env["stage6_semantics"](a)
out["atlas_reloaded_unbound_pair"] = {"status": dc.status, "in_census": dc.in_census, "reported_current": a.report["stage6"]["censusCurrent"]}

env = {"Dict": dict, "Tuple": tuple, "Optional": __import__("typing").Optional, "List": list,
       "PURE_PATH": Path(".axiom-closure-pure.json"), "json": json,
       "_strict_census_status": lambda *a: {"current": False, "status": "unverified"}}
functions("scripts/detect-warrant-empty.py", ["_load_pure_names"], env)
out["warrant_malformed_sibling"] = []
for value in ([], None, "scalar"):
    env["_load_json"] = lambda _, v=value: v
    try:
        result = env["_load_pure_names"]({})
    except Exception as exc:
        result = {"exception": type(exc).__name__, "message": str(exc)}
    out["warrant_malformed_sibling"].append({"value": value, "result": result})
out["exact_source_sha256"] = sources
print(json.dumps(out, indent=2, sort_keys=True))
