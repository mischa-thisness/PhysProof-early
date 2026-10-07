# VERIFY: s920 cache-defect reach measurement

Verifier: independent re-check, 2026-10-06 19:30-19:56 MDT. Read-only on tracked files. Every
artefact is under `verify/`. Probes were run only through `META/s920-wall-reverify/probe.sh`.

## Verdict: SUPPORTED, with two refinements

The headline claim holds against an instrument that shares no code and no algorithm with the
measured one:

- No project axiom and no `sorryAx` is missing from any cached closure in the current build.
  That is 0 of 780 787 constants.
- Exactly 1322 constants under-report, and each one loses only kernel-three axioms. 15 of them
  are in PhysProof.
- The defect really exists, and the measured control really triggers it.

The two refinements, both about the hash-order hazard, not the current state:

1. **The exposed set is larger than "3 constants".** The three inductive exposure points are
   confirmed. A fourth SCC member, the constructor `LCQFT.LocCovQFTTheory.mk`, is also exposed,
   because its field type `LocCovQFT` is itself exposed. Full4 misses it because its
   `direct(m)` counts a successor SCC's TRUE closure as safe. In total 36 constants (16 of
   them theorems) can lose a project axiom if the export order re-rolls. `sorryAx` exposure,
   which Full4 did not measure, is 0.
2. **No existing guard line can be fooled silently by a re-roll today.** The 36 exposed
   constants carry 11 guard lines on 7 targets. Every one is either `assert_no_sorry`, which
   ignores these axioms, or `assert_uses_axiom_matching`, which fails loudly on a loss. That
   loud failure is the s919 flip.
   - The silent risk is in two places: future negative guards (`assert_pure_kernel` /
     `assert_not_axiom*`) on these constants or their new dependents, and the
     `collectAxioms`-based reporters `Util/AxiomCarriers.lean` and `AxiomCooccurrence.lean`.
   - Exposed theorems include `LCQFT.relative_cauchy_evolution_unconditional`,
     `LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional`, `ml_axiom_predicts_action_datum_in_Ici`
     and `InformationThermodynamics.margolus_levitin_action_lower_bound`. The full list is in
     `verify/out/full/v2-exposure.tsv`.

## 1. Instrument review (tools/Uncached.inc.lean, probes/Full2-4)

**Cache-free: yes.**
- `edgesOf`, `run`, `Graph.bfs` and `bfsByName` read only `env.checked.get` (`Kernel.Environment.find?`).
- `collectAxioms` and `exportedAxiomsExt` appear only in docstrings.
- In the probes, `collectAxioms` is called for the cached side of the census.
- The site-view model calls it for imported constants, which is intentional: that is what a
  guard site reads.
- The probe is a non-module file, so `processHeaderCore` imports at `OLeanLevel.private`. I
  checked this in `Lean/Elab/Import.lean:52-58` of the toolchain. All bodies are in the kernel
  env, and all 182 axioms reached are genuine `axiom` declarations: no theorem shows up as a
  stub.

**Edge set: same as `collect`.** I compared it line by line with
`~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/src/lean/Lean/Util/CollectAxioms.lean`:
- axiom: itself + type;
- def/thm/opaque: type + value (so opaque values are included);
- ctor and rec: type;
- inductive: type + ctors;
- quot: none.

Two constructs are not separate edges:
- Projections are ordinary defs.
- Instances are ordinary constants.

`collect` does not follow these four edge kinds:
- ctor -> inductive;
- inductive -> recursors and mutual siblings;
- recursor -> reduction-rule constants;
- `Expr.proj` struct names. These are not constants for `getUsedConstants`.

Full3 tested the first two on PhysProof. I tested all four (V2): adding them changes the
non-kernel-3 closure of 0 constants anywhere in the environment. The struct-name scan covered
1087 PhysProof constants with 1090 `proj` struct names.

**Tarjan code read.** The iterative Tarjan is correct:
- Parent `low` is updated after a child finishes.
- An SCC's members get their `comp` set before its value is formed.
- Every successor outside the SCC is already finished.

## 2. Controls

**Re-run of the measured control.** I ran `verify/probes/ControlRerun.lean` with only the output
paths changed, against the same `control/olean/CacheDefectScratch/A.olean`.
- `ControlRerun.out` is byte-identical to `probes/Control.out`: 119 under-reports, 28/122 real
  guards fooled.
