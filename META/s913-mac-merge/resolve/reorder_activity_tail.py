#!/usr/bin/env python3
"""Put the Linux seat's session-912 close-out tail where it happened.

Unit R2 builds JOURNAL/activity.log as THEIRS2's file (BASE + the Mac block)
followed by the local block.  The local block opens with 64 lines the Linux
seat wrote on 2026-09-25 right after the merge-base commit: the rest of
session 912's close-out ("pushed 93871365e", `session_end | 912`, ...), before
its next `session_start`.  Appended after the Mac block they are read as part
of the Mac seat's session 916 (R2-verify: a second `session_end` and one more
cognitive event for 916).  They directly continue BASE's last line and precede
every line the Mac seat added, so this step moves them to directly after BASE:

    BASE (3221) + local 912 tail (64) + Mac block + rest of the local block

No line is edited, added or dropped; the Mac block stays contiguous and
byte-identical.  Run after R2's apply.py; refuses unless every check holds.
"""
import collections, hashlib, pathlib, subprocess, sys

WT = pathlib.Path('/home/mischa/projects/.physproof-merge-s913')
LOG = WT / 'JOURNAL/activity.log'


def blob(ref):
    return subprocess.run(['git', '-C', str(WT), 'show', f'{ref}:JOURNAL/activity.log'],
                          capture_output=True, check=True).stdout

base, theirs = blob('93871365e'), blob('39e63df19')
data = LOG.read_bytes()
assert theirs.startswith(base), 'THEIRS2 does not extend BASE'
assert base.endswith(b'\n') and theirs.endswith(b'\n') and data.endswith(b'\n')
if not data.startswith(theirs):
    sys.exit('REFUSED: the log does not start with THEIRS2 (already reordered, or not R2 output)')
mac = theirs[len(base):]
local = data[len(theirs):]
lines = local.split(b'\n')[:-1]
first_start = next(i for i, l in enumerate(lines) if b'] session_start | ' in l)
tail = lines[:first_start]
assert first_start == 64, f'expected the 64-line session-912 tail, found {first_start}'
assert b'pushed 93871365e' in tail[0], tail[0][:120]
assert any(b'] session_end | 912 | ' in l for l in tail), 'no session_end 912 in the tail'
assert not any(b'session_917' in l or b'session_913' in l for l in tail), 'tail carries a session marker'
assert b'] session_start | session_917 | ' in lines[first_start], lines[first_start][:120]
tail_bytes = b'\n'.join(tail) + b'\n'
rest_bytes = local[len(tail_bytes):]
new = base + tail_bytes + mac + rest_bytes
assert len(new) == len(data)
assert collections.Counter(new.split(b'\n')) == collections.Counter(data.split(b'\n')), 'line multiset changed'
assert new[:len(base)] == base and new[len(base) + len(tail_bytes):len(base) + len(tail_bytes) + len(mac)] == mac
LOG.write_bytes(new)
print(f'moved {len(tail)} lines ({len(tail_bytes)} bytes) from after the Mac block to directly after BASE')
print(f'lines: BASE {base.count(10)} + tail {len(tail)} + Mac block {mac.count(10)} + local rest {rest_bytes.count(10)} = {new.count(10)}')
print('sha256 before', hashlib.sha256(data).hexdigest()[:16], 'after', hashlib.sha256(new).hexdigest()[:16], '| bytes', len(new))
