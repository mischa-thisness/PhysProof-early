#!/usr/bin/env python3
"""Add immutable continuity records, check a session, or archive an emitted event."""
import argparse
import json
from pathlib import Path
import sys
from _session_continuity import add_record, archive_event, check_session, prepare_event


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[1])
    sub=ap.add_subparsers(dest='command',required=True)
    add=sub.add_parser('add');add.add_argument('--file',type=Path,required=True)
    check=sub.add_parser('check');check.add_argument('--session',required=True)
    sub.add_parser('archive-event',help='internal: preserve a JSON payload from stdin before network delivery')
    args=ap.parse_args()
    try:
        if args.command=='add':
            path=add_record(args.root,json.loads(args.file.read_text()));print(path)
        elif args.command=='check':
            result=check_session(args.root,args.session);print(json.dumps(result));return 0 if result['ok'] else 1
        else:
            event=prepare_event(args.root,json.load(sys.stdin));archive_event(args.root,event)
            print(json.dumps(event,ensure_ascii=False))
    except (OSError,ValueError,TypeError) as exc:
        print('session-record: '+str(exc),file=sys.stderr);return 1
    return 0


if __name__=='__main__':raise SystemExit(main())
