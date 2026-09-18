#!/usr/bin/env python3
"""Session 905 docstring/comment hygiene for the Sturm-brick landing.
Every replacement must match EXACTLY ONCE or the script aborts without writing.
Touches docstrings and comments only; no proof body or statement is changed."""
import sys

ROOT = "/home/mischa/projects/PhysProof/.claude/worktrees/agent-ac0f538696d94449f/"
FDS = ROOT + "PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean"
PEQ = ROOT + "PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean"

fds_edits = [
# ---- (a) section docstring for the brick -----------------------------------------------
("""/-! ### The Sturm count for unreduced tridiagonal matrices (brick (i)) -/
section SturmBrick
""",
"""/-! ### The Sturm count for unreduced tridiagonal matrices (brick (i), session 905)

The polynomial route. For `H : RatHermitian n` with `H.entries` unreduced
tridiagonal, let `A_k` be the `k × k` leading principal submatrix and set
`p_k := (-1)^k · charpoly(A_k ⊗ ℝ)` (`leadPoly`); at rational `t` this is exactly
`leadingMinorSeq (A − t•1) k` (`leadingMinorSeq_eq_leadPoly_eval`). Laplace
expansion along the last row and then along the last column gives the
three-term recurrence `p_{k+2} = (a_{k+1} − X) p_{k+1} − b_k² p_k`
(`leadPoly_rec`), with `b_k ≠ 0` supplied by `IsUnreducedTridiagonal`. Each
`p_k` is real-rooted: `Matrix.IsHermitian.charpoly_eq` over ℂ descends along
`ℝ → ℂ` to a splitting of the real charpoly (`charpoly_real_of_isHermitian`).
Induction on `k` then carries a strictly interlacing pair of root enumerations
`(lam, mu)` for `(p_k, p_{k+1})` (`InterlaceData`, `interlace_all`): at each root
of `p_{k+1}` the recurrence makes the sign of `p_{k+2}` the opposite of the sign
of `p_k`, the intermediate value theorem places a root of `p_{k+2}` in every
interior gap, and the two end roots come from real-rootedness together with the
sign at the outermost root of `p_{k+1}` (`interlace_step_core`). The local Sturm
identity `sturm_step` shows that the number of roots of `p_{k+1}` strictly below
`t` exceeds that of `p_k` by exactly the `signChanges` flag
`a*b < 0 || (a == 0 && b ≠ 0)` in every zero case; summing over `k` gives
`countEigsBelow H.entries t = #{roots of p_n < t}`, and the roots of `p_n` are
`H.isHermitian.eigenvalues` with multiplicity
(`roots_charpoly_real_of_isHermitian`). The result is
`sturm_count_of_unreducedTridiagonal`, pure kernel; it closes
`bisectLimit_is_eigenvalue` and `bisectNth_converges_to_ith` (placed directly
after the brick) through the session-904 reductions.

References: Parlett, *The Symmetric Eigenvalue Problem* (SIAM Classics, 1998),
§7.4 / §8.4; Golub–Van Loan, *Matrix Computations*, §8.4.1 (the Sturm sequence
property). -/
section SturmBrick
"""),
# ---- (a) panel labels -> prose ---------------------------------------------------------
("/-- **S1** the bridge: the `k`-th leading minor of `A - t·1` is `p_k(t)`. -/",
 "/-- The bridge: the `k`-th leading minor of `A - t·1` is `p_k(t)`. -/"),
("/-- **S3** the three-term recurrence for the monic leading charpolys. -/",
 "/-- The three-term recurrence for the monic leading charpolys. -/"),
("/-- **S6** sign of a real-rooted polynomial off its roots: `lc · p(t) · (-1)^{#roots > t} > 0`. -/",
 "/-- Sign of a real-rooted polynomial off its roots: `lc · p(t) · (-1)^{#roots > t} > 0`. -/"),
("/-- roots above + roots below = all roots, off a root. -/",
 "/-- Roots above plus roots below are all the roots, off a root. -/"),
("/-- **S6'** for `lc = (-1)^k`: `p(t) · (-1)^{#roots < t} > 0` off a root. -/",
 "/-- For `lc = (-1)^k`: `p(t) · (-1)^{#roots < t} > 0` off a root. -/"),
("/-- endpoint, lower: if the sign at `c` disagrees with the sign at `-∞`, a root lies below `c`. -/",
 "/-- Endpoint, lower: if the sign at `c` disagrees with the sign at `-∞`, a root lies below `c`. -/"),
("/-- endpoint, upper. -/",
 "/-- Endpoint, upper: if the sign at `c` disagrees with the sign at `+∞`, a root lies above `c`. -/"),
("/-- **S12** real charpoly of a real matrix whose complexification is Hermitian splits with the",
 "/-- The real charpoly of a real matrix whose complexification is Hermitian splits with the"),
("/-- a symmetric rational matrix, cast to ℝ then ℂ, is Hermitian. -/",
 "/-- A symmetric rational matrix, cast to ℝ then ℂ, is Hermitian. -/"),
("/-- at `k = n` the specific Hermitian proof of the file is literally the argument. -/",
 "/-- At `k = n` the specific Hermitian proof of the file is literally the argument. -/"),
("/-- **S7e** a degree-`m` polynomial with `m` distinct known roots factors over them. -/",
 "/-- A degree-`m` polynomial with `m` distinct known roots factors over them. -/"),
("/-- root multiset of the factored form, and the count below `t` as a `Finset` count. -/",
 "/-- Root multiset of the factored form, and the count below `t` as a `Finset` count. -/"),
("/-- **S9 (I3)** -/",
 "/-- Interlacing count inequality, lower: every `lam j ≤ t` forces `mu j.castSucc < t`, so the\n"
 "`≤`-count of `lam` is at most the `<`-count of `mu`. -/"),
("/-- **S9 (I4)** -/",
 "/-- Interlacing count inequality, upper: every `mu i ≤ t` with `i = j.succ` forces `lam j < t`, so\n"
 "the `≤`-count of `mu` is at most the `<`-count of `lam` plus one (the slot `i = 0`). -/"),
("/-- **S7a** count of `lam` strictly below `mu i` is exactly `i`. -/",
 "/-- The count of `lam` strictly below `mu i` is exactly `i`. -/"),
("/-- **S7d** the \"uniform existence\" packaging: one root per slot gives a strictly monotone",
 "/-- The \"uniform existence\" packaging: one root per slot gives a strictly monotone"),
("/-- the three slot cases: `i = 0`, interior, `i = last`. -/",
 "/-- The three slot cases: `i = 0`, interior, `i = last`. -/"),
("/-! ## S7: interlacing data by induction (the heart of the route) -/",
 "/-! #### Interlacing data by induction (the heart of the route) -/"),
("/-- **S7-core** (pure polynomial): from the recurrence `r = (a - X) q - b² p`, `b ≠ 0`, a strictly",
 "/-- The interlacing induction step (pure polynomial): from the recurrence `r = (a - X) q - b² p`,\n`b ≠ 0`, a strictly"),
("/-! ## S10 + S13: the count step and the assembly -/",
 "/-! #### The count step and the assembly -/"),
("/-- **S10** the local Sturm identity (pure polynomial): the number of roots of `q` strictly below",
 "/-- The local Sturm identity (pure polynomial): the number of roots of `q` strictly below"),
("/-- **S13** THE BRICK. -/",
 """/-- **The Sturm count for unreduced tridiagonal matrices.** For every rational `t`,
`countEigsBelow H.entries t` — the sign-change count of the leading minors of
`H.entries − t•1` — equals the number of `H.isHermitian.eigenvalues` strictly
below `t`. Proved by induction on the prefix length: `interlace_all` supplies
the interlacing root enumerations of `(p_k, p_{k+1})`, `sturm_step` turns each
step into the `signChanges` flag, `leadingMinorSeq_eq_leadPoly_eval` identifies
the rational flags with polynomial evaluations, and at `k = n` the roots of
`p_n` are the Hermitian eigenvalues (`roots_charpoly_real_of_isHermitian`).
Pure kernel (session 905). -/"""),
# ---- (b) the two moved theorems' NOTE blocks -------------------------------------------
("""that something does.

-- NOTE: open. Proving this needs, in order: (i) the Sturm-sequence count
--   `countEigsBelow A t = (Finset.univ.filter (fun i => eigenvalues i < t)).card`
--   for unreduced tridiagonal `A` — the three-term recurrence for the leading
--   minors, consecutive-zero impossibility, and induction on the leading
--   principal submatrices (~600-900 LOC in-house, charter-style; Mathlib has no
--   Sturm sequence and no `Matrix.inertia`); (ii) the Gershgorin bracket lemma
--   `μ ∈ spectrum ℝ H.toRealMatrix → eigLowerBound H.entries hn < μ ∧
--   μ < eigUpperBound H.entries hn`, which the file does not yet have
--   (~60 LOC over Mathlib's `eigenvalue_mem_ball`); (iii) the bisection
--   invariant `count lo ≤ i < count hi` and its Archimedean limit
--   (~150-250 LOC; the template is in the refutation lemmas above).
--   A compiler `#eval` smoke sweep supports the statement but does NOT
--   establish it: `countEigsBelow` is monotone and runs `0 → n` on four
--   unreduced tridiagonal matrices and non-monotone on the countermodel.
--   s904: (ii) and (iii) landed sorry-free in the decomposition section below
--   (`spectrum_mem_gershgorin_bracket`, `bisectInterval_count_invariant`,
--   `ComputableReal.toReal_eq_of_approx_near`), and
--   `bisectLimit_is_eigenvalue_of_sturm` closes this statement from
--   `IsSturmCount H.entries H.isHermitian.eigenvalues` alone. Only (i), the
--   Sturm count for unreduced tridiagonal matrices, remains. -/
theorem bisectLimit_is_eigenvalue""",
"""that something does.

**PROVED 2026-09-18 (session 905)** through `bisectLimit_is_eigenvalue_of_sturm`
+ `sturm_count_of_unreducedTridiagonal`; the RESTATED history above is kept. -/
theorem bisectLimit_is_eigenvalue"""),
("""symmetric tridiagonal matrix has simple eigenvalues.

-- NOTE: open. Same three prerequisites as `bisectLimit_is_eigenvalue`; this
--   statement is the stronger of the two and implies it.
--   s904: `bisectNth_converges_to_ith_of_sturm` closes this statement from
--   `IsSturmCount H.entries H.isHermitian.eigenvalues` — the same canonical
--   hypothesis as its sibling (`hcount` transfers it to the sorted
--   enumeration, `isSturmCount_of_eigenvalues`); only brick (i) remains. -/
theorem bisectNth_converges_to_ith""",
"""symmetric tridiagonal matrix has simple eigenvalues.

**PROVED 2026-09-18 (session 905)** through `bisectNth_converges_to_ith_of_sturm`
+ `sturm_count_of_unreducedTridiagonal` (`hcount` transfers the Sturm count to the
sorted enumeration via `isSturmCount_of_eigenvalues`); the RESTATED history above
is kept. -/
theorem bisectNth_converges_to_ith"""),
# ---- (c) the s904 decomposition header + the "Once brick (i) proves" sentence ---------
("""The NOTEs on the two restated theorems above name three prerequisites. This
section lands two of them sorry-free — **(ii)** the Gershgorin bracket and
**(iii)** the bisection invariant with its Archimedean limit — and reduces both
theorems to the third, **(i)** the Sturm count, which is stated here as the
hypothesis `IsSturmCount` and NOT proved (it is the ~600-900 LOC in-house brick).
The reductions `bisectLimit_is_eigenvalue_of_sturm` and
`bisectNth_converges_to_ith_of_sturm` are pure kernel; the two `sorry`s above
are untouched and route through nothing here.
""",
"""The session-903 NOTEs on the two restated theorems `bisectLimit_is_eigenvalue`
and `bisectNth_converges_to_ith` named three prerequisites. This section lands
two of them sorry-free — **(ii)** the Gershgorin bracket and **(iii)** the
bisection invariant with its Archimedean limit — and reduces both theorems to
the third, **(i)** the Sturm count, stated here as the hypothesis `IsSturmCount`.
The reductions `bisectLimit_is_eigenvalue_of_sturm` and
`bisectNth_converges_to_ith_of_sturm` are pure kernel. Brick (i) itself landed
in session 905 as `sturm_count_of_unreducedTridiagonal` in the section directly
below this one, and the two restated theorems — `sorry` at the close of s904 —
now sit after the brick with one-line bodies through these reductions.
"""),
("""`IsHermitian.eigenvalues`. Once brick (i) proves
`IsSturmCount H.entries H.isHermitian.eigenvalues` for unreduced tridiagonal
`H.entries`, BOTH open theorems above close through these two reductions. Pure
kernel. -/""",
"""`IsHermitian.eigenvalues`. Brick (i), `sturm_count_of_unreducedTridiagonal`
(session 905, next section), proves
`IsSturmCount H.entries H.isHermitian.eigenvalues` for unreduced tridiagonal
`H.entries`, and BOTH theorems close through these two reductions. Pure
kernel. -/"""),
# ---- (e) satisfiability example after the guards (theorem name exists in file) --------
("""assert_pure_kernel bisectNth_converges_to_ith
#print axioms bisectNth_converges_to_ith
""",
"""assert_pure_kernel bisectNth_converges_to_ith
#print axioms bisectNth_converges_to_ith

-- The hypothesis is satisfiable: the file's own witness.
example : IsUnreducedTridiagonal pathTridiag3 := pathTridiag3_isUnreducedTridiagonal
"""),
]

