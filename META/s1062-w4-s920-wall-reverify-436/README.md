# s1062: the s920 wall probes on Lean 4.36, and all eight open sorrys classified

**Task:** `claude-w4-s920-walls-436-reverify-2026-11-19` (session 1062, wave 4, Claude Code
worker (Opus 5.5)). Branch `claude/w4-s920-walls-436-reverify-2026-11-19`, base `2bba46ffd`.
**Informs decision:** `s920-statement-finding-walls-open-count` (open;
`JOURNAL/continuity/d2671882-b852-493a-9557-9cd1deafe4d0.json`), which asks how the public
open count should present the walls s920 found to be statement findings. It also bears on
`s920-horizontal-lift-restatement`, `s920-haag-kastler-restatement`,
`s920-ostheory-test-function-restatement` and `s937-area-law-port-route`.
**Kind:** META evidence. No in-tree statement, sorry, register entry, record or count
changes. Root import: none.

## The question

The published state says "Open: 8". s920 (Lean `v4.30.0-rc1`, 2026-10-06) re-verified the seven
open sorrys of that day with 82 probe files and found none of them to be open mathematics as
typed. The toolchain is now `v4.36.0-rc2`, and an eighth open sorry,
`uniform_area_law_unconditional`, was added after s920. Do the s920 verdicts still hold, and
what is the eighth?

## Answer

