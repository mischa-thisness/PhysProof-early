"""Read-only: run detect-modesty-drift.main() with --root (no report write),
once as-is and once with the proposed AXIOM_DECL_RE lookahead, and compare
stats and findings. Writes nothing."""
import importlib.util, os, re, sys, io, json, contextlib
ROOT = "/home/mischa/projects/PhysProof"
def run(patch):
    spec = importlib.util.spec_from_file_location("mdd", os.path.join(ROOT, "scripts/detect-modesty-drift.py"))
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    if patch:
        m.AXIOM_DECL_RE = re.compile(m.AXIOM_DECL_RE.pattern + r"(?=[ \t]*(?:$|[:({\[⦃]))", re.M)
    sys.argv = ["x", "--root", ROOT, "--json"]
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf): m.main()
    return json.loads(buf.getvalue())
a, b = run(False), run(True)
print("stats before:", a["stats"]); print("stats after: ", b["stats"])
for k in ("dead_axiom_narration", "closed_sorry_advertising", "stale_discharge_narration", "allowlisted"):
    ka = {(f["file"], f["line"], f["name"]) for f in a[k]}; kb = {(f["file"], f["line"], f["name"]) for f in b[k]}
    print(k, "only-before:", sorted(ka - kb), "only-after:", sorted(kb - ka))
