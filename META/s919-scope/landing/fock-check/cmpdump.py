"""Compare structural dumps: kind lines and TYPE/VALUE serialisations, with and without
binder names (alpha-equivalence ignores binder names; hygienic instance-binder names
embed a module-dependent hash)."""
import re
import sys


def load(p):
    rows = {}
    for line in open(p).read().split("\n"):
        if not line:
            continue
        name, tag, rest = (line.split("|", 2) + ["", ""])[:3]
        rows[(name, tag if tag in ("TYPE", "VALUE") else "KIND")] = (
            rest if tag in ("TYPE", "VALUE") else tag + "|" + rest)
    return rows


def strip_binders(s):
    return re.sub(r"\((pi|lam|let) \S+ ", r"(\1 _ ", s)


a, b = load(sys.argv[1]), load(sys.argv[2])
for k in sorted(set(a) | set(b)):
    x, y = a.get(k), b.get(k)
    if k[1] == "KIND":
        print(k, "A:", x, "| B:", y)
        continue
    if x is None or y is None:
        print(k, "MISSING in one side")
        continue
    exact = x == y
    alpha = strip_binders(x) == strip_binders(y)
    print(k, f"len={len(x)}/{len(y)} exact={exact} alpha={alpha}")
    if not alpha:
        xs, ys = strip_binders(x), strip_binders(y)
        i = next(i for i in range(min(len(xs), len(ys))) if xs[i] != ys[i])
        print("   first diff at", i, "\n   A:", xs[max(0, i-150):i+150], "\n   B:", ys[max(0, i-150):i+150])
