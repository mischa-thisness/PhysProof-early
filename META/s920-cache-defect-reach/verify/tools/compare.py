#!/usr/bin/env python3
"""Compare the VERIFY census (out/full/v1-discrepancies.tsv) with the measured census
(full/census-discrepancies.tsv). Probe-local constants (module META.*) are excluded on both
sides, since each probe file defines its own."""
import sys
base = sys.argv[1]

def load(path, name_col, mod_col, miss_col, extra_col, cached_col, truth_col):
    out = {}
    with open(path) as f:
        next(f)
        for line in f:
            r = line.rstrip('\n').split('\t')
            if len(r) <= truth_col:
                continue
            if r[mod_col].startswith('META'):
                continue
            s = lambda x: frozenset(a for a in x.split(',') if a)
            out[r[name_col]] = dict(miss=s(r[miss_col]), extra=s(r[extra_col]),
                                    cached=s(r[cached_col]), truth=s(r[truth_col]), mod=r[mod_col])
    return out

theirs = load(base + '/full/census-discrepancies.tsv', 0, 2, 5, 6, 7, 8)
mine = load(base + '/verify/out/full/v1-discrepancies.tsv', 0, 2, 4, 5, 6, 7)
print('measured discrepancy rows (non-META):', len(theirs))
print('verify discrepancy rows (non-META):  ', len(mine))
only_t = sorted(set(theirs) - set(mine))
only_m = sorted(set(mine) - set(theirs))
print('in measured only:', len(only_t), only_t[:10])
print('in verify only:  ', len(only_m), only_m[:10])
diff_miss = [n for n in set(theirs) & set(mine) if theirs[n]['miss'] != mine[n]['miss']]
diff_truth = [n for n in set(theirs) & set(mine) if theirs[n]['truth'] != mine[n]['truth']]
diff_cached = [n for n in set(theirs) & set(mine) if theirs[n]['cached'] != mine[n]['cached']]
print('same name, different missing set:', len(diff_miss), diff_miss[:10])
print('same name, different truth set:  ', len(diff_truth), diff_truth[:10])
print('same name, different cached set: ', len(diff_cached), diff_cached[:10])
k3 = {'propext', 'Classical.choice', 'Quot.sound'}
nonk3 = [n for n, v in mine.items() if v['miss'] - k3]
print('verify rows missing a non-kernel-3 axiom:', len(nonk3), nonk3[:10])
extra = [n for n, v in mine.items() if v['extra']]
print('verify rows with cached ⊄ truth:', len(extra), extra[:10])
phys = sorted(n for n, v in mine.items() if v['mod'].startswith('PhysProof'))
print('verify PhysProof rows:', len(phys))
for n in phys:
    print('  ', n, '| missing', ','.join(sorted(mine[n]['miss'])))
