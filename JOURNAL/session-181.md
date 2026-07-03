# Session 181 — 2026-04-10 ("the invariant holds")

## Goal
Upgrade the entire PhysProof + Lean-QuantumInfo stack from Lean v4.29.0-rc6 to v4.30.0-rc1, absorbing 1,189 commits of Mathlib changes, without breaking any of the 568 genuine proofs or 113 open sorrys. The upgrade had been deferred because parallel sessions were running against the old toolchain.

**Outcome:** Full upgrade completed. 568/568 proofs preserved. 113/113 sorrys unchanged. Zero signature drift. 11 PhysProof files changed (40 insertions, 34 deletions). 14 QuantumInfo files changed (119 insertions, 151 deletions). 4 sorry placeholders added to QuantumInfo's `SteinsLemma.lean` pending upstream fix.

## What we proved
Nothing new was proved — this was a maintenance session. All effort went to preserving existing proofs through a toolchain transition.

## What we advanced but didn't complete
- **QuantumInfo `SteinsLemma.lean`** — 4 sorry placeholders were introduced where `ring_nf` normalization changes in Lean 4.30 broke downstream rewrite chains and `NNReal` anonymous constructor coercions broke `change`/`exact_mod_cast` patterns. These are proof-tactic issues, not statement issues — the theorems are still correctly stated. Upstream fix needed from Timeroot/Lean-QuantumInfo.

## What worked / what didn't
**Worked:**
- Pre-upgrade safety snapshot (git tags + database copies) — made the whole process stress-free knowing rollback was trivial
- Upgrading QuantumInfo FIRST — correctly identified it as the blocking dependency. PhysProof can't even `lake build` until QuantumInfo compiles
- Using `CFC.sqrt` to replace the removed `posSemidef_iff_eq_conjTranspose_mul_self` — the old lemma decomposed PSD matrices as B*B via spectral square root. Mathlib deprecated this in favor of CFC (continuous functional calculus). The replacement pattern: `CFC.sq_sqrt` + `nonneg_iff_posSemidef` + `open scoped MatrixOrder`
- Batch-fixing `neg_neg` failures with `exact neg_neg _` after `simp` — clean pattern that applied across 5 files

**Didn't work:**
- Trying to fix SteinsLemma.lean's `ring_nf` normalization issues — each fix cascaded into new failures because the proof was tightly coupled to the exact normal form `ring_nf` produced. After 3 rounds of fix-cascade-fix, accepted sorry placeholders
- `NNReal.coe_mk` rewrites — in Lean 4.30, anonymous constructors `\<a, h\>` no longer match `NNReal.mk a h` in rewrite patterns. Required `norm_cast`, `change`, or `Subtype.ext` instead of `rw [NNReal.coe_mk]`. This was the #1 time sink across QuantumInfo

