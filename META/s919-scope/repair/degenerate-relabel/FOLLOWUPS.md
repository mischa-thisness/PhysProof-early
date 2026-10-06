# FOLLOWUPS: s919 degenerate-relabel (KEY degenerate-relabel)

The approved repair, as given to this agent: keep the nine degenerate axioms. Correct
their docstrings and ledger levels to say the statement is degenerate, with the
kernel-checked witness in META. File restatements as build-queue items. No count moves.

This was a patch-mode job. No tree file was edited, nothing was committed, `make` was not
run, and nothing was emitted. All artefacts are under
`META/s919-scope/repair/degenerate-relabel/`.

## 0. What is here, and what the kernel checked

| Artefact | Content |
|---|---|
| `degenerate-relabel.patch` | Unified diff over 9 repo files, with real repo paths in the headers. **`git apply --check` from the repo root: rc=0** (all 9 files). |
| `pristine/*.lean` | `git show HEAD:<path>` copies. Each was confirmed byte-identical to the working tree with `cmp`. |
| `patched/*.lean` | Exactly the patch applied. |
| `pristine-axioms/`, `patched-axioms/` | The same files with a `#print axioms` block appended, to measure closures before and after (see §7). |
| `out/` | Compiler output (`*.out`) and exit codes (`*.rc`) for every compile, plus the check reports listed below. |
| `checks/` | The scripts that produced the check reports. |
| `LedgerSnippet.lean` | The recommended MathLibDebt.lean insertion (§2a), compiled stand-alone: rc=0, and `degenerateStatementCount = 9` checks by `rfl`. |
| `stratification-label.diff` | Recommended change to `scripts/axiom-stratification.py` (§3). `git apply --check` passes, and it was tested end to end. |

**Patch size** (from `git apply --numstat`, added / removed):

| File | Added | Removed |
|---|---|---|
| CompactSimple | 13 | 1 |
| Spin10Model | 40 | 2 |
| GrandUnification | 5 | 1 |
| Soundness | 13 | 1 |
| TransferMatrix | 43 | 0 |
| CPTTheorem | 22 | 1 |
| ReflectionPositivity | 11 | 1 |
| Reconstruction | 9 | 1 |
| ThermodynamicLimit | 26 | 2 |

Every removed line is either a docstring opener (`/-- ...`) re-emitted inside the same
docstring after the banner, or the GrandUnification item-1 line, which was extended.

**Compiles.** Each file was compiled with `probe.sh` and the lakefile options passed explicitly:
`-DautoImplicit=false -DrelaxedAutoImplicit=false -DmaxHeartbeats=500000
-DmaxSynthPendingDepth=3 -Dweak.linter.mathlibStandardSet=true`. `lake env lean` ignores the lakefile, hence the explicit options, and the Mathlib linter set includes `longLine`.

| File | pristine rc / err / warn | patched rc / err / warn |
|---|---|---|
| CompactSimple | 0 / 0 / 70 | 0 / 0 / 70 |
| Spin10Model | 0 / 0 / 5 | 0 / 0 / 5 |
| GrandUnification | 0 / 0 / 10 | 0 / 0 / 10 |
| Soundness | 0 / 0 / 10 | 0 / 0 / 10 |
| TransferMatrix | 0 / 0 / 24 | 0 / 0 / 24 |
| CPTTheorem | 0 / 0 / 6 | 0 / 0 / 6 |
| ReflectionPositivity | 0 / 0 / 12 | 0 / 0 / 12 |
| Reconstruction | 0 / 0 / 25 | 0 / 0 / 25 |
| ThermodynamicLimit | 0 / 0 / 22 | 0 / 0 / 22 |

The warnings are not just equal in number. After normalising file paths and line:col,
the full compiler output of every patched file is **identical** to its pristine output.
So there is no new warning, and none was swapped for another.

**Docstrings and comments only.** `checks/code_view_check.py` strips comments and docstrings with
`detect-kernel-trust-extension.split_code_and_prose` and compares what is left. The code
view is **byte-identical** (modulo whitespace) in all 9 files (`out/code-view-check.txt`).
No statement, name or proof changed.

