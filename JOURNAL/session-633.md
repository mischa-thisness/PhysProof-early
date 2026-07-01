# Session 633 — 2026-06-06

> **Autonomous 24h loop, iteration 20 (user-directed: "do the hard half").** Self-adjointness of
> the maximal multiplication operator `M_φ`. The entire **structural reduction** is proven — `M_φ`
> self-adjoint (real φ) reduces to one measure-theory lemma — with the operator-theory/LinearPMap-
> adjoint assembly all sorry-free. The **analytic core** (bounded-truncation + MCT) is drafted and
> documented as 2 open sorries: the remaining measure-theory grind, not the conceptual difficulty.
> New file `UnboundedMultiplicationSelfAdjoint.lean`. Build-queue **#1**.

**Act 1 — What happened**

## Goal

After s628–s632 built `M_φ` through its adjoint characterisation's *easy half* (`M_{φ̄} ≤ M_φ†`), the
user directed the **hard half**: `M_φ† ≤ M_{φ̄}`, hence `M_φ† = M_{φ̄}`, hence `M_φ` self-adjoint for
a real symbol (Reed-Simon I VIII.3) — the hypothesis of the spectral theorem.

## What we proved (sorry-free)

- **`unbdMulOp_congr`** — `φ =ᵐ ψ ⟹ M_φ = M_ψ` (the operator depends only on the a.e. symbol class).
  `LinearPMap.ext` (domain via `unbdMulDomain_congr`) + `Lp.ext` (action via the two `coeFn` lemmas).
- **`unbdMulOp_conj_eq_self`** — real φ ⟹ `M_{φ̄} = M_φ` (`unbdMulOp_congr`).

## What we proved (conditional on the analytic core — the full *reduction*)

- **`unbdMulOp_adjoint_le_conj`** — `M_φ† ≤ M_{φ̄}`. **Key structural insight: the hard half is purely
  a domain inclusion.** The action agreement `M_φ† g = M_{φ̄} g` falls out *for free* from the easy
  half `unbdMulOp_conj_le_adjoint`; so the whole inclusion collapses to `D(M_φ†) ⊆ D_{φ̄}`, supplied
  by the analytic core (`φ·g ∈ L² ⟺ φ̄·g ∈ L²`).
- **`unbdMulOp_adjoint_eq_conj`** — `M_φ† = M_{φ̄}` (`le_antisymm` with the s631 easy half).
- **`unbdMulOp_isSelfAdjoint`** — real φ ⟹ `IsSelfAdjoint M_φ` (`isSelfAdjoint_def` +
  `adjoint_eq_conj` + `conj_eq_self`).

The reduction is verified end-to-end: the skeleton typechecks, so self-adjointness *correctly
reduces* to the single analytic lemma.

## What we advanced but didn't complete — the 2 analytic sorries

- **`eLpNorm_le_of_eLpNorm_indicator_le`** (MCT half): truncations of `f` to an increasing cover with
  uniformly `≤ C` `eLpNorm` ⟹ `eLpNorm f ≤ C`. **Proof fully drafted** (work in `∫⁻ ‖f‖ₑ²`,
  `lintegral_iSup'` on increasing-cover indicators, bound each by `C²`, rpow back). Pending only the
  ℝ≥0∞ measurability plumbing (`rpow`-of-`enorm` of an `AEStronglyMeasurable` `f`, the
  `lintegral_iSup'` pointwise-monotone arg, the indicator/rpow `lintegral_congr`).
- **`memLp_smul_of_mem_adjoint_domain`** (bound-extraction crux): `g ∈ D(M_φ†) ⟹ φ·g ∈ L²`. **Proof
  plan complete** in the docstring: `adjointDomainMkCLM ⟨g,hg⟩` gives `‖⟪g,M_φ x⟫‖ ≤ C‖x‖`; the
  truncation `x_n = 1_{‖φ‖≤n}·φ̄·g ∈ D_φ` satisfies `‖x_n‖² = ⟪g,M_φ x_n⟫ ≤ C‖x_n‖`, so `‖x_n‖ ≤ C`;
  the MCT helper closes `φ·g ∈ L²`.

