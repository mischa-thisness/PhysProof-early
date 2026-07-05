#!/usr/bin/env python3
"""paper-numbers.py — pinned honest-count numbers policy for the paper cluster (D4).

The three published papers (awareness, in-verse-elephant, chiang-reply) pin
every count to commit c7d74337 (session 469, 2026-05-24). This tool makes
those numbers generated/checked instead of hand-trusted:

  1. Reads the PINNED snapshot from git:
       git show <pin>:.proof-kind-summary.json
       git show <pin>:.axiom-stratification.json
       git show <pin>:data/experiment-benchmark.json
  2. Validates the pinned arithmetic identities:
       sum(buckets) == total_declarations
       headline_done == total - stuck - open
       headline_done - genuine == specified + axiom_discharged + vacuous (+ rest)
  3. In --check mode, greps the seven count-bearing paper surfaces for stale
     count strings (the five-bucket decomposition that drops the 7-open
     bucket, "176 benchmark" remnants, "98/100", N-experiment claims that
     disagree with the pinned 199) and reports each with file:line.
     --check NEVER modifies anything; exit 1 if failures found.
  4. In --emit mode, writes a LaTeX \\newcommand macro file (+ JSON twin)
     so paper surfaces can consume generated numbers. Default (no flags)
     is a dry-run: prints the pinned decomposition, identity results, and
     the macro preview without writing anything.
  5. --live prints the current tip .proof-kind-summary.json values for the
     papers' dated live-drift box.

Canonical pinned decomposition (verified against the JSON, resolves the
818-vs-811 question):
    818 total = 719 genuine + 20 specified + 68 axiom-discharged
              + 1 vacuous + 3 stuck + 7 open
    headline "done" 808 = 818 - (3 stuck + 7 open)
    honest delta 808 - 719 = 89 = 20 + 68 + 1
The published five-bucket lists (719+20+68+1+3 = 811) silently dropped the
7-open bucket on every surface; 811 != 818 and != 808.

Usage:
    python3 scripts/paper-numbers.py                # dry-run summary
    python3 scripts/paper-numbers.py --check        # surface audit, exit 1 on stale strings
    python3 scripts/paper-numbers.py --emit         # write Papers/awareness/generated-numbers.tex (+ .json)
    python3 scripts/paper-numbers.py --emit --out PATH.tex
    python3 scripts/paper-numbers.py --live         # live drift-box values
    python3 scripts/paper-numbers.py --pin <sha>    # alternate pin
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_PIN = "c7d74337"
PIN_SESSION = 469  # session the papers cite for the pin

# The seven count-bearing paper surfaces (D4 propagation set).
SURFACES = [
    "Papers/awareness/main.tex",
    "Papers/awareness/index.html",
    "Papers/awareness/README.md",
    "Papers/awareness/blueprint/blueprint.tex",
    "Papers/in-verse-elephant/main.tex",
    "Papers/in-verse-elephant/README.md",
    "Papers/chiang-reply/main.tex",
]

BUCKET_ORDER = [
    "genuine", "specified", "axiom_discharged", "vacuous",
    "stuck", "ready", "blocked", "open", "other",
]


# ---------------------------------------------------------------- pinned data

def git_show(pin: str, path: str) -> str | None:
    r = subprocess.run(
        ["git", "-C", str(ROOT), "show", f"{pin}:{path}"],
        capture_output=True, text=True,
    )
    if r.returncode != 0:
        return None
    return r.stdout


def load_pinned(pin: str) -> dict:
    """Load the three pinned JSONs. proof-kind-summary is mandatory."""
    raw = git_show(pin, ".proof-kind-summary.json")
    if raw is None:
        sys.exit(f"ERROR: git show {pin}:.proof-kind-summary.json failed — bad pin?")
    pk = json.loads(raw)

    axioms = None
    ax_raw = git_show(pin, ".axiom-stratification.json")
    if ax_raw:
        axioms = len(json.loads(ax_raw).get("axioms", []))

    eb_stats = None
    eb_raw = git_show(pin, "data/experiment-benchmark.json")
    if eb_raw:
        eb_stats = json.loads(eb_raw).get("stats")

    return {"proof_kind": pk, "axiom_count": axioms, "experiment_stats": eb_stats}


def load_live() -> dict | None:
    p = ROOT / ".proof-kind-summary.json"
    if not p.exists():
        return None
    with p.open() as f:
        return json.load(f)


# ---------------------------------------------------------- arithmetic checks

def arithmetic_identities(pk: dict) -> list[tuple[bool, str]]:
    c = pk["counts"]
    total = pk["total_declarations"]
    headline = pk["headline_done"]
    genuine = c["genuine"]
    bucket_sum = sum(c.get(k, 0) for k in c)
    results = []

    results.append((
        bucket_sum == total,
        f"buckets sum to total: {' + '.join(str(c[k]) for k in BUCKET_ORDER if k in c)}"
        f" = {bucket_sum} vs total_declarations {total}",
    ))
    expect_headline = total - c.get("stuck", 0) - c.get("open", 0) - c.get("stale", 0)
    results.append((
        headline == expect_headline,
        f"headline = total - stuck - open (- stale): {total} - {c.get('stuck', 0)}"
        f" - {c.get('open', 0)}"
        + (f" - {c['stale']}" if c.get("stale") else "")
        + f" = {expect_headline} vs headline_done {headline}",
    ))
    delta = headline - genuine
    expect_delta = sum(
        c.get(k, 0) for k in ("specified", "axiom_discharged", "vacuous", "ready", "blocked", "other")
    )
    results.append((
        delta == expect_delta,
        f"honest delta = headline - genuine: {headline} - {genuine} = {delta}"
        f" vs specified+axiom_discharged+vacuous(+ready+blocked+other) = {expect_delta}",
    ))
    return results


# --------------------------------------------------------------- macro output

DOMAIN_MACROS = {
    "condensed_matter": "PPExpCondMat",
    "cosmology_gravity": "PPExpCosmoGrav",
    "information_theory": "PPExpInfoTheory",
    "particle_physics": "PPExpParticle",
    "quantum_gravity": "PPExpQuantumGrav",
    "quantum_info": "PPExpQuantumInfo",
    "other": "PPExpOther",
}


def build_macros(pinned: dict, pin: str) -> list[tuple[str, object]]:
    pk = pinned["proof_kind"]
    c = pk["counts"]
    headline = pk["headline_done"]
    macros: list[tuple[str, object]] = [
        ("PPPinCommit", pin),
        ("PPPinSession", PIN_SESSION),
        ("PPPinDate", pk.get("generated", "")[:10]),
        ("PPTotal", pk["total_declarations"]),
        ("PPGenuine", c["genuine"]),
        ("PPSpecified", c["specified"]),
        ("PPAxDisch", c["axiom_discharged"]),
        ("PPVacuous", c["vacuous"]),
        ("PPStuck", c["stuck"]),
        ("PPOpen", c["open"]),
        ("PPHeadline", headline),
        ("PPDelta", headline - c["genuine"]),
    ]
    if pinned["axiom_count"] is not None:
        macros.append(("PPAxioms", pinned["axiom_count"]))
    ebs = pinned["experiment_stats"]
    if ebs:
        macros += [
            ("PPExperiments", ebs["total_experiments"]),
            ("PPExpFiles", ebs["total_files"]),
            ("PPExpPass", ebs["pass_count"]),
            ("PPExpFail", ebs["fail_count"]),
        ]
        for dom, name in DOMAIN_MACROS.items():
            if dom in ebs.get("domains", {}):
                macros.append((name, ebs["domains"][dom]))
    return macros


def macros_to_tex(macros: list[tuple[str, object]], pin: str) -> str:
    lines = [
        f"% generated-numbers — pinned snapshot {pin} (session {PIN_SESSION})",
        "% Generated by scripts/paper-numbers.py --emit. DO NOT EDIT BY HAND.",
        "% Canonical decomposition: \\PPTotal{} = \\PPGenuine{} + \\PPSpecified{} +",
        "%   \\PPAxDisch{} + \\PPVacuous{} + \\PPStuck{} + \\PPOpen{};",
        "%   \\PPHeadline{} = \\PPTotal{} - \\PPStuck{} - \\PPOpen{}.",
    ]
    for name, val in macros:
        lines.append(f"\\newcommand{{\\{name}}}{{{val}}}")
    return "\n".join(lines) + "\n"


# -------------------------------------------------------------- surface audit

HIST_LINE_RE = re.compile(
    r"(?i)up from|\\to\b|→|\(from \d|erratum|initial release|-era\b"
    r"|\d+/176\b|Version\s*~?\s*\d|\bV\d+(\.\d+)*\b|refresh pass"
)
HIST_BLOCK_RE = re.compile(
    r"\\paragraph\{Version|^\s*-?\s*\*\*V\d|Version \d|<h\d[^>]*>\s*Version"
)
# Strict version-ENTRY markers (changelog headers), used only for the
# advisory "fix via bracketed erratum annotation" note on decomposition
# findings — deliberately narrower than is_historical so abstract/body
# findings are not mislabelled as changelog prose.
VERSION_ENTRY_RE = re.compile(
    r"\\paragraph\{Version\s|^\s*-?\s*\*\*V\d|^Version \d|<h\d[^>]*>\s*Version"
    r"|Version 1\.2 delta|refresh pass \("
)


def is_historical(lines: list[str], idx: int) -> bool:
    """True when the count mention sits in changelog / version-history prose
    (historical values are legitimate record, not stale claims)."""
    if HIST_LINE_RE.search(lines[idx]):
        return True
    for j in range(max(0, idx - 8), idx):
        if HIST_BLOCK_RE.search(lines[j]):
            return True
    return False


def in_version_entry(lines: list[str], idx: int) -> bool:
    """True when line idx sits in (or heads) an explicit version-history entry."""
    for j in range(max(0, idx - 8), idx + 1):
        if VERSION_ENTRY_RE.search(lines[j]):
            return True
    return False


def line_of_offset(text: str, off: int) -> int:
    return text.count("\n", 0, off) + 1


def check_surfaces(pinned: dict) -> list[dict]:
    """Scan the seven surfaces for stale count strings. Returns findings."""
    pk = pinned["proof_kind"]
    c = pk["counts"]
    genuine, axd, open_n = c["genuine"], c["axiom_discharged"], c["open"]
    stuck = c["stuck"]
    total, headline = pk["total_declarations"], pk["headline_done"]
    five_sum = c["genuine"] + c["specified"] + c["axiom_discharged"] + c["vacuous"] + c["stuck"]
    exp_total = (pinned["experiment_stats"] or {}).get("total_experiments")

    open_re = re.compile(
        rf'\b{open_n}\b\W{{0,40}}open|open\W{{0,20}}\b{open_n}\b|"open"\s*:\s*{open_n}',
        re.IGNORECASE,
    )
    findings: list[dict] = []

    for surf in SURFACES:
        path = ROOT / surf
        if not path.exists():
            findings.append({"file": surf, "line": 0, "severity": "fail",
                             "kind": "missing-surface", "msg": "surface file not found"})
            continue
        text = path.read_text(encoding="utf-8")
        lines = text.splitlines()

        # --- 1. bucket decompositions that omit the open bucket -------------
        last_line_reported = -99
        for m in re.finditer(rf"\b{genuine}\b", text):
            start = m.start()
            window = text[max(0, start - 300): start + 300]
            if not re.search(rf"\b{axd}\b", window):
                continue  # a lone genuine-count mention, not a decomposition
            lineno = line_of_offset(text, start)
            if lineno - last_line_reported < 8:
                continue
            # Normalize LaTeX control sequences so "7 \emph{open}" and
            # "7 <em>open</em>" both count as the six-bucket form.
            win_norm = re.sub(r"\\[a-zA-Z]+\{?|[{}]|</?[a-z]+>", "", window)
            if open_re.search(window) or open_re.search(win_norm):
                continue  # six-bucket form present — OK
            if re.search(r"(?i)erratum|V4\.0 annotation|never jointly added up", window):
                # An annotated erratum entry legitimately QUOTES the wrong
                # decomposition in order to correct it — informational only.
                findings.append({"file": surf, "line": lineno, "severity": "info",
                                 "kind": "missing-open-bucket",
                                 "msg": "erratum-annotated historical decomposition (OK)"})
                last_line_reported = lineno
                continue
            last_line_reported = lineno
            if str(total) in window:
                msg = (f"decomposition omits the {open_n}-open bucket: listed buckets sum to "
                       f"{five_sum} != {total} total (correct: {total} = {five_sum} + {open_n} open)")
            elif str(headline) in window:
                msg = (f"headline {headline} decomposed into buckets summing to {five_sum} "
                       f"(arithmetic error; correct: {headline} = {total} - {stuck} stuck - {open_n} open, "
                       f"and the six-bucket list sums to {total})")
            else:
                msg = (f"five-bucket decomposition ({genuine}/{c['specified']}/{axd}/"
                       f"{c['vacuous']}/{stuck}) omits the {open_n}-open bucket")
            note = " [version-history entry — fix via bracketed erratum annotation]" \
                if in_version_entry(lines, lineno - 1) else ""
            findings.append({"file": surf, "line": lineno, "severity": "fail",
                             "kind": "missing-open-bucket", "msg": msg + note})

        # --- 2. stale 176-benchmark remnants (pinned count is exp_total) ----
        for i, ln in enumerate(lines):
            if not re.search(r"\b176\b", ln):
                continue
            if not re.search(r"(?i)benchmark|experiment|interval|bound|fixed|number|agreement", ln):
                continue
            hist = is_historical(lines, i)
            findings.append({
                "file": surf, "line": i + 1,
                "severity": "info" if hist else "fail",
                "kind": "stale-176",
                "msg": ("historical 176 mention (changelog/comparative — OK)" if hist else
                        f"stale benchmark count 176 (pinned count is {exp_total})"),
            })

        # --- 3. stale 98/100 agreement figure --------------------------------
        for i, ln in enumerate(lines):
            if "98/100" not in ln:
                continue
            hist = is_historical(lines, i)
            findings.append({
                "file": surf, "line": i + 1,
                "severity": "info" if hist else "fail",
                "kind": "stale-98-100",
                "msg": ("historical 98/100 mention (changelog — OK)" if hist else
                        "stale V1 agreement figure 98/100 (pinned benchmark is "
                        f"{exp_total} experiments, 197 passing + 2 mutation sentinels)"),
            })

        # --- 4. N-experiment adjectival claims vs pinned count ---------------
        if exp_total:
            for i, ln in enumerate(lines):
                for m in re.finditer(r"\b(\d{2,4})-experiment\b", ln):
                    n = int(m.group(1))
                    if n == exp_total:
                        continue
                    hist = is_historical(lines, i)
                    findings.append({
                        "file": surf, "line": i + 1,
                        "severity": "info" if hist else "fail",
                        "kind": "experiment-count-mismatch",
                        "msg": (f"historical {n}-experiment mention (changelog — OK)" if hist else
                                f"{n}-experiment claim disagrees with pinned {exp_total}"),
                    })

    return findings


# ----------------------------------------------------------------------- main

def print_pinned_summary(pinned: dict, pin: str) -> bool:
    pk = pinned["proof_kind"]
    c = pk["counts"]
    print(f"Pinned snapshot {pin} (session {PIN_SESSION}, generated {pk.get('generated', '?')[:10]})")
    print(f"  total declarations : {pk['total_declarations']}")
    for k in BUCKET_ORDER:
        if k in c:
            print(f"    {k:<17}: {c[k]}")
    print(f"  headline_done      : {pk['headline_done']}"
          f"  (= {pk['total_declarations']} - {c.get('stuck', 0)} stuck - {c.get('open', 0)} open)")
    print(f"  honest delta       : {pk['headline_done'] - c['genuine']}"
          f"  (= headline - genuine = specified + axiom_discharged + vacuous)")
    if pinned["axiom_count"] is not None:
        print(f"  axiom ledger       : {pinned['axiom_count']}")
    ebs = pinned["experiment_stats"]
    if ebs:
        doms = ", ".join(f"{k} {v}" for k, v in sorted(ebs["domains"].items()))
        print(f"  experiments        : {ebs['total_experiments']} across {ebs['total_files']} files"
              f" ({ebs['pass_count']} pass / {ebs['fail_count']} fail)")
        print(f"    domains          : {doms}")
    print()
    ok_all = True
    print("Arithmetic identities:")
    for ok, desc in arithmetic_identities(pk):
        print(f"  [{'OK' if ok else 'FAIL'}] {desc}")
        ok_all = ok_all and ok
    return ok_all


def print_live_box() -> None:
    live = load_live()
    if live is None:
        print("live .proof-kind-summary.json not found")
        return
    c = live["counts"]
    print(f"Live tip values (generated {live.get('generated', '?')[:19]}):")
    print(f"  total declarations : {live['total_declarations']}")
    for k, v in c.items():
        if v:
            print(f"    {k:<17}: {v}")
    print(f"  headline_done      : {live['headline_done']}")
    print(f"  honest genuine     : {live['honest_genuine_count']}")
    print("  note: classifier taxonomy evolved post-pin (stale/other buckets"
          " appear only in live data); papers stay pinned, drift box carries these.")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--pin", default=DEFAULT_PIN, help=f"pin commit (default {DEFAULT_PIN})")
    ap.add_argument("--check", action="store_true",
                    help="audit paper surfaces for stale counts; exit 1 on failures; modifies nothing")
    ap.add_argument("--emit", action="store_true",
                    help="write the LaTeX macro file (+ JSON twin)")
    ap.add_argument("--out", default=None,
                    help="macro file path for --emit (default Papers/awareness/generated-numbers.tex)")
    ap.add_argument("--live", action="store_true", help="print live drift-box values")
    args = ap.parse_args()

    if args.live:
        print_live_box()
        return 0

    pinned = load_pinned(args.pin)
    identities_ok = print_pinned_summary(pinned, args.pin)
    print()

    if args.check:
        findings = check_surfaces(pinned)
        fails = [f for f in findings if f["severity"] == "fail"]
        infos = [f for f in findings if f["severity"] == "info"]
        print(f"Surface audit ({len(SURFACES)} surfaces): "
              f"{len(fails)} stale finding(s), {len(infos)} historical mention(s)")
        for f in findings:
            tag = "STALE" if f["severity"] == "fail" else "HIST "
            print(f"  [{tag}] {f['file']}:{f['line']}: ({f['kind']}) {f['msg']}")
        if fails or not identities_ok:
            print(f"\nRESULT: FAIL ({len(fails)} stale finding(s)"
                  + ("" if identities_ok else " + pinned arithmetic identity failure") + ")")
            return 1
        print("\nRESULT: OK — all surfaces consistent with the pinned snapshot")
        return 0

    macros = build_macros(pinned, args.pin)
    tex = macros_to_tex(macros, args.pin)
    if args.emit:
        out = Path(args.out) if args.out else ROOT / "Papers/awareness/generated-numbers.tex"
        if not out.is_absolute():
            out = ROOT / out
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(tex, encoding="utf-8")
        twin = out.with_suffix(".json")
        twin.write_text(json.dumps(
            {"pin": args.pin, "session": PIN_SESSION,
             "macros": {name: val for name, val in macros}}, indent=2) + "\n",
            encoding="utf-8")
        print(f"wrote {out}")
        print(f"wrote {twin}")
    else:
        print("Macro preview (dry-run; use --emit to write):")
        for ln in tex.splitlines():
            print(f"  {ln}")
    return 0 if identities_ok else 1


if __name__ == "__main__":
    sys.exit(main())
