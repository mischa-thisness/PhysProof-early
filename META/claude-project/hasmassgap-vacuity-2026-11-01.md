# `HKTheory.hasMassGap`: review of the separation defect

*Claude seat, project thread "Verify the mass gap vacuity finding". Work done 2026-11-04 to
2026-11-07; the filename keeps the 2026-11-01 date of the report under review.*

*Source basis: `origin/main` ef1273f89. `PhysProof/Physics/QFT/Axioms/HaagKastler.lean`,
`WightmanAxioms.lean`, `PhysProof/Physics/QFT/FreeField/`, `PhysProof/Analysis/ComplexAnalysis/` and
`PhysProof/Analysis/SpectralTheory/` are unchanged from 1931d7e32, the commit whose oleans every probe
was compiled against. Line numbers refer to `HaagKastler.lean` unless another file is named.*

**Decision needed from Mischa: section 6. Nothing on `main` has changed.** Any change to a Lean
statement, a public count or the honest-count taxonomy is gated (DIRECTIVES s837, "file and wait").
I do not read the 01:44Z message "Do what is best for all open questions" as approval: it predates the
03:13Z escalation, and the integration receipt records it as covering the round-2 landing options.

**Nothing here is in the build.** Every Lean result below is a standalone compile of a probe against
main's oleans, with `#print axioms`, and sometimes `leanchecker` replay. None has gone through
`scripts/lake-build.sh`, `make integrity` or the honesty detectors in the repo.

## 1. Result

1. **`hasMassGap` is false on the free massive scalar net, at every `Δ`.** A standalone probe proves
   `DensityRoute.free_scalar_not_hasMassGap : ∀ m hm Δ, ¬ (theory m hm).hasMassGap Δ`, with no `sorry`
   and only `propext`, `Classical.choice`, `Quot.sound` (I recompiled it on 2026-11-07: 12 modules, 42 axiom prints, all standard; the rebuilt sources match the SHA-256 hashes the fleet recorded before the reboot). The step that was open on
   2026-11-04, real-linear density of tube vectors, is proved there in about 1,600 lines by a Gaussian
   identity (section 3). It is also a published theorem: Araki 1963, Lemma 7, and the proof of
   Strohmaier 2000, Theorem 5.1, both read in full text.
2. **The axiom's intended reading is false for the free field.** The actual free net is realized in the
   actual free Wightman theory, bounded-cyclic, with gap `2πm` and a nondegenerate vacuum, and fails
   `hasMassGap` (`free_realization_not_hasMassGap_of_density` compiled with density as a hypothesis; the unconditional combination is being compiled by a skeptic, see the follow-up). As typed, `borchers_wightman_hk_gap_transfer` stays consistent,
   because its net is opaque and a one-point net models it.
3. **What Fredenhagen 1985 proves is different, and it is now kernel-proved.** I read the paper (three
   pages, Project Euclid scan). His theorem is abstract: a commutation premise
   `[e^{iHt} A e^{-iHt}, B] = 0` for `|t| ≤ τ`, spectrum in `{0} ∪ [m,∞)`, a unique zero eigenvector.
   No regions, no distances. A probe proves it with his exact prefactor (`fredenhagen_1985`) and shows
   its premises hold on the free net with nonzero covariance (recompiled 2026-11-07: 10 modules, 94 axiom prints, all standard).
4. **A real theorem can replace the axiom pair.** `realized_transfer`, compiled with no project axiom,
   says that any net realized in a Wightman theory with `qft.hasMassGap Δ` and a nondegenerate
   zero-energy subspace satisfies Fredenhagen's clustering at rate `Δ`. Nondegeneracy cannot be derived
   from `WightmanTheory` as written (a compiled counter-model satisfies every field) and cannot be
   dropped (with a gap, the bound is equivalent to it).
5. **The s1026 "resolved" record does not settle this.** `hasCausallyCompleteMassGap` has no witness on
   a net with excitations, its truth is open, and the recorded falsifier is useless on both of its
   readings (section 7).
