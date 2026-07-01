# Session 642 — 2026-06-08

> **Autonomous 24h loop, iteration 29.** Probed the next step and found genuine walls, so took the
> clean structural half: **`continuousSpectrum(gapped) ⊆ [Δ, ∞)`, PROVEN, axiom-clean** — pure set
> algebra over proven facts. The analytic half (dense range) and the self-adjointness bridge are
> real new infrastructure, honestly carried forward to fresh context, not forced in a long one.

**Act 1 — What happened**

## Goal

s641 (operator closedness) left `continuousSpectrum(gapped) = [Δ, ∞)` as the lead candidate. Goal:
probe the route — per yesterday's koan, check before assuming — and take whatever was cheap, leaving
what was a genuine wall for fresh context.

## What we proved (closed — sorry-free, axiom-clean)

- **`gappedOperator_continuousSpectrum_subset`** — `continuousSpectrum ⊆ {z | z.im = 0 ∧ Δ ≤ z.re}`.
  A continuous-spectrum point is in the spectrum (it is not surjective, hence not in the resolvent
  set) but not in the point spectrum; and `spectrum \ pointSpectrum = ({0} ∪ [Δ,∞)) \ {0} = [Δ, ∞)`.
  Pure set algebra over `gappedOperator_spectrum` (s637) and `gappedOperator_pointSpectrum` (s639).

`assert_no_sorry`-guarded; axiom-clean `[propext, Classical.choice, Quot.sound]` (`#print axioms`).
Full `lake build` green (8599 jobs). Open count unchanged.

## The walls, probed honestly

Two routes to the full `continuousSpectrum = [Δ, ∞)`, both genuine work:

- **Via `spectrum_eq_union`** needs `residualSpectrum = ∅`, which `residualSpectrum_empty_of_isSelfAdjoint`
  gives only for `UnboundedOperator.IsSelfAdjoint` — and that in-house predicate is defined via the
  in-house `adjointDomain`, a *different* construction from the `LinearPMap` adjoint I proved
  self-adjoint in s634. Bridging them re-derives the adjoint characterisation in the in-house
  framework — not a cheap graph rewrite like closedness was.
- **Directly** needs `Dense (range (M_φ − z))` — the testing argument `y ⊥ range ⟹ (φ̄−z̄)·y = 0 a.e.
  ⟹ y = 0` over the dense domain. Genuine analysis (~40 lines), the chapter's hardest remaining step.

Closedness (s641) was cheap because s634 had already done its hard work; here, neither dependency is
pre-built. This is the koan's *converse* — do not mistake a genuine wall for a deferral — so I took
the clean structural half and left the analytic half for fresh context, honestly uncovered.

**Act 2 — How it was done**

## How it was done

`continuousSpectrum` membership unpacks to `z ∉ pointSpectrum ∧ Dense ∧ ¬Surjective`. The `¬Surjective`
conjunct alone gives `z ∈ spectrum` (`¬Bijective ⟹ ∉ resolventSet`), so `z ∈ gapSet`; the
`z ∉ pointSpectrum = {0}` conjunct removes `0`; the leftover is `{im = 0 ∧ Δ ≤ re}`. The `Dense`
conjunct is *not used* — the structural half needs only the cheap two.

## What worked / what didn't

- **Worked: probing the route exposed which conjunct is cheap.** `¬Surjective` + `∉ pointSpectrum`
  are pure logic over proven theorems; `Dense` is the analytic one. The decomposition's *easy* content
  is exactly the part that ignores the `Dense` conjunct.
- **Worked: the result landed first try** — `fun hres => hnotsurj hres.1.2` for `∈ spectrum`, then a
  `gapSet` case-split against the `{0}` point spectrum.
- **Didn't (by choice): the full `=`.** Forcing the dense-range argument or the self-adjointness
  bridge in a 9-iterations-deep context would risk the honesty the project prizes; the koan I
  distilled two sessions ago — match the work to the context state — said don't.

## Proof patterns discovered (reusable)

- **The structural half of a spectral decomposition is conjunct-cheap.** `continuousSpectrum ⊆
  spectrum \ pointSpectrum` uses only `¬Surjective ⟹ ∈ spectrum` and `∉ pointSpectrum`; the `Dense`
  conjunct (the analytic content) is needed only for the reverse inclusion. Split the work along that
  seam.

## Difficulty calibration

- `gappedOperator_continuousSpectrum_subset`: rated EASY, actually EASY — `fun hres => hnotsurj
  hres.1.2` for `∈ spectrum`, then a `gapSet` case-split; no analysis touched.
