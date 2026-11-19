"""Negative control for R6 on the real data (repair round, s1062 wave 4).

Plants each coarse-label mutant of node_trust_dryrun.py's dry_run into the real run and
prints how many rows control R6 flags. Writes only into a temporary directory.
Usage (from the worktree root): python3 META/s1062-w4-node-trust-dryrun/controls/r6_mutant.py
"""
import importlib.util
import os
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location(
    "ntd", os.path.join(HERE, "..", "node_trust_dryrun.py"))
ntd = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ntd)
orig = ntd.dry_run
with tempfile.TemporaryDirectory() as tmp:
    for mut in ("coarse-project-label", "coarse-sorry-label"):
        ntd.dry_run = lambda *a, _m=mut, **k: orig(*a, mutant=_m)
        res = ntd.real_run(ntd.MAIN_ROOT, tmp)
        v = res["controls"]["R6_mechanism_labels"]["violations"]
        print(f"mutant {mut}: R6 violations {len(v)}")
        for x in v[:3]:
            print("   ", x)
    ntd.dry_run = orig
    res = ntd.real_run(ntd.MAIN_ROOT, tmp)
    print(f"unmutated: R6 violations {len(res['controls']['R6_mechanism_labels']['violations'])}")
