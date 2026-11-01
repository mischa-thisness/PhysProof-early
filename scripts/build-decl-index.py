#!/usr/bin/env python3
"""Build the PhysProof declaration index.

Scans every .lean file under PhysProof/ and records, for each declaration,
its file, line, kind, and namespace-qualified name. The result powers three
dashboard features that previously had no data source:

  1. Universal linkification — a bare theorem name in a journal, heartbeat,
     live-feed message, paper, or glossary entry becomes a click that opens
     the source viewer at the exact line. Declaration names are the most
     common way this project refers to its own source (588 distinct resolvable
     names in the last 40 journals alone) and were the one reference form
     nothing could resolve.
  2. The per-file declaration outline rail in the source viewer.
  3. The Ctrl-K file/declaration palette.

Also folds in two small side-tables that the viewer renders as gutter marks
and badges, both from reports this project already generates:

  - axiom stratification (.axiom-stratification.json)   -> trust level per axiom
  - honest-count detector findings (4 reports)          -> per-line marks

Design notes:
  * Output is ORDERED PER FILE (`o` parallel to `f`), not a flat name map.
    The client builds its own name lookup on load. One structure, no
    duplication, and the outline needs file order anyway.
  * Names are recorded both short and namespace-qualified. Prose references
    are nearly always short; the qualified form disambiguates.
  * Size target: this ships as a LAZY endpoint, never in /api/state (which
    per session 738 was ~55 KB from the 8 MB payload cap).

Usage:
  python3 scripts/build-decl-index.py            # writes .decl-index.json
  python3 scripts/build-decl-index.py --stats    # also print a size report
"""

import glob
import gzip
import json
import os
import re
import sys
from datetime import datetime, timezone

from _lean_decl_re import DECL_PREFIX

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_PATH = os.path.join(PROJECT_ROOT, ".decl-index.json")

# Kind -> single-char code kept in the payload (size matters at 7.8k entries).
KIND_CODE = {
    "theorem": "t",
    "lemma": "l",
    "def": "d",
    "abbrev": "a",
    "structure": "s",
    "class": "c",
    "instance": "i",
    "axiom": "x",
    "inductive": "n",
    "opaque": "o",
    "example": "e",
}

# Lean 4.36 Init/Meta/Defs.lean: isLetterLike / isIdFirst / isIdRest.
# Python's \w both misses Lean's letter-like symbols and accepts characters
# Lean excludes. Keep complete tokens (including escaped name components),
# rather than silently indexing an ASCII prefix such as C from Cφ.
LETTER_LIKE = (
    "\u03b1-\u03ba\u03bc-\u03c9\u0391-\u039f\u03a1\u03a4-\u03a9"
    "\u03ca-\u03fb\u1f00-\u1ffe\u2100-\u214f\U0001d49c-\U0001d59f"
    "\u00c0-\u00d6\u00d8-\u00f6\u00f8-\u00ff\u0100-\u017f"
)
ID_FIRST = "A-Za-z_" + LETTER_LIKE
ID_REST = ID_FIRST + "0-9'!?\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c"
NAME_PART = r"(?:«[^»\n]*»|[" + ID_FIRST + "][" + ID_REST + "]*)"
NAME = NAME_PART + r"(?:\." + NAME_PART + r")*"
# A declaration may have explicit universe parameters (`foo.{u}`).
NAME_END = r"(?=$|[ \t:({\[]|\.\{)"
DECL_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"(" + "|".join(KIND_CODE)
    + r")[ \t]+(" + NAME + r")" + NAME_END
)

# `instance : Foo Bar := ...` is anonymous; only named instances are indexed.
NAMESPACE_RE = re.compile(r"^[ \t]*namespace[ \t]+(" + NAME + r")" + NAME_END)
SECTION_RE = re.compile(r"^[ \t]*(?:noncomputable[ \t]+)?section\b(?:[ \t]+(" + NAME + r"))?")
MUTUAL_RE = re.compile(r"^[ \t]*mutual(?:[ \t]|$)")
END_RE = re.compile(r"^[ \t]*end(?:[ \t]|$)")

