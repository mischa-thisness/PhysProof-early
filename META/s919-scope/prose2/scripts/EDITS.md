# s919 prose2, cluster SCRIPTS: edit log

File touched: `scripts/axiom-stratification.py` only. I changed comments and one
docstring. No code, pattern tuple or `reason` string changed. The s919
degenerate-label diff that was already in the working tree (`load_degenerate_statement_items`,
`DEGENERATE_STATEMENT_NAMES`, the `degenerate_statement` field and stats) was
left alone.

## Evidence used

- `META/s919-scope/landing/eigen/FOLLOWUPS.md`: `hermitian_eigenvalues₀_continuous`
  went from axiom to theorem, with the same name and statement. The live tree agrees:
  `theorem hermitian_eigenvalues₀_continuous` is at NeuralGapDetection.lean:468.
- `META/s919-scope/landing/ssa/FOLLOWUPS.md`: `strongSubadditivity_axiom` went from
  axiom to theorem. The live tree agrees: `theorem strongSubadditivity_axiom` is at
  DensityOperator.lean:1298, and `find_all_axioms()` finds no axiom whose name contains
  `strongSubadditivity`.
- Replacement example, checked live:
  - `private axiom spectralPVM_exists_axiom` is at Analysis/SpectralTheory/PVMBridge.lean:565.
  - It is listed in `mathlibDebtItems` (MathLibDebt.lean:1111).
  - It is NOT in `degenerateStatementItems`.
- `transferMatrix_spectral_square_root_exists` is still `axiom` at
  Physics/QFT/Constructive/TransferMatrix.lean:582 and is still in `mathlibDebtItems`. It is
  also in `degenerateStatementItems`, but that set is a label, not a level, so it is still L2.
- The Cubitt-Perez-Wolf trio are `axiom`s at Targets/SpectralGapUndecidability.lean:737, 760
  and 840. No file named `SpectralGapHaltingReduction.lean` exists in the tree, and
  `git log --all` shows that name was never tracked.

## Edits (line numbers are in the edited file)

1. **:69-70** comment above `_IDENT_SHAPE_RE`. The comment keeps the history that the
   ASCII-only filter discarded `hermitian_eigenvalues₀_continuous`. I appended "(a debt
   axiom then; proved as a theorem, same name and statement, in s919)".
2. **:138-145** `load_mathlib_debt_items` docstring. The present-tense example is now
   `spectralPVM_exists_axiom` in `Analysis/SpectralTheory/PVMBridge.lean`. The old example
   is kept with a date: it was the example until s919, when it was proved. I chose this
   example over the suggested `transferMatrix_spectral_square_root_exists` because it is a
   live debt axiom declared next to its consumer and carries no s919 degenerate label. That
   makes it the plainest instance of the convention.
   **[Round 2 correction]** This rationale was wrong and the example was replaced.
   `spectralPVM_exists_axiom` is not a plain instance. Its own docstring
   (PVMBridge.lean:499-528) says it is "not provable in ZFC", "false under CH" and
   "superseded, not discharged". The s919 sweep (axiom-sweep/DIGEST.md:880) gives
   UNDETERMINED and assesses it ZFC-false. See Round 2 below.
3. **:416-426** comment on the `name in MATHLIB_DEBT_NAMES` rule in `classify_axiom`:
   - "(current) 12 axioms" became "12 of them when session 333 added the rule". The
     present-day count is not stated: it moves with the uncommitted s919 tree.
   - The example list is now `spectralPVM_exists_axiom` in `PVMBridge.lean` and
     `transferMatrix_spectral_square_root_exists` in `TransferMatrix.lean`.
   - The Cubitt-Perez-Wolf trio's file was corrected from the nonexistent
     `SpectralGapHaltingReduction.lean` to `Targets/SpectralGapUndecidability.lean`.
   - A dated line records that `hermitian_eigenvalues₀_continuous` was the first example
     until s919.
4. **:487-489** a comment above the `('strongSubadditivity', ...)` entry in
   `well_known_patterns`: "retired s919 (theorem)". The pattern now matches no live axiom.
   It is kept so that a future axiom reusing the name is classified as before. The tuple
   itself is unchanged.

## Verification

- `python3 -c "import ast,sys; ast.parse(open('scripts/axiom-stratification.py').read())"`
  passes.
- `python3 scripts/axiom-stratification.py --help` exits 0 and prints the usual usage line.
- No behaviour change, checked two ways:
  - I rebuilt the pre-edit text in scratch. Its AST, with docstrings blanked, is identical
    to the edited file's AST. Comments are not part of the AST.
  - An import-only in-memory run (`find_all_axioms` + `classify_axiom`, no `main()`) gives
    by_level {2: 45, 3: 19, 4: 68, 5: 1} over 133 axioms. 9 degenerate labels are live and
    `unmatched` is []. These numbers reflect the in-flight s919 tree; they are not a census.
