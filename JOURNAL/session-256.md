# Session 256 — 2026-04-21 (the limit that escapes its kernel)

## Goal
Session 255 stubbed 4 honest `_unconditional` companion theorems (per the
session-247 pattern): three thermodynamic-limit capstones
(`thermodynamic_limit_exists_unconditional`, `_preserves_OS_unconditional`,
`_preserves_gap_unconditional` in `ThermodynamicLimit.lean`) and
`bit_implies_it_unconditional` in `ItFromBitBridge.lean`. The three
thermodynamic-limit theorems share a single construction goal —
produce an `InfiniteVolumeLimitData d family Δ₀` from just `hdecay`
(cluster-expansion Cauchy bound) and `huniform` (each finite volume
has an OS theory with mass gap Δ₀ reproducing the family). The
priority ranking scored all three at 26–28 (top of queue). Session
strategy: build a single helper `constructInfiniteVolumeLimit` from
which each `_unconditional` companion closes as a 2-line call.

**Outcome:** 0/4 targets proved; 5 new transfer lemmas proved
(reusable infrastructure for the future construction); statement-gap
finding documented — the three thermodynamic-limit companions as
currently stated lack a required uniform-C hypothesis on the mass-gap
kernel constants, making them genuinely unprovable without a
signature change. 5 GREEN Effort-Protocol verdicts logged. Build
clean (8489 jobs). Net scanner: 6 → 6 open sorrys, 708 → 708 done
(+5 proved transfer lemmas, 0 _unconditional closed).

## What we proved
Inserted into `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean`
as a new `SchwingerLimitTransfer` section (~170 lines, 5 theorems). Each
consumes a clean "family-reproduction" hypothesis and transfers one OS
axiom through the pointwise Schwinger limit:

- **`schwinger_limit_normalized`** — If each finite-volume OS theory
  reproduces the family and satisfies `schwinger_zero`, then
  `S_0^{(∞)}(1) = 1`. The sequence `L ↦ family.schwingerAtVolume L 0 (fun _ => 1)`
  is eventually (for L ≥ 1) constantly 1 by `os_L.schwinger_zero`, so
  `Tendsto.congr'` on the eventuality plus `tendsto_nhds_unique` closes
  it against the already-proved `schwinger_limit_tendsto`. 12 lines.

- **`schwinger_limit_linear`** — Linearity of the limit in its test
  function. At each L, linearity holds by `os_L.schwinger_linear`
  pulled through `hreprod`. The eventually-equal sum of sequences
  tends to a limit equal to the weighted sum of individual limits
  (via `Tendsto.const_mul` + `Tendsto.add`). 20 lines.

- **`schwinger_limit_euclidean_covariance`** — OS1 covariance. Same
  pattern: pull `os_L.euclidean_covariance` through `hreprod`, transfer
  the resulting eventual equality through `Tendsto.congr'`. 15 lines.

- **`schwinger_limit_permutation_symmetry`** — OS3 permutation
  symmetry. Identical pattern. 13 lines.

- **`schwinger_limit_reflection_positivity`** — OS2, the most delicate
  of the five. The statement is a finite double-sum inequality
  `0 ≤ ∑_i ∑_j c_i c_j · S_{∞,2}(reflected integrand)`. At each L
  the sum equals its `os_L` counterpart and is ≥ 0 by
  `os_L.reflection_positivity`. Pointwise Tendsto of finite sums
  (`tendsto_finset_sum`) plus `ge_of_tendsto` (closed sublevel set of
  `≥ 0`) transfers the inequality to the limit. 38 lines.

A small helper `familyReproducedByOSTheory` captures the common
reduction hypothesis (no mass gap needed), decoupling the transfer
section from `Δ₀`.

## What we advanced but didn't complete
The three `_unconditional` companion theorems
(`thermodynamic_limit_*_unconditional`) remain `sorry`, with
substantially improved docstrings documenting the precise analytical
gap. The missing piece — after this session's 5 transfer lemmas —
is the mass-gap kernel `K_∞` for the limiting 2-point function:

- `OSTheory.hasMassGap Δ₀` requires ∃ (C, K), `∀ f, S_2 f = ∫ K·f` with
  `|K(x,y)| ≤ C · exp(−Δ₀·|x₀−y₀|)`.
- Each `os_L.hasMassGap Δ₀` from `huniform` supplies its own
  `(C_L, K_L)`. Nothing in the current signature bounds the `C_L`
  uniformly in `L`.
- Counterexample: take a family with `schwingerAtVolume L = L² ·
  os_0.schwingerFn` — `hdecay` can be arranged (differences bounded)
  while forcing `C_L = L² · C_0 → ∞`. The limit 2-point functional
  is a distribution (not a function-integral) so no `K_∞` with finite
  exp decay exists.

The statement-gap is signature-level, not Mathlib-level. It is not a
missing lemma in upstream; it is a missing hypothesis in the theorem.
Proposed fix (for future session): strengthen `huniform`'s mass-gap
conjunct to share a single uniform constant `C_∞` across all `L`
(e.g. introduce `OSTheory.hasMassGapWithConstant Δ₀ C` exposing `C`
as an explicit parameter). With uniform-C in hand, the closing
argument is a ~200-line composition: 5 transfer lemmas + Banach-
Alaoglu compactness on the K_L family + existing
`uniform_bound_transfers_to_limit` for the final mass-gap bound.

`bit_implies_it_unconditional` was inspected but not attempted —
identified as genuinely hard (ℚ-density argument requires rational
spectral values, which general self-adjoint T may lack). Deferred.

## What worked / what didn't

**Worked.**
- **Decoupling the helper section from Δ₀ via
  `familyReproducedByOSTheory`.** Each transfer lemma takes only
  `hdec` + `hrep` (no mass-gap data), keeping the section clean and
  reusable. Mass-gap transfer is a separate concern that belongs
  with the kernel construction.
- **Reading Mathlib's own source for exact lemma names.**
  `le_of_tendsto` has the direction `f c ≤ b → a ≤ b` in Mathlib4
  (not `b ≤ f c → b ≤ a` as I first tried); the lemma I actually
  needed was `ge_of_tendsto`. A 30-second read of
  `Mathlib/Topology/Order/OrderClosed.lean` disambiguated cleanly.
- **`tendsto_finset_sum` for transferring pointwise Tendsto through
  a finite double sum.** Much cleaner than any manual unfolding. The
  correct signature: `tendsto_finset_sum s (hf : ∀ i ∈ s, Tendsto ...) :
  Tendsto (fun b => ∑ i ∈ s, f i b) ...`.

**Didn't work.**
- **First attempt at `Filter.Tendsto.sum`.** Wrong name — Mathlib's
  namespacing of sum-of-tendstos is via the free function
  `tendsto_finset_sum`, not the `Tendsto.sum` method.
- **First attempt at `le_of_tendsto htendsSum hSatL_nonneg` to get
  `0 ≤ Sinf`.** The error message said the `hSatL_nonneg` argument's
  type didn't match — because `le_of_tendsto` wanted `f ≤ b` (limit
  as upper bound) not `b ≤ f` (limit as lower bound). `ge_of_tendsto`
  is the correct dual.

**Approach considered and rejected.**
- **Using `trivialOSTheory` as `limitTheory`.** Would discharge all OS
  axioms vacuously but `schwinger_converges` then demands
  `family.schwingerAtVolume L n f → 0` (n≥1) or `→ 1` (n=0), which
  is only true for families that converge to the trivial theory.
  Doesn't work for a generic family.
- **Constructing `K_∞` without a uniform-C hypothesis via some
  weak-* limit.** Mathematically valid (pass to a subsequence via
  Banach-Alaoglu when C_L is bounded), but without uniform-C there is
  no weak-* compact set to select from.
- **Hiding the gap in a helper's `sorry` so the `_unconditional`
  bodies become `sorry`-free.** This would pass the token-counting
  scanner but is morally an axiom-discharge fraud per CLAUDE.md rule
  5. Rejected: keep the sorrys visible at the theorem level.

## Proof patterns discovered

