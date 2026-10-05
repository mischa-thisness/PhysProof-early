# Gate dry-run: m2_kolmogorov_uncomputable

Target path: `PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean` (2026-10-05).

No gate in INTEGRITY_CHECKS changes exit status because of this module. Four advisory findings name it.
One of them, D1, is rated `high` by its detector. It is a false positive with a one-token fix that has been compiled.

## D1. degenerate-witness, mode-b, severity high (advisory as wired)

Message (`.degenerate-witness-report.json`, `mode_b_findings`):

    generic_modulus_of_decidable  line 797  check constant-lambda-witness  severity high
    "constant-lambda constructor component `fun _ => trivial` closing an ∃/Nonempty conclusion"

Summary line: `mode-b (done, GATE) 25 [0 critical]` in the baseline becomes `27 [0 critical]` with the module. This finding and D2 account for the +2.

Why it is a false positive. The flagged component is line 810:
`exact ⟨s, by simpa using hs, fun _ => trivial⟩`. It is the third conjunct of
`Nat.rfind_dom : (rfind p).Dom ↔ ∃ n, true ∈ p n ∧ ∀ {m}, m < n → (p m).Dom`.
This conjunct is a domain proof for `Part.some _`, not the witness of the theorem's `∃ B`.
The witness is the `rfind` search on line 811.

Gate effect today: none. The Makefile target runs `--summary` without `--gate`, and the gate threshold is `critical`.
Note on trust-factor: `trust-factor.py` declares a ×0.2 multiplier for mode-b flags. It reads report keys
`findings`/`violations`, but the report writes `mode_b_findings`/`registry_violations`, so the multiplier never fires in either tree.
That is a problem in the tool that predates this module. It could become a cost if someone fixes the key names.

Fix (compiled in a probe): give the domain proof its Mathlib name instead of `trivial`:

    -    exact ⟨s, by simpa using hs, fun _ => trivial⟩
    +    exact ⟨s, by simpa using hs, fun _ => Part.some_dom _⟩

The probe compiled with exit 0 and zero errors and zero warnings under the house flags (`raw/probe_degenerate_fix/`). The detector then reads `mode-b 26`, so this finding is gone.
Do not use the `degenerate-by-design` marker. The detector reserves it for stubs whose degeneracy is disclosed, and this witness is not degenerate.

## D2. degenerate-witness, mode-b, severity medium (advisory)

    late_interest  line 1119  check constant-identifier-witness  severity medium
    "witness component `fun _ => c` discards its argument — constant in it. NOT a degeneracy verdict:
     constant is sometimes the intended witness (see isAware_underdetermines). Read the statement before acting."

The read: `fun _ => c` is the constant computable bound fed to `no_computable_boredom_time` inside a `by_contra`.
The constant bound is the intended argument, and the docstring already says "from `no_computable_boredom_time` with a constant bound".
Fix: none needed. Leaving it keeps the count at +1 medium. The detector itself labels this class "NOT a degeneracy verdict".

## N1, N2. name-claim-lint, polarity, severity medium (advisory; `--summary`, exit 0)

    no_computable_finder_within_computable_slack  line 516  polarity  medium
    "positive-claim name token(s) ['within'] but the conclusion head is negative:
     `¬ ∃ g : ℕ → ℕ, Computable g ∧ ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ t (Kc x)`"
    no_computable_finder_within_additive_bits     line 530  polarity  medium
    "positive-claim name token(s) ['within'] but the conclusion head is negative:
     `¬ ∃ g : ℕ → ℕ, Computable g ∧ ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) + k`"

Summary: `16 (0 high / 8 medium / 8 info)` becomes `18 (0 high / 10 medium / 8 info)`.
Cause: the lint's `NEGATORS` set (`not`, `inconsistent`, `excludes`, `excluded`, `outside`, `disjoint`) does not include `no`.
The names read correctly in English. The tree already carries one finding of the same kind, `no_eigenvalue_labelling_matches_countEigsBelow`.
Neither finding feeds trust-factor, which only penalises NUMERIC-INTERVAL.
Fix options, each tested against the lint:
- Leave as is. The lint is advisory and the finding is of a kind the tree already carries.
- Rename `no_computable_finder_within_*` to `no_computable_finder_up_to_*`. That clears both (lint reads 16 / 8 medium).
  There are 18 occurrences on 15 lines of the file (lines 10, 52, 53, 197, 241, 516, 529, 530, 534, 1449, 1455, 1543, 1544, 1630, 1631).
  They cover the dashboard `desc`, header prose, the two declarations, a docstring, three proof references and four assert lines.
  A whole-file `sed 's/no_computable_finder_within_/no_computable_finder_up_to_/g'` covers them all.
  The name also appears in META evidence files (verdicts, probes, review outputs). Those are historical and stay as they are.
- `not_exists_computable_finder_within_*` also clears both.

## Informational (no action)

- kernel-trust-gate: module tier `compiler-trusted-transitive`, because it imports `KolmogorovComplexity` and through it `ItFromBit`, which reaches `native_decide` sites.
  The detector's own methodology calls this an over-approximation ("never 'does depend'").
  Every one of the 87 theorems has an `assert_pure_kernel` line, so per declaration `Lean.ofReduceBool` is excluded at compile time.
  The corpus line moves from `85.3% kernel-pure / 13.4% transitive` to `85.0% / 13.7%`; this module and ShortGapDetector make up the change.
- noncomputable-audit: `Kc` (line 281) and `codeInterp` (line 1316) are classified `info`, transitive, Layer 2.
  `Kc` is noncomputable on purpose: the module proves that it is not computable.
- PLG / narrative: the PLAIN block parses (confidence 74, svg, breaks). The NARRATIVE status claim passes `narrative-audit --gate`, with no overclaim.
- module-header: CONFORMING.
- dashboard-yaml-lint: valid. `blockedBy: kolmogorov_complexity` resolves. The id `kolmogorov_uncomputable` is unique.
- Per-module `#lint in PhysProof.KolmogorovUncomputable` with `PhysProof.Linter` imported: "Found 0 errors in 100 declarations ... with 19 linters". This approximates the deferred `lint`.
- Standalone compile: exit 0, zero errors, zero warnings.
