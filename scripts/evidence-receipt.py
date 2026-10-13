#!/usr/bin/env python3
"""Evidence receipts for META/: digest logs, store raw bytes by hash, guard commits.

The optimization audit of 2026-10-13 (FOOTPRINT-02/03/04, RECORDS-01/03/04/05/07,
DASHBOARD-11) found raw build logs, tarballs and per-check snapshot copies had
tripled the tracked tree in a week. The forward-only convention in
docs/META-CONVENTION.md keeps authored records and small receipts in git and
moves raw bytes to a content-addressed store outside it:

  digest-log LOG [--exit-code N] [--command CMD] [--json] [--output PATH]
      deterministic digest of a build/console log: sha256, bytes, line count,
      error/warning counts by kind, Lean 4.30 sorry warnings, per-file counts,
      first 5 and last 20 lines
  put FILE... --manifest META/<dir>/evidence.manifest.json [--producer CMD]
      [--commit SHA] [--exit-code N] [--digest]
      copy each artifact into .state/cache/evidence/blobs/<sha256> (gitignored)
      and record one manifest entry per artifact; identical bytes are stored
      once and later entries point at the same hash
  verify --manifest PATH         re-hash the referenced blobs; exit 1 on problems
  mirror --manifest PATH --dest DEST
      copy the referenced blobs to a local directory or an explicit rsync target
  guard [--staged | --tracked | PATH...]
      report the kinds the convention keeps out of git; exit 1 when found

Every receipt this tool writes is a small regular file meant to be committed, so
the COORDINATION.md submit rule (a committed blob with matching SHA-256) holds
while the raw bytes stay verifiable through the hash recorded inside. Nothing
here deletes, rewrites or moves an existing record. The store is local; the
durable mirror destination is an owner decision (legion-cachy proposed).
"""
from __future__ import annotations

import argparse
import datetime as dt
import fnmatch
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parent.parent
STORE_REL = ".state/cache/evidence/blobs"
STORE_ENV = "PHYSPROOF_EVIDENCE_STORE"
OVERRIDE_ENV = "PHYSPROOF_ALLOW_LARGE_EVIDENCE"
ALLOWLIST_REL = ".githooks/evidence-guard-allowlist"
MANIFEST_SCHEMA = "evidence-manifest/1"
DIGEST_SCHEMA = "log-digest/1"
RAW_LOG_CAP = 256 * 1024
META_FILE_CAP = 1024 * 1024
LIMITS = {"head_lines": 5, "tail_lines": 20, "top_files": 20, "top_kinds": 40,
          "error_samples": 50, "line_chars": 400}
# Closed archives and compiled artifacts: git cannot delta them and the tree
# already holds what they copy (RECORDS-03). ".tar.gz" ends with ".gz".
ARCHIVE_SUFFIXES = (".gz", ".tgz", ".tar", ".zip", ".olean", ".ilean", ".bin")
RAW_LOG_SUFFIXES = (".log", ".out")

# Same regex as scripts/brute-prove.py:_SORRY_WARN. Lean 4.30 writes
# "declaration uses `sorry`" with backticks; the older "uses 'sorry'" grep
# counted zero against real logs (LEANBUILD-04).
_SORRY_WARN = re.compile(r"declaration uses\s*[`'\"\u2018\u2019]?sorry", re.IGNORECASE)
_SORRY_AX = re.compile(r"\bsorryAx\b")
# "warning: PhysProof/Foo.lean:12:8: message" (Lake) and
# "PhysProof/Foo.lean:12:8: error: message" (lean on one file).
_DIAG_LOC_FIRST = re.compile(
    r"^(?P<file>(?:\./)*[^\s:]+):(?P<line>\d+)(?::(?P<col>\d+))?:\s*"
    r"(?P<level>error|warning):\s*(?P<msg>.*)$", re.IGNORECASE)
_DIAG_MARKER = re.compile(r"\b(?P<level>error|warning):\s*(?P<rest>.*)$", re.IGNORECASE)
_DIAG_LOC = re.compile(r"^(?P<file>(?:\./)*[^\s:]+):(?P<line>\d+)(?::(?P<col>\d+))?:\s*(?P<msg>.*)$")
_SUMMARY = re.compile(
    r"Build completed successfully(?: \((?P<jobs>\d+) jobs\))?|Build failed|"
    r"error: build failed|Some required (?:builds|targets) logged failures", re.IGNORECASE)


class EvidenceError(Exception):
    pass


def utc():
    return dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")


def hash_file(path):
    """(sha256 hex, bytes) streamed; hashlib.file_digest needs 3.11."""
    h = hashlib.sha256()
    size = 0
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
            size += len(chunk)
    return h.hexdigest(), size


def human(n):
    value = float(n)
    for unit in ("B", "KiB", "MiB", "GiB"):
        if value < 1024 or unit == "GiB":
            return f"{n} B" if unit == "B" else f"{value:.1f} {unit}"
        value /= 1024.0


