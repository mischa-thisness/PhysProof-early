# s919 axiom sweep, group gauge-positive

Line numbers: HEAD (7b81e84b5) numbering as given in the task; the working-tree copy of
GaugeTransformation.lean was edited by the orchestrator during this sweep (refutation
section appended, docstring banner added), which shifts the gauge axiom to :227 and the
Gribov axiom to about :696 in the working tree. The oleans used by the probes were rebuilt
at 16:04 from that edited copy.

## (1) Positive theorem -- the true form of gaugeElement_inv_continuous_axiom

Probe: META/s919-scope/axiom-sweep/gauge-positive/GaugeLocallyTrivialInverse.lean
(compiled, all closures = [propext, Classical.choice, Quot.sound]).

* `gaugeElement_eq_chart`: on a chart e over U, gaugeElement p = c(f p) * c(p)^-1.
* `gaugeElement_continuous`: for `LocallyTrivialPrincipalBundle` (LocalTriviality.lean:504,
  indexed open cover + `LocalTrivialization` per patch) every gauge transformation has a
  continuous gauge element.
* `inv_continuous`: the refuted axiom's exact conclusion, for every locally trivial bundle.
* `invLT`, `groupLT`: inverse gauge transformation and a Group structure, axiom-free.
  (First attempt at `groupLT` silently picked up the tree's global axiom-carrying
  `Group (GaugeTransformation PB)` instance via `*` in default fields; the closure showed
  `gaugeElement_inv_continuous_axiom`. Fixed with a type synonym `GaugeLT`.)
* `HasContinuousDivision PB` (division map continuous on the fibre product) is the minimal
  hypothesis used: `gaugeElement_continuous_of_division` works for ANY `PrincipalBundle`;
  `hasContinuousDivision_of_locallyTrivial` derives it from local triviality.
* Global trivialization: `Trivialization.hasContinuousDivision` -- yes, a global
  `PrincipalBundle.Trivialization` already makes division continuous on all of P x P
  (`(t q).2 * ((t p).2)^-1`), so `inv_continuous_of_trivialization` holds; also via the
  tree bridge `Trivialization.toLocallyTrivial`.
* `gaugeElement_inv_continuous_repaired`: axiom statement + `(hδ : HasContinuousDivision PB)`, proved.
* Exact-conclusion ties (closures kernel-only): `axiom_conclusion_of_division`,
  `axiom_conclusion_of_locallyTrivial`, `axiom_conclusion_of_trivialization`, each typed
  `type_of% (gaugeElement_inv_continuous_axiom f)` via `open private ... from`.

### Verdict: gaugeElement_inv_continuous_axiom (GaugeTransformation.lean:216 HEAD, :227 working tree)
REFUTED (orchestrator's META/s919-scope/gauge-refute/GaugeInvRefute.lean, re-run here:
compiles; live closure = kernel three + the axiom). True form proved above under
local triviality / division continuity / global trivialization.

## (2) Sweep -- live carriers and whether they need the axiom

Probe: GaugeCarriers.lean (meta pass over all constants of GaugeTransformation.lean
(125) and GaugeQuotient.lean (2); import graph: GaugeQuotient is the ONLY importer of
GaugeTransformation in PhysProof/). Live carriers of gaugeElement_inv_continuous_axiom:
  GaugeTransformation.inv', instGroupGaugeTransformation (+ _proof_6.._proof_10),
  gaugeEquivalent_equiv, gaugeOrbit_eq_of_gaugeEquivalent, gribov_hypothesis_is_necessary,
  gaugeSetoid, GaugeQuotientSpace, and the s919 live refutation
  gaugeElement_inv_continuous_axiom_yields_false. = the 2026-09-03 audit's 7, plus the refutation.
Carriers of gribov_no_global_gauge_axiom: gribov_no_global_gauge only.

Probe: GaugeCarrierRepairs.lean (compiled).
* NEEDS IT (genuinely): `inv'` (its continuity field IS the axiom) and the Group instance.
  `GaugeNoGroup.no_left_inverse` / `no_group_with_comp` (kernel three only): in the
  counter-model, `p ↦ p σ⁻¹` has no left inverse among gauge transformations, so NO group
  structure with product = composition exists. Repair = `invLT` / `groupLT` (positive probe).
* DOES NOT NEED IT: gaugeEquivalent_equiv, gaugeOrbit_eq_of_gaugeEquivalent,
  gribov_hypothesis_is_necessary -- re-proved against their exact statements
  (`*_exact : type_of% @...`), closures = kernel three + LieAlgValued1FormIsSmooth.placeholder
  (that one comes from `gaugeActionOnConnection` in the statements themselves).
  gaugeSetoid / GaugeQuotientSpace are `rfl`-equal to versions built from the axiom-free proof.
* WHY: DEGENERACY FINDING. `ConnectionForm G P M PB` is a subsingleton (indeed Unique:
  `theConnection`): reproduces_fundamental + basePoint independence force
  `ω.form.apply q v = ⟨v.coords⟩` for every ω (`connectionForm_apply_eq`, kernel three).
  So GaugeEquivalent is the total relation, GaugeQuotientSpace has one point, and
  `continuousGaugeSlice_exists`: EVERY topology τ admits a continuous gauge slice (univ, id).
* No other axiom in the transitive importers of PrincipalBundle (64 modules) mentions a
  bundle object in its statement; only the two GaugeTransformation axioms do.
  Geometry/FiberBundle axioms: the two above + the opaque smoothness placeholders
  LieAlgValued1FormIsSmooth.placeholder (Connection.lean:183) and
  LieAlgValued2FormIsSmooth.placeholder (Curvature.lean:272): CONSISTENT_BY_CONSTRUCTION
  (model: opaque := True; GaugePlaceholders.lean), no bundle content, no division map.
* Sorry'd theorems horizontalLift_exists_unconditional / horizontalLift_unique
  (Connection.lean ~1587/1605) do not need local triviality: HorizontalPath has no
  continuity field; their truth turns on the Classical.choose velocity junk.

## (3) gribov_no_global_gauge_axiom (GaugeTransformation.lean:685 HEAD, ~:696 working tree)
CONSISTENT_BY_CONSTRUCTION, model GribovAdmissibleTopology := fun _ => False -- and that is
the ONLY model at non-abelian G. `gribov_shape_iff` (axiom-free): for any predicate A, the
axiom's shape holds iff (non-abelian G → ∀ τ, ¬ A τ). Live consequence
`not_admissible_of_nonabelian` and concrete `GaugeNoGroup.not_admissible_concrete`
(Perm ℚ discrete over a point): the axiom pins the opaque predicate to False at every τ.
So it does not state Singer's theorem; and the docstring's plan ("define the predicate as
the Sobolev topology, then the axiom becomes provable") would turn it FALSE as long as
ConnectionForm is the placeholder subsingleton. Nothing consumes gribov_no_global_gauge
outside its file.
