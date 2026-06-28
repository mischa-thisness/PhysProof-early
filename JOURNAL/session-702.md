# Session 702 — 2026-06-28 (the "dry pool" was a stale label: two fresh derived nodes)

> The task was "derive experimental validation." The carry-forward, three days
> after the Mandelstam–Tamm chapter closed (s700), read the single-session
> validation-derivation pool as "genuinely dry since s695 across both veins."
> This session **re-tested that label** — the way s691 re-tested CHSH's
> "multi-session" tag and found it stale — with a read-only recon over all 70
> `Validation/*.lean` files. The pool was not dry. Two genuinely-derivable nodes
> the prior veins had never reached both landed, axiom-clean: the **Grover
> optimal-iteration count** `⌊(π/4)√8⌋ = 2`, and the **CKM first-row unitarity**
> fixed-point `∑ⱼ‖U₀ⱼ‖² = 1`. The recon also caught a trap before it cost a
> session. Full build 8620 jobs, 0 new sorrys, 0 new axioms.

## Goal

Continue the validation-physics derivation campaign (standing directive s676):
replace an asserted `theoreticalBound` literal in a `Validation/*.lean` node with
a first-principles derivation, wired via a `*_matches_derived` cross-reference —
the witness-depth upgrade in `docs/WITNESS-DEPTH.md`. After MT closed, the named
carry-forward candidates were either non-node-backing (the Casimir ζ-seed) or
genuinely multi-session (the ML mean-energy build). The honest move was not to
trust the "dry" label but to **sweep the whole suite fresh** and see what the
prior veins (F2 ceilings, constant-in-band) had missed.

## What we proved

Two `*_matches_derived` node-backing theorems plus their structural support, all
axiom-clean (`#print axioms` → `[propext, Classical.choice, Quot.sound]`):

- `grover_3qubit_iterations_matches_derived` (`QuantumAlgorithmBenchmarksTest.lean`)
  — the node's prose-cited YAML formula `floor((π/4)√(N/M)) = 2` is now
  machine-checked: `(grover_3qubit_iterations.value : ℝ) = ↑⌊(π/4)·√8⌋ = 2`.
- `unitary_row1_normsq_sum` (`CPViolationTest.lean`) — for **every**
  `U ∈ unitaryGroup (Fin 3) ℂ`, `∑ⱼ ‖U₀ⱼ‖² = 1`; the genuine structural content,
  read off the `(0,0)` entry of `U·Uᴴ = 1`.
- `ckm_unitarity_row1_matches_derived` (`CPViolationTest.lean`) — conjoins that
  derived unitarity fixed-point, its membership in the node band `[0.99, 1.01]`,
  and the measured-value consistency `ckmUnitarityTest_consistent`.

## What worked

- **Re-testing the "dry pool" label instead of trusting it.** The carry-forward
  said the single-session pool was harvested; a fresh full-suite recon found two
  nodes the F2-ceiling and constant-in-band veins had never reached — exactly the
  s691-CHSH pattern (a stale "multi-session" tag falling to a focused sweep).
- **A read-only recon Workflow as the pricing instrument.** 7 cluster scouts → 6
  adversarial verifiers → synthesizer, seeded with the already-harvested map.
  Two scouts independently converging on Grover was the confidence signal; five
  clusters honestly returning empty/all-OPEN was the recon *not* padding.
- **Scratch-first on the cast-juggling brick.** The CKM per-term identity
  `z * star z = ↑‖z‖²` was developed in a `lake env lean` scratch file before the
  module was touched — turning a sketch into a green lemma with zero failed
  in-tree builds.
- **`Int.floor_eq_iff` + `nlinarith` off wide π-margins** closed the Grover floor
  in one shot: any π in roughly (2.83, 4.24) satisfies both edges, so the tactic
  never had to be coaxed.

## Proof patterns discovered

- **Row-norm-of-a-unitary from a single matrix entry.** `(U·Uᴴ)₀₀ = 1` via
  `Matrix.mem_unitaryGroup_iff` + `congrFun ∘ congrFun`, then `Matrix.mul_apply` +
  `Matrix.one_apply_eq`; the per-term `(star U) k 0 = star (U 0 k)` is
  `Matrix.star_apply`, and `U₀ₖ · star U₀ₖ = ↑‖U₀ₖ‖²` is **`Complex.mul_conj'`**
  (the StarRing-`star` form — `RCLike.mul_conj` wants `starRingEnd`/`conj` and
  will *not* `rw` against a bare `star`). Lift over the sum with
  `Complex.ofReal_sum` + `Finset.sum_congr` + `exact_mod_cast`.
- **Asserted-integer → derived-floor.** Wire a free integer literal to a
  transcendental computation by equating `value` with `⌊formula⌋` and closing the
  floor via `Int.floor_eq_iff` (no hypothesis) + `push_cast; nlinarith [sq_sqrt,
  sqrt_nonneg, pi bounds]` — the same shape as `bd_2d_chain_action_matches_derived`.
- **Discriminating falsifiability for a floor node.** Don't just rely on the
  structural value-lock; show the formula is N-sensitive — `⌊(π/4)√16⌋ = 3 ≠ 2`
  — so the wiring is a real computation, not a vacuous always-2.

## Difficulty calibration

- `grover_3qubit_iterations_matches_derived`: rated S / single-session, **actually
  S** — built first try, no new imports; the scout had even pre-typechecked it
  against cached oleans. Calibration correct.
- `unitary_row1_normsq_sum`: rated M and "implementation-risky (sketched, not
  typechecked)", **actually M-easy once the `star`/`conj` lemma was pinned** — the
  only real friction was `RCLike.mul_conj` vs `Complex.mul_conj'`; the scratch
  pass dissolved it in minutes. Slightly over-priced.