peq_edits = [
# ---- (d) two comment references -------------------------------------------------------
("""  --   a non-sorry'd def, even though its *agreement* with Mathlib eigenvalues
  --   is sorry'd in `bisectNth_converges_to_ith` — restated 2026-09-08 under
  --   `IsUnreducedTridiagonal` after the axiom beneath it was kernel-refuted
  --   and deleted; see that theorem's docstring). The error bound itself
  --   is `ComputableReal.error_bound`, which is sorry-free.""",
"""  --   a non-sorry'd def; its *agreement* with Mathlib eigenvalues is
  --   `bisectNth_converges_to_ith` — restated 2026-09-08 under
  --   `IsUnreducedTridiagonal` after the axiom beneath it was kernel-refuted
  --   and deleted, and PROVED pure-kernel in session 905 via the in-house
  --   Sturm count `sturm_count_of_unreducedTridiagonal`; see that theorem's
  --   docstring). The error bound itself
  --   is `ComputableReal.error_bound`, which is sorry-free."""),
("""-- Honest upgrade path: once `toFiniteSpectrum` is redesigned to use
-- `H.computableEigenvalues` (blocked on bisectNth_converges_to_ith → an
-- in-house Sturm count; the pre-2026-09-08 axiom form of that theorem was
-- FALSE, see `bisectNth_converges_to_ith_hypothesis_yields_false`, so this is
-- an open construction rather than a deferred one), this theorem's third
-- conjunct should state
-- `spec[i] = (H.computableEigenvalues hn i).approx k * scale`.floor.toNat
-- for a chosen precision k. The Sturm step is an in-house build item
-- (FiniteDimSpectral.lean, ~600-900 LOC for the unreduced-tridiagonal
-- count plus ~150-250 for the bisection invariant), not a Mathlib wait,
-- we close the *structural* bridge here and leave the *eigenvalue-agreement*
-- bridge for the Mathlib frontier.""",
"""-- Honest upgrade path: once `toFiniteSpectrum` is redesigned to use
-- `H.computableEigenvalues`, this theorem's third conjunct should state
-- `spec[i] = (H.computableEigenvalues hn i).approx k * scale`.floor.toNat
-- for a chosen precision k. The eigenvalue-agreement theorem that redesign
-- rests on, `bisectNth_converges_to_ith`, is no longer the blocker: its
-- pre-2026-09-08 axiom form was FALSE (see
-- `bisectNth_converges_to_ith_hypothesis_yields_false`), it was restated
-- under `IsUnreducedTridiagonal`, and session 905 proved it pure-kernel
-- through the in-house Sturm count `sturm_count_of_unreducedTridiagonal`
-- (FiniteDimSpectral.lean). What remains open is the redesign of
-- `toFiniteSpectrum` itself; we close the *structural* bridge here."""),
]

def apply(path, edits):
    src = open(path, encoding="utf-8").read()
    for old, new in edits:
        n = src.count(old)
        if n != 1:
            print(f"ABORT {path}: expected 1 match, found {n} for:\n{old[:120]!r}", file=sys.stderr)
            sys.exit(1)
        src = src.replace(old, new, 1)
    open(path, "w", encoding="utf-8").write(src)
    print(f"{path}: {len(edits)} replacements applied")

apply(FDS, fds_edits)
apply(PEQ, peq_edits)