6. **No proof depends on any of this.** 22 declarations in two files reach these predicates in the
   kernel, and no theorem under `PhysProof/Targets` does. The Millennium capstones use the Wightman and
   OS predicates, which have their own flagged problems. The exposure is public text and ledgers: the
   Pillar 1 headline list, `.sorry-db` tags, the Yang-Mills paper and a `next-step.md` that still points
   work at a refuted target.

**Recommendation: option 1, retire the two axioms by proof (section 6).**

## 2. What was checked, and how far to trust it

Grades used below:

- **K**: standalone compile, no `sorry`, `#print axioms` showing only the three standard axioms. Agents
  wrote these probes; I recompiled them myself, as noted per row.
- **H**: hand argument, not machine-checked. **N**: floating-point numerics, evidence only.
- **R**: primary text read. **A**: abstract, review or secondary source only.

A reboot on 2026-11-06 wiped the RAM scratch disk that held the probes. I rebuilt every file from the
recorded tool calls in the session transcripts and recompiled them on 2026-11-07 against the same
oleans : 72 compiles across six groups, all exit 0, no `sorry`, 504 axiom prints. The only nonstandard print is the expected one: `freeWightman_eq` states an equality with the repo's `freeScalarField`, which carries `freeScalarField_locality_axiom`. The evidence folder holds the rebuilt files.

| Claim | Grade | Evidence folder |
|---|---|---|
| `free_scalar_not_hasMassGap`, every `m > 0`, every `Δ` | K | `density-kernel/` |
| `oneParticleTubeDensity`, `witnessTubeDensity`, `symplecticTubeUniqueness` | K | `density-kernel/` |
| Reduction of `¬ hasMassGap` to density, explicit witness, duality step | K | `round1/density/` |
| `hasMassGap_iff_bounded_estimate`, `not_hasMassGap_of_tube_approximation` | K | `round1/chain/` |
| Fredenhagen 1985, exact prefactor, PVM and self-adjoint-operator forms | K | `fredenhagen/` |
| Its premises hold on the free net with nonzero covariance, at every `τ` | K | `fredenhagen/` |
| `wightman_fredenhagen`, `WightmanRealization`, `realized_transfer` | K | `wightman-tie/` |
| `vacuum_unique_does_not_give_nondegeneracy`, `fredenhagenBoundAt_iff` | K | `wightman-tie/` |
| `intended_gap_transfer_false` | K | `wightman-tie/` |
| `HasCommutationClustering` on the free net: exactly `0 < Δ ≤ 2πm` | K | `commutation/` |
| Commutation predicate and `hasMassGap` are incomparable | K | `commutation/` |
| Collar predicate on the free net: exactly `0 < Δ ≤ 2πm` | K | `round1/rate/` |
| Chain `hasMassGap` ⟹ `hasCausallyCompleteMassGap` ⟹ collar, same `Δ` and `C` | K | `round1/chain/`, `round1/candidate/` |
| No uniform collar bound on causally complete rods, nor on double cones | K | `round1/rods/`, `doublecone/` |
| One-point net proves the headline; joint model of both axioms | K | `round1/audit/` |
| The s1026 falsifier cannot fire on its natural reading | K | `round1/audit/` |
| 25-constant kernel closure, with planted controls | metaprogram run, not a `#print axioms` theorem | `round1/audit/` |
| Real-linear tube density is published | R | `literature/` |
| Truth of `hasCausallyCompleteMassGap` on the free net | **open** | section 4 |
| Truth of the distance form on double cones | **open** | section 4 |

Independent checks, beyond the authors' own:

- Each Lean group was rechecked by a separate skeptic who recompiled it in a fresh directory, compared
  the statements against the repo's definitions, and planted mutants that broke the build where
  predicted: round 1 (seven reviewers plus a claim-by-claim checker), the commutation group (13
  mutants), the double cones (6 mutants), the density chain (12 mutants plus a planted `sorry` control),
  and a third round, after the reboot, on Fredenhagen, the Wightman tie and the density mathematics (pending at the first commit of this record; results in the follow-up commit).
