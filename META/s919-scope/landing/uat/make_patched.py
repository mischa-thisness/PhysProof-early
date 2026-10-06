#!/usr/bin/env python3
"""Build the s919 UAT-landing candidate of NeuralApproximation.lean.

Reads the pristine tracked file, applies exact-once replacements, and writes
  NeuralApproximation.lean.new        (the exact in-tree candidate)
  NeuralApproximationPatched.lean     (candidate + library options + #print block)
Never touches the tracked file.
"""
import pathlib

ROOT = pathlib.Path('/home/mischa/projects/PhysProof')
SRC = ROOT / 'PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean'
U = ROOT / 'META/s919-scope/landing/uat'

src = SRC.read_text()
out = src


def rep(old, new):
    global out
    c = out.count(old)
    assert c == 1, (c, old[:120])
    out = out.replace(old, new)


# --- Block A: section doc + axiom -> helpers + theorem -----------------------
start = out.index('/-! ### Multivariate scalar Cybenko UAT — principled named-referent axiom')
end_marker = '          + b₂ - f x| ≤ ε\n\n/-- **Sub-obligation B'
end = out.index(end_marker) + len('          + b₂ - f x| ≤ ε\n')
assert out.count(end_marker) == 1
blockA = (U / 'blockA.txt').read_text()
out = out[:start] + blockA + out[end:]

# --- PLAIN header ---------------------------------------------------------
rep("""than merely looking like it does. The catch it openly flags (the dashed amber piece): it trusts that a good-enough sketch *exists* without yet showing how to draw every piece from scratch.
confidence: 74
breaks: The rulers capture ReLU piecewise-linear nets but the drawing hides the compact-domain and continuity hypotheses plus the interval-bound-propagation machinery, and reads the open existence claim as one missing piece rather than the whole construction being deferred.""",
    """than merely looking like it does. Until session 919 one piece was taken on trust — that a good-enough sketch *exists* for a hill over a whole landscape, not just along one road. It is now drawn from scratch as well: the landscape is built out of ripples that each run along a single road, and each ripple is sketched with rulers.
confidence: 72
breaks: The rulers capture ReLU piecewise-linear nets but the drawing hides the compact-domain and continuity hypotheses plus the interval-bound-propagation machinery; the "ripples along a road" are ridge cosines combined by the Stone-Weierstrass theorem, which the picture does not show.""")
rep("""  <polyline points="10,54 22,42 34,33 46,34" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="46" y1="34" x2="58" y2="44" stroke="var(--amber)" stroke-dasharray="3 2.5" stroke-width="2.2"/>
  <polyline points="58,44 70,49" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="22" cy="42" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="34" cy="33" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="58" cy="44" r="2" fill="var(--amber)" stroke="var(--amber)"/>""",
    """  <polyline points="10,54 22,42 34,33 46,34 58,44 70,49" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="22" cy="42" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="34" cy="33" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="46" cy="34" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="58" cy="44" r="2" fill="var(--green)" stroke="var(--green)"/>""")

# --- Block C: s345 section status note ------------------------------------
rep("""a single principled Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`.

Session 345 (this iteration)""",
    """a single principled Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`.

**Status (session 919).** Every obligation below is now a theorem: the
residual `coordPolynomialFunction_uniform_relu_approximable` since s348
(through the scalar statement `multivariate_continuous_to_shallow_relu_uat_axiom`),
and that scalar statement itself since s919. The chain rests on `propext`,
`Classical.choice` and `Quot.sound` only. The text below is the s345 plan,
kept as the record.

Session 345 (this iteration)""")

# --- Block B: coordPolynomialFunction_uniform_relu_approximable -------------
rep("""    REFERENT.** This declaration is no longer an axiom. It is now a
    *theorem* that proves from a strictly more principled smaller
    sub-axiom: `multivariate_continuous_to_shallow_relu_uat_axiom`,
    the textbook multivariate Cybenko 1989 / Hornik 1991 statement
    (single output, continuous target, shallow ReLU MLP).

    The decomposition isolates the architecture-lift content (Cybenko's
    discriminatory-function argument; Hahn-Banach via the dual of
    `C(K, ℝ)`; signed Riesz-Markov-Kakutani — none of these in Mathlib
    v4.30 yet) from the polynomial-decomposition content (Phases A-E,
    fully proved across sessions 345-347).

    The k-output theorem-form proof composes k applications of the new
    scalar sub-axiom plus `mlpConcat*` stacking (similar to the""",
    """    REFERENT.** This declaration is no longer an axiom. It is now a
    *theorem* that proves from a strictly more principled smaller
    statement: `multivariate_continuous_to_shallow_relu_uat_axiom`,
    the textbook multivariate Cybenko 1989 / Hornik 1991 statement
    (single output, continuous target, shallow ReLU MLP). That statement
    was an axiom from s348 to s918 and is a theorem since s919 (ridge
    cosines + Stone-Weierstrass + the scalar UAT; see its docstring), so
    this theorem rests on `propext`, `Classical.choice` and `Quot.sound`
    only.

    The decomposition isolated the architecture-lift content from the
    polynomial-decomposition content (Phases A-E, fully proved across
    sessions 345-347).

    The k-output theorem-form proof composes k applications of the
    scalar statement plus `mlpConcat*` stacking (similar to the""")
