# E8 Batch 3 on the Lean RC2 candidate

This is the evidence for registry task `claude-e8-rc2-batch3-2026-10-30`. It
ports the eight E8GeckCompact* modules to Lean v4.36.0-rc2 and Mathlib
v4.36.0-rc2. The chain runs from the compact complexification to the compact
simple Lie group. With batches 1 and 2, this completes the 24-module E8
component assigned to the Claude seat.

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5) |
| Base | `1ad5c77920b4a517bb95e94da48ddc45b6dca60f`, the tip of batch 2 (`claude-e8-rc2-batch2-2026-10-30`, submitted). Batch 2 sits on batch 1, which sits on shared candidate `1f5cd4b37`. The predecessor is used because these modules import batch 2. It is recorded as a registry dependency |
| Branch | `claude/e8-rc2-batch3-2026-10-30` |
| Source commit | `cb3714d1c6d01639fb95ffcfa4528aa3b7435455` (GPG-signed) |
| Owned paths | `PhysProof/Algebra/LieGroup/{E8GeckCompactComplexification, E8GeckCompactSimplicity, E8GeckCompactAutomorphism, E8GeckCompactDerivation, E8GeckCompactExponential, E8GeckCompactLocalSlice, E8GeckCompactGroupSimplicity, E8GeckCompactSimple}.lean`, this directory |
| Session | none assigned, none invented. The recorded replay build ran with `LAKE_NO_EMIT=1`. The first compile run's environment was not recorded, but the worktree has no `.env`, so `scripts/lake-build.sh` could not emit either way |

`E8GeckCompactSimple` is unchanged. It is owned here so that it is validated
against the new upstream.

## Flagged for Mischa's review: two definition bodies respelled

In `E8GeckCompactLocalSlice`, the bodies of `projectKernel` and
`projectComplement` had to change text. Their types did not change. No
statement changes in this batch.

| Declaration | 4.30 body | RC2 body |
|---|---|---|
| `projectKernel : Operator →L[ℝ] Operator` | `LinearMap.toContinuousLinearMap (Submodule.IsCompl.projection isCompl_kernel_complement)` | `LinearMap.toContinuousLinearMap (Submodule.projection kernel complement isCompl_kernel_complement)` |
| `projectComplement : Operator →L[ℝ] Operator` | `LinearMap.toContinuousLinearMap (Submodule.IsCompl.projection isCompl_kernel_complement.symm)` | `LinearMap.toContinuousLinearMap (Submodule.projection complement kernel isCompl_kernel_complement.symm)` |

Cause: Mathlib renamed `Submodule.IsCompl.projection (hpq)`, whose `{p q}`
were implicit (4.30 `Mathlib/LinearAlgebra/Projection.lean:140-151`), to
`Submodule.projection p q hpq`, with `p q` explicit (RC2 `:125-138`). The
deprecated alias `IsCompl.projection := projection` (RC2 `:795`) keeps `p q`
explicit. So the 4.30 text feeds `isCompl_kernel_complement` to `p` and
cannot elaborate. The reference compile below confirms that these two are
the only definitions whose 4.30 text no longer elaborates to the port's
value.

The evidence that they are the same maps is in `sameness/probe.lean.txt`.
That one file is compiled unchanged against the Lean 4.30 build of the cutoff
and against the RC2 port; both runs exit 0 with only the three standard
axioms (`v430.out.txt`, `rc2.out.txt`). It makes two independent arguments:
1. **Definitional.** In both versions the projection is
   `p.subtype ∘ₗ (LinearMap.fst R p q ∘ₗ ↑(prodEquivOfIsCompl p q h).symm)`.
   The inner name changed from `linearProjOfIsCompl` to `projectionOnto`,
   with the same body. `projectKernel` and `projectComplement` are
   `rfl`-equal to that expression in each version. It is written only with
   constants whose definitions are source-identical in the two Mathlib
   versions (`prodEquivOfIsCompl`, `LinearMap.fst`, `LinearMap.coprod`,
   `Submodule.subtype`, checked by diff). The same holds for
   `idealProjection` (see below).
2. **Characterization.** `kernel` and `complement` are complementary, so
   every operator splits uniquely into a kernel part plus a complement part.
   In both versions, `projectKernel T ∈ kernel`,
   `projectComplement T ∈ complement` and their sum is `T`. This uses only
   the module's own unchanged theorems, and it fixes both maps whatever
   their definitions say.

The probe also carries a negative control: `rfl` against the projection with
kernel and complement swapped is rejected. `control-of-control.*` shows the
control fails, in both toolchains, when it is given the true expression, so
the control is load-bearing. `tools/preserve.py` additionally pins these two
bodies to their exact substitutions, up to whitespace and comments. A
respelling with the roles swapped was planted as a mutant and caught.

