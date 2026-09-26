import sys, importlib.util
from pathlib import Path
P = Path("/home/mischa/projects/PhysProof/META/s911-process-metrics/probes/baseline-2303457d0")
for lib in ["/home/mischa/projects/PhysProof/scripts/lei_lib.py", str(P/"lei_lib_2303457d0.py")]:
    spec = importlib.util.spec_from_file_location("L", lib); L = importlib.util.module_from_spec(spec); spec.loader.exec_module(L)
    tok=w=0
    for i in range(890,905):
        ins = L.journal_insider_tokens((P/f"session-{i}.md").read_text(encoding="utf-8", errors="replace"))
        tok+=ins["total"]; w+=ins["words"]
    print(lib.split('/')[-1], "tokens",tok,"words",w,"per_1000",round(1000*tok/w,3))