rep("""  -- underlying function is automatically continuous). Apply the scalar
  -- sub-axiom `multivariate_continuous_to_shallow_relu_uat_axiom` to
  -- each output, then stack via `mlpConcat*`. The hypothesis
  -- `_hg : ∀ i, g i ∈ coordSubalgebra n` is unused at this composition
  -- level — Phase A-E content is implicit in the sub-axiom retirement
  -- path (continuous functions are approximable, and polynomial
  -- subalgebra elements are a priori continuous).""",
    """  -- underlying function is automatically continuous). Apply the scalar
  -- UAT `multivariate_continuous_to_shallow_relu_uat_axiom` (a theorem
  -- since s919) to each output, then stack via `mlpConcat*`. The
  -- hypothesis `_hg : ∀ i, g i ∈ coordSubalgebra n` is unused at this
  -- composition level — continuous functions are approximable, and
  -- polynomial subalgebra elements are a priori continuous.""")
rep("    -- Apply scalar sub-axiom to the (k+1)-th output.",
    "    -- Apply the scalar UAT to the (k+1)-th output.")
rep("    · -- New (last) output coordinate: use scalar sub-axiom bound.",
    "    · -- New (last) output coordinate: use the scalar UAT bound.")

# --- Block D: Phase F section doc -------------------------------------------
rep("""approximator to a single-hidden-layer architecture is the **multivariate
Cybenko 1989 / Hornik 1991 UAT itself** — Hahn-Banach via the dual of
`C(K, ℝ)`, which is not present in Mathlib v4.30. In 1D the lift is exact
via the **PL representation theorem** (any continuous PL function with `n`
breakpoints is a single-hidden-layer ReLU MLP with `O(n)` units); in
n ≥ 2 dimensions there is no equivalent constructive PL→shallow lift.""",
    """approximator to a single-hidden-layer architecture is the **multivariate
Cybenko 1989 / Hornik 1991 UAT itself**. In 1D the lift is exact via the
**PL representation theorem** (any continuous PL function with `n`
breakpoints is a single-hidden-layer ReLU MLP with `O(n)` units); in
n ≥ 2 dimensions there is no equivalent constructive PL→shallow lift.
Session 348 read the n ≥ 2 lift as needing Hahn-Banach via the dual of
`C(K, ℝ)`; session 919 proved it without (ridge cosines +
Stone-Weierstrass + the 1D scalar UAT — see
`multivariate_continuous_to_shallow_relu_uat_axiom`).""")
rep("""**Named referent for the remaining n ≥ 2 architecture-lift gap:**
`multivariate_continuous_to_shallow_relu_uat` (Cybenko 1989 / Hornik 1991).
This is the same obligation that the original session-250 axiom packaged.
The Phase A→E decomposition isolates the "polynomial → value approximation"
part (provable, ~1100 lines, no Hahn-Banach) from the "value → shallow MLP"
part (Hahn-Banach-required, ~2000 lines).""",
    """**Named referent for the n ≥ 2 architecture-lift step:**
`multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989 /
Hornik 1991) — a theorem since session 919. This is the same obligation
that the original session-250 axiom packaged. The Phase A→E decomposition
isolates the "polynomial → value approximation" part (~1100 lines, no
Hahn-Banach) from the "value → shallow MLP" part (estimated in s348 at
~2000 Hahn-Banach lines; proved in s919 in ~250 lines without it).""")

