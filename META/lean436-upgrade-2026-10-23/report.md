# Lean 4.36.0-rc1 migration — work in progress

This worker implements Mischa's explicit request to upgrade PhysProof to
`leanprover/lean4:v4.36.0-rc1`. It started from fetched canonical commit
`dd3145b01284f9eedb8b447060609db2d50f29f5` on
`codex/lean436-upgrade-2026-10-23`, in an isolated worktree with private build
artifacts and atomic path claims. No canonical session was reserved. All Lean
builds use `scripts/lake-build.sh` with `LAKE_NO_EMIT=1`.

## Status

**Incomplete.** QuantumInfo now passes all three registered libraries at signed,
public revision `abd2e3686654ea4790e44209f53e0404e7414c1e`
(18,252 jobs). Its earlier nine import-target check passed 18,213 jobs.
The root private snapshot has passing 17-file and 15-file downstream batches;
independent review found their 1,295 declaration headers, trust tokens and
namespace boundaries unchanged. Worker submissions also pass twelve computation
files (6,821 jobs), three analysis files (7,427 jobs), and three geometry/mechanics
files (18,139 jobs). These are targeted local results, not a full upgrade receipt.

The remaining work is downstream compatibility, canonical-frontier integration,
a full combined wrapper build, ordinary replay, and the final source-bound kernel
receipt. Two validation-file drafts pass together (18,149 jobs), but applying them
awaits explicit recovery of a stale Gemini reservation whose worktree and branch
are absent. See `ownership-recovery-evidence.json` and the pending patch.

The first root full build remains diagnostic only. During that run a command was
mistakenly invoked in the root instead of the private preview; it temporarily
changed eight inherited dependency revisions. The exact original manifest and
all eight checkouts were restored. `build06-input-restoration.json` records this
incident. Build06 is not accepted as frozen-input or final validation; final
validation must use the completely assembled candidate. No main integration or
publication is claimed.

## Intended result and preserved scope

The compiler and Mathlib pins move together from the baseline's 4.30 release
candidate to 4.36.0-rc1. QuantumInfo requires a compatible signed public fork
revision and a coherent transitive dependency manifest. The coordination Lean
fixture and active version documentation are updated with the same migration.

Source changes adapt renamed APIs, explicit coercions and function equalities,
instance elaboration, and matrix/path representations. The migration preserves
mathematical statements and existing admissions. SchurHadamard removes names now
provided upstream, while preserving the two original nonassociative identities
under `PhysProof.SchurHadamard`. Fundamental-group proofs use Mathlib's new `End`
wrapper around the same path quotient. The enum derivation in LiveImportHollow
requires a declaration-local elaborator transparency option. The FockSpace port
also uses 43 proof-local transparency options; its signed worker receipt records
the declarations, original errors, and unsuccessful narrower repairs. These
options change elaboration, not kernel acceptance. There is no new project-wide
transparency setting.

`audit-preservation.py` and `preservation.json` compare changed named theorem
headers and trust/guard tokens with the migration base. This lexical check is
supplementary: it does not prove semantic equivalence or complete API stability.
Worker review reports document the representation and namespace exceptions.

## Verification layers

1. Targeted and full wrapper builds establish local compilation and execute
   existing purity/no-sorry assertions. Cached local builds are labelled as such.
2. Bundled environment replay checks eligible project declarations while trusting
   imported environments and permitting existing project/native axioms. Its
   module census includes compiled orphan modules and private module data. It is
   separate from strict certification.
3. Selected theorem certification uses a fresh private source rebuild, an exact
   named export, and all six bundled checkers with the strict axiom policy. The
   committed manifest selects four explicit theorems; it does not certify the
   entire physics library or the truth of its physical modelling assumptions.

Schema-1 selected receipts based on rehashed cache freshness are not sufficient
for source correspondence. A negative control replaced a compiled theorem while
leaving source unchanged and still passed that older procedure. Schema 2 ignores
project/dependency build caches and rebuilds their selected import closure before
export. It records exact source, dependency, toolchain, export and checker hashes.
It trusts the installed compiler/runtime/standard library, recorded build logic
and exporter, and host sandbox implementation. It fails if sandboxing is absent.

The SourceHut manifest requests the same selected verification and retains its
receipt while excluding the large private rebuild tree from the upload archive.
Local validation is not evidence that a hosted CI job or publication succeeded.

## Integration boundary

The canonical repository continued advancing during this migration. A read-only
fetch observed `d51a094084613af61f0ade24dea61fe793e8312c`, 24 commits after the
migration base, including ten changed Lean files. The final combined candidate
must record which canonical revision it incorporates and what was tested.

Signed worker submissions, canonical integration, deployment and public readback
remain separate events. The named integrator owns canonical records and main.
