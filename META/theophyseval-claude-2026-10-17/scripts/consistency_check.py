#!/usr/bin/env python3
"""Internal-consistency audit of arXiv:2610.16733 (TheoPhysEval) tables and text claims.

Reads the pdftotext -layout extraction of the paper (path given as argv[1]) and checks:
  * Table IV per-problem grades -> reported column totals and the pass rates in Figs. 3-4 / abstract;
  * Tables V-IX token totals (rows -> reported totals) and Table II;
  * Table X per-problem costs -> reported totals, Table III, and "average cost under USD 3";
  * specific prose claims about which problems each agent failed.
Writes a JSON report to argv[2]. Uses only the Python standard library.
"""
import json, re, sys

txt = open(sys.argv[1], encoding="utf-8").read().split("\n")
AGENTS = ["Astra", "Opus", "Gemini", "DeepSeek", "GLM"]
report = {"checks": [], "failures": []}

def check(name, ok, detail):
    report["checks"].append({"check": name, "ok": bool(ok), "detail": detail})
    if not ok:
        report["failures"].append({"check": name, "detail": detail})

def section(start_pat, stop_pat):
    i0 = next(i for i, l in enumerate(txt) if re.search(start_pat, l))
    i1 = next(i for i in range(i0 + 1, len(txt)) if re.search(stop_pat, txt[i]))
    return txt[i0:i1 + 1]

row_re = re.compile(r"^\s*(.+?)\s+\(§(\d+[a-g])\)\s+(.*)$")

# ---- Table IV -----------------------------------------------------------------
t4 = section(r"Problem\s+Astra\s+Opus\s+Gemini", r"TABLE IV")
grades = {}
for l in t4:
    m = row_re.match(l)
    if m:
        vals = [int(x) for x in m.group(3).split()]
        assert len(vals) == 10, l
        grades[m.group(2)] = {"title": m.group(1).strip(), "vals": vals}
tot_line = next(l for l in t4 if l.strip().startswith("Solved"))
reported = [int(x) for x in tot_line.split()[1:]]
cols = [f"{a}-{t}" for a in AGENTS for t in ("R", "I")]
sums = [sum(g["vals"][j] for g in grades.values()) for j in range(10)]
check("TableIV has 50 problems", len(grades) == 50, len(grades))
check("TableIV column sums equal reported Solved row", sums == reported,
      dict(zip(cols, zip(sums, reported))))
claimed_rates = {"Astra-R": 98.0, "Opus-R": 92.0, "Gemini-R": 68.0, "DeepSeek-R": 54.0, "GLM-R": 42.0,
                 "Astra-I": 92.0, "Opus-I": 92.0, "Gemini-I": 62.0, "DeepSeek-I": 50.0, "GLM-I": 52.0}
for j, c in enumerate(cols):
    check(f"pass rate {c}", abs(100 * sums[j] / 50 - claimed_rates[c]) < 1e-9, (sums[j], claimed_rates[c]))

def fails(col):
    j = cols.index(col)
    return sorted(k for k, g in grades.items() if g["vals"][j] == 0)

report["failed_problems"] = {c: fails(c) for c in cols}
# prose claims
check("Astra-R fails only §1b", fails("Astra-R") == ["1b"], fails("Astra-R"))
check("Astra-I fails three problems beyond §1b",
      len(set(fails("Astra-I")) - {"1b"}) == 3, fails("Astra-I"))
check("§1b solved by no agent on either track",
      all(v == 0 for v in grades["1b"]["vals"]), grades["1b"]["vals"])
astra_R_pass = {k for k in grades if k not in fails("Astra-R")}
subset_ok = all({k for k in grades if k not in fails(c)} <= astra_R_pass for c in cols)
check("every other column's solved set is a subset of Astra-R's", subset_ok, "")
# Opus prose: realistic-track errors named in Sec. IV.B are §1c, §9a, §7a; isolated: §9a, §7d
check("Opus-R failures = {1b,1c,7a,9a} (prose names 1c, 9a, 7a)",
      fails("Opus-R") == ["1b", "1c", "7a", "9a"], fails("Opus-R"))
check("Opus-I failures = {1b,7d,9a} as implied by prose", fails("Opus-I") == ["1b", "7d", "9a"],
      fails("Opus-I"))
check("GLM-I minus GLM-R gain is mostly the §6 electronic-structure set",
      {k for k in fails("GLM-R")} - set(fails("GLM-I")) >= {"6a", "6b", "6c", "6d"},
      sorted(set(fails("GLM-R")) - set(fails("GLM-I"))))
for ag, t, prob in [("Gemini", "R", "10d"), ("GLM", "R", "10d"), ("Gemini", "I", "10d"), ("GLM", "I", "10d"),
                    ("DeepSeek", "I", "10d"), ("GLM", "R", "11f"), ("GLM", "I", "11f"), ("DeepSeek", "I", "11f"),
                    ("Gemini", "R", "11f"), ("Gemini", "I", "11f")]:
    check(f"prose: {ag}-{t} fails §{prob}", prob in fails(f"{ag}-{t}"), "")
