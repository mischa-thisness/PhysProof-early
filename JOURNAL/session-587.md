# Session 587 — Wheeler's "Universe as a Computer," rigorously formalized

## Goal

A user-directed integration (not a pool-fish): build a complete, honest treatment of
John Wheeler's c.1980 list *"The Universe as a Computer: Possible Meanings of the
Metaphor"* (48 numbered metaphors) as **two coupled deliverables** — (1) a
self-contained, sorry-free `PhysProof/Wheeler/` Lean 4 subtree formalizing the
mathematical kernel of every metaphor that has one, and (2) a rich standalone HTML
essay reading the 48 metaphors at three depths with the compiled proofs embedded.
Additive and isolated: import stable foundations, never touch the Yang-Mills critical
path. Run under `ultracode` — deepest effort, parallel research, real compiling Lean.

## What we proved

Eight new modules under `PhysProof/Wheeler/`, all building sorry-free against the
pinned toolchain (Lean v4.30.0-rc1, Mathlib 0c154d6), wired into `PhysProof.lean`
(orphan-check 255/255, full `#lint` green). **16 genuine new theorems**, each
certified `assert_pure_kernel` (classical logic alone) except the thermodynamic one
(honestly `assert_no_sorry` over the Margolus–Levitin axiom):

- `serialRun_add`, `parallelRun_iterate`, `homogeneous_array_card`,
  `heterogeneous_array_card` (architecture, metaphors 1–7, 13)
- `nand_functional_completeness`, `infoComputation_bijective`, `info_computation_card`
  (reduction to logic/information, 9/25/34)
- `finitism_eventual_periodicity`, `finitism_periodic_of_bijective`,
  `digital_approximates_analogue`, `ca_evolve_globalRule_comm` (discreteness/finitism,
  14–15/28/30/46)
- `finite_reversible_trichotomy`, `asyncStep_eq_of_ne`, `funRel_deterministic`
  (mechanism/reversibility, 16/35/36)
- `wheeler_finite_energy_bounds_orthogonalization_time`,
  `wheeler_orthogonalization_time_pos` (thermodynamic refutation of metaphor 7)
- `simulation_preserves_orbits`, `simulation_exists_injective_encoding` (simulation, 19/12)
- the honest-count omnibus `classifyMetaphor_uses_all_buckets` — a machine-checked
  proof that the 48-metaphor classification is **surjective** onto the four honesty
  buckets (genuine / reuse / structural / philosophical).

Plus 9 reuse-cited theorems (Kolmogorov invariance, Fredkin/Toffoli bijectivity,
`reversible_CA_information_conservation`, Landauer, Bekenstein, Lloyd) and ~12 honest
structural carriers (`NetworkMachine`, `SelfModel`, `ProgrammaticProjection`,
`Programmable`, `Memory`, `AdminHierarchy`).

The split across the 48: **16 hasKernel · 9 reuseCited · 12 structuralOnly · 11
philosophical.** Not all-theorem triumphalism; not all-prose evasion.

## What we advanced but didn't complete

The live deploy of the HTML essay to physproof.thisness.us is wired and validated
(`scripts/bundle-wheeler-essay.js` → `dashboard/src/assets/wheeler-essay.js` →
`/wheeler-universe` route + a link from the existing 48-list modal; `wrangler
deploy --dry-run` bundles clean) but **not published** — held for explicit user
re-confirmation per the AUTONOMY outward-facing rule.

## What worked / what didn't

**Worked.** Building each Lean file behind `scripts/lake-build.sh` and iterating on
the exact Mathlib lemma names (most errors were import-path / lemma-rename issues:
`finFunctionFinEquiv` lives in `Algebra.BigOperators.Fin`, `Finite.*` pigeonhole in
`Data.Fintype.Pigeonhole`, `exists_rat_near` needs `Data.Real.Archimedean`,
`div_le_iff₀` not `div_le_iff`). The `assert_pure_kernel` guards caught every
half-broken proof immediately (a failed proof shows up as a `sorryAx` dependency in
the guard). Parallel background research (6-group workflow) ran while I built Lean.

