# formalization.yaml generator (Mischa's ruling 4y, 2026-11-09)

Option A3 of the Stacks review (`META/claude-project/stacks-axiommath-review-2026-11-07.md`). In
the Stacks review thread on 2026-11-09, Mischa ruled 4y: generate PhysProof's `formalization.yaml`
(mathlib-initiative schema v0.4) locally, and publish it only on his word.

**What is committed.** Only the generator, `scripts/generate-formalization-yaml.py`. Its output is
not committed: a manifest at the repo root, or anywhere in the mirrored tree, would publish counts.

**Where it may write.** With `--out`, the script refuses any path inside a git work tree and exits 2.
That covers this checkout, every worktree `git worktree list` reports, and any directory that
`git rev-parse --show-toplevel` places in a work tree. Redirecting stdout (`> formalization.yaml`)
is not guarded. `--review-status` accepts only `agent-reviewed` and `self-assessed`.

**Run.**
```sh
python3 -I -B scripts/generate-formalization-yaml.py \
  --decl-index /home/mischa/projects/PhysProof/.decl-index.json \
  --schema <path to v0.4.schema.json> \
  --out ~/projects/PhysProof-scratch/claude-formalization-yaml-2026-11-09/formalization.yaml
```
The schema is
https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/v0.4.schema.json.
The local draft is regenerated in place by each run; its header records the HEAD, the generator's sha256 (with "(dirty)" when the script differs from HEAD) and each store's `generated` stamp. The draft made by the version that fixed the integrator's review validates against the schema. That draft sits
outside the repository, at the `--out` path above.

**Where each value comes from.** Every count, axiom name and declaration name is read at run time.
Descriptive fields (project, sources, classification, scope, automation and review notes) are fixed
text in the script. The output's header records each store's `generated` stamp, and marks a store
"(dirty)" when it differs from HEAD.

| Field | Source |
|---|---|
| `status.sorry_count` | `.sorry-db` `stats`: open plus permanent-by-design |
| `status.axioms` | The kernel three (fixed in the script), then every census carrier by full name: declared axioms, `sorryAx` and the native_decide auxiliaries. The census count is cross-checked against `.axiom-stratification.json`; a mismatch is stated in `fidelity.divergences`. |
| `status.main_results` | The headline theorems in `docs/pillar-criteria.json`, each resolved through `.decl-index.json` to its full name and file. Each note gives the result's honest-count kind from `.sorry-db` (for example `specified`: the conclusion is taken as hypotheses), or says it is untracked. A result whose module is outside census coverage gets no axioms. A pillar name the tree lacks is marked NOT FOUND. A short name with several matches gets no axioms. Each resolved result lists the non-kernel axioms the census finds in its closure. The kernel three are listed but not measured per result, because the census does not record them. |
| `fidelity.divergences` | Counts of permanent sorrys, the open or permanent sorrys in theorems named `*_unconditional` (a name rule, listed), declared axioms named `*.placeholder`, and native_decide auxiliaries, plus a name-level cross-check of census against stratification. All are computed from the stores. The schema has no field for permanent admissions, so this text says it. |
| `review.status` | `--review-status`, default "agent-reviewed". The published wording is Mischa's choice. |

**Limits.**
- The v0.4 schema tolerates unknown keys, so "valid" checks the required structure, not the content.
- Each main result is resolved by short name in `.decl-index.json`. The index is generated at
  deploy, so it can lag the tree. A short name shared by several declarations is reported, and gets
  no axioms.
- Each main result's closure is read from the census by full name. A private constant matches by
  its suffix.
