# s919 prose pass: cluster `fock`

Owned files: `PhysProof/Util/AxiomCarriers.lean`, `PhysProof/Physics/QFT/FreeField/FockSpace.lean`.
Comment and docstring text only. No declaration, signature, proof, import, attribute or guard
line was touched. Append-per-edit log.

Evidence consulted before editing:
- `fermionDualMapExt` quartet retired s919: `META/s919-scope/landing/fock/FOLLOWUPS.md` (patched
  copy, `#print axioms` = kernel three for all four).
- Bisection axioms `bisectLimit_is_eigenvalue_axiom` / `bisectNth_converges_to_ith_axiom`:
  `FiniteDimSpectral.lean:762` "Both bisection axioms were KERNEL-REFUTED and deleted (session
  903)"; no `axiom bisect*` declaration remains (grep).
- `integralBounded_indicatorBdd_tendsto_axiom`: `PVMIntegrationAxiomAudit.lean:150-155` "DELETED
  s905"; no declaration remains (grep shows only comments and string pins).
- Still-live private axioms (grep `private axiom` under `PhysProof/`). CORRECTED in the review
  round below; the first version of this line listed only `freeScalarField_*` (with a wrong
  1311 end) and `spectralPVM_exists_axiom`, which misreported the grep. Full result, working
  tree 2026-10-06: 15 `freeScalarField_*` declarations at `ScalarField.lean` 791-1168
  (1311 is inside a docstring code block of the s904 REFUTATION note, not a declaration);
  `spectralPVM_exists_axiom` (`PVMBridge.lean:565`); and nine more:
  `su_n_simply_connected_axiom` (MatrixLieGroup.lean:1245), `cameron_martin_withDensity_axiom`
  (GaussianMeasure.lean:823), `psu_simple_axiom` (SOConnectivity.lean:2776), `son_simple_axiom`
  (SOConnectivity.lean:3164), `gaugeElement_inv_continuous_axiom` (GaugeTransformation.lean:227,
  kernel-refuted s919, still declared at time of grep), `gribov_no_global_gauge_axiom`
  (GaugeTransformation.lean:696), `transferMatrix_contraction_axiom`
  (MassGapFromLattice.lean:1030), `finite_lattice_gap_decidable_axiom`
  (SpectralGapUndecidability.lean:1208), `baez_huerta_commutative_axiom` (Spin10Model.lean:268).
  `CauchyInterlacing.lean:51` matches the grep but is docstring prose.
- `exterior_gramDet_quadForm_definite`: `PhysProof/Axioms/MathLibDebt.lean:1608` is a `theorem`.
  Its docstring (MathLibDebt.lean:1586-1588) says "session 253, proved from
  `antiExtLift_injective` - previously a standalone axiom in session 233". `antiExtLift_injective`
  (1553) and its helper `elemMap_injective` (1492-1544) became theorems in session 333.
  FOLLOWUPS said "theorem since s333"; the precise history is theorem since s253, resting on a
  helper axiom until s333. The new prose states that.

## Edit 1: `PhysProof/Util/AxiomCarriers.lean` lines 306-314 (docstring of `sweepCarriersMatching`)

- Old gist: "in this project that is most of the interesting ones: both bisection axioms in
  `FiniteDimSpectral.lean`, the whole `fermionDualMapExt` cluster in `FockSpace.lean`, every
  `freeScalarField_*` axiom, and `integralBounded_indicatorBdd_tendsto_axiom`" (present tense).
- New gist: "when this form was added (session 803) that was most of the interesting ones",
  each example annotated: bisection pair "(kernel-refuted and deleted s903)",
  `fermionDualMapExt` cluster "(retired s919: constructed as a def, the other three proved)",
  `integralBounded_...` "(deleted s905)". Two sentences added: of that list only
  `freeScalarField_*` axioms are still declared, and `spectralPVM_exists_axiom` (`PVMBridge.lean`)
  is another live private axiom that only this form can address from outside its module.
- Why: FOLLOWUPS section 3 flagged the `fermionDualMapExt` example. The same sentence's
  bisection and `integralBounded` examples were also stale (deleted s903 / s905, see evidence
  above), so the whole sentence was dated instead of fixing one clause of three. Line 303 of the
  original blame dates the text to commit 1dc051c05 "s803: private axioms are addressable now".

## Edit 2: `PhysProof/Util/AxiomCarriers.lean` lines 475-482 (docstring of `#axiom_carriers_matching`)

