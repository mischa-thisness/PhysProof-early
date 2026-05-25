# Triangle Pattern — Research Memo

> A recurring structural template in `PhysProof/Foundations/`. Four
> independent families, each lifting three concrete witnesses of a
> shared physical principle into a typed Lean structure plus
> companion theorems plus a structural-unity statement. The pattern
> began as a coincidence (s272), became a template (s276–s280), and
> as of s469 admits a *negative*-through-line variant. This memo
> documents the pattern's shape, criteria, current instances, and
> the open question of how far it generalises.

## TL;DR

A **Triangle** in PhysProof is a Lean `structure` with three named-side
fields, where each field is a concrete witness (a `Validation/`
Measurement, a constructor-theoretic impossibility, or any other
typed object), the three witnesses share a structural role
("through-line"), and the structure ships with:

1. A `canonicalTriangle : Triangle` instance using the three standard witnesses.
2. Three accessor `rfl` lemmas (one per side).
3. A structural-unity theorem stating the shared role explicitly.
4. A docstring naming the through-line in human language.

Four families have crystallised; a Tetrahedron extension (adds a
structurally-distinct fourth *operational* vertex) has landed for
three of them. The pattern is a proper template, not a one-off.

## Genesis

The first Triangle was not designed. Session 272 was extending the
information-thermodynamic Validation suite (Landauer, Szilard,
Mandelstam-Tamm) and noticed that all three Measurements shared the
same numerical fixed point: `kT ln 2`. Rather than leave the
coincidence buried in three separate files, the session lifted it
to a `Triangle` structure in
`PhysProof/Foundations/InformationThermodynamics/Triangle.lean`. The
three sides are the three Measurements; the structural-unity
theorem says they agree at `kT ln 2`.

The decision to *extract a structure* rather than write three
separate `_eq_kT_ln_2` theorems is the key move. The structure
makes the shared role *visible at the type level*, not just at the
proof level. A reader can see, before opening any proof, that
something is being claimed about three things together.

## Current instances

| # | Family | File | Session | Shared through-line | Tetrahedron 4th vertex |
|---|--------|------|---------|---------------------|------------------------|
| 1 | Information-thermodynamic | `InformationThermodynamics/Triangle.lean` | s272 | `kT ln 2` fixed point | Moreva 2014 visibility (s275) |
| 2 | Holographic | `Holography/BekensteinBousso.lean` | s276 | geometric constant `1/4` | GW150914 dynamic formation (s279) |
| 3 | Pregeometric | `Pregeometry/Triangle.lean` | s280 | minimum discrete quantum ≥ 1 | Barbero-Immirzi parameter (s281) |
| 4 | Constructor-theoretic impossibility | `ConstructorTheory/ImpossibilityTriangle.lean` | s469 | `Task.IsImpossible` (negative) | Bell-test no-signaling rate bound (deferred) |

All four Triangles are zero-sorry, zero-axiom; the proofs close by
`rfl`, `decide`, or `simp + norm_num`. Aggregate cost: ~280 LOC
per Triangle, ~50 LOC per Tetrahedron extension.

## What counts as a Triangle

The pattern is loose enough to be useful and tight enough to refuse
random three-tuples. The criteria, surfaced empirically across four
extractions:

1. **Three concrete witnesses.** Each side must point at a real
   instance — a `Validation/` Measurement, a
   `FundamentalImpossibility` case, a numbered theorem. Not three
   abstract types and not three names that *could* be witnesses
   pending future work.

2. **Distinct origins.** The three witnesses must come from
   distinct sub-fields of physics or mathematics. Three measurements
   of the *same* phenomenon (e.g., three independent electron-mass
   determinations) do not make a Triangle; they make a meta-analysis.
   The Triangle's payoff is the *cross-family unity*.

3. **A non-tautological shared role.** The through-line cannot be
   "they are all values of the `Measurement` type." That is true
   of every Triangle by construction and carries no information.
   The role must be the *content* — a specific numerical value,
   a structural property, an obstruction — that an outside reader
   could in principle have predicted from physics alone.

4. **Stability under restatement.** If the through-line dissolves
   when one of the three witnesses is restated in alternative
   units / formalism / parameterisation, the Triangle was an
   accident. The four current Triangles' through-lines survive
   the obvious restatements.

5. **A type-level rendering that adds expressive power.** The
   `Triangle` structure must let downstream code make a claim
   about the *family* that it could not have made about three
   separate Measurements. The structural-unity theorem and the
   `canonicalTriangle` instance both provide this.

Criteria (1)–(3) are the load-bearing ones; (4) and (5) are
discovered post-hoc by trying to break the pattern.

## The positive-vs-negative split (session 469)

The first three Triangle families share a positive-numerical
through-line. The information-thermodynamic Triangle's three sides
all evaluate to `kT ln 2` (modulo the per-side unit conversion).
The holographic Triangle's three sides all yield the geometric
constant `1/4`. The pregeometric Triangle's three sides are all
`≥ 1` in their natural minimum-quantum units.

The constructor-theoretic impossibility Triangle (s469) is the
first family whose through-line is *negative* and *structural*:
all three sides are values of the `FundamentalImpossibility`
enumeration — i.e., they share *type membership* in the class of
constructor-theoretic no-go theorems. There is no numerical fixed
point because there is no number; the claim is the existence
of a no-go pattern, not the value of a constant.

