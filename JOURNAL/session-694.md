# Session 694 — 2026-06-23 (the CHSH ceiling becomes an equality)

> The validation cluster carried one visible asymmetry. Session 692 had pushed
> the Mermin node to the exact `‖M‖ = 4`; CHSH still stood at the one-sided
> Tsirelson ceiling `‖C‖ ≤ 2√2`. The gap was not mathematics we lacked — it was
> an eigenvector we had not built. The CHSH operator's maximal eigenvalue `2√2`
> is irrational, so its eigenvector carries `√2` entries and is unpleasant to
> pin down in the kernel. The squared operator dodges the irrationality
> entirely: `C² = 4 + 4·(σY⊗σY)` has the **integer** eigenvalue `8` on the
> off-diagonal Bell state `|01⟩ + |10⟩`, and `8 ≤ ‖C²‖ ≤ ‖C‖²` closes the lower
> bound with no `√2` in any vector. Both quantum-nonlocality ceilings in the
> cluster are now exact, kernel-checked operator norms.

## Goal

Continue the validation-derivation program (DIRECTIVES.md s676) — replace asserted
theoretical bounds in the validation cluster with first-principles derivations. The
ranked top-three sorrys (`Wightman_massGap_implies_OS_massGap`, `haagKastler`,
`latticeGap`) are FATIGUED and sealed-by-design; the briefing's own narrative says
"do not swing the ranked top-three." The honest frontier is the F2 (Bell/CHSH/Mermin)
construction vein. Specific target this session: **CHSH saturation** — upgrade the
one-sided ceiling `chsh_pauli_ceiling : ‖chshOp‖ ≤ 2√2` to the exact equality
`‖chshOp‖ = 2√2`, the piece the carry-forward named four times (s691–s693) as the
clear, lower-effort follow-up that closes the CHSH/Mermin asymmetry. Strategy going
in: mirror the Mermin saturation pattern (`l2_opNorm_mulVec` at a maximal
eigenvector), but route through `C²` to keep the eigenvector rational.

**Outcome:** 1 capstone proved (`chsh_pauli_norm`) + 5 supporting theorems, all
axiom-clean; full build 8620 jobs, all linting passed; verified clean on three
independent adversarial axes (honesty / physics / cross-reference).

## What we proved

Six new theorems in `Physics/Quantum/PauliCHSH.lean`, all axiom-clean
(`[propext, Classical.choice, Quot.sound]`), full build green (8620 jobs):

- **`chsh_pauli_norm`** — `‖chshOp‖ = 2 * Real.sqrt 2`, the **exact** operator norm
  of the concrete two-qubit Pauli CHSH operator (the Tsirelson value, *attained*).
  Assembled by `le_antisymm` from the pre-existing ceiling `chsh_pauli_ceiling` and
  the new lower bound `chsh_pauli_saturation`. This is the capstone — `2√2` is now a
  kernel-derived spectral quantity (for a self-adjoint operator the operator norm is
  the spectral radius), not a hand-typed interval endpoint. ~3 lines.
- **`chsh_pauli_saturation`** — `2 * Real.sqrt 2 ≤ ‖chshOp‖`. The off-diagonal Bell
  state is a nonzero eigenvector of `C²` with eigenvalue `8`; `Matrix.l2_opNorm_mulVec`
  gives `8 ≤ ‖C²‖`, submultiplicativity `Matrix.l2_opNorm_mul` gives `‖C²‖ ≤ ‖C‖²`,
  so `8 ≤ ‖C‖²` and `√8 = 2√2 ≤ ‖C‖`. The final `8 → 2√2` step is
  `Real.sqrt_le_sqrt` + `Real.sqrt_sq` + `Real.sqrt_mul`. ~20 lines.
- **`chshSq_mulVec_chshMaxVec`** — `(chshOp * chshOp) *ᵥ chshMaxVec = (8:ℂ) • chshMaxVec`.
  Uses `pauli_chsh_sq_explicit` (`C² = 4 + 4·(σY⊗σY)`) and the eigenvector fact below;
  the `8 = 4 + 4` arises from `← add_smul; norm_num`, not a hardcoded constant. The
  one delicate step was the numeral matrix `(4:Op2) *ᵥ v`, handled via
  `(4:Op2) = (4:ℂ) • (1:Op2)` (`← Algebra.algebraMap_eq_smul_one; map_ofNat`). ~10 lines.
- **`σYσY_mulVec_chshMaxVec`** — `(σY ⊗ₖ σY) *ᵥ chshMaxVec = chshMaxVec`, i.e. the
  off-diagonal Bell state is the `+1` eigenvector of `σY⊗σY`. Proved by `fin_cases`
  over all four index pairs; the surviving terms `(±i)(∓i)·1 = 1` close by `simp`. ~6 lines.
