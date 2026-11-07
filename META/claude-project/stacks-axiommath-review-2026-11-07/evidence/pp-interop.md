# pp-interop — could PhysProof use Stacks itself, technically?

Unit notes, research agent "pp-interop", 2026-11-07. PhysProof worktree HEAD ef1273f8925a327a336a40fbf26621847334c5a2
(`git -C <worktree> rev-parse HEAD`). Stacks data = stacks-data/ snapshot (repo_commit f8e70c5 per api_summary.json, scout facts).
All fetched Stacks content treated as DATA. Helper scripts: scripts/pp-interop/.

## 1. Overlap

### 1a. PhysProof Mathlib imports (measured)
Command (worktree root): `grep -rhoE '^import Mathlib\.[A-Za-z0-9_]+' --include='*.lean' PhysProof | sort | uniq -c | sort -rn`
1,201 .lean files (`find PhysProof -name '*.lean' | wc -l`); 1,856 `import Mathlib...` lines, 593 distinct modules; 50 files do a bare `import Mathlib`
(`grep -rlE '^import Mathlib$'`), which pulls in every Mathlib-resident Stacks-tagged declaration already.

By second path component: Analysis 618 · Util 335 · MeasureTheory 171 · Data 147 · Tactic 121 · LinearAlgebra 109 · Topology 86 · Algebra 70 ·
Probability 30 · Order 22 · Computability 22 · Logic 20 · Combinatorics 12 · NumberTheory 11 · Geometry 8 · RingTheory 7 · GroupTheory 7 ·
AlgebraicTopology 4 · RepresentationTheory 2 · CategoryTheory 2 · InformationTheory 1 · FieldTheory 1. **AlgebraicGeometry 0.**
(Util is almost entirely `Mathlib.Util.AssertNoSorry`, 335 imports.)

Top modules (`... sort | uniq -c | sort -rn | head -40` on full module names): Util.AssertNoSorry 335, Tactic 74, Analysis.InnerProductSpace.Basic 23,
Analysis.CStarAlgebra.Classes 22, Analysis.VonNeumannAlgebra.Basic 21, InnerProductSpace.Adjoint 18, InnerProductSpace.PiL2 17, Data.Real.StarOrdered 15,
SpecialFunctions.Log.Basic 15, CStarAlgebra.Module.Constructions 15, MeasureTheory.Integral.Bochner.Basic 13, MeasureTheory.Function.L2Space 13,
SpecialFunctions.Exp 13, Integral.DominatedConvergence 12, InnerProductSpace.StarOrder 12, Complex.ExponentialBounds 11, Tactic.Linarith 10,
Trigonometric.Basic 10, SpecialFunctions.Exponential 10, Real.Pi.Bounds 10, CStarAlgebra.ContinuousLinearMap 10, Algebra.Order.Ring.Star 10,
LinearAlgebra.UnitaryGroup 9, Data.Real.Sqrt 9, Data.Real.Basic 9, Analysis.Convolution 9, Topology.Algebra.Module.Basic 8, Tactic.NormNum 8,
Integral.Prod 8, Matrix.Kronecker 8, Trigonometric.Deriv 8, Log.Base 8, Analysis.Matrix.Spectrum 8, Complex.Basic 8, IntervalIntegral.FundThmCalculus 7,
Bochner.ContinuousLinearMap 7, Matrix.Hermitian 7, Computability.TuringMachine.Computable 7, SpecificLimits.Basic 7, Calculus.MeanValue 7.
=> PhysProof's centre of mass is functional analysis / operator algebras / measure theory / special functions / matrices. None of these is a
Stacks Project subject (INFERENCE from the chapter list in 1c: Stacks ch. 3-109 contain no analysis, measure, Hilbert-space or operator-algebra chapter).

Small-area imports (full list, `grep -rHoE '^import Mathlib\.(Geometry|RingTheory|GroupTheory|AlgebraicTopology|RepresentationTheory|CategoryTheory|FieldTheory|NumberTheory|InformationTheory)...'`):
- RingTheory (7): Flat.FaithfullyFlat.Basic (Algebra/LieGroup/E8GeckCompactComplexification.lean:5), Norm.Transitivity, SimpleModule.Isotypic,
  RootsOfUnity.Complex, MvPolynomial.Homogeneous, SimpleRing.Principal, Polynomial.Pochhammer — all used as tools inside Lie/representation/analysis files.