**Banner convention.** The exact token `**DEGENERATE STATEMENT (s919).**` occurs
**9 times** across the patched files. Each occurrence opens the docstring that directly precedes one
of the nine axioms; this was checked by regex. Consumer and definition notes use `**Scope note (s919)**`
instead, so a grep for the exact token counts the nine and nothing else.

**Detector neutrality.**
- *Stratification.* `checks/strat_check.py` runs `axiom-stratification.find_all_axioms`
  and `classify_axiom` on the 9 files, pristine and patched. Level and reason are
  identical for all 23 axioms in them. The two ThermodynamicLimit axioms are the only
  context-window-sensitive ones (L3 via the "glimm, jaffe(, reed)" keywords). Their banners are prepended
  above docstrings at least 15 lines long, so the 15-line window is unchanged.
- *Prose restriction.* `detect-prose-restriction.scan_file` reports 1 hit before and 1 after.
  It is the same pre-existing hit, on `os_reconstruction_with_mass_gap_and_nontriviality_axiom`.
- *Marker phrases.* The added text avoids every marker phrase a scanner keys on:
  - `DO NOT CLOSE`, `refused`, `reopened`, `vacuous close`, `degenerately true`
  - `degenerate-by-design`, `vacuous-by-design`, `VACUOUS AS STATED`, `SORRY STATUS`
  - `vacuous-disclosed-in-source`, `nolint`, `STATUS:`, `proof-kind:`
  - the restrictive phrases (`only when/if/for/holds`, `must be`, `assuming`, ...)
  - the word `sorry`, and any `/-` or `-/` inside the text

## 1. Root pins for PhysProof.lean

**None are required by this repair.** No axiom is retired, no proof changed and no closure
changed (§7), so there is no new `assert_axiom_retired`, `assert_pure_kernel` or
`assert_no_sorry` fact to pin.

Optional guards, for the owner to decide (each moves a count, so each falls outside the
approved "no count moves"):
- Land each META witness as an in-tree theorem and pin it with `assert_pure_kernel`, for
  example `compact_simple_classification_as_stated`, `typeCheck_sound_free` and
  `transferMatrixSquareRootProperty_always`. This makes "the statement is degenerate" a
  build invariant (memory: *the guard may be a theorem*), but it adds 9 or more genuine
  theorems to the done count.

A non-count-moving tripwire is possible (Python only, not Lean). A check, for example a
`make integrity` member, could assert two things in both directions:
- the set of axioms whose docstring opens with `**DEGENERATE STATEMENT (s919).**` equals
  `degenerateStatementItems`;
- each listed axiom still exists.

The `degenerate_statement_unmatched` stat in §3 already covers the second half.

## 2. MathLibDebt.lean ledger edits (recommended; not applied)

Line numbers are HEAD (aef777dde). Note: the margolus-levitin repair also edits
MathLibDebt.lean, so re-anchor by the quoted text.

### 2a. New list: insert after HEAD line 1455

Insert after HEAD line 1455, `def frontierResearchCount : ℕ := frontierResearchItems.length`,
and before line 1457, `/-! ## Principled Mathlib Debt Axioms`. The exact text is in
`LedgerSnippet.lean`, from the line `/-! ## Degenerate-statement register (session 919)`
through `def degenerateStatementCount : ℕ := degenerateStatementItems.length`. Leave out
the snippet's `import`, `set_option`, `namespace` and `example` wrapper lines.

MathLibDebt.lean already has the `PhysProof.Axioms` namespace and a Mathlib import. The layout
follows `_ledger_lists` exactly:
- `[` opens with a comment on its own line;
- each entry is a `"name",` line;
- the closing `]` sits alone on its line.

Both readers agree on it: `list_block` reads 9 entries and `entry_lines` reads 9.

Do **not** add the nine to `mathlibDebtItems` or `frontierResearchItems`. Membership
there assigns a level: 6 axioms would move L3 → L2 or L4, and counts would move.

