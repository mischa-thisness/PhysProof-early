# Explicit parent Hamiltonians and a gap-only area-law obstruction

Author: Codex parent Hamiltonian worker. Task: `codex-grid-gap-only-2026-11-03`.

For every actual normalized grid vector Ω, the new physics leaf constructs
`parentHamiltonian Ω = 1 - Matrix.vecMulVec Ω (star Ω)`. It proves the matrix
is Hermitian, its actual continuous-linear-map operator norm is at most one,
`UniqueGround (parentHamiltonian Ω) Ω 0`, and
`FullSystemGap (parentHamiltonian Ω) Ω 0 1`.

The action formula is `H ψ = ψ - ⟨Ω,ψ⟩ Ω`. The expectation identity is exactly
`Re ⟨ψ,Hψ⟩ = ‖ψ‖² - ‖⟨Ω,ψ⟩‖²`. These identities do not require normalization;
normalization is required for the energy lower bound, unique ground ray and
operator contraction. The kernel formula gives actual scalar proportionality,
and the scalar's unit norm gives the phase in the existing `UniqueGround`
predicate. The norm bound uses the rank-one star projection on the actual
Hilbert space, not an entrywise matrix norm.

The target leaf then attaches these constructed operators to the existing
fixed-qudit normalized entropy witnesses. For every fixed `q ≥ 2` and every
real coefficient C, it constructs an even grid of side at least two, a cut A,
a normalized vector Ω and an actual Hermitian operator H with norm at most
one, unique ground ray Ω at energy zero and a full-system gap lower bound one,
while simultaneously proving

```
C * boundary A < vonNeumannEntropy Ω A
C * (boundary A + boundary Aᶜ) < mutualInformation Ω A Aᶜ.
```

Two corollaries rule out a common coefficient for entropy, and for MI even
restricted to disjoint regions. The theorems assume no entropy conclusion and
construct all operator properties from the explicit parent matrix. The local
dimension stays fixed as the grid size grows; C is any real number.

## Scope and controls

`FullSystemGap` is the exact existing all-vector lower-bound inequality. In a
one-dimensional Hilbert space the parent is zero and the inequality still
holds because there is no orthogonal excitation. No universal existence of an
excited eigenvector or universally exact spectral gap is claimed. A concrete
one-qubit control supplies a normalized eigenvector of eigenvalue one orthogonal
to the ground state, and a second control rejects gap lower bound two for that
same operator. This makes the nondegenerate example substantive.

Further controls show the one-dimensional parent is zero with its unique
ground ray and gap inequality, construct a four-qutrit ground state with
strictly positive cut entropy, and prove that the excluded `q = 1` dimension
has a uniform entropy bound with coefficient zero.

These are unrestricted global operators. Neither leaf supplies a decomposition
into onsite and nearest-neighbor terms, nor asserts a nonlocality theorem.
The original `UniformAreaLaw` target and every existing file are unchanged.
The new obstruction does not refute that target's stronger grid-local claim.

## Ownership and source identity

The branch starts from explicitly authorized reviewed predecessor
`57b362dec1e2f0fe4d8bc630ff4345a5538aa4b2`, the submitted qudit-area task
`codex-grid-qudit-area-2026-11-03`. That predecessor supplies the actual
fixed-q entropy witness. No dependency merge was performed.

Owned paths are the two new Lean leaves and this task's META directory only.
The exact final source hashes are:

- `PhysProof/Physics/Quantum/GridParentHamiltonian.lean`:
  `5f91617fdb08809c7abf8db264460606581fa672c95d10c97dd3425c27085413`.
- `PhysProof/Targets/GridGapOnlyAreaObstruction.lean`:
  `05dc339c2c8f968139707b2355b35efceeecf8472aaf9bb7f37ed322a6083a98`.

The route for both new paths selected the same manuals previously read in this
collaboration; their identical hashes were verified in this worktree and are
recorded in `validation.json`. Existing product/conjugation ground-state APIs
and Mathlib rank-one, phase and projection APIs were inspected before drafting;
no existing generic parent-Hamiltonian theorem was found.

## Validation and retained attempts

The final command ran in the claimed private worktree with explicit worker
identity, no assigned session, and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridGapOnlyAreaObstruction
```

`build-attempt-4.log`: exit zero, 18,338 jobs completed; own physics leaf 6.3
seconds and target leaf 3.3 seconds. Both source files have zero own warnings
or errors. All 14 named exports carry accepted `assert_pure_kernel` guards.
Five explicit axiom reports contain only `propext`, `Classical.choice`, and
`Quot.sound`. There are no new admissions or axioms.

Every compiled attempt retains exact source bytes for both leaves and its
complete log and exit code. Failed logs are losslessly gzip-compressed with
uncompressed hashes retained in `validation.json`; the final log is plain text.

1. Attempt 1 failed on matrix dot-product commutation, recursive extensionality,
   the `ComplexOrder` scope, complex conjugation simplification, and an omitted
   explicit inner-product scalar field. Guards correctly rejected the resulting
   incomplete elaborations.
2. Attempt 2 fixed those issues but still failed to normalize the real part of
   a complex squared-norm cast in the expectation identity.
3. Attempt 3 replaced that cast expression, but the generic real-part lemma
   still needed its scalar field fixed explicitly.
4. Attempt 4 supplied the explicitly typed complex self-inner-product identity.
   Both complete leaves and all controls passed without changing any theorem
   conclusion or assuming any unproved result.

The parent seeded a private cache from the stable qudit-area worktree and ran
`setup-worktree`. `.lake` and `.lake/build` are not symlinks, and sampled
`AssertPureKernel.olean` source/destination inodes differ. Dependency traces
with older paths are historical cache replay; the two actual leaf compiler
commands name this exact worktree. This is an incremental targeted local build,
not an independent clean replay, external-kernel verification, full repository
integration build, or publication result.

## Review

The parent and `/root/half_cut` independently reviewed the entire final source
pair at the hashes above and observed the final author build log: PASS, no
actionable findings. They checked actual action and energy identities, phase
uniqueness, the all-vector gap inequality, the global operator-norm semantics,
fixed-q/all-real-C quantifiers, shared entropy/MI witness and the dimension-one
and genuine-excitation controls. A second worker review follows below before
handoff. Evidence grade is independent source review plus observation of the
author's local build; no independent compiler replay is claimed.

Final second-worker review: `/root/loop_review` re-read the final expectation
helper and the complete first-attempt-to-final source diff, confirmed the
unchanged target, and observed the final author log at both frozen hashes:
PASS, no actionable findings. It specifically checked the added gap-two
rejection and the distinction between the algebraic gap inequality and the
normalized unique-ground theorem. This completes the final independent source
reviews without claiming an independent compiler replay.
