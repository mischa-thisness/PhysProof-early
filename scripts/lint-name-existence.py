#!/usr/bin/env python3
"""lint-name-existence.py — fabrication lint for names the prose claims exist.

The s738 class: a paper prints a Lean identifier, or names the file a
declaration lives in, and **the thing has never existed**. This is not
staleness and no existing detector sees it:

  * `detect-modesty-drift.py` scans `Papers/` but only for the *under*-claim
    direction — an axiom narrated as live after it was retired.
  * `lint-name-claim.py` catches name-vs-statement contradictions, but only
    inside Lean, and never looks at `Papers/`.
  * `verify-paper-quotes.py` covers quotations against dated sources.

None of them asks the prior question: *does the referent exist at all?* The
session-738 all-papers audit found four instances that had shipped:

  * 23 axiom names in the Yang-Mills §7 table (`WilsonActionGaugeInvariant`,
    `SchwingerFunctionExists`, …) attributed to
    `PhysProof/Foundations/Pregeometry/RPI.lean` — a file that has never
    existed at any commit in this repository's history.
  * `sun_restEnergy_suffices_wholeEarth_quantum`, listed in the Aware Sun's
    Lean-anchor table as a *genuine* theorem. The real name is `..._abInitio`.
  * `plaquetteVariable_gauge_invariant` and
    `lattice_yang_mills_existence_unconditional`, cited in the Yang-Mills DAG
    and witness-depth sections.

Each shipped to the live dashboard. A reader who greps for any of them finds
nothing, which is the worst possible outcome for a project whose whole claim is
that its prose is checkable against its kernel.

## What this lint does

For every code span in the scanned surfaces it extracts the referent and sorts
it into one of three buckets:

[FABRICATED-NAME] (critical)
    An identifier-shaped token that appears **nowhere** in the Lean source
    implementation — not in `PhysProof/`, `scripts/`, `dashboard/src/`, the
    state files, the Makefile, nor any dependency (Mathlib, Batteries, Lean
    core). Either invented or renamed with no forwarding; both mislead a
    reader who greps. The prose surfaces are excluded from the universe, so a
    name cannot certify itself by appearing in the paper that invented it.

[FABRICATED-PATH] (critical)
    A `.lean` path that does not exist now **and never existed** at any commit
    (`git log --all --diff-filter=A`). This is the RPI.lean signature.

[MOVED-PATH] (medium)
    A `.lean` path that does not exist now but *did* at some commit. Honest
    staleness, not fabrication — a pinned paper may legitimately cite it, so
    this is advisory and reported separately.

Deliberately conservative. A token is only flagged when it appears in NO Lean
file anywhere, which makes false positives cheap to avoid at the cost of
missing renames-to-another-real-name. Prose words, tactic names, Lean/Mathlib
declarations, non-Lean paths, URLs, and commands are filtered before the
existence test runs. Structure fields, `private` declarations, and names
introduced inside `example`/`have` blocks all pass simply by appearing in the
token set.

## Ground truth

`--self-test` replays the four s738 fabrications and a control set of names
that must NOT be flagged. Run it after any change to the filters:

    python3 scripts/lint-name-existence.py --self-test

## Output

The whole-tree scan always writes its JSON report, by default to the tracked
`.name-existence-report.json`. `--report PATH` sends that write elsewhere, so a
worker or a test can run the lint without rewriting the tracked file. On
stdout the scan prints the text report, the one-line `--summary`, or, with
`--json`, the same JSON object it wrote to the report (`--json` wins over
`--summary`, as it does under `--check-records`). The output mode changes no
finding, count or exit code. `--report` applies to the whole-tree scan only:
`--check-records` and `--self-test` write no report.

Exit codes:

* 0: clean or advisory-only, and a whole-tree scan with critical findings
  when `--strict` is absent.
* 1: a whole-tree scan with any critical finding under `--strict`; any
  fabricated citation under `--check-records`, with or without `--strict`;
  any `--self-test` failure. A `--report` directory the user may not write to
  is not checked in advance: the write fails after the scan, with a traceback
  and exit 1.
* 2: a usage error, reported by argparse before any scan. On the whole-tree
  scan this includes a `--report` that is empty, names an existing directory
  (a symlink to a directory is not refused: the atomic rename replaces the
  link with the report, as it always has), or lies in a directory that does
  not exist.

Stdlib only.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT = os.path.join(ROOT, ".name-existence-report.json")
ALLOWLIST_NAME = ".name-existence-allowlist.json"

# Surfaces whose prose makes checkable claims about the Lean source.
SCAN_DIRS = ["Papers", "docs"]
SCAN_ROOT_FILES = ["CLAUDE.md", "PROTOCOLS.md", "OPERATIONS.md", "README.md"]
SCAN_EXTS = (".html", ".tex", ".md")

# Auto-generated per-declaration renders: these mirror the source tree by
# construction, so auditing them audits the generator, not hand-written prose.
SKIP_PATH_PARTS = (
    os.path.join("Papers", "modules"),
    os.path.join("docs", "archive"),
    os.path.join("docs", "audit-archive"),
)

# The implementation universe. The question this lint asks is not "is this a
# Lean name?" but "does the thing the prose names exist anywhere in the system?"
# — so JSON keys, Makefile variables, shell env vars and Python helpers all
# count as real referents. Lean dependencies are included so Mathlib names pass.
# The prose surfaces themselves are deliberately EXCLUDED: a fabricated name
# does occur in the repo (in the paper that invented it), so including Papers/
# would make every fabrication self-certifying.
IMPL_TREES = ["PhysProof", "scripts", "dashboard/src", "data", "tests",
              ".lake/packages"]
IMPL_ROOT_FILES = ["Makefile", "lakefile.toml", "lean-toolchain"]
IMPL_EXTS = (".lean", ".py", ".js", ".ts", ".json", ".jsonl", ".sh", ".toml",
             ".yml", ".yaml", ".mk", ".css", ".html")
# Untracked/dotfile state files that carry real key names.
IMPL_DOTFILES_GLOB = (".sorry-db", ".axiom-stratification.json",
                      ".proof-kind-summary.json", ".contagion-db",
                      ".file-confidence.json", ".regime.json",
                      ".axiom-dependency-matrix.json")

# ---------------------------------------------------------------------------
# Extraction
# ---------------------------------------------------------------------------

CODE_SPAN_PATTERNS = [
    re.compile(r"<code>(.*?)</code>", re.S),      # HTML
    re.compile(r"\\Lean\{([^{}]*)\}"),            # LaTeX, project macro
    re.compile(r"\\code\{([^{}]*)\}"),            # LaTeX, project macro
    re.compile(r"\\texttt\{([^{}]*)\}"),          # LaTeX, plain
    re.compile(r"`([^`\n]+)`"),                   # Markdown
]

# A token worth existence-checking: snake_case, dotted, or CamelCase, long
# enough not to be an accident. Must contain _ or . or an internal capital,
# which is what distinguishes a Lean name from an English word.
IDENT_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_.'!?₀-₉]*$")

# Never existence-check these: Lean/Mathlib vocabulary, tactics, commands,
# project shell/make/JSON vocabulary, and prose that happens to be in a code
# span. Anything here is a *word*, not a claim that a declaration exists.
STOPWORDS = {
    # core keywords / vocabulary
    "sorry", "sorryAx", "axiom", "theorem", "lemma", "def", "abbrev", "example",
    "instance", "structure", "class", "inductive", "opaque", "noncomputable",
    "private", "protected", "partial", "mutual", "where", "with", "match", "fun",
    "let", "have", "show", "from", "by", "at", "in", "do", "if", "then", "else",
    "Type", "Prop", "Sort", "True", "False", "Bool", "Nat", "Int", "Real", "List",
    "Set", "Option", "Unit", "Empty", "Array", "String", "Char", "Float",
    "import", "open", "namespace", "end", "section", "variable", "universe",
    "deriving", "attribute", "macro", "notation", "syntax", "elab", "run_cmd",
    # tactics
    "rfl", "simp", "simpa", "decide", "native_decide", "norm_num", "linarith",
    "nlinarith", "positivity", "ring", "ring1", "ring_nf", "omega", "field_simp",
    "exact", "apply", "refine", "intro", "intros", "cases", "rcases", "obtain",
    "constructor", "use", "unfold", "rw", "subst", "induction", "fin_cases",
    "aesop", "trivial", "exfalso", "absurd", "contradiction", "push_neg",
    "calc", "conv", "gcongr", "bound", "measurability", "continuity", "fun_prop",
    "exact?", "apply?", "sorry?", "linear_combination", "abel", "group",
    # project commands / guards / make targets
    "assert_no_sorry", "assert_pure_kernel", "lake", "make", "lean", "python3",
    "grep", "sed", "awk", "curl", "git", "node", "bash", "wc", "ls", "find",
    "#check", "#print", "#eval", "#reduce", "#exit",
    # honest-count vocabulary (project nouns, not declarations)
    "genuine", "specified", "vacuous", "stuck", "open", "permanent", "stale",
    "axiom_discharged", "axiomDischarged", "unclassified", "ready", "blocked",
    "done", "attackable", "fatigued_blocker", "honest-unconditional",
    "permanent-by-design", "honest-open-gap", "paper-admission",
    "HONEST_OPEN_GAP", "DO", "NOT", "DISCHARGE", "TODO", "NOTE", "CANDID",
    # Lean core axioms (declared in core, not in any scanned tree file)
    "propext", "Classical.choice", "Quot.sound", "Lean.ofReduceBool",
    "Lean.trustCompiler",
}

# Extensions that are not Lean source: a path claim about them is out of scope
# for this lint (other checks cover script/doc paths).
NON_LEAN_EXTS = (
    ".md", ".py", ".sh", ".js", ".json", ".jsonl", ".html", ".tex", ".bib",
    ".svg", ".png", ".pdf", ".yml", ".yaml", ".toml", ".txt", ".css", ".lock",
    ".olean", ".log", ".db", ".prev", ".csv",
)


# A referent introduced as future work is a plan, not a claim of existence.
# The Yang-Mills §7 retirement-plan column and the awareness "deferred to a
# future Version 3" list both legitimately name files that do not exist yet;
# flagging them would punish the charter's own build-queue discipline.
PLANNING_RE = re.compile(
    r"(a |the )?future\b|planned\b|will (be )?(house|live|contain|land|hold)"
    r"|deferred\b|retirement (path|plan)|target file|scheduled\b|to be built"
    r"|not yet (built|created|exist)|build queue|build-queue|forthcoming\b"
    r"|would (house|live|contain)|prospective\b|intended (home|file)"
    # ── audit 2026-07-28: the idioms this repo ACTUALLY writes ──────────
    # Measured against the live corpus, the six clauses below account for
    # every "planned" miss found in the 47 fabricated-path findings. The
    # charter's build queue writes "**Entry-point file.** `X` (new)"; the
    # benchmarks queue writes "**Target Validation/ file.** `X` (new)"; the
    # Riemann paper writes "Build the in-house … file `X`", "Land `X`", and
    # "does not (at the present commit) carry a dedicated `X`". Flagging
    # those punished exactly the build-queue discipline the original
    # comment above says must not be punished.
    r"|entry[- ]point file|target\s+\S{0,24}\s*file\b"
    r"|\bbuild (the|an?|in-house)\b|\bland\b|\bconstruct(s|ing)? (the|an?)\b"
    r"|does not\b[^.]{0,60}\bcarry|no such (file|declaration|module)"
    r"|remains? to be|next (brick|step|file)|roadmap\b|LOC estimate"
    # A size estimate is a plan: you cost what you have not built.
    r"|~\s*\d+\s*k?\s*LOC|\d+\s*k\s+LOC"
    # Charter/ledger vocabulary — the s397 in-house build queue.
    r"|charter (commits?|Layer)|charter\b[^.]{0,40}\b(commits?|requires)"
    r"|in-house (build|construction|infrastructure) target"
    r"|infrastructure target|PENDING-INFRA|upstream (gap|target)",
    re.I)

# Metasyntactic placeholders: prose teaching a FORM, not naming a referent.
# `file.lean` in "a citation like `file.lean:42`", `s_foo` in a naming-scheme
# example. Never real names, in any tree.
METASYNTACTIC = {
    "file.lean", "foo", "bar", "baz", "foo.lean", "s_foo", "my_theorem",
    "target_a", "target_b", "X.lean", "Foo.lean", "some_theorem",
}

# A retraction is not a defect. Prose that names a referent IN ORDER TO say it
# does not exist — errata, revision histories, "phantom anchors fixed" notes —
# is the disclosure the honesty framework asks for, and flagging it inverts the
# check. (Same lesson as commit 64b28754d taught meta-review; applied here
# after the 2026-07-28 audit found ~53 of 177 "critical" findings were errata.)
DISCLOSURE_RE = re.compile(
    r"retire[ds]?\b|withdraw|erratum|errata|revision history|no such\b"
    r"|exists? nowhere|phantom anchor|corrected\b|correction\b|superseded"
    r"|dropped in favour|replaced by|the real one is|nonexistent|non-existent"
    r"|does not exist|previously (cited|listed|said)|V\d\.\d:|\[V\d\.\d",
    re.I)

# Field names inside a JSON/dict-shaped code span are keys of a data schema,
# not claims that a Lean declaration exists. `{status, attempts,
# final_strategy, commit_sha_if_success}` in AXIOM-DISCHARGE-PROTOCOL.md is
# the canonical live case.
JSONISH_SPAN_RE = re.compile(r"^\s*\{.*[,:].*\}\s*$", re.S)

# Planning surfaces: predraft scaffolding and chapter plans are working notes,
# not published claims. Findings there are advisory.
ADVISORY_PATH_PARTS = ("predrafting", "CHAPTER-PLAN", "V2-SCOPE", "ARS-CONTEXT",
                       "drafts",
                       # audit 2026-07-28 — QUEUE DOCUMENTS, not claim
                       # documents. Each of these three self-describes as a
                       # register of work NOT yet done, so naming a referent
                       # that does not exist is their subject matter rather
                       # than a defect:
                       #   YANG-MILLS-CONSTRUCTION.md — "**Entry-point file.**
                       #     `X` (new)" per charter layer; the build queue.
                       #   MATHLIB-BLOCKERS-REPORT.md — a registry of upstream
                       #     GAPS; a Mathlib name that does not exist is the
                       #     entry, not an error.
                       #   RESEARCH-EXPERIMENTAL-BENCHMARKS.md — self-labelled
                       #     "*Not* a comprehensive literature review — a
                       #     working queue" with "**Target Validation/ file.**"
                       #     per entry.
                       "YANG-MILLS-CONSTRUCTION", "MATHLIB-BLOCKERS-REPORT",
                       "RESEARCH-EXPERIMENTAL-BENCHMARKS")


def is_advisory_surface(rel: str) -> bool:
    return any(part in rel for part in ADVISORY_PATH_PARTS)


def is_fragment(tok: str) -> bool:
    """Leading/trailing underscore = a name fragment from a suffix/prefix table
    (`_SU2`, `kpGeometricParameter_`), not a referent."""
    return tok.startswith("_") or tok.endswith("_")


def is_path_like(tok: str) -> bool:
    return "/" in tok or tok.endswith(".lean")


def name_present(tok: str, toks: set[str]) -> bool:
    """Is this printed name backed by something in the Lean token universe?

    For a dotted name the *head* is the discriminating component, not the
    tail. `WilsonActionGaugeInvariant.placeholder` must not pass merely
    because `placeholder` occurs in dozens of real `*.placeholder` axioms —
    the question is whether `WilsonActionGaugeInvariant` exists at all. But
    a real `Namespace.decl` often appears in source as bare `decl` inside
    `namespace Namespace`, so requiring the full dotted string would
    false-positive on most Mathlib references. Hence: full name, or head AND
    tail both present.
    """
    if tok in toks:
        return True
    if "." not in tok:
        return False
    parts = [p for p in tok.split(".") if p]
    if len(parts) < 2:
        return False
    head, tail = parts[0], parts[-1]
    return head in toks and tail in toks


def looks_like_ident(tok: str) -> bool:
    if not IDENT_RE.match(tok):
        return False
    if len(tok) < 4:
        return False
    # Must look Lean-ish: an underscore, a dot-qualification, or internal caps.
    has_us = "_" in tok
    has_dot = "." in tok and not tok.endswith(".")
    has_internal_cap = bool(re.search(r"[a-z][A-Z]", tok))
    return has_us or has_dot or has_internal_cap


def extract_spans(text: str) -> list[tuple[str, int, bool]]:
    """Return (token, line, planned) for every code span.

    `planned` is True when the 260 characters preceding the span carry
    planning vocabulary — the window is generous because the qualifier often
    sits at the head of a long sentence ("A future ... module housing a ...").
    """
    out = []
    for pat in CODE_SPAN_PATTERNS:
        for m in pat.finditer(text):
            raw = m.group(1)
            line = text.count("\n", 0, m.start()) + 1
            # LaTeX escapes and HTML entities inside spans
            raw = raw.replace("\\_", "_").replace("\\#", "#").replace("\\%", "%")
            raw = raw.replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")
            raw = re.sub(r"<[^>]+>", " ", raw)         # nested markup
            raw = re.sub(r"\\[a-zA-Z]+", " ", raw)     # residual macros
            before = text[max(0, m.start() - 260):m.start()]
            # A TRAILING marker is as good as a leading one: the charter and
            # the benchmarks queue both write "`PhysProof/\u2026/Balaban.lean` (new)"
            # \u2014 the qualifier follows the span, so a backward-only window can
            # never see it. 80 chars is enough for "(new)" / "(to be built)"
            # without reaching the next sentence. (audit 2026-07-28)
            after = text[m.end():m.end() + 80]
            planned = bool(PLANNING_RE.search(before)
                           or re.match(r"\s*\((new|planned|future|to be built)\)", after, re.I))
            # Retraction context \u2014 the referent is named in order to disown it.
            disclosed = bool(DISCLOSURE_RE.search(before)
                             or DISCLOSURE_RE.search(after))
            # A JSON/dict span lists schema keys, not Lean declarations.
            if JSONISH_SPAN_RE.match(m.group(1)):
                continue
            for tok in re.split(r"[\s,;:()\[\]{}<>=|+*&\"]+", raw):
                tok = tok.strip().rstrip(".,;:").strip("`'\u2019")
                if tok:
                    out.append((tok, line, planned or disclosed))
    return out


# ---------------------------------------------------------------------------
# The Lean token universe
# ---------------------------------------------------------------------------

def build_token_set(verbose: bool = False) -> set[str]:
    """Every identifier-like token appearing anywhere in the implementation.

    Deliberately a *token* set rather than a declaration index: structure
    fields, private declarations, projections, JSON keys, Makefile variables
    and names bound inside `example`/`have` blocks all legitimately appear in
    prose, and a declaration-only index would false-positive on all of them.
    """
    toks: set[str] = set()
    tok_re = re.compile(r"[A-Za-z_][A-Za-z0-9_.'₀-₉]*")
    n_files = 0
    targets = []
    for tree in IMPL_TREES:
        base = os.path.join(ROOT, tree)
        if not os.path.isdir(base):
            continue
        for dirpath, _dirs, files in os.walk(base):
            for fn in files:
                if fn.endswith(IMPL_EXTS):
                    targets.append(os.path.join(dirpath, fn))
    for fn in list(IMPL_ROOT_FILES) + list(IMPL_DOTFILES_GLOB):
        p = os.path.join(ROOT, fn)
        if os.path.exists(p):
            targets.append(p)
    # Self-exclusion, two layers. (1) This file's own docstring and self-test
    # fixtures name the very fabrications it hunts. (2) `dashboard/src/assets/
    # *-paper.js` and `*-essay.js` are *bundled copies of the prose surfaces* —
    # generated content, not implementation — so leaving them in would let a
    # published paper certify its own invented names one step removed. Both
    # holes were live until the s738 ground-truth run caught them.
    selfpath = os.path.abspath(__file__)
    def _is_prose_bundle(path: str) -> bool:
        rel = os.path.relpath(path, ROOT)
        return rel.startswith(os.path.join("dashboard", "src", "assets"))
    targets = [t for t in targets
               if os.path.abspath(t) != selfpath and not _is_prose_bundle(t)]
    for path in targets:
                n_files += 1
                try:
                    with open(path, "r", errors="replace") as fh:
                        for line in fh:
                            for t in tok_re.findall(line):
                                toks.add(t)
                                # index every component so `namespace Foo` +
                                # bare `decl` both register, while the
                                # head/tail rule in name_present() keeps a
                                # fabricated head from riding a real tail
                                if "." in t:
                                    for part in t.split("."):
                                        if part:
                                            toks.add(part)
                except OSError:
                    continue
    if verbose:
        print(f"  indexed {len(toks)} tokens from {n_files} implementation files",
              file=sys.stderr)
    return toks


_GIT_ADDED_CACHE: set[str] | None = None


def path_ever_existed(relpath: str) -> bool:
    """Did this path exist at any commit? Uses one git call, cached."""
    global _GIT_ADDED_CACHE
    if _GIT_ADDED_CACHE is None:
        _GIT_ADDED_CACHE = set()
        try:
            out = subprocess.run(
                ["git", "log", "--all", "--pretty=format:", "--name-only",
                 "--diff-filter=AMR"],
                cwd=ROOT, capture_output=True, text=True, timeout=180,
            ).stdout
            for ln in out.splitlines():
                ln = ln.strip()
                if ln.endswith(".lean"):
                    _GIT_ADDED_CACHE.add(ln)
                    _GIT_ADDED_CACHE.add(os.path.basename(ln))
        except (OSError, subprocess.SubprocessError):
            pass
    return relpath in _GIT_ADDED_CACHE or os.path.basename(relpath) in _GIT_ADDED_CACHE


def load_allowlist() -> list[dict]:
    path = os.path.join(ROOT, ALLOWLIST_NAME)
    if not os.path.exists(path):
        return []
    try:
        with open(path) as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError):
        return []
    entries = data.get("entries", []) if isinstance(data, dict) else data
    return [e for e in entries
            if isinstance(e, dict) and e.get("match") and e.get("reason")]


def allowlisted(finding: dict, allowlist: list[dict]) -> dict | None:
    for e in allowlist:
        if e["match"] in finding["name"]:
            if e.get("file") and e["file"] != finding["file"]:
                continue
            return e
    return None


# ---------------------------------------------------------------------------
# Scan
# ---------------------------------------------------------------------------

def iter_surfaces():
    for d in SCAN_DIRS:
        base = os.path.join(ROOT, d)
        if not os.path.isdir(base):
            continue
        for dirpath, _dirs, files in os.walk(base):
            rel_dir = os.path.relpath(dirpath, ROOT)
            if any(rel_dir.startswith(p) for p in SKIP_PATH_PARTS):
                continue
            for fn in sorted(files):
                if fn.endswith(SCAN_EXTS):
                    yield os.path.join(dirpath, fn)
    for fn in SCAN_ROOT_FILES:
        p = os.path.join(ROOT, fn)
        if os.path.exists(p):
            yield p


_NONLEAN_BLOB: list[str] = []


def external_referent(tok: str) -> bool:
    """True when `tok` names something real in the NON-Lean implementation.

    The linter asks "does the prose's referent exist?". For a Claude Code hook
    event, a shell env var, or a detector's finding-type string, the answer is
    yes — it just isn't a Lean declaration. Reporting those as
    "FABRICATED NAME — absent from every Lean tree" is literally true and
    practically false, and it was the single largest false-positive class in
    the 2026-07-28 audit (10 of 15 sampled tokens).

    Deliberately a substring test over concatenated non-Lean sources: these
    names appear as dict keys, string literals, and JSON fields, so there is no
    identifier grammar to parse. Cheap because the blob is built once.
    """
    if tok in METASYNTACTIC:
        return True
    if not _NONLEAN_BLOB:
        parts = []
        # The auto-memory directory is outside the repo but its filenames are
        # real referents: docs cite `feedback_true_placeholder_fix_pattern` /
        # `project_axle_integration`, which ARE memory files. Index their
        # basenames so a correct cross-reference stops reading as fabrication.
        mem = os.path.expanduser(
            "~/.claude/projects/-home-mischa-projects-PhysProof/memory")
        if os.path.isdir(mem):
            parts.append("\n".join(os.listdir(mem)))
        roots = ["scripts", "dashboard/src", ".claude", "tests"]
        exts = (".py", ".sh", ".js", ".mjs", ".ts", ".json", ".toml", ".yml", ".yaml")
        for r in roots:
            base = os.path.join(ROOT, r)
            if not os.path.isdir(base):
                continue
            for dirpath, dirnames, files in os.walk(base):
                # `.claude/worktrees` holds whole nested checkouts (212 GB on the
                # main machine, 2026-11-14) and `.lake` holds build state; reading
                # them made this blob exhaust memory, so the gate died with a
                # MemoryError on main. Neither is a referent source.
                dirnames[:] = [d for d in dirnames
                               if d not in ("node_modules", "__pycache__", ".git",
                                            "worktrees", ".lake")]
                for fn in files:
                    if not fn.endswith(exts):
                        continue
                    try:
                        with open(os.path.join(dirpath, fn), "r", errors="replace") as fh:
                            parts.append(fh.read())
                    except OSError:
                        continue
        _NONLEAN_BLOB.append("\n".join(parts))
    return tok in _NONLEAN_BLOB[0]


def scan(verbose: bool = False) -> dict:
    toks = build_token_set(verbose=verbose)
    allowlist = load_allowlist()
    fabricated_name, fabricated_path, moved_path, allowed = [], [], [], []
    planned, advisory = [], []
    seen_name: set[tuple[str, str]] = set()
    n_checked = 0

    for path in iter_surfaces():
        rel = os.path.relpath(path, ROOT)
        try:
            with open(path, "r", errors="replace") as fh:
                text = fh.read()
        except OSError:
            continue

        adv_surface = is_advisory_surface(rel)
        for tok, line, is_planned in extract_spans(text):
            if tok in STOPWORDS or is_fragment(tok):
                continue
            # Metasyntactic placeholders are teaching a form, not naming a
            # referent — and they arrive on BOTH branches (`file.lean` is
            # path-like, `s_foo` is not), so the guard sits ahead of the split.
            if tok in METASYNTACTIC:
                continue

            if is_path_like(tok):
                if not tok.endswith(".lean"):
                    continue
                if tok.lower().endswith(NON_LEAN_EXTS[:0] or ()):  # no-op guard
                    continue
                cand = tok.lstrip("./")
                n_checked += 1
                if os.path.exists(os.path.join(ROOT, cand)):
                    continue
                # bare filename or partial path: accept if any tree file matches
                hit = False
                for tree in IMPL_TREES:
                    tb = os.path.join(ROOT, tree)
                    if not os.path.isdir(tb):
                        continue
                    for dirpath, _d, files in os.walk(tb):
                        if os.path.basename(cand) in files:
                            hit = True
                            break
                    if hit:
                        break
                if hit:
                    continue
                f = {"kind": "path", "name": tok, "file": rel, "line": line}
                a = allowlisted(f, allowlist)
                if a:
                    f["reason"] = a["reason"]
                    allowed.append(f)
                elif is_planned:
                    planned.append(f)
                elif adv_surface:
                    advisory.append(f)
                elif path_ever_existed(cand):
                    moved_path.append(f)
                else:
                    fabricated_path.append(f)
                continue

            if not looks_like_ident(tok):
                continue
            if tok.endswith(NON_LEAN_EXTS):
                continue
            n_checked += 1
            if name_present(tok, toks):
                continue
            key = (tok, rel)
            if key in seen_name:
                continue
            seen_name.add(key)
            f = {"kind": "name", "name": tok, "file": rel, "line": line}
            a = allowlisted(f, allowlist)
            if a:
                f["reason"] = a["reason"]
                allowed.append(f)
            elif is_planned:
                planned.append(f)
            elif adv_surface:
                advisory.append(f)
            elif external_referent(tok):
                # The referent EXISTS — just not in the Lean tree. Claude Code
                # hook names (SessionStart / PreToolUse), env vars
                # (PHYSPROOF_NUDGE_RATE_MIN), and detector finding-type strings
                # (true_injection, exists_weakened — emitted by
                # signature-registry.py) are all real names of real things.
                # "FABRICATED NAME — absent from every Lean tree" was the wrong
                # verdict on them: the linter's question is whether the prose's
                # referent exists, and it does. Advisory, with the location.
                # (audit 2026-07-28)
                f["reason"] = "referent exists outside the Lean tree"
                advisory.append(f)
            else:
                fabricated_name.append(f)

    return {
        "fabricated_name": fabricated_name,
        "fabricated_path": fabricated_path,
        "moved_path": moved_path,
        "planned": planned,
        "advisory_surface": advisory,
        "allowlisted": allowed,
        "stats": {
            "referents_checked": n_checked,
            "lean_tokens_indexed": len(toks),
            "critical": len(fabricated_name) + len(fabricated_path),
            "advisory": len(moved_path) + len(advisory),
            "planned": len(planned),
        },
    }


# ---------------------------------------------------------------------------
# Self-test: the s738 ground truth
# ---------------------------------------------------------------------------

MUST_FLAG = [
    # the 23-name RPI.lean family (three representatives)
    "WilsonActionGaugeInvariant.placeholder",
    "SchwingerFunctionClusterDecomposition.placeholder",
    "ReconstructedHamiltonianGap.placeholder",
    # the Aware Sun anchor-table entry
    "sun_restEnergy_suffices_wholeEarth_quantum",
    # the two Yang-Mills DAG/witness-depth identifiers
    "plaquetteVariable_gauge_invariant",
    "lattice_yang_mills_existence_unconditional",
]

MUST_NOT_FLAG = [
    # real project declarations, incl. private and structure fields
    "physproof_isAware", "physproof_isAwareRich", "declared_strictly_below_rich",
    "sun_restEnergy_suffices_wholeEarth_abInitio", "material_program_is_planetary",
    "wilsonAction_gauge_invariant", "lattice_to_wightman_unconditional",
    "H2_cech_cornucopia_unconditional", "hilbertSchmidt_isCompact",
    "su_n_simply_connected_axiom", "K_hasGap_bounded", "gapDetectorLength",
    "SQB_zero_of_concentrated", "klDivD_eq_zero_iff", "loss_forced_to_log",
    # Mathlib / core
    "Real.negMulLog", "Measure.ext_of_integral_eq_on_compactlySupported",
    "abs_sub_round", "Equiv.Perm", "InnerProductSpace",
    # vocabulary that must never be existence-checked
    "native_decide", "assert_no_sorry", "assert_pure_kernel", "sorryAx",
    "propext", "Classical.choice", "Quot.sound", "axiom_discharged",
]


# ---------------------------------------------------------------------------
# Record / journal verification (--check-records)
# ---------------------------------------------------------------------------

_TAGGED_CITATION_RE = re.compile(
    r"(?i)\b(theorem|lemma|def|definition|axiom|structure|class|abbrev|instance)s?"
    r"\s+`([^`\n]+)`"
)
_INLINE_TAGGED_SPAN_RE = re.compile(
    r"`\s*(theorem|lemma|def|axiom|structure|class|abbrev|instance)\s+"
    r"([A-Za-z_\u0391-\u03C9][A-Za-z0-9_.'\u00b7\u2070-\u209f\u0391-\u03C9]*)[^`\n]*`"
)
_BACKTICK_SPAN_RE = re.compile(r"(?<!`)`([^`\n]+)`(?!`)")
_MODULE_IDENT_RE = re.compile(r"^PhysProof(?:\.[A-Za-z_][A-Za-z0-9_']*)+$")
_DECL_NAME_EXTRACT_RE = re.compile(
    r"^([A-Za-z_\u0391-\u03C9][A-Za-z0-9_.'\u00b7\u2070-\u209f\u0391-\u03C9]*)"
)
_LEAN_CHAR_LIT_RE = re.compile(
    r"'(?:[^'\\\n]|\\(?:x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|[^\n]))'"
)
_RECORD_ATTR_MODS_RE = (
    r"(?:@\[[^\]]*\][ \t]*)*"
    r"(?:(?:public|private|protected|noncomputable|scoped|local|meta)[ \t]+)*"
)
_RECORD_NS_OPEN_RE = re.compile(
    r"^[ \t]*"
    + _RECORD_ATTR_MODS_RE
    + r"namespace[ \t]+([A-Za-z_'«»\u0391-\u03C9][A-Za-z0-9_.'«»\u00b7\u2070-\u209f\u0391-\u03C9]*)[ \t]*$"
)
_RECORD_SEC_OPEN_RE = re.compile(
    r"^[ \t]*"
    + _RECORD_ATTR_MODS_RE
    + r"section(?:[ \t]+([A-Za-z_'«»\u0391-\u03C9][A-Za-z0-9_.'«»\u00b7\u2070-\u209f\u0391-\u03C9]*))?[ \t]*$"
)
_RECORD_MUTUAL_OPEN_RE = re.compile(
    r"^[ \t]*" + _RECORD_ATTR_MODS_RE + r"mutual[ \t]*$"
)
_RECORD_SCOPE_END_RE = re.compile(
    r"^[ \t]*end(?:[ \t]+([A-Za-z_'«»\u0391-\u03C9][A-Za-z0-9_.'«»\u00b7\u2070-\u209f\u0391-\u03C9]*))?[ \t]*$"
)


def _strip_lean_comments_and_multiline_strings(src: str) -> str:
    """Strip nested `/- ... -/` comments, `--` line comments, `"..."` strings
    (including multi-line strings), `r#"..."#` raw strings, `'c'` char literals,
    and `` `(...) `` / `` `[...] `` syntax quotations to same-shape whitespace."""
    out: list[str] = []
    i = 0
    n = len(src)
    depth = 0
    in_line = False
    in_str = False
    in_guillemet = False
    in_raw = False
    raw_hashes = 0
    quote_stack: list[str] = []

    while i < n:
        c = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if in_guillemet:
            if c == "»":
                in_guillemet = False
                out.append(" " if quote_stack else "»")
                i += 1
                continue
            if c == "\n":
                in_guillemet = False
                out.append("\n")
                i += 1
                continue
            out.append(" " if quote_stack else c)
            i += 1
            continue
        if in_line:
            if c == "\n":
                in_line = False
                out.append("\n")
            else:
                out.append(" ")
            i += 1
            continue
        if in_raw:
            if c == '"' and src[i + 1:i + 1 + raw_hashes] == "#" * raw_hashes:
                out.append(" " * (raw_hashes + 1))
                i += raw_hashes + 1
                in_raw = False
                raw_hashes = 0
                continue
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if in_str:
            if c == "\\" and nxt:
                out.append(" \n" if nxt == "\n" else "  ")
                i += 2
                continue
            if c == '"':
                in_str = False
                out.append(" ")
                i += 1
                continue
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if depth > 0:
            if c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
                continue
            if c == "-" and nxt == "/":
                depth -= 1
                out.append("  ")
                i += 2
                continue
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if c == "«":
            in_guillemet = True
            out.append(" " if quote_stack else "«")
            i += 1
            continue
        if c == "/" and nxt == "-":
            depth = 1
            out.append("  ")
            i += 2
            if i < n:
                out.append("\n" if src[i] == "\n" else " ")
                i += 1
            continue
        if c == "-" and nxt == "-":
            in_line = True
            out.append("  ")
            i += 2
            continue
        if c == "r" and (
            i == 0 or not (src[i - 1].isalnum() or src[i - 1] in "_'«»\u00b7")
        ):
            k = 0
            while i + 1 + k < n and src[i + 1 + k] == "#":
                k += 1
            if i + 1 + k < n and src[i + 1 + k] == '"':
                in_raw = True
                raw_hashes = k
                out.append(" " * (k + 2))
                i += k + 2
                continue
        if c == "'" and (
            i == 0 or not (src[i - 1].isalnum() or src[i - 1] in "_'»\u00b7")
        ):
            cm = _LEAN_CHAR_LIT_RE.match(src, i)
            if cm:
                out.append(" " * (cm.end() - cm.start()))
                i = cm.end()
                continue
        if c == '"':
            in_str = True
            out.append(" ")
            i += 1
            continue
        if c == "`" and nxt in "([":
            quote_stack.append(")" if nxt == "(" else "]")
            out.append("  ")
            i += 2
            continue
        if quote_stack:
            if c in "([":
                quote_stack.append(")" if c == "(" else "]")
            elif c in ")]" and c in quote_stack:
                while quote_stack:
                    if quote_stack.pop() == c:
                        break
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        out.append(c)
        i += 1
    return "".join(out)


class RecordDeclUniverse(set):
    """Source-derived Lean declaration and namespace universe for `--check-records`."""

    def __init__(self) -> None:
        super().__init__()
        self.qual_decls_and_ns: set[str] = set()
        self.namespaces: set[str] = set()
        self.module_decls: dict[str, set[str]] = {}


def _pop_scope_frames(
    scope_stack: list[tuple[str, str | None]], end_name: str | None
) -> None:
    """Pop matching scope frame(s) on `end` or `end Foo.Bar` without underflowing."""
    if not end_name:
        if scope_stack:
            scope_stack.pop()
        return
    segs = [s for s in end_name.split(".") if s]
    if not segs:
        return
    if (
        len(scope_stack) >= len(segs)
        and [nm for _, nm in scope_stack[-len(segs):]] == segs
    ):
        del scope_stack[-len(segs):]
        return
    # Fallback when unnamed `section` / `mutual` frames sit above matching named frames
    idx = len(scope_stack)
    while idx > 0 and scope_stack[idx - 1][1] is None:
        idx -= 1
    if idx >= len(segs) and [nm for _, nm in scope_stack[idx - len(segs):idx]] == segs:
        del scope_stack[idx - len(segs):]


def _load_record_decl_universe(root_dir: str) -> RecordDeclUniverse:
    """Build the Lean declaration/namespace universe strictly from source files
    (`PhysProof.lean` and `PhysProof/**/*.lean`)."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _lean_decl_re import ATTRS, KINDS, NAME

    record_kinds = ("class[ \t]+inductive", "class[ \t]+abbrev") + tuple(KINDS)
    record_decl_re = re.compile(
        r"^(?P<indent>[ \t]*)"
        + ATTRS
        + r"(?:(?:public|private|protected|noncomputable|partial|unsafe|scoped|local|meta)[ \t]+)*"
        + r"(?P<kind>" + "|".join(record_kinds) + r")\s+" + NAME
    )

    known = RecordDeclUniverse()
    tok_re = re.compile(r"[A-Za-z_\u0391-\u03C9][A-Za-z0-9_.'\u00b7\u2070-\u209f\u0391-\u03C9]*")

    lean_files: list[str] = []
    root_lean = os.path.join(root_dir, "PhysProof.lean")
    if os.path.isfile(root_lean):
        lean_files.append(root_lean)
    lean_root = os.path.join(root_dir, "PhysProof")
    if os.path.isdir(lean_root):
        for dirpath, dirs, files in os.walk(lean_root):
            dirs.sort()
            for fn in sorted(files):
                if fn.endswith(".lean"):
                    lean_files.append(os.path.join(dirpath, fn))

    for fp in lean_files:
        try:
            with open(fp, encoding="utf-8", errors="replace") as fh:
                raw = fh.read()
        except OSError:
            continue
        rel_mod = os.path.relpath(fp, root_dir).replace(os.sep, "/")
        stem = os.path.splitext(os.path.basename(fp))[0]
        mod_decl_set = known.module_decls.setdefault(rel_mod, set())

        clean = _strip_lean_comments_and_multiline_strings(raw)
        scope_stack: list[tuple[str, str | None]] = []
        for ln in clean.split("\n"):
            ns_m = _RECORD_NS_OPEN_RE.match(ln)
            if ns_m:
                raw_ns = ns_m.group(1)
                for seg in raw_ns.split("."):
                    if seg:
                        scope_stack.append(("namespace", seg))
                        active_ns = [
                            s for kind, s in scope_stack
                            if kind == "namespace" and s is not None
                        ]
                        ns_full = ".".join(active_ns)
                        known.add(ns_full)
                        known.namespaces.add(ns_full)
                        known.qual_decls_and_ns.add(ns_full)
                continue
            sec_m = _RECORD_SEC_OPEN_RE.match(ln)
            if sec_m:
                sec_nm = sec_m.group(1)
                if sec_nm:
                    for seg in sec_nm.split("."):
                        if seg:
                            scope_stack.append(("section", seg))
                else:
                    scope_stack.append(("section", None))
                continue
            if _RECORD_MUTUAL_OPEN_RE.match(ln):
                scope_stack.append(("mutual", None))
                continue
            end_m = _RECORD_SCOPE_END_RE.match(ln)
            if end_m:
                _pop_scope_frames(scope_stack, end_m.group(1))
                continue
            dm = record_decl_re.match(ln)
            if dm:
                nm = re.split(r"\.\{", dm.group("name"))[0].rstrip(".")
                is_root = nm.startswith("_root_.")
                if is_root:
                    nm = nm[len("_root_."):]
                if not nm:
                    continue
                active_ns = [
                    s for kind, s in scope_stack
                    if kind == "namespace" and s is not None
                ]
                full_q = (
                    ".".join(active_ns) + "." + nm
                    if (active_ns and not is_root)
                    else nm
                )
                known.add(full_q)
                known.add(nm.split(".")[-1])
                known.qual_decls_and_ns.add(full_q)

                mod_decl_set.add(full_q)
                if full_q.startswith("PhysProof."):
                    mod_decl_set.add(full_q[len("PhysProof."):])
                if stem in active_ns and not is_root:
                    pos = len(active_ns) - 1 - active_ns[::-1].index(stem)
                    tail = active_ns[pos + 1:]
                    rel_q = (".".join(tail) + "." + nm) if tail else nm
                    mod_decl_set.add(rel_q)
        for m in tok_re.finditer(clean):
            known.add(m.group(0))
    return known


