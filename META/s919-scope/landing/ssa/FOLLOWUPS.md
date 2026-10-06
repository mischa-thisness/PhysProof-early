# ssa landing: follow-ups for `strongSubadditivity_axiom` (session 919)

Target: `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean` (pristine line 1174).
Patch: `META/s919-scope/landing/ssa/ssa.patch`.
Patched copy: `DensityOperatorPatched.lean`. Pristine copy: `DensityOperatorPristine.lean`
(byte-identical to the tracked file, `cmp` clean, git status clean).

## 0. What the patch does and how it was checked

- `axiom strongSubadditivity_axiom` becomes `theorem strongSubadditivity_axiom`. The name,
  binders and statement text are unchanged. The proof is the verified scout proof
  (`META/s919-scope/axiom-sweep/qd-pregeo/SSABridge.lean`), moved in-tree. The helpers are
  public, in `PhysProof.QuantumDarwinism`, inside `section SSABridge` (patched lines 1126-1243)
  with `open scoped ComplexOrder`. That open is required: without it `toMState` fails to
  synthesize an instance (tested). The helpers are `toMatrix_onb_apply`, `toMState`,
  `toMState_m_apply`, `vonNeumannEntropy_eq_roots`, `Sᵥₙ_eq_roots`,
  `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_traceRight`, `toMState_traceLeft` and `toMState_BC`.
  Changes from the scout file:
  - the marginal lemmas use the file's section variables `H_A H_B` (the scout used `E F`);
  - the seven goal-changing `show`s are now `change`. Under the library's
    `linter.mathlibStandardSet` they each raised the "show should only indicate
    intermediate goal states" warning.
- The consumer `strongSubadditivity` keeps its body `strongSubadditivity_axiom t`. Only its
  docstring changed.
- In-file prose was updated: the PLAIN line and its `breaks` field, the `ρ_BC_eq` docstring,
  the inhabitation-guard docstring ("four theorems" became "the theorems", because the count
  changed), the `### Bridge` section docstring, the retired axiom's docstring (rewritten, with
  the 2026-08-06 statement-repair history kept), the `strongSubadditivity` docstring, the
  guard-section comment, and the `#check` list (6 lines added).
- Guards were added to the existing end-of-file guard section (inside `namespace PhysProof`):
  - `assert_no_sorry` on `strongSubadditivity_axiom`;
  - `assert_pure_kernel` on `strongSubadditivity_axiom`, `strongSubadditivity`,
    `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_traceRight`, `toMState_traceLeft` and `toMState_BC`.

Compile results, all via `probe.sh`:

| check | pristine | patched |
|---|---|---|
| default (`lake env lean`) | rc 0, 0 warnings | rc 0, 0 warnings |
| library leanOptions (`*Lint.lean`: autoImplicit and relaxedAutoImplicit false, `linter.mathlibStandardSet true`, `maxSynthPendingDepth 3`, `maxHeartbeats 500000`) | rc 0, 5 warnings | rc 0, the same 5 warnings (`diff` empty) |
| kind of `strongSubadditivity_axiom` | `axiomInfo` | `thmInfo` |
| `#print axioms strongSubadditivity_axiom` | kernel three + `strongSubadditivity_axiom` | `[propext, Classical.choice, Quot.sound]` |
| `#print axioms strongSubadditivity` | kernel three + `strongSubadditivity_axiom` | `[propext, Classical.choice, Quot.sound]` |
| kernel type of the constant (`*Type.lean`) | levels `[u_4,u_5,u_6]`, hash 177778111 | levels `[u_4,u_5,u_6]`, hash 177778111; printed type identical once the hygienic binder-name module prefix is normalized |
| `assert_axiom_retired "PhysProof.QuantumDarwinism.strongSubadditivity_axiom"` (`*Retired.lean`, which also imports `PhysProof.Util.AxiomCarriers`) | FAILS: "an axiom matching ... IS declared" (negative control) | passes |

- The 5 pre-existing lint warnings are:
  - two `show`-linter warnings, at pristine lines 237 and 862;
  - a flexible `simp` at line 853;
  - a longLine warning in the REFERENCES block (line 109), which fires before the file's
    `set_option linter.style.longLine false`;
  - "Unscoped option maxHeartbeats", which comes from the probe's own inserted option.
- Mutation control: with `open scoped ComplexOrder` deleted, the new end-of-file guards fail
  (`strongSubadditivity_axiom contains sorry`, and `assert_pure_kernel failed ... [sorryAx]`).
  So the guards are load-bearing.
- Closures (from `PatchedPrint.out`): `toMState`, `vonNeumannEntropy_eq_Sᵥₙ`,
  `toMState_traceRight`, `toMState_traceLeft`, `toMState_BC` and
  `subadditivity_from_strongSubadditivity` all rest on the kernel three only.
