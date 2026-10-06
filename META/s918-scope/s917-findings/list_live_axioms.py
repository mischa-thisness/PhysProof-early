"""Read-only harness: replay detect-modesty-drift.py pass 1 and list every
harvested live-axiom name with file:line, flagging names that are not
followed by a Lean declaration shape. Writes nothing."""
import importlib.util, os, sys, collections
ROOT = "/home/mischa/projects/PhysProof"
spec = importlib.util.spec_from_file_location("mdd", os.path.join(ROOT, "scripts/detect-modesty-drift.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
lean_files, doc_files = m.collect_files(ROOT)
hits = []
for rel in lean_files:
    text = m.read_text(os.path.join(ROOT, rel))
    if text is None: continue
    code, prose = m.split_lean(text)
    for dm in m.AXIOM_DECL_RE.finditer(code):
        name = dm.group(1).rstrip(":(")
        line = code.count("\n", 0, dm.start()) + 1
        hits.append((name.split(".")[-1], rel, line, text.splitlines()[line-1].strip()[:100]))
names = collections.Counter(h[0] for h in hits)
print("lean_files", len(lean_files), "decl matches", len(hits), "distinct base names", len(names))
# suspicious: lowercase English-looking short names, or line text containing a quote char
for h in hits:
    n = h[0]
    if (n.isalpha() and n.islower() and len(n) <= 5) or '"' in h[3] or h[3].endswith("\\"):
        print("SUSPECT", h)
if len(sys.argv) > 1 and sys.argv[1] == "--all":
    for h in sorted(hits): print(h)