- **`chshMaxVec`** / **`chshMaxVec_ne_zero`** — the maximal-eigenvector witness
  `|Ψ⁺⟩ = |01⟩ + |10⟩`, defined as `fun p => if p.1 = p.2 then 0 else 1` (integer
  entries), plus its non-triviality (load-bearing: `hvpos : 0 < ‖v‖` divides out the
  norm in the saturation bound).

## What we advanced but didn't complete

Nothing was left partial this session — the target closed. The named multi-session
bricks remain genuinely multi-session and untouched (correctly, per the s692
re-pricing): the **general bounded-operator Ehrenfest brick** (toward
MT-from-Robertson; needs general Ehrenfest + a fidelity ODE) and the **Casimir
ζ-seed** `riemannZeta (-3) = -1/120` → mode-sum. The 12 open sorrys are unchanged
(all sealed-by-design or charter build-queue); this was new-theorem construction in
the validation vein, not a sorry close, so the headline `open 12` does not move — the
"done-count measures debt repaid, not value created" tension (heartbeats 391–392)
applies exactly here.

## What worked / what didn't

- **The `C²` route was the whole game.** A direct maximal eigenvector of `C` would
  carry `√2`-valued (irrational) entries, forcing `Complex.ofReal (Real.sqrt 2)`
  arithmetic into a `mulVec` computation — ugly and fragile. Squaring first turns the
  problem integer: `C² = 4 + 4·(σY⊗σY)`, eigenvalue `8`, eigenvector with entries in
  `{0,1}`. The cost is one extra inequality (submultiplicativity `‖C²‖ ≤ ‖C‖²`), which
  Mathlib already provides in the L2 scope as `Matrix.l2_opNorm_mul`. Net: every vector
  in the proof has integer entries.
- **`Matrix.l2_opNorm_mul` beat the generic `norm_mul_le`.** The L2-operator-norm file
  (`Mathlib/Analysis/CStarAlgebra/Matrix.lean`) ships a dedicated submultiplicativity
  lemma for exactly this norm instance; reaching for the generic normed-ring lemma was
  unnecessary once the scoped lemma was found.
- **The Mermin template transferred almost verbatim.** `four_le_norm_merminOp`'s
  `l2_opNorm_mulVec (WithLp.toLp 2 v)` + `simp [..., PiLp.coe_symm_continuousLinearEquiv]`
  + `le_of_mul_le_mul_right key hvpos` pattern carried over with only the operator
  (`chshOp*chshOp` vs `merminOp`) and eigenvalue (`8` vs `4`) changed.
- **The numeral matrix `(4:Op2)` was the only real snag.** `(4:Op2) *ᵥ v` does not
  reduce to `4 • v` by any single obvious lemma; the clean conversion is
  `(4:Op2) = (4:ℂ) • (1:Op2)` via `← Algebra.algebraMap_eq_smul_one` (turning `c•1` into
  `algebraMap c`) then `map_ofNat` (`algebraMap` preserves the numeral). Worth recording
  for the next concrete-matrix eigen-computation.
- **Recon-before-drafting paid off.** Grepping the exact Mathlib lemma names
  (`l2_opNorm_mulVec`, `l2_opNorm_mul`, `smul_mulVec`, `mulVec_mulVec`, `sqrt_*`) and
  reading the Mermin template *first* meant the proof compiled on the first build (modulo
  two cosmetic warnings); no failed-tactic iteration.

## Proof patterns discovered

- **Square-to-rationalize: when a self-adjoint operator's maximal eigenvalue is
  irrational, prove the norm lower bound through `A²` (rational eigenvalue) and recover
  `‖A‖` via `k ≤ ‖A²‖ ≤ ‖A‖²`.** Saturation lower bounds usually mirror the eigenvalue
  directly (`‖A v‖ ≤ ‖A‖‖v‖`); when the eigenvector would be irrational, one extra
  submultiplicativity step buys an all-integer computation. The CHSH `2√2` (irrational)
  became the `C²` eigenvalue `8` (integer) on the Bell state `|01⟩+|10⟩`.
- **The norm-attaining state of `C` is a Bell state.** The `+1` eigenvector of `σY⊗σY`
  — equivalently the `+8` eigenvector of `C²` — is exactly `|Ψ⁺⟩ = |01⟩+|10⟩`, one of the
  four Bell states the same file's superdense-coding lemmas use. The saturation witness
  was structurally already in the neighborhood; the connection generalizes the GHZ-state
  role Mermin played for `‖M‖=4`.
