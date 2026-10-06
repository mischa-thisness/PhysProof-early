/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.

# Cross-chart equivariant patching — Layer 7, Stage 4

Stage 3 (`HorizontalLiftPicard.lean`) solves the horizontal-lift ODE on the whole of
`[0,1]` **inside one chart**. Stage 2 (`LocalTriviality.lean`) cuts a base path into
finitely many closed windows, each inside a single patch of an indexed cover
(`exists_subdivision_along_path`), and shows the seams live in overlaps for free
(`seam_mem_overlap`). This module is the join: it carries a chart-local solution
**across** a patch boundary.

## The finding that shapes this module (s785, D5)

The obvious move — solve in patch `i`, then *restart* the solve in patch `j` from the
same fibre coordinate — is **wrong**, and not by a bookkeeping margin. Two charts
report different fibre coordinates for the same point of `P`; their connection
potentials differ by the gauge law `A_j = g⁻¹ A_i g + g⁻¹ dg`. Restarting from the
same number silently changes which point of `P` the lift is at.

The repair is to **transport, then splice**. The transport is
`coord_eq_coord_mul_transition`: on an overlap the second chart's coordinate is the
first chart's, multiplied **on the right** by the transition,
`c_j(p) = c_i(p) * g_{ij}(π p)`. So the chart-`j` solve on the next window starts at
the *transported* coordinate, not the old one.

## What is single-valued, and what is not

The chart coordinates genuinely disagree across a seam — that is the content of the
paragraph above, not a defect to be normalised away. **A single `G`-valued curve on
`[0,1]` is therefore the wrong object.** What is single-valued is the point of the
total space `P`.

So the assembled datum here is a *family* `c : ℕ → ℝ → G`, one solution per window
(a Čech-style 0-cochain of local solutions) together with the seam transport relating
consecutive members — and the theorem that the induced **bundle points agree at every
seam**, so the family really does describe one path in `P` lying over `γ`.

The bridge between the two pictures is `chartPoint`: `chartPoint e c x = c • σ_e(x)`,
the point of `P` with chart coordinate `c` over the base point `x`. Its three
properties (`coord_chartPoint`, `proj_chartPoint`, and the two-way
`chartPoint_eq_iff`) are the whole algebra of this module; everything else is
induction.

## Honest scope — what this module does NOT claim

- **Horizontality is per-chart.** Each `c n` solves *chart `idx n`'s* lift equation on
  *its own* window. That the assembled path is horizontal in a chart-*independent*
  sense would need the gauge transformation law of the connection, i.e. the
  differentiability of the transition functions — named a NON-DELIVERABLE at this
  grade in s785 and still open. Nothing below asserts it.
- **No continuity of the assembled path** is claimed. Seam agreement is a statement
  about values, not about regularity; the transition functions are continuous
  (`continuousOn_transition`) but assembling that into continuity of the glued path
  is a separate brick.
- The per-window solvability is a **hypothesis** (`hsolve`), quantified over the
  starting coordinate. Stage 3 discharges it for a bounded linear field in a Banach
  chart; wiring that in for a general structure group needs the `G`-vs-Banach bridge
  discussed in `§ The instantiation gap` below.

REFERENCE: Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I,
Theorem II.3.1 and §I.5 (local triviality + transition cocycle); Hartman,
*Ordinary Differential Equations*, §II.3 (continuation of solutions).
-/

/- @dashboard
id: cross_chart_lift
label: Cross-Chart Equivariant Patching
phase: 2
difficulty: hard
blocks: bundle_horizontal_lift
blockedBy: local_triviality, horizontal_lift_picard
desc: Transport-then-splice assembly of chart-local horizontal lifts across patch boundaries, with seam agreement in the total space
relevance: Stage 4 of the Layer-7 horizontal-lift build. Charts disagree about fibre coordinates by the gauge law A_j = g inv A_i g + g inv dg, so restarting a solve from the same number silently moves the point of P. The repair is coord_eq_coord_mul_transition as transport; what is single-valued is the point of P, not any one G-valued curve, so the assembled datum is a Cech-style family of per-window solutions plus seam transport.
diffRationale: Hard rather than very-hard because the algebra is three chartPoint properties plus induction, but the honest scope is narrow: horizontality stays per-chart (chart-independent horizontality needs differentiable transitions, a NON-DELIVERABLE at this grade since s785), no continuity of the glued path is claimed, and per-window solvability is a hypothesis rather than a theorem.
ref: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 and §I.5
url: https://en.wikipedia.org/wiki/Parallel_transport
links:
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Wikipedia: Fiber bundle construction theorem | https://en.wikipedia.org/wiki/Fiber_bundle_construction_theorem | wikipedia
  - nLab: Cech cocycle | https://ncatlab.org/nlab/show/Cech+cocycle | nlab
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
  - Hartman, Ordinary Differential Equations §II.3 (continuation of solutions) | https://doi.org/10.1137/1.9780898719222 | textbook
integrity: 90
findings: 0
contagion: 0
auditDate: 2026-08-05
---
# Cross-Chart Equivariant Patching

Stage 4 of the horizontal-lift construction: carry a chart-local solution across a
patch boundary by transporting the coordinate first, then splicing. Sorry-free; the
open content is named in "Honest scope" in the module docstring above rather than
left implicit.
-/

import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import Mathlib.Util.AssertNoSorry

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]

/-! ## S4a. Freeness of the fibre action

`PrincipalBundle.action_free` says a group element fixing a point is the identity.
The form every computation below actually wants is the **cancellation** form. It is
one line from the field, but it is used often enough to deserve a name.
-/

/-- **The action is free, in cancellation form**: `a • q = b • q → a = b`.

    Immediate from the `action_free` field (`b⁻¹a` fixes `q`, hence is `1`). This is
    the brick that turns the chart-point identity `chartPoint_eq_iff` into an
    *if and only if* rather than a one-way implication. -/
