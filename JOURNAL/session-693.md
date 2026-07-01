# Session 693 — 2026-06-23

> The Mermin validation node is now closed on both sides. Session 692 derived
> the *quantum* ceiling `‖M‖ = 4` with C\*-operator-norm machinery; this session
> derived the *classical* one, `M ≤ 2`, and the contrast is the point: same node,
> same observables, two ceilings reached by two tools that share nothing. The
> quantum bound is analysis (operator norm, self-adjoint involutions, the GHZ
> eigenvector); the local bound is finite combinatorics — for any deterministic
> ±1 assignment the four Mermin product-terms multiply to `+1`, forcing the
> combination to `±2`. Quantum nonlocality lives exactly in the gap between those
> two numbers, and each had to be climbed by a different ladder.

## Goal

Continue the validation-derivation program ("derive experimental validators").
After s692 derived the Mermin *quantum* ceiling `‖M‖ = 4`, the node
`Validation/QuantumInfo/MerminGHZTest.lean` still carried one asserted literal:
`mermin_ghz_lhv_ceiling.value = 2`, the local-hidden-variable ceiling, cited from
Mermin (1990) but not backed by a kernel theorem. The goal: derive it, completing
the node. The 12 open sorrys remain charter-blocked / sealed-by-design; the
honest frontier is this construction vein, not the ranker's FATIGUED top-three.

## What we proved

Three new theorems in `Physics/Quantum/MerminGHZ.lean` and one cross-reference in
`MerminGHZTest.lean`, all axiom-clean (`[propext, Classical.choice, Quot.sound]`),
full build 8620:

- **`mermin_lhv_le_two`** — for any deterministic local ±1 assignment, `x₁y₂y₃ + y₁x₂y₃ + y₁y₂x₃ − x₁x₂x₃ ≤ 2`, the local-hidden-variable Mermin ceiling that the quantum value `4` doubles.
- **`mermin_lhv_neg_two_le`** — the matching lower bound `−2 ≤ M`, so every local-realistic value satisfies `|M| ≤ 2` (the deterministic combination is in fact exactly `±2`).
- **`mermin_lhv_attains_two`** — `2` is *attained* (the all-`+1` assignment), so it is the sharp local-realistic maximum, not a loose bound.
- **`mermin_lhv_ceiling_matches_derived`** (test file) — the benchmark literal `mermin_ghz_lhv_ceiling.value = 2` is exactly that sharp maximum: it bounds every deterministic local assignment *and* is attained. The classical half of the `2`-vs-`4` GHZ gap is now derived, not asserted.

## How it was built

Recon first (grep-before-trusting): `BellTheorem.lean` already has a
measure-theoretic `LocalHiddenVariableModel` with `chsh_inequality` and the
algebraic core `chsh_pointwise`. The Mermin analogue at the *pointwise* level is
the standard deterministic argument, so I built that rather than reinventing the
measure-theoretic wrapper. The proof is a six-fold `rcases <;> subst_vars <;>
norm_num` — 64 vertices of `{±1}⁶`, each a concrete arithmetic that `norm_num`
closes. Attainment is an explicit all-`+1` witness. The cross-reference rewrites
the benchmark literal to `2` (`norm_num [mermin_ghz_lhv_ceiling]`) and supplies
the bound + witness as a conjunction.

## What worked

