"""Hash every owned source/evidence file, excluding only the manifest itself."""
import hashlib
import json
from pathlib import Path

META = Path(__file__).resolve().parent
ROOT = META.parents[1]
manifest = META / 'manifest.json'
sources = ['scripts/_sorry_classify.py', 'scripts/meta-orchestrator.py',
           'scripts/effort-session-audit.py', 'scripts/tests/test-session-governance.py',
           'tests/test-repository-maintenance.py']
paths = [ROOT / path for path in sources]
paths += [path for path in META.rglob('*') if path.is_file() and path != manifest]
rows = []
for path in sorted(paths):
    data = path.read_bytes()
    rows.append({'path': str(path.relative_to(ROOT)), 'bytes': len(data),
                 'sha256': hashlib.sha256(data).hexdigest()})
manifest.write_text(json.dumps({'excludes_only': str(manifest.relative_to(ROOT)),
                               'file_count': len(rows), 'files': rows}, indent=2) + '\n')
print(len(rows), hashlib.sha256(manifest.read_bytes()).hexdigest())
