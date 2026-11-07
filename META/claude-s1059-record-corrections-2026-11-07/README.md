# Session-1059 record corrections (dashboard text and papers-index skill)

Task `claude-s1059-record-corrections-2026-11-07`, branch
`claude/claude-s1059-record-corrections-2026-11-07`, base
`ef1273f8925a327a336a40fbf26621847334c5a2`. Worker: Claude Opus 5.5. Date 2026-11-07 (UTC).

## What landed

Text corrections only, in the seven claimed files. No Lean file was added or
changed, so there are no new declarations, no root import and no glossary or
new-module review entry to request.

The session-1059 publication credited `PhysProof/Physics/Quantum/GridDiagonalGround.lean`
with theorems that do not exist. It described a "universal spectral-gap lower bound
Δ ≥ 1 for computational-basis diagonal Hamiltonians" and "four minimal 3-qubit
keys" (`FGH`, `FGK`, `FHJ`, `FJK`). The corrected text says what the Lean proves.

| File:line | Wrong text (base `ef1273f89`) | Corrected to |
|---|---|---|
| `dashboard/src/html/papers.js:29` (tooltip, `String.raw` fragment) | "the four minimal 3-qubit keys for the 9-qubit cluster state … diagonal ground-state gap Δ ≥ 1" | "the two minimal 3-site recovery keys (FGH, FGK) for the 9-qubit cluster code … zero regional entropy for unique ground states of computational-basis diagonal operators (no spectral gap used)" |
| `dashboard/src/html/client-app.js:5242` (`PP_PAPERS` tooltip, cooked template, `\\u` escapes kept) | same as above | same as above |
| `dashboard/src/lib/site-registry.js:177` (thesis; served as `og:description` of `/cluster-area-law`) | "the four minimal 3-qubit keys … universal spectral-gap lower bound Δ ≥ 1 for computational-basis diagonal Hamiltonians" | the exact recovery criterion, whose only inclusion-minimal regions are FGH and FGK; the diagonal unique-ground theorem with "(no spectral gap is assumed or proved)" |
| `dashboard/src/lib/reading-guide.js:34` (contribution and limit) | "classifies the four minimal 3-qubit keys … establishes Δ ≥ 1 for computational-basis diagonal ground states"; limit cites "axiomatic GridEntropySetup instances" | contribution states the criterion F ∧ G ∧ (H ∨ K), the two keys and the diagonal unique-ground theorem. Limit: no spectral-gap bound for diagonal Hamiltonians is proved, the only gap fact is the constructed `productHamiltonian` control, and the GridIsoperimetry calculus holds for normalized states on the open L×L grid |
| `dashboard/src/argon/catalog-data.js:3` (frozen Argon copy: tip, contribution, limit of the one `/cluster-area-law` entry) | the same three wrong strings | the same corrected strings. The contribution and limit are copied from `reading-guide.js:34` with `json.dumps`. The file has no generator |
| `.claude/skills/papers-index/SKILL.md:62` and `.agents/skills/papers-index/SKILL.md:62` (identical mirrors; `cmp` equal before and after) | "exact 4-key combinatorial criterion (`FGH`, `FGK`, `FHJ`, `FJK`)", "universal spectral-gap lower bound $\Delta \ge 1$ … (`GridDiagonalGround.lean`)", `GridDiagonalGround.lean` listed under `PhysProof/Targets/` | the real criteria and theorem names; the module path `PhysProof/Physics/Quantum/GridDiagonalGround.lean`; an explicit no-gap boundary; and a "Record errors, do not repeat" note naming the fabricated names and the paper's dangling anchor |

**A wrong name the brief did not list.** `GridEntropySetup`, cited in the reading-guide
limit and in the Argon copy, is not a declaration anywhere in the repo
(`git grep GridEntropySetup` returns only those two files). It is removed.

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
  `gridHamiltonian_diagonal_basis_uniqueGround_and_gap`). Every inline script and
  `/argon.js` parses in V8. Result: 4/4 PASS (`evidence/served_text_check.out`).
- **Mutant (served text).** In a copy of the built worker I put the old phrase "the
  four minimal 3-qubit keys for the 9-qubit cluster state" back in place of one of
  the three occurrences of the new phrase. The same checker then FAILed on `/papers`
  and `/` (`stale=["four minimal"]`) and exited 1. The check depends on the phrase.
- **Non-vacuity (Lean).** In `evidence/check_axioms_cited_names.lean`,
  `threeBoxCluster_minimal_distinguishing_iff` is used to prove that the third
  triple `{F,H,K}` is *not* an inclusion-minimal distinguishing region. So the
  theorem's two-triple list does exclude a third 3-site set.
