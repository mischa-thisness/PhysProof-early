import sys, subprocess
sys.path.insert(0, "scripts")
import lei_lib as L
from pathlib import Path
def d(names, getter):
    T=W=0
    for n in names:
        r=L.journal_insider_tokens(getter(n)); T+=r["total"]; W+=r["words"]
        print(f"  {n}: {r['total']}/{r['words']} = {1000*r['total']/r['words']:.3f}")
    print(f" POOL {T}/{W} = {1000*T/W:.4f}")
cur=lambda n: Path(f"JOURNAL/{n}").read_text(encoding="utf-8",errors="replace")
print("horizon 906,907"); d(["session-906.md","session-907.md"],cur)
print("906..910"); d(["session-906.md","session-907.md","session-909.md","session-910.md"],cur)
print("all session-906..908 glob via journal_paths:", [str(p) for s,p in L.journal_paths() if 906<=s<=908])
def git(rev):
    return lambda n: subprocess.run(["git","show",f"{rev}:JOURNAL/{n}"],capture_output=True,text=True).stdout
print("baseline at 2303457d0 journal_paths-equivalent:")
ls=subprocess.run(["git","ls-tree","--name-only","2303457d0","JOURNAL/"],capture_output=True,text=True).stdout.split()
import re
names=[x.split("/")[-1] for x in ls if re.search(r"session-(\d+)",x) and x.endswith(".md") and 890<=int(re.search(r"session-(\d+)",x).group(1))<=904]
print(names); d(names,git("2303457d0"))
