#!/usr/bin/env python3
"""Build receipt for E8 batch 3: parses the wrapper build logs and writes build-receipt.json plus filtered copies of the logs.

usage: build_receipt.py <worktree> <source-commit> <compile-log> <compile-start> <compile-end> <compile-exit>
                        <replay-log> <replay-start> <replay-end> <replay-exit> <replay-wall-s>
The compile run built the eight owned modules from source; the replay run is the same target re-run with the command
recorded, after the source commit, and replays every module from Lake's trace-checked cache.
Committed logs keep PhysProof progress lines, result and error lines, and the full message blocks of the E8 component's
modules (verbatim); they drop trace: lines, other packages' progress lines and other PhysProof modules' messages.
"""
import hashlib, json, os, re, subprocess, sys
(W, SRC, CLOG, CST, CEN, CEX, RLOG, RST, REN, REX, RWALL) = sys.argv[1:12]
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..')
MODS = ['E8GeckCompactComplexification', 'E8GeckCompactSimplicity', 'E8GeckCompactAutomorphism', 'E8GeckCompactDerivation',
        'E8GeckCompactExponential', 'E8GeckCompactLocalSlice', 'E8GeckCompactGroupSimplicity', 'E8GeckCompactSimple']
REL = lambda m: f'PhysProof/Algebra/LieGroup/{m}.lean'
STD = {'propext', 'Classical.choice', 'Quot.sound'}
sha = lambda b: hashlib.sha256(b).hexdigest()
git = lambda *a: subprocess.run(['git', '-C', W, *a], capture_output=True, text=True, check=True).stdout
PROG = re.compile(r'^\S+ \[\d+/\d+\] (Replayed|Built|Ran|Fetched|Checked|Compiled|Building|Running) (\S+)')
MSG = re.compile(r'^(warning|info|error): (\S+?\.lean)(?::\d+:\d+)?: ')
E8 = ('PhysProof/Algebra/LieGroup/E8', 'PhysProof/Algebra/LieGroup/PositiveAdjointMatrixLieAlgebra')
def filtered(lines):
    # Keep: PhysProof progress lines, result/error lines, and every message block (with its continuation lines) whose file is
    # one of the E8 component's modules. Drop: trace: lines, other packages' progress, other PhysProof modules' messages.
    out, keep_block = [], False
    for l in lines:
        if l.startswith('trace:'): keep_block = False; continue
        m = PROG.match(l)
        if m: keep_block = False; (out.append(l) if m.group(2).startswith('PhysProof') else None); continue
        mm = MSG.match(l)
        if mm: keep_block = mm.group(2).startswith(E8) or mm.group(1) == 'error'
        elif l.startswith(('Build completed', 'error', '✖')) or 'build failed' in l: keep_block = False; out.append(l); continue
        if keep_block: out.append(l)
    return out
