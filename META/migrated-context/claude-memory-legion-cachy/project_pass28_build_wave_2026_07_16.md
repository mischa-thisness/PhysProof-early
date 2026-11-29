---
name: project-pass28-build-wave-2026-07-16
description: "s724 pass-28 wave — halves drained 48/48, 0-stale confirms hb 449, edition-triple-check has POLARITY, convergent-bracket pattern, worktree join-collision lesson, concurrent-instance checkpoint"
metadata: 
  node_type: memory
  type: project
  originSessionId: d22bd816-088c-4740-a65a-713afbbdbde3
---

**s724 (2026-07-16)** — pass-28 build wave, one iteration, 18 commits, all pushed.

- **Halves A+B drained 48/48** (39 fleet items via 6 worktree agents + 2 inline + prior-iteration 9), 0 refused, 0 sorrys, 0 band widenings. hb 449's staleness falsifier did NOT fire: **build-time staleness 0/39 vs 15% at verify time** — verification pinning specs to HEAD works; the banked-spec cache holds. s723's ≥25-of-50 volume prediction verified with headroom → next volume dial should price harder content, not more items.
- **Edition-triple-check has POLARITY** (extends [[project-validation-physics-derivation-2026-06-19]]): re-derive the VALUE from the primary PDF first; the value picks the edition; then harmonize the other legs. One session produced all three polarities: CKM global-fit values → PDG 2022 (label lied, and the *method* label lied too — global fit posing as direct superallowed/Kl3), quark/top/α_s(M_Z) → PDG 2024 Navas (DOI lied), α_s(m_τ)=0.330(14) → **PDG 2014** Olive (BOTH lied — "unchanged from its value in the 2012 review"). Banked follow-ups: G_F …87→…88 digit refresh + α_s(m_τ)→0.312(15) are deliberate band-touching items, NOT prose fixes.
- **Convergent-bracket pattern**: norm_num has a practical power-literal ceiling (2^1584<3^1000 fails); bracket log_b(a) with small continued-fraction convergents instead (2^198<3^125 and 3^41<2^65 for log₂3). Verify passes should price TACTIC BUDGETS, not just mathematical truth.
- **Worktree fleets hide join collisions**: A1's ParticleZoo `ZBosonMassTest` collided with WBosonTest's same-named instance landed earlier in the same session — invisible in both worktrees, caught only by the orchestrator's IMPORTER build on merged main (renamed `ZooZBosonMassTest`). **How to apply:** after applying parallel instance-layer batches, grep repo-wide for every new phantom-type name AND build at least one downstream importer before committing.
- **Checkpoint call**: resume's warm-end completed+pushed but my 10-min Bash timeout killed warm-start; state inspection found a live concurrent directed instance (dashboard header-stats, 5 agents). Yielded per the s676/s714 precedent ([[project-concurrent-committer-main]]). **Lesson: run `session-loop.sh resume` with run_in_background, never under a foreground timeout** — the pipeline legitimately takes >10 min (LLM narrative + deploy).
- Residue queue: RESCOPED items beyond the halves remain banked in `.work/s723/pass28-verify-verdicts-wave{1,2,3}.json`; Arute uncertainty-deflation + `aspect1982_disjoint_from_2015_trio` still open (s723 carry).
