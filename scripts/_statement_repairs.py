"""Route known statement defects to their explicit repair project, not proof dispatch."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def active_repairs(root=ROOT):
    data = json.loads((root / 'docs/statement-repairs.json').read_text())
    return [p for p in data['projects'] if p['status'] not in ('migrated', 'closed')]


def repair_for(target, projects):
    name = target.get('decl_name') or target.get('name', '')
    name = name.split()[-1].rsplit('.', 1)[-1] if name else ''
    path = str(target.get('file', '')).removeprefix('./')
    for project in projects:
        for affected in project['affected_targets']:
            if name == affected['name'] and path == affected['file']:
                return project
    return None