- CategoryTheory (2): Functor.Basic, NatTrans — both in Physics/QFT/Axioms/LCQFT.lean (locally covariant QFT as a functor).
- AlgebraicTopology (4): FundamentalGroupoid.{FundamentalGroup,SimplyConnected} in Topology/PresentationVanKampen.lean and Topology/SphereCover.lean.
- Geometry (8): Manifold.* in Algebra/LieGroup/E8GeckCompact{Manifold,Tangent}.lean and Geometry/FiberBundle/*.
- FieldTheory (1): IsAlgClosed.Basic in Physics/QFT/Axioms/PoincareGroup.lean.

### 1b. Sheaf / étale / scheme mentions in PhysProof (measured)
`grep -rlE "AlgebraicGeometry|Sheaf|Etale|Scheme" PhysProof` -> 8 files. Per word: AlgebraicGeometry 0 files; Etale 0; Scheme 2 files (both
English "scheme" in physics docstrings: Validation/FundamentalConstantsTest.lean:645 renormalisation "Scheme/radiative physics", Validation/ParticlePhysics/WBosonTest.lean:209
"Scheme note"); Sheaf 6 files / 33 hits — all the in-house "Sheaf of Sorries" metatheory program:
- PhysProof/Foundations/Metatheory/SheafOfSorries.lean (564 lines; imports only PhysProof modules + Mathlib.Util.AssertNoSorry, lines 45-48)
- PhysProof/CategoryTheory/CechSetCohomology.lean (988 lines; imports Mathlib.Logic.Relation, Mathlib.Algebra.Group.End, PhysProof.Foundations.Awareness.Core, lines 45-47):
  set-level Čech machinery over the principal down-set cover of a module import graph, H0 gluing, 1-/2-cochains in a coefficient group,
  kernel-checked nontrivial H1 (6-vertex triangle) and H2 (8-vertex tetrahedron) witnesses (its own `desc:` header, lines ~1-30).
- PhysProof/Foundations/Metatheory/LiveImportHollow.lean (hollow-triangle motif on an 11-module fragment of the live import graph),
  RevElephantTaxonomy.lean:89, Axioms/MathLibDebt.lean:1205, Interactive/Explore.lean:327 (mentions only).
None uses Mathlib's sheaf/site API (no `import Mathlib.CategoryTheory.Sites` / `Mathlib.Topology.Sheaves` anywhere; confirmed by 1a list).
`CategoryTheory\.` appears in 8 files (TrianglePattern, LiveImportHollow, SheafOfSorries, LCQFT, PresentationVanKampen, CechSetCohomology,
SphereCover, TwoChartSimplyConnected). Other term counts (files): LieAlgebra 34, LieGroup 116, TensorProduct 25, Cohomology 4, Homology 0,
FaithfullyFlat|Module.Flat 3, Localization 4, Noetherian 1, PrimeSpectrum 0, ChainComplex|HomologicalComplex 0, AlgebraicGroup 0, Deformation 0, Grothendieck 0, Topos 0.
PhysProof/Algebra/ = Algebra/LieGroup/ only (101 files): E8 (Geck construction), G2, Spin(n)/Spin(10), SO(n), SU(n), octonion automorphisms —
compact *real Lie groups and Lie algebras* via matrices/manifolds, not algebraic groups or group schemes.

### 1c. Stacks chapters/tags vs PhysProof (from stacks-data/api_library.json)
Script scripts/pp-interop/chapters.py (fields indexed_chapters[].{number,title,tag_count}, entities[].{status,chapter,declarations[].module}).
107 indexed chapters (3-109); 16,819 entities; 216 entities have chapter=null (match the 216 status=external, INFERENCE).
Stacks has no chapter on Lie groups, Lie algebras over R/C, analysis, measure, operator algebras or physics. "Groupoid Schemes" (ch39) and
"Groupoids in Algebraic Spaces" (ch78) are group schemes, not Lie groups.

Existing indirect overlap (already in PhysProof's dependency cone): script scripts/pp-interop/mathlib_tag_use.py matches full dotted names of
the 2,448 Stacks-tagged declarations whose module is `Mathlib.*` against PhysProof source tokens: 41 names occur. After discarding single-word
tokens that collide with English/namespaces (Algebra, Field, Normal, interior, PartialOrder...), the genuine hits are foundational vocabulary:
ch5 Topology (IsTopologicalGroup 0B1Z: 31 files; ConnectedSpace 004S: 22; isCompact_range 04Z9; IsIrreducible 004V; Specializes 0061; IsClosedMap 005O;
LocallyCompactSpace 0068; TotallyDisconnectedSpace 04MC), ch9 Fields (Module.finrank 09G3/073Z: 38 files; IsSeparable 09H1; Complex.finrank_real_complex 09G4;
Module.finrank_mul_finrank 09G9; Algebra.norm 0BIF), ch10 Commutative Algebra (TensorProduct 05G4: 23 files; Derivation 00RN: 19; PiTensorProduct.lift 00CZ;
TensorProduct.lid/lift 00CY/00CX; LinearMap.mk₂ 00CW; IsSimpleModule 00J1), ch15 (ContinuousLinearMap 07E8/0B25: 17 files; IsTopologicalRing 07E8), ch42 (tsupport 0H46).
Caveat: names used after `open` without namespace are missed (undercount); a match means PhysProof uses a Mathlib declaration that Stacks maps to a tag,
not that PhysProof needs Stacks.

Plausible reuse candidates in StacksFrontier/StacksCore (honest grades):
- ch20 "The Čech complex and Čech cohomology" / ch21 "Čech cohomology..." (tags 01EE, 01EF in_mathlib via Mathlib.CategoryTheory.Sites.SheafCohomology.Cech;
  01EG lean_ok StacksFrontier.Topology.Sheaves.Cohomology.Cech.DegreeZeroAndTheSheafCondition; 0G6S lean_ok ...CechAndResolutions.ContractibleCech).
  Relevance to CechSetCohomology.lean / SheafOfSorries: LOW-MEDIUM as a *cross-check or re-statement target* (PhysProof's cohomology is bespoke,
  set-level, constant per pair, on a finite import graph — INFERENCE from its header). Note Mathlib itself already ships cechComplexFunctor (01EF),
  so the cheapest comparison needs no Stacks dependency.
- ch4 Categories "Monoidal categories" (0FFK..0GWJ; most in_mathlib; 0FFM/0FFN/0FFR/0GWJ lean_ok in StacksFrontier.CategoryTheory.Monoidal.*):
  relevance LOW for LCQFT.lean (which uses only Functor/NatTrans). Mathlib already covers the in_mathlib ones.
- ch5 Topology "Topological groups, rings, modules" (0B1Z in_mathlib; 0B20/0B21 lean_ok limits/colimits of topological groups, StacksFrontier.Topology.Algebra.Group{Limits,Colimits};
  0BR1 profinite groups): relevance LOW for Algebra/LieGroup (PhysProof needs compact connected Lie groups, not categorical limits or profinite groups).
- ch9 Fields / ch10 Commutative Algebra (tensor products, flatness): already consumed through Mathlib (see above); StacksFrontier additions
  (e.g. 00D1 DistribMulAction.commute_toAddMonoidEnd, 00DI non-left-exactness example) relevance VERY LOW.
- ch12 Homological algebra, ch13 Derived categories, ch14 Simplicial methods, ch26+ schemes, ch34 topologies, ch41/59 étale, ch90-93 deformation theory:
  relevance NONE today — PhysProof has 0 imports and 0 source mentions of HomologicalComplex/ChainComplex/Scheme/Etale/Deformation (1b).
  Possible exception (INFERENCE, speculative): a future Lie-algebra cohomology or BRST/gauge-anomaly formalization would want ch12/ch22 (DGA)
  machinery, but nothing in the tree targets it now.
Overall grade: PhysProof's present overlap with Stacks content beyond what Mathlib already provides is negligible (INFERENCE from 1a-1c).

## 2. Toolchain, build, and vendoring

### 2a. Pins (measured)
PhysProof (worktree @ef1273f89): lean-toolchain `leanprover/lean4:v4.36.0-rc2`; lakefile.toml requires mathlib `rev = "v4.36.0-rc2"`
(lake-manifest.json: mathlib rev 9d581dfff2e41de989072ea63abf3daf69311520, inputRev v4.36.0-rc2) and
quantumInfo `git = "https://git.sr.ht/~thisness-us/Lean-QuantumInfo"`, rev 9eed7dc0387f29f24f6f746163d4d9613de0c680 (comment in lakefile.toml:
"Public compatibility fork; pinned alongside the Lean/Mathlib migration"). Inherited: plausible 129d1ba9, LeanSearchClient c61286b7, importGraph b8cc5dd0,
proofwidgets 16259c0d, aesop 7d11bfa8, Qq b0256621, batteries d4c39b22, Cli c09cb1e4 (v4.36.0-rc2). lakefile leanOptions include maxHeartbeats=500000,
autoImplicit=false, weak.linter.mathlibStandardSet=true.
The quantumInfo fork itself pins lean4 v4.36.0-rc2 and mathlib @ 9d581dff (main checkout .lake/packages/quantumInfo/{lean-toolchain,lakefile.lean}); its
LEAN-4.36-MIGRATION.md records a PhysProof-run port ("All three registered libraries ... pass wrapper build60 (exit0, 18,252 jobs)"). Precedent: PhysProof
keeps third-party Lean deps on its pin by *forking and porting them*.

Stacks main 5ed82d14634e8d9576bb844c7bd4e3da66d450e7 (`git -C repo/Stacks log --oneline -5`): lean-toolchain `leanprover/lean4:v4.35.0`;
lakefile.toml requires mathlib `rev = "v4.35.0"` (manifest: mathlib 56a005855ea17e0b0958f73ec801ae140b0a1679), batteries 66e46918, Cli c24fe607 (v4.35.0);
lean_libs StacksCore, StacksFrontier, Stacks (defaultTargets all three); `lintDriver = "batteries/runLinter"`; leanOptions add weak.linter.flexible,
style.header=false, overlappingInstances=false. Only tag: v4.34.0-rc2; branches main, bump-4-35-0. No Stacks branch/tag for v4.36.x exists (`git tag -l`, `git branch -a`).
Files at HEAD: 62,975 .lean (445 StacksCore + 62,527 StacksFrontier + roots), `git ls-tree -r --name-only HEAD | grep -c '\.lean$'`.
Stacks.lean = `module` + `public import StacksCore` + `public import StacksFrontier`; StacksFrontier.lean has 62,529 lines of `public import`.
Stacks uses the Lean module system (`module`, `public import`, `@[expose] public section`) throughout (seen in every file read); PhysProof has 25 files
starting with `module` (`grep -lE '^module\b' -r --include='*.lean' PhysProof | wc -l`), the rest are classic files.
README (repo/Stacks README.md, "Building"): "The library itself has about 63,000 modules, so a full build takes a long time and a lot of memory; a cache
service for the compiled Stacks modules is planned".

### 2b. Could PhysProof `require` Stacks? Blockers
1. Version skew (hard). One Lake workspace has one toolchain and one resolved mathlib; the root's manifest wins for shared deps (INFERENCE from Lake's
   dependency resolution; not tested here). A `[[require]] name="Stacks"` would compile Stacks' v4.35.0 sources against Lean v4.36.0-rc2 + Mathlib 9d581dff.
   Whether the needed modules survive that skew is UNCHECKABLE without a build (forbidden in this unit). Upstream bumps arrive as single commits
   (5ed82d1 "chore: bump version to v4.35.0 (#7)", 2026-11-06 per scout facts), so a matching Stacks rev may appear later, but none exists now.
2. No binary cache. `lake exe cache get` covers Mathlib only (README). Any imported Stacks module must be compiled locally.
3. Scale. Only the import closure of what PhysProof imports gets built (Lake builds required targets, INFERENCE), so cost depends on the target set:
   - Measured closures (scripts/pp-interop/closure.py, follows `import` lines inside Stacks only, fetching blobs on demand):
     StacksFrontier.Topology.Sheaves.Cohomology.Cech.DegreeZeroAndTheSheafCondition -> 12 Stacks modules, 4,553 lines, 59 distinct Mathlib imports;
     StacksFrontier.Topology.Sheaves.Cohomology.CechAndResolutions.ContractibleCech -> 3 modules, 873 lines, 9 Mathlib imports;
     StacksFrontier.CategoryTheory.Monoidal.InvertibleObject -> 3 modules, 414 lines; StacksFrontier.Topology.Algebra.GroupLimits -> 1 module, 66 lines, 3 Mathlib imports.
     So a *targeted* import is small: minutes, not hours (INFERENCE, scale vs PhysProof below).
   - Whole library (`import Stacks`): api_summary.json stats.lean_files 62,975, lean_lines 15,751,904, lean_declarations 663,090.
     Comparators measured here: PhysProof 1,201 files / 680,045 lines (`find PhysProof -name '*.lean' -print0 | xargs -0 cat | wc -l`), recorded cold build
     ~20 min (PhysProof journals/docs, `grep -rhoiE "(full|clean|cold) (lake )?build..." JOURNAL docs META`: "cold build ~20 min", "full build takes ~20 min");
     Mathlib at the pin 8,666 files / 2,349,087 lines; build products: Mathlib .lake/build 6.7 GB (8,685 .olean), PhysProof .lake/build 6.9 GB (1,202 .olean)
     (`du -sh`, main checkout, read-only). Stacks = 23x PhysProof lines, 6.7x Mathlib lines, 7.3x Mathlib files.
     Order-of-magnitude estimate (INFERENCE, linear in lines, ignores critical path and per-file elaboration cost): ~23 x 20 min ≈ 8 h on this host
     (24 threads, 62 GB RAM per `nproc`/`free -g`); disk for build products ~45 GB at Mathlib's bytes/line (6.7 GB/2.35 M lines) up to ~160 GB at PhysProof's
     (6.9 GB/0.68 M lines). /home shows 512 GB free (`df -h`), but project memory records btrfs *metadata* ENOSPC with free df
     (feedback_btrfs_metadata_reflink_lake), so free space is not the binding number. RAM per worker for 63k modules is UNCHECKABLE without a build;
     README itself warns "a lot of memory".
4. Governance (PhysProof AUTONOMY.md): "Add a new dependency (Lean package, Python package)" is Level 2 Auto-propose (AUTONOMY.md:74);
   "Change Lean version, Mathlib version, or other toolchain pins" is Level 3 Propose and wait (AUTONOMY.md:83). Requiring Stacks is L2 at minimum;
   moving PhysProof to v4.35.0 to match Stacks would be an L3 toolchain *downgrade* (and would undo the 4.36 port incl. the quantumInfo fork).
   Any fork-and-port of Stacks to v4.36.0-rc2 is a new dependency (L2) plus a maintenance commitment on a 63k-file AI-written tree (INFERENCE).
5. Trust model. StacksFrontier is "formalizations written by AI agents ... where review is most needed" (README "Structure"); formalization.yaml review.status
   "self-assessed" (scout facts). Importing it would put unreviewed third-party AI proofs inside PhysProof's dependency cone; PhysProof's axiom gates
   (`assert_pure_kernel`, collectAxioms) would still check the axiom footprint mechanically (Stacks claims only propext/Classical.choice/Quot.sound,
   README "Axioms"), but statement fidelity is not machine-checked by either project (INFERENCE).

### 2c. Vendoring a few files instead
- Licence: Stacks LICENSE is Apache-2.0 (repo/Stacks LICENSE line 1-3); no NOTICE file in the repo (`git ls-tree -r --name-only HEAD | grep -iE "notice|licen"` -> only LICENSE
  and two unrelated .lean names). Files carry no per-file copyright header (e.g. StacksFrontier/Topology/Algebra/GroupLimits.lean starts `module` / imports / docstring).
- PhysProof: repo-wide CC0 1.0 (LICENSE line 1-3), with NOTICE.md listing exceptions; LICENSES/ holds Apache-2.0.txt, OFL-1.1.txt, SourceSans3-OFL.txt.
  Precedent for exactly this: NOTICE.md "Redistributed in this repository" row for `PhysProof/Mathlib/SchurHadamard.lean` (Mathlib PR #37297 material,
  Apache-2.0, partial backport). So vendoring = copy file(s) + keep Apache-2.0 text (already present) + add a NOTICE.md row naming AxiomMath/Stacks,
  the source commit, and "modified" if changed (Apache-2.0 §4(b)). NOTICE.md also records an open, user-only licence-header decision (40 Lean files with
  Apache/"All rights reserved" headers contradicting CC0; "user-only per AUTONOMY.md"); AUTONOMY.md:103 makes "Change project license" Level 4.
  Adding a third-party Apache file is not a licence change (INFERENCE) but sits next to that open decision.
- Technical fit: candidate closures are 1-12 modules (2b.3) and import Mathlib modules that exist in PhysProof's Mathlib? Spot check: the attribute file
  StacksCore/Tactic/StacksAttribute.lean imports Mathlib.Tactic.CrossRefAttribute, which exists at PhysProof's pin (.lake/packages/mathlib/Mathlib/Tactic/CrossRefAttribute.lean, 748 lines).
  Whether each vendored file compiles on v4.36.0-rc2 is UNCHECKABLE here (no builds). Vendored copies would need `module`-system handling (PhysProof's
  non-module files can import module files, INFERENCE) and the PhysProof file conventions (@dashboard header, honesty gates).
- Cost/benefit (INFERENCE): given 1c (no current consumer of sheaf/étale/scheme material), vendoring has no present customer in PhysProof; the plausible
  first candidate is a Čech degree-0 cross-check for CategoryTheory/CechSetCohomology.lean, which Mathlib's own CategoryTheory.Sites.SheafCohomology.Cech
  already supports without any Stacks code.
Note for other agents: `git ls-tree -l` on the blobless clone fetches every blob to report sizes; I started one and killed it after ~120 s (TaskStop). Avoid it.

## 3. Tag interop

### 3a. What PhysProof already has from Mathlib (measured)
- At PhysProof's pin, `Mathlib/Tactic/StacksAttribute.lean` is a 5-line deprecated shim: `module -- shake: keep-all` / `public import Mathlib.Tactic.CrossRefAttribute` /
  `deprecated_module (since := "2026-05-11")` (main checkout .lake/packages/mathlib, rev 9d581dff). The real code is `Mathlib/Tactic/CrossRefAttribute.lean` (748 lines).
- CrossRefAttribute provides `@[stacks TAG "comment"]`, `@[kerodon TAG]`, `@[wikidata QID]`, `@[lmfdb ID]`, `@[pibase topology ID]`, `@[dlmf REF]`, `@[oeis ID]`
  (module docstring lines ~16-25) and `#stacks_tags`/`#stacks_tags!`, `#kerodon_tags`, `#wikidata_tags` ... (line 671 ff.). Mechanism: `Database` is a *closed*
  inductive (line ~68: dlmf|kerodon|lmfdb|oeis|pibase|stacks|wikidata); `structure Tag {declName, database, tag, comment}` (line 120);
  `initialize tagExt : SimplePersistentEnvExtension Tag (Array (Array Tag))` (line 133); `addCrossRefDoc` appends a link line to the docstring and records the
  entry (line 147); a hand-written ParserFn per ID format (`stacksTagFn`: exactly 4 chars of digits/uppercase, line 164); each attribute is
  `Lean.registerBuiltinAttribute { ..., applicationTime := .beforeElaboration }` (e.g. lines 487-497; docstrings are immutable once async elaboration starts).
- Usage in Mathlib at the pin (grep over .lake/packages/mathlib/Mathlib): 355 files contain `@[dlmf|@[wikidata|@[stacks`; `@[dlmf` 9 hits, `@[wikidata` 133 hits,
  `@[stacks`/`stacks XXXX` ~600 hits (rough regex, includes `@[stacks` and inline `stacks 0ABC` forms).
- PhysProof usage: zero. `grep -rhoE "@\[(stacks|dlmf|wikidata|kerodon|lmfdb|oeis)" PhysProof` -> no output. INFERENCE: `@[dlmf]` (special functions: PhysProof imports
  Analysis.SpecialFunctions.* heavily, 1a) and `@[wikidata]` (named physics theorems/constants) are usable today with no new code; `@[stacks]` has no natural
  PhysProof target (1c).

### 3b. PhysProof custom attributes / registries (measured)
`grep -rn "register_.*attr\|initialize .*: .*Attr\|registerBuiltinAttribute\|syntax.*attr\|registerSimplePersistentEnvExtension\|registerPersistentEnvExtension\|registerTagAttribute\|registerParametricAttribute\|register_label_attr\|register_simp_attr" PhysProof`
-> no hits. PhysProof defines **no attributes and no environment extensions**. Its cross-reference metadata lives in comments parsed by Python:
- `/- @dashboard ... -/` YAML block at the top of 617 files (`grep -rl "@dashboard" --include='*.lean' PhysProof | wc -l`), with keys id/label/desc/relevance/ref/breaks/
  links/integrity/findings/contagion (e.g. PhysProof/Util/AssertPureKernel.lean:6-22; key tallies `id:` 627, `label:` 627, `desc:` 627, `relevance:` 616, `ref:` 592,
  `breaks:` 547). `links:` entries are "Title | URL | paper" lines inserted by scripts/apply-paper-links.py (its docstring, lines 1-20). Consumers include
  scripts/{audit-scan.sh, detect-modesty-drift.py, axiom-dependency-matrix.py, lei_lib.py, graph-audit.py, generate-guards.py, lei-audit.py} (`grep -rln "@dashboard" scripts`).
- Pillars are *path-prefix* scoped: docs/pillar-criteria.json `pillars[].scope_paths`, and dashboard PILLAR_LINKS prefixes reconciled by scripts/check-pillar-links.py
  (docstring lines 1-20). No declaration-level pillar tag.
So PhysProof's IDs are module-granular and live outside the Lean environment; nothing the kernel/elaborator sees ties a declaration to a paper claim, pillar or
Validation node (INFERENCE from the two greps).

### 3c. How the PhysProof guards are implemented (measured)
PhysProof/Util/ (1,473 lines total, `wc -l PhysProof/Util/*.lean`): AssertNotAxiom 136, AssertNotVacuous 223, AssertPureKernel 76, AxiomCarriers 649, AxiomCooccurrence 389.
All are plain `elab "..." : command` elaborators (no attributes): `assert_pure_kernel n` (AssertPureKernel.lean:68) resolves the constant, `Lean.collectAxioms`,
filters propext/Classical.choice/Quot.sound, `throwError` on remainder; `assert_not_axiom n uses ax`, `assert_not_axiom_matching`, `assert_uses_axiom_matching`
(AssertNotAxiom.lean:84/115/130); `assert_not_vacuous n` (AssertNotVacuous.lean:163) with `partial def isVacuous` using `whnf` + reflexive-relation detection (lines 89-130);
`assert_axioms_never_cooccur`, `assert_axiom_cooccurrence_confined`, `#axiom_cooccurrence`, `#axiom_pair_census` (AxiomCooccurrence.lean:268-380);
`#axiom_carriers`, `assert_axiom_carriers_confined[_matching]`, `#axiom_carrier_census`, `#axiom_carriers_matching`, `assert_axiom_retired "pat"` (AxiomCarriers.lean:371-634;
the last folds `env.constants` for `.axiomInfo` matching the pattern). Placement rule written in AxiomCarriers.lean:~628-632: "put these assertions in `PhysProof.lean`,
the root module that imports the whole library. That is the only position from which absence means absence across the tree." PhysProof.lean (1,771 lines) imports
all five Util modules (lines 8-12) and contains 251 lines matching `assert_` (`grep -c "assert_" PhysProof.lean`).
PhysProof.Linter (PhysProof/Linter.lean, 438 lines) imports Mathlib.Tactic.Linter.Lint (env linters) — again no custom attribute.

### 3d. Stacks' own extension of the pattern (measured; repo/Stacks @5ed82d1)
- StacksCore/Tactic/StacksAttribute.lean (78 lines): imports Mathlib.Tactic.CrossRefAttribute and adds `@[stacks_fixed TAG]` (`applicationTime := .afterTypeChecking`,
  "The key to making this fire for `structure`"), `add_to_stacks TAG "comment" DECL` (tags an upstream/Mathlib declaration, warns on duplicates by scanning `tagExt`),
  and `#stacks_tags?` (tags added in the current file). It reuses Mathlib's `tagExt` and `addTagEntry`.
- StacksCore/Tactic/EgaSgaAttribute.lean (210 lines, imports only `Lean`): its own `refExt : SimplePersistentEnvExtension Ref ...`; `@[ega "IV 5.8.6" "(ii)"]`,
  `@[sga "4 IV 4.9.4"]`, `add_to_ega`/`add_to_sga`, `#ega_sga_tags?`; validates reference syntax and volume/section ranges at elaboration (`parseEga`, `parseSga`,
  `egaPart`), caps the part-comment at `maxCommentLength := 24` ("a clause marker, not an explanation"), dedups, renders a docstring line; header: "tools read it
  (as `GetStacksPairs` reads Mathlib's `tagExt`)". README "EGA and SGA references" gives the semantics of the comment: no comment = whole item; "more general";
  clause list "(ii)"; special case "affine case"; merely related => not tagged.
This file is the closest template for a PhysProof attribute: self-contained, 210 lines, no Mathlib dependency, closed-vocabulary validation at elaboration time.

### 3e. Sketch: a PhysProof analogue (design only, no code written) — INFERENCE throughout
Goal: move the cross-reference layer from comment YAML into the Lean environment where gates can see it.
- File `PhysProof/Util/CrossRef.lean` (~150-250 LOC, modelled on EgaSgaAttribute.lean):
  `inductive Kind | paper | pillar | validation | ppid`; `structure Ref {declName, kind, ref, part : String}`; `initialize refExt : SimplePersistentEnvExtension Ref ...`;
  attributes `@[paper "awareness" "Thm 3.2" "(i)"]`, `@[pillar "P3"]`, `@[validation "<node-id>"]`, `@[pp_id 0A1B]` (4-char digit/uppercase, copying `stacksTagFn`);
  `add_to_paper ... DECL` for Mathlib/quantumInfo declarations; `#physproof_refs[!]` and `#physproof_refs?`; `applicationTime := .beforeElaboration` (docstring append),
  plus an `.afterTypeChecking` variant for structures as Stacks needed.
- Vocabulary: paper slugs (Papers/<slug>/, 24 named in the papers-index skill description) and pillar IDs (docs/pillar-criteria.json) would be a generated
  Lean list or inductive, regenerated by a script, so a typo fails elaboration (Stacks validates EGA/SGA numbers the same way). Reading JSON at elaboration time via IO is
  possible but makes builds depend on non-Lean files (INFERENCE: fragile).
- Gates (root-placed, per 3c rule) ~60-100 LOC: `assert_pp_ids_unique`; `assert_refs_pure_kernel "paper"` = every declaration tagged as realizing a paper claim passes the
  `assert_pure_kernel` test unless its `part` says "conditional"/"axiom" (a declaration-level analogue of Stacks' lean_ok / conditional / partial statuses);
  `assert_ref_targets_exist`.
- Export ~60-100 LOC Lean (`lean_exe` that imports PhysProof and dumps `refExt` + Mathlib `tagExt` to JSON, like Stacks' site pipeline) + ~100 LOC Python to replace
  the @dashboard `links:`/`id:` reads in the scripts listed in 3b.
- Total order: ~300-450 LOC Lean + ~100-200 LOC Python + a migration pass over 617 @dashboard headers (scriptable). Governance: new Util module is Level 0/1, but a
  `lean_exe`/lakefile change, new lifecycle script or new Makefile target is Level 2 (AUTONOMY.md:63-76).
- Cheapest step (zero new infrastructure): start using Mathlib's existing `@[dlmf]` / `@[wikidata]` on special-function and named-theorem declarations; Mathlib's
  `Database` is closed, so PhysProof-specific databases need the own-extension route above.

## 4. formalization.yaml fit (draft in notes only)

### 4a. Inputs (measured)
- Stacks file: repo/Stacks formalization.yaml @5ed82d1 (version "v0.4"; project/sources/classification/status/automation/review/alignment/acknowledgements;
  status.sorry_count 0, sorry_in_definitions 0, axioms [propext, Classical.choice, Quot.sound]; automation methods autonomous [AxiomProver] + manual;
  review.status "self-assessed"; alignment = 3 sample statements with status "Proved").
- Schema v0.4 (https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/v0.4.schema.json, fetched 2026-11-07 via curl, printed not saved):
  required root keys project, sources, automation, review; project requires name/authors/license; automation.methods[].method enum
  manual|copilot|agent|autonomous|other with models/framework/tool_setup/cost{wall_time,spend_usd,hardware}/prompting_notes; sources[].relationship enum
  ''|formalizes|adapts|independently-proves|background|other; sources[].author_endorsement enum; related_formalizations[].relationship enum
  ''|builds-on|adapts|independent|supersedes|other; status{scope, sorry_count, sorry_in_definitions, axioms[], main_results[]{declaration,file,sorry_count,axioms,
  comparator_config,literature_dependencies[]}}; fidelity.divergences; review.status free string (suggested unchecked | agent-reviewed | self-assessed |
  peer-reviewed | author-verified | other); alignment freeform.
- PhysProof sorry: scripts/pp-interop/count_sorry_axiom.py (comment/string-stripped token scan of PhysProof/**.lean) -> **40 `sorry` tokens in 19 files, 0 `admit`**;
  matches the CLAUDE.md snapshot "Sorry tokens in source: 40 (= open + permanent)" with "Open: 8 ... Permanent (by design): 32" (CLAUDE.md "Sorry Stats").
  Largest holders (3 each): Foundations/Awareness/Sun, Cognition/AwarenessBridge, Metatheory/{CompressionIntelligence, HonestGaps, LanguageOfThought, PvsNPCompiled,
  TaoICM, TegmarkIPAM}.
- PhysProof axioms: same script -> **101 `axiom` declarations in 44 files** (by dir: Foundations/Pregeometry 29, Physics/QFT 17, Foundations/Metatheory 12,
  Algebra/LieGroup 9, Physics/GUT 6, Targets/* 18, Physics/Quantum 4, Geometry/FiberBundle 3, others 3). Cross-check: committed .axiom-stratification.json
  (generated 2026-11-07T01:10Z, last commit ef1273f89) `stats.total_axioms` 101, by_level {2:23, 3:12, 4:65, 5:1}, level names Mathlib Debt 23 / Physics Standard 12 /
  Physics Extended 65 / Placeholder 1. Committed .axiom-closure-census.json (generated 2026-11-07T01:13Z): scanned 68,337 constants, pure 67,767, impure 570,
  carriers 136 = 60 `*.placeholder` opaque-Prop axioms + 41 other named project axioms + 34 `native_decide`-generated per-use axioms (`..._native.native_decide.ax_*`)
  + `sorryAx` (my categorisation of `carriers` keys). docs/AXIOM-LEDGER.md (s787, 2026-08-03) gives older numbers (163 project axioms) and is itself dated —
  use the census, not the ledger. `native_decide` appears in 51 files (`grep -rlw native_decide --include='*.lean' PhysProof | wc -l`, includes comments).
  .refuted-axioms.json: axioms [] , retired 9.
- Seats/models (git history of the worktree, 8,903 commits since 2026-03-12): Co-Authored-By trailers Claude 899+6, Claude-family model 799+165, Claude-family model 537,
  Claude-family model 142, Claude-family model 506, Claude-family model 400+129, Claude-family model 217+32, Claude-family model 4, Codex 16 (`git log --format='%(trailers:key=Co-Authored-By,valueonly)' | ... | uniq -c`);
  merges of seat branches: codex/ 187, gemini/ 61, claude/ 7 (`git log --merges --format=%s | grep -c "Merge.*<seat>/"`); commit bodies mention "Gemini 4" 341 times.
  Seat definition and harnesses: docs/COORDINATION.md:3 ("Claude Code, Codex, Gemini (Antigravity or the Gemini CLI) and the autonomous loop"), :69-80 seat table.
- Sources: Targets/YangMillsMassGap.lean @dashboard: "THE Clay Millennium Prize Problem" (line 25), ref "Jaffe & Witten, Clay Millennium Problem Statement" (line 32),
  link https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf (line 36); it declares `constructive_yang_mills_existence_axiom`. Physics papers
  appear as @dashboard `links:` "| paper" rows (617 headers, 3b).

### 4b. Draft (YAML-shaped, values sourced above; NOT for the repo)
```yaml
version: "v0.4"
project:
  name: "PhysProof"
  authors: [Mischa]                      # human owner; AI seats go under automation (Stacks lists human formalisers here)
  description: >
    Lean 4 library formalising physics from first principles on Mathlib + Lean-QuantumInfo, plus a metatheory/"honesty" layer
    (documented admissions, axiom census, build-gated axiom/vacuity assertions) and companion papers.
  responsible_maintainers: [Mischa]
  license: "CC0-1.0 (exceptions in NOTICE.md)"     # DIFFERS: Stacks Apache-2.0; PhysProof has third-party Apache/MIT/OFL/CC-BY-SA exceptions
sources:                                # DIFFERS: many heterogeneous sources, not one book with a commit hash
  - title: "Yang-Mills Existence and Mass Gap (Clay Millennium Problem statement)"
    authors: [Arthur Jaffe, Edward Witten]
    id: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf"
    type: "problem statement"
    relationship: "other"               # target statement, NOT "formalizes": the existence is an axiom (constructive_yang_mills_existence_axiom)
  - title: "<physics papers per @dashboard links: rows>"   # one entry per paper, relationship mostly "adapts" or "background"
  - title: "PhysProof companion papers (Papers/<slug>/)"
    type: "original-proof"              # theorems first presented by the formalization
related_formalizations:
  - id: "https://github.com/leanprover-community/mathlib4"   ; relationship: builds-on
  - id: "https://git.sr.ht/~thisness-us/Lean-QuantumInfo"    ; relationship: builds-on   # fork of Timeroot/Lean-QuantumInfo, rev 9eed7dc0
classification:
  arxiv: [math-ph, hep-th, quant-ph, math.FA, math.OA]       # INFERENCE from import profile (1a)
status:
  scope: "Physics foundations, QFT axiomatics/constructive targets, Lie groups, quantum information, metatheory; targets are stated, not all proved."
  sorry_count: 40                       # DIFFERS: Stacks 0. 8 open + 32 permanent-by-design admissions (CLAUDE.md); schema has no field for "permanent by design"
  sorry_in_definitions: UNMEASURED      # needs a per-declaration kind census (sorryAx carriers by def vs theorem); not derivable by grep
  axioms: [propext, Classical.choice, Quot.sound, sorryAx, <101 project axioms: 60 *.placeholder + 41 named>, <34 native_decide-generated>]
                                        # DIFFERS sharply: Stacks lists exactly the standard three; PhysProof's honest list is ~139 names
  main_results:                         # each with its own axioms[] from the closure census; literature_dependencies = named physics axioms
    - declaration: "<YM target theorem>"  ; file: "PhysProof/Targets/YangMillsMassGap.lean" ; axioms: [..., constructive_yang_mills_existence_axiom]
automation:
  methods:
    - method: "autonomous"  ; models: [Claude-5.5, Claude/5.1]  ; framework: "Claude Code (session-loop autonomous loop)"
    - method: "agent"       ; models: [Codex (GPT family)]     ; framework: "Codex"
    - method: "agent"       ; models: [Gemini 4]                ; framework: "Antigravity / Gemini CLI"
    - method: "manual"      # direction, approvals (AUTONOMY.md levels 3-4); DIFFERS: Stacks' manual tier wrote/reviewed proofs (StacksCore)
  spend_usd: "subscription-based usage" # UNCHECKABLE numerically from the repo
fidelity:
  divergences: "conditional-form statements (hypothesis-carrying), opaque-Prop placeholders, totalised operators; see docs/AXIOM-LEDGER.md, census"
review:
  status: "agent-reviewed"              # cross-seat Claude/Codex/Gemini reviews + mechanical gates; no human mathematical peer review (INFERENCE)
  notes: "Build-gated assert_pure_kernel/assert_not_vacuous/assert_axiom_retired in PhysProof.lean (251 assert_ lines); census .axiom-closure-census.json."
alignment: "<per main result: source locator -> declaration -> status Proved | Conditional | Axiomatized | Open>"
```
### 4c. Fields where PhysProof's honest answer differs from Stacks'
1. status.sorry_count: 40 vs 0 — and 32 are *permanent by design* (documented admissions; closing them is AUTONOMY.md Level 3, "Close a honest-open-gap /
   permanent-by-design sorry (policy: close these only alongside a paper revision)", AUTONOMY.md:88; invariant 2 at :111). The schema counts "unresolved sorries" only; it has no category
   for deliberate admissions outside Comparator challenge modules, so PhysProof would have to explain in a note (INFERENCE).
2. status.axioms: Stacks = standard three; PhysProof = standard three + sorryAx + 101 declared project axioms + 34 native_decide-generated axioms (census).
   Stacks forbids new axioms and native_decide (README; CONTRIBUTING per scout facts).
3. sources/relationship: Stacks has one source at a pinned commit, relationship "formalizes". PhysProof's flagship (Clay YM) is a target whose existence is axiomatised:
   honest relationship is "other"/"background", not "formalizes"; companion-paper theorems are "original-proof".
4. project.license: CC0-1.0 + NOTICE exceptions vs Apache-2.0.
5. automation: Stacks = one in-house prover + manual; PhysProof = three AI seats + an autonomous loop, with the human in a direction/approval role, not a proof-writing role.
6. review.status: Stacks "self-assessed" with named human reviewers for StacksCore; PhysProof has no human mathematical reviewer tier analogous to StacksCore;
   nearest honest value "agent-reviewed".
7. status.main_results[].axioms / literature_dependencies: natural fit for PhysProof's per-declaration census (every main result has a measured axiom set);
   Stacks did not fill main_results at all (only freeform alignment of 3 samples). This is a field where PhysProof could report *more* than Stacks (INFERENCE).
8. sorry_in_definitions: Stacks 0; PhysProof unmeasured (route: classify sorryAx carriers in the census by declaration kind).

## 5. Stacks as a target / benchmark / channel

### 5a. Open tasks (measured, stacks-data/api_tasks.json)
Top-level keys: schema_version, catalogue_version, credit, authorship, source_catalogue_sha256, reference_policy, blueprint_requirements, acceptance, tracks, tasks.
275 tasks; kind: theorem 110, construction 86, comparison 34, API 28, example 17; **review_status "proposed" 275/275; implementation_ready False 275/275;
coverage_status "inventory_review_needed" 275/275; issue_url set 0/275**. authorship: "AI-assisted mathematical task proposals; maintainer blueprint review pending";
credit: "References collected by Jesse Thorner"; reference_policy: references are "reading leads ... no missing-library result is certified by this catalogue".
blueprint_requirements include "Agree scope and target modules with a maintainer before implementation"; acceptance includes "a maintainer reviews mathematical
fidelity". Tracks (first 20 ids): desc, quot, cmpl, dual, hcov, chow, logg, cata, dgmo, vect, perf, defo, etal, local, pic, fgrp, gbun, adic, bira, curv — all algebraic
geometry (e.g. "desc" = Descent and purity, chapters [35, 38]).
Implications (INFERENCE): (i) no task has a fixed, maintainer-approved statement, so there is no ground truth to grade a PhysProof seat's attempt against;
(ii) the subject matter is far from PhysProof's (section 1); (iii) contributing requires the claim-issue + blueprint route (CONTRIBUTING, scout facts), which is
external communication: AUTONOMY.md Level 4 (AUTONOMY.md:100 "Communicate externally (... file GitHub issues on other repos, reply to reviewers)") — Mischa only.
Private practice (no outward action) is possible in principle but needs a separate Lean v4.35.0 + Mathlib v4.35.0 environment and a local build of each task's
import closure (2b), and would be self-graded only (compile + axiom check), i.e. the same "unreviewed frontier" status the Stacks README warns about.

### 5b. WRONG / CONDITIONAL / PARTIAL as detector calibration cases
Library labels (api_library.json entities[].status): wrong 6 (03SS, 0780, 0DIR, 0F2W, 0FBC, 0G8C), conditional 9 (03W0, 03YU, 048U, 08JX, 0AK2, 0DKD, 0DN9, 0E57, 0H57),
partial 15 (03UE, 04LF, 06AB, 06V7, 07ZV, 0A0T, 0B0X, 0B9U, 0CB8, 0CR2, 0CVG, 0DJV, 0DRA, 0EFK, 0FSC). Entity records carry only tag/kind/status/chapter/section/
source_order/sources/declarations — no reason text (key tally over all 16,819 entities).
Two source reads (repo/Stacks @5ed82d1):
- 0F2W (WRONG): StacksFrontier/AlgebraicGeometry/MoreMorphisms/AffineStratification/CoverBound.lean:147 `@[stacks 0F2W]` on
  `affineStratificationNumber_le_of_isOpenCover (X : Scheme) [X.IsSeparated] ...` — the Lean source carries **no "wrong" marker**; the label lives in the site data only.
  INFERENCE: the added `[X.IsSeparated]` is where the Lean statement departs from the tag (unverified against the Stacks text).
- 03W0 (CONDITIONAL): StacksFrontier/NumberTheory/TraceFormula/GeometricMonodromyFiniteness.lean:~288-323: docstring "The theorem is Gaitsgory's, it is not proved
  here, and the source states it as conditional"; the unproven inputs are explicit binders `formalism`, `satake`, and `hGaitsgory : ∀ F, ... → IsTrivialOnOpenSubgroup ...`;
  proof = one lemma applied to `(hGaitsgory formalism satake hproj hℓp hn)`; the `@[stacks 03W0 "..."]` comment states what is hypothesis and what is proved.
  This is the "literature result as hypothesis" shape — what PhysProof calls a specified / conditional-form statement — but *disclosed in the attribute comment*.
Small actual run (Python text detectors only, no Lean; PhysProof scripts with `--root`, which per their argparse help "skips writing the production report file";
worktree `git status --porcelain` empty before and after). Sample: scripts/pp-interop/fetch_sample.py fetched the StacksFrontier modules of every wrong/conditional/
partial tag (first 2 modules per tag) plus a seeded (20261107) random 30-tag lean_ok lemma/theorem control set: files wrong 8, conditional 14, partial 22, control 37
(81 `git show` calls; manifest scripts/pp-interop/sample_manifest.json; data in scripts/pp-interop/stacks-sample/<status>/).
- `python3 -I <worktree>/scripts/detect-conditional-form.py --root <sample>/<status> --summary`: conditional "0 conditional-form, 0 tautological / 87 total theorems";
  wrong 0/58; partial 0/178; control 0/416. => recall 0 on the 9 labelled conditional tags; the detector's primary signal (anonymous-constructor proof made of hypothesis
  names, script docstring lines 1-20) does not cover "apply one lemma to a hypothesis that *is* the literature conclusion" (03W0 shape). INFERENCE: a labelled false-negative class.
- `detect-unused-hypothesis.py --root ... --summary`: conditional 3 findings (2 high-confidence), wrong 0, partial 0, control 3 (0 high). The 2 high-confidence hits
  (`exists_flat_resolution` hM, `kFlat_stalkComplex` hP in StacksFrontier.AlgebraicGeometry.Spaces.Perfect.TorIndependentDerivedPullback, lines 427/537) bind
  `(hM : M.IsStrictlyLE b)`, where `CochainComplex.IsStrictlyLE` is an `abbrev` of the class `IsStrictlySupported` (PhysProof's Mathlib:
  Algebra/Homology/Embedding/CochainComplex.lean:103, Embedding/IsSupported.lean:43). An explicit binder of class type is a local instance, so name-absence in the
  body does not mean unused: INFERENCE (not Lean-checked) both are false positives — the same lesson as project memory "instance_binders_are_not_cosmetic".
- `detect-exfalso-vacuous.py --root ... --summary`: 0 findings in all four sets.
What this shows (INFERENCE): Stacks' labelled set is small (30 tags) but *externally labelled* and written in a different house style, which is exactly what PhysProof's
in-house corpus (tests/honesty-fraud-corpus/, 23 entries incl. conditional_form_fixture.lean, unused_hypothesis_fixture.lean, exfalso_vacuous_fixture.lean) lacks.
Caveats: Stacks' WRONG means "the Stacks text is wrong/needs a fix" and CONDITIONAL is often conditional *in the source itself* (03W0), so these are labels about
statement fidelity to a book, not about vacuity; they calibrate a fidelity/disclosure detector more than a vacuity detector. Positive controls must be checked to be
real positives before use (project memory "a mutant is a control only once proved false"). Labels come from api_library.json, which the Stacks review calls
"self-assessed" (scout facts), so they are not ground truth either.

### 5c. Other channels (INFERENCE unless cited)
- Read-only use of the public site API (/api/entity/<TAG>, /api/search, scout facts) as a lookup for any future algebraic-geometry statement: no governance issue
  (no outward action), low value today (section 1).
- Upstream contribution, issue reports (e.g. reporting a suspected mis-labelled tag), or claiming tasks: Level 4 (Mischa only).
- Mathlib-mediated reuse: everything Stacks upstreams into Mathlib (StacksCore is "brought to Mathlib standards", README) reaches PhysProof through its normal
  Mathlib bumps, with no new dependency. This is the zero-cost path.
