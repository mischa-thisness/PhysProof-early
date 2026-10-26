# euclidean-spin10-spinor-unitary-2026-10-26: Claude worker report

Leaf: `PhysProof/Algebra/LieGroup/EuclideanSpin10SpinorUnitary.lean` (335 lines, 30 public declarations).
Author: Claude Code worker (Opus 5.5). Branch `claude/euclidean-spin10-spinor-unitary-2026-10-26`,
on Codex's reviewed predecessor 2a22ee00278a1cdd24e32489e82aea29517c4185, with Codex's draft preserved
byte for byte at 949e78f87.

## What the leaf proves
These apply to the predecessor's actual Dirac and chiral actions of `EuclideanSpin.Spin 10`:
- `gamma_hermitian`, `vector_hermitian`: each Clifford generator `gamma i`, and so each real vector action `vector v`, is a Hermitian matrix in the occupation basis.
- `unit_vector_unitary`: a vector with quadratic-form value 1 acts by a unitary matrix.
- `diracMatrix_unitary`, `diracUnitary`: every `g : Spin 10` acts unitarily, which gives a monoid hom into `Matrix.unitaryGroup BasisIndex ℂ` (32 x 32).
- `chiralMatrix_unitary`, `chiralUnitary b`: the same for both 16 x 16 chiral actions, as a monoid hom into `Matrix.unitaryGroup (ChiralIndex b) ℂ`.
- `continuous_diracMatrix/chiralMatrix/diracUnitary/chiralUnitary`: all four maps are continuous for the predecessor's subtype topology.
- `dirac_inner_preserved`, `chiral_inner_preserved`: the form `star v ⬝ᵥ w` is preserved.
- `diracMatrix_minusOne`, `chiralMatrix_minusOne`: `minusOne 0` acts as the matrix `-1`. By `chiralUnitary_nontrivial`, it is not the identity unitary in either chiral action.
- `chiralMatrix_volume`: the volume element acts as `Complex.I • 1` (b = false) or `-Complex.I • 1` (b = true).

## Codex's work and Claude's changes
Codex draft sha256 f9e6dd38209cf13a6c650bea2b9ae457c1b49555f7717687f22f8ee7a05d0242. It did not build.
Final sha256 44b9d2b2d843e25082217e0d335c5bef38b988f3db150e5a5c2a756fbed65585.
All 30 Codex declarations are kept and none was renamed. No statement or definition body changed. Proof-only fixes:
- `open scoped Matrix` added, because the `*ᵥ`/`ᵥ*` notation was out of scope. Explicit `(diracRep g) u` arguments added in `dirac_inner_preserved`.
- `chiralMatrix_minusOne`: `rw [map_neg]` could not match. It now uses `← neg_one_smul`, `map_smul`, `map_one`.
- `chiralUnitary_nontrivial`: Codex cited `chiral_minusOne_nontrivial`, which does not exist. The proof now cites the predecessor's `chiral_minusOne_ne_one`, which has the identical statement, and passes both `toMatrixAlgEquiv'` images to `.injective`.

Claude also added the following. Docstrings were rewritten to state exact claims, and 12 headline theorems gained one. Six inline examples were added (cardinalities 32/16/16, each `gamma i` unitary, an entrywise proof that `minusOne 0` is not the identity, an rfl coercion), bringing the total to 10 with Codex's 4. Five `#print axioms` lines were added, bringing the total to 12 with Codex's 7. The work was resumed from an interrupted earlier Claude worker, whose three edits were kept.

## Validation
Receipts are copied into `claude-attempts/` (.json, .lean, and the .log as gzip -9 -n):
- build-01: incremental, exit 0, 11.26 s, source 8c2bb251 (before docstring polish).
- build-02: --fresh, exit 0, 12.11 s, source 44b9d2b2. This was the implementer's final build. Module elaborated in 9.0 s.
- build-03: --fresh, exit 0, 10.71 s, source 44b9d2b2. Independent rerun by the kernel reviewer. Module elaborated in 7.6 s.

The last receipt is build-03, and its source equals the current file. Every receipt: 8284 jobs, "Build completed successfully". Diagnostics from this file: 13 info (1 `#check`, 12 `#print axioms`), 0 warnings, 0 errors. The 184 warnings in each log come from other modules (SpecialOrthogonalGroup, MatrixLieGroup, SphereCover).
- assert_pure_kernel: 30 guards, exactly one per public declaration. The command throws on any axiom outside propext, Classical.choice and Quot.sound, so all 30 passed.
- #print axioms (12): continuous_chiralUnitary, chiral_inner_preserved, chiralUnitary_nontrivial, continuous_diracUnitary, dirac_inner_preserved, diracMatrix_minusOne, chiralMatrix_minusOne, chiralMatrix_volume, chiralUnitary, gamma_hermitian, diracMatrix_unitary, diracUnitary. Each shows [propext, Classical.choice, Quot.sound]. The implementation summary's "13" was a miscount: the file and logs show 12.
- Grep: no sorry, admit, native_decide, unsafe, implemented_by, extern, opaque or set_option, and no lines over 100 characters.
- Detectors (run with --root on a copy, sha 44b9d2b2): conditional-form scanned 24 theorems and found 0 conditional and 0 tautological. exfalso-vacuous, unused-hypothesis and axiom-discharge each found 0.

## Adversarial review
Round 1 used three lenses (honesty, kernel, preservation). None refuted the leaf and none raised a blocking issue. No earlier rounds exist: META held only Codex's setup.json before this step. Non-blocking issues and their status:
- The verified source is uncommitted on top of 949e78f87. Open: the orchestrator commits, and this record binds that commit to sha 44b9d2b2.
- Root import missing: PhysProof.lean imports neither this module nor its predecessor. Requested from the integrator.
- `flip_eq_iff` collides with Mathlib's `_root_.flip_eq_iff` once the namespace is opened. This is a usability problem, not soundness. It is left as is, because renaming Codex declarations is outside these rules.
- Ten helpers have no docstring. Codex's draft had none either, and nothing misstates. Left as is.
- Two examples are not discriminating controls (Continuous restatements, an rfl coercion). The others are genuine.
- `#print axioms` covers 12 of 30 declarations, but assert_pure_kernel covers all 30.
- --fresh re-elaborated only this module. EuclideanSpin10Spinor was replayed from a hash-matched olean built in worktree euclidean-spin10-spinor-2026-10-26.
- The module docstring drops Codex's word "involution". That word stated a fact, not a limit, and no statement changed.
- Disclosure: the kernel reviewer briefly wrote two lists to /tmp/claude-1000/ and deleted them. No checkout was affected.
- The review probes confirmed that the hypotheses can be satisfied and that removing `star` makes `rawPhase_adjoint` false. They also showed `gamma_hermitian` concerns the conjugate transpose, not the plain transpose. `diracUnitary (minusOne 0) ≠ 1`.

## Honest limits
No irreducibility, branching rule, anomaly cancellation or original-axiom retirement is claimed. The predecessor module and the spinor, anomaly and GUT interfaces are untouched.

## Not delivered
- The root import in PhysProof.lean, which is outside the owned paths.
- Nothing from the planned scope is missing. No new declarations beyond Codex's plan.

## Stage
This is a worker branch only. It is not integrated or published. The PhysProof.lean root import is requested from the integrator.
