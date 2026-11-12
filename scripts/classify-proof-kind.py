#!/usr/bin/env python3
"""
classify-proof-kind.py — Classify each .sorry-db entry into an honest bucket.

Produces an honest breakdown of the "done" count by joining signals from:
  - .conditional-form-report.json  → specified
  - .axiom-discharge-report.json   → axiom_discharged
  - .exfalso-vacuous-report.json   → vacuous
  - detect-vacuous.py              → vacuous
  - .refuted-axioms.json × .axiom-closure-census.json → warrant_empty
    (s888, D3a of prop-2026-08-26-001: a done entry whose transitive axiom
    closure contains a currently-declared KERNEL-REFUTED axiom establishes
    nothing — its warrant is void even though its proof body does real work.
    Computed from the primitive inputs, NOT from .warrant-empty-report.json's
    headline join, which reads this classifier's own output and would
    oscillate. Refutation artifacts are excluded, same rule as the detector.)
  - .inhabitation-only.json        → inhabitation_only
    (s888, D3b / prop-2026-08-20-002: a done theorem whose witness is
    constant AND whose statement admits no failing input. Curated registry —
    the s858 triage showed the pattern alone cannot distinguish
    correct-constant-witness theorems from inhabitation-only ones.)
  - else                            → genuine

Both new buckets refine `genuine` only (checked after specified /
axiom_discharged) and are EXCLUDED from headline_done — the honest
direction; the s888 landing dropped the headline exactly by the measured
13 + 7.

Writes enrichment back into .sorry-db (adds `proof_kind` field) and emits
a standalone summary to .proof-kind-summary.json.

The intent is to surface a separate headline like:

    Honest count:
      genuine:          594
      specified:         20   (conditional-form, hypotheses→conclusion)
      axiom_discharged:  71   (body is an axiom invocation)
      vacuous:            1   (exfalso from a false hypothesis)
      sorry (open):       2
    ─────────────────────────
    Total declarations: 688

Usage:
    python3 scripts/classify-proof-kind.py                  # read, enrich, print
    python3 scripts/classify-proof-kind.py --no-write       # read-only report
    python3 scripts/classify-proof-kind.py --summary        # counts only
    python3 scripts/classify-proof-kind.py --markdown       # formatted for briefing
"""

import argparse
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONDITIONAL_REPORT = os.path.join(PROJECT_DIR, ".conditional-form-report.json")
AXIOM_DISCHARGE_REPORT = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")
EXFALSO_REPORT = os.path.join(PROJECT_DIR, ".exfalso-vacuous-report.json")
CONCLUSION_DEFEQ_REPORT = os.path.join(PROJECT_DIR, ".conclusion-defeq-report.json")
ROOT_LEAN = os.path.join(PROJECT_DIR, "PhysProof.lean")
SUMMARY_PATH = os.path.join(PROJECT_DIR, ".proof-kind-summary.json")
REFUTED_AXIOMS_PATH = os.path.join(PROJECT_DIR, ".refuted-axioms.json")
AXIOM_CENSUS_PATH = os.path.join(PROJECT_DIR, ".axiom-closure-census.json")
INHABITATION_ONLY_PATH = os.path.join(PROJECT_DIR, ".inhabitation-only.json")


def load_json(path, default=None):
    if not os.path.exists(path):
        return default if default is not None else {}
    with open(path, "r") as fh:
        return json.load(fh)


def ensure_fresh_reports():
    """Refresh the 3 auxiliary reports if they're older than sorry-db, then
    sync silent axiom-discharge findings into .sorry-db so the classifier
    sees them as tracked entries.

    Returns a list of failure dicts ({script, report, returncode,
    stderr_tail}) so the caller can fail loud instead of silently
    classifying against a stale or missing report (a crashed detector must
    never inflate the genuine count)."""
    failures = []
    if not os.path.exists(SORRY_DB):
        return failures
    ref_mtime = os.path.getmtime(SORRY_DB)
    for script, report in [
        ("detect-conditional-form.py", CONDITIONAL_REPORT),
        ("detect-axiom-discharge.py", AXIOM_DISCHARGE_REPORT),
        ("detect-exfalso-vacuous.py", EXFALSO_REPORT),
        ("detect-conclusion-defeq-axiom.py", CONCLUSION_DEFEQ_REPORT),
    ]:
        need_refresh = False
        if not os.path.exists(report):
            need_refresh = True
        elif os.path.getmtime(report) < ref_mtime - 60:
            need_refresh = True
        if need_refresh:
            r = subprocess.run(
                ["python3", f"scripts/{script}", "--summary"],
                cwd=PROJECT_DIR, capture_output=True, text=True,
            )
            if r.returncode != 0:
                tail = (r.stderr or "").strip()[-500:]
                print(f"WARNING: {script} exited {r.returncode} during report "
                      f"refresh; stderr tail:\n{tail}", file=sys.stderr)
                failures.append({
                    "script": script,
                    "report": os.path.relpath(report, PROJECT_DIR),
                    "returncode": r.returncode,
                    "stderr_tail": tail,
                })
    # Silent axiom-discharge findings → tracked entries (idempotent no-op
    # when nothing is silent). Must run AFTER detect-axiom-discharge.py.
    r = subprocess.run(
        ["python3", "scripts/register-axiom-discharged.py"],
        cwd=PROJECT_DIR, capture_output=True, text=True,
    )
    if r.returncode != 0:
        tail = (r.stderr or "").strip()[-500:]
        print(f"WARNING: register-axiom-discharged.py exited {r.returncode}; "
              f"stderr tail:\n{tail}", file=sys.stderr)
        failures.append({
            "script": "register-axiom-discharged.py",
            "report": os.path.relpath(SORRY_DB, PROJECT_DIR),
            "returncode": r.returncode,
            "stderr_tail": tail,
        })
    return failures



