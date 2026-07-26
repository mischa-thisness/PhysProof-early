# Session 738 (autonomous-loop track) — Stage 1a of the spectral general-case program

> **Concurrency note.** Session number 738 was shared by two instances: a
> user-*directed* all-papers accuracy audit (which owns `JOURNAL/session-738.md`,
> heartbeats 461–462, and the session lifecycle) and this *autonomous-loop*
> track (Stage 1a of the spectral supersession program). Both committed to `main`
> with cleanly interleaving commits (`fde959dae` sits between the directed
> waves 2 and 3). Per AUTONOMY invariant #7 this record is filed under a distinct
> name rather than overwriting the directed session's journal — see the
> "concurrency checkpoint" section at the end.

## Goal
Open Stage 1 of the spectral general-case program (banked s733,
`META/spectral-general-case-program-2026-07-23.md`): construct the bounded
self-adjoint spectral projection-valued measure at **Borel grade** via the
continuous functional calculus and the Riesz–Markov–Kakutani representation
theorem, as the honest replacement for the existence half of
`spectralPVM_exists_axiom`. That axiom is not the textbook spectral theorem —
the s733 recon proved it is unprovable in ZFC and false under CH at
continuous-spectrum instances, because the all-sets `ProjectionValuedMeasure`
structure over-quantifies `proj` over *arbitrary* subsets (a representing
all-sets PVM for multiplication-by-coordinate on L²[0,1] would extend Lebesgue
measure to every subset; Banach–Kuratowski 1929 / Ulam 1930). Stage 0 (s736)
built `BorelPVM` — the additive parallel structure whose `proj` takes a
`MeasurableSet` witness. This session builds the machinery that will produce
such a `BorelPVM` from a bounded self-adjoint `T`. Strategy going in
(pre-registered before any Mathlib archaeology): diagonal Riesz–Markov measures
`μ_v` → polarization form → Lax–Milgram operator → `cfc_mul` multiplicativity →
strong `stepApprox` tie. Pre-registered risk: RMK API shape (C_c vs C(compact)),
an *interface* risk.

**Outcome:** Stage 1a landed — the diagonal-measure engine layer of Stage 1,
sorry-free and axiom-clean (`propext`/`Classical.choice`/`Quot.sound` only), in
a new 475-code-LOC module + 4 bundle lemmas in PVMBridge. The full supersession
(`boundedBorelPVM_tie`) is not yet claimed; the form→operator→tie is Stage-1
session 2. 0 false statements, 0 restructures, 12 `assert_no_sorry` certificates.

## What we proved
New file `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean`
(475 code LOC, 606 total), namespace `PhysProof.RMKSpectral`:

- `diagFunctionalAux` / `diagPLM` / `diagMeasure` — the diagonal spectral
  measure of a state `v`. The functional `f ↦ Re⟨v, f(T)v⟩` on `C_c(ℝ,ℝ)` is
  ℝ-linear (via `cfcApply_add`/`cfcApply_smul`) and **positive** by the √f·√f
  trick: for `0 ≤ f`, `f(T) = (√f)(T)∘(√f)(T)` through `cfc_mul`, so the
  sandwich is `‖(√f)(T)v‖² ≥ 0` — no operator-order instances needed. Bundled
  as a `PositiveLinearMap` and fed to Mathlib's `RealRMK.rieszMeasure`, giving
  `diagMeasure_integral : ∫ f dμ_v = Re⟨v, f(T)v⟩`. ~90 lines.
- `diagMeasure_univ : μ_v(ℝ) = ‖v‖²` — total mass. Support is controlled via a
  Urysohn cutoff `χ ≡ 1` on `closedBall(0, ‖T‖+1) ⊇ σ(T)`, whose calculus value
  is `χ(T) = 1(T) = I` (because `χ = 1` on the spectrum, `cfcApply_congr`); the
  complement vanishes by inner regularity (`IsOpen.exists_lt_isCompact` +
  `rieszMeasure_le_of_eq_one`, with any off-spectrum plateau killed by the
  calculus). Lower bound via `le_rieszMeasure_tsupport_subset`. ~110 lines
  including `diagMeasure_compl_closedBall` and the `IsFiniteMeasure` instance.