Both markers in the source read
`-- RC2 DEFINITION-BODY RESPELLING (type unchanged; flagged for Mischa's review ...)`.

Neither option keeps the 4.30 text. Two spellings are available for Mischa
to choose between:
- **A (submitted).** `Submodule.projection kernel complement isCompl_kernel_complement`,
  the non-deprecated RC2 name. Its text differs from 4.30.
- **C.** `isCompl_kernel_complement.projection` under `open Submodule`, i.e.
  dot notation with no argument. The same text compiles in 4.30 and in RC2,
  and is `rfl`-equal to each version's value (`sameness/option-c.lean.txt`,
  `option-c.out.txt`; exit 0 in both). The original E8 session's critic found
  this; it was rerun here. In RC2 it resolves through the deprecated alias
  `Submodule.IsCompl.projection`, so it breaks when Mathlib removes that
  alias (deprecated since 2026-05-04).

## Other edits (proof steps, local instance attributes only)

"Optional" marks a swap of a deprecated alias for its identical target, made
where the line was being touched or for hygiene. The 4.30 text still compiles
in RC2 there, with a deprecation warning. Every other edit is needed for RC2.

| Module | Declaration | Edit | RC2 cause |
|---|---|---|---|
| CompactAutomorphism, CompactDerivation | module | `attribute [local instance 100] LieRing.ofAssociativeRing` | The 4.30 global instance (4.30 `Mathlib/Algebra/Lie/OfAssociative.lean:49`, priority 100) is an `@[instance_reducible] def` in RC2 (`:45-63`). Batch 2 restored it the same way. Without it RC2 cannot synthesize `LieRing (Matrix Doubled Doubled ℝ)` or `LieRing (Module.End ℝ Space)`, and the bracket in the statement of `adjointOperator_lie` would fall back to `Ring.instBracket`, a definitionally equal commutator. With it, in every bracket-bearing statement and value of these modules (15 declarations), the bracket is supplied by the same instance as in 4.30, according to a reviewer's probe kept in scratch, not committed. Other instance-path drift under those terms is covered by the limit below |
| CompactAutomorphism | `aut_opNorm_le` | `simpa ... using` → `using!` | Lean core: `simpa ... using e` now closes at reducible transparency (RC2 `Lean/Elab/Tactic/Simpa.lean:119-121,164-166`); `using!` is the opt-in for the 4.30 default-transparency close (`Init/Tactics.lean:816`) |
| CompactAutomorphism | `isClosed_automorphismSubgroup` | `Set.setOf_forall` → `Set.ofPred_forall` | optional: deprecated alias of the identical lemma (RC2 `Mathlib/Data/Set/Lattice/Indexed.lean:116,119`) |
| CompactAutomorphism | `flip_cartan` | name `dagger_h i` at its membership type, `change` to the unfolded goal, then `rw` | Lean core now type-checks metavariable assignments at `.implicit` (`backward.isDefEq.respectTransparency.types`, RC2 `Lean/Meta/ExprDefEq.lean:57-61,662-675`), so `rw` can no longer match a `dagger _ = _` proof against a membership argument. The 4.30 proof passes with that option off |
| CompactComplexification | `forward_backward`, `cartan_generator_control` | same re-ascription of `dagger_skewPart`, `dagger_symmetricPart`, `dagger_h` | same |
| CompactDerivation | `derivation_adjoint` | `ContinuousLinearMap.neg_apply` → `neg_apply` | optional: deprecated alias (RC2 `Mathlib/Topology/Algebra/Module/ContinuousLinearMap/Basic.lean:827`) |
| CompactExponential | `transported_derivative` | `convert ... using 1` → `convert! ... using 1` | Mathlib `convert` now runs `congr!` with reducible post-transparency (RC2 `Mathlib/Tactic/Convert.lean:80-86,119-125`); `convert!` is the opt-in for the 4.30 behaviour (`:104-109,182-183`) |
| CompactExponential | `expOperator_lie`, `nonidentity_motion_control` | `ContinuousLinearMap.one_apply` → `one_apply_eq_self` | optional: deprecated alias (same file `:406`) |
| CompactExponential | `expAut_mem_identityComponent` | `using` → `using!` | `simpa` transparency |
| CompactLocalSlice | `slice_strict_derivative`, `one_mem_sliceChart_target`, `sliceInverse_one`, `sliceInverse_strict_derivative`, `slice_right_inverse` | `using` → `using!`, `convert` → `convert!` | `simpa` / `convert` transparency |
| CompactGroupSimplicity | `differenceSpan_invariant`, `commutatorCurve_mem` | `Subgroup.Normal.conj_mem inferInstance h ...` → `Subgroup.Normal.conj_mem h ...` | `Subgroup.Normal` is now a `class` (RC2 `Mathlib/Algebra/Group/Subgroup/Defs.lean:606-608`), so its instance argument is implicit |
| CompactGroupSimplicity | `open_of_parametrization`, `commutatorCurve_strict_derivative`, `strict_product_at_one` | `using` → `using!` | `simpa` transparency |
| CompactSimplicity | `idealProjection`, its `map_lie'` proof field only | `h.projection y` → `projection _ _ h y` | the `Submodule.projection` signature change above. With `p q` explicit in the alias, dot notation with an argument feeds `y` to `p`. The data field `toLinearMap := (ideal_complement I).projection` keeps its 4.30 text and resolves through the alias. Its value is `rfl`-checked in `sameness/`, and the reference compile finds its data hash unchanged |