def _vac_breakdown(sets) -> str:
    """Describe the vacuous bucket by its actual sources (s747).

    The bucket used to be printed as "N exfalso" regardless of provenance, so a
    hand-tagged disclosed tautology read as an exfalso-on-a-false-hypothesis
    finding — a wrong reason attached to a defensible verdict, and the shape
    that made `vacuous: 1` look like an undisclosed defect in meta-review.
    """
    by = sets.get("vacuous_by_source") or {}
    ex, tg = len(by.get("exfalso", ())), len(by.get("tagged", ()))
    ca = len(by.get("contradictory_axioms", ()))
    parts = []
    if ex:
        parts.append(f"{ex} exfalso")
    if tg:
        parts.append(f"{tg} tagged-tautology")
    if ca:
        parts.append(f"{ca} contradictory-axioms (proved from a jointly-"
                     "inconsistent pair; see assert_axiom_cooccurrence_confined)")
    return ", ".join(parts) if parts else "0 vacuous"


def _vac_meaning(sets) -> str:
    by = sets.get("vacuous_by_source") or {}
    ex, tg = len(by.get("exfalso", ())), len(by.get("tagged", ()))
    ca = len(by.get("contradictory_axioms", ()))
    if ex and not tg and not ca:
        return "Exfalso on a false hypothesis"
    if tg and not ex and not ca:
        return "Tagged tautology (definitional `rfl` / True-conclusion), disclosed in-source"
    if ca:
        return ("Exfalso / tagged tautology / proved from a jointly-"
                "inconsistent axiom pair (warrant-empty)")
    return "Exfalso on a false hypothesis, or a tagged tautology / True-conclusion"


def _norm_rel_file(path) -> str:
    """Normalize a repo-relative Lean path (`./PhysProof/A.lean` -> `PhysProof/A.lean`)."""
    if not path or not isinstance(path, str):
        return ""
    p = path.strip().replace("\\", "/")
    while p.startswith("./"):
        p = p[2:]
    if os.path.isabs(p):
        try:
            rel = os.path.relpath(p, PROJECT_DIR).replace("\\", "/")
            if not rel.startswith(".."):
                p = rel
        except ValueError:
            pass
    return os.path.normpath(p).replace("\\", "/") if p else ""


def _file_of_module(mod) -> str:
    """`PhysProof.A.B` -> `PhysProof/A/B.lean`."""
    if not mod or not isinstance(mod, str):
        return ""
    m = mod.strip()
    if not m:
        return ""
    return _norm_rel_file(m.replace(".", "/") + ".lean")


class _ScopedMatcher:
    """Matches `(normalized_rel_file, short_name)` pairs when `file` is available
    on both sides, falling back to bare `short_name` only when a legacy report
    row (or `.sorry-db` entry) lacks `file`."""

    def __init__(self):
        self.pairs = set()       # {(norm_rel_file, short_name)}
        self.bare = set()        # {short_name} for legacy rows without file/module
        self.all_names = set()   # union of short_names

    def add(self, name, file_path="", module=""):
        if not name:
            return
        short = str(name).strip().split()[-1]
        if not short:
            return
        self.all_names.add(short)
        norm_f = _norm_rel_file(file_path) or _file_of_module(module)
        if norm_f:
            self.pairs.add((norm_f, short))
        else:
            self.bare.add(short)

    def matches(self, name, entry_file="") -> bool:
        if not name:
            return False
        short = str(name).strip().split()[-1]
        if not short:
            return False
        if short in self.bare:
            return True
        norm_f = _norm_rel_file(entry_file)
        if norm_f:
            return (norm_f, short) in self.pairs
        return any(n == short for _, n in self.pairs)


def _warrant_empty_matcher() -> _ScopedMatcher:
    """Scoped `(file, short_name)` matcher for transitive refuted-axiom carriers."""
    matcher = _ScopedMatcher()
    sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
    from _warrant_lib import carrier_map
    registry = load_json(REFUTED_AXIOMS_PATH, {"axioms": []})
    try:
        census = load_json(AXIOM_CENSUS_PATH, {})
    except (OSError, ValueError):
        census = {}
    if not isinstance(census, dict):
        return matcher
    for decl, info in carrier_map(registry, census).items():
        if info.get("is_refutation_artifact"):
            continue
        matcher.add(decl.split(".")[-1], module=info.get("module") or "")
    return matcher


def _warrant_empty_names():
    """Short (unqualified) decl names whose transitive axiom closure carries a
    registry-refuted axiom — computed from the PRIMITIVE inputs (registry ×
    census) via the shared scripts/_warrant_lib.py (same join + artifact rule
    as detect-warrant-empty.py; single source, s888). Empty registry or
    missing census ⇒ empty set (never a crash; the bucket simply stays empty,
    which is the report-form degradation the detector uses too)."""
    return set(_warrant_empty_matcher().all_names)


def _inhabitation_only_matcher() -> _ScopedMatcher:
    """Scoped `(file, short_name)` matcher from `.inhabitation-only.json`."""
    matcher = _ScopedMatcher()
    reg = load_json(INHABITATION_ONLY_PATH, {"entries": []})
    for e in reg.get("entries", []):
        if isinstance(e, dict) and e.get("name"):
            matcher.add(
                str(e.get("name", "")).strip(),
                file_path=e.get("file", ""),
                module=e.get("module", ""),
            )
    return matcher


def _inhabitation_only_names():
    """Short decl names from the curated .inhabitation-only.json registry
    (s858 Bucket-C triage, approved s888 via D3)."""
    return set(_inhabitation_only_matcher().all_names)