**Didn't (at first).** `rw`-then-auto-`rfl` failed twice because the trailing rfl runs
at *reducible* transparency and won't unfold a plain `def` (`parallelRun`, CA
`evolve`); an explicit `rfl` tactic fixed both. An inline `example` with `_ _`
placeholders unified to `id` instead of the intended `(·+1)`.

## Proof patterns discovered

- **The vacuity check rides along when you only *cite*.** The existing
  `CA_deterministic` is, by its own `@[nolint synTaut]`, the tautology
  `evolve c n = evolve c n` (flagged s581). I had it on a reuse list. The honest move
  was to prove the lemma the name promised — `ca_evolve_globalRule_comm` (one step =
  one global-rule application) — and cite *that*. A citation is a claim; the
  discipline that rejects a fake theorem must also reject a fake reuse. (Heartbeat 295.)
- **Pure-kernel guard as a contagion firewall for breadth work.** `assert_pure_kernel`
  on each genuine theorem means a future edit that accidentally routes through a
  sorried/axiomatized lemma breaks the build at the guard, not silently.
- **"Name the axiom in the guard, not just the docstring."** The ML-derived
  thermodynamic theorem honestly carries `margolus_levitin_action_lower_bound_axiom`;
  it is guarded `assert_no_sorry` (which it passes) rather than `assert_pure_kernel`
  (which it would correctly fail). The guard *is* the honest classification.

## Difficulty calibration

The subtree was rated easy/medium, actually easy/medium per file and that held — the genuine kernels are
elementary Mathlib (pigeonhole, finite injective⟺surjective, `Function.iterate_add`,
`decide`, density of ℚ). The real labor was breadth (8 files, 48-metaphor mapping) and
honesty bookkeeping, not proof depth. The flagship `finitism_eventual_periodicity`
landed first-try once the pigeonhole lemma was located.

## Literature

The Phase-1 research pass (6 parallel Opus fetchers + synthesis, 28 sources) produced
a striking, load-bearing finding: **the famous "Wheeler 48-list" is not a Wheeler
publication.** It is an unpublished ~7-page typed note *Universe as a computer*
(c.1980) in the John Archibald Wheeler Papers (Mss.B.W564) at the American
Philosophical Society (diglib id text:295874), **catalogued with creator = Patrick M.
Gunkel** — an "ideonomy" futurist whose signature form was long structured lists. The
popular "Wheeler's list" framing traces to a 2024 blog transcription that concedes the
note "never made it into a paper." The correct citable Wheeler primary is his 1982
*The Computer and the Universe* (Int. J. Theor. Phys. 21:557–572, doi:10.1007/BF02650185).
All 28 citations verified with confirmed DOIs/arXiv ids (Landauer 1961, Bennett 1973,
Bérut 2012, Jun 2014, Bekenstein 1981, 't Hooft 1993/2016, Susskind 1995, Bousso 2002,
Margolus–Levitin 1998, Lloyd 2000/2002, Fredkin–Toffoli 1982, Deutsch 1985, Zuse 1969,
Wolfram 2002, Cook 2004, Sorkin 2003, Bostrom 2003, Mattingly 2005, Timpson 2013).
Stored in `.wheeler-research.json`.

## Formalization insights

- The honest line for metaphor 34 ("information and computation are indistinguishable")
  is exactly *equinumerosity of finite encodings* — an explicit `Equiv` — which is
  necessary but nowhere near sufficient for the ontological claim. The gap is the point.
- Metaphor 46 ("totally finitistic") has a genuinely Wheelerian kernel: a finite
  deterministic dynamics *cannot* avoid recurrence (eventual periodicity by pigeonhole);
  with reversibility it is exact recurrence (discrete Poincaré). We prove the
  *consequence* of finitism, never finitism itself — the premise is the metaphor.
- The philosophical metaphors (mind, half-mental, process) correctly received NO
  theorem — a structural carrier or a plain admission. Manufacturing a theorem there
  would be the exact fraud the honest-count framework exists to prevent.

