# Independent integration-evidence review

Exact reviewed commit: `4f5c5ada31397ffb2759011d7d7f790deed67be8`. This retains the completed read-only review and reproduces its bounded Git-object/hash checks. The only new writes are these review artifacts in the parent-owned acceptance task. No Lean build, test suite, registry, mailbox, remote, production edit, or additional proof-semantic review was performed by this reviewer.

**High: the original integration receipt does not establish exact-source validation.** `META/gemini-integrate-2026-11-01/receipt.json` contains narrative success strings, but no build-source SHA/tree, argv/cwd, exit record, log path/hash, or source/artifact inventory. Its directory contains only that receipt and README. Its reported 20,519-job/1,116-module build is an integrator assertion in this artifact, not an independently inspectable exact-commit build receipt. The final commit changes only those records and `.conclusion-defeq-report.json`; production source is identical to parent `71152b1913054a4a9bc83f7c4b17dfbd4bf3582d`. That equivalence does not supply the missing predecessor build binding. Fresh selected-kernel acceptance and release admission are also not established by this receipt.

**Medium: the original test total is stale; a distinct later run now supplies offline-test evidence.** The exact candidate Makefile runs seven complete scripts. Static counts are 52 + 37 + 7 + 23 + 9 + 62 + 20 = **210**, rather than the receipt's 190. The release suite has 62 test methods, ordinary `unittest.main()`, no skip decorators and no custom `load_tests`. This was initially a static finding only. Subsequently the parent ran `make test-proof-evidence` at the exact candidate, exit 0; this reviewer read its retained receipt and output, verified the log hash, observed all seven counts totaling 210, and checked its before/after source hashes against candidate Git objects. That later run is retained in `../offline-controls-attempt-1/`, and is explicitly separate from the original integration receipt. It certifies offline fixtures within the recorded scope; it is not a Lean build or release admission.

**Medium: port evidence requires exact ancestor pointers and qualified preservation language.** The 13 evidence directories in the final manifest are absent from the final tree, but exist at the recorded ancestor heads listed below. Each build receipt records exit 0 at its corresponding Claude predecessor, with a tree hash that matches Git. Each retained `build.log.gz` is expressly filtered: all job lines plus selected message lines. Its decompressed SHA-256 therefore differs from `full_log_sha256`, which names the full raw log not committed in that directory. This is disclosed filtering, not evidence of tampering. `review.json` supplies both compressed/decompressed retained-log hashes and the separately recorded full-log hash/line count. Do not call the filtered file the full hashed log.

Automatic preservation passes for 10 of 13 batches. Spin10, SU2 and Myrheim–Meyer explicitly retain `all_preserved=false`; their manual-review records explain restored Lie-ring instance resolution, polynomial coefficient argument order, and `NoAtoms` to `NullSingletonClass`. These are manual exceptions rather than automatic all-green results. The preservation instrument compares selected module declarations and source headers/guards/tokens, excludes named generated helpers, and uses original-source RC2 probes plus Lean 4.30 pretty-printed types; it is not a whole-project semantic-equivalence or external-kernel certificate. The RC2 original probes can contain elaboration-error sorry placeholders, so those rows must not be mistaken for successful original proofs.

**Material inherited scientific concern: preserve the unresolved conditional scope.** The free-scalar-smearing `review-findings.json` records a critical *suspected unsatisfiable premise* concerning `BoundedCovarianceEstimate`, `hasMassGap_of_bounded_estimate`, and `uniform_covariance_of_bounded`. The retained three-lens report says `confirmed-modulo-density`; the one-particle-density bridge is not formalized. This review neither establishes the conjectured refutation nor resolves the scientific concern. It is inherited, not a demonstrated port regression. Build or statement-preservation success does not discharge it.

**Positive independently checked facts.** All 50 original submitted heads and all 13 final batch heads/Claude predecessors are ancestors of the candidate; every named integration submission is also an ancestor. The ancestry-binding commit `71152b1913054a4a9bc83f7c4b17dfbd4bf3582d` has no tree delta. All 58 distinct module source hashes from the inherited preservation records match the final candidate exactly; the records count 2,453 exported declarations. The earlier read-only review also matched all 50 original heads against the private ancestry review. This retained reproduction derives the task list from the fixed candidate disposition file and does not reread live registry state. No new weakening was established by this bounded evidence audit, which is not a fresh semantic review of every declaration.

**Disposition.** Ancestry and the recorded module-source correspondence are established by this review. The subsequent parent run establishes the stated offline test result. Exact final Lean build certification, fresh selected-kernel acceptance, semantic exception acceptance, and release admission remain separate evidence obligations; inspect their own receipts when supplied.

## Reproduction and artifact binding

From the release-acceptance worktree, the executed retention command was:

```sh
python3 META/release-acceptance-2026-11-01/integration-review/retain-review.py
```