theorem PrincipalBundle.smul_left_cancel (PB : PrincipalBundle G P M) {a b : G} {q : P}
    (h : a • q = b • q) : a = b := by
  have h1 : (b⁻¹ * a) • q = q := by
    rw [mul_smul, h, ← mul_smul, inv_mul_cancel, one_smul]
  have h2 := PB.action_free q _ h1
  have h3 : b * (b⁻¹ * a) = b * 1 := by rw [h2]
  simpa [← mul_assoc] using h3

namespace PrincipalBundle.LocalTrivialization

variable {PB : PrincipalBundle G P M} {U U₁ U₂ U₃ : Set M}

/-! ## S4b. The chart point — the bridge from a `G`-valued solution back to `P`

A chart-local solution is a curve in `G`. The object it is *about* is a curve in `P`.
`chartPoint` is the translation, and it is the reason the seam algebra closes: two
charts' coordinates differ, but the points they name can be compared.
-/

/-- **The point of `P` with chart coordinate `c` over the base point `x`**,
    `chartPoint e c x = c • σ_e(x)`.

    This is the inverse of `coord` in the fibre direction (`coord_chartPoint`) and is
    total: like every other function in this layer it carries junk off its patch. -/
def chartPoint (e : PB.LocalTrivialization U) (c : G) (x : M) : P := c • e.sect x

@[simp]
theorem chartPoint_def (e : PB.LocalTrivialization U) (c : G) (x : M) :
    chartPoint e c x = c • e.sect x := rfl

/-- **The chart reads back the coordinate it was given**: `c_e(chartPoint e c x) = c`. -/
@[simp]
theorem coord_chartPoint (e : PB.LocalTrivialization U) (c : G) {x : M} (hx : x ∈ U) :
    e.coord (chartPoint e c x) = c := by
  rw [chartPoint, e.coord_smul c (by rw [e.proj_sect hx]; exact hx), e.coord_sect hx,
    mul_one]

/-- **The chart point lies over the base point it was given**. -/
@[simp]
theorem proj_chartPoint (e : PB.LocalTrivialization U) (c : G) {x : M} (hx : x ∈ U) :
    PB.proj (chartPoint e c x) = x := by
  rw [chartPoint, PB.action_preserves_fiber, e.proj_sect hx]

/-- **`chartPoint` recovers every point of the fibre** — so the `G`-valued picture
    loses nothing. Together with `coord_chartPoint` this makes `chartPoint e · x` and
    `coord e` mutually inverse between `G` and the fibre over `x`. -/
theorem chartPoint_coord (e : PB.LocalTrivialization U) {p : P} (hp : PB.proj p ∈ U) :
    chartPoint e (e.coord p) (PB.proj p) = p := e.smul_sect hp

