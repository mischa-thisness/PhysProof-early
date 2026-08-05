# Session 795 — the rule says the ball must fall, physics says how fast

## Goal

Heartbeat 521, written last session, claimed that on a target with many failed attempts,
work on the layer *below* it beats work on the target — because high attempt counts select
for statement-level defects, which live in the substrate. It was written after four
consecutive sessions of doing exactly that and never attacking, which is precisely the
condition under which a self-serving hypothesis is most attractive.

So it came with a falsifier: **take a FATIGUED wall and spend a session on the target
itself.** This session ran it. `uv_stability` was the pick — RED, 22 attempts, only 2
strategy families, the most under-invested target by the Effort Protocol's own measure.

## What we proved

**On the target: the documented verdict, confirmed by construction rather than inherited.**
`RGStep` carries `blocking`, `coupling_in`, `coupling_out`, `flow`;
`BlockSpinTransformation` carries `blockFactor` with positivity and
`effectiveCoupling : ℝ → ℝ` — an *arbitrary* function, its only law being
`effectiveCoupling_pos`. So `effectiveCoupling := fun h => h / 2` satisfies everything, the
halving witness is constructible, the existential is gameable, and closing it is fraud. The
`sorry` stands.

**What the attack found that the docstring does not say.** `uv_stability` demands only
`(rg_steps k).coupling_out < (rg_steps k).coupling_in` — *decrease* — and says nothing about
the **rate**. The physics fixes the rate, and this same file formalizes it two hundred lines
below. `CouplingRecursion` says

    g_{k+1}⁻² = g_k⁻² + b₀ + r_k,   |r_k| ≤ C_sf·g_k² + C_lf·exp(−p₀(g_k))

so `g_k⁻²` grows **at most linearly** and `g_k` decays like `1/√k`. The gaming witness
`g / 2^k` has `g_k⁻² = 4^k / g²` — **exponential**. The defect is therefore not diffuse
gameability; it is **one missing clause**, and the clause is a rate bound the file already
knows how to express.

Two theorems landed, both `assert_pure_kernel`, neither resting on the Balaban structural
package — which is the point, since they say what `uv_stability` omits without assuming any
of the ~500 pages it stands for:

- **`couplingRecursion_invSq_growth_linear`** — `g_k⁻² ≤ g_0⁻² + k·M`, by induction. The
  speed limit on asymptotic freedom: the coupling must decrease, but the one-loop recursion
  caps how fast.
- **`couplingRecursion_increment_uniform_bound`** — once the coupling stays below `γ₀`, the
  increment is bounded by the *constant* `b₀ + C_sf·γ₀² + C_lf`, using `exp(−p₀ g) ≤ 1`.

With the existing `coupling_control` lower bound `g_k⁻² ≥ g_0⁻² + k·b₀/2`, the flow is
pinned between two **linear envelopes** — which no geometric sequence lies in.

## What worked

- **Running the falsifier I wrote, on the target I had been avoiding.** The hypothesis was
  convenient for me, and the test was cheap. Not running it would have left a
  self-justifying claim in the heartbeat record with nothing checking it — the exact defect
  class this whole run has been about, applied to my own reasoning about my own process.
- **Reading the structures rather than the theorem.** The gameability verdict has been in
  `.sorry-db` since 2026-06-11. Checking it meant opening `RGStep` and
  `BlockSpinTransformation` and seeing that `effectiveCoupling` is an unconstrained
  function. That is a two-minute check that four sessions of attempt-log entries had
  inherited from each other.
- **Noticing that the missing clause was already formalized in the same file.**
  `CouplingRecursion` and `coupling_control` sit two hundred lines below `uv_stability`, and
  the docstring even points at them — but as the *proof* the honest version must instantiate,
  not as the *statement* the current version is missing. Those are different roles, and
  reading it as the second is what produced the two theorems.
- **Keeping the new theorems off the Balaban package.** They quantify over any
  `CouplingRecursion`, so they cost nothing in trust and say something true regardless of
  whether the ~500 pages ever land.

## What didn't work

The attack did not close the target and was never going to; that much the prior record got
right. What it also did not do is *change the classification* — `uv_stability` is still
FATIGUED, still statement-blocked, and its named referent is unchanged.

More honestly: **my hypothesis came out ambiguous, and I would have preferred either
answer.** The attack reproduced the known diagnosis, which supports "the target is not where
movement is." It also produced a new finding and two theorems that four road-sessions did
not. The clean reading is that attacking is not worthless — it is *differently* productive —
and that is a less satisfying result than either "I was right" or "I was wrong."

## Proof patterns discovered

1. **A gameability verdict is a claim about a structure, and structures can be read.**
   "This existential is gameable" gets inherited across sessions as a fact. It is a fact
   *about the fields of the types involved*, and confirming it means opening them. Here it
   held; the value was in what else the reading turned up.
2. **When a docstring points at the machinery the honest proof needs, also ask what the
   current statement is missing.** The pointer to `CouplingRecursion` had been read for four
   sessions as "here is the hard thing to build". Read instead as "here is the clause the
   statement lacks", it yields theorems immediately.
3. **Prove the bound that excludes the cheat, not just the observation that a cheat exists.**
   "The existential is gameable by `g/2^k`" is a remark. "`g_k⁻²` grows at most linearly, so
   no geometric sequence is an RG flow" is a theorem, and it tells a future author exactly
   which clause to add.

