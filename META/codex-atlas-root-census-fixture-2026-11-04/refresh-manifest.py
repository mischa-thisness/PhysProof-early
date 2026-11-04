"""Hash the owned test and every evidence file, excluding only this manifest."""
import hashlib
import json
from pathlib import Path

META = Path(__file__).resolve().parent
ROOT = META.parents[1]
manifest = META / 'manifest.json'
paths = [ROOT / 'tests/test-root-module-lifecycle.py']
paths += [path for path in META.rglob('*') if path.is_file() and path != manifest]
rows = []
for path in sorted(paths):
    data = path.read_bytes()
    rows.append({'path': str(path.relative_to(ROOT)), 'bytes': len(data),
                 'sha256': hashlib.sha256(data).hexdigest()})
manifest.write_text(json.dumps({'excludes_only': str(manifest.relative_to(ROOT)),
                               'file_count': len(rows), 'files': rows}, indent=2) + '\n')
print(len(rows), hashlib.sha256(manifest.read_bytes()).hexdigest())
