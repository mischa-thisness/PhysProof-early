---
name: feedback_new_detector_first_run
description: "**s751** — a new detector's first run measures the DETECTOR, not the repo; read every hit against the source and fix what the reading reveals BEFORE recording the number"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 52d6d0cd-220c-40ac-a5e8-1ff313d75f80
  modified: 2026-07-29T02:23:00.915Z
---

Run a new detector, then read **every** hit against the source before writing
its number anywhere. Fix what the reading reveals, re-run, repeat until the
survivors are all defensible. Only then record.

**Why:** two consecutive sessions where a detector's first output was
majority-noise.

- s751 — the phantom-parameter sweep (`scripts/detect-phantom-params.py`)
  reported **25** sites; **12 were its own bugs**: identifier matching was
  ASCII-only so every Greek/fraktur parameter (`𝔤 α γ ω δ ε ι Δ₀`) read as
  unused; the English word "structure" inside prose parsed as a declaration;
  and a dangling `/--` opener left by one comment-stripper was then swallowed
  by another, taking the fields behind it. Final honest count: 12, of which 3
  are legitimate by design. I nearly recorded 25.
- s750→s751 — commit `c1a002947`, *"Audit the 22 unused-hypothesis findings:
  9 were the detector's own bugs."*

**How to apply:** budget the audit as part of writing the detector, not as
follow-up. Ship a first-run detector as a *report*, never as a gate, and file
a proposal for wiring it in once an allowlist exists (s751 did this via
`prop-2026-07-29-003`). Record the fixed count with a note naming each bug
class — a number without that note is not reproducible. Tracked as
`pexp-751-01` (`first_run_detector_bugs`, baseline 12).

Sibling failure mode, same shape: an **inherited sentence** carries authority
from repetition rather than from derivation — see
[[project_spectral_junk_hygiene_s751]], where a phrase five journals agreed on
joined two non-equivalent theorems with "i.e." (`pexp-751-02`). Both are cases
of asking the thing that quotes rather than the source.

**s851 extends this from detectors to MEASUREMENT PROBES.** Three times in
one session an ad-hoc probe disagreed with reality and the probe was wrong:

- A throwaway probe reported a min font of **10px** where the shipped audit
  reported 11. The audit requires `trim().length > 1` on a text node — a
  one-character element is a glyph in a badge, not text. The shipped rule was
  right; my quick one was naive.
- The same probe flagged a viewport as a gate FAIL using a **ratio-only** rule,
  where the shipped gate deliberately fails only on ratio AND absolute px
  together (an iPhone SE is 568px tall, so a fine 284px header reads as 50%).
  I nearly "fixed" a layout that was already within budget.
- Two header readings looked like regressions and were data-hydration variance
  — see [[hydration_makes_a_number_a_distribution]].

**The rule:** when a NEW probe disagrees with an ESTABLISHED gate, the probe is
the more likely defect. Read the gate's own predicate before believing the
disagreement — the shipped rule usually encodes a lesson the quick one has not
learned yet. Corollary: never let an ad-hoc probe's threshold be *stricter*
than the gate you ship without deciding, explicitly, which one is right.

Related: [[project_rigor_detector_suite]], [[project_process_ledger_direction_bug]], [[sweep_the_other_axis]].