# --- Block E: value-level docstring -------------------------------------------
rep("""    "value → single-hidden-layer architecture" content (Cybenko 1989,
    Hahn-Banach-required, named referent
    `multivariate_continuous_to_shallow_relu_uat`).

    The function `f` is *not* claimed to be a single-hidden-layer
    `reluMLP`; it is an arbitrary value-level function. Lifting `f` to
    `reluMLP` shape requires the multivariate UAT (the deferred gap).""",
    """    "value → single-hidden-layer architecture" content (Cybenko 1989,
    named referent `multivariate_continuous_to_shallow_relu_uat_axiom`,
    a theorem since session 919).

    The function `f` is *not* claimed to be a single-hidden-layer
    `reluMLP`; it is an arbitrary value-level function. Lifting `f` to
    `reluMLP` shape is the multivariate UAT (proved in session 919).""")

# --- Block F: n = 1 docstring -------------------------------------------------
rep("""    This closes the `n = 1` case **without** the multivariate UAT gap that
    the n ≥ 2 case requires. -/""",
    """    This closes the `n = 1` case **without** the multivariate UAT that
    the n ≥ 2 case uses (an axiom until session 919). -/""")

# --- Block G: multivariate_UAT_relu_mlp_certified ---------------------------
rep("""    2. By `coordPolynomialFunction_uniform_relu_approximable` (the
       residual axiom), the multivariate polynomial vector""",
    """    2. By `coordPolynomialFunction_uniform_relu_approximable` (the
       s345 residual axiom; a theorem since s348, axiom-free since s919),
       the multivariate polynomial vector""")
rep("""    above) plus (b) a smaller axiom about ReLU approximation of
    *polynomial* targets. The smaller axiom is constructively retirable
    via Yarotsky's 2017 triangular-wave squaring, an explicit
    polynomial-time algorithm rather than the existential Hahn-Banach
    argument. -/""",
    """    above) plus (b) ReLU approximation of *polynomial* targets
    (`coordPolynomialFunction_uniform_relu_approximable`, an axiom in s345,
    a theorem since s348). Since session 919 (b) rests on no axiom either —
    its scalar step `multivariate_continuous_to_shallow_relu_uat_axiom` is
    proved — so this theorem's closure is `propext`, `Classical.choice`
    and `Quot.sound`. -/""")
rep("""  -- (Use ε/4 so that the polynomial-side Mathlib-debt axiom can also
  --  use ε/4 and the triangle inequality gives total ≤ ε.)""",
    """  -- (Use ε/4 so that the polynomial-side step can also use ε/4 and the
  --  triangle inequality gives total ≤ ε.)""")
rep("  -- Step 2: the residual Mathlib-debt axiom — ReLU approximation of polynomials.",
    "  -- Step 2: ReLU approximation of polynomials (a theorem; axiom-free since s919).")

# --- Block H: universal_approximation_certified_unconditional ---------------
rep("""/-- **UNCONDITIONAL Universal Approximation Theorem (certified form) — OPEN.**""",
    """/-- **UNCONDITIONAL Universal Approximation Theorem (certified form) — PROVED;
    axiom-free since session 919.**""")
rep("""    Companion to the conditional-form `universal_approximation_certified`
    above (session 247). -/
theorem universal_approximation_certified_unconditional""",
    """    Companion to the conditional-form `universal_approximation_certified`
    above (session 247). Every case is proved; the general case `n ≥ 2`
    goes through `multivariate_UAT_relu_mlp_certified`, whose last axiom
    dependency (`multivariate_continuous_to_shallow_relu_uat_axiom`) became
    a theorem in session 919, so the closure is `propext`,
    `Classical.choice` and `Quot.sound`. -/
theorem universal_approximation_certified_unconditional""")
rep("""  -- Three degenerate cases have honest proofs; the general case
  -- (n ≥ 1, k ≥ 1, K nonempty) invokes the multivariate Cybenko UAT via `sorry`.""",
    """  -- Three degenerate cases have honest proofs; the general case
  -- (n ≥ 1, k ≥ 1, K nonempty) goes through the scalar UAT (n = 1) or the
  -- multivariate UAT (n ≥ 2), both theorems.""")
