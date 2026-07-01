# Session 682 — 2026-06-20

> _The sharpest form of Bell's theorem is not an inequality but an equation, and
> this session proved it on matrices. For three qubits the Mermin observables XYY,
> YXY, YYX commute and are jointly measurable, each ±1; a local-hidden-variable
> theory would force their product to equal +XXX. Quantum mechanics says
> `(XYY)(YXY)(YYX) = −XXX` — the opposite sign — and the whole contradiction comes
> down to one Pauli fact: `σyσxσy = −σx` on the middle qubit. The GHZ
> all-versus-nothing theorem, deterministic and concrete._

Regime: PROOF · active pillar **riemann** · iteration 6 of the autonomous loop.
**Dead-pool continuation (quantum-info vein).** Ranker top-2 again FATIGUED
(`haagKastler`, `Wightman→OS`) — not re-swung. Extends the in-house nonlocality
chain from two parties (CHSH/Tsirelson, s680–681) to genuine three-party
entanglement.

## Goal

1. **Prove the GHZ all-versus-nothing identity** `(XYY)(YXY)(YYX) = −XXX` for the
   three-qubit Mermin observables built from Pauli Kronecker products.
2. **Clear the gate** with a genuine attempt on a SheafOfSorries marker (`H0`).

## What we proved

Build-verified in the full `lake build` (**8619 jobs**, 0 errors, all linters
pass); **0 new sorrys, 0 new axioms** — `#print axioms mermin_all_versus_nothing`
= `[propext, Classical.choice, Quot.sound]`.

### Mermin/GHZ all-versus-nothing (`MerminGHZ.lean`, new)

- `XYY, YXY, YYX, XXX` — the four three-qubit Mermin observables as 3-fold Pauli
  Kronecker products on `Matrix ((Fin 2 × Fin 2) × Fin 2) … ℂ` (8×8).
- `XYY_sq` — each is a dichotomic (±1) observable (`XYY² = 1`), via two
  `mul_kronecker_mul` + the Pauli involutions.
- `qXYY`, `qYXY`, `qYYX` — the per-qubit products feeding the identity, notably
  `qYXY : σyσxσy = (−1)•σx` (the sign-flipping middle qubit).
- **`mermin_all_versus_nothing`** — `(XYY)(YXY)(YYX) = −XXX`. The product of the
  three jointly-measurable correlation operators equals *minus* the fourth; local
  realism would force `+XXX`. The deterministic core of the GHZ theorem.

### Pauli support (`Pauli.lean`)

- `σZ_mul_σY` (`σzσy = −iσx`) — the reversed y/z product, needed for the algebraic
  `qYXY`.

### Never-give-up gate

`H0_global_sections_unconditional`: `constructor` → opaque axiom-schema →
`unsolved goals`. Logged as `direct:` (honest fail; the dead-pool gate pattern).

## What we advanced