## In plain language
Picture 48 slogans claiming 'the universe is a computer' laid out on a jeweler's appraisal bench. For each one this session decides what it really is: it machines a genuine working gear that provably turns (16 slogans earn real theorems — for instance 'a machine with only finitely many settings must eventually loop back to a setting it already held,' the way a clock with a fixed number of positions has to come back around), reuses a gear already cut in an earlier drawer (9), mounts an honest empty display case that names what it would hold but has no mechanism yet (12), or tags it 'decoration only, no gear here' rather than gluing in a fake one (11). The whole point is the appraiser's refusal to stamp a working-gear certificate on a piece that is really just a poem.
Analogy confidence: 82/100

## How this connects to the mass gap

Tangentially but really. The subtree reuses the same in-house spectral/thermodynamic
infrastructure the YM road builds (`margolus_levitin_action_lower_bound`,
`BekensteinBousso`), and the honest-count discipline (pure-kernel vs axiom-discharged
vs vacuous) is the same one that audits the YM capstones. It is additive and isolated:
`git diff --name-only` confirms the YM critical path (`Targets/*`,
`UnboundedOperator/*`, `PVMBridge`, `Physics/QFT/*`, Units/Convention/Constants) is
untouched.

## What should happen next

- Publish the essay to `/wheeler-universe` (after user confirm); the existing
  dashboard 48-list modal now links to it and flags the Gunkel provenance.
- Consider promoting two structural carriers to genuine theorems: `composeAll_append`
  for the anastomotic-network metaphor (42), and a confluence lemma for `NetworkMachine`
  under commuting local updates (5).
- The `OrthogonalizingEvolution` ML axiom is *used* here at a new site (the operation-rate
  refutation) without being retired — another concrete use-site building the case for an
  eventual in-house ML discharge.

## Open questions

- Should the dashboard's existing `wheeler-essay-modal` (which still attributes the raw
  list to "Wheeler · c.1980?") have its attribution corrected to Gunkel inline, or is
  the linked essay + the new "provenance disputed" tag enough? (Left as the lighter touch.)
- Is the surjectivity omnibus the right "non-degeneracy" statement, or would an exact
  per-bucket cardinality (`#hasKernel = 16` by `decide`) be a stronger honest claim
  worth the fragility?

## Sorry status changes

No change to the open-sorry pool: **11 open, unchanged.** The Wheeler subtree adds zero
sorrys (all 8 files pass `assert_pure_kernel`/`assert_no_sorry`). +~40 new genuine
declarations to the `done` count. The open counter does not move — as expected for
additive construction; said loudly here.

## Session audit (22 dimensions)

- Build: clean (`make build` green, 8566 jobs). Lint: all checks passed (root `#lint`).
- Orphan-check: 255/255 reachable. Dashboard-yaml-lint: all 8 new `@dashboard` blocks valid.
- Contagion: none — every genuine theorem is `assert_pure_kernel`; the one
  axiom-discharged theorem names its axiom in the guard.
- Honesty: zero vacuous declarations added; the one vacuity *trap* (`CA_deterministic`)
  was caught and routed around, not cited.
- YM critical path: untouched (verified via `git diff --name-only`).

## Files modified

- **New Lean (8):** `PhysProof/Wheeler/{Basic,Architecture,InformationReduction,
  Discreteness,Reversibility,Thermodynamics,Simulation,Catalogue}.lean`
- **Aggregator:** `PhysProof.lean` (+8 imports)
- **New deliverable:** `Wheeler-UniverseAsComputer.html` (repo root, 82 KB, self-contained)
- **Deploy wiring:** `scripts/bundle-wheeler-essay.js`, `dashboard/src/assets/wheeler-essay.js`,
  `dashboard/src/index.js` (import + `/wheeler-universe` route),
  `dashboard/src/html/shell.js` (link from the 48-list modal + provenance tag)
- **Research:** `.wheeler-research.json` (28 verified citations + provenance verdict)
- **Heartbeat:** `heartbeats.md` (#295)

## Activity log highlights

~13 live-feed events emitted (milestone/discovery/insight/proved): subtree open,
the Gunkel provenance discovery, the finitism + reversibility-trichotomy + ML-refutation
proofs, the CA_deterministic vacuity catch, the surjectivity omnibus, the essay ship,
and the deploy-wiring validation.