- **Numeral-matrix `mulVec`: `(n:Matrix) *ᵥ v = n • v` via `algebraMap`.** Convert the
  ring numeral to a scalar action with `← Algebra.algebraMap_eq_smul_one` + `map_ofNat`,
  then `Matrix.smul_mulVec` + `Matrix.one_mulVec`. Reusable whenever a constant term
  appears in a concrete-matrix eigen-equation (the `4` in `C² = 4 + 4·(σY⊗σY)`).
- **Two-tool node completion, again.** As in s692→s693 (Mermin quantum `=4` by analysis,
  classical `≤2` by combinatorics), "complete a node" means *land each bound with the
  machinery it needs* — here the ceiling is C*-algebraic (the abstract Tsirelson norm
  bound) and the saturation is spectral (the `C²` eigenvector), two halves combined only
  by `le_antisymm`.

## Difficulty calibration

- `chsh_pauli_norm`: rated lower-effort follow-up (carry-forward s691–s693), actually
  lower-effort — the Mermin template + the `C²` insight made it a one-session land, first
  build green. The carry-forward's repeated framing as "clear, separate, lower-effort
  than a new brick" was accurate.
- `σYσY_mulVec_chshMaxVec`: rated routine `fin_cases`, actually routine — the `+1` (not
  `−1`) eigenvalue depends on choosing the *symmetric* combination `|01⟩+|10⟩`; the
  antisymmetric singlet `|01⟩−|10⟩` would give `−1`. Picking the wrong sign would have
  silently broken the eigenvalue; the adversarial physics critic re-derived this by hand.
- `chshSq_mulVec_chshMaxVec`: rated routine, actually mildly fiddly — the `(4:Op2)`
  numeral-matrix `mulVec` was the one step with no single obvious lemma; cost ~3 candidate
  lemma lookups, not a strategy change.

## Verification (this session)

Beyond the kernel (axiom-clean) + `assert_no_sorry` guards, ran a 3-agent adversarial
workflow against the landed proof — **all three returned `clean`**:
- **Honesty critic** — confirmed no vacuity (`chshOp` is the genuine CHSH operator, `‖·‖`
  is the L2 operator norm, `Op2` nontrivial), no circularity (`chsh_pauli_saturation`
  contains zero reference to `chsh_pauli_ceiling`; grep-confirmed), no conditional-form.
- **Physics critic** — re-derived the whole chain numerically (numpy): `‖C‖ = 2.8284271… =
  2√2`, `C² = 4I + 4(σY⊗σY)` exactly, `C²v = [0,8,8,0] = 8v`, and confirmed the symmetric
  combination gives `+1`. No sign error, no overclaim.
- **Cross-reference critic** — every named cross-reference resolves: `MerminGHZ.norm_merminOp_eq_four`
  (`‖M‖=4`), `MerminGHZ.four_le_norm_merminOp`, `pauli_chsh_sq_explicit`, the Mathlib
  lemmas, and the `[0, 2√2]` validation interval in `Validation/ParticlePhysics/BellTest.lean`.

## Formalization insights

- **The L2-operator-norm scope ships its own algebra of lemmas.** `Matrix.l2_opNorm_mul`,
  `Matrix.l2_opNorm_mulVec`, and the C*-identity `l2_opNorm_conjTranspose_mul_self` all
  live in `Mathlib/Analysis/CStarAlgebra/Matrix.lean` and fire only under
  `open scoped Matrix.Norms.L2Operator`. Reaching for generic normed-ring lemmas
  (`norm_mul_le`) works but the scoped ones are sharper and match the intended norm
  instance exactly — the comment in Mathlib even warns that "with only a type ascription
  on the LHS, Lean picks the wrong norm."
- **`fin_cases` on a `Fin 2 × Fin 2` product index** is cleanest via `obtain ⟨i,j⟩ := p;
  fin_cases i <;> fin_cases j` rather than `fin_cases p` directly — the four resulting
  goals each carry concrete indices the matrix-literal simp set (`Matrix.cons_val`,
  `dotProduct`, `Fintype.sum_prod_type`, `Fin.sum_univ_two`) reduces without help.
- **Eigenvalue → numeral on the RHS:** ending an eigen-equation proof with
  `← add_smul; norm_num` (turning `4•v + 4•v` into `(4+4)•v` then `8•v`) keeps the `8`
  *derived* from `4 + 4`, not asserted — a small honesty nicety the honesty critic flagged
  as load-bearing for non-vacuity.

## In plain language

To find the loudest a bell can ring, you don't guess the pitch — you tap it at the exact
spot where it rings purest, and measure. The CHSH operator is such a "bell": we already
knew it couldn't ring louder than `2√2` (the Tsirelson ceiling). This session found the
spot that rings *exactly* `2√2` — and that spot turned out to be a famous quantum state
(a Bell pair) we already had lying around in the same file. The trick that made it tidy:
the natural pitch `2√2` is an awkward irrational number, but its *square*, `8`, is a clean
whole number, so we measured the squared bell instead and took the square root at the end.