### 2b. Comments on the three existing ledger entries

These go inside the list, as comment lines, so neither parser reads them.

- After HEAD **:293**, `    "wightman_forward_tube_analyticity_axiom",`, insert:
  ```
      -- s919 DEGENERATE STATEMENT: provable as typed (F is never tied to the smeared
      -- Wightman function; see degenerateStatementItems). The plan below targets the
      -- RESTATED property (boundary value = smeared 2-point function), not this one.
  ```
- After HEAD **:374**, `    "transferMatrix_spectral_square_root_exists",`, insert:
  ```
      -- s919 DEGENERATE STATEMENT: provable as typed (a bare-function square root of a
      -- C-homogeneous map; see degenerateStatementItems). The Layer-1 plan below targets
      -- the RESTATED linear, positive, self-adjoint square root on L2, not this one.
  ```
- After HEAD **:1042**, `    "baez_huerta_commutative_axiom",`, insert:
  ```
      -- s919: satisfied by the trivial pair of inclusions (both := 1), because
      -- inclSU5_Spin10 and inclPS_Spin10 are bare homs (degenerateStatementItems); it
      -- carries Baez-Huerta content once those two are restated as embeddings.
  ```

## 3. scripts/axiom-stratification.py: a label, not a level

Apply `stratification-label.diff` (64 lines; `git apply --check` passes). It makes four changes:
- adds `load_degenerate_statement_items()`, which reads `degenerateStatementItems` with the
  existing `_load_ledger_list`;
- builds the module-level set `DEGENERATE_STATEMENT_NAMES`;
- adds a per-axiom boolean field `degenerate_statement` to the output;
- adds two stats: `degenerate_statement_count`, and `degenerate_statement_unmatched` (a
  tripwire for a listed name with no live axiom).

`classify_axiom` is not touched, so levels, reasons and trust stay as they are. The existing
`reason` strings were left alone on purpose. No consumer was found string-matching them,
but a separate field is safer than a suffix.

**Tested end to end** (`out/stratification-label-endtoend.txt`). I ran HEAD's script and
the patched script. The patched one read a scratch MathLibDebt.lean with §2a inserted.
Both wrote to scratch only; the repo `.axiom-stratification.json` was not written (its mtime
predates this work).

- `by_level`: `{2: 54, 3: 22, 4: 69, 5: 1}` in **both** runs.
- `total_axioms`: 146 in both runs.
- Per-axiom (level, reason): identical across all 146.
- Per-node trust: identical; `avg_trust_level` is 1.95 in both runs.
- `degenerate_statement_count`: 9; `unmatched`: [].
- Flagged axioms:
  - L3: compact_simple_classification, inclSU5_Spin10, inclPS_Spin10, OSHamiltonian_axiom,
    mathlib_debt_limit_cluster_decomposition, mathlib_debt_limit_temperedness
  - L2: transferMatrix_spectral_square_root_exists, typeCheck_sound,
    wightman_forward_tube_analyticity_axiom

I rejected adding a new level, or moving the nine to L5. It would move `by_level` (6
from L3 and 3 from L2) and the trust weights, which contradicts "no count moves".
Surfacing the flag on the dashboard or in the briefing is the orchestrator's call.

## 4. .refuted-axioms.json

**No entry.** None of the nine is refuted. DEGENERATE_TRUE means the statement is
*provable* as stated, which is the opposite of refuted.

Do not register them in `.refused-escapes.json` either. That file is the sorry-scheduler's
degenerate-witness registry for OPEN sorries. Its binding check demands DO-NOT-CLOSE-class
markers, and listing done or axiom declarations there would change detector and scheduler counts.

## 5. Build-queue restatement items (drafts)

The IDs are suggestions. Each item ends when its axiom is restated and the restatement is
re-tested by a fresh scout probe and a verify probe, before it is trusted as an axiom again.

