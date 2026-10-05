#!/usr/bin/env python3
"""Three-way declaration map for the s913 Mac-seat merge.

For every Lean file changed on either side since the merge base, extract the
declarations (namespace-qualified, best effort) at base / ours / theirs and
classify them.  Signature text is the declaration header up to the first
`:=` / `where` / `|` line, whitespace-normalised, so "same name, same
statement" can be told apart from "same name, different statement".

Usage: decl_map.py BASE OURS THEIRS > decl-map.json
Heuristic (regex, not the Lean parser): good for collision triage, not proof.
"""
import json, re, subprocess, sys

BASE, OURS, THEIRS = sys.argv[1:4]
REPO = "/home/mischa/projects/PhysProof"

DECL = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*"
    r"(?:(?:private|protected|noncomputable|unsafe|partial|nonrec|public|scoped|local)\s+)*"
    r"(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque)\s+"
    r"([^\s:({\[]+)")
NS = re.compile(r"^\s*namespace\s+(\S+)")
SEC = re.compile(r"^\s*(?:noncomputable\s+)?section(?:\s+(\S+))?\s*$")
END = re.compile(r"^\s*end(?:\s+(\S+))?\s*$")


def git_show(ref, path):
    r = subprocess.run(["git", "-C", REPO, "show", f"{ref}:{path}"],
                       capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None


def strip_comments(text):
    """Remove /- ... -/ block comments (nested) and -- line comments."""
    out, i, depth, n = [], 0, 0, len(text)
    while i < n:
        if text.startswith("/-", i):
            depth += 1; i += 2; continue
        if depth and text.startswith("-/", i):
            depth -= 1; i += 2; continue
        if depth:
            if text[i] == "\n":
                out.append("\n")
            i += 1; continue
        if text.startswith("--", i):
            while i < n and text[i] != "\n":
                i += 1
            continue
        out.append(text[i]); i += 1
    return "".join(out)


def decls(text):
    if text is None:
        return {}
    lines = strip_comments(text).split("\n")
    stack, res, i = [], {}, 0
    while i < len(lines):
        ln = lines[i]
        m = NS.match(ln)
        if m:
            stack.append(("ns", m.group(1))); i += 1; continue
        m = SEC.match(ln)
        if m:
            stack.append(("sec", m.group(1) or "")); i += 1; continue
        m = END.match(ln)
        if m and stack:
            stack.pop(); i += 1; continue
        m = DECL.match(ln)
        if m:
            kind, name = m.group(1), m.group(2)
            if kind == "instance" and name in (":", ""):
                i += 1; continue
            sig, j = [], i
            while j < len(lines) and j < i + 80:
                s = lines[j]
                cut = None
                for tok in (":=", " where", "\n"):
                    k = s.find(tok) if tok != "\n" else -1
                    if k >= 0:
                        cut = k if cut is None else min(cut, k)
                if s.lstrip().startswith("|") and j > i:
                    break
                if cut is not None:
                    sig.append(s[:cut]); break
                sig.append(s); j += 1
            ns = ".".join(n for k, n in stack if k == "ns")
            full = name if name.startswith("_root_.") else (f"{ns}.{name}" if ns else name)
            full = full.replace("_root_.", "")
            res[full] = {"kind": kind, "line": i + 1,
                         "sig": " ".join(" ".join(sig).split())}
        i += 1
    return res


def changed(a, b):
    r = subprocess.run(["git", "-C", REPO, "diff", "--name-only", a, b, "--", "*.lean"],
                       capture_output=True, text=True)
    return set(x for x in r.stdout.split("\n") if x.startswith("PhysProof"))

files = sorted(changed(BASE, OURS) | changed(BASE, THEIRS))
out = {"files": {}, "cross_file_collisions": []}
added_ours, added_theirs = {}, {}
for f in files:
    b, o, t = (decls(git_show(r, f)) for r in (BASE, OURS, THEIRS))
    ent = {"n_base": len(b), "n_ours": len(o), "n_theirs": len(t)}
    ao = {k: v for k, v in o.items() if k not in b}
    at = {k: v for k, v in t.items() if k not in b}
    for k in ao: added_ours.setdefault(k, []).append(f)
    for k in at: added_theirs.setdefault(k, []).append(f)
    both = sorted(set(ao) & set(at))
    ent["added_ours_only"] = sorted(set(ao) - set(at))
    ent["added_theirs_only"] = {k: at[k] for k in sorted(set(at) - set(ao))}
    ent["added_both_same_sig"] = [k for k in both if ao[k]["sig"] == at[k]["sig"]]
    ent["added_both_diff_sig"] = {k: {"ours": ao[k], "theirs": at[k]} for k in both
                                  if ao[k]["sig"] != at[k]["sig"]}
    ent["removed_ours"] = sorted(k for k in b if k not in o)
    ent["removed_theirs"] = sorted(k for k in b if k not in t)
    ent["sig_changed_ours"] = sorted(k for k in b if k in o and o[k]["sig"] != b[k]["sig"])
    ent["sig_changed_theirs"] = sorted(k for k in b if k in t and t[k]["sig"] != b[k]["sig"])
    ent["kind_changed_ours"] = {k: [b[k]["kind"], o[k]["kind"]] for k in b
                                if k in o and o[k]["kind"] != b[k]["kind"]}
    ent["kind_changed_theirs"] = {k: [b[k]["kind"], t[k]["kind"]] for k in b
                                  if k in t and t[k]["kind"] != b[k]["kind"]}
    out["files"][f] = ent
for k, fs in added_theirs.items():
    if k in added_ours and set(added_ours[k]) != set(fs):
        out["cross_file_collisions"].append({"name": k, "ours_in": added_ours[k], "theirs_in": fs})
json.dump(out, sys.stdout, indent=1)
