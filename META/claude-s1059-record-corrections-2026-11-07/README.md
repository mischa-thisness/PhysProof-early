# Session-1059 record corrections (dashboard text and papers-index skill)

Task `claude-s1059-record-corrections-2026-11-07`, branch
`claude/claude-s1059-record-corrections-2026-11-07`, base
`ef1273f8925a327a336a40fbf26621847334c5a2`. Worker: Claude Opus 5.5. Date 2026-11-07 (UTC).

## What landed

Text corrections only, in the seven claimed files. No Lean file was added or
changed, so there are no new declarations, no root import and no glossary or
new-module review entry to request.

The session-1059 records credited `PhysProof/Physics/Quantum/GridDiagonalGround.lean`
with results it does not prove. Where each wrong statement came from (all checked
with `git grep` at `ef1273f89`; corrected in fix round 2, see below):

- `hasAreaLaw_basisState` and `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`
  appear only in the journal (`JOURNAL/session-1059.md:42`) and the heartbeat
  (`heartbeats.md:95`, `:115`, `:137`). Neither exists. No dashboard string named them.
- A Δ ≥ 1 gap for computational-basis diagonal Hamiltonians was claimed by the journal
  (L1, L18, L36, L106, and L42 through the nonexistent theorem), the heartbeat (L88, L92,
  L95, L115, L137), the continuity record (`JOURNAL/continuity/session-1059-…-cmi.json`
  L14, L34), the dashboard tooltip (`papers.js:29`, `client-app.js:5242`), the thesis
  (`site-registry.js:177`), the reading-guide contribution (`reading-guide.js:34`), the
  Argon copy of the tooltip and the contribution (`catalog-data.js:3`, two occurrences)
  and this papers-index entry itself (`SKILL.md:62`, both mirrors). It is not proved.
  The paper does not make this claim: `Papers/cluster-area-law/index.html:388-389`
  credits the unit gap to `productHamiltonian c` only and states the diagonal theorem
  without a gap.
- "the four minimal 3-qubit keys" was in the dashboard strings only (tooltip, thesis,
  contribution and the Argon copy), with no list. The list `FGH`, `FGK`, `FHJ`, `FJK`
  was in the papers-index skill entry only (both `SKILL.md:62` mirrors). The heartbeat
  (`heartbeats.md:101`) calls `FGH`, `FGK` "the four 3-tile keys". The journal never
  claims four keys; only its paper title has "Four-Key Vault".

The corrected text says what the Lean proves: two minimal keys, `FGH` and `FGK`, and
no site `J`.

| File:line | Wrong text (base `ef1273f89`) | Corrected to |
|---|---|---|
| `dashboard/src/html/papers.js:29` (tooltip, `String.raw` fragment) | "the four minimal 3-qubit keys for the 9-qubit cluster state … diagonal ground-state gap Δ ≥ 1" | "the two minimal 3-site recovery keys (FGH, FGK) for the 9-qubit cluster code … zero regional entropy for unique ground states of computational-basis diagonal operators (no spectral gap used)" |
| `dashboard/src/html/client-app.js:5242` (`PP_PAPERS` tooltip, cooked template, `\\u` escapes kept) | same as above | same as above |
| `dashboard/src/lib/site-registry.js:177` (thesis; served as `og:description` of `/cluster-area-law`) | "the four minimal 3-qubit keys … universal spectral-gap lower bound Δ ≥ 1 for computational-basis diagonal Hamiltonians" | the exact recovery criterion, whose only inclusion-minimal regions are FGH and FGK; the diagonal unique-ground theorem with "(no spectral gap is assumed or proved)", narrowed in the polish round to "(the theorem neither assumes nor proves a spectral gap)"; the paper's counts replaced by measured ones in the polish round (all five files) |
| `dashboard/src/lib/reading-guide.js:34` (contribution and limit) | "classifies the four minimal 3-qubit keys … establishes Δ ≥ 1 for computational-basis diagonal ground states"; limit cites "axiomatic GridEntropySetup instances" | contribution states the criterion F ∧ G ∧ (H ∨ K), the two keys and the diagonal unique-ground theorem. Limit: no general spectral-gap bound for computational-basis diagonal Hamiltonians is proved (wording sharpened in fix round 2), the only gap fact is the constructed `productHamiltonian` control, and the GridIsoperimetry calculus holds for normalized states on the open L×L grid |
| `dashboard/src/argon/catalog-data.js:3` (frozen Argon copy: tip, contribution, limit of the one `/cluster-area-law` entry) | the same three wrong strings | the same corrected strings. The contribution and limit are copied from `reading-guide.js:34` with `json.dumps`. The file has no generator |
| `.claude/skills/papers-index/SKILL.md:62` and `.agents/skills/papers-index/SKILL.md:62` (identical mirrors; `cmp` equal before and after) | "exact 4-key combinatorial criterion (`FGH`, `FGK`, `FHJ`, `FJK`)", "universal spectral-gap lower bound $\Delta \ge 1$ … (`GridDiagonalGround.lean`)", `GridDiagonalGround.lean` listed under `PhysProof/Targets/` | the real criteria and theorem names; the module path `PhysProof/Physics/Quantum/GridDiagonalGround.lean`; an explicit no-gap boundary; and a "Record errors, do not repeat" note naming the fabricated names, which record carried each wrong statement, and the paper's dangling anchor (provenance corrected in fix round 2) |

