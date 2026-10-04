#!/usr/bin/env python3
"""Build the dashboard continuity report from immutable authored records."""
import argparse
import json
import os
from pathlib import Path
import tempfile
from _session_continuity import build_report


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[1])
    ap.add_argument('--output',type=Path)
    args=ap.parse_args();report=build_report(args.root)
    output=args.output or args.root/'.session-continuity.json'
    fd,tmp=tempfile.mkstemp(prefix='.continuity-',suffix='.tmp',dir=output.parent)
    try:
        with os.fdopen(fd,'w') as f:json.dump(report,f,ensure_ascii=False,indent=2);f.write('\n')
        os.replace(tmp,output)
    finally:
        if os.path.exists(tmp):os.unlink(tmp)
    print('Session continuity: '+str(len(report['sessions']))+' capsules, '+str(len(report['events']))+' archived events, '+str(len(report['warnings']))+' explicit warnings')
    return 0


if __name__=='__main__':raise SystemExit(main())