- The guards TSV is identical.
- The closures TSV differs only in the probe's own module name.
- Directly: `CtlS33` caches EMPTY while `CtlS33.mk` caches `ArisesCtl`. `uf` caches EMPTY while
  its true set is {ArisesCtl, hAx0}. So the control does exercise the sentinel defect.
- My instrument on the same module (`verify/probes/VOnA.lean`) gives 91 scratch-module losses,
  with names and sets identical to `control/control-closures.tsv`. It also gives 544
  Lean-core kernel-3 losses, matching FullDry: Init 17, Std 117, Lean 410.

**New independent control** (`verify/tools/gen_vcontrol.py`). Two real oleans:
`VerifyScratch.B`, and `.C`, which imports B. The ground truth is fixed by construction from
names, not computed by any closure algorithm. Results (`verify/probes/VControl.out`):

| channel | cached losses | real guards fooled |
|---|---|---|
| `VQ` structs, field `SorryP := sorry`, raw-proj triggers | 19/30 types | `assert_no_sorry` + `assert_pure_kernel` PASS on 19/30 imported `cQ` and 19/30 local `dQ` |
| `VN` nested (`inner : VS`) | 1/20 | 1/20 imported, 1/20 local |
| `VK` class with axiom field | 1/20 | 1/20 imported, 1/20 local |
| `VI` 3-ctor inductive, axiom in 3rd ctor | 0/20 types, 39/40 sibling ctors | 0 |
| `VS` plain structs, no trigger | 0/60 | 0 |

- My instrument finds the by-construction axiom on all 3093 scoped constants (0 misses).
- Every one of the 120 losses lies inside my computed exposed set (760 pairs).
- The `sorryAx` channel and propagation through a SECOND module's export (imported `cQ/cN/cK`
  theorems) are both live. The measured control did not test either.

## 3. Independent full census (verify/probes/V1Full.lean, 3:10, rc=0)

The algorithm is different by design:
- one reverse BFS per axiom over the reversed edge relation (30 436 023 edges);
- no SCCs and no memo;
- stamp arrays only.

Population: 780 787 kernel constants. These equal the elab-env constants: 0 absent and 0
dangling successor names. The 5-constant difference from the measured run is probe-local
`META.*` decls.

| quantity | measured | verify |
|---|---|---|
| truth ⊋ cached | 1322 | 1322 |
| cached ⊄ truth | 0 | 0 |
| missing a non-kernel-3 axiom / sorryAx | 0 / 0 | 0 / 0 |
| PhysProof under-reports | 15 | 15 (same names) |
| per-prefix counts | Mathlib 497, Lean 410, Aesop 241, Std 117, Init 17, PhysProof 15, Batteries 14, ProofWidgets 11 | identical |

`verify/tools/compare.py` compares the two runs row by row. Among non-META rows, 0 names appear
in only one run. For every shared name, the missing, cached and truth sets are all identical.

**Witness chains.** For each under-report (X, a), V1 finds a forward path to a node whose
CACHED set holds `a`. Since `collect` only adds axioms it reached, cached ⊆ truth, so each chain
proves the loss without trusting either instrument's truth.
- 2597 of 2597 (X, a) pairs have such a chain.
- Chain depths: 1 (962), 2 (1186), 3 (97), 4 (241), 5 (105), 6 (6).

The named controls agree. `it_from_bit` and `Awareness.physproof_isAware` have cached = truth.
The four s919 inductives cache EMPTY, while their constructors cache the kernel-3 set.

**Guards.** No closure guard's pattern names a kernel-3 axiom. I checked the patterns in
`guards.tsv`: they are 11 distinct PhysProof axiom names. Every imported entry is complete for
non-kernel-3 axioms, so no guard verdict can differ from the truth at its site or in the final
env. This holds whatever the guard extraction found.
- My own line-start count over `PhysProof/` + `PhysProof.lean` at HEAD gives 4095/2489/123/4/3.
  The measured counts are 4092/2487/125/4/3.
- The difference comes from comment stripping. It does not affect the verdict.

## 4. Exposure (verify/probes/V2Full.lean, 3:18, rc=0)

**Definition.** A constant x is robust for axiom a iff some path from x to a uses only
inter-SCC edges. Proof sketch: an inter-SCC edge can never hit the `#[]` sentinel of an
in-progress ancestor. Induction then shows every memoised value of x contains a, under any
order. So exposed(a) = reach(a) \ robust(a) is a superset of what a re-roll can lose. It is
validated on the control: every loss is exposed.

