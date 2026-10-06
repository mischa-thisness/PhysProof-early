# s919 repair: margolus-levitin, follow-ups for the orchestrator

Approved repair: `piHbarHalfJouleSeconds = 1.6566e-34` exceeded `h/4 = 1.6565175375e-34`, so
under its documented reading the axiom failed at the saturating two-level gate. The fix lowers
the constant so it no longer exceeds `h/4`.

**Choice made.** I used the second option the task allowed: the constant is now exactly `h / 4`,
`(16565175375 / 10000000000) * (10 : ℝ) ^ (-34 : ℤ)`. Since `π ℏ / 2 = h / 4` identically and the
SI value of `h` is exact, this is the Margolus-Levitin floor itself, with no rounding. The axiom
is now tight: the saturating gate meets it with equality. Two theorems fix the value in place:
`piHbarHalfJouleSeconds_eq_planck_div_four` (`=`) and the rounding guard
`piHbarHalfJouleSeconds_le_planck_div_four` (`≤`). Each is proved by `norm_num` on its own.

**Where the guards live, and why.** They live in
`PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean`, not in
`Axioms/MathLibDebt.lean`. When I put them beside the constant, the build broke because of a
Lean v4.30.0-rc1 bug in its axiom-collection cache (item 6 below):
`assert_uses_axiom_matching` at `Validation/QuantumSpeedLimitDatumTest.lean:152` failed. The
MathLibDebt edits are now limited to three places: the predicate docstring, the constant block
and the axiom docstring. They add no declarations.

Patch: `META/s919-scope/repair/margolus-levitin/margolus-levitin.patch`. This covers 3 files,
with 106 lines added and 22 removed. `git apply --check -v` from the repo root at HEAD
`aef777dde` returns rc=0, and the files on disk match HEAD for all four targets.
`PhysProof/Wheeler/Thermodynamics.lean` needs no change. It compiles unchanged against the
patched oleans.

## 1. Root pins to add to PhysProof.lean

```
assert_no_sorry PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
assert_pure_kernel PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
assert_no_sorry PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
assert_pure_kernel PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
```

No axiom was retired, so there is no `assert_axiom_retired` line. The existing pins stay as they
are: the `assert_not_axiom` on the tripwire in MathLibDebt and the positive
`assert_uses_axiom_matching` pins in the Datum test. All of them pass against the patched oleans.

## 2. MathLibDebt.lean ledger edits (not applied; outside the permitted lines)

- `PhysProof/Axioms/MathLibDebt.lean:682`. Line numbers are unchanged by the patch, since every
  patch hunk is below line 1746. This is the `mathlibDebtItems` entry for
  `margolus_levitin_action_lower_bound_axiom`. Insert after
  `      --   ultimate-laptop ceiling.`:
  ```
        -- s919: the threshold `piHbarHalfJouleSeconds` was rounded UP (1.6566e-34 >
        --   h/4 = 1.6565175375e-34 J·s), so under the predicate's documented reading the
        --   axiom failed at the saturating two-level gate (ML 1998 §3). It is now exactly
        --   h/4; guards `InformationThermodynamics.piHbarHalfJouleSeconds_{eq,le}_planck_div_four`.
  ```
- Tripwire docstring, at patched-file line 1908 (pristine line 1869). Replace
  `` `10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴`, which `norm_num` refutes. Any pair whose product ``
  with
  `` `10⁻⁴⁰ ≥ 1.6565175375 × 10⁻³⁴`, which `norm_num` refutes. Any pair whose product ``.
  The proof still compiles with the new value; I checked this.
- Structure docstring, at patched line 1797 (pristine line 1785). It is a historical s801
  record and was accurate at the time. Optionally replace
  `` `E = τ = 10⁻²⁰` gives `10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴`, refuted by `norm_num`: ``
  with
  `` `E = τ = 10⁻²⁰` gave `10⁻⁴⁰ ≥ 1.6566 × 10⁻³⁴` (the constant until s919), refuted by `norm_num`: ``.
- Edits to MathLibDebt that change comments or docstrings only are safe. Do NOT add or remove
  declarations in MathLibDebt as part of integrating this repair without re-running the Datum
  test build (see item 6).

## 3. .refuted-axioms.json

No entry. Lean has not refuted the axiom. Its predicate is opaque, so the pair has models: the
threshold reading and the `False` reading. The defect was that the axiom was false under its
intended reading, and the repair removes that defect.

## 4. Stale prose outside the patched files

- `Papers/modules/PhysProof_Foundations_InformationThermodynamics_MargolusLevitin.html:106`:
  `≈ 1.6566 × 10^{-34}` should read `= h/4 = 1.6565175375 × 10^{-34}`.
- Same file, `:162`: "a product of the rational truncations of π/2 and of ℏ" plus
  `≈ 1.6566×10^{-34}`. Replace with: exactly `h/4` with the SI-exact `h`.