**RQ-1 `s919-restate-compact-simple-classification`**
- *Restatement.* Make `HasDynkinType G τ` depend on `G`: the root system of `G`'s Lie
  algebra with respect to a maximal torus, compared to τ by **Cartan matrix**, not by
  (rank, root count). Rank 6 has the B₆/C₆/E₆ collision, already a theorem in-file.
  `compact_simple_classification` then states Killing–Cartan honestly and stays an axiom.
- *Prerequisite.* `CompactSimpleLieGroup` today has no smooth or Lie-algebra datum, which is
  why `lieDim G₂ = lieDim SO(3)` holds by `rfl`. The class, or a companion class, needs a
  Lie group structure, the adjoint representation, a maximal torus and the root decomposition.
- *Effect.* `lieDim` becomes per-group, and every `yangMillsFieldContent` consumer
  re-elaborates.
- *Constraint.* The opaque G₂, E₈ and Spin10 instance axioms must then supply the new
  datum. Per the DIGEST's `not_cslg_of_discrete` warning, retire the instance axioms only
  as a package.
- *Files.* `PhysProof/Algebra/LieGroup/CompactSimple.lean`, plus a new root-decomposition file.
- *Rough LOC.* 2–4k for the G-dependent predicate's infrastructure. The classification
  theorem itself stays axiomatic.

**RQ-2 `s919-restate-gut-inclusions`** (covers `inclSU5_Spin10`, `inclPS_Spin10`, and
through them `baez_huerta_commutative_axiom` and conjunct 1 of `grand_unified_proof_spin10`
and its `_unconditional`)
- *Restatement.* Bake the content into the type, so it cannot be deleted as unused.
  Session 336 deleted the separate, never-invoked `inclSU5_Spin10_injective` axiom
  (commit 987056941), and that deletion left the inclusion degenerate.
  - SU(5): `{f : SU5 →* Spin10 // Function.Injective f}`.
  - Pati-Salam: `{f : PatiSalamGroup →* Spin10 // f.ker = Subgroup.zpowers psZ2}`, with
    `psZ2 = (-1, -1, -1)` in SU(4)×SU(2)×SU(2). Bare injectivity would be **false** for
    the real Spin(10), because the Lean domain is unquotiented.
  - Keep `inclSU5_Spin10` and `inclPS_Spin10` as the `.1` projections.
- *Joint consistency.* The SO(3) model fails once SU(5) must embed (SU(5) contains (ℤ/2)⁴).
  A new joint-model probe is needed before landing: a concrete Spin10 stand-in with both
  maps, the kernel condition and the commuting square.
- *Files.* `PhysProof/Physics/GUT/Spin10Model.lean`, `PhysProof/Targets/GrandUnification.lean`.
- *Rough LOC.*
  - restatement: 30–60
  - joint-model probe: 400–800
  - genuine construction: about 1.2k (`CliffordEmbeddings.lean`, ledger :1053–1064), plus
    the Spin(10) topology and compact-simple-Lie-group proofs (the DIGEST says thousands).

**RQ-3 `s919-restate-typecheck-sound`**
- *Restatement.* Give `typeCheck` a real fuel-bounded checker. A restatement over the
  constant `.outOfFuel` stub stays vacuous. Then state soundness with the hypotheses Lean4Lean's
  theorem carries, for example `(henv : env.WF)`, plus the context well-formedness conditions:
  `typeCheck env decl fuel = .accepted → ∃ u, HasType env decl.uvars [] decl.type (.sort u)`.
- *Ordering constraint* (DIGEST, targets-meta EXTRA 1). `IsDefEq.closedN'` as stated,
  together with Lean4Lean's T-CONST rule, derives False over the unrestricted `VEnv`
  (`isDefEq_TConst_yields_false`). So the five `IsDefEq.*` axioms must be restated with
  WF/OnCtx/CtxClosed hypotheses *before* `IsDefEq` becomes an inductive.
- *Adapter gap.* The `Lean4LeanAdapter` axioms are about the opaque `AgreesWithLean4Lean`,
  and nothing links that to `IsDefEq`. A glue definition or axiom is part of this item.
