#!/usr/bin/env python3
"""Generic monkeypatch runner: python3 runwrap.py <script.py> VAR=path [VAR=path ...] -- <argv...>
Loads the script as a module, overrides module-level path constants, then calls main().
Never lets a producer write a tracked file."""
import importlib.util, os, sys, pathlib
sys.path.insert(0, "/home/mischa/projects/PhysProof/scripts")
ROOT = "/home/mischa/projects/PhysProof"
script = sys.argv[1]
overrides, argv = [], []
rest = sys.argv[2:]
if "--" in rest:
    i = rest.index("--"); overrides, argv = rest[:i], rest[i+1:]
else:
    overrides = rest
spec = importlib.util.spec_from_file_location("target", os.path.join(ROOT, script))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
for ov in overrides:
    k, v = ov.split("=", 1)
    cur = getattr(m, k)
    setattr(m, k, pathlib.Path(v) if isinstance(cur, pathlib.Path) else v)
sys.argv = [script] + argv
rc = m.main()
sys.exit(rc or 0)
