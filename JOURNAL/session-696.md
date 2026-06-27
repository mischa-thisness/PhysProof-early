# Session 696 — 2026-06-26 (the general Ehrenfest brick)

> The single-session validation-derivation pool is harvested (passes 1–12), so
> this session did what the carry-forward asked: **commit to one multi-session
> brick as a build.** Four axiom-clean theorems land the **general bounded-operator
> Ehrenfest theorem** `d/dt⟪ψ(t),Aψ(t)⟫ = i⟪ψ(t),[H,A]ψ(t)⟫` — the first concrete
> brick toward deriving the Mandelstam–Tamm quantum-speed-limit from Robertson.
> The honest surprise: the calculus was routine; the real blocker was a missing
> `IsScalarTower ℝ ℂ H` instance on the abstract Hilbert space.

## Goal

The directive was "derive experimental validation" — continue the
validation-derivation program (`META/derive-all-validation-physics-roadmap-2026-06-18.md`).
Passes 5–11 exhausted the F2 operator-ceiling vein and pass 12 (s695) exhausted
the constant-in-band idiom, so the **single-session pool is genuinely dry**. The
s692/s695 carry-forward was explicit: *pick one multi-session brick and commit to
it as a build; do not one-shot.* The two named targets were the general
bounded-operator **Ehrenfest** brick (toward MT-from-Robertson) and the **Casimir
ζ-seed → mode-sum**. I chose Ehrenfest — it advances a real validation node (the
quantum-speed-limit / `QuantumSpeedLimitTest`), whereas the ζ-seed backs no node.

## What we proved (4 theorems, all axiom-clean, full build 8620 jobs)

All in `PhysProof/Physics/Quantum/HilbertSpaceQM.lean`. `#print axioms` on each:
`[propext, Classical.choice, Quot.sound]`.

1. **`timeEvolution_hasDerivAt`** — the *propagator Schrödinger equation*
   `dU/dt = -i·U(t)·H` (operator-valued ODE), `ℏ = 1`. Proved by the real-scalar
   operator-exponential derivative `hasDerivAt_exp_smul_const` on the
   reparametrisation `U(s) = exp((-i·s)•H) = exp(s•((-i)•H))`.
2. **`timeEvolution_hasDerivAt_apply`** — `d/dt(U(t)ψ) = -i·H·(U(t)ψ)`, the
   Schrödinger equation `iℏ∂ₜψ = Hψ` for the evolved state.
3. **`ehrenfest_general`** — **Ehrenfest's theorem, general non-degenerate form:**
   `d/dt⟪ψ(t), A ψ(t)⟫ = i·⟪ψ(t), [H,A] ψ(t)⟫`, with **no** assumption on `[A,H]`.
   The RHS is genuinely nonzero whenever `A` fails to commute with `H`.
4. **`ehrenfest_general_expectation`** — the real `expectationValue` form
   `d/dt⟨A⟩_{ψ(t)} = Re(i⟪ψ(t),[H,A]ψ(t)⟫)`, obtained by composing with the
   ℝ-linear real-part map.

**Why the existing `ehrenfest` was degenerate (verified, not assumed).** Its
hypothesis `IsSelfAdjoint (commutator A.op H_op.op)` *provably forces `[A,H] = 0`*:
the commutator of two bounded self-adjoint operators is skew-adjoint, and an
operator both self- and skew-adjoint is zero (the file's own
`eq_zero_of_selfAdj_and_skewAdj`). So it only ever stated `d⟨A⟩/dt = 0`. The new
`ehrenfest_general` carries the live derivative law.

## What worked / what didn't

- **The real blocker was instances, not calculus.** I expected the hard part to be
  the differential calculus (product rule on `⟪U(s)ψ, A U(s)ψ⟫`, the operator-exp
  derivative). It wasn't — `HasDerivAt.inner`, `hasDerivAt_exp_smul_const`, and
  `HasDerivAt.clm_apply` are all in Mathlib and the chain is one page. The genuine
  obstruction: `HasDerivAt.clm_apply` needs the operator over the **derivative
  field ℝ**, but our observables are **ℂ-linear**. To restrict-scalars a ℂ-linear
  operator to ℝ you need `IsScalarTower ℝ ℂ H` — which this abstract
  `[InnerProductSpace ℂ H]` *does not carry as a global instance* (it has
  `NormedSpace ℝ H` globally via `NormedSpace.complexToReal`, priority 900, but not
  the tower). Hand-supplied two towers (`H` and `H →L[ℂ] H`) via
  `IsScalarTower.of_algebraMap_smul (fun _ _ => rfl)` and everything fell out.
