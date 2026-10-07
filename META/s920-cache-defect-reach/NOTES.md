# s920 cache-defect reach: uncached axiom-closure instrument

Decision context: `s919-lean-axiom-cache-defect` (JOURNAL/continuity/). Read-only on tracked
files; every artefact of this run lives in this directory.

## 0. The cache, read from source (toolchain v4.30.0-rc1, Lean/Util/CollectAxioms.lean)

- `collect c`: if `exportedAxiomsExt` has an entry for `c` (any imported constant that was
  visible at its module's export) return it; else if `seen[c]` exists return it; else insert
  the sentinel `seen[c] := #[]`, clear the accumulator, recurse over the edges, store the
  sorted result in `seen[c]` and merge it back.
- Edges: axiom = itself + type; defn/thm/opaque = type + value; ctor = type; rec = type;
  inductive = type + ctors; quot = none. Constants are `Expr.getUsedConstants`.
- The sentinel makes every back-edge to an in-progress constant contribute nothing. The DFS
  root of a strongly connected component still receives everything (all members are its DFS
  descendants and merge upward), but every NON-root member of an SCC of size >= 2 is cached
  with only what it reaches without passing back through its in-progress ancestors.
- Within ONE `collectAxioms c` call this is harmless for the answer, because only the root's
  entry is returned. The damage is done at export: `exportEntriesFnEx` runs `collectAndGet`
  over every exported constant of the module in ONE shared state (order = `foldStage2` hash
  order of the module's constants) and serialises every `seen` entry it touched, including
  deficient non-root SCC members. Downstream `collectAxioms` (hence `#print axioms`,
  `assert_pure_kernel`, `assert_not_axiom[_matching]`, `assert_uses_axiom_matching`,
  `assert_no_sorry`) returns the exported entry verbatim and never re-walks the body.
- In practice the SCCs are inductive <-> constructor cycles (plus mutual/nested inductives).
  A constructor visited first leaves its inductive missing what enters only through that
  constructor; an inductive visited first leaves each constructor missing the inductive's
  type-only axioms and its SIBLING constructors' axioms.
- The probe's main file is a non-module file, so `processHeaderCore` imports at
  `OLeanLevel.private`: every theorem body (Mathlib's `.olean.private` included) is in
  `env.checked`, which is what the uncached walk reads.

## 1. Instrument (tools/Uncached.inc.lean, pasted verbatim into every probe)

- `edgesOf`: the edge set of `collect`, read from `env.checked.get` (the kernel env `collect`
  reads). `extended := true` additionally adds inductive -> mutual siblings + recursors and
  constructor -> inductive.
- `run`: iterative Tarjan over the graph reachable from the roots. An SCC's set is the OR of
  its members' own axiom bits and the FINISHED sets of successor SCCs (Tarjan pops SCCs in
  reverse topological order, so a successor outside the SCC is always finished). Nothing
  partial is ever read back -- the exact step the Lean sentinel gets wrong. It never calls
  `collectAxioms` and never reads `exportedAxiomsExt`; `collectAxioms` is called only to
  obtain the CACHED value being audited.
- Validation built in: `Graph.bfs` (plain BFS over the same successor arrays, no memo) and
  `bfsByName` (BFS recomputing every edge from the kernel env by name, no ids, no graph).

## 2. Controls (probes/Control.lean, control/)

Scratch module `CacheDefectScratch.A` (tools/gen_control.py; compiled to a real olean with
`probe.sh --root=control/src -o control/olean/CacheDefectScratch/A.olean`, 1.3 s), so its
exported entries come from Lean's real export pass. Every shape's TRUE closure contains the
axiom `ArisesCtl` by construction:
- `CtlS00..39`: structure with field `h : ArisesCtl x`, plus ten raw `Expr.proj` trigger defs
  each that reach `CtlSii.mk` before `CtlSii`;
- `NatS00..39`: the same structure with no trigger (natural rate);
- `CtlT00..19`: `| a | b : ArisesCtl 0 -> CtlTii`;
- mutual inductive `CtlM0/CtlM1` (axiom only in `CtlM1.m1`); mutual unsafe defs `uf/ug`
  (axiom `hAx0` only in `ug`).
Consumer probe `probes/Control.lean` (imports the scratch olean via LEAN_PATH, plus
`PhysProof.Util.AssertPureKernel` / `AssertNotAxiom`) declares 122 downstream theorems
(`downS*`, `downN*`, `downT*`, `downTa*`, `downM*`) and re-runs the REAL guard commands on
each through `elabCommand`.

Result (`probes/Control.out`, `control/control-closures.tsv`, `control/control-guards.tsv`):
- 2340 roots; uncached contains `ArisesCtl` wherever truth does: 0 violations.
- uncached ⊋ cached on 119 roots; cached ⊄ uncached on 0 (the walk never under-reports
  relative to the cache).
- graph-BFS ≠ SCC: 0; name-BFS ≠ SCC: 0 (SCC dynamic programme and graph build both agree
  with memo-free BFS on all 2340 roots).
- Defective structures: 18/40 triggered `CtlS`, 4/40 untriggered `NatS` (02, 07, 32, 38:
  the natural rate, the constructor alone came first in hash order); `CtlT06/15/16` (type
  cached empty), 17 `CtlTii.a` (sibling-constructor loss: the inductive was the root), `CtlM0.z`,
  `uf` (cached EMPTY, true {ArisesCtl, hAx0}: the mutual-unsafe-def SCC shape).
- **The real guards are fooled**: on 28 downstream theorems `assert_pure_kernel` AND
  `assert_not_axiom … uses ArisesCtl` both PASS although each theorem's closure carries
  `ArisesCtl` (e.g. `downS33 (s : CtlS33) : s = s`, `#print axioms` empty). The other 94
  guards fail, as they should.

## 3. Dry run of the full probe on the small environment (probes/FullDry.lean, full-dry/)

Same body as the full probe, environment = Lean core + the scratch module (199478
constants, 15 s Tarjan). Besides the 91 scratch-module losses (all carrying `ArisesCtl`),
the census already finds 544 losses in Lean core's own oleans (Init 17, Std 117, Lean 410),
all kernel-3 only: e.g. `String.Slice.Pattern.ForwardSliceSearcher.atEnd` (ctor in a
5-member SCC), private `...ForwardSliceSearcher.IsTable` (inductive). So the defect is not
PhysProof-specific; it shapes every module's exported entries. Graph-BFS = SCC on 399
sampled roots; cached ⊄ uncached on 0.

## 4. Full environment, first run (probes/Full.lean -> full/, rc=124)

`import PhysProof`, all 780782 constants as roots. Graph + Tarjan ~3 min, census ~3 min,
guards (name-level site view) ~5 min; the run then hit probe.sh's 900 s timeout inside the
BFS validation, so its logInfo summary was lost, but sections 1-5 had already written
their files (census-*.tsv, named-controls.tsv, guards-verdicts.tsv, retired-theorems.tsv).
Lesson: `#eval` captures stderr into a message, so progress stamps are not live; the
follow-up probes append to a report file instead.

Census (full/census-summary.tsv, full/census-discrepancies.tsv):
- uncached ⊋ cached on 1322 constants; cached ⊄ uncached on 0.
- Every one of the 1322 losses is kernel-3 only. Missing a project axiom (anything
  beyond propext / Classical.choice / Quot.sound / sorryAx): 0. Missing sorryAx: 0.
- By prefix: Mathlib 497, Lean 410, Aesop 241, Std 117, Init 17, PhysProof 15,
  Batteries 14, ProofWidgets 11; QuantumInfo 0.
- PhysProof's 15: the four s919 inductives (`TightBindingHamiltonian`,
  `Pregeometry.Spinfoam`, `LCQFT.LorentzianGlobHypSpacetime`, `TestablePrediction`) plus 11
  the s919 inductive-vs-constructor census could not see: their `ctorIdx` defs (4), the
  projection `TestablePrediction.measurement`, the parent projection
  `LCQFT.LorentzianGlobHypSpacetime.toGlobHypSpacetime`, two
  `LCQFT.IsometricLocMorphism.*._inherited_default`, the constructors
  `ProofEconomy.Net.parallel` / `.series` (4-member SCC; constructor-side loss), and
  `ItFromBit.ShortGapDetector.flatCount._unsafe_rec` (an unsafe-def SCC).
- Retired-from-axiom theorems s913-s919 (full/retired-theorems.tsv, 20 constants): cached =
  site view = uncached for every one.
- Named controls: `it_from_bit`, `Awareness.physproof_isAware`,
  `Axioms.OrthogonalizingEvolution(.mk)`, `margolus_levitin_action_lower_bound_axiom`,
  `ml_axiom_predicts_action_datum_in_Ici`: cached = uncached. The four s919 inductives:
  cached EMPTY, uncached = their constructor's kernel-3 set (positive control in the real
  build).