## Validation

- **Reference compile** (the strongest check: `reference-receipt.json`,
  `tools/reference_check.py`, `tools/DumpRef.lean.txt`, dumps in `reference/`).
  - What it compares: for each module, the reference is the base (4.30)
    source plus the approved `attribute [local instance 100]` line where the
    port adds it, at the same position. It is compiled under RC2 against this
    worktree's ported upstream. The port and the reference therefore share
    every import and option, and differ only in the edited lines.
  - Scope: the guarantee is relative to that upstream. Every module of the
    chain is judged against its own reference, so a hidden change in an
    upstream batch-3 module is caught at that module.
  - Constants: all 520 constants of the eight modules are dumped, with the
    217 compiler-internal ones included. The 303 declarations and every
    internal datum exist in both. The only constants on one side only are 5
    proof-generated Prop lemmas (`_proof_N`) of the port.
  - Statements: every declaration and internal datum has the identical
    64-bit type hash. That hash, unlike Lean's `Expr.hash`, covers binder
    names, binder info and metadata. So no statement moved, not even an
    explicit binder made implicit.
  - Data: every non-Prop definition, internal `_aux_N` ones included, has the
    identical data hash, computed with proofs erased. So no datum moved. The
    two flagged bodies are the only exceptions, because their 4.30 text no
    longer elaborates.
  - Instances and attributes: every constant has the same instance status
    and priority in both. Each module contributes the same number of entries
    to every persistent environment extension (instances, simp sets,
    reducibility and other attributes), so no hidden global instance or
    attribute was added. The documented exceptions are linter logs and
    module-use records; code generation in the flagged module, where a
    `sorry` body is computable; and per-constant tables, which may differ by
    the proof-generated lemmas.
  - Axioms: none of the port's 520 constants depends on an axiom beyond
    `propext`, `Classical.choice` and `Quot.sound`. None contains `sorry` in
    its type or value, theorem proofs included. `collectAxioms` reads the
    axiom table that Lean wrote into each `.olean`, so this check trusts the
    producing Lean. A reviewer's kernel replay of all 520 constants passed
    independently.
  - Load-bearing: `tools/run_compiled_mutants.py` compiles ten mutants, and
    all ten are rejected (`compiled-mutation-results.json`):
    - a swapped statement;
    - `stop` plus an indented `#exit`;
    - a changed definition value;
    - an indented instance that changes what an unchanged statement means
      while its pretty-printed text stays the same;
    - hidden global instances named `proof_1`, `match_1` or `_aux_99`;
    - an explicit binder made implicit;
    - a hidden instance in an upstream batch-3 module;
    - a global `simp` attribute added to an upstream lemma.
- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckCompactSimple`.
  `E8GeckCompactSimple` is the leaf of the batch's linear import chain, so
  the build covers all eight modules, batch 2 and batch 1.
  - The compile run, 2026-10-31 00:31:03Z to 00:34:13Z, built all eight
    modules from source. It reported `Build completed successfully (18261 jobs).`,
    exit 0 and 0 errors. The attempt that ran it did not record its command
    or environment. The wrapper's own sidecars in the worktree pin its
    target and result:
    `.last-build-output.target` is `PhysProof.Algebra.LieGroup.E8GeckCompactSimple`,
    `.last-build-output.exit` is `0`, and `.last-build-output` has the
    compile log's SHA-256.
  - The replay run, 00:40:29Z, recorded the command above. It was run on the
    same bytes, which `cb3714d1c` then committed. It replayed every module
    from Lake's trace-checked cache: exit 0, 0 errors, the same result line.
  - `build-receipt.json` has the full-log SHA-256 and the retained raw-log
    path of both runs, the owned sources' SHA-256 (equal to the source
    commit) and the package revisions. The raw logs are kept outside the
    repository, under `~/projects/PhysProof-scratch/claude-e8-rc2/batch3/`.
  - `build.log` and `build-replay.log` are filtered copies. They keep the
    PhysProof progress lines, the result and error lines, and every message
    block from the E8 component's modules, with or without a line:col prefix,
    verbatim. They drop `trace:` lines, other packages' progress lines and
    other PhysProof modules' messages.
- **Guards and axioms.** All 263 `assert_pure_kernel` guards in the eight
  files pass. `assert_pure_kernel` throws an elaboration error on any
  non-standard axiom, and the build has 0 errors. The 64 `#print axioms`
  outputs match the 64 `#print axioms` commands in the sources. All show
  `[propext, Classical.choice, Quot.sound]` or a subset. No owned module
  warns `declaration uses 'sorry'` or `using 'exit'`. No `sorry`, `sorryAx`,
  `admit`, `stop`, `native…`, `ofReduceBool`, `trustCompiler`, `axiom`,
  `#exit`, `implemented_by` or `@[extern` token was added. The axiom check
  over all 520 constants above covers what the source scans cannot.
- **Statement preservation against 4.30.** `preservation-receipt.json`,
  rerunnable with `tools/preserve.py`, reports `all_preserved: true`. It is
  gated on the reference receipt.
  - Every declaration header is identical to the base, and the
    `assert_pure_kernel` sets are identical.
  - All 303 declarations exist in the 4.30 build and in the port. All but
    two keep their 4.30 pretty-printed type. Each of those two has the same
    RC2 type hash as an RC2 compile of the unchanged original source, so it
    is notation drift only:
    - `adjoint_conjugation`: RC2 Mathlib prints `ContinuousLinearMap.comp` as `∘SL`;
    - the auto-generated `Subgroup.connectedComponentOfOne.congr_simp`: a universe name.
  - Definition bodies are compared after nesting-aware comment stripping.
    The only body changes are the two flagged respellings. One other body
    change, in `idealProjection`, is confined to its `map_lie'` field: its
    chunk is identical up to `map_lie' :=`. The only new top-level commands
    are the two `attribute [local instance 100]` lines.
- **Route check against 4.30.** `route-receipt.json` comes from
  `tools/route_compare.py` over `route/route-{v430,rc2-ported}.jsonl`, which
  `tools/RouteAll.lean.txt` emits once per toolchain. Private declarations
  are included.
  - Method: for each of the 296 declarations other than the seven `.eq_1`
    lemmas, compare the core constants of its type and value, i.e. what it
    is about rather than the instances it uses, between 4.30 and RC2.
    `ok: true`, and every difference is explained by a named RC2 cause. The
    first three causes require a witness; the last four are matched by their
    name patterns:
    - `LieRing.ofAssociativeRing`, 106 type/value sides. It is an instance
      in 4.30 and a def in RC2: locally restored in CompactAutomorphism and
      CompactDerivation, and reached through upstream terms in
      CompactComplexification and CompactSimplicity. Witness: it is in the
      4.30 instance set of the same side.
    - The type former `LieSubalgebra` as an argument of an RC2 instance
      route, 51 sides. Witness: `LieSubalgebra.instSetLike` newly in the RC2
      instance set.
    - The batch-2 approved basis parameter, which puts
      `E8GeckConstruction.Cartan` into `generators.h`, 7 sides. Witness:
      `generators` is in the 4.30 core set.
    - `setOf` → `Set.ofPred` (2).
    - `OpenPartialHomeomorph` now extends `PartialHomeomorph` (2).
    - The two flagged respellings (2).
    - `_aux_N` renumbering (1).
  - 50 non-auxiliary declarations have an RC2 type hash different from the
    RC2-compiled original; a 51st is an `.eq_1` lemma whose original type was
    `sorry`. That original was compiled against unported upstream modules,
    where the LieRing instance was missing.
    - For 36 of the 50, the route check finds a type-side cause above.
    - The other 14 have type-side core constants identical to 4.30. Their
      hash moved because of an artifact of that original compile: there,
      `CompactComplex`, `SplitComplex` and `ComplexAdjointEnd` came out as
      `Type u_1` instead of `Type`, which drags along the instances and maps
      built on them.
    - All 50 keep their 4.30 pretty-printed type, and the reference compile
      settles them exactly within RC2.