/-- **THE SEAM LAW (Stage 4's hinge).** Over a point of an overlap, two charts name
    the *same* point of `P` exactly when their coordinates differ by the transition,
    on the **right**:

      `chartPoint e₁ c₁ x = chartPoint e₂ c₂ x  ↔  c₂ = c₁ * g₁₂(x)`.

    Both directions matter and both are used: `←` builds the transported splice (this
    is how the next window's initial condition is chosen), `→` is what certifies that
    the assembled family describes a single path in `P`.

    The proof is the whole design in three lines: rewrite `σ₁ = g₁₂ • σ₂`
    (`sect_eq_transition_smul`), collapse the two actions with `mul_smul`, and cancel
    with `PrincipalBundle.smul_left_cancel`. That the transition lands on the *right*
    of `c₁` — rather than the left, or as `g₂₁` — is forced here, not chosen; it is
    the same handedness `coord_eq_coord_mul_transition` records, reached by an
    independent route. -/
theorem chartPoint_eq_iff (e₁ : PB.LocalTrivialization U₁) (e₂ : PB.LocalTrivialization U₂)
    {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) (c₁ c₂ : G) :
    chartPoint e₁ c₁ x = chartPoint e₂ c₂ x ↔ c₂ = c₁ * transition e₁ e₂ x := by
  have hsect := sect_eq_transition_smul e₁ e₂ h₁ h₂
  constructor
  · intro h
    rw [chartPoint, chartPoint, hsect, ← mul_smul] at h
    exact (PB.smul_left_cancel h).symm
  · intro h
    rw [chartPoint, chartPoint, h, hsect, ← mul_smul]

/-- **The transported coordinate**, i.e. the `←` direction of `chartPoint_eq_iff` in
    the form the induction applies it: pushing `c` through the transition keeps the
    point of `P` fixed. This is "transport, then splice" as a single equation. -/
theorem chartPoint_transport (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) (c : G) :
    chartPoint e₁ c x = chartPoint e₂ (c * transition e₁ e₂ x) x :=
  (chartPoint_eq_iff e₁ e₂ h₁ h₂ c _).mpr rfl

/-- **Transport is transitive across a triple overlap** — the cocycle condition, in
    the form Stage 4 needs. Transporting `i → j → k` agrees with transporting
    `i → k` directly, so the assembled path does not depend on which intermediate
    chart a seam is routed through.

    This is `transition_cocycle` (`g_{ij} * g_{jk} = g_{ik}`) with the associativity
    made explicit. -/
theorem transport_trans (e₁ : PB.LocalTrivialization U₁) (e₂ : PB.LocalTrivialization U₂)
    (e₃ : PB.LocalTrivialization U₃) {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) (h₃ : x ∈ U₃)
    (c : G) :
    c * transition e₁ e₂ x * transition e₂ e₃ x = c * transition e₁ e₃ x := by
  rw [mul_assoc, transition_cocycle e₁ e₂ e₃ h₁ h₂ h₃]

/-- Transport by a chart into **itself** is the identity — the degenerate seam. Used
    where consecutive windows happen to share a patch, which the subdivision does not
    forbid. -/
@[simp]
theorem chartPoint_transport_self (e : PB.LocalTrivialization U) {x : M} (hx : x ∈ U)
    (c : G) : c * transition e e x = c := by
  rw [transition_self e hx, mul_one]

end PrincipalBundle.LocalTrivialization

/-! ## S4c. The transported family

The induction. Given per-window solvability **from an arbitrary starting coordinate**
— the same shape Stage 3's `exists_hasDerivWithinAt_Icc_of_windows` demands, and for
the same reason: window `n+1` begins at whatever coordinate window `n` reached, which
no hypothesis fixes in advance — the windows assemble into a family with the seam
transport holding at every seam.

The solution property is abstracted as a predicate `Sol : ℕ → (ℝ → G) → Prop`. The
induction is purely combinatorial: it never inspects what "solves" means, so it
applies verbatim whatever regularity the chart-local solver delivers. Stage 5 can
instantiate `Sol` with the honest ODE statement without touching this proof.
-/

namespace LocallyTrivialPrincipalBundle

variable {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)

/-- **The transported family exists** (Stage 4's payload, combinatorial half).

    Given a subdivision `t`, a per-window patch assignment `idx`, and a solver that
    can start a window at *any* coordinate, there is a family `c : ℕ → ℝ → G` with

    1. `c 0 (t 0) = c₀`                                        — the initial condition;
    2. `Sol n (c n)` for every `n`                              — each window is solved;
    3. `c (n+1) (t (n+1)) = c n (t (n+1)) * g_{idx n, idx (n+1)} (γ (t (n+1)))`
                                                                — **the seam transport**.

    Clause 3 is the whole point: the next window does *not* start where the last one
    ended, it starts at the *transported* image of where the last one ended. By
    `chartPoint_eq_iff` that is precisely the condition for the two windows to name
    the same point of `P` at the seam — proved as `chartPoint_seam_agree` below.

    Proof: `Classical.choice` extracts a solver `f n c₀`, and the initial coordinates
    are then defined by the obvious `Nat.rec`, each step composing the previous
    window's terminal value with the transition. -/
theorem exists_transported_family
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} (Sol : ι → ℝ → ℝ → (ℝ → G) → Prop) (c₀ : G)
    (hsolve : ∀ (i : ι) (lo hi : ℝ) (a : G), ∃ c : ℝ → G, c lo = a ∧ Sol i lo hi c) :
    ∃ c : ℕ → ℝ → G,
      c 0 (t 0) = c₀ ∧
      (∀ n, Sol (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, c (n + 1) (t (n + 1))
        = c n (t (n + 1)) * LTB.transition (idx n) (idx (n + 1)) (γ (t (n + 1)))) := by
  classical
  choose f hf_init hf_sol using hsolve
  -- The family is built by recursion on the WINDOW, not on a separate coordinate
  -- sequence: window `k+1` is solved starting from window `k`'s terminal value
  -- *transported through the transition*. Each clause below is then one `hf_init` /
  -- `hf_sol`, up to iota reduction of the `Nat.rec`.
  refine ⟨fun n => Nat.rec (motive := fun _ => ℝ → G)
      (f (idx 0) (t 0) (t 1) c₀)
      (fun k prev => f (idx (k + 1)) (t (k + 1)) (t (k + 1 + 1))
        (prev (t (k + 1)) * LTB.transition (idx k) (idx (k + 1)) (γ (t (k + 1))))) n,
    ?_, ?_, ?_⟩
  · exact hf_init (idx 0) (t 0) (t 1) c₀
  · intro n
    cases n with
    | zero => exact hf_sol (idx 0) (t 0) (t 1) c₀
    | succ k => exact hf_sol (idx (k + 1)) (t (k + 1)) (t (k + 1 + 1)) _
  · intro n
    exact hf_init (idx (n + 1)) (t (n + 1)) (t (n + 1 + 1)) _

/-- **The seam agreement — the family names ONE path in `P`.**

    At every seam the two adjacent windows' chart points coincide. This is the
    theorem that justifies calling the family a path in the total space rather than a
    bag of unrelated chart curves: the seam transport of `exists_transported_family`
    is exactly the condition `chartPoint_eq_iff` asks for, and the seam lies in both
    patches for free (`seam_mem_overlap`).

    Stated over abstract subdivision data so it applies verbatim to the output of
    `exists_subdivision_along_path`. -/
theorem chartPoint_seam_agree
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} {c : ℕ → ℝ → G}
    (htmono : Monotone t)
    (hwin : ∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n))
    (htrans : ∀ n, c (n + 1) (t (n + 1))
      = c n (t (n + 1)) * LTB.transition (idx n) (idx (n + 1)) (γ (t (n + 1))))
    (n : ℕ) :
    PrincipalBundle.LocalTrivialization.chartPoint
        (LTB.triv (idx n)) (c n (t (n + 1))) (γ (t (n + 1)))
      = PrincipalBundle.LocalTrivialization.chartPoint
        (LTB.triv (idx (n + 1))) (c (n + 1) (t (n + 1))) (γ (t (n + 1))) := by
  obtain ⟨hmem₁, hmem₂⟩ := LTB.seam_mem_overlap htmono hwin n
  exact (PrincipalBundle.LocalTrivialization.chartPoint_eq_iff _ _ hmem₁ hmem₂ _ _).mpr
    (htrans n)

/-- **Both halves at once**: for a continuous base path and a solver that can start a
    window anywhere, there is a subdivision, a patch assignment, and a family of
    chart-local solutions whose induced points in `P` agree at every seam.

    This is Stage 4 in one statement — Stage 2's subdivision, Stage 4's transport, and
    the agreement that makes them one object. What it does **not** say is recorded in
    the module docstring: horizontality is per-chart, and no regularity of the
    assembled path is claimed. -/
theorem exists_crossChart_lift_family {γ : ℝ → M} (hγ : Continuous γ)
    (Sol : ι → ℝ → ℝ → (ℝ → G) → Prop) (c₀ : G)
    (hsolve : ∀ (i : ι) (lo hi : ℝ) (a : G), ∃ c : ℝ → G, c lo = a ∧ Sol i lo hi c) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → G),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
      c 0 (t 0) = c₀ ∧
      (∀ n, Sol (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, PrincipalBundle.LocalTrivialization.chartPoint
              (LTB.triv (idx n)) (c n (t (n + 1))) (γ (t (n + 1)))
            = PrincipalBundle.LocalTrivialization.chartPoint
              (LTB.triv (idx (n + 1))) (c (n + 1) (t (n + 1))) (γ (t (n + 1)))) := by
  obtain ⟨t, idx, ht0, htmono, hN, -, hwin⟩ := LTB.exists_subdivision_along_path γ hγ
  obtain ⟨c, hc0, hcsol, hctrans⟩ :=
    LTB.exists_transported_family (γ := γ) (t := t) (idx := idx) Sol c₀ hsolve
  exact ⟨t, idx, c, ht0, htmono, hN, hwin, hc0, hcsol,
    LTB.chartPoint_seam_agree htmono hwin hctrans⟩

end LocallyTrivialPrincipalBundle

/-! ## S4d. From "agrees at every seam" to a single function

Seam agreement is not yet a curve, and the gap is not a formality. The windows are
closed and *overlap at their endpoints*; the subdivision is only `Monotone`, not
`StrictMono`, so past the index where `t` reaches `1` **every** later window is the
degenerate `[1,1]` and infinitely many windows contain the point `1`. An `if`-cascade
cannot define the assembled function either, because the number of windows is an
existential, not a literal.

So the assembled function is defined by *choosing* a window at each time
(`Classical.epsilon` — the index type is `ℕ`, so no nonemptiness side-condition), and
the work is showing the choice does not matter. Two bricks do it:

* `exists_window_index` — every time in `[t 0, t N]` lies in **some** window;
* `window_agree` — any **two** windows containing the same time give the same value.

The second is where the degeneracy is paid for: if `m < n` and `s` lies in both
windows then monotonicity forces `t (m+1) ≤ t (n+1) ≤ s ≤ t (m+1)`, so `s` is
*exactly* the shared endpoint `t (n+1)` and the seam relation chains down to it.
-/

namespace CrossChart

variable {α : Type*}

/-- **Every time in range lies in some window.** Induction on `N`; the successor step
    splits on whether `s` has already been passed. -/
theorem exists_window_index {t : ℕ → ℝ} (hmono : Monotone t) {s : ℝ} :
    ∀ N : ℕ, t 0 ≤ s → s ≤ t N → ∃ n, s ∈ Set.Icc (t n) (t (n + 1)) := by
  intro N
  induction N with
  | zero =>
      intro h0 hN
      have hs : s = t 0 := le_antisymm hN h0
      exact ⟨0, ⟨h0, by rw [hs]; exact hmono (Nat.zero_le 1)⟩⟩
  | succ n ih =>
      intro h0 hN
      by_cases h : s ≤ t n
      · exact ih h0 h
      · exact ⟨n, ⟨le_of_lt (not_le.mp h), hN⟩⟩

/-- **Any two windows containing a time agree** — given only that consecutive windows
    agree at their shared endpoint. This is the well-definedness content of the
    assembly, and the reason it is not free: two *non-adjacent* windows can share a
    time only when every window between them has collapsed onto that single point, and
    the seam relation must then be chained across all of them. -/
theorem window_agree {t : ℕ → ℝ} (hmono : Monotone t) (F : ℕ → ℝ → α)
    (hseam : ∀ k, F k (t (k + 1)) = F (k + 1) (t (k + 1))) {s : ℝ} :
    ∀ (n m : ℕ), m ≤ n → s ∈ Set.Icc (t m) (t (m + 1)) →
      s ∈ Set.Icc (t n) (t (n + 1)) → F m s = F n s := by
  intro n
  induction n with
  | zero => intro m hm _ _; rw [Nat.le_zero.mp hm]
  | succ n ih =>
      intro m hm hwm hwn
      rcases Nat.lt_or_ge m (n + 1) with hlt | hge
      · have hmn : m ≤ n := Nat.lt_succ_iff.mp hlt
        have h1 : t (m + 1) ≤ t (n + 1) := hmono (Nat.succ_le_succ hmn)
        have hs2 : s = t (n + 1) := le_antisymm (le_trans hwm.2 h1) hwn.1
        have hwn' : s ∈ Set.Icc (t n) (t (n + 1)) :=
          ⟨by rw [hs2]; exact hmono (Nat.le_succ n), by rw [hs2]⟩
        rw [ih m hmn hwm hwn', hs2, hseam n]
      · rw [le_antisymm hm hge]

/-- **The assembly.** A windowwise family that agrees at consecutive seams is the
    restriction of a single function. Purely combinatorial — no topology, no group,
    no bundle — so it is stated over an arbitrary target `α`. -/
theorem exists_assembled {t : ℕ → ℝ} (hmono : Monotone t) (F : ℕ → ℝ → α)
    (hseam : ∀ k, F k (t (k + 1)) = F (k + 1) (t (k + 1))) :
    ∃ p : ℝ → α, ∀ (n : ℕ) (s : ℝ), s ∈ Set.Icc (t n) (t (n + 1)) → p s = F n s := by
  classical
  refine ⟨fun s => F (Classical.epsilon (fun k => s ∈ Set.Icc (t k) (t (k + 1)))) s, ?_⟩
  intro n s hs
  show F (Classical.epsilon (fun k => s ∈ Set.Icc (t k) (t (k + 1)))) s = F n s
  have hex : ∃ k, s ∈ Set.Icc (t k) (t (k + 1)) := ⟨n, hs⟩
  have hspec := Classical.epsilon_spec hex
  set m := Classical.epsilon (fun k => s ∈ Set.Icc (t k) (t (k + 1))) with hm
  rcases le_total m n with h | h
  · exact window_agree hmono F hseam n m h hspec hs
  · exact (window_agree hmono F hseam m n h hs hspec).symm

end CrossChart

namespace LocallyTrivialPrincipalBundle

variable {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)

/-- **Stage 4's payload: a single path in the total space, lying over `γ`.**

    Everything above, assembled. For a continuous base path and a solver that can
    start a window at any coordinate, there are a subdivision, a patch assignment, a
    windowwise family of chart-local solutions, and **one function `p : ℝ → P`** which

    * agrees with *every* window's chart point on that window, and
    * satisfies `π (p s) = γ s` for every `s ∈ [0,1]` — it is a *lift of `γ`*.

    **Read the scope carefully.** `Sol` is an arbitrary predicate, so this theorem does
    NOT say that `p` is a horizontal lift, or continuous, or unique. It says that the
    transport algebra plus the subdivision assemble the chart-local data into a
    single, well-defined path over `γ`, *whatever* the chart-local solver delivers.
    The degeneracy is exhibited, not hidden: see `trivial_Sol_still_satisfies` below,
    where `Sol := fun _ _ _ _ => True` makes every hypothesis true, every "solution"
    constant, and `p` discontinuous — and the conclusion still holds verbatim.

    That is the honest division of labour: this module supplies the *patching*, and
    the content of the word "horizontal" is entirely in whatever `Sol` the caller
    supplies. Stage 5 supplies it. -/
theorem exists_crossChart_pointCurve {γ : ℝ → M} (hγ : Continuous γ)
    (Sol : ι → ℝ → ℝ → (ℝ → G) → Prop) (c₀ : G)
    (hsolve : ∀ (i : ι) (lo hi : ℝ) (a : G), ∃ c : ℝ → G, c lo = a ∧ Sol i lo hi c) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → G) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      c 0 (t 0) = c₀ ∧
      (∀ n, Sol (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) := by
  classical
  obtain ⟨t, idx, ht0, htmono, ⟨N, hN⟩, -, hwin⟩ := LTB.exists_subdivision_along_path γ hγ
  obtain ⟨c, hc0, hcsol, hctrans⟩ :=
    LTB.exists_transported_family (γ := γ) (t := t) (idx := idx) Sol c₀ hsolve
  set F : ℕ → ℝ → P := fun n s =>
    PrincipalBundle.LocalTrivialization.chartPoint (LTB.triv (idx n)) (c n s) (γ s) with hF
  have hseam : ∀ k, F k (t (k + 1)) = F (k + 1) (t (k + 1)) :=
    fun k => LTB.chartPoint_seam_agree htmono hwin hctrans k
  obtain ⟨p, hp⟩ := CrossChart.exists_assembled htmono F hseam
  refine ⟨t, idx, c, p, ht0, htmono, ⟨N, hN⟩, hc0, hcsol, hp, ?_⟩
  intro s hs
  have hle : t 0 ≤ s := by rw [ht0]; exact hs.1
  have hge : s ≤ t N := by rw [hN N le_rfl]; exact hs.2
  obtain ⟨n, hn⟩ := CrossChart.exists_window_index htmono N hle hge
  rw [hp n s hn]
  exact PrincipalBundle.LocalTrivialization.proj_chartPoint _ _ (hwin n s hn)

/-- **The point-anchored form of the payload** (s799, option-(2) restatement brick 2).
    Same construction as `exists_crossChart_pointCurve`, with two changes of *statement*,
    both already present in the proof and merely not exposed there:

    1. **The initial condition is a POINT `p₀ : P` over `γ 0`, not a chart coordinate.**
       The coordinate form has a chicken-and-egg defect for consumers that hold a point:
       the right starting coordinate is `(LTB.triv (idx 0)).coord p₀`, but `idx 0` is
       chosen *by this theorem*, so the caller cannot supply it. The repair is to pick
       the subdivision FIRST and only then read `p₀` through window 0's chart —
       `chartPoint_coord` then closes the round trip and gives `p 0 = p₀` outright.
    2. **Windows-in-patch is exposed:** `γ s ∈ baseSet (idx n)` on each window. The
       subdivision (`exists_subdivision_along_path`) always delivered this — it is how
       the seams are known to lie in overlaps — but `exists_crossChart_pointCurve`'s
       statement dropped it, and it is exactly the hypothesis a consumer needs to
       convert the windowwise `G`-curves to and from chart read-outs of `p`
       (`coord_chartPoint` demands the base point in the patch).

    The original stays: its coordinate-anchored shape is what Stage-5's
    `exists_bundle_horizontalLift` consumes. Everything else — transport, assembly,
    covering — is verbatim the same construction. -/
theorem exists_crossChart_pointCurve_from {γ : ℝ → M} (hγ : Continuous γ)
    (Sol : ι → ℝ → ℝ → (ℝ → G) → Prop) (p₀ : P) (hp₀ : LTB.proj p₀ = γ 0)
    (hsolve : ∀ (i : ι) (lo hi : ℝ) (a : G), ∃ c : ℝ → G, c lo = a ∧ Sol i lo hi c) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → G) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      p 0 = p₀ ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
      (∀ n, Sol (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) := by
  classical
  obtain ⟨t, idx, ht0, htmono, ⟨N, hN⟩, -, hwin⟩ := LTB.exists_subdivision_along_path γ hγ
  -- The subdivision is now FIXED, so the starting coordinate can be read off p₀
  -- through window 0's chart — this is the whole difference from the coordinate form.
  obtain ⟨c, hc0, hcsol, hctrans⟩ :=
    LTB.exists_transported_family (γ := γ) (t := t) (idx := idx) Sol
      ((LTB.triv (idx 0)).coord p₀) hsolve
  set F : ℕ → ℝ → P := fun n s =>
    PrincipalBundle.LocalTrivialization.chartPoint (LTB.triv (idx n)) (c n s) (γ s) with hF
  have hseam : ∀ k, F k (t (k + 1)) = F (k + 1) (t (k + 1)) :=
    fun k => LTB.chartPoint_seam_agree htmono hwin hctrans k
  obtain ⟨p, hp⟩ := CrossChart.exists_assembled htmono F hseam
  have h0win : (0 : ℝ) ∈ Set.Icc (t 0) (t 1) := by
    constructor
    · exact le_of_eq ht0
    · rw [← ht0]; exact htmono (Nat.zero_le 1)
  -- The round trip: p at 0 is window 0's chart point at the read-off coordinate,
  -- which chartPoint_coord folds back to p₀ itself.
  have hp0 : p 0 = p₀ := by
    have hmem : γ 0 ∈ LTB.baseSet (idx 0) := hwin 0 0 h0win
    have h1 : p 0 = PrincipalBundle.LocalTrivialization.chartPoint
        (LTB.triv (idx 0)) (c 0 0) (γ 0) := hp 0 0 h0win
    have hc00 : c 0 0 = (LTB.triv (idx 0)).coord p₀ := by rw [← ht0]; exact hc0
    rw [h1, hc00, ← hp₀]
    exact PrincipalBundle.LocalTrivialization.chartPoint_coord _ (by rw [hp₀]; exact hmem)
  refine ⟨t, idx, c, p, ht0, htmono, ⟨N, hN⟩, hp0, hwin, hcsol, hp, ?_⟩
  intro s hs
  have hle : t 0 ≤ s := by rw [ht0]; exact hs.1
  have hge : s ≤ t N := by rw [hN N le_rfl]; exact hs.2
  obtain ⟨n, hn⟩ := CrossChart.exists_window_index htmono N hle hge
  rw [hp n s hn]
  exact PrincipalBundle.LocalTrivialization.proj_chartPoint _ _ (hwin n s hn)

end LocallyTrivialPrincipalBundle

/-- **The scope boundary, exhibited rather than described.**

    Instantiate the solution predicate with the trivial one. Every hypothesis of
    `exists_crossChart_pointCurve` is discharged by constant functions, and its full
    conclusion — subdivision, transported family, single-valued `p`, and
    `π (p s) = γ s` on `[0,1]` — holds verbatim, while the per-window "solutions" have
    no relation to any connection and `p` is discontinuous at every seam where the
    constants disagree.

    So the theorem's content is the **patching**, not the lifting. This example is the
    honest counterweight to the word "lift": it pins exactly how much
    `exists_crossChart_pointCurve` does *not* claim, and it is the reason the
    docstring refuses the word "horizontal". Adapted from the adversarial probe that
    found it. -/
theorem trivial_Sol_still_satisfies {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    {γ : ℝ → M} (hγ : Continuous γ) (c₀ : G) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → G) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      c 0 (t 0) = c₀ ∧
      (∀ _n : ℕ, True) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Set.Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) :=
  LTB.exists_crossChart_pointCurve hγ (fun _ _ _ _ => True) c₀
    (fun _ lo _ a => ⟨fun _ => a, rfl, trivial⟩)

assert_no_sorry PrincipalBundle.smul_left_cancel
assert_no_sorry PrincipalBundle.LocalTrivialization.coord_chartPoint
assert_no_sorry PrincipalBundle.LocalTrivialization.proj_chartPoint
assert_no_sorry PrincipalBundle.LocalTrivialization.chartPoint_coord
assert_no_sorry PrincipalBundle.LocalTrivialization.chartPoint_eq_iff
assert_no_sorry PrincipalBundle.LocalTrivialization.chartPoint_transport
assert_no_sorry PrincipalBundle.LocalTrivialization.transport_trans
assert_no_sorry LocallyTrivialPrincipalBundle.exists_transported_family
assert_no_sorry LocallyTrivialPrincipalBundle.chartPoint_seam_agree
assert_no_sorry LocallyTrivialPrincipalBundle.exists_crossChart_lift_family
assert_no_sorry CrossChart.exists_window_index
assert_no_sorry CrossChart.window_agree
assert_no_sorry CrossChart.exists_assembled
assert_no_sorry LocallyTrivialPrincipalBundle.exists_crossChart_pointCurve
assert_no_sorry LocallyTrivialPrincipalBundle.exists_crossChart_pointCurve_from
assert_no_sorry trivial_Sol_still_satisfies

/-! ## S4e. A genuine TWO-PATCH witness — the transport is not merely applicable, it is forced

Every theorem above is true, and until this section every one of them was **unexercised**.
`LocallyTrivialPrincipalBundle` had exactly one inhabitant in the repository — the
one-patch bridge `PrincipalBundle.Trivialization.toLocallyTrivial`, indexed by `Unit`
— so in every instance that existed, `i = j`, `baseSet = univ`, and
`transition = 1` (proved outright at `LocalTriviality.lean`'s probe 2). The whole
cross-chart layer collapsed to its diagonal in practice.

That is not falsity; it is the "true theorem, unwitnessed statement" shape that
`docs/WITNESS-DEPTH.md` exists to catch, and it is one grep away from being mistaken
for a discharged obligation. This section closes it.

The witness is the trivial bundle `ℝ × G → ℝ` covered by two *proper*, genuinely
different patches `Iio 1` and `Ioi 0`, with the second chart **twisted** by a constant
group element `h`. The twist is on the RIGHT precisely because the action is on the
LEFT — they commute, which is exactly why a right-twisted chart is a legal chart and a
left-twisted one is not. On it:

* `transition_twoPatch : transition false true x = h⁻¹` — a closed form, nontrivial for
  `h ≠ 1`. **This is the first time `transition ≠ 1` is exhibited in this project.**
* `chartPoint_twoPatch_ne` — the *same* coordinate names *different* points in the two
  charts, so the seam law is doing real work;
* `chartPoint_twoPatch_transport` — and it says exactly which coordinate does agree.

The last theorem is the sharpest: for the base path `γ = id`, **every** subdivision
produced by `exists_subdivision_along_path` is forced to use both patches, because
`γ 0 = 0 ∉ Ioi 0` and `γ 1 = 1 ∉ Iio 1`. So on this witness a cross-chart seam cannot
be avoided by any choice of subdivision. Found by the adversarial vacuity probe.
-/

namespace CrossChartWitness

open PrincipalBundle.LocalTrivialization

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]

/-- The left action on the trivial bundle `ℝ × G`.

    `scoped`, deliberately, and the compiler confirmed the reason: Mathlib's
    `Prod.mulAction` really does apply to `ℝ × G` for suitable `G`, so a globally
    registered instance here would sit in a diamond with it (a downstream file elaborating
    `chartPoint` on this bundle synthesised `Prod.mulAction` and reported it *not*
    definitionally equal to this one). `scoped` keeps the diamond out of every file that
    does not ask for it, while letting a consumer opt in with
    `open scoped PhysProof.CrossChartWitness`. -/
scoped instance : MulAction G (ℝ × G) where
  smul g p := (p.1, g * p.2)
  one_smul p := by
    show ((p.1, 1 * p.2) : ℝ × G) = p
    simp
  mul_smul g₁ g₂ p := by
    show ((p.1, g₁ * g₂ * p.2) : ℝ × G) = (p.1, g₁ * (g₂ * p.2))
    simp [mul_assoc]

/-- The trivial principal bundle `ℝ × G → ℝ`. -/
def trivBundle : PrincipalBundle G (ℝ × G) ℝ where
  proj := Prod.fst
  proj_continuous := continuous_fst
  proj_surjective := fun x => ⟨(x, 1), rfl⟩
  action_continuous := by
    show Continuous fun gp : G × (ℝ × G) => ((gp.2.1, gp.1 * gp.2.2) : ℝ × G)
    exact continuous_snd.fst.prodMk (continuous_fst.mul continuous_snd.snd)
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    have h2 : g * p.2 = p.2 := congrArg Prod.snd hg
    have h3 : g * p.2 = 1 * p.2 := by rw [h2, one_mul]
    exact mul_right_cancel h3
  action_transitive := fun p q hpq => ⟨q.2 * p.2⁻¹, by
    have h1 : p.1 = q.1 := hpq
    show ((p.1, q.2 * p.2⁻¹ * p.2) : ℝ × G) = q
    rw [inv_mul_cancel_right, h1]⟩
  -- Division on the trivial bundle: `(p, q) ↦ q.2 * p.2⁻¹`, continuous everywhere.
  division_continuous := ⟨fun pq => pq.2.2 * pq.1.2⁻¹,
    (continuous_snd.snd.mul continuous_fst.snd.inv).continuousOn, fun p q hpq => by
      have h1 : p.1 = q.1 := hpq
      change ((p.1, q.2 * p.2⁻¹ * p.2) : ℝ × G) = q
      rw [inv_mul_cancel_right, h1]⟩

/-- The chart over `U` **twisted** by a constant group element `h`. Equivariance holds
    because the twist multiplies on the right and the action on the left. -/
def twistChart (h : G) (U : Set ℝ) (hU : IsOpen U) :
    (trivBundle (G := G)).LocalTrivialization U where
  toFun p := (p.1, p.2 * h⁻¹)
  invFun q := (q.1, q.2 * h)
  open_baseSet := hU
  proj_toFun := fun _ _ => rfl
  proj_invFun := fun _ _ _ => rfl
  left_inv := fun p _ => by simp
  right_inv := fun _ _ _ => by simp
  continuousOn_toFun :=
    (continuous_fst.prodMk (continuous_snd.mul continuous_const)).continuousOn
  continuousOn_invFun :=
    (continuous_fst.prodMk (continuous_snd.mul continuous_const)).continuousOn
  equivariant := fun g p _ => by
    show ((p.1, g * p.2 * h⁻¹) : ℝ × G) = (p.1, g * (p.2 * h⁻¹))
    simp [mul_assoc]

/-- Two genuinely different open patches covering `ℝ`. -/
def bs : Bool → Set ℝ
  | false => Set.Iio 1
  | true => Set.Ioi 0

theorem bs_open : ∀ b, IsOpen (bs b)
  | false => isOpen_Iio
  | true => isOpen_Ioi

/-- Chart `false` is untwisted; chart `true` is twisted by `h`. -/
def charts (h : G) : ∀ b, (trivBundle (G := G)).LocalTrivialization (bs b)
  | false => twistChart 1 (bs false) (bs_open false)
  | true => twistChart h (bs true) (bs_open true)

/-- **The two-patch bundle.** -/
def twoPatch (h : G) : LocallyTrivialPrincipalBundle G (ℝ × G) ℝ Bool where
  toPrincipalBundle := trivBundle
  baseSet := bs
  open_baseSet := bs_open
  cover := by
    ext x
    simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
    by_cases hx : x < 1
    · exact ⟨false, hx⟩
    · exact ⟨true, lt_of_lt_of_le zero_lt_one (not_lt.mp hx)⟩
  triv := charts h

theorem patches_differ (h : G) :
    (twoPatch h).baseSet false ≠ (twoPatch h).baseSet true := by
  intro hcontra
  have h2 : (2 : ℝ) ∈ bs false := by
    rw [show bs false = bs true from hcontra]
    show (2 : ℝ) ∈ Set.Ioi (0 : ℝ)
    norm_num
  have hlt : (2 : ℝ) < 1 := h2
  norm_num at hlt

/-- The overlap is nonempty — so the seam hypotheses are satisfiable. -/
theorem half_mem_overlap (h : G) :
    (1 / 2 : ℝ) ∈ (twoPatch h).baseSet false ∩ (twoPatch h).baseSet true := by
  constructor
  · show (1 / 2 : ℝ) < 1; norm_num
  · show (0 : ℝ) < 1 / 2; norm_num

/-- **Closed form of the transition on the witness**: `g_{false,true} ≡ h⁻¹`. -/
theorem transition_twoPatch (h : G) (x : ℝ) :
    (twoPatch h).transition false true x = h⁻¹ := by
  show ((twoPatch h).triv true).coord (((twoPatch h).triv false).sect x) = h⁻¹
  show ((charts h true).toFun ((charts h false).invFun (x, 1))).2 = h⁻¹
  show (((x, (1 : G) * 1) : ℝ × G).2 * h⁻¹) = h⁻¹
  simp

/-- A concrete group with a genuine non-identity twist. -/
abbrev Gc := Multiplicative ℝ

/-- The twist. -/
def hc : Gc := Multiplicative.ofAdd (1 : ℝ)

theorem hc_ne_one : hc ≠ 1 := by
  intro hcon
  have h1 : (1 : ℝ) = 0 := congrArg Multiplicative.toAdd hcon
  norm_num at h1

/-- **The first nontrivial transition function in this project.** -/
theorem transition_nontrivial :
    (twoPatch hc).transition false true (1 / 2 : ℝ) ≠ 1 := by
  rw [transition_twoPatch]
  intro hcon
  exact hc_ne_one (inv_eq_one.mp hcon)

/-- **The seam law is doing real work**: the same coordinate names *different* points
    of the total space in the two charts. -/
theorem chartPoint_twoPatch_ne (c : Gc) :
    chartPoint ((twoPatch hc).triv false) c (1 / 2 : ℝ)
      ≠ chartPoint ((twoPatch hc).triv true) c (1 / 2 : ℝ) := by
  intro hcon
  have hEq := (chartPoint_eq_iff _ _ (half_mem_overlap hc).1 (half_mem_overlap hc).2 c c).mp hcon
  have h3 : c * (twoPatch hc).transition false true (1 / 2 : ℝ) = c * 1 := by
    rw [mul_one]; exact hEq.symm
  exact transition_nontrivial (mul_left_cancel h3)

/-- …and the seam law says exactly which coordinate *does* name the same point. -/
theorem chartPoint_twoPatch_transport (c : Gc) :
    chartPoint ((twoPatch hc).triv false) c (1 / 2 : ℝ)
      = chartPoint ((twoPatch hc).triv true) (c * hc⁻¹) (1 / 2 : ℝ) := by
  refine (chartPoint_eq_iff _ _ (half_mem_overlap hc).1 (half_mem_overlap hc).2 c _).mpr ?_
  -- `chartPoint_eq_iff` reports the CHART-grade transition; `transition_twoPatch` is
  -- stated at the BUNDLE grade. They are definitionally equal, so `show` re-grades.
  show c * hc⁻¹ = c * (twoPatch hc).transition false true (1 / 2 : ℝ)
  rw [transition_twoPatch]

/-- **The seam cannot be avoided.** For the base path `γ = id`, *every* subdivision
    satisfying the conclusion of `exists_subdivision_along_path` uses BOTH patches:
    window `0` must be `Iio 1` (since `γ 0 = 0 ∉ Ioi 0`) and window `N` must be `Ioi 0`
    (since `γ 1 = 1 ∉ Iio 1`). So on this witness Stage 4's transport is not merely
    applicable — it is unavoidable, for any choice of subdivision whatsoever. -/
theorem subdivision_crosses_seam :
    ∀ (t : ℕ → ℝ) (idx : ℕ → Bool) (N : ℕ), t 0 = 0 → (∀ m ≥ N, t m = 1) →
      Monotone t →
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), (id s : ℝ) ∈ (twoPatch hc).baseSet (idx n)) →
      idx 0 = false ∧ idx N = true := by
  intro t idx N ht0 htN htmono hwin
  constructor
  · have h0 : (0 : ℝ) ∈ (twoPatch hc).baseSet (idx 0) := by
      have hw := hwin 0 (t 0) ⟨le_rfl, htmono (Nat.zero_le 1)⟩
      rwa [ht0] at hw
    cases hb : idx 0 with
    | false => rfl
    | true =>
        rw [hb] at h0
        have hmem : (0 : ℝ) ∈ Set.Ioi (0 : ℝ) := h0
        simp at hmem
  · have h1 : (1 : ℝ) ∈ (twoPatch hc).baseSet (idx N) := by
      have hN1 : t N = 1 := htN N le_rfl
      have hw := hwin N (t N) ⟨le_rfl, htmono (Nat.le_succ N)⟩
      rwa [hN1] at hw
    cases hb : idx N with
    | true => rfl
    | false =>
        rw [hb] at h1
        have hmem : (1 : ℝ) ∈ Set.Iio (1 : ℝ) := h1
        simp at hmem

end CrossChartWitness

assert_no_sorry CrossChartWitness.patches_differ
assert_no_sorry CrossChartWitness.half_mem_overlap
assert_no_sorry CrossChartWitness.transition_twoPatch
assert_no_sorry CrossChartWitness.transition_nontrivial
assert_no_sorry CrossChartWitness.chartPoint_twoPatch_ne
assert_no_sorry CrossChartWitness.chartPoint_twoPatch_transport
assert_no_sorry CrossChartWitness.subdivision_crosses_seam

/-! ## Inline tests (`#check` / `example`) -/

#check @PrincipalBundle.smul_left_cancel
#check @PrincipalBundle.LocalTrivialization.chartPoint_eq_iff
#check @PrincipalBundle.LocalTrivialization.transport_trans
#check @LocallyTrivialPrincipalBundle.exists_transported_family
#check @LocallyTrivialPrincipalBundle.chartPoint_seam_agree
#check @LocallyTrivialPrincipalBundle.exists_crossChart_lift_family

end PhysProof