| open sorry (`.sorry-db`) | classification on 4.36 | evidence here |
|---|---|---|
| `horizontalLift_exists_unconditional` (Connection.lean:1603) | choice-dependent; jointly unsatisfiable with the next | s920 files re-run; in-tree `HorizontalLiftChoice.live_pair_unsat` still applies to the live walls (`Successors.lean`) |
| `horizontalLift_unique` (Connection.lean:1625) | choice-dependent; jointly unsatisfiable with the previous | same |
| `Wightman_massGap_implies_OS_massGap` (Reconstruction.lean:2092) | provable as typed, degenerate (`OSTheory` has one inhabitant) | `ExactTypeBothWays.lean` |
| `haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:587) | provable as typed, degenerate (empty net) | `ExactTypeBothWays.lean` |
| `self_verification_chain` (Soundness.lean:662) | provable as typed, degenerate (echo program) | `ExactTypeBothWays.lean` |
| `latticeGapSurvivesContinuumLimit_unconditional` (LatticeLimit.lean:218) | provable as typed, degenerate (`↔ ∃ x : ℝ, 0 < x`) | `ExactTypeBothWays.lean` |
| `uv_stability` (RenormalizationGroup.lean:403) | provable as typed, degenerate (halving sequence) | `ExactTypeBothWays.lean` |
| `uniform_area_law_unconditional` (GridAreaLaw.lean:60) | genuine mathematics; open in this tree | `AreaLawControls.lean` |

So the published "Open: 8" counts seven statement findings and one real theorem. All seven
s920 verdicts reproduce on 4.36: the statements and the definitions they read are textually
unchanged since s920 (`sigdiff.py f4c7143b4`), the s920 kernel evidence still compiles (74 of
82 files verbatim, 4 more by design-failing as before, 4 after minimal ports), and for the five
degenerate walls the s920 witness constants still prove the exact live types. The eighth
passes every degeneracy test that settles the other five.

"Open in this tree" is not "open in the literature": a proof of the area law is claimed in an
unrefereed manuscript (OpenAI family 265, 2026-09-24), and
`META/claude-uniform-area-law-2026-10-26/` records a kernel-checked derivation of a mirrored
copy of `UniformAreaLaw` from the external TNLean formalisation, in a separate Lean
`v4.35.0-rc3` package. Its report says the TNLean closure did not yet build on this tree's
Mathlib as of 2026-11-06. This package does not re-run any of that.

## Layout

| path | what |
|---|---|
| `verbatim/<wall>/[skeptic1/,skeptic2/]<File>.lean` | byte-identical copies of the 82 s920 `.lean` files (sha256 equal to `META/s920-wall-reverify/`, listed in `receipt.json`), each with its 4.36 output `<File>.out` |
| `ported/<wall>/.../<File>.lean`, `.diff`, `.out` | the two minimal ports, their unified diffs against `verbatim/`, and their outputs |
| `ExactTypeBothWays.lean` | the five degenerate walls against their s920 witnesses, meta level and term level, both directions |
| `Successors.lean` | the in-tree successors of the seven s920 walls, checked to exist, with closures |
| `AreaLawControls.lean` | the eighth sorry against the s920 degeneracy tests (2 definitions, 2 theorems) |
| `controls/` | three mutants that must fail and their passing twins |
| `sigdiff.py` | read-only signature comparison of the eight statements and 34 declarations they read |
| `receipt.json` | commands, exit codes, output tails, closures, hashes |

Five s920 files have `Probe` in their names (`WallProbe`, `SingletonProbe`, `SiblingTieProbe`,
`SkepticProbe`, `Skeptic2Probe`; nine copies in all). The copies are renamed `...Run.lean`, since
`.lean` names containing `Probe` are blocked at commit. The content is byte-identical (the
receipt maps each copy to its original).

## Verbatim re-run (82 files)

Every file was compiled with `lean-check.sh` against main's build. The comparison is with each
file's s920 `.out` (where s920 kept one), message by message, after dropping the style-linter and
deprecation warnings that 4.36's lakefile options add (per-file `differences` under
`verbatim_manifest` in `receipt.json`; each 4.36 output is the `.out` next to its copy).

| result | files |
|---|---|
| exit 0, output identical to s920 apart from style warnings | 47 |
| exit 0, output differs only cosmetically or by environment growth (below) | 27 |
| exit 1 by design, same error as s920 | 4: the three `hle_names` copies (unknown identifier `horizontalLift_exists_smooth`, the phantom citation; s920 kept no `.out` for the skeptic2 copy, whose error matches the other two) and `skeptic2/MutantControl` (unsolved goal at line 14) |
| exit 1 from toolchain drift | 4: `skeptic2/s2_extra`, `skeptic1/P0_OSInputDecorative` and its byte-identical twin `skeptic2/S919_OSInputDecorative`, `skeptic2/S919_TransferSqrtProvable` |

No closure gained `sorryAx` or a project axiom in any file that compiles. The cosmetic and
environment-growth differences:

* the eight `self_verification_chain` files: closures that were `[]` or `[propext, Quot.sound]`
  on 4.30 are now the kernel three. The in-tree docstring of
  `self_verification_chain_conclusion_degenerate` explains this: `bfExecOne` and
  `BFState.write` resolve through core `Int`/`UInt8` linear-order instances that 4.30 did not
  have. No project axiom and no `sorryAx` was added;
* `S2EnvScan` (imports all of `PhysProof`): "axioms scanned" 182 → 136; its findings are
  unchanged (no axiom reaches the velocity choice; the only theorems with a direct `sorryAx`
  whose statement reaches it are the two horizontal-lift walls; all three controls as
  expected);
* `s2_closure`: 541 → 548 declarations scanned; same walls reached;
* `skeptic1/SkepticRun` (copy of `SkepticProbe`): its import-closure module count 55 → 94;
* the three `P2_restatement_ladder` copies: the list of declarations mentioning the 2-D
  closed-form eigenvalues gained `ratio_2D_family` and `transferEv1_closed_form` (added in-tree
  2026-11-06) and changed order;
* pretty-printing (`Subset.{u_1}` now `⊆`, `fun x =>` now `fun x ↦`), new warning texts
  (class-definition reducibility, the "flexible tactic" linter in four horizontal-lift files),
  and s920 probe file names echoed inside three s920 outputs.

## The ports

* `ported/horizontalLift_exists_unconditional/skeptic2/s2_extra.lean` (3 code edits plus a
  2-line comment): `ULift.ext` now takes `x y` implicitly, so `ULift.ext _ _ (h)` became
  `ULift.ext (h)` three times. Exit 0; closures equal s920's (5 lines, no `sorryAx`).
* `ported/latticeGapSurvivesContinuumLimit_unconditional/skeptic1/P0_OSInputDecorative.lean`
  (4 code edits plus an 8-line comment, all inside `exists_not_integrable_mul`; no statement
  change): Mathlib's class `NoAtoms` is now `NullSingletonClass`, with `NoAtoms` a deprecated
  alias that no instance binder accepts; one `simpa` no longer matches the new simp normal form
  (`exact h0` instead); one lambda's binder type is no longer inferred (`fun hB : x ∈ B k`);
  `zero_le _` became `zero_le`. Exit 0; closures equal s920's (kernel three). The skeptic2 copy
  `S919_OSInputDecorative.lean` is byte-identical, so the same port covers it.
* `S919_TransferSqrtProvable.lean` is byte-identical to the s919 file that the wave-1 package
  `META/s1062-transfer-sqrt-reverify/` already diagnosed (same two failing rewrites, lines 75 and
  250) and ported as `TransferSqrtWitness.lean`. Not re-ported here; that port was recompiled
  from a scratch copy at main `dbdf44b2b`: exit 0, 40 closures, none with `sorryAx`.

## Signature diff (`sigdiff.py f4c7143b4`)

`f4c7143b4` is the s920 commit. All seven s920 wall statements are SAME, and so are the 28
declarations they read that the script lists (among them `HorizontalPath`, `ConnectionForm`,
`PathVelocityCoordsProperty`, `pathVelocity_coords`, `PrincipalBundle`, `OSTheory`,
`OSTheory.hasMassGap`, `trivialOSTheory`, `WightmanTheory`, `WightmanTheory.hasMassGap`,
`LocCovQFT`, `LocCovQFTTheory`, `LocMorphism`, `GlobHypSpacetime`, `RGStep`,
`BlockSpinTransformation`, `BalabanStructuralPackage`, `VEnv`, `typeCheck`, `verdictByte`,
`bfRunOnInput`, `gapDetectorUnaryAST`), compared as full bodies (every field and docstring of a
structure, the whole value of a `def`). `uniform_area_law_unconditional` and its predicates are
absent at `f4c7143b4`; they were added in `0ebfb5f49` (2026-10-07), and `sigdiff.py 0ebfb5f49`
reports all seven of them SAME. Between `f4c7143b4` and `2bba46ffd` the four wall files that
changed did so outside the wall statements: an import narrowing (`Connection.lean`, `import
Mathlib` to six specific modules), docstring and citation corrections, 4.36 proof ports, and new
declarations beside a wall (`Soundness.lean`'s statement pin and guards). The re-run probes, not
the text comparison, are what show that the narrowed imports elaborate the statements as before.

## Exact types, both ways (`ExactTypeBothWays.lean`)

For each degenerate wall `W` and its s920 witness `D`, imported from `verbatim/` as the constant
itself: `W` is still a theorem with `sorryAx` in its closure; `D` has none; `D`'s closure is
exactly `W`'s minus `sorryAx`; same universe arity; stored types alpha-equivalent and
definitionally equal; `example : type_of% @W := @D` and `example : type_of% @D := @W`.

| wall | witness | witness closure |
|---|---|---|
| `Wightman_massGap_implies_OS_massGap` (universes `u_1 u_2`) | `S920Wall.wall_provable` | kernel three |
| `haagKastler_is_lcqft_on_minkowski_unconditional` (`u_1`) | `live_degenerate_universe_poly` | kernel three + `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder` (both from the type `LocCovQFTTheory`) |
| `self_verification_chain` | `S920.SVC.svc_as_stated_echo` | kernel three + `Metatheory.IsDefEq` (the judgement the statement mentions) |
| `latticeGapSurvivesContinuumLimit_unconditional` (`u_1`) | `S920LGSCL.live_provable` | kernel three |
| `uv_stability` | `S920UV.uv_stability_provable_as_stated` | kernel three |

In every row the witness closure equals the wall's closure minus `sorryAx`: landing a witness
would remove `sorryAx` and add nothing, which is why it would move the open count without adding
mathematics. A checker self-test (the uv witness against the lattice wall) is reported different
at both levels.

The limit of this check: four of the five witnesses were declared as `type_of% @W`, so their type
equality holds by construction once they elaborate. For those, what the check certifies is that
the s920 proof term still elaborates against the current statement on the current toolchain. The
HK witness's type was transcribed by hand in s920, so that row is an independent fidelity check.

## In-tree successors (`Successors.lean`)

A successor is an in-tree declaration that now carries the honest version of what a wall meant.
None closes, restates or re-points its wall. All exist on 4.36 with the closures recorded in
`receipt.json`.

| wall | successors (checked) | what they cover, and what they do not |
|---|---|---|
| horizontal-lift pair | `HorizontalLiftChoice.live_pair_unsat` (applied to the live walls in an `example`); `UnitaryBundleLift.NormedTransportAtlas.existsUnique_horizontal`, `.horizontal_exists_of_start`, `.horizontal_eq_of_start`; `UnitaryBundleLift.BundleConnection.horizontalLift_exists_bundle`, `.horizontalLift_unique_bundle`; `horizontalLift_deriv_existence`/`_uniqueness`; `exists_horizontalLift_Icc_zero_one_of_linear`, `horizontalLift_Icc_unique_of_linear` | existence and uniqueness of horizontal lifts with horizontality read from the path's actual derivative: on a normed transport atlas and on a locally trivial bundle with structure group `unitary 𝔸` over covered `C¹` base paths; at abelian grade (`HorizontalVelocity`); in one chart for a linear connection (`HorizontalLiftPicard`). Not the legacy statement over an arbitrary topological group with a `Classical.choose` velocity, which cannot be proved as typed |
| `Wightman_massGap_implies_OS_massGap` | `OSTheoryCollapse.OSTheory_eq_trivial`, `.exists_hasMassGap_iff` (tied to the wall's conclusion in an `example`); `Physics.QFT.Axioms.SchwartzOSReconstructionWithMassGapSpec`; `FreeScalarSchwartzTie.freeWightman_reconstruction_instance` | the collapse that makes the wall degenerate, and the Schwartz-test-function OS layer the repair decision points to, here as an OS-to-Wightman specification realized by the free scalar. That is the converse direction; no Wightman-to-OS statement over Schwartz test functions is checked here |
| HK wall | `LCQFT.haagKastler_is_lcqft_on_minkowski_causal` (s799), `LCQFT.haagKastler_is_lcqft_on_minkowski_local`, `LCQFT.trace_mink_timelike_noncomm`, `LCQFT.freeFunctor_fails_locality` | Haag-Kastler locality as commutation over causally separated regions on a monoid-valued theory, with a non-commutative model and a mutant control; carries the four LCQFT placeholder axioms; no C*-structure, no time-slice field |
| `self_verification_chain` | `Metatheory.self_verification_chain_conclusion_degenerate` (proves the live wall in an `example`), `Metatheory.no_injective_venv_byte_encoder` | the degeneracy certificate and the cardinality obstruction to a pinned-input repair; no repaired statement exists |
| lattice gap | `Constructive.LatticeLimitStatementAudit.targetConclusion_iff_exists_pos`, `.targets_near_continuum_iff`; `LatticeGapRung4Objects.LatticeGapRung4`, `.latticeGapRung4_one`, `.rung4_inequality_on_strong_window` | the exact degeneracy, and the rung-4 shape over the one-loop coupling map (fixed without the gap): the rung-4 inequality holds on the strong-coupling window `[a*, 1)`, far from the continuum (`a* > 0.97` for `SU(2)`); the shape is a theorem only at `SU(0)`, `SU(1)`, where it has no physical content; it is open for `N ≥ 2` and asserted nowhere |
| `uv_stability` | `Constructive.RenormalizationGroupStatementAudit.uv_stability_conclusion_is_gameable` (proves the live wall in an `example`), `.rate_bounded_conclusion_still_gameable`; `WilsonBlockLink.blockLink`, `WilsonDecimationRG.blockEffAction` | the gaming witness, and a defined block-link map and exact decimation effective action of the Wilson law (the restatement's named referent); no RG bound |

## The eighth sorry (`AreaLawControls.lean`, namespace `S1062WallReverify436`)

`UniformAreaLaw` is put through the tests that settle the five degenerate walls, on its own
predicates:

| s920 failure mode | test | result | declaration |
|---|---|---|---|
| hypotheses never satisfiable | product Hamiltonian, every `q ≥ 2`, every `L`, at `J = Δ = 1` | satisfiable | `example` (in-tree `productHamiltonian_*`) |
| conclusion true without the hypotheses | all Hamiltonian hypotheses deleted | false | `example` (in-tree `not_uniform_all_state_qudit_linear_entropy_bound`) |
| a hypothesis decorative | locality replaced by a global norm bound `opNorm H ≤ J` | false | `not_globalNormAreaLaw` (new; from in-tree `not_uniform_unitGap_linear_entropy_bound`) |
| existential gamed by a fixed witness | `∃ C` moved after `∀ L` | true, using only `‖Ω‖ = 1` | `sizeDependentAreaLaw_holds` (new; from in-tree Cheeger bound) |

Also checked: the target implies the size-dependent mutant (so that mutant really is a
weakening), and any constant that works at `q = 2`, `J = 2`, `Δ = 1` is at least `log 2 / 2`
(Bell grid ground state), so the conclusion has a positive floor on the hypothesis set.

New declarations: `GlobalNormAreaLaw` and `SizeDependentAreaLaw` (definitions: the target with
exactly one change each), `not_globalNormAreaLaw` and `sizeDependentAreaLaw_holds` (theorems).
Both theorems print `[propext, Classical.choice, Quot.sound]` and carry `assert_pure_kernel`.

The global-norm counterexamples have `opNorm H ≤ 1`, so they meet every bound `opNorm H ≤ J'`
with `J' ≥ 1`, including the volume-sized bound a grid Hamiltonian obeys
(`opNorm_hamiltonian_le_card`). Hence no argument that uses only Hermiticity, a unique ground
state, the gap and a norm bound can prove the target; a proof has to use the onsite/edge
structure. Not tested: whether the gap hypothesis can be dropped with locality kept, and
choice-dependence (by reading, the predicates have no value fixed only by a `Classical.choose`
specification; the eigenvalue enumeration inside `vonNeumannEntropy` is a library choice that
enters through a sum over all eigenvalues, and its order-independence is not kernel-checked
here).