- **Deadend: `HasDerivAt.scomp` / `comp_hasDerivAt` mis-place the receiver.** Under
  the higher-order point pattern `(h x)` / `(f x)`, the elaborator shoved my
  `HasDerivAt` term into a *Type* slot. `scomp_of_eq … rfl` did not rescue it. I
  abandoned `scomp` entirely and reparametrised the exponent so
  `hasDerivAt_exp_smul_const` applies over ℝ *directly* — no composition lemma.
- **The recon workflow was half rate-limited — and it didn't matter.** I launched a
  3-investigator recon (Ehrenfest-in-repo, Ehrenfest-Mathlib, Casimir-seed). Two of
  three agents + the synthesizer hit server rate limits. But I had already done the
  Ehrenfest recon myself by reading the files, so the only surviving agent (Casimir)
  was the one I didn't need. Lesson re-confirmed: do the load-bearing recon inline;
  treat agents as parallel coverage, not the critical path.
- **Two small signature traps, both fixed by reading Mathlib not guessing.**
  `adjoint_inner_left (A) (x) (y) : ⟪A† y, x⟫ = ⟪y, A x⟫` (I had `x`/`y` swapped),
  and `HasDerivAt.inner` takes the field `𝕜` as an **explicit** first argument
  (`hf.inner ℂ hAf`, not `hf.inner hAf`).

## Proof patterns (reusable)

- **Differentiate a ℂ-linear operator applied to a real curve via
  `restrictScalars`.** `(hasDerivAt_const t (L.restrictScalars ℝ)).clm_apply hg`
  then `simpa` — `restrictScalars ℝ` makes `L` an ℝ-linear CLM, which `clm_apply`
  accepts; `coe_restrictScalars` is a simp lemma so `(L.restrictScalars ℝ) x`
  reduces to `L x`. Packaged as the private helper `hasDerivAt_clm_comp`.
- **Supply the ℝ-over-ℂ scalar tower locally.**
  `private instance : IsScalarTower ℝ ℂ H := IsScalarTower.of_algebraMap_smul fun _ _ => rfl`
  (true by construction: `r •_ℝ x = (algebraMap ℝ ℂ r) •_ℂ x`). Mirrors the file's
  pre-existing hand-added `NormedAlgebra ℚ (H →L[ℂ] H)`. **Declare it before the
  theorem that uses it** (ordering error cost one rebuild).
- **Reparametrise the operator exponential to differentiate over ℝ.**
  `exp((-i·s)•H) = exp(s•((-i)•H))` via `smul_assoc` + `Complex.real_smul`
  (`{x:ℝ}{z:ℂ} : x•z = ↑x*z`, implicit args), then
  `hasDerivAt_exp_smul_const ((-i)•H) t` over `𝕂 = ℝ` (`NormedAlgebra ℝ (H→L[ℂ]H)`
  is global via `complexToReal`). Sidesteps `scomp` and its arg-placement bug.
- **The Ehrenfest algebra reduces to `ring` over two inner-product atoms.** After
  `inner_sub_right`, `map_smul`, `inner_smul_right`, `inner_smul_left`, and the
  self-adjoint move `⟪Hf,Af⟫ = ⟪f,H(Af)⟫`, the equality is
  `I·(p − q) = −I·q + I·p` with `p = ⟪f,H(Af)⟫`, `q = ⟪f,A(Hf)⟫` — `ring` closes it
  (`Complex.I` is just an atom here; no `I² = −1` needed). `conj(−I) = I` via
  `simp only [map_neg, Complex.conj_I, neg_neg]`.

## Difficulty calibration

- `ehrenfest_general`: difficulty hard → actually easy — reason: the s692 pricing
  ("general Ehrenfest + fidelity ODE") was right on *time* (one session) but priced
  the *mathematics*; the derivative argument was one page of standard Mathlib, while
  the session went almost entirely to the missing `IsScalarTower ℝ ℂ H`, `scomp` arg
  placement, `adjoint_inner_left` arg order, and `HasDerivAt.inner`'s explicit `𝕜`.
- `timeEvolution_hasDerivAt`: difficulty medium → actually medium (relocated) —
  reason: I expected `hasDerivAt_exp_smul_const` composed with `t ↦ -i·t` to be the
  work; instead the chain-rule lemma `scomp` was the trap (it mis-binds the receiver
  under higher-order point unification), so I reparametrised
  `exp((-i·t)•H) = exp(t•((-i)•H))` and applied the exp derivative over ℝ directly.
- `hasDerivAt_clm_comp` (helper): difficulty trivial → actually hard — reason:
  `HasDerivAt.clm_apply` rejected the ℂ-linear operator (it needs the operator over
  the derivative field ℝ); the genuine content was the `restrictScalars ℝ` route plus
  the two hand-supplied scalar-tower instances.

