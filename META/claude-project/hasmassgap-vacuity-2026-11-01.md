# `HKTheory.hasMassGap`: review of the separation defect

*Claude seat, project thread "Verify the mass gap vacuity finding". Work done 2026-11-04 to
2026-11-07. The filename keeps the 2026-11-01 date of the report under review.*

*Source basis: `origin/main` ef1273f89. `PhysProof/Physics/QFT/Axioms/HaagKastler.lean`,
`WightmanAxioms.lean`, `PhysProof/Physics/QFT/FreeField/`, `PhysProof/Analysis/ComplexAnalysis/` and
`PhysProof/Analysis/SpectralTheory/` are unchanged from 1931d7e32, the commit whose oleans every probe
was compiled against. Line numbers refer to `HaagKastler.lean` unless another file is named.*

**Decision needed from Mischa: section 6. Nothing on `main` has changed.** DIRECTIVES s837 gates any
change to a Lean statement, a public count or the honest-count taxonomy as "file and wait". I do not
read the 01:44Z message "Do what is best for all open questions" as approval. It predates the 03:13Z
escalation, and the integration receipt records it as covering the round-2 landing options.

**Nothing here is in the build.** Every Lean result below is a standalone compile of a probe against
main's oleans, read through `#print axioms`, sometimes with `leanchecker` replay. None has gone through
`scripts/lake-build.sh`, `make integrity` or the repo's honesty detectors.

## 1. Result

1. **`hasMassGap` is false on the free massive scalar net, at every `Δ`.** A probe proves
   `DensityRoute.free_scalar_not_hasMassGap : ∀ m hm Δ, ¬ (theory m hm).hasMassGap Δ` with no `sorry`
   and only `propext`, `Classical.choice`, `Quot.sound`. The step that was still open on 2026-11-04,
   real-linear density of tube vectors, is proved through a Gaussian identity (section 3): about 1,008
   lines of density proof in a 1,573-line chain. It is also published. Araki 1963, Lemma 7 states its
   dual form (density then follows by the duality step compiled here), and the proof of Strohmaier
   2000, Theorem 5.1 states it directly. A reviewer read Araki in full and Strohmaier at pp. 7-8 and
   11-13.
2. **The axiom's intended reading is false for the free field.** `free_realized_not_hasMassGap`
   (standard axioms) shows the actual free net is realized in the actual free Wightman theory: the
   realization is bounded-cyclic, the theory has gap `2πm` and a nondegenerate vacuum, and the net fails
   `hasMassGap`. As typed, `borchers_wightman_hk_gap_transfer` stays consistent, because its net is
   opaque and a one-point net models it.
3. **Fredenhagen 1985 proves something else, and that is now kernel-proved.** I read the paper (three
   pages, Project Euclid scan), and so did a skeptic. His theorem is abstract. It assumes the commutation
   premise `[e^{iHt} A e^{-iHt}, B] = 0` for `|t| ≤ τ`, spectrum in `{0} ∪ [m,∞)`, and a unique zero
   eigenvector. It has no regions and no distances. A probe proves it with his exact prefactor, matching
   the paper hypothesis by hypothesis, and shows its premises hold on the free net with nonzero
   covariance.
4. **A real theorem can replace the axiom pair.** `realized_transfer`, which uses no project axiom,
   says: any net realized in a Wightman theory with `qft.hasMassGap Δ` and a nondegenerate zero-energy
   subspace satisfies Fredenhagen's clustering at rate `Δ`. Nondegeneracy cannot be derived from
   `WightmanTheory` as written. A compiled counter-model meets every stored clause, with every smeared
   field zero, which the structure permits. Nor can nondegeneracy be dropped: given a gap, the bound is
   equivalent to it. The counter-model tells us about the structure, not about physical theories.
   "Realized" means represented covariantly on the theory's Hilbert space with its vacuum state. The
   smeared fields play no role, and no net is constructed: the net is a hypothesis.
5. **The s1026 "resolved" record does not settle this.** No net with excitations is shown to satisfy
   `hasCausallyCompleteMassGap`, and its truth is open. The recorded falsifier is useless on both of its
   readings (section 7).