## What worked / what didn't

- **Worked: statements-first de-risked the whole build.** I wrote the full skeleton (core + assembly)
  with sorries and made it *typecheck* before any analysis — confirming the hard-half statement is
  well-posed and the reduction to one lemma is sound, *before* the expensive measure-theory grind.
- **Worked: the action-is-free insight.** Recognising that `M_φ† ≤ M_{φ̄}`'s action component follows
  from the easy half collapsed the hard half to a pure domain inclusion — a real simplification.
- **Worked: the adjoint API.** `LinearPMap.adjoint`, `adjointDomainMkCLM` (+ `_apply`, `le_opNorm`),
  `IsFormalAdjoint.le_adjoint`, `isSelfAdjoint_def`, `LinearPMap.ext`, `PartialOrder`/`le_antisymm`
  all slotted together for the reduction.
- **Didn't: the ℝ≥0∞ analytic plumbing.** The drafted MCT proof hit the standard rpow/measurability
  API friction (e.g. `AEMeasurable (‖f·‖ₑ^(2:ℝ))`, `lintegral_iSup'`'s a.e.-pointwise monotone
  form). A multi-cycle API hunt; deferred to a fresh focused pass rather than thrash at depth. The
  maths is on the page (preserved in-file).

## Proof patterns discovered (reusable)

- **Reduce an unbounded-operator adjoint inclusion to a domain inclusion.** For `T† ≤ S` when `S ≤ T†`
  is known, the action agreement is free from `S ≤ T†`; only `D(T†) ⊆ D(S)` remains.
- **Statements-first for a big proof.** Skeleton + sorries + typecheck the assembly before the
  analytic grind — verifies the reduction is sound and the target well-posed, cheaply.
- **`adjointDomainMkCLM` is the bound source.** `g ∈ D(T†)` ⟹ `T.adjointDomainMkCLM ⟨g,hg⟩` is a CLM
  with `… x = ⟪g, T x⟫` and `le_opNorm` — the `‖⟪g,T x⟫‖ ≤ C‖x‖` bound for the testing argument.

## Difficulty calibration

- `unbdMulOp_congr`: rated MODERATE (LinearPMap ext + propositional domain eq), actually MODERATE —
  `LinearPMap.ext` + `Lp.ext` + the coeFn lemmas; built after the skeleton.
- (the reduction `adjoint_le_conj`/`isSelfAdjoint`): rated HARD, actually MODERATE-once-seen — the
  action-is-free insight + the adjoint API collapsed it; the conceptual difficulty was real but the
  Lean was clean.
