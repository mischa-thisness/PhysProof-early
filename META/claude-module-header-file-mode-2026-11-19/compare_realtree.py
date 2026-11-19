#!/usr/bin/env python3
"""Receipt helper (check 7): compare the base and new scripts on the real tree.

Usage: compare_realtree.py SCRATCH_DIR WORKTREE. SCRATCH_DIR holds base.json,
new.json, base.out and new.out from `--dir $PWD/PhysProof --json ...` runs of
the base and new scripts. Masks the `generated` timestamp, the absolute label
prefix and the report path, then exits 0 only if both JSON and stdout match.
"""
import sys, re, json
S, W = sys.argv[1], sys.argv[2]
def norm(b):
    b = re.sub(rb'"generated": "[^"]*"', b'"generated": "<T>"', b, count=1)
    return b.replace((W + "/").encode(), b"")
b = norm(open(S + "/base.json", "rb").read()); n = norm(open(S + "/new.json", "rb").read())
bo = open(S + "/base.out").read().replace(W + "/", "").replace(S + "/base.json", "<OUT>")
no = open(S + "/new.out").read().replace(W + "/", "").replace(S + "/new.json", "<OUT>")
r = json.load(open(S + "/new.json"))
print("real tree: %d files %s" % (r["rollup"]["files"], r["rollup"]["by_classification"]))
print("JSON identical after masking 'generated' and the absolute label prefix: %s" % (b == n))
print("stdout identical after masking the label prefix and report path: %s" % (bo == no))
sys.exit(0 if (b == n and bo == no) else 1)