## Fix round 2 (2026-11-07, new commit on top of `39aa7b728`)

Two adversarial reviews of `39aa7b728` found one blocking defect, which this round fixes.

- **Blocking, fixed.** The SKILL.md "Record errors, do not repeat" sentence pointed at
  the wrong records. It said the journal, the heartbeat and the dashboard tooltips had
  named `hasAreaLaw_basisState` and `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`
  and listed `FGH`, `FGK`, `FHJ`, `FJK`, and that "none of these exists", which also
  covered `FGH` and `FGK`. The replacement is the reviewer's sentence, set in the
  entry's code and math markup, with two additions, each checked with `git grep` at
  `ef1273f89`:
  - the reading-guide contribution also claimed Δ ≥ 1;
  - `heartbeats.md:101` calls `FGH`, `FGK` "the four 3-tile keys".

  The provenance list at the top of this README now gives the same attribution. The
  edit is applied by `evidence/skill_fix_round2.py`, which requires each old string to
  match exactly once and the two mirrors to be byte-identical before and after.
- **Non-blocking, fixed.**
  - "No spectral-gap bound for diagonal Hamiltonians is proved" now reads "No general
    spectral-gap bound for computational-basis diagonal Hamiltonians is proved"
    (SKILL.md, `reading-guide.js:34`, `catalog-data.js:3`). `productHamiltonian c` is
    diagonal (`productHamiltonian_diagonal`, `GridProductGround.lean:81`) and has the
    unit gap `productHamiltonian_gap`, so the old wording was too strong.
  - The SKILL.md count wording now gives the paper's `20` modules as the paper's
    count and the measured `22` (`21` cluster modules and `GridDiagonalGround.lean`).
    It states that the module, line and guard counts do not reproduce, with the
    measured values (one command, below).
  - Integrator requests 4(a), 4(d), 4(e) and 8 are corrected, and `heartbeats.md:101`
    is added to request 3.
  - The Lean controls now include the worst case: `FGHK` distinguishes but is not
    minimal, and `FGH` is minimal. There is also a mutant that must fail.
- **Not changed in fix round 2 (changed in the polish round below).** The dashboard strings still
  carry the paper's unqualified headline counts "+10,275 Lean lines, 282 pure-kernel
  declarations, 94 controls" (`papers.js:29`, `client-app.js:5242`,
  `site-registry.js:177`, `reading-guide.js:34`, `catalog-data.js:3`). Only the SKILL.md
  entry says they do not reproduce. They should be recounted and replaced together.

Count measurement (run right before writing the SKILL.md numbers):

```
files=$(git diff --name-status 008fad118 ef1273f89 -- 'PhysProof/*.lean' | awk '$1=="A"{print $2}')
# sum of `git show ef1273f89:$f | wc -l` and of `grep -c '^assert_pure_kernel'` over $files
modules=22 lines=5226 guards=60          (21 GridThreeBoxCluster* + GridDiagonalGround.lean)
GridIsoperimetry.lean  008fad118: lines=16808 guards=586   ef1273f89: lines=22798 guards=809
```

