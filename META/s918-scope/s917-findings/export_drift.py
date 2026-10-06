"""Read-only: render every .papers-db entry exactly as export-papers-html.py
would (TEMPLATE + normalize_katex) and compare with the on-disk
Papers/modules page. Writes nothing. Reports which pages a full export
would change."""
import importlib.util, os, json, sys
ROOT = "/home/mischa/projects/PhysProof"
os.chdir(ROOT)
spec = importlib.util.spec_from_file_location("eph", os.path.join(ROOT, "scripts/export-papers-html.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
db = json.load(open(".papers-db"))["files"]
same = differ = missing = 0
diffs = []
for fp, data in sorted(db.items()):
    paper = data.get("paper", "")
    if not paper: continue
    label = data.get("label", fp.split("/")[-1].replace(".lean", ""))
    fn = m.path_to_filename(fp)
    html = m.TEMPLATE.format(title=label, content=m.normalize_katex(paper))
    out = os.path.join("Papers/modules", fn)
    if not os.path.exists(out):
        missing += 1; diffs.append(("MISSING", fn)); continue
    disk = open(out, encoding="utf-8").read()
    if disk == html: same += 1
    else:
        differ += 1; diffs.append(("DIFFERS", fn))
pages = [f for f in os.listdir("Papers/modules") if f.endswith(".html") and f != "index.html"]
known = {m.path_to_filename(fp) for fp, d in db.items() if d.get("paper")}
orphans = sorted(set(pages) - known)
print(f"entries={len(known)} identical={same} differ={differ} missing={missing} on-disk pages={len(pages)} orphan pages(no db entry)={len(orphans)}")
for d in diffs: print(*d)
for o in orphans: print("ORPHAN", o)
# index.html as the exporter would write it
entries = []
count = sum(1 for fp, d in db.items() if d.get("paper"))
for fp, data in sorted(db.items()):
    if not data.get("paper"): continue
    label = data.get("label", fp.split("/")[-1].replace(".lean", ""))
    entries.append(f'<li><a href="{m.path_to_filename(fp)}">{label}</a> <span style="color:#666;font-size:12px">— {fp}</span></li>')
src = open(os.path.join(ROOT, "scripts/export-papers-html.py")).read()
disk_idx = open("Papers/modules/index.html").read()
print("index.html entry lines all present on disk:", all(e in disk_idx for e in entries), "| count string present:", f"{count} papers" in disk_idx)