- **Source mutation test.** `tools/run_mutants.py` plants 11 source mutants
  (header, body and token checks; compiled-side mutants are above),
  and `tools/preserve.py` rejects every one while the other seven modules
  still pass (`mutation-results.json`). The mutants are:
  - a changed statement;
  - a changed body outside the flagged pair;
  - the flagged body with kernel and complement swapped;
  - a new top-level instance priority;
  - an added `sorry`;
  - a changed `idealProjection` data line, with and without the old line
    kept in a comment;
  - a removed guard;
  - `stop`;
  - an indented `#exit`;
  - code hidden after a decoy comment.
- **Limit of the cross-version comparison.** As in batch 2, the instance
  terms *inside* elaborated types differ between 4.30 and RC2 wherever
  Mathlib or Lean reprioritized instances. That is 269 of the 296
  declarations; for example, `AddCommMonoid` on `Space` is now found through
  the local `spaceLieRing`. These are definitionally equal, and a port cannot
  avoid them. So sameness across versions is judged on pretty-printed text
  plus core constants. Sameness within RC2 is judged on exact hashes,
  against the reference compile.
- **Limit: a constant redefined under the same name.** Text and
  constant-name comparisons cannot see an upstream constant whose
  *definition* changed while its name stayed.
  - The known case is `CartanMatrix.E₈`, in batches 1 and 2. In 4.30 it is
    the `!![…]` literal. In RC2 it is the deprecated
    `abbrev E₈ := E 8`, an if-formula that equals the literal by the theorem
    `CartanMatrix.E_eight_eq`, proved by `decide`, not by `rfl`. So
    statements that mention `E₈` are preserved up to that proved equation;
    batch 1's README records the change.
  - The eight batch-3 sources do not mention `E₈` (grep).
  - In this batch, the redefinition behind a changed body is the projection
    (`linearProjOfIsCompl` → `projectionOnto`). `sameness/` checks it
    directly, in both versions and through both arguments.
  - A reviewer found other upstream constants used in batch-3 statements or
    data whose definitions were rewritten under the same name. All look
    meaning-preserving on inspection, but none is proved equal here:
    - `Set` changed from `α → Prop` to a structure with `ofPred`;
    - `IsSimpleGroup`'s field now takes `[H.Normal]`;
    - `Subgroup.Normal` is now a class;
    - the bodies of `LinearMap.comp`, `starRingEnd` and `Subgroup.center`
      were rewritten.

## Scientific limits

This batch carries over:
- the compact real form of E8 and its complexification;
- the simplicity of the compact Lie algebra and its automorphism group;
- the derivation and exponential identification;
- the local slice from the inverse function theorem, and the simplicity of
  the compact group.

It proves nothing new. No admission changes. Most deprecation warnings are
untouched, which keeps the diff minimal: for example `TensorProduct.induction_on`,
the `Submodule.IsCompl.*` lemma aliases and most `ContinuousLinearMap.*_apply`
aliases. The four alias swaps marked optional above are the exceptions. The
rest are a hygiene follow-up, not an error.

## Follow-up

- Proposed integration order: batch 1, batch 2, then this batch.
- Forward compatibility, for the integrator. Some data still compiles only
  through deprecated Mathlib names. It works now with warnings and will
  break when the aliases are deleted:
  - in this batch, the data of `idealProjection`, through
    `Submodule.IsCompl.projection`, and of `kernelProjection`, through
    `Submodule.linearProjOfIsCompl` (both deprecated since 2026-05-04).
    Respelling them would be two more definition-body changes for Mischa's
    review, so they are left verbatim.
  - in batches 1 and 2, `CartanMatrix.E₈` appears in the statements or data
    of 10 declarations: E8CartanGeometry `cartan`, `integer_det`,
    `integer_isUnit` and an `example`; E8SimpleBase `cartan_matrix`;
    E8GeckConstruction `treeSign_conjugation`, `complementary_cartan_det`
    and `actual_cartan_matrix`; E8GeckContravariantForm `finiteGram`; and
    E8GeckRootIdentification `simple_root_pairing`. The original E8
    session's critic listed these.
  - In this batch's own proofs, 43 deprecated names remain, plus the 2 in
    data above (45 deprecation warnings in the compile log). Those in proofs
    are hygiene only.
- Six newer E8Geck modules were submitted by Codex but are not yet on the
  candidate: CompactCartan, CompactManifold, CompactMaximalTorus,
  CompactTangent, CompactTorus and CompactTorusCentralizer. They will need
  the same `Cartan`/`generators` API, and the same local LieRing instance
  where they bracket operators.
- The honesty reservation `claude-honesty-docstrings-2026-10-26` was left
  untouched.
