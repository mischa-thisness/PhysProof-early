#!/usr/bin/env python3
"""Reviewer check: for every theorem, print the first sentence of its docstring and
test it against the grade the implementer's report / the skeptics assign."""
import re
import sys

src = open(sys.argv[1], encoding="utf-8").read()

# grade per theorem: implementer's report, cross-checked against the skeptic JSON
grades = {
 "evidence_nonneg": "bookkeeping", "evidence_le_one": "bookkeeping", "snd_mixJoint": "bookkeeping",
 "fst_mixJoint_prob": "definitional", "exists_evidence_pos": "bookkeeping",
 "pos_of_bayesUpdate_pos": "bookkeeping", "evidence_bayesUpdate_pos": "bookkeeping",
 "infoGain_nonneg": "thin", "bayesUpdate_eq_prior_of_const_on_support": "thin",
 "bayesUpdate_const": "thin", "bayesSurprise_nonneg": "thin", "condSnd_mixJoint": "definitional",
 "bayesSurprise_mixJoint": "bookkeeping", "bayesSurprise_mixJoint_of_not_pos": "definitional",
 "H_mixJoint": "thin", "H_fst_mixJoint_eq_mutualInfo_add_condEntropy": "definitional",
 "expected_bayesSurprise_eq_mutualInfo": "content", "expected_infoGain_eq_mutualInfo": "bookkeeping",
 "expected_infoContent_eq_expected_bayesSurprise_add_condEntropy": "bookkeeping",
 "klDivD_eq_zero_iff_of_ac": "content", "bayesSurprise_eq_zero_iff": "content",
 "bayesSurprise_all_zero_iff_mutualInfo_zero": "thin", "bayesSurprise_all_zero_iff_indep": "thin",
 "mutualInfo_eq_zero_iff_indep": "content", "infoGain_eq_zero_iff": "thin",
 "boring_iff_live_hypotheses_agree": "content", "interesting_iff_live_hypotheses_disagree": "content",
 "mutualInfo_mixJoint_const": "thin", "mutualInfo_mixJoint_of_one_live": "thin",
 "reveal_prob": "bookkeeping", "fst_reveal": "bookkeeping", "snd_reveal": "bookkeeping",
 "mutualInfo_reveal": "content", "boring_for_every_observer_of_H_zero": "thin",
 "boring_for_every_observer_iff": "content", "bayesSurprise_reveal": "thin",
 "bayesSurprise_reveal_eq_model_cost": "bookkeeping", "reveal_two_part_code_length": "bookkeeping",
 "reveal_surprise_minus_model_cost": "bookkeeping", "bayesSurprise_prod": "thin",
 "predictive_surprise_zero_of_product_law": "thin",
 "reveal_prod_hypothesis_info_vs_predictive_surprise": "thin",
}
pat = re.compile(r"/--(.*?)-/\s*\n(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(theorem|lemma|def)\s+([A-Za-z_][\w'.]*)", re.S)
seen = set()
bad = 0
for m in pat.finditer(src):
    doc, kind, name = m.group(1), m.group(2), m.group(3)
    doc = re.sub(r"\s+", " ", doc).strip()
    first = re.split(r"(?<=[.:])\s", doc, maxsplit=1)[0]
    if kind == "def":
        print(f"def      {name}: {first[:90]}")
        continue
    seen.add(name)
    g = grades.get(name, "UNGRADED")
    ok = True
    if g in ("thin", "definitional", "bookkeeping"):
        ok = g in first.lower()
    flag = "ok " if ok else "BAD"
    if not ok:
        bad += 1
    print(f"{flag} {g:12s} {name}: {first[:110]}")
print("theorems seen:", len(seen), "graded:", len(grades), "missing:", sorted(set(grades) - seen), "extra:", sorted(seen - set(grades)))
print("first-sentence violations:", bad)