- `engine_eq` / `engine_add` / `engine_toReal` — the **uniqueness engine**.
  Finite Borel measures on ℝ agreeing on every `∫ f`, `f ∈ C_c`, are equal
  (`Measure.ext_of_integral_eq_on_compactlySupported`; finiteness supplies
  `Regular`). The 2-vs-2 signed form `μ₁+ρ₂ = ρ₁+μ₂` is the formalization-safe
  carrier of `μ₁−μ₂ = ρ₁−ρ₂`, with a `toReal` corollary evaluating the signed
  masses at every set. ~55 lines.
- `re_inner_cfc_pair` / `im_inner_cfc_pair` — polarization: the `(x±y)` and
  `(x∓iy)` diagonal sandwich differences recover `4·Re⟨x,f(T)y⟩` and
  `4·Im⟨x,f(T)y⟩`, via `inner_cfc_conj` (self-adjoint conjugate bridge). ~50 lines.
- `diagMeasure_parallelogram`, `diagMeasure_smul` (|c|²-homogeneity),
  `diagMeasure_real_homog` (the real-scalar homogeneity ladder) — the diagonal
  **measure laws**, each proved through the engine plus per-test-function
  inner-product algebra. ~80 lines.

PVMBridge.lean: +4 reusable bundle lemmas `cfcApply_smul` / `cfcApply_congr` /
`cfcApply_zero` / `cfcApply_one` (28 LOC), mirroring the existing
`cfcApply_add`/`cfcApply_mul`.

## What we advanced but didn't complete
The **supersession itself** — `boundedBorelPVM_tie` in the statement shape of
`spectralPVM_exists_axiom` — is not yet proved. It needs, in order: (1) the
sesquilinear form `B_S(x,y)` as the polarization of the four diagonal *masses
at a set* `μ_·(S)`, with sesquilinearity from the measure laws landed this
session (Jordan–von Neumann additivity from `diagMeasure_parallelogram`,
ℂ-homogeneity from `diagMeasure_smul` + `diagMeasure_real_homog`); (2) the
projection `E(S)` via `InnerProductSpace.continuousLinearMapOfBilin`
(Lax–Milgram — probe-validated this session); (3) multiplicativity
`E(S∩U)=E(S)E(U)` via the engine applied twice through `cfc_mul`; (4)
σ-additivity inherited from the diagonal measures; (5) the strong tie
`‖(S_n−T)x‖² = ∫(s_n(t)−t)² dμ_x ≤ 4⁻ⁿ‖x‖²`. All five are session 2; the
machinery they consume is now in place and certified.

## What worked / what didn't
- **The RMK toolkit was richer than banked.** The bank (§3 D11) assumed the
  uniqueness engine would be a hand-built cutoff + `HasOuterApproxClosed`
  argument; the pinned Mathlib (`RieszMarkovKakutani/Real.lean`) already ships
  `Measure.ext_of_integral_eq_on_compactlySupported` — two regular measures
  agreeing on all `C_c` integrals are equal — so the engine was *free*. This is
  the second consecutive stage where the drawer held more than the recon
  cataloged.
- **The √f·√f positivity trick avoided the operator-order rabbit hole.** I never
  needed `StarOrderedRing` or `0 ≤ f(T)` as an operator inequality; factoring
  `f = √f·√f` and using `cfc_mul` turns positivity into `‖·‖² ≥ 0`, pure norm.
- **Two interface walls, both matching the pre-registered risk KIND.** (a) The
  s696 gotcha bit again: my `inner_real_smul` helpers assumed
  `IsScalarTower ℝ ℂ H`, which an abstract ℂ-inner-product space lacks; fixed by
  the Semigroup.lean idiom `instance : IsScalarTower ℝ ℂ H := IsScalarTower.complexToReal`.
  (b) Raw `cfc_smul`/`cfc_one`/`cfc_congr`/`cfc_const_zero` fail to synthesize
  `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint` in my file even
  though the predicate is concrete — the instance resolves only in PVMBridge,
  where the `CStarAlgebra (H →L[ℂ] H)` instance is *declared*. Both are
  interface-kind, exactly the pre-registered risk category — zero *mathematical*
  walls this session.
