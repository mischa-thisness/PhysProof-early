---
name: project_wheeler_subtree
description: "s587 — PhysProof/Wheeler/ subtree formalizes Wheeler's 48 \"universe as a computer\" metaphors (honest-count split); the 48-list is GUNKEL-attributed not Wheeler; HTML essay + Mathlib lemma-location gotchas"
metadata: 
  node_type: memory
  type: project
  originSessionId: 9c8bf478-490b-43ed-850f-58621db30e41
---

**s587** — Built `PhysProof/Wheeler/` (8 sorry-free files) + a standalone HTML essay
`Wheeler-UniverseAsComputer.html`, formalizing John Wheeler's c.1980 list of 48
"universe as a computer" metaphors. Honest-count split across the 48 (**updated s589**:
metaphor 5 promoted structuralOnly→hasKernel via `NetworkMachine.asyncStep_comm`):
**17 hasKernel (genuine new theorems, all `assert_pure_kernel` except the ML one) · 9
reuseCited · 11 structuralOnly · 11 philosophical**. The count lives in 3 synced
surfaces: `Catalogue.lean` (source of truth, lines ~9/37/42/122), `Wheeler-UniverseAsComputer.html`
(tally ¶, publish-pending), `dashboard/src/assets/wheeler-essay.js` (escaped copy).
Capstone omnibus `classifyMetaphor_uses_all_buckets`
proves the classification is surjective onto the 4 honesty buckets. Files: Basic,
Architecture, InformationReduction, Discreteness, Reversibility, Thermodynamics,
Simulation, Catalogue. Wired into `PhysProof.lean` after SheafOfSorries; additive,
YM critical path untouched.

**PROVENANCE BOMBSHELL (load-bearing, non-obvious):** the famous "Wheeler 48-list" is
**NOT a Wheeler publication**. It is an unpublished ~7-page typed note *Universe as a
computer* (c.1980) in the Wheeler Papers (Mss.B.W564) at the American Philosophical
Society (diglib id `text:295874`), **catalogued with creator = Patrick M. Gunkel** (an
"ideonomy" futurist; the long-list format is his signature). Popular "Wheeler's list"
framing traces only to a 2024 Quantum Pontiff blog transcription. The correct citable
Wheeler primary is his 1982 *The Computer and the Universe* (Int. J. Theor. Phys.
21:557–572, doi:10.1007/BF02650185). All 28 essay citations verified → `.wheeler-research.json`.

**Reuse-vacuity lesson:** the existing `CA_deterministic` (CellularAutomata.lean) is the
vacuous tautology `evolve c n = evolve c n` (`@[nolint synTaut]`, flagged s581). Do NOT
cite it as "determinism." We proved `ca_evolve_globalRule_comm` (one step = one global-rule
application) instead. A citation is a claim — run the vacuity check on reuse targets too.
See [[project_statement_bugs]] and [[project_vacuous_existential_sorry_trap]].

**Mathlib lemma-location gotchas (this pin, v4.30.0-rc1):** `finFunctionFinEquiv` →
`Mathlib.Algebra.BigOperators.Fin`; `Finite.exists_ne_map_eq_of_infinite` /
`Finite.injective_iff_surjective` → `Mathlib.Data.Fintype.Pigeonhole` (NOT `Data.Finite.Basic`,
which doesn't exist); `exists_rat_near` + the `Archimedean ℝ` instance → `Mathlib.Data.Real.Archimedean`;
division-to-inequality is `div_le_iff₀ (hc:0<c) : b/c ≤ a ↔ b ≤ a*c` (NOT `div_le_iff`).
`assert_pure_kernel`/`assert_no_sorry`/`assert_not_axiom` from `PhysProof/Util/`.

**Why:** the project's value is *empirically-certified formal physics*; applying the
honest-count discipline to a wide, mostly-philosophical metaphor list (and refusing to
fabricate a citation for an apocryphal list) is exactly that discipline, on a new subject.

**How to apply:** the HTML essay deploys via the `the-field-that-wants-me` precedent —
`scripts/bundle-wheeler-essay.js` → `dashboard/src/assets/wheeler-essay.js` → inline
`/wheeler-universe` route in `dashboard/src/index.js` (no allowlist needed for top-level
HTML routes) → link from the existing `wheeler-essay-modal` in shell.js. `wrangler
deploy --dry-run` bundles clean. Re-run the bundle script after editing the root HTML.
See [[feedback_auto_deploy_on_smoke]] and [[project_dashboard_route_allowlist]].

## Former index line (preserved verbatim at the s646 trim)

- [project_wheeler_subtree.md](project_wheeler_subtree.md) — **s587/s589** — PhysProof/Wheeler/ (8 sorry-free files) + HTML essay formalize Wheeler's 48 "universe as a computer" metaphors (s589: **17 hasKernel**/9 reuse/**11 structural**/11 philosophical — metaphor 5 promoted via NetworkMachine.asyncStep_comm; count synced across Catalogue.lean + essay HTML + wheeler-essay.js); the 48-list is GUNKEL-attributed not Wheeler (real anchor = Wheeler 1982); CA_deterministic reuse-vacuity trap; Mathlib lemma-location gotchas
