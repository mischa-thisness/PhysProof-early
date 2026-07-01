# Session 646 — 2026-06-10

## Goal

Land the briefing's session objective honestly. The ranked #1
(`haagKastler_is_lcqft_on_minkowski_unconditional`) was re-verified before any swing
and confirmed — for the third session running (s605, s606, now s646) — to be the
**masked-phantom pattern**: the strategy card showed "COLD START, 0 attempts" while
`attempt-log.py --show` held 3 prior attempts including the s469 author-refused
trivial-`Empty` closure and the s606 build-queue reclassification (named referent:
`lcqft_to_hkTheory_recovery` bridge + Lorentzian-metric layer on `GlobHypSpacetime`).
Per the masked-orphan rule, redirected to the genuine continuation the carry-forward
had requested ×5 across sessions 636–645: **the momentum operator `P = F⁻¹QF`**,
unblocked by s645's recon discovery that Mathlib carries the `L²` Fourier transform
as a unitary (`MeasureTheory.Lp.fourierTransformₗᵢ`).

**Outcome:** 1/1 landed. Two new sorry-free, axiom-clean modules (573 lines):
the in-house **unitary-conjugation spectral transport** for unbounded operators, and
the **momentum operator with its full spectral picture** — `σ(P) = ℝ` purely
continuous, self-adjoint, closed, no eigenvectors, `σ(P) = σ(Q)`. The momentum file
built on its **first try**; the conjugation module took 4 small fix-iterations.
A concurrent s646 lane separately ran a 94-agent reliability audit (heartbeat 340);
this journal covers the proof lane.

## What we proved

### `UnitaryConjugation.lean` (~430 lines, sorry-free, axiom-clean)

The missing general lever: conjugation `eTe⁻¹` of an `UnboundedOperator H` by a
`LinearIsometryEquiv e : H ≃ₗᵢ[ℂ] K`, with every spectral invariant transported.
Mathlib carries `LinearEquiv.conj` only on bare `Module.End` — nothing for
unbounded operators — so this is genuinely new in-house mathematics (the unbounded
sibling of s606's bounded `spectrum_conjL`).

- `conjugate` — domain is `D(T).comap e⁻¹` (membership **definitional**: the comap
  trick from the s646 probe), action `x ↦ e (T (e⁻¹ x))`. ~30 lines.
- `conjugate_graph` + `conjugate_conjugate_symm` — the graph maps by `e × e`, and
  conjugating by `e` then `e⁻¹` is the identity (via `UnboundedOperator.ext` on
  graphs). The involution **halves the proof burden**: each one-directional subset
  lemma yields the reverse inclusion for free.
- `conjugate_pointSpectrum`, `conjugate_resolventSet`, `conjugate_spectrum` —
  eigenvectors transport by `e`; the bounded resolvent conjugates to
  `e ∘L R ∘L e⁻¹`; `ρ` and `σ` are unitary invariants. The resolvent direction is
  done **once** as `resolventSet_subset_conjugate`, reversed by the involution.
- `conjugate_range_shiftByScalar` + `dense_image_iff` +
  `conjugate_surjective_shiftByScalar_iff` → `conjugate_continuousSpectrum`,
  `conjugate_residualSpectrum` — the full spectral decomposition transports
  component-by-component.
- `conjugate_isClosed_iff` — closedness via `Homeomorph.isClosed_image` on the
  product homeomorphism.
- `conjugate_mem_adjointDomain_iff` + `conjugate_isSymmetric` +
  `conjugate_isSelfAdjoint` — the Riesz-witness adjoint domain maps by `e`
  (`inner_map_map` both ways), and the `Classical.choose` adjoint action is pinned
  by density against the conjugated symmetry — the third deployment of the s644
  choose-pinning pattern.

### `MomentumOperatorSpectrum.lean` (~140 lines, sorry-free, axiom-clean, first-try build)

`momentumOperator := conjugate F⁻¹ positionOperator` with
`F = Lp.fourierTransformₗᵢ ℝ ℂ` — Reed-Simon's *definition* of momentum (Methods I,
VIII.3). Seven theorems, all pure transport:

- `momentumOperator_spectrum` — `σ(P) = {z | z.im = 0} = ℝ`.
- `momentumOperator_pointSpectrum_empty` — no eigenvectors: the plane wave
  `e^{2πipx}` is not in `L²`, exactly as `|x⟩` is not.
