import sys, re, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _ledger_lists import list_block, entry_lines
for p in sys.argv[1:]:
    c = open(p).read()
    for nm in ("mathlibDebtItems", "frontierResearchItems"):
        blk = list_block(c, nm)
        a = re.findall(r"\"([^\"\\]+)\"", "\n".join(ln.split("--")[0] for ln in (blk or "").split("\n")))
        b = entry_lines(c, nm)
        old = re.search(r"def\s+%s\s*:\s*List\s+String\s*:?=\s*\[(.*?)\]" % nm, c, re.DOTALL)
        oldn = len(re.findall(r"\"([^\"\\]+)\"", "\n".join(ln.split("--")[0] for ln in old.group(1).split("\n")))) if old else None
        print(os.path.basename(p), nm, "list_block=%d" % len(a), "entry_lines=%d" % len(b), "agree=%s" % (a == b), "dups=%d" % (len(a) - len(set(a))), "old_regex=%s" % oldn)
        open(p + "." + nm + ".entries.txt", "w").write("\n".join(a) + "\n")
