# Integration round, 2026-11-09 (Claude integrator)

## Authority

Mischa gave three instructions on 2026-11-09:
- **19:15:11Z, Stacks review thread:** "1a 2y 4y 5y 6y". 6y means a Claude integrator round lands what is waiting.
- **20:19:45Z, project chat:** "I want you to be integrator, take the responsibilites from Gemini or Codex if need be".
- **20:33:23Z, project chat:** "finish everything up: commit, push deploy live".

This round does not rule on D2, D4, D8 or D9. Those branches stay held: gemini su2/spin10 7599fb9ab, claude honesty defb316f6, shared-lake 9522b8fe2, and the older Codex META rows.

## Landed

Base is main 2111aff66. The integration branch is `claude/integrate-2026-11-09`.

| Task(s) | Head | What it is |
|---|---|---|
| claude-stacks-docdrift-2026-11-09 | fb9bda63b (in 96b52b6d5) | POST-PUBLICATION-PLAN states the `/cite/{sha}` history: built in s469, removed 2026-06-02, 404 now. README citation text. |
| claude-edge-provenance-decl-2026-11-09 | 96b52b6d5 | `scripts/edge-provenance-diff.py --decl` is a report-only declaration-level mode. The default path, gates and tracked reports are unchanged. It finds 776 used / 29 command-only / 134 import-without-use edges. Up to 43 findings could hide an instance-only dependency. |
| claude-axiom-ledger-note-2026-11-09 | fb9bda63b | Ruling 5y: a dated AXIOM-LEDGER note pointing the s787 figure of 163 at the live census, which counts 96 axioms after the G2/E8 retirement. |
| claude-formalization-yaml-generator-2026-11-09 | 680403546 | Ruling 4y: `scripts/generate-formalization-yaml.py`. It refuses any output path inside a git work tree, so the output stays local and no root formalization.yaml is written. |
| claude-stacks-review-a3-fix-2026-11-09 | 680403546 | The A3 wording in the Stacks review doc. |
| gemini-stacks-modeling-2026-11-07, gemini-stacks-notice-2026-11-09 | 76167ce87 | Ruling 1a. PhysTagAttribute (kernel_pure tier checked at the attribute, PP-xxxx tags, literature references), two Stacks linters, the StacksCoreCover and StacksCoreSpectralSequence ports, and NOTICE.md rows for the Apache-2.0 AxiomMath/Stacks material. |

## Integrator commits

- **23d08429f, fixups to Gemini's files from the review:**
  - removed an invented upstream citation (".../DescentPreserveProperties.lean", "Stacks Tag 09Y8") and quoted Tag 0780 correctly;
  - made both new linters `@[env_linter disabled]`, so they run when named but stay out of the default `#lint in PhysProof` set. Default-on would add 2 linters and 59 advisory findings, and turning them on is Mischa's call;
  - `addTier` now checks kernel purity by default;
  - fixed stale docstrings and leftovers;
  - corrected five false claims in report.md;
  - corrected the Stacks tag range.
- **819453488:** root imports for the three new modules.
- **7d9c18f30:** `build-proof-atlas.py` now breaks range ties by name. An `initialize` extension and its generated initFn share an ilean range, which crashed the atlas sort.

## Review

There were three rounds. Each unit had a reviewer and two adversarial verifiers, with outputs under `PhysProof-scratch/claude-integrate-2026-11-09/`. The owners fixed every blocking item, except in Gemini's files: Gemini's chat is idle, so the integrator applied the verified fixups there.

## Validation

- **Full build:** at 819453488, `LAKE_NO_EMIT=1 LAKE_LOCK_WAIT=3600 bash scripts/lake-build.sh` ran 20717 jobs and exited 0. Root lint found 0 errors in 39254 declarations. Orphan check is clean.
- **sorry-db scan and classify:** 8 open, 32 permanent, 1 orphaned record (the same as base). The headline is 650 done (567 genuine), with 0 silent findings and none vacuous-undisclosed.
- **Axiom discharge:** 54 findings, the same as base; 99 axioms.
- **Gates:** conditional-form, exfalso, unused-hyp, contagion, guards, honesty self-test, nolint, axiom-carriers, warrant-empty and narrative all pass. Architecture layers is red only on the two base edges.
- **Atlas:** 899,412 B gz of the 1,048,576 B budget, 35893 nodes, and the round-trip check is ALL OK.
- **Dashboard:** the build, JS validation, smoke, reading contract and dashboard tests all pass.
- **Integrity:** every red target was red at base: architecture-layers, glossary-coverage, doc-freshness (AUTO-STATE), construction-tautology (16 highs, all in base files) and rigor. Environment replay is CLEAN over 1216 modules.

## Follow-ups

- **Gemini:** re-confirm the integrator fixups on its branch. The linter false-positive class (def-wrapped statements) is still open. `addLitRef` keeps STACKS locator case. Proposal 3's conjoined-erratum pattern was not delivered.
- **Stacks thread:** the awareness poster still advertises `/cite`. `make scan` should be named in AXIOM-LEDGER. The `--self-test` fixture for non-PhysProof targets does not bear load.
- **Generator:** the manifest drops statement-level caveats, and it should list AxiomMath/Stacks as a related formalization now that the ports have landed.