The script refuses to overwrite existing review artifacts. `commands.json` retains every exact Git argv/cwd/exit plus stdout/stderr byte counts and SHA-256 values. All Git source reads use fixed objects. `review.json` contains complete per-batch object descriptors and final-module source hashes. Raw large logs were read and hashed in memory, not duplicated.

| Artifact | SHA-256 |
|---|---|
| `retain-review.py` | `1800b6507e9fceb96a2c1d88a1c7a51b8489776e55e9eda9979c4c6fb9c1f67d` |
| `commands.json` | `ac21a3d33bc54fbb1d75faaff417ab6bc824b18f4539b87c5e450e3df743aae5` |
| `review.json` | `ae43d1a62f313c2ce94b5af8605412ffb1fa3f6f89cb89962de791ba06413658` |
| Parent offline receipt | `d6fd4ced92bef565f7af1fc50bc3999e502b1d3f3f2f11f80fd025f0beac3ed1` |
| Parent offline output | `4cd311da27de27ed9ca313f5f4daf43dc6df6abedaa42436c89e0ae2aa0eda6b` |
| Original integration receipt at candidate | `025d374ba506cb16580a3b611c791a6f9579035cf7ae3ead52205a2fb125685e` |

## Exact ancestor evidence pointers

For each row, the listed directory at the exact commit contains `build-receipt.json`, `build.log.gz`, `preservation-receipt.json`, `review-findings.json`, and the retained dumps/tools. Only the three named exception batches additionally need `manual-review.json` for their non-automatic disposition. Paths are absent at the final candidate; use `git show <head>:<directory>/<file>`.

| Batch | Exact ancestor head | Evidence directory | Automatic preservation |
|---|---|---|---|
| e8 | `bf3665c39ee6e7e8412288254587c12eb2d171cc` | `META/gemini-codex-port-e8-2026-11-01` | true |
| spin10 | `f58c4a9ea62c4a0beb1ae45fd8d0f8ba75f94c48` | `META/gemini-codex-port-spin10-2026-11-01` | false |
| spin10-anomaly-refinement | `a4b3fb22ea5f036151c4aa6457921008e72a73ef` | `META/gemini-codex-port-spin10-anomaly-refinement-2026-11-01` | true |
| su2 | `8a4f64803c6100393ade881e7ef891befed44032` | `META/gemini-codex-port-su2-2026-11-01` | false |
| myrheim-meyer | `a38edf3e9d711762c81a73f5d258b82812cd33f1` | `META/gemini-codex-port-myrheim-meyer-2026-11-01` | false |
| sprinkling-2d-refinement | `14439d8a5e9badd5a67184edc8c4fb6fafc38127` | `META/gemini-codex-port-sprinkling-2d-refinement-2026-11-01` | true |
| poisson-sprinkling | `7dd2d549086e5b4692b0bc94d380bed04cad1101` | `META/gemini-codex-port-poisson-sprinkling-2026-11-01` | true |
| perfect-tensors | `d67f2077136f105339972c9f548fd624b280bcda` | `META/gemini-codex-port-perfect-tensors-2026-11-01` | true |
| quantum-darwinism | `408ed0d454b6804cfed44921cf1c12043e5eaf7b` | `META/gemini-codex-port-quantum-darwinism-2026-11-01` | true |
| singletons | `bf18dfc2af7206a33b96647595b667a9e184ff82` | `META/gemini-codex-port-singletons-2026-11-01` | true |
| free-scalar-locality | `5f27c438198de44168b97290c242b788879c7566` | `META/gemini-codex-port-free-scalar-locality-2026-11-01` | true |
| free-scalar-smearing | `1ce29e9ba093a0234434d53dbc8dd09682c6909f` | `META/gemini-codex-port-free-scalar-smearing-2026-11-01` | true |
| free-scalar-covariance | `cafc669774c51bcc52820d0a5fac3bd80b669cc6` | `META/gemini-codex-port-free-scalar-covariance-2026-11-01` | true |

Direct inspection commands for the manual exceptions and inherited concern:

```sh
git show f58c4a9ea62c4a0beb1ae45fd8d0f8ba75f94c48:META/gemini-codex-port-spin10-2026-11-01/manual-review.json
git show 8a4f64803c6100393ade881e7ef891befed44032:META/gemini-codex-port-su2-2026-11-01/manual-review.json
git show a38edf3e9d711762c81a73f5d258b82812cd33f1:META/gemini-codex-port-myrheim-meyer-2026-11-01/manual-review.json
git show 1ce29e9ba093a0234434d53dbc8dd09682c6909f:META/gemini-codex-port-free-scalar-smearing-2026-11-01/review-findings.json
git show 4f5c5ada31397ffb2759011d7d7f790deed67be8:META/gemini-codex-port-2026-11-01/masgap-verify.json
```

The critical report is a review assertion with an explicitly unformalized bridge, not a newly established Lean counterexample. The final candidate retains the three-lens report directly, while the detailed smearing finding remains accessible at the ancestor above.
