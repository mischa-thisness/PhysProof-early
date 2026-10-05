#!/usr/bin/env python3
"""Full-text declaration chunker (L1 unit, s913 Mac merge).

Splits a Lean file into declaration chunks keyed by namespace-qualified name.
A chunk runs from the declaration keyword line to the line before the next
top-level command (declaration, namespace/section/end, open, variable, #cmd,
assert_*, set_option, attribute, docstring or module-doc opener at column 0).
Comments are stripped (nested block + line) BEFORE chunking, so chunk text is
code only; whitespace is normalised.  Also records the raw (with comments)
line span so the docstring can be recovered.

Usage:
  declchunks.py FILE                     -> JSON {name: {kind,line,end,text}}
  declchunks.py --cmp OURS THEIRS        -> report shared/identical/different
"""
import json, re, sys

DECL = re.compile(
    r"^(?:@\[[^\]]*\]\s*)*"
    r"(?:(?:private|protected|noncomputable|unsafe|partial|nonrec|public|scoped|local)\s+)*"
    r"(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque)\s+"
    r"([^\s:({\[]+)")
NS = re.compile(r"^namespace\s+(\S+)")
SEC = re.compile(r"^(?:noncomputable\s+)?section(?:\s+(\S+))?\s*$")
END = re.compile(r"^end(?:\s+(\S+))?\s*$")
BREAK = re.compile(r"^(open|variable|universe|#|assert_|set_option|attribute|export|local|scoped|macro|syntax|notation|example|omit|include|@\[)")


def strip_comments(text):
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


def chunks(path):
    raw = open(path, encoding="utf-8").read()
    lines = strip_comments(raw).split("\n")
    stack, res, order = [], {}, []
    cur = None  # (name, kind, startline, [lines])

    def close(endline):
        nonlocal cur
        if cur is not None:
            name, kind, start, buf = cur
            txt = " ".join(" ".join(buf).split())
            key = name
            k = 2
            while key in res:           # duplicate names in one file (shouldn't happen)
                key = f"{name}#{k}"; k += 1
            res[key] = {"kind": kind, "line": start, "end": endline, "text": txt}
            order.append(key)
            cur = None

    pending_attr = []
    for idx, ln in enumerate(lines):
        lno = idx + 1
        m = NS.match(ln)
        if m:
            close(lno - 1); stack.append(("ns", m.group(1))); continue
        m = SEC.match(ln)
        if m:
            close(lno - 1); stack.append(("sec", m.group(1) or "")); continue
        m = END.match(ln)
        if m and stack:
            close(lno - 1); stack.pop(); continue
        m = DECL.match(ln)
        if m:
            close(lno - 1)
            kind, name = m.group(1), m.group(2)
            ns = ".".join(n for k, n in stack if k == "ns")
            full = name if name.startswith("_root_.") else (f"{ns}.{name}" if ns else name)
            full = full.replace("_root_.", "")
            if kind == "instance" and name in (":", ""):
                full = f"{ns}.<anon-instance@{lno}>"
            cur = (full, kind, lno, pending_attr + [ln])
            pending_attr = []
            continue
        if BREAK.match(ln):
            close(lno - 1)
            if ln.startswith("@["):
                pending_attr = [ln]
            continue
        if cur is not None:
            cur[3].append(ln)
    close(len(lines))
    return res, order


def split_sig_body(txt):
    # signature = up to first top-level ':=' (best effort: first ' := ' or ' where' or ' | ')
    cands = [k for k in (txt.find(":="), txt.find(" where")) if k >= 0]
    if not cands:
        return txt, ""
    k = min(cands)
    return txt[:k].strip(), txt[k:].strip()


if __name__ == "__main__":
    if sys.argv[1] == "--cmp":
        o, oo = chunks(sys.argv[2]); t, to = chunks(sys.argv[3])
        shared = [k for k in oo if k in t]
        ident, sigsame_bodydiff, sigdiff = [], [], []
        for k in shared:
            if o[k]["text"] == t[k]["text"]:
                ident.append(k); continue
            so, bo = split_sig_body(o[k]["text"]); st, bt = split_sig_body(t[k]["text"])
            (sigsame_bodydiff if so == st else sigdiff).append(k)
        out = {
            "n_ours": len(o), "n_theirs": len(t), "n_shared": len(shared),
            "identical_full_text": ident,
            "same_sig_diff_body": sigsame_bodydiff,
            "diff_sig": sigdiff,
            "ours_only": [k for k in oo if k not in t],
            "theirs_only": [k for k in to if k not in o],
            "kinds_shared": {k: [o[k]["kind"], t[k]["kind"]] for k in shared},
            "lines": {k: {"ours": [o[k]["line"], o[k]["end"]], "theirs": [t[k]["line"], t[k]["end"]]} for k in shared},
        }
        json.dump(out, sys.stdout, indent=1, ensure_ascii=False)
    else:
        r, order = chunks(sys.argv[1])
        json.dump({k: r[k] for k in order}, sys.stdout, indent=1, ensure_ascii=False)
