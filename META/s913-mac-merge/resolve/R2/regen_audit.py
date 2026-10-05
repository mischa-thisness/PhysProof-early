#!/usr/bin/env python3
"""R2 regen_audit (READ-ONLY). For every REGENERABLE-class path that is DIRTY in the main
checkout: which scalar leaf values does the main checkout's working copy hold that neither
BASE nor THEIRS2 holds?  (Evidence for "the dirty copy carries no history that the merge
would lose".)  Leaves are (json-path-without-list-indices, value) pairs.
  python3 regen_audit.py > regen_audit.out
"""
import json, os, subprocess, sys, re, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apply as A
R = A.DEFAULT_MAIN

def leaves(o, p=""):
    if isinstance(o, dict):
        for k, v in o.items():
            yield from leaves(v, p + "/" + str(k))
    elif isinstance(o, list):
        for v in o:
            yield from leaves(v, p + "[]")
    else:
        yield (p, json.dumps(o, ensure_ascii=True))

def load(b):
    try:
        return json.loads(b)
    except Exception:
        try:
            return [json.loads(l) for l in b.decode().splitlines() if l.strip()]
        except Exception:
            return None

TS = re.compile(r'^"?\d{4}-\d\d-\d\d[T ]\d\d:\d\d')
for p in A.REGEN_THEIRS + A.RUNTIME_OURS:
    full = os.path.join(R, p)
    Db = open(full, "rb").read() if os.path.isfile(full) else None
    Bb, Tb = A.show(R, A.BASE, p), A.show(R, A.THEIRS2, p)
    if Db is None or Db == Bb:
        print(f"{p}\tmain copy clean or absent (== BASE: {Db == Bb})"); continue
    D, B, T = load(Db), load(Bb) if Bb else None, load(Tb) if Tb else None
    if D is None:
        print(f"{p}\tNOT JSON: main {len(Db)} bytes: {Db[:120]!r}"); continue
    dl = set(leaves(D)); other = set(leaves(B) if B is not None else []) | set(leaves(T) if T is not None else [])
    only = dl - other
    bypath = collections.Counter(k for k, _ in only)
    nonts = [(k, v) for k, v in only if not TS.match(v)]
    print(f"{p}\tleaves main {len(dl)}; main-only {len(only)} (non-timestamp {len(nonts)}); by path: "
          + "; ".join(f"{k} x{n}" for k, n in bypath.most_common(8)))
    for k, v in sorted(nonts)[:6]:
        print(f"\t\t{k} = {v[:160]}")
