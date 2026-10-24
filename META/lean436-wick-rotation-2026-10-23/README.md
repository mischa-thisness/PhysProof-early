# Wick rotation compile annotations for Lean 4.36

Signed base: `f040cd0d240adde98bf16cb9a00ff8dced2fda2e`. The entire source change is adding `noncomputable` to the two existing private definitions `ProjectionValuedMeasure.gapCell` and `BorelPVM.gapCellB`. Their real-valued endpoint helpers were already explicitly noncomputable. Declaration-local annotations propagate that code-generation limitation without changing real formulas, set predicates, types or proofs. A constructive representation rewrite would be outside this compatibility repair.

`audit-source.py` requires that removing only these two new annotations recovers the original source byte for byte. It records **47 named signatures, 12 non-theorem declarations and 36 guards**; all bodies and options are unchanged. The preexisting `WickTwoPointCompatible.placeholder` axiom remains; no admissions/axioms were added.

`build01` passes the complete module target through the absolute owned wrapper: **18,279 jobs, exit 0, unchanged source/configuration hashes**. The passing private-preview source matches the tracked source. All other 84 modules in its 85-module PhysProof import closure match signed f040. Ten dependency source checkouts are clean and match their pins.

This is a worker incremental module build. Full-project validation, strict selected-kernel certification, canonical integration and publication remain separate.