- **Rejected:** working the polarization form directly at the operator level
  (would re-derive sesquilinearity from scratch); chose measure-at-a-set
  polarization so the measure laws do the sesquilinear work. Also rejected
  routing off-diagonal through a `ComplexMeasure` object (BorelPVM already has
  that shape; here I only need the four real diagonal measures, so the lighter
  polarization-pair form suffices).

## Proof patterns discovered
- **Diagonal-measure-via-RMK positive functional.** To build a spectral measure
  from a bounded self-adjoint `T` and state `v`: bundle `f ↦ Re⟨v,f(T)v⟩` as a
  `PositiveLinearMap` (positivity by the √f·√f / `cfc_mul` factorization),
  hand to `RealRMK.rieszMeasure`; the representation `∫ f dμ = Re⟨v,f(T)v⟩` is
  then Mathlib's `integral_rieszMeasure`. Reusable for any CFC-carrying operator.
- **The 2-vs-2 signed uniqueness engine.** A signed measure identity `μ₁−μ₂ =
  ρ₁−ρ₂` is unprovable directly (measures aren't a group), but the additive form
  `μ₁+ρ₂ = ρ₁+μ₂` IS a measure equation and follows from
  `∫f dμ₁ + ∫f dρ₂ = ∫f dρ₁ + ∫f dμ₂` for all `C_c f` via
  `ext_of_integral_eq_on_compactlySupported`; a `toReal` corollary then recovers
  the signed set-wise identity. Every diagonal measure law this session used it.
- **Bundle-lemma-in-the-declaring-file for instance-sensitive raw lemmas.** When
  a raw Mathlib lemma (`cfc_smul`, …) needs a typeclass instance that resolves
  only in the file where the `instance` is *declared* (here `CStarAlgebra
  (H →L[ℂ] H)` in PVMBridge), wrap it as a bundled lemma in *that* file
  (`cfcApply_smul`) and route downstream files through the wrapper. The wrapper
  compiles in the resolving context; the caller never re-synthesizes.
- **Support control by Urysohn cutoff + inner regularity.** To show a Riesz
  measure has total mass `Λ(χ)` where `χ ≡ 1` on the support: bound `μ(ball)`
  above by `rieszMeasure_le_of_eq_one`, bound `μ(univ)` below by
  `le_rieszMeasure_tsupport_subset`, and kill `μ(ballᶜ)` by inner regularity
  (`IsOpen.exists_lt_isCompact`) against off-support plateaus the calculus zeroes.

## Difficulty calibration
- `spectral_general_case_stage1`: rated (bank) (ii) 700–1100 code LOC / 1.5–2.5
  sessions for the whole Stage 1 — session 1 delivered ~503 code LOC of the
  diagonal-measure layer (the mid-stage checkpoint), tracking the **(ii)
  archaeology column**, on schedule. The risk-KIND prediction (interface, not
  math) held exactly: both walls were plumbing (IsScalarTower + CFC instance
  context), zero measure-theory walls.
- RMK uniqueness engine: rated (bank) "hand-build via cutoff + HasOuterApproxClosed",
  actually FREE — Mathlib `ext_of_integral_eq_on_compactlySupported` shipped it.
- `diagMeasure_compl_closedBall`: rated medium (inner-regularity fiddle), actually
  medium — the `InnerRegularWRT` application form (`.innerRegular hU 0 hpos`) and
  the plateau-kills-off-spectrum argument were both routine once the API was found.

## Literature
**Riesz–Markov–Kakutani representation theorem** — F. Riesz (1909, *C. R. Acad.
Sci. Paris*) for `[0,1]`; Markov (1938) and Kakutani (1941) for general locally
compact spaces. Our construction uses the Mathlib formalization
`MeasureTheory.Integral.RieszMarkovKakutani.Real` (`RealRMK.rieszMeasure`,
`integral_rieszMeasure`, `Measure.ext_of_integral_eq_on_compactlySupported`),
which represents positive linear functionals on `C_c(X,ℝ)` as integration
against a regular Borel measure. Reference: Rudin, *Real and Complex Analysis*
(1987), Ch. 2.

**Bounded spectral theorem (PVM form)** — Reed & Simon, *Methods of Modern
Mathematical Physics* Vol. I, Thm VII.7–VII.8; Birman & Solomyak, *Spectral
Theory of Self-Adjoint Operators*, Ch. 5. The Riesz–Markov route (dualizing
`f ↦ ⟨v,f(T)v⟩` on continuous `f`) is the standard construction; what our
formalization forced is that the resulting object lives only at Borel grade.

**The independence result** — Banach & Kuratowski, *Sur une généralisation du
problème de la mesure*, Fund. Math. 14 (1929); Ulam, *Zur Masstheorie in der
allgemeinen Mengenlehre*, Fund. Math. 16 (1930). These are why the supersession
target is Borel-grade, not a discharge of the all-sets axiom.

## Formalization insights
**(a) What Lean forced us to be precise about:**
- **A typeclass instance can be available yet unresolvable across a file
  boundary.** `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint` is
  *derivable* from the `CStarAlgebra (H →L[ℂ] H)` instance, and that instance is
  imported — yet raw `cfc_*` lemmas fail to synthesize it in a downstream file
  while PVMBridge's own `cfcApply` (which bakes the instance in at its compile
  site) works fine. The textbook says "apply the functional calculus"; Lean says
  "the functional calculus is only *addressable* where its algebra instance was
  declared." The fix (bundle lemmas in the declaring file) is invisible in any
  analysis text.