def rel_or_name(path, root):
    """Repo-relative POSIX path, or basename plus a flag for files outside the root.

    Absolute home paths stay out of committed receipts; CRITIC-03 flagged them in
    public payloads and continuity evidence rules refuse them."""
    resolved = Path(path).resolve()
    try:
        return resolved.relative_to(Path(root).resolve()).as_posix(), False
    except ValueError:
        return resolved.name, True


def write_json_atomic(path, payload):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=str(path.parent), prefix=".tmp-", suffix=".json")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(json.dumps(payload, indent=2, ensure_ascii=False) + "\n")
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def git(root, *args):
    # Keep inherited GIT_* variables: a pre-commit hook relies on GIT_INDEX_FILE
    # to see the index it is actually committing from.
    env = dict(os.environ, GIT_OPTIONAL_LOCKS="0")
    p = subprocess.run(["git", "-C", str(root), *args], capture_output=True, env=env)
    if p.returncode:
        raise EvidenceError(p.stderr.decode(errors="replace").strip() or "git command failed")
    return p.stdout.decode(errors="replace")


# ── digest-log ───────────────────────────────────────────────────────────────

def _clip(line):
    cap = LIMITS["line_chars"]
    return line if len(line) <= cap else line[:cap] + f"…[+{len(line) - cap} chars]"


def _plain_file(file):
    # Some Lake versions print "././PhysProof/Foo.lean"; hidden paths keep their dot.
    return re.sub(r"^(?:\./)+", "", file) or file


def _parse_diag(line):
    """(level, file or None, message) for an error/warning line, else None."""
    m = _DIAG_LOC_FIRST.match(line)
    if m:
        return m.group("level").lower(), _plain_file(m.group("file")), m.group("msg")
    m = _DIAG_MARKER.search(line)
    if not m:
        return None
    rest = m.group("rest")
    loc = _DIAG_LOC.match(rest)
    if loc:
        return m.group("level").lower(), _plain_file(loc.group("file")), loc.group("msg")
    return m.group("level").lower(), None, rest


def _kind(msg):
    """Collapse identifiers and numbers so counts group by message shape."""
    if _SORRY_WARN.search(msg):
        return "declaration uses `sorry`"
    k = re.sub(r"`[^`]*`", "`_`", msg)
    k = re.sub(r"\b\d+\b", "N", k)
    k = re.sub(r"\s+", " ", k).strip()
    return k[:80] if k else "(empty message)"


def _ranked(counter, cap):
    rows = sorted(counter.items(), key=lambda kv: (-kv[1], kv[0]))
    out = [{"kind": k, "count": n} for k, n in rows[:cap]]
    if len(rows) > cap:
        out.append({"kind": "(other)", "count": sum(n for _, n in rows[cap:]),
                    "kinds": len(rows) - cap})
    return out


def digest_log(path, exit_code=None, command=None):
    """Deterministic: the same bytes always produce the same digest."""
    path = Path(path)
    sha, size = hash_file(path)
    text = path.read_bytes().decode("utf-8", errors="replace")
    lines = text.splitlines()
    counts = {"error_lines": 0, "warning_lines": 0, "sorry_warnings": 0, "sorryax_mentions": 0}
    kinds = {"error": {}, "warning": {}}
    per_file = {}
    error_samples = []
    summary, jobs = None, None
    for line in lines:
        is_sorry = bool(_SORRY_WARN.search(line))
        if is_sorry:
            counts["sorry_warnings"] += 1
        if _SORRY_AX.search(line):
            counts["sorryax_mentions"] += 1
        parsed = _parse_diag(line)
        if parsed:
            level, file, msg = parsed
            counts[level + "_lines"] += 1
            kind = _kind(msg)
            kinds[level][kind] = kinds[level].get(kind, 0) + 1
            if file:
                row = per_file.setdefault(file, {"errors": 0, "warnings": 0, "sorry_warnings": 0})
                row[level + "s"] += 1
                if is_sorry:
                    row["sorry_warnings"] += 1
            if level == "error" and len(error_samples) < LIMITS["error_samples"]:
                error_samples.append(_clip(line))
        m = _SUMMARY.search(line)
        if m:
            summary = _clip(line.strip())
            if m.groupdict().get("jobs"):
                jobs = int(m.group("jobs"))
    top = sorted(per_file.items(), key=lambda kv: (-(kv[1]["errors"] + kv[1]["warnings"]), kv[0]))
    return {
        "schema": DIGEST_SCHEMA,
        "log": {"name": path.name, "sha256": sha, "bytes": size, "lines": len(lines)},
        "command": command,
        "exit_code": exit_code,
        "counts": counts,
        "errors_by_kind": _ranked(kinds["error"], LIMITS["top_kinds"]),
        "warnings_by_kind": _ranked(kinds["warning"], LIMITS["top_kinds"]),
        "files": {"with_diagnostics": len(per_file),
                  "top": [dict(file=f, **row) for f, row in top[:LIMITS["top_files"]]]},
        "summary_line": summary,
        "lake_jobs": jobs,
        "error_samples": error_samples,
        "head": [_clip(l) for l in lines[:LIMITS["head_lines"]]],
        "tail": [_clip(l) for l in lines[-LIMITS["tail_lines"]:]],
        "limits": dict(LIMITS),
    }