This split matters for two reasons:

- **The negative variant is the template for future no-go-theorem
  families.** Bell's theorem, the spectral-gap undecidability
  (Cubitt–Perez-Garcia–Wolf), the Coleman-Mandula no-go on
  internal-spacetime symmetry mixing, and the Cohen-Hewitt-Specker
  contextuality result are all candidate Triangle members. None
  of them admits a numerical-fixed-point Triangle; all of them
  admit a `IsImpossible`-shaped Triangle.

- **It generalises the original definition.** The five criteria
  above were written before s469 and they all survive the
  generalisation — but criterion (3)'s "non-tautological shared
  role" had been implicitly read as "a number." The s469 family
  forces a more precise reading: "a type-level property whose
  predicate a reader can in principle have stated independently."
  Both positive and negative variants pass.

## The Tetrahedron extension

Three of the four Triangle families have gained a fourth structurally-
distinct *operational* vertex in a follow-up session. The fourth
vertex always plays a role the original three do not:

| Family | Operational vertex | Role-distinction from theoretical sides |
|--------|--------------------|------------------------------------------|
| Info-thermo | Moreva 2014 visibility | visibility-of-bit vs. action-bound |
| Holographic | GW150914 dynamic formation | dynamic regime vs. static / equilibrium |
| Pregeometric | Barbero-Immirzi parameter | calibration vs. minimum quantum |

A Tetrahedron is *not* "Triangle plus another witness of the same
through-line." It is "Triangle plus an empirical or operational
fact that *makes the Triangle observable*." The information-thermo
Triangle's three sides are theoretical action bounds; Moreva 2014
is what made the bound observable in a single-photon experiment.
The pregeometric Triangle's three sides are minimum quanta; the
Barbero-Immirzi parameter is what ties those minima to the observed
Schwarzschild entropy.

The constructor-theoretic impossibility Triangle's deferred
Tetrahedron 4th vertex is the Bell-test no-signaling rate bound:
the operational evidence that the three theoretical impossibilities
(noCloning / noSignaling / massGap) are *enforced by nature*, not
merely *modelled in the formalism*. This vertex is reserved for
a follow-up session.

## Why this matters

Two reasons the project takes the pattern seriously:

**Compressional.** A reader who knows the Triangle pattern sees four
families of Foundations work as one shape, not four. The pattern
compresses ~1200 LOC of Foundations code into a single mental
template plus four well-named instances. This is a small but real
form of conceptual unification — exactly the kind of structural
unity PhysProof's mission targets.

**Predictive.** Once the pattern has a name, the question "is there
a Triangle here?" becomes asked at every new Foundations extraction.
Several near-misses (the categorical Yang-Mills landscape; the
three matter-generation families; the four classes of gauge
anomalies) are being evaluated as candidate fifth families. The
pattern's existence shapes future work.

## Open questions

1. **How many Triangles are there?** Four is enough to call it a
   template, not enough to know the upper bound. We do not yet
   know whether the pattern will saturate at ~6–8 or continue
   accumulating.

2. **Can a Triangle generalise to N-gons for N > 3?** The four
   current Triangles all happen to have three sides, but the
   structural argument does not require three. A Square (four-side
   structure with shared through-line) would be a legitimate
   extension if four witnesses with one role appeared together.
   Candidates: the four-gauge-coupling unification at the GUT
   scale, the four Wightman axioms, the four Maxwell equations.

3. **What is the negative-positive intersection?** The s469 negative
   Triangle and the s272/276/280 positive Triangles use the same
   structural template but differ in the *type* of the through-line.
   A Triangle that proves a *strictly positive* numerical
   impossibility lower bound (e.g., "no constructor exists for tasks
   below this entropic threshold") would inhabit both regimes
   simultaneously. None has been extracted yet.

4. **Does the pattern have a category-theoretic abstraction?** The
   `Triangle`/`Tetrahedron` structures are, in category language,
   the colimit of three witness-instances under a shared-role
   projection. Whether this admits a Mathlib formalisation that
   would let the four current Triangles unify under one
   `IsTriangleFamily` typeclass is the subject of ST-B5 (Triangle
   meta-theorem, deferred to H2).

## See also

- `docs/PROOF-PATTERNS.md` § Pattern 6 (template + worked instances)
- `PhysProof/Foundations/InformationThermodynamics/Triangle.lean` — first family
- `PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean` — negative-form family (s469)
- `CLAUDE.md` § "Emerging shape — three Triangle families" — the project-level summary
- `JOURNAL/session-272.md` — original extraction
- `JOURNAL/session-469.md` — fourth family + the positive/negative generalisation

## References

The Triangle pattern is a project-internal idiom; it does not (yet)
have a published predecessor we are aware of. The closest analogue
in the structuralist-mathematics literature is the *cospan* pattern
of a coproduct under a shared functor (Mac Lane, *Categories for
the Working Mathematician*, Ch. III). The constructor-theoretic
negative variant draws on Deutsch (2013) and Marletto-Deutsch (2015)
for the underlying no-go-theorem language.

---

*Document established session 469 as EW-6. Anchored on session-272's
original extraction (information-thermodynamic Triangle) through
session-469's constructor-theoretic generalisation. Update on each
new Triangle family extraction with a row in the table + a paragraph
in the relevant section.*
