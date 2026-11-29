---
name: feedback_gate_blind_spot_is_its_imports
description: "s906 — a build-gate assertion reads only the environment of the file it sits in, so in a leaf module it passes VACUOUSLY; the s852 'gates that cannot fail' sweep looked for impossible subjects and misses this second mode, where the subject exists but the observer is in the wrong room"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-19T22:18:48.110Z
---

**s906 (2026-09-19).** I wrote `assert_axiom_retired` — a build gate that fails
if any axiom matching a name is declared in the environment — pinned it on two
retired axioms, saw green, and shipped it. Hours later I ran the control the
other way: the command on `countEigsBelow_eq_spectrum_count`, an axiom that IS
declared, from a file importing only `MathLibDebt`.

**It passed.**

The command folds over `env.constants`, which holds only what the file's
imports transitively bring in. In a leaf module it passes vacuously for
anything outside that closure, and a vacuous pass is byte-identical to a real
one. Re-run with `FiniteDimSpectral` imported it failed correctly, resolving
even the mangled `_private.PhysProof.…0.PhysProof.<name>` form — so the
mangling, which is what I would have guessed was the risk, was never the
problem. Both runs are committed as probes
(`META/sturm-interlace-s906/probe_retired_negcontrol*.lean`).

**Why this is a distinct failure mode.** The s852 audit
([[project_gates_that_cannot_fail]]) swept for assertions whose SUBJECT cannot
exist — a pin naming a deleted constant, a `_matching` pattern that can never
match. Here the subject exists and the assertion is well-formed. What is wrong
is the geometry of where the observer stands. No sweep has looked for that.

**How to apply.**

- Any environment-scanning gate (`assert_axiom_retired`, and check the rest of
  the `assert_*` family) belongs in `PhysProof.lean`, the root that imports
  everything. That is the only position from which "absent" means absent across
  the tree. Say so in the docstring — placement is load-bearing and invisible.
- The general rule: **an assertion's blind spot is its import closure.** Before
  trusting a green gate, ask what the asserting file can see, not just what the
  assertion says.
- Run the control in the failing direction the same session you write the gate.
  Three of s906's five instrument findings were invisible to reading and
  obvious to one deliberately-failing run. A new detector's first run measures
  the detector ([[new_detector_first_run]]); a new *gate's* first run should
  measure whether it can fail at all ([[validate_the_control_negated]]).

Related: [[a_gate_audits_its_scanner]], [[guards_green_because_blind]],
[[the_guard_may_be_a_theorem]], [[mutation_beats_coverage]],
[[project_gates_that_cannot_fail]].