def _sorry_transitive_names():
    """Short decl names whose transitive KERNEL closure contains `sorryAx`.

    Read straight off `.axiom-closure-census.json` — the kernel's own answer
    via `collectAxioms`, not a source scan. A declaration here is not proved:
    something it depends on is still a `sorry`, whether or not its own body
    contains one. That is strictly weaker than every other "done" bucket, so
    it is checked FIRST among the refinements (2026-09-07).

    Why this bucket has to exist. The sorry scanner counts `sorry` TOKENS in
    a declaration's own text, so a theorem with a clean body that calls a
    sorry'd definition scanned as fully proved and was bucketed `genuine`.
    Eight done records were in that state when this landed: the six-member
    holonomy / parallelTransport cluster in `Connection.lean` and the two
    WickRotation results, all inheriting `sorryAx` from the s840 deletion of
    the `horizontalLift_ode_*` pair, plus `OperatorValuedDistribution.adjoint`
    from the 2026-09-07 deletion of `adjointFieldMap_exists_axiom`. Both
    deletions were correct and directed; what was wrong was that the holes
    they deliberately opened kept being counted as proofs.

    Missing census ⇒ empty raw refinement set. This is not certification:
    the separate strict content/coverage status withholds qualified headline
    counts and labels each entry unverified unless its exact module-qualified
    closure is present in a valid pair.

    Returns (module, short-name) PAIRS, not bare short names, and the join
    is on both. Bare short names over-count: `adjoint` names two unrelated
    declarations here, `OperatorValuedDistribution.adjoint` (carries
    `sorryAx`) and `UnboundedOperator.adjoint` (pure kernel — `propext`,
    `Classical.choice`, `Quot.sound`), and a last-segment match pulled the
    innocent one into the bucket on this bucket's first run. Caught by
    checking the census for every entry whose last segment is `adjoint`
    instead of trusting the count. `_warrant_empty_names` above still joins
    on bare short names and has the same latent hazard.
    """
    try:
        census = load_json(AXIOM_CENSUS_PATH, {})
    except (OSError, ValueError):
        return set()
    if not isinstance(census, dict) or not isinstance(census.get("impure", {}), dict):
        return set()
    impure = census.get("impure", {}) or {}
    return {(rec.get("module") or "", decl.split(".")[-1])
            for decl, rec in impure.items()
            if isinstance(rec, dict) and "sorryAx" in (rec.get("axioms") or [])}


def _load_census_evidence():
    """Load one pair and validate those exact objects; never trust old flags."""
    census = pure = None
    generated = None
    try:
        census = load_json(AXIOM_CENSUS_PATH, None)
        pure = load_json(os.path.join(PROJECT_DIR, ".axiom-closure-pure.json"), None)
        generated = census.get("generated") if isinstance(census, dict) else None
        spec = importlib.util.spec_from_file_location(
            "axiom_closure_census", os.path.join(PROJECT_DIR, "scripts", "axiom-closure-census.py"))
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        status = mod.census_status(census, pure, root=PROJECT_DIR)
        if not isinstance(status, dict):
            raise ValueError("census status was not a dict")
        status.setdefault("generated", generated)
    except Exception as exc:  # cannot tell -> no evidence, never optimistic
        status = {"current": False, "generated": generated,
                  "reasons": [f"census status could not be evaluated: {exc}"]}
    return census, pure, status


def _census_disclosure():
    """Compatibility tuple backed by the same strict content/coverage predicate."""
    _census, _pure, status = _load_census_evidence()
    return (status.get("current") is True, status.get("generated"),
            list(status.get("reasons") or []))


def _entry_closure(entry, census, pure, current):
    """Module-qualified unique lookup. Missing or ambiguous means unverified."""
    if not current:
        return "unverified", None
    from _honesty_binding import resolve_entry
    result = resolve_entry(entry, census, pure, root=PROJECT_DIR)
    if result["status"] == "unknown":
        return "unverified", None
    return ("non-kernel-axioms" if result["status"] == "impure" else "pure-kernel-census"), result["extra_axioms"]


def _module_of_file(path):
    """`PhysProof/A/B/C.lean` -> `PhysProof.A.B.C`, matching the census's
    `module` field. Returns "" for a missing/odd path so the caller's tuple
    simply fails to match rather than matching everything."""
    if not path or not path.endswith(".lean"):
        return ""
    return path[:-len(".lean")].replace("/", ".")