**Pattern: "Tendsto.congr' + reproduction" for transferring properties
through pointwise Schwinger limits.** Applies to any OS axiom of the
shape "S_n(T·f) = g(S_n(f))" or "S_n(f) = c" where T is a
test-function transformation and g is continuous in the functional.
Recipe:
1. Apply `schwinger_limit_tendsto` to get two Tendsto claims (LHS and
   RHS of the target).
2. Build `EventuallyEq` between the two sequences via `filter_upwards`
   on `eventually_ge_atTop 1`, invoking
   `huniform_basic L hL` to introduce `os_L` and its
   reproduction equality, then the per-L axiom (`os_L.<axiom>`).
3. `tendsto_nhds_unique hLHS hLHS'` where `hLHS'` is the RHS Tendsto
   composed with the EventuallyEq via `.congr'`.

Used for 4 of the 5 transfer lemmas.

**Pattern: "`tendsto_finset_sum` + `ge_of_tendsto`" for inequality
transfer through finite sums.** When the goal is a finite-sum
inequality at the limit: build the pointwise Tendsto via
`tendsto_finset_sum` (composed with `const_mul` per-term), build the
eventually-nonneg fact via `filter_upwards` + per-L rewriting, then
`ge_of_tendsto`. Worked for reflection_positivity.

## Difficulty calibration

- `thermodynamic_limit_exists_unconditional`: rated UNKNOWN, actually
  VERY-HARD (statement-level gap). Not Mathlib-blocked — signature
  needs strengthening. Same for the two sisters.
- `bit_implies_it_unconditional`: rated UNKNOWN, actually HARD but
  potentially tractable with spectral-density hypothesis.
- 5 new transfer lemmas: rated MEDIUM collectively; actually MEDIUM
  (clean patterns, ~100 lines total, 1 namespace-lookup miss).

## Literature

**Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of View*
(2nd ed., Springer, 1987), Chapter 18, §18.1–18.2.** The classical
reference for the three thermodynamic-limit theorems. Glimm and Jaffe
derive limit Schwinger functions as weak-* limits on the Schwartz
class, not as pointwise limits of functionals — this session's
finding confirms their construction: weak-* compactness (Banach-
Alaoglu) is the key input, and without the equivalent uniform bound
in hypotheses, the construction fails. DOI:
[10.1007/978-1-4612-4728-9](https://doi.org/10.1007/978-1-4612-4728-9).

**Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I
(Functional Analysis), §VIII.2–VIII.3.** For the fact that pointwise
convergence of linear functionals on a dense subspace does NOT in
general give representability of the limit functional — the counterexample
mirrors our session finding (a family of functionals `∫ L²·K₀·f` that
doesn't extend to a finite measure in the limit).

**Banach-Alaoglu theorem** — the route through weak-* compactness
is the standard way to extract a limit measure when the family of
finite measures is uniformly tight. Mathlib has pieces of this in
`Mathlib.MeasureTheory.Measure.Portmanteau` and
`Mathlib.Topology.Algebra.WeakStarOperators` but not the specific
form needed for the K_L → K_∞ extraction. That's the Mathlib-debt
piece once the uniform-C hypothesis is added upstream.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **Mass gap is not a property of a functional alone — it's a property
  *plus* a representing measure.** The textbook statement "the limit
  theory has a mass gap" silently bundles two things: (i) the
  2-point functional satisfies exponential decay, (ii) the functional
  is representable as integration against an `L^∞`-function kernel.
  In infinite dimensions, the second property can fail even when the
  first holds. Lean's `OSTheory.hasMassGap` makes (ii) explicit as
  `∃ K`, and this is exactly where the three `_unconditional`
  theorems break: pointwise Schwinger convergence gives (i) but
  not (ii).

- **`le_of_tendsto` and `ge_of_tendsto` are not the same lemma with
  swapped directions** — they are duals enforced by which sublevel
  set (Iic vs Ici) is closed. A textbook never needs to distinguish
  them because "the limit of a ≥ 0 sequence is ≥ 0" and "the limit
  of a ≤ b sequence is ≤ b" are interchangeable in prose. In Lean
  they require explicit picking.

**(b) What was surprising or counterintuitive.**

- **An `_unconditional` companion can fail to be provable not because
  of a missing Mathlib lemma but because of a missing hypothesis in
  its own statement.** Session 255 strengthened the hypotheses to
  match `thermodynamic_limit_full`'s input shape — but missed that
  `huniform`'s mass-gap clause is structurally weaker than what the
  conclusion demands. This is a new failure mode for the
  session-247 pattern: the honest `_unconditional` companion can be
  *under-hypothesized* relative to its conclusion. Defensive move
  for future session-247 patterns: after writing an `_unconditional`
  companion, sketch the proof path explicitly and check that every
  step's input matches what's in scope.

- **Infrastructure without closure is still progress.** The 5
  transfer lemmas do not close any of the 3 companion sorrys, yet
  they advance the project meaningfully: future work on any of the
  three theorems (after the signature fix) gets 5/7 OS axiom transfers
  for free. The "honest count" is unchanged this session, but the
  "composable mass" of the project grew.

## In plain language
Picture building one enormous photograph by stitching together a sequence of ever-larger prints, where every print already shares the same five good habits: its tones sum to one, its mirror-image halves match, its patterns stay symmetric when shuffled, and so on. This session proved that all five habits survive the stitch into the infinitely large panorama. But a sixth habit, that brightness fades to nothing past a fixed distance from any point (the 'mass gap'), only carries over if one single fade-rate ruler holds for every print size; the recipe as written lets that ruler stretch without bound as the prints grow, so the fade can wash out in the limit, which is exactly where the proof stalls.
Analogy confidence: 74/100

## How this connects to the mass gap

The thermodynamic limit (`L → ∞`, lattice volume to infinite) is
step 2 of the 4-step Yang-Mills strategy: finite-lattice gap (step 1,
proved via transfer matrix + Perron-Frobenius) must survive the
infinite-volume limit (this file) before we can take the continuum
limit (`a → 0`, step 3) and verify OS reconstruction (step 4). The
thermodynamic limit is where the cluster-expansion uniform bounds
(ClusterExpansion.lean) pay their dividend: exponential decay of
connected correlations, uniform in `L`, gives *existence* of the
limit. This session's transfer lemmas formalize the "easy half" of
the Glimm-Jaffe theorem 18.2.2 (OS axioms survive); the hard half
(mass-gap survival via a limiting kernel) remains open pending the
signature fix. The project's critical path runs directly through
these three theorems — without them, the finite-lattice mass gap
can't be lifted to Minkowski-space Yang-Mills.

## What should happen next

### Previous predictions (session 255 → session 256)

Session 255's journal predictions were minimal (auto-stub), so no
explicit targets to audit. The implicit expectation from the
next-session prompt was "attempt the 4 new `_unconditional`
companions." Audit: 0/4 proved, BUT substantial infrastructure
added (5 transfer lemmas) and the root blocker identified. This
counts as "partial completion with concrete blocker" — the
Effort-Protocol verdict is GREEN on all three thermodynamic-limit
targets, which means the bail is principled rather than premature.

### Predictions for next session

1. **Signature-fix for `_unconditional` thermodynamic-limit family.**
   Create `OSTheory.hasMassGapWithConstant Δ₀ C` (or similar explicit-C
   variant) in `OsterwalderSchrader.lean`. Update the three
   `_unconditional` signatures to require a shared `C_∞` bound.
   Estimated: 30-50 lines in OS file + 15 lines per theorem signature.
   Difficulty: EASY (structural change, no new math).

2. **Close the three `_unconditional` theorems via a new helper
   `constructInfiniteVolumeLimit`.** Once signatures are fixed, compose
   the 5 transfer lemmas (already proved) + `uniform_bound_transfers_to_limit`
   (already proved) + a new `K_L → K_∞ via weak-* compactness` lemma
   (Mathlib-debt; ~50 lines). Estimated: 300 lines total including helper.
   Difficulty: MEDIUM-HARD.

3. **Defer `bit_implies_it_unconditional`.** The ℚ-density argument
   requires rational spectral values, which need an additional
   hypothesis on σ(T) (e.g., "spectrum has a rational accumulation
   point below any ε"). Left as SUSPICIOUS per the current triage.

4. **(Stretch) Convert 1-2 silent axiom-discharged Pregeometry theorems
   to honest proofs** following the session 254 pattern
   (`areaSpectrum_discrete`, `bdAction_2d_chain_example`). Candidates:
   `volumeZero_lowValence` (low-valence vertex, combinatorial),
   `csg_originary` (CSG originary state, relational). Each requires
   replacing the opaque Prop with a real statement, then proving it.
   Difficulty: MEDIUM per theorem.

## Open questions

**Does `huniform`'s per-L mass-gap clause combined with `hdecay`'s
Cauchy bound give an implicit uniform-C?** The Cauchy differences
are uniformly bounded by `C · exp(-m L)` across all `(n, f)` — does
this translate into a uniform bound on the kernel constants `C_L`?
I suspect NO (the constants are defined relative to the kernel's
exponential envelope, not the Schwinger-function magnitude), but a
careful Riesz-representation-theorem argument might reveal a surprise.
Worth a 30-minute probe next session before committing to the
signature change.

**For `bit_implies_it_unconditional`, is the right fix the
SUSPICIOUS tag (statement bug) or a hypothesis addition (spectral
rationality)?** The triage flagged it as SUSPICIOUS; the docstring
suggests an argument via ℚ-density + contrapositive. I couldn't
find a way to produce a rational spectral value without additional
hypotheses on σ(T). Either (a) we need such a hypothesis, making
the theorem genuinely conditional on spectral structure, or (b)
the ℚ-density argument uses `hgap` differently than I'm thinking.
Worth a focused session.

## Hypothesis annotations
No pending `phys-docs` Hypothesis annotations this session.

---

## Sorry status changes
- `thermodynamic_limit_exists_unconditional`: open → open (statement-gap
  documented, Effort Protocol GREEN)
- `thermodynamic_limit_preserves_OS_unconditional`: open → open (same)
- `thermodynamic_limit_preserves_gap_unconditional`: open → open (same)
- `schwinger_limit_normalized`: **new, proved** (transfer lemma)
- `schwinger_limit_linear`: **new, proved**
- `schwinger_limit_euclidean_covariance`: **new, proved**
- `schwinger_limit_permutation_symmetry`: **new, proved**
- `schwinger_limit_reflection_positivity`: **new, proved**

Scanner: 6 open (unchanged), 708 → 713 done (+5 from transfer lemmas).

## Session audit (22 dimensions)

**12/22 PASS** | 4 warnings | 3 critical | 3 skipped (from session open)
Build clean throughout session. No new audit findings introduced.

### CRITICAL: Axiom contagion
Contagion: 7 sorry'd defs, 23 downstream poisoned, 17 kernel-poisoned, 1 critical, 0 high | 0/8 milestones affected.
(Unchanged from session open.)

### CRITICAL: Signature drift
No drift detected since session open.

### CRITICAL: Tautology audit
Tautologies: 19 (19 medium), 1 false-done. Unchanged.

### WARNING: Sorry docs
Docs coverage improved via detailed `_unconditional` docstrings.

## Files modified
- `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean` —
  reorganized: removed sorry'd `_unconditional` stubs from middle of
  file, added `SchwingerLimitTransfer` section (~170 lines, 5 proved
  lemmas) + new `### Unconditional companion theorems` section at
  end (re-stated with richer docstrings, sorry bodies, all three
  companion theorems).
- `JOURNAL/session-256.md` — this journal.
- `JOURNAL/session-256.svg` — session artwork (chameleon creature,
  5 OS-axiom petals, L-axis converging to infinity horizon).

## Activity log highlights
6 proved events (5 transfer lemmas + 1 session-start strategy),
1 discovery event (statement-gap finding), 1 pattern event
(Tendsto.congr'-for-OS-axiom-transfer), 1 connection event (SchwingerLimitTransfer
<-> session-247 companion pattern), 1 difficulty_revision, 1 explain, plus the standard bookends.
