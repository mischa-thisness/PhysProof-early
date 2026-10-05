#!/usr/bin/env python3
"""R2 exploratory probe (READ-ONLY). Prints the shape of each candidate store at
BASE / OURS / MAIN working tree / THEIRS2 / CODEX and where they differ.

  python3 probe_stores.py FILE [FILE ...]
"""
import json, os, subprocess, sys

R = "/home/mischa/projects/PhysProof"
REFS = [("B", "93871365e"), ("O", "fa82c1040"), ("T", "39e63df19"), ("C", "d9a7e1e9b")]


def show(ref, f):
    p = subprocess.run(["git", "-C", R, "show", f"{ref}:{f}"], capture_output=True)
    return p.stdout.decode("utf-8", "replace") if p.returncode == 0 else None


def load(txt):
    if txt is None:
        return None
    try:
        return json.loads(txt)
    except Exception:
        try:
            return [json.loads(l) for l in txt.splitlines() if l.strip()]
        except Exception:
            return txt


def shape(x, depth=0, maxd=2):
    if isinstance(x, dict):
        if depth >= maxd:
            return f"dict({len(x)})"
        items = list(x.items())
        s = ", ".join(f"{k}: {shape(v, depth+1, maxd)}" for k, v in items[:14])
        return "{" + s + (", ..." if len(items) > 14 else "") + "}"
    if isinstance(x, list):
        if not x:
            return "[]"
        return f"list({len(x)})[{shape(x[0], depth+1, maxd)}]"
    if isinstance(x, str):
        return f"str({len(x)})" if len(x) > 30 else repr(x)
    return repr(x)


def diffkeys(a, b, path=""):
    """yield paths where a and b differ (top 2 levels)"""
    out = []
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b), key=str):
            if k not in a:
                out.append(f"{path}/{k} (+)")
            elif k not in b:
                out.append(f"{path}/{k} (-)")
            elif a[k] != b[k]:
                if path.count("/") < 1 and isinstance(a[k], dict):
                    out += diffkeys(a[k], b[k], f"{path}/{k}")
                else:
                    extra = ""
                    if isinstance(a[k], list) and isinstance(b[k], list):
                        extra = f" list {len(a[k])}->{len(b[k])}"
                    elif not isinstance(a[k], (dict, list)):
                        extra = f" {a[k]!r} -> {b[k]!r}"
                    out.append(f"{path}/{k} (~){extra}")
    elif a != b:
        out.append(f"{path} differs")
    return out


for f in sys.argv[1:]:
    print("=" * 100)
    print(f)
    vers = {}
    for tag, ref in REFS:
        vers[tag] = load(show(ref, f))
    p = os.path.join(R, f)
    vers["D"] = load(open(p, encoding="utf-8", errors="replace").read()) if os.path.isfile(p) else None
    for tag in ("B", "O", "D", "T", "C"):
        v = vers[tag]
        print(f"  {tag}: {shape(v) if v is not None else 'ABSENT'}"[:1500])
    for a, b in (("B", "O"), ("B", "D"), ("B", "T"), ("B", "C"), ("D", "T")):
        if vers[a] is None or vers[b] is None:
            continue
        if vers[a] == vers[b]:
            print(f"  {a}=={b}")
        else:
            dk = diffkeys(vers[a], vers[b])
            print(f"  {a}->{b}: {len(dk)} differing paths: " + "; ".join(dk[:25]) + (" ..." if len(dk) > 25 else ""))
