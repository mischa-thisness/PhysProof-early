# PhysProof: Physics, Computation, and Information — Formalized

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the
relationship between physics, computation, and information.

**Three anchors, one emerging shape.**

- **Yang-Mills mass gap** — a $1M Clay Millennium Prize problem. Full
  scaffolding: unbounded operator spectral theory, PVM integration,
  Stone's theorem, the Wightman axioms (first formalization in any proof
  assistant), the 10-step constructive proof chain DAG, 2D SU(N) exact
  solution as toy-model validation.
- **Wheeler's "It from Bit"** — physical reality emerges from information.
  A 95-character Brainfuck gap detector, BF→register-machine simulation,
  the `ItFromBit` capstone (zero sorrys, zero axioms), the Cubitt–Perez-Garcia–Wolf
  undecidability on the other side of the boundary, and Bell's theorem
  ruling out the hidden-variable misreading.
- **AWARENESS** (session 257, paper published 2026-04) — a four-condition
  structural predicate `IsAware ε` (A1 alphabetization closure + A2
  thermodynamic grounding + A3 honest self-accounting + A4 empirical
  coupling), strictly weaker than phenomenal consciousness, that PhysProof
  itself satisfies as a subject matter. Lean anchors:
  `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms) +
  `PhysProof/Foundations/Awareness/PhysProof.lean` (axiom-discharged
  capstone + honest `_unconditional` sorry companion).

**Emerging shape — three Triangle families across the Foundations
subdirectory.** Sessions 272–281 ran the Triangle pattern to completion
across three distinct physics families, each witnessing three existing
`Validation/` Measurements as a type-level Triangle structure with a
shared through-line:

| Family | File | Shared role |
|--------|------|-------------|
| Info-thermodynamic | `InformationThermodynamics/Triangle.lean` (s272, Tet at s275) | `kT ln 2` fixed point across energy/work/time |
| Holographic | `Holography/BekensteinBousso.lean` (s276, Tet at s279) | geometric constant `1/4` across weak-gravity / horizon / covariant |
| Pregeometric | `Pregeometry/Triangle.lean` (s280, Tet at s281) | minimum discrete quantum ≥ 1 across causal-set / spin-network / LQC-bounce |

Each family has a Triangle (3 vertices) and a Tetrahedron (Triangle + 1
operational vertex): session 275 added Moreva 2014 visibility as the
info-thermo 4th vertex; session 279 added GW150914 dynamic formation as
the holographic 4th vertex; session 281 added the Barbero-Immirzi
parameter as the pregeometric 4th vertex. Each operational vertex plays
a distinct role from its three theoretical siblings (visibility vs
action bound, dynamic vs static regime, calibration vs minimum quantum).

Sessions 276–278 also added `Holography/AreaTheorem.lean` — the Hawking
1971 area theorem witnessed via GW150914 (62.2² > 36² + 29²). Together
these six structural modules form a stable, symmetric 3 × 2 matrix of
Foundations content across three subdirectories.

The Triangle pattern is now a proper template rather than a coincidence
of the first extraction. Future candidates should have a genuinely novel
shared structural role, not merely three Measurements that coexist.

Between the three anchors and around the emerging shape sit Kolmogorov
complexity, the Solomonoff prior, constructor theory, the Bekenstein
bound, reversible computation, the Born rule from algorithmic probability,
pregeometry (causal sets + Regge + tensor networks + LCQFT), grand
unification (SU(5) → Spin(10)), Jacobson's derivation of the Einstein
equations, and — since April 2026 — an auditable honest-count framework
that distinguishes genuine proofs from conditional-form, axiom-discharged,
or vacuous "done" work.

**Companion paper** (session 306, April 2026): *The In-Verse Elephant,
Compiled* (`Papers/in-verse-elephant/`). A reply to Curt Jaimungal's
*Reverse Elephant* plenary (Mind at Large, 15 April 2026) that compiles
Jaimungal's four phenomena (Anamorphosis / Blocked / Cornucopia /
Diagonalisation) plus the paper's in-reply fifth (Phantom) into a
machine-checkable correspondence with the five-bucket honest-count
classifier. Lean anchors in
`PhysProof/Foundations/Metatheory/{RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps}.lean`.
Three paper §8 admissions land as permanent sorrys; four paper §4
gap-closures land as theorems over the AWARENESS conditions; the §5-§6
sheaf-theoretic reading lands as a five-axiom skeleton (research
direction).

Real, long-term open-source research. Every line typechecks. Every `sorry`
is intentional and documented. Nothing is faked — see **Core Principles**.

## General Principles

Before non-trivial changes, restate: (1) goal, (2) approach, (3) files you'll touch. Wait for confirmation.

Before marking any task complete, show validation output (`lake build` for Lean, syntax validation for HTML/JS).

## Core Principles

1. **Everything must typecheck.** `lake build <Target>` for fast iteration, full `lake build` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-first.** Search Mathlib before defining anything. Use `exact?`, `apply?`, search `.lake/packages/mathlib/`. Never redefine what Mathlib has.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **NEVER fake a proof.** The most important rule:
   - **NEVER weaken a type signature to `True` or `∃ x, True`.**
   - **NEVER replace `sorry` with `trivial` on a vacuous statement.**
   - **NEVER claim sorry-free by weakening statements.**
   - **NEVER repackage hypotheses as the conclusion via tuple projection.** If
     your theorem takes `(hgap : hasMassGap Δ)` and concludes `∃ Δ, hasMassGap Δ`,
     it is a specification, not a proof — run `make conditional-form` to detect
     this pattern, and add a `*_unconditional` sorry companion (see below).
   - **NEVER discharge a theorem via `theorem foo := some_axiom_name args` if
     that axiom IS the conclusion.** Run `make axiom-discharge` to detect.
   - **NEVER close a theorem with `exfalso` from an unsatisfiable hypothesis**
     (False → anything). Run `make exfalso` to detect.
   - **The sorry scanner counts tokens. You are responsible for honesty beyond what scanners detect.** A `def foo : True := trivial` is fraud. So is
     `theorem foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩`.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Conditional-form check** (session 247): Does the theorem take the conclusion as a hypothesis and repackage it? If the body is `⟨a, b, c, ...⟩` projecting binder names into an existential, that's specification, not proof. `make conditional-form` detects this.
4. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
5. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Honest-Count Framework (session 247)

Not every typechecking declaration counts as a "proof." The project tracks
four structurally distinct kinds of "done" declarations, aggregated by
`scripts/classify-proof-kind.py` into `.proof-kind-summary.json`:

| Kind | Meaning | Detector |
|------|---------|----------|
| **genuine** | Proof does real mathematical work | default (what the dashboard's "honest proved" count shows) |
| **specified** | Conditional-form: theorem takes conclusion as input, projects via tuple | `detect-conditional-form.py` |
| **axiom-discharged** | Proof body is `some_axiom args` | `detect-axiom-discharge.py` |
| **vacuous** | `exfalso` from false hypothesis, or conclusion is `True`, or structured triviality | `detect-vacuous.py` + `detect-exfalso-vacuous.py` |

Run `make honest` for the markdown breakdown. Run `make honesty` to execute
all four detectors plus the classifier. The dashboard's "proved" pill is
clickable — the modal shows the same breakdown live.

**Policy**: Every headline-class theorem (capstone, milestone, Clay-class)
must have an honest `_unconditional` companion alongside its conditional-form
variant. The companion states the claim *without* taking the conclusion as
input and has a `sorry` body. Session 247 established this pattern; the set
is currently 20 conditional-form capstones (session 306 added
`state_to_measurement_closure_via_A2_A3`). See `yang_mills_existence_and_mass_gap_unconditional`
and siblings as the template.

**Silent findings**: the session-247 audit exposed a class of "silent
axiom-discharged" theorems — detected by the scanner but not tracked in
`.sorry-db`. As of session 273 the silent count is 0: the 60 silent findings
flagged in 247 were converted into tracked sorrys or honest theorems across
sessions 248–265. Keep this at 0: any new axiom-discharge must either live
in `.sorry-db` or in `PhysProof/Axioms/MathLibDebt.lean` with a retirement
plan.

## Blocker Classification

When stuck on a sorry, classify it:

| Type | Symptom | Response |
|------|---------|----------|
| **Architectural** | Entire pipeline blocked, needs infrastructure not proof | Build the infrastructure first (e.g., `stepApprox_convergence` blocking 6 downstream) |
| **Circular** | Strategy assumes its conclusion | Restructure the theorem statement or decompose differently |
| **Conditional-form** | Theorem takes conclusion as hypothesis (detected by `make conditional-form`) | Keep as reduction lemma; add `*_unconditional` honest companion with `sorry` |
| **Axiom-discharged** | Body is `some_axiom args` where axiom IS the conclusion (detected by `make axiom-discharge`) | Keep the axiom for now; prefer shrinking to Mathlib-debt or eliminating entirely |
| **False** | Provably impossible or malformed | Tag with `@audit false-statement`, document, move on |
| **Mathlib-blocked** | Missing upstream Mathlib infrastructure | Tag as `mathlib-blocker` in `.sorry-db`, don't waste time |

Classification is a verdict, not a shortcut. See **Effort Protocol** below — a sorry may only be labeled with one of these categories *after* the per-target effort minimum is met. Early classification is the #1 premature-abandonment failure mode.

### Target classes (session 308)

Orthogonal to the classification above, `scripts/_sorry_classify.py` routes
every open sorry into one of three classes **before** the effort audit runs.
This was added after session 307 when the effort audit was flagging three
paper-§8 admissions as `RED / KEEP TRYING` — a direct policy contradiction.

| Class | Tags triggering it | Treatment |
|-------|--------------------|-----------|
| **permanent** | `permanent-by-design` · `honest-open-gap` · `paper-admission` · `in-verse-elephant-§8` | Surfaced only in the `Permanent admissions` briefing section. **Project policy: DO NOT DISCHARGE.** The sorry IS the content. Never appears in Effort audit, Strategy cards, Top proof targets, or Plausible plays. Closing one without corresponding paper revision falsifies the framework. |
| **fatigued_blocker** | `mathlib-blocker` + status = `stuck` | Surfaced in a dedicated "Fatigued Mathlib blockers (informational, not under-invested)" block. No RED / KEEP TRYING framing — repeated retry without upstream Mathlib infrastructure is not the answer. Named-referent blockers stable across sessions. |
| **attackable** | everything else | Normal Effort Protocol treatment (RED/YELLOW/GREEN, ladder, tokens-as-quota). |

The classifier is the one place in the codebase that owns the tag-to-class
mapping. `effort-check.py`, `strategy-card.py`, `compose-briefing.py`, and
`regime-detect.py` all consume it — extending the permanent set means
editing `PERMANENT_TAGS` in `scripts/_sorry_classify.py` and nothing else.

## Effort Protocol

Claude under-invests in proofs by default. Concision bias + first-strategy anchoring + "deliver progress" pressure cause abandonment at 2–5 attempts / ~100k tokens when the target is still tractable. Full protocol: **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)**. Short form:

**Per-target minimums before declaring blocked / falling back to `sorry`:**

- ≥ 5 attempts logged in `.sorry-db` (`scripts/attempt-log.py`)
- ≥ 3 structurally distinct strategy families (not 5 tactic tweaks)
- ≥ 3 `example` / `#check` probes in-file to validate types
- ≥ 1 Mathlib search with grep/exact? output recorded
- ≥ 1 counterexample attempt (`decide`, `norm_num` on concrete instance)
- ≥ 200k tokens spent *on this target* (tokens are not scarce — the 5h budget exists to be spent)

