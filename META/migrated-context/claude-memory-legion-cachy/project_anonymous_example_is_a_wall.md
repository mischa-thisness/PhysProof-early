---
name: anonymous_example_is_a_wall
description: "s826 — third form of the unreachable-proved-fact pattern: private (s821), cross-grade (s797/s821), and now ANONYMOUS — an `example` proving a load-bearing definitional coincidence, which no consumer can cite because it has no name."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f083237-1403-4f48-87bc-5d6a83a796f5
  modified: 2026-08-12T16:21:01.535Z
---

Three ways a fact this tree has already proved becomes unusable. Only the first
has a convention in `PROTOCOLS.md`.

1. **`private`** (s821) — the Borel Bessel bound existed, fully proved, marked
   `private` because at the time one caller in that file consumed it. Cost: a
   port priced as multi-session.
2. **Cross-grade** (s797/s821) — an all-sets lemma with no Borel twin. The
   statement exists; the object it is about does not, at the grade you need.
3. **Anonymous** (s826) — `BorelPVM.lean:1192`:
   ```lean
   example (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) :
       BorelPVM.stepApprox E.toBorelPVM f n
         = ProjectionValuedMeasure.stepApprox E f n := rfl
   ```
   A load-bearing definitional coincidence — the all-sets and Borel step
   approximations of *one and the same* PVM are `rfl`-equal — verified at every
   build, and citable by nobody.

**Rule.** An `example` placed to *document* a definitional coincidence should
be a named `theorem` whenever the coincidence is load-bearing. The build cost
is identical; the difference is entirely whether a consumer can name it.

**Companion failure, same session, different shape.** Looking for a Borel-grade
`proj_subset_zero` I grepped `BorelPVM.lean` — where the *structure* lives —
found nothing, and wrote a duplicate. The build rejected it: it had been at
`BoundedBorelIntegration.lean:86` since s778. **The structure's home is the
intuitive place to look and is the wrong one**; helper lemmas accrete in the
file that first needed them. The right check is a tree-wide
`grep -rn '<name>' PhysProof/`, and reporting a bare absence from a
single-file grep is the `enumerated_sweep_reports` failure (`pexp-813-01`) —
which s826 committed in the same session it recorded the metric.

Related: [[wickrotation_two_chains]], [[unread_surface_two_failures]],
[[spectral_stage4_bw_grade]].