- The density chain's central identity was also checked numerically at 70 to 170 digits by two
  skeptics, with wrong-mass and wrong-dispersion controls that fail.
- I recompiled every round-1 probe myself (12 files, 74 axiom prints, none nonstandard) before the
  reboot, and every rebuilt file after it.

## 3. Why the tube breaks `hasMassGap`

Write `μ = 2πm`. Mathlib's Fourier convention puts the one-particle energy at `2π ω_p`, so `2πm` is the
mass gap in the repo's units (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`).

Take `box` near the origin and the tube `{|q⁰| < T, |q¹ - (T+16)| < 1/4, |q²| < 1/4, |q³| < 1/4}`. Its
centre recedes as `T` grows. The two regions stay spacelike, and their invariant interval grows like
`√(27.5 T)`, so `hasMassGap` forces every covariance between them below `C ‖a‖ ‖b‖ e^{-Δ√(27.5 T)} → 0`.
The tube's causal envelope always contains the fixed `separatedBox` around `(0,24,0,0)`, and the repo
proves (`separated_box_nonzero_control`) a nonzero covariance between `box` and `separatedBox`.

Density closes the gap: every real test supported in `separatedBox` has its one-particle vector in the
closed real-linear span of the tube's vectors. Then norm-1 Weyl unitaries in the tube approximate the
target on the vacuum vector, and strong continuity of `v ↦ U_t(v)Ω` (already in the repo) carries the
covariance across. Real-linearity is the point: complex Reeh-Schlieder density holds for any open region
but gives no norm bound.

**How density was proved.** Codex had already built most of the frame in October:
`FreeScalarLocalRealKleinGordon.finite_tube_closure_criterion` (the exact real double-orthogonal iff)
and `FreeScalarKleinGordonRegularization` (smooth real Klein-Gordon coefficients that vanish on an
eroded cylinder). What remained was unique continuation from the cylinder to the diamond. The fleet
found a route needing neither Carleman estimates nor sphere integrals. For a coefficient `u` of mass
`m`, a Gaussian in space about a point `c` equals, up to an explicit scalar, a Gaussian in time at `c`:

  `∫ e^{-l‖x-c‖²} u(t,x) dx = (π/l) e^{π²m²/l} ∫ e^{-lτ²} u(t+τ, c) dτ`

This follows from the Gaussian Fourier transform and `ω² = ‖p‖² + m²`. Vanishing on the cylinder then
makes the time side decay like `e^{-l D²}`. A Lerch-type argument turns that decay into vanishing
exponential moments on a ball, Stone-Weierstrass on exponentials gives `u = 0` there, and a partition of
unity passes to arbitrary compact tests. Five leaves of 100 to 240 lines; 1,573 lines for the chain.

**Explicit family (N only).** Using the exact shell-to-axis identity
`∫₀^R I₀(μ√(R²-t²)) cos(Ωt) dt = sin(PR)/P`, `Ω² = P² + μ²` (checked numerically below `4e-11` at
`μ = 1`, and at 70 to 170 digits by skeptics), a family with `|cov|` of order `1/T` violates
`hasMassGap` at `μ = 1`, `C = 1`, `Δ = μ` between `T = 10` and `T = 20`. This is a cross-check, not
part of the proof.

Corrections to the original report's wording, none of which changes its conclusion:

- "The tube's algebra reaches the double cone" is imprecise. `regionAlgebra` is norm-closed, and the
  literature statement concerns von Neumann algebras. Only vacuum-vector approximation holds and is needed.
- The tube's centre must recede. With a fixed centre the interval does not grow.
- The covariance of the repo's witness pair is tiny: below `4 e^{-19μ}` (`control_nonzero_at_positive_collar`).

## 4. The four predicates compared