- The *campaign-level* label "single-session pool dry since s695": rated
  exhausted, **actually stale** — two reachable nodes remained. This is the
  load-bearing recalibration of the session (cf. s691 CHSH).

## Literature

- **Grover, L. (1996)**, "A fast quantum mechanical algorithm for database
  search," *STOC '96* — the `O(√N)` search and the `(π/4)√(N/M)` optimal count.
- **Bennett, Bernstein, Brassard, Vazirani (1997)**, "Strengths and weaknesses of
  quantum computing," *SIAM J. Comput. 26(5)* — the matching `Ω(√N)` lower bound.
- **Figgatt et al. (2017)**, *Nature Communications 8, 1918* (DOI
  10.1038/s41467-017-01904-7) — 3-qubit Grover on trapped ions (the measured
  2-iteration datum).
- **PDG (2024)**, CKM review — first-row unitarity `|V_ud|²+|V_us|²+|V_ub|² = 1`.
- `docs/WITNESS-DEPTH.md`; `META/derive-all-validation-physics-roadmap-2026-06-18.md`
  § Execution pass 18.

## Formalization insights

- **`star` ≠ `conj` syntactically, even for ℂ.** `Matrix.star_apply` produces the
  StarRing `star`; the conjugation-norm lemmas split into `Complex.mul_conj'`
  (`z * star z = ↑‖z‖²`, StarRing form) and `RCLike.mul_conj` (`z * conj z`,
  `starRingEnd` form). Picking the wrong one fails with "did not find an
  occurrence of `?z * (starRingEnd ?) ?z`" — a defeq-not-syntactic trap.
- **`Int.floor_eq_iff` takes no side hypothesis** (unlike `Nat.floor_eq_iff`
  needing `0 ≤ n`), so the floor goal splits cleanly to `↑z ≤ a ∧ a < z+1`.
- Adding `import Mathlib.LinearAlgebra.UnitaryGroup` to a `Validation/` file
  triggers a one-time recompile of a few downstream Mathlib modules but is
  otherwise free — the unitary-group + `mem_unitaryGroup_iff` machinery was the
  only missing import.

## In plain language

Most exhibits in PhysProof's "museum of physics measurements" now carry a real
proof on their label; a few still just say "trust us, the number is 2 / the sum is
1." This session swept the whole museum looking for two such labels we could
replace with a derivation — and checked each number twice before believing it.
One candidate, the Barbero–Immirzi parameter, *failed* the check (`ln2/(π√3) ≈
0.127`, not the claimed `0.2375`) and was left alone — which is the point. Grover's
"2 iterations" is now computed from π and √2, not written by hand; the CKM "adds
to 1" is now forced by the geometry of how a unitary matrix balances, not asserted.

**PLG confidence: 86/100** — the museum/label metaphor faithfully captures
"asserted literal → derived theorem" and the double-check, and it correctly
conveys the math is genuine but *narrow* (we derived the count and the structure,
not the full algorithm or the free magnitudes). Where it leaks: a museum label is
decorative, whereas these `*_matches_derived` theorems are load-bearing kernel
objects that break the build if the number is wrong — the analogy undersells that
the "label" is now wired to the exhibit itself.

## How this connects to the mass gap

Both nodes sit on the information/quantum-info side of the project's bridge, not the
Yang–Mills critical path — but the campaign they belong to is the load-bearing link
from the formal apex to the measured world (`docs/VALIDATION-AS-PROOF.md`). Every
asserted bound that becomes a theorem tightens that link by one node. The CKM
unitarity row-norm is, structurally, the same `U·U† = 1` fact that underwrites the
Wightman/OS unitarity axioms on the YM road — a small concrete instance of the
unitary-operator algebra the mass-gap construction needs at scale.

## What should happen next

- **The next single-session fallback is named, not guessed:** Schwarzschild Bousso
  saturation `S_BH = A/4` (the recon's runner-up #3) — needs a `schwarzschildHorizonArea`
  def added to `BekensteinTest.lean` and a cross-module import; genuine area-law
  content, lower confidence (degenerate `[1,1]` band).
- **Re-run the recon, not the carry-forward, when the pool reads "dry"** — the F5
  kinematic-structure idiom is brand new; CKM is its first node, and there may be
  siblings (PMNS unitarity, mass-shell `ω²=p²+m²` via `onShellEnergy_sq`).
- The genuine multi-session builds are unchanged: Casimir mode-sum, the ML
  mean-energy QSL, and the stat-mech / Lorentzian / loop-engine keystones.

## Sorry status changes

None. Both landings are witness-depth upgrades (asserted literal → derived
theorem), not sorry closures — open-sorry count stays 12. The `⊢ N derived`
campaign chip increments by 2 (`*_matches_derived` greppable from source: 21 → 23).

## Session audit

- Full `lake build`: clean, **8620 jobs**, 0 new sorrys, 0 new axioms.
- `#print axioms` on both `*_matches_derived` theorems and `unitary_row1_normsq_sum`:
  `[propext, Classical.choice, Quot.sound]` — axiom-clean.
- Falsifiability: Grover floor is discriminating (`⌊(π/4)√16⌋ = 3 ≠ 2`); the value
  lock is structural (`rw [grover_3qubit_iterations_value]` ties LHS to `value`).
- Honest scope named in-module on both: Grover derives the optimal-count VALUE not
  algorithm correctness; CKM derives the unitarity STRUCTURE not the magnitudes
  (which stay OPEN free SM parameters).
- Recon caught + correctly rejected the Barbero–Immirzi trap (transcendental
  Meissner value, not the closed form `ln2/(π√3)`).