- `.axiom-stratification.json` was not written: its mtime is unchanged.

## Left alone on purpose

- **Reason strings.** The reason strings for live degenerate-labelled axioms
  (`compact_simple_classification`, `OSHamiltonian`, `typeCheck`, the GUT `inclSU5_Spin10`
  and `inclPS_Spin10`) are output, so changing them is a behaviour change. The
  degenerate-relabel FOLLOWUPS §3 also left them alone deliberately.
- **Other patterns that match no live axiom.** These are pre-s919 and outside this
  brief: `computation_is_physical`, `physics_is_computable`, `adjointFieldMap_exists`,
  `hermiteFunction`, and the `horizontalLift_ode_existence` / `_uniqueness` name rule.
  I did not check when each one retired.
- **The `pathVelocity_coords_property` note at about :470-478.** It says the axiom "now
  classifies L2", but HorizontalLiftGap.lean:147 describes `pathVelocity_coords_property`
  as proved. The note also points at "line 240" for a rule that is now at about :390 and
  :420. This is pre-s919 staleness. The s919 evidence does not cover it, so dating it
  would mean claiming more than the evidence shows.
- **Header line 9**, "Mathlib Debt: Known math, principled gap-fill (MathLibDebt.lean)".
  It is still accurate. `riemann_hypothesis_axiom` moved to `frontierResearchItems` (L4)
  in s919, so the L2 definition no longer has to cover RH.
  **[Round 2 correction]** "Still accurate" claimed more than was checked. The accurate
  claim is narrower: the RH move to `frontierResearchItems` (L4) did not make the line
  inaccurate. L2 still holds members that are not known math. See Round 2, "Left alone".

---

# Round 2: adversarial-review fixes

The reviewer raised four findings. All four hold up against the tree and the s919 evidence,
and all four are fixed. As before, only comments, a docstring and this log changed.

## Evidence checked (round 2)

- **`spectralPVM_exists_axiom`, the round-1 example, is not a plain example.**
  - Its docstring at PVMBridge.lean:499-528 says it is "not provable in ZFC" and "false
    under CH". It also says the axiom is "superseded, not discharged" and "headed for
    deprecated-with-zero-consumers".
  - The sweep (axiom-sweep/DIGEST.md:880, EXTRA item 5) gives UNDETERMINED and calls it
    "ZFC-false, not independent".
  - Finding 1 holds.
- **`transferMatrix_spectral_square_root_exists` carries a finding.**
  - The sweep gives DEGENERATE_TRUE (DIGEST.md:103).
  - It is listed at DegenerateStatements.lean:75.
  - Finding 2 holds.
- **The Cubitt-Perez-Wolf trio also carries a finding.** The reviewer did not flag it, but
  the same reasoning applies.
  - `cubitt_perez_wolf_encoding_halting` is UNDETERMINED in the sweep (DIGEST.md:1045).
  - It asserts the mirror image of CPW Theorem 1. The in-file note dates this to s803
    (SpectralGapUndecidability.lean:772 ff.).
  - `prop-2026-08-09-001` ("Flip the CPW halting axiom ...") has status `expired` in
    `.proposals.json`.
  - The other two members are CONSISTENT_BY_CONSTRUCTION (DIGEST.md:1029, 1037).
- **Replacement example `son_simple_axiom` (with sibling `psu_simple_axiom`).**
  - Both are `private axiom` declarations, at SOConnectivity.lean:3164 and :2776.
  - Each is discharged by a `private lemma` a few lines below it: `son_simple` at :3179
    and `psu_simple` at :2794. Both are true instances of "declared adjacent to its
    consumer".
  - Both are listed in `mathlibDebtItems` (MathLibDebt.lean:1155-1156).
  - Neither is in `degenerateStatementItems` or `.refuted-axioms.json`.
  - The sweep verdict for both is CONSISTENT_GENUINE (DIGEST.md:292, 300; lie-gut/NOTES.md:88-89).
  - The s919 working-tree diff of SOConnectivity.lean touches neither name.
  - I did not take the reviewer's first candidate, `minlos_extension_axiom`. It is live,
    clean and CONSISTENT_GENUINE, but nothing consumes it: in-tree, the only references
    are its declaration, a `#check` and a prose mention in Util/AxiomCarriers.lean:604.
    It would therefore illustrate "declared adjacent to its consumer" poorly.
- **Finding 3, the duplicate check.**
  - `if name in MATHLIB_DEBT_NAMES: return 2, ...` appears twice in `classify_axiom`. The
    first copy sits before the L5 placeholder rule; its comment dates it to Session 342.
    The second is the rule the rewritten comment annotates.
  - Nothing between them changes `name` or the set, so the second copy cannot fire for any
    name. Finding 3 holds.
