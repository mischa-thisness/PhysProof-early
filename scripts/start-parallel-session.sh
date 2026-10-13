#!/bin/bash
# Parallel startup shares canonical session allocation, briefing and governance.
# The supplement suggests file partitions; registry claims remain mandatory.
set -euo pipefail
. "$(dirname "$0")/_session-lib.sh"
require_canonical_lifecycle "make parallel" || exit 1
cd "$PROJECT_DIR"

NUM_AGENTS=${1:-6}
if ! [[ "$NUM_AGENTS" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: agent count must be a positive integer" >&2
    exit 2
fi

# Preserve the complete briefing and its ingestion contract. Allocate exactly
# once through normal startup; do not invent a second session ID or overwrite
# the governance/context material with a reduced parallel-only briefing.
bash scripts/start-session.sh
if [ -f .briefing-degraded ]; then
    echo "ERROR: parallel dispatch requires a complete briefing; see .composer-crash.log" >&2
    exit 1
fi
BUILD_STATUS=$(python3 scripts/_build_status.py --root "$PROJECT_DIR")
if [ "$BUILD_STATUS" != clean ]; then
    echo "ERROR: parallel dispatch requires a verified clean build (current: $BUILD_STATUS)." >&2
    exit 1
fi
SESSION_ID=$(cat .session-number)
if ! [[ "$SESSION_ID" =~ ^[0-9]+$ ]]; then
    echo "ERROR: startup did not provide a valid assigned session ID" >&2
    exit 1
fi
export PHYSPROOF_SESSION_ID="$SESSION_ID"

TMP_ASSIGNMENTS=$(mktemp "$PROJECT_DIR/.parallel-assignments.XXXXXX")
trap 'rm -f "$TMP_ASSIGNMENTS"' EXIT
python3 scripts/assign-targets.py --agents "$NUM_AGENTS" --json > "$TMP_ASSIGNMENTS"

# JSON is input data, never embedded into executable Python or shell source.
python3 - "$TMP_ASSIGNMENTS" "$SESSION_ID" <<'PY'
import json, os, pathlib, sys, tempfile
source, session = sys.argv[1:]
assignments = json.loads(pathlib.Path(source).read_text())
if not isinstance(assignments, list):
    raise SystemExit('ERROR: assign-targets returned a non-list payload')
lines = [f'# Parallel assignments for session {session}', '',
         'Read the complete `.session-briefing.md` and satisfy its ingestion handshake first.', '',
         'These assignments are suggestions, not ownership claims. The named integrator must',
         'inspect `scripts/seats.py --fetch --live` and `scripts/coordination.py status`,',
         'then give each worker a separate worktree/branch and atomic exact-path claim.',
         'An existing or expired claim blocks dispatch until an explicit handoff.', '',
         f'Workers use the assigned `PHYSPROOF_SESSION_ID={session}`, their actual',
         '`PHYSPROOF_AGENT`, and investigation ID. Read the routed proof/coordination manuals.',
         'Preserve theorem statements and permanent admissions; verify statements and attempt',
         'history before proof work. Build only through `bash scripts/lake-build.sh <Module>`.',
         'Workers commit owned files with hooks/signing, push their branch and submit exact SHA',
         'plus evidence through the registry. Integration/publication belongs to the named',
         'integrator after review and full build/smoke; no automatic merge of worker branches.', '']
for i, batch in enumerate(assignments, 1):
    if not isinstance(batch, dict) or not isinstance(batch.get('targets'), list):
        raise SystemExit(f'ERROR: invalid assignment {i}')
    for key in ('file', 'module'):
        if not isinstance(batch.get(key), str) or not batch[key].strip():
            raise SystemExit(f'ERROR: assignment {i} missing {key}')
    lines += [f'## Worker {i}: `{batch["file"]}`', '', f'Module: `{batch["module"]}`', '']
    for target in batch['targets']:
        if not isinstance(target, dict) or not isinstance(target.get('name'), str):
            raise SystemExit(f'ERROR: invalid target in assignment {i}')
        lines.append(f'- `{target["name"]}` (line {target.get("line", "?")}, {target.get("difficulty", "unknown")})')
    lines.append('')
if not assignments:
    lines.append('No ready targets were returned; no worker dispatch is needed.')
fd, tmp = tempfile.mkstemp(prefix='.parallel-briefing.', dir='.')
try:
    with os.fdopen(fd, 'w') as stream:
        stream.write('\n'.join(lines) + '\n')
    os.replace(tmp, '.parallel-session-assignments.md')
finally:
    if os.path.exists(tmp):
        os.unlink(tmp)
print(f'{len(assignments)} proposed file assignments: .parallel-session-assignments.md')
PY
printf 'Session %s: complete briefing in .session-briefing.md; assignment supplement in .parallel-session-assignments.md\n' "$SESSION_ID"
