# Seeing beyond the cutoff

The original animated prototype is archived as `index.html`. The authoritative
publication source is `dashboard/src/html/spectral-gap.html`, served at
`/explain/spectral-gap`. No new Lean proof is claimed and no proof count changes.
The sections below preserve the design and longer-term integration plan;
publication checks are recorded in `VERIFICATION.md`.

## Experience

Two synchronized spectra initially show the same finite compression. The
visitor reveals their tails: one leaves (0,1) empty; the other supplies the
positive eigenvalues 1/j. Both have arbitrarily high energies, so the example
does not trade an unbounded operator for a bounded one. Moving the cutoff
constructs a new pair and resets the reveal. This is visibly explained.

The second scene replaces the hidden tail with explicit bounds. Sliders move
the coupling bound and requested gap against the smaller eigenvalue of a
2-by-2 comparison matrix. A failed sufficient inequality says inconclusive,
not gapless. Animation depicts the proof estimate, not Schrödinger evolution.

The same scenes carry four interchangeable explanations:

1. Intuition: the seen coordinates do not determine the unseen coordinates.
2. Undergraduate: finite compression, diagonal sequences, a quadratic inequality.
3. Graduate: maximal operator domains and bounds on a quadratic-form domain.
4. Postgraduate: quantifier order, domain invariance, spectral exclusion,
   non-vacuity and exact proof obligations.

Play/pause and manual steps are available. Motion is off by default, stops
when the document becomes hidden, and is disabled by the system's reduced-motion
preference or the explicit still-frames checkbox. The layout reflows at phone
width. A stable still and transcript should accompany each published scene.

## One story across the dashboard

Use one story identifier, `spectral-gap-certificate`, with separate scene,
explanation level, theorem locator, proof status and source revision fields.
Narrative links never determine proof status. Status comes from source and
the compiled census; a recent story update never refreshes a proof timestamp.

| Surface | What it teaches | Integration |
| --- | --- | --- |
| Live feed | What changed in our understanding, including rejected approaches | Existing strategy/discovery/pivot/calibration/proved events, each with its real plain-language gloss and confidence; link to the relevant explainer scene after the route exists |
| Journal | The complete research record | Question, model definitions, attempted proofs, counterexamples, exact assumptions, controls and build evidence; desktop and portrait artwork plus replay link |
| Heartbeat | Why the discovery is interesting | A new dated, manually written reflection, distinct from the activity feed; explain the difference between finite observation and finite proof |
| Dependency graph | Which construction makes the next claim possible | Source-backed nodes for actual new modules; retain import edges as imports, and clearly distinguish any curated narrative ordering |
| Atlas | How to travel from the idea into exact declarations | Extend existing user-paced tour machinery with stops resolved to actual source declarations and the corresponding explanatory scene |

Do not create counterfeit theorem nodes to fill out the story. Before the
Lean modules exist, the proposed steps belong in the explainer's research
plan. Later, the source scanner and strict Atlas builder introduce them.
Published badges should separately identify illustration, mathematical
argument and compiled Lean proof. Existing compiler-trusted material remains
distinct from pure-kernel material.

## First publication slice

Add one lazy-loaded explainer route (proposed `/explain/spectral-gap`) using
the existing dashboard build/route conventions. Support scene and depth in
the URL, so the same visitor position can be opened from all five surfaces.
Do not bundle animations into the dashboard's initial graph payload or add
long prose to the already oversized Atlas manifest; keep it in detail content.
Use the existing tour's Next/Previous controls and retain manual navigation.

Before calling it published: validate JavaScript, test both scenes and all
four levels, check phone layouts and still frames, run production smoke,
verify the new route and source-linked entry points, and compare source
revision/census timestamps. See `VERIFICATION.md` for the completed checks.

## Draft journal passage

**Question.** Can a finite matrix certify a gap of an infinite operator?
The statement needs qualification. A finite compression alone leaves room
for both a gapped and a gapless continuation. The proposed pair strengthens
that observation: both operators are unbounded and share the same maximal
domain. The remaining information must be supplied by bounds on the tail
and on its coupling to the observed block.

**Work this turn.** Built and inspected an animated two-scene preview with
four explanation levels. Independent mathematical review caught a crucial
wording issue: the observed entries are selected basis coordinates, not the
globally lowest energy levels. The interface also distinguishes a new pair
at each cutoff from deeper observation of one fixed pair. Neither the pair
nor the general certificate is claimed as a new Lean theorem.

**Next mathematical step.** Formalize the shared-domain diagonal pair, then
the sufficient block inequality, before attempting the operator-level
certificate. No fixed numerical slider setting substitutes for the genuine
operator hypotheses.

## Draft heartbeat: The world outside the window

The revealing feature of the proposed examples is how little must change.
The visible matrix stays fixed. The unbounded part stays shared. Even the
operator domain can stay the same. In the remaining coordinates, replacing
1 by 1/j changes whether any positive energy floor survives.

That suggests a better question than asking whether a computation is large
enough: what has justified extending its conclusion beyond the coordinates
it inspected? A finite proof can answer that question by controlling the
whole remainder at once. The certificate project would make this distinction
visible: a finite observation displays a window; a finite proof can supply a
statement about everything outside it.

The animation illustrates this argument. It does not yet carry a Lean proof
of the new construction. That is the next work, and the boundary worth showing.

In plain language: two landscapes can match inside a window while differing
beyond it. The analogy is faithful about missing information but does not
represent operator domains or spectral measures. Confidence: 94/100.
