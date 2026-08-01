# Session 771 — The parameter gets priced

**Date:** 2026-08-01 · **Mode:** loop iteration (ceremony, user-directed) ·
**Regime:** PROOF · **Commit:** _(this commit)_.

## Goal

Execute the two proposals Mischa approved at the s770/771 boundary —
prop-2026-07-27-001 (add a `represents` field to `SpectralMeasure` /
`JointSpectralMeasure`) and prop-2026-07-23-002 (retarget the
BerryKeatingOperator's measurable `represents` field) — then run the
Stage-2 supersession ceremony for
`constructSpectralPVM_domain_scalarMeasure_axiom` against §14's
`mem_domain_iff_integrable_sq`, per `docs/AXIOM-DISCHARGE-PROTOCOL.md` and
the program bank. The scheduled meta-review yields to the ceremony (a
user-directed execution session outranks the calendar; 772 carries it).

## What we proved

**The structural repair (executing 27-001).** `SpectralMeasure` and
`JointSpectralMeasure` moved from `PVMIntegration.lean` to
`ClampedIntegral.lean` (tombstones left) and gained clamp-grade tie
fields over the new raw-pair predicate:

- `PVMRepresentsC T pvm` — domain equality + weak-form agreement against
  the axiom-free `clampedIntegralUnbounded`; no `hsa` argument (the tie
  never consumed self-adjointness).
- `SpectralMeasure.represents : PVMRepresentsC T pvm` — the s739
  decorative-parameter defect repaired at the type level.
- `JointSpectralMeasure.represents : ∀ μ, PVMRepresentsC (P μ)
  (pvm.marginalPVM μ)` — per-component ties through the new
  `ProjectionValuedMeasure4.marginalPVM` (coordinate-slab pullback; all
  four PVM laws are direct instances of the joint laws).
- `SpectralMeasure.representsC_of_mk` — every value now satisfies
  `RepresentsC` by construction; the certificate that could be withheld
  is carried.

**The witnesses pay the new price (zero new sorrys).**

- Bounded: `diagGapOperator_representsC_raw` (DiagonalMassGap.lean) — for
  `N ≥ M` the clamped integral IS the diagonal operator
  (`clampIntegral_diagPVM_eq_diagOnBasis_of_le`, coordinatewise
  `clampId_of_abs_le`), so the clamp integrals are eventually constant;
  domain totality via `Tendsto.bddAbove_range`. `diagSpectralMeasure`
  now carries its certificate.
- Unbounded: `diagOpMaxSpectralMeasure` (DiagonalRepresents.lean) — the
  FIRST unbounded-operator `SpectralMeasure` value discharged by
  construction (`diagPVM_representsC_diagOpMax`, restated raw and shorn
  of its vestigial `hsa`).
- Finite-dimensional: `tbHamiltonian_representsC` (BandGap.lean) — the
  tight-binding witness pays by TRANSPORT, not reconstruction: the
  Hermitian matrix action IS `diagOnBasis` over its eigenvector Hilbert
  basis (`clm_eq_diagOnBasis`, via `mulVec_eigenvectorBasis`), and
  `finiteDimPVM` IS `diagPVM` there
  (`eigenspaceProjectionCLM_eq_diagProj` — rankOne sums equal diagonal
  window projections, coordinatewise over `HilbertBasis.repr`), so
  `diagGapOperator_representsC_raw` carries over along two
  extensionality bridges. `tbSpectralMeasure`, and with it the silicon
  and SSH band-gap witnesses, keep their sorry-free status.
- Five mk-form statements retargeted to raw predicates
  (`PVMRepresents` / `PVMRepresentsC`) — the one-field constructor they
  quoted no longer exists.

**The BK retarget (executing 23-002, by deletion).** The standalone
measurable-grade `represents` field is gone from `BerryKeatingOperator`:
under executed 27-001 the `spectralMeasure` field's own type carries the
clamp-grade tie, and a parallel `RepresentsC` field would be vacuous
(`representsC_of_mk` discharges it for anything) — the exact defect class
27-001 repairs. The witness shape no longer statement-inherits either PVM
debt axiom; the measurable-grade tie survives standalone
(`diagonalBKSpectralMeasure_represents`). The deviation from the literal
"retarget or add variant" wording is documented in the structure
docstring and the proposal's execution note for Mischa's review.

**The audit flips (SpectralGeneralCaseAudit §11 → §12).** The three s739
defect exhibits no longer typecheck — the transport `fun E => ⟨E.pvm⟩` is
now missing exactly the field that prices the operator. Replaced by
repair exhibits: `spectralMeasure_transport_costs_tie` (same body, a hole
only mathematics can fill), `certified_pvm_domains_eq` +
`certified_pvm_pins_operator` (two operators sharing a certified pvm
weakly coincide — unprovable under the old structure), and the joint
twin. §12 adds the supersession control pins.

**THE SUPERSESSION.** `constructSpectralPVM_domain_scalarMeasure_axiom`
(s148/s239, private, integer-grid `BddAbove` second moment over
`constructSpectralPVM`) is formally superseded by
`BoundedTransformLift.mem_domain_iff_integrable_sq` (§14): genuine
`Integrable (fun λ => λ²)` against the scalar measure of the CONSTRUCTED
`spectralBorelPVMUnbounded`. Control pair: negative pins in §12 (the
superseding theorem's closure is free of the superseded axiom, both
PVM-integration axioms, and `spectral_theorem_axiom`); positive presence
pin next to the axiom itself (`assert_uses_axiom_matching` on the private
wrapper — if it ever fails, the axiom lost its last consumer and the
zero-consumer deletion proposal fires). The §14 docstring's
fourteen-session withholding clause is retired; the axiom carries the
SUPERSEDED banner and is off the discharge queue.

**Honest ripple, named not smuggled:** the free-field axioms
(`freeScalarField_spectralMeasureH_axiom`, `_jointSpectralMeasure_axiom`)
and `constructive_yang_mills_existence_axiom` now assert MORE — their
docstrings record that the assertions strengthened to match the
Reed–Simon / Clay names they always carried. `HasMassGap` is textually
unchanged; what changed is that its `E` argument's type now ties the pvm
to `T`, so the predicate speaks about `T`'s spectrum through the field.

## What we advanced but didn't complete

Stage 2 is NOT declared fully closed: the bank's deliverables
`RepresentsB` and `spectral_existsB` do not exist yet (recorded as
Stage-2b packaging in the program close-out, §11 of the bank). The
JointSpectralMeasure Borel migration remains the other half of its
repair. K_hasGap retarget still blocked on prop-2026-07-30-001; 29-004
(pushforwardPVM) and 30-003 (regime gate) remain open decisions.

## What worked / what didn't

**Worked — probe-first through a structural migration.** Four scratch
probes (structure move, bounded tie, marginal PVM, plus the earlier
s770-boundary design probe), each green before the tree was touched; the
only genuinely new mathematics the ceremony demanded (the bounded clamp
tie) landed first-compile from the probe. Fourth consecutive
probe-first session; the probe has still never returned empty.

**Didn't — the import sweep over-included by prose.** The 28-file
`ClampedIntegral` import sweep was derived from a grep that counted
docstring mentions of `HasMassGap`/`SpectralMeasure` as usage. Cost:
`Brainfuck.lean` (prose-only mention) got the import, which changed the
transitive simp environment of `GapCorrectness.lean` three hops
downstream and broke an unmodified `simp`-based proof at :501 — the one
red module in an otherwise green tree. Fix: audit all 28 for CODE
references; 13 were prose-only and lost the import; GapCorrectness
builds again untouched. This is `unread_surface_two_failures` (pexp-763)
wearing an import costume: the denominator of "who uses this name" must
be code, not grep hits.

**Didn't, then did — the witness a torn build hid.** Mid-flight edits
during the flush build left `BandGap.lean` replaying against a stale
upstream, so its `tbSpectralMeasure` construction site (a THIRD genuine
one-field `SpectralMeasure` use) surfaced only in the clean gate build.
Expected cost: a from-scratch finite-dimensional clamp evaluation.
Actual: transport — the tight-binding Hamiltonian IS `diagGapOperator`
over its eigenvector Hilbert basis (`OrthonormalBasis.toHilbertBasis` +
`mulVec_eigenvectorBasis`), so the existing tie carried over through
twelve probe rounds and two ~60-line extensionality bridges. Lesson
recorded twice over: don't edit Lean sources while a gate build runs,
and check whether a "new" operator is an old one in different clothes
before pricing new mathematics.

## Proof patterns discovered

- **Eventually-constant clamp calculus for bounded symbols.** For
  `‖lam‖ ≤ M ≤ N`, `clampId N ∘ lam = lam` coordinatewise, so
  `clampIntegral (diagPVM b lam) N` is CONSTANT at the diagonal operator
  from level `⌈M⌉₊` on — `tendsto_atTop_of_eventually_const` +
  `Tendsto.bddAbove_range` discharge both `represents` legs in ~40
  lines. Any bounded-operator clamp tie should ride this skeleton.
- **Repair exhibits over defect exhibits.** "The old counterexample no
  longer typechecks" is not a kernel statement; its stateable shadow is
  the pair (transport now demands a proof obligation; shared certificate
  forces weak equality). When a type-level repair lands, convert the
  audit section from the dead Equiv to these two positive forms.
- **Retarget-by-deletion.** When a structure field becomes universally
  derivable (`representsC_of_mk`), retargeting it to the derivable form
  MANUFACTURES a decorative field; the faithful execution of "retarget"
  is deletion plus a docstring trail. Recorded for the next
  represents-shaped proposal.

## Difficulty calibration

Priced (task plan): one session for proposals + supersession. Actual: one
session, ~700 new Lean lines across ten files, five scratch probes
(twelve rounds on the finite-dim one), three full-tree builds. The two
unpriced costs: the import-sweep repair (13 files, one broken downstream
module — scope hygiene) and the BandGap transport (~200 lines — real
mathematics, but reuse-shaped: the finite-dimensional spectral theorem
for Hermitian matrices reduced to two extensionality bridges into the
diagonal model).

## Literature

No new external sources: the ceremony instantiates statements already
carried by vetted citations in-repo — Reed & Simon Vol. I Thm VIII.6
(joint spectral measure; marginal ties), Schmüdgen Thm 5.8 (domain
characterization), Reed & Simon Vol. II Prop X.45 (free Hamiltonian
spectrum, whose axiom's assertion strengthened). Per the
literature-websearch directive: nothing to search, and saying so beats a
decorative citation.

## Formalization insights

The s739 audit note said the fix "changes a public structure used across
the Wightman/Clay road" — and the executed change shows how little of
that road pushed back: every consumer either carried the names as
hypotheses (Wightman theorems over `qft :`), filled the fields from
axioms (free field), or was the diagonal family, which had already built
its ties across s717–s732. The only real new obligation the repair
created was the bounded clamp tie — the diagonal model paid it in 90
lines. A structure parameter can be decorative for 632 sessions and cost
one morning to price.

## In plain language

The project's "spectral measure of an operator" used to be a labeled box:
the label said whose measure it was, but nothing checked the contents
against the label — any measure could wear any label. Now the box has a
built-in seal that only closes when the contents provably match the
label, and we re-sealed every box we own: the toy models resealed by
construction, and the two IOU-boxes (free field, Yang-Mills) now owe the
match too — their IOUs got bigger, which is the honest direction. The
old domain-characterization IOU from session 148 was retired outright:
what it promised is now a proved theorem in the new construction, with a
tripwire that yells if anyone quietly re-borrows the old IOU.
**Confidence: 85.** The seal metaphor slightly overstates — the tie is
weak-form (inner products on a shared domain), not full operator
equality, and the joint box's seal checks each coordinate separately.

## How this connects to the mass gap

Directly — this was the mass-gap predicate's own repair.
`constructive_yang_mills_existence_axiom` asserted "a Wightman theory
carrying SOME gapped PVM"; since s771 it asserts "a Wightman theory whose
energy-momentum operators the carried measures provably represent" —
`qft.hasMassGap Δ` is now a claim about the Hamiltonian's spectrum, which
is what the Clay statement says. The axiom's debt grew by exactly the tie
its name always claimed.

## What should happen next

1. Mischa: 29-004, 30-001, 30-003 remain the open decisions; plus review
   of the 23-002 deletion-form execution (flagged in the proposal note).
2. Session 772: the meta-review displaced from 771.
3. Stage-2b (packaging): state `RepresentsB`, deliver `spectral_existsB`;
   then the Stage-3 valve decision with the s771-changed landscape (the
   clamp tie is now the carried field — see bank §11 close-out).

## Open questions

- Should `mathlib_debt_spectralMeasure_vanishes_off_spectrum` be restated
  over the tie now that the type carries it? (Unblocked by s771, queued.)
- JointSpectralMeasure's joint-support content (component
  interdependence) is deliberately NOT in the field — is a
  commuting-family law worth a future proposal, or does the Wightman
  spectral condition already carry what physics needs?

## Sorry status changes

None. Open 7 · permanent 26 unchanged. All ceremony declarations are
sorry-free; the two "contains sorry" build errors seen mid-migration were
assert guards downstream of the one broken module, both green after the
import repair.

## Session audit (22 dimensions)

Five probes scratchpad-only (pexp-755 clean; the tie probes never touched
the tree until green). Ceremony landed across ten Lean files + two
governance surfaces (proposal execution notes, program bank §11
close-out) + detector triage dict. Full-tree gate build VERIFIED CLEAN
before commit: 8666/8666 jobs, zero errors (build-771-gate2.log). Guards
at baseline: conditional-form 20 done-counted (unchanged), exfalso-high
0, silent non-genuine 0, honesty detectors 5/5. Node descs amended on
four dashboard nodes; §11/§12 audit sections rewritten. Supersession per
protocol: statement strength preserved, axiom retained private with
banner, control pair pinned both directions.

## Files modified

`ClampedIntegral.lean` (structures + PVMRepresentsC + representsC_of_mk),
`PVMIntegration.lean` (marginalPVM + tombstones), `DiagonalMassGap.lean`
(clamp tie + certified diagSpectralMeasure), `DiagonalRepresents.lean`
(five retargets + diagOpMaxSpectralMeasure), `SpectralTheorem.lean`
(PVMRepresents + SUPERSEDED banner + presence pin),
`BoundedTransformLift.lean` (§14 supersession claimed),
`SpectralGeneralCaseAudit.lean` (§11 flip + §12 pins),
`RiemannHypothesis.lean` (BK field drop), `BandGap.lean` (the
finite-dimensional transport: two bridges + certified
`tbSpectralMeasure`), `WightmanAxioms.lean` / `ScalarField.lean` /
`YangMillsMassGap.lean` / `MathLibDebt.lean` (assertion-strengthening
docstrings), 13 files (import narrowing),
`detect-allsets-quantification.py` (triage amendments),
`.proposals.json` (execution notes), program bank §11, this journal +
SVG pair, heartbeat 495.

## Activity log highlights

discovery (supersession banner up — bridge next to the ferry) · strategy
(ceremony sequencing) · heartbeat 495 · two proposals executed through
the queue · import-sweep repair (13 removals) · partition: ceremony
outranked the scheduled meta-review (deferred to 772, named openly).
