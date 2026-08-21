# Session 868 — 2026-08-20 (four walls, not two counted twice)

## Goal

s867 closed the existence/uniqueness gap and, as a consequence, turned s865's
`rectHolonomy` from a convention into a forced identity. But it did so in the
**constant** case only, where opposite sides of the rectangle carry literally
the same coefficient and two lifts suffice for four edges. The s867 journal said
as much: "rectangle is doing more work in the sentence than in the
formalisation."

This session builds the object that fixes it.

## What we proved

**`PlanarConnection` exists.** Two component fields `A₁, A₂ : ℝ → ℝ → 𝔸`, a shared bound `bd`, **joint**
continuity (`cont₁`, `cont₂`), and pointwise anti-Hermitian-ness (`anti₁`,
`anti₂`), with `bd₁`/`bd₂` the two bound fields. The four
edges of `[0, S] × [0, T]` are four *distinct* restrictions:
`bottom = A₁ · 0`, `right = A₂ S ·`, `top = A₁ · T`, `left = A₂ 0 ·`.

**Every edge is an admissible coefficient.** `bottom_admissible` and its three
siblings. Boundedness and anti-Hermitian-ness are pointwise and restrict for
free; continuity is the reason the structure asks for
`Continuous (Function.uncurry A₁)` rather than continuity in each variable
separately — the edge is the field composed with an affine inclusion of a line
into the plane, and only joint continuity survives that.

