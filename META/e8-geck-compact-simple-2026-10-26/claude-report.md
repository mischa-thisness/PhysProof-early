# Claude worker review: E8 compact-simple bundle

The leaf `PhysProof/Algebra/LieGroup/E8GeckCompactSimple.lean` (87 lines) gives the constructed compact E8 automorphism identity component an instance of the unchanged `CompactSimpleLieGroup` class. The carrier's topology and group are the inherited ones. All seven class fields are proved, and no original E8 axiom is used.

Headline declarations:
- `Carrier`: an abbreviation for `IdentityAut`, the identity component of the Lie-bracket-preserving units of `Space →L[ℝ] Space`.
- `noSmallSubgroups`: some neighbourhood of 1 contains no nontrivial subgroup. It comes from the faithful continuous operator homomorphism.
- `compactSimple`: the instance. It supplies topGroup, compact, connected, t2, non_abelian, simple and noSmallSubgroups.
- `normal_control`: every normal subgroup is ⊥ or ⊤, with no closedness or connectedness premise. It restates `normal_subgroup_dichotomy`.
- `center_control`: the center is ⊥. It restates `center_eq_bot`.
- `motion_control`: an actual exponential moves a specific Cartan vector. It is stated on `Aut`, not on `Carrier`.
- `identity_neighborhood_control`: the trivial subgroup is not open.
- `abelian_excluded`: no commutative group satisfies the class. This is a negative control on the interface, not on `Carrier`.

## Codex versus Claude

Codex wrote the leaf and every record in this folder. Its draft (`codex-original.lean`) has sha256 b413d3ace7b3b3f28bc5f8d257b3a84c173dbb4c31aac81144deb1f50eb70863. The final source has the same sha256, b413d3ace7b3b3f28bc5f8d257b3a84c173dbb4c31aac81144deb1f50eb70863. Claude changed no source line and no Codex META file. `sha256sum -c codex-meta-manifest.txt` passes 14/14. Claude's work was rebuilding, reviewing, and adding three things: this report, `claude-validation.json` and `claude-attempts/`.

## Validation

- Six receipted builds, all exiting 0 with "Build completed successfully (8305 jobs)". The final one is attempt 6: fresh, 8.02 s, head 5f6b91c76. Its source sha256 equals the current file.
- Every log has the same counts: 0 own warnings or errors, 0 PANIC, 304 warning lines (all inherited), and two of those are the inherited `sorry` warnings at Connection.lean:1598 and 1620. The leaf emits 11 info messages, 4 from `#check` and 7 from `#print axioms`. Codex's phrase "0 own diagnostics" means 0 own warnings or errors.
- There are 8 `assert_pure_kernel` guards, one per new declaration, and none fails. All 7 `#print axioms` lines give [propext, Classical.choice, Quot.sound]. `Carrier` has no `#print axioms` line, but a review probe's `collectAxioms` gives the same three for it.
- Attempt 1 was not fresh: Lake replayed the leaf, and the replayed trace names the Codex worktree. In attempts 2-6 only the leaf was re-elaborated, and the other 8304 jobs were replayed from cache.

## Adversarial review

The verification reached status "verified" after 3 rounds of four lenses (honesty, kernel, preservation, interface). In round 1 the kernel reviewer and in round 2 the honesty reviewer were lost to an API error, so each of those rounds had three verdicts; round 3 had all four. All ten returned verdicts were "not refuted" with zero blocking issues: round 1 preservation, honesty and interface; round 2 preservation, kernel and interface; round 3 interface, preservation, kernel and honesty. (Orchestrator correction: the worker that wrote this file received a truncated copy of the round results, so this paragraph was filled in from the workflow journal.)

Non-blocking issues and how each was handled:
- Four controls re-export predecessor theorems. Only Carrier, noSmallSubgroups, compactSimple and abelian_excluded are new wiring. Disclosed here; no source change.
- `motion_control` is stated on Aut and `abelian_excluded` tests the interface, so neither controls `Carrier` on its own. Disclosed.
- `noSmallSubgroups` has the same name as `E8GeckCompactAutomorphism.noSmallSubgroups`, which the file opens. Disclosed; it is kept so that Codex's declarations stay unchanged.
- The module is not imported by the root `PhysProof.lean` and is not listed in ARCHITECTURE.md. The integrator is asked to add both.
- Commit 5f6b91c76 is titled "unfinished draft", but the leaf builds. Noted; the commit is left as it is.
- outcome.json says only an interface migration remains before the SOConnectivity E8 axioms can be replaced. That understates the gap: the original E₈ docstring also promises a 248-dimensional manifold and the E8 Dynkin type. Kept as a limit.

What the review probes showed:
- `assert_pure_kernel` rejects a planted axiom, `sorryAx`, and a fake instance resting on an axiom.
- The same group with the discrete topology is proved not to be `CompactSimpleLieGroup`.
- The environment has no `PhysProof.E₈`, and the closures contain no SOConnectivity constants and no `LieAlgebraOf`.
- The four detectors (axiom-discharge, conditional-form, exfalso-vacuous, unused-hypothesis) found nothing on the leaf in either Claude run. In mutant set A, however, three of them missed their planted case. A zero from these detectors is therefore weak evidence.

## Honest limits

- Codex's limits still hold:
  - There is no `LieAlgebraOf` identification, no manifold dimension and no global exponential injectivity.
  - No original E8 axiom is changed or retired.
  - The evidence comes from a private incremental build, not a cache-free replay.
  - The session-record check fails because the 1025 capsule is missing.
- New limits:
  - The leaf depends on an unintegrated chain: base 8255a9c9d is not an ancestor of main, and the exponential, local-slice and group-simplicity tasks are submitted but not integrated.
  - Root-keyed scans do not cover the leaf until it is imported.
  - The inherited Connection admissions are in the import graph, although no guarded declaration uses them.

## Not delivered

These were not delivered:
- `LieAlgebraOf` identification
- a 248-dimension tangent-space claim
- fixed-time global exponential injectivity
- SOConnectivity carrier migration or axiom retirement
- connectedness of the full automorphism group
- an independent cache-free replay
- the root import and ARCHITECTURE entry
- signed submission, integration and publication
- the session 1025 capsule

## Stage

This is a worker branch only (`claude/e8-geck-compact-simple-2026-10-26`). It is not integrated and not published. The orchestrator commits. The root import in `PhysProof.lean` is requested from the integrator and was not made here.