- *Files.* `PhysProof/Foundations/Metatheory/{VExpr,Soundness,Lean4LeanAdapter}.lean`.
- *Rough LOC.*
  - WF restatements: 100–200
  - a real checker: 2–5k
  - its soundness (Lean4Lean Methods.WF): 5–10k

**RQ-4 `s919-restate-transfer-sqrt`** (covers `transferMatrix_spectral_square_root_exists`,
`TransferMatrixSquareRootProperty`, `transferMatrix_positive_unconditional` and the Path-β
lemmas)
- *Restatement.* Take `T` as a bounded operator on `Lp ℂ 2` of the **normalised** product
  Haar measure. Normalisation is a prerequisite shared with the s919 haar repair (`haarMeasure ⊤`).
  - Prove three properties of `T`: bounded (bounded continuous kernel on a compact space),
    self-adjoint (needs a symmetric `temporalAction` hypothesis), and positive, `0 ≤ T`.
  - Positivity is the real Osterwalder–Seiler content. It needs a hypothesis that makes the
    kernel positive-definite, for example a Wilson-type action with reflection positivity.
    Without one, the restated claim is **false** for a general symmetric action.
  - Then `CFC.sqrt` in the bounded-operator C*-algebra gives
    `∃ A, IsSelfAdjoint A ∧ 0 ≤ A ∧ A * A = T`.
- *Files.* `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean`,
  `PhysProof/Analysis/HilbertSchmidt.lean`.
- *Rough LOC.*
  - `T` as a continuous linear map on L²: 200–400
  - self-adjointness: 100–200
  - positivity: 200–600
  - square root: about 50
  - restating the consumer and Path-β lemmas: 100–200
  - total: about 0.6–1.5k

**RQ-5 `s919-restate-forward-tube`**
- *Restatement.* Tie `F` to the theory: for a fixed `η ∈ V⁺` and all Schwartz `f`, `g`, the
  boundary values `lim_{ε→0⁺} ∫ F(ξ + iεη)·(f⋆g)(ξ) dξ` equal
  `qft.smearedWightmanFunction 2 ![f, g]`, in the difference variable. Drop the origin pin,
  because the origin lies outside the open tube (`origin_not_in_tube`).
- *Re-test.* The restated property may fail for some `WightmanTheory`, depending on how the
  spectral condition is encoded. Re-run the scout probe on the restatement.
  `BargmannHallWightmanProperty` and the Jost and CPT chain read its projections.
- *Files.* `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean`, plus a new
  `Analysis/Distribution/HolomorphyOnTube.lean` (ledger plan, about 600 LOC, Layer 2).
- *Rough LOC.*
  - restatement: 60–120
  - consumer churn: about 100
  - proof: 0.6–1.5k (Layer 2 plus multi-variable Paley–Wiener)

**RQ-6 `s919-restate-os-hamiltonian`**
- *Restatement.* Replace the bare endofunction with a generator object: an operator `H` on
  `OSHilbertSpace rp` that is self-adjoint and non-negative, and that generates the OS time
  semigroup (`OS_timeSemigroup t = exp(-tH)` on the domain).
- *Note.* `OSHilbertSpace` is a real space (Reconstruction.lean:1452 mentions the
  complexification step).
- *Building blocks.* The in-house unbounded-operator, BorelPVM and Stone infrastructure,
  plus Hille–Yosida and Lumer–Phillips for symmetric contraction semigroups.
- *Downstream.* No declaration's TYPE mentions the axiom (DIGEST qft-axioms-verify), so
  downstream churn is small (`OSHamiltonian`, `OS_Hamiltonian`).
- *Files.* `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean`,
  `PhysProof/Physics/QFT/Axioms/Reconstruction.lean`.
- *Rough LOC.* 0.8–2k.

