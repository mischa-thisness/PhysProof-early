# Read-only source-port review, 2026-10-23

Reviewed the coordinator's 53 changed Lean source files against migration base
`dd3145b01284f9eedb8b447060609db2d50f29f5`, plus the separate 17-file pending
patch. The observed coordinator HEAD was
`4d89209fc0d1ca6ffcdad3ca970c1c00a06edea3`; changes were not yet committed.
`source-port-review.json` records file hashes, header comparisons, and scope.
The two adjacent patch files retain the exact source changes reviewed.

## Finding requiring correction

The original pending `LiveImportHollow.lean` hunk inserts
`set_option backward.isDefEq.respectTransparency false in` between the `LiveV`
declaration's `/-- ... -/` doc comment and its `inductive` command. Lean's
parser attaches doc comments through declaration modifiers, while `set_option`
is a separate command without a doc-comment prefix. Move the explanatory
comments and option command above the doc comment so the scoped command body
is the doc comment plus inductive declaration. This is a source-based parser
finding, not a reproduced compiler diagnostic. The coordinator was notified
before application.

Evidence in the installed Lean 4.36.0-rc1 source: `Lean/Parser/Command.lean`
lines 114–121, 318–321 and 731–732. The independently delegated pending-patch
review reached this finding; its other 16 files had no concrete blocker.

## Statement and interface assessment

The 53-file lexical comparison found no changed counts of `sorry`, explicit
axioms, `unsafe`, `native_decide`, trust guards or backward compatibility
options. Named theorem headers are unchanged except the two reviewed cases
below. All 17 pending files preserve written named theorem headers, including
hypotheses and conclusions. In-memory application verified that every pending
hunk matches its source; `git diff --check` and `git apply --check` also passed.

`SchurHadamard.lean` retains both original nonassociative bilinear identities
with their original hypotheses and proofs under `PhysProof.SchurHadamard`.
Five other removed local declarations are supplied by the pinned Mathlib with
the same mathematical claims: `Matrix.map_diagonal_star`,
`Matrix.IsHermitian.hadamard`, `Matrix.PosSemidef.hadamard`,
`Matrix.PosDef.hadamard` and `Finset.subtype_mem_eq_attach`.
The two helper names are an intentional interface migration: upstream's
occupied `Matrix` names assume `NonUnitalSemiring`, whereas the preserved
helpers accept `NonUnitalNonAssocSemiring`. The starred helper retains
`StarRing`; upstream uses `StarAddMonoid`, so its assumptions differ along two
axes. No in-repository call site uses the old helper names outside this file.
The stable module import and Schur theorem names remain available.

`PresentationVanKampen.lean` wraps the same homotopy quotient in Mathlib's
`FundamentalGroup := CategoryTheory.End ...` representation. The updated
multiplication equation keeps the original reversed path-composition order.
The `fromPath`/`toPath` conversions and `End.ext` steps preserve the based loop,
surjectivity statement and open-cover hypotheses. The pending `SphereCover`
change uses the same wrapper conversion. These are representation/interface
changes, not literal unchanged theorem text or a weakened mathematical goal.

The remaining inspected changes are proof elaboration, renamed APIs, explicit
coercion goals, constructor proofs and added measurable-function arguments
proved from existing Lp facts. No new mathematical assumption or unchecked
proof primitive was identified.

## Local option and verification boundary

The proposed LiveV option changes elaborator definitional-equality transparency;
it does not bypass the kernel or introduce an axiom. Lean's `in` macro scopes
it to the enclosed command, including deriving. The pinned Fintype handler
generates ordinary enumeration, no-duplicates and completeness proofs. Source
references are `Lean/Meta/ExprDefEq.lean` lines 26, 435, 534 and 1925,
`Lean/Elab/BuiltinCommand.lean` line 534, and Mathlib's
`Mathlib/Tactic/DeriveFintype.lean` lines 125 and 175. The local workaround's
actual success still needs the coordinator's compilation after correcting its
placement.

No builds, kernel replays, dependency installs or source edits were performed
in the coordinator checkout. This review does not establish semantic
equivalence of every imported definition across the dependency upgrade or
strict kernel certification of the complete project. The 12 already committed
worker ports included in the 53-file scope were authored by this reviewing
worker; this is not an independent second review of those 12 files.

## Configuration scan

A read-only scan found two stale current-version descriptions for coordinator
attention: `docs/SESSION-PROTOCOL.md:36` says the current configuration is Lean
4.30 and the old Mathlib revision; the historical
`docs/MATHLIB-BLOCKERS-REPORT.md:59` calls 4.30 the active toolchain. The latter
should remain a dated historical claim. No executable 4.30 version reference
was found in the scanned scripts and active configuration. The legacy
`scripts/lean4checker-revision` remains part of the intentionally retained
fallback, not the 4.36 bundled-checker identity.
