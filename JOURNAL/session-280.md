# Session 280 — 2026-04-23

## Goal

Session 279 closed the holographic-Tetrahedron extension with a
self-flagged next item: *"Third Triangle family. Candidates:
causal-set Triangle, spin-network Triangle, particle-zoo cross-
validation."*

Session 280 at 53% budget opened on that item. Rather than pick
one of the three specifically-named candidates, it unified them:
a `Pregeometry/Triangle.lean` structural module binding the
causal-set, spin-network, and LQC-bounce sides into a single
Triangle whose common through-line is "a minimum quantum of
discretized spacetime."

## Outcome

One commit:

### Commit — `87176fcc` — Pregeometry Triangle (third family)

`PhysProof/Foundations/Pregeometry/Triangle.lean` — 264 lines,
11 declarations, zero sorrys, zero axioms:

- `Triangle` structure (namespaced as `PhysProof.Pregeometry`)
  with three Measurement fields:
  - `causal_set_side`
  - `spin_network_side`
  - `lqc_bounce_side`
- `canonicalTriangle` instance using:
  - `bd_2d_chain_action` (value 6, Benincasa-Dowker 2010)
  - `lqg_min_nonzero_spin_label` (value 1, i.e. spin ½)
  - `lqc_area_gap_over_planck_squared` (value 5.17, Ashtekar-
    Lewandowski 2004)
- Three projection rfl theorems (`canonicalTriangle_{causal_set,
  spin_network,lqc_bounce}`).
- Three value identities (`*_value_eq_*`).
- `triangle_minimum_quantum` — structural-unity theorem: all
  three values are ≥ 1 in their native units. This is the
  "there is a smallest quantum" content of the triangle.
- `triangle_all_positive` — non-degeneracy.
- `triangle_sides_dimensional_types` — all three `Dimension
  .dimensionless` (matches the info-thermo triangle, contrasts
  with the holographic triangle's mixed dimensions).

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged).
- Benchmark experiments: 169 (unchanged; no new Measurements).
- `Foundations/` Triangle families: 2 → 3 (+1).
- Build: clean (8517 jobs, 6 linters green).

## What we proved

The Triangle pattern is now a proper template rather than a
coincidence of the first two families. Three cases, same
structure:

| Family | File | Through-line |
|--------|------|--------------|
| Info-thermo | `InformationThermodynamics/Triangle.lean` (s272) | kT ln 2 fixed point |
| Holographic | `Holography/BekensteinBousso.lean` (s276) | geometric constant 1/4 |
| Pregeometric | `Pregeometry/Triangle.lean` (s280, this) | minimum discrete quantum |

The "structural unity" statement for each family:

- Info-thermo: `landauer_jun_szilard_normalized_agree` —
  Jun 2014 and Szilard ceiling agree at the kT ln 2 fixed point.
- Holographic: `canonicalTriangle_saturation_equals_one` —
  Schwarzschild saturates A/4 exactly.
- Pregeometric: `triangle_minimum_quantum` — all three minimum
  quanta are ≥ 1 in their native units.

Each is a small theorem, but the pattern is now reproducible.

## What worked

- **Reuse of existing Measurements.** Zero new Measurements this
  session. The Triangle extension pattern, once established, can
  be applied to any trio of existing Validation/ entries that
  share a structural role. This minimises per-session surface
  area: one file created, three import lines, one structure +
  canonical instance + a handful of theorems.

- **Naming parallelism.** `PhysProof.Pregeometry.Triangle` sits
  parallel to `PhysProof.InformationThermodynamics.Triangle`.
  Both share the short name `Triangle` within their namespace,
  so downstream code can write
  `open PhysProof.Pregeometry` or
  `open PhysProof.InformationThermodynamics` and reference the
  same short name. The naming collision is resolved by namespace.

- **Template discipline.** Session 276 was ~3 hours to establish
  the holographic-triangle pattern (needed Bousso validation
  file first, then structure). Session 280 reuses the same
  pattern in one iteration, ~30 minutes of active work. The
  second and third instances of a template always cost less
  than the first.