| | `hasMassGap` :811 | `hasCausallyCompleteMassGap` :845 | collar (candidate) | commutation (candidate) |
|---|---|---|---|---|
| Premise | all-pairs interval of the regions as given | all-pairs interval of `O''`, `V''` | a common time collar of radius `r` | `[α_t a, b] = 0` for `|t| < r` |
| Free massive net | **false at every Δ** (K) | open | true exactly on `0 < Δ ≤ 2πm` (K) | true exactly on `0 < Δ ≤ 2πm` (K) |
| Relation to `hasMassGap` | itself | implied by it (K) | implied by it (K) | incomparable (K) |
| Published theorem behind it | none found | none found | none; a geometric sufficient condition for Fredenhagen's premise | Fredenhagen 1985, his literal premise (R) |
| One-point net | satisfies | satisfies | satisfies | satisfies |
| Two-point constant net | fails (K) | fails (K) | fails (K) | fails (K) |

All four are clustering predicates with no spectral content, which is why the one-point net satisfies
each. `HKTheory.spectralCondition` (:750) is only time invariance.

**The completed predicate.** Its truth on the free net is open; nothing here refutes it.

- `Rods.lean` compiles causally complete bounded pairs with completed separation `≥ d²` and no collar
  of radius `r` along any unit timelike direction. So Fredenhagen's theorem does not yield it by the
  collar route. That is a statement about the route, not the correlation.
- No published source read states clustering with an all-pairs distance and a uniform constant.
  Fredenhagen's own introduction says the older distance estimate has a volume-dependent constant and
  gives no information for more complicated geometry.

**Double cones.** I had written that the collar loses little on double cones. That was wrong. A compiled
family of opposite-boosted double cones has collar radius over invariant distance tending to 0
(`no_uniform_collar_constant`), and the infimum is 0 even at fixed relative rapidity. The ratio is
exactly 1 for parallel axes, and also for some tilted pairs. The distance form on double cones is
implied by `hasMassGap`, false above `2πm`, and open in between.

**Commutation versus `hasMassGap`.** Neither implies the other (`clustering_hasMassGap_independent`).
A white-noise net satisfies `hasMassGap` but not the commutation predicate; it also lacks a strongly
continuous time action, so it is far from a QFT. The completion of the free net satisfies the commutation
predicate but not `hasMassGap`. So retargeting the axiom to the commutation form would change the axiom
base, not weaken it. Retargeting to the collar form would weaken it.

## 5. Consumer map and blast radius

**What each declaration asserts today.** Rows marked † carry project axioms.

| Declaration | What it actually says |
|---|---|
| `HKTheory.hasMassGap` :811 | `Δ > 0` and a uniform `C` bounding the truncated correlation by `e^{-Δd}`, `d` the raw pairwise interval. False on the free net. The docstring has no defect note. |
| `hasCausallyCompleteMassGap` :845, `_of_hasMassGap` :859, `_apply_of_causallyComplete` :870 | The same on completions, plus monotonicity and restriction lemmas. |
| axiom `borchers_wightman_hk_net` :1174 † | An uninterpreted function `WightmanTheory → HKTheory`, carrying only itself. Nothing ties the net to `qft`. |
| axiom `borchers_wightman_hk_gap_transfer` :1247 † | The only statement about that net. Consistent as typed; its intended reading fails for the free field. |
| `BorchersWightmanHKNetProperty` :1206 | The bare existential, true for every `qft` via the one-point net. |
| `borchersWightmanHKNetProperty` :1280 †, `wightman_to_haagKastler_unconditional` :1327 † | Same conclusion. They carry both axioms and need neither (compiled). |
| `wightman_to_haagKastler` :1062 | Returns its hypotheses. |
| `.hk`, `.gap_transfer`, `.hk_hasMassGap`, `.exists_hk_hasMassGap_of_qft`, `.iff_existential` :1360-1485 | Projections of an arbitrary witness, not the Borchers net. |
| `.localAlgebraNet`, `.locality`, `.poincareAction`, `.vacuum`, `.vacuum_positive`, `.vacuum_normalized`, `.vacuum_invariant` :1391-1458 | Fields of that arbitrary net. `.locality` is not derived from Wightman locality. |
| `massGap_information_bridge` :1743 | Its conclusion mentions no `hk` and holds iff `0 ≤ Δ` (compiled); only positivity of `Δ` is needed. |
| `hasMassGap_of_bounded_estimate`, `hasCausallyCompleteMassGap_of_bounded_estimate` (`FreeScalarUniformCovarianceTransfer`) | Conditional. The first premise is now refuted. |

