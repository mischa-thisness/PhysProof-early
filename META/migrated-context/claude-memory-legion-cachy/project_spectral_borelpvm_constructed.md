---
name: project_spectral_borelpvm_constructed
description: "s742 — spectralBorelPVM : BorelPVM H CONSTRUCTED (all four fields theorems, axiom-clean); the Dynkin predicate circularity; orthogonality turning estimates into identities; and the overclaim guarded against"
metadata: 
  node_type: memory
  type: project
  originSessionId: 84623faf-a62d-46e2-91c5-eb1de96f3588
  modified: 2026-07-27T17:16:48.742Z
---

**s742 (2026-07-27, autonomous loop)** — five commits, +429 code LOC,
sorry-free, axiom closure propext/Classical.choice/Quot.sound. Commits
`1841cf122` · `d2f979709` (§10.8) · `9d3336caf` (§10.9+§10.10) · `5ea3f95ee`
(§10.11) · `1bf48949b`.

## THE RESULT

**`spectralBorelPVM : BorelPVM H` is CONSTRUCTED.** All four fields are
theorems: `proj_empty`/`proj_univ` (s739), `proj_inter` at full Borel grade
(§10.8), `proj_iUnion_disjoint` strong (§10.9). This is the object
`spectralPVM_exists_axiom` asserts at the all-sets grade, where per the bank's
§0 (Banach–Kuratowski 1929, Ulam 1930) no such object can be proved to exist in
ZFC. Built from `re⟨v,f(T)v⟩` + RMK + one real kernel + Lax–Milgram.

## THE OVERCLAIM I GUARDED AGAINST (the durable lesson)

"The spectral theorem is done" is FALSE and was very available. **A `BorelPVM`
with NO relationship to `T` satisfies all four laws.** The axiom's content is
the **tie** (`stepApprox → T`), which is unproved. This is exactly the s739
`SpectralMeasure` decorative-parameter defect one layer up — a structure that
satisfies its laws and does not know whose it is. See
[[project_spectral_stage1b_and_decorative_param]].

**pexp-742-01 (falsifier stated):** what catches this class is **withholding the
mechanical certificate**, not writing a caveat. A caveat is prose and ages; a
withheld `assert_uses_axiom_matching` is a standing question the build asks
every time. The control pair has stayed withheld since s739 and goes in only
when the tie lands.

## PATTERNS

- **Check an induction predicate for CIRCULARITY before writing it.** The
  natural Dynkin predicate `⟨E(S)x,E(U)y⟩ = ⟨x,E(S∩U)y⟩` needs σ-additivity of
  `S ↦ ⟨E(S)x,z⟩` = *strong* σ-additivity of the projections, scheduled AFTER
  the theorem being proved. Routing through the form
  (`spectralForm T (S∩U) x y = ⟨x,(E(S)∘E(U))y⟩`) dissolves it. **λ-system
  conditions are DEPENDENCIES, not checks** — phrasing the predicate is a
  scheduling decision about which theorems must already exist. Recon before
  code turned a 300–400 LOC estimate into 184.
- **Orthogonality turns estimates into IDENTITIES.**
  `‖E(⋃f)x − Sₙ‖² = μ(⋃f) − Σ_{i<n} μ(fᵢ)` exactly — no ε, no dominating
  function. Textbooks say "monotone convergence"/"Bessel" where the statement
  is an equality.
- **A structure is cheap once its fields are theorems** (§10.10 is 30 lines).
  Estimate the fields, never the structure.
- **Term-application beats the tactic form**: `induction ... using
  MeasurableSpace.induction_on_inter` could not match the motive with `x y`
  introduced; `refine ... ?_ ?_ ?_ ?_ S hS` worked immediately.

## TRAPS

- **A conditional self-reverting shell edit left the file in a THIRD state**
  (neither edit nor original) because the restore pattern was computed from
  pre-edit text — and I merged it before noticing. Rule: try the edit; if it
  fails, **restore from git**, never from a computed pattern.
- Mathlib: `borel_eq_generateFrom_Icc` + `isPiSystem_Icc` match §10.3's base
  case verbatim. `Complex.ofReal_tsum` and `tsum_mul_left` are unconditional.
- `⇑(f*g)` vs `fun t => f t * g t`: **four sessions, four builds.** Fix with a
  `@[simp]` bridge in the module.

## PRICING TEST — report, do not round

Stage 1 at **2,160 LOC** over 5 sessions (503+545+470+213+429) vs bank (i)
1,200–1,800 / (ii) 700–1,100, **with the tie still to come**. It has PASSED the
(i) ceiling. Honest answer to the pre-registered judgment rule: **neither
column** — the mathematical-kind stage overran the pessimistic estimate by
~20 % and will overrun further. Risk term missed a 5th time.

## s743 UPDATE — all three tie ingredients now exist

+147 LOC, 2 commits (`da08ad82d` §10.12, `8dcd8777d` §10.13).
- `norm_T_sq_eq_integral : ‖Tx‖² = ∫t²·χ dμ_x` — **free**: §10.1's isometry
  identity at `f := id`, since `cfcApply_id` gives `id(T)=T`. *Point an existing
  lemma at the plainest input before writing a new one.*
- `dyadic_cell_disjoint` — a shared point forces `j<k+1` AND `k<j+1` over ℤ.
  (`Set.Ico_disjoint_Ico_consecutive` does NOT exist.)
- **`inner_cfc_specProj_borel`** — the symbol pairing `⟨g(T)x,E(S)y⟩ = ∫g·1_S dμ`
  at FULL BOREL grade (3rd Dynkin induction). This was the isolated cost.

