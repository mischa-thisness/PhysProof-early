> November 1 followup: this document retains the earlier implementation attempt.
> Current count/binding semantics and owner-application commands are in
> `../six-lens-followup/README.md` and `../six-lens-followup/lane-a/API.md`.
> Extract owner proposals from the new fixed signed submission and verify their
> recorded hashes. Do not use mutable worker-checkout paths in the old commands.

# Census evidence hardening (lane A)

Task: `honesty-evidence-2026-10-31`, Codex worker, isolated worktree based on
`8662eb646037bcf304b973d225dbe65f7fb7b19a`. This lane changes only the three
census/classification consumers, the new `_honesty_binding.py` helper, their
owned tests and this evidence directory. It does not change Lean theorem
statements, research admissions, main, registry state or installed hooks.

## Contract

`scripts/axiom-closure-census.py:census_status(census, pure, root=...)` is the
read-only consumer API. Omitting an argument reads its normal on-disk sibling;
explicit `None` means missing evidence and does not fall back to another file.
It returns `current`, `status` (`current` or `unverified`), `reasons`, `generated`,
`binding`, `binding_sha256`, and `coverage`. On-disk calls also return the paths
and hashes of the bytes actually read; explicit payloads have null disk paths.
No query, cache regeneration, build or repair happens in this API.

The binding contains actual file SHA-256 inventories of production sources,
pins, dependency Lean sources/configuration and compiled proof artifacts,
project compiled proof artifacts, toolchain proof artifacts and dynamic runtime
libraries, Lean/Lake executables, and census instrumentation. The effective Lean
version must match `lean-toolchain`. Dependencies must resolve to the manifest's
Git revisions. An unused tooling dependency can have an explicitly empty
compiled-artifact inventory; required imports must still load successfully.
`source.commit` and `source.tree` identify HEAD; `source.worktree_matches_head`
separately says whether the production sources and pins match it.

The versioned query (`declaring-module-v2-all-constants`) imports `PhysProof`
at private visibility and walks every compiled project constant, including
private and compiler-generated internal constants. The imported module set must
exactly equal the production source module inventory, including zero-declaration
modules. Row totals, names, per-module counts, extra-axiom carriers and pure
module mappings must agree. The siblings share a hash of their combined payloads.
Before/after inventories reject moving inputs. Missing, malformed, legacy,
empty, partial or mixed-generation evidence is unverified.

`pure_names` remains a flat compatibility list; `pure_modules` provides the
exact declaring module. The historical `impure[name].axioms` field contains
**extra** axioms beyond `propext`, `Classical.choice` and `Quot.sound`, not the
complete closure. `declaration_evidence(...)` therefore returns
`extra_axioms`, `axiom_policy`, and `axioms: null`. Standard-only does not mean
axiom-free. Missing exact names are unknown.

## Classifier and report consumers

The classifier preserves `proof_kind`, adds `proof_form_kind`, and preserves
its raw taxonomy in `counts` and `proof_form_counts`. These are source-form
classifications and may include old closure refinements when evidence is stale;
they are not certification. Per-entry `proof_evidence_status` and
`proof_evidence_extra_axioms` report the current module-qualified closure or
explicitly unverified evidence. Ambiguous short names are not resolved by
choosing the shortest match or a declaration from another module.

`headline_done` is now the numeric subset with current, uniquely matched census
evidence and no `sorryAx`. It still permits disclosed nonstandard axioms, which
preserves specified/axiom-discharged research work tracking. It is **not** strict
selected-kernel or reviewed scientific certification. `honest_genuine_count`
counts only raw genuine entries with a standard-only closure. Both are qualified
subsets, not evidence that an absent census proves zero completed theorems.

Display consumers should use nullable `confirmed_headline_done` and
`confirmed_genuine_count`, plus `counts_complete` and `evidence_status`.
When evidence is absent or partial, render **Unknown**, not a misleading zero.
The numeric compatibility fields exclude unverified entries; their raw number
is retained in `proof_form_headline_done` and `unverified_done_count`. Research
entry status, source statements and admissions remain intact.

The genuine-closure report emits `unknown` and `evidence_status: unverified`
for every affected entry when the pair is invalid. It cannot label those entries
pure. The dashboard owner's separate mtime-only freshness contract remains a
legacy display predicate pending its owned consumer migration. A regression
control explicitly demonstrates that its success is not strict census validity.

## Validation and limits

The fixture suites exercise actual temporary Git/source/artifact bytes, with
fake toolchain discovery and explicitly fake compiler artifacts. They cover
same-mtime source/root edits, artifact transplants, changed dependencies and
pins/toolchain, omitted root/zero-declaration modules, missing/corrupt/mixed
siblings, empty census, truncated/duplicate query rows, a valid content pair,
unknown consumer counts and exact module name resolution. Fixture success does
not claim Lean compilation. Production query attempts and their outcomes are
retained separately; failed attempts are not replaced by later receipts.

Hashes establish stable content, **not source-to-artifact correspondence**.
The census imports existing artifacts with inspection trust, not independent
kernel replay. Release certification must separately validate its private rebuild
receipt, named theorem scope and required external checker acceptance. The
inventory and census receipt also assume an authentic, reviewed producer;
self-hashes are not signatures.

Owned-output invocation after a suitable build:

```sh
python3 scripts/axiom-closure-census.py --output-dir META/honesty-evidence-2026-10-31/census/generated --force --publish-mode
python3 scripts/axiom-closure-census.py --output-dir META/honesty-evidence-2026-10-31/census/generated --status
```

Neither command should be redirected to a foreign checkout's canonical stores.
The retained `validate-production.py` takes the shared build lock and invokes
only the read-only query over the existing private cache; it is a bounded
validation runner, not a replacement lifecycle or build loop.

## Final observations

The three Python suites pass **67 controls** (33 cache, 27 content/consumer,
7 root-module). Syntax and diff-whitespace checks pass. Exact commands, return
codes, source hashes and log hashes are in `validation-final.json`.

The actual Lean query compiled and ran at private import visibility, returning
**62,475 declarations over exactly 1,061 source modules**: 61,901 with no extra
axioms and 574 with extra axioms. `production-attempt-3/receipt.json` records
unchanged before/after content and consistent siblings. It nevertheless reports
**`strict_current: false`**: all 1,061 checked-out source files are newer than the
copied `.ilean` files. This honest refusal is preserved. No timestamps were
changed and no duplicate cold build was run just to make this worker green.
The final combined candidate's private fresh build must establish correspondence
and produce its own current census.

Attempt 1 refused an unused tooling dependency's empty compiled inventory; that
precondition was corrected. Attempt 2 exposed a generated Lean layout error;
the retained debug commands show the error and then the successful corrected
query. Attempt 3 predates the final HEAD-byte check; its exact helper, census
instrument and runner are retained beside an additive qualification. Its old
`worktree_matches_head` field was an index observation, not source-to-commit
proof. The final helper now compares actual blob bytes and exact path sets,
including controls against Git assume-unchanged flags and source symlinks.
Consequently attempt 3 must not be presented as a current final-helper receipt
or release certificate. The verified compiled-query count remains an observation
of its recorded cache and source inventory.
