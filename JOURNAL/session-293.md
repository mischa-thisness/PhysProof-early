# Session 293 — 2026-04-23

## Goal

After four meta-commits in a row (fix / tool / plan / wire), shift
register to **content**. Session 291's carry-forward option (a) was
"a validation-breadth file (precedent-proven, non-arc)". The smallest
non-other benchmark domain was `condensed_matter` at 18 experiments.

Session 293 added a new Josephson-effect validation file, bringing
condensed_matter to 22 and the total benchmark to 173 experiments.

## Outcome

**One atomic commit (`710563ee`), 435 insertions / 6 deletions, clean
build (8518 jobs).**

### Commit — `710563ee` — `PhysProof/Validation/JosephsonTest.lean`

Four measurements spanning 60 years (1961–2019), four theorems, one
`TestablePrediction` instance:

- `josephson_cgpm_1988` — K_J = 483597.9 ± 0.2 GHz/V (CGPM 1988 recommended, pre-SI-2019)
- `josephson_si_2019` — K_J = 483597.848 GHz/V (exact since 26th CGPM 2019)
- `flux_quantum_deaver_fairbank` — Φ₀ = 2.07 ± 0.03 fWb (1961 first direct observation)
- `shapiro_step_10ghz` — 20.7 ± 0.5 μV at 10 GHz microwave drive (1963)

Theorems prove:

- `josephson_cgpm_consistent_with_exact` — the 30-year metrological
  convergence: the pre-2019 CGPM window [483597.7, 483598.1] contains
  the modern exact value 483597.848. This is the formal statement that
  the SI 2019 redefinition did not break prior voltage-standard work.
- `flux_quantum_matches_h_over_2e` — Deaver-Fairbank's measurement
  interval [2.04, 2.10] fWb contains the theoretical value
  h/(2e) = 2.0678 fWb.
- `shapiro_step_confirms_josephson_relation` — at 10 GHz, the predicted
  step voltage V = hf/(2e) ≈ 20.68 μV is inside the measurement
  interval [20.2, 21.2] μV.
- `zero_tunneling_falsified` — any theory predicting K_J = 0 (no
  Cooper-pair tunneling) is refuted by the CGPM measurement (whose
  interval does not contain 0).

Plus a `JosephsonCgpmTest` phantom type + `TestablePrediction` instance
in the standard template.

### Build hiccup

First build failed on an unterminated comment at EOF. Diagnosis: I had
copied the `SuperconductorTest.lean` template's YAML `@experiment` block
but then accidentally added an extra `/- ... -/` wrapper around the
markdown header section. The `/- @dashboard` outer comment is supposed
to encompass the markdown, which in `SuperconductorTest` closes at
line 99. My extra opener created an imbalance that left the outermost
block comment unterminated. Removing the extra `/-` line fixed it.
Build passed on the second attempt.

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged — no new sorrys, all theorems fully proved).
- Benchmark experiments: **169 → 173** (+4).
- Benchmark domains: condensed_matter **18 → 22**, files **49 → 50**.
- Build: **clean (8518 jobs)**.
- Sorry-free files: 50/50 (preserved).

## The five-register arc: 289 → 290 → 291 → 292 → 293

| Session | Commit | Register | Shape |
|---|---|---|---|
| 289 | `90027bd5` | fix | one-line link target correction |
| 290 | `9fa7b2d6` | tool | standalone linter + self-test |
| 291 | `91248c66` | plan | FockSpace refactor blueprint |
| 292 | `245769e9` | wire | linter → INTEGRITY_CHECKS |
| 293 | `710563ee` | content | Josephson validation file, +4 experiments |

Five atomic commits, five distinct categories of value. The arc started
with a reader-discovery and ran through the full lifecycle of
turning that discovery into durable infrastructure, then returned to
the primary product (Lean content + physical measurements). Each
register used the prior as a spring-off: session 290's linter closed
session 289's drift class; session 292's wiring closed session 290's
open follow-up; session 293's content was the return-to-physics after
four meta-commits.

## What we learned

**Five-register arcs may be a natural size for autonomous loops.** Four
meta-commits in a row started to feel claustrophobic — register
variation was thin, each commit was the same "find a gap, fill it"
texture. Session 293's content commit restored amplitude. The arc has
a natural rhythm: content → meta → content → meta, not all-meta or
all-content.

**Template files are cheap to replicate but easy to mis-copy.** The
`SuperconductorTest.lean` → `JosephsonTest.lean` duplication took ~30
minutes to get right, mostly because of the subtle `/- @dashboard`
comment structure. Once you know the pattern, it's ~10 minutes. The
error was caught fast (build failure) and fixed in one edit.

**The metrology-convergence story is itself pedagogical content.**
K_J moving from a measured quantity (1988 ± 0.2 GHz/V) to an exact
defined constant (2019, no uncertainty) is a 30-year arc that the
Lean theorems make formal: the older interval literally contains
the modern exact value. That's a story worth having in the benchmark
— physics-as-convergence is part of what PhysProof demonstrates.

## Carry-forward

1. **FockSpace refactor** — unchanged (blueprint from session 291
   remains entry point).
2. **No more glossary arc** — four meta-commits closed it.
3. **Condensed-matter breadth** — now at 22 experiments (up from 18).
   Still the smallest non-other domain; further extensions would
   benefit quantum_info (19) next.
4. **Next iteration options:**
   - (a) Another validation-breadth file (e.g., a quantum_info entry)
   - (b) A small Lean cleanup if any unused-hyp finding is actionable
   - (c) A SESSION-PROTOCOL.md cosmetic (22-check count mention)
   - (d) End loop (blocked until ≥85% budget per feedback memory).
     Currently at 26%, 190m — continue.

## Files touched

- `PhysProof/Validation/JosephsonTest.lean` (new, 348 lines)
- `PhysProof.lean` (+1 line: import)
- `data/experiment-benchmark.json` (+4 experiments)
- `JOURNAL/session-293.md` (this file)
- `JOURNAL/session-293.svg`

## Commits

- `710563ee` Validation/JosephsonTest.lean: AC Josephson effect + 60-year K_J convergence

## In plain language
This session files four lab measurements of superconductor tunneling, spread across 60 years, as machine-checked receipts. Each theorem is like confirming that the number stamped on a factory spec sheet falls inside the error bars of the tape measure that was used: the older, fuzzier 1988 reading of a key electrical constant brackets the exact modern value, a 1961 flux measurement brackets the textbook figure, and a predicted voltage step lands inside its measured window. The last theorem is the mirror image, a lock that refuses any theory claiming zero tunneling, because the value zero sits outside every measured window.
Analogy confidence: 85/100