- `momentumOperator_isClosed`, `momentumOperator_isSelfAdjoint`.
- `momentumOperator_continuousSpectrum` — `σ_c(P) = ℝ`: **purely continuous**.
- `momentumOperator_spectrum_eq_positionOperator_spectrum` — `σ(P) = σ(Q)`: the
  unitary equivalence of the canonical conjugate pair, literal in the kernel.

`#print axioms` on all headline theorems: `[propext, Classical.choice, Quot.sound]`
— no `sorryAx`, no physics axiom, no Nelson.

**Honesty boundary, named in-module:** what landed is the *spectral* momentum
operator. The derivative characterization `P = (2πi)⁻¹ d/dx` on `H¹(ℝ)` (i.e.
`𝓕(f')(ξ) = 2πiξ·𝓕f(ξ)` at the `L²`-domain level) is NOT proven — the docstring
declares it future work (charter Layer 2; Mathlib's `FourierTransformDeriv` covers
the Schwartz level). Under Mathlib's `e^{-2πixξ}` convention the operator is `p̂`
in `ℏ = 1/(2π)` normalization; the spectral content is normalization-independent.

## What we advanced but didn't complete

- The derivative characterization of `P` (above) — deliberately out of scope,
  named as the next genuine wall rather than half-attempted.
- `conjugateMk_surjective` is proven but not yet exploited: a full
  `D(T) ≃ₗ D(eTe⁻¹)` domain `LinearEquiv` would make future transports (e.g.
  spectral-measure conjugation, charter Layer 1's `T = ∫λ dE` closure) one-liners.

## What worked / what didn't

**Worked:**

- **The hb339 disprove-the-estimate probe, as a first move.** Three `#check`
  probes (the Fourier unitary at the exact space; the comap conjugation shape; the
  three transport levers) all passed on their first elaboration, converting a
  "multi-session larger build" narrative into a transcription job before any
  pricing was committed.
- **The comap-domain trick.** Defining the conjugated domain as
  `D(T).comap e⁻¹` (not `map e`) makes membership `Iff.rfl` and lets `⟨e.symm ↑x, x.2⟩`
  elaborate with zero glue — the single highest-leverage design decision in the file.
- **The involution as a proof-budget halver.** Proving
  `conjugate e.symm (conjugate e T) = T` once (graph-level, ~9 lines) turned every
  hard one-directional lemma (notably the bounded-resolvent transport) into both
  inclusions.
- **Authoring inline in `main`** (hb339's lesson): no worktree delegation; the
  concurrent audit lane never touched the Lean lane, and leaf rebuilds were ~2 s.

**Didn't:**

- Bare `simp` on the `Subtype.ext` coercion goals in `map_add'`/`map_smul'` left
  residue; term-mode `Subtype.ext (map_add e.symm _ _)` (defeq through the
  submodule instance path) was the clean fix.
- A doubled `.symm` in the eigenvector transport — the build error's type
  printout located it instantly.
- `omit T in` placed *after* the docstring — the s634 "open/omit-before-docstring"
  gotcha, hit again despite being in memory. Recognition was instant (the memory's
  honest function: fast diagnosis, not prevention — heartbeat 329's point).

**Rejected alternative:** proving both directions of every spectral transport
directly (no involution). Rejected because the resolvent's bounded-inverse
direction is the one genuinely heavy proof — doing it twice with `e` and `e.symm`
roles swapped would have doubled the file's hardest section for zero content.

## Proof patterns discovered

- **Comap-domain conjugation** (reusable): when transporting a domain-carrying
  structure along an equivalence, define the new domain by `comap e.symm` rather
  than `map e` — membership becomes definitional, and the packing direction gets a
  dedicated `conjugateMk` + `_mk` transport lemmas. Key lemmas:
  `Submodule.comap`, `LinearIsometryEquiv.apply_symm_apply`.
- **Involution-halving**: for any construction `C e` with
  `C e.symm (C e T) = T` provable cheaply (graphs + `ext`), prove subset/forward
  lemmas once and derive equalities by applying them at `(e, T)` and
  `(e.symm, C e T)`. Applies to any conjugation/transport family.
- **Choose-pinning by density, third deployment** (s644 `ofLinearPMap_isSelfAdjoint`
  → s645 `unbdMulUO` → s646 generic conjugation): any two characterizations of an
  adjoint action agree by `Dense.eq_of_inner_left` against `choose_spec` + a
  symmetry identity. Now confirmed portable across abstraction levels.

## Difficulty calibration

- `momentumOperator_continuousSpectrum`: rated MEDIUM (carry-forward: "a larger
  build, multi-session"), actually EASY — 7 theorems of pure transport, ~140
  lines, **first-try build** — because every hard part was prepaid by the
  conjugation module and the s635–s645 position arc.
- `conjugate_isSelfAdjoint`: rated the hardest piece of the transport module
  (Classical.choose agreement across formalisms), actually MEDIUM-EASY — the s644
  choose-pinning pattern applied verbatim one abstraction level up; ~20 lines.
- `conjugate` (the construction itself): rated trivial, actually EASY — the only
  spot with real fix-iterations (Subtype coercion residue in `map_add'`/`map_smul'`;
  term-mode `Subtype.ext` was the fix), a reminder that "definitional" designs
  still pay a small toll at the instance-path level.
- Arc-level: 4th consecutive over-estimate (s644: rated 220 lines, actually 76;
  s645: rated 150, actually 55; s645 bridge: rated multi-session, actually
  same-session; s646: rated multi-session, actually one sitting). Narrated cost
  tracks *unknownness* (unverified lemma names, unchecked type matches), not
  mathematics — and a 5-minute probe collapses it.

## Literature

- M. Reed, B. Simon, *Methods of Modern Mathematical Physics I: Functional
  Analysis*, Academic Press (1980), §VIII.3 — the momentum operator defined as the
  Fourier conjugate of position; unitary equivalence of unbounded operators;
  multiplication operators as the model self-adjoint operators.
- M. Doll, *Formalizing Schwartz functions and tempered distributions*,
  [arXiv:2510.24060](https://arxiv.org/abs/2510.24060) (2025) — the Mathlib
  formalization this session's `Lp.fourierTransformₗᵢ` rests on: first
  tempered-distributions formalization in any proof assistant, proving the Fourier
  transform extends to a linear isometry on `L²` (Plancherel). Verified via
  WebSearch this session; the Mathlib-side API is
  [`Mathlib.Analysis.Distribution.FourierSchwartz`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/FourierSchwartz.html)
  + `Mathlib.Analysis.Fourier.LpSpace`.
- J. von Neumann, *Die Eindeutigkeit der Schrödingerschen Operatoren*, Math. Ann.
  104 (1931) 570–578 — the Stone–von Neumann theorem: the (Q, P) Weyl pair is
  unique up to unitary equivalence; this session's `σ(P) = σ(Q)` is the spectral
  shadow of that equivalence, formalized.

## Formalization insights

- **Lean forced precision on what "momentum" means.** The physics definition
  (`-iℏ d/dx`) and the rigorous definition (Fourier conjugate of `Q`) coincide
  only after a theorem this library does not yet have. The type system would not
  let the two be conflated: the module had to *choose* the Fourier-conjugate
  definition and document the gap — which is exactly Reed-Simon's order of
  presentation, rediscovered under duress.
- **Surprising:** the entire conjugation module needed no measure theory, no
  Fourier analysis, and no concrete space — pure Hilbert-space geometry. The
  momentum operator's spectrum is established by a file that never mentions
  an integral. All analysis was prepaid by s635–s645 on the position side.
- **The `unusedSectionVars` linter caught real overgenerality**: `dense_image_iff`
  needs no completeness — it holds for any isometry equivalence of normed spaces.
  The `omit` annotation documents that sharpness.

## In plain language
Picture two dials on two very different-looking machines, linked by a perfectly faithful gearbox that relabels every setting without ever stretching or squashing anything (it preserves every distance and angle, like a rigid rotation that never changes an object's weight). Because the translation is distortion-free, the complete range of readings one dial can show must exactly match the other's range, even when the second dial has no markings you can read off it directly. This session built that distortion-free gearbox for the abstract operators of quantum mechanics, then used it to read the momentum operator's full range of values (the entire number line, smoothly filled with no single locked-in settings) straight off the already-readable position operator, because the Fourier transform is exactly such a faithful relabeling that links the two.
Analogy confidence: 84/100

## How this connects to the mass gap

Charter Layer 1 (unbounded spectral theory) exists to support the spectral theorem
`T = ∫ λ dE(λ)`, whose content is precisely that **every self-adjoint operator is
unitarily equivalent to a multiplication operator**. This session built the
"unitarily equivalent" half of that sentence as reusable mathematics: the transport
theorems are the exact lemmas by which spectral facts proven for multiplication
operators (the s635–s645 chapter: `σ(M_φ) = essRange φ`, the gapped toy
`σ = {0} ∪ [Δ,∞)`) will be carried to operators *presented* abstractly — which is
the only form the Yang-Mills Hamiltonian will ever take. The momentum operator is
the first non-trivial client: an operator nobody can read a symbol off directly,
whose spectrum is nonetheless now kernel-checked because a unitary connects it to
one whose symbol is visible. That inference shape — spectrum via unitary
equivalence to a multiplication operator — is the spectral theorem's road, walked
end-to-end on the canonical example.

## What should happen next

1. **The derivative characterization** `P = (2πi)⁻¹ d/dx` on `H¹(ℝ)` — the named
   honest gap. Route: Mathlib's `SchwartzMap.fourierTransformCLM` +
   `FourierTransformDeriv` give `𝓕(f') = 2πiξ·𝓕f` on the Schwartz core; the work
   is identifying the maximal domain (charter Layer 2 adjacency). Probe the wall
   first — the 4-for-4 over-estimation rate says it may be smaller than it reads.
2. **Domain `LinearEquiv` upgrade** — promote `conjugateMk` (+ its surjectivity)
   to `D(T) ≃ₗ[ℂ] D(eTe⁻¹)` and use it to transport the *spectral measure* once
   Layer 1's `T = ∫λ dE` closes. Small, self-contained.
3. **Or branch for variety** — the still-uncovered `Validation/` frontier channels
   (NANOGrav PTA / CMB B-modes / neutron-interferometry EP) with a genuine
   prediction-bound + falsifier, per CLAUDE.md Next Priority.

Previous prediction calibration: s645's carry-forward predicted the momentum
operator was "more reachable than assumed" and that the build was "the conjugation
spectral lemma, not the transform" — **both exactly right**. Its residual framing
("a larger build") was the part the probe deleted.

New prediction: the `H¹` derivative characterization is one focused session, not
the multi-session build it reads as — the Schwartz-level identities already exist
in Mathlib, and the remaining gap is a density/closure argument of the same shape
this arc has landed four times.

## Open questions

- Is `conjugate` functorial enough to deserve composition lemmas
  (`conjugate (e₂ ∘ e₁) T = conjugate e₂ (conjugate e₁ T)`)? Cheap if a third
  client appears; decoration until then.
- The momentum operator under *dilations*: `σ(c·P)` via conjugation by the
  dilation unitary would give the scaling-covariance of the free spectrum — is
  that a useful Validation-layer bridge (Heisenberg-pair scaling)?

## Sorry status changes

None — 16 open / 814 done unchanged. This session's output is **new sorry-free
infrastructure** (13 + 8 new sorry-free declarations across two files), not a
closure of a tracked sorry. The phantom #1 (`haagKastler…`) received its 4th
attempt-log entry (verification, fail, named referent unchanged) without a swing,
per the masked-orphan rule.

## Session audit (22 dimensions)

`make session` opened 10G/0Y/0R freshness, integrity 14/22 PASS · 5 warnings ·
1 critical (signature-drift baseline noise: "no drift detected"), build clean.
Both new modules carry `assert_no_sorry` guards (13 + 7); full `lake build`
(8605 jobs) green; `#print axioms` kernel-clean on all headline theorems.

## Files modified

```
PhysProof.lean                                            |   2 +
PhysProof/Analysis/UnboundedOperator/MomentumOperatorSpectrum.lean | 142 +++ (new)
PhysProof/Analysis/UnboundedOperator/UnitaryConjugation.lean       | 429 +++ (new)
heartbeats.md (341 + concurrent lane's 340)               |  40 +
JOURNAL/session-646.md, session-646.svg, session-646.mobile.svg (new)
```

## Activity log highlights

- `strategy` 10:46 — probe-first plan declared (3 elaboration probes before pricing)
- `discovery` 10:47 — all 3 probes pass first try; "multi-session" story deleted
- `proved` 10:57 — `momentumOperator_continuousSpectrum` landed, axiom-clean
- `milestone` 10:57 — `UnitaryConjugation.lean` sorry-free
- `calibration` 10:57 — 4th data point in the over-estimation pattern
- `connection` 10:57 — choose-pinning pattern's third deployment