Analogy confidence: 80/100 — the "tap where it rings purest" metaphor faithfully captures
norm-attainment by an eigenvector, and "squared bell" captures the `C²` route; it slightly
understates that the upper bound and lower bound are proved by genuinely different machinery,
which the metaphor blurs into one "measurement."

## How this connects to the mass gap

Indirectly, and honestly so. This is **It-from-Bit / quantum-foundations** pillar work, not
the Yang-Mills critical path — CHSH saturation does not touch the constructive-QFT stack.
Its load-bearing role is the **validation-as-proof bridge** (`docs/VALIDATION-AS-PROOF.md`):
every asserted interval endpoint in `Validation/` that becomes a kernel theorem tightens the
link from the formal apex to the measured world. `[0, 2√2]` is the quantum-allowed CHSH
window the loophole-free Bell experiments are checked against; with `chsh_pauli_norm` that
endpoint is now a *derived* operator norm rather than a hand-typed literal. The same
methodology — turn an empirical bound into a theorem — is what the mass-gap programme will
ultimately need for its own predictions.

## What should happen next

- **Pick one multi-session brick and commit to it as a build** (s692–s694 carry-forward):
  the general bounded-operator **Ehrenfest** brick (toward MT-from-Robertson, needs general
  Ehrenfest + a fidelity ODE) or the **Casimir ζ-seed** `riemannZeta (-3) = -1/120` → mode-sum.
  Both were re-priced honest-multi-session at s692; do *not* one-shot them.
- **Optional F2 polish:** strengthen `mermin_lhv_le_two` / the CHSH side to the full *averaged*
  inequality with a measure-theoretic LHV model (mirroring `BellTheorem.chsh_inequality`), and
  the bounded-outcome `|·| ≤ 1` Mermin pointwise bound. Lower priority than the bricks.
- The F2 ceiling cluster is now genuinely complete on both nodes (CHSH `=2√2`, Mermin `=4` and
  `≤2`); the single-session validation-derivation harvest at this level is exhausted.

## Sorry status changes

- Open sorrys: **12 → 12** (unchanged). This was new-theorem construction in the validation
  vein, not a sorry close, so the headline does not move (the "done-count measures debt
  repaid, not value created" tension, heartbeats 391–392).
- New genuine theorems: **+6** in `PauliCHSH.lean` (`chshMaxVec`, `chshMaxVec_ne_zero`,
  `σYσY_mulVec_chshMaxVec`, `chshSq_mulVec_chshMaxVec`, `chsh_pauli_saturation`,
  `chsh_pauli_norm`), picked up on the next `.sorry-db` scan.
- Permanent admissions: unchanged at 11.

## Session audit

- Build: **clean** — full `lake build` 8620 jobs, "All linting checks passed!"; target file
  axiom-clean (`[propext, Classical.choice, Quot.sound]`).
- Verification: 3-agent adversarial workflow (honesty / physics / cross-reference) — **all
  clean**, only cosmetic nits on pre-existing code.
- `assert_no_sorry` guards added for all 4 new theorem-level declarations.
- Docs: read AUTONOMY / DIRECTIVES / the mandatory always-load set at session start.
- Emissions: strategy + connection (with PLG) + auto stats/briefing SVG; session-end SVG below.

## Literature / reference

- **B. S. Cirel'son (Tsirelson), "Quantum generalizations of Bell's inequality,"
  Lett. Math. Phys. 4 (1980) 93–100.** The original `2√2` bound: the supremum of the
  CHSH operator norm over all ±1-dichotomic quantum observables. `chsh_pauli_norm` is the
  *attainment* of this bound on a concrete two-qubit system.
- **L. J. Landau, "On the violation of Bell's inequality in quantum theory,"
  Phys. Lett. A 120 (1987) 54–56.** The sum-of-squares identity `C² = 4 − [A₀,A₁]·[B₀,B₁]`
  underlying `pauli_chsh_sq` / `pauli_chsh_sq_explicit`.
- **Clauser, Horne, Shimony, Holt, Phys. Rev. Lett. 23 (1969) 880.** The CHSH inequality
  the bound caps; `[0, 2√2]` is the quantum-allowed interval the Bell validation nodes are
  checked against.
- Background: [Tsirelson's bound — Wikipedia](https://en.wikipedia.org/wiki/Tsirelson's_bound)
  (max quantum CHSH violation `2√2`, Grothendieck-inequality connection);
  [Spin operator, Bell nonlocality and Tsirelson bound — Nature Comms. Phys. (2023)](https://www.nature.com/articles/s42005-023-01229-6).
