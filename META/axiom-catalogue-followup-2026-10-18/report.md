# Five-retirement catalogue and gate-control followup

The catalogue now records the five checked retirements without changing any
registry string, declaration, theorem type, counting rule, or classification
schema. The old plans remain visible as historical estimates. ScalarField's two
retirements are explicitly described as removal of redundant assumptions: the
representation and translation-generator assumptions remain.

The source precursor is `d514e9fc052fbb09d79295adb3daca4306319896`, based on reviewed
five-retirement candidate `fce306c36a8d270bce3a42556088bc33bd95f6c7`. The source
annotations link the original checked proof commits and their evidence; this is
not a claim of main integration or public publication.

## Source preservation

`check_preservation.py` compares both changed Lean modules with the base after
removing nested comments while retaining code and string literals. The normalized
code, including all registry strings, is identical. The script also verifies that
`META/sturm-interlace-s906/probe_retired_negcontrol4.lean` is byte-identical to the
base. Its output is committed in `preservation.json`.

The source wrapper build passed **2549 jobs**. Exact command and hashes are in
`source-validation.json`; warnings are the existing long-line style diagnostics.

## Checked live control

The historical Minlos control 4 now correctly passes: `minlos_extension_axiom`
is a theorem, so the gate finds no axiom of that name. Its original prose and
source remain unchanged as a record of a control that ceased to be negative.
The updated AxiomCarriers docstring explicitly records this transition.

`AxiomRetirementControl.lean` imports the relevant defining modules and checks
that all five retired names pass the gate. It then uses Lean's `#guard_msgs` to
require the specific `assert_axiom_retired` error naming the still-live
`PhysProof.son_simple_axiom`. The substring match checks the complete semantic
first sentence; it deliberately does not pin Lean's generated private-name
suffix. A silent gate, missing subject, or unrelated error cannot satisfy it.

`MissingImportControl.lean` is the deliberate failing mutation: the same
expected-error guard with the SOConnectivity import omitted. The retirement gate
passes in that restricted environment, and `#guard_msgs` must reject the absence
of its expected diagnostic. This demonstrates the import boundary described by
the documentation. The mutation is not a default target.

The historical and live controls are built through the existing wrapper using a
META-only alternate Lake configuration. Its original project configuration is
an exact prefix of the root lakefile; the only additions are three explicit
fixture libraries with source directories under META. The repository lakefile,
manifest, toolchain, PhysProof.lean, and test/counting scripts are unchanged.
No fixture adds an axiom, a `sorry`, or a mathematical declaration. No fixture is
imported by PhysProof.lean or included in physics counts.

Commands (worker identity set, session identity unset, `LAKE_NO_EMIT=1`):

```sh
bash scripts/lake-build.sh PhysProof.Axioms.MathLibDebt PhysProof.Util.AxiomCarriers
bash scripts/lake-build.sh -f META/axiom-catalogue-followup-2026-10-18/lakefile.toml AxiomRetirementControl HistoricalMinlosControl
bash scripts/lake-build.sh -f META/axiom-catalogue-followup-2026-10-18/lakefile.toml MissingImportControl
```

The first two must return zero. The third must return nonzero specifically for
`#guard_msgs` finding no expected error, not for import or syntax failure. Observed outcomes: the source build passed 2549 jobs; the live plus historical
control build passed 8345 jobs; the missing-import mutation returned exit 1 at
`#guard_msgs`, with the expected diagnostic contrasted against an empty actual
message. No syntax/import-resolution failure occurred. `validation.json` binds
these outcomes to source/configuration/log hashes.

## Attribution and limits

Author: Codex axiom catalogue followup worker. No session was assigned or
fabricated. This task held exact claims on the two source files and this META
directory in an isolated worktree with a private writable cache. It used normal
hooks/signing and did not run lifecycle, change canonical generated reports, or
publish. The coordinator handles the final full build, dashboard fingerprint,
registry integration, and public readback.

The live control intentionally depends on an axiom that remains open. If SO(n)
simplicity is later proved, its expected-error fixture will fail and must receive
a new documented successor. This is a detector control, not another mathematical
axiom retirement.