- Same file, `:173`: `1.6566×10^{-34}`, `16566/10000 > 1` and `1.0545×10^{-34}`. These should
  become `1.6565175375×10^{-34}`, `16565175375/10^{10} > 1` and `ℏ ≈ 1.054571817×10^{-34}`.
- `.papers-db:1595` holds the same three passages (dot-file; regenerate or edit it alongside the
  module page).
- `.empirical-slack-report.json:2546,2560,18428,18442` (dot-file): these rows for
  `(Set.Ici piHbarHalfJouleSeconds)` give Datum-test lines 110 and 130. After the patch those
  lines are 115 and 135. Regenerate the file.
- `.signature-registry` (dot-file) needs two new rows, for
  `MargolusLevitin.lean::piHbarHalfJouleSeconds_eq_planck_div_four` and `..._le_...`. The `def`
  signature text itself is unchanged.
- Possible inaccuracy (not part of the approved repair, so left unedited): the retirement-plan
  sketch at `MathLibDebt.lean:670-675` (ledger) and `:1884-1889` (patched axiom docstring), and
  in `MargolusLevitin.lean:78-81`, describes ML 1998 §2 as "Cauchy-Schwarz on d/dt⟨ψ(0)|ψ(t)⟩ +
  |⟨ψ(0)|ψ(t)⟩| ≥ cos(πEt/(2ℏ))". As I recall it, the ML paper's argument is instead
  `cos x ≥ 1 − (2/π)(x + sin x)`, which gives `Re S(t) ≥ 1 − 2Et/(πℏ) + (2/π) Im S(t)`. I did not
  check this against the paper here. The owner should verify before anyone prices the retirement.
- The scout probe `META/s919-scope/axiom-sweep/analysis-debt/MargolusLevitinModels.lean` was
  written against the old value. After landing, `piHbarHalfSI_lt_constant` and its dependents
  fail as expected, by design; I measured this in `evidence/MargolusLevitinModels.scout-vs-patched.out`.
  Its NOTES.md entry describes the defect as it stood before this repair.

## 5. Measured `#print axioms` closures, before and after

- **Before:** `before-closures.lean` compiled against HEAD's built oleans.
- **After:** the same file compiled through `overlay-compile.sh` against oleans built from the
  patched MathLibDebt, MargolusLevitin and Datum test, plus the unchanged Wheeler module.
- **Result:** identical axiom sets for all 13 declarations. The diff contains only the
  `#print piHbarHalfJouleSeconds` value line.

| declaration | closure (before = after) |
|---|---|
| `Axioms.piHbarHalfJouleSeconds` | kernel 3 |
| `Axioms.margolus_levitin_bare_positivity_yields_false` | kernel 3 |
| `Axioms.margolus_levitin_action_lower_bound_axiom` | kernel 3 + ArisesFrom + ML axiom |
| `InformationThermodynamics.margolus_levitin_action_lower_bound` | kernel 3 + ArisesFrom + ML axiom |
| `…piHbarHalfJouleSeconds_pos` | kernel 3 |
| `…orthogonalizingEvolution_action_pos` | kernel 3 + ArisesFrom |
| `…orthogonalizingEvolution_action_pos_threshold` | kernel 3 + ArisesFrom + ML axiom |
| `…margolus_levitin_threshold_above_one` | kernel 3 |
| `…lloyd_ceiling_from_margolus_levitin_rational` | kernel 3 |
| `ml_axiom_predicts_action_datum_in_Ici` | kernel 3 + ArisesFrom + ML axiom |
| `ml_falsified_by_sub_threshold_datum` | kernel 3 + ArisesFrom + ML axiom |
| `Wheeler.wheeler_finite_energy_bounds_orthogonalization_time` | kernel 3 + ArisesFrom + ML axiom |
| `Wheeler.wheeler_orthogonalization_time_pos` | kernel 3 + ArisesFrom |
| NEW `…piHbarHalfJouleSeconds_eq_planck_div_four` | kernel 3 |
| NEW `…piHbarHalfJouleSeconds_le_planck_div_four` | kernel 3 |

"Kernel 3" means propext, Classical.choice and Quot.sound.

Lean also checked what the repair does semantically, in `evidence/`, kernel 3 only:

- **Before the repair** (`PreRepairModels.real.out`), Lean proves
  `¬ ∀ P, TrueML P → MLFor P`. In words: a reading whose pairs obey the true `h/4` floor was NOT
  a model of the axiom.
- **After the repair** (`PostRepairModels.patched.out`), Lean proves
  `true_ml_gives_axiom : ∀ P, TrueML P → MLFor P` and
  `saturating_gate_in_a_joint_model : ∃ P, MLFor P ∧ P 1 (h/4)`. The pre-repair theorem no longer
  compiles (`PreRepairModels.patched.out`, error, as expected).