# Honest-count detector reports: (filename, findings key, mark code, label).
# Every one of these already carries file+line; the viewer renders them as
# gutter marks beside the sorry marks, so the source view shows all five
# honesty dimensions instead of only the sorry dimension.
DETECTOR_REPORTS = [
    (".conditional-form-report.json", "conditional_form", "cf", "conditional-form"),
    (".axiom-discharge-report.json", "findings", "ad", "axiom-discharge"),
    (".exfalso-vacuous-report.json", "findings", "ev", "exfalso-vacuous"),
    (".unused-hypothesis-report.json", "findings", "uh", "unused-hypothesis"),
]


SCAN_TOKEN_RE = re.compile(r'/-|--|r#*"|"|«|\'')
COMMENT_TOKEN_RE = re.compile(r"/-|-/")
CHAR_RE = re.compile(r"'(?:\\(?:u\{[0-9a-fA-F]+\}|x[0-9a-fA-F]{2}|[^\n])|[^'\\\n])'")
ID_REST_RE = re.compile("[" + ID_REST + "]")


def code_for_scan(text: str) -> str:
    """Blank comments and literals, preserving source offsets and line numbers.

    This index needs multiline/raw strings and escaped identifiers preserved
    correctly. The generic _lean_comments helper ends strings at a newline;
    changing it here would change unrelated honesty detectors' populations.
    This is still a lexical index, not Lean's elaborated declaration census.
    """
    out = []
    pos = 0
    while match := SCAN_TOKEN_RE.search(text, pos):
        start, end = match.span()
        token = match.group()
        out.append(text[pos:start])
        if token == "«":
            # Quotes and comment markers are literal inside escaped names.
            close = text.find("»", end)
            end = len(text) if close < 0 else close + 1
            escaped = text[start:end]
            # Multiline names are outside this line-oriented index. Hide the
            # whole token so its interior cannot invent declarations/scopes.
            out.append("".join("\n" if c == "\n" else " " for c in escaped)
                       if "\n" in escaped else escaped)
            pos = end
            continue
        if token.startswith("r") and start > 0 and (
            ID_REST_RE.fullmatch(text[start - 1]) or text[start - 1] in ".»"
        ):
            # String.toUpper"a\\\"b" ends in r", but that r belongs to an
            # identifier. Preserve the prefix and scan an ordinary string.
            out.append(text[start:end - 1])
            start = end - 1
            token = '"'
        if token == "'":
            # A prime in foo' is part of its identifier, not a char literal.
            char = CHAR_RE.match(text, start) if start == 0 or not ID_REST_RE.fullmatch(text[start - 1]) else None
            if char is None:
                out.append(token)
                pos = end
                continue
            end = char.end()
        elif token == "--":
            close = text.find("\n", end)
            end = len(text) if close < 0 else close
        elif token == "/-":
            # Match the pinned Lean 4.36 parser, not a generic comment lexer:
            # whitespace (Basic.lean) advances past the first content char;
            # /-- and /-! command tokens likewise consume three characters.
            # VericodingTest.lean has /-/--: its third-char slash does NOT
            # begin a nested comment in Lean. Nested openers consume two.
            end = min(len(text), end + 1)
            depth = 1
            while depth:
                comment = COMMENT_TOKEN_RE.search(text, end)
                if comment is None:
                    end = len(text)
                    break
                depth += 1 if comment.group() == "/-" else -1
                end = comment.end()
        elif token.startswith("r"):
            close_token = '"' + token[1:-1]
            close = text.find(close_token, end)
            end = len(text) if close < 0 else close + len(close_token)
        else:
            while end < len(text):
                char = text[end]
                end += 1
                if char == "\\":
                    end = min(len(text), end + 1)
                elif char == '"':
                    break
        out.append("".join("\n" if c == "\n" else " " for c in text[start:end]))
        pos = end
    out.append(text[pos:])
    return "".join(out)