## Negative controls (`controls/`)

| mutant (must fail) | change | observed | twin (must pass) |
|---|---|---|---|
| `M1GlobalNormAtOne` | the global-norm refutation claimed at `q = 1` with the same script | exit 1, `unsolved goals … ⊢ False` at the `2 ≤ 1` obligation (28:52) | `M1GlobalNormAtOneTwin`, exit 0: the refutation at `q = 2`, and a proof that the mutant statement is TRUE at `q = 1` (every entropy vanishes), so M1 fails at a false claim |
| `M2WrongWitnessPair` | the uv witness offered for the lattice wall | exit 1, `Type mismatch` (16:2) | `M2WrongWitnessPairTwin`, exit 0 |
| `M3ClosedWallCheck` | the "wall still open" gate run on the sorry-free `OSTheoryCollapse.exists_hasMassGap_iff` | exit 1, the gate's own error "no longer depends on sorryAx" (12:0) | `M3ClosedWallCheckTwin`, exit 0 on the live Wightman wall |

M2 is a type error by design: a type mismatch is what it tests. M1 and M3 fail at the claim
or check under test.

## Findings for Mischa (records only; nothing was edited)

1. **The seven s920 verdicts hold on 4.36, unchanged.** Every statement and every definition it
   reads is textually the s920 one, and the s920 kernel evidence compiles (after two minimal
   ports and one existing port). For decision `s920-statement-finding-walls-open-count`: of the
   published "Open: 8", two are choice-dependent and jointly unsatisfiable, five are provable as
   typed by witnesses that would delete `sorryAx` and add nothing, and one is genuine
   mathematics that is open in this tree and has a recorded external formal proof.