**RQ-7 `s919-restate-thermo-limit-hdec`** (covers both thermodynamic-limit axioms;
prop-2026-08-10-001)
- *Restatement.* Move the constant inside and weight it by a norm of `f`:
  `∀ L n f, 0 < L → |S_L n f − S_(L+1) n f| ≤ C · ‖f‖ₛ · exp(−m L)`, where `‖f‖ₛ` is a
  Schwartz seminorm or an L¹ norm. The homogeneity collapse then disappears.
- *Then.* Re-test both axioms as genuine uniformity claims: Glimm–Jaffe 18.4 for cluster
  decomposition, Reed–Simon V.3 for temperedness.
- *Re-test caution* (DIGEST qft-axioms EXTRA 1). Every gapped `OSTheory` has `S₂ ≡ 0`
  (`os_hasMassGap_schwinger_two_eq_zero`). Check that the restated hypotheses are not met
  only by trivial families.
- *Files.* `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean`. `hdec` appears
  in about 15 binder sites: `schwinger_limit`, `LimitKernelWeakStarProperty` and its
  Path-β lemmas, both axioms, `constructInfiniteVolumeLimit`, and the three `_unconditional`
  theorems.
- *Rough LOC.* 150–300 of signature churn, then 1–3k for the genuine proofs.

## 6. Stale prose, not edited

### Outside the nine edited files
- `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1123-1124` and `:1201`:
  "Parallel to `OSHamiltonian_axiom` ... a **principled axiomatization**: the mathematical
  statement is fully proved elsewhere". The parallel is to a bare marker that `id`
  inhabits. Drop the parallel.
- `PhysProof/Physics/QFT/Constructive/LatticeLimit.lean:170-172` and `:210-213`. They say
  the 4-D case "needs the Mathlib-debt axiom `transferMatrix_spectral_square_root_exists`
  (spectral theorem / Mercer ...)" and that the 4-D eigenvalue machinery "lives only in"
  that axiom. As stated it carries no spectral content; the 4-D route needs RQ-4.
- `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:674`: cites the axiom as "the session-250
  template". Low priority.
- `PhysProof/Targets/DigitalPhysicsBootstrap.lean:410-411`: "Lean4Lean's soundness
  (typeCheck_sound) ensures BF's accept/reject agrees with the C++ kernel's". As stated it
  ensures nothing, because the stub never accepts.
- `docs/AXIOM-DISCHARGE-PROTOCOL.md:54-55`: "`typeCheck_sound` — discharges from
  `IsDefEq.*` after those land. Composition lemma; ~50 LOC." It is provable today from
  the stub. Against a real checker it is the Lean4Lean checker-soundness theorem (RQ-3),
  not a 50-LOC composition.
- `docs/YANG-MILLS-CONSTRUCTION.md:305-311`: "The `compact_simple_classification` axiom
  (Killing-Cartan) currently stands as a Tier-3 principled axiom", and "Discharge of ...".
  As stated, it is about 80 LOC from a theorem and carries no Killing–Cartan content; the
  build item is RQ-1.
