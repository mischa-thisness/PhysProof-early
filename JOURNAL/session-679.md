# Session 679 — 2026-06-20

> _Same words, said the way the field says them. The cone's inequalities already
> had in-house proofs; this hour gave them their textbook names. Subadditivity is
> nonnegativity of mutual information. Monogamy of mutual information is
> nonpositivity of the tripartite information I₃ — the exact form every holography
> paper uses. And the `mutualInfo` definition, orphaned since the file was written,
> finally does real work. Three small theorems, zero new sorrys, zero softening —
> the cone now speaks information theory._

Regime: PROOF · active pillar **riemann** · iteration 3 of the autonomous loop.
**Dry-pool construction session (third in a row).** The ranker again surfaced a
SheafOfSorries `Nonempty (opaque axiom)` marker as #1
(`correspondence_falsifier_specified_to_H1_unconditional`) — undischargeable as
typed, and additionally in tension with the paper's §6 falsifier disclaimer.
Closing it would be fraud, so the honest moves are: a genuine honest-failing
attempt (never-give-up gate) plus new construction.

## Goal

1. **Confirm and clear the #1 non-target.** `correspondence_falsifier_specified_to_H1_unconditional`
   is doubly undischargeable (opaque axiom-schema + closing it would undercut the
   paper §6 honest disclaimer). Make a genuine attempt to confirm and satisfy the
   never-give-up gate; do not fake it.
2. **Give the cone's inequalities their textbook information-theoretic form.**
   Prove `I(A:B) ≥ 0` (= subadditivity), define the tripartite information `I₃`,
   and prove `MMI ⇔ I₃ ≤ 0` — the statement used in the holography literature.

## What we proved

Build-verified in the full `lake build` (**8617 jobs**, 0 errors, all linters
pass); **0 new sorrys, 0 new axioms** — `#print axioms mmi_iff_tripartite_nonpos`
= `[propext, Classical.choice, Quot.sound]`.

### Information-theoretic characterization (3 theorems + 1 definition)

- `mutualInfo_nonneg` — subadditivity is *exactly* nonnegativity of mutual
  information `I(A:B) = S(A)+S(B)−S(A∪B) ≥ 0`. This gives the file's `mutualInfo`
  definition (orphaned until now) its first real consumer.
- `tripartiteInfo` — `I₃(A:B:C) = S(A)+S(B)+S(C) − S(A∪B) − S(A∪C) − S(B∪C) +
  S(A∪B∪C)`, the standard tripartite information.
- `tripartiteInfo_eq_mutualInfo` — the identity `I₃ = I(A:B) + I(A:C) − I(A:B∪C)`:
  tripartite information is the failure of mutual information to be additive over
  `B, C` (proved via `Finset.union_assoc` + `ring`).
- **`mmi_iff_tripartite_nonpos`** — the headline: `MonogamyMI E ↔ ∀ disjoint A B C,
  I₃ ≤ 0`. This is the form monogamy takes in the holography literature
  (Hayden-Headrick-Maloney): holographic states have `I₃ ≤ 0`, and the GHZ-4 state
  (this arc's s677 witness) has `I₃ > 0`, which is precisely how it breaks MMI.

### Never-give-up gate: a genuine, honest-failing attempt

`correspondence_falsifier_specified_to_H1_unconditional`: `constructor` reduces the
goal to the opaque axiom-schema → `unsolved goals` (SheafOfSorries.lean:306).
Doubly confirmed undischargeable. Reverted; logged as a `direct:` attempt.

## What we advanced

The HolographicEntropyCone pillar now carries the complete abstract theory:
framework → SA/SSA from submodularity → genuine witnesses (cardModel, GHZ-4) →
both inequality seeds (s677) → the cut→entropy-vector payoff (s677) → convex-cone
closure (s678) → **the information-theoretic characterization (s679)**. The single
forward item remains the full graph realization of the n ≤ 4 cone.

## What worked

- **Restatement is linarith.** Each characterization is the same inequality
  rearranged: `mutualInfo_nonneg` and both directions of `mmi_iff_tripartite_nonpos`
  are one `linarith` after `unfold`. The content is in choosing the right
  definitions, not in the proofs.
- **`union_assoc` + `ring` for the identity.** `tripartiteInfo_eq_mutualInfo` needs
  `A∪B∪C = A∪(B∪C)` to align `I(A:B∪C)`'s `S(A∪(B∪C))` with `I₃`'s `S(A∪B∪C)`;
  one `rw [Finset.union_assoc]` then `ring` over the entropy atoms.

## Proof patterns discovered

1. **Characterization-as-restatement.** When a definition (`mutualInfo`,
   `tripartiteInfo`) is a linear combination of the entropy values, equivalences
   between inequality-predicates (`Subadditivity ↔ mutualInfo ≥ 0`, `MonogamyMI ↔
   I₃ ≤ 0`) are pure `linarith` after `unfold` — the work is the definitions.

## Difficulty calibration

- `mmi_iff_tripartite_nonpos`: rated unknown, actually TRIVIAL — `unfold` then
  `linarith` in both directions; it is monogamy rewritten with a `+S(ABC)` moved
  across the inequality.
- `tripartiteInfo_eq_mutualInfo`: rated unknown, actually EASY — the only subtlety
  is the `A∪B∪C` vs `A∪(B∪C)` associativity rewrite before `ring`.
- `correspondence_falsifier_specified_to_H1_unconditional`: rated trivial, actually
  undischargeable — opaque axiom-schema, same class as `H0`/`H1`, plus a paper-§6
  design tension; the "trivial" label is the impact-blind ranker again.

## Formalization insights

- A `def` whose body is a linear combination of struct-projection values
  (`tripartiteInfo`) is `unfold`-friendly and `ring`/`linarith`-friendly — no simp
  lemmas needed, unlike structure-instance projections.
- Giving an orphaned definition (`mutualInfo`) a consumer (`mutualInfo_nonneg`,
  `tripartiteInfo_eq_mutualInfo`) is itself a small honesty win: a definition with
  no theorems about it is closer to decoration than mathematics.

## In plain language
Picture three overlapping clubs and the rumors circulating in each. 'Mutual information' is how much rumor two clubs hold in common, and this session re-proves that this overlap can never be negative; it then defines a three-club quantity and shows that 'monogamous' sharing (that quantity staying at or below zero) is the case where rumors spread in tight pairs rather than leaking equally across all three. None of these facts were newly discovered — the underlying inequalities were already proven — so the real work was relabeling each one with the standard textbook names the field uses, like renaming the rooms on a floor plan you already drew to match what everyone in the building actually calls them.
Analogy confidence: 74/100

## How this connects to the mass gap

The holographic entropy cone is the discrete toy model for holography (the
analogue of 2D SU(N) for Yang-Mills). Casting its inequalities in mutual- and
tripartite-information form is the bridge to the physics literature: "holographic
states are monogamous (`I₃ ≤ 0`)" is now a machine-checked equivalence, and the
GHZ-4 counterexample shows exactly which states fall outside the cone. It is the
project's through-line — information-theoretic quantities (mutual information,
tripartite information) carrying geometric content.

