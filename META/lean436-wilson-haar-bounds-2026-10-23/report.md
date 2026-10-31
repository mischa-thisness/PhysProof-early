# Wilson Haar and reflection bounds compatibility

Both complete selected targets pass on Lean 4.36.0-rc1: **7,373 jobs, exit 0, all 20 recorded source/pin hashes unchanged**. The absolute wrapper command, timestamps, environment and input identities are in build-receipt.json. The parent is reviewed signed 9d6fc350184c132383720e817a88b8d194353ac5. The same isolated worker branch retains exact prior source checkpoints; no borrowed tracked files or root cache writes were used.

WilsonLinkHaar uses explicit identity-function goals for its continuity and measure-preserving arguments, then supplies the already proved measurable_glue fact to the new Measure.map_smul premise. WilsonReflectionBounds constructs Set.EqOn pointwise from the existing locality hypothesis, using the unchanged equality of closed positive link sets. All four edits are confined to theorem proof bodies.

Preservation checks retain **93 lexical declaration headers, 92 assertion guards, all options and admission counts**. All 31 complete computational declaration segments are textually unchanged (30 in Haar, 1 in Bounds), recorded in data-preservation.json. No mathematical hypotheses, conclusions, model data, resource limits or guards were changed. No admissions were added.

Validation ran with LAKE_NO_EMIT=1, LAKE_QUIET=1, LEAN_NUM_THREADS=2 and CPUs2,3. This is local incremental compilation with private reused dependency artifacts; it is not a clean whole-project rebuild, ordinary environment replay or strict multi-kernel certification. No global lifecycle, canonical integration, catalogue regeneration or public deployment was performed. Normal hooks and signing apply.