That is 25 constants, 22 of them strict consumers. A further 20 declarations in five modules restate the
clause through `BoundedCovarianceEstimate` without naming it. Registries list the headline in
`docs/pillar-criteria.json:110` (`headline_theorems`) and tag it in `.sorry-db` as `capstone`,
`honest-unconditional`, `genuine`, blocking `ym_mass_gap`, `lcqft`, `digital_physics`. No kernel
dependency backs those tags.

**Blast radius of each route, as measured.**

- **Collar retarget** (`round1/candidate/candidate.patch`): one predicate, 7 helpers, 2 chain theorems
  added; 6 same-name types change, 2 projections renamed, no proof text breaks. The patched file, all 43
  downstream modules and the root compiled against an overlay. Public counts from a private detector run:
  `total_theorems` +7, signature entries for the file 70 to 80. The signature registry has no axiom kind,
  so it raises nothing on the weakening of the axiom or of the headline.
- **Causal-completion retarget** (`round1/candidate/cc-variant.diff`): 12 lines, 8 same-name types
  change (it keeps the two projection names). Only `HaagKastler.lean` itself was compiled.
- **Retire by proof** (option 1): see the stages in section 6. Not yet compiled as a repo patch.

Paper text that is wrong under every option: `Papers/yang-mills/drafts/06-capstones.tex` lines 626-638
and 674-709, `07-axioms.tex` lines 120-130, `index.html` around 572, 863, 1093, then the re-bundle.

## 6. Decision

**1. Retire the axiom pair by proof (recommended).** Replace the two axioms with the compiled
`realized_transfer`, restate the headline as that theorem, and keep `hasMassGap` with its refutation
frozen beside it. The project then asserts something true with real content, proved in house, instead of
an opaque existential a one-point net satisfies. Cost: a substantial landing (stages below), two fewer
axioms that must be presented as retirement by construction, and a Pillar 1 headline whose statement
changes.

**2. Record only.** Land the refutation and the new theorems as additions, label the pair in the s919
degenerate-statement register (`borchers_wightman_hk_net` meets its criterion; the transfer is a
joint-model case, so the register's wording needs extending), take the headline off the headline list
and out of `capstone`, and change no existing statement. This is the s919 precedent and is upgradable to
option 1 later. The axiom keeps asserting, in its docstring's reading, something now refuted for the free
field.

**3. Retarget the existing axioms** to the collar or commutation form, keeping them opaque. This was my
first draft's recommendation. Two reviewers argued against it, and I now agree: it changes the wording
of a hollow statement without adding content, and option 1 does better.

**4. Retarget to causal completion.** Not recommended: truth open, no witness, and nothing published
behind it.

**Why option 1 is not "weakening to make it true".** AGENTS.md Core Principle 5 says to preserve the
strength of every type signature and to earn sorry-free status "by proving the original claim, never by
softening". The current headline is already provable with no axiom at all, so no strength is lost by
replacing it. The replacement adds hypotheses (a realization, nondegeneracy) and proves a conclusion
the old one never had. Two things still change publicly: the headline's statement, and the axiom count
(minus 2). Neither earns a sorry closure, and the `.sorry-db` entry should be re-tagged by what the new
theorem proves.

**`docs/STATEMENT-REPAIRS.md`, by analogy.** Its numbered lists belong to two named projects, so none
binds by letter. Against the OS list:

| Item | Status |
|---|---|
| 1. The old argument cannot apply to the new types | met: the new theorem has explicit hypotheses (K) |
| 2. Inhabited model, nonzero correlation, failing control, positive `Δ` alone not enough | met on the free net (K); the one-point net satisfies every clustering predicate, as expected |
| 3. Pure-kernel refutation of the old statement over frozen legacy types | refutation met (K); the frozen copy is a landing task |
| 4. Consumer inventory and review of each remaining axiom | inventory met; no axiom remains under option 1 |
| 5. Regressions, full build, integrity, no weakened theorem or count inflation | **not run**; the axiom count falls by 2 and must be disclosed as retirement by construction |

**Sub-decision: nondegeneracy.** Keep it as an explicit hypothesis (recommended), or strengthen
`WightmanTheory.vacuum_unique` to uniqueness under translations. The second changes a public structure;
s919 found that a different `WightmanTheory` repair would falsify the Clay axiom, so any such change
needs re-testing first.

### Stages under option 1

**Stage A, additive.** It adds theorems and one open count, so it needs your yes.

- The density chain and `free_scalar_not_hasMassGap`, under `PhysProof/Physics/QFT/FreeField/`, with
  `assert_pure_kernel` guards. `hasMassGap` keeps its def byte-identical and gains a defect note.
- Fredenhagen's theorem in an `Analysis` module (the 14 generic symbol lemmas move out of the Fock
  namespace), `HKTheory.hasCommutationClustering` and the free-net iff.
