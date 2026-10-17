#!/usr/bin/env python3
"""Content-hash all replay-visible olean parts and the checker/toolchain.

This is deliberately an overinclusive search-path inventory, not an assertion
that the target imports every inventoried module. It runs no checker or build.
"""
from __future__ import annotations
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import subprocess


def digest(path: Path) -> str:
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    query = "import os,json,shutil;from pathlib import Path;print(json.dumps({'search_path':os.environ['LEAN_PATH'].split(':'),'checker':str(Path(shutil.which('leanchecker')).resolve())}))"
    env = json.loads(subprocess.check_output(['lake', 'env', 'python3', '-c', query], text=True))
    root = Path.cwd().resolve()
    checker = Path(env['checker'])
    sysroot = checker.parent.parent
    entries = {}
    byte_count = 0
    for search in env['search_path']:
        path = Path(search)
        if not path.is_dir():
            continue
        for file in sorted(path.rglob('*')):
            if not file.is_file() or not file.name.endswith(('.olean', '.olean.server', '.olean.private')):
                continue
            prefix = '$WORKTREE/' if file.is_relative_to(root) else '$TOOLCHAIN/'
            rel = file.relative_to(root if file.is_relative_to(root) else sysroot).as_posix()
            entries[prefix + rel] = {'sha256': digest(file), 'bytes': file.stat().st_size}
            byte_count += file.stat().st_size
    tool_files = [checker, sysroot / 'src/lean/LeanChecker.lean', sysroot / 'src/lean/Lean/Replay.lean']
    tool_files += sorted((sysroot / 'lib/lean').glob('*.so'))
    tools = {p.relative_to(sysroot).as_posix(): {'sha256': digest(p), 'bytes': p.stat().st_size}
             for p in tool_files if p.is_file()}
    tracked = subprocess.check_output(['git', 'ls-files', '-z', '--', '*.lean', 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json']).decode().split('\0')
    sources = {p: digest(Path(p)) for p in tracked if p}
    data = {'schema_version': 1, 'verified_source_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip(),
            'checker': str(checker), 'search_path': env['search_path'], 'toolchain': Path('lean-toolchain').read_text().strip(),
            'artifact_count': len(entries), 'artifact_bytes': byte_count,
            'scope': 'All .olean, .olean.server and .olean.private files on the resolved Lean search path; overinclusive of target dependency closure.',
            'artifacts': entries, 'tool_files': tools, 'tracked_source_sha256': sources}
    data['artifact_map_sha256'] = hashlib.sha256(json.dumps(entries, sort_keys=True, separators=(',', ':')).encode()).hexdigest()
    raw = (json.dumps(data, sort_keys=True, indent=2) + '\n').encode()
    args.output.write_bytes(gzip.compress(raw, mtime=0))
    print(json.dumps({k: data[k] for k in ['verified_source_commit', 'artifact_count', 'artifact_bytes', 'artifact_map_sha256']}, indent=2))


if __name__ == '__main__':
    main()