check("prose: DeepSeek-R solves §11f", "11f" not in fails("DeepSeek-R"), "")
check("prose: DeepSeek-I §11e cut off (graded 0)", "11e" in fails("DeepSeek-I"), "")
check("intro: DeepSeek 54% R / 50% I", (sums[6], sums[7]) == (27, 25), (sums[6], sums[7]))

# ---- Token tables V-IX ----------------------------------------------------------
tok = {}
for ag, tab in zip(AGENTS, ["V", "VI", "VII", "VIII", "IX"]):
    block = section(r"Problem\s+Uncached", rf"TABLE {tab}:") if ag == "Astra" else None
for ag, tab in zip(AGENTS, ["V", "VI", "VII", "VIII", "IX"]):
    i1 = next(i for i, l in enumerate(txt) if re.search(rf"TABLE {tab}:", l))
    i0 = max(i for i in range(i1) if re.search(r"Problem\s+Uncached", txt[i]))
    rows, total = {}, None
    for l in txt[i0:i1]:
        m = row_re.match(l)
        if m:
            vals = [float(x.rstrip("*")) for x in m.group(3).split()]
            rows[m.group(2)] = vals
        elif l.strip().startswith("Total"):
            total = [float(x.rstrip("*")) for x in l.split()[1:]]
    tok[ag] = (rows, total)
    colsum = [round(sum(r[j] for r in rows.values()), 3) for j in range(8)]
    dev = [round(colsum[j] - total[j], 3) for j in range(8)]
    check(f"Table {tab} ({ag}) token columns sum to Total within rounding",
          all(abs(d) <= 0.03 for d in dev), {"colsum": colsum, "reported": total, "dev": dev})
    rowdev = max(abs(r[0] + r[1] + r[2] - r[3]) for r in rows.values())
    check(f"Table {tab} ({ag}) R rows: uncached+cached+output = total within 0.002", rowdev <= 0.0021,
          round(rowdev, 4))
# Table II
t2 = {"Astra": [2.93, 33.55, 0.92, 37.41, 1.87, 21.66, 1.00, 24.53],
      "Opus": [11.78, 192.25, 7.15, 211.18, 18.13, 203.09, 7.21, 228.43],
      "Gemini": [41.99, 558.96, 5.76, 606.71, 35.24, 552.93, 6.02, 594.20],
      "DeepSeek": [12.84, 989.73, 23.02, 1025.60, 10.75, 799.72, 23.50, 833.97],
      "GLM": [16.55, 945.72, 9.69, 971.96, 22.29, 1079.79, 13.52, 1115.61]}
for ag in AGENTS:
    total = tok[ag][1]
    dev = [round(t2[ag][j] - total[j], 3) for j in range(8)]
    check(f"Table II {ag} matches Table V-IX totals to 2 dp", all(abs(d) <= 0.006 for d in dev), dev)

# ---- Table X costs ------------------------------------------------------------
tX = section(r"Problem\s+R\s+I\s+R\s+I", r"TABLE X")
costs = {}
for l in tX:
    m = row_re.match(l)
    if m:
        costs[m.group(2)] = [float(x) for x in m.group(3).split()]
tl = next(l for l in tX if l.strip().startswith("Total"))
ctot = [float(x) for x in tl.split()[1:]]
csum = [round(sum(r[j] for r in costs.values()), 2) for j in range(10)]
check("Table X has 50 rows", len(costs) == 50, len(costs))
check("Table X columns sum to Total within 0.06", all(abs(a - b) <= 0.06 for a, b in zip(csum, ctot)),
      {"sum": csum, "reported": ctot})
check("Table III Astra/Opus/Gemini/DeepSeek costs match Table X totals",
      ctot[:8] == [116.28, 95.20, 240.43, 275.46, 95.01, 90.48, 37.42, 36.23], ctot[:8])
check("Table III GLM API footnote 311.71 / 371.46 matches Table X", ctot[8:] == [311.71, 371.46], ctot[8:])
check("abstract: Astra-R average cost under USD 3/problem", ctot[0] / 50 < 3, round(ctot[0] / 50, 4))
report["per_problem_average_cost_usd"] = {c: round(ctot[j] / 50, 3) for j, c in enumerate(cols)}
# Opus most expensive?
check("text: Opus incurred substantially higher costs than the other models (API-priced)",
      ctot[2] > max(ctot[0], ctot[4], ctot[6]) and ctot[3] > max(ctot[1], ctot[5], ctot[7]),
      {"Opus": ctot[2:4], "GLM_api": ctot[8:]})
json.dump(report, open(sys.argv[2], "w"), indent=1)
print(f"{sum(c['ok'] for c in report['checks'])}/{len(report['checks'])} checks pass")
for f in report["failures"]:
    print("FAIL:", f["check"], "->", json.dumps(f["detail"])[:300])
