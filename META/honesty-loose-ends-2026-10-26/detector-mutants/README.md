# Mutant controls for the four core honesty detectors (2026-10-26)

Written up in `docs/RIGOR-DETECTORS.md`, section "2026-10-26 addition". This
folder holds the evidence. Nothing in `scripts/` or `tests/` was changed; every
prototype is a patch against the script at base `ba5f0cd1e`.

Each detector folder has:

| File | Contents |
|---|---|
| `result.json` | The study's structured result (every mutant shape with `should_flag` and `flagged`, root causes with script line numbers, self-test coverage, proposed fix, prototype results, live-tree delta) and the independent skeptic's verdict. |
| `prototype.patch` | The patched detector, as a diff. Apply with `patch -p1` from the repo root. |
| `study.tar.gz` | The study's scratch folder: mutant `.lean` files (each typechecked with `lake env lean`), generators, run outputs, kernel probes. The repo copies the study made for its own runs are excluded. |
| `skeptic-check.tar.gz` | The skeptic's re-runs, its own extra mutants and its kernel ground-truth probes. |

The mutant `.lean` files are kept inside tarballs on purpose, so that no
source scanner picks them up as project files.

## Results

Counts are of planted shapes and clean controls, including the original set-A
and set-B mutants from the E8 review where they apply.

| Detector | Planted shapes caught | False alarms on controls | Skeptic verdict |
|---|---|---|---|
| conditional-form | 5 of 39 (4 of the 37 matrix shapes, plus set B) | 0 of 24 | every number reproduced; prototype sound, with additions (below) |
| exfalso-vacuous | 10 of 66 (9 of the 64 matrix and holdout shapes, plus set B) | 5 of 26 | every number reproduced; prototype sound |
| unused-hypothesis | 20 of 43 | 4 of 19 | every number reproduced; prototype sound |
| axiom-discharge | 34 of 81 | 7 of 34 | every number reproduced; prototype **not** a safe drop-in (below) |

## Corrections the skeptics require before any prototype lands

**conditional-form.**
- Treat `_` as a hole before the hypothesis test, and drop `_` from the
  hypothesis names. Today `(n : Nat) (_ : 0 < n) : ∃ m k, m + k = n :=
  ⟨_, _, Nat.add_zero n⟩` is flagged by both versions.
- Make the widened disclosure match reject negated mentions such as "not
  conditional-form" (`ItFromBitUAT.lean:233`, `PolyTime.lean:323`).
- Record the overlap with `scripts/tautology-audit.py`, which already catches
  16 of the 18 identity-shape mutants by signature but does not feed
  `classify-proof-kind`.
- Landing moves `lattice_massGap_uniform` from genuine to specified
  (genuine 565 → 564, specified 21 → 22).
- Side finding: `PhysProof/Validation/VericodingTest.lean:1804` opens with
  `/-/--`, which Lean reads as a plain comment, so
  `vericoding_spec_failure_rate_matches_derived` has no docstring.

**axiom-discharge.**
- The prototype regresses on four shapes the current script catches:
  - `|x|` on a signature continuation line is read as a pattern-match arm
    (311 live signatures);
  - a dotted declaration name `theorem X.m`, whose body Lean resolves inside
    `X` (734 live theorems and lemmas);
  - an `end` closing a `mutual … end` block pops the enclosing namespace;
  - `export` is not resolved.
- It adds one false alarm: a data def whose type `n ≠ 0 → Nat` has a relation
  before the arrow.
- Today none of these changes a live finding (kernel ground truth: 58
  axiom-headed proofs, the prototype's 57 plus the policy-excluded
  `berryKeatingOperatorExistenceProperty`).
- `skeptic-check.tar.gz` holds the nine typechecked regression mutants and the
  kernel oracle `HeadAx2.lean`.

## Reproducing

```bash
tar -xzf study.tar.gz
patch -p1 --dry-run < prototype.patch
```

Run detectors from a private copy of the checkout, never from a worktree whose
root reports you care about: each script writes its report next to itself.