def _module_or_qualified_exists(
    mod_tok: str,
    root_dir: str,
    known_decls: set[str],
    known_qual_decls_and_ns: set[str] | None = None,
) -> bool:
    """Verify a `PhysProof.<Path>` reference against `PhysProof.lean`, `PhysProof/`,
    declared namespaces, and module/namespace-qualified declarations."""
    if mod_tok == "PhysProof.lean":
        return os.path.isfile(os.path.join(root_dir, "PhysProof.lean"))
    if mod_tok.endswith(".lean"):
        return False
    parts = mod_tok.split(".")
    if len(parts) < 2 or parts[0] != "PhysProof":
        return True
    # 1. Exact module file `PhysProof/A/B.lean`
    cand_full = os.path.join(root_dir, *parts) + ".lean"
    if os.path.isfile(cand_full):
        return True
    # 2. Declared `namespace PhysProof...` or root-qualified declaration `PhysProof...decl`
    qual_set = (
        known_qual_decls_and_ns
        if known_qual_decls_and_ns is not None
        else getattr(known_decls, "qual_decls_and_ns", None)
    )
    if qual_set is not None and mod_tok in qual_set:
        return True
    # 3. Module-qualified declaration `PhysProof.A.B.decl` declared inside `PhysProof/A/B.lean`
    module_decls = getattr(known_decls, "module_decls", None)
    for k in range(len(parts) - 1, 1, -1):
        cand_mod = os.path.join(root_dir, *parts[:k]) + ".lean"
        if os.path.isfile(cand_mod):
            rem = ".".join(parts[k:])
            if module_decls is not None:
                rel_mod = "/".join(parts[:k]) + ".lean"
                return rem in module_decls.get(rel_mod, ())
            if qual_set is not None:
                return rem in qual_set
            return rem in known_decls
    return False


