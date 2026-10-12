# U4 activated Wilson finite-cylinder submission

Task: `m2-u4-domination-2026-10-12`. Worker: `Codex activation-domination proof worker`. Investigation: `m2-u4-domination-2026-10-12`. Git author: `mischa <github+mischa@thisness.us>`.

The proof build and signed source commit completed before session assignment. No session was borrowed from `.session-number`; all worker builds explicitly unset `PHYSPROOF_SESSION_ID` and used `LAKE_NO_EMIT=1`. The coordinator subsequently assigned session **940** explicitly. Evidence commit, branch push and submission use that assignment; earlier validation remains an unassigned investigation receipt. The initial claim retains null session metadata because it preceded assignment.

Branch: `codex/m2-u4-activated-domination`. Deliberate reviewed dependency base: `0588314e7f16b6ea5715821c46eae2223cd4c31b`, containing U3, its root import and the integrator's passed full build. Source commit: `0aafb2f3caf5602a78449ee2b0641a25da3d5294` (normal hooks, good signature). Source SHA256: `cef012eb747e1980036829998364e51e942b4e65764197fe57b8584c5170e0ee`. The evidence commit is metadata/logs only; the exact submitted tip is recorded by the coordination registry.

## Result

For the actual U3 `activatedJoint P β` and `β ≥ 0`, put `q = activationBound β = 1 - exp(-2β)`. The following declarations establish:

- `activatedJoint_single_plaquette`: for `p ∈ P`, valid mark `A` with `p ∉ A.val`, and any measurable link event `S`, the mass of `(S, insert p A)` is at most `ofReal q` times the sum of the `(S, A)` and `(S, insert p A)` fiber masses. This fixes every outside label and includes zero total mass.
- `activatedJoint_prescribed_cylinder`: for `R ⊆ P` and `B ⊆ P \ R`, the mass of `S × {A | A.val \ R = B ∧ R ⊆ A.val}` is at most `(ofReal q)^R.card` times the mass of `S × {A | A.val \ R = B}`.
- `activatedJoint_prescribed_links`: retaining any measurable `S`, the mass of `S × {A | R ⊆ A.val}` is at most `(ofReal q)^R.card` times the mass of `S × univ`.
- `activatedJoint_prescribed`: the unconditional prescribed-set mass is at most `(ofReal q)^R.card`.

The proof uses the actual plaquette action interval `[0,2]`, multiplies the scalar activity bound, exactly reindexes finite subsets, and integrates the resulting density inequalities against Haar with U3's common normalization. It assumes no independence of integrated activation marks.

## Controls and validation

Named controls prove zero conditioning mass implies zero selected mass; at β=0 any nonempty prescribed set has mass zero; empty R has event mass one (including empty P). Inline examples cover empty S, the actual SU2 Fin8 anchor identity/center-flip scalar values, repeated anchor labels producing exponent one, and two concrete distinct four-edge anchors producing exponent two. Distinctness uses kernel `decide`, never `native_decide`. Pointwise SU2 values make no positive-Haar-mass claim.

Command (wrapper only):

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT='Codex activation-domination proof worker' PHYSPROOF_INVESTIGATION_ID=m2-u4-domination-2026-10-12 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-u4-domination-2026-10-12/build-04.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedDomination
```

Final output: `Build completed successfully (3297 jobs).` Exit: **0**. The target had no own warnings. All **25 pure-kernel guards** and **7 no-sorry guards** pass. The four printed main/control closures are exactly `[propext, Classical.choice, Quot.sound]`. No source edits followed this build. Logs/source hashes for failed attempts01–03 are retained alongside passed attempt04; identical console duplicates were removed, preserving the complete wrapper logs. `git diff --check` passed. Independent full-source read-only review passed at this exact source hash; see `review.md`.

The signed source commit's normal hooks passed gitleaks and bound-widening checks. Its `.sorry-db` guard reported the expected catalogue drift from the added module, explicitly without modifying the catalogue. Regeneration belongs to the integrator.

## Preserved scope and integration

Owned source: `PhysProof/Physics/QFT/Constructive/WilsonActivatedDomination.lean`. Owned evidence: `META/m2-u4-domination-2026-10-12`. All pre-existing Lean files and public statements remain unchanged. No root import, canonical store, lifecycle, deployment or main branch edits were performed by this worker.

Requested root import: `import PhysProof.Physics.QFT.Constructive.WilsonActivatedDomination`. The integrator should merge only the registry's fixed submitted SHA and perform the combined full build, store refresh and applicable smoke/lifecycle/publication checks.

These are finite-cylinder/prescribed-set probability estimates. General stochastic domination for all increasing events, two-copy link-and-mark swapping, covariance comparison, correlation decay and any mass-gap result remain later work. A worker targeted build and branch submission are separate from integration and publication. Preserve the branch/worktree.
