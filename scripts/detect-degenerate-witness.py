#!/usr/bin/env python3
"""
detect-degenerate-witness.py — Dual-mode detector for DEGENERATE-WITNESS
escapes: closures (or closable statements) whose witness is a trivial
object the statement never intended — `fun _ => PEmpty` inhabiting a
Sigma-type, a constant lambda `fun _ => 1` inhabiting an abstract
function existential, or a registered stub structure (`trivialOSTheory`)
inhabiting a bare `∃ os : OSTheory`.

This is the honest-count dimension that the four existing detectors miss:
a theorem can be closed with a witness that typechecks and is neither
vacuous (`True`), conditional-form, axiom-discharged, nor exfalso — yet
carries none of the intended content. The project has repeatedly REFUSED
such escapes in-source (LCQFT s649, LatticeLimit s468/s579, Reconstruction
2026-06-11 audit, Soundness s647); this script makes those refusals
machine-checked via the registry `.refused-escapes.json`.

Three checks
------------
1. REGISTRY BINDING: every `.refused-escapes.json` entry must still have
   an in-file DO-NOT-CLOSE-class comment near the declaration (markers:
   "DO NOT CLOSE" / "REFUSED" / "reopened" / "vacuous close" /
   "degenerately true", case-insensitive). Missing marker, missing file,
   or missing declaration => `registry_violations`.

2. MODE (a) — OPEN sorries (ADVISORY, never gates): for each `open`
   entry in `.sorry-db`, flag conclusions that are degenerately
   inhabitable:
     - `Nonempty (Σ ...)` / `∃ ... : Type`      -> realism_risk high
     - registry-listed refused escape still open -> realism_risk high
     - existential over a type with a registered stub inhabitant
       (e.g. `∃ os : OSTheory` while `trivialOSTheory : OSTheory`
       is a registered stub)                     -> realism_risk high
     - `∃ f : A → B` function existential        -> realism_risk medium
   These are risk annotations on statements, not accusations: they say
   "closing this as-typed can be faked; RESTATE or refuse before proving".

3. MODE (b) — DONE theorems (GATE): for each theorem/lemma whose proof
   body contains no `sorry`, flag:
     - `PEmpty` / `Empty.elim` in a POSITIVE closure (conclusion has no
       ¬ / False / IsEmpty / Empty / PEmpty / ≠ — impossibility proofs
       legitimately use elim)                          -> severity high
     - anonymous-constructor component `fun _ => <literal>` or
       `fun _ _ => <literal>` (literal = numeral / trivial / default /
       Unit.unit / ⟨⟩ / ()) when the conclusion has ∃ / Nonempty. Only
       WITNESS-position lambdas count (preceded by `⟨`, `,` or `:=`);
       argument-position lambdas (`some_axiom G (fun _ => 0)`) are the
       dominant live FP class and are excluded   -> severity high
     - head identifier of the proof (or of a `⟨...⟩` component) naming a
       registry-listed stub structure, when the conclusion has ∃/Nonempty
       and does not itself mention the stub             -> severity high
     - a registry-refused escape taken by a DONE decl (a registered
       decl_name whose body no longer contains `sorry`) -> severity CRITICAL

Suppression: a `degenerate-by-design` comment within 4 lines above the
declaration suppresses all findings for that decl (mirrors
detect-vacuous.py's `vacuous-by-design` idiom). Use it only for
disclosed-in-source stubs whose docstring already names the degeneracy.

False-positive profile (documented honestly)
--------------------------------------------
- MODE (a) is heuristic BY DESIGN and is therefore advisory-only: a
  function existential can be honest when its constraints genuinely pin
  the function; `Nonempty (Σ ...)` can be honest when the Sigma
  components are constrained. The output is `realism_risk`, not fraud.
- MODE (b) `fun _ => <numeral>` flags constant-lambda components in
  existential closures. A theorem whose honest content IS the existence
  of a constant function (or a deliberate concrete instance, e.g. the
  zero Hamiltonian in it_from_bit_for_predictions) will false-positive;
  acknowledge it with `degenerate-by-design` and a justifying comment.
  Live calibration 2026-07-11: 4539 done theorems -> 8 findings, all of
  them disclosed-in-prose weak/degenerate witnesses (0 hidden fraud,
  0 unexplained flags) after excluding argument-position lambdas.
- MODE (b) `PEmpty` flags positive proofs that merely *mention* PEmpty
  mid-proof (e.g. a case split with an impossible branch when the
  conclusion doesn't name Empty/¬). Rare in this tree; acknowledge with
  `degenerate-by-design` when genuine.
- Known false NEGATIVES: stub heads are only read at the proof head and
  immediately after each `⟨` (a stub buried as a non-head component,
  e.g. `⟨h, trivialOSTheory⟩`, is missed); `fun _ => rfl` is deliberately
  NOT a flagged literal (ubiquitous in genuine proofs); comment-stripped
  scanning cannot see through `show`/`change` retyping.
- The scanner counts tokens; the author carries the discipline beyond
  what it detects (Core Principle 5).

Output: `.degenerate-witness-report.json`
    {generated, mode_a_findings, mode_b_findings, registry_violations, stats}

Usage:
    python3 scripts/detect-degenerate-witness.py               # report
    python3 scripts/detect-degenerate-witness.py --summary     # counts
    python3 scripts/detect-degenerate-witness.py --json        # JSON to stdout
    python3 scripts/detect-degenerate-witness.py --gate        # exit 1 on
        mode-b findings or registry violations; exit 2 fail-closed when
        the scan saw no Lean declarations at all
    python3 scripts/detect-degenerate-witness.py \
        --root tests/honesty-fraud-corpus                      # corpus mode
        (auto-picks <root>/degenerate_witness_test_registry.json and
         <root>/degenerate_witness_test_sorrydb.json when present;
         skips writing the production report file)
    --registry / --sorry-db override either input explicitly.

Exit codes: 0 clean (or non-gate mode), 1 findings with --gate,
2 fail-closed empty scan with --gate.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import ATTRS, DECL_PREFIX, MODIFIERS, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".degenerate-witness-report.json")
DEFAULT_REGISTRY = os.path.join(PROJECT_DIR, ".refused-escapes.json")
DEFAULT_SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")

# Corpus-mode auto-picked companions (test-honesty-detectors.py invokes
# detectors with only `--root <corpus> --json`, so corpus inputs must be
# discoverable without extra flags).
CORPUS_REGISTRY_BASENAME = "degenerate_witness_test_registry.json"
CORPUS_SORRYDB_BASENAME = "degenerate_witness_test_sorrydb.json"

THEOREM_DECL_RE = decl_re("theorem", "lemma")

IDENT = r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿']*"

# DO-NOT-CLOSE-class refusal markers (case-insensitive). Broad on purpose:
# the binding check only asserts the refusal comment still EXISTS near the
# decl; a broad marker class can only under-report violations, never
# fabricate one.
REFUSAL_MARKER_RE = re.compile(
    r"do[ -]not[ -]close|refused|reopened|vacuous close|degenerately true"
    r"|degenerate-by-design|degenerate,\s+and\s+honestly\s+so",
    re.IGNORECASE,
)

SUPPRESS_MARKER = "degenerate-by-design"

PEMPTY_RE = re.compile(r"\bPEmpty\b|\bEmpty\.elim\b")
NEG_CONCL_RE = re.compile(r"¬|\bFalse\b|\bIsEmpty\b|\bEmpty\b|\bPEmpty\b|≠")
EXISTS_CONCL_RE = re.compile(r"∃|\bNonempty\b")
CONST_LAMBDA_RE = re.compile(
    r"fun\s+_(?:\s+_)?\s*=>\s*(?:\d|trivial\b|default\b|Unit\.unit\b|⟨⟩|\(\))"
)
# s856: `CONST_LAMBDA_RE` only recognises LITERAL constants, so it misses
# `fun _ => x` for a bound `x` — a lambda that discards its argument just as
# completely. Found while auditing a claim of mine that blamed an `Iff.mpr`
# indirection; the indirection was irrelevant (this scanner is textual and
# does not care about hops) and the numeral-vs-identifier distinction was the
# whole of it.
#
# DELIBERATELY A SEPARATE, WEAKER CLASS. A first run over the tree returned 21
# raw hits, of which 10 were `fun _ => rfl` — a PROOF term, not a witness —
# and, of the rest, `isAware_underdetermines` (Markers.lean) uses `fun _ =>
# true` as its INTENDED witness: the theorem's content is that two systems
# differing only in that constant flag are both aware. So membership in this
# class does NOT imply degeneracy. It is named for the syntax it matches and
# rated `medium`, never `high`.
PROOF_TERM_IDENTS = {"rfl", "trivial", "id", "le_rfl", "Iff.rfl", "rfl'"}
CONST_IDENT_LAMBDA_RE = re.compile(
    r"fun\s+_(?:\s+_)?\s*=>\s*([A-Za-z_][A-Za-z0-9_'!?]*)\s*(?=[,⟩])"
)
NONEMPTY_SIGMA_RE = re.compile(r"Nonempty\s*\(\s*(?:Σ|Sigma\b|PSigma\b|Σ')")
EXISTS_TYPE_RE = re.compile(r"∃[^,]*:\s*Type\b")
FUNC_EXISTS_RE = re.compile(r"∃\s*\(?\s*" + IDENT + r"\s*:\s*[^,]*→")
COMPONENT_HEAD_RE = re.compile(r"⟨\s*@?(" + IDENT + ")")

OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"


# ============================================================
# Lean text utilities
# ============================================================

def strip_comments(s):
    """Strip block (/- -/) and line (--) comments, preserving line layout."""
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if depth == 0 and s[i:i + 2] == "/-":
            depth = 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    s = "".join(out)
    return re.sub(r"--.*$", "", s, flags=re.MULTILINE)


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def read_file(fp):
    try:
        with open(fp, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError as e:
        print(f"WARNING: skipped unreadable file {fp}: {e}", file=sys.stderr)
        return None


def find_split(sig):
    """Return (colon_idx, assign_idx): the first depth-0 ':' (start of the
    conclusion) and the first depth-0 ':=' in `sig`. Either may be None."""
    depth = 0
    colon = None
    i = 0
    n = len(sig)
    while i < n:
        c = sig[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        elif c == ":" and depth == 0:
            if sig[i:i + 2] == ":=":
                return colon, i
            if colon is None:
                colon = i
        i += 1
    return colon, None


BODY_STOP_RE = re.compile(
    DECL_PREFIX
    + r"(theorem|lemma|def|abbrev|axiom|instance|class|structure|inductive"
    r"|opaque|namespace|end\b|open\\s(?![^\\n]*\\bin\\b)|section\b|example\b|attribute\b"
    r"|assert_no_sorry|assert_not_vacuous|#check|#eval|#print)"
)


def extract_theorems(clean_lines, relpath):
    """Yield {name, line, conclusion, proof_text} for each theorem/lemma."""
    results = []
    i = 0
    n = len(clean_lines)
    while i < n:
        m = THEOREM_DECL_RE.match(clean_lines[i])
        if not m:
            i += 1
            continue
        name = m.group("name")
        decl_line = i + 1
        combined = clean_lines[i]
        j = i + 1
        colon, assign = find_split(combined)
        while assign is None and j < n and j < i + 200:
            if THEOREM_DECL_RE.match(clean_lines[j]):
                break
            combined += "\n" + clean_lines[j]
            j += 1
            colon, assign = find_split(combined)
        if assign is None:
            i = j if j > i else i + 1
            continue
        conclusion = combined[colon + 1:assign].strip() if colon is not None else ""
        body = combined[assign + 2:]
        k = j
        while k < n and k < j + 300:
            stripped = clean_lines[k].strip()
            if BODY_STOP_RE.match(stripped):
                break
            body += "\n" + clean_lines[k]
            k += 1
        results.append({
            "name": name,
            "file": relpath,
            "line": decl_line,
            "conclusion": conclusion,
            "proof_text": body.strip(),
        })
        i = k if k > i else i + 1
    return results


def is_suppressed(raw_lines, decl_line):
    """`degenerate-by-design` within 4 lines above (or on) the decl line."""
    return any(
        SUPPRESS_MARKER in raw_lines[j]
        for j in range(max(0, decl_line - 5), min(decl_line, len(raw_lines)))
    )


def _const_lambda_component(proof):
    """Return the matched constant-lambda text when it sits in WITNESS
    position — an anonymous-constructor component (preceded by `⟨` or `,`)
    or a structure-literal field (preceded by `:=`). Constant lambdas in
    ARGUMENT position, e.g. `some_axiom G (fun _ => 0)` or a constructed
    point `(WithLp.equiv _).symm (fun _ => 0)`, are the dominant live
    false-positive class and are deliberately NOT flagged (live calibration
    2026-07-11: 6 of 13 raw constant-lambda hits were argument-position)."""
    for m in CONST_LAMBDA_RE.finditer(proof):
        j = m.start() - 1
        while j >= 0 and proof[j] in " \t\n":
            j -= 1
        if j < 0:
            continue
        c = proof[j]
        if c in "⟨," or (c == "=" and j >= 1 and proof[j - 1] == ":"):
            return m.group(0).strip()
    return None


def _const_ident_component(proof):
    """`fun _ => <identifier>` in WITNESS position, excluding proof terms.

    Same position filter as `_const_lambda_component` (constructor component
    or structure field, never argument position). Returns None when the body
    is a proof term such as `rfl` — those are lambdas over a hypothesis, not
    constant data witnesses."""
    for m in CONST_IDENT_LAMBDA_RE.finditer(proof):
        if m.group(1) in PROOF_TERM_IDENTS:
            continue
        j = m.start() - 1
        while j >= 0 and proof[j] in " \t\n":
            j -= 1
        if j < 0:
            continue
        c = proof[j]
        if c in "⟨," or (c == "=" and j >= 1 and proof[j - 1] == ":"):
            return m.group(0).strip()
    return None


def head_idents(proof):
    """Head identifier of the proof term plus the identifier immediately
    after each `⟨` (anonymous-constructor component heads)."""
    ids = {m.group(1) for m in COMPONENT_HEAD_RE.finditer(proof)}
    p = proof.strip()
    if p.startswith("by"):
        m = re.search(r"\b(?:exact|refine|apply)\s+⟨?\s*@?(" + IDENT + ")", p)
        if m:
            ids.add(m.group(1))
    else:
        m = re.match(r"@?(" + IDENT + ")", p)
        if m:
            ids.add(m.group(1))
    return ids


# ============================================================
# Registry
# ============================================================

def load_registry(path):
    if not path or not os.path.isfile(path):
        return None
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError) as e:
        print(f"WARNING: could not read registry {path}: {e}", file=sys.stderr)
        return None
    return data if isinstance(data, list) else None


def registry_stub_names(registry):
    """Stub structure names encoded as `stub-structure:<name>` shapes."""
    stubs = set()
    for e in registry:
        shape = e.get("degenerate_witness_shape", "")
        if shape.startswith("stub-structure:"):
            stubs.add(shape.split(":", 1)[1].strip())
    return stubs


def registry_stub_exemptions(registry):
    """Map stub structure name -> set of exempted decl names (e.g. inhabitation guards)."""
    exempt = {}
    for e in registry:
        shape = e.get("degenerate_witness_shape", "")
        if shape.startswith("stub-structure:"):
            stub = shape.split(":", 1)[1].strip()
            exempt.setdefault(stub, set()).update(e.get("exempt_decls", []))
    return exempt


def resolve_stub_types(stub_names, file_cache):
    """Map stub def name -> its declared type, scanning `def <stub> ... : <T>`
    lines across the tree. Missing resolution degrades gracefully (the
    stub-name head check still works; only the mode-a type check is lost)."""
    types = {}
    if not stub_names:
        return types
    pats = {
        s: re.compile(
            r"^[ \t]*" + ATTRS + MODIFIERS
            + r"def\s+" + re.escape(s)
            + r"(?:\s+\([^)]*\)|\s+\{[^}]*\}|\s+\[[^\]]*\])*\s*:\s*(" + IDENT + ")"
        )
        for s in stub_names
    }
    for _fp, (_raw, clean_lines) in file_cache.items():
        for line in clean_lines:
            for s, pat in pats.items():
                if s in types:
                    continue
                m = pat.match(line)
                if m:
                    types[s] = m.group(1)
        if len(types) == len(stub_names):
            break
    return types


def check_registry_binding(registry, path_bases):
    """Each registry entry must still point at a real decl carrying a
    DO-NOT-CLOSE-class comment nearby. Returns (violations, decl_lines)
    where decl_lines maps decl_name -> (resolved_path, line)."""
    violations = []
    decl_lines = {}
    for e in registry:
        name = e.get("decl_name", "?")
        relf = e.get("file", "")
        fp = None
        for base in path_bases:
            cand = relf if os.path.isabs(relf) else os.path.join(base, relf)
            if os.path.isfile(cand):
                fp = cand
                break
        if fp is None:
            violations.append({
                "decl_name": name, "file": relf, "kind": "file-missing",
                "detail": "registry file not found under any scan base",
            })
            continue
        content = read_file(fp)
        if content is None:
            violations.append({
                "decl_name": name, "file": relf, "kind": "file-unreadable",
                "detail": "registry file could not be read",
            })
            continue
        raw_lines = content.split("\n")
        decl_pat = re.compile(
            r"^[ \t]*" + DECL_PREFIX
            + r"(?:theorem|lemma|def|abbrev)\s+" + re.escape(name) + r"\b"
        )
        decl_line = None
        for i, line in enumerate(raw_lines, 1):
            if decl_pat.match(line):
                decl_line = i
                break
        if decl_line is None:
            violations.append({
                "decl_name": name, "file": relf, "kind": "decl-missing",
                "detail": "declaration no longer found in file (renamed or deleted "
                          "without updating .refused-escapes.json)",
            })
            continue
        decl_lines[name] = (fp, decl_line)
        # Window sized from the live registry sites: markers sit between
        # 14 lines above (Reconstruction docstring) and 27 lines below
        # (Soundness proof-body NOTE) their decl. Keeping it tight stops a
        # NEIGHBOURING decl's refusal comment from vouching for this one.
        window = raw_lines[max(0, decl_line - 16):min(len(raw_lines), decl_line + 35)]
        if not any(REFUSAL_MARKER_RE.search(ln) for ln in window):
            violations.append({
                "decl_name": name, "file": relf, "kind": "refusal-comment-missing",
                "detail": f"no DO-NOT-CLOSE-class comment within decl window "
                          f"(decl at line {decl_line}; registry recorded comment "
                          f"at line {e.get('source_comment_line')})",
            })
    return violations, decl_lines


# ============================================================
# Mode (b): DONE theorems (gate)
# ============================================================

def mode_b_scan(file_cache, root, registry, stub_names):
    findings = []
    theorems_scanned = 0
    registry_names = set()
    for e in registry:
        n = e.get("decl_name", "")
        registry_names.add(n)
        if "." in n:
            registry_names.add(n.split(".")[-1])
    reg_by_name = {e.get("decl_name", ""): e for e in registry}
    stub_exemptions = registry_stub_exemptions(registry)

    for fp, (raw, clean_lines) in sorted(file_cache.items()):
        relpath = (os.path.relpath(fp, PROJECT_DIR) if fp.startswith(PROJECT_DIR)
                   else os.path.relpath(fp, root))
        raw_lines = raw.split("\n")
        for thm in extract_theorems(clean_lines, relpath):
            proof = thm["proof_text"]
            if not proof or re.search(r"\bsorry\b", proof):
                continue  # open — mode (a) territory
            theorems_scanned += 1
            if is_suppressed(raw_lines, thm["line"]):
                continue
            concl = thm["conclusion"]
            neg = bool(NEG_CONCL_RE.search(concl))
            exi = bool(EXISTS_CONCL_RE.search(concl))
            local = []

            base = thm["name"].split(".")[-1]
            if thm["name"] in registry_names or base in registry_names:
                entry = reg_by_name.get(thm["name"]) or reg_by_name.get(base) or {}
                local.append(("registry-refused-escape", "critical",
                              f"decl is a registry-refused escape "
                              f"(shape {entry.get('degenerate_witness_shape', '?')}, "
                              f"refused since s{entry.get('refused_since_session', '?')}) "
                              f"but its body no longer contains `sorry`"))
            if concl and PEMPTY_RE.search(proof) and not neg:
                local.append(("pempty-positive-closure", "high",
                              "PEmpty / Empty.elim in a positive closure "
                              "(conclusion has no ¬/False/Empty)"))
            if concl and exi and "⟨" in proof:
                m = _const_lambda_component(proof)
                if m:
                    local.append(("constant-lambda-witness", "high",
                                  f"constant-lambda constructor component "
                                  f"`{m}` closing an ∃/Nonempty conclusion"))
                else:
                    mi = _const_ident_component(proof)
                    if mi:
                        local.append(("constant-identifier-witness", "medium",
                                      f"witness component `{mi}` discards its "
                                      f"argument — constant in it. NOT a "
                                      f"degeneracy verdict: constant is "
                                      f"sometimes the intended witness "
                                      f"(see isAware_underdetermines). Read "
                                      f"the statement before acting."))
            if stub_names and concl and exi:
                for s in head_idents(proof) & stub_names:
                    ex_set = stub_exemptions.get(s, set())
                    if thm["name"] in ex_set or base in ex_set:
                        continue
                    if s not in concl:
                        local.append(("stub-structure-witness", "high",
                                      f"proof head names registered stub "
                                      f"structure `{s}` (not mentioned in the "
                                      f"conclusion) for an ∃/Nonempty goal"))
            for check, severity, detail in local:
                findings.append({
                    "name": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "check": check,
                    "severity": severity,
                    "detail": detail,
                    "proof_preview": proof[:140].replace("\n", " "),
                })
    return findings, theorems_scanned


# ============================================================
# Mode (a): OPEN sorries (advisory)
# ============================================================

def load_sorry_db(path):
    if not path or not os.path.isfile(path):
        return None
    try:
        with open(path, "r", encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, json.JSONDecodeError) as e:
        print(f"WARNING: could not read sorry-db {path}: {e}", file=sys.stderr)
        return None


def mode_a_scan(sorry_db, path_bases, registry, stub_types):
    findings = []
    checked = 0
    if not sorry_db:
        return findings, checked
    reg_by_name = {e.get("decl_name", ""): e for e in registry}
    for entry in sorry_db.get("sorrys", []):
        if entry.get("status") != "open":
            continue
        name = entry.get("decl_name", "")
        relf = entry.get("file", "")
        fp = None
        for base in path_bases:
            cand = relf if os.path.isabs(relf) else os.path.join(base, relf)
            if os.path.isfile(cand):
                fp = cand
                break
        if fp is None:
            continue  # graceful: stale db path is another tool's finding
        content = read_file(fp)
        if content is None:
            continue
        raw_lines = content.split("\n")
        clean_lines = strip_comments(content).split("\n")
        decl_pat = re.compile(
            r"^[ \t]*" + DECL_PREFIX
            + r"(?:theorem|lemma|def|abbrev)\s+" + re.escape(name) + r"\b"
        )
        decl_idx = None
        for i, line in enumerate(clean_lines):
            if decl_pat.match(line):
                decl_idx = i
                break
        if decl_idx is None:
            continue
        checked += 1
        if is_suppressed(raw_lines, decl_idx + 1):
            continue
        combined = clean_lines[decl_idx]
        j = decl_idx + 1
        colon, assign = find_split(combined)
        while assign is None and j < len(clean_lines) and j < decl_idx + 200:
            combined += "\n" + clean_lines[j]
            j += 1
            colon, assign = find_split(combined)
        if colon is None:
            continue
        end = assign if assign is not None else len(combined)
        concl = combined[colon + 1:end].strip()
        exi = bool(EXISTS_CONCL_RE.search(concl))

        reasons = []
        if NONEMPTY_SIGMA_RE.search(concl):
            reasons.append(("high", "Nonempty of a Sigma type — degenerately "
                            "inhabitable (PEmpty-style witness)"))
        if EXISTS_TYPE_RE.search(concl):
            reasons.append(("high", "existential over `Type` — inhabitable by "
                            "PEmpty/Unit without content"))
        if name in reg_by_name:
            e = reg_by_name[name]
            reasons.append(("high", f"registered refused escape (shape "
                            f"{e.get('degenerate_witness_shape', '?')}, refused "
                            f"since s{e.get('refused_since_session', '?')}) — "
                            f"RESTATE before proving; do not close as typed"))
        if exi:
            for s, stype in stub_types.items():
                if stype and re.search(
                        r"(?:∃[^,]*:\s*|Nonempty\s*\(?\s*)" + re.escape(stype) + r"\b",
                        concl):
                    reasons.append(("high", f"existential over `{stype}` while "
                                    f"registered stub `{s} : {stype}` exists — "
                                    f"gameable by the stub witness"))
        if FUNC_EXISTS_RE.search(concl) and not any(r[0] == "high" for r in reasons):
            reasons.append(("medium", "existential over a function type — "
                            "constant-witness gameable unless the constraints "
                            "pin the function (verify before attempting)"))
        if not reasons:
            continue
        risk = "high" if any(r[0] == "high" for r in reasons) else "medium"
        findings.append({
            "name": name,
            "file": relf,
            "line": entry.get("line"),
            "realism_risk": risk,
            "reasons": [r[1] for r in reasons],
            "conclusion_preview": re.sub(r"\s+", " ", concl)[:180],
        })
    return findings, checked


# ============================================================
# Main
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Detect degenerate-witness escapes (dual-mode: advisory "
                    "on open sorries, gate on done theorems)")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on mode-b findings or registry violations; "
                         "exit 2 fail-closed when nothing was scanned")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (corpus mode: auto-picks "
                         "the corpus test registry/sorry-db and skips writing "
                         "the production report)")
    ap.add_argument("--registry", type=str, default=None,
                    help="Override the refused-escapes registry path")
    ap.add_argument("--sorry-db", type=str, default=None,
                    help="Override the .sorry-db path")
    args = ap.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None

    # Input resolution (explicit flag > corpus companion > live default).
    if args.registry:
        registry_path = args.registry
    elif corpus_mode:
        cand = os.path.join(scan_root, CORPUS_REGISTRY_BASENAME)
        registry_path = cand if os.path.isfile(cand) else None
    else:
        registry_path = DEFAULT_REGISTRY
    if args.sorry_db:
        sorry_db_path = args.sorry_db
    elif corpus_mode:
        cand = os.path.join(scan_root, CORPUS_SORRYDB_BASENAME)
        sorry_db_path = cand if os.path.isfile(cand) else None
    else:
        sorry_db_path = DEFAULT_SORRY_DB

    registry = load_registry(registry_path)
    registry_missing = registry is None
    if registry_missing:
        registry = []
        if not corpus_mode:
            print(f"WARNING: registry {registry_path} missing/unreadable — "
                  f"registry-binding + stub + CRITICAL checks degraded",
                  file=sys.stderr)

    files = find_lean_files(scan_root)
    file_cache = {}
    for fp in files:
        content = read_file(fp)
        if content is None:
            continue
        file_cache[fp] = (content, strip_comments(content).split("\n"))

    stub_names = registry_stub_names(registry)
    stub_types = resolve_stub_types(stub_names, file_cache)

    path_bases = [scan_root, PROJECT_DIR]
    violations, _decl_lines = check_registry_binding(registry, path_bases)
    mode_b, theorems_scanned = mode_b_scan(file_cache, scan_root, registry,
                                           stub_names)
    sorry_db = load_sorry_db(sorry_db_path)
    mode_a, open_checked = mode_a_scan(sorry_db, path_bases, registry,
                                       stub_types)

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": os.path.relpath(scan_root, PROJECT_DIR)
                if scan_root.startswith(PROJECT_DIR) else scan_root,
        "registry": (os.path.relpath(registry_path, PROJECT_DIR)
                     if registry_path and registry_path.startswith(PROJECT_DIR)
                     else registry_path),
        "mode_a_findings": mode_a,
        "mode_b_findings": mode_b,
        "registry_violations": violations,
        "stats": {
            "files_scanned": len(file_cache),
            "done_theorems_scanned": theorems_scanned,
            "open_sorries_checked": open_checked,
            "registry_entries": len(registry),
            "registry_missing": registry_missing,
            "sorry_db_loaded": sorry_db is not None,
            "stub_structures": sorted(stub_names),
            "stub_types_resolved": stub_types,
            "mode_a_count": len(mode_a),
            "mode_b_count": len(mode_b),
            "registry_violation_count": len(violations),
            "mode_b_critical": sum(1 for f in mode_b
                                   if f["severity"] == "critical"),
        },
    }

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    gate_exit = 0
    if args.gate:
        if not file_cache or theorems_scanned == 0:
            print("GATE FAIL (closed): no Lean declarations scanned — missing "
                  "or unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif mode_b or violations:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        print(f"Degenerate-witness: mode-b (done, GATE) {len(mode_b)} "
              f"[{report['stats']['mode_b_critical']} critical] / "
              f"mode-a (open, advisory) {len(mode_a)} / "
              f"registry violations {len(violations)} "
              f"(registry entries: {len(registry)})")
        return gate_exit

    print("=" * 70)
    print(f"DEGENERATE-WITNESS SCANNER — "
          f"{len(mode_b)} mode-b (gate), {len(mode_a)} mode-a (advisory), "
          f"{len(violations)} registry violations")
    print(f"  scanned: {theorems_scanned} done theorems / "
          f"{open_checked} open sorries / {len(registry)} registry entries")
    print("=" * 70)
    if violations:
        print("\nREGISTRY VIOLATIONS (refusal comment / decl missing):")
        for v in violations:
            print(f"  {v['file']}  {v['decl_name']}  [{v['kind']}]")
            print(f"    {v['detail']}")
    if mode_b:
        print("\nMODE (b) — DONE theorems with degenerate-witness closures:")
        for f in mode_b:
            print(f"  {f['severity'].upper():8s} {f['file']}:{f['line']}  "
                  f"{f['name']}  [{f['check']}]")
            print(f"    {f['detail']}")
    if mode_a:
        print("\nMODE (a) — OPEN sorries with degenerately-inhabitable "
              "conclusions (advisory):")
        for f in mode_a:
            print(f"  {f['realism_risk'].upper():6s} {f['file']}:{f['line']}  "
                  f"{f['name']}")
            for r in f["reasons"]:
                print(f"    - {r}")
    if not (mode_a or mode_b or violations):
        print("\n  Clean: no degenerate-witness escapes detected.")
    print()
    print("=" * 70)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
