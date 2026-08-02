# Session 780 — The keystone test-fits: R3+R4 land, and the last new step is behind us

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean (8,668 full) · **Open sorrys:** 9 · **Done:** 683 · **Permanent:** 26

## Goal

R3 (matrix elements) + R4 (the resolvent left-inverse) in one shift, with
the vocabulary fixed by the six-for-six rule: R4's first line was written
first, and it demanded sampled complex-measure sums as the common currency.

**Outcome:** both landed including the stretch — 1,061 LOC, zero walls,
zero sorries, pure kernel set on all 20 new declarations. The last
genuinely new mathematical step between here and `spectral_uniqueBW` is
proved. One brick (R5, agreement) remains.

## What we proved

**R3, in `BoundedBorelIntegration.lean`** (namespace `BorelPVM`):
`pvmSumB` (the sampled complex-measure sums), `inner_stepApprox_eq_pvmSumB`,
`inner_integralBoundedB_eq_lim` (matrix elements of the bounded Borel
integral as pvmSumB limits), `offDiagComplexMeasureB_proj_right` +
`scalarPVMMeasureB_proj` (restriction laws), the R3′ band plumbing
(`stepApprox_one_apply`, **`stepApprox_mul_apply`** — level-n
multiplicativity — and the orthogonal-split law
`offDiagIntegralB_id_proj_self`).

**R4, in `SpectralUniqueness.lean`** (new §, strictly between
`spectral_existsBW` and the untouched uniqueness sorry):
- `resolventSymbol_norm_le` / `resolventSymbol_uniformContinuous` — the
  symbol `(t−z)⁻¹` is bounded by `1/|Im z|` and uniformly continuous
  (ε-δ with `δ = ε·Im²z`, no NNReal plumbing).
- `proj_band_mem_domain` — bounded bands map `H` into `D(T)` (clause (1)
  through the measure identity `μ_{E(S)w} = μ_w|_S`).
- Both band-tie orientations, including the one R4c consumes:
  `⟪Tx, E(S)x⟫ = ∫_S t dμ_x` — **exact, no oscillation term**.
- **`resolvent_left_inverse_of_representsBW`** — R4c, the keystone: for
  any PVM representing `T` at the sign-reading grade,
  `(∫ (t−z)⁻¹ dE)(Tx − z·x) = x` on all of `D(T)`.
- **Bonus (proof-forced): `tendsto_stepApprox_id_of_representsBW`** — the
  strong sampled-identity tie `S_n(id)x → Tx` for an ARBITRARY
  BW-representing PVM. Not in the spec; fell out of the diagonal route;
  independently valuable and pre-positioned for R5.

## What we advanced but didn't complete

**R5 — the single remaining brick**: agreement between two representing
PVMs → C₀ density → measure equality → polarization →
`ext_of_diag_inner`. Two routes now exist: the classical resolvent-algebra
leg (R4c at both witnesses + the `resolventAtI` surjectivity machinery in
PVMBridge), and a candidate shortcut from the bonus tie (both PVMs give
the sampled-identity operators the same limit; with level-n
multiplicativity this may collapse the algebra leg). Recon decides,
statement-first, next iteration.

## What worked / what didn't

- **The consumer-decides-the-vocabulary rule paid immediately:** pvmSumB,
  chosen by reading R4's first line, made R3b and the R4c assembly speak
  the same language — no cross-shift vocabulary mismatch.
- **The declared deviation was the session's best mathematics.** The
  designed per-cell pairing route kept forcing the four-polarization
  object at general states, where cross-terms live. The agent's diagonal
  route dissolves them: the orthogonal-split law makes all four
  polarization measures of `(x, E(S)x)` weighted restrictions of `μ_x`,
  so the band tie is exact. A specification that names each route's
  PURPOSE licenses exactly this class of safe disobedience — third shift
  running.
- **Instance-path defeq fights are the new tax:** an invisible `SMul ℝ ℂ`
  mismatch after `integral_smul_measure` (closed by a documented
  `with_unfolding_all rfl`), `abel` stranding `1+1=2` on ℂ-coefficient
  identities (→ `module`), and the RCLike-vs-Complex coercion again.
  All mechanical; all now in the pattern bank.

## Proof patterns discovered

- **Polarize at self-shifted states, not general pairs:** identities
  about `⟪x, A(E(S)x)⟫` reduce to weighted restrictions of the DIAGONAL
  measure via the orthogonal split `x = E(S)x + E(Sᶜ)x` — the
  four-polarization cross-terms never appear. When a sesquilinear tie
  fights at general `(x, y)`, try `(x, E(S)x)` first.
- **`module` closes what `abel` strands** on ℂ-scalar state identities.
- **Level-n multiplicativity is free and load-bearing:**
  `S_n(f)∘S_n(g) = S_n(fg)` at fixed resolution needs only `proj_inter`
  on identical grids — no limits — and it is the algebraic heart of both
  R4c's finish and R5's candidate shortcut.