def render_digest(d):
    log = d["log"]
    c = d["counts"]
    out = [f"log: {log['name']}  sha256={log['sha256']}  {human(log['bytes'])} ({log['bytes']} B)  "
           f"{log['lines']} lines  exit={d['exit_code']}"]
    if d["command"]:
        out.append(f"command: {d['command']}")
    out.append(f"errors: {c['error_lines']}  warnings: {c['warning_lines']}  "
               f"sorry warnings: {c['sorry_warnings']}  sorryAx mentions: {c['sorryax_mentions']}")
    if d["summary_line"]:
        out.append(f"summary: {d['summary_line']}")
    for label, rows in (("error kinds", d["errors_by_kind"]), ("warning kinds", d["warnings_by_kind"])):
        if rows:
            out.append(f"{label}:")
            out += [f"  {r['count']:>6}  {r['kind']}" for r in rows[:10]]
    if d["files"]["top"]:
        out.append(f"files with diagnostics: {d['files']['with_diagnostics']} (top {len(d['files']['top'])})")
        out += [f"  {r['errors']:>4} err {r['warnings']:>5} warn {r['sorry_warnings']:>3} sorry  {r['file']}"
                for r in d["files"]["top"]]
    out.append("tail:")
    out += ["  " + l for l in d["tail"]]
    return "\n".join(out)


# ── manifest store ───────────────────────────────────────────────────────────

def resolve_store(explicit=None, root=ROOT, manifest=None):
    """--store, then $PHYSPROOF_EVIDENCE_STORE, then the manifest's store, then the default."""
    chosen = explicit or os.environ.get(STORE_ENV) or (manifest or {}).get("store") or STORE_REL
    p = Path(chosen)
    return p if p.is_absolute() else Path(root) / p


def new_manifest(store, root):
    store_rel, outside = rel_or_name(store, root)
    return {"schema": MANIFEST_SCHEMA,
            "store": str(Path(store).resolve()) if outside else store_rel,
            "note": ("Blobs live outside git under <store>/<sha256>; this manifest is the "
                     "committed receipt. The durable mirror destination is an owner decision "
                     "(docs/META-CONVENTION.md)."),
            "created_at": utc(),
            "entries": []}


def store_blob(src, sha, store):
    """Copy src into store/<sha> atomically; an existing blob is re-hashed, never replaced."""
    store = Path(store)
    store.mkdir(parents=True, exist_ok=True)
    dest = store / sha
    if dest.exists():
        got, _ = hash_file(dest)
        if got != sha:
            raise EvidenceError(f"store blob {dest} hashes to {got}; move the corrupt blob aside first")
        return "present"
    fd, tmp = tempfile.mkstemp(dir=str(store), prefix=".tmp-")
    os.close(fd)
    try:
        shutil.copyfile(src, tmp)
        got, _ = hash_file(tmp)
        if got != sha:
            raise EvidenceError(f"{src} changed while it was being copied")
        os.chmod(tmp, 0o444)
        os.replace(tmp, dest)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)
    return "stored"


def put(files, manifest_path, store=None, root=ROOT, producer=None, commit=None, exit_code=None,
        with_digest=False):
    """store precedence: explicit, $PHYSPROOF_EVIDENCE_STORE, the manifest's own, the default."""
    existing = read_manifest(manifest_path) if Path(manifest_path).exists() else None
    store = resolve_store(store, root, existing)
    manifest = existing if existing is not None else new_manifest(store, root)
    entries = manifest.setdefault("entries", [])
    results = []
    for f in files:
        f = Path(f)
        if not f.is_file():
            raise EvidenceError(f"not a regular file: {f}")
        sha, size = hash_file(f)
        status = store_blob(f, sha, store)
        original, outside = rel_or_name(f, root)
        if any(e.get("sha256") == sha and e.get("original_path") == original for e in entries):
            results.append({"original_path": original, "sha256": sha, "bytes": size,
                            "status": "already recorded", "blob": status})
            continue
        entry = {"sha256": sha, "bytes": size, "original_path": original,
                 "producer_command": producer, "commit": commit, "exit_code": exit_code,
                 "recorded_at": utc()}
        if outside:
            entry["outside_repository"] = True
        same = next((e for e in entries if e.get("sha256") == sha), None)
        if same:
            entry["identical_to"] = same["original_path"]
        if with_digest:
            entry["digest"] = digest_log(f, exit_code, producer)
        entries.append(entry)
        results.append({"original_path": original, "sha256": sha, "bytes": size,
                        "status": "recorded", "blob": status,
                        "identical_to": entry.get("identical_to")})
    write_json_atomic(manifest_path, manifest)
    return results


def read_manifest(path):
    path = Path(path)
    try:
        manifest = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        raise EvidenceError(f"cannot read manifest {path}: {exc}")
    if not isinstance(manifest, dict) or manifest.get("schema") != MANIFEST_SCHEMA:
        raise EvidenceError(f"{path} is not an {MANIFEST_SCHEMA} manifest")
    for e in manifest.get("entries", []):
        if not re.fullmatch(r"[0-9a-f]{64}", str(e.get("sha256", ""))) or not isinstance(e.get("bytes"), int):
            raise EvidenceError(f"{path}: malformed entry {e.get('original_path')!r}")
    return manifest