- `WightmanRealization`, `wightman_fredenhagen`, `realized_transfer` and their controls. The tie files
  use `open private` on `freeScalarField`; landing needs public names or an acyclic split.
- Corrections in section 7, and a `hk-mass-gap` entry in `docs/statement-repairs.json`.
- At landing: the wrapper build, `make conditional-form`, `make axiom-discharge`, `make exfalso`,
  `make unused-hyp`, `make integrity`. None has run on this work in the repo.

Measured size of what exists: density chain 1,573 lines, Fredenhagen about 780 lines of core plus
controls (2,271 with copies), the tie 3,082 lines in its own modules, the commutation group
2,186 lines in its own modules, double cones 2,510. Probe code, not repo code: expect tidying.

**Stage B, the statement change.** Remove both axioms, restate `wightman_to_haagKastler_unconditional`
as the realized transfer, keep `BorchersWightmanHKNetProperty` only if a consumer needs it, migrate the
registries and the paper. What stays open, stated honestly: whether every Wightman theory admits a
bounded-cyclic realization. That is not a known theorem; every known construction adds hypotheses
(literature, grade A), and in this structure it is false without nondegeneracy
(`intended_gap_transfer_false`).

## 7. Record corrections, whichever option is chosen

**The s1026 decision.** Records are immutable, so this is an appended followup, drafted below. No session
is assigned to this review, so the integrator should add it under an assigned session; the writer
generates `id` and `recorded_at`.

```json
{"schema_version": 1, "kind": "followup", "author": "Claude", "session_id": "<assigned>",
 "subject": {"kind": "decision", "id": "s1026-hasmassgap-causally-complete-disposition"},
 "status": "revised",
 "summary": "Reopened for Mischa's decision. The declarations are HKTheory.hasMassGap and HKTheory.hasCausallyCompleteMassGap, not HaagKastlerNet. hasMassGap is false on the free net at every Δ (standalone kernel probe; density is also published, Araki 1963 Lemma 7). It is not an audit record while the gap-transfer axiom and a Yang-Mills headline assert it. hasCausallyCompleteMassGap has no witness on a net with excitations and its truth is open. The recorded falsifier cannot fire on its natural reading (compiled) and refutes nothing on the other. Status resolved was self-assigned at creation with no followup and removed the item from the pending queue; no approval by Mischa was found in the records read.",
 "evidence": [{"label": "Review record", "path": "META/claude-project/hasmassgap-vacuity-2026-11-01.md"}]}
```

"Byte-identically" in that record is true only of the def body; the docstring changed between 4f5c5ada3
and HEAD. The Antigravity chat and other threads were not read for an approval, so absence elsewhere is
not established.