- `docs/AXIOM-LEDGER.md:48-49` ("every one of them is gated by
  `compact_simple_classification` (Killing–Cartan)"), and the leverage-table rows `:105`
  and `:107`. The gating through `lieDim` is real, but the content is not Killing–Cartan,
  and the transfer-matrix row is degenerate.
- `README.md:540`: "`inclSU5_Spin10_injective` axiom retired s336". This reads as progress,
  but that deletion removed the only injectivity statement (see RQ-2).
- `Papers/yang-mills/drafts/07-axioms.tex:150-200`. The forward-tube and transfer-matrix
  entries are presented with the Streater–Wightman Thm 3-5 and Reed–Simon VI.14/VI.22
  referents as their content. Their line anchors (717, 528) are also stale.
- `Papers/gup/drafts/06-capstones.tex:486-491`: "the two embedding routes from the
  Standard Model ..." is conjunct 1, which is satisfied by trivial homs.
- `Papers/gup/predrafting/03-axiom-inventory.md:37-72`: inventories the inclusions as L3
  "GUT embedding".
- Generated module pages need regenerating after landing (memory:
  `.papers-db` lags module pages):
  - `Papers/modules/PhysProof_Physics_GUT_Spin10Model.html:161,165`
  - `Papers/modules/PhysProof_Physics_QFT_Constructive_TransferMatrix.html:190`
  - `Papers/modules/PhysProof_Algebra_LieGroup_CompactSimple.html:194`
  - `Papers/modules/PhysProof_Axioms_MathLibDebt.html:164`
  - `Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:90`
  - `Papers/modules/PhysProof_Physics_QFT_Axioms_CPTTheorem.html`
- `PhysProof/Axioms/MathLibDebt.lean:294-296`, `:375-377` and `:1043-1064`: the ledger
  comments state the intended content. These are handled by §2b.

### Inside the edited files, deliberately left alone
These are tool-consumed `@dashboard`, NARRATIVE and PLAIN header blocks, or are not named
by the DIGEST.
- `Spin10Model.lean`. In the header blocks:
  - `:8-10`: the `@dashboard` desc, relevance and diffRationale;
  - `:53-55`: "This diagram COMMUTES ... both compose to the same embedding SM → Spin(10)";
  - `:61-62`: "`inclSU5_Spin10` — SU(5) ↪ Spin(10)";
  - `:77-79`: NARRATIVE "all embedding paths ... yield the same result".
  The in-Lean `/-!` crown-jewel section and the docstrings *were* corrected.
- `GrandUnification.lean:62` (NARRATIVE): "assemble it with proved facts (...the
  Baez-Huerta commutative diagram...)". That fact is axiom-discharged and degenerate.
- `CompactSimple.lean:210-212` (NARRATIVE): "compact_simple_classification — the deep
  theorem ... a named Mathlib-debt axiom since session 210". It is L3 by a name rule, and
  provable as stated.
- `TransferMatrix.lean:346-350` and `:358-361`: the `transferMatrix_positive`
  (conditional-form) docstring NOTE, and a binder comment calling the hypothesis "the
  positive square root A = T^{1/2}". The DIGEST does not name these, but they belong with RQ-4.
- `Soundness.lean:210,235,252,301`: the `DISCHARGE PATH: Lean4LeanAdapter.*` comments on
  the `IsDefEq.*` axioms. The DIGEST (targets-meta EXTRA 1) says they are broken. Only
  `typeCheck_sound`'s own path (`:327`, patched `:339`) is now corrected, by its banner.

## 7. Measured `#print axioms` closures, before and after

Measured on `pristine-axioms/` and `patched-axioms/`: `out/closures-before-after.txt`.
**All 26 closures are identical before and after. `sorryAx` is absent from every one.**
Every closure also contains the kernel three (propext, Classical.choice, Quot.sound);
only the project axioms are listed below.

| Declaration | Project axioms in the closure |
|---|---|
| `compact_simple_classification` | itself |
| `lieDim` | compact_simple_classification |
| `inclSU5_Spin10` | itself, Spin10, Spin10.instGroup |
| `inclPS_Spin10` | itself, Spin10, Spin10.instGroup |
| `baez_huerta_commutative_axiom` (private) | itself, Spin10, Spin10.instGroup, inclSU5_Spin10, inclPS_Spin10 |
| `baez_huerta_commutative` | the same five |
| `grand_unified_proof_spin10` | Spin10 and its 3 instances, Spin10SpinorAnomalyFreeHolds.placeholder, baez_huerta_commutative_axiom, compact_simple_classification, inclSU5_Spin10, inclPS_Spin10 |
| `grand_unified_proof_spin10_unconditional` | the same, plus constructive_yang_mills_existence_axiom |
| `Metatheory.typeCheck_sound` | itself, Metatheory.IsDefEq |
| `Constructive.transferMatrix_spectral_square_root_exists` | itself |
| `Constructive.TransferMatrixSquareRootProperty` | none (kernel three only) |
| `Constructive.transferMatrix_positive_unconditional` | transferMatrix_spectral_square_root_exists |
| `wightman_forward_tube_analyticity_axiom` | itself |
| `WightmanForwardTubeProperty` | none (kernel three only) |
| `jost_cpt_theorem`, `cpt_theorem_unconditional`, `cpt_implies_equal_masses_unconditional` | wightman_forward_tube_analyticity_axiom, wightman_reconstruction_antiunitary_axiom |
| `ReflPos.OSHamiltonian_axiom` | itself |
| `ReflPos.OSHamiltonian`, `OS_Hamiltonian` | ReflPos.OSHamiltonian_axiom |
| `Constructive.mathlib_debt_limit_cluster_decomposition` | itself |
| `Constructive.mathlib_debt_limit_temperedness` | itself |
| `constructInfiniteVolumeLimit`, `thermodynamic_limit_exists_unconditional`, `thermodynamic_limit_preserves_OS_unconditional`, `thermodynamic_limit_preserves_gap_unconditional` | both thermodynamic-limit axioms |

