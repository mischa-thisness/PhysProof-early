import sys
sys.path.insert(0, "/home/mischa/projects/PhysProof/scripts")
from pathlib import Path
import lei_lib as L
J = Path("/home/mischa/projects/PhysProof/JOURNAL")
def stat(names):
    tok = w = 0
    for n in names:
        ins = L.journal_insider_tokens((J/n).read_text(encoding="utf-8", errors="replace"))
        tok += ins["total"]; w += ins["words"]
    return tok, w, round(1000.0*tok/w, 3) if w else None
def show(label, names):
    t, w, d = stat(names)
    print(f"{label}: n={len(names)} tokens={t} words={w} per_1000={d}")
nonm = lambda a,b: [f"session-{i}.md" for i in range(a,b+1) if (J/f"session-{i}.md").exists()]
print("--- baseline reconstruction candidates ---")
show("890..904 non-m (15)", nonm(890,904))
show("890..901 + 902m..904m", nonm(890,901)+["session-902m.md","session-903m.md","session-904m.md"])
show("890..904 incl m (18)", nonm(890,904)+["session-902m.md","session-903m.md","session-904m.md"])
print("--- horizon ---")
show("906..907 (THE value)", nonm(906,907))
show("906..908 per note (908 absent)", nonm(906,908))
show("906..910 pooled", nonm(906,910))
show("905..907", nonm(905,907))
show("905m+906..907", ["session-905m.md"]+nonm(906,907))
print("--- individual ---")
for n in ["session-905.md","session-905m.md"]+nonm(906,910):
    ins = L.journal_insider_tokens((J/n).read_text(encoding="utf-8", errors="replace"))
    print(n, ins["total"], ins["words"], ins["per_1000"], ins["by_kind"])
print("--- journal_paths populations 906..910 ---")
print([ (s,p.name) for s,p in L.journal_paths() if 905<=s<=911])
