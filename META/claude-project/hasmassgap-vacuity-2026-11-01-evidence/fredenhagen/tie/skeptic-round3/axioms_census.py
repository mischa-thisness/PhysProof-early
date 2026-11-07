import re, sys, glob, os
std = {"propext", "Classical.choice", "Quot.sound"}
tot = 0; nonstd = []; nofound = []
for d in sys.argv[1:]:
    for f in sorted(glob.glob(os.path.join(d, "*.out"))):
        s = open(f).read()
        for m in re.finditer(r"'([^']+)' depends on axioms: \[([^\]]*)\]", s, re.S):
            tot += 1
            ax = {a.strip() for a in m.group(2).replace("\n", " ").split(",") if a.strip()}
            if ax - std:
                nonstd.append((os.path.basename(f), m.group(1), sorted(ax - std)))
        for m in re.finditer(r"'([^']+)' does not depend on any axioms", s):
            tot += 1
        if re.search(r"error", s): print("ERROR TEXT IN", f)
        if "sorry" in s: print("SORRY TEXT IN", f)
print("prints:", tot)
for x in nonstd: print("NONSTANDARD:", x)