def scan_file(path: str, rel: str, text: str | None = None):
    """Return an ordered list of (line, kindCode, shortName, namespacePrefix)."""
    out = []
    scope_stack = []
    if text is None:
        try:
            with open(path, encoding="utf-8") as source:
                text = source.read()
        except (OSError, UnicodeDecodeError):
            return out
    for lineno, stripped in enumerate(code_for_scan(text).split("\n"), 1):
        if not stripped.strip():
            continue

        ns = NAMESPACE_RE.match(stripped)
        if ns:
            scope_stack.append(("namespace", ns.group(1)))
            continue
        sec = SECTION_RE.match(stripped)
        if sec:
            scope_stack.append(("section", sec.group(1) or ""))
            continue
        if MUTUAL_RE.match(stripped):
            scope_stack.append(("mutual", ""))
            continue
        if END_RE.match(stripped) and scope_stack:
            scope_stack.pop()
            continue

        m = DECL_RE.match(stripped)
        if not m:
            continue
        kind, name = m.group(1), m.group(2)
        # `example` has no name to reference; skip.
        if kind == "example":
            continue
        ns_prefix = ".".join(val for skind, val in scope_stack if skind == "namespace")
        if name.startswith("_root_."):
            ns_prefix = ""
        out.append([lineno, KIND_CODE[kind], name, ns_prefix])
    return out


IMPORT_RE = re.compile(r"^import\s+(PhysProof(?:\.[A-Za-z0-9_']+)*)\s*$")


def scan_imports(path: str, text: str | None = None):
    """PhysProof modules a file imports, as repo-relative .lean paths.

    Every module in this library opens with a `/- @dashboard ... -/` metadata
    block, so the header scan has to track block comments; stopping at the first
    non-import line finds barely half the imports.
    """
    out = []
    depth = 0
    try:
        lines = text.splitlines() if text is not None else open(path, encoding="utf-8")
        for line in lines:
            s = line.strip()
            if depth:
                depth += s.count("/-") - s.count("-/")
                if depth < 0:
                    depth = 0
                continue
            if not s or s.startswith("--"):
                continue
            opens, closes = s.count("/-"), s.count("-/")
            if opens > closes:
                depth = opens - closes
                continue
            if opens:
                continue  # single-line block comment
            m = IMPORT_RE.match(s)
            if m:
                out.append(m.group(1).replace(".", "/") + ".lean")
                continue
            if s.startswith("import "):
                continue  # Mathlib and friends
            # Imports must precede every other declaration in Lean 4, so the
            # first real line ends the header.
            break
        if hasattr(lines, "close"):
            lines.close()
    except (OSError, UnicodeDecodeError):
        pass
    return out


def build_import_graph(files, file_ids, file_texts=None):
    """(imports, importedBy) as fileIdx -> [fileIdx].

    The viewer already linkified forward imports by rewriting the source text;
    nothing ever showed the reverse direction, which is the question a reader
    actually asks ("who leans on this?").
    """
    imports = {}
    imported_by = {}
    for rel in files:
        idx = file_ids[rel]
        deps = []
        txt = (file_texts or {}).get(rel)
        for dep in scan_imports(os.path.join(PROJECT_ROOT, rel), text=txt):
            j = file_ids.get(dep)
            if j is None or j == idx:
                continue
            deps.append(j)
            imported_by.setdefault(str(j), []).append(idx)
        if deps:
            imports[str(idx)] = deps
    return imports, imported_by


SESSION_RE = re.compile(r"\b(?:s|session[ -])([0-9]{1,4})\b", re.IGNORECASE)


def build_provenance(file_ids, limit=6000):
    """fileIdx -> [unixTime, sessionNumber|0, subject] for the newest commit.

    One `git log --name-only` walk rather than 342 per-file invocations.
    """
    import subprocess

    try:
        raw = subprocess.run(
            ["git", "log", "--format=@@@%ct|%s", "--name-only", "-n", str(limit)],
            cwd=PROJECT_ROOT, capture_output=True, text=True, timeout=120,
        ).stdout
    except (OSError, subprocess.SubprocessError):
        return {}

    out = {}
    ts, subject = 0, ""
    for line in raw.split("\n"):
        if line.startswith("@@@"):
            head = line[3:]
            t, _, subject = head.partition("|")
            try:
                ts = int(t)
            except ValueError:
                ts = 0
            continue
        rel = line.strip()
        if not rel or rel not in file_ids:
            continue
        key = str(file_ids[rel])
        if key in out:
            continue  # newest wins; the log is already newest-first
        m = SESSION_RE.search(subject)
        out[key] = [ts, int(m.group(1)) if m else 0, subject[:120]]
    return out