6. **No theorem outside two files depends on this.** 22 declarations in `HaagKastler.lean` and
   `FreeScalarUniformCovarianceTransfer.lean` reach these predicates in the kernel; no theorem under
   `PhysProof/Targets` does. The Millennium capstones use the Wightman and OS
   predicates, which have their own flagged problems. The exposure is public text and ledgers:
   - the Pillar 1 headline list;
   - the `.sorry-db` tags;
   - the Yang-Mills paper;
   - a `next-step.md` that still points work at a refuted target.

**Recommendation: option 1, in two separate yeses (section 6).** First, land the new theorems as
additions, correct the record, label the axiom pair degenerate, and take the hollow headline off the
Pillar 1 list. Second, only after the additions pass the wrapper build and the detectors, delete the two
hollow axioms and the old headline.

## 2. What was checked, and how far to trust it

Grades used below:

- **K**: standalone compile, no `sorry`, `#print axioms` showing only the three standard axioms.
- **H**: hand argument, not machine-checked. **N**: floating-point numerics, evidence only.
- **R**: primary text read. **A**: abstract, review or secondary source only.

A reboot on 2026-11-06 wiped the RAM scratch disk that held the probes. I rebuilt every file from the
recorded tool calls in the session transcripts. For the density chain, 11 of 12 rebuilt sources match
the SHA-256 hashes the fleet recorded before the reboot; the twelfth, the 43-line `DensityEndToEnd.lean`,
had no recorded hash. The replay stubbed out the compilers, so logs it
produced proved nothing; I removed them. The compile evidence is a fresh compile of the sources exactly
as committed: **78 modules, all exit 0, no `sorry`, 676 axiom prints**
(`compile-check-2026-11-07/`). Three probes print project axioms on purpose:
- `L4Axioms` and `L4Wit` list the repo's axiom carriers.
- `freeWightman_eq` states an equality with the repo's `freeScalarField`, which carries
  `freeScalarField_locality_axiom`.

Folders below are under `META/claude-project/hasmassgap-vacuity-2026-11-01-evidence/`.

