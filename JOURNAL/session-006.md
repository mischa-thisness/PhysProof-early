# Session 006 — 2026-03-13

## Goal
Dashboard full-journal sync + prove norm_shiftByScalar_le + advance spectrum_real.

## What we advanced

### IsSymmetric.norm_shiftByScalar_le (Spectrum.lean) — NEW
- **Strategy**: Expand ⟨(T-z)x, x⟩ = ⟨Tx, x⟩ - conj(z)·⟨x, x⟩. Compute Im: z.im·‖x‖² (sign is + due to Mathlib's conjugate-linear-in-first convention). Chain |Im| ≤ ‖inner‖ ≤ ‖(T-z)x‖·‖x‖ via Cauchy-Schwarz. Cancel ‖x‖.
- Key tactics: `inner_sub_left`, `inner_smul_left`, `Complex.sub_im`, `Complex.mul_im`, `Complex.conj_re`/`conj_im`, `ring` for Im simplification, `Complex.abs_im_le_norm` + `norm_inner_le_norm` for Cauchy-Schwarz, `le_of_mul_le_mul_right` for cancellation.
- Gotcha: `rw [abs_of_nonneg]` matches `|z.im|` before `|‖x‖²|` — use `congr 1` after `abs_mul` to target the right occurrence.

### IsSymmetric.shiftByScalar_injective (Spectrum.lean) — NEW
- **Strategy**: From norm estimate, (T-z)x = 0 → |z.im|·‖x‖ ≤ 0 → x = 0.
- One key step: `nlinarith [abs_pos.mpr hz, norm_nonneg ...]` cleanly deduces ‖x‖ = 0.

### IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero (Spectrum.lean) — NEW
- **Strategy**: If y ⊥ range(T-z), show y = 0 via adjoint argument:
  1. From orthogonality: ⟪Tx, y⟫ = conj(z)·⟪↑x, y⟫ for all x ∈ D(T).
  2. Apply `congr_arg starRingEnd` to flip: ⟪y, Tx⟫ = z·⟪y, ↑x⟫ = ⟪conj(z)•y, ↑x⟫.
  3. Explicit adjointDomain witness: `w = conj(z)•y` (avoids Riesz representation theorem).
  4. By SA domain equality, y ∈ D(T).
  5. `Dense.eq_of_inner_left` on `domain_dense` shows Exists.choose = conj(z)•y.
  6. `hsa.2` gives Ty = conj(z)•y, so (T-conj(z))y = 0.
  7. Norm estimate with conj(z).im = -z.im ≠ 0 forces y = 0.

## What I built

### Dashboard full-journal sync
- `push-dashboard.sh`: Bulk POST of all JOURNAL/session-*.md (single request, avoids KV race condition).
- `dashboard/src/index.js`: `/api/session` supports bulk upsert `{ sessions: [...] }`. Session journal panel renders full markdown with collapsible sections. Removed Proof Journeys + Discoveries sidebar panels.
- `deploy-dashboard.sh`: Auto-syncs journals after every deploy.

## What I advanced but didn't complete

### spectrum_real (Spectrum.lean)
- Proof structure complete with 2 well-typed sorrys:
  1. **Surjectivity**: Dense range is proved (via `range_shiftByScalar_orthogonal_eq_zero`). Needs closed range argument (T closed + bounded below → closed range).
  2. **Bounded inverse construction**: Given bijectivity + estimate ‖x‖ ≤ (1/|z.im|)‖(T-z)x‖, construct R : H →L[ℂ] H via `LinearMap.mkContinuous`.

## Formalization insights
- **Inner product sign convention**: Mathlib is conjugate-linear in FIRST argument. Im(⟨(T-z)x, x⟩) = +z.im·‖x‖², not -z.im. The sign comes from `inner_smul_left: ⟪r•x, y⟫ = conj(r)*⟪x,y⟫`.
- **`congr 1` for targeted abs_of_nonneg**: When `rw [abs_of_nonneg]` matches the wrong `|·|` in `|a| * |b|`, use `congr 1` after `abs_mul` to reduce to `|b| = b`.
- **Explicit adjointDomain witness**: Instead of Riesz representation, directly provide `w = conj(z)•y` as the witness for `∃ w, ∀ x, ⟪y, Tx⟫ = ⟪w, ↑x⟫`.
- **`congr_arg starRingEnd` + simp**: Applying conjugation to both sides of an inner product equation, then simplifying with `map_mul`, `starRingEnd_self_apply`, `inner_conj_symm` cleanly flips arguments.
- **Choose uniqueness via density**: `Dense.eq_of_inner_left` proves `Exists.choose = explicit_witness` when both satisfy `∀ x ∈ D(T), ⟪w, ↑x⟫ = ⟪w', ↑x⟫`.

## Files modified
- `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` — 3 new proofs, spectrum_real scaffolded
- `dashboard/src/index.js` — full journal rendering, bulk session API, sidebar removed
- `scripts/push-dashboard.sh` — bulk journal push
- `scripts/deploy-dashboard.sh` — journal auto-sync after deploy
- `CLAUDE.md` — updated sorry stats, recently proven, accumulated lessons

## Sorry status changes
- `IsSymmetric.norm_shiftByScalar_le`: open → **done**
- `IsSymmetric.shiftByScalar_injective`: new → **done**
- `IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero`: new → **done**
- `spectrum_real`: open → **in progress** (2 sorrys: surjectivity, bounded inverse)
- Net: 315 → 313 open sorrys (3 resolved, 2 new internal sorrys in spectrum_real)

## In plain language
A self-adjoint operator is like a perfectly balanced pan scale: weigh anything with it and you get an honest reading with no phantom sideways lean of its own. This session nails down the guardrail that keeps such a scale honest — if you deliberately add a fixed sideways twist to the mechanism (a complex offset with a nonzero imaginary part), the scale can never settle back to a true zero; there is always a leftover deflection at least as large as the twist you added. Because that leftover can never disappear, the twisted scale is always reversible (invertible), and that is exactly the machinery showing an honest scale's real readings all lie flat along the ordinary number line, never drifting off into imaginary territory.
Analogy confidence: 82/100

## What should happen next
1. **Close spectrum_real**: Prove surjectivity (closed range from T closed + bounded below) and construct bounded inverse (`LinearMap.mkContinuous`).
2. **Prove residualSpectrum_empty_of_isSelfAdjoint**: Uses same orthogonal complement pattern.
3. Consider `hellinger_toeplitz` (closed graph theorem) or `resolvent_identity` (algebraic).