rep("""          -- POSTMORTEM (session 250):
""",
    """          -- POSTMORTEM (session 250) — kept as the record; superseded. Since
          -- session 919 this case rests on no axiom (see the NOTE below).
""")
rep("""  --   Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`
  --   (Cybenko 1989 Thm 2 / Leshno-Lin-Pinkus 1993). The axiom's
  --   retirement path is documented in its docstring.
""",
    """  --   Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`
  --   (Cybenko 1989 Thm 2 / Leshno-Lin-Pinkus 1993). The axiom's
  --   retirement path is documented in its docstring.
  --   Since session 345 that is a theorem; its last axiom dependency,
  --   `multivariate_continuous_to_shallow_relu_uat_axiom`, was proved in
  --   session 919, so this theorem is pure kernel.
""")
rep("""      unconditional, honest, with explicit inputs.
      Deferred as a single named obligation to make the missing
      Mathlib-debt visible. See POSTMORTEM in
      `universal_approximation_certified_unconditional` above. -/""",
    """      unconditional, honest, with explicit inputs. Split out in session 250
      as a single named obligation; proved through
      `multivariate_UAT_relu_mlp_certified`, axiom-free since session 919. -/""")
rep("""      --   (K is Nontrivial). Invoke the principled Mathlib-debt axiom
      --   `multivariate_UAT_relu_mlp_certified` (declared above). The
      --   axiom encapsulates Cybenko 1989 Thm 2 / Leshno-Lin-Pinkus 1993
      --   (~1500-3000 lines of Lean). Every weaker case (K = ∅, k = 0,
      --   n = 0, n = 1, K singleton) is proved honestly above/below.""",
    """      --   (K is Nontrivial). Invoke `multivariate_UAT_relu_mlp_certified`
      --   (proved above; Cybenko 1989 Thm 2 / Leshno-Lin-Pinkus 1993; an
      --   axiom in s250, a theorem since s345, axiom-free since s919).
      --   Every weaker case (K = ∅, k = 0, n = 0, n = 1, K singleton) is
      --   proved honestly above/below.""")
rep("""    --   5.6 n ≥ 2, K Nontrivial: Mathlib-debt axiom
    --       `multivariate_UAT_relu_mlp_certified` (Subcase 5b, session 250
    --       iter 3). Principled axiom; see docstring for retirement path.""",
    """    --   5.6 n ≥ 2, K Nontrivial: `multivariate_UAT_relu_mlp_certified`
    --       (Subcase 5b, session 250 iter 3; an axiom then, a theorem since
    --       s345, axiom-free since s919).""")

# --- Block I: #print block comment ----------------------------------------
rep("""-- (Phases A-E) is fully proved with no Hahn-Banach and no measure theory.
#check @multivariate_continuous_to_shallow_relu_uat_axiom""",
    """-- (Phases A-E) is fully proved with no Hahn-Banach and no measure theory.
-- Session 919: that sub-axiom is now a THEOREM under the same name (ridge
-- cosines + Stone-Weierstrass + the scalar UAT), so all three print
-- `[propext, Classical.choice, Quot.sound]`.
#check @multivariate_continuous_to_shallow_relu_uat_axiom""")

# --- Block J: guards ----------------------------------------------------------
rep("""assert_no_sorry coordPolynomialFunction_uniform_relu_approximable
end PhysProof""",
    """assert_no_sorry coordPolynomialFunction_uniform_relu_approximable
-- Session 919 — that sub-axiom is a THEOREM (same name, same statement):
-- ridge cosines + Stone-Weierstrass + the scalar UAT. It and the three
-- declarations that consumed it rest on the kernel three only.
assert_no_sorry multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel ShallowRelu.approx_of_continuous
assert_pure_kernel coordPolynomialFunction_uniform_relu_approximable
assert_pure_kernel multivariate_UAT_relu_mlp_certified
assert_pure_kernel universal_approximation_certified_unconditional
end PhysProof""")

(U / 'NeuralApproximation.lean.new').write_text(out)

# --- compile copy -----------------------------------------------------------
anchor = 'import PhysProof.Util.AssertPureKernel\n'
assert out.count(anchor) == 1
opts = ('\nset_option autoImplicit false\nset_option relaxedAutoImplicit false\n'
        'set_option linter.mathlibStandardSet true\nset_option maxSynthPendingDepth 3\n'
        'set_option maxHeartbeats 500000\n')
cp = out.replace(anchor, anchor + opts)
cp += '''
-- s919 UAT landing: closure measurement block
#print axioms PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
#print axioms PhysProof.coordPolynomialFunction_uniform_relu_approximable
#print axioms PhysProof.multivariate_UAT_relu_mlp_certified
#print axioms PhysProof.universal_approximation_certified_unconditional
#print axioms PhysProof.ShallowRelu.approx_of_continuous
'''
(U / 'NeuralApproximationPatched.lean').write_text(cp)
print('ok')
