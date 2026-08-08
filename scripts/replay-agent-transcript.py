#!/usr/bin/env python3
"""Replay an agent transcript's file operations against a base tree.

Reads a subagent JSONL transcript, extracts Write/Edit tool calls in order,
and applies them to files under --root (a fresh worktree at the agent's base
commit). Reports every Bash call that looks file-mutating so nothing is
silently skipped. Also dumps the agent's final assistant text message.
"""
import json, sys, argparse, re, os

def iter_tool_uses(path):
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except json.JSONDecodeError:
                continue
            msg = rec.get("message") or {}
            content = msg.get("content")
            if not isinstance(content, list):
                continue
            for block in content:
                if isinstance(block, dict) and block.get("type") == "tool_use":
                    yield rec, block

def last_text(path):
    texts = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
            except json.JSONDecodeError:
                continue
            msg = rec.get("message") or {}
            if msg.get("role") != "assistant":
                continue
            content = msg.get("content")
            if isinstance(content, list):
                t = "".join(b.get("text", "") for b in content
                            if isinstance(b, dict) and b.get("type") == "text")
                if t.strip():
                    texts.append(t)
    return texts[-1] if texts else "(no final text)"

MUTATING = re.compile(r"\b(sed\s+-i|mv\s|cp\s|rm\s|tee\s|>\s*\S|>>\s*\S|git\s+(apply|checkout|restore|stash))")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("transcript")
    ap.add_argument("--root", required=True, help="target tree root")
    ap.add_argument("--strip-prefix", required=True,
                    help="path prefix in transcript to replace with root")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    n_write = n_edit = n_skip = 0
    bash_flags = []
    errors = []
    for rec, tu in iter_tool_uses(args.transcript):
        name = tu.get("name", "")
        inp = tu.get("input") or {}
        if name == "Write":
            fp = inp.get("file_path", "")
            if not fp.startswith(args.strip_prefix):
                n_skip += 1
                continue
            rel = fp[len(args.strip_prefix):].lstrip("/")
            dest = os.path.join(args.root, rel)
            if not args.dry_run:
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                with open(dest, "w") as f:
                    f.write(inp.get("content", ""))
            n_write += 1
        elif name == "Edit":
            fp = inp.get("file_path", "")
            if not fp.startswith(args.strip_prefix):
                n_skip += 1
                continue
            rel = fp[len(args.strip_prefix):].lstrip("/")
            dest = os.path.join(args.root, rel)
            old = inp.get("old_string", "")
            new = inp.get("new_string", "")
            replace_all = inp.get("replace_all", False)
            try:
                with open(dest) as f:
                    txt = f.read()
            except FileNotFoundError:
                errors.append(f"EDIT on missing file: {rel}")
                continue
            cnt = txt.count(old)
            if cnt == 0:
                errors.append(f"EDIT no-match in {rel}: {old[:60]!r}")
                continue
            if cnt > 1 and not replace_all:
                errors.append(f"EDIT ambiguous ({cnt}x) in {rel}: {old[:60]!r}")
                continue
            if not args.dry_run:
                txt = txt.replace(old, new) if replace_all else txt.replace(old, new, 1)
                with open(dest, "w") as f:
                    f.write(txt)
            n_edit += 1
        elif name == "Bash":
            cmd = inp.get("command", "")
            if MUTATING.search(cmd) and args.strip_prefix in cmd:
                bash_flags.append(cmd[:160])

    print(f"writes={n_write} edits={n_edit} skipped-other-root={n_skip}")
    if errors:
        print(f"\n!! {len(errors)} REPLAY ERRORS:")
        for e in errors:
            print("  " + e)
    if bash_flags:
        print(f"\n?? {len(bash_flags)} mutating-looking Bash calls touching the tree:")
        for b in bash_flags:
            print("  " + b)
    print("\n=== FINAL AGENT MESSAGE ===")
    print(last_text(args.transcript))

if __name__ == "__main__":
    main()