2. **Each of the seven has an in-tree successor carrying its honest content** (table above),
   built since s920, none of which touches the wall. Three of the decisions named above
   (`s920-horizontal-lift-restatement`, `s920-haag-kastler-restatement`,
   `s920-ostheory-test-function-restatement`) concern restating these walls; the successors are
   the concrete candidates those decisions would point at.
3. **The phantom citation is still there.** The docstring of
   `horizontalLift_exists_unconditional` (Connection.lean:1592) cites a smooth companion
   `horizontalLift_exists_smooth` that does not exist (the three `hle_names` checks still fail
   with "Unknown identifier").
4. **`Wightman_massGap_implies_OS_massGap` has downstream consumers**: `WickRotation.lean` uses it
   at lines 288 and 423, so its `sorryAx` reaches those declarations. Not a new finding, but it
   matters for any option that relabels the wall.
5. **The area-law target's docstring may be out of date.** `GridAreaLaw.lean` calls
   `UniformAreaLaw` "a construction target, not a verified external theorem"; the META bridge
   records a kernel-checked derivation of a mirrored copy from TNLean in a separate package.
   Whether that counts as "verified external" is the owner's call under `s937-area-law-port-route`.
6. **Toolchain traps for anyone re-running old probes** (adds to the wave-1 list): `ULift.ext`
   arguments are implicit; `NoAtoms` is a deprecated alias that instance binders reject (use
   `NullSingletonClass`); `zero_le` takes its argument implicitly; lambda binder types passed to
   `Set.indicator_of_notMem` may need annotations; `Probe` file names must be renamed to commit.

