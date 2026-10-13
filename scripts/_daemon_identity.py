#!/usr/bin/env python3
"""Identify a daemon by its interpreter and exact checkout script path."""
import argparse
import os
from pathlib import Path
import re

SCRIPTS = {"sysmetrics": "emit-sysmetrics.py", "inverter": "push-inverter.sh"}


def matches_daemon(pid: int, name: str, root: Path, proc: Path = Path("/proc")) -> bool:
    if type(pid) is not int or pid <= 0 or name not in SCRIPTS:
        return False
    try:
        process = proc / str(pid)
        argv = [os.fsdecode(x) for x in (process / "cmdline").read_bytes().split(b"\0") if x]
        if len(argv) < 2:
            return False
        interpreter = Path(argv[0]).name
        if name == "sysmetrics":
            if not re.fullmatch(r"python(?:\d+(?:\.\d+)*)?", interpreter):
                return False
            flags = {"-u", "-B", "-E", "-s", "-S", "-I", "-O", "-OO"}
        else:
            if interpreter != "bash":
                return False
            flags = {"-e", "-u", "-eu", "-ue", "--noprofile", "--norc"}
        args = argv[1:]
        while args and args[0] in flags:
            args = args[1:]
        if args and args[0] == "--":
            args = args[1:]
        if not args or args[0].startswith("-"):
            return False  # -c/-m and shell wrappers do not establish identity.
        script = Path(args[0])
        if not script.is_absolute():
            script = (process / "cwd").resolve(strict=True) / script
        return script.resolve(strict=True) == (root / "scripts" / SCRIPTS[name]).resolve(strict=True)
    except (OSError, ValueError, RuntimeError):
        return False


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--pid", required=True, type=int)
    parser.add_argument("--name", required=True, choices=SCRIPTS)
    args = parser.parse_args()
    raise SystemExit(0 if matches_daemon(args.pid, args.name, args.root) else 1)
