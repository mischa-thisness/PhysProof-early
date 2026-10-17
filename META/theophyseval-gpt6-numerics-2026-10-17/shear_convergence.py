#!/usr/bin/env python3
"""Larger, independent algorithm/horizon comparisons; not the benchmark output."""
import json
from pathlib import Path
from numerics import shear_event, shear_renewal

runs=[]
for fun,cycles,first,seed in [(shear_event,1000,801,777001),(shear_renewal,1000,801,888001),(shear_renewal,2000,1601,999001)]:
    r=fun(seed,nreal=5000,ncycles=cycles,first_average=first)
    runs.append(r)
    print(r['algorithm'],cycles,r['mean_E'],r['mean_E0'],r['standard_error_between_realizations'],flush=True)
Path(__file__).with_name('shear-convergence-results.json').write_text(json.dumps({'author':'Codex / GPT-6-Astra','purpose':'Independent algorithm and horizon comparison; additional runs do not replace the prescribed 100-realization output','runs':runs},indent=2)+'\n')
