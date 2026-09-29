# Independent re-run of detect-allsets-quantification.py with REPORT redirected
# so the tracked .allsets-quantification-report.json is NOT touched.
import importlib.util, sys, io, contextlib
from pathlib import Path
ROOT = Path("/home/mischa/projects/PhysProof")
spec = importlib.util.spec_from_file_location("daq", ROOT / "scripts/detect-allsets-quantification.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
m.REPORT = ROOT / "META/s913-land-verify/refute-counts-C-07/rerun.allsets-quantification-report.json"
sys.argv = ["detect-allsets-quantification.py"]
buf = io.StringIO()
with contextlib.redirect_stdout(buf):
    rc = m.main()
out = buf.getvalue()
print(out)
print("rc =", rc)
# registry-vs-found diff
import json
r = json.loads(m.REPORT.read_text())
found_ax = set(r["known_axioms"]) | set(r["triaged_axioms"]) | set(r["new_axioms"])
found_st = set(r["known_structures"]) | set(r["triaged_structures"]) | set(r["new_structures"])
tri_ax = [k for k in m.TRIAGED_S739 if k not in found_st and k not in found_ax]
kl_stale = [k for k in m.KNOWN_LEGACY if k not in found_st and k not in found_ax]
print("TRIAGED_S739 keys:", len(m.TRIAGED_S739), "| structures found:", len(r["triaged_structures"]), "| axioms found:", len(r["triaged_axioms"]))
print("TRIAGED_S739 stale (registered, not found):", tri_ax)
print("KNOWN_LEGACY keys:", len(m.KNOWN_LEGACY), "| stale (registered, not found):", kl_stale)
print("summary:", r["summary"])