def parse(path):
    raw = open(path, 'rb').read(); txt = raw.decode('utf-8', 'replace'); lines = txt.split('\n')
    res = [l for l in lines if l.startswith('Build completed') or l.startswith('error: build failed') or 'build failed' in l]
    errs = [l for l in lines if re.match(r'^(error:|✖)', l)]
    owned = {}
    for m in MODS:
        mm = [l for l in lines if re.search(r'\] (Built|Replayed) PhysProof\.Algebra\.LieGroup\.' + m + r'(\s|$)', l)]
        owned[m] = mm[0].split('] ', 1)[1] if mm else None
    # #print axioms messages of the owned modules; Lean wraps long axiom lists over several lines
    axioms, i = [], 0
    while i < len(lines):
        l = lines[i]; m = re.match(r"^info: (PhysProof/Algebra/LieGroup/(E8GeckCompact\w+)\.lean):(\d+):\d+: '([^']+)' (depends on axioms: \[(.*)|does not depend on any axioms)", l)
        if m and m.group(2) in MODS:
            if m.group(5).startswith('depends'):
                buf = m.group(6)
                while ']' not in buf and i + 1 < len(lines): i += 1; buf += ' ' + lines[i].strip()
                ax = [a.strip() for a in buf.split(']')[0].split(',') if a.strip()]
            else: ax = []
            axioms.append({'module': m.group(2), 'line': int(m.group(3)), 'decl': m.group(4), 'axioms': ax})
        i += 1
    warn = {}
    for l in lines:
        m = re.match(r'^warning: PhysProof/Algebra/LieGroup/(E8GeckCompact\w+)\.lean(?::\d+:\d+)?: (.*)', l)
        if m and m.group(1) in MODS:
            msg = m.group(2)
            cat = ('deprecated: ' + re.sub(r'`([^`]+)` has been deprecated.*', r'\1', msg)) if 'has been deprecated' in msg else \
                  'module-system import notice' if 'designed for use with the module system' in msg else \
                  'linter suggestion (Try this)' if msg.startswith('Try this') else \
                  'header linter (copyright)' if msg.startswith('* `-/`') else msg[:80]
            warn.setdefault(m.group(1), {}); warn[m.group(1)][cat] = warn[m.group(1)].get(cat, 0) + 1
    admission_warnings = [l for l in lines if re.match(r'^warning: PhysProof/Algebra/LieGroup/E8GeckCompact\w+\.lean', l)
                          and ('declaration uses' in l or "using 'exit'" in l)]
    kept = filtered(lines)
    return dict(full_log_sha256=sha(raw), full_log_lines=len(txt.splitlines()), result_lines=res, errors=len(errs), error_lines=errs[:20],
                owned_module_progress=owned, print_axioms=axioms, owned_module_warnings=warn,
                admission_warnings=admission_warnings), '\n'.join(kept)
C, ctext = parse(CLOG); R, rtext = parse(RLOG)
open(os.path.join(OUT, 'build.log'), 'w').write(ctext); open(os.path.join(OUT, 'build-replay.log'), 'w').write(rtext)
C['committed_log'] = 'build.log'; C['committed_log_sha256'] = sha(ctext.encode())
R['committed_log'] = 'build-replay.log'; R['committed_log_sha256'] = sha(rtext.encode())
src = {REL(m): sha(open(os.path.join(W, REL(m)), 'rb').read()) for m in MODS}
at_commit = {REL(m): sha(subprocess.run(['git', '-C', W, 'show', f'{SRC}:{REL(m)}'], capture_output=True, check=True).stdout) for m in MODS}
def strip(t):
    out, i, depth, n = [], 0, 0, len(t)
    while i < n:
        if t.startswith('/-', i): depth += 1; i += 2; continue
        if depth and t.startswith('-/', i): depth -= 1; i += 2; continue
        if depth: out.append('\n' if t[i] == '\n' else ''); i += 1; continue
        if t.startswith('--', i): j = t.find('\n', i); i = n if j < 0 else j; continue
        out.append(t[i]); i += 1
    return ''.join(out)
