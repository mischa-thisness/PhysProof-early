# Phase 2: Bell Test Showcase - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-27
**Phase:** 02-bell-test-showcase
**Areas discussed:** Experiment selection, Proof structure, Narrative docstrings, Claude's discretion

---

## Experiment Selection

| Option | Description | Selected |
|--------|-------------|----------|
| Hensen 2015 (Delft) | S=2.42±0.20, first loophole-free | ✓ |
| Aspect 1982 | S=2.70±0.015, first convincing CHSH violation | ✓ |
| Giustina 2015 (Vienna) | S=2.36±0.10, loophole-free photonic | ✓ |
| Shalm 2015 (NIST) | S=2.37±0.09, loophole-free photonic | ✓ |

**User's choice:** All four
**Notes:** All four original experiments from the roadmap.

---

## Proof Structure

| Option | Description | Selected |
|--------|-------------|----------|
| Reusable lemma | One generic lemma, each experiment is a one-line application | |
| Per-experiment theorems | Each gets its own named theorem pair | |
| Both — reusable + named | Generic lemma + named aliases for discoverability | ✓ |

**User's choice:** Both — reusable + named

---

## Docstring Tone

| Option | Description | Selected |
|--------|-------------|----------|
| Museum exhibit | Rich narrative, tell the story | |
| Research paper | Precise and cited, academic tone | ✓ |
| Hybrid | Dramatic hook + precise data | |

**User's choice:** Research paper

---

## Claude's Discretion

User selected "You decide" for remaining technical details:
- Import structure, squaring trick implementation, @dashboard metadata
- Whether to define bounds as named Sets or inline
- Internal helper lemma naming

## Deferred Ideas

None — discussion stayed within phase scope.
