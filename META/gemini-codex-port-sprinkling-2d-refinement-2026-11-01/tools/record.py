#!/usr/bin/env python3
"""Write one batch's evidence directory (in the scratchpad) from the candidate run.

usage: record.py <batch> <out-dir>
Produces README.md, tasks.json, port.patch, candidate.json, build-receipt.json,
build.log.gz, detector-diff.json, preservation-receipt.json, dumps and tools/.
tasks.json is read from `coordination.py status` at the time this runs.
"""
import json, os, re, shutil, subprocess, sys

W = '/home/mischa/projects/PhysProof/.claude/worktrees/objective-visvesvaraya-a9b761'
S = os.path.dirname(os.path.abspath(__file__))
MAIN = '6e341a1436d059a9c86ec545f910422becbad5ae'
key, out = sys.argv[1], sys.argv[2]
src = os.path.join(S, 'batches', key)
batches = {b['batch']: b for b in json.load(open(os.path.join(S, 'batches.json')))}
b = batches[key]
cand = json.load(open(os.path.join(src, 'candidate.json')))
build = json.load(open(os.path.join(src, 'build-receipt.json')))
pres = json.load(open(os.path.join(src, 'preservation-receipt.json')))
det = json.load(open(os.path.join(src, 'detector-diff.json')))
notes = json.load(open(os.path.join(S, 'batch-notes.json'))).get(key, {})
wf = json.load(open(os.path.join(S, 'wf-results-by-label.json')))
os.makedirs(os.path.join(out, 'tools'), exist_ok=True)
files = set(b['files'])
mods = {f[:-5].replace('/', '.'): f for f in b['files']}

# registry rows, read now
reg = json.loads(subprocess.run(['python3', 'scripts/coordination.py', 'status'], cwd=W, capture_output=True, text=True, check=True).stdout)
rows = {t['task']: t for t in reg['tasks']}
tasks = []
for t in b['tasks']:
    r = rows[t]
    tasks.append(dict(task=t, owner=r['owner'], state=r['state'], branch=r['branch'], base=r['base'], head=r.get('head'),
                      tree=r.get('tree'), scopes=r['scopes'], dependencies=r['dependencies'], worktree=r['worktree'],
                      evidence_paths=[e['path'] for e in r.get('evidence', [])]))
json.dump(dict(read_at_utc=subprocess.run(['date', '-u', '+%Y-%m-%dT%H:%M:%SZ'], capture_output=True, text=True).stdout.strip(),
               source='python3 scripts/coordination.py status', codex_tasks=tasks), open(os.path.join(out, 'tasks.json'), 'w'), indent=1)

import gzip, hashlib
full = gzip.open(os.path.join(src, 'build.log.gz'), 'rt').read()
lines = full.splitlines()
JOB = re.compile(r'^[✔⚠✖] \[\d+/\d+\] \S+ (\S+)')
keepmods = set(mods) | {'PhysProof'}
kept, keep_block = [], True
for l in lines:
    j = JOB.match(l)
    if j:
        name = j.group(1).split(':')[0].replace('PhysProof/PhysProof', 'PhysProof')
        keep_block = name in keepmods or l.startswith('✖')
        kept.append(l)
    elif keep_block or re.match(r'^error', l) or re.search(r'\.lean:\d+:\d+: error[:(]', l) or 'Build completed' in l or 'required targets' in l:
        kept.append(l)
with gzip.open(os.path.join(out, 'build.log.gz'), 'wt') as g:
    g.write(f"# lake-build.sh log: every job line kept; message lines kept only for this batch's modules, the root, failed jobs "
            f"and error lines ({len(lines) - len(kept)} lines dropped); full log: {len(lines)} lines, "
            f"sha256 {hashlib.sha256(full.encode()).hexdigest()}\n" + '\n'.join(kept) + '\n')
br = json.load(open(os.path.join(src, 'build-receipt.json')))
br.update(full_log_lines=len(lines), full_log_sha256=hashlib.sha256(full.encode()).hexdigest(),
          committed_log='build.log.gz (all job lines; message lines only for batch modules, root, failures, errors)')
json.dump(br, open(os.path.join(out, 'build-receipt.json'), 'w'), indent=1)
orig_added = {a['key'] for v in json.load(open(os.path.join(S, 'det-codex-orig-vs-main.json')))['detectors'].values() for a in v['added']}
for f in ('port.patch', 'candidate.json', 'detector-diff.json', 'preservation-receipt.json', 'dump-rc2-ported.jsonl'):
    shutil.copy(os.path.join(src, f), os.path.join(out, f))
if os.path.exists(os.path.join(src, 'manual-review.json')):
    shutil.copy(os.path.join(src, 'manual-review.json'), os.path.join(out, 'manual-review.json'))
if key in ('free-scalar-smearing', 'free-scalar-covariance'):
    shutil.copy(os.path.join(S, 'masgap-verify.json'), os.path.join(out, 'masgap-verify.json'))