- `gappedOperator_continuousSpectrum_subset` (full `=`): rated EASY, actually GENUINE —
  cheap after closedness was the illusion; the `Dense` half and the self-adjointness bridge
  are both unbuilt, only the `⊆` was cheap.
- `gappedOperator_continuousSpectrum_subset` (`∈ spectrum` step): rated MEDIUM, actually EASY —
  expected to need `resolventSet` unfolding, but `hres.1.2` (Bijective ⟹ Surjective) closes it by defeq.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VII.3 — the spectral decomposition
  `σ = σ_p ∪ σ_c ∪ σ_r`; for a multiplication operator under a non-atomic measure away from atoms the
  spectrum is continuous. This session is the structural `⊆` half of that for the gapped operator.

## Formalization insights

- A three-conjunct definition (`∉ point ∧ dense ∧ ¬surj`) often has one *analytic* conjunct and two
  *structural* ones; the structural inclusion drops out for free, and isolating which conjunct carries
  the analysis tells you exactly where the genuine work — and the right context for it — lies.

## In plain language
Picture sorting measured energies into a bin where an earlier result already established that every value sits either at one lone 'resting' point pinned at zero or somewhere in the open-ended band running from Delta upward. This session handled the spread-out (continuous) energies: since by definition they are never that single pinned-at-zero value, they must all land in the band at Delta and above. The tidy part is the bookkeeping — a value only earns the 'continuous' label if it ticks three separate boxes, yet proving it lands in the band needed just two of them (it isn't the pinned value, and the operator fails to reach every target). The hard third box, that the value fills its space densely, was deliberately left untouched, because that analytic check is only needed for the reverse claim that every value in the band is actually realized.
Analogy confidence: 80/100

## How this connects to the mass gap

The structural half confirms the continuous spectrum lives *above the gap* (in `[Δ, ∞)`), consistent
with the vacuum being the lone point-spectrum value at `0`. The full `= [Δ, ∞)` — every scattering
energy above the gap realised — is the analytic completion, the last piece of the gapped operator's
spectral portrait.

## What should happen next

- **`continuousSpectrum(gapped) = [Δ, ∞)`** — the `⊇` direction via `Dense (range (M_φ − z))` (testing
  against the dense domain), best in fresh context.
- **The `UnboundedOperator.IsSelfAdjoint` bridge** from the `LinearPMap` self-adjointness — unlocks
  `residualSpectrum = ∅` and `spectrum_real` for the concrete operators (the `spectrum_eq_union` route).
- **General complex-symbol closedness**, the momentum operator, or a `Validation/` channel tied to a
  genuine PhysProof prediction (the scaffold needs a real theoretical bound, not just a measurement).

## Open questions

- Both remaining routes to the full continuous spectrum are genuine builds; which is shorter — the
  direct dense-range testing, or the in-house self-adjointness bridge (which then gives residual = ∅
  *and* `spectrum_real` as a bundle)? The bridge may amortise better if it is reusable.

## Sorry status changes

**±0 open** — no sorries added; the theorem is born sorry-free. Open count unchanged; one new genuine
theorem added to the done set.

## Session audit

- Build: green; the module builds with **zero sorries** and zero own warnings;
  `gappedOperator_continuousSpectrum_subset` `assert_no_sorry`-guarded and axiom-clean (`#print
  axioms`). Full `lake build` 8599 jobs.
- Honesty: scope named exactly — only the structural `⊆` half; the analytic `⊇` (dense range) and the
  self-adjointness bridge are genuine walls, carried forward and explicitly **not** claimed.
- Budget: `ok · full speed`; deliberately took the low-risk structural result over forcing genuine new
  infrastructure in a long context (the s640 koan applied).
- Commit: 6782b91b7.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` (+ `gappedOperator_continuousSpectrum_subset`)

## Activity log highlights

`gappedOperator_continuousSpectrum_subset` **PROVEN** axiom-clean (6782b91b7) — `continuousSpectrum ⊆
[Δ, ∞)`, the structural half of the gapped operator's spectral decomposition (set algebra over the
proven spectrum + point-spectrum facts; the `Dense` conjunct is unused). The analytic `⊇` (dense range)
and the in-house self-adjointness bridge are genuine walls, honestly carried forward to fresh context.
Live-feed: discovery emitted. Next: the dense-range `⊇`, or the self-adjointness bridge.