- `git apply --check ssa.patch` from the repo root returns rc 0. `patch -p1 -o` reproduces
  `DensityOperatorPatched.lean` byte for byte.
- The patch adds no `sorry`, `admit` or `native_decide`. The only "sorry" in it is inside the
  name `assert_no_sorry`.

## 1. Root pins to add to `PhysProof.lean`

Put these in a new block after the Stone block, i.e. after the
`assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB` line (currently line 983).
This mirrors the s913 and s918 retirement blocks. The `assert_axiom_retired` line belongs in
the root only: a leaf-module scan is vacuous (s906).

```lean
-- ============================================================
-- Strong subadditivity: the s204 bridge axiom is a theorem (s919)
-- ============================================================
-- `strongSubadditivity_axiom` (DensityOperator.lean) was an axiom from session 204 to
-- session 919. It is now a THEOREM with the same name and statement: the matrix of
-- ρ_ABC in a tensor-product orthonormal basis, Lean-QuantumInfo's kernel-pure
-- `Sᵥₙ_strong_subadditivity`, and the bridge `vonNeumannEntropy_eq_Sᵥₙ` (charpoly
-- roots) plus `toMState_traceRight` / `toMState_traceLeft` / `toMState_BC` (marginals).
assert_axiom_retired "PhysProof.QuantumDarwinism.strongSubadditivity_axiom"
assert_no_sorry PhysProof.QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel PhysProof.QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel PhysProof.QuantumDarwinism.strongSubadditivity
assert_pure_kernel PhysProof.QuantumDarwinism.toMState
assert_pure_kernel PhysProof.QuantumDarwinism.vonNeumannEntropy_eq_Sᵥₙ
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_traceRight
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_traceLeft
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_BC
```

These root lines were not compiled in the root itself: that would need a library build, which
this task forbids. Their in-file equivalents compile in the patched copy, and the
`assert_axiom_retired` line was run against both environments (table above). A grep finds no
other `axiom strongSubadditivity_axiom` anywhere in `PhysProof/`, so the root scan should
pass after landing.

## 2. Ledger entries to remove from `PhysProof/Axioms/MathLibDebt.lean`

None. `grep -n -i "subadditiv\|SSA\b\|Lieb\|DensityOperator\|QuantumDarwinism"` on the file
returns 0 hits. The axiom was never ledgered as a build-queue item. It was classified only by
the stratification script (see §5).

## 3. Stale prose outside the target file (pristine line numbers; not edited)

Lean comments and docstrings (no build effect):

- `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean:287-297`. The
  `### Strong Subadditivity Status` block says: "**Abstract version**: AXIOM-DISCHARGED in
  `DensityOperator.lean` (`strongSubadditivity := strongSubadditivity_axiom`, s204) ... the
  missing plumbing ... is documented at the axiom site" and "**Transfer strategy**:
  unchanged — prove the transfer, retire the axiom". It is now PROVED (s919), with the bridge
  `toMState` / `vonNeumannEntropy_eq_Sᵥₙ` in DensityOperator.lean.
- `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean:172`: "This is equivalent to
  PhysProof's `strongSubadditivity`". Still true, but it could now cite the actual transfer.
- `PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean:73-74`: "the chain routes
  entirely around the axiom-discharged strong subadditivity."
- `PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean:461-462`: "never touches the
  axiom-discharged `strongSubadditivity`".
- `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean:418-419`: "routes AROUND
  the axiom-discharged `strongSubadditivity`".
- `PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean:504-505`: "nothing here
  touches the axiom-discharged strongSubadditivity or any other PhysProof axiom".
- `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean:223-224`, in the `hAL`
  bullet: "Taking it as a premise keeps this chain OFF the axiom-discharged
  `strongSubadditivity` and hence kernel-pure."
- `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean:762-763`: "deliberately
  routes AROUND the axiom-discharged `strongSubadditivity`".
- `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean:648-649`: "routes AROUND
  the axiom-discharged `strongSubadditivity`".
- `PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean:388-389`: "the chain routes
  AROUND the axiom-discharged `strongSubadditivity`".

These routing claims stay true, but their reason is gone: `strongSubadditivity` is now pure
kernel. Reword them as history, e.g. "(axiom-discharged until s919)".

Docs, papers and dashboard:

- `docs/AXIOM-LEDGER.md:70-71`: "the QD↔Bekenstein chain deliberately routes around the
  axiom-discharged `strongSubadditivity`". This is a historical ledger, so add an s919 note
  rather than rewriting it.
