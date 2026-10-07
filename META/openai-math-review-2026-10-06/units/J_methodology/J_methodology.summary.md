# J_methodology: what PhysProof can learn from OpenAI's verification and publication methods

Every topic is T1-ACTIONABLE. Details are in `J_methodology.jsonl` (6 topic lines) and `scope_table.jsonl` (235 lines, one per `lean/docs/*.md`).

## Practices worth adopting, ranked by value to PhysProof

**1. Comparator challenge files for the capstones. Autonomy level L2: new tool, Makefile target, close-out wiring. Running it in CI or cron is L3.**
- **What comparator does**:
  - It builds challenge and solution in landrun sandboxes and exports both with lean4export.
  - Every constant reachable from a listed theorem statement must be structurally identical in the two environments.
  - The solution's axiom closure must stay inside `permitted_axioms`.
  - The solution is then replayed in the Lean kernel, and optionally in nanoda.
- **What it adds beyond `#print axioms` and `assert_pure_kernel`:**
  - statement fidelity, checked against a small frozen file (the QRH challenge is 9 lines);
  - checking on exported data, outside the elaborator;
  - a second, independent kernel today;
  - automatic rejection of `native_decide`.
- **Toolchain:** comparator and lean4export both have a `v4.30.0-rc1` tag, so PhysProof's toolchain pin does not need to change.
- **Targets:** `it_from_bit`, `physproof_isAwareRich`, Nelson (`nelson_analytic_vector_ess_self_adjoint_axiom`, a theorem since s918), and `stones_theorem_unconditional`. Set `enable_nanoda: true`.
- **Which checks it strengthens:**
  - It strengthens sig-drift, the axiom-trace and `assert_pure_kernel`, envcheck (a second kernel), and docstring-kind-lint / name-claim-lint (a neutral statement name instead of the `_axiom` suffix).
  - It replaces none of the honest-count detectors.
- **Gaps:**
  - The challenge must copy, or import from trusted modules, every definition the statements use, probably forcing a definitions/proofs split (L2).
  - **Definition holes are not compared by value.** `definitionHoleMatches` checks only name, universe parameters, type and safety. 9 of OpenAI's 405 configs list bodied definitions in `definition_names`. I cross-read one of them (EuclideanFiveColor): it is alpha-equivalent. The other 8 are unverified.
  - PhysProof must never make a witness a hole. For AWARENESS the witness is the content.
- **Counts across all 405 JSON configs:**
  - `enable_nanoda` true in 1 (ArtinParabolicIntersections);
  - no extra permitted axioms anywhere;
  - non-empty `definition_names` in 9.

**2. Cite and port the certified statement, never the manuscript headline (L1).** I classified all 235 scope docs:
- **Overall:** 171 full (70 of these name omissions), 34 sub-result, 26 weaker variant, 4 counterexample-only.
- **Coverage is worst where PhysProof works:** mathematical physics has 7 full out of 17, and probability / statistical mechanics 10 out of 19.
- **The 15 widest gaps:**

| Family | Topic |
|---|---|
| 261 | Anderson |
| 215 | O(3) continuum limit / mass gap |
| 260 | Penrose |
| 143 | Hilbert-16 |
| 157 | Hadwiger |
| 240 | Shelah |
| 263 | ionization |
| 033 | Campana |
| 058 | Kollár–Pardon |
| 194 | Lech |
| 212 | bigeodesics |
| 206 | lattice representation |
| 290 | bicentralizer |
| 312 | homotopy hypothesis |
| 218 | Ising universality |

- **The parallel to PhysProof:**
  - OpenAI's "selected statement" plays the role of PhysProof's declared-level or conditional theorem; the manuscript headline is the `_unconditional` companion.
  - OpenAI records the gap only in prose. PhysProof requires a typed `sorry` companion, and since s706 a separate proposition.
  - Most of OpenAI's gaps are scope gaps (finite volume, special parameters, one direction). These map to the conditional-form/`_unconditional` pair more than to witness depth proper.
  - **Rule for any port** (for example `ClassicalON` as the M2 template): port the challenge statement as a theorem, and add the headline as an `_unconditional` sorry that cites `lean/docs/NNN.md`.

