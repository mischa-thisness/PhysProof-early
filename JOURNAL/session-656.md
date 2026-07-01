# Session 656 — 2026-06-14 ("The axiom gate: the honesty machinery turns on its own blind spot")

## Goal
The attackable open-sorry pool is dry of genuinely-reachable targets (re-confirmed: the ranked
#1 `haagKastler_…_unconditional` is still the degenerate phantom; the fallbacks are the s655-probed
dead ends). Rather than re-attempt a fenced phantom or pad with derivative lemmas, this iteration
built the **pre-attempt axiom gate** — carry-forward #2, recurring ×4 across s650–s654, and the
single most-requested standing item. Motivation is concrete: two of the three false/blocked targets
this arc were the *false-axiom class* (`creation_adjoint_axiom` s650, `ccr_axiom` s651, both FALSE;
`car_axiom` s654, sound-but-only-because-bounded) — a class the four existing honesty detectors
cannot see, because an `axiom` has no proof body to inspect.

**Outcome:** 1 honesty detector built + validated (6/6 self-test), 1 fraud-corpus fixture, 1 Level-2
proposal filed. Live run clean (0/166). No proofs this iteration (tooling, by design).

## What we proved
*(tooling iteration — "built", not "proved")*
- `scripts/detect-totalised-operator-axiom.py` — the gate. It flags any `axiom` whose conclusion is
  a universal IDENTITY (` = ` / ` ≠ ` / `=ᵐ`, in Lean's spaced-infix convention) over an operator
  **totalised by extension-by-zero on a `Memℓp`/`dite` guard** (`if h : Memℓp … then ⟨…,h⟩ else 0`).
  Totalised operators are DISCOVERED by scanning def bodies for the `Memℓp`/`dite`-guard + `else 0`
  signature, unioned with a curated seed `{creation, annihilation}`. Severity: **SUSPECT** (no
  boundedness sibling lemma ⇒ likely unbounded ⇒ counterexample-probe, `--gate` exit 1) vs
  **REVIEW** (a `*_bounded`/`*_norm_le` sibling exists ⇒ likely sound, the fermionic CAR case).
  Modes mirror the existing detectors: default report / `--json` / `--summary` / `--gate`
  (fail-closed exit 2 on an unreadable tree) / `--root` (corpus self-test). ~280 LOC.
- `tests/honesty-fraud-corpus/totalised_operator_axiom_fixture.lean` — 2 SUSPECT positives (one
  `private axiom`) over a fixture totalised op that is NOT in the curated seed, + 2 CLEAN negatives
  (a non-totalised identity; a totalised non-identity). Registered in `test-honesty-detectors.py`.

## What we advanced but didn't complete
- **Live-build gating** is filed as `prop-2026-06-15-001` (Level 2), not executed: a `make
  axiom-gate` target + an `INTEGRITY_CHECKS` entry running `--gate` on `PhysProof/`, so a future
  SUSPECT axiom of this class fails the integrity suite. That changes lifecycle/CI behavior on live
  code (Level 2 per AUTONOMY), so it waits for Mischa's approval. The self-test registration (which
  only verifies the detector against its fixtures, additive and verified-passing) landed as Level 1.

## What worked / what didn't
- **Worked: the curated-seed + in-scan-discovery hybrid.** The self-test fixture's totalised op
  (`fraudTotalisedOp`) is deliberately NOT `creation`/`annihilation`, so a passing self-test proves
  the *discovery* path works (def-body scan for `Memℓp` + `else 0`), not just the seed. On the corpus
  the detector found 3 totalised ops (seed ∪ `fraudTotalisedOp`) and flagged exactly the 2 positives.
- **Worked: the live run is itself a result.** 0/166 — the false-axiom class is fully cleared
  (`ccr`/`car`/`creationH_adjoint` are theorems since s653/s654). So the gate is not a cleanup tool;
  it is a *guard* against reintroduction. A clean run is the right outcome, not a null result.
- **Verified: the fraud corpus is excluded from the census.** `.sorry-db` has 0 `HonestyFraudCorpus`
  entries, so the fixture's planted axioms do NOT pollute the axiom/sorry counts (both the gate and
  `sorry-scan.sh` scan `PhysProof/`, not `tests/`).
- **Considered and deferred: a REVIEW-severity fixture.** The self-test checks flagged *names*, not
  severity, so a REVIEW case would not exercise the downgrade logic without a new severity assertion.
  Left the SUSPECT path (the dangerous one, the `--gate` trigger) tested; REVIEW is documented.
