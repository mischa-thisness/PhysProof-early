# Phase 2: Structural Fixes - Context

**Gathered:** 2026-03-17
**Status:** Ready for planning

<domain>
## Phase Boundary

Fix all CRITICAL and HIGH findings from the Phase 1 audit. Replace vacuous statements with real mathematical content (sorry'd proofs are fine). This phase is about honesty of type signatures, not proof completion. Every fix must keep `lake build` green.

Scope: 9 CRITICAL + 12 HIGH findings across 12 files. Does NOT include MEDIUM/WEAK/LOW findings or Phase 3 physics axiom strengthening (W6, W3, hasClassicalLimit are Phase 3).

</domain>

<decisions>
## Implementation Decisions

### Fix Strategy
- **Strengthen + sorry proof**: Replace every vacuous statement with a real mathematical statement. Proof body stays as `sorry`. The type signature must capture genuine mathematical content.
- **True structure fields**: Replace with the actual physics condition (e.g., W6 → real Poincaré covariance formula), even if it requires new infrastructure types. Proof as `sorry`.
- **sorry'd Prop definitions**: Define the real Prop mathematically (e.g., ThermodynamicGap, FiniteVolumeGap as proper math definitions). Prove lemmas about them with `sorry`.
- **Poisoned morphisms (sl2c_to_lorentz)**: Keep type signature (`SL2C →* RestrictedLorentzGroup`), keep sorry proof, but restructure so group law proofs use abstract `MonoidHom` properties only — isolate the poison.
- **No proof attempts**: This phase is about honesty, not proof completion. Don't try to prove anything — just strengthen types. All proof bodies stay as `sorry`.

### Batch Ordering
- **By import DAG depth**: Fix leaf modules first (CompactSimple, Curvature, GaugeTransformation), then mid-level (PoincareGroup, EpsteinGlaser, TransferMatrix), then targets last (YangMillsMassGap, MassGapFromOS, MassGapFromLattice, SpectralGapHierarchy, SpectralGapUndecidability)
- **Sequential only**: One file at a time, no parallel fixes — minimize merge risk and build failures
- **`lake build` between batches**: Automated build check after each batch of fixes. Stop if build fails.
- **`make audit` after each batch**: Re-run audit scanner to update `.audit-db` and track integrity improvement in real time

### Proof Ambition
- **No proof attempts**: Just strengthen type signatures. Every sorry stays as sorry.
- **Research each statement**: For each strengthened statement, verify against standard physics references (Reed & Simon, Streater & Wightman, Kobayashi-Nomizu) that the type signature captures the correct mathematical content
- This phase is about honesty — proving things is future work

### Audit Tag Updates
- **Replace @audit tag with sorry template**: When a finding is fixed (vacuous → real statement + sorry), remove the `@audit` tag and replace with the full sorry documentation template from CLAUDE.md (STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES, EFFORT)
- **Update @dashboard block**: Recalculate integrity score, remove/update finding counts
- **Run `make audit` after each batch**: Keep `.audit-db` and dashboard in sync with actual state

### Claude's Discretion
- Exact import DAG depth ordering within each level
- How to restructure PoincareCover group law to isolate sl2c_to_lorentz dependency
- Whether infrastructure types need new files or can be added inline
- How to handle downstream consumer updates when a type signature changes

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Audit Findings (Phase 1 Output)
- `.audit-db` — JSON database with all 39 findings, severity, type, fix hints, file locations
- `.planning/phases/01-full-codebase-audit/01-03-SUMMARY.md` — Contagion analysis results
- `.planning/codebase/CONCERNS.md` — Pre-identified issues with fix approaches

### Physics References for Type Signatures
- `CLAUDE.md` §Phase 1B — Adjoint/self-adjointness definitions and subtle distinctions
- `CLAUDE.md` §Phase 2B — Connection/curvature definitions
- `CLAUDE.md` §Phase 2.5 — Poincaré group semidirect product structure
- `CLAUDE.md` §Phase 3 — Wightman axioms (W1-W7) proper formulations
- `CLAUDE.md` §Known Gotchas — Physics-specific pitfalls (operator domains, conventions)

### Sorry Documentation Template
- `CLAUDE.md` §Sorry Documentation — Required template: STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES, EFFORT

### Build Infrastructure
- `scripts/audit-scan.sh` — Audit tag parser, must be re-run after each batch
- `Makefile` — `make audit` target for .audit-db regeneration

</canonical_refs>

<code_context>
## Existing Code Insights

### CRITICAL Findings to Fix (9)
- `PoincareGroup.lean:332` — sl2c_to_lorentz poisoned morphism (contagion: 10)
- `PoincareGroup.lean:347` — sorry'd Group instance depending on sl2c_to_lorentz
- `WightmanAxioms.lean:249` — W6 covariance is True (contagion: 10)
- `EpsteinGlaser.lean:169` — epstein_glaser_renormalization returns True
- `MassGapFromOS.lean:172,179,190` — 3 "proved-trivial" theorems (ym_euclidean_covariance, ym_reflection_positive, ym_cluster_decomposition)
- `SpectralGapUndecidability.lean:150,250` — 2 sorry'd Prop definitions (ThermodynamicGap, FiniteVolumeGap)

### HIGH Findings to Fix (12)
- `CompactSimple.lean:103,110,117,730` — 3 proved-trivial + 1 vacuous-existential
- `StonesTheorem.lean:431` — vacuous existential in bijection wrapper
- `Curvature.lean:345` — proved-trivial structure equation theorem
- `GaugeTransformation.lean:346` — proved-trivial Gribov ambiguity
- `TransferMatrix.lean:136` — proved-trivial positivity
- `MassGapFromLattice.lean:139,284` — 2 proved-trivial (continuum limit, transfer matrix)
- `SpectralGapHierarchy.lean:116` — vacuous existential
- `YangMillsMassGap.lean:204` — vacuous conjunction in lattice mass gap

### Import DAG (Fix Order)
Leaf level: CompactSimple, Curvature, GaugeTransformation, TransferMatrix
Mid level: PoincareGroup, EpsteinGlaser, StonesTheorem
Target level: WightmanAxioms, MassGapFromOS, MassGapFromLattice, SpectralGapHierarchy, SpectralGapUndecidability, YangMillsMassGap

</code_context>

<specifics>
## Specific Ideas

- Every strengthened type signature must be verified against standard physics references — not just "looks right" but "matches Reed & Simon definition"
- sl2c_to_lorentz fix is the highest-impact single change (contagion 10) — restructure PoincareCover to use abstract MonoidHom properties
- MassGapFromOS "proved-trivial" findings are the sneakiest — they show as "done" in sorry-db but encode zero content
- After Phase 2, integrity average should jump from 84% to 95%+

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-structural-fixes*
*Context gathered: 2026-03-17*
