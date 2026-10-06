"""Compare warning multisets of two compile logs, keyed by (message, source line text)."""
import re
import sys
from collections import Counter


def warnings(log, src):
    lines = open(src).read().split("\n")
    out = Counter()
    text = open(log).read()
    for m in re.finditer(r"^(\S+?):(\d+):(\d+): warning: (.*)$", text, re.M):
        ln = int(m.group(2))
        msg = re.sub(r"\d+", "N", re.sub(r"FockSpace(Pristine|Patched)", "COPY", m.group(4)))[:160]
        out[(msg, lines[ln - 1].strip()[:120])] += 1
    return out


a = warnings(sys.argv[1], sys.argv[2])
b = warnings(sys.argv[3], sys.argv[4])
print("pristine warnings:", sum(a.values()), " patched warnings:", sum(b.values()))
print("--- only in pristine:")
for k, v in (a - b).items():
    print(v, k)
print("--- only in patched:")
for k, v in (b - a).items():
    print(v, k)
