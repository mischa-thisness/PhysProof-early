# Mode-b triage: the 24 gate-held weak witnesses (session 858)

*The 856/857/858 narratives asked for this three times. Executed here, with
the s856 grading lesson carried in: name checks for syntax, not verdicts —
some constant witnesses are **correct**.*

## Headline

The triage's real output is not a list of bad theorems. It is a **join**:

| | count |
|---|---:|
| mode-b findings | 24 |
| …classified `genuine` in the honest count | **12** |
| …not tracked in `.sorry-db` at all | 12 |

**Four of those twelve `genuine` theorems have docstrings that say, in their
own words, that they carry no content.** `yang_mills_continuum_limit_unconditional`
is the sharpest: *"This is the existential-inhabitation form, not the
Yang-Mills content… inhabitation reduces to '∃ positive real converging to
itself'… Strengthening would require tying `gapAtSpacing` to a Wilson-action
plaquette expectation, not an arbitrary function."* Written at s248. It has
been in the `genuine` bucket — the honest count's headline 577 — ever since.

This is `refuted_axiom_has_no_bucket` (s826) one level up. There the problem
was a theorem carrying a known-refuted axiom being `genuine` to every
detector. Here it is a theorem whose **own author** wrote down that the
witness is inhabitation-only, and no detector reads docstrings. The four
proof-form detectors ask *how the proof closes*; none asks *whether the
statement could have failed* — the rung-1 question s855 made precise.

## Verdicts, all 24

### A — CORRECT: constant is the intended witness (9)

No defect. The pattern matched; the mathematics is right.

| decl | why constant is correct |
|---|---|
| `isAware_underdetermines`, `isAwareRich_underdetermines` | the theorem's content IS that two systems differing only in a constant marker flag are both aware |
| `polynomial_uniform_relu_approximable_via_yarotsky` | `fun _ => r` sits in the `| C r =>` **constant-polynomial base case**; a constant polynomial is approximated by a constant |
| `selfRelated_not_selfRepresenting`, `selfRepresenting_not_selfRelated` | separation theorems; a minimal countermodel over `Unit`/`Bool` is the right witness |
| `exists_solOde` | `fun _ => a` is the **empty-window branch** of a `by_cases`; junk off-window, the s851 documented idiom |
| `polynomial…`, `quantum_no_cloning_from_constructors` | `fun _ => b` is the cloned-state constructor, the content of the no-cloning statement |
| the 4 `GrandUnification` sites | **new as of the s856 Clay repair**: `fun _ => 0` is the *minimizer* and *nontriviality* witness for the constant-1 admissible action. The zero field genuinely minimises a constant action. |

**Calibration note:** the four GrandUnification hits are rated `high`, because
they match the strong `constant-lambda-witness` pattern (a numeral), while
the *identical* argument that graded `constant-identifier-witness` as
`medium` in s856 applies to them. Severity is tracking the pattern, not the
risk. Flagged, not changed — a severity re-grading is a detector decision.

### B — DISCLOSED BY DESIGN: the module exists to exhibit degeneracy (4)

`OS_massGap_existential_is_hypothesis_free`, `targetConclusion_iff_exists_pos`,
`oneLoop_flow_admits_couplingRecursion`, `trivial_Sol_still_satisfies`.
Each is named for what it does and lives in a statement-audit module (or, for
the last, is literally called `trivial_Sol_…`). Working as intended.

### C — GENUINELY WEAK, and the classifier does not know (7)

These are the ones worth a decision. All classified `genuine`.

| decl | the weakness, in its own file's words where available |
|---|---|
| `yang_mills_continuum_limit_unconditional` | docstring: *"the existential-inhabitation form, not the Yang-Mills content"* — the rung-1 shape of `latticeGap` and `uv_stability`, **third instance of the class** |
| `Wightman_to_OS` | closes through the disclosed `trivialOSTheory` stub; the registry already refuses closes *through* it, and this one predates the refusal |
| `typeCheck_rm_simulable` | `instructions := [.halt]` — the s649 record already names "strong `typeCheck_rm_simulable`" as the missing piece |
| `timeOrderedProduct_causal_factorization_unconditional` | witnesses are `fun f => f (fun _ => 0)` — the zero test function throughout |
| `bits_to_geometry_unconditional` | builds the Lorentzian manifold as `carrier := C` with `volume := fun _ => 0` — a relabelling, not a geometry |
| `geometry_to_gravity_unconditional` | the symmetric bilinear form is identically zero |
| `gravity_to_matter_unconditional` | `carrier := PUnit`, `causalOrder := fun _ _ => True`, `volume := fun _ => 0` |

## What this is not

Not a call to reclassify anything. Moving members out of `genuine` **is** a
change to the honest-count taxonomy, which `AUTONOMY.md` puts at level 3.
Filed as a proposal instead; the measurement is landed either way, and the
triage stands whichever way the decision goes.

## What should happen next, in order

1. **Decide the bucket** (proposal filed s858). The candidate is a fifth
   proof-kind — `inhabitation-only` — sitting beside `vacuous`, for theorems
   whose witness is constant *and* whose statement admits no failing input.
   `vacuous` is currently defined for `True`-conclusions and definitional
   `rfl`; these are neither, which is why they slipped through.
2. **The three Pregeometry sites** are the cheapest real repair: each has a
   named honest strengthening (a non-degenerate carrier, a nonzero form) and
   none is on the Clay road.
3. **`yang_mills_continuum_limit_unconditional` is on the Clay road** and
   should be tagged `statement-bug` alongside `uv_stability` and
   `latticeGapSurvivesContinuumLimit_unconditional` — the three are one
   class, and two of them already carry the tag as of s856.