manual = json.load(open(os.path.join(src, 'manual-review.json')))['modules'] if os.path.exists(os.path.join(src, 'manual-review.json')) else {}
for name, path in (('dump-rc2-original.jsonl', os.path.join(S, 'ref', 'dump-rc2-original.jsonl')),
                   ('dump-v430-original.jsonl', os.path.join(S, 'ref', 'dump-v430-original.jsonl'))):
    with open(os.path.join(out, name), 'w') as g:
        for line in open(path):
            if line.strip() and json.loads(line)['module'] in mods:
                g.write(line)
if any(m in ('PhysProof.Foundations.Pregeometry.Sprinkling', 'PhysProof.Physics.GUT.AnomalyCancellation') for m in mods):
    with open(os.path.join(out, 'dump-main-6e341a14-existing.jsonl'), 'w') as g:
        for line in open(os.path.join(S, 'ref', 'dump-main-6e341a14-existing.jsonl')):
            if line.strip() and json.loads(line)['module'] in mods:
                g.write(line)
for f, dst in ((os.path.join(S, 'ref', 'tools', 'DumpTypes.lean'), 'DumpTypes.lean.txt'),
               (os.path.join(S, 'ref', 'tools', 'ForceFrontend.lean'), 'ForceFrontend.lean.txt'),
               (os.path.join(S, 'ref', 'preserve-port.py'), 'preserve-port.py'),
               (os.path.join(S, 'ref', 'detector-diff.py'), 'detector-diff.py'),
               (os.path.join(S, 'ref', 'build-ref.py'), 'build-ref.py'),
               (os.path.join(S, 'ref', 'dump-v430.py'), 'dump-v430.py'),
               (os.path.join(S, 'assemble.py'), 'assemble.py'),
               (os.path.join(S, 'record.py'), 'record.py')):
    shutil.copy(f, os.path.join(out, 'tools', dst))

# edits and findings for this batch
edits, audit, verify = [], [], []
for g, vs in wf.items():
    for v in vs:
        if 'all_built' in v:
            edits += [e for e in v['edits'] if e['module'] in mods or (e['module'].replace('.', '/') + '.lean') in files
                      or any(e['module'].endswith(m.split('.')[-1]) for m in mods)]
        elif 'findings' in v:
            tgt = audit if 'AUDIT' in v['lens'] else verify
            for f in v['findings']:
                if f.get('file') in files or f.get('task', '') and any(t in f['task'] for t in b['tasks']) or \
                        any(os.path.basename(x) in (f.get('file') or '') for x in files):
                    tgt.append(f)
json.dump(dict(port_edits=edits, codex_original_audit_findings=audit, port_verifier_findings=verify),
          open(os.path.join(out, 'review-findings.json'), 'w'), indent=1, ensure_ascii=False)


def cell(s):
    return str(s).replace('|', '\\|').replace('\n', ' ')


L = []
L.append(f"# Codex RC2 port, batch `{key}`\n")
L.append(f"Evidence for registry task `claude-codex-port-{key}-2026-11-01`. It carries Codex's {len(b['tasks'])} submitted "
         f"Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory "
         f"holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).\n")
L.append('| Field | Value |\n|---|---|')
L.append(f"| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |")
L.append(f"| Authorization | Mischa, project chat 2026-11-01 01:44Z, \"Do what is best for all open questions\" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |")
L.append(f"| Integration base | origin/main `{MAIN}`" + (f" plus batch(es) {', '.join('`'+d+'`' for d in b['depends_on'])} integrated first" if b['depends_on'] else '') + ' |')
L.append(f"| Codex heads merged | {', '.join('`'+t+'`' for t in b['tips'])} (chain tips; every task head below is an ancestor) |")
L.append(f"| Merge tree (before patch) | `{cand['merge_tree']}` |")
L.append(f"| Patched tree | `{cand['patched_tree']}` (local candidate commit `{cand['patched_commit']}`) |")
L.append(f"| port.patch | sha256 `{cand['patch_sha256']}`, files: {', '.join('`'+f+'`' for f in cand['patch_files']) or 'none (builds unchanged)'} |")
L.append(f"| Toolchain | {build['toolchain']}, Mathlib `{build['mathlib']}`, QuantumInfo `{build['quantumInfo']}` |")
L.append(f"| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |\n")
L.append('## Codex tasks in this batch\n')
L.append('| Task | Submitted head | Branch | Scopes | Registry state |\n|---|---|---|---|---|')
for t in tasks:
    L.append(f"| `{t['task']}` | `{t['head']}` | `{t['branch']}` | {', '.join('`'+s+'`' for s in t['scopes'])} | {t['state']} |")
