# Session 463 — 2026-05-22 (the Gell-Mann matrices are a basis — over ℂ)

## Goal

Brick 3a of the su(3) matrix-commutator bridge: prove the eight Gell-Mann
matrices are linearly independent. This is the prerequisite for brick 3b's
Jacobi transfer (re-deriving `gellMann_satisfiesJacobi` from the matrix
commutator's free Jacobi identity through the bridge, retiring the eight
512-case `jacAt` slices).

**Outcome:** `gellMannMatrix_linearIndependent : LinearIndependent ℂ
gellMannMatrix` landed — one sorry-free axiom-clean theorem. Full build green.
The route to it ran through a real Mathlib-instance swamp on the `ℝ`-version,
which forced (and motivated) a reformulation to the ℂ-version — which turned
out to be the form brick 3b actually wants.

## What we proved

`gellMannMatrix_linearIndependent : LinearIndependent ℂ gellMannMatrix` —
the eight Gell-Mann matrices are ℂ-linearly independent (a basis of the
traceless `3×3` complex matrices). Proof structure: `Fintype.linearIndependent_iff`
reduces to `∀ c, ∑ a, c a • λ_a = 0 → ∀ a, c a = 0`. Eight distinguishing entry
equations are extracted by `congrFun` against `Matrix.ext_iff` —
`(0,1)`/`(1,0)` separate `λ₁,λ₂`; `(0,2)`/`(2,0)` separate `λ₄,λ₅`;
`(1,2)`/`(2,1)` separate `λ₆,λ₇`; the diagonal `(0,0)`/`(1,1)` separate `λ₃`
and the rescaled `√3·λ₈`. After `Complex.ext_iff` re/im-splits each entry, the
real linear system is solved by `fin_cases a <;> (apply Complex.ext <;>
simp_all <;> linarith)`. ~30 LOC including a long docstring.

## What we advanced but didn't complete

Brick 3b — the Jacobi transfer + `jacAt` retirement. With the bridge (brick 2)
and ℂ-linear independence (this brick) in hand, the matrix commutator's free
Jacobi identity transfers onto `gellMann` as `gellMann_satisfiesJacobi`; the
eight `jacAt` slices then become deletable (a net build-time win, since the
bridge's 576 leaves are about a seventh of `jacAt`'s 4096). Brick 3b is the
next iteration: the index algebra connecting `⁅⁅·,·⁆,·⁆` expanded twice via
the bridge to `SatisfiesJacobi`'s exact form, plus the
`Complex.ofReal_eq_zero` step to extract the real coefficient vanishing from
the ℂ-linear-independence conclusion.

## What worked / what didn't