- Guards (first pass): 6711 closure-based guard lines, 59 unresolved by my resolver (all
  in PVMIntegrationAxiomAudit.lean: `open PhysProof ProjectionValuedMeasure`, the second
  namespace relative to the first; fixed in Full2), every resolved guard PASS under
  cached, site view and uncached alike: 0 flips.

## 5. Full environment, definitive runs (probes/Full2.lean, Full3.lean, Full4.lean; all rc=0)

Full2 (5:04 wall; report full/full2-report.txt). Rewrote the census files identically and
replaced the name-level site view with one computed on the graph (cross-checked against
the name-level BFS on 14 guards: 0 disagreements):
- 780782 constants; graph of 780782 nodes, 769847 SCCs, 7353 nontrivial (18288 constants),
  max SCC 82, 182 axioms reached.
- uncached ⊋ cached on 1322; cached ⊄ uncached on 0; project-axiom loss 0; sorryAx loss 0;
  PhysProof losses 15 (kernel-3 only, listed in §4).
- Guards: 6711 closure-based guard lines (assert_no_sorry 4092, assert_pure_kernel 2487,
  assert_not_axiom_matching 125, assert_uses_axiom_matching 4, assert_not_axiom 3), all
  resolved, 4559 distinct targets. Verdict flips (cached PASS, uncached FAIL): 0. Site-view
  flips: 0. Site view ≠ final-env cached: 0. Guarded targets whose cached closure misses ANY
  axiom, kernel 3 included: 0. (19 `assert_axiom_retired` lines are not closure-based; their
  20 theorems are in full/retired-theorems.tsv: cached = site = uncached.)
