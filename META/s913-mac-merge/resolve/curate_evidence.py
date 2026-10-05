#!/usr/bin/env python3
"""List the evidence files of META/s913-mac-merge/ worth committing with the
merge (reports, final artifacts, compiled probes and their outputs, check
outputs, scripts), leaving out scratch trees, verbatim copies of repository
files, large dumps and symlinks.  Prints paths relative to the worktree root,
one per line, to stdout; a summary to stderr.  It adds nothing to git."""
import os, pathlib, sys

WT = pathlib.Path('/home/mischa/projects/.physproof-merge-s913')
ROOT = WT / 'META/s913-mac-merge'
SKIP_DIRS = {'tree', 'buildcopy', 'src', 'raw', 'scratch', 'sim', 'node_modules', 'union', 'theirs', 'ours',
             'codex', 'patched', 'policyA-sim', 'policyB-sim', 'export', 'dist', '.wrangler', '__pycache__',
             'backup', 'files', 'work', 'tmp', 'out', 'dryrun', 'dry-run', 'stage', 'staging',
             'sig', 'v', 'live', 'controls-src', 'fakebin', 'shots', 'shim', 'codex-patched', 'codex-check',
             'sandbox-merged', 'sandbox', 'journal-quality'}
KEEP_EXT = {'.md', '.txt', '.tsv', '.csv', '.json', '.py', '.sh', '.lean', '.out', '.patch', '.diff', '.log', '.mjs', '.js'}
MAX_BYTES = 100_000
ALWAYS = {'MERGE-RECORD.md', 'decl_map.py', 'decl-map.json'}
kept, skipped_big, skipped_dir, skipped_ext, total = [], [], 0, 0, 0
for dirpath, dirnames, filenames in os.walk(ROOT, followlinks=False):
    d = pathlib.Path(dirpath)
    for n in list(dirnames):
        if (n in SKIP_DIRS or n.startswith(('tree', 'scratch', 'dryrun', 'firstrun', 'apply-run', 'sandbox', 'records.pre'))
                or n in ('parser-out', 'enum') or (d / n).is_symlink()):
            dirnames.remove(n); skipped_dir += 1
    for n in filenames:
        f = d / n
        if f.is_symlink():
            continue
        total += 1
        rel = f.relative_to(WT)
        if n in ('build-1.log', 'build-2.log', 'build-3.log'):
            continue  # multi-megabyte build logs: the summary lines are quoted in MERGE-RECORD.md
        if n.endswith('.bak') or '.bak' in n or n.endswith('.run1-partial'):
            continue
        if f.suffix not in KEEP_EXT and n not in ALWAYS:
            skipped_ext += 1; continue
        size = f.stat().st_size
        if size > MAX_BYTES and n not in ALWAYS and not n.startswith('ALL-RESULTS'):
            skipped_big.append((size, str(rel))); continue
        kept.append((size, str(rel)))
for size, rel in sorted(kept, key=lambda x: x[1]):
    print(rel)
print(f'files seen {total}; kept {len(kept)} ({sum(s for s, _ in kept) / 1e6:.1f} MB); '
      f'skipped: {skipped_dir} directories, {skipped_ext} by extension, {len(skipped_big)} over {MAX_BYTES} bytes',
      file=sys.stderr)
for size, rel in sorted(skipped_big, reverse=True)[:12]:
    print(f'  big: {size / 1e6:.1f} MB {rel}', file=sys.stderr)