- **Reaching for the lighter tool.** I nearly built a three-party measure-theoretic LHV model (mirroring `chsh_inequality`) before recognizing that the deterministic ±1 pointwise bound *is* the standard Mermin argument (Fine's theorem) and is four lines — the heavy machinery was not needed for the honest result.
- **Mirroring the in-repo precedent.** `BellTheorem.chsh_pointwise` set the template (group, bound, finite case-split); the Mermin version is its three-party sibling, and reading it first saved designing the statement from scratch.
- **The finite case-bash held.** Six `rcases` chained with `<;>` over `subst_vars <;> norm_num` dispatched all 64 vertices without manual case management — the right tactic for a multilinear-on-a-box extremum where every vertex is `±2`.

## Difficulty calibration

- `mermin_lhv_le_two`: rated easy, actually easy — `rcases <;> subst_vars <;> norm_num` over 64 vertices, compiled first try.
- `mermin_lhv_attains_two`: rated trivial, actually trivial — explicit all-`+1` witness, `norm_num` per conjunct.
- `mermin_lhv_ceiling_matches_derived`: rated easy, actually easy — `rw` the literal to `2`, supply the bound + witness; one pass.

## Proof patterns discovered

- **Multilinear-on-a-box extremum via vertex bash.** When a multilinear quantity over `{±1}ⁿ` has all vertices equal to a known set (here every assignment gives `M = ±2`), the bound is a finite `rcases <;> subst_vars <;> norm_num` — no need for the convexity/vertex-reduction argument that the *bounded* `|·|≤1` version would require.
- **Honest scoping of the LHV bound.** The deterministic ±1 case is the standard, sufficient formulation (Fine's theorem); the bounded-outcome `|·|≤1` version gives the same ceiling by multilinearity, but its naive Cauchy-Schwarz route yields a loose `2√2` and the tight `2` needs a vertex reduction. Named the deterministic scope rather than overclaiming the bounded one.
- **Two-tool node completion.** A validation node's two physical bounds can require disjoint machinery — the quantum ceiling needed C\*-operator-norm analysis, the classical ceiling needed finite combinatorics. Completing such a node means landing both, not generalizing one.

## Formalization insights

- `rcases h with h | h` over an `= 1 ∨ = -1` disjunction, chained `<;>` six times, then `subst_vars`, is the clean idiom for a `{±1}⁶` case bash; `norm_num` closes each concrete leaf.
- An existential attainment witness (`⟨1,1,1,1,1,1, …⟩`) discharged with one `by norm_num` per conjunct keeps "the bound is sharp" honest and cheap.

## Validation

`mermin_lhv_ceiling_matches_derived` ties the benchmark literal `2` to the proven
bound + attainment. Falsifiability confirmed: flipping the literal `2 → 3` breaks
the build (both the `≤ 3` and the `= 3` goals fail — `mermin_lhv_le_two` proves
`≤ 2` and the witness gives `= 2`, neither defeq to `3`). With s692's quantum
ceiling, the Pan et al. (2000) `M = 2.83` measurement is now validated against a
`2`-vs-`4` window whose *both* endpoints are kernel-checked.

## In plain language
Picture three players who each fill out two cards in advance, every card showing just heads or tails (+1 or -1), and they cannot change a card once the game starts. A referee scores their cards with one fixed formula that multiplies the answers together in four set combinations, and the session proved -- by literally checking all 64 ways the six cards could be filled -- that this score can never beat 2, and that 2 really is reachable. Quantum particles playing the very same game score 4 (the result from the previous session), and because no pre-agreed stack of cards can push past 2, the gap between 2 and 4 is exactly the room in which 'the particles were just following a hidden script written ahead of time' gets ruled out.
Analogy confidence: 83/100

## How this connects to the mass gap

The in-house nonlocality chain (Pauli → CHSH/Tsirelson → Mermin/GHZ) is the
operator substrate of the bottom-up "It from Bit" pillar. Completing the Mermin
node exercises both halves of the substrate: the analytic operator-norm layer
(quantum) and the classical-correlation layer (LHV). The same dichotomy recurs in
the top-down Yang-Mills program — spectral bounds on operators on one side,
combinatorial/lattice bounds on the other — so a node that forces both is a useful
small rehearsal of the full picture.

## Sorry status changes

None. Net-new axiom-clean construction (four `assert_no_sorry` guards added), not
sorry closures — headline stays `open 12 / done 679` (the "construction vs. count"
tension, heartbeat 392). The deliverable is the completion of a validation node,
which the done-count does not measure.

## Session audit

- **Honesty:** the LHV bound is stated for the deterministic ±1 case and *named* as such; the bounded-outcome generalization (and its `2√2`-vs-`2` subtlety) is disclosed rather than glossed. Falsifiability actively tested. Axiom-cleanliness verified by `#print axioms`, not by eye.
- **Scope discipline:** completed exactly the node's last asserted literal; did not tack on the loosely-related Casimir ζ-seed (a separate charter brick, not a validation-node completion). The remaining validation targets are genuinely multi-session (re-priced s692).
- **No overclaim:** the result is the deterministic-LHV ceiling, the standard Mermin formulation — not a new measure-theoretic theorem; the journal and docstrings say so.

## Literature

The three-particle Mermin inequality `|M| ≤ 2` for local realism versus the
quantum GHZ value `4` is Mermin, PRL 65, 1838 (1990); the GHZ state and the
deterministic "all-versus-nothing" argument are Greenberger, Horne & Zeilinger
(1989). The deterministic-LHV reduction (that a general local model can be taken
deterministic without loss for these correlation bounds) is Fine, PRL 48, 291
(1982). The experimental anchor is Pan, Bouwmeester, Daniell, Weinfurter &
Zeilinger, Nature 403, 515 (2000), `M = 2.83 ± 0.09`. The pointwise-bound-then-
integrate structure mirrors the CHSH treatment of Clauser, Horne, Shimony & Holt
(1969), formalized in this repo as `BellTheorem.chsh_inequality`.

## What should happen next

- **The Mermin node is complete** — both ceilings derived. The validation-
  derivation vein's clean one-session wins at the F2 ceiling level are now fully
  harvested (CHSH `‖C‖ ≤ 2√2`, Mermin `‖M‖ = 4` and `M ≤ 2`).
- **Remaining named targets are genuine multi-session builds** (re-priced s692):
  the general bounded-operator Ehrenfest brick (toward MT-from-Robertson) and the
  Casimir ζ-seed `riemannZeta (-3) = -1/120` then mode-sum. Either is a deliberate
  build, not a one-session wiring.
- **Optional polish:** the bounded-outcome `|·| ≤ 1` Mermin pointwise bound (via a
  vertex/convexity reduction) and a measure-theoretic three-party LHV model would
  strengthen `mermin_lhv_le_two` to the full averaged inequality, mirroring
  `chsh_inequality`. A focused session, lower priority than the multi-session
  physics bricks.

## Reference

- Files: `PhysProof/Physics/Quantum/MerminGHZ.lean` (classical LHV section),
  `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean`
  (`mermin_lhv_ceiling_matches_derived`).
- Build: full `lake build` clean, 8620 jobs. New theorems axiom-clean
  (verified via `#print axioms`). Falsifiability confirmed (`2→3` breaks the lock).
- Continues s692 (`norm_merminOp_eq_four`); together they make the Mermin
  validation node fully derived.