(The first run of my closure parser mis-keyed the private BH axiom's path-mangled name,
so it reported a vacuous "SAME". This was fixed by normalising `_private.<module>.0.`, and the
table above comes from the fixed run.)

## 8. Integration notes

**Line shifts.** Only docstrings grew, so `.sorry-db` and `.axiom-stratification.json`
line fields refresh on the next scan, and no count should move. The axioms move as follows:

| Axiom | HEAD line | Patched line |
|---|---|---|
| compact_simple_classification | 850 | 862 |
| inclSU5_Spin10 | 214 | 224 |
| inclPS_Spin10 | 226 | 247 |
| typeCheck_sound | 322 | 334 |
| transferMatrix_spectral_square_root_exists | 549 | 582 |
| wightman_forward_tube_analyticity_axiom | 781 | 802 |
| OSHamiltonian_axiom | 548 | 558 |
| mathlib_debt_limit_cluster_decomposition | 1301 | 1314 |
| mathlib_debt_limit_temperedness | 1343 | 1367 |

Edited consumers:

| Declaration | HEAD line | Patched line |
|---|---|---|
| baez_huerta_commutative | 284 | 322 |
| grand_unified_proof_spin10 | 401 | 405 |
| grand_unified_proof_spin10_unconditional | 673 | 677 |
| TransferMatrixSquareRootProperty | 541 | 566 |
| transferMatrix_positive_unconditional | 749 | 792 |
| WightmanForwardTubeProperty | 538 | 546 |
| ReflPos.OSHamiltonian | 555 | 565 |
| OS_Hamiltonian | 1480 | 1488 |

**One new docstring.** `transferMatrix_spectral_square_root_exists` had no `/--` docstring
of its own. Its narrative was the preceding `/-!` section, and since s346 the def
`TransferMatrixSquareRootProperty` has sat between the two. The patch adds a short `/--`
banner docstring to the axiom and a scope note at the top of that `/-!` section. Side
effect: lei-audit's per-file "documented" count for TransferMatrix.lean goes up by 1. That
is a documentation-coverage figure, not an honest count. It also means
`detect-prose-restriction` now reads the axiom's own docstring rather than the def's; there
are zero hits either way.

**No overlap with sibling repairs.** No sibling s919 repair patch under
`META/s919-scope/repair/` (berry-keating, cameron-martin, haar, margolus-levitin) touches
any of the 9 files. margolus-levitin does touch MathLibDebt.lean (§2).

**Consumer docstrings edited**, as named by the DIGEST and the task:
- `Reconstruction.lean` `OS_Hamiltonian` (was 1470-1483);
- the `GrandUnification` `grand_unified_proof_spin10` item 1;
- the `Spin10Model` crown-jewel `/-!` section, the `baez_huerta_commutative_axiom` docstring
  and the `baez_huerta_commutative` docstring;
- `TransferMatrix` `transferMatrix_positive_unconditional`, plus the
  `TransferMatrixSquareRootProperty` def docstring;
- `CPTTheorem` `WightmanForwardTubeProperty` def docstring.

`grand_unified_proof_spin10_unconditional`'s docstring makes no embedding claim and was
left alone.