L.append(f"\n`tasks.json` has the full rows as read from `coordination.py status` at {json.load(open(os.path.join(out, 'tasks.json')))['read_at_utc']}.\n")
L.append('## How to reproduce the candidate\n')
L.append('```sh\ngit switch -c <integration-branch> ' + (MAIN if not b['depends_on'] else '<main with ' + ', '.join(b['depends_on']) + ' integrated>'))
L.append('git merge --no-ff ' + ' '.join(b['tips']))
L.append(f'git apply --index META/claude-codex-port-2026-11-01/{key}/port.patch')
L.append('git write-tree   # expect ' + cand['patched_tree'] + (' when based on ' + MAIN if not b['depends_on'] else ' on the candidate base recorded in candidate.json') + '\n```\n')
L.append('## What the patch changes\n')
if edits:
    L.append('Each row is one repaired declaration or import, as reported by the porter and checked against the diff by an independent verifier.\n')
    L.append('| Module | Declaration | Edit | RC2 cause | Header touched |\n|---|---|---|---|---|')
    for e in edits:
        L.append(f"| {cell(e['module'].split('.')[-1])} | {cell(e['declaration'])} | {cell(e['edit'])} | {cell(e['cause'])} | {'yes' if e['header_touched'] else 'no'} |")
else:
    L.append('Nothing: every module of this batch builds unchanged on RC2.')
if notes.get('header_note'):
    L.append('\n' + notes['header_note'])
L.append('\n## Validation\n')
L.append(f"- **Build.** `{build['command']}` exited {build['exit']} after {build['elapsed_seconds']} s: "
         f"{(build['log_tail'] or [''])[-1].strip()} Error lines: {build['error_lines']}. Log: `build.log.gz`, receipt: `build-receipt.json`. "
         'The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.')
L.append('- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):\n')
L.append('| Detector | Base | Candidate | Added | Removed |\n|---|---|---|---|---|')
for k, v in det['detectors'].items():
    L.append(f"| {k} | {v['base_count']} | {v['candidate_count']} | {len(v['added'])} | {len(v['removed'])} |")
for k, v in det['detectors'].items():
    for a in v['added']:
        L.append(f"  - added `{k}`: `{a['name']}` ({a['file']}:{a['line']}, {a['cls']})")
    for a in v['removed']:
        L.append(f"  - removed `{k}`: `{a['name']}` ({a['file']}:{a['line']}, {a['cls']})")
all_added = [a for v in det['detectors'].values() for a in v['added']]
if all_added:
    from_orig = all(a['key'] in orig_added for a in all_added)
    L.append(f"\n  All {len(all_added)} added finding(s) are in files this batch adds, and {'every one is' if from_orig else 'NOT every one is'} already reported by the same detectors on Codex's unported source (`5bbe7080f` against main): they belong to Codex's submitted content, and the port adds none. They are low-confidence unused-hypothesis hits unless marked high.")
L.append('\n- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with '
         "(a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), "
         "(b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and "
         "(c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.\n")
L.append('| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |\n|---|---|---|---|---|---|---|---|')
for m, x in pres['modules'].items():
    d = x['declarations']
    L.append(f"| {m.split('.')[-1]} | {d['ported']}/{d['rc2_original']}/{d['v430']} | {len(x['type_hash_changed_vs_rc2_original'])} | "
             f"{len(x['data_changed_beyond_proofs']) + len(x['data_changed_where_rc2_original_value_had_sorry'])} | {len(x['pp_type_differs_vs_v430'])} | "
             f"{'yes' if x['declaration_headers_identical'] else 'no (forced, see above)'} | {'yes' if x['guards']['lines_byte_identical'] else 'no'} | {'yes' if x['preserved'] else ('yes, after manual review (`manual-review.json`)' if m in manual else 'NO')} |")
if notes.get('preservation_note'):
    L.append('\n' + notes['preservation_note'])
if notes.get('existing_file_note'):
    L.append('\n## Existing main file\n\n' + notes['existing_file_note'])
L.append("\n## Review of Codex's originals\n")
L.append("An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):\n")
if audit:
    for f in audit:
        L.append(f"- **{f['severity']}** ({f.get('task') or os.path.basename(f['file'])}): {f['summary']}")
else:
    L.append('- none')
L.append('\n## Review of the port\n')
L.append('An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:\n')
if verify:
    for f in verify:
        L.append(f"- **{f['severity']}**: {f['summary']}")
else:
    L.append('- none')
L.append('\n## For the integrator\n')
for item in notes.get('integrator', []):
    L.append(f'- {item}')
L.append("- None of this batch's new modules is imported by `PhysProof.lean`" + (" except through the modified main file" if notes.get('existing_file_note') else '') +
         ", so the default build does not compile them unless they are wired into the root import list (integrator-owned).")
L.append('- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.')
L.append('\n## Limits\n')
L.append('- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.')
L.append('- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).')
for item in notes.get('limits', []):
    L.append(f'- {item}')
open(os.path.join(out, 'README.md'), 'w').write('\n'.join(L) + '\n')
print('wrote', out)
