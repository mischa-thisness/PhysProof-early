---
name: project-spectral-stage0-borelpvm-2026-07-23
description: s736 — Stage 0 landed (BorelPVM + D5 port + certificates); pricing pt 1 = LOC(i)/difficulty(ii) split; proj_congr transport pattern; allsets lint standing with 11 untriaged reach-findings; orphaned stage0 stub in sorry-db is bookkeeping not a sorry
metadata: 
  node_type: memory
  type: project
  originSessionId: 81e4a1d3-6c59-4dd7-861c-877e9f6eed80
  modified: 2026-07-24T03:19:54.155Z
---

**s736 (2026-07-23)** — Stage 0 of the spectral general-case program LANDED
whole (`PhysProof/Analysis/UnboundedOperator/BorelPVM.lean` 685 code LOC +
`SpectralGeneralCaseAudit.lean` 134 LOC pins, sorry-free/axiom-clean at
birth, one build round lost to one missing `rfl` after
`Measure.ofMeasurable_apply`). §0 independence finding recorded in BOTH
axiom docstrings (`spectralPVM_exists_axiom`, `spectral_theorem_axiom`).
Next program move: **Stage 1** (bounded PVM via Riesz–Markov at Borel grade,
(ii) 700–1,100 LOC, pre-named risk = RMK API shape).

**Why:** the two-price test is armed on this program — Stage 0's reading was
honestly ambiguous (819 LOC ≈ (i) band by SCOPE — full D5 surface ported —
while difficulty/sessions ≈ (ii) archaeology exactly). Rushing or padding
later stages contaminates the instrument.

**How to apply:**
- Port pattern: `proj_congr` transport for set-rewrites under the dependent
  `MeasurableSet` argument (raw `rw` = ill-typed motive). Every Borel-grade
  port needs it.
- Certificates BEFORE construction: the assert battery caught the session's
  only defect as "contains sorry" on guarded theorems — write pins with the
  code, not after.
- TRAP (H5 class, re-bitten): `lake-build.sh … | tail` swallows the failure
  exit code — read `.last-build-output` for the verdict, never the pipe
  status.
- TRAP: `_lean_decl_re.DECL_RE` is compiled WITHOUT re.MULTILINE — for
  next-decl scanning from an offset use `decl_re(multiline=True)`.
- Bookkeeping: `.sorry-db` has an ORPHANED stub `spectral_general_case_stage0`
  (holds the pricing-test attempt history; file="", not a real sorry — the
  close-out banner counts it in "open" totals; do not chase it).
- Standing: `detect-allsets-quantification.py` (standalone; self-test 5/5)
  measured the all-sets typing's reach — 11 NEW findings incl.
  `constructive_yang_mills_existence_axiom` and `BerryKeatingOperator`
  (merges with [[prop-2026-07-23-002]]'s decision). Wiring gated on triage:
  prop-2026-07-24-001.
- Journal-quality root cause found: the PLG trailer must be the LITERAL
  line `Analogy confidence: N/100` (line-final, own line) — prose-embedded
  confidence ratings score 0. Same class: the calibration section needs
  `rated X …, actually Y` on ONE line per entry.

Related: [[project-s726-represents-bridge-edition-rot]] (the rot rule this
session's §8 re-verification followed), [[feedback-effort-protocol]] (the
never-give-up gate fired on this briefing-directed session; s715 precedent
applied — EFFORT_AUDIT_SKIP=1 + honest verification-class road-note, never
fabricated attempts).