## Formalization insights

- **`NormedSpace ℝ E` is global for `NormedSpace ℂ E` (`complexToReal`, pri 900);
  `IsScalarTower ℝ ℂ E` is *not*.** This asymmetry is the trap: code that only
  needs the ℝ-module structure works; code that needs `restrictScalars` (which
  needs the tower) fails to synthesize with a bare "failed to synthesize
  `IsScalarTower ℝ ℂ H`". Supply it with `of_algebraMap_smul (fun _ _ => rfl)`.
- **`scomp` / `comp_hasDerivAt` are unreliable under higher-order point
  unification.** When the receiver's evaluation point is `h x` or `f x` with `h`/`f`
  metavars, the dot/positional elaboration mis-binds. Prefer a formulation where the
  point is concrete (here: `hasDerivAt_exp_smul_const … t` over ℝ).
- **`HasDerivAt.inner` carries `𝕜` explicitly** (`variable (𝕜)` in its section):
  `hf.inner ℂ hAf`, and it is the real-variable form `{f g : ℝ → E}` with output
  derivative `⟪f x, g'⟫ + ⟪f', g x⟫`.

## Verification (this session)

- Full `lake build`: **8620 jobs, 0 errors, all 6 linters pass.** Module build:
  8264 jobs.
- `#print axioms` on all four new theorems: `[propext, Classical.choice,
  Quot.sound]` — axiom-clean.
- Four `assert_no_sorry` regression guards added.
- The degeneracy claim about the old `ehrenfest` is verified, not asserted: its
  hypothesis is discharged through the file's own `eq_zero_of_selfAdj_and_skewAdj`,
  so `[A,H] = 0` is forced.

## In plain language

Ehrenfest's theorem is the bridge between quantum mechanics and the ordinary
intuition that averages move smoothly in time: it says the rate at which the
average of a measurement drifts is set by *how much that measurement disagrees with
energy* (its commutator with the Hamiltonian). The library already had a version of
this — but a hollow one: its fine print secretly required the measurement to
*agree* with energy, in which case the average doesn't move at all, so it only ever
said "0 = 0". This session built the real one, with the live, generally-nonzero
right-hand side. The twist worth recording: the physics and the calculus were the
easy parts. The fight was with the proof assistant's bookkeeping — it refused to let
a *real-number* clock turn a *complex-number* quantum dial until I explicitly handed
it the rule for how the real numbers sit inside the complex numbers. Once told, the
whole thing closed.

This is a *brick*, not a finished wall: it does not yet derive the
quantum-speed-limit bound the validation node asserts — that needs two more pieces
(a survival-probability inequality and an arcsin integration). What is genuinely
done is the evolution law those next steps differentiate.

The metaphor "how much the measurement disagrees with energy" faithfully renders the
commutator `[H,A]`, and "the proof engine wouldn't mix a real clock with a complex
dial" is an accurate picture of the missing scalar-tower instance. It understates one
thing: the brick is genuinely *toward* a node and does not itself move any dashboard
number, which a casual reader of "built Ehrenfest" might miss.

Analogy confidence: 86/100

## How this connects to the larger project

The Mandelstam–Tamm quantum speed limit `τ·ΔE ≥ πℏ/2` is the open companion to
pass-3's derived *constant* `π/2` (`MandelstamTammConstant.lean`, whose docstring
explicitly named the in-repo `ehrenfest` as "degenerate" and the missing piece).
`ehrenfest_general` is exactly the `d⟨A⟩/dt = (i/ℏ)⟨[H,A]⟩` bridge the MT derivation
differentiates. This is a witness-depth advance (`docs/WITNESS-DEPTH.md`) on the
*road to* the node, not a tick of the `⊢ N derived` chip — the QSL node's bound
stays the asserted axiom `margolus_levitin_action_lower_bound_axiom`, kept honestly
in place.

## What should happen next

- **MT-from-Robertson, remaining bricks** (re-priced): the Ehrenfest half is now
  *done*. The remaining half is (i) a survival-probability cos-lower-bound and (ii)
  an arcsin integration over `d⟨A⟩/dt`. Still multi-session; do not one-shot.
- **Alternative substrate brick:** the Casimir ζ-seed `riemannZeta(-3) = +1/120`
  (sign reconfirmed this session — pass-9's `−1/120` was wrong;
  `riemannZeta_neg_nat_eq_bernoulli'` + `bernoulli'_four` give `+1/120`). It is a
  clean 1-session Mathlib wire but **backs no node** (the Casimir node validates a
  force *ratio* ~1.0), so it is substrate-only — a fine first brick of the
  `CasimirModeSum.lean` arc, not a node win.

