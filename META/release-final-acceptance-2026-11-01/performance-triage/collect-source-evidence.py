#!/usr/bin/env python3
"""Read fixed source and an existing completed build receipt; never run Lean."""
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
REV = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
BASE = '52e2b95502ea4ed8d87783169da5fb2cf707469a'
MODULE = 'PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean'
HIST = Path('/home/mischa/.codex/worktrees/rc2-adversarial-audit-2026-10-31/PhysProof/META/codex-rc2-audit-2026-10-31/statements')
commands = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def fixed(rev, path):
    argv = ['git', 'show', rev + ':' + path]
    r = subprocess.run(argv, cwd=ROOT, capture_output=True, check=True)
    commands.append({'argv': argv, 'exit_code': r.returncode, 'stdout_sha256': sha(r.stdout)})
    return r.stdout


ns = {'__name__': 'read_only_comment_helper'}
exec(compile(fixed(REV, 'scripts/_lean_comments.py'), 'fixed-comment-helper', 'exec'), ns)
strip = ns['strip_comments_and_strings']
source = fixed(REV, MODULE)
old = fixed(BASE, MODULE)
clean = strip(source.decode())
native_lines = [i for i, line in enumerate(clean.splitlines(), 1) if re.search(r'\bnative_decide\b', line)]
paths = [MODULE,
         'PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean',
         'PhysProof/Foundations/ItFromBit/GapDetector.lean',
         'PhysProof/Foundations/ItFromBit/Brainfuck.lean',
         'PhysProof/Foundations/ItFromBit/Interpreter.lean']
source_rows = []
for path in paths:
    b = source if path == MODULE else fixed(REV, path)
    imports = [line.strip() for line in strip(b.decode()).splitlines() if re.match(r'^\s*import ', line)]
    source_rows.append({'path': path, 'source_commit': REV, 'sha256': sha(b), 'direct_import_lines': imports})

command_path = HIST / 'baseline-project-cold-full-build.command.json'
receipt_path = HIST / 'baseline-project-cold-receipt.json'
log_path = HIST / 'baseline-project-cold-full-build.log'
command_bytes, receipt_bytes, log_bytes = [p.read_bytes() for p in [command_path, receipt_path, log_path]]
command = json.loads(command_bytes)
receipt = json.loads(receipt_bytes)
timing_lines = [x for x in log_bytes.decode().splitlines()
                if 'Built PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks (' in x]
assert len(timing_lines) == 1
duration_match = re.search(r'\((\d+)s\)', timing_lines[0])
assert duration_match
assert command['exit_code'] == receipt['exit_code'] == 0
assert command['log_sha256'] == sha(log_bytes)
assert receipt['source_commit'] == BASE
assert receipt['source_inputs_unchanged'] and receipt['source_matches_commit']
history = {'source_commit': BASE, 'module_source_equal_current': source == old,
           'module_source_sha256': sha(old), 'toolchain': fixed(BASE, 'lean-toolchain').decode().strip(),
           'build_exit_code': command['exit_code'], 'full_build_started_at': command['started_at'],
           'full_build_finished_at': command['finished_at'], 'module_build_line': timing_lines[0],
           'module_duration_seconds': int(duration_match[1]),
           'full_build_duration_seconds': (datetime.datetime.fromisoformat(command['finished_at']) - datetime.datetime.fromisoformat(command['started_at'])).total_seconds(),
           'receipts': [{'path': str(p), 'sha256': sha(b)} for p, b in [(command_path, command_bytes), (receipt_path, receipt_bytes), (log_path, log_bytes)]],
           'timing_limit': 'Completed older compiler run, not a prediction, bound, or current RC2 acceptance receipt.'}
result = {'kind': 'source-only-performance-triage', 'source_commit': REV,
          'current_toolchain': fixed(REV, 'lean-toolchain').decode().strip(),
          'sources': source_rows, 'native_decide_executable_site_count': len(native_lines),
          'native_decide_source_lines': native_lines,
          'workload': {'each_four_case_scan_family_runs_if_checks_succeed': 4 * 2 * 31 * 256,
                       'scan_body_fuel_upper_bound_per_run': 600,
                       'four_wide_tape_checks_requested_tape_reads_if_checks_succeed': 4 * 2 * 31 * 256 * (600 + 593),
                       'phases14_full_tape_requested_tape_reads_if_checks_succeed': 256 * (21002 + 21001),
                       'phases14_interpreter_fuel_upper_bound_per_input': 21000},
          'workload_limit': 'Static loop bounds, conditional on successful checks; not measured executed instruction counts or a profile. Fuel is an upper bound and early halt/short-circuit behavior exists.',
          'likely_cost_mechanism': 'BFState.tape is Int -> UInt8 and BFState.write creates a function falling back to the previous tape. Looking up far untouched cells can traverse a chain of past writes; the wide/full tape loops multiply those reads. This is a source-supported explanation, not identification of the current program counter.',
          'source_refs': [{'path': MODULE, 'start': 272, 'end': 301, 'purpose': 'Four wide-tape native checks'},
                          {'path': MODULE, 'start': 780, 'end': 800, 'purpose': 'Full tape enumeration after phases 1-4'},
                          {'path': 'PhysProof/Foundations/ItFromBit/Brainfuck.lean', 'start': 257, 'end': 276, 'purpose': 'Function-valued tape and nested write fallback'},
                          {'path': 'PhysProof/Foundations/ItFromBit/Interpreter.lean', 'start': 137, 'end': 175, 'purpose': 'Small-step execution and fuel-bounded run'}],
          'historical_comparator': history,
          'live_observation_source': 'Parent supplied PID 2818456, about 36 minutes CPU-active, about one CPU and 1.7 GiB RSS, 20360/20519 jobs and no error lines. This child did not inspect or signal the live process or access the anonymous-clone attempt.',
          'recommendation': 'Preserve the running exact-source attempt and existing guard. Continue lightweight observation; CPU activity with no errors at 36 minutes is consistent with this workload and shorter than the retained 4729-second successful comparator. Do not restart, edit source, substitute caches or convert proof tactics mid-attempt. Reassess on a concrete error, resource failure or the guard deadline, preserving the attempt if it fails. No reliable remaining-time estimate is available.',
          'execution_performed_by_this_review': False, 'profiling_performed': False,
          'current_build_success_claimed': False, 'selected_kernel_acceptance_claimed': False,
          'commands': commands}
with (OUT / 'source-performance-report.json').open('x') as f:
    json.dump(result, f, ensure_ascii=False, indent=2)
    f.write('\n')
receipt = {'script_sha256': sha(Path(__file__).read_bytes()),
           'report_sha256': sha((OUT / 'source-performance-report.json').read_bytes()),
           'source_commit': REV, 'readback_passed': True}
with (OUT / 'receipt.json').open('x') as f:
    json.dump(receipt, f, indent=2)
    f.write('\n')
print(json.dumps({'module_duration_seconds': history['module_duration_seconds'], 'older_module_source_identical': history['module_source_equal_current'], 'prior_toolchain': history['toolchain'], 'current_toolchain': result['current_toolchain'], 'native_sites': len(native_lines), **receipt}, indent=2))
