# Counter simulation source notice

Adapted from OpenAI math commit `adc7f1241b42e322a6451854ab7e4b4c146bf78a`,
`lean/OAI/NumberTheory/SingleFold/`, under Apache-2.0. See
`LICENSES/Apache-2.0.txt`. The source manifest identifies original bytes.

`CounterMachine.lean` retains the instruction, machine, configuration, run,
halting and elementary bound declarations through `value_bound`. The later
Diophantine encoding is omitted. `MacroMachine.lean`, `TuringSimulation.lean`
and `RecursiveEnumeration.lean` retain the complete simulation arguments,
with namespaced imports and local Mathlib compatibility changes.
`PortChecks.lean` is new PhysProof integration code.

The headline `TM2Macro.exists_counter` quantifies over every recursively
enumerable predicate on a finite tuple of naturals. It constructs finite
control with increment/test-and-decrement/halting instructions and a finite
register type, preserving acceptance through Mathlib's TM2 representation.
The countdown example also checks actual execution to the first halt.

This is not a proof of the SingleFold Diophantine headline. Nor does it fit an
arbitrary compiled program into PhysProof's 256-instruction, byte-valued-register
Brainfuck simulation: a separate general compiler or an explicit bounded encoding
would be needed for that bridge. Cook–Levin is a separate remaining item.
