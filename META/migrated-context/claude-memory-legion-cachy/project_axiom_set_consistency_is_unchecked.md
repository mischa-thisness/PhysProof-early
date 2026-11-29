---
name: axiom_set_consistency_is_unchecked
description: "s788 — every honest-count detector reads proof BODIES; none checks whether the axiom SET is consistent, so a proof can pass all of them and still prove nothing. AxiomCooccurrence.lean is the first instrument that looks."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2cddd38e-7be1-4d47-a9f6-0f9c8f275be3
  modified: 2026-08-05T19:56:11.335Z
---

**The blind spot.** PhysProof's honesty instruments all answer "what does THIS
declaration rest on / look like?":

| instrument | what it reads |
|---|---|
| conditional-form, axiom-discharge, exfalso, vacuity detectors | the proof **body** |
| `assert_no_sorry` | presence of `sorryAx` in the closure |
| `assert_pure_kernel` / `assert_not_axiom` | **which** axioms are in the closure |

**Not one asks whether the axioms in that closure are mutually consistent.** So a
proof can be sorry-free, non-conditional, non-discharged, non-vacuous, rest on
named project axioms exactly as designed — and prove nothing, because the axiom
set derives `False`. Such a proof lands in the *strongest* bucket
(`proof_kind: genuine`). Two did: `parallelTransport_const_loop` and
`holonomyGroup_one_mem`, inside the published `genuine: 591`.

**How to apply.** `PhysProof/Util/AxiomCooccurrence.lean` (s788) is the
instrument, and the pattern generalizes to any known-bad axiom pair:

- `#axiom_cooccurrence A B` — diagnostic; reports `scanned` **and** offenders.
  Always report the denominator: an empty offender list means nothing next to an
  unknown scan size. Cf. [[unread_surface_two_failures]].
- `assert_axioms_never_cooccur A B` — absolute gate.
- `assert_axiom_cooccurrence_confined A B to d₁ d₂ …` — for a co-occurrence that
  already exists and cannot yet be removed. **Two-sided on purpose**: a new
  carrier fails the build, *and* a listed name that stops carrying both also
  fails. Without the second direction it is an ordinary suppression list that
  rots into permanent permission. Same positive-control idiom as
  `assert_uses_axiom_matching` in `AssertNotAxiom.lean`.

**Cost is not the obstacle.** Lean ≥4.30 pre-computes each declaration's axiom
closure into an env extension at olean-export time, so `collectAxioms` on an
imported decl is a binary search. Sweeping all **774,015** declarations takes
~3 s — cheap enough to sit in `PhysProof.lean` on every build.

**Validate a new guard in all three directions before landing it** (empty list →
fires; padded list → fires; exact list → passes). Per
[[new_detector_first_run]], the first run measures the detector: here it agreed
exactly with `#print axioms` on all 7 controls plus both hits.

**What it does NOT answer.** Whether any *other* axiom pair is jointly
inconsistent. 163 source axioms is 13,203 pairs — a research question, not a
cleanup, and not something to claim. Related:
[[stated_reasons_are_the_target]], [[false_axiom_class]],
[[native_decide_axioms_uncounted]], [[vacuous_axioms]].