- Old gist: "That excludes most of this project's interesting debt: both bisection axioms ...,
  the `fermionDualMapExt` cluster, every `freeScalarField_*` axiom, and
  `integralBounded_indicatorBdd_tendsto_axiom`" (present tense).
- New gist: "When this form was added (session 803) that excluded ..." with "(deleted s903)",
  "(retired s919)", "(deleted s905)" annotations, plus "It still excludes the
  `freeScalarField_*` axioms that remain and `spectralPVM_exists_axiom`."
- Why: same as Edit 1 (FOLLOWUPS section 3, second occurrence).

## Edit 3: `PhysProof/Physics/QFT/FreeField/FockSpace.lean` lines 2294-2299 (docstring of `fermion_definite`)

- Old gist: "Combines ... with the Mathlib debt axiom `exterior_gramDet_quadForm_definite`".
- New gist: "Combines ... with `exterior_gramDet_quadForm_definite`: ... That fact was a
  Mathlib-debt axiom when this lemma was written (session 233); it has been a theorem in
  `PhysProof/Axioms/MathLibDebt.lean` since session 253, resting on a helper axiom
  (`antiExtLift_injective`) until that was proved in session 333."
- Why: FOLLOWUPS section 3 tail (pristine line ~2189). The declaration is a `theorem`
  (MathLibDebt.lean:1608); dates from its own docstring and from `antiExtLift_injective` /
  `elemMap_injective` docstrings (MathLibDebt.lean:1492-1560).

## Edit 4: `PhysProof/Physics/QFT/FreeField/FockSpace.lean` lines 2358-2360 (docstring of `fermionSectorCore`)

- Old gist: "`definite` PROVED (session 233) via `fermion_definite` + Mathlib debt axiom
  `exterior_gramDet_quadForm_definite`."
- New gist: "... + `exterior_gramDet_quadForm_definite` (a Mathlib-debt axiom in session 233; a
  theorem since session 253, free of its last helper axiom since session 333)."
- Why: FOLLOWUPS section 3 tail (pristine line ~2249). The landing's s919 sentence two lines
  above (`fermionDualMapExt` constructed) was left untouched.

## Edit 5: `PhysProof/Physics/QFT/FreeField/FockSpace.lean` lines 2388-2389 (field comment in `fermionSectorCore`)

- Old gist: "-- Mathlib debt axiom `exterior_gramDet_quadForm_definite`."
- New gist: "-- `exterior_gramDet_quadForm_definite` (a Mathlib-debt axiom then, a theorem since s253)."
  (98 chars)
- Why: FOLLOWUPS section 3 tail (pristine line ~2278).

## Deliberately left

- `FockSpace.lean:2317` "-- Unfold fermionGramDet into Matrix.det form (matching the axiom
  statement)." and `:2347` "-- Step 5: Apply the axiom with alpha = S." Both inline proof comments
  inside `fermion_definite` still call `exterior_gramDet_quadForm_definite` "the axiom". They are
  stale in the same way, but the task fixed the FockSpace scope to the three "Mathlib debt axiom"
  lines and said to leave all other FockSpace text alone. Suggested wording if wanted:
  "(matching the theorem statement)" and "Apply `exterior_gramDet_quadForm_definite` with ...".
- `FockSpace.lean:1395, 1432, 1460` call `symMap_descent_injective` a "Mathlib debt axiom". It is
  a `theorem` at MathLibDebt.lean:1484 (retired s233 -> s333 per its docstring at 1466). Out of
  the task's scope; not edited.
- `AxiomCarriers.lean` `assert_axiom_retired` negcontrol2/3/4 paragraph: untouched, as instructed.
- No `lake build` was run, as instructed. Every edit is inside a `/-- ... -/` docstring or a `--`
  line comment.

## Review round (adversarial reviewer, 4 findings) - all accepted

Re-ran `grep -rn "private axiom" PhysProof/ --include='*.lean'`: the reviewer is right. There are
25 live `private axiom` declarations (15 `freeScalarField_*` + `spectralPVM_exists_axiom` + nine
others, listed in the corrected evidence line above). The earlier prose was built on a misread
grep. Sweep verdicts consulted for example choice (`META/s919-scope/axiom-sweep/DIGEST.md`):
`su_n_simply_connected_axiom` CONSISTENT_GENUINE, `spectralPVM_exists_axiom` UNDETERMINED (the
last Layer-1 item). `gribov_no_global_gauge_axiom` was NOT used as an example although the
reviewer suggested it: the sweep lists deletion as a retirement option (no consumers), so it is
the most likely of the set to vanish soon and make the prose stale again.

