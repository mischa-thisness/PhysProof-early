# Continuation: two exact ScalarField axioms retired

This append-only followup supersedes the task's earlier prerequisite-only status. The
original `report.md`, submitted source `e39bafa25b69441c5f3835f5a5b377bfb3d036f2`, and all
its receipts remain unchanged. Parent explicitly authorized continuing the same owned
branch and renewed claim after the independent Fock-cyclicity prerequisite was submitted.
Author: Codex mass-shell density worker; no assigned session and no global lifecycle.

## Result

Two original private axioms in `ScalarField.lean` are now theorems with exactly the same
names, binders and conclusions:

- `freeScalarField_poincareRep_mul_axiom`: `U (g₁ * g₂) = U g₁ * U g₂`.
- `freeScalarField_poincareRep_domain_axiom`: `x ∈ scalarFPDomain → U g x ∈ scalarFPDomain`.

The actual scalar vacuum is now proved cyclic by the public pure-kernel theorem
`scalarField_vacuum_cyclic`. Real Schwartz test functions have dense **complex** span of
mass-shell restrictions, and the genuine completed Fock cyclicity theorem gives density
of the corresponding actual Segal vacuum words. Covariance maps each finite word to the
word with transformed labels, whose length is unchanged. The Poincaré action law and
uniqueness on this dense span give multiplicativity. Exact closed finite-sector cutoffs
extend word-length preservation to every finite-particle vector using boundedness of U.
No unbounded field is passed through a full-Fock-norm limit.

Each retired theorem prints exactly these transitive dependencies:

```
propext, Classical.choice, Quot.sound,
freeScalarField_poincareRep_axiom,
freeScalarField_covariance_axiom,
freeScalarField_vacuum_invariant_axiom
```

Thus the model-level theorems are **not pure-kernel construction claims**: the opaque
representation data, covariance and vacuum invariance remain assumptions. The two proofs
use neither the old multiplication/domain assumption nor unitarity. The existing identity
proof is preserved and still depends on unitarity, now transitively through the proved
multiplication law as well. Pure analytic and Fock prerequisites have only the standard
three Lean axioms.

The whole `freeScalarField` constructor prints the standard three plus ten surviving model
axioms: representation data, unitarity, covariance, vacuum invariance, vacuum uniqueness,
energy-momentum data, translation-generator tie, joint spectral measure, spectral
condition and locality. Its complete transitive closure is preserved in
`continuation-axiom-closures.json`. No `sorryAx` remains in that closure. Local comment-aware
source census is 12→10 private axioms in ScalarField, exactly these two removed and none
added. This does not claim canonical integration or a published global count.

## Exact dependencies and preservation

Normal signed local merges imported these fixed reviewed submissions:

- Fock cyclicity/cutoffs: `550614612582d00b1581af2b438aff08ae0389d2`.
- Abstract cyclic covariance: `9a20f9a200f440eb926530a84eb60ed46d7fd9d6`.
- Poincaré test-function action: `bd0939c63d628c055e59ac91c8a812f82d866640`.

The prior mass-shell analytic block was moved intact before the representation laws.
The existing identity proof and controls were moved intact after the new multiplication
proof, with its residual-assumptions prose updated. The constructor body and every other
prior declaration are unchanged. The pure analytic block needs its notation scope repeated
at the later packet controls after a namespace boundary. No type, carrier, field operator,
measure, positive-mass condition, common domain or test-function action was weakened.

`verify-continuation-preservation.py` mechanically reverses the documented additions,
moves, two axiom replacements and explanatory comment updates, recovering the entire
previous ScalarField byte-for-byte. It separately compares the two original signatures
exactly. `continuation-preservation-final.json` records the result.

Final ScalarField SHA-256:
`12a5b1d5f4d69bfff228c535139028bcfab84043dc14c61e1adcffad5d6e9578`.
The prior graph-extension module remains unchanged.

## Validation

Final command:
`python3 META/axiom-mass-shell-density-2026-10-21/build.py 11 PhysProof.Physics.QFT.FreeField.ScalarField`.
It ran the required wrapper and passed **8,318 jobs in 13.98 seconds**, preserving all
879 nested Lean/config hashes throughout. This is targeted branch validation. The parent
will run the combined full build; no standalone full-build or main-integration claim is made.

The final log SHA-256 is
`83263e877afd9c1007245578fe5e3a11e37af7c1f712d7f278ca0a88a04f934e`.
The original private names and whole constructor have identifier-based retirement guards;
both new theorem bodies have no-sorry guards and negative unitarity guards; all three
surviving model assumptions are positively pinned for each proof. Pure cyclicity has a
strict kernel guard. Mass-one controls instantiate both exact retired statements.
All existing pure proofs and free-field constructor guards also pass.

The two substantive proof bodies checked in build09; only its additional control examples
failed from tactic proof-irrelevance elaboration. Build10 passed with explicit positivity
terms; build11 preserves the same mathematics with short explicit terms and no new-section
warnings. Builds07–09 remain recorded as failures with full logs and exact source hashes.
Inherited ScalarField warnings remain. Four scoped honesty scanners report zero findings;
`git diff --check` passes. These scanners supplement the mathematical and kernel checks.

## Integration handoff

The exact signed tip in the registry contains the fixed dependencies, both retirements,
all prior evidence and this appended report. Review and merge that fixed tip; do not rebase
or infer publication from submission. Preserve the ten remaining model assumptions in any
summary. The shared MathLibDebt ledger and generated canonical counts remain for the named
integrator: annotate both historical entries as retired by actual mass-shell/Fock cyclicity,
covariance and vacuum invariance, retaining their original historical strings.

Gemini's validation paths, canonical dirty work, Claude's unrelated assessment, lifecycle,
global reports and publication were not modified.
