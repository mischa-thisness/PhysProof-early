# s1062: the documented meaning of `WickTwoPointCompatible` is false at the free field

**Task:** `claude-wick-two-point-intended-reading-2026-11-16` (session 1062, Claude Code worker
(Opus 5.5)), branch `claude/wick-two-point-intended-reading-2026-11-16`, base `d1e7780fc`.
**Informs decision:** `s920-ostheory-test-function-restatement` (status `open`;
`JOURNAL/continuity/19e19ad1-8f5d-4a8b-92d5-893fbd83f0a0.json`; its planning revision is
`JOURNAL/continuity/eac54f0f-d7f1-432a-a823-6e36cb37dc50.json`). It also tests the proposed fix of
audit finding `U49__audit-006` (`META/audit-2026-09-03/raw/findings/U49__audit.jsonl`, verdict in
`META/audit-2026-09-03/raw/verdicts/U49__audit.jsonl`).
**Kind:** META evidence. No in-tree statement, axiom, sorry, count, label or record changes.
**Root import:** none.

## The question

`PhysProof/Physics/QFT/Constructive/WickRotation.lean` declares

* `opaque WickTwoPointCompatible (wightman) (os) : Prop` (line 192), documented as
  "`S₂(τ, x) = W₂(-iτ, x)` for `τ > 0`, the analytic continuation of the Wightman 2-point function
  into Euclidean signature";
* `axiom WickTwoPointCompatible.placeholder` (line 200), asserting it for **every** pair;
* `structure WickRotation` (line 220), whose only field `twoPointCompatible` (line 234) defaults to
  that axiom (line 235).

The placeholder is listed in `PhysProof/Axioms/MathLibDebt.lean` (line 1485). Can it retire by
replacing the opaque with its documented meaning? `OSTheory` collapses (s920,
`OSTheoryCollapse.lean`): every `OSTheory` is `trivialOSTheory` and `S₂ ≡ 0`. This package proves
what that does to every reading of the docstring, to the audit's proposed fix, and what the
Schwartz-domain layer (the setting of the s920 repair) does instead.

## Premise checks (done before writing)

* Lines 192, 200, 234–235 of `WickRotation.lean` verified on base `d1e7780fc`.
* `#check @WickRotation` shows `... → WightmanTheory FieldIndex H → OSTheory → Prop`:
  the structure is a `Prop` (one `Prop` field), so "inhabited" means "provable". The work item
  said "inhabited"; the theorem here is `WickRotation w os` itself.
* `OSTheoryCollapse.OSTheory_schwinger_eq_zero` (`OSTheoryCollapse.lean:161`) is pure kernel and
  is the only fact about the Euclidean side used on the legacy layer.
* The audit text uses `timePoint`, which does not exist in the tree. It is defined here as the
  Euclidean point at time `τ` and spatial origin.
* The tractability note pointed at the one-particle formula
  (`FreeScalarSchwartzTie.integral_scalarPVMMeasureB_oneParticle`, line 254). The route used here
  is more general: positivity of `⟨v, e^{-τ max(H,0)} v⟩` holds for **every** nonzero vector of
  **every** Borel PVM (strictly positive integrand, total mass `‖v‖² > 0`), so the one-particle
  formula was not needed. `heat_re_le` (line 686) is used in the Schwartz negative control;
  `FreeScalarComplexTimeCorrelation.correlation_imaginary` (line 259; the future-tube file's
  `correlation_imaginary` at line 557 delegates to it) is used for the continuation bridge.
* In-house search: no in-tree theorem states positivity of `spectralLaplaceB` /
  `schwingerTwoPointB` at `τ > 0`, the iff with `isNontrivial`, or anything about the audit's
  form. The nearest in-tree results are `FreeScalarEuclideanDecay.oneParticle_control` and
  `FreeScalarComplexTimeCorrelation.oneParticle_control`: for one free-field one-particle vector,
  the connected coefficient is nonzero at `τ = 0` and its norm drops for `τ > 0`. The
  Schwartz-layer controls `freeScalar_schwartzTwoPointTie`, `not_schwartzTwoPointTie_yukawa_of_lt`
  and `not_schwartzTwoPointTie_zero` already exist and are cited, not re-proved.

## What is proved

File: `WickTwoPointIntendedReading.lean` (namespace `PhysProof.S1062WickReading`, 1174 lines).
72 declarations (`theorem`/`def`). 70 are pure kernel (`#print axioms` =
`[propext, Classical.choice, Quot.sound]`, each guarded by `assert_pure_kernel`). Two, `wickRotation_holds` and `freeWickRotation`, carry the
project axiom `PhysProof.WickTwoPointCompatible.placeholder` **by design**: they exhibit that `{}`
proves `WickRotation` through the default field. The file imports
`PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`.