**KEY TECHNIQUE — match limits, not sums.** The `iUnion` λ-case has an integral
side giving a `HasSum` (`hasSum_integral_iUnion`) and an operator side giving
only a `Tendsto` over `Finset.range` (§10.9 is stated that way, and a `HasSum`
there would need unproved summability of a family of VECTORS). Convert the
`HasSum` DOWN via `tendsto_sum_nat` + `tendsto_nhds_unique`. **Weaken the strong
side; never strengthen the weak one** (pexp-743-01, falsifier stated).

**THE LEDGER STOPPED BEING ONE-SIDED.** Reaching the PVM without the Borel
functional calculus was cheaper at four steps; at the tie it is DEARER. The
textbook writes `Sₙ = sₙ(T)` and bounds `‖(sₙ−id)(T)x‖` by the calculus's
isometry — one line. Ours is a sum of projections, so the same fact needs a
three-term expansion. **Open question, now live rather than rhetorical:** is
avoiding the Borel calculus a saving or a deferral?

## s744 UPDATE — no conceptual ingredient outstanding

`95b2187b9` §10.14. **`inner_specProj_T : ⟨Tx, E(S)y⟩ = ∫ idCut·1_S dμ`** for
every Borel S — the tie's cross term at full generality.

- **`idCut T = t·χ(t)` and `idCut(T) = T` OUTRIGHT, not approximately.** The
  calculus is BLIND OUTSIDE THE SPECTRUM, so a symbol that merely *agrees with*
  `id` on σ(T) has the *same image*. Replaces an approximation-and-limit
  argument with a `cfcApply_congr`. **Pattern: when a symbol is out of the
  required class, look for something EQUAL to it on the spectrum, not close.**
- Cost: `inner_cfc_specProj_symbol`, `inner_cfc_specProj_borel` and
  `tendsto_formIntegralOf` all generalized from a hard-wired bound of 1 to an
  arbitrary `C` (idCut is bounded by specRadius+1). Existing call sites pass
  `(C := 1)`. **Trap: generalize the LEAF first** — changing the two consumers
  first failed *inside* a consumer, naming neither the hypothesis nor the leaf.
- `positivity` cannot do `|t|*|0| ≤ specRadius+1`; use `rw [hz]; simp only
  [abs_zero, mul_zero]` + `linarith [specRadius_nonneg]`.

**THE TAIL DOES NOT EXIST — and I scheduled it in TWO journals (s742, s743).**
`μ_x` is supported on a fixed compact ball (s738), so for `n > specRadius T`
the grid `[−n,n)` covers everything and the outside is null. Spectral-theorem
proofs have a tail step for **unbounded** operators; for bounded ones the
textbooks work on σ(T) from the start. A real fact from a neighbouring case,
carried across without checking, into published artifacts, twice.

**pexp-744-01 (falsifier stated):** s741's "my surviving errors are causal
claims about infrastructure" was TOO NARROW. The pattern is **forward claims
about work not yet done** — what will be needed, what will be hard, where the
wall is. The kernel checks what is proved; nothing checks what I say is left.
Proposed fix: tag every remaining-work item *derived* / *checked* / *assumed*.

**Fourth unanticipated reuse of the s738 cutoff** (support control → isometry
identity → cutoff-harmless → compactly-supported identity). *Lemmas that
LOCALIZE an object get reused far more than lemmas that COMPUTE one.*

## NEXT

**The dyadic grid algebra ONLY** (est. revised DOWN to 200–350 LOC since the
tail is vacuous): expand `‖Sₙx − Tx‖²` over `Finset.range (2*n*2^n)` with
`ik = -(n:ℤ)*2^n + k`; `dyadic_cell_disjoint` for the diagonal term,
`inner_specProj_T` for the cross term; collapse to `∫(sₙ−t)²dμ_x`; bound by
`4⁻ⁿ‖x‖²` via `|sₙ(t)−t| ≤ 2⁻ⁿ` on the grid. Then the control pair, then the
supersession claim. Running total **2,357 LOC**, 31% past the (i) ceiling.

(superseded detail below)

**The dyadic tie only** — all ingredients exist; what remains is the grid
bookkeeping: expand over `stepApprox`'s `Finset.range (2*n*2^n)` with
`ik = -(n:ℤ)*2^n + k`, apply disjointness + the pairing termwise, collapse to
`∫(sₙ−t)²dμ ≤ 4⁻ⁿ‖x‖²`, then the tail `E([−n,n))→I`. Est. 300–500 LOC.
Running total: **2,307 LOC**, 28% past the (i) ceiling.

(superseded detail below)

**The dyadic tie only.** Decomposition recorded in §10.11 with brick 1 landed
(`inner_cfc_specProj_symbol : ⟨g(T)x,E(U)y⟩ = ∫ g·1_U dμ`). Remaining: the
dyadic L² estimate `Σλ_k²μ(I_k) − 2Σλ_k∫_{I_k}t dμ + ∫t²dμ = ∫(sₙ−t)²dμ ≤
4⁻ⁿ‖x‖²` plus the tail `E([−n,n))→I`. Est. 300–500 LOC. **Open uncertainty:**
we reached all four PVM laws WITHOUT the Borel functional calculus, reversing
the textbook order — if the tie needs it, remaining Layer-1 work is larger.
See [[project_spectral_mixed_law_and_prediction_kinds]],
[[project_spectral_stage1c_idempotence]].