def verify(manifest_path, store=None, root=ROOT):
    manifest = read_manifest(manifest_path)
    store = resolve_store(store, root, manifest)
    rows, seen = [], {}
    for e in manifest.get("entries", []):
        sha = e["sha256"]
        if sha not in seen:
            blob = store / sha
            if not blob.is_file():
                seen[sha] = "missing"
            else:
                got, size = hash_file(blob)
                seen[sha] = "ok" if got == sha and size == e["bytes"] else "corrupt"
        rows.append({"original_path": e["original_path"], "sha256": sha, "bytes": e["bytes"],
                     "status": seen[sha]})
    problems = [r for r in rows if r["status"] != "ok"]
    return {"manifest": str(manifest_path), "store": str(store), "entries": len(rows),
            "blobs": len(seen), "ok": sum(1 for s in seen.values() if s == "ok"),
            "problems": problems, "rows": rows}


def is_remote(dest):
    """host:path, user@host:path or rsync:// targets go to rsync; never implied."""
    return (not Path(dest).exists()
            and re.match(r"^(rsync://|(?:[\w.\-]+@)?[\w.\-]+:(?!//))", dest) is not None)


def mirror(manifest_path, dest, store=None, root=ROOT, dry_run=False):
    manifest = read_manifest(manifest_path)
    store = resolve_store(store, root, manifest)
    shas = sorted({e["sha256"] for e in manifest.get("entries", [])})
    stats = {"dest": dest, "blobs": len(shas), "copied": 0, "skipped": 0, "missing": [],
             "remote": is_remote(dest), "dry_run": dry_run}
    present = [s for s in shas if (store / s).is_file()]
    stats["missing"] = [s for s in shas if s not in present]
    if stats["remote"]:
        if shutil.which("rsync") is None:
            raise EvidenceError("rsync is required for a remote destination")
        if present:
            with tempfile.NamedTemporaryFile("w", prefix="evidence-mirror-", suffix=".list") as lst:
                lst.write("\n".join(present) + "\n")
                lst.flush()
                cmd = ["rsync", "-a", "--ignore-existing", "--files-from", lst.name,
                       str(store) + "/", dest.rstrip("/") + "/"]
                if dry_run:
                    cmd.insert(1, "--dry-run")
                p = subprocess.run(cmd)
                if p.returncode:
                    raise EvidenceError(f"rsync exited {p.returncode}")
        # rsync --ignore-existing decides per blob; the count is what was offered.
        stats["copied"] = len(present)
        stats["note"] = "remote: 'copied' counts blobs offered to rsync --ignore-existing"
        return stats
    dest_dir = Path(dest)
    if not dry_run:
        dest_dir.mkdir(parents=True, exist_ok=True)
    for sha in present:
        target = dest_dir / sha
        if target.is_file() and hash_file(target)[0] == sha:
            stats["skipped"] += 1
            continue
        if not dry_run:
            store_blob(store / sha, sha, dest_dir)
        stats["copied"] += 1
    return stats


# ── guard ────────────────────────────────────────────────────────────────────

def load_allowlist(root=ROOT, explicit=None):
    path = Path(explicit) if explicit else Path(root) / ALLOWLIST_REL
    if not path.is_file():
        return []
    return [l.strip() for l in path.read_text(encoding="utf-8").splitlines()
            if l.strip() and not l.lstrip().startswith("#")]


def candidates_staged(root):
    try:
        names = git(root, "diff", "--cached", "--name-only", "--diff-filter=ACMR", "-z")
        added = set(git(root, "diff", "--cached", "--name-only", "--diff-filter=A", "-z").split("\0"))
    except EvidenceError:
        # Unborn branch: everything in the index is new.
        names = git(root, "ls-files", "--cached", "-z")
        added = set(names.split("\0"))
    rows = []
    for p in (n for n in names.split("\0") if n):
        try:
            size = int(git(root, "cat-file", "-s", f":{p}").strip())
        except (EvidenceError, ValueError):
            continue
        rows.append({"path": p, "bytes": size, "new": p in added})
    return rows


def candidates_tracked(root):
    rows = []
    for rec in git(root, "ls-tree", "-r", "-l", "-z", "HEAD").split("\0"):
        if not rec or "\t" not in rec:
            continue
        meta, path = rec.split("\t", 1)
        parts = meta.split()
        if len(parts) < 4 or parts[1] != "blob":
            continue
        rows.append({"path": path, "bytes": int(parts[3]), "new": False})
    return rows


def _tracked_at_head(root, rel):
    try:
        git(root, "cat-file", "-e", f"HEAD:{rel}")
        return True
    except EvidenceError:
        return False


