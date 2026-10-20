# Four-axiom cohort validation candidate

Author: Codex axiom cohort validation worker. Investigation: axiom-cohort-validation-2026-10-18. No session number assigned. This branch is an isolated validation candidate for the designated integrator, not a canonical integration or publication.

## Exact source and dependencies

Final tested source commit: `ee5b386b365b58be97f56b097580e02d2aa952d8`.

- Initial fresh fetched main: `ce04cec0d2c67fd1e47cfc973afac5e5072008ef`.
- Reviewed Minlos assembly: `7bed19f3a6c8677ba9519bb4b8a09e48a4cb12b3`.
- Reviewed ScalarField source and evidence: `80a98a2b673b6d7a2f604c71af74a999d9a01e3b`.
- Reviewed SU(n) assembly: `4d0adc23f5163a2e7ac5a59835e8577c6550fe02`.
- Concurrent reviewed main including Claude's paper-route update: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`.

All dependencies entered by ordinary signed local merges. `candidate-inputs.json` records each predecessor, reason, and merge commit. No dependency proof source was edited during assembly. All newly authored changes are evidence under this investigation's claimed META directory. Main and all concurrent checkouts were left untouched.

## Combined Lean validation

The initial combined source `ef6222134e43fb2b194b4e12a2ae1a80bd4945ba` passed the full repository wrapper build: exit 0, 9172 jobs. The root module reported zero errors across 25054 declarations plus 24147 generated declarations, with all six linters passing. This rebuilt the proof modules and substantial downstream clients, including SpecialOrthogonalGroup.

After that build finished, the reviewed concurrent main update was merged. Every one of the 857 recorded Lean/configuration input hashes and the Lean file inventory remained identical. An incremental full wrapper build at the final exact source commit also passed: exit 0, 9172 jobs, the same root-lint results. Each run retained fixed inputs; manifests, source fingerprints, full raw logs, exit/target sidecars and results are preserved. `main-update-input-equivalence.json` separately records why the earlier compilation applies across the dashboard-only main merge.

These are local wrapper builds and recursive proof guards, not an independent clean kernel replay. The SU(n) and Minlos proofs carry their dependency-branch evidence; the ScalarField retirements eliminate two independent assumptions while retaining the other opaque field and representation assumptions. The cohort is not described as a pure-kernel construction of the free scalar field.

## Read-only axiom census

The repository's `axiom-stratification.find_all_axioms()` source scanner was called directly without its report-writing main function. It uses the project's code/comment/string stripping and declaration patterns. The exact base has 131 axiom declarations and the final candidate has 127, with no additions. The removals are exactly:

1. `minlos_extension_axiom`.
2. `freeScalarField_poincareRep_one_axiom`.
3. `freeScalarField_momentum_selfAdjoint_axiom`.
4. `su_n_simply_connected_axiom`.

This is a source declaration census, distinct from transitive kernel closure and semantic independence. `scan-census.py`, `axiom-census.json`, and the complete remaining declaration list preserve the method and results. Canonical axiom/debt/sorry reports were not regenerated. The concurrent main update has no Lean differences, so the same 131 baseline applies to it.

## Dashboard build and browser evidence

The final source tree was exported into an ignored disposable snapshot under this META directory. The normal dashboard build generators ran only there; candidate paper sources and canonical reports stayed unchanged. The first attempt failed because an archive has no historical Git revision lookup. That failure is retained. Separate snapshot Git metadata/index and read-only alternate objects then enabled the normal historical-source checks without touching candidate Git state.

A copied tool cache exposed Wrangler 4.85.0 despite the lockfile requiring 4.94.0. The preliminary server was stopped, and pinned snapshot dashboard dependencies were installed with `npm ci --ignore-scripts`. Final versions match their lockfiles: Wrangler 4.94.0, esbuild 0.25.12, Puppeteer 23.11.1. The final normal bundle build exited 0.

The unchanged smoke runner tested a dedicated local Worker at port 8797 with `--skip-server` and without `--soft`. Result: exit 0, 16 passing assertions, zero hard failures, one soft warning. Dashboard shell/header/content and Atlas rendered; no uncaught page errors occurred. The warning is `VIZ-D3-02`, empty graphic fallback when the test deliberately blocks D3. Screenshots and exact bundle/log hashes are retained. The main screenshot was inspected: the shell, navigation, content and welcome panel are present; intercepted API responses produce fixture/empty counts, not live project counts.

The runner intercepts API and CDN responses. This establishes local code/render behavior, not current live data, remote deployment, GPU rendering, or canonical dashboard count freshness. The snapshot's historical trust receipt correctly remains `verified=false` because that old publication receipt does not cover the current Lean inputs. No verified status was fabricated. The owned local server was stopped after the test.

## Handoff

The final evidence-only commit will be a descendant of the fixed tested source commit above, with no further Lean/dashboard source changes. The designated integrator can inspect this exact candidate and its input manifests, then decide canonical landing, canonical report regeneration, fresh public receipts, synchronization and deployment. None of those publication actions is claimed here. All failed validation attempts are retained alongside successful evidence; normal hooks and signing remain enabled.