| Claim | Grade | Folder |
|---|---|---|
| `free_scalar_not_hasMassGap`, every `m > 0`, every `Δ` | K | `density-kernel/` |
| `oneParticleTubeDensity`, `witnessTubeDensity`, `symplecticTubeUniqueness` | K | `density-kernel/` |
| Reduction of `¬ hasMassGap` to density, the explicit witness, the duality step | K | `round1/density/` |
| `hasMassGap_iff_bounded_estimate`, `not_hasMassGap_of_tube_approximation` | K | `round1/chain/` |
| Fredenhagen 1985 with exact prefactor, PVM form and self-adjoint-operator form | K | `fredenhagen/` |
| Its premises hold on the free net with nonzero covariance, at every `τ` | K | `fredenhagen/` |
| `wightman_fredenhagen`, `WightmanRealization`, `realized_transfer` | K | `fredenhagen/tie/` |
| `free_realized_not_hasMassGap` | K (outside the 78; the round-3 skeptic's logs, and a 35-module recompile from the committed sources by the final check) | `fredenhagen/tie/skeptic-round3/dens/` |
| `vacuum_unique_does_not_give_nondegeneracy`, `fredenhagenBoundAt_iff`, `intended_gap_transfer_false` | K | `fredenhagen/tie/` |
| Commutation predicate on the free net: exactly `0 < Δ ≤ 2πm` | K | `commutation/` |
| Commutation predicate and `hasMassGap` are incomparable | K | `commutation/` |
| Collar predicate on the free net: exactly `0 < Δ ≤ 2πm` | K | `round1/rate/` |
| Chain `hasMassGap` ⟹ `hasCausallyCompleteMassGap` ⟹ collar, same `Δ` and `C` | K | `round1/chain/` |
| No uniform collar bound on causally complete rods, nor on double cones | K | `round1/rods/`, `doublecone/` |
| One-point net proves the headline; joint model of both axioms | K | `round1/audit/` |
| The s1026 falsifier cannot fire on its natural reading | K | `round1/audit/` |
| 25-constant kernel closure, with planted controls | metaprogram, rerun 2026-11-07: 25 repo constants (23 in `HaagKastler.lean`, 2 in `FreeScalarUniformCovarianceTransfer`), none under `Targets`; 22 for `BoundedCovarianceEstimate` (`census-2026-11-07/`) | `round1/audit/` |
| Real-linear tube density is published | R | `literature/` |
| Truth of `hasCausallyCompleteMassGap` on the free net | **open** | section 4 |
| Truth of the distance form on double cones | **open** | section 4 |

Independent checks, beyond each author's own:

- **Round 1** (2026-11-04): seven reviewers, then a claim-by-claim check of the first draft and an
  adversarial reading of its menu. I recompiled the 12 non-audit round-1 probes myself: 74 axiom
  prints, none nonstandard. The audit modules are covered by the 78-module compile check.
- **Round 2** skeptics: each recompiled in a fresh directory and planted mutants. They reported that all
  13 mutants on the commutation group and all 6 on the double cones broke where predicted; no logs of
  those runs survive and round 3 did not rerun them. Of 12 on the density chain, round 3 confirmed that
  11 broke; the 12th, a `sorry` control, was a broken instrument.
- **Round 3** (2026-11-07, after the reboot), live:
  - *Fredenhagen.* Compared with the paper hypothesis by hypothesis. The skeptic kernel-proved false the
    mutants for rate `2m`, half window, and dropped nondegeneracy, commutation or support. The theorem
    holds exactly when rate over window is at most 1.
  - *Tie.* The skeptic built countermodels showing the covariance and nondegeneracy hypotheses are
    load-bearing. It then compiled `free_realized_not_hasMassGap`.
  - *Density.* The skeptic reran 11 of the earlier 12 mutants for real; the 12th was a broken
    instrument. It added 10 new mathematical mutants, all of which broke, and found no proof that goes
    through a junk value.
- **Numerics.** The density chain's central identity was checked at 90 to 170 digits, with wrong-mass
  and wrong-dispersion controls that fail.

## 3. Why the tube breaks `hasMassGap`

Write `μ = 2πm`. Under Mathlib's Fourier convention the one-particle energy is `2π ω_p`, so in the
repo's units the mass gap of the free field is `2πm` (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`).

**The geometry.**

- Take `box` near the origin and the tube `{|q⁰| < T, |q¹ - (T+16)| < 1/4, |q²| < 1/4, |q³| < 1/4}`,
  whose centre recedes as `T` grows.
- The two regions stay spacelike, and their invariant interval grows like `√(27.5 T)`. So `hasMassGap`
  forces every covariance between them below `C ‖a‖ ‖b‖ e^{-Δ√(27.5 T)}`, which tends to 0.
- The tube's causal envelope always contains the fixed `separatedBox` around `(0,24,0,0)`.
- The repo proves a nonzero covariance between `box` and `separatedBox` (`separated_box_nonzero_control`).

**Why density closes the gap.** Density says every real test supported in `separatedBox` has its
one-particle vector in the closed real-linear span of the tube's vectors. Norm-1 Weyl unitaries in the
tube then approximate the target on the vacuum vector. Strong continuity of `v ↦ U_t(v)Ω`, already in
the repo, carries the nonzero covariance across to the tube. Real-linearity is the point: complex
Reeh-Schlieder density holds for any open region but gives no norm bound.

**How density was proved.**

- *Codex's frame (October).* `FreeScalarLocalRealKleinGordon.finite_tube_closure_criterion` gives the
  exact real double-orthogonal iff. `FreeScalarKleinGordonRegularization` gives smooth real
  Klein-Gordon coefficients that vanish on an eroded cylinder.
- *What remained.* Unique continuation from the cylinder to the diamond.
- *The fleet's route.* It needs neither Carleman estimates nor sphere integrals. For a coefficient `u`
  of mass `m`, a Gaussian in space about a point `c` equals, up to an explicit scalar, a Gaussian in
  time at `c`:

  `∫ e^{-l‖x-c‖²} u(t,x) dx = (π/l) e^{π²m²/l} ∫ e^{-lτ²} u(t+τ, c) dτ`

  This follows from the Gaussian Fourier transform and `ω² = ‖p‖² + m²`.
- *The steps.* Vanishing on the cylinder makes the time side decay like `e^{-l D²}`. A Lerch-type
  argument turns that decay into vanishing exponential moments on a ball. Stone-Weierstrass on
  exponentials gives `u = 0` there, and a partition of unity extends this to arbitrary compact tests.
- *Size.* Five leaves of 102 to 241 lines. The density proof is about 1,008 lines; the whole chain,
  with the reduction and the end-to-end file, is 1,573.
- *Junk values.* A skeptic searched for proofs that run through a non-integrable Bochner integral, a
  division by zero or a vacuous hypothesis, and found none. Without the boundedness hypothesis, unique
  continuation through the identity is false (`DensityR3Junk`). The chain discharges that hypothesis
  with the repo's `regularizedCoefficient_bound`.

**Explicit family (N only, a cross-check, not part of the proof).**

- The shell-to-axis identity `∫₀^R I₀(μ√(R²-t²)) cos(Ωt) dt = sin(PR)/P`, with `Ω² = P² + μ²`, was
  checked numerically below `4e-11` at `μ = 1`.
- Using it, a family with `|cov|` of order `1/T` violates `hasMassGap` at `μ = 1`, `C = 1`, `Δ = μ`,
  between `T = 10` and `T = 20`.

**Corrections to the original report's wording**, none of which changes its conclusion:

- "The tube's algebra reaches the double cone" is imprecise. `regionAlgebra` is norm-closed, and the
  literature statement is about von Neumann algebras. Only vacuum-vector approximation holds, and that
  is all the argument needs.
- The tube's centre must recede. With a fixed centre the interval does not grow.
- The covariance of the repo's witness pair is tiny, below `4 e^{-19μ}`
  (`control_nonzero_at_positive_collar`).

## 4. The four predicates compared

| | `hasMassGap` :811 | `hasCausallyCompleteMassGap` :845 | collar (candidate) | commutation (candidate) |
|---|---|---|---|---|
| Premise | all-pairs interval of the regions as given | all-pairs interval of `O''`, `V''` | a common time collar of radius `r` | `[α_t a, b] = 0` for `|t| < r` |
| Free massive net | **false at every Δ** (K) | open | true exactly on `0 < Δ ≤ 2πm` (K) | true exactly on `0 < Δ ≤ 2πm` (K) |
| Relation to `hasMassGap` | itself | implied by it (K) | implied by it (K) | incomparable (K) |
| Published theorem behind it | none found | none found | none; a geometric sufficient condition for Fredenhagen's premise | Fredenhagen's premise moved to nets, with an open window, operator norms and any `C` |
| One-point net | satisfies | satisfies | satisfies | satisfies |
| Two-point constant net | fails (K) | fails (K) | fails (K) | fails (K) |

All four are clustering predicates with no spectral content, which is why the one-point net satisfies
each of them. `HKTheory.spectralCondition` (:750) is only time invariance.

**The completed predicate.** Its truth on the free net is open, and nothing here refutes it.

- `Rods.lean` compiles causally complete bounded pairs with completed separation `≥ d²` and no collar
  of radius `r` along any unit timelike direction. So Fredenhagen's theorem does not yield the completed
  predicate by the collar route. That is a fact about the route, not about the correlation.
- No published source read states clustering with an all-pairs distance and a uniform constant.
  Fredenhagen's introduction says the older distance estimate has a volume-dependent constant and says
  nothing about more complicated geometry.

**Double cones.** My first draft said the collar loses little on double cones. That was wrong.

- A compiled family of opposite-boosted double cones has collar radius over invariant distance tending
  to 0 (`no_uniform_collar_constant`). The infimum is 0 even at fixed relative rapidity.
- The ratio is exactly 1 for parallel axes (K), and numerically also for some tilted pairs (N).
- The distance form on double cones is implied by `hasMassGap` and false above `2πm`. In between it is
  open.

**Commutation versus `hasMassGap`.** Neither implies the other (`clustering_hasMassGap_independent`,
whose first witness is a net with scalar local algebras).

- A white-noise net with nonscalar local observables also satisfies `hasMassGap` but not the commutation
  predicate (`noise_separates`). It lacks a strongly continuous time action, so it is far from a QFT.
- The completion of the free net satisfies the commutation predicate but not `hasMassGap`.
- So retargeting the axiom to the commutation form would change the axiom base, not weaken it.
  Retargeting to the collar form would weaken it.
- The candidate uses `|t| < r` where Fredenhagen has `|t| ≤ τ`. The two agree in a strongly continuous
  representation (compiled), but a bare `HKTheory` has no continuity.

## 5. Consumer map and blast radius

**What each declaration asserts today.** Rows marked † carry project axioms.

| Declaration | What it actually says |
|---|---|
| `HKTheory.hasMassGap` :811 | `Δ > 0`, and a uniform `C` bounds the truncated correlation by `e^{-Δd}`, where `d` is the raw pairwise interval. False on the free net. The docstring has no defect note. |
| `hasCausallyCompleteMassGap` :845, `_of_hasMassGap` :859, `_apply_of_causallyComplete` :870 | The same bound on completions, plus monotonicity and restriction lemmas. |
| axiom `borchers_wightman_hk_net` :1174 † | An uninterpreted function `WightmanTheory → HKTheory`, carrying only itself. Nothing ties the net to `qft`. |
| axiom `borchers_wightman_hk_gap_transfer` :1247 † | The only statement about that net. Consistent as typed; its intended reading fails for the free field. |
| `BorchersWightmanHKNetProperty` :1206 | The bare existential, true for every `qft` via the one-point net. |
| `borchersWightmanHKNetProperty` :1280 †, `wightman_to_haagKastler_unconditional` :1327 † | The same conclusion. Both carry the two axioms and need neither (compiled). |
| `wightman_to_haagKastler` :1062 | Returns its hypotheses. |
| `.hk`, `.gap_transfer`, `.hk_hasMassGap`, `.exists_hk_hasMassGap_of_qft`, `.iff_existential` :1360-1485 | Projections of an arbitrary witness, not of the Borchers net. |
| `.localAlgebraNet`, `.locality`, `.poincareAction`, `.vacuum`, `.vacuum_positive`, `.vacuum_normalized`, `.vacuum_invariant` :1391-1458 | Fields of that arbitrary net. `.locality` is not derived from Wightman locality. |
| `massGap_information_bridge` :1743 | Its conclusion mentions no `hk` and holds iff `0 ≤ Δ` (compiled). It needs only `Δ > 0`. |
| `hasMassGap_of_bounded_estimate`, `hasCausallyCompleteMassGap_of_bounded_estimate` (`FreeScalarUniformCovarianceTransfer`) | Conditional. The first one's premise is now refuted. |

That makes 25 constants, 22 of them strict consumers. A further 20 declarations in five modules restate
the clause through `BoundedCovarianceEstimate` without naming it. Registries list the headline in
`docs/pillar-criteria.json:110` (`headline_theorems`). `.sorry-db` tags it `capstone`,
`honest-unconditional` and `genuine`, and records it as blocking `ym_mass_gap`, `lcqft` and
`digital_physics`. No kernel dependency backs those tags.

**Blast radius of each route.** The collar figures are pre-reboot measurements; their logs did not
survive.

- **Collar retarget** (`round1/candidate/candidate.patch`):
  - adds 1 predicate, 7 helpers and 2 chain theorems;
  - changes 6 same-name types and renames 2 projections; no proof text breaks;
  - the patched file, all 43 downstream modules and the root compiled against an overlay on 2026-11-04
    (reported; logs lost in the reboot);
  - public counts from a private detector run: `total_theorems` +7, and the file's signature entries go
    from 70 to 80;
  - the signature registry has no axiom kind, so it would raise nothing on the weakening of the axiom
    or the headline.
- **Causal-completion retarget** (`round1/candidate/cc-variant.diff`): 12 lines, and 8 same-name types
  change, because it keeps the two projection names. Only `HaagKastler.lean` itself was compiled.
- **Retire by proof** (option 1): see the stages in section 6. Not yet compiled as a repo patch.

Paper text is wrong under every option:
- `Papers/yang-mills/drafts/06-capstones.tex`, lines 626-638 and 674-709;
- `07-axioms.tex`, lines 120-130;
- `index.html`, around lines 572, 863 and 1093, followed by the re-bundle.

## 6. Decision

**1. Two yeses (recommended).** The steps are separate so that nothing irreversible happens before
the new code builds.

- **Yes 1, now: additions and corrections.** No existing statement changes.
  - Land the refutation, Fredenhagen's theorem, the commutation predicate and the Wightman tie, each
    under its own name (stage A below).
  - Make the record corrections in section 7.
  - Label `borchers_wightman_hk_net` and `borchers_wightman_hk_gap_transfer` in the s919
    degenerate-statement register. The net axiom meets its criterion. The transfer is a joint-model
    case, so the register's wording needs extending.
  - Take `wightman_to_haagKastler_unconditional` off the Pillar 1 headline list, and drop its
    `capstone` and `genuine` tags in `.sorry-db`.
- **Yes 2, later: deletion.** Asked only after stage A passes the wrapper build and the detectors.
  - Delete the two axioms, `borchersWightmanHKNetProperty` and the old headline.
  - Decide separately whether the new theorem earns a headline slot.

  Describe this honestly in the ledger: two hollow axioms deleted. They are provable only through a
  trivial net, and their intended reading is refuted for the free field. This is not retirement by
  construction: nothing is proved at their types. It also departs from the s919 precedent, which kept
  degenerate axioms and restated them.

*Reply text:* "Yes 1" for the first step. Yes 2 is asked again when stage A is green.

**2. Yes 1 only, and keep the axioms.** This follows the s919 keep-and-restate precedent. The axioms
stay, labelled degenerate, and a restatement is queued.
- *Cost:* nothing in the repo asserts a theorem in their place.
- *Benefit:* no deletion precedent.
- Upgrading to option 1 later costs nothing, because nothing depends on the pair.

**3. Retarget the existing axioms to the collar or commutation form, and keep them opaque.**
- My first draft recommended this. Two reviewers argued against it, and I agree: it rewords a hollow
  statement without adding content.
- The lens-3 reviewer's advice was "add beside; do not replace" until the original is disposed of.
  `free_scalar_not_hasMassGap` now disposes of it. Retargeting still adds nothing that option 1 does not.

**4. Retarget to causal completion.** Not recommended. Its truth is open, it has no witness, and nothing
published stands behind it.

**If you say nothing, nothing lands.** This decision is in no proposal queue yet, and the s1026 record
still reads "resolved", so no tooling shows it pending. Meanwhile:
- the refuted headline stays on Pillar 1, in the paper and in `.sorry-db`;
- a `next-step.md` keeps pointing at the refuted bounded estimate.

I am asking the integrator to file a proposal and the s1026 followup, so the question is visible.
Marking the stale `next-step.md` superseded is probably not gated; I am leaving it to the integrator,
because it is outside my claim.

**What option 1 does to Core Principle 5.** AGENTS.md asks us to preserve the strength of every type
signature and to earn sorry-free status "by proving the original claim, never by softening".
- The intended claim was that a gapped Wightman theory has a Borchers net with the gap transferred.
  Option 1 abandons it as currently unprovable. Every construction the literature check found adds
  hypotheses.
- The new theorem is not stronger. It has extra hypotheses, and its conclusion (clustering) is
  incomparable with the old one (`hasMassGap`).
- What makes this acceptable is that the old statement is hollow: the one-point net proves it. The old
  slot does not get a softened version of the old claim. Under its own name, a different theorem lands
  that is true and has real content.
- Whether that is in the spirit of Principle 5 is your call. If it is not, choose option 2.

**`docs/STATEMENT-REPAIRS.md`, by analogy.** Its numbered lists belong to two named projects, so none
binds this case by letter. Against the OS project's list:

| Item | Status |
|---|---|
| 1. The old argument cannot apply to the new types | met: the new theorem has explicit hypotheses (K) |
| 2. Inhabited model, nonzero correlation, failing control, positive `Δ` alone not enough | met on the free net (K); the one-point net satisfies every clustering predicate, as expected |
| 3. Pure-kernel refutation of the old statement over frozen legacy types | refutation met (K); the frozen copy is a landing task |
| 4. Consumer inventory and review of each remaining axiom | inventory met; under yes 2 no axiom remains |
| 5. Regressions, full build, integrity, no weakened theorem or count inflation | **not run**; yes 2 is gated on it |

**Sub-decisions for yes 1.**
- **Nondegeneracy.** Keep it as an explicit hypothesis (recommended). The alternative is to strengthen
  `WightmanTheory.vacuum_unique` to uniqueness under translations. That changes a public structure, and
  s919 found that a different `WightmanTheory` repair would falsify the Clay axiom, so it needs
  re-testing first.
- **Name.** Rename the collar predicate to collar clustering before landing. As written, the tie's
  conclusion uses `HasCollarMassGap`, a "mass gap" name that the one-point net satisfies.
- **Units.** The open owner decision `s919-free-scalar-gap-normalisation` could rescale the mass shell
  so that the gap reads `m`. If you choose that, the iffs "exactly `0 < Δ ≤ 2πm`" are restated to
  match. Nothing else depends on the units.

### Stage A (yes 1)

- Put the density chain and `free_scalar_not_hasMassGap` under `PhysProof/Physics/QFT/FreeField/`,
  with `assert_pure_kernel` guards. `hasMassGap` keeps its def byte-identical and gains a defect note.
- Put Fredenhagen's theorem in an `Analysis` module. Move the 12 generic symbol declarations its
  closure uses (10 lemmas, 2 defs) out of `FreeScalarComplexTimeCorrelation`. Add
  `HKTheory.hasCommutationClustering` and its free-net iff.
- Add `WightmanRealization`, `wightman_fredenhagen` and `realized_transfer`, with their controls. The
  tie files use `open private` on `freeScalarField`. That is no soundness hazard, but landing needs
  public names or an acyclic split.
- Add a `hk-mass-gap` entry in `docs/statement-repairs.json`.
- At landing, run the wrapper build, `make conditional-form`, `make axiom-discharge`, `make exfalso`,
  `make unused-hyp` and `make integrity`. None of these has run on this work in the repo.

**Size.** About 9,100 lines of probe code, which needs tidying before it is repo code:

| Part | Lines |
|---|---|
| Density chain | 1,573 |
| Fredenhagen, with controls | 2,271 (779 of core) |
| Wightman tie | 3,082 |
| Commutation group | 2,186 |

**Effect on counts.** The probes hold about 490 theorem declarations (density 50, Fredenhagen 125, tie
179, commutation 133). Many are controls and counter-models, so how many land is a tidying choice. No
new axiom or sorry.

**Who lands it.** A worker seat lands it under a registry claim, and the integrator merges it.

### Stage B (yes 2)

- Delete the two axioms, `borchersWightmanHKNetProperty`, the old headline and the path-β projections.
  `massGap_information_bridge` and the two `FreeScalarUniformCovarianceTransfer` theorems keep their
  statements; the bridge needs only `Δ > 0`.
- Land `realized_transfer` under its own name, and decide separately whether it becomes a headline.
- Migrate the registries and the paper. The axiom count falls by 2, recorded as "hollow, deleted".
- Stage B has never been compiled as a patch, so its blast radius is not measured.
- What stays open:
  - Whether every Wightman theory admits a bounded-cyclic realization is not a known theorem.
  - In the stored structure, `intended_gap_transfer_false` refutes a bounded-cyclic realization together
    with clustering in a degenerate theory. Whether that model has any bounded-cyclic realization at all
    is undecided.
  - A bare realization is too weak as an existence clause, because the one-point and scalar-local nets
    realize every theory.
  - The lab-frame conclusions need only time covariance. Full Poincaré covariance is used only by the
    all-directions form and the converse.

## 7. Record corrections, whichever option is chosen

**The s1026 decision.** Records are immutable, so the correction is an appended followup, drafted
below. No session is assigned to this review, so the integrator should add it under an assigned session.
The writer generates `id` and `recorded_at`.

```json
{"schema_version": 1, "kind": "followup", "author": "Claude", "session_id": "<assigned>",
 "subject": {"kind": "decision", "id": "s1026-hasmassgap-causally-complete-disposition"},
 "status": "revised",
 "summary": "Reopened for Mischa's decision. The declarations are HKTheory.hasMassGap and HKTheory.hasCausallyCompleteMassGap, not HaagKastlerNet. hasMassGap is false on the free net at every Δ (standalone kernel probe; density is also published, Araki 1963 Lemma 7). It is not an audit record while the gap-transfer axiom and a Yang-Mills headline assert it. hasCausallyCompleteMassGap has no witness on a net with excitations and its truth is open. The recorded falsifier cannot fire on its natural reading (compiled) and refutes nothing on the other. Status resolved was self-assigned at creation with no followup and removed the item from the pending queue; no approval by Mischa was found in the records read.",
 "evidence": [{"label": "Review record", "path": "META/claude-project/hasmassgap-vacuity-2026-11-01.md"}]}
```

"Byte-identically" in that record is true only of the def body, because the docstring changed between
4f5c5ada3 and HEAD. The Antigravity chat and other threads were not read for an approval, so absence
of approval elsewhere is not established.

**Other inaccurate surfaces.** I re-read every item marked ✓. The rest come from the audit and the claim
checker, which confirmed each one.

- ✓ `docs/pillar-criteria.json:110` and the `.sorry-db` tags present the headline as a headline theorem
  and a capstone, with no note that its conclusion needs no axiom.
- ✓ `06-capstones.tex` around line 675 and `index.html` line 863 describe the predicate as n-point
  functions of the Wightman vacuum. It is a two-observable bound on an arbitrary `hk`. Around line 709
  the paper says locality comes "from the Wightman locality axiom", but `.locality` is a field of the
  chosen net.
- ✓ `index.html:572` and `03-dag.tex:356` speak of "three operationally equivalent definitions". The OS
  predicate reduces to `0 < Δ` (`OSTheoryCollapse`), and the HK predicate is not spectral.
- ✓ `HaagKastler.lean:283-284` gives arXiv:2303.16380 the wrong title. On arXiv it is "The Timelike
  Tube Theorem in Curved Spacetime".
- ✓ `PhysProof/Axioms/MathLibDebt.lean:380-393` promises the gap transfer in about 700 lines, while the
  `HaagKastler.lean` docstring estimates about 4,000-8,000 plus about 2,000.
- ✓ `.axiom-stratification.json` places both axioms at Level 2, the class described as provable and
  retired by construction.
- The axiom docstring near lines 1215-1246 and 1529, and `07-axioms.tex:120`, cite Glimm-Jaffe Thm
  18.2.1 as an equivalence of gap and clustering. That text was not reached, so this is unverified. It
  also conflicts with `hasMassGap`'s own "converse not asserted". Lines 1088 and 1120-1136 present
  Borchers 1962 as a net construction, which the sources read do not support.
- `massGap_information_bridge`'s docstring lists clustering, split and Petz recovery as consequences.
  Its conclusion is exactly `0 ≤ Δ`.
- `.trust-factors.json` and `.witness-depth-report.json` attribute these axioms to declarations whose
  `#print axioms` shows none of them. `.sorry-db` describes the `hasMassGap` entry as a GNS spectrum
  condition.
- Two next steps are superseded:
  - `META/free-scalar-uniform-covariance-transfer-2026-10-27/next-step.md` names the bounded estimate as
    the target.
  - The `free-scalar-klein-gordon-regularization` next step assumes Carleman estimates are needed.

- The paper ranks these axioms by word-grep "YM-uses" as part of the dominant Layer-9-to-11 build, and
  reports the classifier verdict "genuine". `Papers/modules/PhysProof_Physics_QFT_Axioms_HaagKastler.html`
  and `.papers-db` say the net is "reconstructed from its fields".

Credit: the s919 axiom sweep (2026-10-06) found first, in the kernel, that the headline is provable with
no axiom through a one-point net (`META/s919-scope/axiom-sweep/DIGEST.md`). This review confirms it and
adds the refutation of the intended reading.

No proposal, statement-repair project or RQ item covers this defect yet.

## 8. Limits

- Nothing here is in the build (see the top). Exact-commit status is unknown until the integrator
  builds it.
- The probes were rebuilt from transcripts after the reboot. For the density chain the rebuilt sources
  match the recorded hashes. For the other groups, identity with the originals rests on the replay. Every
  committed file compiles and prints the statements the agents reported. Notes written before the reboot
  are the agents' own text; their claims about compile runs and mutants are claims, not logs.
- Literature (`literature/notes.md`): reviewers read Araki 1963 and Strohmaier 2000, and the real-linear
  wording is their reading of those proofs. Glimm-Jaffe, Haag's book, Borchers-Zimmermann,
  Driessler-Summers-Wichmann and Borchers 1961 were not reached in full text.
- The free net's nonzero covariance rests on the repo's analytic-continuation chain behind
  `separated_box_nonzero_control`. That chain was checked by statement and axiom print, not line by
  line.
- The counter-models (`noiseHK`, the zero-momentum Wightman model, `toyHK`) are logical, not physical
  QFTs. Several are compiled at universe 0 only, while the repo's axioms are universe-polymorphic.
- The truth of the completed predicate and of the double-cone distance form remains open.
- `OverlayCheck.lean`, which shows the tie's collar predicate equals the candidate patch's by `Iff.rfl`,
  was not rerun after the reboot.

## 9. Reproducing

```sh
python3 META/claude-project/hasmassgap-vacuity-2026-11-01-evidence/compile-check-2026-11-07/build_committed.py
```

The script compiles every group, in import order, from a copy of the committed sources into a private
build tree against main's oleans, then writes `results*.json`. Edit the paths at its top for another
checkout. The groups' own `build.sh` and `compile_all.sh` record each author's order. They carry the
scratch path they were written for.