def candidates_paths(paths, root):
    rows = []
    for raw in paths:
        p = Path(raw)
        files = [p]
        if p.is_dir():
            files = sorted(q for q in p.rglob("*") if q.is_file() and ".git" not in q.parts)
        for f in files:
            if not f.is_file():
                raise EvidenceError(f"no such file: {f}")
            rel, outside = rel_or_name(f, root)
            if outside:
                rel = str(f)
            new = ("/" not in rel and rel.lower().endswith(".log") and not outside
                   and not _tracked_at_head(root, rel))
            rows.append({"path": rel, "bytes": f.stat().st_size, "new": new})
    return rows


def evaluate(candidate, allow_patterns=()):
    """One finding per path, most specific rule first; None when nothing applies.

    An allowlisted path that a rule would have caught is returned non-blocking so
    the report still shows what the exemption covered."""
    finding = _rule(candidate)
    if finding is None:
        return None
    rel = finding["path"]
    name = PurePosixPath(rel).name
    if any(fnmatch.fnmatchcase(rel, pat) or fnmatch.fnmatchcase(name, pat) for pat in allow_patterns):
        finding.update(blocking=False, allowlisted=True)
    return finding


def _rule(candidate):
    rel = candidate["path"]
    size = candidate["bytes"]
    name = PurePosixPath(rel).name
    lower = name.lower()
    suggest_put = f"python3 scripts/evidence-receipt.py put {rel} --manifest META/<topic>/evidence.manifest.json"
    if lower.endswith(ARCHIVE_SUFFIXES):
        return {"path": rel, "bytes": size, "rule": "closed-archive", "blocking": True,
                "message": "closed archive or compiled artifact: git cannot delta it and the tree "
                           "already holds what it copies (RECORDS-03)",
                "fix": [suggest_put, "cite commit + path + sha256 in the README instead"]}
    if rel.startswith("META/") and not lower.endswith(".md"):
        raw = lower.endswith(RAW_LOG_SUFFIXES) or "console" in lower
        if raw and size > RAW_LOG_CAP:
            return {"path": rel, "bytes": size, "rule": "meta-raw-log", "blocking": True,
                    "message": f"raw log of {human(size)} under META/ (cap {human(RAW_LOG_CAP)}): "
                               "commit a digest, store the bytes (RECORDS-01)",
                    "fix": [f"python3 scripts/evidence-receipt.py digest-log {rel} --exit-code <N> "
                            f"--command '<producer>' --output {rel}.digest.json", suggest_put]}
        if size > META_FILE_CAP:
            return {"path": rel, "bytes": size, "rule": "meta-large-file", "blocking": True,
                    "message": f"{human(size)} non-.md file under META/ (cap {human(META_FILE_CAP)}): "
                               "cite commit + path + sha256 or store the bytes (FOOTPRINT-02)",
                    "fix": [suggest_put]}
    elif "/" not in rel and lower.endswith(".log") and candidate.get("new"):
        return {"path": rel, "bytes": size, "rule": "new-root-log", "blocking": True,
                "message": "new root-level log: .gitignore already classes build/deploy console "
                           "logs as scratch (RECORDS-06)",
                "fix": [f"python3 scripts/evidence-receipt.py digest-log {rel} --output META/<topic>/{name}.digest.json",
                        suggest_put]}
    return None


def guard(candidates, allow_patterns=()):
    findings = [f for f in (evaluate(c, allow_patterns) for c in candidates) if f]
    return {"checked": len(candidates),
            "findings": [f for f in findings if f["blocking"]],
            "allowlisted": [f["path"] for f in findings if not f["blocking"]],
            "override": os.environ.get(OVERRIDE_ENV) == "1"}


def render_guard(report, mode):
    lines = []
    findings = report["findings"]
    if not findings:
        lines.append(f"evidence guard: {report['checked']} {mode} file(s) checked, nothing to flag")
    else:
        lines.append(f"evidence guard: {len(findings)} of {report['checked']} {mode} file(s) would "
                     "commit raw evidence or archives (docs/META-CONVENTION.md)")
        for f in findings:
            lines.append(f"  {f['path']}  [{human(f['bytes'])}]  {f['rule']}: {f['message']}")
            lines += [f"      -> {fix}" for fix in f.get("fix", [])]
        lines.append("  Existing records are untouched; only the files listed above were examined.")
        lines.append(f"  Deliberate exception: {OVERRIDE_ENV}=1 (say why in the commit message), or a glob "
                     f"line in {ALLOWLIST_REL}.")
        if report["override"]:
            lines.append(f"  {OVERRIDE_ENV}=1 is set: reporting only, not blocking.")
    if report["allowlisted"]:
        lines.append("  allowlisted: " + ", ".join(report["allowlisted"]))
    return "\n".join(lines)


def run_guard(args):
    root = Path(args.root)
    if args.staged:
        mode, rows = "staged", candidates_staged(root)
    elif args.tracked:
        mode, rows = "tracked", candidates_tracked(root)
    elif args.paths:
        mode, rows = "given", candidates_paths(args.paths, root)
    else:
        raise EvidenceError("guard needs --staged, --tracked or at least one path")
    report = guard(rows, load_allowlist(root, args.allowlist))
    report["mode"] = mode
    print(json.dumps(report, indent=2) if args.json else render_guard(report, mode))
    return 0 if not report["findings"] or report["override"] else 1


