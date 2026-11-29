<!-- Converted from 'PhysProof — Orientation.docx' (2026-09-19) on F:\PhysProof — Claude Project Context -->

# PhysProof — Orientation

Stable orientation for any chat in this project. No live counts appear in this document by design — per the repo's own rule that live counts are never hardcoded into an always-loaded doc. Every number lives in a file named below; read it from the folder rather than quoting this page.

## What PhysProof is

A Lean 4 + Mathlib library formalizing the relationship between physics, computation, and information. Open-source, long-running, single-maintainer (Mischa, GitHub Mischa-G), developed in numbered sessions — several hundred of them — each closed out with a journal entry, a heartbeat, an SVG, and a deploy to the live dashboard at physproof.thisness.us.

Repo root on Mischa's machine: ~/projects/PhysProof-alpha (connected to this project as the folder PhysProof-alpha).

## The three anchors

I. Yang-Mills mass gap — a $1M Clay Millennium Prize problem, and the hard target. Full scaffolding is formalized: unbounded operator spectral theory, PVM integration, Stone's theorem, the Wightman axioms (first formalization in any proof assistant), a 10-step constructive proof chain DAG, and the 2D SU(N) exact solution as toy-model validation. The theorem statement typechecks.

The closure here must be read precisely: the main theorem and the 3D theorem are conditional-form, and their _unconditional companions discharge against named axioms. The axioms, not the proofs, carry the millennium content. ConstructiveProofChain.lean records this as status := .millennium, and scripts/proof-chain-lint.py is explicitly forbidden from "upgrading" it on a sorry count. Any summary that says PhysProof "has zero sorrys on Yang-Mills" without that qualification is misleading.

II. Wheeler's "It from Bit" — physical reality emerges from information. A verified Brainfuck interpreter, a 102-character BF gap detector, BF→register-machine simulation, and the ItFromBit capstone (zero sorrys, zero axioms) proving: a finite spectrum has a spectral gap ⟺ a Brainfuck program outputs [1]. Cubitt–Perez-Garcia–Wolf undecidability sits on the other side of that boundary; Bell's theorem rules out the hidden-variable misreading (Wheeler's "bit" is a measurement outcome, created by measurement, not read from a pre-existing value).

III. AWARENESS (session 257; paper published April 2026) — a four-condition structural predicate IsAware ε:

- A1 AlphabetizationClosure — the alphabetizer is a term of its own alphabet
- A2 ThermodynamicGrounding — Landauer ≤ Bekenstein (positivity)
- A3 HonestlyClassifies — the classifier produces at least one .genuine verdict
- A4 EmpiricallyAnchored — predictions agree with benchmark within ε
PhysProof itself satisfies this as a subject matter. It entails no phenomenal property and claims no rank on a consciousness scale. Paper V4.0 retired the earlier "strictly weaker than consciousness" phrasing — only non-entailment was ever proved. Paper §4 carries four negative propositions denying any reduction to phenomenal consciousness, sentience, moral patienthood, or intentional agency. Respect that framing in any writing about AWARENESS.

Lean anchors: PhysProof/Foundations/Awareness/Core.lean (zero sorry, zero axiom) and .../Awareness/PhysProof.lean (the physproof_isAware capstone, genuine since s340 when the four A1–A4 instance axioms were retired to theorems; _unconditional companion sorry-free since s258).

## The emerging shape: Triangle families

Three families in Foundations/, each witnessing three existing Validation/ Measurements as a type-level Triangle with a shared through-line, each extended to a Tetrahedron by one operational vertex:

| Family | File | Shared role | Operational vertex |
| --- | --- | --- | --- |
| Info-thermodynamic | InformationThermodynamics/ThermoTriangle.lean | kT ln 2 fixed point across energy/work/time | Moreva 2014 visibility |
| Holographic | Holography/BekensteinBousso.lean | geometric constant 1/4 | GW150914 dynamic formation |
| Pregeometric | Pregeometry/Triangle.lean | minimum discrete quantum ≥ 1 | Barbero-Immirzi parameter |

Plus Holography/AreaTheorem.lean — Hawking 1971 witnessed via GW150914 (62.2² > 36² + 29²). The Triangle pattern is a template, not a coincidence: a new candidate needs a genuinely novel shared structural role, not merely three Measurements that happen to coexist.

## The bridge

Between and around the anchors: Kolmogorov complexity, the Solomonoff prior, constructor theory, the Bekenstein bound, Landauer's principle, reversible computation, the Born rule from algorithmic probability, pregeometry (causal sets + Regge calculus + tensor networks + LCQFT), grand unification (SU(5) → Spin(10)), and Jacobson's derivation of the Einstein equations.

## Companion papers

Fourteen, from The In-Verse Elephant, Compiled (s306) through The Polynomial Haystack, Compiled (s904), under Papers/. Theses, publication URLs, Lean anchors, permanent sorrys and headline findings are indexed in the papers-index skill at .claude/skills/papers-index/SKILL.md. Read that skill before working on, citing, or revising anything under Papers/ — it is loaded on demand rather than every session.

## Where the live numbers actually live

| What | Source of truth |
| --- | --- |
| Build state | .last-build-output / .last-build-output.exit |
| Sorry counts (open / permanent) | .sorry-db, make sorry |
| Honest-count breakdown | .proof-kind-summary.json, make honest |
| Axioms and trust levels | .axiom-stratification.json, make axioms |
| Open proposals | .proposals.json, python3 scripts/proposal-queue.py list --status open |
| Session number | .session-number |
| Current-state block | CLAUDE.md § Current Project State (AUTO-STATE markers, refilled by scripts/update-doc-state.py) |
| Forward view | ROADMAP.md (also AUTO-STATE) |

A count quoted from memory, from an older chat, or from this document is not a current count. Read the file.
