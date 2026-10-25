# Exact Holevo saturation for finite quantum records

Author: Codex quantum Holevo saturation worker. Assigned session 1015. Task: `finite-quantum-holevo-saturation-2026-10-25`.

The new leaf proves, for actual finite density matrices and every probability prior, that cq mutual information is the actual Holevo expression `S(mean) − ∑ pᵢ S(ρᵢ)`, is at most the pointer entropy, and attains that entropy exactly when distinct active density matrices have orthogonal supports. By the previously earned POVM theorem, this is also exactly the existence of a finite Born-rule POVM with weighted success one. Singular states and zero weights require no exception or full-rank assumption.

The actual three-fragment fixed-pointer SBS equivalence now uses the three information saturations and zero full conditional correlation. Actual partial-trace and basis-permutation identities connect the fragment ensembles to the reduced cq density matrices. Under saturation, the actual product-of-marginals reference is SBS and its half-trace-norm distance is at most `sqrt(C)`. The logarithms are natural. The sharper `sqrt(C/2)` estimate is not claimed.

## Proof and specification boundaries

A spectral purification has the actual ensemble mean and a Gram state as its marginals. Its diagonal is the genuine distribution `pᵢ λᵢₖ`. Positivity earns the required support inclusion even at zero probabilities. The proved Umegaki entropy gap against that diagonal implies equality precisely when the Gram matrix is diagonal. The squared Hilbert–Schmidt mass of each off-label Gram block is `pᵢ pⱼ ⟪ρᵢ,ρⱼ⟫`, so diagonality is exactly active support orthogonality, independent of eigenbasis choices and degeneracies. A separate flagged purification earns actual cq entropy. Neither proof uses an admitted quantum entropy-of-mixture identity, DPI, joint convexity, or the contaminated upstream `qRelativeEnt` definition.

Saturation means `χ = H(pointer)`. It is distinct from accessible information attaining `χ`. The source does not prove approximate-saturation stability, optimize the pointer basis, infer cq form for an arbitrary joint state, or prove an infinite-dimensional result. Full conditional independence is still required separately from local saturation or pairwise conditional independence.

Original `strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS` remains an opaque source assumption. Its historical session-82 success journal entry is not a proof of the current opaque proposition. The original `StrongQuantumDarwinism.low_discord` field is another mutual-information lower bound, not a content-bearing proved discord characterization. All original files and predicates are preserved. This is a new model theorem and semantic bridge, with **zero new axioms and zero retired axioms**; it does not silently migrate the original specification.

## Concrete controls

- Three uniform positive labels carry genuinely mixed singular states and attain `log 3`; the corresponding three-fragment ensemble has full correlation zero and is SBS.
- Two fair mixed qubit records, each with determinant `3/16`, fail to commute and have information strictly between `0` and `log 2`.
- An inactive third label duplicates an active state while saturation remains valid.
- Identical active records have information zero, positive pointer entropy, and no weighted perfect POVM.
- A deterministic pointer has both information and entropy zero for arbitrary unused conditional states.
- An inactive Bell block retains positive full correlation and overlapping local support, without affecting the actual weighted criterion.
- The actual parity cq matrix has all three local saturations and every conditional pair product, yet full correlation `(1/2) log 2 > 0` and no SBS. This preserves the known pairwise-independence correction rather than treating it as a new discovery.

The correction context is inherited from the prior reports: Feller et al., [arXiv:2101.09186](https://arxiv.org/abs/2101.09186), and Le–Olaya-Castro's reply, [arXiv:2101.10756](https://arxiv.org/abs/2101.10756). This leaf's theorem is a finite actual-density-matrix construction; it is not a fresh claim about the full scope of either paper or a proof of the original opaque axiom.

## Validation and reproducibility

Exact reviewed predecessor: `71a9f98e71f5063873c1607ab201412356ed8eec`. A single managed worktree request completed as operation `e94cd1f0-aa8c-4baa-9910-d7af5fe54c76`. The owned source and this META directory were atomically claimed before writes. Root remains the only integrator.

Final source: 721 lines, SHA-256 `a548556b0b44b2e8f8e10d2be565f6ec885c76946ff468bef08ebf9fcf53b811`. Final targeted wrapper build14 passed **8328 jobs**, with the new module taking **22 seconds**, **zero own warnings/errors**, **56 strict standard-only guards** (all 53 new declarations plus three imported purification/entropy APIs) and **16 explicit standard-only axiom closures**. No direct axiom or admission tokens occur in the leaf.

```sh
env PHYSPROOF_AGENT='Codex quantum Holevo saturation worker' \
  PHYSPROOF_INVESTIGATION_ID=finite-quantum-holevo-saturation-2026-10-25 \
  PHYSPROOF_SESSION_ID=1015 PHYSPROOF_COORDINATION_ROLE=worker \
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 LAKE_QUIET=1 \
  taskset -c 18-19 bash scripts/lake-build.sh \
  PhysProof.Foundations.QuantumDarwinism.FiniteQuantumHolevoSaturation
```

The 14 source snapshots and full raw logs, including 11 failed attempts, remain in `/home/mischa/.codex/task-artifacts/finite-quantum-holevo-saturation-2026-10-25/`; every hash is recorded in `validation.json`. Failures concerned elaboration, finite-sum simplification, coercions and adapter orientation; none were hidden by weakening the intended endpoints. Builds11–14 use explicit CPU affinity18–19. Earlier attempts only set `LEAN_NUM_THREADS=2`, which did not establish a cap on the compiler's internal pool.

Private `.lake` artifacts were reflink-copied from the exact reviewed approximation worktree after checking 2289 tracked source/config hashes. Those hashes were checked again after final validation. The toolchain, manifest, lakefile and wrapper hashes match the donor; a representative olean has a distinct inode. This is an incremental private-cache build, **not** an independent clean or multi-kernel replay. The raw final log replays **five inherited native compiler PANIC diagnostics from `QuantumInfo.Finite.CPTPMap.CPTP`**, 99 imported warnings and 19 imported `sorry` diagnostics. These are preserved and located in `imported-diagnostics.json`; they are separate from the new leaf's standard-only named closures. No foreign dependency was edited or rebuilt to hide them.

Independent helper `/root/triage_other/quantum_entropy_support_audit` reviewed all 721 lines at the exact final hash and reported PASS with no substantive mathematical or scope issue. The reviewer also read the relevant upstream purification and pure-partial entropy proofs. `independent-review.json` records this as a source/math/static review, without claiming another build or kernel replay.

Nine scoped honesty scanners ran. Eight found no issues. The conjunct scanner reports one weak syntactic overlap between the `log 3` control and its three-fragment saturation instantiation; that overlap is intentional, and neither conjunct is advertised as logically independent. The three separate fragment conditions have no all-but-one independence witnesses in this one-file scan, which is recorded as an evidence gap rather than a theorem defect. All raw advisory output is retained in `honesty.json`.

`preserved-interface-audit.json` rechecks the inherited 103-row inventory's 45 original source files against the exact base. This proves preservation, not a fresh mathematical audit of all 103 assumptions. No source outside the two owned paths changed. No global lifecycle, main merge, canonical report emission, deployment or publication was performed. Root must independently review and integrate the fixed submission before any landed/public claim.
