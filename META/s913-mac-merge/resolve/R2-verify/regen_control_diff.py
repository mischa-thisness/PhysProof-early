#!/usr/bin/env python3
"""R2-verify: compare each regenerated file of the control run (THEIRS2 scripts on THEIRS2 tree, scratch)
with the Mac line's committed blob. Leaves compared; top-level timestamp keys reported separately."""
import json, os, sys, collections
S=sys.argv[1]
OUTS=".sorry-db .references-db .audit-db .axiom-discharge-report.json .conditional-form-report.json .exfalso-vacuous-report.json .unused-hypothesis-report.json .conclusion-defeq-report.json .construction-tautology-report.json .degenerate-witness-report.json .dimensional-consistency-report.json .totalised-operator-axiom-report.json .allsets-quantification-report.json .axiom-stratification.json .axiom-dependency-matrix.json .module-import-graph.json .sketch-db.json .statement-validation.json .triage-report.json .mathlib-gaps.json .effort-summary.json data/experiment-benchmark.json".split()
def leaves(o,pre=()):
    if isinstance(o,dict):
        for k,v in o.items(): yield from leaves(v,pre+(str(k),))
    elif isinstance(o,list):
        for i,v in enumerate(o): yield from leaves(v,pre+(str(i),))
    else: yield pre,o
for i,p in enumerate(OUTS,1):
    a=json.load(open(os.path.join(S,".committed",p))); b=json.load(open(os.path.join(S,p)))
    la=dict(leaves(a)); lb=dict(leaves(b))
    ch=[k for k in set(la)|set(lb) if la.get(k,"<absent>")!=lb.get(k,"<absent>")]
    byk=collections.Counter("/".join("[]" if x.isdigit() else x for x in k) for k in ch)
    ts=[k for k in byk if k.split("/")[-1] in ("generated","generated_at","updated","auditDate","generated_utc")]
    rest={k:v for k,v in byk.items() if k not in ts}
    print(f"#{i:02d} {p}: leaves committed {len(la)} regenerated {len(lb)}; differing {len(ch)}; timestamp-only keys {ts}; OTHER differing key paths: {len(rest)}")
    for k,v in sorted(rest.items(),key=lambda kv:-kv[1])[:8]:
        ex=next(x for x in ch if "/".join("[]" if y.isdigit() else y for y in x)==k)
        print(f"      {v:6d} {k[:100]}   e.g. committed={json.dumps(la.get(ex,'<absent>'))[:70]} regenerated={json.dumps(lb.get(ex,'<absent>'))[:70]}")
