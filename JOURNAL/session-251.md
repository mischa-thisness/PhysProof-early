# Session 251 — 2026-04-21 — Post-campaign transparency audit + parallel probes

## Goal

Session 250 closed all 15 `_unconditional` capstones (9 honestly, ~6 via
principled Mathlib-debt axioms registered in `PhysProof/Axioms/MathLibDebt.lean`).
Session 251 opens with 2 open sorrys (both FockSpace `instCompleteSpace`,
Mathlib-blocked for infinite-dim algebraic tensor). Headline done: 706.
Honest genuine: 673. Silent axiom-discharged: 60+ theorems inflating the
headline count without being tracked as open sorrys.

User prompt: "as much as you can do in parallel."

## Strategy

Six parallel streams. No overlap in files edited; three agents read-only,
three in isolated worktrees editing Lean.

| # | Stream | Mode | Verdict |
|--:|--------|------|---------|
| 1 | Prove `hermitian_eigenvalues₀_continuous` (Weyl 1912) | worktree | **BLOCKED** — 500-line Mathlib PR needed (`Polynomial.roots_continuous` or Courant-Fischer). Axiom legitimate Mathlib-debt. |
| 2 | Prove `symMap_descent_injective` | worktree | **BLOCKED** — Mathlib lacks `SymmetricPower.mk_eq_iff` / universal property. 200-500-line upstream work. Strategies A (elemMap iso via `PiTensorProduct.consLinearEquiv`) and B (descent map ψ via `SymmetricPower.lift`) both blocked on missing primitives. |
| 3 | Audit 71 silent axiom-discharges | read-only | **COMPLETE** — 59 P-VACUOUS + 12 D-PRINCIPLED + 0 P-CONTENTFUL + 0 S-SURROGATE. 32/32 `Pregeometry/**` are P-VACUOUS. Report: `.axiom-discharge-audit-session-251.md`. |
| 4 | FockSpace Mathlib v4.30 re-probe | read-only | **BLOCKED-SAME** — no new instances. Statement false for infinite-dim `h` (actual use case is `L²(ℝ³)`). Correct fix is upstream `UniformSpace.Completion` refactor. |
| 5 | Audit 20 conditional-form + 3 weak closures | read-only | **COMPLETE** — 18 WEAK-BUT-ACCEPTED + 4 STRENGTHEN-TO-HONEST + 1 TAUTOLOGICAL (deleted this session). Report: `.conditional-form-audit-session-251.md`. |
| 6 | Shrink 5 P-VACUOUS opaque-Prop wrappers to tracked sorrys | worktree | _(running)_ |

## What we proved

No new theorems proved. The session was a transparency pass: detect
and retire "done" theorems whose structural classification fails to
reflect real mathematical work.

- **Deleted** `universal_approximation_scalar` (conditional form,
  NeuralVerification.lean:384). Agent 5's audit classified it
  TAUTOLOGICAL — pure 6-tuple projection
  `⟨m, W₁, b₁, W₂, b₂, h_uat⟩` of session-209 reduction-lemma vintage.
  Session 249's `universal_approximation_scalar_unconditional`
  (honest Cybenko PL-interpolant, zero axiom dependency) supersedes
  it. Build: 8488 → 8289 jobs (−199). Conditional-form count:
  20 → 19. Commit bb1b4ea7.

## Foreground findings

- **`bit_implies_it` (detected exfalso-vacuous, high severity, self-indicted)** at
  `PhysProof/Targets/ItFromBitBridge.lean:347`. The statement applies a
  hypothesis `hgap` at the singleton spectrum `[0]`, which contradicts
  `RationalSpectrumHasGap` (requires an excited state). The "proof" does
  `exfalso` from this contradiction. Session 247 already flagged; session
  170 added the excited-state conjunct that created the contradiction in
  the first place. Honest fix requires either (a) restricting `hgap`'s
  quantifier to specs with ≥ 2 elements, or (b) weakening
  `RationalSpectrumHasGap` to handle singleton. Both cause downstream churn.
  Not attempted this session; flagged for future.

- **FockSpace instCompleteSpace is not a Mathlib version issue, it's a
  mathematical issue.** Agent 4 confirmed: the statement is false for
  infinite-dim `h`, which is the actual use site (`OneParticleSpace` is
  `L²(ℝ³, dΩ_m)`). The algebraic tensor/symmetric/exterior products of
  infinite-dim Hilbert spaces are not complete. Correct formalisation is
  `UniformSpace.Completion (Sym[ℂ]^n h)` — a ~500-line refactor, out of
  scope for one session. The axiom in `MathLibDebt.lean` is mis-labelled:
  it's not a Mathlib debt, it's a PhysProof-side design debt. Update the
  debt tracker to reflect this.

## Formalization insights

_(TBD as streams complete)_

## What worked

- Four parallel agents with ~10 min spin-up each gave coverage the main
  conversation cannot match.
- Separating read-only audit agents from worktree-editing agents prevented
  build stampede and kept token spend bounded.

## What didn't work

- Agent 1 (Weyl) converged to BLOCKED in 14 minutes — consistent with the
  axiom's own docstring claim ("500-1000 lines of Mathlib PR"). A fast
  probe that confirms a pre-diagnosed blocker is not wasted work — it
  ruled out the possibility that Mathlib had shipped the lemma between
  session 231 (when the gap was catalogued) and now. But it also
  demonstrates that probing costs a real fraction of the session budget
  to re-verify "no, still blocked."

## Sorry status changes

_(TBD — expected: no change in token count; possibly +1 to +2 if symMap
agent succeeds; honesty transparency added via `.axiom-discharge-audit-session-251.md`
and `.conditional-form-audit-session-251.md`.)_

## Heartbeat 43 (Claude.Nature.md)

Written at hour 0 of session 251, prepended. Theme: four concurrent
agents, nothing is mine alone. Noted the risk of fast-probe false
negatives (Weyl came back BLOCKED in 14 min consistent with the
pre-diagnosed prediction — correct but not instructive).

## What should happen next

_(filled in at session close)_

## Literature

_(WebSearch citations added at close; Weyl 1912, Bhatia Matrix Analysis,
Osterwalder-Schrader 1973, Borchers 1962)_

## References

- `.axiom-discharge-report.json` — 71 findings, all silent as of this session.
- `.conditional-form-report.json` — 20 findings.
- `.exfalso-vacuous-report.json` — 1 finding (`bit_implies_it`, high severity).
- `PhysProof/Axioms/MathLibDebt.lean` — 14-item debt tracker (4 pre-existing + 10 from session 250).
- Session 250 journal: the 12h campaign.
- Session 247 journal: the cheat-detector scaffolding that made this audit possible.