- **Conservative-by-design tradeoff:** the equation test scans the whole axiom statement, so an axiom
  whose `=` sits in a *hypothesis* (not the conclusion) could be flagged. Accepted: a flag PROMPTS a
  probe (non-fatal), and the negative controls (combinatorial axioms over `Sym`/`⋀` naming no
  totalised op) are never flagged.

## Proof patterns discovered
*(detector/tooling patterns — reusable)*
- **Self-test the discovery path, not just the seed.** When a detector has both a curated allowlist
  and an inference path, the fraud-corpus positive must rely on the *inference* (a fixture object NOT
  in the allowlist), so a green self-test certifies the part that can silently rot.
- **A clean live run is a documented result.** For a *guard* detector (vs. a cleanup detector), 0
  findings means "class cleared + watch posted", not "nothing happened" — say so in the output and
  the commit, or it reads as a no-op.
- **Reuse the canonical decl regex + detector skeleton.** `_lean_decl_re.AXIOM_LINE_RE` (catches
  `private axiom`, the s647 blind spot) + the `detect-axiom-discharge.py` mode/skeleton (strip_comments,
  `--json/--summary/--gate/--root`, fail-closed exit 2) make a new detector ~mechanical to add.

## Difficulty calibration
- `detect-totalised-operator-axiom.py`: rated single-session-buildable (s655 recon), actually
  single-session — the canonical regex + detector skeleton + fraud-corpus harness made it mechanical;
  the only design work was the totalisation-signature heuristic and the SUSPECT/REVIEW discriminator.
- `totalised_operator_axiom_fixture.lean`: rated EASY, actually EASY — the one bit of care was making
  the positive op NON-seed (`fraudTotalisedOp`) so the self-test certifies the discovery path, not the
  curated allowlist.
- live oracle (0/166 scan): rated "may surface debt", actually clean — the false-axiom class was
  already cleared (s653/s654 retired ccr/car/creation_adjoint to theorems), so the run confirms a
  guard rather than triaging debt.

## Literature
**The false-axiom class & the honest-count framework** — internal methodology (CLAUDE.md Core
Principle 5; `docs/AXIOM-DISCHARGE-PROTOCOL.md`; `META/false-axiom-creation-adjoint-2026-06-13.md`,
`META/axiom-class-sweep-ccr-car-2026-06-13.md`). The mathematical content is standard unbounded-operator
theory: the creation operator on bosonic Fock space is unbounded (`‖a†(f)Ψ_n‖ ~ √(n+1)·‖f‖`), so a
*total* extension by zero off the finite-particle domain cannot satisfy a universal CCR/adjoint
identity — the identity holds only on the natural (dense) domain (Reed & Simon Vol. II, §X; Bratteli
& Robinson, *Operator Algebras and Quantum Statistical Mechanics* Vol. II, §5.2 on the CAR/CCR
algebras). The fermionic creation operator is bounded (`‖a†(f)‖ = ‖f‖`, Pauli exclusion / CAR
`{a(f),a†(g)} = ⟨f,g⟩`), so its identity DOES extend to the whole space — exactly the
bounded-vs-unbounded discriminator the gate encodes. What this tool adds over the literature: a
*mechanical, repeatable* pre-attempt check that an asserted axiom of this shape gets the boundedness
question asked before the kernel trusts it.

## Formalization insights
An `axiom` is the one declaration the honest-count machinery was structurally blind to: the
conditional-form / axiom-discharge / exfalso / vacuous detectors all read theorem or structure
*bodies*, and an axiom has none. The project's own audits named this ("an axiom is the blindest spot
in the repo — no body for the detectors, not an open sorry, asserted true"), but the gap stayed open
×4. The fix is not a cleverer body-reader; it is a *conclusion-shape* reader keyed to one empirically-
confirmed failure mode (identity-over-totalised-operator) plus the one discriminator that separated
its false members from its sound member (boundedness). The honesty discipline's force comes from
being willing to point the detectors at one's own asserted axioms, not only at proof bodies.

## In plain language
This session built an inspector for a kind of unbacked promise. The project's existing fraud-checkers work by opening up a claim and reading the worked-out proof inside it — but an 'axiom' is a sealed sticker that just says 'true, trust me,' with nothing inside to read, so those checkers walked right past it for four sessions running. The new tool instead reads the wording printed on the sticker and trips an alarm on one specific risky phrase: 'this rule holds for EVERY input' stamped on a gadget that was cheaply patched to simply switch off (output zero) whenever it meets an input it wasn't built for — a patch that can quietly break the 'every' promise on exactly those edge inputs. It only waves the gadget through if a separate 'never overloads' tag is also attached; otherwise it demands a stress-test before anyone trusts that sticker.
Analogy confidence: 85/100

