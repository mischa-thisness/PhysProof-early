"""Read-only historical/current-input comparison in temporary fixture roots.

This does not rerun a session or modify a historical audit. Baseline runtime
bytes and activity come from the fixed release; fixed changes the classifier
and the strict audit's unavailable-error reporting.
"""
from pathlib import Path
import datetime
import gzip
import hashlib
import json
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
BASE = '5e0ee4a493d0442c54e725e0ce25963dbad2839f'
FILES = ['scripts/_sorry_classify.py', 'scripts/_statement_repairs.py',
         'scripts/effort-rot.py', 'scripts/effort-session-audit.py',
         'scripts/attempt-log.py', 'scripts/_persistence_score.py',
         'docs/statement-repairs.json', '.refused-escapes.json']


def git_bytes(path):
    return subprocess.check_output(['git', 'show', f'{BASE}:{path}'], cwd=ROOT)


def sha(data):
    return hashlib.sha256(data).hexdigest()


activity = git_bytes('JOURNAL/activity.log')
(META / 'base-activity.log.gz').write_bytes(gzip.compress(activity, mtime=0))
receipt = {'utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
           'base': BASE, 'activity_sha256': sha(activity),
           'activity_bytes': len(activity), 'runs': [],
           'boundary': 'Counterfactual code comparison on frozen inputs, not a new historical audit PASS.'}
environment = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
environment.pop('PHYSPROOF_SESSION_ID', None)
for data_label in ('base', 'observed-canonical'):
    db_bytes = gzip.decompress((META / f'{data_label}-sorry-db.json.gz').read_bytes())
    for version in ('baseline', 'fixed'):
        with tempfile.TemporaryDirectory(prefix='effort-routing-fixture-') as td:
            root = Path(td)
            pins = []
            for path in FILES:
                data = ((ROOT / path).read_bytes()
                        if version == 'fixed' and path in
                        ('scripts/_sorry_classify.py', 'scripts/effort-session-audit.py')
                        else git_bytes(path))
                destination = root / path
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(data)
                pins.append({'path': path, 'sha256': sha(data)})
            (root / '.sorry-db').write_bytes(db_bytes)
            (root / 'activity.log').write_bytes(activity)
            commands = {
                'pool': ['python3', 'scripts/effort-rot.py', '--json'],
                'strict': ['python3', 'scripts/effort-session-audit.py', '--session', '1054',
                           '--activity', 'activity.log', '--db', '.sorry-db', '--strict', '--json'],
            }
            row = {'data': data_label, 'runtime': version, 'input_pins': pins,
                   'db_sha256': sha(db_bytes), 'commands': {}}
            for kind, command in commands.items():
                result = subprocess.run(command, cwd=root, env=environment,
                                        stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                stem = f'final-{data_label}-{version}-{kind}'
                (META / f'{stem}.stdout.json').write_bytes(result.stdout)
                (META / f'{stem}.stderr.log').write_bytes(result.stderr)
                parsed = json.loads(result.stdout)
                row['commands'][kind] = {'command': command, 'exit': result.returncode,
                                         'stdout_sha256': sha(result.stdout),
                                         'stderr_sha256': sha(result.stderr)}
                assert not result.stderr, result.stderr
                if kind == 'pool':
                    names = [x['name'].split()[-1] for x in parsed['targets']]
                    expected = {'uniform_area_law_unconditional'}
                    if version == 'baseline':
                        expected.add('horizontalLift_unique')
                    assert set(names) == expected, names
                    assert result.returncode == 0
                    row['attackable_open'] = names
                else:
                    assert result.returncode == 1, parsed
                    assert parsed['red_rot']['violation'] is True
                    assert parsed['red_rot']['advanced_red_this_session'] is False
                    assert parsed['red_rot']['red_open'] == (2 if version == 'baseline' else 1)
                    assert 'error' not in parsed['red_rot']
                    row['red_rot'] = parsed['red_rot']
            receipt['runs'].append(row)
            print(data_label, version, row['attackable_open'], row['commands']['strict']['exit'])
(META / 'final-frozen-input-comparison.json').write_text(json.dumps(receipt, indent=2) + '\n')
