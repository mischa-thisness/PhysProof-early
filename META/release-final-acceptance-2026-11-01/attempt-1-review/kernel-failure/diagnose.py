#!/usr/bin/env python3
"""Read-only attempt diagnosis. Writes only sibling review artifacts, create-only."""
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[4]
OUT = Path(__file__).resolve().parent
BUNDLE = Path('/home/mischa/.codex/verification-runs/a45df3cc18b8-2026-11-01-attempt-1/bundle')
REV = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
commands = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(rel):
    path = BUNDLE / rel
    data = path.read_bytes()
    evidence.append({'path': str(path), 'bytes': len(data), 'sha256': sha(data)})
    return data


def fixed(path):
    argv = ['git', 'show', REV + ':' + path]
    r = subprocess.run(argv, cwd=ROOT, capture_output=True, check=True)
    commands.append({'argv': argv, 'exit_code': r.returncode, 'stdout_sha256': sha(r.stdout)})
    return r.stdout


def write(name, obj):
    with (OUT / name).open('x') as f:
        json.dump(obj, f, ensure_ascii=False, indent=2)
        f.write('\n')


evidence = []
top = json.loads(read('receipt.json'))
kernel = json.loads(read('selected-kernels/receipt.json'))
kernel_log = read('selected-kernels.log').decode()
rebuild_bytes = read('selected-kernels/rebuild.log')
rebuild = rebuild_bytes.decode(errors='replace').splitlines()
build_bytes = read('build.log')
build = build_bytes.decode(errors='replace').splitlines()
verifier = fixed('scripts/verify-kernels.py')
wrapper = fixed('scripts/lake-build.sh')
telemetry = fixed('scripts/build-status.py')
assert kernel['runner']['sha256'] == sha(verifier)
assert kernel['source_before']['commit'] == top['commit'] == REV
assert len(kernel['steps']) == 1
step = kernel['steps'][0]
assert step['name'] == 'rebuild' and step['timed_out'] is True and step['exit_code'] == 124
assert sha(rebuild_bytes) == step['log_sha256']
top_build = next(x for x in top['steps'] if x['name'] == 'build')
top_kernel = next(x for x in top['steps'] if x['name'] == 'selected-kernels')
assert top_build['exit_code'] == 0 and top_kernel['exit_code'] == 1
assert top_build['log_sha256'] == sha(build_bytes)
assert top_kernel['log_sha256'] == sha(kernel_log.encode())
assert 'checker_acceptance' not in kernel and 'export' not in kernel

error_lines = [{'line': i, 'text': x} for i, x in enumerate(rebuild, 1) if x.startswith('error:')]
failed_job_lines = [{'line': i, 'text': x} for i, x in enumerate(rebuild, 1)
                    if re.search(r'^[^\w\n]*\[[0-9]+/[0-9]+\] (?:Failed|FAILED)', x)]
progress = [{'line': i, 'text': x} for i, x in enumerate(rebuild, 1) if re.search(r'\[[0-9]+/[0-9]+\]', x)]
completed_scan = [{'line': i, 'text': x} for i, x in enumerate(build, 1)
                  if re.search(r'Built PhysProof\.Foundations\.ItFromBit\.(?:GapCorrectnessStructureScanChecks|GapCorrectnessStructureNative) \(', x)]
paths = ['selected.ndjson', 'export.log', 'paranoid.log', 'default.log']
exists = {name: (BUNDLE / 'selected-kernels' / name).exists() for name in paths}
assert not any(exists.values())