## Difficulty calibration

- R3+R4: predicted 400–700 LOC with R4c-assembly risk; actual 1,061 with
  zero walls — the naming again (the R3′ plumbing section), and the risk
  dissolved by a better route rather than being fought through. Third
  consecutive shift where the priced risk was not the binding constraint.

## Literature

Reed & Simon Vol. I, Thm VIII.6 (the left-inverse is its uniqueness
engine); Schmüdgen §5.2 (the band-localization discipline). The diagonal
route's orthogonal-split trick is folklore-standard but we could not name
a textbook stating it at this granularity — the module docstring says so.

## Formalization insights

- **`with_unfolding_all rfl` is the honest escape for instance-path defeq**
  — documented in-line where used, better than a silent `simp` that
  happens to renormalize the instance.
- **A binder can inherit a type from an interior ascription**
  (`fun n => … (n : ℝ) …` typing `n : ℝ`): annotate `fun n : ℕ`
  everywhere a cast appears inside.

## In plain language

The two couplings are machined and the keystone has been test-fitted: for
any measurement catalog passing the sign-reading checklist, running the
machine through the standard damping filter and back returns every state
untouched — the filter is a true inverse, on the whole domain. The
machinist also found a jig in which the trickiest cut needs no measuring:
clamp the state to its own band and the four-way symmetry that made every
previous cut wobble simply vanishes. One stone remains in the arch: showing
two catalogs that both pass the checklist must be the same catalog — and
the jig left a spare part on the bench that may make that stone lighter
than drawn.

Analogy confidence: 84/100

Couplings/keystone/filter map onto R3/R4c/resolvent faithfully; "the
four-way symmetry vanishes" is the polarization cross-term dissolution,
which is the real content of the deviation. The picture underplays that
the "spare part" (the strong tie) is a theorem about ALL catalogs, which
is precisely why it might carry R5.

## How this connects to the mass gap

The left-inverse is the engine of spectral uniqueness; uniqueness is the
last statement of Stage 4; Stage 5 is packaging. The distance from the
constructed spectral calculus to `spectral_theoremB : ∃! E, RepresentsBW`
is now exactly one agreement argument — and that theorem is what the
Stone road consumes toward `cpt_preserves_mass_gap`.

## What should happen next

1. **781: R5 recon, statement-first** — write the agreement statement,
   check the shortcut (strong tie + multiplicativity) against the
   classical leg (resolvent algebra + `resolventAtI` surjectivity), then
   dispatch. If R5 lands, `spectral_uniqueBW` closes in the same or next
   iteration and Stage 4 is DONE.
2. Then Stage 5: `spectral_theoremB` (∃! packaging) + the deprecation
   proposal per the bank's endgame.
3. **Mischa:** keyring one-liner; the three lifecycle proposals; the
   decision cluster; and soon a Stage-4-complete review moment.

### Previous predictions

s779 predicted R3 EASY-MEDIUM 80–200 LOC and flagged the statement-form
question — the recon rule resolved it exactly as designed (complex-measure
form won). R4 was unpriced for this shift; it landed anyway.

### Predictions for next session

- R5: MEDIUM if the shortcut holds (~150–300 LOC), MEDIUM-HARD via the
  classical leg (~300–500 LOC — the surjectivity plumbing is the unknown;
  `resolventAtI_left_inverse` exists but its surjectivity half needs
  relocating by name). Key risk: neither — per this arc, the binding
  constraint will be a naming layer nobody priced.

## Open questions

- Does `(T−z)` surjectivity for general `Im z ≠ 0` exist in-repo, or only
  at `z = ±i` (`resolventAtI`)? R5's classical leg needs ONE separating
  family; `z = ±i` alone suffices IF the *-algebra argument runs on two
  points (products via multiplicativity generate). Recon answers.

---

## Sorry status changes

None. 9 open, 683 done. `spectral_uniqueBW` — now ONE brick away — carries
the R3+R4 landing in its ledger.

## Session audit (23 dimensions)

- **Build:** full 8,668 green after two-file copy integration; the
  untouched uniqueness sorry is the tree's only open token in these files.
- **Honesty:** the route deviation is declared in the ledger, bank, and
  docstrings; the bonus theorem credited to the proof's own forcing; the
  `with_unfolding_all` escape documented in-line.
- **Parallelism:** third worktree shift, same discipline; six worktree
  commits preserved in the report.
- **Emissions:** strategy + proved with PLG; heartbeat 502 at this close.

## Files modified

- `BoundedBorelIntegration.lean` — §R3+R3′ (+426)
- `SpectralUniqueness.lean` — §R4 (+635, one new import)
- `META/spectral-general-case-program-2026-07-23.md` — R3+R4 actuals + R5 routes
- journal + SVG pair · state files

## Activity log highlights

- [02:0x] strategy **spectral_uniqueBW**: R3+R4 dispatch, keystone-thread rule
- [03:1x] proved **resolvent_left_inverse**: the last new step, pure kernel