def _record_decl_name_exists(
    cand: str,
    known_decls: set[str],
    qual_set: set[str] | None,
    namespaces_set: set[str] | None,
) -> bool:
    """Verify a non-`PhysProof.` declaration citation in `--check-records`."""
    if qual_set is not None and (cand in qual_set or f"PhysProof.{cand}" in qual_set):
        return True
    if cand in known_decls:
        return True
    if "." in cand and namespaces_set is not None:
        parent_ns = cand.rsplit(".", 1)[0]
        if parent_ns in namespaces_set or f"PhysProof.{parent_ns}" in namespaces_set:
            return False
    return name_present(cand, known_decls)


def check_records(targets: list[str], root_dir: str | None = None) -> dict:
    r"""Scan Markdown journals/capsules for fabricated `PhysProof.<Module>` or
    tagged `theorem \`<name>\`` citations."""
    base_root = os.path.abspath(root_dir) if root_dir else ROOT
    md_files: list[str] = []
    for t in targets:
        p = t if os.path.isabs(t) else os.path.abspath(t)
        if os.path.isfile(p):
            md_files.append(p)
        elif os.path.isdir(p):
            for dp, _dirs, fns in os.walk(p):
                for fn in sorted(fns):
                    if fn.endswith(".md"):
                        md_files.append(os.path.join(dp, fn))

    known_decls = _load_record_decl_universe(base_root)
    qual_set = getattr(known_decls, "qual_decls_and_ns", None)
    namespaces_set = getattr(known_decls, "namespaces", None)
    findings: list[dict] = []
    checked = 0

    for fp in sorted(set(md_files)):
        try:
            with open(fp, encoding="utf-8", errors="replace") as fh:
                text = fh.read()
        except OSError:
            continue
        try:
            rel = os.path.relpath(fp, base_root)
        except ValueError:
            rel = fp

        # Blank out fenced code blocks while keeping exact line numbers and offsets
        fenced_clean = re.sub(
            r"```.*?```",
            lambda m: "".join("\n" if ch == "\n" else " " for ch in m.group(0)),
            text,
            flags=re.DOTALL,
        )
        # Pre-blank inline code spans on the full document so 260/80-char slices
        # never bisect a backtick span and invert code vs prose.
        prose_mask = _BACKTICK_SPAN_RE.sub(
            lambda m: " " * len(m.group(0)),
            fenced_clean,
        )

        def _is_excused(start_pos: int, end_pos: int) -> bool:
            before = prose_mask[max(0, start_pos - 260):start_pos]
            after = prose_mask[end_pos:end_pos + 80]
            if PLANNING_RE.search(before) or re.match(
                r"\s*\((new|planned|future|to be built)\)", after, re.I
            ):
                return True
            if DISCLOSURE_RE.search(before) or DISCLOSURE_RE.search(after):
                return True
            return False

        seen_in_file: set[tuple[str, str, int]] = set()

        # 1. Backticked `PhysProof.<Path>` module / qualified-decl / `PhysProof.lean` references
        for m in _BACKTICK_SPAN_RE.finditer(fenced_clean):
            raw_span = m.group(1).strip()
            line_no = fenced_clean.count("\n", 0, m.start()) + 1
            if _is_excused(m.start(), m.end()):
                continue
            for piece in raw_span.split():
                tok = piece.strip(".,;:()[]{}\"'")
                if not _MODULE_IDENT_RE.match(tok):
                    continue
                checked += 1
                if not _module_or_qualified_exists(tok, base_root, known_decls, qual_set):
                    key = ("module", tok, line_no)
                    if key not in seen_in_file:
                        seen_in_file.add(key)
                        findings.append({
                            "kind": "fabricated_module",
                            "name": tok,
                            "file": rel,
                            "line": line_no,
                        })

        # 2. Explicitly tagged `theorem \`<name>\`` (or `\`theorem <name>\``) citations
        tagged_matches = []
        for m in _TAGGED_CITATION_RE.finditer(fenced_clean):
            tagged_matches.append((m.group(1).lower(), m.group(2).strip(), m.start(), m.end()))
        for m in _INLINE_TAGGED_SPAN_RE.finditer(fenced_clean):
            tagged_matches.append((m.group(1).lower(), m.group(2).strip(), m.start(), m.end()))

        for tag_kw, raw_name, s_pos, e_pos in tagged_matches:
            line_no = fenced_clean.count("\n", 0, s_pos) + 1
            if _is_excused(s_pos, e_pos):
                continue
            if "/" in raw_name or raw_name.endswith(".lean"):
                continue
            nm_m = _DECL_NAME_EXTRACT_RE.match(raw_name)
            if not nm_m:
                continue
            cand = re.split(r"\.\{", nm_m.group(1))[0].rstrip(".")
            if not cand or cand in METASYNTACTIC or cand in STOPWORDS or is_fragment(cand):
                continue
            if cand.startswith("PhysProof."):
                checked += 1
                if not _module_or_qualified_exists(cand, base_root, known_decls, qual_set):
                    key = ("decl", cand, line_no)
                    if key not in seen_in_file:
                        seen_in_file.add(key)
                        findings.append({
                            "kind": "fabricated_theorem",
                            "tag": tag_kw,
                            "name": cand,
                            "file": rel,
                            "line": line_no,
                        })
                continue
            checked += 1
            if not _record_decl_name_exists(cand, known_decls, qual_set, namespaces_set):
                key = ("decl", cand, line_no)
                if key not in seen_in_file:
                    seen_in_file.add(key)
                    findings.append({
                        "kind": "fabricated_theorem",
                        "tag": tag_kw,
                        "name": cand,
                        "file": rel,
                        "line": line_no,
                    })

    return {
        "files_scanned": len(set(md_files)),
        "citations_checked": checked,
        "findings": findings,
    }