# ── self-test ────────────────────────────────────────────────────────────────

FIXTURE_LOG = (
    "✔ [0/3] Ran PhysProof:extraDep\n"
    "⚠ [1/3] Built PhysProof.A\n"
    "warning: PhysProof/A.lean:10:100: This line exceeds the 100 character limit, please shorten it!\n"
    "warning: PhysProof/A.lean:12:100: This line exceeds the 100 character limit, please shorten it!\n"
    "warning: PhysProof/A.lean:574:8: declaration uses `sorry`\n"
    "warning: PhysProof/B.lean:1:1: declaration uses 'sorry'\n"
    "warning: PhysProof/B.lean:2:1: declaration uses ‘sorry’\n"
    "warning: PhysProof/A.lean:183:35: unused variable `n`\n"
    "PhysProof/C.lean:3:2: error: unsolved goals\n"
    "error: Lean exited with code 1\n"
    "Foo depends on axioms: [propext, sorryAx]\n"
    "Build completed successfully (3 jobs).\n")


def self_test():
    """Fixture run in a temporary directory; the repository is never written."""
    results = []

    def check(name, ok, detail=""):
        results.append(bool(ok))
        print(f"  [{'PASS' if ok else 'FAIL'}] {name}" + ("" if ok or not detail else f": {detail}"))

    with tempfile.TemporaryDirectory(prefix="evidence-receipt-selftest-") as td:
        root = Path(td) / "repo"
        probe = root / "META" / "probe"
        probe.mkdir(parents=True)
        log = probe / "build.log"
        log.write_text(FIXTURE_LOG, encoding="utf-8")
        d1 = digest_log(log, exit_code=0, command="bash scripts/lake-build.sh")
        os.utime(log, (0, 0))
        d2 = digest_log(log, exit_code=0, command="bash scripts/lake-build.sh")
        check("digest is deterministic", json.dumps(d1, sort_keys=True) == json.dumps(d2, sort_keys=True))
        c = d1["counts"]
        check("digest counts the three Lean sorry spellings", c["sorry_warnings"] == 3, str(c))
        check("digest counts error and warning lines", c["error_lines"] == 2 and c["warning_lines"] == 6, str(c))
        check("digest notes sorryAx mentions", c["sorryax_mentions"] == 1, str(c))
        top = d1["files"]["top"]
        check("digest ranks files by diagnostics", top and top[0]["file"] == "PhysProof/A.lean"
              and top[0]["warnings"] == 4 and top[0]["sorry_warnings"] == 1, json.dumps(top))
        check("digest attributes the lean-style error line", any(r["file"] == "PhysProof/C.lean"
              and r["errors"] == 1 for r in top), json.dumps(top))
        check("digest groups warning kinds", d1["warnings_by_kind"][0]["kind"] == "declaration uses `sorry`"
              and d1["warnings_by_kind"][0]["count"] == 3, json.dumps(d1["warnings_by_kind"]))
        check("digest keeps head, tail and the lake summary", d1["head"][0].startswith("✔ [0/3]")
              and d1["tail"][-1].startswith("Build completed") and d1["lake_jobs"] == 3)
        check("digest sha256 matches the raw bytes", d1["log"]["sha256"] == hashlib.sha256(log.read_bytes()).hexdigest())

        store = root / STORE_REL
        manifest = probe / "evidence.manifest.json"
        twin = probe / "build-copy.out"
        shutil.copyfile(log, twin)
        res = put([log, twin], manifest, store, root, producer="fixture", commit="0" * 40, exit_code=0)
        m = json.loads(manifest.read_text())
        check("identical bytes are stored once", len([p for p in store.iterdir() if not p.name.startswith(".")]) == 1)
        check("manifest records both paths, second marked identical_to",
              len(m["entries"]) == 2 and m["entries"][1].get("identical_to") == "META/probe/build.log"
              and res[0]["status"] == "recorded", json.dumps(res))
        check("manifest store path is repository-relative", m["store"] == STORE_REL, m["store"])
        again = put([log], manifest, store, root)
        m = json.loads(manifest.read_text())
        check("re-putting the same bytes adds no entry", len(m["entries"]) == 2
              and again[0]["status"] == "already recorded", json.dumps(again))
        sha = m["entries"][0]["sha256"]
        check("verify passes on an intact store", not verify(manifest, store, root)["problems"])
        blob = store / sha
        os.chmod(blob, 0o644)
        blob.write_bytes(b"tampered")
        v = verify(manifest, store, root)
        check("verify reports a corrupt blob", v["problems"] and v["rows"][0]["status"] == "corrupt")
        blob.unlink()
        v = verify(manifest, store, root)
        check("verify reports a missing blob", v["problems"] and v["rows"][0]["status"] == "missing")
        restored = put([log], manifest, store, root)
        check("put restores a missing blob without a new entry", restored[0]["blob"] == "stored"
              and restored[0]["status"] == "already recorded"
              and not verify(manifest, store, root)["problems"])
        dest = Path(td) / "mirror"
        s1 = mirror(manifest, str(dest), store, root)
        s2 = mirror(manifest, str(dest), store, root)
        check("mirror copies each blob once and is idempotent", s1["copied"] == 1 and s2["copied"] == 0
              and s2["skipped"] == 1 and (dest / sha).is_file(), json.dumps([s1, s2]))
        check("mirror never treats a plain local path as remote", not is_remote(str(dest))
              and is_remote("legion-cachy:/srv/evidence") and is_remote("user@host:evidence"))

        (probe / "full-build.log").write_bytes(b"x" * (RAW_LOG_CAP + 1))
        (probe / "small.log").write_bytes(b"ok\n")
        (probe / "evidence.tar.gz").write_bytes(b"\x1f\x8b")
        (probe / "snapshot.json").write_bytes(b"{}" * (META_FILE_CAP // 2 + 1))
        (probe / "aggregate.md").write_bytes(b"#" * (META_FILE_CAP + 1))
        (root / "PhysProof").mkdir()
        (root / "PhysProof" / "X.olean").write_bytes(b"olean")
        (root / ".sorry-db").write_bytes(b"{}" * (META_FILE_CAP + 1))
        (root / ".signature-registry").write_bytes(b"{}" * (META_FILE_CAP + 1))
        (root / "dashboard").mkdir()
        (root / "dashboard" / "bundle.js").write_bytes(b";" * (META_FILE_CAP + 1))
        rows = candidates_paths([str(probe), str(root / "PhysProof"), str(root / ".sorry-db"),
                                 str(root / ".signature-registry"), str(root / "dashboard")], root)
        rules = {f["path"]: f["rule"] for f in guard(rows)["findings"]}
        check("guard flags raw META logs over the cap", rules.get("META/probe/full-build.log") == "meta-raw-log", str(rules))
        check("guard flags large non-.md META files", rules.get("META/probe/snapshot.json") == "meta-large-file", str(rules))
        check("guard flags archives and compiled artifacts anywhere",
              rules.get("META/probe/evidence.tar.gz") == "closed-archive"
              and rules.get("PhysProof/X.olean") == "closed-archive", str(rules))
        check("guard leaves small logs, authored .md and non-META stores alone",
              not {"META/probe/small.log", "META/probe/aggregate.md", "META/probe/build.log",
                   ".sorry-db", ".signature-registry", "dashboard/bundle.js"} & set(rules), str(rules))
        allow = guard(rows, ["META/probe/*.tar.gz"])
        check("allowlist globs skip a path and report it",
              "META/probe/evidence.tar.gz" not in {f["path"] for f in allow["findings"]}
              and allow["allowlisted"] == ["META/probe/evidence.tar.gz"])
        saved = os.environ.get(OVERRIDE_ENV)
        os.environ[OVERRIDE_ENV] = "1"
        try:
            overridden = guard(rows)
            check("override env reports but does not block", overridden["override"] is True
                  and overridden["findings"])
        finally:
            if saved is None:
                del os.environ[OVERRIDE_ENV]
            else:
                os.environ[OVERRIDE_ENV] = saved

        try:
            env = dict(os.environ, GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1",
                       GIT_OPTIONAL_LOCKS="0")
            for args in (["init", "-q"], ["add", ".sorry-db"], ["commit", "-q", "-m", "fixture"]):
                subprocess.run(["git", "-c", "user.name=fixture", "-c", "user.email=fixture@example.invalid",
                                "-c", "commit.gpgsign=false", *args], cwd=root, check=True,
                               capture_output=True, env=env)
            (root / ".old-build.log").write_bytes(b"old\n")
            subprocess.run(["git", "-c", "user.name=fixture", "-c", "user.email=fixture@example.invalid",
                            "-c", "commit.gpgsign=false", "add", ".old-build.log"], cwd=root, check=True,
                           capture_output=True, env=env)
            subprocess.run(["git", "-c", "user.name=fixture", "-c", "user.email=fixture@example.invalid",
                            "-c", "commit.gpgsign=false", "commit", "-q", "-m", "old log"], cwd=root,
                           check=True, capture_output=True, env=env)
            (root / ".new-build.log").write_bytes(b"new\n")
            (root / ".old-build.log").write_bytes(b"old, edited\n")
            subprocess.run(["git", "add", ".new-build.log", ".old-build.log", "META/probe/evidence.tar.gz"],
                           cwd=root, check=True, capture_output=True, env=env)
            staged = {f["path"]: f["rule"] for f in guard(candidates_staged(root))["findings"]}
            check("staged mode flags a new root log and a staged archive, not an edited tracked log",
                  staged.get(".new-build.log") == "new-root-log"
                  and staged.get("META/probe/evidence.tar.gz") == "closed-archive"
                  and ".old-build.log" not in staged, str(staged))
            given = {f["path"]: f["rule"] for f in guard(candidates_paths(
                [str(root / ".new-build.log"), str(root / ".old-build.log")], root))["findings"]}
            check("path mode asks HEAD whether a root log is new", given == {".new-build.log": "new-root-log"}, str(given))
            tracked = guard(candidates_tracked(root))
            check("tracked mode scans HEAD blobs by size without a checkout",
                  tracked["checked"] == 2 and not tracked["findings"], json.dumps(tracked))
        except (subprocess.CalledProcessError, OSError) as exc:
            print(f"  [SKIP] git fixture unavailable: {exc}")
    failures = results.count(False)
    print(f"evidence-receipt self-test: {len(results) - failures}/{len(results)} passed")
    return 0 if failures == 0 else 1


# ── CLI ──────────────────────────────────────────────────────────────────────

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=str(ROOT), help="repository root (default: this checkout)")
    ap.add_argument("--self-test", action="store_true", help="fixture run in a temp dir; no repo writes")
    sub = ap.add_subparsers(dest="cmd")

    p = sub.add_parser("digest-log", help="deterministic digest of a build/console log")
    p.add_argument("log")
    p.add_argument("--exit-code", type=int)
    p.add_argument("--command", help="the producer command, recorded verbatim")
    p.add_argument("--json", action="store_true", help="print the digest as JSON instead of text")
    p.add_argument("--output", help="also write the JSON digest here (create-only unless --force)")
    p.add_argument("--force", action="store_true")

    p = sub.add_parser("put", help="store artifacts by sha256 and record them in a manifest")
    p.add_argument("files", nargs="+")
    p.add_argument("--manifest", required=True, help="META/<topic>/evidence.manifest.json")
    p.add_argument("--producer", help="producer command, recorded verbatim")
    p.add_argument("--commit", help="exact source commit the artifact belongs to")
    p.add_argument("--exit-code", type=int)
    p.add_argument("--digest", action="store_true", help="embed a log digest in each entry")
    p.add_argument("--store", help=f"blob store (default ${STORE_ENV} or {STORE_REL})")
    p.add_argument("--json", action="store_true")

    p = sub.add_parser("verify", help="re-hash the blobs a manifest references")
    p.add_argument("--manifest", required=True)
    p.add_argument("--store")
    p.add_argument("--json", action="store_true")

    p = sub.add_parser("mirror", help="copy referenced blobs to a local dir or explicit rsync target")
    p.add_argument("--manifest", required=True)
    p.add_argument("--dest", required=True, help="local directory, host:path, user@host:path or rsync://")
    p.add_argument("--store")
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--json", action="store_true")

    p = sub.add_parser("guard", help="report files the META convention keeps out of git")
    p.add_argument("paths", nargs="*")
    p.add_argument("--staged", action="store_true", help="examine the index (pre-commit use)")
    p.add_argument("--tracked", action="store_true", help="examine every blob at HEAD (works in sparse checkouts)")
    p.add_argument("--allowlist", help=f"glob file (default {ALLOWLIST_REL} when present)")
    p.add_argument("--json", action="store_true")

    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    if not args.cmd:
        ap.print_help()
        return 2
    root = Path(args.root)
    if args.cmd == "digest-log":
        d = digest_log(args.log, args.exit_code, args.command)
        if args.output:
            out = Path(args.output)
            if out.exists() and not args.force:
                raise EvidenceError(f"{out} exists; receipts are create-only (pass --force to overwrite)")
            write_json_atomic(out, d)
        print(json.dumps(d, indent=2, ensure_ascii=False) if args.json else render_digest(d))
        if args.output and not args.json:
            print(f"digest written: {args.output}")
        return 0
    if args.cmd == "put":
        store = resolve_store(args.store, root)
        res = put(args.files, args.manifest, store, root, args.producer, args.commit, args.exit_code, args.digest)
        if args.json:
            print(json.dumps({"manifest": args.manifest, "store": str(store), "results": res}, indent=2))
        else:
            for r in res:
                extra = f"  (identical to {r['identical_to']})" if r.get("identical_to") else ""
                print(f"{r['status']:<16} {r['sha256'][:12]}  {human(r['bytes']):>10}  {r['original_path']}{extra}")
            print(f"manifest: {args.manifest}  store: {store}")
        return 0
    if args.cmd == "verify":
        v = verify(args.manifest, args.store, root)
        if args.json:
            print(json.dumps(v, indent=2))
        else:
            for r in v["problems"]:
                print(f"{r['status']:<8} {r['sha256']}  {r['original_path']}")
            print(f"verify: {v['ok']}/{v['blobs']} blob(s) intact for {v['entries']} entr(ies) in {v['manifest']}"
                  f"  store: {v['store']}")
        return 0 if not v["problems"] else 1
    if args.cmd == "mirror":
        s = mirror(args.manifest, args.dest, args.store, root, args.dry_run)
        print(json.dumps(s, indent=2) if args.json else
              f"mirror: {s['copied']} copied, {s['skipped']} already present, {len(s['missing'])} missing "
              f"from the store -> {s['dest']}{' (dry run)' if s['dry_run'] else ''}")
        return 0 if not s["missing"] else 1
    if args.cmd == "guard":
        return run_guard(args)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except EvidenceError as exc:
        print(f"evidence-receipt: {exc}", file=sys.stderr)
        sys.exit(2)
