# Lean 4.36 spectral undecidability compatibility port

The full `PhysProof.Targets.SpectralGapUndecidability` target passes on `leanprover/lean4:v4.36.0-rc1`: 7,089 jobs, 13.478 seconds, exit 0, with all 912 source/configuration fingerprints unchanged. All 42 existing guards pass, including the 24 `assert_pure_kernel` checks on the finite-lattice decision chain. This is a cached complete target compilation, not a whole-project build or multi-kernel certificate.

Eight proof-site edits resolve function identity/currying, matrix alias and dimension elaboration, scalar casts, and pointwise matrix operations. The non-Hermitian interaction control uses `Matrix.IsHermitian.apply` at the same (0,1) entry. The original finite matrix and all Hamiltonian/computability definitions remain unchanged. The source audit preserves all 82 declaration headers, 26 data declaration bodies, 42 guards, imports, options and scope controls. Three existing axioms remain unchanged; no sorry, admit, unsafe, partial, native_decide or noncomputable escape was introduced.

## Ownership and dependency

Author: Codex spectral undecidability compatibility worker. Investigation: `lean436-spectral-undecidability-2026-10-24`; no session assigned. Parent `/root/kernel_semantics` authorized only the target source and this META directory. Seats and registry were inspected before acquiring the exact atomic claim. Core and routed proof documents were unchanged from the already-read predecessor. Worktree: `/home/mischa/.codex/worktrees/lean436-spectral-undecidability/PhysProof`; branch: `codex/lean436-spectral-undecidability-2026-10-24`; reviewed base: `313fa34f7597c0f6667aa07c68a3831653e282de`. The registry dependency is `lean436-scan-structure-2026-10-24`, whose signed `dfdeb69d179cd437537346b84dd3f65dfe8a30ca` is integrated in the base.

The app worktree creation call timed out without an operation ID. After confirming that it had not created a checkout, ordinary `git worktree add` created the isolated branch at the exact authorized base. No other seat was modified. The combined checkout remained read-only while its full64 build ran. No lifecycle, session allocation, main integration or publication was performed.

## Reproduction and evidence

The private preview was seeded with worker source/configuration and a reflink copy of the completed private ScanStructure donor `/home/mischa/.codex/worktrees/lean436-scan-structure/PhysProof/.lake/preview/.lake`. All ten package checkouts are clean at the current manifest revisions. The four project source differences between the base and that donor are outside this target's actual import closure. No writable cache sharing occurs.

Build01 freshly reproduced the eight direct failures and their guard cascades in 22.573 seconds. Build02 fixed seven direct failures and left the matrix control proof. Build03 showed that explicit scalar-cast normalization and definitional proof transports were still necessary; its unsuccessful cleanup is retained as historical evidence. Build04 passes the full actual target. Every invocation used the absolute owned `scripts/lake-build.sh` with private-preview cwd, explicit agent/investigation and Lean toolchain, `LAKE_NO_EMIT=1`, no session ID, and normal wrapper locking. The receipts record exact commands and before/after source identities.

The actual target setup includes 3,536 imported modules and 17,568 imported artifacts. Of these, 17,563 artifacts match the completed donor byte-for-byte. Lake normally rebuilt five missing `.olean` files (ItFromBit, GapCorrectness, FiniteMatrixGap, EncodedGaussianMatrix and FiniteGapMesh). All 28 project dependency sources match donor and worker; target plus imports give 29 worker/private source identities. All 3,508 package source files match the donor and clean package pins. The 4,433 original ScanStructure import artifacts match donor and private copies unchanged. QuantumInfo is absent from this target's closure. The expensive Scan native checks were reused, not reevaluated.

The initial cache-preflight script had a path extraction error and recorded zero artifacts. `cache-artifact-binding.json` explicitly corrects that comparison after the baseline started, without asserting a pre-build artifact comparison. Its 4,433 matching artifacts were independently checked again after the successful target build. Source/configuration and package-pin comparisons were recorded before the baseline.

Independent source review by `/root/kernel_semantics` passed at source SHA256 `47b589eb8beef89688e159e04d19ca31ecbc5757bfad256d7dfca11b8d703852`, exact patch SHA256 `a3cc2da54bf73d97228607dc01fdb88d39dd2ff79381be5791f1fcf9258e3ea6`. The reviewer separately inspected and rehashed the worker's passing receipt and log without executing Lean. Attribution is in `independent-source-review.json`; detailed preservation and import identity are in `preservation.json` and `validation.json`.

## Handoff

This submission supplies a signed scoped proof port and exact target evidence. Integration, final whole-project build, strict checker certification and publication remain separate coordinator responsibilities. The module's original model axioms and imported native-evaluation trust are unchanged.
