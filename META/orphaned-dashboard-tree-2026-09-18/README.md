# Lean modules recovered from the live dashboard, 2026-09-18

**These files are not part of the build.** They are a byte-for-byte copy of
seven `.lean` modules that the live dashboard serves and this repository does
not have, pulled from `https://physproof.thisness.us/api/file?path=…` at the
session-904 close-out. They sit under `META/` deliberately: nothing here is
imported, compiled, scanned, or counted.

## Why they exist here

The s902 guardrail (memory `dashboard_published_from_absent_clone`: check
`/api/atlas/manifest`'s `sources.gitHead` with `git cat-file -t` before any
deploy) FAILED again on 2026-09-18:

| Surface | Stamp | git ref it names | In this repo? |
|---|---|---|---|
| `/api/atlas/manifest` | 2026-09-12T02:56:21Z, `sessionNumber` 904 | `7cb872ea8de4e12b01feebd316f4a779d167efae` | no (not in any branch, worktree or reflog; `git log --all` has 6337 commits) |
| `/api/decl-index` | 2026-09-12T02:56:08Z | — | 437 files served; main has all but these 7 |

So a clone that neither `main` nor `origin` contains deployed the dashboard on
2026-09-12, four days after the s903 close-out and five days before this seat's
session 904 — and it ran as **session 904** itself, so the journal numbering
collides.

## The seven modules (4,710 lines)

- `PhysProof/Foundations/Complexity/BoundedVerificationAsymmetry.lean`
- `PhysProof/Foundations/Complexity/PhysicalSearchBudget.lean`
- `PhysProof/Foundations/Complexity/PolyTime.lean`
- `PhysProof/Foundations/Complexity/RandomSAT.lean`
- `PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean`
- `PhysProof/Foundations/Metatheory/PvsNPCompiled.lean`
- `PhysProof/Validation/SATHardnessTest.lean`

Their `import PhysProof.*` lines name only each other and modules that exist on
main (checked at fetch time), so the s902-style union (copy into the tree, add
to the root import, build) is plausible — but that is a decision, not a
default: `prop-2026-09-18-001` (level 3) carries the options. **Do not
`make deploy` from main until it is resolved** — the deploy overwrites the KV
decl-index, atlas and file store and would delete these seven from the only
place they are visible.
