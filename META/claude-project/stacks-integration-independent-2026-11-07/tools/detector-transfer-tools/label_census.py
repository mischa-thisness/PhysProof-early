"""Label census over Stacks source (data only). For each theorem/lemma header
(PhysProof's canonical THEOREM_RE from W/scripts/_lean_decl_re.py), collect the
contiguous block above it (docstring + attribute lines), and record:
  tagged      : '@[...stacks...]' attribute in that block or on the header line
  partial     : the stacks attribute carries a quoted comment string
  selfcond    : docstring matches \\bconditional\\b (so 'unconditional' excluded)
                and not 'not conditional'
  proof_head  : first non-space chars after the first ':=' following the header
Usage: label_census.py <W/scripts> <root> <out.json> [file-list.json key prefix]"""
import os, re, sys, json
sys.path.insert(0, sys.argv[1])
from _lean_decl_re import THEOREM_RE
root, out = sys.argv[2], sys.argv[3]
files = []
if len(sys.argv) > 4:
    lst = json.load(open(sys.argv[4]))["sample_files"]; base = sys.argv[5]
    files = [os.path.join(base, r) for r in lst]
else:
    for dp, dn, fn in os.walk(root):
        dn.sort()
        files += [os.path.join(dp, f) for f in sorted(fn) if f.endswith(".lean")]
COND = re.compile(r"\bconditional\b", re.I); NOTCOND = re.compile(r"\bnot\s+conditional\b", re.I)
STACKS_ATTR = re.compile(r"@\[[^\]]*\bstacks\b")
def rel(p):
    for k in ("StacksCore/", "StacksFrontier/"):
        i = p.find(k)
        if i >= 0: return p[i:]
    return p
rows = []
for fp in files:
    try: lines = open(fp, encoding="utf-8").read().split("\n")
    except Exception: continue
    for i, ln in enumerate(lines):
        m = THEOREM_RE.match(ln)
        if not m: continue
        # contiguous block above: stop at blank line outside a docstring
        j = i - 1; block = []; indoc = False
        while j >= 0:
            s = lines[j]
            if indoc:
                block.append(s)
                if s.lstrip().startswith("/--") or s.lstrip().startswith("/-"): indoc = False
                j -= 1; continue
            if s.strip() == "": break
            if s.rstrip().endswith("-/") and not s.lstrip().startswith("/-"):
                indoc = True; block.append(s); j -= 1; continue
            block.append(s); j -= 1
        block = "\n".join(reversed(block))
        doc = ""
        dm = re.search(r"/--(.*?)-/", block, re.S)
        if dm: doc = dm.group(1)
        attrs = block[dm.end():] if dm else block
        attrs += "\n" + ln
        tagged = bool(STACKS_ATTR.search(attrs)) or bool(re.search(r"^\s*@\[stacks", attrs, re.M))
        partial = tagged and bool(re.search(r"stacks\s+[0-9A-Z]{4}\s+\"", attrs))
        selfcond = bool(COND.search(doc)) and not NOTCOND.search(doc)
        rest = "\n".join(lines[i:i+60]); k = rest.find(":=")
        head = rest[k+2:k+40].strip()[:20] if k >= 0 else ""
        rows.append({"file": rel(fp), "line": i + 1, "name": m.group("name"),
                     "tagged": tagged, "partial": partial, "selfcond": selfcond,
                     "proof_head": head})
json.dump(rows, open(out, "w"))
n = len(rows); t = sum(r["tagged"] for r in rows); p = sum(r["partial"] for r in rows)
c = [r for r in rows if r["selfcond"]]
print(f"decls={n} tagged={t} tagged_with_comment={p} selfcond={len(c)} selfcond_tagged={sum(r['tagged'] for r in c)} "
      f"selfcond_proof_angle={sum(r['proof_head'].startswith(chr(0x27e8)) for r in c)} selfcond_proof_by={sum(r['proof_head'].startswith('by') for r in c)}")
