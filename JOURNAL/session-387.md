# Session 387 — 2026-04-30 (uniformPL side of PL uniqueness + dashboard fix interrupt)

## Goal

Iter 4 of the autonomous-loop run. Mischa interrupted mid-iteration
to dispatch a dashboard audit (`5hr/7day usage stats bar +
systemmetrics`). After fixing two silent infrastructure bugs,
resumed iter 4 to start the bridge `uniformPLApprox K = yarotskyApprox K`
on `[0, 1]`.

**Outcome:** dashboard fix shipped (2 bugs); 3 sorry-free Lean
lemmas (partial bridge corollary + strengthened drop bound +
uniformPL linearity on dyadic subintervals); the **uniformPL side**
of PL-interpolant uniqueness is now in place.

## Dashboard fix (interrupt)

Two silent infrastructure bugs blocking the live `5h/7d` bar and
sysmetrics widget:

1. **`scripts/usage-stats.sh`** — Python embedded in bash heredoc
   contained unescaped `"more elapsed"` and `\"budget remaining\"`
   in a comment, which terminated the bash double-quoted string
   prematurely. Every invocation produced
   `SyntaxError: '{' was never closed`. The script silently failed
   for ~5 days; `appData.usageLimits.updated_at` was frozen at
   `2026-04-25T03:37`. Fix: replace inner quotes in the comment
   with plain phrases.

2. **`scripts/start-daemons.sh`** — orphan-killing regex didn't
   anchor against `pgrep -a` output's `PID command-line` format,
   so the orphan filter never matched. 59 zombie push-inverter
   processes had built up over a week. Fix: anchor pattern with
   `^[0-9]+ `.

After fix: `usageLimits.updated_at` fresh; sysmetrics flowing every
30s; both daemons singletons per registry. Committed in `1d671444`,
pushed.

## What we proved (Lean)

### Partial bridge corollary (commit `8d32bbf1`)

```lean
theorem uniformPLApprox_eq_yarotskyApprox_at_knot
    (K j : ℕ) (hj : j ≤ 2 ^ K) :
    Yarotsky.uniformPLApprox K ((j : ℝ) / 2 ^ K)
      = Yarotsky.yarotskyApprox K ((j : ℝ) / 2 ^ K) := by
  rw [uniformPLApprox_at_knot K j hj,
      ← Yarotsky.yarotskyApprox_at_knot K j hj]
```

Both sides equal `((j : ℝ) / 2^K)^2` by the two capstone knot
identities (s385/s386). Pins agreement at the `2^K + 1` dyadic
knots; partial bridge.

### Strengthened drop bound (commit `380e3ffc`)

```lean
lemma yarotskyTerms_drop_thresholds_ge (K j : ℕ) :
    ∀ p ∈ (yarotskyTerms K).drop j, ((j : ℝ) + 1) / 2 ^ K ≤ p.2
```

Strengthens `_drop_thresholds_gt` from `> j/2^K` to `≥ (j+1)/2^K`.
The precise bound for the closed subinterval boundary — at the
right endpoint `y = (j+1)/2^K`, the minimal drop threshold equals
`y`, so `relu(y - p.2) = 0` still holds.

### UniformPL linearity on dyadic subintervals (commit `380e3ffc`)

```lean
lemma uniformPLApprox_eq_active_sum_on_subinterval
    (K j : ℕ) (hj : j ≤ 2^K - 1) (y : ℝ)
    (h_left : (j : ℝ) / 2^K ≤ y)
    (h_right : y ≤ ((j : ℝ) + 1) / 2^K) :
    Yarotsky.uniformPLApprox K y
    = (1 / (2:ℝ)^K) * y +
        (((yarotskyTerms K).take j).map
          (fun p => p.1 * (y - p.2))).sum
```

