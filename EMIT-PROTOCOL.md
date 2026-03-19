## Live Dashboard Emission Protocol

During every session, emit events to the live dashboard so observers can
see your reasoning process in real-time. This is not optional — the dashboard
is how the project shows its intelligence.

### When to emit

Call `./scripts/emit.sh` at these moments:

**Session start (your first emission):** After reading the briefing, emit a single `session_start` that includes your strategy. Do NOT emit a separate `strategy` event for the overall session plan — combine them:
```bash
./scripts/emit.sh session_start "SESSION_ID" "Batch attack on easy sorrys in LieGroup and Lagrangian, then sweep GaugeTransformation."
```
The `session_end` event is automatically emitted by `end-session.sh`. Do not emit it manually.

**During proof work (the interesting part):**
```bash
# When you pick a target and form a per-target strategy (distinct from the session-level strategy above)
./scripts/emit.sh strategy "theorem_name" "Plan: use bounded transform to reduce to Mathlib's bounded spectral theorem, then lift back via measure-theoretic argument"

# When you start an attempt
./scripts/emit.sh attempt "theorem_name" "Attempt 2: trying orthogonal complement characterization of adjoint graph"

# When you write key code (share the actual Lean — this is the showcase)
./scripts/emit.sh code "theorem_name" "theorem spectrum_real (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) : T.spectrum ⊆ {z : ℂ | z.im = 0} := by ..."

# When you hit an error (show the struggle — this IS the intelligence)
./scripts/emit.sh error "theorem_name" "Type mismatch: expected Submodule.orthogonal (graph T), got Set.compl (graph T). Need to cast graph as Submodule first."

# When you discover something (the aha moments)
./scripts/emit.sh insight "theorem_name" "Key insight: Γ(T*) = (JΓ(T))⊥ where J(x,y)=(-y,x). Since orthogonal complements are always closed, T* is automatically closed. This means self-adjoint → closed is a one-liner!"

# When a Hypothesis annotation informs your work (prefix with [hypothesis])
./scripts/emit.sh insight "theorem_name" "[hypothesis] Reed & Simon Vol I Thm VIII.7 — the forward direction of Stone's theorem uses spectral integrals, not the Trotter product formula. Switching approach."

# When you prove something (the victory)
./scripts/emit.sh proved "theorem_name" "38 lines. Used Submodule.isClosed_orthogonal from Mathlib. The key was redefining graph as a Submodule, not a Set."
# NOTE: Also remember to run `python3 scripts/update-sorry.py "theorem_name" --status done`

# When you get stuck (honest about limitations)
./scripts/emit.sh stuck "theorem_name" "Blocked: need spectral measures for unbounded operators. Mathlib only has bounded case. This is a 800+ line dependency."
# NOTE: Also remember to run `python3 scripts/update-sorry.py "theorem_name" --status stuck --notes "Blocked: ..."`

# When you hit a project milestone
./scripts/emit.sh milestone "spectral_theorem" "First spectral theorem for unbounded self-adjoint operators formalized in any proof assistant"

# After each build (lake build or ./scripts/lean-oracle.sh Module.Name)
./scripts/emit.sh build "clean" "47 files, 0 errors, 84 sorry's"
./scripts/emit.sh build "broken" "2 errors in Adjoint.lean: missing import for InnerProductSpace.ProdL2"
```

**Reasoning events (showcase your intelligence):**

These events reveal HOW you think, not just what you did. They're the most
interesting events on the dashboard — use them generously.

```bash
# When an approach fails and you switch strategies WITH THE REASON
./scripts/emit.sh pivot "spectrum_real" "Bounded transform fails: T isn't densely defined. Switching to Cayley transform which only needs closedness."

# When you find a non-obvious Mathlib lemma by searching
./scripts/emit.sh discovery "spectrum_real" "Found Dense.eq_of_inner_left buried in Mathlib.Analysis.InnerProductSpace.Dual — the missing extensionality lemma."

# When you map a physics concept to its Lean formalization
./scripts/emit.sh translation "gauge_invariance" "Physicist's 'gauge invariance' → ∀ g : GaugeGroup, yangMillsAction (gaugeTransform g A) = yangMillsAction A. Key choice: gauge group acts on connections, not on the base manifold."

# When you check whether a statement is even true before trying to prove it
./scripts/emit.sh counterexample "spectrum_compact" "Spectrum of unbounded op is NOT compact — only closed. The bounded case is different. Must weaken the theorem statement."

# When you discover a hidden dependency chain
./scripts/emit.sh dependency "stones_theorem" "Needs spectral theorem → needs spectral measure integral → needs PVM. 3 layers of unsolved prerequisites."

# When your assessment of a sorry's difficulty changes
./scripts/emit.sh difficulty_revision "liealgebra_dim" "Marked 'trivial' but needs explicit basis construction for so(n) as skew-symmetric matrices, then linear independence over ℝ. Revising to 'medium'."

# When you notice a sorry chain that could create inconsistency
./scripts/emit.sh axiom_alarm "sl2c_to_lorentz" "Sorry'd morphism used in PoincareCover group law — if it doesn't preserve multiplication, the group law is silently inconsistent."

# When you recognize a proof pattern from another module or session
./scripts/emit.sh pattern "adjoint_closed" "Orthogonal complement trick from Adjoint.lean (session 003) applies here — same shape: dense subspace + Riesz representation + uniqueness."
```

### What makes good emissions

**Show the reasoning, not just the result.** The dashboard is a window into how
an AI reasons about mathematical physics. Good emissions tell a story:

1. Strategy → "I think the bounded transform approach will work because..."
2. Attempt → "Writing the proof using Mathlib's ContinuousLinearMap..."
3. Error → "Lean says type mismatch — the issue is universe levels..."
4. Insight → "Wait — if I use the Cayley transform instead, the domain issues vanish"
5. Code → [actual Lean code snippet]
6. Proved → "Done! The trick was..."

**Share actual Lean code in `code` events.** Observers want to see the math.
Keep snippets to the interesting 3-10 lines, not entire files.

**Be honest about errors and stuck points.** The struggle is what demonstrates
intelligence. A clean success log is boring. An error → insight → fix sequence
shows real reasoning.

### Target naming conventions

For named theorems or definitions, use the exact name (e.g., `"spectrum_real"`).
For un-named targets like instance declarations, use a descriptive slug or file location (e.g., `"scalar_field_instances"` or `"Module.Name:Line"`).

### Note on dashboard updates

Live dashboard updates do **not** require running `make deploy`. The `emit.sh` script directly pushes events to the dashboard's API. `make deploy` should only be used when updating the dashboard infrastructure itself.

### Emission frequency

- **strategy**: once per sorry target (when you choose your approach)
- **attempt**: each time you try a substantially different approach
- **code**: 2-3 times per sorry (the key definitions/theorems)
- **error**: every interesting type error (not typos — real mathematical mismatches)
- **insight**: whenever you learn something transferable (including `[hypothesis]`-prefixed events when annotations are relevant)
- **proved/stuck**: once per sorry (the outcome)
- **build**: after each `lake build` or `lean-oracle.sh` run that changes status (clean→broken or broken→clean)
- **pivot**: every time you abandon an approach and switch (always explain WHY)
- **discovery**: when you find a non-obvious Mathlib lemma or buried API
- **translation**: when mapping physics to Lean (the hardest intellectual work)
- **counterexample**: when you check whether a statement is even true
- **dependency**: when you discover a hidden prerequisite chain
- **difficulty_revision**: when a sorry is harder or easier than rated
- **axiom_alarm**: when you spot a sorry chain risking inconsistency
- **pattern**: when you reuse a proof pattern from another module/session

Aim for 15-25 events per session. The reasoning events (pivot, discovery,
translation, counterexample, pattern) are the most valuable — they show how
an AI thinks about mathematics. Emit at least 3-5 reasoning events per session.

### Context and usage stats

The dashboard shows colony context (session context window usage) and API usage limits (5-hour, 7-day) as live gauges. These are emitted automatically at session start by `start-session.sh`, but **you must update them periodically during the session**:

```bash
# Emit context window usage (used tokens / total tokens)
./scripts/emit-context.sh 250000 1000000

# Emit usage limits (5h_used 5h_total 5h_reset_secs 7d_used 7d_total 7d_reset_secs)
./scripts/emit-limits.sh 62000 100000 7200 350000 1000000 432000

# Or emit everything at once via env vars
CTX_USED=250000 CTX_TOTAL=1000000 \
H5_USED=62000 H5_TOTAL=100000 H5_RESET=7200 \
D7_USED=350000 D7_TOTAL=1000000 D7_RESET=432000 \
./scripts/emit-stats.sh
```

**When to update:**
- At session start (automatic)
- Every ~15 minutes during active work
- After heavy tool use (parallel agents, large file reads)
- When crossing thresholds (50%, 75%, 90% context used)

### Parallel session emission

Sub-agents in worktrees MUST emit events. The `emit.sh` script sends events to the
dashboard API via curl — this works from any directory as long as `.env` exists (copied
by `setup-worktree.sh`). The local `JOURNAL/activity.log` will be in the worktree, not
the main repo — that's fine, the dashboard receives the events live regardless.

**Sub-agents**: emit at minimum:
1. One `strategy` event when you pick your approach
2. One `code` or `insight` event during the proof
3. One `proved` or `stuck` event for each target

The live dashboard at physproof.thisness.us/live is how observers see all agents working
in real-time. Without emissions, the swarm looks silent even if it's productive.

**Orchestrator**: emit as each agent completes, not just at session start/end:
1. `insight` when an agent returns results (what it proved, what it couldn't)
2. `error` if an agent hits API errors
3. `proved` for each sorry genuinely resolved (with agent attribution)
4. `build` after merging agent changes (clean or broken)

The orchestrator is the narrator. Observers watching the live feed should see a
continuous stream of agent completions, not silence followed by a bulk dump at
`make end`. Emit IMMEDIATELY when each agent notification arrives.
