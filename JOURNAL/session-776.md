# Session 776 — The first bank risk to survive contact, and the quarry inventory

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean at entry (8,667, from the 775 close) · **Open sorrys:** 9 · **Done:** 683 · **Permanent:** 26

## Goal

Open the uniqueness leg — `spectral_uniqueBW`, the arc's last open statement —
recon-first per the twice-burned pricing record: answer the bank's
pre-registered sub-risk (does the E-side calculus support resolvent
integration?) before writing route code.

**Outcome:** the sub-risk is REAL — the first pre-registered bank risk to
survive contact in three stages. The bounded-Borel integration layer is
absent at BorelPVM grade. The recon located every port source by anchor and
decomposed the leg into five sub-bricks (R1–R5, banked); no route code was
written against a missing layer. A deliberate recon iteration, in the
s733/s742 lineage.

## What we proved

Nothing new in Lean this iteration — by design. The deliverable is the
verified answer to the drawer question, logged as the genuine decomposition
attempt it is (ladder step 3).

## What we advanced but didn't complete

- **The sub-risk verdict:** `BorelPVM.stepApprox` carries only linearity
  lemmas (congr/add/smul/neg/sub, BorelPVM.lean:911–963). No norm bound, no
  Cauchy machinery, no limit operator at general `E`. Route (ii)'s resolvent
  needs all three.
- **The port inventory, anchor-verified:** all-sets `norm_stepApprox_le`
  (SpectralMeasure.lean:403 — self-contained Pythagoras whose ingredients
  all have Borel twins), `norm_stepApprox_outer_le` (:1682),
  `norm_stepApprox_diff_le` (:1706, the s153-corrected decomposition),
  `cauchySeq_stepApprox` + `tendsto_proj_Ico_to_id` downstream, and the
  `rfl` transport `BorelPVM.stepApprox E.toBorelPVM = stepApprox E`
  (BorelPVM.lean:1193).
- **R1–R5 banked** (bank §12): norm-bound port → Cauchy limit CLM
  `integralBoundedB` → matrix elements → the left-inverse from
  `RepresentsBW` via the band-localized tie `dμ_{Tx,v} = λ·dμ_{x,v}` →
  agreement → C₀ density → polarization → `ext_of_diag_inner`.

## What worked / what didn't

- **Recon-before-build, seventh consecutive non-empty return** — and this
  one returned the OPPOSITE verdict from the last two: the drawer is
  genuinely empty this time. Knowing that before writing saved an iteration
  of route code against a missing layer.
- **The resolvent symbol clears the R2 hypothesis for free:** `(t−z)⁻¹` for
  `Im z ≠ 0` is bounded by `1/|Im z|` and uniformly continuous on ℝ —
  exactly the class the Cauchy argument needs.

## Proof patterns discovered

- **A risk term surviving contact is information too:** three stages of
  dead risk terms made "the drawer is full" the prior; the recon exists
  precisely because the prior is not a proof. Record survivals as loudly as
  the misses.

## Difficulty calibration

- The recon itself: ~40 minutes, as recon should be. R1+R2 priced for 777:
  MEDIUM (~150–300 LOC — ports transfer per the Stage-0 precedent).

## Literature

No new sources; the leg's standing references (Reed–Simon VIII.6,
Schmüdgen Thm 5.8) carry. The Stieltjes-inversion fallback (route (i))
remains named in the bank should R4's band argument wall.

## Formalization insights

- **A `rfl` transport lemma is a port certificate:** `stepApprox` at Borel
  grade agreeing definitionally with the all-sets version through
  `toBorelPVM` means the norm-bound ports cannot drift semantically — the
  objects are literally the same sums.

## In plain language

The aqueduct's final section needs a pipe nobody has cast yet — the first
item in three sections of construction that genuinely isn't in stock. But
the survey found the mold, the alloy, and a finished pipe of the same bore
in the old workshop, so casting is copying, not inventing. Tonight was the
survey; tomorrow is the casting.

Analogy confidence: 84/100

Faithful on the load-bearing point (the missing layer is real; the port
sources make it mechanical-plus). It underplays R4 — the left-inverse step
is genuine new mathematics over the repaired predicate, not a copy of
anything in stock.

## How this connects to the mass gap

Unchanged from 775, sharpened: the spectral leg's remaining distance is one
theorem, and that theorem's remaining distance is now five named bricks with
anchors. Every brick is on the road Stone's theorem and
`cpt_preserves_mass_gap` consume.

## What should happen next

1. **777: R1+R2** — port the norm-bound family, build `integralBoundedB`.
2. Then R3–R5 in order; re-price after R2 (the twice-burned rule).
3. Mischa's queue unchanged; deploys still gated on the CF credential
   (the `op signin` timeout tonight — guidance given in-session: approve
   the 1Password dialog on Legion-Cachy's display, or `secret-tool store`
   the token directly).

### Previous predictions

s775 predicted the resolvent brick MEDIUM-HARD with the E-side construction
as key risk — CONFIRMED as the real blocker (the first accurate risk term
of the arc, for the honest reason that it was the bank's own).

### Predictions for next session

- R1 (norm-bound port): EASY-MEDIUM, ~100–180 LOC, transfer-class.
- R2 (Cauchy + limit CLM): MEDIUM, the uniform-continuity modulus argument;
  key risk: the `tendsto_proj_Ico_to_id` Borel twin's dependencies.

## Open questions

- Should `integralBoundedB` land in BorelPVM.lean (the structure's home,
  wide downstream rebuild) or a new leaf file (cheap builds, per the
  SpectralUniqueness precedent)? Decide at R1 write time by blast radius.

---

## Sorry status changes

None. 9 open, 683 done. `spectral_uniqueBW` carries the s776 decomposition
attempt in its ledger.

## Session audit (23 dimensions)

- **Build:** untouched (clean at entry from the 775 close; no Lean edits).
- **Honesty:** a recon iteration labelled as one; the genuine-attempt gate
  satisfied by the decomposition log, which names its anchors.
- **Emissions:** objective strategy + recon discovery with PLG; the s775
  wedge-kill routine ran once (op daemon respawn caught at cycle entry).

## Files modified

- `META/spectral-general-case-program-2026-07-23.md` — uniqueness recon §
- `JOURNAL/session-776.md` + SVG pair · attempt ledger + state files

## Activity log highlights

- [20:4x] strategy **spectral_uniqueBW**: the quarry-walk objective
- [20:5x] discovery **spectral_uniqueBW**: the sub-risk is real; R1–R5 named
