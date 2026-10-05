> **Provenance (merged s913, 2026-10-04).** This is the *Mac seat* line's session 913 (ChatGPT Atlas / Codex on a MacBook, 2026-10-03), which pushed only to sourcehut. Both lines numbered a session 913 independently; in the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-913.md` on sourcehut/main at 68b72f3cb..bcf4c0c76). The same-numbered file without the suffix is the Linux line's session. The text below is unaltered. Read it with three dated corrections, none of which the author could have known (neither seat could see the other's commits): (1) **Parallel work.** Generator uniqueness (`StronglyContUnitaryGroup.eq_of_generator_eq`, `generator_injective`) had already been proved on the Linux line four days earlier (b17079352, 2026-09-29), which in the same commit retired `stones_theorem_bijection_nontrivial_axiom`; so "the Stone bijection axiom remains" below is true of the Mac tree at 68b72f3cb and was already false of the Linux tree. Where both lines declared the same name the merged tree keeps the Linux line's declaration; this session's genuinely different content is kept under distinct names (see the merge commit). (2) **Counts** (8760 jobs, 12975 declarations, 449 modules, 7 open / 32 permanent / 649 done) are the Mac tree's at that commit, not the merged tree's. (3) **Heartbeats** "674" and "675" cited below are this line's labels; in the merged `heartbeats.md` they are 676 and 677 (each entry keeps its original label and date). "Session 912" continuation work of 2026-09-27 referred to below was likewise done on the Mac line.

# Session 913 — 2026-10-03 (one generator, one motion)

## Goal

Prove that two strongly continuous one-parameter unitary groups with the same
generator are equal. This is the uniqueness part of the Stone correspondence,
a bounded step toward replacing `stones_theorem_bijection_nontrivial_axiom`.
The approved scope preserves that axiom and every existing theorem statement.
The approach is to differentiate the cross-inner product of the two orbits,
use generator symmetry to make its derivative zero, and extend equality from
the dense generator domain to the whole Hilbert space.

**Outcome:** the approved uniqueness target is proved and integrated, with four
core theorems and two concrete control theorems guarded as pure-kernel. The full
repository build passed 8760 jobs. No tracked `sorry` was closed and no axiom
was retired; the Stone bijection axiom remains at its original type.

## What we proved

The proof agent established `StronglyContUnitaryGroup.hasDerivAt_apply` and
`hasDerivAt_apply_generator`: for a vector in the generator domain, the orbit
has derivative `i • U(t)(Ax)`, equivalently `i • A(U(t)x)`. The defining
punctured difference quotient and the group law provide the derivative;
the existing domain-invariance and commutation theorems give its second form.

`StronglyContUnitaryGroup.eq_of_generator_eq` proves actual equality of the
groups from equality of their complete unbounded operators, including domains.
For a vector in the common domain, symmetry cancels the two derivative terms
of `⟨U(t)x, V(t)x⟩`. Its value is therefore its value at zero. The squared-norm
identity and unitarity force `U(t)x = V(t)x`. The equalizer of two continuous
linear maps is closed, so density extends this equality to every vector.
Structure equality then uses equality of the operator family and proof
irrelevance for its laws.

The independent reviewer checked the sign convention, both domain transports,
the conjugate-linear first inner-product slot, and the dense-extension step.
The argument needs symmetry of the existing generator; it invokes neither
the Stone bijection axiom nor a self-adjointness premise.

`generator_injective` packages the result for the eventual bijection.
`exists_generator_domain_eq_and_ne` constructs zero-speed and unit-speed
phase groups on the nontrivial Hilbert space `ℂ`: both generator domains are
all of `ℂ`, but the groups disagree at time `π` on the vector `1`.
`exists_full_domain_nonzero_generator` supplies a full-domain generator
sending `1` to `1`, checking the sign and a nonzero instance. An inline
positive control also identifies an arbitrary group's exact phase orbit from
its full domain and scalar generator values, using the new uniqueness theorem.
These controls compiled in the isolated probe, the source module, and the full
repository build.

## What we advanced but didn't complete

The remaining full Stone construction still needs a strongly continuous
unitary group built from the spectral exponential and a proof that its
generator is the original self-adjoint operator. The uniqueness theorem will
identify two such groups once their generator equalities have been proved.
It supplies no existence theorem, and this session does not retire the
bijection axiom or close a tracked `sorry`.

## What worked / what didn't

The initial statement audit found the needed symmetry, invariant domain,
commutation, and density facts already present. This made a direct calculus
proof possible without entering the remaining spectral-construction work.
An expected failing `#check` and pure-kernel guard first confirmed that the
new theorem was absent. The target baseline passed 2962 jobs.

The first proof probe exposed four local elaboration issues: function
composition normalization, dependent transport of operator values, the
orientation of a domain rewrite, and an unnecessary simplification. These
were bookkeeping around an unchanged mathematical statement. Importing the
verified baseline into a small probe shortened iteration compared with
rebuilding the large Stone module for every edit. Several simultaneous
session-opening Lean audit probes caused memory pressure; subsequent proof
probes ran one at a time.

The full rebuild took about 44 minutes on this Mac, much longer than the
isolated target check. Most of that cost was in downstream QFT and target
modules. The final root module took 109 seconds. A small proof in a widely
imported module still has a substantial integration cost.

## Proof patterns discovered

- Conserved cross-inner product: when two unitary flows share a symmetric
  generator, differentiate their pairing, cancel the conjugate imaginary
  coefficients, and recover orbit equality with `norm_sub_sq`.
- Dense closed equalizer: prove equality of two continuous maps on a dense
  generator domain, then use `Dense.induction` and `isClosed_eq` to cover all
  vectors without pretending the unbounded generator is everywhere defined.
- Dependent operator transport: equality of unbounded operators must transport
  both the domain submodule and its value map; equality of domains alone
  provides no equality of the two time evolutions.
- Scalar phase controls: construct rotations directly on `ℂ`, compute their
  generators by the exponential difference quotient, and distinguish two
  speeds at `π` to refute a domain-only weakening.
- Full-environment trust guards: repeat the six module-level pure-kernel
  assertions in the root import module so sibling imports are included in
  the final verification environment.

## Difficulty calibration

- `StronglyContUnitaryGroup.eq_of_generator_eq`: rated MEDIUM, actually MEDIUM
  — the existing domain lemmas carry the analysis; dependent transports
  and real-versus-complex scalar normalization account for the proof repairs.

## Literature

Stone's correspondence originates in M. H. Stone, *On One-Parameter Unitary
Groups in Hilbert Space*, Annals of Mathematics 33(3), 643–648 (1932),
[DOI: 10.2307/1968538](https://www.jstor.org/stable/1968538).
The [IMPA spectral-theory notes, page 5](https://w3.impa.br/~linares/teoria-espectral-2020/notes-2020/stone%20theorem.pdf)
give the standard uniqueness argument by differentiating the squared distance
between two orbits. Our proof differentiates the cross-inner product first
and then applies the squared-distance identity. Lean makes the common-domain
membership and the final density extension explicit. This is a formalization
of that classical argument, not a new mathematical uniqueness principle.

## Formalization insights

The phrase "same Hamiltonian" must include the domain of an unbounded
operator. Its values are functions on a subtype, so transporting their
equality is a separate task from transporting membership. This is exactly
where the first probe needed repair.

Symmetry is sufficient for this uniqueness argument even though the full
Stone theorem concerns self-adjoint operators. The stronger existence and
surjectivity claims have different obligations. Keeping these distinctions
visible makes the remaining work smaller without weakening what it must prove.

## In plain language

Imagine two moving arrows that begin together. Their lengths stay fixed, and
their shared motion rule keeps their mutual alignment fixed too. There is
then no room for them to separate. The proof first establishes this for the
states where the generator is defined, then uses approximation to cover all
states. Knowing this does not yet construct the motion from a proposed rule.

Analogy confidence: 87/100

Breaks down where: the arrows stand for vectors in a possibly infinite-dimensional
complex Hilbert space, and their alignment is a complex inner product.

## How this connects to the mass gap

The Yang–Mills construction needs a sound bridge between a Hamiltonian and
unitary time evolution. Generator uniqueness makes the time-evolution side
unambiguous once the Hamiltonian, including its domain, is fixed. It belongs
to charter Layer 1 and can serve the later Stone construction; it proves
neither the existence of a Yang–Mills Hamiltonian nor positivity of a mass gap.

## What should happen next

Build the spectral-exponential group at the existing Borel calculus grade,
prove strong continuity and identify its generator. Only then use
`eq_of_generator_eq` to supply the uniqueness part of the full correspondence.
The exact domain equality is the important obligation; a formula on a smaller
core is not automatically the required equality of unbounded operators.

### Previous predictions

The earlier suggestion that group uniqueness required essentially the whole
Stone theorem was too pessimistic. The audited statement separates it from
the remaining existence construction using symmetry and density already in
the repository. The unbounded Borel identifications listed in the older
carry-forward have already landed and were not repeated here.

### Predictions for next session

- Spectral-exponential group and generator identification in
  `StonesTheorem.lean`: HARD, roughly 250–500 additional lines after a fresh
  scope check. Reuse bounded Borel multiplicativity and dominated convergence;
  the principal risk is proving both directions of the generator-domain
  equality, not proving uniqueness a second time.

## Open questions

Can the new orbit-derivative lemmas be reused directly in the generator
identification, or will a spectral truncation argument require a separately
stated core-to-maximal-domain lemma? This session did not compile that route.

## Sorry status changes

No tracked `sorry` is closed and no axiom is retired by this new theorem.
The opening classifier reports 7 open declarations, 32 permanent admissions,
and 649 headline done entries (554 genuine, 21 specified, 74 axiom-discharged).
There is also one orphaned open database record. The final source scan still
finds 39 admissions: 7 open and 32 permanent. The scanner's raw 663 is not the
classified headline.

## Session audit (22 dimensions)

Opening briefing: **17/22 PASS | 5 warnings | 0 critical | 0 skipped**.
Warnings concern axiom traces (two unrelated queries timed out), compiler
trust reporting, import hygiene, background environment replay, and the
existing vacuous-axiom report. These are not a clean bill of health for the
whole library. The new theorem's own pure-kernel probe passed; full-import
guards and the final build also passed. `make audit` returned zero critical
and zero high findings; its 36 informational axiom-trace records remain.

Validation output:

```text
LEAN_NUM_THREADS=4 LAKE_NO_EMIT=1 bash scripts/lake-build.sh
Found 0 errors in 12975 declarations (plus 14568 automatically generated ones)
All linting checks passed!
Build completed successfully (8760 jobs).
Exit: 0

eq_of_generator_eq: [propext, Classical.choice, Quot.sound]
generator_injective: [propext, Classical.choice, Quot.sound]
smoke-session-svg: 2 SVG(s) clean
```

The six local and root pure-kernel guards cover both derivative helpers,
uniqueness, injectivity, and the two concrete existence/counterexample controls.
No `sorryAx`, project axiom, or `native_decide` is in the checked closures.
The sorry-documentation audit reports the existing convention mismatch: all
seven non-permanent admissions carry `-- NOTE:`, while its enforced
`-- SORRY STATUS:` field is absent. No noncomputable-creep violation was found.

Documentation-read compliance is not attested: the transcript verifier reports
0/41 full `Read` calls, while this harness used shell reads, some of which were
truncated. This entry does not claim that the entire mandatory corpus was read.

The closeout audit found that the lifecycle would delete an unrelated branch
with an unmerged commit. A separate preservation ref now retains it. The
pre-existing dirty `META/s912-unbounded-scope/PLAN.md` is outside this task and
will be kept out of the broad session commit. No source signature was weakened.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`: derivative and
  uniqueness proofs, concrete controls, and local trust guards.
- `PhysProof.lean`: full-import pure-kernel guards.
- `JOURNAL/session-913.md`, desktop/mobile session SVGs, and `heartbeats.md`:
  the technical record, mathematical artwork, and reflection.
- `META/stone-uniqueness-2026-10-03/`: task tracking and build/review evidence.
- Session lifecycle state and generated reports: refreshed by normal tooling.

## What was strange or interesting

The proof gets uniqueness from a weaker property than the complete Stone
correspondence needs. That does not reduce the eventual existence obligation;
it identifies a part of the construction that can stand on its own today.

## Activity log highlights

The live feed records the statement audit, domain distinction, symmetry-only
route, verified baseline, expected missing-theorem failure, and first
pure-kernel probe success. Public event retrieval confirmed that the emitted
messages reached the dashboard rather than only the local activity log.
Heartbeat **674**, "The domain is only half the rule," was written at the
probe-to-integration checkpoint and verified on `/api/heartbeats` with an
HTTP 200 response and matching content. Its wording deliberately records the
build as still pending at that time.
Heartbeat **675**, "The cost of one shared import," records the completed
full build and its integration cost. Desktop and mobile session artwork both
pass strict twin/sketch/contrast checks and link to the uniqueness theorem.
