# road-2026-08-26-001 — the U3b consumer census (session 905, read-only, member-level)

Measured at HEAD 29fca7d9e → a7d50cb38 against `.warrant-empty-report.json`
(census of 2026-09-08: 45 carriers / 40 actionable / 12 headline; a probe at
HEAD confirmed all 28 public carriers still carry the axiom(s), one-for-one).
Scanner: `scripts/zero-consumer-scan.py`'s comment stripper + enclosing-decl
resolution; every guard-continuation and string hit verified by hand.
Artifacts: `consumer-map.{txt,json}` (every code consumer of every carrier),
`guard-rows.json` (every guard / `#print` / `#check` whose subject is a
carrier), `probe-out.txt` (successor signatures and `#print axioms`),
`ProbeU3b.lean.txt`.

## The load-bearing fact

**No carrier of the two kernel-refuted axioms has a non-carrier code
consumer.** The contaminated bloc is closed under "is consumed by". Deleting it
in reverse-topological order (17 waves computed) never breaks an outside
consumer, and every member has a landed pure-kernel successor
(all 40 successor closures probed: exactly `[propext, Classical.choice,
Quot.sound]`).

## Headline five

| Carrier | Code consumers | Successor (SpectralMeasure.lean) | Strength |
|---|---|---|---|
| `cauchySeq_stepApprox_measurable` | `norm_integralBounded_le` only | none — the sampler is gone (`cauchySeq_pvmBorelOp_symTrunc` is the new sequence's Cauchy fact) | obsolete |
| `norm_integralBounded_le` | **none** | `norm_pvmBorelOp_apply_le_sharp` — same constant C, every symbol, fewer hypotheses | stronger |
| `integralBounded_adjoint` | `inner_truncIntegrals_eq`, `inner_tfc_eq` (both carriers) | `adjoint_pvmBorelOp` (operator identity) | stronger |
| `integralBounded_comp` | `integralBounded_indicatorBdd_in_domain`, `inner_truncIntegrals_eq`, `inner_tfc_eq` (carriers) | `pvmBorelOp_mul` (general multiplicativity, landed as U3a-3) | same |
| `ib_indep` | `ib_fun_indep` only | `pvmBorelOp_congr'` | stronger |

The s902 U3b note said `norm_integralBounded_le` was "used by the
tfc/integralUnbounded chain" and that `norm_pvmBorelOp_apply_le_of_real` was
the best available replacement (real symbols only). Both were prose: the code
has no consumer of `norm_integralBounded_le`, and the sharp bound for every
symbol had landed since.

## Classification of the 40 actionable carriers

- **DELETE now** (zero code consumers): `norm_integralBounded_le`,
  `tendsto_tfc`, `integralBounded_one`, `integralBoundedContinuous_eq_integralBounded`,
  `tendsto_product_tfc_axiom` (an orphaned private axiom — content derivable
  from `pvmBorelOp_mul` + `tendsto_pvmUnbOp`), and the three `_unconditional`
  terminals + `functionalCalculus_polynomial` (terminal results whose `_borel`
  twins exist).
- **MIGRATE = delete after its carrier consumers**: everything else (the tfc
  chain, the seven `Represents`-quantified Stones/Spectral sites,
  `Represents`/`PVMRepresents`/`borelFunctionalCalculus`, `integralUnbounded`
  and its nine-member private tail, `integralBounded_adjoint`/`_comp`,
  `integralBounded_tendsto_stepApprox`).
- **BLOCKED by artifacts, not by mathematics**: `integralBounded`,
  `integralBounded_eq_pvmIntegralOp`, `stepApprox_convergence`,
  `cauchySeq_stepApprox_measurable_fixed` — consumed only by the three
  refutation artifacts (`integralBounded_not_indicatorCalculus`,
  `integralBounded_bad_eq_zero`, `…_yields_false`), whose axiom-free cores
  already exist pure-kernel (`dyadic_reading_refuted`,
  `stepApprox_limit_ne_pvm_on_atom`, `pvmBorelOp_indicatorBdd_tendsto_axiom_form`).
  That restatement is U6's work.
- **No entry is blocked on missing mathematics.**

## Guards the deletions move

111 ident-form `assert_not_axiom … uses weighted_stepFun_L2_convergence`
pins (PVMIntegration 21, PVMIntegrationAxiomAudit 52, SpectralGeneralCaseAudit
31, SpectralTheorem 1, StonesTheorem 6) and 7 on the private axiom resolve the
axiom as a constant and fail at U6; 58 string-form `_matching` pins go
silently vacuous. Positive controls whose subject is a carrier are listed in
`guard-rows.json`. `assert_axiom_carriers_confined` (PhysProof.lean ~627–707)
lists 42 names and fires STALE per deleted name; the whole block dies at U6.

## Ordered execution (A–D dispatched s905; E is a later unit)

A terminals (Stones/Spectral, `Represents` family) → B tfc chain →
C PVMIntegration leaves → D the `integralUnbounded` bloc (+ the second axiom
if its wrapper was its sole consumer) → E: `integralBounded`, its
`_adjoint`/`_comp`/`_eq_pvmIntegralOp`, `stepApprox_convergence`, `_fixed`, the
three artifacts (cores survive), the first axiom, the gate block, the 111 pins,
registry entry → `retired`, DIRECTIVES s826 → superseded.

## Surprising

1. Prose implied chains the code lacks (the s902 note; StonesTheorem comments
   claiming `spectralUnitaryGroup_*` depend on `integralBounded_*` — none is a
   carrier).
2. "No free deletions" (s902) was wrong in the useful direction: the consumers
   exist but are all carriers.
3. The last blocker on `integralBounded` is its own refutation artifacts.
4. `SpectralMeasure.lean` docstrings (~2646, ~2757) still say multiplicativity
   is "not proved here"; `pvmBorelOp_mul` landed at ~3502.
5. PhysProof.lean ~816 claims two `_matching` blocks name both axioms; only
   Nelson's exists.
6. DIRECTIVES' s826 retirement trigger ("`#axiom_carriers` reads zero") is
   unobservable: the sweep counts the axiom as its own carrier and errors after
   deletion.
7. `symTrunc` (SpectralMeasure) and `tfc` (SpectralTheorem) have identical
   bodies in two modules.

---

## Execution (session 905, steps A–D; merge 1627015f9)

`u3b-deleted-names.txt` pairs every deleted declaration with its successor;
`u3b-exec.progress.md` is the per-step checkpoint file.

| Step | Commit | What came out | Build |
|---|---|---|---|
| A | `41dda119a` | the 7 `Represents`-quantified terminal sites, `SpectralMeasure.Represents`, `PVMRepresents`, `borelFunctionalCalculus`; `RiemannHypothesis` `#check` retargeted; gate roster −10 | 8298 + 2961 jobs, 0 errors |
| B | `0167f0b36` | the tfc chain (7) + the orphaned private axiom `tendsto_product_tfc_axiom` and its Mathlib-debt registry string | 2998 jobs, 0 errors |
| C | `69c8b4db7` | the 4 PVMIntegration leaves; the `SpectralGeneralCaseAudit` nesting controls **re-pointed**, not deleted | 8298 jobs, 0 errors |
| D | `08c4377f5` | `integralUnbounded` + its 9-member private tail + the wrapper, and — its sole consumer gone — the kernel-refuted axiom `integralBounded_indicatorBdd_tendsto_axiom`; registry entry → `retired` | 8298 jobs, 0 errors |

Full build in the worktree at step D: **8741 jobs, 0 errors**, confinement gate
green. Fresh census (`make axiom-carriers` then `make warrant-empty`):

| | before | after A–D |
|---|---|---|
| carriers | 45 | **11** (9 actionable + 2 refutation artifacts) |
| actionable | 40 | **9** |
| headline contamination | 12 | **4** |

The four remaining headline carriers are `integralBounded`, its `_adjoint` and
`_comp`, and `stepApprox_convergence` — step E, whose only obstacle is that the
three refutation artifacts still consume them and must be restated over their
already-landed axiom-free cores first.

**Instrument finding.** `make warrant-empty` reads a *cached* census: run against
the stale `.axiom-closure-census.json` it listed ten already-deleted
declarations as live carriers. `make axiom-carriers` first, always — the road's
U1 note says so and the freshness line in the output (`census … (0.0d old)`) is
the check.

**Process finding.** The agent executing this died at the session limit after
step D's build passed and before its commit. Because every step was committed as
it landed and the checkpoint file recorded the build verdicts, finishing by hand
cost one commit and one build, not a re-run. Commit-early is what made the death
cheap (memory `agent_death_is_cheap_when_committed`).
