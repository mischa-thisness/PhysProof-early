"""Warning multiset diff keyed by (full normalised message, source-line text).
Splits the log into diagnostic blocks at each `<path>:<line>:<col>: <severity>` header."""
import re
import sys
from collections import Counter

HDR = re.compile(r"^(\S+\.lean):(\d+):(\d+): (warning|error|info)(\([^)]*\))?: ", re.M)


def blocks(log, src, tail_start):
    text = open(log).read()
    lines = open(src).read().split("\n")
    hs = list(HDR.finditer(text))
    out = Counter()
    tail = Counter()
    for k, m in enumerate(hs):
        end = hs[k + 1].start() if k + 1 < len(hs) else len(text)
        if m.group(4) != "warning":
            continue
        ln = int(m.group(2))
        msg = text[m.end():end].strip()
        # untagged info output (#print axioms, logInfo) follows the last diagnostic;
        # cut it off so it does not pollute that warning's key
        msg = re.split(r"\n(?='|CHECKSCAN|DUMP)", msg)[0]
        msg = re.sub(r"FockSpace(Pristine|Patched)(Fixed)?", "COPY", msg)
        key = (m.group(5) or "", msg, lines[ln - 1].strip())
        (tail if ln >= tail_start else out)[key] += 1
    return out, tail


a, at = blocks(sys.argv[1], sys.argv[2], int(sys.argv[3]))
b, bt = blocks(sys.argv[4], sys.argv[5], int(sys.argv[6]))
print("pristine body warnings:", sum(a.values()), "tail:", sum(at.values()))
print("patched  body warnings:", sum(b.values()), "tail:", sum(bt.values()))
print("--- only in pristine body:")
for k, v in (a - b).items():
    print(v, k)
print("--- only in patched body:")
for k, v in (b - a).items():
    print(v, k)
print("--- tail warnings (measurement code, not part of the patch):")
for k, v in (at + bt).items():
    print(v, k[0], k[1][:120], "|", k[2][:80])