The in-house nonlocality chain is now three links: **Pauli algebra → CHSH /
Tsirelson (2-party) → Mermin / GHZ (3-party)**, all on concrete matrices,
axiom-clean. The GHZ state that breaks monogamy of mutual information in the
holographic entropy cone (s677's `mmi_independent_of_sa_ssa` witness) is the same
state whose all-versus-nothing contradiction is proved here — the two threads of
this session's run meet at GHZ.

## What worked

- **3-fold Kronecker reduces by `simp only [← Matrix.mul_kronecker_mul]`.** A
  product of 3-fold Kronecker operators collapses, qubit by qubit, to the tensor of
  the three single-qubit products — one simp call surfaces all of them.
- **The whole contradiction is one Pauli fact.** Once `qYXY : σyσxσy = (−1)•σx` is
  in hand, the `−1` propagates through `kronecker_smul` + `smul_kronecker` to give
  `−XXX`. The sign is the entire physics.

## Proof patterns discovered

1. **Entrywise `<;> ring_nf <;> simp` over-applies — derive algebraically when the
   result has a scalar.** `qYXY`'s entrywise proof left `ring_nf`/`simp`
   "never executed" on the zero-entries (which `simp` closes first). Deriving it
   from `σY_mul_σX` + `σZ_mul_σY` + `smul_smul` + `neg_mul_neg` + `Complex.I_mul_I`
   is uniform (no dead branches) and cleaner.
2. **Sign-carrying tensor identities: keep the scalar explicit (`(−1)•·`)** so
   `kronecker_smul`/`smul_kronecker` can factor it through the tensor structure to
   the front, then `neg_one_smul` to a negation.

## Difficulty calibration

- `mermin_all_versus_nothing`: rated unknown, actually MEDIUM — the 3-fold Kronecker
  reduction is one simp, but tracking the `−1` through the tensor needed the
  scalar-explicit `qYXY` and the `kronecker_smul`/`smul_kronecker` factoring.
- `qYXY`: rated trivial, actually EASY-with-a-gotcha — entrywise hit the
  unused-tactic linter (zero-entries simp-close early); the algebraic derivation is
  the clean form.
- `H0_global_sections_unconditional`: rated medium, actually undischargeable —
  opaque axiom-schema, the impact-blind-ranker pattern.

## Formalization insights

- `simp only [← Matrix.mul_kronecker_mul]` is the workhorse for multi-qubit
  operator algebra: it reduces any product of Kronecker operators to per-factor
  products, after which single-qubit Pauli lemmas finish.
- When an entrywise `ext; fin_cases; simp <;> ring_nf <;> simp` triggers the
  unused-tactic linter, it means `simp` already closed some cases — prefer an
  algebraic derivation, or accept that the entrywise route is non-uniform.

## In plain language
Picture three coins laid in a row, each of which you can read in one of two ways. A common-sense bookkeeping — where every coin's answer is fixed in advance — insists that three particular combined readings must come out exactly equal to a fourth reading. But the real algebra of how the middle coin's two readings sandwich together flips its sign, so the genuine product lands on the exact negative of what the bookkeeping demanded. That one minus sign is the entire disagreement between 'the answers were settled beforehand' and quantum mechanics.
Analogy confidence: 80/100

## How this connects to the mass gap

The GHZ all-versus-nothing identity is the most extreme statement of
information-from-structure in the project: a single algebraic equation
(`σyσxσy = −σx`, tensored) forces a deterministic disagreement between classical
and quantum descriptions. It is Wheeler's "it from bit" in its sharpest form —
the bit (the sign) *is* the physics — and the concrete matrix proof makes it
empirically anchorable (Pan et al. measured M = 2.83 against the local bound 2).

## What should happen next

- **The Mermin operator value** `M = XYY + YXY + YYX − XXX` on the GHZ state
  (`M|GHZ⟩ = 4|GHZ⟩`) — needs the GHZ state *vector* (8-dim) and the eigenvalue
  computation; the operator pieces are now in place.
- **The remaining involutions** (`YXY_sq`, `YYX_sq`, `XXX_sq`) and pairwise
  commuting — mechanical, if a consumer needs the full joint-measurability.
- **The C*-matrix-norm ceiling** for both CHSH (`‖C‖ ≤ 2√2`) and Mermin
  (`‖M‖ ≤ 4`) — still the multi-session piece (scoped C*-matrix-norm).

## Sorry status changes

- **0 sorrys closed** (pool dead — top 2 fatigued, markers undischargeable).
- New genuine declarations: `Pauli.σZ_mul_σY`;
  `MerminGHZ.{XYY, YXY, YYX, XXX, qXYY, qYXY, qYYX, XYY_sq,
  mermin_all_versus_nothing}`.
- `H0_global_sections_unconditional` — genuine `direct:` attempt logged (s682,
  honest fail); marker preserved.
- Open: **12** (unchanged); done: **679** (+ new non-sorry declarations).

## Session audit

- Full `lake build`: **8619 jobs, clean, all linters pass.**
- `mermin_all_versus_nothing` axiom basis: `[propext, Classical.choice, Quot.sound]`
  (verified via `#print axioms`, temporary check removed).
- `assert_no_sorry` guards in `MerminGHZ.lean`; new file registered in
  `PhysProof.lean`.
- Session SVG + mobile twin hand-authored, both smoke-clean.
- No new heartbeat (392 written ~1h ago).

## Literature

- **N. D. Mermin, "Extreme quantum entanglement in a superposition of
  macroscopically distinct states," Phys. Rev. Lett. 65 (1990) 1838** — the Mermin
  operator and the n-party generalization of the GHZ argument; this file proves the
  3-party all-versus-nothing operator identity.
- **D. M. Greenberger, M. A. Horne, A. Zeilinger (1989)** — the original GHZ
  "going beyond Bell's theorem" deterministic contradiction.
- **J.-W. Pan et al., Nature 403 (2000) 515** — experimental three-photon GHZ test,
  M = 2.83 ± 0.09 vs the local-realistic bound 2 (the empirical anchor in
  `MerminGHZTest.lean`).

## Reference

- Files: `PhysProof/Physics/Quantum/MerminGHZ.lean` (new),
  `PhysProof/Physics/Quantum/Pauli.lean` (`σZ_mul_σY`),
  `PhysProof.lean` (registration).
- Patterns: `simp only [← mul_kronecker_mul]` for multi-qubit reduction;
  scalar-explicit sign tracking through Kronecker.
- Pool state: 12 open = 5 undischargeable markers + 7 fatigued charter-blockers;
  next honest work = the Mermin value on GHZ, or the C*-matrix-norm ceilings.