- Graph-BFS on all 15 PhysProof losses + 60 guarded targets: 0 disagree.

Full3 (5:04; full/full3-report.txt):
- Extended edges (inductive -> recursors + mutual siblings, ctor -> inductive) over all
  29191 PhysProof constants: closures differ from the faithful edges on 0. Lean's edge set
  is not itself the problem; only the memo is.
- Nontrivial SCC shapes over the whole environment: inductive+ctors 7110, mutual/nested
  inductives+ctors 16, unsafe-def cycles 227.
- Memo-free graph BFS: 386 sampled roots (98 every-7919th + 288 hashed PhysProof) and 144
  discrepancy roots (all 15 PhysProof + every 10th other): 0 disagree. Name-level BFS that
  recomputes every edge from the kernel env, with no ids and no graph: `it_from_bit` and 5
  PhysProof discrepancy roots, 0 disagree.

Full4 (2:16; full/full4-report.txt, full/exposure.tsv). Latent exposure: for a nontrivial-SCC
member m, axioms in closure(SCC) that do NOT reach m directly (own bit or a successor SCC
outside) enter m only through another member, so an export order that makes m a non-root
can drop them. (Calibrated on the scratch control: 125 exposed members, 47 of them lost now,
matching the census.) Over the whole environment only 3 constants are exposed to losing a
project axiom, all PhysProof structures, all cached CORRECTLY today:
- `PhysProof.Axioms.OrthogonalizingEvolution` (MathLibDebt): `ArisesFromOrthogonalizingEvolution`
  -- the s919 trigger, already seen flipping when two declarations were added;
- `PhysProof.LCQFT.LocCovQFTTheory` and `PhysProof.LCQFT.LocCovQFT` (Physics/QFT/Axioms/LCQFT):
  `LCQFT.PreservesOrientationM.placeholder`, `LCQFT.CausallyConvexM.placeholder`. The
  same module already has a live kernel-3 loss (`LorentzianGlobHypSpacetime`).
Mathlib, Lean core, Std, Batteries, Aesop, QuantumInfo: 0 exposed members (no project
axioms enter their SCCs).

## 6. Verdict

In the current build NO project axiom (nor sorryAx) hides from any cached closure: 0 of
780782 constants, 0 of 6711 guard lines, 0 of 20 retired theorems. The defect is real and
live, but only for kernel-3 axioms (1322 constants; 15 in PhysProof, 11 more than s919
reported). It is a hash-order hazard, not a stable fact: today exactly three PhysProof
structures (above) carry project axioms through a constructor-only path, and a
declaration added to or removed from MathLibDebt.lean or LCQFT.lean can make them, and every
guard target that reaches them only through the type, under-report. The control proves the
real `assert_pure_kernel` / `assert_not_axiom` PASS in that situation (28 of 122).

## 7. Provenance

- Measured against the oleans in `.lake/build` (PhysProof.olean 18:11, MathLibDebt 18:10,
  LCQFT 17:45 local time, 2026-10-06), i.e. the build of HEAD `50f5f1589`.
  `guards.tsv` was extracted (tools/extract_guards.py) from the HEAD sources.
- During this run another session edited four tracked files (PhysProof.lean,
  Geometry/FiberBundle/Connection.lean, Physics/QFT/Axioms/OsterwalderSchrader.lean,
  Reconstruction.lean; +53 lines, no guard lines added or removed). Those edits are not
  built, so they are outside this measurement; any rebuild re-rolls each touched module's
  hash order and the census must be re-run to speak for it.
- Nothing tracked was written by this run; every artefact is under this directory.

## 8. Independent verification (VERIFY.md, verify/)

Verdict SUPPORTED. The verify run used its own instrument: a reverse BFS per axiom, with no SCC
and no memo. It reproduced the census exactly: 1322 under-reports, identical sets, all kernel-3
only, 0 non-kernel-3 or `sorryAx` losses over 780 787 constants. Every loss is certified by a
cached-only witness chain.
- The measured control was re-run: output byte-identical.
- A new two-module control confirms the defect on the `sorryAx` channel (`assert_no_sorry`
  fooled 19/30), on nested and class shapes, and across a second module's export.
- Edges `collect` does not follow (ctor->inductive, recursors, rule RHS, proj struct names) add
  0 axioms.

Refinement: the exact exposure (inter-SCC-path robustness, Kosaraju) is 36 constants, not 3.
It adds the nested constructor `LCQFT.LocCovQFTTheory.mk` and 32 downstream constants (16
theorems in all). `sorryAx` exposure is 0. The exposed constants carry 11 guard lines, all
`assert_no_sorry` or `assert_uses_axiom_matching`, so a re-roll cannot silently fool an
existing guard today. The silent risk falls on future negative guards and on the
`collectAxioms`-based reporters.
