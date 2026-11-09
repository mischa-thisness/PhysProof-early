import json, re, sys
from pathlib import Path
rep = json.load(open(sys.argv[1])); IL = Path(sys.argv[2]); SRC = Path(sys.argv[3])
def strip_comments(s):
    out, i, depth, n = [], 0, 0, len(s)
    while i < n:
        if s.startswith("/-", i): depth += 1; i += 2; continue
        if depth and s.startswith("-/", i): depth -= 1; i += 2; continue
        if depth: i += 1; continue
        if s.startswith("--", i):
            j = s.find("\n", i); i = n if j < 0 else j; continue
        if s[i] == '"':
            j = i + 1
            while j < n and s[j] != '"':
                j += 2 if s[j] == "\\" else 1
            out.append(" "); i = j + 1; continue
        out.append(s[i]); i += 1
    return "".join(out)
def decls(mod):
    return list(json.load(open(IL / (mod.replace(".", "/") + ".ilean"))).get("decls", {}).keys())
res = {"classes": {}, "rows": []}
for r in rep["import_without_use"]:
    A, B = r["dependent_module"], r["dependency_module"]
    raw = (SRC / (A.replace(".", "/") + ".lean")).read_text(encoding="utf-8")
    code = strip_comments(raw)
    bd = [n for n in decls(B) if not n.startswith("_private")]
    short = {n.split(".")[-1] for n in bd if len(n.split(".")[-1]) > 4}
    pat = lambda s: r"(?<![\w.'])" + re.escape(s) + r"(?![\w'])"
    in_code = sorted(s for s in short if re.search(pat(s), code))
    in_any = sorted(s for s in short if re.search(pat(s), raw))
    inst = [n for n in bd if n.split(".")[-1].startswith("inst")]
    direct = bool(re.search(r"^import\s+" + re.escape(B) + r"\s*$", raw, re.M))
    if in_code: cls = "code-mention (check by hand)"
    elif in_any: cls = "comment-only mention"
    else: cls = "no mention at all"
    res["classes"][cls] = res["classes"].get(cls, 0) + 1
    res["instance_possible"] = res.get("instance_possible", 0) + (1 if inst else 0)
    res["rows"].append({"edge": [r["dependent"], r["dependency"]], "A": A, "B": B, "class": cls,
                        "B_defines_instances": bool(inst),
                        "direct_import": direct, "code_mentions": in_code[:6],
                        "comment_mentions": [s for s in in_any if s not in in_code][:6],
                        "B_instances": inst[:4]})
json.dump(res, open(sys.argv[4], "w"), indent=1)
for k, v in sorted(res["classes"].items(), key=lambda x: -x[1]): print(v, k)
print(res.get("instance_possible", 0), "findings whose dependency module defines instances (instance-only use not ruled out)")
print("direct imports among findings:", sum(x["direct_import"] for x in res["rows"]))
for x in res["rows"]:
    if x["class"].startswith("code"): print("CODE", x["edge"], x["code_mentions"])