summary = {'kind': 'failed-selected-kernel-attempt-diagnosis', 'source_commit': REV,
           'source_tree': kernel['source_before']['tree'],
           'primary_classification': 'fresh-private-source-rebuild-timeout-before-export-or-checker',
           'checker_rejection_observed': False, 'checker_execution_started': False,
           'checker_acceptance': 'not run; none established',
           'full_build': top_build, 'top_level_selected_kernel_phase': top_kernel,
           'failed_rebuild': step, 'resources': kernel['resources'],
           'kernel_errors': kernel['errors'], 'top_level_errors': top['errors'],
           'manifest_name_count': len(kernel['manifest']['theorems']),
           'manifest_module_count': len(kernel['manifest']['modules']),
           'manifest_sha256': kernel['manifest_sha256'],
           'all_six_required_checker_names': kernel['required_checkers'],
           'initial_commit_bound': kernel['commit_bound'],
           'final_inputs_unchanged_not_established': 'inputs_unchanged' not in kernel,
           'artifact_snapshot_after_rebuild_not_reached': 'artifacts_before' not in kernel,
           'selected_export_and_checker_log_existence': exists,
           'rebuild_log_observations': {'line_count': len(rebuild), 'explicit_error_diagnostics': error_lines,
                                       'failed_job_lines': failed_job_lines, 'last_progress': progress[-8:],
                                       'scanchecks_completion_lines': [x for x in rebuild if 'Built PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks (' in x]},
           'same_attempt_successful_full_build_scan_timings': completed_scan,
           'full_build_elapsed_seconds': (datetime.datetime.fromisoformat(top_build['finished_at']) - datetime.datetime.fromisoformat(top_build['started_at'])).total_seconds(),
           'cost_interpretation': 'The earlier full build succeeded, with ScanChecks recorded at 4262 seconds. The selected verifier deliberately copies source without project/dependency build caches and rebuilds all 18 root import closures at two Lean threads. Its 7200-second per-stage default covers dependency compilation plus project compilation, including costly scan checks. Budget exhaustion is observed; the last active theorem/process at timeout is not established by this log.',
           'secondary_nonfatal_issue': {'classification': 'build telemetry assumes Git metadata absent from private source copy',
                                       'log_lines': [{'line': i, 'text': x} for i, x in enumerate(rebuild[:15], 1)],
                                       'source': [{'path': 'scripts/build-status.py', 'line': 19}, {'path': 'scripts/lake-build.sh', 'line': 92}],
                                       'consequence': 'The wrapper explicitly ignores this telemetry failure with || true and continued thousands of compilation jobs. It is not a checker rejection or the primary phase failure. Private rebuild freshness is governed by verify-kernels receipts, not this missing telemetry record.'},
           'minimum_repair_recommendation': [
               'Preserve attempt 1, its receipt, logs and source snapshot unchanged.',
               'For a new isolated output on exact source a45, provide a larger explicit finite verify-kernels --timeout (for example 21600 seconds after checking the enclosing job budget). The option already exists at source a45; this does not require changing theorem sources, scopes or checker policy.',
               'Ensure the producer/launch record actually passes that timeout through; this attempt invoked verify-kernels without --timeout and therefore used its 7200-second default. The scheduler deadline must cover the whole fresh rebuild and subsequent export/checking phases.',
               'Retain the same 18 theorem roots, all six checker acceptances, sandbox, no-network and fresh project/dependency build policy. A successful ordinary build does not replace that obligation. Do not reuse the partial private build as a claimed new cold replay.',
               'Only after the new rebuild completes can export, all six checker verdicts and final input/source checks establish acceptance; remaining release evidence and review must then be completed against their actual artifacts.',
               'Treat Git-dependent build-status telemetry separately in a bounded future fix: skip optional local telemetry or make its source-only limitation explicit in archive builds. Do not invent a Git identity or weaken verification to silence the traceback.'
           ],
           'limits': ['No Lean command, new verification job, cleanup, process signal or source mutation was performed by this diagnosis.',
                      'No recursive inspection of retained META copies was performed.',
                      'No current proof refutation or checker defect was established; no success or release admission is claimed.',
                      'A larger finite timeout is a resource recommendation, not a guarantee of success or an ETA.'],
           'fixed_source_files': [{'path': p, 'sha256': sha(b)} for p, b in [('scripts/verify-kernels.py', verifier), ('scripts/lake-build.sh', wrapper), ('scripts/build-status.py', telemetry)]],
           'source_references': [{'path': 'scripts/verify-kernels.py', 'start': 210, 'end': 242, 'purpose': 'Fresh private sources without build caches'},
                                 {'path': 'scripts/verify-kernels.py', 'start': 324, 'end': 351, 'purpose': 'Timeout maps to timed_out=true and exit124'},
                                 {'path': 'scripts/verify-kernels.py', 'start': 428, 'end': 451, 'purpose': 'Rebuild must succeed before export and paranoid checker phase'},
                                 {'path': 'scripts/verify-kernels.py', 'start': 493, 'end': 509, 'purpose': 'Existing configurable finite per-stage timeout'}]}
write('diagnostic-report.json', summary)
write('evidence-index.json', {'source_commit': REV, 'evidence': evidence, 'git_commands': commands})
write('readback-receipt.json', {'source_commit': REV, 'diagnostic_report_sha256': sha((OUT / 'diagnostic-report.json').read_bytes()),
                               'evidence_index_sha256': sha((OUT / 'evidence-index.json').read_bytes()),
                               'diagnosis_script_sha256': sha(Path(__file__).read_bytes()),
                               'receipt_and_log_hashes_match': True, 'sole_rebuild_step_timeout_confirmed': True,
                               'no_export_or_checker_step_confirmed': True})
print(json.dumps({'report_sha256': sha((OUT / 'diagnostic-report.json').read_bytes()), 'readback_sha256': sha((OUT / 'readback-receipt.json').read_bytes()),
                  'classification': summary['primary_classification'], 'explicit_errors': len(error_lines), 'failed_jobs': len(failed_job_lines)}, indent=2))