def self_test() -> int:
    import tempfile

    print("lint-name-existence self-test (s738 ground truth + --check-records)")
    toks = build_token_set(verbose=True)
    failures = 0

    print("\n  MUST FLAG (fabricated at s738 — absent from every Lean tree):")
    for name in MUST_FLAG:
        present = name_present(name, toks)
        ident_ok = looks_like_ident(name) and name not in STOPWORDS
        ok = (not present) and ident_ok
        print(f"    {'PASS' if ok else 'FAIL'}  {name}"
              + ("" if ok else f"   (in_tree={present} ident_ok={ident_ok})"))
        failures += 0 if ok else 1

    print("\n  MUST NOT FLAG (real names, Mathlib, or vocabulary):")
    for name in MUST_NOT_FLAG:
        present = name_present(name, toks)
        filtered = (name in STOPWORDS) or (not looks_like_ident(name))
        ok = present or filtered
        why = "in-tree" if present else ("filtered" if filtered else "MISSING")
        print(f"    {'PASS' if ok else 'FAIL'}  {name}  ({why})")
        failures += 0 if ok else 1

    # Also self-test --check-records in an isolated temp repo
    with tempfile.TemporaryDirectory() as td:
        with open(os.path.join(td, "PhysProof.lean"), "w", encoding="utf-8") as fh:
            fh.write("import PhysProof.Demo.RealMod\n")
        os.makedirs(os.path.join(td, "PhysProof", "Demo", "EmptyPkg"), exist_ok=True)
        os.makedirs(os.path.join(td, "PhysProof", "Analysis"), exist_ok=True)
        with open(os.path.join(td, "PhysProof", "Demo", "RealMod.lean"), "w", encoding="utf-8") as fh:
            fh.write(
                "theorem real_verified_thm : Nat := by\n"
                "  have hsep : Nat := 0\n"
                "  exact hsep\n"
                "def multiline_note : String := \"\n"
                "namespace PhysProof.Demo.EvilStr\n"
                "def ghost_in_str : Nat := 0\n"
                "\"\n"
                "namespace PhysProof.QuantumDarwinism\n"
                "section InnerSec\n"
                "def in_sec : Nat := 0\n"
                "end InnerSec\n"
                "noncomputable section\n"
                "def in_noncomp : Nat := 1\n"
                "end\n"
                "noncomputable def toMState : Nat := 2\n"
                "end PhysProof.QuantumDarwinism\n"
                "namespace A\n"
                "namespace B.C\n"
                "theorem in_bc : True := trivial\n"
                "end B.C\n"
                "theorem d : True := trivial\n"
                "end A\n"
            )
        with open(os.path.join(td, "PhysProof", "Analysis", "Foo.lean"), "w", encoding="utf-8") as fh:
            fh.write(
                "namespace PhysProof.Axioms\n"
                "structure OrthogonalizingEvolution where\n"
                "  action : Nat\n"
                "end PhysProof.Axioms\n"
            )
        rec_md = os.path.join(td, "session-9999.md")
        with open(rec_md, "w", encoding="utf-8") as fh:
            fh.write(
                "Verified `PhysProof.lean`, `PhysProof.Demo.RealMod`, and `.lake/packages/mathlib/Permanent.lean`.\n"
                "Proved theorem `real_verified_thm`, `PhysProof.Demo.RealMod.real_verified_thm`,\n"
                "`PhysProof.QuantumDarwinism.toMState`, `PhysProof.Axioms`,\n"
                "and structure `PhysProof.Axioms.OrthogonalizingEvolution`.\n"
                "Also proved theorem `A.d` and theorem `A.B.C.in_bc`.\n"
                "Fabricated: theorem `totally_fabricated_s1059_thm`, `PhysProof.Demo.GhostMod`,\n"
                "`PhysProof.FakeRoot.lean`, `PhysProof.Demo.EmptyPkg`, `PhysProof.Demo.RealMod.hsep`,\n"
                "`PhysProof.Demo.EvilStr.ghost_in_str`, and theorem `A.in_bc`.\n"
                "Planned future theorem `future_planned_thm` (planned).\n"
            )
        rec_res = check_records([rec_md], root_dir=td)
        flagged_names = {f["name"] for f in rec_res["findings"]}
        expected_flagged = {
            "totally_fabricated_s1059_thm",
            "PhysProof.Demo.GhostMod",
            "PhysProof.FakeRoot.lean",
            "PhysProof.Demo.EmptyPkg",
            "PhysProof.Demo.RealMod.hsep",
            "PhysProof.Demo.EvilStr.ghost_in_str",
            "A.in_bc",
        }
        rec_ok = flagged_names == expected_flagged
        print(f"\n  --check-records synthetic test: {'PASS' if rec_ok else 'FAIL'} ({sorted(flagged_names)})")
        failures += 0 if rec_ok else 1

    print(f"\n  {'ALL PASS' if failures == 0 else str(failures) + ' FAILURE(S)'}")
    return 1 if failures else 0