### Edit R1: `PhysProof/Util/AxiomCarriers.lean` 311-316 (`sweepCarriersMatching` docstring)
- Old gist: "Of that list only `freeScalarField_*` axioms are still declared (`ScalarField.lean`);
  `spectralPVM_exists_axiom` (`PVMBridge.lean`) is another live private axiom that only this
  form can address from outside its module."
- New gist: "... still declared (`ScalarField.lean`), but as of session 919 they are not the
  only live private axioms: about ten others remain, among them `spectralPVM_exists_axiom`
  (`PVMBridge.lean`) and `su_n_simply_connected_axiom` (`MatrixLieGroup.lean`), and only this
  form can address any of them from outside its module."
- Why: reviewer finding 3. Non-exhaustive, dated, count from the grep (10 non-freeScalarField).

### Edit R2: `PhysProof/Util/AxiomCarriers.lean` 478-481 (`#axiom_carriers_matching` docstring)
- Old gist: "It still excludes the `freeScalarField_*` axioms that remain and
  `spectralPVM_exists_axiom`." (read as a complete list; false)
- New gist: "It still excludes every private axiom that remains; as of session 919 those include
  the surviving `freeScalarField_*` axioms, `spectralPVM_exists_axiom` and
  `su_n_simply_connected_axiom`, among others." The following sentence ("This form matches by
  fully qualified name or by private-mangled dot-suffix ...") was reflowed only.
- Why: reviewer finding 1.

### Edit R3: this file, evidence line (finding 2)
- Replaced the wrong grep report with the full result and marked it CORRECTED (see above).

### Edit R4: `FockSpace.lean` 1395-1398 (`bosonSym_definite` docstring)
- Old gist: "with the Mathlib debt axiom `symMap_descent_injective`: `ker(symMap)` equals ..."
- New gist: "with `symMap_descent_injective`: ... That fact was a Mathlib-debt axiom when this
  lemma was written (session 233); since session 333 it is a theorem, and the proof below calls
  `PhysProof.symMap_descent_injective_addCon` directly."
- Why: reviewer finding 4. `MathLibDebt.lean:1484` is `theorem symMap_descent_injective`
  (docstring at 1466: "Retired Mathlib-debt axiom (session 233 -> session 333)"); the proof body
  at FockSpace 1426 is `exact PhysProof.symMap_descent_injective_addCon ...`, with the s333
  comment at 1423-1425.

### Edit R5: `FockSpace.lean` 1434 (`bosonSectorCore` docstring)
- Old: "`symMap_descent_injective` (Mathlib debt axiom)."
- New: "`symMap_descent_injective` (a Mathlib-debt axiom then, a theorem since s333)."
- Why: finding 4; mirrors the fermion wording at 2361.

### Edit R6: `FockSpace.lean` 1462 (field comment in `bosonSectorCore`)
- Old: "-- Mathlib debt axiom `symMap_descent_injective`."
- New: "-- `symMap_descent_injective` (a Mathlib-debt axiom then, a theorem since s333)."
- Why: finding 4.

### Edit R7: `FockSpace.lean` 2319 (inline proof comment in `fermion_definite`)
- Old: "(matching the axiom statement)"  New: "(matching the theorem statement)"
- Why: finding 4; `exterior_gramDet_quadForm_definite` is a theorem (MathLibDebt.lean:1608).

### Edit R8: `FockSpace.lean` 2349 (inline proof comment in `fermion_definite`)
- Old: "-- Step 5: Apply the axiom with alpha = S."
- New: "-- Step 5: Apply `exterior_gramDet_quadForm_definite` with alpha = S."
- Why: finding 4. These two lines move out of "Deliberately left" above.

### Still deliberately left
- `FockSpace.lean:1435-1436` "The `Nat.rec` structure ensures that specializing to `n = 0`
  eliminates axiom dependencies from the kernel proof term." A design rationale that stays true
  (now vacuously: there is no axiom dependency left to eliminate). Not false, so not edited.
- `FockSpace.lean:1423` "Session 333: retired the axiom `PhysProof.Axioms.symMap_descent_injective`"
  is accurate history.
- No `lake build` run. All edits are inside `/-- -/` docstrings or `--` comments; the edited
  widths are <= 100 chars (checked with awk).