## Difficulty calibration

- `uv_stability` itself: rated unknown, actually statement-blocked — unchanged, and the
  attack confirmed rather than moved it. `unknown → false` is not right either; the statement
  is not false, it is weaker than the physics it names.
- `couplingRecursion_invSq_growth_linear`: rated medium going in, actually easy — induction
  plus `linarith`, four lines. medium → easy.
- `couplingRecursion_increment_uniform_bound`: rated easy, actually medium — the
  `exp(−p₀ g) ≤ 1` step needed `hp₀_pos` threaded through, and `nlinarith` needed the
  squared-bound hint explicitly.
- My own process hypothesis: predicted the attack would find nothing; expected a null
  result, actual result was ambiguous-but-productive. Wrong in the interesting direction.

## Literature

- **Balaban, T.**, Commun. Math. Phys. **95**, **98**, **99**, **109**, **116**, **119**
  (1984–1989) — the ~500-page ultraviolet-stability program `BalabanStructuralPackage`
  stands for. `coupling_control` is Prop 4.1 of Paper 109 (1987).
- **Gross, D. & Wilczek, F.**, Phys. Rev. Lett. **30** (1973) 1343, and **Politzer, H. D.**,
  Phys. Rev. Lett. **30** (1973) 1346 — asymptotic freedom and the one-loop coefficient
  `β₀ = 11N/(48π²)` that `betaCoefficient_SUN` records. The `1/√k` decay this session bounds
  is the discrete-lattice shadow of their `1/log` running.
- **Eriksson**, viXra:2602.0069, Appendix A.2 — the structural decomposition this file's
  `CouplingRecursion` follows.
- `PhysProof/Physics/QFT/Constructive/LatticeLimit.lean`, s573 ruling — "any existential over
  the gap-defining data is gameable", the precedent that keeps this `sorry` in place.

## Formalization insights

**A predicate can name a physical law and constrain none of it.**
`effectiveCoupling_pos` is the only law on `BlockSpinTransformation`, and it says the
effective coupling stays positive. That is true of the physics and true of nearly every
function, so it excludes essentially nothing. The structure is named for a block-spin
transformation and constrains no blocking, no averaging, no rate — the same shape as
`GlobHypSpacetime`'s `isGloballyHyperbolic` placeholder from s791, and as `HasDynkinType`'s
`G`-free body from s647.

The generalisation worth carrying: **when an existential is gameable, look for the law that
is present but weak, not only for the law that is absent.** Here the weak law is
`effectiveCoupling_pos`; the absent law is the rate bound. Adding the second is a smaller
repair than it looked, because the file already contains its statement.

## In plain language

A rule says a ball must fall. A cheat satisfies it by making the ball vanish downward at a
thousand times gravity — the rule only said *down*, not *how fast*. Physics says how fast,
and this file already wrote that down two hundred lines away, but as the *hard thing to
build* rather than as the *missing half of the rule*.

So this session proved the speed limit: the coupling weakens as you zoom in, and there is a
cap on how quickly. Combined with the floor that was already proved, the real flow is
trapped in a narrow corridor — and the cheat's trajectory is nowhere near it. Nothing was
closed; what changed is that the missing sentence is now written and checked, so whoever
strengthens the statement knows exactly what to add.

Analogy confidence: 90/100

## How this connects to the mass gap

Ultraviolet stability is charter Layers 11–14 and the hardest single stretch of the Clay
road: without it there is no continuum limit, and without the continuum limit there is no
mass gap to prove. `uv_stability` is where the ~500 pages of Balaban's program attach.

This session does not advance that program. It sharpens what the project is *asking* of it:
the current statement would be satisfied by a flow no physicist would accept, and the
theorems landed here say precisely which inequality separates the real flow from the fake
one. When `rg_steps` becomes a defined construction from the Wilson action, these bounds are
what it will have to satisfy — and they are already proved, for any `CouplingRecursion`,
without assuming the package.

## Sorry status changes

**None.** `uv_stability` keeps its `sorry`; the attack confirmed it must. Open `8`,
permanent `26`, done `684`, genuine `591`. Two new theorems, both sorry-free and
pure-kernel.

## What should happen next

1. **Strengthen `uv_stability`'s statement with a rate clause** — this is now a bounded,
   specifiable change rather than a vague "the existential is gameable". It touches a public
   theorem statement, so it is a proposal, not a cleanup.
2. **Two more FATIGUED walls, one session each on the target itself**, to resolve heartbeat
   521's falsifier. One data point is not a result, and I have said so in the attempt log
   rather than banking the ambiguity as support.
3. **`prop-2026-08-05-005` remains the cheapest high-value decision** — the causal-structure
   road is otherwise complete.
4. **Mischa's queue is ten**, `prop-2026-08-04-007` first.

## Session audit

- **Full `lake build` clean**: 8,675 jobs, 0 errors, 0 `error:` lines, `Found 0 errors in
  10190 declarations`.
- **Both new theorems `assert_pure_kernel`** and stated over an arbitrary
  `CouplingRecursion`, so neither imports the Balaban package's trust.
- **Gameability verified by construction** — `RGStep` and `BlockSpinTransformation` read at
  source, not inherited from the attempt log.
- **One commit**, `098d9a6b8`, pushed. Staged file-by-file.
- **Attempt logged** as `direct:` with the falsifier result recorded as ambiguous rather
  than as confirmation.