- **Real scalars on a complex Hilbert space are not free.** `t • w` for `t : ℝ`,
  `w : H` needs `Module ℝ H` (present via restriction) but relating it to
  `(↑t:ℂ) • w` needs `IsScalarTower ℝ ℂ H`, which is *not* a global instance for
  an abstract `InnerProductSpace ℂ H`. Physicists write `t|ψ⟩` without a second
  thought; the type system demands the tower be supplied.

**(b) What was revealing:**
The deepest insight is the one Stage 0 recorded and this session *acts on*: the
object the spectral theorem produces is a **measure**, and a measure lives on a
σ-algebra by construction — `Measure.ofMeasurable`, `RealRMK.rieszMeasure`, and
every Mathlib measure API only ever ask for `MeasurableSet` witnesses. The
all-sets axiom asked for `proj` on *arbitrary* sets, a demand no measure-valued
construction can meet. So the Borel grade is not a weakening we chose — it is
the grade the mathematics *is*, and the RMK machinery lands there automatically.
The over-quantification was never reachable by any honest construction; the
supersession is the construction confessing where it actually lives.

## In plain language
To read a quantum operator's hidden spectrum of energies, you don't crack it
open — you play it every smooth test tone and write down one number per tone:
how much energy the operator gives back in a given state. That table of
tone-versus-energy is exactly the input to a century-old instrument, the
Riesz–Markov theorem, which converts it into a genuine distribution — a real,
finite cloud of energy spread over the spectrum, whose total weight is the
state's own size. This session built that table-to-distribution machine and
proved the distribution it makes is honest: finite, total-mass-‖v‖², supported
only where the operator's energies actually are, and reconstructible for
overlaps (off-diagonal readings) from four straight readings by the
parallelogram rule. What's still open is the last knot — turning the
distribution back into the yes/no filters "is the energy in region S?" — which
is next session's work.

Analogy confidence: 84/100
Breaks down where: "how much energy the operator gives back" is really
`Re⟨v,f(T)v⟩`, a signed quadratic form that can go negative for signed test
tones — it is not a physical power reading; and the "distribution" is a measure,
so it only answers for surveyable (measurable) regions, which is precisely the
over-quantification the Borel grade repairs.

