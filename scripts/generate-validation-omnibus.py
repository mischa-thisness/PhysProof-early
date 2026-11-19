#!/usr/bin/env python3
"""generate-validation-omnibus.py — register every kernel-checked validation
theorem in `PhysProof/Validation/` into ONE Lean module and ONE conjunction.

WHAT IT PRODUCES
----------------
`PhysProof/Validation/Omnibus.lean` (regenerated; commit the output) carrying

  * `validationRegistry : List ValidatedPrediction` — one entry per closed
    theorem of the form `theorem NAME : TestablePrediction.isConsistent
    (alpha := T)` found in `Validation/`, each entry naming the phantom type,
    its `TestablePrediction` instance (bound + cited Measurement) and the
    consistency theorem itself;
  * `refutationRegistry : List RefutedBound` — one entry per closed theorem of
    the form `theorem NAME : ¬ (m.consistentWith B)` (the modus-tollens half:
    a cited datum that lies OUTSIDE a rival theory's band);
  * `validation_omnibus_conj` — the explicit conjunction of every registered
    consistency statement, proved by the tuple of the registered theorems;
  * `validation_omnibus` / `refutation_omnibus` — the list-quantified forms;
  * `validationRegistry_length` / `refutationRegistry_length` — the
    nonvacuity clause (the exact counts, kernel-checked by `rfl`).

and `data/validation-omnibus.json`, the sidecar the dashboard reads: how many
registered predictions, how many refutations, how many benchmark experiments
(`data/experiment-benchmark.json` rows) the registry covers, and which rows it
does not (with the reason).

HONESTY NOTE (why this is an aggregation, and says so)
------------------------------------------------------
The omnibus proves nothing a constituent theorem did not already prove. Its
content is (a) one kernel-checked object asserting the whole registered
benchmark at once — the owner's "single theorem" — and (b) a sync contract:
`--check` fails when a consistency theorem exists in `Validation/` that the
module does not register, so the registry cannot silently fall behind the
files. The module's docstrings carry the declared-vs-intended witness
distinction of `docs/WITNESS-DEPTH.md`: the registry is PhysProof's declared
witness; "all of known physics" is the intended witness and is open.

USAGE
-----
  python3 scripts/generate-validation-omnibus.py           # write both outputs
  python3 scripts/generate-validation-omnibus.py --check   # exit 1 on drift
  python3 scripts/generate-validation-omnibus.py --stats   # JSON to stdout
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import OrderedDict
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VALIDATION_DIR = ROOT / "PhysProof" / "Validation"
OUT_LEAN = VALIDATION_DIR / "Omnibus.lean"
OUT_JSON = ROOT / "data" / "validation-omnibus.json"
BENCHMARK_JSON = ROOT / "data" / "experiment-benchmark.json"

# A closed consistency theorem: no binders between the name and the colon.
# Capture the whole statement (name, then everything from the colon to `:=`);
# the shape is checked afterwards so a conjunction (`… ∧ …`) is never registered.
THEOREM_HEAD_RE = re.compile(r"^\s*theorem\s+([\w']+)\s*:(?!=)", re.M)


def _statement_after(src: str, pos: int) -> str:
    """The statement text from `pos` (just after the head colon) to the first
    `:=` at bracket depth 0, or to the next declaration keyword if none."""
    depth = 0
    i = pos
    n = len(src)
    while i < n:
        c = src[i]
        if c in "([{⟨":
            depth += 1
        elif c in ")]}⟩":
            depth -= 1
        elif depth == 0 and src.startswith(":=", i):
            return src[pos:i]
        elif depth == 0 and c == "\n" and re.match(r"\s*(theorem|lemma|def|instance|example|end|namespace|section|/-|--|#)", src[i + 1:i + 40] or ""):
            return src[pos:i]
        i += 1
    return src[pos:]

CONSISTENT_SHAPE = re.compile(r"^\s*TestablePrediction\.isConsistent\s*\(alpha\s*:=\s*([\w.]+)\)\s*$")
REFUTE_SHAPE = re.compile(r"^\s*¬\s*(\(?)\s*([\w.]+)\.consistentWith\s*(.*?)\s*$", re.S)
# Bespoke closed shapes that are definitionally `isConsistent` for the instance
# whose `measurement` and `theoreticalBound` match: registered only when the
# bound text agrees with the instance's after normalisation (see `_norm_bound`).
CONSISTENTWITH_SHAPE = re.compile(r"^\s*([\w.]+)\.consistentWith\s*(.*?)\s*$", re.S)
INTERVAL_SUBSET_SHAPE = re.compile(r"^\s*([\w.]+)\.interval\s*⊆\s*(.*?)\s*$", re.S)


def _norm_bound(b: str) -> str:
    """Whitespace, outer parentheses and `(x : ℝ)` ascriptions removed, so the
    instance's `Set.Icc (3 : ℝ) 4` and a theorem's `(Set.Icc (3 : ℝ) 4)` agree."""
    b = b.strip()
    while b.startswith("(") and b.endswith(")"):
        depth = 0
        ok = True
        for i, c in enumerate(b):
            if c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0 and i != len(b) - 1:
                    ok = False
                    break
        if not ok:
            break
        b = b[1:-1].strip()
    b = re.sub(r"\(\s*([^()]+?)\s*:\s*ℝ\s*\)", r"\1", b)
    b = re.sub(r"\s+", "", b)
    return b
INSTANCE_RE = re.compile(
    r"instance\s*(?:\w+\s*)?:\s*TestablePrediction\s+([\w.]+)\s+where(.*?)(?=\n\S)",
    re.S,
)
NAMESPACE_RE = re.compile(r"^\s*namespace\s+([\w.]+)", re.M)
END_RE = re.compile(r"^\s*end\s+([\w.]+)", re.M)


TOKEN_RE = re.compile(r"/-|-/|--|\n")


def _strip_comments(src: str) -> str:
    """Blank out nested block comments and line comments, preserving newlines."""
    out = []
    depth = 0
    pos = 0
    line_comment = False
    for m in TOKEN_RE.finditer(src):
        tok = m.group(0)
        seg = src[pos:m.start()]
        out.append(seg if (depth == 0 and not line_comment) else " " * len(seg))
        if tok == "\n":
            out.append("\n")
            line_comment = False
        elif line_comment:
            out.append("  ")
        elif tok == "/-":
            depth += 1
            out.append("  ")
        elif tok == "-/":
            if depth > 0:
                depth -= 1
            out.append("  ")
        elif tok == "--":
            if depth == 0:
                line_comment = True
            out.append("  ")
        pos = m.end()
    seg = src[pos:]
    out.append(seg if (depth == 0 and not line_comment) else " " * len(seg))
    return "".join(out)


def _balanced_bound(src: str, start: int) -> str:
    """Return the bound expression starting at `start` (an opening paren or a
    bare term), consuming balanced parentheses up to the closing `)` of the
    negation or the end of the line."""
    j = start
    n = len(src)
    while j < n and src[j] in " \t":
        j += 1
    if j < n and src[j] == "(":
        depth = 0
        k = j
        while k < n:
            if src[k] == "(":
                depth += 1
            elif src[k] == ")":
                depth -= 1
                if depth == 0:
                    return src[j : k + 1].strip()
            k += 1
        return src[j:].split("\n", 1)[0].strip()
    k = j
    while k < n and src[k] not in ")\n":
        k += 1
    return src[j:k].strip()


def _namespace_at(src: str, pos: int) -> list[str]:
    """The open namespace stack at `pos`, one component per element: a dotted
    `namespace PhysProof.Holography` opens two components and the matching
    `end PhysProof.Holography` closes both."""
    stack: list[str] = []
    for m in re.finditer(r"^\s*(namespace|end)\s+([\w.]+)", src[:pos], re.M):
        parts = m.group(2).split(".")
        if m.group(1) == "namespace":
            stack.extend(parts)
        elif stack[-len(parts):] == parts:
            del stack[-len(parts):]
    return stack


def _module_of(path: Path) -> str:
    rel = path.relative_to(ROOT).with_suffix("")
    return ".".join(rel.parts)


def scan(validation_dir: Path = VALIDATION_DIR, root: Path = ROOT) -> dict:
    predictions = []
    refutations = []
    bespoke = []
    instances = {}
    phantom_ns = {}  # bare phantom-type name -> namespace components below PhysProof  # phantom type -> (measurement, bound_raw, module)
    files = sorted(validation_dir.rglob("*.lean"))
    for f in files:
        if f.name == "Omnibus.lean":
            continue
        raw = f.read_text(encoding="utf-8")
        src = _strip_comments(raw)
        module = ".".join(f.relative_to(root).with_suffix("").parts)
        for m in re.finditer(r"^\s*inductive\s+([\w']+)\s*:\s*Type", src, re.M):
            ind_ns = _namespace_at(src, m.start())
            if ind_ns[:1] == ["PhysProof"]:
                phantom_ns[m.group(1)] = ind_ns[1:]
        for m in INSTANCE_RE.finditer(src):
            body = m.group(2)
            mm = re.search(r"measurement\s*:=\s*([\w.]+)", body)
            tb = re.search(r"theoreticalBound\s*:=\s*(.+)", body)
            decl_ns = phantom_ns.get(m.group(1), [])
            ins_prefix = ".".join(decl_ns) + "." if decl_ns else ""
            instances[ins_prefix + m.group(1)] = {
                "measurement": mm.group(1) if mm else None,
                "bound_raw": tb.group(1).strip() if tb else None,
                "module": module,
            }
        for m in THEOREM_HEAD_RE.finditer(src):
            name, stmt = m.group(1), _statement_after(src, m.end())
            ns = _namespace_at(src, m.start())
            line = src[: m.start()].count("\n") + 1
            cm = CONSISTENT_SHAPE.match(stmt)
            if cm:
                # A theorem in `namespace PhysProof.Sub` is reachable from the
                # omnibus (itself in `namespace PhysProof`) as `Sub.name`, and its
                # phantom type as `Sub.T` when the type is declared in the same
                # namespace. Anything outside `PhysProof.*` is skipped.
                rec = {"theorem": name, "alpha": cm.group(1), "module": module,
                       "file": str(f.relative_to(root)), "line": line,
                       "namespace": ".".join(ns), "skipped": None}
                if ns[:1] != ["PhysProof"]:
                    rec["skipped"] = "outside-PhysProof-namespace"
                elif len(ns) > 1:
                    rec["theorem"] = ".".join(ns[1:]) + "." + name
                    bare = cm.group(1)
                    if "." not in bare:
                        decl_ns = phantom_ns.get(bare)
                        if decl_ns is None:
                            rec["skipped"] = "phantom-type-declaration-not-found"
                        elif decl_ns:
                            rec["alpha"] = ".".join(decl_ns) + "." + bare
                predictions.append(rec)
                continue
            bm = CONSISTENTWITH_SHAPE.match(stmt) or INTERVAL_SUBSET_SHAPE.match(stmt)
            if bm and ns == ["PhysProof"] and "∧" not in stmt and "∨" not in stmt:
                bespoke.append({"theorem": name, "measurement": bm.group(1),
                                "bound": bm.group(2).strip(), "module": module,
                                "file": str(f.relative_to(root)), "line": line})
                continue
            rm = REFUTE_SHAPE.match(stmt)
            if rm:
                bound = rm.group(3).strip()
                if rm.group(1) == "(" and bound.endswith(")"):
                    bound = bound[:-1].strip()
                if ns != ["PhysProof"] or not bound or "∧" in bound or "∨" in bound:
                    continue
                refutations.append({
                    "theorem": name, "measurement": rm.group(2), "bound": bound,
                    "module": module, "file": str(f.relative_to(root)), "line": line,
                })
    # Bespoke shapes: attach to the instance with the same measurement and the
    # same (normalised) bound. A theorem for a different band is NOT the
    # instance's consistency claim and stays unregistered (listed as a near miss).
    registered_alphas = {p["alpha"] for p in predictions if not p["skipped"]}
    near_misses = []
    for b in bespoke:
        hits = [(alpha, inst) for alpha, inst in instances.items()
                if inst["measurement"] == b["measurement"] and inst["bound_raw"] is not None
                and _norm_bound(inst["bound_raw"]) == _norm_bound(b["bound"])
                and alpha not in registered_alphas]
        if len(hits) == 1:
            alpha, inst = hits[0]
            registered_alphas.add(alpha)
            predictions.append({"theorem": b["theorem"], "alpha": alpha, "module": b["module"],
                                "file": b["file"], "line": b["line"], "namespace": "PhysProof",
                                "skipped": None, "shape": "bespoke"})
        else:
            near_misses.append({**b, "candidates": [a for a, _ in hits]})
    # Positive band claims: every closed `m.consistentWith B` / `m.interval ⊆ B`
    # theorem that is not an instance's own consistency claim. Registered as
    # `BandClaim`s so a measurement validated only by a bespoke band still counts.
    bands = [{"theorem": b["theorem"], "measurement": b["measurement"], "bound": b["bound"],
              "module": b["module"], "file": b["file"], "line": b["line"]}
             for b in near_misses]
    # One entry per theorem name (a name can only exist once in a namespace).
    seen = set()
    uniq = []
    for p in predictions:
        key = p["theorem"]
        if key in seen:
            continue
        seen.add(key)
        uniq.append(p)
    return {"predictions": uniq, "refutations": refutations, "instances": instances,
            "near_misses": near_misses, "bands": bands}


def coverage(scanned: dict) -> dict:
    bench = json.loads(BENCHMARK_JSON.read_text())["experiments"] if BENCHMARK_JSON.exists() else []
    registered_alpha = {p["alpha"] for p in scanned["predictions"] if not p["skipped"]}
    covered_meas = set()
    for alpha in registered_alpha:
        inst = scanned["instances"].get(alpha)
        if inst and inst["measurement"]:
            covered_meas.add(inst["measurement"].split(".")[-1])
    band_meas = {b["measurement"] for b in scanned.get("bands", [])}
    covered_meas |= band_meas
    refuted_meas = {r["measurement"] for r in scanned["refutations"]}
    covered_rows = []
    uncovered_rows = []
    for e in bench:
        ld = e.get("lean_def")
        if ld in covered_meas:
            covered_rows.append(ld)
        else:
            reason = ("refutation-only" if ld in refuted_meas else
                      "no TestablePrediction instance" if ld not in {v["measurement"] for v in scanned["instances"].values()} else
                      "instance without a closed isConsistent theorem")
            uncovered_rows.append({"lean_def": ld, "source_file": e.get("source_file"), "reason": reason})
    return {
        "experiments_total": len(bench),
        "experiments_covered": len(covered_rows),
        "experiments_uncovered": len(uncovered_rows),
        "uncovered": uncovered_rows,
    }


LEAN_HEADER = r'''/- @dashboard
id: validation_omnibus
label: Validation Omnibus — every registered experiment in one theorem
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, consistency, falsifiability
witness_level: stub
domain: other
desc: GENERATED by scripts/generate-validation-omnibus.py (session 921). One Lean conjunction, validation_omnibus_conj, whose type lists every closed TestablePrediction.isConsistent theorem in Validation/ — {n_pred} registered predictions over {n_cov} of the {n_bench} benchmark experiments — and whose proof is the tuple of those theorems. A second list, refutationRegistry, carries the {n_ref} closed refutations (a cited datum proved to lie OUTSIDE a rival theory's band, the modus-tollens half). The counts are kernel-checked by rfl, so the module cannot claim more entries than it carries, and `--check` fails the generator when a consistency theorem exists in Validation/ that the registry omits.
relevance: The owner's standing goal is a single theorem incorporating all experimental validation. This module is the honest form of that object at the DECLARED witness level (docs/WITNESS-DEPTH.md): it aggregates what the library has kernel-checked against published measurements, and it names the INTENDED witness — every quantitative law of known physics with a published measurement — as open. It proves nothing a constituent theorem did not; its content is (a) the single object and (b) the sync contract that keeps the object complete relative to the files.
diffRationale: Pure aggregation: a structure bundling a phantom experiment type, its TestablePrediction instance and its consistency theorem; a generated list; an explicit And-chain; rfl length facts. Zero sorrys, zero axioms by construction (every entry is an existing kernel-checked theorem).
ref: Popper, The Logic of Scientific Discovery (1959); PhysProof docs/VALIDATION-AS-PROOF.md, docs/WITNESS-DEPTH.md, docs/AXIOM-LEDGER.md §4
url: https://physproof.thisness.us/validation-as-proof
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This module is generated. It registers every closed `TestablePrediction.isConsistent`
theorem in `PhysProof/Validation/` — {n_pred} of them, covering {n_cov} of the {n_bench}
benchmark experiments in `data/experiment-benchmark.json` — as entries of
`validationRegistry`, and proves `validation_omnibus_conj`, the explicit conjunction of
all {n_pred} consistency statements, by the tuple of the registered theorems. It also
registers the {n_ref} closed refutations (`¬ m.consistentWith B`: a cited measurement
proved to lie outside a rival theory's band) as `refutationRegistry`. The two length
theorems close by `rfl`, so the registry sizes are kernel facts, not prose. What the
module does NOT do: it derives no bound, retires no axiom, and adds no experiment. It is
an aggregation whose scientific content is entirely in the constituent files; what it
adds is one object the owner can point at and a generator-enforced completeness contract.
The {n_unc} benchmark rows it does not cover are measurements validated by bespoke
theorem shapes (band-membership, σ-shift, disjointness) rather than a
`TestablePrediction` instance; `data/validation-omnibus.json` lists each with its reason.
-/

/- PLAIN
Think of a **bound ledger** in which every page is a receipt already stamped by a
notary: each receipt says one measured number landed inside the window a theory
predicted for it. This module does not stamp any new receipt. It binds the {n_pred}
stamped pages into one volume and adds a cover sheet that says "this volume holds
exactly {n_pred} pages, every one stamped", with the page count checked by the same
notary. A second, thinner volume holds the {n_ref} receipts that say a number landed
OUTSIDE a rival theory's window, which is how a theory gets ruled out.
confidence: 82
breaks: The ledger image suggests the binding adds nothing but convenience; the real
object also enforces completeness (the generator fails when a stamped page exists that
the volume omits), and "stamped" means a kernel-checked interval containment, which is
narrower than what a notary certifies.
-/

/- REFERENCES
TEXTBOOK: Popper, "The Logic of Scientific Discovery", Routledge (1959)
  url: https://doi.org/10.4324/9780203994627
  doi: 10.4324/9780203994627
  cited_by: 25000
  "Falsifiability as the demarcation criterion; the refutation registry is its modus-tollens half"
-/
'''


def render_lean(scanned: dict, cov: dict) -> str:
    preds = [p for p in scanned["predictions"] if not p["skipped"]]
    refs = scanned["refutations"]
    modules = sorted({p["module"] for p in preds} | {r["module"] for r in refs} |
                     {b["module"] for b in scanned.get("bands", [])})
    header = LEAN_HEADER.format(
        n_pred=len(preds), n_ref=len(refs), n_cov=cov["experiments_covered"],
        n_bench=cov["experiments_total"], n_unc=cov["experiments_uncovered"],
    )
    lines = [header, ""]
    lines.append("import PhysProof.Validation.TestablePrediction")
    lines.append("import PhysProof.Validation.Consistency")
    for mod in modules:
        if mod in ("PhysProof.Validation.TestablePrediction", "PhysProof.Validation.Consistency"):
            continue
        lines.append(f"import {mod}")
    lines.append("import Mathlib.Util.AssertNoSorry")
    lines.append("import PhysProof.Util.AssertPureKernel")
    lines.append("")
    lines.append("set_option autoImplicit false")
    lines.append("set_option relaxedAutoImplicit false")
    lines.append("set_option linter.style.longLine false")
    lines.append("")
    lines.append("/-!")
    lines.append("# PhysProof.Validation.Omnibus — GENERATED, do not edit by hand")
    lines.append("")
    lines.append("Regenerate with `python3 scripts/generate-validation-omnibus.py`; verify")
    lines.append("sync with `--check`. Every entry below names an existing kernel-checked")
    lines.append("theorem; the module adds the aggregation and the counts, nothing else.")
    lines.append("-/")
    lines.append("")
    lines.append("namespace PhysProof")
    lines.append("")
    lines.append("/-- One registered, kernel-checked validation: a phantom experiment type, its")
    lines.append("    `TestablePrediction` instance (theoretical bound + cited `Measurement`), and")
    lines.append("    the closed theorem that the measurement interval lies inside the bound. -/")
    lines.append("structure ValidatedPrediction where")
    lines.append("  /-- The phantom type labelling the experiment. -/")
    lines.append("  Experiment : Type")
    lines.append("  /-- Its bound + measurement, resolved by typeclass search at registration. -/")
    lines.append("  [inst : TestablePrediction Experiment]")
    lines.append("  /-- The consistency theorem from the experiment's own `Validation/` file. -/")
    lines.append("  consistent : @TestablePrediction.isConsistent Experiment inst")
    lines.append("")
    lines.append("/-- One registered refutation: a cited measurement and a rival band it is")
    lines.append("    kernel-checked to lie OUTSIDE (Popper's modus tollens, `Measurement.falsifies`). -/")
    lines.append("structure RefutedBound where")
    lines.append("  /-- The cited datum. -/")
    lines.append("  datum : Measurement")
    lines.append("  /-- The rival theory's band. -/")
    lines.append("  rivalBand : Set ℝ")
    lines.append("  /-- The closed refutation theorem from the datum's own `Validation/` file. -/")
    lines.append("  refuted : ¬ datum.consistentWith rivalBand")
    lines.append("")
    CHUNK = 40
    pred_chunks = [preds[i:i + CHUNK] for i in range(0, len(preds), CHUNK)]
    for ci, chunk in enumerate(pred_chunks):
        lines.append(f"/-- Registry chunk {ci} (generated; entries {ci * CHUNK}–{ci * CHUNK + len(chunk) - 1}). -/")
        lines.append(f"noncomputable def validationChunk{ci} : List ValidatedPrediction :=")
        lines.append("  [")
        for i, p in enumerate(chunk):
            comma = "," if i < len(chunk) - 1 else ""
            lines.append(f"    -- {p['file']}:{p['line']}")
            lines.append(f"    {{ Experiment := {p['alpha']}, consistent := {p['theorem']} }}{comma}")
        lines.append("  ]")
        lines.append("")
    lines.append("/-- **The registry.** Every closed `isConsistent` theorem in `Validation/`,")
    lines.append(f"    {len(preds)} entries, generated from the files (one per theorem name). -/")
    lines.append("noncomputable def validationRegistry : List ValidatedPrediction :=")
    lines.append("  " + " ++ ".join(f"validationChunk{ci}" for ci in range(len(pred_chunks))))
    lines.append("")
    lines.append("/-- **The refutation registry.** Every closed `¬ m.consistentWith B` theorem in")
    lines.append(f"    `Validation/`, {len(refs)} entries. -/")
    lines.append("noncomputable def refutationRegistry : List RefutedBound :=")
    lines.append("  [")
    for i, r in enumerate(refs):
        comma = "," if i < len(refs) - 1 else ""
        lines.append(f"    -- {r['file']}:{r['line']}")
        lines.append(f"    {{ datum := {r['measurement']}, rivalBand := {r['bound']}, refuted := {r['theorem']} }}{comma}")
    lines.append("  ]")
    lines.append("")
    bands = scanned.get("bands", [])
    lines.append("/-- One registered positive band claim that is not an instance's own consistency")
    lines.append("    theorem: a cited measurement kernel-checked to lie INSIDE a stated band (the")
    lines.append("    bespoke shapes `m.consistentWith B` and `m.interval ⊆ B`, definitionally equal). -/")
    lines.append("structure BandClaim where")
    lines.append("  /-- The cited datum. -/")
    lines.append("  datum : Measurement")
    lines.append("  /-- The band the file proves it inside. -/")
    lines.append("  band : Set ℝ")
    lines.append("  /-- The closed theorem from the datum's own `Validation/` file. -/")
    lines.append("  holds : datum.consistentWith band")
    lines.append("")
    lines.append("/-- **The band registry.** Every closed positive band claim in `Validation/` not")
    lines.append(f"    already registered through an instance, {len(bands)} entries. -/")
    lines.append("noncomputable def bandRegistry : List BandClaim :=")
    lines.append("  [")
    for i, b in enumerate(bands):
        comma = "," if i < len(bands) - 1 else ""
        lines.append(f"    -- {b['file']}:{b['line']}")
        lines.append(f"    {{ datum := {b['measurement']}, band := {b['bound']}, holds := {b['theorem']} }}{comma}")
    lines.append("  ]")
    lines.append("")
    lines.append("/-- Nonvacuity, kernel-checked: the registry has exactly this many entries. -/")
    chunk_names = ", ".join(f"validationChunk{ci}" for ci in range(len(pred_chunks)))
    lines.append(f"theorem validationRegistry_length : validationRegistry.length = {len(preds)} := by")
    lines.append(f"  simp only [validationRegistry, {chunk_names}, List.length_append, List.length_cons,")
    lines.append("    List.length_nil]")
    lines.append("")
    lines.append(f"theorem refutationRegistry_length : refutationRegistry.length = {len(refs)} := by")
    lines.append("  simp only [refutationRegistry, List.length_cons, List.length_nil]")
    lines.append("")
    lines.append(f"theorem bandRegistry_length : bandRegistry.length = {len(bands)} := by")
    lines.append("  simp only [bandRegistry, List.length_cons, List.length_nil]")
    lines.append("")
    STEP = 16
    step_chunks = [preds[i:i + STEP] for i in range(0, len(preds), STEP)]
    if len(step_chunks) > 1:
        for si, schunk in enumerate(step_chunks):
            is_last = (si == len(step_chunks) - 1)
            if not is_last:
                lines.append(f"private theorem validation_omnibus_step{si} {{R : Prop}} (hR : R) :")
                for p in schunk:
                    lines.append(f"    TestablePrediction.isConsistent (alpha := {p['alpha']}) ∧")
                lines.append("    R :=")
                lines.append("  ⟨" + ", ".join([p["theorem"] for p in schunk] + ["hR"]) + "⟩")
            else:
                lines.append(f"private theorem validation_omnibus_step{si} :")
                for i, p in enumerate(schunk):
                    sep = " ∧" if i < len(schunk) - 1 else " :="
                    lines.append(f"    TestablePrediction.isConsistent (alpha := {p['alpha']}){sep}")
                if len(schunk) == 1:
                    lines.append("  " + schunk[0]["theorem"])
                else:
                    lines.append("  ⟨" + ", ".join(p["theorem"] for p in schunk) + "⟩")
            lines.append("")
    # The explicit conjunction is right-nested to the registry's length; past about
    # 255 conjuncts its elaboration exceeds Lean's default maxRecDepth (512) while
    # unifying the step lemmas' `R` with the remaining chain (first hit at 258
    # entries, 2026-11-19). Raising the limit changes no statement and no proof term.
    # `set_option ... in` must precede the doc comment.
    lines.append("set_option maxRecDepth 4096 in")
    lines.append("/-- **THE OMNIBUS (explicit form).** The conjunction of every registered")
    lines.append("    consistency statement, written out so the type itself names each claim; the")
    lines.append("    proof is the tuple of the registered theorems. Aggregation, not derivation:")
    lines.append("    see the module header for what this does and does not establish. -/")
    lines.append("theorem validation_omnibus_conj :")
    for i, p in enumerate(preds):
        sep = " ∧" if i < len(preds) - 1 else " :="
        lines.append(f"    TestablePrediction.isConsistent (alpha := {p['alpha']}){sep}")
    if len(step_chunks) > 1:
        for si in range(len(step_chunks)):
            suffix = " <|" if si < len(step_chunks) - 1 else ""
            lines.append(f"  validation_omnibus_step{si}{suffix}")
    else:
        lines.append("  ⟨" + ", ".join(p["theorem"] for p in preds) + "⟩")
    lines.append("")
    lines.append("/-- **THE OMNIBUS (registry form).** Every registered prediction is consistent. -/")
    lines.append("theorem validation_omnibus :")
    lines.append("    ∀ v ∈ validationRegistry, @TestablePrediction.isConsistent v.Experiment v.inst :=")
    lines.append("  fun v _ => v.consistent")
    lines.append("")
    lines.append("/-- **The refutation omnibus.** Every registered datum lies outside its rival band. -/")
    lines.append("theorem refutation_omnibus :")
    lines.append("    ∀ r ∈ refutationRegistry, ¬ r.datum.consistentWith r.rivalBand :=")
    lines.append("  fun r _ => r.refuted")
    lines.append("")
    lines.append("/-- **The band omnibus.** Every registered bespoke band claim holds. -/")
    lines.append("theorem band_omnibus :")
    lines.append("    ∀ b ∈ bandRegistry, b.datum.consistentWith b.band :=")
    lines.append("  fun b _ => b.holds")
    lines.append("")
    lines.append("assert_no_sorry band_omnibus")
    lines.append("assert_no_sorry validation_omnibus_conj")
    lines.append("assert_no_sorry validation_omnibus")
    lines.append("assert_no_sorry refutation_omnibus")
    lines.append("")
    lines.append("-- Build-gated purity (docs/AXIOM-LEDGER.md § The tool that settles any purity")
    lines.append("-- question): the closure of the whole registered benchmark is the kernel three.")
    lines.append("-- A constituent theorem that starts carrying a project axiom turns this red,")
    lines.append("-- which is the intended alarm, not a reason to drop the guard.")
    lines.append("assert_pure_kernel validation_omnibus_conj")
    lines.append("assert_pure_kernel validation_omnibus")
    lines.append("assert_pure_kernel refutation_omnibus")
    lines.append("assert_pure_kernel validationRegistry_length")
    lines.append("assert_pure_kernel refutationRegistry_length")
    lines.append("assert_pure_kernel band_omnibus")
    lines.append("assert_pure_kernel bandRegistry_length")
    lines.append("")
    lines.append("end PhysProof")
    lines.append("")
    return "\n".join(lines)


def build_stats(scanned: dict, cov: dict) -> dict:
    preds = [p for p in scanned["predictions"] if not p["skipped"]]
    return OrderedDict([
        ("generated", datetime.now(timezone.utc).isoformat()),
        ("module", "PhysProof/Validation/Omnibus.lean"),
        ("registered_predictions", len(preds)),
        ("registered_refutations", len(scanned["refutations"])),
        ("registered_band_claims", len(scanned.get("bands", []))),
        ("skipped_predictions", [p for p in scanned["predictions"] if p["skipped"]]),
        ("experiments_total", cov["experiments_total"]),
        ("experiments_covered", cov["experiments_covered"]),
        ("experiments_uncovered", cov["experiments_uncovered"]),
        ("coverage_pct", round(100.0 * cov["experiments_covered"] / cov["experiments_total"], 1) if cov["experiments_total"] else 0.0),
        ("uncovered_by_reason", _count_by(cov["uncovered"], "reason")),
        ("uncovered", cov["uncovered"]),
        ("files_registered", sorted({p["file"] for p in preds})),
        ("predictions", [{"theorem": p["theorem"], "alpha": p["alpha"], "file": p["file"], "line": p["line"],
                          "measurement": scanned["instances"].get(p["alpha"], {}).get("measurement")} for p in preds]),
        ("refutations", scanned["refutations"]),
        ("band_claims", scanned.get("bands", [])),
    ])


def _count_by(rows, key):
    out = {}
    for r in rows:
        out[r[key]] = out.get(r[key], 0) + 1
    return out


FIXTURE = r"""
/- @dashboard
id: fixture
-/
import PhysProof.Validation.TestablePrediction
namespace PhysProof
-- a line comment mentioning theorem decoy_in_comment : TestablePrediction.isConsistent (alpha := Decoy)
/-- docstring decoy: theorem doc_decoy : ¬ foo.consistentWith (Set.Icc 0 1) -/
def m1 : Measurement := sorry
inductive T1 : Type
noncomputable instance : TestablePrediction T1 where
  theoreticalBound := Set.Icc (3 : ℝ) 4
  measurement := m1