# ---------------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--strict", action="store_true",
                    help="exit 1 when any critical finding survives the allowlist")
    ap.add_argument("--summary", action="store_true", help="one-line output")
    ap.add_argument("--json", action="store_true",
                    help="print the result as JSON on stdout instead of text: "
                         "on the whole-tree scan, the report object it also "
                         "writes to --report; under --check-records, the "
                         "citation check's result (findings and counts); "
                         "ignored by --self-test")
    ap.add_argument("--report", metavar="PATH", default=REPORT,
                    help="where the whole-tree scan writes its JSON report "
                         f"(default: {os.path.relpath(REPORT, ROOT)}); point it "
                         "elsewhere to leave the tracked report untouched")
    ap.add_argument("--self-test", action="store_true",
                    help="replay the s738 fabrications + control set")
    ap.add_argument("--check-records", nargs="+", metavar="FILE_OR_DIR",
                    help="verify Markdown journal/capsule citations against PhysProof/ and .decl-index.json")
    ap.add_argument("--root", type=str, default=None,
                    help="override repository root for --check-records testing")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    if args.check_records:
        rec = check_records(args.check_records, root_dir=args.root)
        if args.json:
            print(json.dumps(rec, indent=2))
        elif args.summary:
            print(
                f"check-records: {len(rec['findings'])} fabricated citation(s) "
                f"across {rec['files_scanned']} file(s) "
                f"({rec['citations_checked']} citation(s) checked)"
            )
        else:
            if rec["findings"]:
                print(
                    f"FABRICATED RECORD CITATIONS ({len(rec['findings'])}):",
                    file=sys.stderr,
                )
                for f in rec["findings"]:
                    print(
                        f"  [{f['kind']}] {f['name']}  ({f['file']}:{f['line']})",
                        file=sys.stderr,
                    )
            else:
                print(
                    f"check-records OK: {rec['citations_checked']} citation(s) verified "
                    f"across {rec['files_scanned']} file(s)."
                )
        return 1 if rec["findings"] else 0

    # Fail before the scan, not after it: a scan costs seconds to minutes, and
    # the atomic write (tmp file + os.replace) fails on each input refused
    # here. os.replace cannot put a file over a directory (IsADirectoryError).
    # An empty string resolves to the working directory, which the directory
    # check would refuse too; its own check names the actual mistake. A
    # symlink to a directory passes: os.replace swaps the link itself for the
    # report, which succeeds, so refusing it would change a run that works.
    if args.report == "":
        ap.error("--report: the path is empty")
    report_path = os.path.abspath(args.report)
    if os.path.isdir(report_path) and not os.path.islink(report_path):
        ap.error(f"--report: names a directory, not a file: {report_path}")
    if not os.path.isdir(os.path.dirname(report_path)):
        ap.error(f"--report: directory does not exist: {os.path.dirname(report_path)}")

    res = scan(verbose=args.verbose)
    st = res["stats"]

    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _atomic_json import write_json
    write_json(report_path, res, indent=2)

    if args.json:
        # The same object the report file holds; the exit status is the one
        # the text and --summary modes return.
        print(json.dumps(res, indent=2))
        return 1 if (args.strict and st["critical"]) else 0

    if args.summary:
        print(f"name-existence: {st['critical']} critical "
              f"({len(res['fabricated_name'])} name, {len(res['fabricated_path'])} path), "
              f"{st['advisory']} advisory, {st.get('planned', 0)} planned, "
              f"{len(res['allowlisted'])} allowlisted "
              f"({st['referents_checked']} referents checked)")
        return 1 if (args.strict and st["critical"]) else 0

    print("=" * 64)
    print("NAME/PATH EXISTENCE LINT — does the prose's referent exist?")
    print("=" * 64)

    if res["fabricated_path"]:
        print(f"\nFABRICATED PATH — never existed at any commit ({len(res['fabricated_path'])}):")
        for f in res["fabricated_path"]:
            print(f"  {f['name']}\n    {f['file']}:{f['line']}")

    if res["fabricated_name"]:
        print(f"\nFABRICATED NAME — absent from every Lean tree ({len(res['fabricated_name'])}):")
        for f in res["fabricated_name"]:
            print(f"  {f['name']}\n    {f['file']}:{f['line']}")

    if res["moved_path"]:
        print(f"\nMOVED PATH — advisory, existed once ({len(res['moved_path'])}):")
        for f in res["moved_path"]:
            print(f"  {f['name']}\n    {f['file']}:{f['line']}")

    if res.get("planned"):
        print(f"\nPLANNED — named as future work, correctly ({len(res['planned'])}):")
        for f in res["planned"][:12]:
            print(f"  {f['name']}  {f['file']}:{f['line']}")
        if len(res["planned"]) > 12:
            print(f"  ... and {len(res['planned']) - 12} more")

    if res.get("advisory_surface"):
        print(f"\nADVISORY SURFACE — predraft / chapter-plan scaffolding "
              f"({len(res['advisory_surface'])}):")
        for f in res["advisory_surface"][:12]:
            print(f"  {f['name']}  {f['file']}:{f['line']}")
        if len(res["advisory_surface"]) > 12:
            print(f"  ... and {len(res['advisory_surface']) - 12} more")

    if res["allowlisted"]:
        print(f"\nALLOWLISTED ({len(res['allowlisted'])}):")
        for f in res["allowlisted"]:
            print(f"  {f['name']}  {f['file']}:{f['line']}\n    reason: {f['reason']}")

    if not st["critical"] and not st["advisory"]:
        print("\nNo fabricated names or paths detected.")

    print("\n" + "=" * 64)
    print(f"SUMMARY: {len(res['fabricated_name'])} fabricated-name, "
          f"{len(res['fabricated_path'])} fabricated-path, "
          f"{st['advisory']} advisory, {st.get('planned', 0)} planned "
          f"({st['referents_checked']} referents checked against "
          f"{st['lean_tokens_indexed']} indexed Lean tokens; "
          f"{len(res['allowlisted'])} allowlisted)")
    in_root = os.path.commonpath([report_path, ROOT]) == ROOT
    print(f"Report: {os.path.relpath(report_path, ROOT) if in_root else report_path}")
    print("=" * 64)

    return 1 if (args.strict and st["critical"]) else 0


if __name__ == "__main__":
    sys.exit(main())
