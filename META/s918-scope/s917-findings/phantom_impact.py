"""Read-only: exact live_base_names as detect-modesty-drift.py main() builds it,
and the check-3b result for the two files whose per-file axiom count the
phantoms inflate, re-run with the true count 0. Writes nothing."""
import importlib.util, os
ROOT = "/home/mischa/projects/PhysProof"
spec = importlib.util.spec_from_file_location("mdd", os.path.join(ROOT, "scripts/detect-modesty-drift.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
lean_files, _ = m.collect_files(ROOT)
live = set(); facts = {}
for rel in lean_files:
    text = m.read_text(os.path.join(ROOT, rel)); code, prose = m.split_lean(text)
    n = 0
    for dm in m.AXIOM_DECL_RE.finditer(code):
        live.add(dm.group(1).rstrip(":(").split(".")[-1]); n += 1
    for dm in m.LEGACY_NAME_DECL_RE.finditer(code):
        live.add(dm.group(1).rstrip(":(").split(".")[-1])
    span = None
    dmatch = m.DASHBOARD_BLOCK_RE.search(text)
    if dmatch:
        close = text.find("-/", dmatch.end())
        if close > 0: span = (dmatch.start(), close)
    facts[rel] = (prose, span, n)
print("len(live_base_names) =", len(live))
for ph in ("has", "was", ""):
    print(repr(ph), "in live_base_names:", ph in live)
for rel in ("PhysProof/Util/AxiomCarriers.lean", "PhysProof/Linter.lean"):
    prose, span, n = facts[rel]
    f_now, _ = m.check_stale_discharge(rel, prose, True, span, n, live)
    f_true, _ = m.check_stale_discharge(rel, prose, True, span, 0, live - {"has", "was", ""})
    print(rel, "regex axiom count", n, "| 3b findings now", len(f_now), "| with true count 0:", len(f_true), [ (f['line'], f['name']) for f in f_true])
