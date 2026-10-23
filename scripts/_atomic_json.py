#!/usr/bin/env python3
"""_atomic_json.py — the ONE atomic-JSON-write helper for state files.

The project's canonical state writers (sorry-scan.sh, update-sorry.py,
scan-references.py, register-axiom-discharged.py, rotate-crash-log.py) all
use the tmp-file-in-same-dir + os.replace idiom so a crash or a concurrent
reader mid-write never observes a truncated file. Several later writers
drifted back to open(path, 'w') truncation (.proposals.json,
.triage-report.json, .retrospective.json, .strategy-index.json,
.signature-registry — s647 audit finding). This module is that idiom,
shared, so writers cannot drift again.

Usage:
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _atomic_json import write_json

    write_json(path, data, indent=2)
"""
from __future__ import annotations

import json
import os
import tempfile


def write_json(path, data, *, indent=2, sort_keys=False, trailing_newline=False, **json_kwargs) -> None:
    """Atomically serialize `data` as JSON to `path` (tmp + os.replace).

    The temp file is created in the SAME directory as the target so the
    os.replace is a same-filesystem rename (atomic on POSIX). On any
    failure the temp file is removed and the original file is untouched.
    """
    path = os.fspath(path)
    directory = os.path.dirname(path) or "."
    fd, tmp = tempfile.mkstemp(
        dir=directory, prefix=os.path.basename(path) + ".", suffix=".tmp"
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            json.dump(data, fh, indent=indent, sort_keys=sort_keys, **json_kwargs)
            if trailing_newline:
                fh.write("\n")
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise
