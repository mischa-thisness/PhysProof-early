# Session 294 — 2026-04-23

## Goal

Session 293 closed the five-register arc with a condensed-matter
validation commit. Session 294 continued in content register and
targeted `quantum_info`, the remaining smallest non-other benchmark
domain at 19 experiments.

## Outcome

**One atomic commit (`3b763dcd`), 369 insertions, clean build
(8519 jobs).**

### Commit — `3b763dcd` — `PhysProof/Validation/HOMDipTest.lean`

Three measurements + six theorems + one `TestablePrediction` instance
for the Hong-Ou-Mandel two-photon coincidence-dip experiment:

- `hom_dip_hom_1987` — V = 0.83 ± 0.05 (original HOM 1987 observation)
- `hom_dip_on_chip_modern` — V = 0.99 ± 0.01 (Lang 2022 on-chip silicon-photonic)
- `hom_classical_ceiling` — V = 0.5 exactly (Fearn-Loudon 1987 classical bound)

Theorems formalize:

- The 1987 measurement lies in its own quantum window [0.78, 0.88]
- The 1987 central value 0.83 strictly exceeds the classical ceiling 0.5
- The modern measurement lies in [0.98, 1.00] (near-ideal)
- The classical window [0, 0.5] is formally incompatible with both
  the 1987 and modern intervals — classical hidden-variable theories
  are falsified
- The 1987 and modern intervals are disjoint (0.88 < 0.98), witnessing
  35 years of source improvement

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged — all theorems proved, no new sorrys).
- Benchmark experiments: **173 → 176** (+3).
- Benchmark domains: **quantum_info 19 → 22**; files **50 → 51**.
- Build: **clean (8519 jobs)**.
- Sorry-free files: 51/51.

## Domain-balance threshold crossed

Post-session-294 benchmark histogram:

| Domain | Experiments |
|---|---:|
| particle_physics | 66 |
| quantum_gravity | 24 |
| condensed_matter | 22 |
| quantum_info | **22** |
| cosmology_gravity | 20 |
| information_theory | 20 |
| other | 2 |

**All five physics domains are now at ≥20 experiments.** Heartbeat 76
(session 273) flagged the condensed-matter-vs-particle-physics
imbalance at cosmology_gravity=17, information_theory=17. Sessions
271–274 closed those gaps. Sessions 293–294 closed the last two
(condensed_matter: 18→22, quantum_info: 19→22). The 18-to-22 band
is the new balance envelope.

This isn't a proof; it's a metric of benchmark coverage. But it's a
metric that now tells a different story: the formal bridge between
Lean content and measured physics spans a full map, not a subset.

## The six-register arc: 289 → 294

| Session | Commit | Register |
|---|---|---|
| 289 | `90027bd5` | fix |
| 290 | `9fa7b2d6` | tool |
| 291 | `91248c66` | plan |
| 292 | `245769e9` | wire |
| 293 | `710563ee` | content (Josephson, +4) |
| 294 | `3b763dcd` | content (HOM dip, +3) |

Register shifted four times through iterations 1–4, then held
"content" for two consecutive iterations (sessions 293, 294). The
hold let me close the domain-balance threshold in a focused way —
two atomic commits, two validation files, condensed_matter 18→22
and quantum_info 19→22.

## What we learned

**Consecutive content commits compound.** Each validation file on its
own adds ~3-5 experiments. Two in a row land specific thresholds
(domain balance across all physics domains). The marginal utility of
content commits is larger when they close a named goal.

**The first try tends to work now.** Session 293's `JosephsonTest` had
a comment-nesting error (unbalanced `/-`) and required a rebuild.
Session 294's `HOMDipTest` built on the first attempt. The template is
now internalized. Future validation files should take ~20 min, not
30-60.

**The sixth register wasn't novel — it was a repeat.** Session 293's
"content" became session 294's "content". That's not a failure mode;
it's an honest signal that when an arc has reached its destination
(domain balance), further iterations are about finishing the reach,
not about introducing new categories.

## Carry-forward

1. **FockSpace refactor** — unchanged (blueprint from session 291).
2. **Domain balance is now achieved.** Further validation-breadth
   work would target *within*-domain depth (e.g., another
   condensed_matter file on heat-capacity or phonon-drag) rather
   than *across*-domain fill, which has less strategic value.
3. **Next iteration options:**
   - (a) One more validation file if a specific cross-domain gap
     surfaces (less strategic now)
   - (b) Small Lean cleanup — unused-hypothesis finding or similar
   - (c) A benchmark-metadata audit (e.g., per-paper citation
     completeness, DOI verification)
   - (d) End loop — blocked until ≥85% per feedback memory. Currently
     ~29%, 178m remain. Continue.

## Files touched

- `PhysProof/Validation/HOMDipTest.lean` (new, 303 lines)
- `PhysProof.lean` (+1 line: import)
- `data/experiment-benchmark.json` (+3 experiments)
- `JOURNAL/session-294.md` (this file)
- `JOURNAL/session-294.svg`

## Commits

- `3b763dcd` Validation/HOMDipTest.lean: Hong-Ou-Mandel two-photon interference + classical falsifier

## In plain language
Picture two identical marbles rolled into opposite mouths of a Y-shaped junction where the quantum rule makes them leave paired down the same branch, so a tally of 'they came out separately' sinks toward zero — how deep that dip goes is the number physicists call visibility. This session wrote down three measured dip-depths as marked bands on a ruler: a 1987 reading near 0.83, a modern on-chip reading near 0.99, and the hard 0.5 line that ordinary non-quantum light can never cross. It then had the machine check that both real readings sit entirely above the 0.5 line — ruling out any classical explanation — and that the old and new bands do not overlap, showing the hardware genuinely sharpened over the intervening 35 years.
Analogy confidence: 80/100