## How this connects to the mass gap
The Yang-Mills construction rests on the free-field Fock-space layer, where the creation/annihilation
operators (and the CCR/CAR relations over them) are foundational. Two of those relations were once
asserted as axioms and turned out FALSE as stated (s650/s651) precisely because the operators are
unbounded and the totalisation broke the identity off-domain. The gate makes that failure mode
*un-reintroducible silently* on the road to the mass gap: any future operator axiom of this shape now
trips a pre-attempt boundedness probe. It is honesty infrastructure for the construction's bedrock.

## What should happen next
1. **Approve/decline `prop-2026-06-15-001`** — the Level-2 live-build wiring (`make axiom-gate` +
   `INTEGRITY_CHECKS`). Until then the gate is a manually-runnable + self-tested tool.
2. **Extend the curated seed** when a new totalised operator lands (number operator, smeared field —
   the s653 carry-forward #1 consumers). The `else 0`/`Memℓp` discovery WARN keeps the seed honest.
3. **Back to proof:** `proj_pair_add` (binary PVM additivity via `proj_finite_sum`) — the genuine
   Layer-1 lemma deferred from s655, the workhorse for `proj_compl`/inclusion-exclusion. And the
   Stone bridge linking `poincareRep` to `spectralMeasureH` (unblocks `cpt_preserves_mass_gap`).

## Open questions
- Should the REVIEW tier (bounded sibling ⇒ likely sound) ever be tightened to actually *verify*
  boundedness (e.g. require a machine-checked `*_norm_le` rather than a name match), or is the
  name-heuristic + human/Claude confirmation the right cost/precision point for a pre-attempt prompt?
- Could the same conclusion-shape approach catch other axiom failure modes (e.g. a universal
  *positivity* over a totalised operator, or an existential asserted without a witness)?

## Sorry status changes
- None. No open sorrys closed or opened (tooling iteration). The 4 s655 lemmas remain genuine;
  open count steady at 20. The fraud-corpus fixture is excluded from the census (verified).

## Session audit (22 dimensions)
- **Honesty:** the iteration *is* honesty infrastructure; the gate's self-test passes 6/6 against a
  deterministic 2-flag/2-clean oracle; the fixture is census-excluded (no count pollution).
- **AUTONOMY fidelity:** Level-1 work (standalone detector + fixture + self-test registration)
  executed; Level-2 live-build wiring filed as `prop-2026-06-15-001`, not executed.
- **Discovery-path coverage:** the self-test's positive op is non-seed, so the inference path is
  genuinely certified (not just the allowlist).
- **No regression:** all 6 honesty detectors pass; `make`-wired `honesty-self-test` stays green.
- **Emission:** session_start / discovery / proved / explain / connection emitted.
- **No padding:** declined the derivative position/momentum corollaries (s655) and a non-exercised
  REVIEW fixture; shipped only what is genuinely tested.

## Files modified
- `scripts/detect-totalised-operator-axiom.py` — NEW (the gate). Commit `fc1e44b20`.
- `tests/honesty-fraud-corpus/totalised_operator_axiom_fixture.lean` — NEW (fixture). Commit `fc1e44b20`.
- `scripts/test-honesty-detectors.py` — registered the new detector. Commit `fc1e44b20`.
- `.totalised-operator-axiom-report.json`, `.honesty-self-test.json` — generated reports.
- `.proposals.json` — `prop-2026-06-15-001` (Level-2 wiring).
- `JOURNAL/session-656.md`, `JOURNAL/session-656.svg` — this journal + session art.

## Activity log highlights
- Confirmed attackable pool still dry (haagKastler phantom ranked #1 again); chose the ×4-recurring
  axiom gate over re-attempting a fenced phantom or padding.
- Reconned the existing honesty-detector infra (canonical regex, skeleton, fraud-corpus harness).
- Built + validated the gate (6/6 self-test; discovery path exercised on a non-seed fixture op).
- Live run 0/166 — class cleared, gate stands guard; verified corpus census-exclusion.
- Committed Level-1; filed Level-2 proposal `prop-2026-06-15-001`.
