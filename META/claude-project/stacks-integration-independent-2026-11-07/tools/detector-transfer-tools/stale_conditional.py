"""Full-tree text pass (data only). (1) Tag set: every 'stacks XXXX' inside an
@[...] attribute block, with its location. (2) Theorem/lemma docstrings that say
'conditional on ... Tag XXXX' (same sentence, <=200 chars) or that state a tag is
'not proved' / 'does not prove'. Report conditional-on tags that ARE attributed
somewhere in the tree (candidate stale disclosures)."""
import os, re, sys, json
sys.path.insert(0, sys.argv[1]); from _lean_decl_re import THEOREM_RE
R, out = sys.argv[2], sys.argv[3]
ATTR = re.compile(r"@\[(?:[^\]\"]|\"(?:[^\"\\]|\\.)*\")*\]", re.S)
TAGIN = re.compile(r"\bstacks\s+([0-9A-Z]{4})\b")
DOC = re.compile(r"/--(.*?)-/", re.S)
CONDON = re.compile(r"conditional\s+on\b(.{0,200}?)(?:\.\s|\.$|-/|$)", re.S | re.I)
TAGREF = re.compile(r"\bTags?\s+((?:[0-9A-Z]{4})(?:\s*(?:,|and)\s*[0-9A-Z]{4})*)")
tags = {}; cond = []; nfiles = 0
for tier in ("StacksCore", "StacksFrontier"):
    for dp, dn, fn in os.walk(os.path.join(R, tier)):
        for f in fn:
            if not f.endswith(".lean"): continue
            p = os.path.join(dp, f); relp = os.path.relpath(p, R); nfiles += 1
            txt = open(p, encoding="utf-8", errors="replace").read()
            for m in ATTR.finditer(txt):
                for t in TAGIN.findall(m.group(0)):
                    tags.setdefault(t, []).append(f"{relp}:{txt.count(chr(10),0,m.start())+1}")
            # docstring immediately before a theorem/lemma header
            for dm in DOC.finditer(txt):
                after = txt[dm.end():dm.end()+400]
                # skip attribute lines / omit lines between doc and header
                hdr = None
                for ln in after.split("\n")[1:8]:
                    if THEOREM_RE.match(ln): hdr = ln; break
                    if ln.strip() and not ln.lstrip().startswith(("@[", "omit", "include", "set_option", "private", "nonrec")) and not ln.lstrip().startswith("\"") and not ln.rstrip().endswith(("\"]", "\\")):
                        if not re.match(r"^\s*[a-z]+\s+[0-9A-Z]{4}", ln): break
                if not hdr: continue
                doc = dm.group(1)
                for cm in CONDON.finditer(doc):
                    refs = [x for g in TAGREF.findall(cm.group(1)) for x in re.findall(r"[0-9A-Z]{4}", g)]
                    if refs:
                        cond.append({"file": relp, "line": txt.count("\n", 0, dm.start()) + 1,
                                     "decl": THEOREM_RE.match(hdr).group("name"), "on": refs,
                                     "text": ("conditional on" + cm.group(1))[:160].replace("\n", " ")})
res = []
for c in cond:
    hit = {t: tags[t][:3] for t in c["on"] if t in tags}
    c["premise_tags_attributed_elsewhere"] = hit; res.append(c)
json.dump({"files": nfiles, "distinct_attr_tags": len(tags), "conditional_on_decls": res}, open(out, "w"), indent=1)
tiers = {}
for c in res:
    k = c["file"].split("/")[0]; tiers.setdefault(k, [0, 0]); tiers[k][0] += 1
    if c["premise_tags_attributed_elsewhere"]: tiers[k][1] += 1
print("files", nfiles, "distinct attribute tags", len(tags), "conditional-on decls/with-premise-tag-attributed:", tiers)
