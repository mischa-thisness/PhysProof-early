# Session 703 — 2026-06-29 (the holographic 1/4, derived from the area law)

> "Derive another validation node." The s702 recon had already priced the whole
> suite and left exactly one verified-but-unbuilt candidate on the table: the
> **Schwarzschild Bousso saturation ratio** `S_BH / (A/4) = 1`. This session built
> it — the node's saturation `1` is no longer a hand-typed literal but the quotient
> of two *independent* Schwarzschild quantities (entropy `4πM²` and horizon area
> `16πM²`) collapsing through the Bousso/Bekenstein-Hawking `1/4` coefficient. One
> small def in `BekensteinTest.lean`, one cross-module wiring theorem in
> `BoussoBoundTest.lean`, axiom-clean, full build 8620.

## Goal

Continue the validation-physics derivation campaign (directive s676): take one more
`Validation/*.lean` node from an asserted bound to a first-principles derivation.
The s702 full-suite recon's candidate list had three survivors — Grover and CKM
unitarity landed last session; the **Bousso `S_BH = A/4`** (recon runner-up,
confidence 72) was the remaining one. Rather than re-run a fresh recon over an
already-surveyed suite, harvest the verified candidate.

## What we proved

Three axiom-clean declarations (`#print axioms` → `[propext, Classical.choice,
Quot.sound]`):

- `schwarzschildHorizonArea` (`BekensteinTest.lean`) — the event-horizon area
  `A = 4π R_s² = 16πM²`, built from the existing `schwarzschildRadius`.
- `bekensteinHawking_eq_area_div_four` (`BekensteinTest.lean`) — `S_BH = A/4` by
  `unfold; ring`; the holographic `1/4` as a geometric identity.
- `schwarzschild_bousso_saturation_ratio_matches_derived` (`BoussoBoundTest.lean`)
  — the node's `value = bekensteinHawkingEntropy M / (schwarzschildHorizonArea M / 4)`
  for any `M ≠ 0`; the RHS collapses to `1` via the area law.

## What worked

- **Harvesting the recon runner-up instead of re-surveying.** The s702 sweep had
  already adversarially verified this candidate (number re-derived, lemmas
  grep-confirmed); the honest move was to build it, not re-price the suite.
- **Checking the "easy-looking siblings" first and rejecting them honestly.**
  `N_ν = 3` (NeutrinoTest) looked like a derivable counting fact but is a genuinely
  OPEN free parameter (the generation count, F16) — not derivable. No PMNS-unitarity
  node exists to reuse the s702 CKM lemma. Confirming the dead ends saved a session.
- **Scratch-first on the cross-module algebra.** The area-law collapse +
  `div_self` + nonzero-denominator chain was validated in a `lake env lean` scratch
  with mock defs before touching either real module.
- **Building the area def beside the entropy def** so `S_BH = A/4` is one `ring`,
  and the import (`BoussoBoundTest → BekensteinTest`) is acyclic.

## Proof patterns discovered

- **Derived-ratio = collapse of independent quantities.** A degenerate `[1,1]`
  band becomes genuine content when the `1` is `(quantity A)/(quantity B)` where
  A and B are *separately* defined (entropy law vs sphere-area-at-`R_s`) and only
  coincide through a named coefficient. The honesty test: is the RHS a nontrivial
  expression, or a restatement of the literal? Here it is the former.
- **`div_self` of a positive product without `positivity`'s hypothesis-scan.**
  `4πM² ≠ 0` closes robustly as
  `mul_ne_zero (mul_ne_zero (by norm_num) Real.pi_ne_zero) (pow_ne_zero 2 hM)` —
  explicit factor-by-factor, no reliance on `positivity` picking up `hM` from context.
- **`rw [value_lemma, ← structural_lemma, div_self]`** is the clean shape for an
  asserted-value-equals-derived-ratio wiring: rewrite the literal to the structural
  identity, then cancel.

## Difficulty calibration

- `schwarzschild_bousso_saturation_ratio_matches_derived`: medium → actually easy — the recon's confidence-72 priced a 2-file edit + cross-module import, but the algebra was one `ring` and the only real choice was the (acyclic) import direction. Slightly over-priced.
- `N_ν = 3` as a derivation target: medium → actually impossible (correctly rejected) — it reads like a kinematic counting fact but is a free SM parameter (the generation count, F16), genuinely OPEN and not derivable.
- `schwarzschildHorizonArea` def: trivial → actually trivial — a one-line `4π R_s²`; the witness-depth value is entirely in pairing it with the entropy law via `bekensteinHawking_eq_area_div_four`, not in the def itself.