- **Didn't work, multiple times: the ℝ-version.** I first stated `LinearIndependent
  ℝ gellMannMatrix` (the "obvious" form for a real Lie algebra) and tried the
  entry-extraction + re/im route. `simp` consistently failed to reduce
  `(g a • (z:ℂ)).re` for `g a : ℝ` — the obvious lemmas `Complex.smul_re`,
  `Complex.real_smul`, and even `Algebra.smul_def` and a custom helper
  `rsmul : ∀ (r:ℝ)(z:ℂ), r • z = (r:ℂ) * z` were in the simp set and *none of
  them fired*. Each rebuild took two hundred-odd seconds; each one bought one
  bit of information. The root cause came from grepping `Mathlib/Data/Complex/Basic.lean`:
  `Complex` carries a `scoped instance instSMulRealComplex` used internally to
  bootstrap the module structure, and `Complex.smul_re`/`real_smul` are theorems
  about *that* scoped instance — they silently don't match the canonical
  `Module ℝ ℂ` smul that the matrix machinery actually uses. Two definitionally
  equal but syntactically distinct `SMul ℝ ℂ` instances; simp's discrimination
  tree sees them as different.
- **Worked: reformulate to ℂ.** The matrix Jacobi-transfer (brick 3b) expands
  the bridge `⁅λ_b,λ_c⁆ = 2i · ∑ₐ (gellMann a b c : ℂ) • λ_a` — note the
  coefficients are *already cast to ℂ*. So brick 3b actually needs `LinearIndependent
  ℂ gellMannMatrix`, not the ℝ-version. The ℂ-version *also* dodges every smul
  hazard: ℂ-on-ℂ scalar multiplication is plain multiplication via `smul_eq_mul`
  (THE clean lemma — `SMul ℂ ℂ` is `Mul.toSMul`, no scoped/canonical ambiguity
  for a ring acting on itself). The ℂ-version needs more distinguishing entries
  (8 instead of 5) because the re/im argument inside each entry can no longer
  distinguish coefficient pairs — but the proof is mechanical and short.
- **Considered and rejected: keep grinding the ℝ-version.** Per the Effort
  Protocol, RED = keep trying. I burned six builds chasing the ℝ-version smul
  before grepping. Past a point, "keep trying" with the same approach is
  stubbornness; the right escalation was to *change the question*. The ℂ-version
  both sidestepped the friction and matched brick 3b's actual need — that's a
  real reformulation win, not a punt.

## Proof patterns discovered

- **Pick the encoding that matches the downstream need.** A choice of statement
  (ℝ-linear vs ℂ-linear independence) can interact strongly with Mathlib's
  encoding hazards. Before committing to a formulation, look at what consumes
  its conclusion: the bridge theorem hands ℂ-coefficients, so the consumer needs
  ℂ-linear independence. Stating the ℝ-version "because su(3) is a real Lie
  algebra" was reflex; the ℂ-version was both technically cleaner and downstream-
  correct. The pattern: when a formulation looks "morally right" but fights
  the tooling, check the downstream usage — sometimes the morally-right form
  is also wrong about what comes next.
- **For `(r • z).re` with `r : ℝ`, `z : ℂ` — beware the scoped instance.**
  `Complex.smul_re`, `Complex.real_smul`, and `instSMulRealComplex` form a
  self-contained set used internally to bootstrap `Module ℝ ℂ`; downstream
  canonical `Module ℝ ℂ` smul is a distinct instance term. Lemmas about one
  don't fire on the other. When `simp` mysteriously won't reduce a smul-re,
  this is the suspect. The robust fix is to recast the question in a setting
  where the canonical smul *is* multiplication (i.e., ring-on-self via
  `smul_eq_mul`), not to chase the lemma.

## Difficulty calibration

`gellMannMatrix_linearIndependent`: predicted MEDIUM, ~60-120 LOC; actual ~30 LOC,
much shorter than predicted. The risk was named as "the linear-independence
proof may want a basis-of-a-known-space argument that is itself a small
case-bash," but `fin_cases a <;> (apply Complex.ext <;> simp_all <;>
linarith)` is a one-line combinator handling all 8 cases × 2 (re/im)
uniformly once the entries are unfolded. **But** the *path* to those 30 lines
ran through ~6 failed ℝ-version builds, an hour of debugging, and a `grep` of
`Complex/Basic.lean`. LOC is a poor proxy for difficulty when the friction is
encoding-not-mathematics.

## Literature

**The Gell-Mann matrices as a basis** — every introductory QCD reference (e.g.
Greiner & Müller, *Quantum Mechanics: Symmetries*, ch. 8) states the eight
λ matrices form a basis of the traceless Hermitian `3×3` complex matrices.
The complex-linear span is the same 8-dimensional space (traceless complex
matrices); over ℂ they remain a basis. The formalised statement uses ℂ-linear
independence because that's the form the matrix-commutator bridge naturally
hands the downstream Jacobi transfer.

**Mathlib's `LinearIndependent` API** — `Fintype.linearIndependent_iff` is the
standard reduction to "every coefficient family that sums to zero is the zero
family." Combined with `Matrix.ext_iff` for entry extraction and `Complex.ext_iff`
for the re/im split, it gives a uniform pattern for proving linear independence
of finite families in `Matrix _ _ ℂ`.

## Formalization insights

**(a) What Lean forced precision on.** The implicit choice between "ℂ as
ℝ-module" and "ℂ as ℂ-module" looks notationally trivial in prose — physics
calls both "ℂ" without comment. Lean does not: it carries two `SMul ℝ ℂ`
instances (the bootstrap-scoped one and the canonical), and the choice of
which lemma applies to a term depends on which instance the term was elaborated
with. The mathematics is invariant under the choice; the formal proof is not.
This is the textbook hazard of formalised algebra: instance choices are
load-bearing in a way prose can ignore.

**(b) What was revealing.** The reformulation from ℝ-LI to ℂ-LI didn't change
the *content* of the theorem in any way a physicist would notice. The eight
λ matrices are linearly independent over either field — the statements differ
in formal flavour but agree on every case anyone cares about. And yet one was
provable in 30 lines of `simp_all <;> linarith` and the other was unprovable
without a multi-hour debugging arc. The lesson is not "ℂ is better" — it is
that two formally equivalent statements can have wildly different
encoding-difficulty, and that the cheaper one is usually the one whose smul
lives on a ring acting on itself, where `smul_eq_mul` resolves all instance
ambiguity.

## In plain language
The session proved that eight specific 3x3 number grids — the Gell-Mann matrices physicists use for the strong force — are genuinely independent building blocks: no one grid can be rebuilt by scaling and stacking the other seven, so together they form a complete, non-redundant set that spans every traceless grid. The proof pins each grid down at a particular cell where it, and it alone, is forced to be nonzero — much like telling eight overlapping rubber stamps apart by finding, for each one, a spot on the page only that stamp could have inked. A side-lesson: switching the mixing rule from real to complex scalars made the same fact fall out cleanly, because complex-times-complex is just ordinary multiplication with no hidden bookkeeping ambiguity.
Analogy confidence: 82/100

## How this connects to the mass gap

Charter Layer 6 — the Lie-algebraic foundations of gauge theory — needs a
verified-basis statement for the gauge algebra's generators in order to
extract scalar coefficients from algebraic identities (the Jacobi identity,
the Killing form's components, Ad-invariance). For su(3) specifically, this
brick is the last prerequisite before brick 3b can transfer the matrix
commutator's free Jacobi identity onto the `gellMann` structure-constant
table — a route that, once complete, lets us delete eight 512-case `jacOnAt`
slices that currently impose a build-time tax on `Curvature.lean`. The
matrix-commutator-bridge arc as a whole replaces a case-bash proof with a
structural one; brick 3a is the linear-algebra cog that the bridge turns.

## What should happen next

### Previous predictions

Session 462 predicted MEDIUM ~60-120 LOC with the risk in the linear-system
solving. Both predictions were off in revealing ways: the proof itself was
30 LOC, but the *path* to it ran through a Mathlib-instance swamp that
forced a reformulation. Risk mis-located again, this time in the encoding
not the mathematics.

### Predictions for next session

- **Brick 3b** — the Jacobi transfer + `jacAt` retirement (`Curvature.lean`,
  new). Estimate MEDIUM-HARD, ~100-180 LOC. Two parts: (a) the index algebra
  expanding `⁅⁅λ_i,λ_j⁆,λ_k⁆ + cyc` via the bridge twice into
  `(2i)² · ∑_p (...) • λ_p = 0`, then applying `gellMannMatrix_linearIndependent`
  to extract the coefficient vanishing; (b) `Complex.ofReal_eq_zero` to pass
  from "the ℂ-coefficient is 0" to "the ℝ-valued `gellMann` sum is 0",
  which is the form `SatisfiesJacobi gellMann` wants. Once both close,
  `jacAt0…jacAt7` can be deleted and `gellMann_satisfiesJacobi` re-derived
  through the matrix route. Key risk: the index relabelling between
  "what the Jacobi expansion gives" and "what `SatisfiesJacobi` states" is
  a Finset.sum manipulation that's mechanical but easy to get wrong.

## Open questions

The two-instance `SMul ℝ ℂ` hazard surfaced here will recur. Mathlib has a
documented reason for it (the comment in `Complex/Basic.lean`: "to avoid
situations like instance synthesis of `SMul ℂ ℂ` trying to proceed via
`SMul ℂ ℝ`"). It is structural to how `Complex` bootstraps its module
structure. Any future project work touching `r : ℝ` smul `z : ℂ` — the
`re`/`im` of which is, in physics, a daily occurrence — will hit the same
silently-non-firing simp. Does the project want a small `Helpers/Complex.lean`
with a documented set of "use these, not the obvious ones" lemmas?
Maybe one for `re`/`im` of canonical-`Module ℝ ℂ`-smul. The cost is a file;
the benefit is hours not lost the next time.

---

## Sorry status changes

No open sorrys changed status — charter build-queue construction, regime had
zero attackable sorrys. 1 new sorry-free declaration added.

Scanner (pre-cycle): 3 open (permanent paper-§8 admissions), 802 done.

## Session audit

Full `lake build` green — `Found 0 errors in 5690 declarations`, all 6
linters passed. The new theorem is axiom-clean (no new axioms — pure Mathlib +
brick-1's matrices) and sorry-free (`assert_no_sorry gellMannMatrix_linearIndependent`
passes). Additive change.

## Files modified

- `PhysProof/Geometry/FiberBundle/Curvature.lean` (+31 lines) — the ℂ-linear-
  independence theorem + its docstring + a guard. Committed as `58885d2e`.

## Activity log highlights

- Stated `LinearIndependent ℝ gellMannMatrix` first; six failed simp-rewrite
  builds chasing `(r • z).re` reduction; `grep`-ed `Mathlib/Data/Complex/Basic.lean`
  and found the `scoped instance instSMulRealComplex` — `Complex.smul_re`
  and `real_smul` are theorems about the scoped instance, not the canonical
  Module-ℝ-ℂ one that the matrix entries carry.
- Reformulated to `LinearIndependent ℂ gellMannMatrix` — ℂ-on-ℂ smul is plain
  multiplication, no instance ambiguity. Probe built clean on first try.
- Transplanted into `Curvature.lean`; full build green; committed `58885d2e`.
- Heartbeat 199 prepended to `Claude.Nature.md` reflecting on the two-instance
  hazard and the "read the source before guessing the lemma name" lesson.