def load_json(rel_name):
    p = os.path.join(PROJECT_ROOT, rel_name)
    if not os.path.exists(p):
        return None
    try:
        with open(p, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def build_marks(file_ids):
    """Per-file honest-count detector findings: fileIdx -> [[line, code, name]]."""
    marks = {}
    for report_name, key, code, _label in DETECTOR_REPORTS:
        data = load_json(report_name)
        if not data:
            continue
        for finding in data.get(key) or []:
            f = (finding.get("file") or "").lstrip("./")
            line = finding.get("line")
            if not f or not line:
                continue
            idx = file_ids.get(f)
            if idx is None:
                continue
            name = finding.get("name") or finding.get("theorem") or ""
            marks.setdefault(str(idx), []).append([line, code, name])
    return marks


def build_axioms(file_ids):
    """Axiom name -> [fileIdx, line, trustLevel, levelName].

    The project's whole discipline is axiom cleanliness; the viewer badges
    each axiom declaration with its stratification level so a reader can see
    what a file rests on without leaving the page.
    """
    data = load_json(".axiom-stratification.json")
    if not data:
        return {}
    out = {}
    for ax in data.get("axioms") or []:
        name = ax.get("name")
        f = (ax.get("file") or "").lstrip("./")
        if not name or not f:
            continue
        idx = file_ids.get(f)
        if idx is None:
            continue
        out[name] = [idx, ax.get("line") or 0, ax.get("level"), ax.get("level_name") or ""]
    return out


def main():
    os.chdir(PROJECT_ROOT)
    lean_files = sorted(glob.glob("PhysProof/**/*.lean", recursive=True))
    root = "PhysProof.lean"
    if os.path.exists(root):
        lean_files.append(root)

    files = []
    outlines = []
    file_ids = {}
    file_texts = {}
    # Namespace prefixes are highly repetitive across 8k declarations, so they
    # live in a shared table and each decl carries an index. Storing the full
    # qualified name inline instead costs ~300 KB raw / 30 KB gzipped.
    ns_table = {}
    for rel in lean_files:
        full_p = os.path.join(PROJECT_ROOT, rel)
        try:
            txt = open(full_p, encoding="utf-8").read()
        except (OSError, UnicodeDecodeError):
            txt = ""
        file_texts[rel] = txt
        decls = []
        for lineno, kind, name, ns in scan_file(full_p, rel, text=txt):
            if ns:
                if ns not in ns_table:
                    ns_table[ns] = len(ns_table)
                decls.append([lineno, kind, name, ns_table[ns]])
            else:
                decls.append([lineno, kind, name])
        file_ids[rel] = len(files)
        files.append(rel)
        outlines.append(decls)

    imports, imported_by = build_import_graph(files, file_ids, file_texts=file_texts)

    payload = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "f": files,
        "ns": sorted(ns_table, key=ns_table.get),
        "o": outlines,
        "marks": build_marks(file_ids),
        "axioms": build_axioms(file_ids),
        "imports": imports,
        "importedBy": imported_by,
        "prov": build_provenance(file_ids),
    }

    blob = json.dumps(payload, separators=(",", ":"))
    tmp_path = OUT_PATH + ".tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(blob)
    os.replace(tmp_path, OUT_PATH)

    total_decls = sum(len(o) for o in outlines)
    gz = len(gzip.compress(blob.encode()))
    print(
        f"decl-index: {total_decls} declarations across {len(files)} files "
        f"({len(blob) // 1024} KB raw, {gz // 1024} KB gzipped) -> {OUT_PATH}"
    )
    if "--stats" in sys.argv:
        by_kind = {}
        for o in outlines:
            for d in o:
                by_kind[d[1]] = by_kind.get(d[1], 0) + 1
        inv = {v: k for k, v in KIND_CODE.items()}
        for code, n in sorted(by_kind.items(), key=lambda kv: -kv[1]):
            print(f"  {inv.get(code, code):<10} {n}")
        print(f"  detector marks: {sum(len(v) for v in payload['marks'].values())}")
        print(f"  axioms:         {len(payload['axioms'])}")
        print(f"  import edges:   {sum(len(v) for v in payload['imports'].values())}")
        print(f"  provenance:     {len(payload['prov'])}/{len(files)} files")


if __name__ == "__main__":
    main()
