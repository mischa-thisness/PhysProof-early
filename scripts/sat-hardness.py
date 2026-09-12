#!/usr/bin/env python3
"""sat-hardness.py — the random 3-SAT hardness experiment behind *The Polynomial
Haystack, Compiled* (Papers/p-vs-np/) and `Validation/SATHardnessTest.lean`.

Pure Python (stdlib only; no numpy, no external SAT solver). Deterministic: every
instance is generated from `random.Random(f"{seed}|{model}|{n}|{m}|{i}")`, so the
JSON summary is reproducible byte-for-byte from the seed (checked by --self-test).

TWO MODELS, both sampled, because the Lean model and the literature model differ:

  W  "with replacement": each clause is THREE INDEPENDENT UNIFORM LITERALS over the
     2n literals (a clause may repeat a variable, or contain x and ¬x and be a
     tautology). This is exactly the Lean model `Formula n m := Fin m → Clause3 n`
     in PhysProof/Foundations/Complexity/RandomSAT.lean, for which
     `satProb_le : satProb n m ≤ 2^n (7/8)^m` is a kernel-checked theorem.
     EVERY Lean `Measurement` is taken from model W.

  D  "distinct variables": three distinct variables, independent uniform signs —
     the literature model behind the rigorous bracket 3.52 ≤ α_c ≤ 4.4898 and the
     cavity prediction 4.2667. Model D feeds the literature-comparison figure only.

PRE-REGISTERED PREDICTIONS (written before the first full run; the Validation
module states exactly these and nothing stronger):

  P1  easy–hard–easy (model W): for every n ≥ 30 in the grid, the median number of
      DPLL decisions at α = 4.26 exceeds the median at α = 3.0 and at α = 6.0.
  P2  theorem-backed cell (model W, n = 60, α = 5.5, m = 330): the observed
      satisfiable fraction lies in [0, 0.085]; the upper edge is the kernel-checked
      first-moment bound 2^60 (7/8)^330 < 0.085.  A fraction above 0.085 refutes
      the claim that this generator samples the Lean model.
  P3  Popper cell (model W, n = 60, α = 7.0, m = 420): expected satisfiable count
      over 200 instances is 200·2^60·(7/8)^420 < 10⁻³ (theorem), so ONE observed
      satisfiable instance has probability < 10⁻³ under the model. Recorded as an
      exact count.
  P4  search/verify asymmetry (model W, n = 60, α = 4.26): the median number of
      DPLL propagations exceeds the verification cost 3m by a factor ≥ 100.
      NOTE added after the timing pilot (before the full run): a DPLL with unit
      propagation needs only ~50 decisions at n = 60, so P4 as registered is
      expected to be REFUTED at these sizes; it is kept as registered and reported
      as refuted if refuted. The solver's literal evaluations (`visits`) are recorded
      as the like-for-like unit against the verifier's 3m, descriptively.

NOT PRE-REGISTERED, recorded descriptively: the finite-size crossover α_½(n)
(where the satisfiable fraction crosses 1/2). It is biased upward at finite n
(Kirkpatrick–Selman 1994 finite-size scaling) and is NOT tested against the
asymptotic bracket. No finite run says anything about P versus NP; see
`agree_below_not_determine_growth` in
PhysProof/Foundations/Complexity/BoundedVerificationAsymmetry.lean.

Solver: DPLL (Davis–Putnam–Logemann–Loveland 1962) with unit propagation and
pure-literal elimination; branching on the unassigned variable with the most
occurrences in unsatisfied clauses, trying its majority polarity first.
Counters: decisions (branch nodes), propagations (unit assignments), pure
(pure-literal assignments), conflicts. A per-instance decision cap marks an
instance CENSORED (never happened in the recorded run unless the JSON says so).

Verification cost: checking an assignment against m clauses costs exactly 3m
literal evaluations without short-circuiting; the short-circuit count is recorded
too. Both are dimensionless counts.

Usage:
  python3 scripts/sat-hardness.py                  # full grid → .sat-hardness.json + reports/…
  python3 scripts/sat-hardness.py --self-test      # determinism, brute-force cross-check, hand instances
  python3 scripts/sat-hardness.py --pilot          # timing pilot, no files written
  python3 scripts/sat-hardness.py --quick --out /tmp/x.json --report /tmp/x.md
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import platform
import random
import statistics
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from typing import Dict, List, Optional, Tuple

SEED_DEFAULT = 20260910
ALPHA_GRID = [3.0, 3.4, 3.8, 4.0, 4.1, 4.2, 4.26, 4.3, 4.4, 4.5, 4.6, 4.8, 5.0, 5.5, 6.0]
N_GRID = [20, 30, 40, 50, 60, 70, 80, 100]
ALPHA_REF = 4.26
INSTANCES_DEFAULT = 200
CAP_DEFAULT = 2_000_000
# Model-W theorem cells at n = 60 (m = 330 and 420), 200 instances each.
EXTRA_CELLS = [("W", 60, 5.5), ("W", 60, 7.0)]
MODELS = {
    "W": "with replacement: 3 independent uniform literals over 2n (the Lean model Formula n m)",
    "D": "distinct variables: 3 distinct variables, independent uniform signs (the literature model)",
}


# --------------------------------------------------------------------------- generation

def instance_rng(seed: int, model: str, n: int, m: int, i: int) -> random.Random:
    return random.Random(f"{seed}|{model}|{n}|{m}|{i}")


def gen_formula(rng: random.Random, model: str, n: int, m: int) -> List[Tuple[int, int, int]]:
    clauses = []
    if model == "W":
        for _ in range(m):
            c = []
            for _ in range(3):
                v = rng.randrange(1, n + 1)
                c.append(v if rng.random() < 0.5 else -v)
            clauses.append(tuple(c))
    elif model == "D":
        for _ in range(m):
            vs = rng.sample(range(1, n + 1), 3)
            clauses.append(tuple(v if rng.random() < 0.5 else -v for v in vs))
    else:
        raise ValueError(model)
    return clauses


def m_for(n: int, alpha: float) -> int:
    return int(round(alpha * n))


# --------------------------------------------------------------------------- solver

class Censored(Exception):
    pass


def dpll(n: int, clauses: List[Tuple[int, ...]], cap: int):
    """Return (status, assignment, stats). status ∈ {"SAT", "UNSAT", "CENSORED"}."""
    assign: List[Optional[bool]] = [None] * (n + 1)
    trail: List[int] = []
    stats = {"decisions": 0, "propagations": 0, "pure": 0, "conflicts": 0, "visits": 0}
    ncl = len(clauses)

    def undo(mark: int) -> None:
        while len(trail) > mark:
            assign[trail.pop()] = None

    def propagate() -> Tuple[bool, bool]:
        """(no_conflict, all_satisfied) after unit propagation to a fixpoint."""
        while True:
            changed = False
            all_sat = True
            for c in clauses:
                sat = False
                nun = 0
                unit = 0
                for lit in c:
                    stats["visits"] += 1
                    v = assign[lit if lit > 0 else -lit]
                    if v is None:
                        nun += 1
                        unit = lit
                    elif v == (lit > 0):
                        sat = True
                        break
                if sat:
                    continue
                all_sat = False
                if nun == 0:
                    stats["conflicts"] += 1
                    return False, False
                if nun == 1:
                    assign[unit if unit > 0 else -unit] = unit > 0
                    trail.append(unit if unit > 0 else -unit)
                    stats["propagations"] += 1
                    changed = True
            if not changed:
                return True, all_sat

    def pure_and_choose() -> Optional[Tuple[int, bool]]:
        """Assign pure literals (unsatisfied clauses only); return the branching
        variable and its majority polarity, or None if nothing is unassigned in
        an unsatisfied clause (cannot happen after a non-all-sat propagate)."""
        while True:
            pos = [0] * (n + 1)
            neg = [0] * (n + 1)
            for c in clauses:
                sat = False
                for lit in c:
                    stats["visits"] += 1
                    v = assign[lit if lit > 0 else -lit]
                    if v is not None and v == (lit > 0):
                        sat = True
                        break
                if sat:
                    continue
                for lit in c:
                    var = lit if lit > 0 else -lit
                    if assign[var] is None:
                        if lit > 0:
                            pos[var] += 1
                        else:
                            neg[var] += 1
            pure_found = False
            best_var, best_score, best_pol = 0, -1, True
            for var in range(1, n + 1):
                if assign[var] is not None:
                    continue
                p, q = pos[var], neg[var]
                if p + q == 0:
                    continue
                if p == 0 or q == 0:
                    assign[var] = p > 0
                    trail.append(var)
                    stats["pure"] += 1
                    pure_found = True
                    continue
                if p + q > best_score:
                    best_score, best_var, best_pol = p + q, var, p >= q
            if pure_found:
                return "AGAIN"  # re-propagate: pure assignments can satisfy clauses only, never conflict
            if best_var == 0:
                return None
            return (best_var, best_pol)

    def solve() -> bool:
        mark = len(trail)
        while True:
            ok, all_sat = propagate()
            if not ok:
                undo(mark)
                return False
            if all_sat:
                return True
            choice = pure_and_choose()
            if choice == "AGAIN":
                continue
            break
        if choice is None:
            # every unsatisfied clause is fully assigned yet not satisfied → propagate would have conflicted
            undo(mark)
            return False
        var, pol = choice
        stats["decisions"] += 1
        if stats["decisions"] > cap:
            raise Censored
        for value in (pol, not pol):
            mark2 = len(trail)
            assign[var] = value
            trail.append(var)
            if solve():
                return True
            undo(mark2)
        undo(mark)
        return False

    try:
        sat = solve()
    except Censored:
        return "CENSORED", None, stats
    if sat:
        return "SAT", [bool(assign[v]) if assign[v] is not None else False for v in range(n + 1)], stats
    return "UNSAT", None, stats


def verify(clauses: List[Tuple[int, ...]], assignment: List[bool]) -> Tuple[bool, int, int]:
    """(satisfied, short_circuit_cost, full_cost) counting literal evaluations."""
    sc = 0
    ok = True
    for c in clauses:
        found = False
        for lit in c:
            sc += 1
            if assignment[abs(lit)] == (lit > 0):
                found = True
                break
        if not found:
            ok = False
    return ok, sc, 3 * len(clauses)


def brute_force_sat(n: int, clauses: List[Tuple[int, ...]]) -> bool:
    for bits in range(1 << n):
        assignment = [False] + [bool((bits >> (v - 1)) & 1) for v in range(1, n + 1)]
        if verify(clauses, assignment)[0]:
            return True
    return False


# --------------------------------------------------------------------------- statistics

def median_ci95(xs: List[int]) -> Tuple[float, float, float]:
    """Distribution-free 95 % CI for the median from order statistics
    (ranks ⌊(N − 1.96√N)/2⌋ and N − that + 1, 1-indexed)."""
    s = sorted(xs)
    N = len(s)
    med = statistics.median(s)
    if N < 6:
        return med, s[0], s[-1]
    lo_rank = max(1, int(math.floor((N - 1.96 * math.sqrt(N)) / 2)))
    hi_rank = min(N, N - lo_rank + 1)
    return med, s[lo_rank - 1], s[hi_rank - 1]


def round_up_2sf(x: float) -> float:
    if x <= 0:
        return 0.0
    e = math.floor(math.log10(x))
    q = 10.0 ** (e - 1)
    # round to the decimal place of q so 13 * 0.001 reads 0.013, not 0.013000000000000001
    return round(math.ceil(x / q - 1e-9) * q, max(0, -(e - 1)))


def binom_2sigma(k: int, N: int) -> float:
    if N == 0:
        return 0.0
    if k == 0 or k == N:
        return round_up_2sf(3.0 / N)  # rule of three
    p = k / N
    return round_up_2sf(2.0 * math.sqrt(p * (1 - p) / N))


def percentile(xs: List[float], q: float) -> float:
    s = sorted(xs)
    if not s:
        return float("nan")
    k = (len(s) - 1) * q
    f = math.floor(k)
    c = min(f + 1, len(s) - 1)
    return s[f] + (s[c] - s[f]) * (k - f)


# --------------------------------------------------------------------------- cells

def run_cell(args) -> Dict:
    seed, model, n, alpha, instances, cap = args
    m = m_for(n, alpha)
    t0 = time.perf_counter()
    dec, prop, pure, conf, sc_costs, vis = [], [], [], [], [], []
    sat = unsat = censored = 0
    for i in range(instances):
        rng = instance_rng(seed, model, n, m, i)
        clauses = gen_formula(rng, model, n, m)
        status, assignment, st = dpll(n, clauses, cap)
        if status == "CENSORED":
            censored += 1
            continue
        if status == "SAT":
            ok, sc, full = verify(clauses, assignment)
            assert ok, "solver returned a non-satisfying assignment"
            sat += 1
            sc_costs.append(sc)
        else:
            unsat += 1
        dec.append(st["decisions"])
        vis.append(st["visits"])
        prop.append(st["propagations"])
        pure.append(st["pure"])
        conf.append(st["conflicts"])
    wall = time.perf_counter() - t0
    solved = sat + unsat

    def summ(xs: List[int]) -> Dict:
        if not xs:
            return {"median": None, "mean": None, "p90": None, "ci95": [None, None], "min": None, "max": None}
        med, lo, hi = median_ci95(xs)
        return {
            "median": med, "mean": sum(xs) / len(xs), "p90": percentile(xs, 0.9),
            "ci95": [lo, hi], "min": min(xs), "max": max(xs),
        }

    return {
        "model": model, "n": n, "alpha": alpha, "m": m, "instances": instances,
        "sat": sat, "unsat": unsat, "censored": censored,
        "sat_fraction": (sat / solved) if solved else None,
        "sat_fraction_2sigma": binom_2sigma(sat, solved) if solved else None,
        "decisions": summ(dec), "propagations": summ(prop), "pure": summ(pure), "conflicts": summ(conf),
        "visits": summ(vis),
        "decisions_raw": dec if abs(alpha - ALPHA_REF) < 1e-9 else None,
        "visits_raw": vis if abs(alpha - ALPHA_REF) < 1e-9 else None,
        "verify_cost_full": 3 * m,
        "verify_cost_shortcircuit": summ(sc_costs),
        "wall_s": wall,
    }


def crossover(cells: List[Dict], model: str, n: int) -> Optional[Dict]:
    pts = sorted([(c["alpha"], c["sat_fraction"]) for c in cells
                  if c["model"] == model and c["n"] == n and c["sat_fraction"] is not None])
    for (a0, f0), (a1, f1) in zip(pts, pts[1:]):
        if f0 >= 0.5 > f1:
            if f0 == f1:
                a_half = (a0 + a1) / 2
            else:
                a_half = a0 + (f0 - 0.5) * (a1 - a0) / (f0 - f1)
            return {"model": model, "n": n, "alpha_half": a_half, "bracket": [a0, a1],
                    "f_lo": f0, "f_hi": f1, "half_step": (a1 - a0) / 2}
    return None


def scaling_fit(cells: List[Dict], model: str, alpha_ref: float, rng: random.Random,
                boot: int = 1000) -> Optional[Dict]:
    sel = [c for c in cells if c["model"] == model and abs(c["alpha"] - alpha_ref) < 1e-9
           and c["decisions"]["median"] and c["decisions"]["median"] > 0]
    if len(sel) < 3:
        return None
    sel.sort(key=lambda c: c["n"])
    xs = [c["n"] for c in sel]

    def fit(ys):
        xm = sum(xs) / len(xs)
        ym = sum(ys) / len(ys)
        sxx = sum((x - xm) ** 2 for x in xs)
        sxy = sum((x - xm) * (y - ym) for x, y in zip(xs, ys))
        b = sxy / sxx
        return b, ym - b * xm

    ys = [math.log2(c["decisions"]["median"]) for c in sel]
    b, a = fit(ys)
    # real bootstrap: resample instances within each cell, recompute medians, refit
    slopes = []
    raws = [c["decisions_raw"] for c in sel]
    for _ in range(boot):
        yb = []
        for r in raws:
            samp = [r[rng.randrange(len(r))] for _ in range(len(r))]
            yb.append(math.log2(max(1, statistics.median(samp))))
        slopes.append(fit(yb)[0])
    slopes.sort()
    ysv = [math.log2(c["visits"]["median"]) for c in sel]
    bv, av = fit(ysv)
    return {"model": model, "alpha_ref": alpha_ref, "n": xs, "log2_median_decisions": ys,
            "slope": b, "intercept": a, "slope_ci95_bootstrap": [percentile(slopes, 0.025), percentile(slopes, 0.975)],
            "doubling_every_n": (1 / b) if b > 0 else None,
            "visits_slope": bv, "visits_intercept": av, "log2_median_visits": ysv}


def derive(cells: List[Dict], seed: int) -> Dict:
    rng = random.Random(f"{seed}|derive")
    xo = []
    for model in ("W", "D"):
        for n in sorted({c["n"] for c in cells if c["model"] == model}):
            x = crossover(cells, model, n)
            if x:
                xo.append(x)
    scaling = [s for s in (scaling_fit(cells, m, ALPHA_REF, rng) for m in ("W", "D")) if s]
    ratios = []
    for c in cells:
        if abs(c["alpha"] - ALPHA_REF) < 1e-9 and c["decisions"]["median"] is not None:
            ratios.append({"model": c["model"], "n": c["n"], "alpha": c["alpha"],
                           "verify_cost_full": c["verify_cost_full"],
                           "ratio_decisions": c["decisions"]["median"] / c["verify_cost_full"],
                           "ratio_propagations": c["propagations"]["median"] / c["verify_cost_full"],
                           "ratio_visits": c["visits"]["median"] / c["verify_cost_full"]})
    return {"crossover": xo, "scaling": scaling, "search_verify": ratios}


def cell_key(c: Dict) -> Tuple:
    return (c["model"], c["n"], c["alpha"])


def first_moment_bound(n: int, m: int) -> float:
    return math.exp(n * math.log(2) + m * math.log(7 / 8))


# --------------------------------------------------------------------------- runs

def git_commit() -> str:
    try:
        return subprocess.check_output(["git", "rev-parse", "--short=9", "HEAD"], stderr=subprocess.DEVNULL,
                                       cwd=os.path.dirname(os.path.abspath(__file__)) or ".").decode().strip()
    except Exception:
        return "offline"


def script_sha256() -> str:
    with open(os.path.abspath(__file__), "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def plan_cells(models, n_grid, alpha_grid, instances, extra):
    cells = []
    for model in models:
        for n in n_grid:
            for alpha in alpha_grid:
                cells.append((model, n, alpha, instances))
    for (model, n, alpha) in extra:
        if model in models and (model, n, alpha, instances) not in cells:
            cells.append((model, n, alpha, instances))
    return cells


def run(seed: int, models, n_grid, alpha_grid, instances, cap, extra, workers: int) -> Dict:
    plan = plan_cells(models, n_grid, alpha_grid, instances, extra)
    jobs = [(seed, model, n, alpha, inst, cap) for (model, n, alpha, inst) in plan]
    # heavy cells first so the pool stays busy
    jobs.sort(key=lambda j: -(j[2] ** 2) * (1.0 / (1e-3 + abs(j[3] - ALPHA_REF))))
    t0 = time.perf_counter()
    if workers > 1:
        with ProcessPoolExecutor(max_workers=workers) as ex:
            results = list(ex.map(run_cell, jobs))
    else:
        results = [run_cell(j) for j in jobs]
    results.sort(key=cell_key)
    out = {
        "schema": "physproof-sat-hardness/1",
        "generated": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
        "seed": seed,
        "script_sha256": script_sha256(),
        "git_commit": git_commit(),
        "python": sys.version.split()[0],
        "machine": platform.machine() + " " + platform.system(),
        "models": MODELS,
        "grid": {"n": list(n_grid), "alpha": list(alpha_grid), "instances": instances, "cap": cap,
                 "extra_cells": [list(e) for e in extra if e[0] in models], "alpha_ref": ALPHA_REF},
        "solver": "DPLL + unit propagation + pure-literal elimination; branch on max occurrences, majority polarity first",
        "cells": results,
        "wall_s_total": time.perf_counter() - t0,
    }
    out["derived"] = derive(results, seed)
    out["theorem_cells"] = [
        {"model": "W", "n": n, "alpha": a, "m": m_for(n, a), "first_moment_bound": first_moment_bound(n, m_for(n, a)),
         "expected_sat_count": instances * first_moment_bound(n, m_for(n, a))}
        for (mdl, n, a) in extra if mdl == "W"
    ]
    return out


def deterministic_view(out: Dict) -> Dict:
    """Everything except wall-clock and provenance stamps."""
    d = json.loads(json.dumps(out))
    for k in ("generated", "wall_s_total", "machine", "python", "git_commit", "script_sha256"):
        d.pop(k, None)
    for c in d["cells"]:
        c.pop("wall_s", None)
    return d


def summary_pins(out: Dict) -> Dict:
    """The handful of numbers the Lean Validation module pins and the paper's
    self-check strip compares against (all from model W)."""
    def cell(model, n, alpha):
        for c in out["cells"]:
            if c["model"] == model and c["n"] == n and abs(c["alpha"] - alpha) < 1e-9:
                return c
        return None
    pins = {}
    for (n, a, name) in [(60, 3.0, "w60_a30"), (60, 4.26, "w60_a426"), (60, 6.0, "w60_a60"),
                         (60, 5.5, "w60_a55"), (60, 7.0, "w60_a70")]:
        c = cell("W", n, a)
        if c:
            pins[name] = {"m": c["m"], "instances": c["instances"], "sat": c["sat"], "unsat": c["unsat"],
                          "censored": c["censored"], "sat_fraction": c["sat_fraction"],
                          "median_decisions": c["decisions"]["median"], "decisions_ci95": c["decisions"]["ci95"],
                          "median_propagations": c["propagations"]["median"],
                          "propagations_ci95": c["propagations"]["ci95"],
                          "median_visits": c["visits"]["median"], "visits_ci95": c["visits"]["ci95"],
                          "verify_cost_full": c["verify_cost_full"]}
    for x in out["derived"]["crossover"]:
        if x["model"] == "W" and x["n"] == 60:
            pins["w60_crossover"] = x
    for s in out["derived"]["scaling"]:
        if s["model"] == "W":
            pins["w_scaling"] = s
    return pins


# --------------------------------------------------------------------------- report

def write_report(out: Dict, path: str) -> None:
    lines = []
    lines.append("# Random 3-SAT hardness — run report\n")
    lines.append(f"Seed {out['seed']} · commit {out['git_commit']} · {out['generated']} · "
                 f"{out['python']} on {out['machine']} · total wall {out['wall_s_total']:.0f} s\n")
    lines.append("Solver: " + out["solver"] + "\n")
    lines.append("Models: W = " + MODELS["W"] + "; D = " + MODELS["D"] + "\n")
    for model in ("W", "D"):
        cells = [c for c in out["cells"] if c["model"] == model]
        if not cells:
            continue
        lines.append(f"\n## Model {model}\n")
        lines.append("| n | α | m | N | sat | frac ± 2σ | med dec [95% CI] | med prop | p90 dec | 3m | wall s |")
        lines.append("|---|---|---|---|---|---|---|---|---|---|---|")
        for c in cells:
            d = c["decisions"]
            frac = "–" if c["sat_fraction"] is None else f"{c['sat_fraction']:.3f} ± {c['sat_fraction_2sigma']}"
            lines.append(f"| {c['n']} | {c['alpha']} | {c['m']} | {c['instances']} | {c['sat']} | {frac} | "
                         f"{d['median']} [{d['ci95'][0]}, {d['ci95'][1]}] | {c['propagations']['median']} | "
                         f"{d['p90']:.0f} | {c['verify_cost_full']} | {c['wall_s']:.1f} |")
    lines.append("\n## Derived\n")
    for x in out["derived"]["crossover"]:
        lines.append(f"- crossover model {x['model']} n={x['n']}: α½ ≈ {x['alpha_half']:.3f} "
                     f"(grid bracket [{x['bracket'][0]}, {x['bracket'][1]}])")
    for s in out["derived"]["scaling"]:
        lines.append(f"- scaling model {s['model']} at α={s['alpha_ref']}: log2(median decisions) = "
                     f"{s['intercept']:.3f} + {s['slope']:.4f}·n (bootstrap CI [{s['slope_ci95_bootstrap'][0]:.4f}, "
                     f"{s['slope_ci95_bootstrap'][1]:.4f}]); doubling every {s['doubling_every_n']:.1f} variables; "
                     f"visits slope {s['visits_slope']:.4f}"
                     if s['doubling_every_n'] else f"- scaling model {s['model']}: slope {s['slope']:.4f}")
    for r in out["derived"]["search_verify"]:
        lines.append(f"- search/verify model {r['model']} n={r['n']} α={r['alpha']}: decisions/3m = "
                     f"{r['ratio_decisions']:.2f}, propagations/3m = {r['ratio_propagations']:.2f}, "
                     f"solver literal visits/3m = {r['ratio_visits']:.2f}")
    for t in out.get("theorem_cells", []):
        lines.append(f"- theorem cell W n={t['n']} α={t['alpha']} m={t['m']}: first-moment bound "
                     f"{t['first_moment_bound']:.3e}, expected sat count {t['expected_sat_count']:.3e}")
    lines.append("\n## Pins (model W, for Validation/SATHardnessTest.lean and the paper self-check)\n")
    lines.append("```json\n" + json.dumps(summary_pins(out), indent=1) + "\n```\n")
    with open(path, "w") as f:
        f.write("\n".join(lines))


# --------------------------------------------------------------------------- self-test

def self_test() -> int:
    failures = 0

    def check(cond: bool, msg: str) -> None:
        nonlocal failures
        print(("  ok   " if cond else "  FAIL ") + msg)
        if not cond:
            failures += 1

    print("self-test: hand instances")
    sat_inst = [(1, 2, 3), (-1, 2, 3), (1, -2, 3), (1, 2, -3)]  # satisfiable (all true)
    unsat_inst = [(1, 2, 3), (-1, 2, 3), (1, -2, 3), (1, 2, -3), (-1, -2, 3), (-1, 2, -3), (1, -2, -3), (-1, -2, -3)]
    st, asg, _ = dpll(3, sat_inst, 10 ** 6)
    check(st == "SAT" and verify(sat_inst, asg)[0], "hand SAT instance solved and verified")
    st2, _, _ = dpll(3, unsat_inst, 10 ** 6)
    check(st2 == "UNSAT", "hand UNSAT instance (all 8 clauses on 3 variables) is UNSAT")

    print("self-test: verifier cost is exactly 3m without short-circuit")
    ok, sc, full = verify(sat_inst, asg)
    check(full == 3 * len(sat_inst) and sc <= full, f"full cost {full} = 3m, short-circuit {sc} ≤ 3m")

    print("self-test: DPLL vs brute force on 300 random instances per model (n ≤ 10)")
    rng = random.Random("selftest")
    for model in ("W", "D"):
        agree = 0
        total = 0
        for i in range(300):
            n = rng.randrange(3, 11)
            m = rng.randrange(1, 5 * n)
            clauses = gen_formula(instance_rng(1, model, n, m, i), model, n, m)
            st, asg, _ = dpll(n, clauses, 10 ** 6)
            bf = brute_force_sat(n, clauses)
            total += 1
            if (st == "SAT") == bf and (st != "SAT" or verify(clauses, asg)[0]):
                agree += 1
        check(agree == total, f"model {model}: DPLL agrees with brute force on {agree}/{total}")

    print("self-test: determinism (two mini runs, same seed, identical deterministic view)")
    a = run(7, ["W", "D"], [10, 14], [3.0, 4.26, 6.0], 15, 10 ** 6, [], 1)
    b = run(7, ["W", "D"], [10, 14], [3.0, 4.26, 6.0], 15, 10 ** 6, [], 1)
    check(json.dumps(deterministic_view(a), sort_keys=True) == json.dumps(deterministic_view(b), sort_keys=True),
          "deterministic view identical across runs")
    c = run(7, ["W"], [10], [4.26], 15, 10 ** 6, [], 2)
    a_cell = [x for x in a["cells"] if cell_key(x) == ("W", 10, 4.26)][0]
    c_cell = c["cells"][0]
    check(a_cell["decisions"] == c_cell["decisions"] and a_cell["sat"] == c_cell["sat"],
          "worker count does not change a cell's result")

    print("self-test: theorem-cell arithmetic")
    check(2 ** 60 * (7 / 8) ** 330 < 0.085, "2^60 (7/8)^330 < 0.085")
    check(200 * 2 ** 60 * (7 / 8) ** 420 < 1e-3, "200 · 2^60 (7/8)^420 < 1e-3")
    check(abs(first_moment_bound(60, 360) - 2 ** 60 * (7 / 8) ** 360) < 1e-12, "first_moment_bound matches")

    print("self-test: median CI ranks")
    med, lo, hi = median_ci95(list(range(1, 201)))
    check(med == 100.5 and lo == 86 and hi == 115, f"N=200 ranks give [{lo}, {hi}] around {med}")
    check(round_up_2sf(0.01234) == 0.013 and round_up_2sf(123.4) == 130, "round_up_2sf")

    print("FAILURES:", failures)
    return 1 if failures else 0


def pilot() -> None:
    for (model, n, alpha, k) in [("W", 40, 4.26, 20), ("W", 50, 4.26, 10), ("W", 60, 4.26, 6), ("D", 60, 4.26, 6)]:
        t0 = time.perf_counter()
        c = run_cell((SEED_DEFAULT, model, n, alpha, k, CAP_DEFAULT))
        dt = time.perf_counter() - t0
        print(f"{model} n={n} α={alpha} k={k}: {dt / k:.2f} s/instance, median decisions {c['decisions']['median']}, "
              f"sat {c['sat']}/{k}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--seed", type=int, default=SEED_DEFAULT)
    ap.add_argument("--out", default=".sat-hardness.json")
    ap.add_argument("--report", default=None)
    ap.add_argument("--instances", type=int, default=INSTANCES_DEFAULT)
    ap.add_argument("--cap", type=int, default=CAP_DEFAULT)
    ap.add_argument("--models", default="W,D")
    ap.add_argument("--n", default=",".join(str(x) for x in N_GRID))
    ap.add_argument("--alpha", default=",".join(str(x) for x in ALPHA_GRID))
    ap.add_argument("--workers", type=int, default=6)
    ap.add_argument("--quick", action="store_true", help="tiny grid, no files unless --out given")
    ap.add_argument("--pilot", action="store_true", help="timing pilot only")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--no-write", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    if a.pilot:
        pilot()
        return 0
    models = [x for x in a.models.split(",") if x]
    n_grid = [int(x) for x in a.n.split(",")]
    alpha_grid = [float(x) for x in a.alpha.split(",")]
    instances = a.instances
    if a.quick:
        n_grid, alpha_grid, instances = [20, 30], [3.0, 4.26, 6.0], 20
    out = run(a.seed, models, n_grid, alpha_grid, instances, a.cap, EXTRA_CELLS if not a.quick else [], a.workers)
    out["summary_pins"] = summary_pins(out)
    if a.no_write:
        print(json.dumps(out["summary_pins"], indent=1))
        return 0
    with open(a.out, "w") as f:
        json.dump(out, f, indent=1, sort_keys=False)
    print(f"wrote {a.out} ({len(out['cells'])} cells, {out['wall_s_total']:.0f} s)")
    if a.report:
        os.makedirs(os.path.dirname(a.report) or ".", exist_ok=True)
        write_report(out, a.report)
        print(f"wrote {a.report}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