- **Mutant (Lean).** `evidence/check_axioms_retracted_names_must_fail.lean` runs
  `#check` on `hasAreaLaw_basisState`,
  `gridHamiltonian_diagonal_basis_uniqueGround_and_gap` and
  `threeBoxClusterCoherent_mutualInformation_eq_iff`, both bare and fully
  namespaced. All six lines fail with `Unknown identifier` (exit 1).

## What this does NOT do

- It changes no Lean statement or proof. It proves no gap bound, and it does not
  prove the region counts (96 E-regions, 320 C∧¬E, 96 private) in Lean. Those
  counts remain prose arithmetic, and the skill text now says so.
- It does not recount the headline numbers "+10,275 Lean lines, 282 pure-kernel
  declarations, 94 controls, 20 new modules". The finding paper-counts-not-reproduced
  says they do not reproduce. I left them as the paper's numbers, and the skill
  entry now says they are unreproduced. A recount over a stated commit window is an
  integrator request.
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
     ``   - `GridDiagonalGround.lean` (`ac7e0b4b...`, `140` lines) proves `diagonal_uniqueGround_eq_phase_productGround` (`line 61`: a unique normalized ground of a computational-basis diagonal operator `Matrix.diagonal d` is a single basis state `productGround c` up to global phase) and `diagonal_uniqueGround_entropy_zero` (`line 82`: hence every regional von Neumann entropy is zero), with no gap, locality or Hermiticity premise; `4` controls at `lines 91, 102, 116, 124` (the constructed `productHamiltonian c` inhabits the hypotheses and has the unit gap `productHamiltonian_gap`; the zero operator's entangled Bell ground shows uniqueness is needed; a nonreal global phase; the empty grid). No spectral-gap bound for diagonal Hamiltonians is proved.``
   - `heartbeats.md:115`: `(38, 176, 350, 11, "  hasAreaLaw_basisState (S=0); gap >= 1")` → `(38, 176, 350, 11, "  diagonal_uniqueGround_entropy_zero (S=0)")`.
   - `heartbeats.md:137`: text content `  hasAreaLaw_basisState (S=0); gap &gt;= 1` → `  diagonal_uniqueGround_entropy_zero (S=0)`.
4. **Dated follow-up in the next journal** (`JOURNAL/session-1059.md` is immutable).
   Suggested section "Dated correction to session 1059 (2026-11-07)":
   - (a) GridDiagonalGround.lean:
     - Its SHA-256 is `ac7e0b4b85f07a5164ad389ee91afecada0d26d7d46ffe3ffa61fc1967ce6f29`, not `be9697324b…` (L21, L42).
     - It exports `diagonal_uniqueGround_eq_phase_productGround` (L61) and `diagonal_uniqueGround_entropy_zero` (L82). Its controls are at L91/102/116/124.
     - `hasAreaLaw_basisState` and `gridHamiltonian_diagonal_basis_uniqueGround_and_gap` exist on no ref, and neither do `gridHamiltonian`, `hasAreaLaw` or `hasUniqueGroundState`.
     - The module uses no gap, and no spectral-gap bound for computational-basis diagonal Hamiltonians is proved. Its only gap fact is `productHamiltonian_gap` (GridProductGround.lean:159), for the constructed `productHamiltonian c`. `zeroHamiltonian_gap_control` (:259) is a pure-kernel counterexample to the universal wording.
     - This corrects L1 (title), L16, L18, L36, L42 and L106.
   - (b) GridThreeBoxClusterLogicalZSupport.lean SHA-256 is `1761cdb023fc5a2db41340bf06b55f4b29ed7800e7330331b257bd58c3f8f98f`, not `ae4981197f…` (L20, L40). `threeBoxClusterLogicalZGate_exists_iff` is at L197, not L198.
   - (c) The mobile SVG SHA-256 (L72) is `005902d2e782ed4dfdbc812225c201a5dd068b197e8b5ea966e0b508fedc3806`.
   - (d) The Section-52 table (L52–55): use the 42 names in source order from `evidence/section52-names.txt`, which is generated by `awk 'NR>=18713 && NR<=19604 && /^theorem /' PhysProof/Targets/GridIsoperimetry.lean`. The group descriptions should condition on A∆B, not on A.
   - (e) The cluster code has two inclusion-minimal recovery regions, FGH and FGK (`threeBoxCluster_minimal_distinguishing_iff`). The "four minimal keys" and "FHJ, FJK" wording is corrected on this branch.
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
8. **Counts.** Recount the cluster-area-law headline numbers with one command over a
   stated commit window (the verifier measured 22 new modules, 60 + 223 guards and
   5,226 + 5,990 lines between `008fad118` and HEAD). Update the paper, the four
   dashboard strings and the skill entry together. Also add the paper to
   `Papers/README.md` and reconcile the README's "24 papers" with its "23-paper
   status ledger".
9. **Mischa decides** how to handle a published honesty violation by the integrator
   seat.