### Target 1: the placeholder holds at every pair

| Declaration | Statement | Axioms |
|---|---|---|
| `wickRotation_holds` | `∀ w os, WickRotation w os`, proved by `{}` | standard + `placeholder` |
| `wickRotation_iff` | `WickRotation w os ↔ WickTwoPointCompatible w os` (the structure adds nothing to the opaque) | pure |
| `freeWickRotation` | `WickRotation (freeWightman m hm) trivialOSTheory ∧ ¬ ConnectedWickReading (freeWightman m hm) trivialOSTheory T` | standard + `placeholder` |

### Target 2: every reading of the docstring on the legacy layer

| Declaration | Statement |
|---|---|
| `reading_iff` | For every `os`, index type `X`, encoding `T : X → ℝ → (ℝ⁸ → ℝ)`, right side `W : X → ℝ → ℂ` and predicate `A`: `(∀ x τ, A x τ → S₂(T x τ) = W x τ) ↔ ∀ x τ, A x τ → W x τ = 0`. |
| `not_reading_of_ne_zero` | Corollary: if `W x τ ≠ 0` for some `x, τ` with `A x τ`, the reading is false, at every `os`. |
| `re_spectralLaplaceB_pos` | Every Borel PVM `E`, `v ≠ 0`, `τ ≥ 0`: `0 < Re (spectralLaplaceB E v τ)`. |
| `schwingerTwoPointB_eq_zero_iff` | For `τ ≥ 0`: `schwingerTwoPointB qft v τ = 0 ↔ v = 0`. |
| `connectedWickReading_iff` | Every `qft`, `os`, `T`: `ConnectedWickReading qft os T ↔ ¬ qft.isNontrivial`. |
| `fieldWickReading_iff` | Every `qft`, `os`, `T`: `FieldWickReading qft os T ↔ ∀ α f, φ_α(f)Ω = 0`. |
| `not_connectedWickReading_free` | Every `m > 0`, every `T`: `¬ ConnectedWickReading (freeWightman m hm) trivialOSTheory T`. |
| `docstring_meaning_refutes_placeholder` | Every `T`: `¬ ∀ (H : Type) [...] (qft : WightmanTheory Unit H) (os : OSTheory), ConnectedWickReading qft os T` (the placeholder's shape at `FieldIndex = Unit`). |
| `correlation_imaginary_eq`, `correlation_real_eq`, `freeContinuedTwoPoint_analytic` | The in-tree `FreeScalarComplexTimeCorrelation.correlation u u` is holomorphic on the open upper half-plane, equals `⟨u, U(t e₀, 1) u⟩ - ⟨u, Ω⟩⟨Ω, u⟩` on the real axis with `U = (freeWightman m hm).poincareRep`, and equals `schwingerTwoPointB (freeWightman m hm) (centered u) τ` at `z = iτ`, `τ ≥ 0`. |
| `free_literal_reading_false` | Every `os`, every encoding `T`: there is one `f` such that, for every `τ ≥ 0`, `0 < Re W_free(f, iτ)` and `S₂(T f τ) ≠ W_free(f, iτ)`, where `W_free(f, z)` is that continuation at `u = φ(f)Ω`. |

`ConnectedWickReading qft os T` is: for all `α`, `f`, `τ > 0`,
`S₂(T α f τ) = schwingerTwoPointB qft (φ_α(f)Ω − ⟨Ω, φ_α(f)Ω⟩ Ω) τ`. `FieldWickReading` is the
same without the vacuum subtraction. The encoding `T` of the Euclidean test function is a free
parameter, so these cover every choice of how to feed `f` and `τ` to the legacy `S₂`.

### Target 2 (cont.): the audit's proposed fix

The audit proposed `def WickTwoPointCompatible (qft) (os) : Prop := ∃ K, (∀ f, os.schwingerFn 2 f
= ∫ p, K p * f p) ∧ ∃ v : H, ∀ τ, 0 ≤ τ → (K (combinePoints (timePoint τ) 0) : ℂ) =
schwingerTwoPointB qft v τ`. Rendered here as `AuditForm` (verbatim up to `timePoint`).

| Declaration | Statement |
|---|---|
| `auditForm_holds` | `AuditForm qft os` for **every** pair (`K = 0`, `v = 0`). With this definition the placeholder becomes provable with no Wick-rotation content: a degenerate retirement. |
| `auditFormAt_holds` | Even with `v` fixed in advance (`AuditFormAt qft os v`), the form holds for every `qft`, `os`, `v`. |
| `volume_range_rayPoint`, `kernel_pinned_on_null_set` | The evaluation ray `τ ↦ (timePoint τ, 0)` lies in a line of `ℝ⁸` and is Lebesgue-null; on every `OSTheory` a representing kernel can take arbitrary values on any null set. |
| `auditFormAt_free_positive` | At `(freeWightman m hm, trivialOSTheory)` there is `v ≠ 0` with `AuditFormAt` holding and pinned values `> 0` at every `τ ≥ 0`, while `S₂ ≡ 0`. |
| `kernel_pinned_on_open_false` | On every `OSTheory`, no representing kernel equals a continuous `g` on an open `U` where `g` is nonzero somewhere. |
| `not_halfSpaceForm` | Pinning the kernel on the open half-space `y₀ < x₀` instead (`K(x, y) = schwingerTwoPointB qft v (x₀ − y₀)`) is false for every `qft`, `os` and `v ≠ 0`. |
| `audit_dichotomy_free` | At the free field: some `v ≠ 0` has `AuditFormAt` true and `HalfSpaceForm` false. |

On the legacy layer a kernel reading is vacuous when the pinned set is null and false when it
contains an open set. Neither retires the placeholder honestly.

### Target 3: the Schwartz layer (setting of the s920 repair)

| Declaration | Statement |
|---|---|
| `heat_eq_schwingerTwoPointB` | Free field, `x ⊥ Ω`, `τ ≥ 0`: the unclamped heat element `offDiagIntegralB (e^{-τλ}) x x` equals `schwingerTwoPointB (freeWightman m hm) x τ`. |
| `yukawa_S₂_eq_schwingerTwoPointB` | For positive-time `f`, `τ ≥ 0`: `yukawaSchwartzTwoPoint (2πm)` at `(θf, f_τ)` equals `schwingerTwoPointB (freeWightman m hm) (R f) τ`, `R = FreeScalarSchwartzTie.yukawaFockVector`. |
| `schwartzWickReading_free` (positive control) | That reading holds for all positive-time `f`, and the Schwartz `S₂(θf, f_τ)` is `> 0` at the in-tree witness for every `τ ≥ 0`. |
| `exists_schwartzWickReading_free` | Some vacuum-orthogonal `R` satisfies it at mass `2πm` (refutes mutant M2). |
| `not_schwartzWickReading_yukawa_of_lt` (negative control) | For `0 < M < 2πm`, no `R` with `⟨Ω, R f⟩ = 0` on positive-time `f` satisfies the reading for `yukawaSchwartzTwoPoint M`. |
| `not_schwartzWickReading_yukawa_mass_parameter` | The mass parameter `m` itself is refuted. |

In-tree controls cited by `#check` (not re-proved): `freeScalar_schwartzTwoPointTie`,
`not_schwartzTwoPointTie_yukawa_of_lt`, `not_schwartzTwoPointTie_yukawa_mass_parameter`,
`not_schwartzTwoPointTie_zero`, `yukawaSchwartzTwoPoint_ne_zero`.

## What it means for `s920-ostheory-test-function-restatement`

1. **Replacing the opaque by its documented meaning makes the placeholder axiom false while
   `OSTheory` stays collapsed.** Under the connected rendering, compatibility of a Wightman theory
   with the (only) OS theory is equivalent to `¬ qft.isNontrivial`, i.e. every `φ_α(f)Ω` is a
   multiple of `Ω` (`connectedWickReading_iff`); under the full rendering, to every `φ_α(f)Ω`
   being `0` (`fieldWickReading_iff`). The free field is nontrivial (in-tree
   `freeWightman_isNontrivial`), so the axiom's instance at `(freeWightman 1, trivialOSTheory)`
   would be false (`docstring_meaning_refutes_placeholder`).
2. **The audit's fix would retire the axiom vacuously.** `AuditForm` is provable at every pair
   (`auditForm_holds`), so it would turn the placeholder into a theorem with no Wick-rotation
   content. Pinning `v` does not help (`auditFormAt_holds`). The project's forbidden-vacuous-close
   rule (s573, applied in the 2026-06-11 audit) rejects such a retirement.
3. **Pointwise kernel readings cannot rescue the legacy layer:** pinned on a null set they are
   free, pinned on an open set they are false (`kernel_pinned_on_null_set`,
   `kernel_pinned_on_open_false`, `not_halfSpaceForm`).
4. **On the Schwartz layer the reading is satisfiable and discriminating at the free field:** it
   holds with the in-tree tie map at mass `2πm`, is strictly positive (not vacuous), and fails for
   every mass below `2πm`.
5. **Inference (not a kernel theorem):** among the readings tested, none replaces the placeholder
   by a theorem with content while `OSTheory` is collapsed: the documented meaning makes it false,
   the audit's form makes it vacuous. The Schwartz layer is where a contentful reading was found
   to hold. This supports, and does not prove, that a contentful retirement needs the s920
   restatement of the Euclidean side on Schwartz test functions. Deleting or relabelling the
   placeholder (no declaration outside `WickRotation.lean` uses it or `WickRotation`; it is listed
   by name in `MathLibDebt.lean`) is a separate option this package does not evaluate. The package informs the decision and makes none.

## What is NOT proved

* No in-tree statement is changed, and no rendering here is proposed as the replacement
  definition. The renderings are stated in full in the file and are choices.
* The Schwartz-layer positive control ties the vacuum and the Hamiltonian, not the fields. `R` is
  built from Laplace modes of the test function, as in `FreeScalarSchwartzTie` (whose scope note
  applies, including `zeroFieldTheory_schwartzTwoPointTie`). A field-level Wick-rotation tie
  (Wick-rotated `φ(f)Ω` on the Schwartz layer) is not proved here or elsewhere in the tree.
* The Schwartz negative control assumes `⟨Ω, R f⟩ = 0` on positive-time `f` (the in-tree tie
  forces this through `S₁ = 0`). Masses `M > 2πm` are neither realized nor refuted.
* `schwingerTwoPointB` uses a heat kernel clamped to `1` below zero energy, and is `0` for
  `τ < 0` by definition (`connectedReading_negTime_free` shows the `τ > 0` restriction matters).
  The identification with `e^{-τH}` is proved here only for the free field on vacuum-orthogonal
  vectors.
* The field-level readings smear the docstring's pointwise `S₂(τ, x)`; the spatial argument `x`
  is absorbed into the free encoding `T`. A pointwise Wightman kernel of the free field is not in
  the tree.
* `docstring_meaning_refutes_placeholder` is stated at `FieldIndex = Unit` and `H : Type`, one
  universe instance of the placeholder's shape.

## Controls

Kernel-proved refutations of naive variants (in the main file):

| Name | What it shows |
|---|---|
| `connectedWickReading_zeroField` | The reading holds at the zero-field theory: `isNontrivial` is load-bearing. |
| `not_forall_re_spectralLaplaceB_pos` | Positivity fails at `v = 0`: `v ≠ 0` is load-bearing. |
| `spectralLaplaceB_neg_time`, `connectedReading_negTime_free` | At `τ < 0` the form is `0` and the reading holds: `τ > 0` is load-bearing. |
| `reading_iff` (right-to-left) | With `W ≡ 0` on `A` the reading holds: "W nonzero somewhere" is load-bearing. |
| `halfSpaceForm_zero` | The half-space form holds at `v = 0`: `v ≠ 0` in `not_halfSpaceForm` is load-bearing. |
| `exists_schwartzWickReading_free` | The threshold mass `2πm` is realized: `M < 2πm` is load-bearing. |

Compile-failure mutants, each with an unmutated twin that passes (`controls/`):

| Mutant | Change | Observed |
|---|---|---|
| `M1FlipPositivity.lean` | `0 < Re (spectralLaplaceB E v τ)` flipped to `< 0`, same script | exit 1: `linarith failed to find a contradiction` with `h : 0 < (E.spectralLaplaceB v τ).re` in context |
| `M1FlipPositivityTwin.lean` | unflipped | exit 0 |
| `M2MassAtThreshold.lean` | negative control at `M = 2πm`, same script | exit 1: `linarith failed`, context `2 * Real.pi * m ≤ 2 * Real.pi * m ⊢ False` (the hypothesis `2πm < 2πm` is false; the claim itself is refuted by `exists_schwartzWickReading_free`) |
| `M2MassAtThresholdTwin.lean` | mass `πm` | exit 0 |

## Reproduce

```
SCR=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15
WT=<worktree root>
$SCR/lean-check.sh $WT META/s1062-wick-two-point-intended-reading/WickTwoPointIntendedReading.lean --olean
$SCR/lean-check.sh $WT META/s1062-wick-two-point-intended-reading/controls/M1FlipPositivity.lean   # exit 1
$SCR/lean-check.sh $WT META/s1062-wick-two-point-intended-reading/controls/M1FlipPositivityTwin.lean
$SCR/lean-check.sh $WT META/s1062-wick-two-point-intended-reading/controls/M2MassAtThreshold.lean  # exit 1
$SCR/lean-check.sh $WT META/s1062-wick-two-point-intended-reading/controls/M2MassAtThresholdTwin.lean
```

The control files import the main file as
`META.«s1062-wick-two-point-intended-reading».WickTwoPointIntendedReading`, so the main file must
be checked with `--olean` first.