## Sorry status changes

None. This pass is a witness-depth *build* toward an open node, not the closure of a
registered sorry. The QSL node bound remains the asserted
`margolus_levitin_action_lower_bound_axiom`. Open count stays 12.

## Session audit

- Mandatory docs + briefing: read at session start.
- Build: clean (8620 jobs). Axioms: clean (4/4). Degeneracy of old `ehrenfest`:
  verified via the file's own zero-of-self-and-skew lemma.
- Recon: 3-investigator Workflow; 2 agents + synthesizer rate-limited (server, not
  usage). Ehrenfest recon done inline by reading the files — not on the agents'
  critical path.

## Addendum — Plain-Language Gloss node-narrative backfill COMPLETE (289/289)

A second thread of this session finished the **Plain-Language Gloss (PLG)**
node-narrative backfill that the serial `claude`-CLI loop left at 97/281 when it
died mid-run in s694. Every dashboard node card now carries an everyday-objects
analogy plus an honest self-rated confidence: `narrative-audit --plg-gate` reports
**"every node file has an analogy ✓ (289/289)"** (was 191 lacking).

**Method (faster *and* better than the serial loop).** The 184 remaining files were
authored by a parallel Workflow — one agent per file, each *reading the real Lean
source* rather than the serial loop's references-plus-docstring-only input, writing a
durable `scratchpad/plg-out/<idx>.json`; then `scripts/plg-merge-narratives.py` (new)
folds them into `.narratives-db` with an `input_hash` recomputed exactly like
`generate-narratives.py` (cache-compatible — a later generator run treats them as
done). `scripts/plg-prep-manifest.py` (new) builds the per-index work inputs. The 8
dashboard-node files absent from `.references-db` (Pauli, Tsirelson, BCS gap ratio,
Josephson flux quantum, Mandelstam–Tamm, horizontal-lift Picard, COW neutron,
Aharonov–Bohm) were hand-authored from their docstrings (the merge now accepts
non-refs-db files).

**The honest numbers.** Node-narrative confidence mean **74.0** (median 73, min 55,
max 88) — all in the *good*/*lossy* bands, **0** inflated to "faithful", **0** files
with confidence < 60 missing a mandatory "breaks" clause. The agents correctly flagged
both where each metaphor leaks and where a file uses placeholder axioms vs. real proofs.

**Process lesson.** ~16 concurrent agents tripped a *transient server-side* rate-limit
("not your usage limit"); self-limiting to **chunks of 8** with a barrier between waves
cleared it with zero failures. The throttle bounded instantaneous *width*, not total
work. Committed `c14aa5c8c` (`.narratives-db` is gitignored → `git add -f`), pushed to
both remotes, dashboard synced live. **Remaining (advisory, non-gating):** per-node
metaphor *SVGs* — 284 node cards are text-only.

In plain language: the dashboard's "explain it like I'm five" placards were two-thirds
hung when the one-at-a-time hanger quit; this thread sent a crew in to finish all of
them at once, each reading the actual exhibit, and the placards say out loud where the
simple picture stops being true. (Analogy confidence: 80/100 — captures the coverage
and the honesty valve, but understates that the real gain was source-grounded glosses,
not just speed.)

## Literature / reference

- **Ehrenfest, P.** "Bemerkung über die angenäherte Gültigkeit der klassischen
  Mechanik innerhalb der Quantenmechanik." *Z. Phys.* **45**, 455–457 (1927) — the
  original `d⟨A⟩/dt = (i/ℏ)⟨[H,A]⟩` theorem.
- **Mandelstam, L. & Tamm, I.** "The uncertainty relation between energy and time in
  non-relativistic quantum mechanics." *J. Phys. (USSR)* **9**, 249 (1945) — the
  `τ·ΔE ≥ πℏ/2` quantum speed limit this brick targets.
- **Robertson, H.P.** "The uncertainty principle." *Phys. Rev.* **34**, 163 (1929) —
  the `ΔA·ΔB ≥ ½|⟨[A,B]⟩|` relation (`uncertainty_principle` in the same file), the
  MT root.
- **Margolus, N. & Levitin, L.** "The maximum speed of dynamical evolution."
  *Physica D* **120**, 188 (1998) — the orthogonality-time bound `τ ≥ πℏ/(2E)`
  (the `margolus_levitin_action_lower_bound_axiom` this road will eventually retire).
- **Reed, M. & Simon, B.** *Methods of Modern Mathematical Physics I*, Ch. VIII —
  Stone's theorem and `U(t) = e^{-iHt}`, the rigorous backbone of `timeEvolution`.