def build_classifier():
    conditional = load_json(CONDITIONAL_REPORT, {"conditional_form": []})
    axiom_disc = load_json(AXIOM_DISCHARGE_REPORT, {"findings": []})
    exfalso = load_json(EXFALSO_REPORT, {"findings": []})
    warrant_empty_m = _warrant_empty_matcher()
    inhabitation_only_m = _inhabitation_only_matcher()
    sorry_transitive = _sorry_transitive_names()

    specified_m = _ScopedMatcher()
    specified_headline_m = _ScopedMatcher()
    for e in conditional.get("conditional_form", []) + conditional.get("tautological", []):
        if not isinstance(e, dict) or not e.get("name"):
            continue
        specified_m.add(e["name"], file_path=e.get("file", ""), module=e.get("module", ""))
        if e.get("counted_as_done"):
            specified_headline_m.add(
                e["name"], file_path=e.get("file", ""), module=e.get("module", "")
            )

    axiom_discharged_m = _ScopedMatcher()
    for e in axiom_disc.get("findings", []):
        if isinstance(e, dict) and e.get("theorem"):
            axiom_discharged_m.add(
                e["theorem"], file_path=e.get("file", ""), module=e.get("module", "")
            )
    # Conclusion-defeq-to-axiom findings (s797, Bundle B of the 2026-08-06
    # audit execution): HIGH-severity obtain-rebuild / axiom-chain /
    # transitive shapes are axiom discharge that dodges the first-token
    # syntactic pattern — the route the three millennium closures used and
    # self-documented ("first tactic is `obtain`, not `exact` of the
    # axiom"). Medium (axiom_branch) findings are report-only pending
    # their own decision.
    concl_defeq = load_json(CONCLUSION_DEFEQ_REPORT, {"findings": []})
    for e in concl_defeq.get("findings", []):
        if isinstance(e, dict) and e.get("severity") == "high" and e.get("theorem"):
            axiom_discharged_m.add(
                e["theorem"], file_path=e.get("file", ""), module=e.get("module", "")
            )

    # Contradictory-axiom carriers (prop-2026-08-05-002, approved 2026-08-06,
    # option (b)): the names listed in PhysProof.lean's
    # `assert_axiom_cooccurrence_confined` guard are proved from a jointly-
    # inconsistent axiom pair — sorry-free, non-conditional, non-discharged,
    # and warrant-empty. Classified vacuous with their own source tag.
    contradictory_m = _ScopedMatcher()
    try:
        census_for_contra = load_json(AXIOM_CENSUS_PATH, {})
    except (OSError, ValueError):
        census_for_contra = {}
    census_impure = census_for_contra.get("impure") if isinstance(census_for_contra, dict) else None
    try:
        with open(ROOT_LEAN, encoding="utf-8") as fh:
            root_src = fh.read()
        m = re.search(
            r"assert_axiom_cooccurrence_confined\s+((?:[\w.]+\s+)+?)to\s+"
            r"((?:\s*[\w.]+)+)", root_src)
        if m:
            for full in m.group(2).split():
                parts = full.split(".")
                short = parts[-1]
                file_cand = ""
                for k in range(len(parts) - 1, 0, -1):
                    cand = _file_of_module(".".join(parts[:k]))
                    if cand and os.path.exists(os.path.join(PROJECT_DIR, cand)):
                        file_cand = cand
                        break
                if not file_cand and isinstance(census_impure, dict):
                    if full in census_impure and isinstance(census_impure[full], dict):
                        file_cand = _file_of_module(census_impure[full].get("module"))
                    else:
                        mods = {
                            rec.get("module")
                            for d, rec in census_impure.items()
                            if isinstance(rec, dict)
                            and d.split(".")[-1] == short
                            and rec.get("module")
                        }
                        if len(mods) == 1:
                            file_cand = _file_of_module(next(iter(mods)))
                contradictory_m.add(short, file_path=file_cand)
    except OSError:
        pass

    # Vacuous has TWO sources and they mean different things (s747 fix): a
    # high-severity exfalso finding, OR a `vacuous` flag carried on the
    # .sorry-db entry itself.
    vacuous_m = _ScopedMatcher()
    for e in exfalso.get("findings", []):
        if isinstance(e, dict) and e.get("severity") == "high" and e.get("name"):
            vacuous_m.add(e["name"], file_path=e.get("file", ""), module=e.get("module", ""))

    vacuous_by_source = {"exfalso": set(), "tagged": set(),
                         "contradictory_axioms": set()}
    vacuous_source_by_identity = {}

    def classify(entry):
        name = entry.get("decl_name") or entry.get("name", "")
        status = entry.get("status", "?")
        if status != "done":
            # Open/stuck/ready — status is authoritative
            return status
        # Provenance gate (audit 2026-06-16, #1): a done entry whose declaration
        # no longer exists as a proof in the current tree (vanished / missing /
        # axiomatized) is NOT a genuine proof — bucket as 'stale', excluded from
        # the headline. `provenance` is set by sorry-scan.sh; absent (None) on a
        # not-yet-rescanned db, in which case we fall through (backward-compatible).
        prov = entry.get("provenance")
        if prov is not None and prov not in ("present", "unverifiable"):
            return "stale"
        entry_file = entry.get("file") or ""
        norm_entry_file = _norm_rel_file(entry_file)
        base = name.split()[-1] if name else name  # strip 'theorem '/'def ' prefix
        if contradictory_m.matches(base, entry_file):
            vacuous_by_source["contradictory_axioms"].add(
                f"{norm_entry_file}:{name}" if norm_entry_file else name
            )
            vacuous_source_by_identity[(norm_entry_file, name)] = "contradictory_axioms"
            return "vacuous"
        if vacuous_m.matches(base, entry_file):
            vacuous_by_source["exfalso"].add(
                f"{norm_entry_file}:{name}" if norm_entry_file else name
            )
            vacuous_source_by_identity[(norm_entry_file, name)] = "exfalso"
            return "vacuous"
        # Existing `vacuous` tag from detect-vacuous.py or a hand-tagged
        # disclosed tautology.
        if entry.get("vacuous"):
            vacuous_by_source["tagged"].add(
                f"{norm_entry_file}:{name}" if norm_entry_file else name
            )
            vacuous_source_by_identity[(norm_entry_file, name)] = "tagged"
            return "vacuous"
        if specified_m.matches(base, entry_file):
            return "specified"
        if axiom_discharged_m.matches(base, entry_file):
            return "axiom_discharged"
        # s888 (D3, prop-2026-08-26-001): the two buckets that refine what
        # would otherwise be `genuine`.
        if (_module_of_file(norm_entry_file or entry_file), base) in sorry_transitive:
            return "sorry_transitive"
        if warrant_empty_m.matches(base, entry_file):
            return "warrant_empty"
        if inhabitation_only_m.matches(base, entry_file):
            return "inhabitation_only"
        return "genuine"

    return classify, {
        "specified_set": set(specified_m.all_names),
        "specified_headline_set": set(specified_headline_m.all_names),
        "axiom_discharged_set": set(axiom_discharged_m.all_names),
        "vacuous_set": set(vacuous_m.all_names),
        "vacuous_by_source": vacuous_by_source,
        "vacuous_source_by_identity": vacuous_source_by_identity,
        "warrant_empty_set": set(warrant_empty_m.all_names),
        "inhabitation_only_set": set(inhabitation_only_m.all_names),
        "sorry_transitive_set": sorry_transitive,
        "specified_headline_matcher": specified_headline_m,
        "axiom_discharged_matcher": axiom_discharged_m,
        "vacuous_matcher": vacuous_m,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--no-write", action="store_true",
                    help="don't modify .sorry-db, just print report")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--markdown", action="store_true",
                    help="emit briefing-style markdown block")
    args = ap.parse_args()

    detector_failures = [] if args.no_write else ensure_fresh_reports()
    # Fail loud when a detector crashed AND its report file is absent —
    # load_json's empty default would classify every done theorem as
    # 'genuine', silently inflating the honest count.
    fatal = [
        f for f in detector_failures
        if not os.path.exists(os.path.join(PROJECT_DIR, f["report"]))
    ]
    if fatal:
        for f in fatal:
            print(f"ERROR: {f['script']} failed (exit {f['returncode']}) and "
                  f"{f['report']} is missing — classification would default "
                  f"to 'genuine'. Aborting.", file=sys.stderr)
        return 1

    db = load_json(SORRY_DB)
    if not db:
        print("No .sorry-db found.", file=sys.stderr)
        return 1

    classify, sets = build_classifier()

    counts = {
        "genuine": 0, "specified": 0, "axiom_discharged": 0, "vacuous": 0,
        "warrant_empty": 0, "inhabitation_only": 0, "sorry_transitive": 0,
        "stale": 0,
        "stuck": 0, "ready": 0, "blocked": 0, "open": 0, "other": 0,
    }
    bucketed = {k: [] for k in counts}
    # Dedupe by FULL identity (file, decl_name, line) before bucketing (audit
    # 2026-06-16, #3): duplicate done entries double-counted the headline
    # (axiom_discharged read 76 vs 73 unique). NEVER dedupe by base name —
    # killingForm_negative_definite (abstract vs concrete) and ~17 other base
    # names are legitimately shared across files; identity keeps them distinct.
    seen_identity = set()
    duplicate_entries = 0
    for entry in db.get("sorrys", []):
        # Orphan task-markers (kind=="orphan", no source declaration — created
        # by `attempt-log --allow-orphan`) are not proofs and must never
        # inflate the headline count. 2026-05-20 audit: one such stub
        # (BosonNParticleSpace.commit1_refactor) had counted as `genuine`
        # since session 328, putting headline_done one above .sorry-db's
        # own stats.done rollup.
        if entry.get("kind") == "orphan":
            continue
        identity = (entry.get("file", ""),
                    entry.get("decl_name") or entry.get("name", ""),
                    entry.get("line"))
        if identity in seen_identity:
            duplicate_entries += 1
            continue
        seen_identity.add(identity)
        kind = classify(entry)
        entry["proof_kind"] = kind
        entry["proof_form_kind"] = kind
        if kind in counts:
            counts[kind] += 1
        else:
            counts["other"] += 1
            kind = "other"
        bucketed[kind].append(entry.get("decl_name") or entry.get("name", "?"))

    # Silent findings: theorems that are axiom-discharged / conditional-form / vacuous
    # but are NOT in .sorry-db at all. These don't count toward the "done" count,
    # but they DO appear in headline theorem counts elsewhere.
    sorry_db_names = set()
    sorry_db_pairs = set()
    sorry_db_bare_only = set()
    for e in db.get("sorrys", []):
        raw_n = e.get("decl_name") or e.get("name", "")
        short_n = raw_n.split()[-1] if raw_n else ""
        if not short_n:
            continue
        sorry_db_names.add(short_n)
        sorry_db_names.add(raw_n)
        nf = _norm_rel_file(e.get("file") or "")
        if nf:
            sorry_db_pairs.add((nf, short_n))
        else:
            sorry_db_bare_only.add(short_n)

    def _collect_silent(matcher_key, fallback_key):
        matcher = sets.get(matcher_key)
        if matcher is None:
            return [n for n in sets.get(fallback_key, ()) if n not in sorry_db_names]
        out = []
        for f, n in sorted(matcher.pairs):
            if (f, n) in sorry_db_pairs or n in sorry_db_bare_only:
                continue
            out.append(f"{f}:{n}" if n in sorry_db_names else n)
        for n in sorted(matcher.bare):
            if n not in sorry_db_names:
                out.append(n)
        return out

    # Silent = headline-inflating but not tracked. Helper lemmas flagged by the
    # detector but never counted toward the .sorry-db `done` total are not
    # fraud and don't belong in the silent set.
    silent_specified = _collect_silent("specified_headline_matcher", "specified_headline_set")
    silent_axiom_disc = _collect_silent("axiom_discharged_matcher", "axiom_discharged_set")
    silent_vacuous = _collect_silent("vacuous_matcher", "vacuous_set")

    # s751 — per-entry vacuous detail, so consumers can distinguish a DISCLOSED
    # tautology from an undisclosed one. The bucket has always had two very
    # different inhabitants: an `exfalso` discharged from a false hypothesis
    # (the fraud pattern the bucket exists to catch) and a definitional `rfl`
    # that is tagged and carries an in-source honesty note (the framework
    # working). meta-review.py's gate could not tell them apart and therefore
    # demanded a count that is only reachable by deleting an honest disclosure.
    DISCLOSURE_TAGS = {"tautological", "definitional-rfl", "tracked-tautology"}
    # s891 — a fourth disclosure path, deliberately STRONGER than the three
    # above, added because the vocabulary could not describe what two of the
    # three vacuous entries actually are.
    #
    # All three legacy tags name a definitional `rfl`. Neither
    # `quantumDiscord_nonneg` (whose definition collapses, so it proves 0 <= 0)
    # nor `wilsonAction_continuum_limit` (whose conclusion never mentions the
    # Wilson action) is one. Session 797 retagged both `proof_kind:vacuous` and
    # wrote the two most explicit honesty notes in their files -- and could
    # apply no tag, because none fit. meta-review has therefore auto-drafted the
    # same FAIL four times (prop-2026-08-12-016, -08-18-001, -08-21-001, and the
    # s891 run) in words that fit neither case ("an exfalso from a false
    # hypothesis, or a trivial proof carrying no disclosure tag"), so every
    # reader who checked at source correctly saw a disclosed entry and moved on.
    # A true finding, unactionable as worded, renewing itself on a cadence.
    #
    # This tag is honoured ONLY when the disclosure is confirmed in the
    # declaration's own source region. The tag alone discharges nothing, so it
    # cannot be applied to an undisclosed entry, and deleting the note flips the
    # entry back to undisclosed -- the disclosure cannot go stale silently, the
    # same two-sided property the contradictory_axioms arm below relies on.
    #
    # The marker set was read OFF THE CORPUS (n=2), not invented: the two
    # phrases are what s797 actually wrote. `vacuous-disclosed-in-source` is the
    # canonical form for new disclosures; the two legacy phrases are kept so
    # existing honest prose is load-bearing rather than requiring a rewrite.
    SOURCE_CONFIRMED_TAG = "vacuous-disclosed-in-source"
    IN_SOURCE_DISCLOSURE_MARKERS = (
        "VACUOUS AS STATED",          # MassGapFromLattice.lean, s797
        "SORRY STATUS: DEGENERATE",   # SpectrumBroadcast.lean, s797
        SOURCE_CONFIRMED_TAG,         # canonical form for new disclosures
    )
    _DECL_START = re.compile(
        r"^\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+|noncomputable\s+)*"
        r"(?:theorem|lemma|def|structure|class|instance|abbrev|axiom|example)\b"
    )

    def _disclosure_in_source(rel_path, line_no):
        """True when a disclosure marker sits in this declaration's own region.

        The region runs from 60 lines above the declaration (its docstring) to
        the next top-level declaration below it, capped at 200 lines -- s797
        put one note in the docstring above and the other 27 lines into the
        proof body, so neither direction alone is enough.
        """
        if not rel_path or not line_no:
            return False
        path = os.path.join(PROJECT_DIR, rel_path)
        try:
            with open(path, encoding="utf-8", errors="replace") as fh:
                lines = fh.readlines()
        except OSError:
            return False
        start = max(0, int(line_no) - 60)
        end = min(len(lines), int(line_no) + 200)
        for idx in range(int(line_no), end):
            if _DECL_START.match(lines[idx]) and idx > int(line_no):
                end = idx
                break
        region = "".join(lines[start:end])
        return any(m in region for m in IN_SOURCE_DISCLOSURE_MARKERS)
    _by_src = sets.get("vacuous_by_source") or {}
    _exfalso_names = set(_by_src.get("exfalso", ()))
    # s820: `vacuous_by_source` above already splits the bucket THREE ways, but
    # this loop only ever read the exfalso arm and collapsed the other two into
    # "tagged" — so a carrier of a jointly-inconsistent axiom pair was reported
    # with the same source label as `gluonRep_dim`, a disclosed definitional
    # `rfl`, and (carrying no tag) was additionally reported as UNDISCLOSED.
    # Both halves were wrong: the carriers are the most serious inhabitant of
    # the bucket, and they are disclosed — by name, in the two-sided
    # `assert_axiom_cooccurrence_confined` guard in PhysProof.lean, which is
    # where this classifier reads them from in the first place. Changes no
    # count and no classification; only what the detail field admits.
    _contradictory_names = set(_by_src.get("contradictory_axioms", ()))
    _source_by_identity = sets.get("vacuous_source_by_identity") or {}
    vacuous_detail = []
    for entry in db.get("sorrys", []):
        if entry.get("proof_kind") != "vacuous":
            continue
        vname = entry.get("decl_name") or entry.get("name", "?")
        vfile = _norm_rel_file(entry.get("file") or "")
        vtags = set(entry.get("tags") or [])
        ident_source = _source_by_identity.get((vfile, vname))
        if ident_source:
            source = ident_source
        elif vname in _exfalso_names or f"{vfile}:{vname}" in _exfalso_names:
            source = "exfalso"
        elif vname in _contradictory_names or f"{vfile}:{vname}" in _contradictory_names:
            source = "contradictory_axioms"
        else:
            source = "tagged"
        # An exfalso finding is never excused by a tag: the tag documents a
        # tautology, not a discharge from a contradiction. A contradictory-axiom
        # carrier is disclosed by its membership in the PhysProof.lean guard —
        # the guard is two-sided, so the disclosure cannot go stale silently.
        if source == "exfalso":
            disclosed = False
        elif source == "contradictory_axioms":
            disclosed = True
        else:
            disclosed = bool(vtags & DISCLOSURE_TAGS)
        # s891: the source-confirmed path. Requires BOTH the tag and a marker in
        # the declaration's own source region, so it is strictly stronger than
        # the three legacy tags (which pass on the tag alone). Never weakens an
        # exfalso verdict -- a tag documents a tautology, not a discharge from a
        # contradiction, and that rule stands above.
        source_confirmed = False
        if source != "exfalso" and SOURCE_CONFIRMED_TAG in vtags:
            source_confirmed = _disclosure_in_source(entry.get("file"), entry.get("line"))
            disclosed = disclosed or source_confirmed
        vacuous_detail.append({
            "name": vname,
            "source": source,
            "disclosed": disclosed,
            "disclosure_tags": sorted(vtags & DISCLOSURE_TAGS),
            "source_confirmed": source_confirmed,
        })
    vacuous_undisclosed = [v["name"] for v in vacuous_detail if not v["disclosed"]]

    census, pure, census_status = _load_census_evidence()
    census_current = census_status.get("current") is True
    census_generated = census_status.get("generated")
    census_reasons = list(census_status.get("reasons") or [])
    proof_form_headline = counts["genuine"] + counts["specified"] + counts["axiom_discharged"]
    qualified_headline = qualified_genuine = unknown_done = incomplete_done = impure_genuine = 0
    qualified_seen = set()
    for entry in db.get("sorrys", []):
        evidence, axioms = _entry_closure(entry, census, pure, census_current and not detector_failures)
        entry["proof_evidence_status"] = evidence
        entry["proof_evidence_extra_axioms"] = axioms
        identity = (entry.get("file", ""), entry.get("decl_name") or entry.get("name", ""), entry.get("line"))
        if entry.get("kind") == "orphan" or identity in qualified_seen:
            continue
        qualified_seen.add(identity)
        if entry.get("proof_kind") not in ("genuine", "specified", "axiom_discharged"):
            continue
        if evidence == "unverified":
            unknown_done += 1
        elif "sorryAx" in axioms:
            incomplete_done += 1
        else:
            qualified_headline += 1
        if entry.get("proof_kind") == "genuine":
            qualified_genuine += evidence == "pure-kernel-census"
            impure_genuine += evidence == "non-kernel-axioms"
    evidence_complete = census_current and not detector_failures and unknown_done == 0
    summary = {
        "generated": datetime.now(timezone.utc).isoformat(),
        # s920 R2: whether the kernel census behind sorry_transitive and
        # warrant_empty describes this source tree and build. A label, not a
        # count: false means those two buckets read the last census that
        # could be measured (see `_census_disclosure`).
        "census_current": census_current,
        "census_generated": census_generated,
        "census_reasons": census_reasons,
        "counts": counts,  # retained raw proof-FORM taxonomy, never certification
        "proof_form_counts": dict(counts),
        "proof_form_headline_done": proof_form_headline,
        "evidence_status": ("unverified" if not census_current or detector_failures
                            else "current-census" if evidence_complete else "partially-unverified"),
        "counts_complete": evidence_complete,
        "confirmed_headline_done": qualified_headline if evidence_complete else None,
        "confirmed_genuine_count": qualified_genuine if evidence_complete else None,
        "headline_done_scope": "Legacy raw proof-form work tracking: genuine + specified + axiom_discharged; not compiled evidence or certification.",
        "confirmed_headline_done_scope": "Current-census admission-free subset; permits disclosed nonstandard axioms except sorryAx. Not selected-kernel or scientific certification.",
        "honest_genuine_count_scope": "Legacy raw source-form genuine residual; not an axiom-free or kernel-verified claim.",
        "confirmed_genuine_count_scope": "Source-form genuine with only standard axioms in the current compiled census; not independent replay.",
        "kernel_certification": "not-assessed-by-classifier",
        "unverified_done_count": unknown_done,
        "incomplete_done_count": incomplete_done,
        "census_impure_genuine_count": impure_genuine,
        "source_to_artifact_correspondence": "not-established-by-census",
        "total_declarations": sum(counts.values()),
        "honest_genuine_count": counts["genuine"],
        # Headline "done" = live done entries that removed a real sorry: genuine +
        # specified + axiom_discharged. Excludes vacuous (exfalso/True) AND stale
        # (provenance vanished/missing/axiomatized) AND, since s888 (D3 of
        # prop-2026-08-26-001), warrant_empty (closure carries a kernel-refuted
        # axiom) + inhabitation_only (constant witness, unfalsifiable statement)
        # — all reported separately. The s888 landing dropped the headline by
        # the measured 13 + 7; that fall is the point (the honest direction, as
        # with the s837 684→682 correction).
        "headline_done": proof_form_headline,
        "warrant_empty_excluded": counts["warrant_empty"],
        "inhabitation_only_excluded": counts["inhabitation_only"],
        "warrant_empty_detail": sorted(bucketed["warrant_empty"]),
        "inhabitation_only_detail": sorted(bucketed["inhabitation_only"]),
        "stale_excluded": counts["stale"],
        "duplicate_entries_skipped": duplicate_entries,
        "vacuous_detail": vacuous_detail,
        "vacuous_undisclosed": vacuous_undisclosed,
        "silent_findings": {
            "specified": len(silent_specified),
            "axiom_discharged": len(silent_axiom_disc),
            "vacuous": len(silent_vacuous),
            # s814: the metric NAMES ITS INSTANCES. Reporting only counts cost
            # s813 an hour of archaeology to answer "which declaration?" for a
            # number that had read `silent: 1 ⚠` in every briefing for fifteen
            # sessions — a metric nobody can act on is a metric people learn to
            # skip. Sorted for stable diffs.
            "detail": {
                "specified": sorted(silent_specified),
                "axiom_discharged": sorted(silent_axiom_disc),
                "vacuous": sorted(silent_vacuous),
            },
            "note": "these theorems are detected as specified/axiom_discharged/vacuous but are NOT in .sorry-db — they still exist in Lean source and count toward total theorem counts; `detail` names them",
        },
        "methodology": {
            "specified": "theorem in .conditional-form-report.json (proof projects hypotheses to conclusion)",
            "axiom_discharged": "proof body is a direct invocation of a project axiom",
            "vacuous": "exfalso-on-false-hypothesis or detect-vacuous True-conclusion pattern",
            "warrant_empty": "transitive axiom closure contains a currently-declared kernel-refuted axiom (.refuted-axioms.json × .axiom-closure-census.json; refutation artifacts excluded) — the proof form may be genuine, the warrant is void; excluded from the headline (s888, D3a)",
            "inhabitation_only": "curated .inhabitation-only.json registry (s858 Bucket-C triage): constant witness AND statement admits no failing input — closes by inhabiting the type, not by establishing the content; excluded from the headline (s888, D3b / prop-2026-08-20-002)",
            "stale": "done entry whose declaration no longer exists as a proof in the tree (provenance vanished/missing/axiomatized) — excluded from the headline",
            "genuine": "raw source proof-form residual, not a proof certificate; current census and independent release evidence are separate requirements",
        },
    }
    if not census_current:
        print("WARNING: axiom census is not current for this tree "
              f"(census generated {census_generated}): "
              + "; ".join(census_reasons)
              + " — raw proof-form counts retained; confirmed headline and genuine "
              "counts withheld as unverified", file=sys.stderr)
    if detector_failures:
        # Surface non-fatal detector crashes (stale-but-present reports) so
        # the briefing can flag that this classification may be stale.
        summary["detector_failures"] = detector_failures
        print(f"WARNING: {len(detector_failures)} detector(s) failed during "
              f"refresh — classification used stale report(s); see "
              f"'detector_failures' in {os.path.relpath(SUMMARY_PATH, PROJECT_DIR)}",
              file=sys.stderr)

    # Consistency guard (2026-05-20 audit; hardened 2026-06-16 #3): the
    # classified headline_done (genuine+specified+axiom_discharged, deduped by
    # full identity) must agree with .sorry-db's own stats.done rollup. Both now
    # exclude vacuous + stale by the same definition, so an exact match is
    # expected; divergence means a stale stats block, an undeduped duplicate, or
    # a detector-report drift. Advisory only — never abort (cross-file
    # same-base-name proofs are legitimate and must not redden the gate).
    #
    # s837 (prop-2026-08-12-011, option (b), decided by Mischa): the classifier
    # is now the SINGLE WRITER of the headline. `sorry-scan.sh` computes
    # `stats.done` from a LEGACY BOOLEAN `vacuous` field written only by
    # `detect-vacuous.py` for True-conclusion signatures; it has never known
    # about the third vacuity source, contradictory-axiom carriers parsed from
    # `assert_axiom_cooccurrence_confined` in `PhysProof.lean`. So the scanner
    # counted `holonomyGroup_one_mem` and `parallelTransport_const_loop` — the
    # two carriers of the jointly-inconsistent `horizontalLift_ode_*` pair — as
    # proved, and CLAUDE.md, README, the briefing capsule, the dashboard pill
    # and docs/PITCHES.md all published the inflated figure.
    #
    # At this point in the pipeline this process holds the authoritative
    # vacuous set, so it repairs `stats.done` rather than warning about it. The
    # scanner's raw value is preserved as `done_scanner_raw` (nothing is lost,
    # and the repair is auditable); `done_source` records who wrote it. The
    # divergence is SELF-HEALING — once `prop-2026-08-08-003` retires the
    # inconsistent ODE pair, the contradictory set empties by construction (the
    # guard is two-sided) and the two figures converge legitimately — but the
    # blind spot is not: without this the NEXT contradictory-axiom carrier
    # diverges silently again.
    stats_done = db.get("stats", {}).get("done")
    if stats_done is not None and stats_done != summary["headline_done"]:
        print(f"REPAIRED: .sorry-db stats.done {stats_done} -> "
              f"{summary['headline_done']} (classifier is the single writer of "
              f"the headline since s837; the scanner's census is blind to "
              f"contradictory-axiom carriers). Scanner raw value preserved as "
              f"stats.done_scanner_raw. Duplicates skipped this run: "
              f"{duplicate_entries}", file=sys.stderr)
        if not args.no_write:
            db.setdefault("stats", {})["done_scanner_raw"] = stats_done
    if not args.no_write and isinstance(db.get("stats"), dict):
        db["stats"]["done"] = summary["headline_done"]
        db["stats"]["done_source"] = "classify-proof-kind.py (legacy proof-form headline)"
        db["stats"]["done_proof_form_raw"] = proof_form_headline
        db["stats"]["done_evidence_status"] = summary["evidence_status"]

    if not args.no_write:
        from _atomic_json import write_json
        write_json(SUMMARY_PATH, summary, indent=2)
        write_json(SORRY_DB, db, indent=2)

    total = summary["total_declarations"]
    gen = summary["honest_genuine_count"]
    spec = counts["specified"]
    axd = counts["axiom_discharged"]
    vac = counts["vacuous"]
    wemp = counts["warrant_empty"]
    inhab = counts["inhabitation_only"]
    stale = counts["stale"]
    # excl. vacuous + warrant_empty + inhabitation_only + sorry_transitive + stale
    headline_done = summary["headline_done"]
    if not census_current:
        print(f"Evidence unverified: {proof_form_headline} raw proof-form done entries "
              "are excluded from the confirmed headline.", file=sys.stderr)

    if args.summary:
        print(f"done (headline) = {headline_done}; genuine = {gen}; specified = {spec}; "
              f"axiom_discharged = {axd}; vacuous = {vac}; warrant_empty = {wemp}; "
              f"inhabitation_only = {inhab}; stale = {stale}")
        return 0

    if args.markdown:
        sil = summary["silent_findings"]
        print("### Honest proof breakdown")
        print("")
        print("| Bucket | In sorry-db | Silent (not tracked) | Meaning |")
        print("|--------|-------------|----------------------|---------|")
        print(f"| Genuine | **{gen}** | — | Proof does real mathematical work |")
        print(f"| Specified | {spec} | {sil['specified']} | Conditional-form: hypotheses include the conclusion |")
        print(f"| Axiom-discharged | {axd} | {sil['axiom_discharged']} | Body is `some_axiom args` |")
        print(f"| Vacuous | {vac} | {sil['vacuous']} | "
              f"{_vac_meaning(sets)} |")
        print(f"| Warrant-empty | {wemp} | — | Closure carries a kernel-refuted axiom (s888 D3a; registry `.refuted-axioms.json`) |")
        print(f"| Inhabitation-only | {inhab} | — | Constant witness, statement admits no failing input (s888 D3b; registry `.inhabitation-only.json`) |")
        print(f"| Stale | {stale} | — | Done entry whose decl no longer exists as a proof (vanished/missing/axiomatized) |")
        print(f"| Stuck | {counts['stuck']} | — | Open sorry marked stuck |")
        print("")
        print(f"**Headline \"done\" in .sorry-db**: {headline_done}  (genuine+specified+axiom_discharged; excl. vacuous+warrant_empty+inhabitation_only+stale)")
        print(f"**Honest \"proved\"** (genuine only): {gen}")
        print(f"**Silent non-genuine** (not in sorry-db but detectable as fake): {sil['specified'] + sil['axiom_discharged'] + sil['vacuous']}")
        print(f"**Total declarations in sorry-db**: {total}")
        return 0

    print("=" * 70)
    print("PROOF-KIND CLASSIFICATION")
    print("=" * 70)
    print(f"  Total declarations:    {total}")
    print(f"  Headline \"done\":       {headline_done}")
    print()
    print(f"  Genuine (real work):   {gen}")
    print(f"  Specified (conditional-form):   {spec}")
    print(f"  Axiom-discharged:      {axd}")
    print(f"  Vacuous:               {vac}")
    print(f"  Warrant-empty:         {wemp}  (closure carries a kernel-refuted axiom)")
    print(f"  Inhabitation-only:     {inhab}  (constant witness, unfalsifiable statement)")
    print(f"  Stale (no live proof): {stale}")
    print(f"  Stuck:                 {counts['stuck']}")
    print(f"  Other:                 {counts['other']}")
    if duplicate_entries:
        print(f"  Duplicate entries skipped: {duplicate_entries}")
    print()
    if spec + axd + vac > 0:
        print(f"  Honest adjustment: {spec + axd + vac} of the 'done' count is not a real proof")
        print(f"    ({spec} repackage hypotheses, {axd} invoke an axiom, "
              f"{_vac_breakdown(sets)})")
    if wemp + inhab > 0:
        print(f"  s888 D3 exclusion: {wemp} warrant-empty + {inhab} inhabitation-only "
              f"held out of the headline (genuine in FORM, excluded by warrant/witness)")
    if stale > 0:
        print(f"  Stale exclusion: {stale} former 'done' entries have no live proof in the tree")
        print(f"    (declaration vanished, file deleted, or converted to an axiom)")
    print("=" * 70)
    return 0


if __name__ == "__main__":
    sys.exit(main())