## Literature

- **Bousso, R. (1999)**, "A covariant entropy conjecture," *JHEP 9907:004* — the
  covariant entropy bound `S ≤ A/4` on light-sheets.
- **Flanagan, Marolf, Wald (2000)**, *Phys. Rev. D 62, 084035* — proof of the
  Bousso bound under the null energy condition.
- **Bekenstein, J. (1973)**, *Phys. Rev. D 7, 2333*; **Hawking, S. (1975)**,
  *Commun. Math. Phys. 43, 199* — `S_BH = A/4` (in `G = ℏ = c = k_B = 1`).
- **Egan & Lineweaver (2010)**, *ApJ 710:1825* — the cosmic-entropy budget the
  file's other three (still-literal) nodes encode.
- `docs/WITNESS-DEPTH.md`; `META/derive-all-validation-physics-roadmap-2026-06-18.md`
  § Execution pass 19.

## Formalization insights

- **`positivity` on `4πM² ≠ 0` is fragile** when the nonzero-ness depends on a
  context hypothesis `M ≠ 0`; the explicit `mul_ne_zero`/`pow_ne_zero` chain is
  the robust idiom (and self-documents which factor carries the hypothesis).
- **Cross-module imports within a Validation subdirectory are cheap and acyclic**
  when the dependency points "down" (Bousso, the higher-level cosmic-budget file,
  importing Bekenstein, the BH-primitive file) — check the importee's imports for
  a cycle, then it is a one-line addition.

## In plain language

A black hole is the one object that exactly fills its own entropy "occupancy
limit" — its entropy equals one quarter of its horizon area. The node already
asserted that saturation as the number `1` (the ratio of entropy to area-over-four).
This session proved that `1` is the geometry working out: the horizon area
(`16πM²`) divided by four really does equal the Bekenstein-Hawking entropy
(`4πM²`), so the ratio is forced to `1`, not written in by hand.

**PLG confidence: 87/100** — the occupancy-limit metaphor is faithful (saturation
= filling the limit exactly) and the "geometry working out" captures that the `1`
is now derived from two independent formulas. Where it leaks: it doesn't convey
that this is the *structural* identity for an idealized Schwarzschild hole, not a
statement about any measured black hole's entropy (which we don't compute).

## How this connects to the mass gap

This is on the holographic / quantum-gravity side, not the Yang-Mills critical
path. But the `S_BH = A/4` law is the keystone of the holographic Triangle
(Bekenstein + Bousso + Casini/Holevo) that `docs/CLAUDE.md` names as a Foundations
structural family — deriving the `1/4` here is the first genuinely-derived vertex
of that would-be Tetrahedron, the same breadth-surfaces-structure pattern that
produced the information-thermodynamic triangle.

## What should happen next

- **The s702 recon's candidate list is now fully built** (Grover, CKM, Bousso). A
  genuinely-new single-session node needs a *fresh* recon pass over the suite — the
  next "derive another node" should start there, not from a stale candidate list.
- The Egan–Lineweaver cosmic-entropy `log10` nodes in this same file stay literal
  (a ΛCDM forward model is OPEN); do not try to "derive" those.
- The genuine multi-session builds are unchanged: Casimir mode-sum, the ML
  mean-energy QSL, the stat-mech / Lorentzian / loop-engine keystones.

## Sorry status changes

None. This is a witness-depth upgrade (asserted literal → derived theorem), not a
sorry closure — open-sorry count stays 12. The `⊢ N derived` campaign chip
increments by 1 (`*_matches_derived` greppable from source).

## Session audit

- Full `lake build`: clean, **8620 jobs**, 0 new sorrys, 0 new axioms.
- `#print axioms` on `schwarzschild_bousso_saturation_ratio_matches_derived` and
  `bekensteinHawking_eq_area_div_four`: `[propext, Classical.choice, Quot.sound]`.
- Non-vacuity: the `M ≠ 0` hypothesis is satisfiable (witnessed at `M = 1`), so the
  theorem is not vacuous; the value-lock is structural (via
  `schwarzschild_exactly_saturates_bousso`).
- Honest scope named in-module: the structural `S_BH = A/4` saturation, NOT the
  empirical Egan–Lineweaver cosmic numbers (which stay literal benchmarks).
- Rejected `N_ν = 3` as a derivation target (OPEN free SM parameter), not attempted.