**Other inaccurate surfaces.** I re-read every item marked ✓; the rest come from the audit and the claim
checker, who confirmed each.

- ✓ `docs/pillar-criteria.json:110` and the `.sorry-db` tags present the headline as a headline theorem
  and capstone, with no note that its conclusion needs no axiom.
- ✓ `06-capstones.tex` around :675 and `index.html` :863 describe the predicate as n-point functions of
  the Wightman vacuum; it is a two-observable bound on an arbitrary `hk`. Around :709 locality is said to
  come "from the Wightman locality axiom"; `.locality` is a field of the chosen net.
- ✓ `index.html:572` and `03-dag.tex:356` say "three operationally equivalent definitions"; the OS
  predicate reduces to `0 < Δ` (`OSTheoryCollapse`) and the HK predicate is not spectral.
- ✓ `HaagKastler.lean:283-284` gives arXiv:2303.16380 the wrong title ("The Timelike Tube Theorem in
  Curved Spacetime" on arXiv).
- ✓ `PhysProof/Axioms/MathLibDebt.lean:380-393` promises gap transfer at about 700 lines; the
  `HaagKastler.lean` docstring says about 4,000-8,000 plus about 2,000.
- ✓ `.axiom-stratification.json` places both axioms at Level 2, the class described as provable and
  retired by construction.
- The axiom docstring near :1215-1246 and :1529, and `07-axioms.tex:120`, cite Glimm-Jaffe Thm 18.2.1
  as an equivalence of gap and clustering. Unverified (text not reached), and it conflicts with
  `hasMassGap`'s own "converse not asserted". Lines :1088 and :1120-1136 present Borchers 1962 as a net
  construction, which the sources read do not support.
- `massGap_information_bridge`'s docstring lists clustering, split and Petz recovery as consequences;
  its conclusion is exactly `0 ≤ Δ`.
- `.trust-factors.json` and `.witness-depth-report.json` attribute these axioms to declarations whose
  `#print axioms` shows none of them. `.sorry-db` describes the `hasMassGap` entry as GNS spectrum.
- `META/free-scalar-uniform-covariance-transfer-2026-10-27/next-step.md` names the bounded estimate as
  the target, and the `free-scalar-klein-gordon-regularization` next step assumes Carleman is needed;
  both are now superseded.
- The memory claim that the record "is" in this file was false until this commit.

No proposal, statement-repair project or RQ item covers this defect yet.

## 8. Limits

- Nothing is in the build (see the top). Exact-commit status is unknown until the integrator builds it.
- The probes were rebuilt from transcripts after the reboot. For the density chain the rebuilt sources match the fleet's recorded SHA-256 hashes. The other groups recorded no hashes, so their identity with the originals rests on the replay; every one recompiled and printed the headline statements the agents reported.
- Literature (`literature/notes.md`): Araki 1963 and Strohmaier 2000 were read; the real-linear wording is
  the reviewers' reading of their proofs. Glimm-Jaffe, Haag's book, Borchers-Zimmermann,
  Driessler-Summers-Wichmann and Borchers 1961 were not reached in full text.
- The free net's nonzero covariance rests on the repo's analytic-continuation chain behind
  `separated_box_nonzero_control`, checked by statement and axiom print, not line by line.
- Counter-models (`noiseHK`, the zero-momentum Wightman model, `toyHK`) are logical, not physical QFTs.
- Several counter-models are compiled at universe 0 only; the repo's axioms are universe-polymorphic.
- Truth of the completed predicate and of the double-cone distance form remains open.

## 9. Reproducing

```sh
# LEAN_PATH: the tree's .lake/build/lib/lean plus each .lake/packages/*/.lake/build/lib/lean,
# then the group's own directory for its oleans.
elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false \
  -DrelaxedAutoImplicit=false -o Name.olean Name.lean
```

Each group's `build.sh` or `compile_all.sh` gives its compile order. Scripts carry the scratch path they
were written for; set the directory variables at their top. Evidence:
`META/claude-project/hasmassgap-vacuity-2026-11-01-evidence/`.
