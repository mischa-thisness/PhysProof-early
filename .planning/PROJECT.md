# PhysProof Proof Integrity Audit

## What This Is

A comprehensive, every-file audit of the PhysProof Lean4 codebase to find and fix all forms of proof dishonesty: vacuous theorems, sorry'd definitions that poison downstream results, placeholder axioms masquerading as real content, and silent axiom chains where "proved" theorems secretly depend on unproved assumptions. The goal is to bring every `.lean` file up to a strict standard where nothing pretends to be proved when it isn't.

## Core Value

Every theorem in PhysProof must either prove something non-trivial or be honestly marked `sorry` with accurate documentation. No pretending.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

(None yet — ship to validate)

### Active

<!-- Current scope. Building toward these. -->

- [ ] Complete audit of all 35+ `.lean` files for four categories of dishonesty
- [ ] Severity-ranked issue list (CRITICAL / HIGH / MEDIUM / LOW) for every finding
- [ ] `#print axioms` sweep on every key theorem to trace sorry dependency chains
- [ ] Fix all CRITICAL issues (actively misleading proofs, sorry'd types/instances)
- [ ] Fix all HIGH issues (vacuous theorems like `exists_unique x, True`)
- [ ] Strengthen all MEDIUM issues (placeholder axioms: W6=True, weak W3, meaningless hasClassicalLimit)
- [ ] Automated linting/checks to prevent new vacuous proofs from being introduced
- [ ] Phased fix roadmap turning audit findings into actionable work

### Out of Scope

- Writing new proofs for genuinely open mathematical problems — honestly sorry'd statements for open problems are acceptable
- Adding new physics modules or extending the library's scope
- Performance optimization or build speed improvements
- Dashboard or tooling improvements unrelated to proof integrity

## Context

PhysProof is a 51-session, 35+ file Lean4 library formalizing physics toward the Yang-Mills mass gap problem. It has 119 open sorrys and 162 resolved. A session 049 audit already identified several critical issues:

1. `spectral_theorem` has vacuous uniqueness: `exists_unique E, True`
2. `stones_theorem` similarly vacuous: `exists Phi, True`
3. `sl2c_to_lorentz` sorry poisons PoincareCover group law
4. `YMConfigSpace` is a sorry'd TYPE with sorry'd MeasurableSpace instance
5. `hasClassicalLimit` is too weak to connect to actual YM equations
6. W6 covariance is a `True` placeholder
7. W3 spectral condition only checks P_0 >= 0, not full forward light cone

These known issues are the tip of the iceberg. This project audits *every* file systematically.

## Constraints

- **Tech stack**: Lean4 + Mathlib v4.29.0-rc6 — all fixes must typecheck
- **Existing sorry budget**: 119 open sorrys are legitimate placeholders for hard math; the audit distinguishes these from dishonest sorrys
- **Build integrity**: `lake build` must succeed after every batch of fixes

## Key Decisions

<!-- Decisions that constrain future work. Add throughout project lifecycle. -->

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Audit every file, not just critical path | Comprehensive integrity matters more than speed | -- Pending |
| Strict standard: non-trivial or honest sorry | Physics-honest alone allows too much wiggle room | -- Pending |
| Automated checks as deliverable | Prevent regression — one-time audits decay | -- Pending |

---
*Last updated: 2026-03-17 after initialization*