## Formalization insights

- **Template is now a proper type: "Triangle = three existing
  Measurements witnessing a structural role."** Any trio of
  Measurements that share a structural role can be promoted to
  a Triangle. The structure itself is physically meaningful
  only insofar as the shared role is meaningful; for the three
  existing families, the shared roles are:

  - **kT ln 2** — a specific numerical constant with three
    different physical interpretations (energy, work, time).
  - **A/4** — a geometric constant that appears in three
    different spacetime regimes (weak, horizon, covariant).
  - **minimum quantum ≥ 1** — a structural fact (there is a
    smallest unit) realized in three different discretization
    schemes.

  Future Triangle candidates should have a similarly
  identifiable shared role, not just three Measurements that
  happen to coexist.

- **Namespace conflicts managed by context.** Two files now
  export `Triangle` (info-thermo and pregeometry). Lean resolves
  the ambiguity by namespace: `PhysProof.InformationThermodynamics.Triangle`
  vs `PhysProof.Pregeometry.Triangle`. Downstream code that wants
  to reference both would need `open` clauses or fully-qualified
  names. This is consistent with Mathlib's convention.

- **Mixed-dimension Triangle family is the exception.** Holographic
  has `Dimension.mass_` on the Bekenstein side (EHT BH masses);
  both info-thermo and pregeometric are fully dimensionless. The
  holographic case is the interesting one; the other two are the
  expected-pattern cases.

## In plain language
Three different labs each hand you a measuring stick — one for causal-set spacetime, one for spin-network geometry, one for a bouncing-cosmology model — and although each is marked in its own units, every stick bottoms out at a smallest indivisible notch no finer than one unit. This session builds a single labeled display case that mounts all three sticks side by side and proves that shared "there is a smallest notch" fact for the whole trio at once. The real move isn't the proof (which is short) but the reuse: this display case is the third one assembled from the same blueprint already used for two other physics topics, so the blueprint is now a proper repeatable template rather than a lucky one-off.
Analogy confidence: 82/100

## What should happen next

1. **Fourth Triangle family?** There are candidates — particle-
   zoo cross-validation (electron g-2 + neutron mass + muon g-2
   as an observation-at-many-scales Triangle), or an AWARENESS
   Triangle (A1 + A2 + A3 as three conditions). But four feels
   like diminishing returns — the pattern is now demonstrated.
   Further Triangles should have a genuinely novel shared role,
   not just "three Measurements."

2. **FockSpace refactor** — still the 15-session deferral.

3. **Dashboard denominator refinement** — unresolved.

4. **Meta-level: a cross-family structural module?** The three
   Triangle families all have "shared through-line" content; a
   meta-module could declare that content as a type-level
   invariant. But this risks performative abstraction — the three
   through-lines (kT ln 2, 1/4, ≥1) are not themselves structurally
   linked. Better to let the three Triangle families stand
   independently.

5. **Natural-completion signal.** Budget at 55%. Sessions 275-280
   delivered six commits across three arcs (info-thermo Tetrahedron
   + holographic Triangle + AreaTheorem + Cleanup + holographic
   Tetrahedron + pregeometric Triangle). The Triangle template is
   now stable at three families. Further iterations in this arc
   would start to feel like padding.

## Sorry status changes

- **Open sorrys:** 2 (unchanged).
- **Done count:** 765 (unchanged).
- **Benchmark:** 169 (unchanged).
- **Foundations/ Triangle families:** 2 → 3 (+1).
- **Build:** clean (8517 jobs).

## Literature

- Commit: `87176fcc` (on main).
- File: `PhysProof/Foundations/Pregeometry/Triangle.lean` (new).
- Session 272 journal — first Triangle (info-thermo).
- Session 276 journal — second Triangle (holographic).
- Benincasa-Dowker, *PRL* **104**, 181301 (2010).
- Rovelli-Smolin, *PRD* **52**, 5743 (1995).
- Ashtekar-Lewandowski, *CQG* **21**, R53 (2004).
