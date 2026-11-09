# formalization.yaml generator (Mischa's ruling 4y, 2026-11-09)

Option A3 of the Stacks review (`META/claude-project/stacks-axiommath-review-2026-11-07.md`). In
the Stacks review thread on 2026-11-09, Mischa ruled 4y: generate PhysProof's `formalization.yaml`
(mathlib-initiative schema v0.4) locally, and publish it only on his word.

**What is committed.** Only the generator, `scripts/generate-formalization-yaml.py`. Its output is
not committed: a manifest at the repo root, or anywhere in the mirrored tree, would publish counts.
The script refuses to write the repo-root `formalization.yaml`, and exits with code 2 if asked to.

**Run.**
```sh
python3 -I -B scripts/generate-formalization-yaml.py \
  --decl-index /home/mischa/projects/PhysProof/.decl-index.json \
  --schema <path to v0.4.schema.json> \
  --out ~/projects/PhysProof-scratch/claude-formalization-yaml-2026-11-09/formalization.yaml
```
The schema is
https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/v0.4.schema.json.
The first local draft, generated at `cf0cea83f` on 2026-11-09, validates against it. That draft sits
outside the repository, at the `--out` path above.

**Where each value comes from.** All values are read at run time; none is typed in by hand.

| Field | Source |
|---|---|
| `status.sorry_count` | `.sorry-db` `stats`: open plus permanent-by-design |
| `status.axioms` | The kernel three, `sorryAx` and the native_decide auxiliaries from `.axiom-closure-census.json`, plus every declared axiom in `.axiom-stratification.json` |
| `status.main_results` | The headline theorems in `docs/pillar-criteria.json`. Each gets its non-kernel axiom closure from the census, and its existence is checked against `.decl-index.json`. A pillar name the tree lacks is marked NOT FOUND. |
| `fidelity.divergences` | Counts of permanent sorrys, placeholder axioms and native_decide auxiliaries. The schema has no field for permanent admissions, so this text says it. |
| `review.status` | `--review-status`, default "agent-reviewed". The published wording is Mischa's choice. |

**Limits.**
- The v0.4 schema tolerates unknown keys, so "valid" checks the required structure, not the content.
- Each main result's closure is looked up by short name in the census. A short name shared by
  several constants is reported as such rather than resolved.