- **Import-only classification.** I ran `importlib`, then `find_all_axioms` +
  `classify_axiom`, from a scratch script, without `main()`.
  - `son_simple_axiom`, `psu_simple_axiom`, `minlos_extension_axiom`,
    `spectralPVM_exists_axiom`, the CPW trio and `transferMatrix_spectral_square_root_exists`
    are all L2.
  - The degenerate-labelled L2 members are exactly `typeCheck_sound`,
    `wightman_forward_tube_analyticity_axiom` and `transferMatrix_spectral_square_root_exists`.
  - The other six degenerate-labelled axioms are L3.
  - by_level is {2: 45, 3: 19, 4: 68, 5: 1} over 133 axioms, unchanged from round 1. These
    numbers come from the in-flight s919 tree; they are not a census.
  - `.axiom-stratification.json` mtime is unchanged (1791325462 before and after).

## Edits (round 2; line numbers are in the edited file)

1. **:140-143** (`load_mathlib_debt_items` docstring). The present-tense example is now "the
   private `son_simple_axiom` lives in `Algebra/LieGroup/SOConnectivity.lean`, just above the
   lemma `son_simple` that discharges against it". The dated line about
   `hermitian_eigenvalues₀_continuous` (until s919) is unchanged.
2. **:423-435** (comment on the second `name in MATHLIB_DEBT_NAMES` rule in `classify_axiom`).
   - "This catches" is now "It was written for". The rule no longer catches anything; see
     edit 3.
   - The clean example is now `son_simple_axiom` / `psu_simple_axiom` in
     `Algebra/LieGroup/SOConnectivity.lean`.
   - `spectralPVM_exists_axiom` is removed from the examples.
   - The two older examples are kept, with dated caveats:
     - `transferMatrix_spectral_square_root_exists`: "(s919: labelled degenerate, provable
       as typed; the label moves no level)".
     - The CPW trio: `_halting` "asserts the mirror image of CPW Theorem 1 (in-file note,
       s803; prop-2026-08-09-001 expired unapplied; s919 sweep: UNDETERMINED)".
3. **:440-442** (same comment block). Added: "Since s342 the identical check above the L5
   placeholder rule fires first, so this line is a backstop that no listed name reaches; the
   classification described here now happens there." No code change.
4. **This log.** The round-1 rationale (edit 2) and the round-1 "Header line 9 ... still
   accurate" note are each marked **[Round 2 correction]** in place. The original wording
   is kept, so the log still shows what was claimed.

## Verification (round 2)

- `python3 -c "import ast,sys; ast.parse(open('scripts/axiom-stratification.py').read())"`
  passes.
- `python3 scripts/axiom-stratification.py --help` exits 0 and prints the usual usage line.
- To check for a behaviour change, I rebuilt the pre-round-2 text in scratch by reversing
  the two round-2 edits.
  - With docstrings blanked, its AST is identical to the edited file's AST.
  - A textual `diff` shows only the docstring lines and `#` comment lines.
- `.axiom-stratification.json` was not written.

## Left alone on purpose (round 2)

- **L2 members that are not "known math".** I did not reword header line 9, "Mathlib Debt:
  Known math, principled gap-fill (MathLibDebt.lean)", and I did not move any of these
  members. Changing the levels is an owner decision, and reclassifying is outside this
  comment-only brief.
  - `spectralPVM_exists_axiom`. Pre-s919: its own docstring says "not provable in ZFC".
    s919 sweep: UNDETERMINED, assessed ZFC-false, and the retirement advice is to delete it.
  - `typeCheck_sound`, `wightman_forward_tube_analyticity_axiom` and
    `transferMatrix_spectral_square_root_exists`. s919 labelled them degenerate (provable
    as typed); the label moves no level.
  - `cubitt_perez_wolf_encoding_halting`. Pre-s919: the orientation is inverted relative to
    the cited theorem, and `prop-2026-08-09-001` expired. s919 sweep: UNDETERMINED.
- **The dead second `MATHLIB_DEBT_NAMES` check.** I only documented it. The brief allows no
  behaviour change, and removing it would be a code change. It is behaviourally inert, so
  removing it is a safe cleanup whenever code edits are in scope.
- **The register location.** The brief places `degenerateStatementItems` in MathLibDebt.lean.
  The live tree has it in `PhysProof/Axioms/DegenerateStatements.lean:59`: the file is new
  and untracked, and PhysProof.lean:480 imports it. MathLibDebt.lean only refers to it in
  comments, at :313, :397 and :1057. The `load_degenerate_statement_items` docstring, part
  of the s919 label diff, matches the tree. I left it as written.
