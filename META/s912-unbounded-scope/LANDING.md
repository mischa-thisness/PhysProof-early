# Borel calculus landing — 2026-09-27

This implements approved PLAN.md Units 0–3 together. No axiom is retired.
The Borel-grade Stone forward theorem and group uniqueness, spectral support,
and published-signature simplifications remain outside this landing.

## Construction and identification

- `integralBoundedB_eq_offDiagOpB` identifies the uniformly continuous bounded
  step-approximation calculus with the measurable bounded calculus.
- `unbDomainB` uses genuine square integrability of the symbol. Both state
  arguments of `inner_unbOpB` must belong to that domain.
- Real measurable symbols yield full self-adjointness, including equality of
  the operator and adjoint domains. `spectral_correspondenceB` identifies Borel
  PVMs with self-adjoint operators on a nontrivial Hilbert space.
- Domain and operator equalities identify the Borel construction, all-sets
  truncation construction, clamp construction, and maximal diagonal model.
- The Fatou helper moved below Stone with the same name and statement. Its
  energy estimate now uses the clamp isometry and scalar-measure identity.
- Root and leaf purity guards check the headline results. Dirac +1/-1 and
  the natural-number diagonal symbol provide positive, sign-sensitive, and
  genuinely proper-domain controls.

## Review and reproducibility

Independent static review found no statement weakening, import cycle, or
axiom-retirement overclaim. Initial integration errors were missing variable
scope and an explicit consumer import; both were corrected.

`landing-controls/run.py` extracts current proof bodies, compiling their
original conclusions and rejecting one planted mutant for each unit. It
rejects missing-import and unknown-name failures as invalid evidence.

The isolated Mac checkout uses a copy-on-write copy of the canonical build
cache. Source timestamps were restored only for byte-identical files whose
original source timestamp predates the corresponding cached compiler data.
Compiler artifact timestamps were never advanced by hand.

## Separate operational findings

The session-912 RegionCapacity → DirichletBox upward import predates this
landing (149d27f23). The dependency is used by its concrete physical witness;
DirichletBox itself depends only on Mathlib and Util. The single edge is now
registered with a written placement-debt reason, preserving the ratchet for
all other imports. No Lean API was moved to conceal the edge.

The telemetry fix 1f52934cd was adopted in the Mac checkout; its 13 regression
tests pass and it retains the original full-build certificate age. No stale
Mac vitals were sent. The Linux producer could not be reached: Tailscale
reported legion-cachy offline, last seen 2026-09-23T13:14:06.1Z. Its adoption
remains unverified. Local network settings were restored after the check.

Build and mutation evidence is recorded below. Publication is independently
verified against the committed source and live API at close-out.

## Fresh validation evidence

Targeted build passed (2,973 jobs). All four original controls compiled (rc 0);
all four mutants were rejected by proof failures (rc 1). The regression test
umbrella passed, as did import, dashboard annotation, and architecture gates.
Full-library build passed: 8,759 jobs, wrapper exit 0. The root reports zero
errors in 12,962 declarations plus 14,547 generated declarations, with all six
linters passing. All 448 source modules have current compiler metadata
(zero missing or stale ileans). Fresh census passed: 20,699 declarations scanned, 19,960 pure-kernel and
739 with non-kernel dependencies. All 60 census declarations in the new module
are pure. The paired census source timestamps agree.

Atlas validation: 448 modules, 11,704 source declarations, 34,172 declaration
edges and 11,918 nodes. Binary round-trip checks pass. Graph audit reports
zero errors, complete coverage of all 448 modules and 1,071 real import edges.
The manifest-size recommendation remains advisory (143,074 bytes versus
122,880 recommended); the compressed binary is 358,871 bytes. Experimental
coverage warnings for existing axioms are not counted as proof failures.

The broad audit also found a preexisting high-priority disclosure omission in
`SpectralMeasure.representsBorel_iff` (already present in the parent report).
Its direct docstring now says that it is a definitional unfolding; the statement
and `Iff.rfl` proof are unchanged. The construction-tautology gate passes with zero high-priority undisclosed findings;
a second full build passes at 8,759 jobs after the disclosure-only edit.
The first independent environment replay timed out at 900 seconds, with no
verified verdict; it is not counted as a successful replay.

## Replay wrapper repair

The second eight-worker replay failed while loading an existing Mathlib private
artifact; this was an I/O exception, not a kernel rejection of a theorem. The
same module (`CompactSimple`) passes serial replay. The wrapper previously
returned success even after printing errors. Its fingerprint also used
GNU-only commands unavailable on this Mac and omitted split private/server
artifacts. These are repaired with a configurable one-worker default, portable
fingerprinting and timestamps, and nonzero full-mode failure status (including
cached failures). Summary-mode status compatibility is preserved.

Thirty fake-checker regression cases cover fresh and cached failures, worker
configuration, moving artifacts, timeout, split artifacts, dependency changes,
linked packages and missing artifact roots. They are included in `make test`.
The canonical checkout's pending portability changes remain untouched.

## Final replay result

The full serial replay completed successfully (449 modules, exit 0):
`LEAN_NUM_THREADS=4 lake env .lake/lean4checker/.lake/build/bin/lean4checker --num-workers=1 PhysProof`.
This uses Lean's kernel in a fresh replay environment, not an independently
implemented kernel. No source or compiler artifacts changed during the run.
The repaired wrapper's 30 fake-checker cases and the complete `make test`
umbrella both pass; independent review found no blocking wrapper issue.
The direct replay result is recorded here rather than manually manufacturing
an envcheck cache entry. The earlier timeout and parallel I/O failure remain
failed attempts, superseded by this successful serial run.

The final fresh census again reports 20,699 scanned / 19,960 pure / 739
non-kernel-dependent declarations; all 60 declarations in the new module are
pure. Census self-tests pass, and the paired source timestamps match.
Strict Atlas generation passes against the final compiler metadata.
