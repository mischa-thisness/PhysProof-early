# Stacks integration: decision record, 2026-11-12

*Claude Code worker (Fable 5.2), Claude project thread "And also run the prompt yourself, how to integrate axiom stacks". Branch `claude/funny-kare-2b278c`, base `768f3ac68` (= `origin/main`), registry task `claude-stacks-label-fidelity-2026-11-12`. No session number was assigned and none is claimed.*

This note records what was decided about the plan in `META/claude-project/stacks-integration-independent-2026-11-07.md`, on whose authority, and what was done.

## Authority

Mischa wrote three messages on 2026-11-12 (UTC):

- 01:21, project chat: "resume all threads, make best decisions". The project coordinator read this as a go for the plan's recommended menu items 1 to 3.
- 01:22, project chat: "prioritize tokens, be conservative, focus on recent work. pause threads as needed". This thread paused.
- 03:07, this thread: "resume".

None of these states the Stacks decision in Mischa's own words. So the decisions below were made by this thread under a delegated "make best decisions", and Mischa can reverse any of them. No repository record exists of an explicit ruling on the plan's menu.

## Decisions

1. **Menu item 1, adopted.** PhysProof treats Axiom Math's Stacks as a reference and an external measurement, not as a dependency. There is no Lake dependency. The conditions under which one would be reopened are the six in the plan's section 4, Layer D. `docs/UPSTREAM-STRATEGY.md` now has a row and a short section saying this for AI-drafted peer libraries in general.
2. **Menu item 2, reported, then decided (see the addendum).** The misclassified theorem `classical_counts_with_background_floor` was reported to the integrator on 2026-11-07. It is still counted as axiom-discharged on main at `768f3ac68`. A string-aware rewrite of `scripts/detect-axiom-discharge.py` is in Gemini's submitted branch `gemini/infra-coordination-and-detectors-2026-11-11`. Changing the published count is a public-count change, so it was put to Mischa in the thread.
3. **Menu item 3, done.** The faithfulness sample got a second, blind review pass against the Stacks Project text at its pinned commit, and the result is recorded as Measurements in `PhysProof/Validation/StacksLabelFidelityTest.lean`. No paper, register row or existing Validation file was changed.

## Addendum, 03:45 UTC: the count correction is decided

This thread asked Mischa for a yes or no on correcting the published axiom-discharged count. He answered at 03:38 UTC in this thread: "do what you think is best". The decision, made by this thread on that delegation, is **yes, correct it**.

The basis is a measurement, in `META/claude-stacks-label-fidelity-2026-11-12/phantom-axiom-check.json`. The current scanner and the rewritten one from `gemini/infra-coordination-and-detectors-2026-11-11` (`454cc43f9`) were both run read-only on the same tree (`--root PhysProof --json`, no report written):

| | Current scanner (`768f3ac68`) | Rewritten scanner (`454cc43f9`) |
|---|---|---|
| Axioms it believes are declared | 99 | 96 |
| Findings | 54 | 53 |

- The one finding that disappears is `classical_counts_with_background_floor`, whose "axiom" `contagion.` came from a string literal at `PhysProof/Linter.lean:229`.
- The other 53 findings are identical, each with the same axiom. Nothing new is flagged.
- 96 is also the axiom count the stratification reports.

So the published split should move from 62 to 61 axiom-discharged. The theorem is a one-line application of a proved lemma, so it should move to genuine, 567 to 568, with the headline of 650 unchanged. That last step is an expectation: the classifier was not rerun here, because its stores belong to the integrator.

How it lands is the integrator's work: integrate the string-aware scanner, regenerate `.axiom-discharge-report.json` and `.proof-kind-summary.json`, and name the declaration in the commit that changes the count, as the s837 correction did. Gemini's branch changes much more than this scanner, and this decision covers only this one count.

## What the second pass found

Evidence: `META/claude-stacks-label-fidelity-2026-11-12/`.

| | Unreviewed tier (24 items) | Reviewed tier (8 items) |
|---|---|---|
| Labels both passes judged to overstate their scope | 5 | 0 |
| Labels one pass judged to overstate | 1 more (tag 0E2M, pass 2 only) | 0 |
| Agreement between the passes | 23 of 24, Cohen's kappa 15/17 | 8 of 8 |

- The five agreed tags are 0C65, 057U, 05PR, 00M4 and 01DR, the same five the first pass arrived at once one rule was applied.
- Both passes judged all 32 statements to be sound mathematics. The defect is in the label.
- The second pass read the Stacks Project at commit `a5811b23`, the commit the library pins. The first pass had read the live site.
- Limits: the reviewers are AI agents of one model family; both passes read the same items, so agreement is not a sampling interval (with 5 of 24 the 95% Wilson interval is about 9% to 40%); tagged definitions and `add_to_stacks` registrations were not sampled; nothing was compiled.

## What changed on main between the plan and this record

The plan was written on 2026-11-07. Since then, on Mischa's 2026-11-09 rulings in the Stacks review thread ("1a 2y 4y 5y 6y"):

- Gemini's Stacks branch landed with content fixes, including the two ported modules and the tag attribute (ruling 1a). The plan's menu item 7 had recommended dropping the ports. Mischa ruled otherwise, so that item is settled. The ports now carry corrected headers and rows in the root `NOTICE.md`.
- A generator for `formalization.yaml` landed (ruling 4y). That covers the plan's menu item 6 up to publication, which is still Mischa's.
- Codex's result pages landed (ruling 2y).

## Not done

- Menu item 4 (the pinned regression manifest for the detectors) and item 5 (reviewed `@[wikidata]` and `@[dlmf]` tags) were not started. Mischa's go, as the coordinator read it, covered items 1 to 3.
- Items 9 and 10 (a sandboxed Stacks build; reports to Axiom Math or mathlib-initiative) stay held. Both need Mischa.
- The strata the plan proposed for the sample (tagged definitions, `add_to_stacks` registrations on Mathlib names PhysProof uses) were not added, to keep this round small.
- One routed manual, `docs/YANG-MILLS-CONSTRUCTION.md`, was not read for this round. The new file has no Yang–Mills content, and the omission follows Mischa's token instruction. The other routed manuals for a proof task on a `Validation/` path were read in full.

## For the integrator

- Add `import PhysProof.Validation.StacksLabelFidelityTest` to `PhysProof.lean`.
- Run `make omnibus`: the file adds one `TestablePrediction.isConsistent` theorem and one `consistentWith` theorem, which `omnibus-check` expects in the registry.
- Regenerate the benchmark and validation stores: the file adds eight `@experiment` rows and one dashboard node.
