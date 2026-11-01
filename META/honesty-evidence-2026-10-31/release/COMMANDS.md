# Reproduction commands and evidence grades

Working directory:
`/home/mischa/.codex/worktrees/honesty-evidence-2026-10-31/PhysProof`

Final bounded implementation checks:

```sh
python3 -B tests/test-validate-proof-release.py -v
python3 -B scripts/validate-proof-release.py --help
```

The first command's complete stdout/stderr is retained in
`python-controls-final-2.log`; its receipt records exit 0, 49 tests, exact command,
timestamps and before/after hashes of the validator, tests and trusted companion
scripts. No Lean compiler, kernel replay or project build ran in these controls.
The test harness invokes only synthetic executable version scripts and read-only
Git/Python/shell controls in private temporary fixtures. AST syntax checks also
passed for those Python files. Real Git hidden-index mutation tests are included.

Final real retained-export inspection:

```sh
python3 -B META/honesty-evidence-2026-10-31/release/check-retained-export.py \
  --kernel-bundle /home/mischa/.gemini/antigravity/brain/51ff6104-1ba5-4649-9c03-9ae227b46429/scratch/verify-kernels-rc2-f3f5a99fc4a8 \
  --snapshot META/honesty-evidence-2026-10-31/declarations/selected-attempt-1/snapshot.json \
  --contracts verification/proof-contracts.json \
  --output META/honesty-evidence-2026-10-31/release/retained-export-control-3.json
```

That command hashes and parses the existing export/logs, checks exact recorded
producer argv, recomputes the metadata rows and matches all four selected types
and the 28-declaration project definition cones. It does not execute any checker
or certify the present working tree. It retains one binder-only helper exception
with both raw hashes. The exploratory input snapshot used an older rawOffset=0
format; the inspection explicitly recomputes offsets and checks every other row
field unchanged. Production admission does not waive the current snapshot schema.

The original command-binding attacks found by the independent census lane are
preserved under `../census/release-validator-review/`. Their resolution is tested
in the final suite: wrong paranoid executable, wrong export file, fake rebuild,
fake exporter, and different selected theorem all reject despite self-consistent
receipt/review hash updates. Fully fabricated but internally consistent records
still cannot be authenticated by an offline validator; the positive synthetic
case states that limit explicitly.

This lane made no registry changes, commits, pushes, peer mailbox sends,
integration/publication changes, or edits outside its three assigned scopes.
