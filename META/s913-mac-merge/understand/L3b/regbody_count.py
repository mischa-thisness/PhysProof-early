# emulation of scripts/push-dashboard.sh _reg_body + plan split (OURS lines 669-699), read-only
import re, sys
for p in sys.argv[1:]:
    src = open(p).read()
    for name in ("mathlibDebtItems", "frontierResearchItems"):
        m = re.search(r"def " + name + r" : List String :=\s*\n", src)
        out, depth, started = [], 0, False
        for ln in src[m.end():].split("\n"):
            code = ln.split("--", 1)[0]
            for ch in code:
                if ch == "[": depth += 1; started = True
                elif ch == "]": depth -= 1
            out.append(ln)
            if started and depth <= 0: break
        parts = re.split(r"\"([A-Za-z0-9_.\x27]+)\"", "\n".join(out))
        names = parts[1::2]
        print(p, name, "quoted-identifier tokens:", len(names), "distinct:", len(set(names)))
