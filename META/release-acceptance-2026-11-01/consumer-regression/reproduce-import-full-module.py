#!/usr/bin/env python3
"""Supplement the bounded AST probe with the exact full old module import."""
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[3]
REV = "4f5c5ada31397ffb2759011d7d7f790deed67be8"
sys.path.insert(0, str(ROOT / "scripts"))
path = "scripts/build-progress-observatory.py"
data = subprocess.check_output(["git", "show", REV + ":" + path], cwd=ROOT)
env = {"__name__": "exact_landed_progress", "__file__": str(ROOT / path)}
exec(compile(data, str(ROOT / path), "exec"), env)
spec = importlib.util.spec_from_file_location("repro_fixtures", ROOT / "tests/test-dashboard-freshness.py")
fixtures = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fixtures)
test = unittest.TestCase()
try:
    f = fixtures.content_fixture(test)
    strict = fixtures.fixtures.census.census_status(f.c, f.p, root=f.root)
    old = env["strict_census_status"](f.root, f.c, f.p)
    result = {"commit": REV, "path": path, "source_sha256": hashlib.sha256(data).hexdigest(),
              "complete_module_executed": True, "importlib_present_in_module_globals": "importlib" in env,
              "actual_strict_api_current": strict["current"], "old_consumer_status": old,
              "fixture_limit": "Synthetic compiler artifact bytes and toolchain discovery; actual content validation, no compiler or kernel execution"}
    assert strict["current"] is True
    assert "importlib" not in env
    assert old["current"] is False
    print(json.dumps(result, indent=2))
finally:
    test.doCleanups()