**Method.** SCCs come from Kosaraju (not Tarjan), run on the 953 constants that reach any
non-kernel-3 axiom.

**Results:**
- 3 SCCs of size 2 among those 953 constants.
- Exposed pairs: `ArisesFromOrthogonalizingEvolution` 14, `CausallyConvexM.placeholder` 22,
  `PreservesOrientationM.placeholder` 22. These make 36 distinct constants.
- `sorryAx` reaches 97 constants, all of them robust.
- All exposed constants cache correctly today: 0 missing.

## 5. Hand spot-checks (verify/probes/Spot.out, Spot2.out)

**Random under-reports** (Python `random.seed(920)` over `full/census-discrepancies.tsv`). Each
was confirmed with `#print axioms` along a chain whose edges were checked in the kernel env.

| entry | `#print axioms` | why truth ⊋ cached |
|---|---|---|
| `Lean.Elab.Structural.RecArgCandidates` | none | its constructor `.mk` gives K3 |
| `Lean.Meta.Grind.SplitCandidateWithAnchor` | none | `.mk` gives propext |
| `TopologicalAddGroup.IsSES.isClosedEmbedding` (Mathlib thm) | [propext] | its type mentions `Topology.IsClosedEmbedding` (none), whose `.mk` gives K3 |
| `CategoryTheory.ShortComplex.RightHomologyData.H` | none | `RightHomologyData` (none), whose `.mk` gives K3 |
| `Aesop.GlobalRuleSet.modifyBaseM` | [propext, Quot.sound] | `GlobalRuleSet` and `.mk` cache [propext, Quot.sound]; `.mk`'s type mentions `Simp.Simprocs` (none), whose `.mk` gives choice |

The last row is a two-level propagation of a partial entry.

**Random guarded targets** (same seed over `full/guards-verdicts.tsv`):
- `LatticeRectangle.not_hits_le_one_wrapped`
- `BorelPVM.inner_unbOpB_y_offdomain_witness`
- `signal_fraction_bracket`
- `ProjectionValuedMeasure.evenSampleSymbol_norm_le`
- `UnboundedOperator.le_adjoint_adjoint`

For all five, cached = K3 = my truth. No direct successor holds an extra axiom, and none of them
appears in the V1 discrepancy list.

## 6. Residual limits

- **Shared edge definition.** Truth is defined by `collect`'s edge relation. I tested four
  extra edge kinds (section 1). Not tested:
  - literal types (`Nat`/`String`), which can bring in at most kernel-level axioms;
  - `implemented_by`/`extern`, which are compiler trust, not kernel closure.
- **Valid only for the current oleans.** The census holds for PhysProof.olean 18:11,
  MathLibDebt 18:10 and LCQFT 17:45, built from HEAD 50f5f1589. These were unchanged through
  the verify run.
  - Two newer oleans exist from another session's untracked modules:
    `HorizontalLiftChoice` and `OSTheoryCollapse`, built at 19:09. HEAD's `PhysProof.olean`
    does not import them, and the PhysProof constant count is 29 191 in both runs.
  - Any rebuild of an exposed module re-rolls the hash order, so the census must be re-run.
    V1Full + V2Full together take about 3.5 min of wall time.
- **Off-task request.** The relayed user request, keeping header stats, progress and roadmap
  up to date, is not addressed by this read-only verify. No tracked file was changed.

## Files

- `verify/tools/V.inc.lean`: the instrument.
- Probe bodies: `V1.body.lean`, `V2.body.lean`, `VC.body.lean`.
- `verify/tools/gen_vcontrol.py`, `verify/tools/compare.py`.
- `verify/probes/{V1Full,V2Full,VControl,ControlRerun,VOnA,Spot,Spot2}.{lean,out}`.
- `verify/out/full/`: `v1-report.txt`, `v1-discrepancies.tsv`, `v1-witnesses.tsv`,
  `v1-named.tsv`, `v2-report.txt`, `v2-exposure.tsv`, `v2-exposure-summary.tsv`,
  `v2-extra-edges-gain.txt`.
- `verify/out/control/`, `verify/out/onA/`, `verify/out/rerun-control-*.tsv`.
- Scratch modules: `verify/control/{src,olean}/VerifyScratch/{B,C}`.