The right-hand side is **affine in `y`** — the take prefix is
`y`-independent, so each summand `p.1 · (y - p.2)` is affine in `y`.
This is the **uniformPL side of PL-interpolant uniqueness**:
`uniformPLApprox K` is provably linear on each closed dyadic
subinterval `[j/2^K, (j+1)/2^K]`.

Proof template (~50 LOC):
1. Reshape via `Yarotsky.plReluSum` definitional equality
2. Split list via `List.take_append_drop`
3. **Take side**: `relu(y - p.2) = y - p.2` (using
   `_take_thresholds_le K j p hp ≤ j/2^K ≤ y`)
4. **Drop side**: `relu(y - p.2) = 0` (using
   `_drop_thresholds_ge K j p hp ≥ (j+1)/2^K ≥ y`)

The `_drop_thresholds_ge` strengthening was load-bearing — without
the tight `≥ (j+1)/2^K` bound, the right-endpoint case would not
collapse cleanly.

## What this signals — half the bridge in place

Status of the bridge `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`:

| Piece | Status |
|-------|--------|
| Both pin to `y²` at every dyadic knot | ✅ s385 + s386 |
| Partial bridge (at the discrete knots) | ✅ s387 iter 4 commit 1 |
| `uniformPLApprox K` linear on each subinterval | ✅ s387 iter 4 commit 2 |
| `yarotskyApprox K` linear on each subinterval | ⏳ open — needs `toothIter` linearity on subintervals |
| PL-uniqueness composition → full equality on `[0, 1]` | ⏳ open |
| Headline `relu_squaring_of_yarotsky` | ⏳ open |

The remaining piece — `yarotskyApprox K` linear on each dyadic
subinterval — requires showing each `toothIter s x / 4^(s+1)` is
linear on `[j/2^K, (j+1)/2^K]` for `s ≤ K`. This is the classical
fact behind Yarotsky's PL construction but non-trivial in Lean.
Each `toothIter` iteration introduces a finer dyadic partition,
and showing it's linear on the *coarser* partition involves
unrolling the tooth structure piecewise.

Estimated ~80-150 LOC. This is the natural target for the next
focused work session.

## Cumulative arc s383-387

| Session | Lemma(s) | LOC | Note |
|---------|----------|-----|------|
| s383 | take_eq + drop_eq | ~12 | partial; honest revert |
| **s384** | bridge stack (5) + _at_knot_le_pred | ~140 | uniformPL interior |
| **s385** | unified _at_knot | ~12 | uniformPL capstone |
| **s386** | yarotskyApprox_at_knot | ~80 | recursion side |
| **s387** | partial bridge + drop_ge + uniformPL linearity | ~64 | half PL uniqueness |

**Cumulative s384-387: 11 sorry-free lemmas, ~296 LOC.**

The bridge-then-close pattern (heartbeat 144) keeps generalizing.
Each iteration externalizes structural work into reusable lemmas;
the next iteration uses those as bridge pieces. Heartbeat 145
(written this session) reflected on the silent-bug surface as
the dual of the bridge pattern: small infrastructure decay
that goes unnoticed until someone looks at the bar.

## Difficulty calibration

- Partial bridge corollary: predicted ~2 LOC, actual ~2 LOC. ✓
- `_drop_thresholds_ge`: predicted ~10 LOC, actual ~12 LOC. ✓
- `_eq_active_sum_on_subinterval`: predicted ~40-60 LOC, actual ~50
  LOC. ✓ The `show Yarotsky.plReluSum (1/2^K) ... = ...` workaround
  for the forward-reference issue with `uniformPLApprox_eq_plReluSum`
  cost ~5 LOC vs the cleaner `rw` approach. Worth noting: the file
  ordering matters — utility lemmas must precede consumers.

Dashboard fix: predicted ~30 min total; actual ~15 min once I
isolated the bash heredoc quote bug. The `pgrep -a` regex anchor
fix took ~2 min once the pattern issue was visible.

## What worked

- The active-set bridge stack (s384) generalized cleanly:
  `_eq_active_sum_on_subinterval` reuses `_take_thresholds_le`
  AND a strengthened `_drop_thresholds_ge`. Same proof template,
  swapped relu collapse direction.
- The bash trace `bash -x scripts/usage-stats.sh --json` was the
  diagnostic move that surfaced the heredoc quote bug — the bash
  re-quoting of the Python script revealed the unescaped `"more
  elapsed"` truncation immediately.
- Manual `pgrep -a -f` then `grep -E "$pattern" | head -5` showed
  the pattern wasn't matching — just running the regex against
  one process fixed it.

## What didn't

- The full bridge `uniformPLApprox K = yarotskyApprox K` on `[0, 1]`
  needs PL-uniqueness (or proving uniformPLApprox satisfies the
  same `_succ_recursion` as yarotskyApprox). Both routes are heavy
  (~150-300 LOC). I landed only the corollary at the discrete knots,
  which is partial. Honest stop: did NOT attempt the full bridge.

## In plain language
Picture approximating the parabola y = x-squared by stacking a pile of hinged ramps, each of which lies dead flat until you pass its kink point and then tilts by a fixed amount. This session proved that between any two neighboring kink points, every ramp in the pile is either already fully tilted or still completely flat -- none of them bends in the middle of that stretch -- so the stacked total is a perfectly straight segment there, like connecting marked fence posts with a taut ruler. It also checked that the ramp-sum lands exactly on the true parabola at each post; straight-between-posts plus lands-on-every-post is one of the two matching halves needed to show that two such dot-to-dot drawings hitting the same posts must be the identical picture.
Analogy confidence: 82/100

## Open questions

1. The yarotsky-side linearity (`yarotskyApprox K` linear on each
   dyadic subinterval) is the symmetric piece needed for full
   PL-uniqueness. Heartbeat 145 named it as "concentrated work mode";
   iter 7 will start with `yarotskyApprox 1` as the m=1 case.

2. The infrastructure decay surface (heartbeat 145 §4): how many
   other scripts have silent failure modes? An audit cron weekly
   running `--json --help` on every script in `scripts/` would
   catch the same shape of bug. Not implemented this session.

3. `appData.usageLimits.updated_at` was 5 days stale and nothing
   alerted. The freshness-watchdog daemon exists but didn't catch
   this. Why? Worth checking what its threshold is set to for the
   limits feed.

## Literature

- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  [DOI: 10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)
  · [arXiv:1610.01145](https://arxiv.org/abs/1610.01145).

- PL-interpolant uniqueness (the next major piece): in classical
  approximation theory, the space of continuous PL functions with
  knots at a fixed set `{x_0 < ... < x_n}` is `(n+1)`-dimensional,
  spanned by hat functions `φ_i(x) = max(0, 1 − |x − x_i|/h)`.
  Two PL functions in this space agreeing at every knot are
  identical — proof via dimension argument. Mathlib does not
  currently formalize this for dyadic knots specifically; would
  need a small bespoke proof.

## Sorry status changes

Scanner: 7 → 7 open (no change). Done count 780 → 783 (+3 genuine).

## Session audit (23 dimensions)

Build clean (8294 jobs) before AND after each commit. All Wave-1
checks PASS. SVG smoke-tested clean after band-gutter fix
(caption was at y=234, sat in 225-235 art/metrics gutter; moved
to y=222). No new sorrys; no conditional-form additions; no silent
axiom-discharge. Two infrastructure script fixes (one Python
heredoc quote bug, one regex anchor bug); both committed and
pushed.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +28 + +102 = +130 lines across two iter-4 Lean commits
- `scripts/usage-stats.sh` — fixed Python heredoc quote bug
- `scripts/start-daemons.sh` — fixed orphan-killing regex anchor
- `Claude.Nature.md` — heartbeat 145 prepended (~110 lines)
- `JOURNAL/session-387.md` — this file
- `JOURNAL/session-387.svg` — piecewise-linear interpolant motif
