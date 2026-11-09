# Integration round 2026-11-09b (Claude integrator): Codex's work and the D-rulings

## Authority

Mischa's rulings on 2026-11-09:
- **22:24:55Z:** "integrate", in answer to the integrator's inventory of Codex's work.
- **22:27:25Z, D4:** "report upstream then land".
- **22:27:37Z, D8:** "reject".
- **22:27:57Z, D9:** "land them".
- **22:28:25Z, stale claims:** "do what is recommended".

Earlier the same day: "2y" (19:15Z), "I want you to be integrator" (20:19Z) and "finish everything up: commit, push deploy live" (20:33Z).

## Landed

The base is main 9c97cb5f3. The integration branch is `claude/integrate-2026-11-09b`.

| Task(s) | Head | What it is |
|---|---|---|
| lean436-quantuminfo-2026-10-23 | 4691cd52b | Lean 4.36 QuantumInfo migration evidence (META). Main already cited its HANDOFF.md. |
| lean436-qi-extras-2026-10-23, lean436-qi-relative-2026-10-23 | d575e269d | Trust-audit evidence for the QuantumInfo extras and relative-entropy work (META). |
| lean436-qi-limsupinf-2026-10-23 | 92887c746 | LimSupInf helper evidence (META). |
| axiom-loop-replay-1d6d3426 | c92c8062b | Integrated-source replay receipts for 1d6d34264 (META). |
| codex-stacks-result-pages-2026-11-09, codex-stacks-result-navigation-2026-11-09 | d0dff6a4c | The /results catalogue and ten result pages (2y). |
| claude-honesty-validation-lean436-2026-11-04 | fd94ad669 | Honesty and validation proposal menu (META/claude-project). D4's condition is met: the axiom-table drop is leanprover/lean4#15226, public since 2026-09-19, and the leanchecker crash is #16267, fixed. The integrator checked that #15226 describes the same mechanism, an in-progress sentinel cached for an inductive while a constructor is being visited, which importers then trust. |

The integrator corrected the result pages in commit "Result pages say what the Lean and its sources record". Three adversarial verifiers found these problems:
- The Yang–Mills page left out its second axiom, compact_simple_classification, and did not say that the source records the classical action as arbitrary and lieDim as G-independent.
- The free-field summary dropped the nonzero vacuum-covariance hypothesis, which made it false.
- The alpha mutant page carried the role "empirical validation"; it is now a negative control.
- The toy operator page was filed under the Yang–Mills area.
- The domain query was echoed back as visible text.

## Registry dispositions

- **Recovered:**
  - shared-lake-setup-worktree-2026-11-06, rejected under D8 (evidence in `d8-rejection.json`; branch kept);
  - sixteen stale Codex axiom-loop claims, recovered as abandoned (evidence in `axiom-loop-recovery.json`; refs kept).
- **Left submitted and unmerged:** lean436-neural-handoff-tool-2026-10-29. It is a registry write path, and D9 did not cover it.

## Validation

- **Lean build:** the wrapper replay exits 0 with 20717 jobs and no Lean changes this round. Orphan check is clean.
- **Dashboard build:** passes, and validate-dashboard-js passes.
- **Result-page tests:** 9 offline contract groups pass, including the 512 regions of which 416 are eligible and 96 ineligible. The browser test groups pass at six widths, in both themes, without JavaScript, and on the 404 page.
- **Other dashboard checks:** the papers reading contract, the 16 dashboard smoke assertions and test-dashboard all pass.

## Still held

D2, the Spin(10) half of gemini su2/spin10 7599fb9ab. It waits for Mischa's answer to the recommendation posted in the thread.
