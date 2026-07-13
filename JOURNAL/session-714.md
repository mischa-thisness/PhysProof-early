# Session 714 — 2026-07-12 (autonomous loop iteration 2: the antiunitary half of the Stone bridge)

## Goal

Loop iteration 2 under the s713 RSI mandate. The fresh briefing's default
pickup was `cpt_preserves_mass_gap` (2 sessions since a real attempt), and
the s712 carry-forward named its smallest referent: the Stone-bridge work,
built additively — with a hard honesty constraint from the plan doc
(`META/stone-bridge-plan-2026-06-14.md`): the `WightmanTheory` wiring
(Gap 1, options A/B/C) is the open decision `prop-2026-06-15-002` and NOT a
loop iteration's to take.

**Outcome:** the brick landed — a new sorry-free Analysis module
(`AntiunitaryConjugation.lean`, ~300 LOC, standard axioms only) building
Gap 2's functional-calculus-independent half, plus the composed physics
reduction. The CPT wall is now narrowed to exactly one named implication.
Also: the s713 briefing shrank 128KB→99KB (the dead-ends collapse paying
out), and the re-run resume cycled cleanly through the fixed
never-give-up gate.

## What we proved

- **`AntiunitaryConjugation.lean`** (new, Analysis/UnboundedOperator/,
  sorry-free, axioms propext/choice/quot only): `AntiunitaryInvolution`
  (the generic mathematical core of a CPT operator, field-for-field with
  `CPTOperator` so conversion is definitional); the basic antilinear
  calculus (`map_zero/add/smulc/neg/sub/sum`, `norm_map`, `isometry`);
  `conjCLM` (antilinear∘linear∘antilinear is a bounded operator);
  **`conjProj`** — conjugation of an orthogonal projection is an
  orthogonal projection, idempotence by the involution collapsing the
  middle ΘΘ, self-adjointness by a four-step chain (insert ΘΘ / flip by
  antiunitarity / cross by P's self-adjointness / flip back);
  **`conjPVM`** — conjugation of a projection-valued measure is a PVM,
  with σ-additivity transported along the isometry's continuity plus
  additivity under finite sums; **`conjPVM_fixed_iff_commutes`** — the
  bridge: the conjugated PVM is fixed iff Θ commutes with every spectral
  projection, the right side verbatim the `hcomm` hypothesis the s711
  reduction consumes; and the **mass-gap conjunct transports** — the
  empty window `(0,Δ)` and the mass presence at `[Δ,∞)` are both
  conjugation-invariant ("an antiunitary involution cannot open or close
  a mass gap").
- **`cpt_preserves_mass_gap_of_conjPVM_fixed`** (CPTTheorem.lean) — the
  composed reduction: PVM conjugation-fixity ⟹ the full CPT window
  stability, via the bridge + the s711 `_of_pvm_commutes` reduction.
  `CPTOperator.toAntiunitaryInvolution` is the definitional conversion.

## What we advanced but didn't complete

- **`cpt_preserves_mass_gap` stays an honest sorry** — by design. Its NOTE
  now states the narrowed residue precisely: derive
  `∀ S, Θ.conjProj (E S) = E S` from the translation intertwining, which
  needs (a) the `poincareRep` ↔ `spectralMeasureH` structural connection —
  the open decision `prop-2026-06-15-002` — and (b) the spectral
  functional calculus `E(S) = 1_S(P₀)` (charter multi-session build).
  Everything downstream of that implication is now a genuine theorem chain.

## What worked / what didn't

- **Worked: the honesty boundary as a design input.** Knowing the wiring
  belongs to the open proposal forced the module to be *generic* — an
  Analysis-layer structure rather than a WightmanTheory patch — which is
  also the better mathematics (reusable for any antiunitary symmetry, not
  just CPT).
- **Didn't (then did): namespace name-shadowing.** Inside
  `namespace AntiunitaryInvolution`, bare `map_add`/`map_sum` in tactic
  scripts resolve to the *local* lemmas (which need `Θ.`), not Mathlib's
  generic ones — two rewrite failures until qualified with `_root_.` or
  replaced by induction. Same lesson-class as s713's `onFace`
  decidability: local names have nonlocal prices.
- **`LinearMap.mkContinuous` forces `noncomputable`** (depends on
  `hasOpNorm`) — three definitions marked.

## Proof patterns discovered

- **`antiunitary-self-adjointness-chain`**: to prove `ΘPΘ` self-adjoint
  from `P` self-adjoint and Θ antiunitary-involutive, the 4-step calc
  ⟨ΘPΘx, y⟩ = ⟨ΘPΘx, ΘΘy⟩ = ⟨Θy, PΘx⟩ = ⟨PΘy, Θx⟩ = ⟨x, ΘPΘy⟩ needs no
  adjoint machinery — only the two structure fields, alternated. Works
  for any conjugation by an antiunitary involution.
- **`sigma-additivity-transport`**: a PVM's σ-additivity (`Tendsto` of
  partial sums) composes with any continuous additive map by
  `(map.continuous.tendsto _).comp` + `map_sum` under the binder — the
  whole measure-theoretic content rides on isometry + additivity.

## Difficulty calibration

- Strategy card said `medium`, 22 attempts logged, FATIGUED. The *brick*
  (not the wall) was one session, 3 build iterations (2 error rounds:
  Decidable-shadow class). Consistent with the walls-fall-to-bricks
  thesis: per-brick difficulty ≈ EASY-MEDIUM even when the wall is
  multi-session.

## Literature

- Streater, R.F. & Wightman, A.S., *PCT, Spin and Statistics, and All
  That*, Thm 4-4 — CPT as an antiunitary involution; the physics consumer.
- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics I*,
  VIII.4 — Stone's theorem context; the functional-calculus step that
  remains.
- Wigner, E., *Group Theory* (1959), App. to Ch. 20 — antiunitary
  symmetry operators; why conjugate-linearity is forced for time-reversal
  -type symmetries ([overview](https://en.wikipedia.org/wiki/Antiunitary_operator)).

## Formalization insights

Antilinearity is where Lean's typeclass machinery and the physics
genuinely meet: `map_smul'` for the conjugated operator closes only
because `starRingEnd_self_apply` cancels the *two* conjugations — the
formal echo of "an antiunitary squared is unitary." And the σ-additivity
transport shows how little of a PVM's analytic content lives in the
projections themselves: continuity of the symmetry plus finite
additivity is all the limit needs.

## In plain language

A CPT flip is a mirror for quantum states — one that also reverses the
direction of complex rotation. We proved that holding any measuring
prism (a spectral projection) up to that mirror yields another honest
measuring prism, that a whole measurement dial (a projection-valued
measure) stays a coherent dial in the mirror, and that a dial with a
forbidden band — a mass gap — shows the same forbidden band reflected.
The one thing not yet proved is that the *Hamiltonian's own dial* is
mirror-symmetric; that needs a wire (which representation drives which
dial) the project owner has an open decision about, plus one more layer
of spectral machinery. Everything after that wire is now kernel-checked.

Analogy confidence: 81/100

## How this connects to the mass gap

Directly on the Yang-Mills pillar: `cpt_preserves_mass_gap` is the
"lightest glueball is its own CPT conjugate" statement, and its missing
conjunct is now reduced — through two composed genuine theorems — to the
Stone-bridge implication. The mass-gap transport lemmas
(`conjPVM_gap_window_iff`, `conjPVM_mass_present_iff`) are moreover
directly reusable by any future symmetry argument about the spectrum: no
antiunitary symmetry can open or close a gap, kernel-checked.

## What should happen next

1. **The spectral functional calculus** (`E(S) = 1_S(P₀)` for the
   in-house `SpectralMeasure`) is now the single mathematical gate for
   the CPT wall AND was already the named gate for the s659 plan's Gap 2
   — charter build, multi-session, worth a dedicated arc.
2. **prop-2026-06-15-002 remains the decision gate** — the dossier the
   proposal needs is unchanged (options A/B/C, recommendation A).
3. **Pass 28** (validation campaign) still queued per s712 carry-forward.
4. **Check pexp-713-01..05 at horizons s716–s718.**
5. **Prediction (calibration hook):** the s715 briefing renders the
   dead-ends section at ≤15 lines/target; no gap-detector event fires;
   the never-give-up gate passes the next prove-only session without
   manual intervention.

## Sorry status changes

- None closed this iteration (the brick is additive; `cpt_preserves_mass_gap`
  remains an honest sorry with a narrowed NOTE). Scanner: 7 open, 682 done.

## Session audit

Full `lake build` green (8634 jobs). New module axioms: propext,
Classical.choice, Quot.sound only. No new sorrys; no guard changes.
The fixed never-give-up gate verified both directions
(`--advanced 713` yes / `--advanced 999` no) before this iteration ran.

## Files modified

`PhysProof/Analysis/UnboundedOperator/AntiunitaryConjugation.lean` (new,
~300 LOC), `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` (+~90:
conversion def, composed reduction, narrowed NOTE), `PhysProof.lean`
(module registration), `.sorry-db` (attempt logged).

## Activity log highlights

- `strategy cpt_preserves_mass_gap` — brick scope with the honesty
  boundary named up front
- `attempt cpt_preserves_mass_gap` — module design (conjProj chain,
  σ-additivity transport)
- `code cpt_preserves_mass_gap` — landed sorry-free, axiom-clean
- `milestone cpt_preserves_mass_gap` — wall narrowed to one named
  implication

## Loop checkpoint (post-close addendum)

The iteration-3 cycle (`session-loop.sh resume`) was externally stopped
while a **concurrent instance** was live on this tree — its commits
interleaved with this loop's three seconds apart, and its heartbeat 436
beat this loop's draft to the monotonic gate (which held, exactly as
designed; this loop's entry re-landed as 437). Per the s676
checkpoint-don't-race precedent and the concurrent-committer memory
(shared git index), the loop yields the lifecycle to the active sibling
rather than re-running `resume` against it. All iteration-1+2 work is
committed and pushed; `.sorry-db` verified intact post-interleave
(7 open / 682 done; H2 done; s714 attempt logged). Stop reason logged as
`lifecycle_step_killed` in `.session-loop-stops.log`. Next resume:
after sibling quiescence, or at the owner's call.