- `Papers/modules/PhysProof_Foundations_QuantumDarwinism_DensityOperator.html`:
  - line 236: "The abstract, basis-free statement is then obtained through a declared
    **axiom**, `strongSubadditivity_axiom`, which transfers ... across the isomorphism
    `densityOperator_equiv_MState`. The theorem `strongSubadditivity` is a one-line
    application of that axiom."
  - line 240: "**The functorial bridge for strong subadditivity is axiomatized, not proved
    inside PhysProof.**"
  - lines 241-245: the three-item "Discharging this axiom would require" list (unitary
    invariance, functoriality, `vonNeumannEntropy_eq Sᵥₙ`), which is now obsolete.
  - line 246: "roughly 500 lines of bridge plumbing".
  - line 249: "Modulo that single, explicitly-flagged axiom for the SSA transfer".

  The generated source is `.papers-db:321`. Mind the project_papers_export_traps note:
  `.papers-db` lags the module pages, so regenerate the page or edit both.
- `Papers/modules/PhysProof_Foundations_QuantumDarwinism_QuantumInfoBridge.html:154-162`: the
  `thm-open-problem` box "Abstract strong subadditivity for `DensityOperator`" (difficulty
  medium; "Known approach" at line 159). This open problem is now solved: move it to a
  resolved/theorem box citing `strongSubadditivity_axiom` / `strongSubadditivity`.
- `Papers/objectivity-geometry/index.html:236-240`: "rather than routing through the
  repository's axiom-discharged strong subadditivity — is what keeps the whole chain
  kernel-pure". The same sentence is embedded in
  `dashboard/src/assets/objectivity-geometry-paper.js:5`. This is a PUBLISHED companion
  paper, so a correction belongs to a dated paper revision (owner decision), not a silent edit.
- `dashboard/src/html/glossary.js:1159`, density-operator entry: "The file's strong
  subadditivity rests on one named bridge axiom `strongSubadditivity_axiom`...".
- `dashboard/src/html/glossary.js:1163`, strong-subadditivity entry: "The abstract PhysProof
  statement in `DensityOperator.lean` follows via the principled named axiom
  `strongSubadditivity_axiom`...". Code changes to the dashboard need `make deploy`; per
  memory, `make end` does not deploy them.
- `.file-confidence-shards/B.md:378,382,386,442,447`:
  - "axiom-discharged through Lean-QuantumInfo bridge";
  - "Axioms: 1 L3 physics-standard (`strongSubadditivity_axiom` ...)";
  - "declared-only at strong subadditivity";
  - line 442 says "one bridge map sorry'd in DensityOperator.lean's strong-subadditivity
    transfer", which was already false: it was an axiom, never a sorry.
- `.narratives-db:780` and `.references-db:10347` (the PLAIN `breaks` mirror) carry the old
  wording. They should refresh from the file's NARRATIVE/PLAIN blocks on the next sync.
- Leave historical records unchanged: `reports/*`, `JOURNAL/session-204.md`,
  `heartbeats.md:24684` and `META/*`.

## 4. Measured closure changes

- Declaration level, from `.axiom-closure-census.json` (scope `declaring-module-v1`,
  generated 2026-10-06T22:20Z):
  - carriers of `PhysProof.QuantumDarwinism.strongSubadditivity_axiom` are exactly
    `[strongSubadditivity, strongSubadditivity_axiom]`;
  - module `PhysProof.Foundations.QuantumDarwinism.DensityOperator` has `{pure: 67, impure: 2}`.

  Measured on the patched copy, both carriers are pure kernel. Expected after landing and a
  census refresh:
  - the carrier list empties (the axiom no longer exists);
  - DensityOperator becomes impure 0, and its pure count rises by those 2 plus the 9 new
    bridge declarations (the census may also count auxiliary declarations);
  - global `impure_count` goes from 734 to 732.

  No other Lean declaration in the tree uses `strongSubadditivity` or the axiom (git grep:
  prose only).
- Module level, from `.axiom-dependency-matrix.json` (graph/import-edge based, an
  over-approximation): the axiom entry (level 2 "physics", line 1174) lists 5 experiments:
  `dkf_dense_null_accuracy`, `dkf_sparse_code_accuracy`,
  `hogan_holographic_noise_prediction`, `holometer_null_result` and `planck_length_codata`.
  For the two `dkf_*` experiments (`Validation/CollectiveComputationTest.lean`), this axiom
  is the only entry in `axioms_required`, so after regeneration they should list zero
  required axioms. The other three keep their other axioms.