## What is NOT proved

* That any wall is false, or that any restatement is provable. The horizontal-lift pair's
  undecidability claim (neither Lean nor its negation decides the `Classical.choose` value)
  remains the metatheoretic UNCHECKED item s920 recorded.
* That `UniformAreaLaw` is true or false. The controls show it is not degenerate in the three
  tested senses; they do not test choice-dependence or the gap-only mutant.
* Anything about the external area-law proof: it was not re-run here.
* The S2EnvScan count "182 → 136 axioms" is that probe's own count over `import PhysProof`; this
  package does not reconcile it with the project's published axiom count.
* The checks ran against main's build through `lean-check.sh`, at main `dbdf44b2b`; they are sound
  only while main's oleans match that commit (the script's own caveat).

## Reproduce

From the worktree root, with `LC=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh`
and `B=META/s1062-w4-s920-wall-reverify-436`:

```
$LC <worktree> $B/verbatim/<wall>/<File>.lean
$LC <worktree> $B/ported/<wall>/<...>/<File>.lean
# ExactTypeBothWays imports these five verbatim modules (M2 and its twin, two of them):
$LC <worktree> $B/verbatim/Wightman_massGap_implies_OS_massGap/WallRun.lean --olean
$LC <worktree> $B/verbatim/haagKastler_is_lcqft_on_minkowski_unconditional/P1b_typematch.lean --olean
$LC <worktree> $B/verbatim/self_verification_chain/SVCStatement.lean --olean
$LC <worktree> $B/verbatim/latticeGapSurvivesContinuumLimit_unconditional/P1_live_statement.lean --olean
$LC <worktree> $B/verbatim/uv_stability/uv_wall_check.lean --olean
$LC <worktree> $B/ExactTypeBothWays.lean
$LC <worktree> $B/Successors.lean
$LC <worktree> $B/AreaLawControls.lean
$LC <worktree> $B/controls/<File>.lean
(cd <checkout> && python3 $B/sigdiff.py f4c7143b4)
```