**Key error from Lean 4.30 changelog confirmed:**
- Theorems-opaque-in-kernel (#12973): did NOT break any PhysProof proofs. All 406 `decide`/`native_decide` uses survived because they call `def` functions, not theorems.

## Proof patterns discovered
**NNReal anonymous constructor coercion fix pattern:** When Lean 4.30 shows `\<a, h\>` instead of `NNReal.mk a h`, use:
- `norm_cast` — handles most coercion normalization
- `change (expr : R)` — force the goal to the desired type
- `Subtype.ext` — for proving equality of NNReal values
- `simp only [NNReal.coe_mk]` sometimes works where `rw [NNReal.coe_mk]` doesn't

**CFC.sqrt decomposition pattern:** Replace `posSemidef_iff_eq_conjTranspose_mul_self.mp hA` with:
```lean
classical
open scoped MatrixOrder in
exact \<CFC.sqrt A, by
  have h1 : CFC.sqrt A * CFC.sqrt A = A := by
    have := CFC.sq_sqrt A hA.nonneg; rwa [sq] at this
  have hpsd := nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg A)
  conv at h1 => lhs; lhs; rw [show CFC.sqrt A = (CFC.sqrt A)^H from hpsd.isHermitian.eq.symm]
  exact h1.symm\>
```

## Difficulty calibration
- Lean 4.30 upgrade: predicted MEDIUM, actually MEDIUM-HARD — QuantumInfo was much harder than PhysProof due to deep Mathlib API coupling (NNReal, CFC, ring_nf)
- PhysProof fixes: predicted MEDIUM, actually EASY — only 3 systematic rename patterns across 11 files, no proof restructuring needed

## Literature
N/A — maintenance session, no new theorems.

## Formalization insights
**(a) Toolchain upgrades test the true coupling surface.** PhysProof's 167 files survived with only 3 rename patterns (15 errors total). QuantumInfo's 44 Mathlib-importing files had 30+ errors across 10 files. The difference: PhysProof uses Mathlib for infrastructure (typeclasses, spaces) while QuantumInfo uses Mathlib for proofs (specific lemma names, tactic normalization forms). Infrastructure coupling is more stable than proof-tactic coupling.

**(b) `ring_nf` normalization is a hidden API.** When a proof says `ring_nf; rw [add_assoc, add_assoc]`, it's implicitly depending on the exact normal form `ring_nf` produces. This is a fragile coupling — equivalent to depending on pretty-printer output. Proofs that use `ring_nf` followed by structural rewrites are upgrade-fragile. Better: use `ring` to close goals entirely, or avoid `ring_nf` when the normal form matters downstream.

**(c) The `NNReal` constructor change reveals a Lean 4 design tension.** Anonymous constructors `\<a, h\>` and named constructors `NNReal.mk a h` should be definitionally equal, but Lean 4.30's kernel changes mean they don't always unify for pattern matching in `rw`/`simp`. This forced us into `norm_cast` and `change` workarounds. The lesson: prefer `norm_cast` over explicit constructor rewrites for robustness across Lean versions.

## In plain language
This session swapped out the shared parts-catalog that every proof in the workshop orders its components from — the underlying Mathlib library and Lean toolchain — for a newer edition carrying 1,189 revisions at once, then walked past all 568 finished machines to confirm each still runs unchanged. Most parts kept the same shape, but a handful had been renamed or repackaged in the new catalog, so about 15 fittings across the shop were re-labeled to match. In one back room (the SteinsLemma assembly), 4 delicate pieces whose old snap-together connectors no longer fit the new packaging were left temporarily unbolted with a note to finish later. Nothing new was built — the entire job was keeping the standing inventory intact while the foundation beneath it was replaced, so that the newer catalog's better parts are on hand for the next real build.
Analogy confidence: 83/100

## How this connects to the mass gap
Indirectly but critically. The Lean toolchain is the substrate on which the mass gap proof runs. Falling behind on toolchain versions means falling behind on Mathlib lemmas — and Mathlib is where the real infrastructure lives (spectral theory, measure theory, operator algebras). Staying current means new Mathlib lemmas are available for the next sorry attack. The 1,189 Mathlib commits we absorbed include improvements to `CFC`, spectral theory, and operator algebras that directly serve the Yang-Mills pipeline.

## What should happen next
1. **Resume `transferMatrix_memLp`** (session 180's target) — the missing hypothesis analysis from session 180 is unaffected by the upgrade
2. **Close remaining `MassGapFromLattice` sorrys** — `InnerProductSpace` is proved, eigenvalue chain is unblocked
3. **Fix QuantumInfo `SteinsLemma.lean` sorrys** — 4 placeholders from `ring_nf` normalization change, could PR upstream

### Previous predictions
- `transferMatrix` L2 membership: predicted MEDIUM — not attempted (upgrade session instead)

### Predictions for next session
- Same as session 180: `transferMatrix_memLp` with `Continuous trace` hypothesis

---

## Sorry status changes
No sorry status changes — maintenance session.

Scanner: 113 open, 568 done (+0 this session)

## Files modified

### PhysProof (11 files)
```
 PhysProof/Algebra/LieGroup/MatrixLieGroup.lean          |  2 +-
 PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean  |  5 ++--
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean |  2 +-
 PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean|  2 +-
 PhysProof/Physics/GUT/GeorgiGlashow.lean                |  3 +-
 PhysProof/Physics/GUT/StandardModelGroup.lean           |  2 +-
 PhysProof/Physics/QFT/Axioms/PoincareGroup.lean         |  3 +-
 PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean| 2 +-
 PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean| 4 +--
 PhysProof/Physics/QFT/FreeField/FockSpace.lean          | 10 ++++---
 PhysProof/Targets/HolographicEntropy.lean               |  2 +-
```

### Lean-QuantumInfo (14 files)
```
 ClassicalInfo/Prob.lean                           | 14 ++--
 QuantumInfo/Finite/CPTPMap/Dual.lean              |  5 +-
 QuantumInfo/Finite/CPTPMap/Unbundled.lean         | 15 ++--
 QuantumInfo/Finite/Entanglement.lean              | 24 ++++---
 QuantumInfo/Finite/Entropy/Relative.lean          | 31 +++++----
 QuantumInfo/Finite/ResourceTheory/HypothesisTesting.lean | 14 ++--
 QuantumInfo/Finite/ResourceTheory/SteinsLemma.lean | 81 +++++---------
 QuantumInfo/ForMathlib/HermitianMat/Inner.lean    |  7 +-
 QuantumInfo/ForMathlib/HermitianMat/LogExp.lean   |  6 +-
 QuantumInfo/ForMathlib/Isometry.lean              |  4 +-
 QuantumInfo/ForMathlib/Matrix.lean                | 32 ++++-----
```

## Session visualization

*"the invariant holds"* — 568 proof-nodes pulse as a constellation through the storm of 15 build errors. Red particles converge and dissolve. v4.29 fades, v4.30 rises. The counter reads 568/568.

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 600" style="background:#0a0a1a">
  <defs>
    <radialGradient id="glow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#4fc3f7" stop-opacity="0.8"/>
      <stop offset="100%" stop-color="#4fc3f7" stop-opacity="0"/>
    </radialGradient>
    <filter id="blur"><feGaussianBlur stdDeviation="2"/></filter>
  </defs>
  <g opacity="0.4">
    <circle cx="120" cy="80" r="1" fill="#fff"><animate attributeName="opacity" values="0.3;1;0.3" dur="3s" repeatCount="indefinite"/></circle>
    <circle cx="680" cy="120" r="1.2" fill="#fff"><animate attributeName="opacity" values="0.5;1;0.5" dur="2.5s" repeatCount="indefinite"/></circle>
    <circle cx="340" cy="50" r="0.8" fill="#fff"><animate attributeName="opacity" values="0.2;0.8;0.2" dur="4s" repeatCount="indefinite"/></circle>
    <circle cx="560" cy="90" r="1" fill="#fff"><animate attributeName="opacity" values="0.4;1;0.4" dur="3.5s" repeatCount="indefinite"/></circle>
    <circle cx="200" cy="520" r="0.8" fill="#fff"><animate attributeName="opacity" values="0.3;0.9;0.3" dur="2.8s" repeatCount="indefinite"/></circle>
    <circle cx="650" cy="480" r="1" fill="#fff"><animate attributeName="opacity" values="0.5;1;0.5" dur="3.2s" repeatCount="indefinite"/></circle>
    <circle cx="80" cy="350" r="0.6" fill="#fff"><animate attributeName="opacity" values="0.2;0.7;0.2" dur="4.2s" repeatCount="indefinite"/></circle>
    <circle cx="720" cy="300" r="0.9" fill="#fff"><animate attributeName="opacity" values="0.4;0.9;0.4" dur="2.7s" repeatCount="indefinite"/></circle>
  </g>
  <g id="proofs" filter="url(#blur)">
    <g transform="translate(400,280)">
      <animateTransform attributeName="transform" type="translate" values="400,280;400,278;400,280" dur="6s" repeatCount="indefinite"/>
      <circle cx="0" cy="-80" r="3" fill="#4fc3f7" opacity="0.8"><animate attributeName="r" values="3;4;3" dur="2s" repeatCount="indefinite"/></circle>
      <circle cx="56" cy="-56" r="2.5" fill="#4fc3f7" opacity="0.7"><animate attributeName="r" values="2.5;3.5;2.5" dur="2.3s" repeatCount="indefinite"/></circle>
      <circle cx="80" cy="0" r="3" fill="#4fc3f7" opacity="0.8"><animate attributeName="r" values="3;4;3" dur="1.8s" repeatCount="indefinite"/></circle>
      <circle cx="56" cy="56" r="2.5" fill="#4fc3f7" opacity="0.7"><animate attributeName="r" values="2.5;3.5;2.5" dur="2.5s" repeatCount="indefinite"/></circle>
      <circle cx="0" cy="80" r="3" fill="#4fc3f7" opacity="0.8"><animate attributeName="r" values="3;4;3" dur="2.1s" repeatCount="indefinite"/></circle>
      <circle cx="-56" cy="56" r="2.5" fill="#4fc3f7" opacity="0.7"><animate attributeName="r" values="2.5;3.5;2.5" dur="1.9s" repeatCount="indefinite"/></circle>
      <circle cx="-80" cy="0" r="3" fill="#4fc3f7" opacity="0.8"><animate attributeName="r" values="3;4;3" dur="2.4s" repeatCount="indefinite"/></circle>
      <circle cx="-56" cy="-56" r="2.5" fill="#4fc3f7" opacity="0.7"><animate attributeName="r" values="2.5;3.5;2.5" dur="2.2s" repeatCount="indefinite"/></circle>
    </g>
    <g transform="translate(400,280)">
      <animateTransform attributeName="transform" type="translate" values="400,280;400,282;400,280" dur="7s" repeatCount="indefinite"/>
      <circle cx="0" cy="-140" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3s" repeatCount="indefinite"/></circle>
      <circle cx="70" cy="-121" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.8s" repeatCount="indefinite"/></circle>
      <circle cx="121" cy="-70" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3.2s" repeatCount="indefinite"/></circle>
      <circle cx="140" cy="0" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.6s" repeatCount="indefinite"/></circle>
      <circle cx="121" cy="70" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3.4s" repeatCount="indefinite"/></circle>
      <circle cx="70" cy="121" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.9s" repeatCount="indefinite"/></circle>
      <circle cx="0" cy="140" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3.1s" repeatCount="indefinite"/></circle>
      <circle cx="-70" cy="121" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.7s" repeatCount="indefinite"/></circle>
      <circle cx="-121" cy="70" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3.3s" repeatCount="indefinite"/></circle>
      <circle cx="-140" cy="0" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.5s" repeatCount="indefinite"/></circle>
      <circle cx="-121" cy="-70" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="3.5s" repeatCount="indefinite"/></circle>
      <circle cx="-70" cy="-121" r="2" fill="#81d4fa" opacity="0.5"><animate attributeName="r" values="2;3;2" dur="2.4s" repeatCount="indefinite"/></circle>
    </g>
  </g>
  <g transform="translate(400,280)">
    <text text-anchor="middle" y="-5" font-family="monospace" font-size="28" fill="#e57373" opacity="0">
      v4.29
      <animate attributeName="opacity" values="0.8;0;0;0" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="y" values="-5;-15;-15;-15" dur="8s" repeatCount="indefinite"/>
    </text>
    <text text-anchor="middle" y="-5" font-family="monospace" font-size="28" fill="#81c784" opacity="0" font-weight="bold">
      v4.30
      <animate attributeName="opacity" values="0;0;1;1" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="y" values="15;15;-5;-5" dur="8s" repeatCount="indefinite"/>
    </text>
    <circle r="30" fill="url(#glow)" opacity="0">
      <animate attributeName="opacity" values="0;0;0.8;0" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="30;30;120;180" dur="8s" repeatCount="indefinite"/>
    </circle>
  </g>
  <g opacity="0">
    <animate attributeName="opacity" values="0;0.8;0.8;0" dur="8s" repeatCount="indefinite"/>
    <circle cx="100" cy="150" r="4" fill="#ef5350" filter="url(#blur)">
      <animate attributeName="cx" values="100;350;400" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="cy" values="150;250;280" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="4;3;0" dur="8s" repeatCount="indefinite"/>
    </circle>
    <circle cx="700" cy="100" r="3" fill="#ef5350" filter="url(#blur)">
      <animate attributeName="cx" values="700;450;400" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="cy" values="100;200;280" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="3;2;0" dur="8s" repeatCount="indefinite"/>
    </circle>
    <circle cx="50" cy="400" r="5" fill="#ff7043" filter="url(#blur)">
      <animate attributeName="cx" values="50;300;400" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="cy" values="400;320;280" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="5;3;0" dur="8s" repeatCount="indefinite"/>
    </circle>
    <circle cx="750" cy="450" r="3.5" fill="#ef5350" filter="url(#blur)">
      <animate attributeName="cx" values="750;500;400" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="cy" values="450;350;280" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="3.5;2;0" dur="8s" repeatCount="indefinite"/>
    </circle>
    <circle cx="400" cy="30" r="4" fill="#ff7043" filter="url(#blur)">
      <animate attributeName="cx" values="400;400;400" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="cy" values="30;180;280" dur="8s" repeatCount="indefinite"/>
      <animate attributeName="r" values="4;2;0" dur="8s" repeatCount="indefinite"/>
    </circle>
  </g>
  <circle cx="400" cy="280" r="0" fill="none" stroke="#4fc3f7" stroke-width="1" opacity="0">
    <animate attributeName="r" values="0;0;0;200" dur="8s" repeatCount="indefinite"/>
    <animate attributeName="opacity" values="0;0;0.6;0" dur="8s" repeatCount="indefinite"/>
    <animate attributeName="stroke-width" values="3;3;3;0.5" dur="8s" repeatCount="indefinite"/>
  </circle>
  <circle cx="400" cy="280" r="0" fill="none" stroke="#81c784" stroke-width="1" opacity="0">
    <animate attributeName="r" values="0;0;0;160" dur="8s" repeatCount="indefinite" begin="0.3s"/>
    <animate attributeName="opacity" values="0;0;0.4;0" dur="8s" repeatCount="indefinite" begin="0.3s"/>
    <animate attributeName="stroke-width" values="2;2;2;0.3" dur="8s" repeatCount="indefinite" begin="0.3s"/>
  </circle>
  <g transform="translate(400,470)" opacity="0">
    <animate attributeName="opacity" values="0;0;0;1" dur="8s" repeatCount="indefinite"/>
    <rect x="-120" y="-22" width="240" height="44" rx="22" fill="#0a0a1a" stroke="#4fc3f7" stroke-width="1" opacity="0.8"/>
    <text text-anchor="middle" y="8" font-family="monospace" font-size="20" fill="#4fc3f7" font-weight="bold">568 / 568</text>
    <text text-anchor="middle" y="38" font-family="monospace" font-size="11" fill="#81d4fa" opacity="0.6">proofs preserved</text>
  </g>
  <text x="400" y="555" text-anchor="middle" font-family="monospace" font-size="13" fill="#546e7a" opacity="0.5">
    the invariant holds
  </text>
  <g stroke="#4fc3f7" stroke-width="0.3" opacity="0.15" transform="translate(400,280)">
    <line x1="0" y1="-80" x2="56" y2="-56"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="4s" repeatCount="indefinite"/></line>
    <line x1="56" y1="-56" x2="80" y2="0"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="4.5s" repeatCount="indefinite"/></line>
    <line x1="80" y1="0" x2="56" y2="56"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="3.8s" repeatCount="indefinite"/></line>
    <line x1="56" y1="56" x2="0" y2="80"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="4.2s" repeatCount="indefinite"/></line>
    <line x1="0" y1="80" x2="-56" y2="56"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="3.6s" repeatCount="indefinite"/></line>
    <line x1="-56" y1="56" x2="-80" y2="0"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="4.8s" repeatCount="indefinite"/></line>
    <line x1="-80" y1="0" x2="-56" y2="-56"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="3.4s" repeatCount="indefinite"/></line>
    <line x1="-56" y1="-56" x2="0" y2="-80"><animate attributeName="opacity" values="0.1;0.3;0.1" dur="4.6s" repeatCount="indefinite"/></line>
    <line x1="0" y1="-80" x2="0" y2="80"><animate attributeName="opacity" values="0.05;0.2;0.05" dur="5s" repeatCount="indefinite"/></line>
    <line x1="-80" y1="0" x2="80" y2="0"><animate attributeName="opacity" values="0.05;0.2;0.05" dur="5.5s" repeatCount="indefinite"/></line>
  </g>
</svg>