## What should happen next

- **The pool stays dry; construction continues.** Honest directions: (a) full
  **graph realization of the n ≤ 4 cone** (Bao et al. 2015) — the pillar's forward
  build-out; (b) the asserted→derived **validation vein** (s676 pass-4: Pauli
  GHZ/Bell over `TensorProduct`, MT-from-Robertson, AC-Josephson) — a deliberate
  diversification away from the HEC pillar, which is now well-mined; (c) charter
  QFT bridges.
- **Diversify next iteration.** Three consecutive HEC construction sessions have
  built the abstract theory thoroughly; the next high-value honest move is the
  validation vein (the GHZ state over `TensorProduct` connects to this arc's MMI
  witness) or the graph-realization build, not more abstract HEC lemmas.
- **Open carry-forward (s677):** `update-sorry.py` vs `sorry-scan.sh` count
  inconsistency triggers the floor-guard on close-sessions; a real fix reconciles
  the counters.

## Sorry status changes

- **0 sorrys closed** (correct: pool verified-dry of honest closes).
- New genuine declarations: `mutualInfo_nonneg`, `tripartiteInfo`,
  `tripartiteInfo_eq_mutualInfo`, `mmi_iff_tripartite_nonpos`.
- `correspondence_falsifier_specified_to_H1_unconditional` — genuine `direct:`
  attempt logged (honest fail); marker preserved.
- Open: **12** (unchanged); done: **679** (unchanged).

## Session audit

- Full `lake build`: **8617 jobs, clean, all linters pass.**
- `mmi_iff_tripartite_nonpos` axiom basis: `[propext, Classical.choice, Quot.sound]`
  (verified via `#print axioms`, temporary check removed).
- `assert_no_sorry` guards added for `mutualInfo_nonneg`,
  `tripartiteInfo_eq_mutualInfo`, `mmi_iff_tripartite_nonpos`.
- Session SVG + mobile twin hand-authored (`session-679.svg`,
  `session-679.mobile.svg`), both smoke-clean.

## Literature

- **P. Hayden, M. Headrick, A. Maloney, "Holographic mutual information is
  monogamous," Phys. Rev. D 87 (2013) 046003**, arXiv:1107.2940 — states monogamy
  as `I₃(A:B:C) ≤ 0` (nonpositive tripartite information) for holographic states;
  `mmi_iff_tripartite_nonpos` formalizes that this is equivalent to the
  `MonogamyMI` inequality, and the GHZ violation is the `I₃ > 0` case.
- **M. Headrick, "General properties of holographic entanglement entropy," JHEP 03
  (2014) 085**, arXiv:1312.6717 — mutual information `I(A:B) = S(A)+S(B)−S(AB) ≥ 0`
  as the subadditivity restatement (`mutualInfo_nonneg`), and `I₃` as the standard
  diagnostic.

## Reference

- File: `PhysProof/Targets/HolographicEntropyCone.lean` (new "information-theoretic
  characterization" section).
- Patterns: characterization-as-restatement (`linarith` after `unfold`);
  `union_assoc` + `ring` for the `I₃` identity.
- Pool state: 12 open = 5 undischargeable-as-typed markers + 7 fatigued
  charter-blockers; next honest work is construction — diversify to the validation
  vein or the graph-realization build.