- (the analytic core): rated HARD/multi-session, actually HARD/multi-session — the maths drafted
  cleanly, but the ℝ≥0∞ measurability plumbing is a genuine multi-cycle grind; the label held.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VIII.3 — the maximal multiplication
  operator is self-adjoint for real `f`; `M_f* = M_{f̄}`, with the maximal domain the load-bearing
  choice. The `⊇` half (s631) is formal; the `⊆` half (this session's open core) is the substance.
- *Multiplication operator* (Wikipedia) — "any multiplication operator is a densely defined
  self-adjoint operator", resting precisely on `D(M_φ†) ⊆ D_{φ̄}`, the lemma drafted here.

## Formalization insights

- "The hard half" had two layers: a *conceptual reduction* (proven; the part actually worth the
  difficulty) and an *analytic plumbing grind* (drafted; mechanical). Separating them — and proving
  the reduction first — is the right decomposition; it localises the remaining work to one
  measure-theory lemma with a written proof.

## In plain language
Picture a graphic-equalizer board that scales each frequency of a sound by its own fixed dial setting φ — that is the operator M_φ. Its "mirror" board (the adjoint) is the same set of dials but phase-flipped, i.e. set to the conjugate φ̄; when every dial is a plain real volume knob with no phase twist, the mirror board is bit-for-bit identical to the original, and that identity is exactly what "self-adjoint" means here. The session's real find was that the only thing still left to nail down is not how the board acts but which incoming sounds it is even allowed to handle without their total energy blowing up to infinity — proving that this one list of admissible inputs is the same for the board and its mirror is the entire remaining job.
Analogy confidence: 82/100

## How this connects to the mass gap

Self-adjointness is the gate to the spectral theorem and hence to *having* a spectrum (and a mass
gap). This session reduces "the maximal multiplication operator is self-adjoint" to a single standard
measure-theory lemma, with all the operator-theory done. Once the core lands, `M_φ` (real φ) is a
bona fide self-adjoint operator and the unbounded `σ(M_φ) = essRange φ` — the model for the
Yang–Mills Hamiltonian's gapped spectrum — becomes a theorem about a genuine self-adjoint operator.

## What should happen next

- **Close the 2 analytic sorries** — a focused measure-theory pass on the drafted MCT proof
  (ℝ≥0∞ rpow-measurability + `lintegral_iSup'`) and the bound-extraction crux. The single
  highest-value next step; the proofs are written, only Lean API plumbing remains.
- Then `unbdMulOp_isSelfAdjoint` becomes unconditional, and the unbounded `σ(M_φ) = essRange φ`
  spectral theorem is in reach.

## Open questions

- Is `AEMeasurable (fun a => ‖f a‖ₑ ^ (2:ℝ))` cleanest via `AEMeasurable.enorm` + a `rpow_const`
  measurability lemma, or by dropping to `‖·‖²` (nat pow) and reconciling with `eLpNorm`'s `rpow`?
- For the bound-extraction inner-product identity `⟪g, M_φ x_n⟫ = ∫ 1_{‖φ‖≤n}|φ|²|g|²`, is
  `L2.inner_def` + `integral_congr_ae` + `unbdMulOp_coeFn` enough, or does the real/nonneg recast
  (`RCLike.re`/`ofReal`) need care to get `‖x_n‖² = Re⟪…⟫`?

## Sorry status changes

**+2** — `eLpNorm_le_of_eLpNorm_indicator_le` and `memLp_smul_of_mem_adjoint_domain` (both documented,
the analytic core of the self-adjointness build). Open count **13 → 15**, honestly tracked in
`.sorry-db` (staged with this commit). No sorries closed.

## Session audit

- Build: green; the new file builds with exactly 2 documented sorries; `unbdMulOp_congr` and
  `unbdMulOp_conj_eq_self` are `assert_no_sorry`-verified. Wired into `PhysProof.lean`.
- Honesty: `unbdMulOp_isSelfAdjoint` is **conditional** on the 2 analytic sorries — said so in the
  docstring, the commit message, and here; NOT claimed fully proven. The sorries are written as
  sorries with full plans, not dressed as theorems. `.sorry-db` updated to reflect 13→15.
- Budget: `cost_aware` throughout; direct proof work only — no sub-agent, no workflow.
- Commits: the reduction (b40e4fefc) + heartbeat 324 (0a741b20c).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSelfAdjoint.lean` (new: 2 sorry-free
  + 3 conditional theorems + 2 documented analytic sorries)
- `PhysProof.lean` (+1 import)
- `.sorry-db` (13 → 15)

## Activity log highlights

Self-adjointness **reduction** proven (b40e4fefc) — `M_φ self-adjoint (real φ)` reduces to one
measure-theory lemma; the LinearPMap-adjoint assembly all sorry-free, the analytic core drafted as 2
documented sorries (13→15). Heartbeat 324 ("the hard half had two halves"). ~8 live-feed events.
Next: close the 2 analytic sorries (the drafted measure-theory grind).
