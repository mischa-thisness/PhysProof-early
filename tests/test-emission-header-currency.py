"""Live activity coverage must not depend on rewriting closeout score history."""
import importlib.util
import json
from pathlib import Path
from unittest.mock import patch

root = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('analytics', root / 'scripts/emission-analytics.py')
analytics = importlib.util.module_from_spec(spec)
spec.loader.exec_module(analytics)

events = [
    {'session_id':sid, 'type':'strategy', 'target':'reader', 'message':'Audit the reading journey'}
    for sid in [None, 922, 924]
]
with patch.object(analytics, 'iter_events', return_value=iter(events)):
    stats = analytics.collect_session_stats()
with patch.object(analytics, 'iter_events', return_value=iter([])):
    result = analytics.compute_trends(stats)
assert result['max_session'] == 924
assert result['sessions_analyzed'] == 2
assert result['orphan_events'] == 1
assert analytics.compute_trends([])['max_session'] is None

manifest = json.loads((root / 'scripts/dashboard-freshness/manifest.json').read_text())
rows = manifest['stats'] if 'stats' in manifest else manifest['rows']
row = next(r for r in rows if r['stat'] == 'emission tooltip')
coverage = next(f for f in row['fields'] if f['name'] == 'max_session')
assert coverage['live'].endswith('trends.max_session')
assert coverage['fresh']['path'] == 'trends.max_session'
assert any(c['name'] == 'emission_current' and c['verdict'] == 'STALE' for c in row['contracts'])
print('PASS: attributed activity coverage, unknown empty corpus, and fail-closed freshness contract')