`GridIsoperimetry.lean` is unchanged between `008fad118` and `5e0ee4a49~1`
(`git diff --quiet` exits 0). So the spec's window, which starts at `5e0ee4a49~1`, and
the window that starts at `008fad118` give the same +5,990 lines and +223 guards.

**A wrong name the brief did not list.** `GridEntropySetup`, cited in the reading-guide
limit and in the Argon copy, is not a declaration anywhere in the repo
(`git grep GridEntropySetup` returns only those two files). It is removed.

## Polish round (2026-11-07, third commit, on top of `44658866b`)

The workflow's round-2 brief accepted `44658866b` and asked for four consistency fixes.
All edits are applied by `evidence/polish_fix.py`, which requires each old string to
match the stated number of times and keeps the two SKILL.md mirrors byte-identical.

- **Counts in the five served strings are now measured, not the paper's.**
  `papers.js:29`, `client-app.js:5242`, `site-registry.js:177`, `reading-guide.js:34` and
  `catalog-data.js:3` (tip and contribution) said "+10,275 Lean lines, 282 pure-kernel
  declarations, 94 controls". They now say "+11,216 net Lean lines, 283 new
  pure-kernel-guarded declarations, 108 inline examples". One command gives all three,
  over `008fad118..ef1273f89`, which is sessions 1054–1059 (`008fad118` closes session
  1053 and `ef1273f89` closes 1059; `.session-number` reads 1053 and 1059 there):

  ```
  $ bash META/claude-s1059-record-corrections-2026-11-07/evidence/count_window.sh 008fad118 ef1273f89
  window=008fad118..ef1273f89 added_modules=22 modified_modules=1 net_lines=11216 guards=283 new_guarded_names=283 examples=108 theorems=269
  ```

  The script walks `git diff --name-status` over `PhysProof/*.lean`, root `PhysProof.lean`
  excluded (it gains 22 import lines). For each file it takes the line count and the
  counts of `^assert_pure_kernel ` and `^example` lines at both ends, and adds up the
  differences. The 22 added modules give 5,226 lines, 60 guards and 90 examples.
  `GridIsoperimetry.lean`, the one modified file, gives +5,990 lines (+6,408/−418),
  +223 guards (586 → 809) and +18 examples (38 → 56). The 283 guarded names are
  distinct (`new_guarded_names`), and I checked separately that each one is declared in
  its guard's file at `ef1273f89` and that none is declared in `GridIsoperimetry.lean`
  at `008fad118`. So "new" holds for every guarded declaration. "Examples" means
  top-level `example` blocks, which the paper calls inline example controls. Only the
  paper's 18 GridIsoperimetry controls match. Its 282, 94, 20 modules, +5,673 lines and
  585 → 809 do not.
- **The site-registry no-gap clause is narrowed.** `site-registry.js:177` now says "(the
  theorem neither assumes nor proves a spectral gap)". The old "(no spectral gap is
  assumed or proved)", read literally, also covered the module's first control, which
  uses `productHamiltonian_gap`.
- **SKILL.md:62 (both mirrors).**
  - The "Record errors" sentence now also names the continuity record, the Argon copy
    and this index entry itself before its correction as records that claimed Δ ≥ 1.
    The `git grep` at `ef1273f89` for every Δ ≥ 1 / `\Delta \ge 1` / `Delta >= 1` /
    `gap >= 1` form, and for diagonal-plus-gap wording, finds exactly the records listed
    in the provenance bullet at the top. Every other hit is about a different
    construction or quantity, for example the session-1045/1046 Bell-gap and
    `productGround` parent-Hamiltonian results, session 1051's `ClusterGround`, the
    s609 `DiagonalGapOnHilbertBasis` module, a switch-chain mixing bound, a W-boson mass
    gap, and a report that disclaims any ground-state gap.
  - The count sentence now gives the measured totals as well as the paper's figures,
    and says that these totals do not reproduce.
  - The "four keys" reading now has a citation. It is the paper's own analogy
    (`Papers/cluster-area-law/index.html:192-193`, Act I, "In Plain Terms · The Four-Key
    Vault Analogy": four locks, the master dials F and G and the two halves (H, K) of a
    split key). The four active sites are the ones `paper.md` §1 introduces (line 15).