## How this connects to the mass gap
The spectral theorem for self-adjoint operators is Layer 1 of the Yang-Mills
construction charter — the vocabulary in which *every* later layer is stated
(Stone's theorem, the energy-momentum spectrum condition, the Wightman
positivity-of-energy axiom). Yang-Mills' mass gap is literally a statement about
the spectrum of the Hamiltonian: a gap `(0,Δ)` empty of spectrum above the
vacuum. To state that honestly you need the Hamiltonian's spectral measure to
*exist* as a genuine object, not as an axiom that turns out to be unprovable in
ZFC. Session 738 builds the machine that produces that object at the grade where
it is real. Concretely, the s738 narrative flagged that the weakest-scored
declarations in the whole library — `yang_mills_existence_and_mass_gap`,
`OS_reconstruction`, `cpt_theorem` at trust 4.1 — are the ones threaded by the
all-sets spectral axiom family; the supersession program is, mechanically, the
trust-factor repair program for the Clay-class apex. Today's diagonal-measure
engine is the first load-bearing brick of that repair. The It-from-Bit kernel
hiding inside: the whole reconstruction is *sampling* — the operator is
recovered from countably many test-function readings, a spectrum distilled from
a table of numbers, which is Wheeler's "it from bit" for the continuous
observable itself.

## What should happen next
Stage-1 session 2 (the tie): build `B_S(x,y)` = polarization of the four
`μ_·(S)`, prove it bounded sesquilinear from this session's measure laws, package
`E(S)` via `continuousLinearMapOfBilin`, prove `E(S)` is an orthogonal projection
+ multiplicative (`cfc_mul` through the engine) + σ-additive, then the strong
`stepApprox → T` tie via the `∫(s_n−t)² dμ_x ≤ 4⁻ⁿ` estimate. Deliver
`boundedBorelPVM_tie` in the `spectralPVM_exists_axiom` statement shape — the
actual supersession, with the positive/negative `assert_uses_axiom_matching`
controls the bank §7 mandates. **Prediction (calibration hook):** the tie lands
in ≤ 2 more dedicated sessions; if it walls, the wall is the bounded-sesquilinear
`mkContinuous₂` norm bound for `B_S` (an interface fit), not the measure math —
watch whether the interface-not-math risk KIND holds a fourth time.

## Open questions
- Does `E(S)` being an *orthogonal* projection (not just idempotent) need a
  separate positivity argument, or does it fall out of `B_S` being a positive
  form on the diagonal? (Leaning: the diagonal `B_S(x,x) = μ_x(S) ≥ 0` gives
  self-adjoint + positive; idempotence needs the `cfc_mul` multiplicativity.)
- Is the `stepApprox` tie cleaner over `μ_x` (this session's diagonal measure)
  directly, or does it need the constructed `E` first? The estimate
  `∫(s_n−t)²dμ_x` only uses `μ_x`, suggesting the tie may not need the full `E`.

## Concurrency checkpoint (why this iteration paused rather than cycled)
A user-directed all-papers accuracy audit was running as session 738 in
parallel and is *live* (it committed heartbeat 462 at 14:27:59, moments after my
Stage-1a commit). It owns `JOURNAL/session-738.md`, heartbeats 461–462, and the
session lifecycle. Per the s714 concurrent-committer precedent and AUTONOMY
invariant #7, the autonomous-loop track checkpoints rather than clobbers: the
Stage-1a code is committed and build-clean at the directed session's HEAD, this
record is filed under a distinct name, and the loop does **not** run
`session-loop.sh resume` (which would collide with the directed session's
lifecycle management and the monotonic heartbeat gate). The loop should resume on
a fresh session number once the directed session releases the lifecycle.

## Sorry status changes
No change to the open-sorry pool (8 open, unchanged): this iteration added a new
sorry-free module and 4 sorry-free bundle lemmas. Genuine count +~24
declarations, 0 new sorry, 0 new axiom (headliners depend only on
`propext`/`Classical.choice`/`Quot.sound`).

## Files modified
- `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean` (new, 606 LOC)
- `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` (+28 LOC: 4 bundle lemmas)
- `PhysProof.lean` (+1 import)
- `JOURNAL/session-738-spectral-stage1a.{svg,mobile.svg}` (session artwork)
