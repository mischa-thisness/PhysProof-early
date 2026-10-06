"""Read-only: compare the scanner's AXIOM_DECL_RE with a candidate that
requires a declaration shape after the name. Writes nothing."""
import importlib.util, os, re
ROOT = "/home/mischa/projects/PhysProof"
spec = importlib.util.spec_from_file_location("mdd", os.path.join(ROOT, "scripts/detect-modesty-drift.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
NEW = re.compile(
    r"^[ \t]*(?:@\[[^\]\n]*\][ \t]*)*"
    r"(?:(?:private|protected|noncomputable|unsafe|scoped|local)[ \t]+)*"
    r"axiom[ \t]+([^\s({\[:]+)"
    r"(?=[ \t]*(?:$|[:({\[⦃]))",
    re.M,
)
lean_files, _ = m.collect_files(ROOT)
old_hits, new_hits = [], []
for rel in lean_files:
    code, _ = m.split_lean(m.read_text(os.path.join(ROOT, rel)))
    for rx, acc in ((m.AXIOM_DECL_RE, old_hits), (NEW, new_hits)):
        for dm in rx.finditer(code):
            acc.append((rel, code.count("\n", 0, dm.start()) + 1, dm.group(1)))
print("old", len(old_hits), "new", len(new_hits))
print("dropped:", sorted(set(old_hits) - set(new_hits)))
print("added:", sorted(set(new_hits) - set(old_hits)))
print("old distinct base", len({h[2].rstrip(':(').split('.')[-1] for h in old_hits}),
      "new distinct base", len({h[2].rstrip(':(').split('.')[-1] for h in new_hits}))