- Node-level trust, from `.trust-factors.json`: 22 evidence strings ("weakest axiom in node
  closure: strongSubadditivity_axiom") over 21 declarations (indices 282-303 except 299). They
  sit in DensityOperator, Einselection, Envariance and Redundancy. The `strongSubadditivity`
  entry has `base_reason: axiom_discharged→strongSubadditivity_axiom@L3`, which should become
  genuine. This ties into the open s918 item `s918-node-trust-kernel-census`.
- Regenerate all of these with the standard tooling at close-out (`make axiom-carriers`
  before `make warrant-empty`, per memory). They were not run here.

## 5. Tooling

- `scripts/axiom-stratification.py:461`: `('strongSubadditivity', "Lieb-Ruskai strong
  subadditivity (1973)")` in `well_known_patterns` (Level 3). Once the axiom is gone this
  pattern matches no axiom. It is harmless, but it is a dead classifier entry; remove it, or
  keep it with a "retired s919" comment.
- `scripts/generate-guards.py` owns the "Sorry regression guards (auto-generated from
  .sorry-db)" section where the new guards were added. It inserts idempotently; check that
  `--prune` does not strip the hand-added `assert_pure_kernel` lines on the next run (other
  files carry hand-added lines in the same section, so this is probably fine).
- `.sorry-db` / proof-kind records should reclassify `strongSubadditivity` from
  axiom-discharged to genuine on the next `make end` / honest-count refresh.

## 6. Mislabelled theorem (reported, not fixed): `subadditivity_from_strongSubadditivity`

Location: pristine lines 1067-1083 (patched lines 1067-1083; unchanged).

- Its name and docstring say "Strong subadditivity implies subadditivity as a corollary:
  S(AB) ≤ S(A) + S(B). Proof: Apply SSA with C = trivial (1-dimensional) ...", and line
  1074-1075 adds that downstream files (Redundancy, Einselection) need it.
- The actual statement takes SSA as the hypothesis `hSSA` and concludes
  `S(ABC) ≤ S(AB) + S(BC) - S(B)`, which is `hSSA` rearranged by `linarith`. It never
  mentions S(A) and never sets C trivial. This is the conditional-form / specification
  shape, and the label is wrong.
- Grep shows no Lean consumer (only its `#check` and `assert_no_sorry`). Redundancy.lean and
  Einselection.lean never reference it.
- This was already confirmed by the 2026-09-03 audit:
  `META/audit-2026-09-03/raw/aggregate.md:1681`, U34__audit-003, minor, recommending a
  rename (`ssa_rearranged` / `strongSubadditivity_conditional_form`) plus a docstring fix, or
  a genuine-subadditivity theorem.
- New since this patch: genuine subadditivity is now a short corollary of the public bridge.
  `META/s919-scope/landing/ssa/DensityOperatorCorollaryCheck.lean` (rc 0, no warnings) proves
  `vonNeumannEntropy ρ ≤ vonNeumannEntropy ρ.traceRight + vonNeumannEntropy ρ.traceLeft`
  for `ρ : DensityOperator (H_A ⊗[ℂ] H_B)` in 4 tactic lines, from QuantumInfo's
  `Sᵥₙ_subadditivity`. It also proves the Araki–Lieb one-way triangle
  `S(ρ_A) ≤ S(ρ_B) + S(ρ_AB)` the same way, from `Sᵥₙ_triangle_ineq_one_way`.
- Owner options:
  - (a) rename plus docstring fix (L0);
  - (b) add `vonNeumannEntropy_subadditivity` (the compiled corollary) and make the
    docstring's claim true under a correct name (L0-L1);
  - (c) both.

  Discharging `hSSA` alone would not fix the label, because the conclusion would still not be
  subadditivity.

## 7. Optional cleanups enabled by the bridge (not done; L1, low priority)

- `densityOperator_equiv_MState` (`QuantumInfoBridge.lean:218`, EuclideanSpace only) is a
  special case of `toMState` with a basis. It could be redefined as, or proved equal to,
  `toMState (EuclideanSpace.basisFun ..)`.
- `vonNeumannEntropy_diagonal` (`DiagonalEntropy.lean:208-219`) re-derives inline the
  charpoly-roots identity that `vonNeumannEntropy_eq_roots` now states.
- `ObjectivityBound`'s `hAL` premise was taken to stay off the SSA axiom. The Araki–Lieb
  direction is now provable for real `DensityOperator` marginals (corollary above). Whether
  the oracle-level `hAL` can be discharged depends on how the entropy-profile oracle is tied
  to actual density operators. That has not been checked.

## 8. Residual verification gaps

- Downstream modules were not recompiled against the patched module, because the task forbids
  `lake build`. Direct importers are DiagonalEntropy, Einselection, Envariance,
  QuantumInfoBridge, Redundancy and the root; there are more transitive ones. The only way the
  patch could break them is a name clash or ambiguity from the 9 new public names. All 9 have
  0 occurrences in `PhysProof/`, `.lake/packages/quantumInfo` and Mathlib (grep -w), except
  `vonNeumannEntropy_eq_Sᵥₙ`, which appeared only in DensityOperator.lean's own old docstring.
  No statement or definition that downstream code depends on changed.
- Imported oleans are not re-checked by `lake env lean`; a lean4checker replay would cover
  them.