## 6. Lean v4.30.0-rc1 axiom-cache bug that `#print axioms` relies on (HIGH; owner decision)

**The bug.** `Lean/Util/CollectAxioms.lean` (`exportedAxiomsExt`) precomputes each module's axiom
closures at export time, sharing one memo table across all declarations. It marks a declaration
still being visited with an empty `#[]` placeholder. If a constructor is visited before its
inductive type, the inductive is cached while the constructor is still that empty placeholder.
The inductive's exported entry then loses every axiom that enters only through the
constructor's type. Which order happens depends on the hash-map order of the module's constants,
so adding unrelated declarations can flip it.

**Measured** (`evidence/ExportedAxiomsAudit.*.out` compares the cached closure with a fresh
traversal of every MathLibDebt constant):

| MathLibDebt build | mismatching constants |
|---|---|
| HEAD | 0 |
| this patch | 0 |
| guards placed inside MathLibDebt (`evidence/MathLibDebt.variant-guards-inside.lean`) | 7 |

In the third build, `OrthogonalizingEvolution`, its projections and the ML axiom itself lost
`ArisesFromOrthogonalizingEvolution`. The positive pin `QuantumSpeedLimitDatumTest.lean:152`
failed, and `orthogonalizingEvolution_action_pos` printed as kernel 3 only.

**Risk.** `assert_pure_kernel` and `assert_not_axiom` (`PhysProof/Util/*.lean`, which call
`collectAxioms`) can PASS when they should fail if a project axiom reaches a declaration only
through such an inductive.

**Library census at HEAD** (`evidence/InductiveCacheCensus.real.out`, `import PhysProof`, 528
inductives): 4 defective entries. In all four, the missing axioms are only the kernel 3, so no
project axiom is hidden today. The four are `TightBindingHamiltonian`, `Pregeometry.Spinfoam`,
`LCQFT.LorentzianGlobHypSpacetime` and `TestablePrediction`.

**Integration hazard.** If the orchestrator merges other s919 repairs into MathLibDebt.lean and
they add or remove declarations, re-run the Datum test build. If
`assert_uses_axiom_matching … ArisesFromOrthogonalizingEvolution` fails, this bug is the cause,
not a regression from this patch.

**Possible fixes:**
- make the project assert commands walk imported bodies with a fresh, uncached traversal;
- run `InductiveCacheCensus.lean` as a gate;
- report the bug upstream. I did not check whether it is already fixed upstream.

## 7. Bound-widening gate (scripts/check-bound-widening.py)

**Gate result.** I ran the gate in a `git clone --shared --no-checkout` scratch clone at
`aef777dde`, with the patch applied using `git apply --cached`, using the default HEAD-vs-index
mode. Output: "examined 1 validation file(s), compared 0 changed bound(s) — no bound widenings
✓", rc=0. The full output is in `evidence/bound-widening-gate.out`.

**Semantic widening the gate cannot see.** `ml_axiom_predicts_action_datum_in_Ici` concludes
`consistentWith (Set.Ici piHbarHalfJouleSeconds)`. Lowering the constant moves that set's
endpoint down by `8.24625e-39` J·s (relative `4.98e-5`), which makes the prediction weaker. In
`ml_falsified_by_sub_threshold_datum`, the hypothesis `¬ consistentWith (Ici c)` now fires on
fewer data. The gate is blind to this for two reasons:

- `BOUND_RE` only matches `Set.Icc`.
- The endpoint is a symbol defined outside `Validation/`, and its text did not change.

This is the approved correction: the old floor sat above the physical floor. No `Set.Icc` bound
anywhere uses the constant.

Suggested follow-up (low priority): teach the gate about `Set.Ici`/`Set.Iic`, and about endpoints
that are symbols defined outside the changed file.

## 8. How it was compiled

- Pristine copies, the patched MathLibDebt and the before-closures probe were compiled with
  `axiom-sweep/probe.sh`, through `compile.sh`, which adds the lakefile `leanOptions`.
- `probe.sh` cannot see a patched upstream olean, so the consumer copies were compiled with
  `overlay-compile.sh`. It uses the same semaphore slots and the same lean4checker wait. The
  patched modules are compiled with `lean --root -o` into a `cp -as` mirror of `.lake/build` in
  the session scratchpad (the s917 staged-olean recipe), and that mirror is put first on
  `LEAN_PATH`.
- `rebuild-all.sh` reproduces everything except the variant overlay. Its source is
  `evidence/MathLibDebt.variant-guards-inside.lean`.

**Errors and warnings, pristine vs patched:** MathLibDebt 0/8 vs 0/8, identical warnings (all
long-line warnings at header lines 8-139, which the patch does not touch). MargolusLevitin 0/0
vs 0/0. Datum test 0/0 vs 0/0. Wheeler 0/0 against the patched oleans.