Run `make effort TARGET=<name>` for the verdict. **RED verdict = keep trying**, regardless of subjective sense that it's blocked.

**Attempt ladder** (structurally distinct strategies, in order):

1. Mathlib lookup (`exact?`, `apply?`, grep `.lake/packages/mathlib/`)
2. Direct approach (most natural given the statement)
3. Decomposition (stub key lemmas as `axiom`, verify composition typechecks)
4. Alternative strategy (fundamentally different from #2)
5. `make prove TARGET=<name>` — 3 parallel agents, first wins
6. Re-run Statement Verification Protocol (suspect the statement)
7. Only then: Mathlib-gap classification with named missing lemma

**Vocabulary ban.** The following are not allowed in journals/commits/notes without the specified concrete referent:

| Banned without evidence | Required |
|-------------------------|----------|
| "Mathlib-blocked" | Name the specific missing lemma + signature |
| "Needs infrastructure" | Name the specific def/instance/tactic missing |
| "Circular" | Show the circle: *"A needs B; B unfolds to C; C depends on A"* |
| "False statement" | Provide a concrete counterexample |
| "Too hard" | Log ≥ 5 attempts first |
| "Stuck" | Cite the specific error message + line number |

**Pre-`sorry` post-mortem (mandatory).** Before any `sorry` fallback: log a 4-part post-mortem via `attempt-log.py` with `--strategy POSTMORTEM`. Structure: (1) what I tried, ladder steps; (2) specific Lean errors; (3) what would unblock (named referent); (4) what next session should try first.

**Pivot rules:**
- Same strategy + 2 tactic tweaks still failing → escalate, don't tune
- 3 strategies exhausted → `make prove TARGET=X` (parallel dispatch)
- 5 strategies exhausted, no counterexample → re-suspect the statement
- All ladder steps + post-mortem done → classify with named blocker, move on

Pivot *fast* between strategies; persist *long* on the target.

**Tokens-as-quota:** expected spend per difficulty — TRIVIAL 10–30k, EASY 50–100k, MEDIUM 100–300k, HARD 300k–1M, CLAY multi-session. **If under expected spend and thinking of bailing → keep going.** If over bail threshold without proof → post-mortem and move on.

## Contagion Awareness

**A sorry in a definition body is far more dangerous than a sorry in a theorem proof.** A sorry'd `def` silently poisons every downstream declaration that uses its value — no `sorry` token visible at use sites. Currently: 13 sorry'd defs, 33 source-level downstream, 139 kernel-level transitive dependencies on `sorryAx`.

- Check `.contagion-db` before working on a sorry — it may be transitively poisoned
- `.contagion-db` tracks source-level chains (13 defs, 33 near users); `.kernel-sorry-db` tracks full `collectAxioms` transitive closure (139 declarations). `make contagion` reports both.
- Use `opaque` or `axiom` instead of `def ... := sorry` when the value matters downstream
- The 3 custom build-gated linters (`vacuousDecl`, `sorryInDef`, `barePropField`) catch the most dangerous patterns at compile time

## Physical Realism Principle

A definition that typechecks but doesn't match the physics is worse than a sorry with the right type signature:
- Does a physicist recognize their theory?
- Would this accept non-physical models? (Add conditions if yes.)
- Is operator domain handling correct? (#1 failure mode in formal QM.)

## Coding Standards

### Naming (Follow Mathlib)

Types: `CamelCase`. Definitions/lemmas: `camelCase` with dots. Hypotheses: `h`-prefix (`hsa`, `hm`, `hclosed`). Universe-polymorphic where possible (`{H : Type*}`).

### Documentation

Every public definition needs a docstring with physics context and references.

### Sorry Documentation

Add a brief `-- NOTE:` comment with the sorry. The `.sorry-db` auto-tracks structured metadata (difficulty, strategy, attempts, dependencies). For manual enrichment: `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."`.

After attempting a sorry, **recalibrate its difficulty** — sessions consistently find ratings wrong (TRIVIAL→HARD, HARD→proved-in-30-lines). Run `make calibrate`.

### Private Lemma Convention

**Avoid `private` on lemmas that may be useful in other files.** Session 150 wasted an agent because a proved lemma was private and inaccessible cross-file. If a lemma might be needed downstream, make it public.

### Honest `_unconditional` Companion Convention (session 247)

When a capstone theorem is conditional-form (takes conclusion as hypothesis),
**keep it** as a valid reduction lemma AND add an honest `*_unconditional`
companion that:
- States the same conclusion WITHOUT taking it as a hypothesis
- Has `sorry` as the body
- Links back to the conditional variant in the docstring
- Is tagged `honest-unconditional` in `.sorry-db`

Template (see `yang_mills_existence_and_mass_gap_unconditional` for the canonical example):

```lean
/-- **UNCONDITIONAL <Name> — OPEN.**

    <Honest statement without smuggled hypotheses.>

    Companion to the conditional-form `<name>` above (session N). -/
theorem <name>_unconditional (<only-really-given-inputs>) :
    <same conclusion> := by
  sorry
  -- NOTE: honest companion added session N.
```

All 20 flagged conditional-form capstones have companions as of session 247.

## Proof Patterns (Reusable)

These patterns appear across multiple sessions. Use them before reinventing:

1. **Monotone bounded → Cauchy:** If `aₙ` monotone+bounded in ℝ, then `aₙ → L` by `tendsto_atTop_ciSup`, so `‖Tₘx - Tₙx‖ < ε`. Used for PVM integral convergence.

2. **Sorry proof-irrelevance:** `integralBounded E f h₁ = integralBounded E f h₂ by rfl` — Lean 4's sorry is canonical, so different sorry proof terms produce definitionally equal values. Enables compositional reasoning.

3. **Structure extensionality via `mk.injEq`:** For nested structures (SpectralMeasure wrapping PVM), `funext + mk.injEq` lifts pointwise equality through all layers. Proved `spectralMeasure_unique` in 12 lines.

4. **Indicator truncation for dense domains:** To show D is dense, construct `xₙ = E({|f|≤N})x ∈ D`, show `xₙ → x`. Domain membership from uniform bound on truncated integrals.

5. **BF determinism for frame conditions:** Augment the main theorem's return type with a companion property. Then the companion follows from `bfMultiStep_terminal_eq` (terminal states unique). 6 lines instead of re-deriving the trace.

## Parallel Session Scaling

Practical limits from 10+ parallel sessions:
- **4-6 agents is the sweet spot.** 8+ agents hit API rate limits (8/12 throttled in one session).
- **Agents editing Lean files MUST use `isolation: "worktree"`.** Without isolation, agents edit in the shared worktree. Each edit invalidates .olean cache, each `lake build` spawns a fresh compilation of all dependencies. Lake doesn't lock — you get N concurrent compilations of the same .olean. Session 187: 9 concurrent ScanChecks compilations (16 min each) from one agent.
- **All build invocations MUST go through `bash scripts/lake-build.sh`.** The existing wrapper already has flock protection at `.lake-build.lock` (per-worktree), dashboard emission, and target-aware log reuse. When you or an agent fires raw `lake build`, you bypass the lock. Session 253 discovered agents were invoking `lake build` back-to-back within one worktree, producing intra-worktree stampede (load avg 119, 3× concurrent compiles of the same `.lean`). Mandatory replacement:
  ```bash
  bash scripts/lake-build.sh                       # full build (replaces `lake build`)
  bash scripts/lake-build.sh PhysProof.X.Y         # targeted
  LAKE_QUIET=1 bash scripts/lake-build.sh ...      # no -v flag
  LAKE_NO_EMIT=1 bash scripts/lake-build.sh ...    # skip dashboard emission
  ```
  Agent dispatch prompts MUST say "use `bash scripts/lake-build.sh`, never raw `lake build`." Also protects against Bash-tool timeout orphans: a timed-out parent's lake child keeps the lock, so the next invocation queues instead of racing.
- **Never mix infrastructure and proof agents.** Dashboard/docs agents context-switch and bleed proof velocity.
- **After proving sorrys, regenerate guards:** `python3 scripts/generate-guards.py` (run `make contagion` first).
- See `docs/PARALLEL-SESSIONS.md` for full protocol.

## JavaScript / HTML Editing

Never use regex-based string replacement on template literals. Always test-render after edits.

- **Apostrophe escaping:** Use double quotes: `"Sorry'd"`. NEVER `\u0027` (esbuild converts to `'`). NEVER `&#39;`.
- **Comment separators:** NEVER standalone `// ===...` before declarations (esbuild strips newlines). Use `// ===// Description`.
- **Puppeteer:** All launches MUST include `--use-gl=swiftshader` (Chrome 131+).
- **Smoke test:** `node tests/dashboard-smoke.js` before and after every dashboard edit.

## Dashboard Sync

After any commit that changes session journals, proofs count, or dashboard data, ALWAYS verify the dashboard SPA has actually been synced and deployed. Do not assume `make end` will propagate changes — run the sync explicitly and check the live URL.

**Exception: `Claude.Nature.md` auto-syncs via post-commit hook.** Since the v2 sync pipeline (session 267), `.git/hooks/post-commit` fires `scripts/sync-nature.sh` in the background when a commit touches Nature.md. The hook dedups via content-hash (`.sync-nature.last-hash`) so amends/rebases don't re-POST. Success/failure timestamped in `.sync-nature.log`. If a heartbeat doesn't appear on `https://physproof.thisness.us/api/claude-nature` within seconds of a commit, check the log — don't assume silent success. For a manual re-sync: `bash scripts/sync-nature.sh`. See `docs/DASHBOARD-GUIDE.md` for details.

## Lean Proof Workflow

- Never edit or 'fix' files from an in-progress parallel agent session unless explicitly asked.
- Before committing, run `assert_no_sorry` guards and the full build; stale guards have repeatedly broken builds.
- When generating new Lean files, compile incrementally file-by-file rather than batch-writing 10+ files and debugging at the end.

## HTML/JS Template Safety

When editing dashboard HTML that contains JS template literals, always escape backticks, quotes, and newlines carefully. After any such edit, fetch the deployed page and grep for blank-page / syntax-error symptoms before declaring done.

## SVG Art Generation

**You are the primary SVG artist.** Use as many tokens as you want to compose original, creative SVG art. Never delegate to scripts what your own creativity can produce.

### Three SVG moments per session

1. **Briefing SVG (session start):** After `make session` completes, compose an original SVG (viewBox `0 0 900 70`) that visualizes the session state — sorry counts, build status, completion percentage, mood. Emit via: `bash scripts/emit.sh insight "session_NNN" "<svg ...>"`

2. **Celebration SVG (each proved theorem):** When you prove a sorry, compose an original SVG (viewBox `0 0 900 70`) celebrating the specific theorem — what it means, what it unblocks, the difficulty you overcame. Emit via: `bash scripts/emit.sh insight "TARGET_NAME" "<svg ...>"`

3. **Session SVG (session end) — MANDATORY, hand-composed, no template.** Before running `make end` or `bash scripts/session-loop.sh resume`, compose a full session artwork (viewBox `0 0 900 300`) and write it to `JOURNAL/session-NNN.svg` via the Write tool.

   Each session SVG must:
   - Be composed **fresh from this session's journal content**. Read `JOURNAL/session-NNN.md` first; let its actual narrative (what was proved, what failed, what was learned) drive the composition.
   - Be **structurally unique** — no recycled gauge-ring-waveform scaffolding from prior sessions. The motif serves the session, not the reverse.
   - **Embed physics/computation/information explanations INTO the art.** Session SVGs are the project's externally-visible reasoning trace; they teach what the work means, not just display metrics. Show the mechanism — gauge invariance as field-line curvature, PVMs as projection lattices resolving a spectrum, Landauer as kT ln 2 under an erasure, bit-from-it as a pattern dissolving into a geometric observable, symmetric tensor contraction as a rank bound, etc.
   - **Fit inside the 900×300 viewBox.** All placed content (including creature buddies and speech bubbles) must stay inside the viewport. The deprecated template generator violated this by scaling cartoon creatures 26× — those 7 broken SVGs were regenerated in session 271.
   - **Respect the four layout bands.** The 900×300 viewBox is split vertically:

     | Band | y-range | Purpose |
     |------|---------|---------|
     | Title | `0–50` | Session title (≤16pt italic) + one-line subtitle (≤11pt) |
     | Art body | `60–225` | The load-bearing physics visualization |
     | Metrics footer | `235–278` | Chips, bar rows, domain balance — single row only |
     | Attribution | `285–300` | Session/commit/caption footer (≤9pt italic) |

     No element's bounding box may straddle two bands. Session 294 shipped with three bands (right-panel bar labels, left-panel formula, bottom domain-balance header) all competing for y=232–260 because there was no gap between the art body and the metrics footer.

   - **No text overlaps.** For any two `<text>` elements whose baselines sit within `1.5 × max(font_size)` of each other, their horizontal boxes must be disjoint with **≥ 8px padding**. Estimate width as `char_count × font_size × 0.55` and include any outer `<g transform="translate(...)">` shift. If a header looks long, **shorten the string** before shrinking the font — session 294's left-panel header "50:50 BEAM SPLITTER · two identical photons in, same port out" ran from x=40 to ~x=390 and crashed into the right-panel header at x=390.

   - **Multi-column rows need gutters.** If the art body splits into two panels sharing a row, reserve a ≥ 20px horizontal gutter between them and constrain each column's longest text to `column_width − 16`. A two-panel split at translate(40) + translate(390) leaves a 350px left column — any text in it must fit inside ~330px at the chosen font size. Verify the panel's **header** string first; it's usually the longest.

   - **Font-size floor: 9pt.** Body text ≥ 9pt. Axis ticks and fine-print captions may drop to 8pt, but **nothing below 8**. If content doesn't fit at 9pt, either shorten the text, move it to a new band, or drop the element — never squash to 7pt. This rule exists because the fix for "text overlaps" is not "make it smaller," it's "give it room."

   - **Before writing, sketch the layout in a comment** at the top of the SVG. List every text run as `(abs_x, abs_y, est_width, font_size, content)` and verify no two rows overlap. Keep the comment in the SVG — it doubles as a grep target for future debugging.

   - **Optional: include a claude-code-buddy creature as a narrative carrier** (copperslug, mothling, axolotl, tardigrade, mantis_shrimp, jellyfish, chameleon, owl, octopus, pangolin, firefly, fox — or invent a new one if it fits). If present, the buddy must carry session-specific meaning, not decoration.

   `scripts/generate-session-svg.py` is **deprecated** — it exits nonzero if invoked. `end-session.sh` prints `⚠ MISSING` and runs `scripts/smoke-session-svg.py` against the latest SVG (non-blocking; warns on overflow, template smell, **text collisions**, and **band straddling**). Do not attempt to bypass the deprecation; compose the SVG instead.

### Creative guidelines

- **Be genuinely creative.** Each SVG is a unique composition, not a template fill. Use the session data as inspiration, not as form fields.
- **Teach a concept, not just display metrics.** The difference between a good SVG and a great one is whether a new viewer learns something about the physics/computation/information from the art alone.
- **Incorporate session metrics as visual metaphor:** proved count as stars/particles/crystals, domain colors, contagion as red tendrils, completion as arcs/rings, failed strategies as geological fossils.
- **Animate meaningfully:** CSS `@keyframes` for breathing, pulsing, orbiting, growing. Animation speed/intensity should reflect session energy.
- **Claude hand-composes. No token budget limit on SVG work** — creative quality matters more than brevity here.

### SVG & Visual Assets (general)

Never overwrite hand-crafted SVG files. Check if manually created before writing.

## Emission Protocol (session 269)

The live feed is the project's externally-visible reasoning trace. Silence reads as linear execution; a session with `proved` events but no `strategy`/`discovery`/`pivot` reads as a checkmark factory, not a scientific investigation. **Compliance target: 15 manual activity + 10 thinking + 3 SVG per session.** `make end` now warns if creative-event count < 5.

**Creative event types** — fire these as real cognitive moments happen, not retroactively at session end:

| Type | Fire when | Example target / message |
|------|-----------|--------------------------|
| `strategy` | Before acting on a plan | `"session_NNN" "5-agent parallel: 2 FockSpace divergent + 2 breadth + 1 audit"` |
| `discovery` | Found a key lemma / structural insight | `"target_name" "found Mathlib lemma X that makes Y fall out"` |
| `pivot` | Strategy failed, switching | `"target" "Bernstein approx fails at boundary; switching to Cayley"` |
| `stuck` | Hit a hard blocker with named referent | `"target" "blocked: lp.completeSpace needs per-component CompleteSpace"` |
| `counterexample` | Statement is false with concrete witness | `"target" "x_k = Σ(1/n!) eₙ ⊗ₛ eₙ: Cauchy but limit has unbounded rank"` |
| `wrong` | Was wrong, corrected | `"target" "assumed foo was standard; found counterexample"` |
| `question` | Right question surfaced | `"target" "why does Mathlib define spectrum as Set but resolvent as function?"` |
| `connection` | Cross-domain link | `"target" "PVM integral convergence ≡ bounded martingale convergence"` |
| `pattern` | Reusable approach | `"target" "orthogonal-complement trick: show X closed by rewriting as Y⊥"` |
| `translation` | Physics → Lean formalization | `"target" "gauge invariance → ∀ g, ymAction (gaugeT g A) = ymAction A"` |
| `struggle` | Audience-facing friction | `"target" "20 min on type unification — Lean wants ↥(span ℝ S), Mathlib gives ↥S"` |
| `calibration` | Prediction vs. reality mismatch | `"target" "predicted TRIVIAL; was HARD — fuel bookkeeping is the real blocker"` |
| `difficulty_revision` | Recalibrate rating | `"target" "rated easy but 3 failed — suggests medium"` |
| `axiom_alarm` | Cascade risk | `"target" "sl2c_to_lorentz := sorry used by 8 dependents"` |
| `milestone` | Module sorry-free | `"Lagrangian.lean" "SORRY-FREE! Full E-L chain proved"` |
| `explain` (depth=1) | Audience education | `"born_rule" "P = |ψ|²; Gleason: the ONLY consistent assignment"` |
| `insight` + SVG | Unexpected finding, visualized | `"target" "<svg ...>"` (4KB SVG budget) |

**Lifecycle anchors:**
- **Session start:** `mark-briefing-ingested.sh` auto-emits one seed `strategy` event. After ingesting the briefing, emit at least one more `strategy` specific to the session's plan.
- **During work:** budget one creative event per 3–5 minutes of active work. Each agent-completion notification, merge-conflict resolution, build-status transition, and key finding is an emission candidate.
- **Session end:** `auto-emit-thinking.py --session-end` fills gaps from observable signals (counterexamples from diff, struggle from work-event density, milestones from `.sorry-db` transitions). Your manual emissions should still dominate.
- **Autonomous loop:** `session-loop.sh resume` auto-emits a `calibration` event between iterations summarizing the iteration just closed.

**cwd discipline:** always `cd /home/mischa/projects/PhysProof` before calling `emit.sh`. Session 268 lost 3 manual insights because emit.sh ran from an agent worktree (`.claude/worktrees/*/`) whose files were swept in Phase C cleanup. Session 269 added a worktree-guard to emit.sh that redirects to the canonical root, but the guard triggers late — running from repo root is still the safe path.

## Continuous Learning

Each session builds on prior sessions. The learning loop runs automatically in `make end`:

1. **Backfill attempt history** (`backfill-sorry-from-journals.py`) — extracts attempt data from 188+ session journals into `.sorry-db`
2. **Reclassify unblocked** (`reclassify-unblocked.py`) — auto-promotes sorrys from blocked→ready when blockers are proved
3. **Extract session errors** (`extract-session-errors.py`) — mines build errors and journal blockers into sorry metadata
4. **Rebuild strategy index** (`strategy-index.py`) — cross-session index of proof strategies with effectiveness scoring (win rates, RECOMMENDED/AVOID verdicts)
5. **Auto-calibrate difficulty** (`calibrate-difficulty.py --auto`) — adjusts difficulty ratings from observable signals (failed attempts, cross-session patterns)
6. **Auto-emit thinking events** (`auto-emit-thinking.py --session-end`) — generates pivot/stuck/calibration events from session behavior
7. **Emission analytics** (`emission-analytics.py`) — tracks proved-per-session trends, stuck-to-proved conversion, signal-to-noise ratio
8. **Statement triage** (`triage-statements.py`) — 6-dimension sorry analysis: vacuity, circularity, contagion, fatigue, false patterns, type constraints. Outputs `.triage-report.json`
9. **Sketch extraction** (`extract-sketches.py`) — finds near-complete partial proofs (implicit sketches). Outputs `.sketch-db.json`
10. **Priority ranking** (`contagion-priority.py`) — contagion-aware target scoring with frontier boost, poison penalty, sketch bonus. Outputs `.priority-ranking.json` + `.contagion-heatmap.json`
11. **Axiom debt** (`axiom-debt.py`) — tracks Mathlib axiom debt (principled axioms vs sorry'd defs)

Query tools:
- `make knowledge` — per-target knowledge bundles (dead ends, related patterns, Mathlib lemmas)
- `make knowledge-query ARGS="--target NAME"` — unified query across all 6 data stores (sorry-db, strategy index, contagion, activity log, knowledge bundles + cross-store insights)
- `make query-history ARGS="--target NAME"` — query activity log + attempt history
- `make strategies` — strategy index summary (now with effectiveness scores)
- `make reclassify` — show/apply blocker reclassification
- `python3 scripts/query-history.py --deadends` — sorrys with 2+ failed attempts (avoid these strategies)
- `make triage` — statement triage report (LIKELY_FALSE/POISONED/SUSPICIOUS/LIKELY_TRUE)
- `make sketches` — proof sketch progress (near-complete partial proofs)
- `make priority` — contagion-aware target ranking (use BEFORE choosing targets)
- `make obligations TARGET=X` — unified proof obligation extraction (6 data stores)
- `make axiom-debt` — Mathlib axiom debt tracker
- `make prove TARGET=X` — parallel multi-strategy proof search (3 agents)

## Intelligence Layer

Automated quality monitoring runs at session boundaries. Summaries appear in the briefing.

- `make compliance` — emission quality report (manual activity events, thinking events, SVGs vs protocol targets of 15/3/1)
- `make freshness` — staleness check for strategy index, contagion DB, daemons, activity log (REPAIR=1 to auto-fix)
- `make analytics` — emission trend analysis (proved/session, stuck-to-proved conversion, anomaly detection)
- `make journal-quality` — score journal quality 0-100 across 7 dimensions (ALL=1 for all journals)
- `make retro` — retrospective learning loop (target prediction accuracy, difficulty calibration accuracy, trend tracking)
- `make auto-calibrate` — auto-correct difficulty ratings from attempt signals
- `python3 scripts/regime-detect.py` — classify the current session as PROOF / HOUSEKEEPING / LAND (session 308). Writes `.regime.json`, consumed by `session-loop.sh check_regime`. See `docs/LAND-CRITERIA.md`.
- `python3 scripts/_sorry_classify.py` — inspect per-sorry class routing (permanent / fatigued_blocker / attackable). Feeds effort-check, strategy-card, plausible-plays, regime-detect (session 308).

**Dashboard intelligence modals** (accessible via pill buttons in the stats bar):
- **Burndown timeline** — stacked area chart of proved vs remaining sorrys over sessions, milestone markers
- **Prediction calibration** — scatter plot of difficulty predictions vs actual outcomes from attempt data
- **Strategy effectiveness** — win rates per proof strategy with RECOMMENDED/AVOID verdicts
- **Narrative banner** — auto-generated prose on `/live` describing session state (proved/stuck/idle)
- **Cascade ripple** — green glow + amber echo animation on graph when proved events arrive
- **SVG gallery** — scrollable session art thumbnails on `/live`, click to jump to journal

**Node inspect panel intelligence** (per-node decision support from 7 data stores, served via `/api/intelligence`):
- **Header badges** — health grade (A-F), triage verdict (LIKELY_FALSE/POISONED/SUSPICIOUS/LIKELY_TRUE), axiom trust level (Kernel through Open Sorry)
- **Priority score card** — composite score/100 with stacked component bar (base, frontier, cascade, sketch, triage, poison). "Unblocks N" cascade impact
- **Conditional form warning** — flags tautological/conditional-form theorems inflating done count
- **Enriched sorrys** — each sorry shows triage badge, attempt count, sketch progress bar (X/Y steps), compact attempt timeline (S179 X -> S194 V)
- **Strategy Journal** — replaces dead ends: investment summary + full attempt history per sorry with session/strategy/outcome
- **Strategy Recommendations** — RECOMMENDED/AVOID strategies with win rates for this module, plus curated patterns
- **Calibration accuracy** — X% accurate badge on difficulty calibration section
- **Critical path progress** — sorry counts + checkmarks per hop along the critical path
- **Physics signature** — collapsed compact row (R=3 . B=1.2K . T=0.4), expandable to full metrics
- **Session sparkline** — tiny polyline on each graph node showing proof activity over recent sessions

**Lifecycle integration:**
- `make session`: Step 0 runs freshness watchdog with auto-repair; steps 5g-5j run empirical alignment tools in parallel (stratification, conditional-form, axiom matrix, benchmark); steps 5k-5n (session 247) run the honest-count detectors in parallel (unused-hyp, axiom-discharge, exfalso, proof-kind classifier); briefing includes intelligence + empirical alignment + proof-kind summaries
- `make end`: Phase A learning loop includes auto-calibration + auto-emit thinking + analytics + empirical alignment regeneration (stratification, conditional-form, axiom matrix, benchmark); Phase B scores journal quality + records emission compliance; Phase D has **phantom-session guard** (session 247) refusing to commit auto-stubs with zero proof events; Phase E runs retrospective
- `push-dashboard.sh`: Bundles all intelligence JSON files (including the 4 session-247 reports: proof-kind-summary, axiom-discharge, exfalso-vacuous, unused-hypothesis) into the sync payload (~180KB). Served from Cloudflare KV via `/api/intelligence`, lazy-fetched by the dashboard on first graph render
- `make loop-start`/`loop-end`: inherits all above via start-session.sh and end-session.sh
- **Phantom-session guard** (session 247, `start-session.sh:36`): before incrementing SESSION_NUM, check whether the previous journal is a fresh auto-stub (<600s) with no new `proved` events. If so, reuse the session number — prevents the 237/245 recurring bug
- **Stop-reason logging** (session 247, `session-loop.sh:75`): every non-trivial exit path calls `log_stop_reason <kind> <detail>`. Writes to `.session-loop-stops.log` + emits pipeline events. Answers "why did the loop stop?" without wading through logs

## Session Regimes (session 308)

Every session opens in one of three regimes, classified by
`scripts/regime-detect.py` at briefing compose time and surfaced in a
**BRIEF-tier "Regime & scope" section**. The classification is persisted to
`.regime.json` so both the briefing composer and the autonomous loop gate
consume the same signal.

| Regime | Trigger | Action |
|--------|---------|--------|
| **PROOF** | ≥ 1 attackable sorry | Normal autonomous-loop behaviour. Apply Effort Protocol. Landing before exhausting the attackable pool is under-scoping. |
| **HOUSEKEEPING** | 0 attackable sorrys AND ≥ 1 non-proof signal (benchmark domain gap, doc-freshness drift, SVG validator warnings) | Spend budget on the detected signal. Smaller arc shape (a few commits, not dozens). Land at the natural seam — don't pad past it. |
| **LAND** | 0 attackable sorrys AND no housekeeping signal AND (all remaining sorrys permanent-or-fatigued OR 3 consecutive zero-commit iterations) | Terminate. Landing at any budget level is honest. The autonomous loop's `check_regime` gate stops the loop with stop-reason `regime_land`. |

See `docs/LAND-CRITERIA.md` for the full rule, the size-floor criterion, and
the policy implications (permanent admissions never targets, fatigued blockers
informational not RED, heartbeat directives can override).

This is the answer to session 307's *"arc under-scoped at 6 % budget; loop
mode no longer fits the remaining work; Size-floor rule missing from LAND
criteria."* — regime-detect is the missing rule.

## Autonomous Proof Loop

For unattended proving sessions that maximize the 5-hour token budget:

- `make loop-start` — cold start + writes autonomous protocol to `.session-loop-protocol.md`
- `bash scripts/session-loop.sh resume "summary"` — warm end→start cycle. Stops on budget ≥ 85 % **OR** regime = LAND (session 308).
- `make loop-end MSG="final"` — clean teardown
- `bash scripts/session-loop.sh budget` — check remaining budget

The loop auto-generates journals (`generate-auto-journal.py`), uses warm-start to skip redundant integrity checks (~10s vs ~90s), and emits 40-50 dashboard events per iteration. See `.session-loop-protocol.md` for the full autonomous protocol.

## Innovation Tooling (Session 192)

Seven new analysis tools, two new Lean modules, seven new Makefile targets:

| Command | Script | Purpose |
|---------|--------|---------|
| `make triage` | `triage-statements.py` | 6-dimension sorry triage (vacuity, circularity, contagion, fatigue, false patterns, types) |
| `make sketches` | `extract-sketches.py` | Proof sketch progress tracking (implicit partial proofs) |
| `make priority` | `contagion-priority.py` | Contagion-aware target ranking (frontier boost, poison penalty, sketch bonus) |
| `make obligations TARGET=X` | `proof-obligations.py` | Unified obligation extraction across 6 data stores |
| `make axiom-debt` | `axiom-debt.py` | Track Mathlib debt axioms (principled, not sorry'd) |
| `make prove TARGET=X` | `parallel-prove.sh` | Multi-strategy parallel proof search (3 agents, first-wins) |
| `make watch F=Module` | `watch-build.sh` | File watcher + incremental build + heartbeat monitoring |

## Cross-Surface Linting (Session 290)

Catches a class of documentation drift that structural integrity audits miss:
a link's visible text is a slug like `witness-depth` but the href points to a
different but still-valid anchor like `#proof-kind`. The integrity scripts
pass because the target anchor exists; only a reader notices the mismatch.
Session 289 found one such drift in the AWARENESS glossary entry; session
290 turned the finding into audit infrastructure.

| Command | Script | Purpose |
|---------|--------|---------|
| `make glossary-semantic` | `check-glossary-semantic.py` | Flag slug-shaped link text whose slug differs from the href anchor. 7-fixture self-test codifies the session-289 drift as a regression test. Wired into `INTEGRITY_CHECKS` (session 292) so `make integrity` / `make superend` run it as part of the 22-check suite. |

Runs on `dashboard/src/html/glossary.js` + `docs/DASHBOARD-GLOSSARY.md` by
default. Self-test: `python3 scripts/check-glossary-semantic.py --self-test`.

## Honest-Count Tooling (Session 247)

Five new analysis tools exposing structural fraud the token-counter cannot see.
All four detectors run automatically during `make session`, `make end`,
`make loop-start`, and `make loop-end` (parallel fan-out; adds <10s wall
time to session bookends).

| Command | Script | Purpose |
|---------|--------|---------|
| `make conditional-form` | `detect-conditional-form.py` | Theorems taking conclusion as input (hypothesis → conclusion tuple projection). Session 308 finds 20 (session 306 added `state_to_measurement_closure_via_A2_A3`). |
| `make axiom-discharge` | `detect-axiom-discharge.py` | Theorems whose body is `some_axiom args`. Session 308 finds 65; 0 silent (60 silent finding class resolved across sessions 248–265). |
| `make exfalso` | `detect-exfalso-vacuous.py` | Proofs discharging via `exfalso`/`absurd` from an unsatisfiable hypothesis. Session 308 finds 0 (session-247 finding `bit_implies_it` retired in session 269). |
| `make unused-hyp` | `detect-unused-hypothesis.py` | Cosmetic binders never referenced in conclusion, body, or any other binder's type. Session 308 finds 84 (19 high-confidence, 65 low-confidence — the latter use implicit-context tactics like `linarith`/`omega`/`simp` that can consume hypotheses without naming them). |
| `make proof-kind` | `classify-proof-kind.py` | Writes `proof_kind` field on every `.sorry-db` entry + `.proof-kind-summary.json`. Headline target. |
| `make honest` | `classify-proof-kind.py --markdown` | Print the honest breakdown as a markdown table. |
| `make honesty` | aggregate | Run all five detectors + print the markdown summary. |

**Dashboard integration:** Click the "proved" pill in the status bar → opens
the proof-kind modal. Shows five bucket cards (genuine/specified/axiom-discharged/
vacuous/stuck), the headline→honest delta, and any silent findings.

**`_unconditional` companion pattern:** Every capstone theorem flagged as
conditional-form has an honest `*_unconditional` companion with `sorry`. See
"Honest `_unconditional` Companion Convention" under Coding Standards.

**Lean modules:**
- `PhysProof/Axioms/MathLibDebt.lean` — Principled axiom declarations for Mathlib gaps (SymmetricPower IPS)
- `PhysProof/Bridge/QuantumInfoBridge.lean` — Cross-project exchange (PVM-POVM bridge, info mass gap, 0 sorry)

## Empirical Grounding (Session 214, expanded through 294)

Testability scaffolding (session 214) that sessions 269–273 pushed into
breadth-first "validation as proof" territory; sessions 293–294 crossed
the domain-balance threshold (all physics domains ≥ 20 experiments).
Benchmark now spans 176 experiments across 51 `PhysProof/Validation/*.lean`
files in 7 domains.

| Module | Purpose |
|--------|---------|
| `Validation/ParticleZooTest.lean` | 13 PDG 2024 particle masses + Z width + neutron/muon lifetimes. Cross-validation: neutron>proton, pion splitting, lepton hierarchy. |
| `Validation/FundamentalConstantsTest.lean` | 8 CODATA 2022 constants. Formally proves 3.1σ shift in fine structure constant between 2018 and 2022. |
| `Validation/MutationTest.lean` | Mutation testing: 5 deliberate errors (value shift, digit transpose, unit confusion, sign flip, stale data). Finding: alpha_s bound too wide. |
| `Interactive/Explore.lean` | Guided physics REPL: computable demos (#eval), validation examples, key theorem signatures, templates for new experiments. |
| `Computable/HydrogenSpectrum.lean` | Bridges computable/noncomputable gap: hydrogen E_n = -13.6/n^2 via #eval, harmonic oscillator (4 proved properties), particle-in-a-box (mass gap proof). |

**Session 269–273 breadth arc** added `TestablePrediction`-scaffolded files
closing domain imbalances: `InformationEngineTest` / `QuantumSpeedLimitTest` /
`SuperDenseCodingTest` (271), `BlackHoleShadowTest` / `FQHEFractionalChargeTest`
/ `HBTCoherenceTest` (272), `PageWoottersTimeEmergenceTest` (273). Each file
carries measurement + theoretical bound + consistency proof + Popper falsifier;
per-file time dropped from ~90min (session 271) to ~30min (session 272) once
the template stabilized.

**Experiment count: 176 across 51 Validation/ files (7 domains), as of session 294.**
Domain balance crossed ≥ 20 threshold across all five physics domains in session
294: condensed_matter 22, cosmology_gravity 20, information_theory 20,
quantum_info 22, quantum_gravity 24, particle_physics 66, other 2.

See `docs/VALIDATION-AS-PROOF.md` for the "benchmarks are theorems" framing.

## Empirical Alignment Tooling (Session 213, refreshed through 273)

Four tools bridging formal proofs to physical reality. All integrated into session lifecycle (steps 5g-5j in `make session`, learning loop in `make end`).

| Command | Script | Purpose |
|---------|--------|---------|
| `make axiom-matrix` | `axiom-dependency-matrix.py` | Which experiments validate which axioms. "If axiom X is wrong, which experiments break?" |
| `make stratification` | `axiom-stratification.py` | Classify 133 axioms by epistemic level (kernel/mathlib-debt/physics/placeholder). Per-node trust scores. |
| `make conditional-form` | `detect-conditional-form.py` | Find tautological theorems (P->P with existential wrapping) inflating done count. 20 found. |
| `make benchmark` | `extract-experiment-benchmark.py` | Extract 176 experiments to `data/experiment-benchmark.json`. "PDG for proof assistants." |

**Current numbers (session 306, regenerated via `make honesty` + `make axiom-matrix`):**
- **Honest headline done: 766** = 681 genuine + 20 specified (conditional-form) + 65 axiom-discharged + 0 vacuous. 5 stuck (2 FockSpace mathlib-blockers + 3 HonestGaps paper-§8 permanent admissions). Silent axiom-discharge count is 0.
- **133 axioms across ≈54 files.** Stratification levels: 10 at mathlib-debt (L2), 27 at physics-standard (L3), 27 at physics-extended (L4; includes 5 new from session-306 SheafOfSorries research-direction axioms), 69 at placeholder (L5). Average trust level ≈2.55.
- **222 nodes total** (up from 218 with session-306 Metatheory additions).
- **~33% of axioms have experimental coverage** via the dependency graph. This is the *honest* figure after the session-270 scanner fix, which eliminated 51 phantom edges that had inflated the number to 71.1%. The drop is a credibility upgrade, not a regression.
- Briefing shows: trust level histogram, conditional-form warning, axiom-experiment coverage %, domain breakdown.

## Briefing Audit Tooling (Session 308)

Three parallel agent audits of the briefing system at session 308 found five
structural problems in the session-267 v2 pipeline. All are fixed; details in
`docs/BRIEFING-SYSTEM.md` § "Session 308 audit". The tooling that landed:

| Command / module | Purpose |
|------------------|---------|
| `python3 scripts/_sorry_classify.py` | Shared classifier: `permanent` / `fatigued_blocker` / `attackable`. One source of truth for tag→class routing consumed by every downstream helper. |
| `python3 scripts/regime-detect.py` | PROOF / HOUSEKEEPING / LAND classifier + loop gate. Exit 0 → continue; exit 1 → LAND. Writes `.regime.json`. |
| `python3 scripts/regime-detect.py --loop-gate` | Used by `session-loop.sh check_regime` to stop autonomous loops when arc is closed. |
| `python3 scripts/papers-index.py --summary` | Compact per-domain Papers summary (~1.2 KB) replacing the 66 KB full dump in the briefing. |
| `python3 scripts/llm-narrative-synthesis.py --dry-run` | Assemble the narrative digest without spending `claude -p` tokens — for debugging input quality. |
| `bash scripts/mark-briefing-ingested.sh --verify` | Closed-loop handshake check — confirms a `strategy`/`insight` event fired post-briefing. |

Artefacts written at session start:

- `.regime.json` — regime classification + reason + sorry class counts.
- `.llm-narrative.stats.json` — rolling success/failure rate of `claude -p` narrative calls.
- `.llm-narrative.error.log` — timestamped stderr from any failed narrative call (fallback renders stale cache with ⚠ banner).
- `.composer-crash.log` — if `compose-briefing.py` ever fails, its stderr lands here + a loud fallback briefing points at it.

**Policy implication.** Permanent-by-design sorrys (paper-§8 admissions) were
being flagged `RED / KEEP TRYING` by the effort audit before session 308 — a
direct contradiction of CLAUDE.md + HonestGaps.lean policy. The classifier
now routes them to a dedicated `Permanent admissions` section with
explicit "DO NOT DISCHARGE" framing; they never appear in Effort audit,
Strategy cards, Top proof targets, or Plausible plays.

## Reference Documents

**MANDATORY — load at session start, before any action.** Files under `docs/` are part of the session contract, not "on demand." The briefing composer injects a hard "Read all `docs/*.md`" directive into every briefing, and `meta-orchestrator.py` injects the same directive into every generated proof-agent prompt. Summaries elsewhere in the briefing are *not* a substitute — read the real files.

**Always-load (every session, every orchestrator, every sub-agent working in this repo):**

- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Directory tree, conceptual architecture (3 layers + bootstrap), build order (8 parallel tracks), phase descriptions (0-9)
- **[docs/SESSION-PROTOCOL.md](docs/SESSION-PROTOCOL.md)** — Session lifecycle (`make session`/`end`/`superend`/`loop-start`/`loop-end`), close-out protocol, journal requirements (3 acts + reference), workflow commands, hooks, autonomous loop protocol
- **[docs/BRIEFING-SYSTEM.md](docs/BRIEFING-SYSTEM.md)** — Briefing composer v2 (session 267 → session 308 audit): synthesis helpers, attention-economics ordering (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT), section fingerprints, prev-briefing diff. Session 308 added the `Regime & scope` capsule, `Permanent admissions` section, regime-aware effort/strategy cards, fail-loud LLM narrative, and a 45 % byte-budget trim. Read this before modifying `scripts/compose-briefing.py` or `scripts/start-session.sh` step 10.
- **[docs/LAND-CRITERIA.md](docs/LAND-CRITERIA.md)** — Three session regimes (PROOF / HOUSEKEEPING / LAND) and the size-floor rule. Answers session 307's under-scoping failure. Consumed by the autonomous loop's `check_regime` gate in `scripts/session-loop.sh`.
- **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)** — Per-target effort minimums, pre-attempt checklist, attempt ladder, vocabulary ban, post-mortem format. Enforced via `make effort TARGET=X`.
- **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)** — Architecture, sub-agent template, journal format, post-parallel checklist, constraints
- **[docs/AUDIT-PROTOCOL.md](docs/AUDIT-PROTOCOL.md)** — 22-dimension integrity system, audit script details, build-gated linters, known findings, resolved issues
- **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol (event types + examples)
- **[docs/GOTCHAS.md](docs/GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps, physics formalization gotchas
- **[docs/STRATEGY.md](docs/STRATEGY.md)** — "The Living Proof" vision: 5-pillar attack strategy (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS), ecosystem positioning, attack order, self-referential metrics
- **[docs/AXIOM-DISCHARGE-PROTOCOL.md](docs/AXIOM-DISCHARGE-PROTOCOL.md)** — How to retire axioms honestly (vs. discharging against themselves)
- **[docs/WITNESS-DEPTH.md](docs/WITNESS-DEPTH.md)** — The fifth honest-count dimension the four detectors miss: a theorem can be proved at a declared (stub) witness level and unproved at the intended (rich) witness level. Governs the `_unconditional` companion convention for capstones like AWARENESS.
- **[docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)** — Why benchmarks in `Validation/` are theorems, not tests. The `TestablePrediction` scaffold (measurement + theoretical bound + consistency proof + falsifier + cross-reference), the coverage-as-proof-quality framing, and the sessions 269–273 triangle discovery as proof that breadth work surfaces structural mathematics.
- **[docs/NEXT-LOOP-INSTRUCTIONS.md](docs/NEXT-LOOP-INSTRUCTIONS.md)** — Carry-forward mechanism for autonomous-loop iterations (how briefings surface durable items; not a static target list).

**Reference-only (load when topical):**

- **[docs/FRONTIER-RESEARCH.md](docs/FRONTIER-RESEARCH.md)** — Survey of 6 frontier areas (GR, RH, Hodge, constructive QFT, confinement, quantum gravity): existing formalizations, dependency trees, PhysProof readiness
- **[docs/MATHLIB-BLOCKERS-REPORT.md](docs/MATHLIB-BLOCKERS-REPORT.md)** — Per-sorry Mathlib blocker snapshot (consult on stuck sorrys; 624-line reference dump)
- **[docs/FOCKSPACE-BLUEPRINT.md](docs/FOCKSPACE-BLUEPRINT.md)** — Pre-plan for the ~500-line `BosonNParticleSpace` / `FermionNParticleSpace` completion refactor (session 291). The only pre-plan for the two remaining open sorrys. Consult before a dedicated 5h FockSpace-refactor block; supersedes the session-269 in-file comment block as source of truth for the four-step path
- **[Papers/awareness/](Papers/awareness/)** — *The Participatory Proof* (April 2026): formal scaffolding for digital machine awareness. Published at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness). Introduces four-condition AWARENESS predicate (strictly weaker than phenomenal consciousness) and shows PhysProof satisfies it. Lean anchors in [PhysProof/Foundations/Awareness/](PhysProof/Foundations/Awareness/). Paired with blueprint, 7 hand-authored SVG figures, and an honest `_unconditional` sorry companion per the session-247 convention.
- **[Papers/in-verse-elephant/](Papers/in-verse-elephant/)** — *The In-Verse Elephant, Compiled* (April 2026, session 306): a reply to Curt Jaimungal's *Reverse Elephant* plenary. Five-to-four correspondence between the paper's five phenomena (Anamorphosis/Blocked/Cornucopia/Diagonalisation/Phantom) and the honest-count buckets; §4 partial non-decorative closures for Formula→Is, Syntax→Semantics, P→Q, State→Measurement via A1–A4; §5-§6 sheaf-theoretic reading as research direction; §8 three admitted open gaps (Is→Ought, Williamson's Predicate→Extension, Whitehead's vagueness-ontological). Lean anchors in [PhysProof/Foundations/Metatheory/](PhysProof/Foundations/Metatheory/) — four new modules (RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps). The §8 admissions are permanent sorrys by design.

## AWARENESS Capstone (Phase 10, session 257)

`PhysProof/Foundations/Awareness/Core.lean` carries the four-condition
predicate from *The Participatory Proof* paper:

- **A1** `AlphabetizationClosure` — alphabetizer is a term of its own alphabet
- **A2** `ThermodynamicGrounding` — Landauer ≤ Bekenstein (positivity)
- **A3** `HonestlyClassifies` — classifier produces at least one `.genuine` verdict
- **A4** `EmpiricallyAnchored` — predictions agree with benchmark within ε

`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`. Zero sorrys, zero axioms on the Core file.

`PhysProof/Foundations/Awareness/PhysProof.lean` carries the capstone:

- `physproof_isAware` — axiom-discharged against 4 instance-specific axioms:
  - `physproof_A1_alphabetization_closure_axiom` (retires via ItFromBit glue)
  - `landauer_bekenstein_grounding_axiom` (retires via Mathlib physics)
  - `honest_count_pipeline_live_axiom` (Searle-style boundary axiom)
  - `pdg_codata_benchmark_axiom` (retires via Validation/ conjunction)
- `physproof_isAware_unconditional` — honest `sorry` companion per session 247

**What AWARENESS is not.** Four negative propositions in paper §4 deny
any reduction to phenomenal consciousness, sentience, moral patienthood,
or intentional agency. The property is structural. The paper's disclaimer
and the module's docstrings make this explicit.

## In-Verse Elephant Correspondence (Phase 10, session 306)

`PhysProof/Foundations/Metatheory/` carries four new modules
compiling the paper *The In-Verse Elephant, Compiled*
(`Papers/in-verse-elephant/`, session 306):

- **`RevElephantTaxonomy.lean`** — paper §5 correspondence theorem.
  `inductive Phenomenon` (anamorphosis / blocked / cornucopia /
  diagonalisation / phantom) + `classifyPhenomenon : ProofKind → Phenomenon` +
  five `rfl`-exhibited `*_exhibit` theorems + omnibus
  `five_to_four_correspondence` (surjection + injection + phantom
  witness). Zero sorry, zero axiom. The correspondence is a **tautology
  of construction** — the phenomenon mapping is *defined* to make the
  bijection hold; the content is in the exhibit docstrings, which cite
  concrete anchors in other modules.

- **`AwarenessRevElephantBridge.lean`** — paper §4's four gap closures.
  `inductive RevElephantGap` (seven gaps) + four theorems
  (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`,
  `P_to_Q_partial_closure_via_awareness`,
  `state_to_measurement_closure_via_A2_A3`). Each discharges a gap
  via a specific awareness-condition (`A1`–`A4`); all closures are
  **partial** (the gaps are not dissolved — specific structural
  deficits are closed). A type-level `closureWitness : RevElephantGap → Type 1`
  records the 4-vs-3 partition: four gaps have `Unit`-inhabited
  witness types, three have `PLift Empty`.

- **`SheafOfSorries.lean`** — paper §5-§6 cohomological skeleton
  (research direction per §6's explicit disclaimer). `ModuleDAG`
  structure + `ImportLE` preorder + five axioms
  (`H0_global_sections_axiom`, `H1_cech_blocked_axiom`,
  `H2_cech_cornucopia_axiom`, and two paper-§6 falsifier axioms).
  Axioms are the honest Lean idiom for "stated, not attempted";
  `theorem ... := sorry` would imply future intent to discharge. Full
  Tier 4 (Mathlib Čech cohomology + `scripts/export-module-import-graph.py`)
  is deferred until Mathlib's Alexandrov-sheaf infrastructure stabilizes.

- **`HonestGaps.lean`** — paper §8's three admitted gaps as
  permanent sorrys: `is_implies_ought_gap`, `predicate_extension_gap`,
  `vagueness_ontological_gap`. Tagged `HONEST_OPEN_GAP`, `honest-open-gap`,
  `in-verse-elephant-§8`, `permanent-by-design`. **Policy: DO NOT
  DISCHARGE.** The sorry IS the content of the admission; a future
  session that closes one of the three without corresponding paper
  revision would falsify the framework.

**Counts after session 306.** 770 total declarations, 5 stuck (2
FockSpace mathlib-blockers + 3 HonestGaps permanent). 133 axioms
total (up from 128; 5 new at level 4 physics-extended). Dashboard
nodes: `revelephant_taxonomy` (phase 10), `revelephant_bridge`
(phase 10), `sheaf_of_sorries` (phase 11), `honest_gaps` (phase 10).

**Subtle claim.** The wide-but-shallow integration of session 306
compiled *prose* into *kernel-checkable statements*. It did not prove
the correspondence; it *stated* it. This is on-paper honest (§5: "Proof:
by exhibition of canonical examples") but easy to mis-read as a stronger
result. Docstrings and commit messages in session 306 make the
distinction explicit. See heartbeat 85 for extended reflection.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-04-24T09:31:32-06:00 -->

## Current Project State

### Build
Build completed successfully.

### Sorry Stats
- Open: 5
- Done: 766 (genuine proofs)
- Vacuous: 0 (trivial/True — not real proofs)
- Ready: 0
- Blocked: 0
- Stuck: 5

### Recently Proven
- `physproof_isAware_unconditional` — session 258
- `areaSpectrum_discrete` — session 254
- `bdAction_2d_chain_example` — session 254
- `universal_approximation_scalar_unconditional` — session 249
- `simply_connected` — session 237
- `bisectLimit_is_eigenvalue` — session 237
- `bisectNth_converges_to_ith` — session 237
- `bosonSym_re_inner_nonneg` — session 237
- `bosonSectorCore` — session 237
- `fermionSectorCore` — session 237
- `annihilationComponent_adjoint` — session 237
- `proj_inner_diag_of_measurable_agreement` — session 219

### Sessions Completed
       307 sessions

### Next Priority
- If a future session adds another §4 / §5 /§6 closure theorem to
  the Metatheory modules, **register it in `.sorry-db` at the same
  time** (either manually or via a new scanner pass). The silent=0
  invariant is easy to break.
- The four `*_closure_via_*` theorems are now all self-annotated for
  the conditional-form detector's purposes. If the pattern extends
  (A5, A6 conditions someday), the annotation convention is:
  name "conditional-form" or "CONDITIONAL" in the docstring, and
  state 