src_print_axioms = {m: len(re.findall(r'^\s*#print\s+axioms\s+\S+', strip(open(os.path.join(W, REL(m))).read()), re.M)) for m in MODS}
guards = {REL(m): len(re.findall(r'^\s*assert_pure_kernel\s+\S+', strip(open(os.path.join(W, REL(m))).read()), re.M)) for m in MODS}
manifest = json.loads(git('show', f'{SRC}:lake-manifest.json'))
ax_bad = [a for a in C['print_axioms'] if not set(a['axioms']) <= STD]
rep = dict(
    schema=1, task='claude-e8-rc2-batch3-2026-10-30', agent='Claude Code worker (Opus 5.5)',
    investigation_id='claude-e8-rc2-batch3-2026-10-30', session_id=None, branch='claude/e8-rc2-batch3-2026-10-30',
    base='1ad5c77920b4a517bb95e94da48ddc45b6dca60f', candidate='1f5cd4b37190a7696ff7f14e2a3adc7d012343c5',
    dependency='claude-e8-rc2-batch2-2026-10-30', source_commit=SRC,
    built_tree='working-tree bytes of the eight owned files equal source_commit (sha256 below): the compile run built them before the commit; the replay ran after it',
    owned_source_sha256=src, owned_source_matches_source_commit=(src == at_commit),
    toolchain=git('show', f'{SRC}:lean-toolchain').strip() + ' (b35cb10cf2ced51a2fd1880cfdbf75c71ab7a35a)',
    packages_at_build={p['name']: p['rev'] for p in sorted(manifest['packages'], key=lambda p: p['name'])},
    packages_note='revisions from lake-manifest.json at source_commit; .lake/packages is the reflink copy of the Codex RC2-prep packages used for batches 1 and 2 (not re-queried with git: no git is run inside .lake clones)',
    lake_seed='same checkout as batches 1 and 2; .lake/build carried batch-1 and batch-2 outputs',
    raw_logs=dict(compile_run=CLOG, replay_run=RLOG,
                  note='raw full logs are retained outside the repository (scratch); their SHA-256 is recorded per run'),
    wrapper_sidecars_of_compile_run=dict(path='<worktree>/.last-build-output (+ .target, .exit), written by scripts/lake-build.sh',
                  target=open(os.path.join(W, '.last-build-output.target')).read().strip() if os.path.exists(os.path.join(W, '.last-build-output.target')) else None,
                  exit=open(os.path.join(W, '.last-build-output.exit')).read().strip() if os.path.exists(os.path.join(W, '.last-build-output.exit')) else None,
                  log_sha256=sha(open(os.path.join(W, '.last-build-output'), 'rb').read()) if os.path.exists(os.path.join(W, '.last-build-output')) else None),
    compile_run=dict(command='not recorded by the attempt that ran it (worker turn 2026-10-31T00:31Z), nor its environment; its log builds to PhysProof.Algebra.LieGroup.E8GeckCompactSimple with the same job count as the recorded replay. The worktree has no .env, so scripts/lake-build.sh could not emit to the dashboard either way',
                     started_utc=CST, finished_utc=CEN, exit_code=int(CEX), **C),
    replay_run=dict(command='LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckCompactSimple',
                    environment=dict(LAKE_NO_EMIT='1', PHYSPROOF_AGENT='Claude Code worker (Opus 5.5)', PHYSPROOF_INVESTIGATION_ID='claude-e8-rc2-batch3-2026-10-30', PHYSPROOF_SESSION_ID='unset'),
                    started_utc=RST, finished_utc=REN, wall_s=float(RWALL), exit_code=int(REX), **R),
    assert_pure_kernel_guards=dict(per_file=guards, total=sum(guards.values()),
                                   note='assert_pure_kernel throws an elaboration error on any axiom beyond propext, Classical.choice, Quot.sound (PhysProof/Util/AssertPureKernel.lean:60-76); 0 build errors means every guard passed'),
    print_axioms_summary=dict(count=len(C['print_axioms']), source_print_axioms_commands=src_print_axioms,
                              count_matches_source=len(C['print_axioms']) == sum(src_print_axioms.values()),
                              only_standard_three=not ax_bad, offenders=ax_bad),
)
rep['ok'] = (rep['print_axioms_summary']['count_matches_source'] and not C['admission_warnings'] and not R['admission_warnings']
             and rep['owned_source_matches_source_commit'] and rep['compile_run']['exit_code'] == 0 and rep['replay_run']['exit_code'] == 0
             and C['errors'] == 0 and R['errors'] == 0 and all(C['owned_module_progress'].values()) and not ax_bad
             and all('Built' in v for v in C['owned_module_progress'].values()) and all('Replayed' in v for v in R['owned_module_progress'].values()))
json.dump(rep, open(os.path.join(OUT, 'build-receipt.json'), 'w'), indent=1, ensure_ascii=False)
print(json.dumps(dict(ok=rep['ok'], guards=rep['assert_pure_kernel_guards']['total'], print_axioms=rep['print_axioms_summary'],
                      compile=dict(result=C['result_lines'], errors=C['errors'], owned=C['owned_module_progress']),
                      replay=dict(result=R['result_lines'], errors=R['errors'])), indent=1, ensure_ascii=False))