**3. Make quantumInfo reproducible with a checked-in patch (L2).**
- **OpenAI's mechanism:** 23 third-party libraries were lifted to v4.34.1, some from as far back as v4.18 or v4.21. Each patch is checked in and pinned to an exact upstream commit. Before applying, the build checks the commit and origin; after applying, it verifies the patch with a reverse check.
- **PhysProof's current state:** `lakefile.toml:19-48` pins quantumInfo to a fork that is only reachable on the local network.
- **Fix:** pin the public upstream commit and add `patches/quantumInfo-lean430.patch`, applied by a pre-build script. Keep `lakefile.toml`, because an executable lakefile enlarges the trusted base.
- **The same route could unblock Lean4Lean.** Its master branch is now on v4.33.0-rc2, with an `arena-v4.29.0` branch. That makes `Lean4LeanAdapter.lean`'s "no v4.30" premise stale, and PhysProof's toolchain is now the one lagging.
- **Patch hygiene:**
  - Several of OpenAI's "compatibility" patches add whole files of new mathematics (PrimeNumberTheoremAnd 47 files, StrongPNT 8, ClassFieldTheory 52), and at least one fills an upstream `sorry`.
  - If PhysProof patches dependencies, the patches should be compatibility-only and scanned by its detectors. Those detectors currently scan only `PhysProof/**.lean`.

**4. Publish a generated `formalization.yaml` (generator L2; submitting to a registry L3/L4).**
- OpenAI filled only the minimum fields, leaving `fidelity`, `alignment`, axioms, sorry counts and `literature_dependencies` empty.
- **Where PhysProof's data would go:**

| PhysProof source | `formalization.yaml` field |
|---|---|
| `.sorry-db` | `sorry_count` (7 open + 32 permanent) |
| `.axiom-stratification.json` | `axioms` |
| 19 headline anchors in `.kernel-trust-report.json` + `.axiom-closure-census.json` | `main_results` |
| L2/L3 axioms with their `reason` text | `literature_dependencies` |
| WITNESS-DEPTH and the companions | `fidelity.divergences` |
| `.proof-kind-summary.json` six buckets | an extension key `honest_count` |

- `review.status` should be `agent-reviewed`.
- The file must be generated at close-out, never hand-maintained.

**5. Tiers for certified computation and compiler trust (L1 data fix, L2 for tooling).**
- **Family 266:**
  - **Lean certifies:** at most 5 mutually unbiased bases.
  - **The paper claims** N(6)=3, from a C++ run with IEEE binary64 arithmetic under stated compiler conditions.
  - **The release does not ship the evidence.** The paper's `verification/code/` directory (seven .cpp files, SHA-256 extraction record) and `REPRODUCE.md` are absent, while 10 other preprints do ship `verification/` directories.
- **The Lean library:** 121,734 files, zero `native_decide`, `decide +kernel` in 5,848 files, and 3 `@[csimp]` (which carry a proof obligation).
- **PhysProof internal finding:** `.compiler-trust-registry.json` is stale.
  - It still registers the two `implemented_by` sites removed in s904 as "DISCLOSED, NOT DISCHARGED", and says "46 native_decide uses remain". The kernel-trust report counts 37.
  - **Fix:** correct the file (L1), and make the loader fail on registered sites that no longer exist (L2).

**6. Release practices (L1/L2).**
- Precise, self-contained "prove or refute" prompts.
- Corrections published as new versions, with old versions kept. Papers on the dashboard are currently overwritten in place.
- Concurrent-priority credit stated in the catalogue entry itself (family 235 credits Carenini).
- **Reasoning traces** (I read 2 of 10: Heisenberg and free group factors):
  - Third-person summaries for 2.7% of families, showing abandoned approaches and self-audits ("would inadvertently prove more than intended").
  - The free-group-factor trace ends on a conditional proposal; certification is a separate step.
  - PhysProof also publishes its failures (attempt histories, postmortems).

## Stale claims and new data

| Item | File | Action | Level |
|---|---|---|---|
| New external data for Tao claims 12–13 (722 manuscripts, 185 certified results, review `unchecked`, 0 referee reports, definitive rate 0 by `taoChain`) | `PhysProof/Validation/ProofEconomyTest.lean`; `Foundations/Metatheory/TaoICM.lean:178-179`; `Papers/proof-indigestion/main.tex:28-62,372-397` | Add Measurements; optionally a versioned paper revision | L1 |
| "No residue theorem / zero-density estimates in Lean" | `docs/FRONTIER-RESEARCH.md:78-86` | Re-measure (OAI has Rouché, contour and zero-density lemmas; at least one density estimate is passed in as a hypothesis) | L1 |
| `physproof_isAwareRich` "rides disclosed native_decide" | `docs/WITNESS-DEPTH.md:180-181` | Stale since s787 (`Rich.lean:11`, guard at `Rich.lean:367`) | L1 |
| `implemented_by` registry entries, "46 native_decide" | `.compiler-trust-registry.json` | Stale since s904 | L1 |
| "Lean4Lean still on v4.29, no v4.30 branch" | `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:1-60` | Master is now on v4.33.0-rc2 | L1 |
| "First formalization of the Wightman axioms" | `CLAUDE.md` | **Not stale**: no OAI file mentions Wightman or Osterwalder | — |
