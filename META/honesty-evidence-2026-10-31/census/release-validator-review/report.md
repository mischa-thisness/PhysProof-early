# Independent release-validator review (lane A)

Read-only review of the existing lane C files, without edits to them, real kernel
execution, Lean builds, registry actions or peer-seat messages. The two retained
scripts use lane C's synthetic fixture exclusively; acceptance is an admission
consistency observation, never an execution certificate.

## P1: kernel execution commands are not bound to the admitted export and scope

At validator SHA-256 `ec82ad401cb947c115789a93b52d77faaf6b3b0121bc7daa93c2a6057ee69cde`
(and tests `24f8c655c5c05eef8446aa787dac1d8f0fefc99ee013ba1d045e3777858f12d3`),
`kernel_check` lines 395–400 only required the paranoid command's middle tokens
and a `--from-export=` prefix, plus three flags anywhere in the rebuild argv.
It did not check the export-stage command.

The control and four individually mutated fixtures all passed:

- paranoid argv points to `not-the-retained-export.ndjson`;
- paranoid executable is `/bin/echo`;
- rebuild argv is `echo --offline --no-cache --unshare-all`;
- export argv is `echo not-an-export`.

Only the execution command was changed, then the receipt hash and its explicit
review endorsement were refreshed. Export bytes, selected types and source data
were unchanged. This is an internal consistency bypass, not the already documented
limit that execution/reviewer identity is unauthenticated. A trusted record can
still contradict its own claim about which export or source scope was checked.

The minimum correction is to validate the actual reviewed producer's command
schemas, executables, selected modules/theorems and export filename/path binding.
Relocated bundles may retain historical absolute paths, but relocation must not
permit an unrelated filename, scope or command. The mismatch controls should
fail while authentic producer commands and documented relocation still pass.
Both lane C and the parent were notified with the retained reproduction paths.
The lane C owner is addressing this finding; these bytes preserve the original
review observation rather than anticipating the correction result.

## Additional checked boundary

The subsequent `check-toolchain-binding.py` control changes the kernel/export
Lean Git identity while preserving the current census and actual toolchain's
identity. Lane C's newer in-progress implementation rejects it with
`Census/kernel effective toolchain identity mismatch`; no defect is alleged.
The result retains both exact identities.

The validator's wording that the compiled census's source-to-artifact
correspondence is provided by the selected rebuild should explicitly restrict
that statement to the selected contract definition cones. A selected rebuild
is not correspondence evidence for every declaration in a full census. The
owner was sent this scope clarification.

## Scope and limitations

The inspected implementation checks fixed source bytes (including Git index
shortcut controls), dependency snapshots, raw census/pure content through the
strict local API, selected type/definition identities, unknown statuses and
explicit review evidence. This bounded review found the command-binding family
above; it does not certify every possible malformed bundle or all mathematical
claims. It accepts the stated trust boundary for authentic retained execution
and review provenance. No new identity-authentication requirement is inferred.
