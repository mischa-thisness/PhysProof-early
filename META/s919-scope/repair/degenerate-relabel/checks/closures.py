import re, sys
D = "/home/mischa/projects/PhysProof/META/s919-scope/repair/degenerate-relabel"
files = ["CompactSimple","Spin10Model","GrandUnification","Soundness","TransferMatrix",
         "CPTTheorem","ReflectionPositivity","Reconstruction","ThermodynamicLimit"]
def parse(path):
    txt = open(path, encoding="utf-8").read()
    # messages: "'X' depends on axioms: [a, b,\n c]"  (may wrap)
    out = {}
    for m in re.finditer(r"'([^']+)' depends on axioms: \[(.*?)\]", txt, re.S):
        out[re.sub(r"^_private\..*?\.0\.", "", m.group(1))] = sorted(x.strip() for x in m.group(2).replace("\n", " ").split(",") if x.strip())
    for m in re.finditer(r"'([^']+)' does not depend on any axioms", txt):
        out[m.group(1)] = []
    return out
def appended(path):
    txt = open(path, encoding="utf-8").read()
    tail = txt.split("-- s919 degenerate-relabel: closures")[1]
    return re.findall(r"#print axioms (\S+)", tail)
allsame = True
for b in files:
    pre = parse(f"{D}/out/{b}.pristine-axioms.out"); post = parse(f"{D}/out/{b}.patched-axioms.out")
    for n in appended(f"{D}/patched-axioms/{b}.lean"):
        a, c = pre.get(n), post.get(n)
        if a is None or c is None:
            print(f"MISSING {n}: before={a is not None} after={c is not None}"); allsame = False; continue
        same = a == c
        allsame &= same
        K = {"propext","Classical.choice","Quot.sound"}
        proj = [x for x in (c or []) if x not in K]
        print(f"{'SAME' if same else 'DIFF'} {n}: kernel3+{proj} (sorryAx={'sorryAx' in (c or [])})" + ("" if same else f"\n   before={a}\n   after={c}"))
print("ALL CLOSURES UNCHANGED" if allsame else "SOME CLOSURES CHANGED")
