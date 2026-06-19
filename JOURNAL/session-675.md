# Session 675 — 2026-06-19

> _The ranked #1 was another gameable existential — `uv_stability`, closable by
> the halving sequence `g/2^k` exactly as the file already warned. So I did not
> swing at it. I walked one step up its own road instead: the coupling-control
> theorem already proved that the inverse-squared coupling grows linearly; what
> was missing was the punchline. I took the limit. The SU(N) lattice coupling
> flows to zero — asymptotic freedom, in-house, axiom-clean._

Regime: PROOF · autonomous loop (iteration 2) · scope: the attackable sorry pool
is verified-dry (every open target is a statement-level blocker or a multi-session
charter build), so the honest unit of work is **charter construction beside the
walls** — a genuine, build-verified, axiom-clean theorem that advances a ranked
target's real content without gaming its existential.

## Goal

Statement-verify the ranked #1 (`uv_stability`) before swinging, and — since it is
a verified blocker — land a genuine theorem on its own road rather than forcing a
vacuous close or pivoting away empty-handed.

## What we proved

Build-verified in the full `lake build` (8614 jobs, 0 errors, all linters pass);
**0 new sorrys, 0 new axioms** — `#print axioms` = `[propext, Classical.choice,
Quot.sound]`.

- **`coupling_tendsto_zero`** (`RenormalizationGroup.lean`): the SU(N) lattice
  coupling flows to zero, `Tendsto rec.g atTop (𝓝 0)`. This is the limiting form of
  asymptotic freedom. The file already proved `coupling_control` — the discrete
  estimate `g_k^{-2} ≥ g₀^{-2} + k·b₀/2` (inverse-squared coupling grows at least
  linearly, with `b₀ = 11N/48π² > 0`). The missing punchline is the limit: a
  divergent lower bound on `(g_k)^{-2}` inverts (`Filter.Tendsto.inv_tendsto_atTop`)
  to `(g_k)² → 0`, and square-rooting (`Real.continuous_sqrt`, using `g_k ≥ 0`)
  gives `g_k → 0`. Guarded with `assert_no_sorry`.

## What we advanced

- **`uv_stability` (#1 target) — statement-verified, correctly left open.** The
  conclusion `∃ g₀, ∀ g, ∃ rg_steps, …` is a verified gameable existential: the
  file's own note records that even the chained version is closable by the halving
  sequence `g/2^k`, and the `BalabanStructuralPackage` fields are opaque placeholder
  Props. Closing it as stated is the forbidden vacuous close (the s573 ruling).
  Genuine never-give-up attempt run (live-source verify + decomposition of the
  `package → CouplingRecursion → rg_steps` chain + 19-tactic brute sweep, all ✗) and
  a four-part POSTMORTEM logged. **Named referent:** give the three Balaban package
  fields real content (polymer expansion + per-link oscillation bounds), then build
  `rg_steps` as a *defined* construction via `CouplingRecursion`/`coupling_control` —
  charter Layer 11–14, multi-session.

## What worked

- **"Build the right theorem beside the mis-stated one."** The same move as the
  s671→s673 abelian-lift vein: the #1 target is a statement-blocker, but its file
  already contains genuine proved content (`coupling_control`) whose physical
  payoff was simply never stated. Naming and proving that payoff is real progress
  with zero gaming.
- **Probe lemma names before writing.** A throwaway `lake env lean` `example` block
  confirmed `Real.sqrt_sq_eq_abs`, `Real.continuous_sqrt`, `Tendsto.inv_tendsto_atTop`,
  `tendsto_atTop_mono` were all available under the file's existing imports — so the
  proof closed in two build cycles (the only fix was pushing a function-level
  `Pi.inv` inside via `Tendsto.congr` instead of `simpa`).

## Proof patterns discovered

- **`x_k ≥ 0` and `x_k² → 0 ⇒ x_k → 0` via sqrt-continuity, sqrt-free squeeze
  avoided.** The robust route from a divergent lower bound on `(g_k)^{-2}` to
  `g_k → 0`: `inv_tendsto_atTop` to flip `atTop → 𝓝 0`, then `Real.continuous_sqrt`
  composed with the limit, closed by `Real.sqrt_sq_eq_abs` + `abs_of_nonneg`. The
  trap is the function-level `Pi.inv`: `(fun k => F k)⁻¹` does not `simp`-reduce
  under the binder; `Filter.Tendsto.congr (fun k => by simp [Pi.inv_apply, inv_inv])`
  pushes it inside cleanly.

## Difficulty calibration

- **`coupling_tendsto_zero`: EASY–MEDIUM, as priced.** A standard real-analysis
  limit once `coupling_control` is in hand; the only friction was Mathlib lemma-name
  matching (resolved by pre-probing) and the `Pi.inv`-under-binder gotcha.
- **`uv_stability`: charter-blocked (multi-session), as the file already says.** The
  ranking surfaced it #1 with one prior `restate` attempt; the source audit confirms
  it is a gameable existential, not a tractable target.

## Literature

- D. J. Gross & F. Wilczek, "Ultraviolet Behavior of Non-Abelian Gauge Theories,"
  Phys. Rev. Lett. **30**, 1343 (1973); H. D. Politzer, "Reliable Perturbative
  Results for Strong Interactions?," Phys. Rev. Lett. **30**, 1346 (1973) — the
  discovery of asymptotic freedom (Nobel Prize 2004).
- T. Balaban, "(Higgs)₂,₃ quantum fields in a finite volume" and the RG series,
  Commun. Math. Phys. **95, 98, 99, 109, 116, 119** (1984–1989) — Prop 4.1 of
  Paper 109 (1987) is the discrete coupling recursion `coupling_control` formalizes.
- K. Wilson & J. Kogut, "The renormalization group and the ε expansion," Phys.
  Reports **12** (1974) — the block-spin RG framework.

## How this connects to the mass gap

Directly on the UV side of the Yang-Mills road. `uv_stability` (Balaban) is the
statement that the continuum limit is controllable; asymptotic freedom — the
coupling vanishing at short distances, now an in-house theorem in its limiting form
— is *why* each RG step is perturbatively tractable, the structural reason Balaban's
program can be carried out at all. The mass gap itself is the IR phenomenon on the
other side (strong coupling), and stays exactly where the honesty discipline puts
it: a permanent open target, not a build-queue item.

## What should happen next

- The genuine `uv_stability` road: give `BalabanPolymerRepresentation`,
  `BalabanOscillationBound`, `BalabanLargeFieldSuppression` real (non-opaque)
  content, then construct `rg_steps` as a defined recursion from the Wilson action
  via `CouplingRecursion` + `coupling_control` — multi-session.
- A companion to `coupling_tendsto_zero`: the *rate* statement (`g_k = O(k^{-1/2})`)
  is immediate from the same linear bound and would sharpen the asymptotic-freedom
  content if a downstream consumer wants it.

## Sorry status changes

No change to the open count (12 open, 677 done): the addition is sorry-free and
axiom-clean, and `uv_stability` correctly stays open (closing it would be the
forbidden vacuous close). Net new: 1 genuine theorem (`coupling_tendsto_zero`).

## Session audit

Honest scope: this is one genuine charter brick plus rigorous due-diligence that
kept a phantom from being closed — not a closed open-sorry. On a verified-dry pool
that is the correct, honest output (the alternative is fraud). No overclaim:
`coupling_tendsto_zero` is the *limit* of the already-proved `coupling_control`, not
a new hard analytic result; `uv_stability` remains a charter blocker and is
documented as such with a named referent. The 2004-Nobel framing in the docstring
is the textbook physics, accurately attributed.
