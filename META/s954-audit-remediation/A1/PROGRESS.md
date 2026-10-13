# s954 audit remediation — package A1 (papers: Riemann and Yang-Mills errata)

Worker: Claude Fable worker A1 (model claude-fable-5-1). Branch `claude/s954-A1`,
base `f965fdf84`. Owned paths: `Papers/riemann/`, `Papers/yang-mills/`,
`META/s954-audit-remediation/A1/`. Every statement below is checked against the
tree at `f965fdf84`.

Status legend: `todo` / `in-progress` / `done` / `skipped (reason)`.

- [x] T0 — worktree, branch and registry claim verified on resume (claim renewed) — done
- [ ] T1 — F-001 Riemann `index.html`: correct every passage that presents
      `berry_keating_operator_existence_axiom` as the named-open axiom (the open axiom is
      `riemann_hypothesis_axiom : RiemannHypothesis`, L4 frontier; BK existence is a
      theorem of the same name; operator half witnessed by
      `berryKeatingOperator_exists_diagonal`), Figure 1, V0.2 changelog, version line,
      commit pin `f965fdf84` — todo
- [ ] T1b — F-001 Riemann TeX drafts (`08-bk-axiom.tex`, `06-stack.tex`, `07-gaps.tex`,
      `02-contributions.tex`, `03-dag.tex`, `04-classifier.tex`): same corrections, dated — todo
- [ ] T2 — F-003 Yang-Mills `index.html` axiom-use tables (~928, 1114, 1190, 1200),
      `drafts/07-axioms.tex` (~192-201), `predrafting/03-axiom-use-counts.md`: dated row
      corrections (two s919 theorems; two DEGENERATE statements, RQ-4 / RQ-5), V0.3
      changelog, commit pin; check the other rows against the live roster — todo
- [ ] T3 — F-006 Yang-Mills `index.html` ~514 `wilsonAction_continuous` (never existed):
      name only real declarations with true honest-count status; name-existence lint pass
      over both papers (correct / re-tag as planned / allowlist with reason); report
      before/after counts — todo
- [ ] T4 — F-098 Riemann `index.html` tag-nesting defects (~876, 884 and siblings):
      fix without changing meaning; html.parser stack check passes — todo
- [ ] T5 — F-123 `Papers/riemann/CHAPTER-PLAN.md` old axiom name: dated note — todo
- [ ] T6 — rendering verification: `node scripts/bundle-riemann-paper.js`,
      `node scripts/bundle-yang-mills-paper.js` (bundles restored, not committed);
      `python3 scripts/verify-paper-quotes.py` if it covers these papers — todo
- [ ] T7 — receipt.json + README.md, final validation, claim renew, registry submit — todo