**The rectangle holonomy exists.** `exists_rectangleHolonomy`: four lifts by
`exists_transport_of_coefficient` (s867) — one each for `bottom`, `right S`,
`top T`, `left` — and the composite
`star (gl T) · star (gt S) · gr T · gb S` is a transport by the three group
laws at the physical grade (s865's `isTransport_mul`, `isTransport_star`).

**And it is an object, not a choice.** `rectangleHolonomy_well_defined`: four
applications of `transport_unique` (s867), one per edge, over two *arbitrary*
families of lifts rather than a `Classical.choose`d one — so a caller never has
to unfold a choice to use it.

**And the constant case is `rectHolonomy`.**
`constPlanar_rectangleHolonomy` closes the three-session chain:

| session | what `rectHolonomy a b S T` was |
|---|---|
| s865 | a product of four exponentials, **by convention**, docstring said so |
| s867 | the composite of two edge transports for a constant coefficient, **forced by uniqueness** |
| s868 | the four-edge composite of a genuine `PlanarConnection`, **an instance of a general definition** |

Opposite sides of `constPlanar a b` carry the same coefficient, so uniqueness
collapses `gt S` onto `gb S` and `gl T` onto `gr T`, and
`rectHolonomy_eq_edge_composite` finishes.

## What we advanced but didn't complete

**The `O(ε²)` expansion** — still the Ambrose–Singer entry, and now the *only*
thing between this development and a statement that curvature generates
holonomy. It needs derivatives of `A₁`, `A₂` in the *other* coordinate, which
`PlanarConnection` deliberately does not assume.

That omission is a choice with a reason: adding a differentiability field
before there is a theorem that consumes it is an **unrealized clause** — the
exact defect the s859 detector in this repository exists to catch. Shipping one
in a structure built nine sessions after writing that detector would be a poor
joke. The field goes in when the expansion needs it.

**No `Classical.choose`d `planarHolonomy` function.** Existence and
well-definedness together are enough to *name* the object in statements; a
noncomputable definition would add a choice term that every proof then has to
unfold. If a downstream statement needs the bare function it can be added then,
with `rectangleHolonomy_well_defined` as its `simp` lemma.

## What worked / what didn't

- **Joint continuity (`Continuous (Function.uncurry A₁)`) is the field the edges actually need** — continuity in each variable separately does not restrict along an affine line, and getting that right at the structure level meant all four `_admissible` proofs are one `Continuous.comp` each.
- **Well-definedness stated over two arbitrary families** — quantifying over both instead of comparing against a chosen one keeps `Classical.choose` out of every downstream proof.
- **The constant reduction reused uniqueness rather than recomputing** — `gt S = gb S` because the top and bottom edges of `constPlanar` are the *same coefficient*, so `transport_unique` collapses them and s867's two-edge theorem applies unchanged.
- **All thirteen declarations compiled on the first attempt** (`PlanarConnection`, four edge `def`s, four `_admissible` lemmas, `exists_rectangleHolonomy`, `rectangleHolonomy_well_defined`, `constPlanar`, `constPlanar_rectangleHolonomy`), as in s867 — the fifth session running where the mathematical step was cheaper than the plumbing.
- **The detectors were run against the new structure before writing the journal** — `detect-unrealized-clause` stayed at 4 findings and `detect-conditional-form` at 24 with only the disclosed `isTransport_endpoint` in the touched file.

## Proof patterns discovered

- **A structure's continuity hypothesis should be stated in the form its restrictions need** (`Continuous (Function.uncurry ·)`, not `∀ t, Continuous (· t)`) — joint, not separate, when the consumers are restrictions to lines; the alternative is four bespoke lemmas at every use site.
- **Well-definedness over two arbitrary witnesses beats a `Classical.choose`n one** — it is the same theorem, but the version with `Classical.choose` forces every downstream proof to unfold the choice.
- **Do not add a field until a theorem consumes it** (`PlanarConnection` carries no `deriv₁`/`deriv₂`) — the differentiability that the next brick needs is deliberately absent, because a structure carrying an unused promise is exactly what the repository's own unrealized-clause detector reports.
- **A three-session chain is a legitimate shape** — define by convention with the convention marked, force it by uniqueness, then generalise the definition so the original is an instance. Each step is small; none of them could have been the first.

## Difficulty calibration

- `PlanarConnection` + four `_admissible` lemmas: rated EASY, actual EASY — the only judgement was joint vs separate continuity, and that was forced by the first proof.
- `exists_rectangleHolonomy`: rated EASY, actual EASY — four `obtain`s and one nested `isTransport_mul`; the only care needed was the composition *order*.
- `rectangleHolonomy_well_defined`: rated MEDIUM, actual EASY — sixteen hypotheses to write down and four one-line uses of `transport_unique`.
- `constPlanar_rectangleHolonomy`: rated MEDIUM, actual EASY — two uniqueness collapses and s867's theorem.

Fifth consecutive session with the same calibration miss in the same
direction. At this point the honest reading is not "I keep getting lucky" but
"the analytic infrastructure landed in s850 and s867 is doing the work, and
what remains in this arc is structural". Structural work is cheap here; that is
a fact about the state of the repository, not about the difficulty of
mathematics.

## Literature

- **Kobayashi & Nomizu I, §II.5** — holonomy of a connection along a piecewise-smooth loop; the four-edge composite is the coordinate-rectangle case.
- **Ambrose & Singer (1953)** — still the destination; the missing ingredient is now precisely the second-order expansion, not the object it expands.
- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the plaquette: the lattice gauge theory observable is exactly this four-edge composite, with the edges as link variables. The construction here is its continuum antecedent, and the `−1` of s865 is the plaquette of a maximally non-flat `SU(2)` configuration.
- **Chern & Simons (1974)** — for the record of what a *derivative* of this object would compute; not used.

## Formalization insights

**Restriction to a line needs joint continuity, and this is easy to get wrong
at the structure level.** `Continuous fun s => A s t` for each `t`, plus
`Continuous fun t => A s t` for each `s`, does *not* give
`Continuous fun σ => A σ 0` — it does, trivially, but it does not give
continuity of `fun σ => A σ (f σ)` for a moving second argument, which is what
a general edge (a diagonal, a boundary of a non-rectangular region) would need.
Asking for `Continuous (Function.uncurry A)` costs nothing at the use sites here
and does not have to be revisited when the region stops being a rectangle.

**Sixteen hypotheses is the honest cost of "well-defined".** The alternative —
defining the holonomy by `Classical.choose` and proving properties of the
choice — moves the cost into every downstream proof instead of concentrating it
in one statement.

## In plain language

Last session's rectangle had the same rule on opposite walls. That made it, in
effect, two walls counted twice — enough to compute with, not enough to call a
rectangle.

This session defines the real thing: a rule that varies from place to place
across a whole plane, with the rectangle's four sides reading off four
different restrictions of it. Each side has a path (proved last session), each
path is the only one (proved last session), so the trip around all four is a
single well-defined answer — and if two people pick different paths for the
sides, they still get the same answer.

Then the check that the new definition contains the old one: make the rule
constant, and the four-sided trip is exactly last session's product.

(Confidence: 91. "Four sides, four different restrictions, one well-defined
answer" is precisely what the three theorems say. Where it breaks: nothing here
computes *how much* the trip changes things — that needs the rule to have a rate
of change, which this structure deliberately does not assume.)

## How this connects to the mass gap

The four-edge composite of a connection around a coordinate rectangle is the
**plaquette** — the basic observable of lattice gauge theory, and the object
whose expectation value defines the Wilson loop, the area law, and hence
confinement. PhysProof's lattice modules already carry plaquette *definitions*
at the discrete grade; what this session adds is the continuum antecedent,
built from ODE transports rather than posited as a product of link variables.

The honest scope: this is the object, not any theorem about it. No expectation
value, no area law, no gap. What it buys is that the discrete plaquette now has
a continuum counterpart in the same repository whose four factors are genuine
parallel transports with existence and uniqueness proofs behind them, rather
than symbols.

## What should happen next

1. **Differentiability, and the `O(ε²)` expansion.** Add the field to
   `PlanarConnection` at the moment the expansion consumes it, and prove
   `rectangleHolonomy = 1 − ST·F + o(ST)` with `F = ∂₁A₂ − ∂₂A₁ + ⁅A₁, A₂⁆`,
   which for `constPlanar a b` degenerates to `⁅a, b⁆` and recovers
   `rectHolonomy_eq_one_of_curvature_zero`.
   This is the Ambrose–Singer entry and it is a real analysis job.
2. **The plaquette bridge.** Connect `exists_rectangleHolonomy` to the lattice
   modules' plaquette so the discrete and continuum objects are related by a
   theorem rather than by a name.
3. **Non-rectangular regions** — the joint-continuity choice was made so that a
   moving edge is expressible; nothing yet uses it.

## Open questions

- Does `exists_rectangleHolonomy`'s composite depend on the *corner* the loop starts from? Conjugation
  by the transport to that corner should relate the two, and nothing here says
  so.
- `rectangleHolonomy_well_defined` compares two families over the *same*
  rectangle. Is there a statement relating the holonomies of two nested
  rectangles — the multiplicativity that a lattice refinement would need?
- `PlanarConnection.bd` bounds both components by one constant over the *whole plane*.
  That is stronger than needed (a bound on the relevant compact rectangle would
  do) and it excludes connections that grow. Is the global bound load-bearing,
  or is it convenience that will have to be relaxed for the expansion?

## Sorry status changes

None. Thirteen sorry-free declarations added (one structure, four edge
definitions, four admissibility lemmas, three theorems, one constant
instance), all `assert_no_sorry` and `assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10880 declarations, six linters green.
- No new imports.
- `detect-unrealized-clause` run against the new structure: still 4 findings
  repo-wide, none in the touched file — checked deliberately, because a
  structure with a multi-clause docstring is exactly that detector's target.
- `detect-conditional-form`: 24, unchanged, with only the already-disclosed
  `isTransport_endpoint` in the touched file.
- Over-claiming guarded: the journal states that this is the object and not any
  theorem about it, that no expansion is attempted, and that the
  differentiability field is absent **by policy** rather than by oversight.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 200 +++++++++++++++
```

## Activity log highlights

- `proved PlanarConnection.exists_rectangleHolonomy` — four walls, not two counted twice
- `proved PlanarConnection.rectangleHolonomy_well_defined` — and it is an object, not a choice
- `note PlanarConnection` — differentiability deliberately absent until a theorem consumes it