- **Retracted names, checked off the mutant's path** (non-blocking note):
  - `evidence/pickaxe_all_refs.out`: `git log --all -S <name> -- '*.lean'` over all 1939
    refs. `hasAreaLaw_basisState`, `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`
    and `threeBoxClusterCoherent_mutualInformation_eq_iff` occur in a `.lean` file only
    in this branch's own mutant (`39aa7b728`). `GridEntropySetup` occurs in none.
  - `evidence/check_env_scan_retracted_names.{lean,out}`: an environment scan, exit 0,
    over the 810,306 constants imported by `GridDiagonalGround` and
    `GridThreeBoxClusterOperatorAccess`. That is 76 PhysProof modules, including
    `GridIsoperimetry` and `GridProductGround`, both just rebuilt through the wrapper
    with every job Replayed. No constant has a last name component equal to any of the
    seven retracted names: the three above, `GridEntropySetup`, `gridHamiltonian`,
    `hasAreaLaw` and `hasUniqueGroundState`. Four real names are found once each, as
    controls.
  - The scan does not import `GridThreeBoxClusterCoherentRegionInformation`, so for
    `threeBoxClusterCoherent_mutualInformation_eq_iff` the pickaxe is the evidence.
- **Checks on the new head's files** (`evidence/`):
  - `node --check` passes on the five edited `.js` files and on `served_text_check.mjs`.
  - `scripts/validate-dashboard-js.js` exits 0.
  - The local test build `SKIP_PREBUILD=1 node esbuild.config.mjs` exits 0. Do not deploy it.
  - `served_text_check.mjs` now also requires the measured-count phrase on all four
    routes and the narrowed clause on `/cluster-area-law`. It also rejects the paper's
    count phrase and the old clause. Result: 4/4 PASS.
  - Two mutants of the built worker fail (`served_text_mutants_polish.out`, exit 1 each):
    - the old count phrase put back in the first of its 6 occurrences fails `/papers`
      and `/`;
    - the old clause put back fails `/cluster-area-law`.
  - `tests/papers-reading-contract.mjs`, `tests/dashboard-smoke.js` (16 PASS, "All
    assertions passed"), `tests/argon-decode.mjs` and `tests/spa-client-regressions.mjs`
    all exit 0.
  - The four honesty detectors exit 0, with no finding naming a touched module. Their
    reports differed only in `generated` and were restored.

## What the Lean actually proves (every name grep-verified and compiled)

All names below compiled against this worktree's `.lake` oleans with
`#print axioms` = `[propext, Classical.choice, Quot.sound]`; see
`evidence/check_axioms_cited_names.{lean,out}`.

- `diagonal_uniqueGround_eq_phase_productGround`,
  `PhysProof/Physics/Quantum/GridDiagonalGround.lean:61`. A unique normalized ground
  of `Matrix.diagonal d`, which is diagonal in the computational tensor-product basis
  and may have complex entries, is `phase θ • productGround c` for some
  configuration `c`.
- `diagonal_uniqueGround_entropy_zero`, `GridDiagonalGround.lean:82`. Consequently
  every regional von Neumann entropy of that ground is `0`. The module docstring
  (L9) says "The argument uses no gap".
- `productHamiltonian_gap`, `PhysProof/Physics/Quantum/GridProductGround.lean:159`.
  `FullSystemGap (productHamiltonian c) (productGround c) 0 1` holds for the one
  constructed family `productHamiltonian c`. It is the only gap fact
  GridDiagonalGround touches, in its L91 control. It is not a bound for diagonal
  Hamiltonians in general. The repo has other `FullSystemGap` theorems, for example
  `parentHamiltonian_gap`, but none of them is a general bound for diagonal
  Hamiltonians.
- `zeroHamiltonian_gap_control`, `GridProductGround.lean:259`. The zero matrix on
  the 2×2 qubit grid, which is diagonal, has no unit gap above the all-zero basis
  state. This refutes the literal "universal Δ ≥ 1" wording. Without an integrality
  premise that wording is false in general: diag(0, 1/2) has gap 1/2.
- `threeBoxCluster_reducedDensity_ne_iff`,
  `PhysProof/Targets/GridThreeBoxClusterRegionClassification.lean:126`, and
  `threeBoxCluster_minimal_distinguishing_iff` (same file, `:160`). The criterion is
  F ∧ G ∧ (H ∨ K), with F=(1,2), G=(1,1), H=(0,1), K=(0,0). Its inclusion-minimal
  regions are exactly `{F,G,H}` and `{F,G,K}`. No site J exists.
- The recovery criterion has the same form:
  - `threeBoxCluster_region_decoder_exists_iff` (`GridThreeBoxClusterRegionDecoder.lean:208`);
  - `threeBoxClusterRegionDecoder_channel_identity` (`GridThreeBoxClusterRegionRecovery.lean:92`);
  - `threeBoxClusterCoherent_cross_reducedDensity_zero_iff` (`GridThreeBoxClusterPhaseLoss.lean:188`);
  - `threeBoxCluster_region_correction_iff_complement_private` (`GridThreeBoxClusterRegionRecovery.lean:146`);
  - `threeBoxClusterCoherent_code_private_iff` (`GridThreeBoxClusterCodePrivacy.lean:100`).
- The classical criterion C(A) = F ∨ G ∨ (H ∧ K) is proved by:
  - `threeBoxClusterCoherent_reducedDensity_ne_iff` (`GridThreeBoxClusterCoherentRegionClassification.lean:165`);
  - `threeBoxClusterCoherent_minimal_distinguishing_iff` (`:206`), whose minimal regions are `{F}`, `{G}` and `{H,K}`, none of them a 3-site set;
  - `threeBoxClusterCoherentRegionReadout_information` (`GridThreeBoxClusterCoherentRegionInformation.lean:37`);
  - `threeBoxClusterCoherent_full_information_iff` (same file, `:87`).

  The last two are the real names behind the paper's dangling anchor
  `threeBoxClusterCoherent_mutualInformation_eq_iff`.
- `threeBoxCluster_supported_code_action_iff`,
  `GridThreeBoxClusterOperatorAccess.lean:113`, the 2×2 code-compression
  classification. Its wording was correct and is unchanged.

## Controls

- **Non-vacuity (served text).** I built the worker locally with
  `SKIP_PREBUILD=1 node esbuild.config.mjs`; this build is for tests only and must
  not be deployed. On that build, `evidence/served_text_check.mjs` fetches `/papers`,
  `/`, `/cluster-area-law` and `/argon.js`. On each route the corrected phrase is
  present and none of the stale phrases appears (`four minimal`, `FHJ`, `FJK`,
  `Δ ≥ 1`, its `\u` escape, `diagonal ground-state gap`, `universal spectral-gap`,
  `GridEntropySetup`, `hasAreaLaw_basisState`,
  `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`, and since round 2 the
  over-strong `No spectral-gap bound for diagonal Hamiltonians`). Every inline script
  and `/argon.js` parses in V8. Result: 4/4 PASS (`evidence/served_text_check.out`,
  re-run on a fresh polish-round build, where the check also covers the measured counts).
- **Mutant (served text).** In a copy of the built worker I put the old phrase "the
  four minimal 3-qubit keys for the 9-qubit cluster state" back in place of one of
  the three occurrences of the new phrase. The same checker then FAILed on `/papers`
  and `/` (`stale=["four minimal"]`) and exited 1. The check depends on the phrase.
  Round 2 adds a second mutant. In a copy of the round-2 build I put the old limit
  phrase "No spectral-gap bound for diagonal Hamiltonians is proved" back in place of
  the first of its two occurrences in `index.js`. The checker FAILed on `/papers` and
  `/` with exactly that stale phrase and exited 1.
- **Non-vacuity (Lean).** `evidence/check_axioms_cited_names.lean` has three
  controls that use `threeBoxCluster_minimal_distinguishing_iff`. All compile (exit 0):
  - The triple `{F,H,K}` is *not* inclusion-minimal. This control is weak: `{F,H,K}`
    lacks `G`, so it does not distinguish the pair at all.
  - (Round 2, the worst case.) `{F,G,H,K}` *does* distinguish the pair: it satisfies
    F ∧ G ∧ (H ∨ K), by `threeBoxCluster_reducedDensity_ne_iff`. It is still *not*
    inclusion-minimal. So the theorem rejects a distinguishing region, not only a
    non-distinguishing one.
  - (Round 2, the positive side.) `{F,G,H}` is inclusion-minimal, via `.mpr (Or.inl rfl)`.
- **Mutant (Lean, round 2).** `evidence/check_minimal_fghk_mutant_must_fail.lean`
  claims `{F,G,H,K}` is inclusion-minimal and closes the reduced goal with `decide`.
  It fails (exit 1): "Tactic `decide` proved that the proposition … is false"
  (`evidence/check_minimal_fghk_mutant_must_fail.out`).
- **Mutant (Lean).** `evidence/check_axioms_retracted_names_must_fail.lean` runs
  `#check` on `hasAreaLaw_basisState`,
  `gridHamiltonian_diagonal_basis_uniqueGround_and_gap` and
  `threeBoxClusterCoherent_mutualInformation_eq_iff`, both bare and fully
  namespaced. All six lines fail with `Unknown identifier` (exit 1).

## What this does NOT do

- It changes no Lean statement or proof. It proves no gap bound, and it does not
  prove the region counts (96 E-regions, 320 C∧¬E, 96 private) in Lean. Those
  counts remain prose arithmetic, and the skill text now says so.
- It does not change the paper's own headline numbers ("+10,275 Lean lines, 282
  pure-kernel declarations, 94 controls, 20 new modules"), which are outside the claim.
  Since the polish round, the five dashboard strings carry the measured counts and the
  SKILL.md entry gives both. Until the paper is updated (integrator request 8), the
  served `/cluster-area-law` page shows the paper's figures in its body and the measured
  ones in its `og:description`.
- It does not correct the journal, heartbeats, continuity record, paper body, live
  event or live site. Those files are outside the claim; see the requests below.
  The live site changes only after integration and `make deploy`.
- It does not touch `uniform_area_law_unconditional`
  (`PhysProof/Targets/GridAreaLaw.lean:60`). That target is still an open typed
  `sorry`. Nothing here bears on it. The diagonal-ground result is a restricted
  class: its unique-ground premise rules out the entangled degenerate grounds, and
  it says nothing about general gapped local Hamiltonians.

## How `dashboard/dist` is produced

`dashboard/dist/` is gitignored (`dashboard/.gitignore:1 dist/`) and not committed.
`npm run build` (`node esbuild.config.mjs`) produces it. `make deploy` runs that
build at step 3, after every `scripts/bundle-*.js` paper bundler. My local
`SKIP_PREBUILD=1` build exists only in this worktree and is not committed.
**A redeploy is needed for the live `/papers` tooltip and the `/cluster-area-law`
`og:description` to change.**

## Integrator requests

1. **Redeploy** after integrating this branch (`make deploy` from the canonical
   checkout). The deploy rebuilds `dashboard/dist` and re-runs the paper bundlers.
   Do not take the dist from this worktree.
2. **Paper anchor (`Papers/cluster-area-law/`, outside the claim).**
   - `Papers/cluster-area-law/index.html:186`: replace
     `an explicit projective readout <code>threeBoxClusterCoherentRegionReadout A hC</code> achieves classical mutual information $\log 2$ (<code>threeBoxClusterCoherent_mutualInformation_eq_iff</code>).`
     with
     `an explicit binary POVM readout <code>threeBoxClusterCoherentRegionReadout A hC</code> achieves measured classical information $\log 2$ (<code>threeBoxClusterCoherentRegionReadout_information</code>), and a binary POVM with information $\log 2$ exists exactly when $C(A)$ holds (<code>threeBoxClusterCoherent_full_information_iff</code>).`
     The Lean def is a binary POVM, and its module docstring disclaims a "projective
     family on all regions".
   - `Papers/cluster-area-law/paper.md:21`: replace `` `threeBoxClusterCoherent_mutualInformation_eq_iff` `` with
     `` `threeBoxClusterCoherentRegionReadout_information`, `threeBoxClusterCoherent_full_information_iff` ``.
   - Then `node scripts/bundle-cluster-area-law-paper.js` regenerates
     `dashboard/src/assets/cluster-area-law-paper.js`. Deploy step 3 also runs it.
3. **heartbeats.md errata (outside the claim; Mischa decides between an in-place
   edit and a dated erratum heartbeat, per the prepend/monotonic rule).** Replacement
   text:
   - `heartbeats.md:88`: `computational-basis diagonal ground-state gap Δ ≥ 1` → `zero regional entropy of unique computational-basis diagonal grounds (no gap)`.
   - `heartbeats.md:90`: SHA-256 `ae4981197f85ed28aa9f03651b3216a18f3d1d93007f53495d917460322b9d0c` → `1761cdb023fc5a2db41340bf06b55f4b29ed7800e7330331b257bd58c3f8f98f` (GridThreeBoxClusterLogicalZSupport.lean); `be9697324b4fa7fb7b7e7ac326f390517a7a7c1d632189ef89a70a55db2e2c84` → `ac7e0b4b85f07a5164ad389ee91afecada0d26d7d46ffe3ffa61fc1967ce6f29` (GridDiagonalGround.lean).
   - `heartbeats.md:92`: `& Diagonal Ground-State Gap Δ ≥ 1` → `& Unique Diagonal Grounds Have Zero Regional Entropy`.
   - `heartbeats.md:93`: `` `ae498119...` `` → `` `1761cdb0...` ``.
   - `heartbeats.md:95`: replace the whole bullet with:
     ``   - `GridDiagonalGround.lean` (`ac7e0b4b...`, `140` lines) proves `diagonal_uniqueGround_eq_phase_productGround` (`line 61`: a unique normalized ground of a computational-basis diagonal operator `Matrix.diagonal d` is a single basis state `productGround c` up to global phase) and `diagonal_uniqueGround_entropy_zero` (`line 82`: hence every regional von Neumann entropy is zero), with no gap, locality or Hermiticity premise; `4` controls at `lines 91, 102, 116, 124` (the constructed `productHamiltonian c` inhabits the hypotheses and has the unit gap `productHamiltonian_gap`; the zero operator's entangled Bell ground shows uniqueness is needed; a nonreal global phase; the empty grid). No general spectral-gap bound for computational-basis diagonal Hamiltonians is proved.``
   - `heartbeats.md:101`: `only when $A$ holds one of the four 3-tile keys $FGH, FGK$` → `only when $A$ contains one of the two minimal 3-tile keys $FGH, FGK$` (`threeBoxCluster_minimal_distinguishing_iff`).
   - `heartbeats.md:115`: `(38, 176, 350, 11, "  hasAreaLaw_basisState (S=0); gap >= 1")` → `(38, 176, 350, 11, "  diagonal_uniqueGround_entropy_zero (S=0)")`.
   - `heartbeats.md:137`: text content `  hasAreaLaw_basisState (S=0); gap &gt;= 1` → `  diagonal_uniqueGround_entropy_zero (S=0)`.
4. **Dated follow-up in the next journal** (`JOURNAL/session-1059.md` is immutable).
   Suggested section "Dated correction to session 1059 (2026-11-07)":
   - (a) GridDiagonalGround.lean:
     - Its SHA-256 is `ac7e0b4b85f07a5164ad389ee91afecada0d26d7d46ffe3ffa61fc1967ce6f29`, not `be9697324b…` (L21, L42).
     - It exports `diagonal_uniqueGround_eq_phase_productGround` (L61) and `diagonal_uniqueGround_entropy_zero` (L82). Its controls are at L91/102/116/124.
     - `hasAreaLaw_basisState` and `gridHamiltonian_diagonal_basis_uniqueGround_and_gap` exist on no ref, and neither do `gridHamiltonian`, `hasAreaLaw` or `hasUniqueGroundState`.
     - The module uses no gap, and no general spectral-gap bound for computational-basis diagonal Hamiltonians is proved. Its only gap fact is `productHamiltonian_gap` (GridProductGround.lean:159), for the constructed `productHamiltonian c`. `zeroHamiltonian_gap_control` (:259) is a pure-kernel counterexample to the universal wording.
     - This corrects L1 (title), L18, L36, L42 and L106. (L16 makes no gap or diagonal claim and needs no correction.)
   - (b) GridThreeBoxClusterLogicalZSupport.lean SHA-256 is `1761cdb023fc5a2db41340bf06b55f4b29ed7800e7330331b257bd58c3f8f98f`, not `ae4981197f…` (L20, L40). `threeBoxClusterLogicalZGate_exists_iff` is at L197, not L198.
   - (c) The mobile SVG SHA-256 (L72) is `005902d2e782ed4dfdbc812225c201a5dd068b197e8b5ea966e0b508fedc3806`.
   - (d) The Section-52 table, rows A–C (L52–54): use the 42 names in source order from `evidence/section52-names.txt`, which is generated by `awk 'NR>=18713 && NR<=19604 && /^theorem /' PhysProof/Targets/GridIsoperimetry.lean` (use this range: the spec's `NR<=19620` also picks up `isoperimetry_equality_two_by_two` at L19609 and returns 43). The group descriptions should condition on A∆B, not on A. Row D (L55) also needs one correction (integrator review, 2026-11-07): Control 1 (`GridIsoperimetry.lean:20948` at ef1273f89) proves `|∆ I_Ω(A ∆ B : A \ B)| = log 2` together with the weight-1 `properBox₂_sharp` boundary bound, not "sharp `|∆ I_Ω(A \ B : A ∩ B)| = 2 log 2` with weight-2 `properBox₂` RHS `4 log 2`". Controls 2 and 3 (shift `2 log 2`) match their source comments. An earlier version of this request said to keep row D unchanged; that was wrong.
   - (e) Optional, for the record: the cluster code has exactly two inclusion-minimal recovery regions, FGH and FGK (`threeBoxCluster_minimal_distinguishing_iff`). The journal itself never claimed four keys or named FHJ/FJK. The "four minimal 3-qubit keys" wording (dashboard) and the FHJ/FJK list (papers-index skill) are corrected on this branch. The heartbeat's "four 3-tile keys" is request 3 (`heartbeats.md:101`).
5. **Continuity record**
   `JOURNAL/continuity/session-1059-cluster-logical-z-operator-access-diagonal-ground-and-symmdiff-sdiff-cmi.json`:
   - line 14: the title's `computational-basis diagonal ground-state gap (Delta >= 1)` → `computational-basis diagonal unique-ground zero entropy (no gap)`;
   - line 15: the two wrong hashes, as in item 3;
   - line 34: label → `Unique ground of a computational-basis diagonal operator is a phase times a basis state, hence zero regional entropy (no gap premise)`.

   Apply these under whatever amendment rule continuity records follow.
6. **Live event `e8836664`** (2026-11-07T01:52:44Z, session 1060, text
   "diagonal Hamiltonian gap >= 1", untracked in the main checkout). A correction
   event is the integrator's call; I did not run `emit.sh`.
7. **A gate against this class of error** (outside the claim): add a paper-anchor
   existence check to `tests/papers-reading-contract.mjs`, or to
   `scripts/paper-manifests.py --self-test`. It should resolve every backticked or
   `<code>` Lean identifier in `Papers/*/index.html`, `paper.md`, `site-registry.js`
   thesis, `reading-guide.js` and the papers-index SKILL.md against the declaration
   index. `evidence/served_text_check.mjs` is a narrower model of it.
8. **Counts in the paper (outside the claim).** The five dashboard strings and the skill
   entry now carry the counts that `evidence/count_window.sh 008fad118 ef1273f89`
   measures: +11,216 net Lean lines, 283 new pure-kernel-guarded declarations and 108
   inline examples. Of these, the 22 added modules give 5,226 lines, 60 guards and 90
   examples, and `GridIsoperimetry.lean` gives +5,990 lines, 586 → 809 guards and
   38 → 56 examples. (`5e0ee4a49~1`, the spec's window start, gives the same
   GridIsoperimetry numbers, since the file is unchanged between it and `008fad118`.)
   Update the paper to match, then run `node scripts/bundle-cluster-area-law-paper.js`.
   The lines to change:
   - `paper.md:7` (scope line);
   - `paper.md:11` ("20 new Lean 4 modules", "224-theorem");
   - `paper.md:41` (+5,673, 224, 585 → 809);
   - `index.html:68` (dateline);
   - `index.html:86-87`, `:152-159` (table and note), `:398`, `:502`, `:512`, `:523`, `:542`.

   The paper's 20-module subtotals (4,582 lines, 58 declarations, 76 controls) match
   no 20 of the 22 added modules. Dropping any two removes at least 3 guards
   (one module has 1 guard, the rest have 2 to 4) and at most 10 examples (each module
   has 3 to 5). The subtotals would need 2 guards and 14 examples removed. Also add the paper to
   `Papers/README.md` and reconcile the README's "24 papers" with its "23-paper
   status ledger".
9. **Mischa decides** how to handle a published honesty violation by the integrator
   seat.