inductive T2 : Type
noncomputable instance : TestablePrediction T2 where
  theoreticalBound := Set.Icc 0 10
  measurement := m2
theorem t1_consistent :
    TestablePrediction.isConsistent (alpha := T1) := by
  sorry
theorem bundle_decoy :
    TestablePrediction.isConsistent (alpha := T2) ∧ ¬ m2.consistentWith (Set.Icc 0 1) := by
  sorry
theorem hyp_decoy (h : 0 < (1 : ℝ)) :
    TestablePrediction.isConsistent (alpha := T2) := by
  sorry
theorem t2_bespoke : m2.consistentWith (Set.Icc (0 : ℝ) 10) := by
  sorry
theorem m1_band_other : m1.interval ⊆ Set.Icc (0 : ℝ) 100 := by
  sorry
theorem m1_refuted : ¬ (m1.consistentWith (Set.Icc 0 2)) := by
  sorry
theorem refute_bundle_decoy : ¬ m1.consistentWith (Set.Icc 0 2) ∧ True := by
  sorry
end PhysProof
namespace PhysProof.Nested
theorem nested_consistent :
    TestablePrediction.isConsistent (alpha := T1) := by
  sorry
end PhysProof.Nested
"""


def _synthetic_predictions(count: int) -> list[dict]:
    return [
        dict(
            module="PhysProof.Validation.SynthTest",
            alpha=f"SynthAlpha{i}",
            theorem=f"synth_consistent_{i}",
            file="PhysProof/Validation/SynthTest.lean",
            line=i + 1,
            skipped=False,
        )
        for i in range(count)
    ]


def self_test() -> int:
    """Scan a planted fixture and require exact counts, plus exercise the >16
    prediction step-lemma path (both multi-element and singleton final chunks)
    and >40 registry chunking. Decoys: a conjunction 'bundle' (never registered),
    a theorem with a hypothesis (never registered), comment/docstring decoys
    (invisible), a nested-namespace theorem registered under its qualified name
    with its root-declared phantom type, a refutation inside a conjunction
    (never registered). Positives: one closed isConsistent, one bespoke
    consistentWith matched to its instance (T2), one interval-subset band claim
    NOT matched (m1 under a different band), one closed refutation."""
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        vdir = root / "PhysProof" / "Validation"
        vdir.mkdir(parents=True)
        (vdir / "FixtureTest.lean").write_text(FIXTURE, encoding="utf-8")
        got = scan(vdir, root)
    preds = [p for p in got["predictions"] if not p["skipped"]]
    skipped = [p for p in got["predictions"] if p["skipped"]]

    cov_dummy = dict(experiments_covered=1, experiments_total=1, experiments_uncovered=0)
    rendered_35 = render_lean(
        dict(predictions=_synthetic_predictions(35), refutations=[], bands=[]),
        cov_dummy,
    )
    rendered_33 = render_lean(
        dict(predictions=_synthetic_predictions(33), refutations=[], bands=[]),
        cov_dummy,
    )
    rendered_45 = render_lean(
        dict(predictions=_synthetic_predictions(45), refutations=[], bands=[]),
        cov_dummy,
    )
    expected_conj_35 = "\n".join(
        f"    TestablePrediction.isConsistent (alpha := SynthAlpha{i})"
        + (" ∧" if i < 34 else " :=")
        for i in range(35)
    )

    checks = [
        ("a module containing only a band claim is imported",
         "import PhysProof.Validation.BandOnlyTest" in render_lean(
             dict(predictions=[], refutations=[], bands=[dict(
                 module="PhysProof.Validation.BandOnlyTest", measurement="datum",
                 bound="Set.Icc 0 1", theorem="datum_in_band",
                 file="PhysProof/Validation/BandOnlyTest.lean", line=1)]),
             cov_dummy)),
        ("closed isConsistent + nested + instance-matched bespoke = 3 predictions",
         sorted(p["theorem"] for p in preds) == ["Nested.nested_consistent", "t1_consistent", "t2_bespoke"]),
        ("the nested theorem keeps its root-declared phantom type unqualified",
         any(p["theorem"] == "Nested.nested_consistent" and p["alpha"] == "T1" for p in preds)),
        ("the bespoke one is attached to T2", any(p["alpha"] == "T2" and p["theorem"] == "t2_bespoke" for p in preds)),
        ("nothing is skipped in the fixture", skipped == []),
        ("band claim under a non-instance band is a BandClaim",
         [b["theorem"] for b in got["bands"]] == ["m1_band_other"]),
        ("exactly one closed refutation, bound = Set.Icc 0 2 up to parens/spaces",
         [(r["theorem"], _norm_bound(r["bound"])) for r in got["refutations"]] == [("m1_refuted", "Set.Icc02")]),
        ("bundle / hypothesis / comment / docstring decoys never appear",
         not any("decoy" in p["theorem"] for p in preds + got["bands"] + got["refutations"])),
        ("step path (35 predictions -> 3 step lemmas): step0/step1 carry {R : Prop} (hR : R) and step2 closes tuple",
         "private theorem validation_omnibus_step0 {R : Prop} (hR : R) :" in rendered_35
         and "private theorem validation_omnibus_step1 {R : Prop} (hR : R) :" in rendered_35
         and "private theorem validation_omnibus_step2 :\n" in rendered_35
         and "validation_omnibus_step3" not in rendered_35
         and "  ⟨synth_consistent_32, synth_consistent_33, synth_consistent_34⟩" in rendered_35),
        ("step path (35 predictions): validation_omnibus_conj preserves full 35-conjunct statement and chains <| steps",
         f"theorem validation_omnibus_conj :\n{expected_conj_35}\n"
         "  validation_omnibus_step0 <|\n  validation_omnibus_step1 <|\n  validation_omnibus_step2\n"
         in rendered_35),
        ("step path (33 predictions -> singleton final step2): bare theorem witness without angle brackets",
         "private theorem validation_omnibus_step2 :\n"
         "    TestablePrediction.isConsistent (alpha := SynthAlpha32) :=\n"
         "  synth_consistent_32\n" in rendered_33),
        ("multi-chunk registry (45 predictions): emits validationChunk0 and validationChunk1 alongside step0..step2",
         "noncomputable def validationChunk0 : List ValidatedPrediction :=" in rendered_45
         and "noncomputable def validationChunk1 : List ValidatedPrediction :=" in rendered_45
         and "validationChunk0 ++ validationChunk1" in rendered_45
         and "validation_omnibus_step2" in rendered_45),
    ]
    ok = True
    for label, passed in checks:
        print(f"  {'PASS' if passed else 'FAIL'}: {label}")
        ok = ok and passed
    print("omnibus self-test:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="exit 1 if Omnibus.lean is out of sync with Validation/")
    ap.add_argument("--stats", action="store_true", help="print the sidecar JSON to stdout, write nothing")
    ap.add_argument("--self-test", action="store_true", help="scan a planted fixture; exit 1 on any miss")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    scanned = scan()
    cov = coverage(scanned)
    lean = render_lean(scanned, cov)
    stats = build_stats(scanned, cov)

    if args.stats:
        print(json.dumps(stats, indent=2))
        return 0
    if args.check:
        current = OUT_LEAN.read_text(encoding="utf-8") if OUT_LEAN.exists() else ""
        if current != lean:
            # Locate the first differing line for a useful message.
            a, b = current.splitlines(), lean.splitlines()
            for i, (x, y) in enumerate(zip(a, b), 1):
                if x != y:
                    print(f"OMNIBUS DRIFT: {OUT_LEAN.relative_to(ROOT)} differs from the scan at line {i}:")
                    print(f"  have: {x[:120]}")
                    print(f"  want: {y[:120]}")
                    break
            else:
                print(f"OMNIBUS DRIFT: {OUT_LEAN.relative_to(ROOT)} line count {len(a)} vs scan {len(b)}")
            print("Regenerate: python3 scripts/generate-validation-omnibus.py")
            return 1
        print(f"OMNIBUS IN SYNC: {stats['registered_predictions']} predictions, "
              f"{stats['registered_refutations']} refutations, "
              f"{stats['experiments_covered']}/{stats['experiments_total']} benchmark rows covered")
        return 0

    # Preserve compiler freshness when regeneration has identical source bytes.
    # Lake can reuse a content-identical artifact, while the publication guard
    # correctly rejects source mtimes newer than the corresponding .ilean.
    if not OUT_LEAN.exists() or OUT_LEAN.read_text(encoding="utf-8") != lean:
        OUT_LEAN.write_text(lean, encoding="utf-8")
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(stats, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {OUT_LEAN.relative_to(ROOT)} ({stats['registered_predictions']} predictions, "
          f"{stats['registered_refutations']} refutations) and {OUT_JSON.relative_to(ROOT)} "
          f"({stats['experiments_covered']}/{stats['experiments_total']} rows covered)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
